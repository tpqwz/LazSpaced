program ComponentStreaming:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , MainUnit

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TCompStreamDemoForm , CompStreamDemoForm )
    Application . Run
