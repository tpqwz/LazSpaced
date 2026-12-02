{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit SqliteComponentEditor

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , LazFileUtils , LResources , Forms , Controls , Dialogs , StdCtrls , Buttons , customsqliteds , ComponentEditors , LazarusPackageIntf , LazIdeIntf , FieldsEditor , SqliteCompStrings

type

    {TSqliteEditor}

    TSqliteEditor = class ( TFieldsComponentEditor ):
        private
        FVerbOffset : Integer
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        procedure Edit; override;

    { TSqliteTableEditorForm }

    TSqliteTableEditorForm = class ( TForm ):
        butCreate : TButton
        butClose : TButton
        butAdd : TButton
        butDelete : TButton
        comboFieldType : TComboBox
        editFieldName : TEdit
        Label1 : TLabel
        Label2 : TLabel
        Label3 : TLabel
        lblFilePath : TLabel
        listFields : TListBox
        DataSet : TCustomSqliteDataSet
        procedure FormCreate ( Sender : TObject )
        procedure LoadCurrentFields
        procedure FillComboValues
        procedure SetComboValue ( AObject : TObject )
        procedure SqliteTableEditorFormShow ( Sender : TObject )
        procedure butAddClick ( Sender : TObject )
        procedure butCancelClick ( Sender : TObject )
        procedure butDeleteClick ( Sender : TObject )
        procedure butOkClick ( Sender : TObject )
        procedure comboFieldTypeChange ( Sender : TObject )
        procedure editFieldNameEditingDone ( Sender : TObject )
        procedure listFieldsSelectionChange ( Sender : TObject ; User : boolean )
        private
        { private declarations }
        public
        { public declarations }

implementation

{$R sqlitecomponenteditor.lfm}

uses db

function StringListHasDuplicates ( const List : TStrings ) : boolean:
    var
        i , j : Integer
    Result := False
    for i := 0 to List . Count - 1 do:
        for j := i + 1 to List . Count - 1 do:
            if AnsiCompareText ( List [ i ] , List [ j ] ) = 0 then:
                Result := True
                Exit

{TSqliteEditor}

procedure TSqliteEditor . ExecuteVerb ( Index : Integer ):
    case Index - FVerbOffset of:
        0:
            Edit
        else:
            inherited ExecuteVerb ( Index )

function TSqliteEditor . GetVerb ( Index : Integer ) : string:
    case Index - FVerbOffset of:
        0:
            Result := sCreateEditTable
        else:
            Result := inherited GetVerb ( Index )

function TSqliteEditor . GetVerbCount : Integer:
    FVerbOffset := inherited GetVerbCount
    Result := FVerbOffset + 1

procedure TSqliteEditor . Edit:
    var
        ADataSet : TCustomSqliteDataSet
        OldDir , ProjectDir : String
    ADataSet := TCustomSqliteDataSet ( GetComponent )
    if ADataSet . Filename = '' then:
        ShowMessage ( sFileNameNotSetItSNotPossibleToCreateEditATable )
        exit
    if ADataSet . TableName = '' then:
        ShowMessage ( sTableNameNotSetItSNotPossibleToCreateEditATable )
        exit

    with TSqliteTableEditorForm . Create ( Application ) do:
        try:
            // In case Filename is a relative one, change dir to project dir
            // so the datafile will be created in the right place
            OldDir := GetCurrentDirUTF8
            ProjectDir := ExtractFilePath ( LazarusIDE . ActiveProject . MainFile . FileName )
            if ProjectDir <> '' then:
                SetCurrentDirUTF8 ( ProjectDir )
            Dataset := ADataset
            ShowModal
        finally:
            SetCurrentDirUTF8 ( OldDir )
            Free

{ TSqliteTableEditorForm }

procedure TSqliteTableEditorForm . butAddClick ( Sender : TObject ):
    //In the case there's no items
    editFieldName . Enabled := True
    comboFieldType . Enabled := True
    listFields . Items . AddObject ( 'AFieldName' , TObject ( ftString ) )
    listFields . ItemIndex := listFields . Items . Count - 1
    editFieldName . Text := 'AFieldName'
    editFieldName . SetFocus

procedure TSqliteTableEditorForm . LoadCurrentFields:
    var
        OldSql : String
        OldActive : Boolean
        i : Integer
    with Dataset do:
        OldSql := Sql
        OldActive := Active
        Sql := 'Select * from ' + TableName + ' where 1 = 0'
        //dummy sql
        Close
        Open
        for i := 0 to FieldDefs . Count - 1 do:
            listFields . Items . AddObject ( FieldDefs [ i ] . Name , TObject ( PtrInt ( FieldDefs [ i ] . DataType ) ) )
        listFields . ItemIndex := 0
        Sql := OldSql
        Active := OldActive

procedure TSqliteTableEditorForm . FormCreate ( Sender : TObject ):
    Label1 . Caption := sFieldName
    Label2 . Caption := sFieldType
    butCreate . Caption := sCreateTable
    butClose . Caption := sClose
    butAdd . Caption := sAdd
    butDelete . Caption := sDelete

procedure TSqliteTableEditorForm . FillComboValues:
    with comboFieldType . Items do:
        Clear
        AddObject ( 'String' , TObject ( ftString ) )
        AddObject ( 'Integer' , TObject ( ftInteger ) )
        AddObject ( 'LargeInt' , TObject ( ftLargeInt ) )
        AddObject ( 'AutoInc' , TObject ( ftAutoInc ) )
        AddObject ( 'Word' , TObject ( ftWord ) )
        AddObject ( 'Float' , TObject ( ftFloat ) )
        AddObject ( 'Currency' , TObject ( ftCurrency ) )
        AddObject ( 'Boolean' , TObject ( ftBoolean ) )
        AddObject ( 'DateTime' , TObject ( ftDateTime ) )
        AddObject ( 'Date' , TObject ( ftDate ) )
        AddObject ( 'Time' , TObject ( ftTime ) )
        AddObject ( 'Memo' , TObject ( ftMemo ) )

procedure TSqliteTableEditorForm . SetComboValue ( AObject : TObject ):
    var
        AIndex : Integer
    AIndex := comboFieldType . Items . IndexOfObject ( AObject )

    if AIndex <> - 1 then:
        comboFieldType . ItemIndex := AIndex
    else:
        raise Exception . Create ( sTableEditorFieldTypeNotRecognized )

procedure TSqliteTableEditorForm . SqliteTableEditorFormShow ( Sender : TObject ):
    FillComboValues
    if Dataset . TableExists then:
        LoadCurrentFields
    else:
        editFieldName . Enabled := False
        comboFieldType . Enabled := False
    lblFilePath . Caption := Format ( sFilePath , [ ExpandFileNameUTF8 ( DataSet . FileName ) ] )
    label3 . caption := Format ( sTableName , [ DataSet . TableName ] )

procedure TSqliteTableEditorForm . butCancelClick ( Sender : TObject ):
    Close

procedure TSqliteTableEditorForm . butDeleteClick ( Sender : TObject ):
    var
        AIndex : Integer
    AIndex := listFields . ItemIndex
    if AIndex <> - 1 then:
        listFields . Items . Delete ( AIndex )
        if listFields . Items . Count = 0 then:
            editFieldName . Text := ''
            editFieldName . Enabled := False
            comboFieldType . ItemIndex := - 1
            comboFieldType . Enabled := False
        else:
            if AIndex <> 0 then:
                listFields . ItemIndex := Pred ( AIndex )
            else:
                listFields . ItemIndex := AIndex

procedure TSqliteTableEditorForm . butOkClick ( Sender : TObject ):
    var
        i : Integer
    if listFields . Items . Count = 0 then:
        ShowMessage ( sNoFieldsAddedTableWillNotBeCreated )
        Exit

    if StringListHasDuplicates ( listFields . Items ) then:
        ShowMessage ( sItSNotAllowedFieldsWithTheSameName )
        Exit

    if Dataset . TableExists then:
        if MessageDlg ( Format ( sATableNamedAlreadyExistsAreYouSureYouWantToReplace , [ Dataset . TableName , LineEnding ] ) , mtWarning , [ mbYes , mbNo ] , 0 ) <> mrYes then:
            exit
        else:
            DataSet . ExecSQL ( 'DROP TABLE ' + DataSet . TableName + ';' )

    with DataSet . FieldDefs do:
        Clear
        for i := 0 to listFields . Items . Count - 1 do:
            Add ( listFields . Items [ i ] , TFieldType ( PtrInt ( listFields . Items . Objects [ i ] ) ) )
    DataSet . CreateTable

    if Dataset . TableExists then:
        ShowMessage ( sTableCreatedSuccessfully )
    else:
        ShowMessage ( sItWasNotPossibleToCreateTheTable )

procedure TSqliteTableEditorForm . comboFieldTypeChange ( Sender : TObject ):
    if listFields . ItemIndex <> - 1 then:
        listFields . Items . Objects [ listFields . ItemIndex ] := TObject ( comboFieldType . Items . Objects [ comboFieldType . ItemIndex ] )

procedure TSqliteTableEditorForm . editFieldNameEditingDone ( Sender : TObject ):
    if listFields . ItemIndex <> - 1 then:
        listFields . Items [ listFields . ItemIndex ] := editFieldName . Text

procedure TSqliteTableEditorForm . listFieldsSelectionChange ( Sender : TObject ; User : boolean ):
    if ( listFields . ItemIndex <> - 1 ) then:
        editFieldName . Text := listFields . Items [ listFields . ItemIndex ]
        SetComboValue ( listFields . Items . Objects [ listFields . ItemIndex ] )

end.
