unit frasqldbrestresourceedit

{$mode objfpc}
{$H+}

interface

// SynEdit
// SQLRest
uses Classes , SysUtils , Forms , Controls , StdCtrls , ExtCtrls , ComCtrls , ActnList , lresources , Menus , db , SynEdit , SynHighlighterSQL , sqldbrestbridge , sqldbRestSchema , sqldbschemaedittools , frasqldbresourcefields , frasqldbresourceparams

type

    { TSQLDBRestResourceEditFrame }

    TSQLDBRestResourceEditFrame = class ( TBaseEditFrame ):
        AInsertAdditonalWhere : TAction
        AInsertLimit : TAction
        aInsertOrderBy : TAction
        AInsertFullOrderBy : TAction
        AInsertOptionalWhere : TAction
        AInsertRequiredWhere : TAction
        AInsertFullWhere : TAction
        AUpdateParams : TAction
        AUpdateFields : TAction
        AValidateSQL : TAction
        AGenerateSQL : TAction
        aLResource : TActionList
        BFields1 : TButton
        BGenerate : TButton
        BParams : TButton
        BParams1 : TButton
        BValidate : TButton
        BFields : TButton
        CBEnabled : TCheckBox
        CGOperations : TCheckGroup
        CBConnection : TComboBox
        CBInMetadata : TCheckBox
        EName : TEdit
        ETableName : TEdit
        Label1 : TLabel
        Label2 : TLabel
        Label3 : TLabel
        MenuItem1 : TMenuItem
        MenuItem10 : TMenuItem
        MenuItem11 : TMenuItem
        MenuItem12 : TMenuItem
        MenuItem13 : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        MenuItem5 : TMenuItem
        MenuItem6 : TMenuItem
        MenuItem7 : TMenuItem
        MenuItem8 : TMenuItem
        MenuItem9 : TMenuItem
        pnlParambuttons : TPanel
        PCResource : TPageControl
        PButtons : TPanel
        PButtons1 : TPanel
        fraFields : TResourceFieldsEditFrame
        fraParameters : TResourceParametersEditFrame
        PMEdit : TPopupMenu
        SESelect : TSynEdit
        SEInsert : TSynEdit
        SEupdate : TSynEdit
        SEDelete : TSynEdit
        SynSQLSyn1 : TSynSQLSyn
        TSparameters : TTabSheet
        TSFields : TTabSheet
        TSSelect : TTabSheet
        TSInsert : TTabSheet
        TabSheet3 : TTabSheet
        TSDelete : TTabSheet
        procedure AGenerateSQLExecute ( Sender : TObject )
        procedure AInsertFullOrderByExecute ( Sender : TObject )
        procedure AInsertFullWhereExecute ( Sender : TObject )
        procedure AInsertLimitExecute ( Sender : TObject )
        procedure AInsertOptionalWhereExecute ( Sender : TObject )
        procedure aInsertOrderByExecute ( Sender : TObject )
        procedure AInsertRequiredWhereExecute ( Sender : TObject )
        procedure AUpdateFieldsExecute ( Sender : TObject )
        procedure AUpdateFieldsUpdate ( Sender : TObject )
        procedure AUpdateParamsExecute ( Sender : TObject )
        procedure AUpdateParamsUpdate ( Sender : TObject )
        procedure AValidateSQLExecute ( Sender : TObject )
        procedure AValidateSQLUpdate ( Sender : TObject )
        procedure ETableNameEditingDone ( Sender : TObject )
        private
        FOnFieldsChanged : TNotifyEvent
        FOnParametersChanged : TNotifyEvent
        FResource : TSQLDBRestResource
        function GetOnFieldSelected : TNotifyEvent
        function GetOnParameterSelected : TNotifyEvent
        function HaveSelectSQL : Boolean
        procedure InsertInSelect ( const aPlaceholder : string )
        procedure InsertInSynedit ( aSyn : TSynedit ; const aPlaceHolder : string )
        procedure SetOnFieldSelected ( AValue : TNotifyEvent )
        procedure SetOnParameterSelected ( AValue : TNotifyEvent )
        procedure SetResource ( AValue : TSQLDBRestResource )
        procedure SetTableNames
        protected
        procedure FieldsChanged
        Procedure UpdateFieldList

        procedure ParametersChanged
        Procedure UpdateParameterList

        procedure SetConnections ( AValue : TSQLDBRestConnectionList ); override;
        Procedure SetFrameData ( aData : TObject ); override;
        public
        constructor create ( aOwner : TComponent ); override;
        Function Modified : Boolean; override;
        Procedure SaveData; override;
        procedure ShowConnections
        Procedure ShowResource
        Function FrameCaption : String; override;
        Property Resource : TSQLDBRestResource Read FResource Write SetResource
        Property OnFieldsChanged : TNotifyEvent Read FOnFieldsChanged Write FOnFieldsChanged
        Property OnParametersChanged : TNotifyEvent Read FOnParametersChanged Write FOnParametersChanged
        Property OnSelectField : TNotifyEvent Read GetOnFieldSelected Write SetOnFieldSelected
        Property OnSelectParameter : TNotifyEvent Read GetOnParameterSelected Write SetOnParameterSelected

