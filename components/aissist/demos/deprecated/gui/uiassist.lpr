program uiassist:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , frmmain , chatcontrol , typingindicator

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . {%H-} MainFormOnTaskbar := True
    Application . Initialize
    Application . CreateForm ( TMainChatForm , MainChatForm )
    Application . Run
