program HTMLHelpSample:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , HtmlHelp2Unit1 , TurboPowerIPro , HtmlHelp2Viewer

    Application . Title := 'htmlhelp1'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . CreateForm ( THelpViewerForm , HelpViewerForm )
    Application . Run
