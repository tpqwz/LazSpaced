program LazEditTest:

    {$mode objfpc}
    {$H+}

    uses Interfaces , Forms , GuiTestRunner , TestTextMateGrammar , TestAsyncRunner

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TGuiTestRunner , TestRunner )
    Application . Run
