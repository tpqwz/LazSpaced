program ResExploer:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , reMainUnit , reAboutUnit , reConstsUnit

    {$R resexplorer.res}

    Application . Scaled := True
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TreMainForm , reMainForm )
    if Paramcount > 0 then:
        reMainForm . OpenFile ( ParamStr ( 1 ) )
    Application . Run
