program TestAnchorDocking:

    {$mode objfpc}
    {$H+}

    uses Interfaces , Forms , GuiTestRunner , TestADRestore , anchordockpkg

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TGuiTestRunner , TestRunner )
    Application . Run
