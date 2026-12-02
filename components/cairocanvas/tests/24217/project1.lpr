program project1:

    {$mode objfpc}
    {$H+}

    {$ifdef Darwin}
    {$linklib libglib-2.0.dylib}
    {$linklib libgobject-2.0.dylib}
    {$linklib libpango-1.0.dylib}
    {$linklib libpangocairo-1.0.dylib}
    {$endif}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Unit1 , printer4lazarus

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
