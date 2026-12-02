program filesdrop:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1 , Unit2

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . CreateForm ( TForm2 , Form2 )
    Form2 . Show
    Application . Run
