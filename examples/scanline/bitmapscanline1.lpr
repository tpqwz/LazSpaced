program BitmapScanLine1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1

    Application . Title := 'project1'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
