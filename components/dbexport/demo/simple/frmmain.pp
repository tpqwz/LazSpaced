unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , ActnList , Menus , ComCtrls , ExtCtrls , DbCtrls , dbf , db , DBGrids , fpdbexport , fpcsvexport , fpfixedexport , fpSQLExport , fpSimpleXMLExport , fpsimplejsonexport , fpdbfexport , fptexexport , fprtfexport

type

    { TMainForm }

    TMainForm = class ( TForm ):
        AExportRTF : TAction
        AExportTeX : TAction
        AExportSQL : TAction
        AExportDBF : TAction
        AExportXML : TAction
        AExportJSON : TAction
        AExportFixed : TAction
        AExportCSV : TAction
        AQuit : TAction
        AOpen : TAction
        ANew : TAction
        ALMain : TActionList
        ExCSV : TCSVExporter
        DSData : TDatasource
        DBFData : TDbf
        ExFixed : TFixedLengthExporter
        ExDBF : TFPDBFExport
        GData : TDBGrid
        NBData : TDBNavigator
        ILMain : TImageList
        MMMain : TMainMenu
        MExport : TMenuItem
        MIRTFExport : TMenuItem
        MITeXExport : TMenuItem
        MISQLExport : TMenuItem
        MIExportDLG : TMenuItem
        MIExportSep : TMenuItem
        MIExportDBF : TMenuItem
        MIExportXML : TMenuItem
        MIExportCSV : TMenuItem
        MIExportFixed : TMenuItem
        MIExportJSON : TMenuItem
        MIQuit : TMenuItem
        MINew : TMenuItem
        MIOpen : TMenuItem
        MISep : TMenuItem
        MFile : TMenuItem
        ODDBF : TOpenDialog
        ExRTF : TRTFExporter
        SDExport : TSaveDialog
        SDDBF : TSaveDialog
        ExJSON : TSimpleJSONExporter
        ExXML : TSimpleXMLExporter
        ExSQL : TSQLExporter
        TBMain : TToolBar
        ExTeX : TTeXExporter
        ToolButton1 : TToolButton
        TBTexExport : TToolButton
        TBRTFExport : TToolButton
        ToolButton2 : TToolButton
        ToolButton3 : TToolButton
        TBCSVExport : TToolButton
        TBFixedExport : TToolButton
        TBJSONExport : TToolButton
        TBXMLExport : TToolButton
        TBDBFExport : TToolButton
        TBSQLExport : TToolButton
        procedure AExportCSVExecute ( Sender : TObject )
        procedure AExportDBFExecute ( Sender : TObject )
        procedure AExportFixedExecute ( Sender : TObject )
        procedure AExportJSONExecute ( Sender : TObject )
        procedure AExportRTFExecute ( Sender : TObject )
        procedure AExportSQLExecute ( Sender : TObject )
        procedure AExportTeXExecute ( Sender : TObject )
        procedure AExportXMLExecute ( Sender : TObject )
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
        procedure DoExport ( E : TCustomDatasetExporter ; const ATitle , AFilter : String )
        public
        { public declarations }

var
    MainForm : TMainForm

implementation

{$R frmmain.lfm}

uses frmBaseConfigExport , gendata

resourcestring
    SCSVTitle = 'Export data to CSV file.'
    SCSVFilter = 'CSV files|*.csv|All Files|*.*'
    SXMLTitle = 'Export data to XML file.'
    SXMLFilter = 'XML files|*.xml|All Files|*.*'
    SDBFTitle = 'Export data to DBase file.'
    SDBFFilter = 'DBF files|*.dbf|All Files|*.*'
    SSQLTitle = 'Export data to SQL file.'
    SSQLFilter = 'SQL files|*.sql|All Files|*.*'
    SRTFTitle = 'Export data to RTF file.'
    SRTFFilter = 'RTF files|*.rtf|All Files|*.*'
    STEXTitle = 'Export data to TeX file.'
    STeXFilter = 'TeX files|*.tex|All Files|*.*'
    SJSONTitle = 'Export data to JSON file.'
    SJSONFilter = 'JSON files|*.json|All Files|*.*'
    SFixedTitle = 'Export data to fixed-length text file.'
    SFixedFilter = 'Text files|*.txt|All Files|*.*'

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

procedure TMainForm . DoExport ( E : TCustomDatasetExporter ; Const ATitle , AFilter : String ):
    var
        s : String
    if MIExportDLG . Checked then:
        If not ShowBaseExportConfig ( E ) then:
            Exit
    else:
        SDExport . FileName := ''
        SDExport . Title := ATitle
        SDExport . Filter := AFilter
        s := AFilter . Split ( '|' ) [ 1 ]
        Delete ( s , 1 , 1 )
        SDExport . DefaultExt := s
        E . Dataset . First
        if SDExport . Execute then:
            if ( E is TFPDBFExport ) then:
                ( E as TFPDBFExport ) . FileName := SDExport . FileName
            else if ( E is TCustomFileExporter ) then:
                ( E as TCustomFileExporter ) . FileName := SDExport . FileName
        else:
            exit
    E . Execute

procedure TMainForm . AExportCSVExecute ( Sender : TObject ):
    DoExport ( ExCSV , SCSVTitle , SCSVFilter )

procedure TMainForm . AExportDBFExecute ( Sender : TObject ):
    DoExport ( ExDBF , SDBFTitle , SDBFFilter )

procedure TMainForm . AExportFixedExecute ( Sender : TObject ):
    DoExport ( ExFixed , SFixedTitle , SFixedFilter )

procedure TMainForm . AExportJSONExecute ( Sender : TObject ):
    DoExport ( ExJSON , SJSONTitle , SJSONFilter )

procedure TMainForm . AExportRTFExecute ( Sender : TObject ):
    DoExport ( ExRTF , SRTFTitle , SRTFFilter )

procedure TMainForm . AExportSQLExecute ( Sender : TObject ):
    DoExport ( ExSQL , SSQLTitle , SSQLFilter )

procedure TMainForm . AExportTeXExecute ( Sender : TObject ):
    DoExport ( ExTeX , STeXTitle , STeXFilter )

procedure TMainForm . AExportXMLExecute ( Sender : TObject ):
    DoExport ( ExXML , SXMLTitle , SXMLFilter )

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
