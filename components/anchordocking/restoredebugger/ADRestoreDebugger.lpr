program ADRestoreDebugger:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , MainUnit , anchordockpkg , adlayoutviewer

    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TADRestDbg , ADRestDbg )
    Application . Run
