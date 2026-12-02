program basicdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , unit1 , TAChartLazarusPkg

    {$R *.res}

    Application . Title := 'TChart basic demo'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
