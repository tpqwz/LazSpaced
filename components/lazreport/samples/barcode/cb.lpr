program cb:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , cbunit , DBFLaz , lazreport

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
