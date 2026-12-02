program savedemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , main , TAChartLazarusPkg

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'Saving chart as image demo'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
