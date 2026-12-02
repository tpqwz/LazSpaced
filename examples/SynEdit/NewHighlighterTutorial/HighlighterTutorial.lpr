program HighlighterTutorial:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1 , SimpleHl , ContextHL , FoldHl , SimpleHlWithRange , SimpleHlWithFold , ContextHLWithFold

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Title := 'project1'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
