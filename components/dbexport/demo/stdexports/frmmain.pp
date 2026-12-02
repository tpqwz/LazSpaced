unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , ActnList , Menus , ComCtrls , ExtCtrls , DbCtrls , dbf , db , DBGrids , fpdataexporter , fpstdexports

type

    { TMainForm }

    TMainForm = class ( TForm ):
        AExport : TAction
        AQuit : TAction
        AOpen : TAction
        ANew : TAction
        ALMain : TActionList
        DSData : TDatasource
        DBFData : TDbf
        Exporter : TFPDataExporter
        GData : TDBGrid
        MIExport : TMenuItem
        NBData : TDBNavigator
        ILMain : TImageList
        MMMain : TMainMenu
        MIQuit : TMenuItem
        MINew : TMenuItem
        MIOpen : TMenuItem
        MISep : TMenuItem
        MFile : TMenuItem
        ODDBF : TOpenDialog
        SDExport : TSaveDialog
        SDDBF : TSaveDialog
        StandardExportFormats1 : TStandardExportFormats
        TBMain : TToolBar
        ToolButton1 : TToolButton
        TBRTFExport : TToolButton
        ToolButton2 : TToolButton
        ToolButton3 : TToolButton
        procedure AExportExecute ( Sender : TObject )
        procedure ANewExecute ( Sender : TObject )
        procedure AOpenExecute ( Sender : TObject )
        procedure AQuitExecute ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure HaveData ( Sender : TObject )
        private
        { private declarations }
        FDesignCaption : string
        procedure CreateNewDataset ( AFileName : String )
        procedure OpenDataset ( AFileName : String )
        public
        { public declarations }

var
    MainForm : TMainForm

implementation

{$R frmmain.lfm}

uses LConvEncoding , gendata

{ TMainForm }

procedure TMainForm . AOpenExecute ( Sender : TObject ):
    If ODDBF . Execute then:
        OpenDataset ( ODDBF . FileName )

procedure TMainForm . AQuitExecute ( Sender : TObject ):
    Close

procedure TMainForm . ANewExecute ( Sender : TObject ):
    if SDDBF . Execute then:
        CreateNewDataset ( SDDBF . FileName )
        OpenDataset ( SDDBF . FileName )

procedure TMainForm . AExportExecute ( Sender : TObject ):
    Exporter . Execute

procedure TMainForm . CreateNewDataset ( AFileName : String ):

    With TDBFGenerator . Create do:
        try:
            OutputFile := AFileName
            GenerateData
        finally:
            Free

procedure TMainForm . FormCreate ( Sender : TObject ):
    FDesignCaption := Caption

procedure TMainForm . HaveData ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := DBFData . Active and Not ( DBFData . EOF and DBFDATA . BOF )

procedure TMainForm . OpenDataset ( AFileName : String ):
    var
        F : TField
    DBFData . Close
    DBFData . TableName := AFileName
    DBFData . Open
    Caption := Format ( '%s (%s)' , [ FDesignCaption , AFileName ] )

    for F in DBFData . Fields do:
        if ( F is TDateTimeField ) and ( ( F . FieldName = 'TIMEIN' ) or ( F . FieldName = 'TIMEOUT' ) ) then:
            TDateTimeField ( F ) . Displayformat := 'hh:nn'

end.
