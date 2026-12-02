program calculate_new_extent_demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , main , tachartlazaruspkg

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
