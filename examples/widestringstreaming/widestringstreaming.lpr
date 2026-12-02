program WideStringStreaming:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , MainUnit

    Application . Title := 'componentstreaming'
    Application . Initialize
    Application . CreateForm ( TStreamDemoForm , StreamDemoForm )
    Application . Run
