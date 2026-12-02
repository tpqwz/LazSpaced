program sumab:

    {$mode objfpc}
    {$H+}

    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , sumabfrm

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
