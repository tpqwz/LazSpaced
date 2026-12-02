program SynEditSearchExample:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , UfrmMain

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
