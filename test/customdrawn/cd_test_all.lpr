program cd_test_all:

    {$mode objfpc}
    {$H+}

    //{$R *.res}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , customdrawn , customdrawn_android , customdrawn_winxp , mainform

    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
