program vtvdragdrop:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , fMain

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
