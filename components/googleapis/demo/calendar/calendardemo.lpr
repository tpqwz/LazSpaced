program calendardemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , frmmain

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
