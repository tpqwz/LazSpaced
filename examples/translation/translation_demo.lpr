program translation_demo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main , LocalizedForms , Unit2 , StringsUnit

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . CreateForm ( TLocalizedForm , LocalizedForm )
    Application . CreateForm ( TForm2 , Form2 )
    Application . Run
