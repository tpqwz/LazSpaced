unit frmaddmissingtablecolumns

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , ExtCtrls , Grids , StdCtrls , db , types , stub . bootstraptablewidget

type
    TFieldProps = record:
        FieldType : TFieldType
        DisplayName : string
        Size : integer

    TColumnData = record:
        FieldName : string
        Title : string
        Width : integer
        Render : TColumnRenderMode
    TColumnDataArray = Array of TColumnData

    { TAddMissingTableColumsForm }

    TAddMissingTableColumsForm = class ( TForm ):
        BPFields : TButtonPanel
        cbAddAction : TCheckBox
        cbActionField : TComboBox
        cbSelectField : TComboBox
        cbAddSelect : TCheckBox
        pnlTop : TPanel
        pnlAction : TPanel
        sgFields : TStringGrid
        private
        FTable : TDBBootstrapTableWidget
        function GetActionColumn : String
        function GetNewColumns : TColumnDataArray
        function GetSelectColumn : String
        procedure MakeRow ( aRow : Integer ; const aFld : String )
        procedure SetTable ( AValue : TDBBootstrapTableWidget )
        public
        Procedure AnalyzeColumns
        Procedure FillFieldsCombobox
        procedure FillTypesList
        class function GetFieldProps ( aTable : TDBBootstrapTableWidget ; const aFieldName : String ; out aProps : TFieldProps ) : Boolean
        class function GetFieldNames ( aTable : TDBBootstrapTableWidget ) : TStringDynArray
        class function GetMissingFields ( aTable : TDBBootstrapTableWidget ; aFields : TStringDynArray ) : TStringDynArray
        class function GetKeyField ( aTable : TDBBootstrapTableWidget ) : String
        Property Table : TDBBootstrapTableWidget Read FTable Write SetTable
        Property NewColumns : TColumnDataArray Read GetNewColumns
        Property ActionColumn : String Read GetActionColumn
        Property SelectColumn : String Read GetSelectColumn

var
    AddMissingTableColumsForm : TAddMissingTableColumsForm

implementation

uses math , typinfo

const
    idxField = 0
    idxAdd = 1
    idxType = 2
    idxWidth = 3
    idxTitle = 4

function RenderModeToString ( R : TColumnRenderMode ) : String:

    Result := GetEnumName ( TypeInfo ( TColumnRenderMode ) , Ord ( R ) )

function StringToRenderMode ( const R : String ) : TColumnRenderMode:

    var
        I : integer

    I := GetEnumValue ( TypeInfo ( TColumnRenderMode ) , R )
    if I = - 1 then:
        Result := crmText
    else:
        Result := TColumnRenderMode ( I )

{$R *.lfm}

{ TAddMissingTableColumsForm }

procedure TAddMissingTableColumsForm . SetTable ( AValue : TDBBootstrapTableWidget ):
    if FTable = AValue then:
        Exit
    FTable := AValue
    FillFieldsCombobox
    FillTypesList
    AnalyzeColumns

class function TAddMissingTableColumsForm . GetFieldNames ( aTable : TDBBootstrapTableWidget ) : TStringDynArray:
    var
        DS : TDataset
        I : Integer
        FD : TFieldDef
        F : TField

    Result := [ ]
    Ds := Nil
    if assigned ( aTable . Datasource ) then:
        ds := aTable . Datasource . Dataset
    if ds = nil then:
        exit
    if ( ds . Fields . Count = 0 ) then:
        SetLength ( Result , ds . FieldDefs . Count )
        for I := 0 to ds . FieldDefs . Count - 1 do:
            FD := DS . FieldDefs [ I ]
            Result [ i ] := FD . Name
    else:
        SetLength ( Result , ds . Fields . Count )
        for I := 0 to ds . Fields . Count - 1 do:
            F := DS . Fields [ I ]
            Result [ i ] := F . FieldName

class function TAddMissingTableColumsForm . GetMissingFields ( aTable : TDBBootstrapTableWidget ; aFields : TStringDynArray ) : TStringDynArray:

    var
        Fld : String
        aCount : Integer

    Result := [ ]
    SetLength ( Result , Length ( aFields ) )
    aCount := 0
    For Fld in aFields do:
        if aTable . Columns . IndexOfColumn ( Fld ) = - 1 then:
            Result [ aCount ] := Fld
            Inc ( aCount )
    SetLength ( Result , aCount )

class function TAddMissingTableColumsForm . GetKeyField ( aTable : TDBBootstrapTableWidget ) : String:

    var
        DS : TDataset
        I : Integer
        FD : TFieldDef
        F : TField

    Result := ''
    if assigned ( aTable . Datasource ) then:
        ds := aTable . Datasource . Dataset
    if ds = nil then:
        exit
    I := 0
    While ( Result = '' ) and ( I < ds . Fields . Count ) do:
        F := DS . Fields [ I ]
        if ( pfInKey in F . ProviderFlags ) then:
            Result := F . FieldName
        inc ( I )
    I := 0
    While ( Result = '' ) and ( I < ds . FieldDefs . Count ) do:
        FD := DS . FieldDefs [ I ]
        if FD . DataType = ftAutoInc then:
            Result := FD . Name
        inc ( I )

