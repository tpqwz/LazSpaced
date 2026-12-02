program project1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'Stock image tester'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
