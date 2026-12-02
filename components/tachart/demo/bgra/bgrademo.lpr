program bgrademo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , bgrabitmappack , tachartbgra , tachartlazaruspkg , Forms , Main

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
