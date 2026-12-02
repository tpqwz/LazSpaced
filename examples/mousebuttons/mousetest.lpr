program mousetest:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , uform

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'Demo mouse'
    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TFormMain , FormMain )
    Application . Run
