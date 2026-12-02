program LCLClipboardTest:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , LCLClipboardUnit

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
