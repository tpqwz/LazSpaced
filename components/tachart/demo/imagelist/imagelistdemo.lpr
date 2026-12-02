program imagelistdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main , tachartlazaruspkg

    {$R *.res}

    Application . Title := 'Chart image list demo'
    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TfrmMain , frmMain )
    Application . Run
