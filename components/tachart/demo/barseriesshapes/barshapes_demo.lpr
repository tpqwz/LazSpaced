program BarShapes_Demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Title := 'BarShapes_Demo'
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
