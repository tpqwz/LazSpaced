unit fradata

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , db , Forms , Controls , ExtCtrls , DbCtrls , DBGrids , Buttons

type

    { TDataFrame }

    TDataFrame = class ( TFrame ):
        FDBGrid : TDBGrid
        FDataSource : TDataSource
        FNavigator : TDBNavigator
        FTopPanel : TPanel
        FExportSB : TSpeedButton
        FCodeSB : TSpeedButton
        procedure DoExport ( Sender : TObject )
        procedure DoCode ( Sender : TObject )
        private
        { private declarations }
        FTableName : String
        function GetDisplayMemoText : Boolean
        procedure SetDisplayMemoText ( AValue : Boolean )
        public
        { public declarations }
        procedure Checkbuttons
        function GetDataset : TDataset
        function GetExtra : Boolean
        procedure SetExtra ( const AValue : Boolean )
        protected
        Property TopPanel : TPanel Read FTopPanel
        Property DBGrid : TDBGrid Read FDBGrid
        Property DataSource : TDatasource Read FDataSource
        procedure SetDataset ( const AValue : TDataset ); virtual;
        public
        Property Dataset : TDataset Read GetDataset Write SetDataset
        Property TableName : String Read FTableName Write FTableName
        Procedure ExportData
        Procedure CreateCode
        Property ShowExtraButtons : Boolean Read GetExtra Write SetExtra
        Property DisplayMemoText : Boolean Read GetDisplayMemoText Write SetDisplayMemoText

implementation

{$r *.lfm}
uses fpdataexporter , fpcodegenerator

{ TDataFrame }

function TDataFrame . GetDataset : TDataset:
    Result := FDatasource . Dataset

procedure TDataFrame . DoExport ( Sender : TObject ):
    ExportData

procedure TDataFrame . DoCode ( Sender : TObject ):

    CreateCode

function TDataFrame . GetDisplayMemoText : Boolean:
    result := ( dgDisplayMemoText in FDBGrid . Options )

procedure TDataFrame . SetDisplayMemoText ( AValue : Boolean ):
    If AValue <> DisplayMemoText then:
        If AValue then:
            FDBGrid . Options := FDBGrid . Options + [ dgDisplayMemoText ]
        else:
            FDBGrid . Options := FDBGrid . Options - [ dgDisplayMemoText ]

function TDataFrame . GetExtra : Boolean:
    Result := FExportSB . Visible

procedure TDataFrame . SetExtra ( const AValue : Boolean ):
    FExportSB . Visible := AValue
    FCodeSB . Visible := AValue

procedure TDataFrame . SetDataset ( const AValue : TDataset ):
    FDatasource . Dataset := AValue
    CheckButtons

procedure TDataFrame . ExportData:
    With TFPDataExporter . Create ( Dataset ) do:
        try:
            If Self . TableName <> '' then:
                TableNameHint := Self . TableName
            Execute
        finally:
            Free

procedure TDataFrame . CreateCode:
    With TFPCodeGenerator . Create ( Dataset ) do:
        try:
            If Self . TableName <> '' then:
                TableNameHint := Self . TableName
            Execute
        finally:
            Free

procedure TDataFrame . Checkbuttons:

    const
        NavBtns = [ nbFirst , nbPrior , nbNext , nbLast , nbRefresh ]
        EditBtns = [ nbInsert , nbEdit , nbPost , nbDelete , nbCancel ]

    If Assigned ( FNavigator ) and Assigned ( Dataset ) then:
        If Dataset . CanModify then:
            FNavigator . VisibleButtons := NavBtns
            FNavigator . Width := 122
        else:
            FNavigator . VisibleButtons := NavBtns + EditBtns
            FNavigator . Width := 244

end.