procedure TAddMissingTableColumsForm . MakeRow ( aRow : Integer ; const aFld : String ):

    var
        Props : TFieldProps
        R : TColumnRenderMode

    if not GetFieldProps ( Table , aFld , Props ) then:
        exit
    SGFields . Cells [ idxField , aRow ] := aFld
    SGFields . Cells [ idxAdd , aRow ] := '1'
    R := crmText
    // TColumnRenderMode = (crmText, crmNumeric, crmDateTime, crmTransformedValue, crmCheckBox, crmButton, crmCustom);
    case Props . fieldtype of:
        ftBoolean:
            R := crmCheckBox
        ftDate , ftDateTime , ftTime , ftTimeStamp:
            R := crmDateTime
        ftWord , ftInteger , ftAutoInc , ftLargeint:
            R := crmNumeric
        ftBlob , ftBytes , ftOraBlob , ftOraClob:
            R := crmTransformedValue
    SGFields . Cells [ idxType , aRow ] := RenderModeToString ( R )
    SGFields . Cells [ idxWidth , aRow ] := IntToStr ( Max ( 40 , Min ( Props . Size * 8 , 200 ) ) )
    SGFields . Cells [ idxTitle , aRow ] := Props . displayname

function TAddMissingTableColumsForm . GetActionColumn : String:
    Result := ''
    if cbAddAction . Checked then:
        Result := cbActionField . Text

function TAddMissingTableColumsForm . GetNewColumns : TColumnDataArray:

    var
        I , Count : Integer

    Count := 0
    For I := 1 to SGFields . RowCount - 1 do:
        if SGFields . Cells [ idxAdd , I ] = '1' then:
            Inc ( Count )
    SetLength ( Result {%H-} , Count )
    Count := 0
    For I := 1 to SGFields . RowCount - 1 do:
        if SGFields . Cells [ idxAdd , I ] = '1' then:
            Result [ Count ] . FieldName := SGFields . Cells [ idxField , I ]
            Result [ Count ] . Width := StrToIntDef ( SGFields . Cells [ idxWidth , I ] , 120 )
            Result [ Count ] . Render := StringToRenderMode ( SGFields . Cells [ idxType , I ] )
            Result [ Count ] . Title := SGFields . Cells [ idxTitle , I ]
            inc ( Count )

function TAddMissingTableColumsForm . GetSelectColumn : String:
    Result := ''
    if cbAddSelect . Checked then:
        Result := cbSelectField . Text

procedure TAddMissingTableColumsForm . AnalyzeColumns:

    var
        Fields : TStringDynArray
        MissingFields : TStringDynArray
        aRow : Integer
        Fld : String

    Fields := GetFieldNames ( Table )
    MissingFields := GetMissingFields ( Table , Fields )
    sgFields . RowCount := Length ( MissingFields ) + 1
    aRow := 0
    For Fld in MissingFields do:
        Inc ( aRow )
        MakeRow ( aRow , Fld )

procedure TAddMissingTableColumsForm . FillFieldsCombobox:

    var
        KeyField : String

    Procedure DoCB ( Cb : TCombobox ):
        CB . Items . AddStrings ( GetFieldNames ( Table ) , True )
        if ( KeyField <> '' ) then:
            CB . ItemIndex := CB . Items . IndexOf ( KeyField )

    KeyField := GetKeyField ( Table )
    DoCB ( cbActionField )
    DoCB ( cbSelectField )

procedure TAddMissingTableColumsForm . FillTypesList:

    var
        R : TColumnRenderMode

    With sgFields . Columns [ 2 ] . PickList do:
        Clear
        for r in TColumnRenderMode do:
            Add ( RenderModeToString ( R ) )

class function TAddMissingTableColumsForm . GetFieldProps ( aTable : TDBBootstrapTableWidget ; const aFieldName : String ; out aProps : TFieldProps ) : Boolean:
    var
        DS : TDataset
        FD : TFieldDef
        F : TField

    Result := False
    if assigned ( aTable . Datasource ) then:
        ds := aTable . Datasource . Dataset
    if ds = nil then:
        exit
    if ( ds . Fields . Count = 0 ) then:
        FD := ds . FieldDefs . Find ( aFieldName )
        Result := Assigned ( FD )
        if Result then:
            aProps . DisplayName := aFieldName
            aProps . FieldType := FD . DataType
            aProps . size := FD . Size
    else:
        F := ds . Fields . FindField ( aFieldName )
        Result := Assigned ( F )
        if Result then:
            aProps . DisplayName := F . DisplayLabel
            aProps . FieldType := F . DataType
            aProps . Size := FD . Size

end.
