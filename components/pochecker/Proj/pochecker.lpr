program pochecker:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , pocheckermain , pofamilies , resultdlg , pocheckerconsts , graphstat , pocheckersettings , pofamilylists

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TPoCheckerForm , PoCheckerForm )
    Application . Run
