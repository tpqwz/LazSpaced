program WikiSearchDemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} Interfaces , Forms , WikiSearchMain , WikiHelpManager , WikiSearchOptions

    {$R *.res}

    Application . Title := 'project1'
    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TWikiSearchDemoForm , WikiSearchDemoForm )
    Application . Run
