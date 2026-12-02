program ExampleProject3:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses Interfaces , Forms , Example3

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
