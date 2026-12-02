program aggpasdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main

    {$R *.res}

    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
