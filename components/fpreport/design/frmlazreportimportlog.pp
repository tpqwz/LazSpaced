unit frmlazreportimportlog

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , StdCtrls , reportdesignbaseforms

type

    { TReportImportLogForm }
    TForm = Class ( TBaseImportReportForm )

    TReportImportLogForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        MLog : TMemo
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        private

        public
        Procedure Log ( Const Msg : String ); override;

var
    ReportImportLogForm : TReportImportLogForm

implementation

{$R *.lfm}

{ TReportImportLogForm }

procedure TReportImportLogForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    CloseAction := caFree

procedure TReportImportLogForm . Log ( Const Msg : String ):
    MLog . Lines . Add ( Msg )
    Application . ProcessMessages

initialization
ReportImportFormClass := TReportImportLogForm
end.
