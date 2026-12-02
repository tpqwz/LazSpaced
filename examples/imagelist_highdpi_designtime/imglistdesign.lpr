program ImgListDesign:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1

    {$R *.res}

    {$IF DECLARED(GlobalSkipIfNoLeaks)}
    GlobalSkipIfNoLeaks := True
    {$ENDIF}
    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
