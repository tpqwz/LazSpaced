program cdcontrolstest:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , MainForm , ToolBarTest , ButtonTest

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TFormCDControlsTest , FormCDControlsTest )
    Application . CreateForm ( TFormToolBar , FormToolBar )
    Application . CreateForm ( TFormButtons , FormButtons )
    Application . Run
