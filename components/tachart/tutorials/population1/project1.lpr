program project1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} Interfaces , Forms , unit1 , tachartlazaruspkg , population

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
