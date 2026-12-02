program treeview_customdraw_demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , main

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    {$PUSH}
    {$WARN 5044 OFF}
    Application . MainFormOnTaskbar := True
    {$POP}
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
