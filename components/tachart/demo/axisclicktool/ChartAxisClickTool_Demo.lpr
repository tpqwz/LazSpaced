program ChartAxisClickTool_Demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , tachartlazaruspkg , main

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
