program glazres:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , glazresmain , DefaultTranslator

    {$R *.res}

    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TGLazResForm , GLazResForm )
    Application . Run
