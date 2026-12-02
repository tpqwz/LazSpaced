program linedemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'TAChart LineSeries Demo'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