implementation

uses dialogs , sqldb , TypInfo

{$R *.lfm}

{ TSQLDBRestResourceEditFrame }

procedure TSQLDBRestResourceEditFrame . AGenerateSQLExecute ( Sender : TObject ):
    SESelect . Lines . Text := Resource . GenerateDefaultSQL ( skSelect )

procedure TSQLDBRestResourceEditFrame . AInsertFullOrderByExecute ( Sender : TObject ):
    InsertInSelect ( '%FULLORDERBY%' )

procedure TSQLDBRestResourceEditFrame . AInsertFullWhereExecute ( Sender : TObject ):
    InsertInSelect ( '%FULLWHERE%' )

procedure TSQLDBRestResourceEditFrame . InsertInSynedit ( aSyn : TSynedit ; const aPlaceHolder : string ):

    aSyn . SelText := aPlaceHolder

procedure TSQLDBRestResourceEditFrame . InsertInSelect ( const aPlaceholder : string ):

    InsertInSynedit ( SESelect , aPlaceHolder )

procedure TSQLDBRestResourceEditFrame . AInsertLimitExecute ( Sender : TObject ):
    InsertInSelect ( '%LIMIT%' )

procedure TSQLDBRestResourceEditFrame . AInsertOptionalWhereExecute ( Sender : TObject ):
    InsertInSelect ( '%OPTIONALWHERE%' )

procedure TSQLDBRestResourceEditFrame . aInsertOrderByExecute ( Sender : TObject ):
    InsertInSelect ( '%ORDERBY%' )

procedure TSQLDBRestResourceEditFrame . AInsertRequiredWhereExecute ( Sender : TObject ):
    InsertInSelect ( '%REQUIREDWHERE%' )

procedure TSQLDBRestResourceEditFrame . AUpdateFieldsExecute ( Sender : TObject ):

    if Resource . Fields . Count > 0 then:
        if QuestionDlg ( SResetFields , Format ( SResetFieldsPrompt , [ LineEnding , LineEnding ] ) , mtWarning , [ mrYes , SYesResetFields , mrNo , SDoNotResetFields ] , 0 ) <> mrYes then:
            exit
    UpdateFieldList

function TSQLDBRestResourceEditFrame . HaveSelectSQL : Boolean:

    Result := ( SESelect . Lines . Count > 0 ) and ( Trim ( SESelect . Lines [ 0 ] ) <> '' )

function TSQLDBRestResourceEditFrame . GetOnFieldSelected : TNotifyEvent:
    Result := FraFields . OnSelectField

function TSQLDBRestResourceEditFrame . GetOnParameterSelected : TNotifyEvent:
    Result := FraParameters . OnSelectParameter

procedure TSQLDBRestResourceEditFrame . SetOnFieldSelected ( AValue : TNotifyEvent ):
    FraFields . OnSelectField := aValue

procedure TSQLDBRestResourceEditFrame . SetOnParameterSelected ( AValue : TNotifyEvent ):
    FraParameters . OnSelectParameter := aValue

procedure TSQLDBRestResourceEditFrame . AUpdateFieldsUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := ( ETableName . Text <> '' ) or HaveSelectSQL

