program reportdesign:

    {$mode objfpc}
    {$H+}

    // Database connectivity
    // Exports
    // this includes the LCL widgetset
    // These configure various designer factories
    // Various forms
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} sqldb , reportconns , fpreport , fplazreport , fpreportdb , fpreportbarcode , fpreportqrcode , fpreportpdfexport , fpreporthtmlexport , fpreportpreview , fpreportprinterexport , fpreportformexport , Interfaces , Forms , runtimetypeinfocontrols , regfpdesigner , frmfpreportdesignermain , fpreportdatadbf , fpreportdatasqldb , fpreportdatajson , frafpreportcsvdata , frafpreportdbfdata , frafpreportjsondata , frafpreportsqldbdata , frmideselectreportdata , frmfprdresizeelements , frmfpreportalignelements , frmfpreportdataconnectioneditor , frmconfigreportdata , frmfpreportvariables , frmfpreportproperties , frmfpreportpreviewdata , frmfpreportimageedit , frmlazreportimportlog , cfgfpreportpdfexport , cfgfpreportimageexport , cfgfpreporthtmlexport

    {$R *.res}

    type

        { Tlogger }

        Tlogger = Class ( TObject ):
            Constructor Create
            private
            procedure DoLog ( Sender : TSQLConnection ; EventType : TDBEventType ; const Msg : String )

    var
        FPReportDesignerForm : TFPReportDesignerForm

        { Tlogger }

    constructor Tlogger . Create:
        GlobalDBLogHook := @ DoLog

    procedure Tlogger . DoLog ( Sender : TSQLConnection ; EventType : TDBEventType ; const Msg : String ):
        Writeln ( Eventtype : 10 , ': ' , Msg )

    //  Tlogger.Create;
    RequireDerivedFormResource := True
    RegisterFPReportPropEditors
    Application . Initialize
    Application . CreateForm ( TFPReportDesignerForm , FPReportDesignerForm )
    Application . Scaled := False
    if ( ParamCount > 0 ) then:
        FPReportDesignerForm . InitialFileName := ParamStr ( 1 )
    // Improve this to check for options ?
    Application . Run
