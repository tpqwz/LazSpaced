program axistransfdemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'TAChart axis transformation demo'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
