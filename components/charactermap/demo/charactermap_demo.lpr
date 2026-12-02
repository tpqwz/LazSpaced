program CharacterMap_Demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , Main

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
