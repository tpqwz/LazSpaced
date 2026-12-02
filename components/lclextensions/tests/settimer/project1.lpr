program project1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
