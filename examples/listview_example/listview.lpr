program listview:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses Interfaces , Forms , testform

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
