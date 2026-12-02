program debugserver:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , frmmain , frmOptions

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'FPC/Lazarus debug message server'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
