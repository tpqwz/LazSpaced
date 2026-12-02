program printdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , printer4lazarus , tachartlazaruspkg , Main , tachartprint

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
