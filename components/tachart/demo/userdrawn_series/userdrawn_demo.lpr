program userdrawn_demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , main , tachartlazaruspkg

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
