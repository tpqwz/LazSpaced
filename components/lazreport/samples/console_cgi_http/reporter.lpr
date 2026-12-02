program reporter:

    {$mode objfpc}
    {$H+}

    // LCL Units
    //
    uses {$IFDEF UNIX} cthreads , {$ENDIF} Interfaces , {$ifdef CONSOLE_APP} conApp , {$endif} {$ifdef HTTP_SERVER} fpHttpApp , {$endif} {$ifdef CGI} fpCGI , {$endif} dbflaz , lazreportpdfexport , UnitWeb

    {$R *.res}

    {$IFNDEF CONSOLE_APP}
    Application . LegacyRouting := true ; {$ENDIF} {$ifdef HTTP_SERVER} Application . Port := 8080
    {$endif}
    Application . Title := 'cgiproject1'
    Application . Initialize
    Application . Run
