program StreamAsXMLDemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , MainUnit

    Application . Initialize
    Application . CreateForm ( TStreamAsXMLForm , StreamAsXMLForm )
    Application . Run
