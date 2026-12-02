program discoverydemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , lazcontrols , frmmain , frmgenoptions , frmview

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . CreateForm ( TGenCodeFormOptions , GenCodeFormOptions )
    Application . CreateForm ( TViewForm , ViewForm )
    Application . Run
