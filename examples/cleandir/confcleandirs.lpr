program confcleandirs:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , sysutils , dircleaner , frmmain , frmlog

    {$R *.res}

    Application . Title := 'Configure directory cleaner'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
