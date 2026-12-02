{$R *.res}

program lazdialogs_test:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , lazdialogs_form

    //  RequireDerivedFormResource := True;
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
