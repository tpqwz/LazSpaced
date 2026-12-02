program ifps3:

    {$mode objfpc}
    {$H+}

    uses Interfaces , Forms , GuiTestRunner , CompilerTestBase , CompilerTestFunctions , CompilerTestSimple , CompileTestExtended , pascalscript

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TGuiTestRunner , TestRunner )
    Application . Run
