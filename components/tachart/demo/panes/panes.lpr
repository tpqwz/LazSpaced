program panes:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main , tachartlazaruspkg

    {$R *.res}

    Application . Title := 'TAChart panes demo'
    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
