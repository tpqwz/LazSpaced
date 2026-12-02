program project1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Classes , Forms , unit1

    Application . Title := ''
    Application . Initialize
    Application . BidiMode := bdRightToLeft
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
