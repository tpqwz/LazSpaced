program SingleThreadingExample1:

    {$mode objfpc}
    {$H+}

    {xx$IFDEF UseCThreads}
    {xx$ENDIF}
    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} cmem , cthreads , {$ENDIF} Interfaces , Forms , ProcessMessagesUnit1

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
