program fpcorelexplorer:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , fpce_mainform , fpvectorialpkg

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TformCorelExplorer , formCorelExplorer )
    Application . Run
