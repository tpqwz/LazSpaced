program FPDocUpdater:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , MainUnit , UnitMove , UnitSummary , FPDocFiles

    Application . Initialize
    Application . CreateForm ( TFormMain , FormMain )
    Application . CreateForm ( TFormMove , FormMove )
    Application . CreateForm ( TFormSummary , FormSummary )
    Application . Run
