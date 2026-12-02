program TestMacroScript:

    {$mode objfpc}
    {$H+}

    uses Interfaces , Forms , GuiTestRunner , TestScriptProcs

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TGuiTestRunner , TestRunner )
    Application . Run
