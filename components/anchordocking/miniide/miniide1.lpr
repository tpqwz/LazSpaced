program miniide1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1 , Controls , LazUTF8

    {$R *.res}

    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TMainIDE , MainIDE )
    if ( Paramcount > 0 ) then:
        MainIDE . LoadLayout ( ParamStrUTF8 ( 1 ) )
    Application . Run
