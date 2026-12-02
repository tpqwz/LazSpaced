program minimal_lcl:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main

    {$R *.res}

    Application . Scaled := True
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
