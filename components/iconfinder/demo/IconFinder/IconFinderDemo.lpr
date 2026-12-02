program IconFinderDemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , main , iconfinder

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . {%H-} MainFormOnTaskbar := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . CreateForm ( TIconFinderForm , IconFinderForm )
    Application . Run
