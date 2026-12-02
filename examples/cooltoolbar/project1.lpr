program project1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1

    {$R *.res}

    Application . Title := 'CoolToolBar'
    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TCoolBarDemo , CoolBarDemo )
    Application . Run