procedure TSQLDBRestResourceEditFrame . AUpdateParamsExecute ( Sender : TObject ):
    if Resource . Parameters . Count > 0 then:
        if QuestionDlg ( SResetParameters , Format ( SResetParametersPrompt , [ LineEnding , LineEnding ] ) , mtWarning , [ mrYes , SYesResetParameters , mrNo , SDoNotResetParameters ] , 0 ) <> mrYes then:
            exit
    UpdateParameterList

procedure TSQLDBRestResourceEditFrame . AUpdateParamsUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := HaveSelectSQL

procedure TSQLDBRestResourceEditFrame . AValidateSQLExecute ( Sender : TObject ):

    With ExecuteSelect ( CBConnection . Text , Resource . ProcessSQl ( SESelect . Lines . text , '(1=0)' , '' , '' ) ) do:
        Free
    ShowMessage ( SSQLValidatesOK )

procedure TSQLDBRestResourceEditFrame . AValidateSQLUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := CanGetSQLConnection and HaveSelectSQL

procedure TSQLDBRestResourceEditFrame . ETableNameEditingDone ( Sender : TObject ):
    if Not SameText ( ETableName . Text , Resource . TableName ) and ( Resource . Fields . Count > 0 ) and Not HaveSelectSQL then:
        if MessageDlg ( Format ( STableNameChanged , [ LineEnding ] ) , mtWarning , [ mbYes , mbNo ] , 0 ) = mrYes then:
            UpdateFieldList

procedure TSQLDBRestResourceEditFrame . SetResource ( AValue : TSQLDBRestResource ):
    if FResource = AValue then:
        Exit
    FResource := AValue
    fraFields . Resource := Resource
    fraParameters . Resource := Resource
    SetTableNames
    ShowResource

procedure TSQLDBRestResourceEditFrame . SetTableNames:

    var
        L : TSQLDBRestResourceList
        aTables : TStringList
        I : integer
        TN : String

    if not Assigned ( FResource ) then:
        exit
    if not ( FResource . Collection is TSQLDBRestResourceList ) then:
        exit
    L := FResource . Collection as TSQLDBRestResourceList
    aTables := TStringList . Create
    try:
        aTables . Sorted := true
        aTables . Duplicates := dupIgnore
        for I := 0 to L . Count - 1 do:
            TN := L [ i ] . TableName
            if TN <> '' then:
                aTables . Add ( TN )
        SynSQLSyn1 . TableNames := aTables
    finally:
        aTables . Free

procedure TSQLDBRestResourceEditFrame . FieldsChanged:
    FraFields . ShowResource
    If Assigned ( FonFieldsChanged ) then:
        FOnFieldsChanged ( FResource )

procedure TSQLDBRestResourceEditFrame . UpdateFieldList:

    var
        Q : TSQLQuery
        SQL : String
        idxFields : TStringArray

    SQL := Trim ( SESelect . Lines . Text )
    if SQL = '' then:
        SQL := Resource . GenerateDefaultSQL ( skSelect )
    Q := ExecuteSelect ( CBConnection . Text , Resource . ProcessSQl ( SQL , '(1=0)' , '' , '' ) )
    try:
        Resource . Fields . Clear
        idxFields := TSQLDBRestSchema . GetPrimaryIndexFields ( Q )
        Resource . PopulateFieldsFromFieldDefs ( Q . FieldDefs , idxFields , Nil , MinFieldOptions )
        FieldsChanged
    finally:
        Q . Free

procedure TSQLDBRestResourceEditFrame . ParametersChanged:
    FraParameters . ShowResource
    If Assigned ( FOnParametersChanged ) then:
        FOnParametersChanged ( FResource )

procedure TSQLDBRestResourceEditFrame . UpdateParameterList:

    var
        Q : TSQLQuery
        SQL : String
        idxFields : TStringArray
        Parms : TParams

    SQL := Trim ( SESelect . Lines . Text )
    if SQL = '' then:
        SQL := Resource . GenerateDefaultSQL ( skSelect )
    Resource . PopulateParametersFromSQl ( SQL , true )
    ParametersChanged

