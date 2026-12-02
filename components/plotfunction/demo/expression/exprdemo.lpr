program exprdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , frmmain

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
