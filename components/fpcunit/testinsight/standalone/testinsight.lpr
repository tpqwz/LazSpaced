program testinsight:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , testinsightprotocol , testinsightclient , fpcunittestinsight , frmtestinsight , testinsightserver

    {$R *.res}

    var
        TestInsightForm : TTestInsightForm

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TTestInsightForm , TestInsightForm )
    Application . Run
