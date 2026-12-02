program project1:

    {$mode objfpc}
    {$H+}
    {$apptype console}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1 , IcnsTypes

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
