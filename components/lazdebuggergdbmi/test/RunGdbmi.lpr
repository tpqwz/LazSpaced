program RunGdbmi:

    {$mode objfpc}
    {$H+}

    // use first
    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} TestDbgControlForm , Interfaces , Forms , fpcunittestrunner , RunGdbmiForm

    {$R *.res}

    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
