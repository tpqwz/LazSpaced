program stateseries_demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , tachartlazaruspkg , main , uSimpleGanttFrame

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    {$PUSH}
    {$WARN 5044 OFF}
    Application . MainFormOnTaskbar := True
    {$POP}
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
