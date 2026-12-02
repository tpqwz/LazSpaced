program labelsdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , tachartlazaruspkg , Main

    {$R *.res}

    Application . Title := 'Label positioning demo'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
