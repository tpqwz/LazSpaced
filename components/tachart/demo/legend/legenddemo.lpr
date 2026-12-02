program legenddemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , main

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'TAChart Legend Demo'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
