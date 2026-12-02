program simpleexport:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , frmmain , gendata , DBFLaz , RunTimeTypeInfoControls , lazdbexport

    {$R *.res}

    Application . Title := 'simple data export demo'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