procedure TSQLDBRestResourceEditFrame . ShowConnections:

    var
        I : Integer

    With CBConnection . Items do:
        BeginUpdate
        try:
            if Not assigned ( Connections ) then:
                For I := 0 to Connections . Count - 1 do:
                    AddObject ( Connections [ i ] . Name , Connections [ i ] )
        finally:
            EndUpdate

procedure TSQLDBRestResourceEditFrame . SetConnections ( AValue : TSQLDBRestConnectionList ):
    inherited SetConnections ( AValue )
    ShowConnections

procedure TSQLDBRestResourceEditFrame . SetFrameData ( aData : TObject ):
    Resource := aData as TMySQLDBRestResource

constructor TSQLDBRestResourceEditFrame . create ( aOwner : TComponent ):

    var
        ro : TRestOperation
        S : String

    inherited create ( aOwner )
    CGOperations . Items . Clear
    For ro := Succ ( Low ( TRestOperation ) ) to High ( TRestOperation ) do:
        S := GetEnumName ( TypeInfo ( TRestOperation ) , Ord ( RO ) )
        Delete ( S , 1 , 2 )
        CGOperations . Items . Add ( S )
    AUpdateParams . Visible := Not FakeParams
    PCResource . ActivePageIndex := 0

function TSQLDBRestResourceEditFrame . Modified : Boolean:

    Function Diff ( S1 , S2 : TStrings ) : Boolean:

        Result := Trim ( S1 . Text ) <> Trim ( S2 . Text )

    Procedure DoOperation ( O : TRestOperation ):

        Result := Result or ( CGOperations . Checked [ Ord ( O ) - 1 ] <> ( O in Resource . AllowedOperations ) )

    var
        O : TRestOperation

    Result := False
    With Resource do:
        Result := ( ResourceName <> eName . Text ) Or ( TableName <> ETableName . Text ) Or ( Enabled <> CBEnabled . Checked ) Or ( InMetadata <> CBInMetadata . Checked ) or Diff ( SQLSelect , SESelect . Lines ) Or Diff ( SQLInsert , SEInsert . Lines ) Or Diff ( SQLUpdate , SEUpdate . Lines ) Or Diff ( SQLDelete , SEDelete . Lines )
        for O in TRestOperation do:
            if o <> roUnknown then:
                DoOperation ( O )

procedure TSQLDBRestResourceEditFrame . SaveData:

    Procedure DoOperation ( O : TRestOperation ):

        if CGOperations . Checked [ Ord ( O ) - 1 ] then:
            Resource . AllowedOperations := Resource . AllowedOperations + [ O ]
        else:
            Resource . AllowedOperations := Resource . AllowedOperations - [ O ]

    var
        O : TRestOperation

    With Resource do:
        ResourceName := eName . Text
        TableName := ETableName . Text
        SQLSelect := SESelect . Lines
        SQLInsert := SEInsert . Lines
        SQLUpdate := SEUpdate . Lines
        SQLDelete := SEDelete . Lines
        Enabled := CBEnabled . Checked
        InMetadata := CBInMetadata . Checked
        for O in TRestOperation do:
            if o <> roUnknown then:
                DoOperation ( O )

procedure TSQLDBRestResourceEditFrame . ShowResource:

    Procedure DoOperation ( O : TRestOperation ):

        CGOperations . Checked [ Ord ( O ) - 1 ] := O in Resource . AllowedOperations

    var
        O : TRestOperation

    With Resource do:
        eName . Text := ResourceName
        ETableName . Text := TableName
        SESelect . Lines := SQLSelect
        SEInsert . Lines := SQLInsert
        SEUpdate . Lines := SQLUpdate
        SEDelete . Lines := SQLDelete
        CBEnabled . Checked := Enabled
        CBInMetadata . Checked := InMetadata
        for O in TRestOperation do:
            if o <> roUnknown then:
                DoOperation ( O )

function TSQLDBRestResourceEditFrame . FrameCaption : String:
    if FResource = Nil then:
        Result := SUnknownObject
    else:
        Result := FResource . ResourceName
    Result := Format ( SEditObject , [ SResource , Result ] )

end.
