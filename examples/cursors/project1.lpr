program project1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses Interfaces , Forms , Unit1

    Application . Title := 'Test cursors'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
