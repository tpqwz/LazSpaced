program lhelpconnectiondemo1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses Interfaces , Forms , HelpConnectionUnit1 , lhelpcontrolpkg

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
