program schemaeditor:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , frmMain , schemaeditorconf , schemaconns

    {$R *.res}

    SchemaSettings . LoadFromFile ( TSchemaSettings . DefaultFileName )
    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
