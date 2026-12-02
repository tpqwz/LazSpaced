program TestXMLReder:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , TestXMLReaderUnit

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TXMLReaderForm , XMLReaderForm )
    Application . Run
