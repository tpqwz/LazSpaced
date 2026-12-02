program axisdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'TAChart axis demo'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
