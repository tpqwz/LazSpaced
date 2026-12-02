PROGRAM holyday:

    {$mode objfpc}
    {$H+}

    USES Interfaces , Forms , Main , about

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . CreateForm ( TAboutBox , AboutBox )
    Application . Run
