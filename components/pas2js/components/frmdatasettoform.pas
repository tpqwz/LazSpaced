unit frmdatasettoform

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , ComCtrls , ButtonPanel , EditBtn , SynEdit , SynHighlighterHTML , datasettoform , RTTIGrids

type

    { TfrmDatasetToHTMLForm }

    TfrmDatasetToHTMLForm = class ( TForm ):
        bpData : TButtonPanel
        btnSave : TButton
        cbformat : TComboBox
        feHTML : TFileNameEdit
        Label1 : TLabel
        LFEHTML : TLabel
        LBFields : TListBox
        pnlSave : TPanel
        PCHTML : TPageControl
        pnlTop : TPanel
        SEHTML : TSynEdit
        shHTML : TSynHTMLSyn
        Splitter1 : TSplitter
        tpgEntry : TTIPropertyGrid
        tpgFormat : TTIPropertyGrid
        TSGeneral : TTabSheet
        TSFields : TTabSheet
        TSPreview : TTabSheet
        procedure btnSaveClick ( Sender : TObject )
        procedure cbformatChange ( Sender : TObject )
        procedure cbformatSelect ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure LBFieldsSelectionChange ( Sender : TObject ; User : boolean )
        procedure PCHTMLChange ( Sender : TObject )
        private
        FGenerator : TDatasetHTMLGenerator
        FFormatter : TDataFormGenerator
        FCurrentField : TDataFieldEntryItem
        procedure FillFormatCombo
        procedure FillFields
        procedure ShowSelectedField
        procedure SetFormatter
        procedure SetGenerator ( AValue : TDatasetHTMLGenerator )
        public
        function GetHTML : String
        Property Generator : TDatasetHTMLGenerator Read FGenerator Write SetGenerator

var
    frmDatasetToHTMLForm : TfrmDatasetToHTMLForm

implementation

{$R *.lfm}

{ TfrmDatasetToHTMLForm }

procedure TfrmDatasetToHTMLForm . FillFormatCombo:

    TDatasetHTMLGenerator . GetGeneratorNames ( cbformat . items )
    cbFormat . ItemIndex := 0
    SetFormatter

procedure TfrmDatasetToHTMLForm . FillFields:

    var
        I : Integer
        FE : TDataFieldEntryItem

    LBFields . Items . Clear
    If Not Assigned ( FGenerator ) then:
        exit
    For I := 0 to FGenerator . FieldEntries . Count - 1 do:
        FE := FGenerator . FieldEntries [ I ]
        LBFields . Items . AddObject ( FE . FieldName , FE )
    LBFields . ItemIndex := 0
    ShowSelectedField

procedure TfrmDatasetToHTMLForm . ShowSelectedField:
    With LBFields do:
        FCurrentField := Items . Objects [ ItemIndex ] as TDataFieldEntryItem
    tpgEntry . TIObject := FCurrentField

function TfrmDatasetToHTMLForm . GetHTML : String:
    FGenerator . FormGenerator := FFormatter
    Result := FGenerator . GetHTML

procedure TfrmDatasetToHTMLForm . FormCreate ( Sender : TObject ):
    FillFormatCombo
    tpgEntry . SaveOnChangeTIObject := True
    tpgFormat . SaveOnChangeTIObject := True
    SEHTML . Lines . Clear
    PCHTML . ActivePage := TSGeneral

procedure TfrmDatasetToHTMLForm . btnSaveClick ( Sender : TObject ):
    if FEHTML . FileName = '' then:
        exit
    SEHTML . Lines . SaveToFile ( FEHTML . FileName )

procedure TfrmDatasetToHTMLForm . cbformatChange ( Sender : TObject ):
    SetFormatter

procedure TfrmDatasetToHTMLForm . cbformatSelect ( Sender : TObject ):

procedure TfrmDatasetToHTMLForm . LBFieldsSelectionChange ( Sender : TObject ; User : boolean ):
    ShowSelectedField
    if User then:

procedure TfrmDatasetToHTMLForm . PCHTMLChange ( Sender : TObject ):
    if PCHTML . ActivePage = TSPreview then:
        SEHTML . Lines . Text := GetHTML

procedure TfrmDatasetToHTMLForm . SetFormatter:

    var
        C : TDataFormGeneratorClass

    tpgFormat . TIObject := nil
    FreeAndNil ( FFormatter )
    C := TDatasetHTMLGenerator . GetGeneratorClass ( CBFormat . Text )
    if C <> Nil then:
        FFormatter := C . Create ( Self )
        if Assigned ( FGenerator ) then:
            FGenerator . FormGenerator := FFormatter
        tpgFormat . TIObject := FFormatter
        FillFields

procedure TfrmDatasetToHTMLForm . SetGenerator ( AValue : TDatasetHTMLGenerator ):
    if FGenerator = AValue then:
        Exit
    FGenerator := AValue
    if Assigned ( FGenerator ) and Assigned ( FFormatter ) then:
        FGenerator . FormGenerator := FFormatter
    FillFields

end.
