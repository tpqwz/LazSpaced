unit fraconnection

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB , Forms , Graphics , Controls , ComCtrls , ExtCtrls , fpdatadict , fraquery , dmImages

type

    { TConnectionFrame }

    TConnectionFrame = class ( TFrame ):
        FTV : TTreeView
        FSplit : TSplitter
        FPC : TPageControl
        FTSQuery : TTabSheet
        FTSDisplay : TTabSheet
        FDisplay : TPanel
        procedure DoSelectNode ( Sender : TObject )
        procedure DoTabChange ( Sender : TObject )
        private
        FDescription : String
        FEngine : TFPDDEngine
        FQueryPanel : TQueryFrame
        procedure AddPair ( LV : TListView ; Const AName , AValue : String )
        procedure ClearDisplay
        function GetCurrentObjectType : TObjectType
        function NewNode ( TV : TTreeView ; ParentNode : TTreeNode ; ACaption : String ; AImageIndex : Integer ) : TTreeNode
        procedure SelectConnection
        procedure SelectField ( TableName , FieldName : String )
        procedure SelectFields ( TableName : String )
        procedure SelectIndexes ( TableName : String )
        procedure SelectTable ( TableName : String )
        procedure SelectTables
        procedure SetDescription ( const AValue : String )
        procedure SetEngine ( const AValue : TFPDDEngine )
        procedure ShowDatabase
        procedure ShowFields ( ATableName : String ; ATV : TTreeView ; ParentNode : TTreeNode )
        procedure ShowFields ( ATableName : String ; ALV : TListView )
        procedure ShowIndexes ( ATableName : String ; ATV : TTreeView ; ParentNode : TTreeNode )
        procedure ShowIndexes ( ATableName : String ; ALV : TListView )
        procedure ShowTableData ( ATableName : String )
        procedure ShowTables ( ATV : TTreeView ; ParentNode : TTreeNode ; AddSubNodes : Boolean = False )
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        Procedure Connect ( Connectstring : String )
        Procedure DisConnect
        Function CanCreateCode : Boolean
        Function CanCreateSQL : Boolean
        Procedure CreateCode
        Procedure CreateSQL
        Property Engine : TFPDDEngine Read FEngine Write SetEngine
        Property ObjectType : TObjectType Read GetCurrentObjectType
        Property Description : String Read FDescription Write SetDescription

    { TConnectionEditor }

    TConnectionEditor = Class ( TTabSheet ):
        private
        FFrame : TConnectionFrame
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Property Frame : TConnectionFrame Read FFrame

implementation

{$r *.lfm}

uses typinfo , fradata , lazdatadeskstr , frmgeneratesql , sqltypes

{ TConnectionEditor }

constructor TConnectionEditor . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FFrame := TConnectionFrame . CReate ( Self )
    FFrame . Parent := Self
    FFrame . Align := alClient

destructor TConnectionEditor . Destroy:
    FreeAndNil ( FFrame )
    inherited Destroy

{ TConnectionFrame }

procedure TConnectionFrame . SetEngine ( const AValue : TFPDDEngine ):
    if FEngine = AValue then:
        exit
    If ( FEngine <> Nil ) then:
        FEngine . Disconnect
    FEngine := AValue
    FQuerypanel . Engine := AValue
    If ( FEngine <> Nil ) then:
        FEngine . FreeNotification ( Self )
        FTSQuery . TabVisible := ( ecRunquery in Fengine . EngineCapabilities )
    else:
        FTSQuery . TabVisible := False

constructor TConnectionFrame . Create ( AOwner : TComponent ):

    inherited Create ( AOwner )
    FTSDisplay . Caption := SSelectedObject
    FTSQuery . Caption := SQuery
    // Query panel
    FQueryPanel := TQueryFrame . Create ( Self )
    FQueryPanel . Name := 'FQueryPanel'
    FQueryPanel . Parent := FTSQuery
    FQueryPanel . Align := alClient
    FTV . Images := ImgDatamodule . AppImages

destructor TConnectionFrame . Destroy:
    If Assigned ( FEngine ) then:
        FEngine . Disconnect
    inherited Destroy

procedure TConnectionFrame . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    If ( Operation = opRemove ) and ( AComponent = FEngine ) then:
        FEngine := Nil

procedure TConnectionFrame . Connect ( Connectstring : String ):
    If FEngine . Connect ( ConnectString ) then:
        ShowDatabase

procedure TConnectionFrame . DisConnect:
    If Assigned ( FEngine ) then:
        FEngine . Disconnect

function TConnectionFrame . CanCreateCode : Boolean:

    var
        C : TControl

    C := Nil
    Result := False
    If FPC . ActivePage = FTSQuery then:
        Result := Assigned ( FQueryPanel . Dataset ) and FQueryPanel . Dataset . Active
    else if FPC . ActivePage = FTSDisplay then:
        if FDisplay . ControlCount > 0 then:
            C := FDisplay . Controls [ 0 ]
        If Not ( C is TDataFrame ) then:
            C := Nil
        Result := Assigned ( C )

function TConnectionFrame . CanCreateSQL : Boolean:
    Result := ( ObjectType in [ otTable , otFields , otField , otTableData , otIndexDefs ] )

procedure TConnectionFrame . CreateSQL:

    var
        N , PN , PPN : TTreeNode
        TN : String
        TS : TDDTableDefs
        L : TStringList
    N := FTV . Selected
    If N = Nil then:
        exit
    If Assigned ( N . Parent ) then:
        PN := N . Parent
        If Assigned ( PN ) then:
            PPN := PN . Parent
    Case ObjectType of:
        otTable:
            TN := N . Text
        otFields , otTableData , otIndexDefs:
            TN := PN . Text
        otField:
            TN := PPN . Text
    TS := TDDTableDefs . Create ( TDDTableDef )
    try:
        L := TStringList . Create
        try:
            L . Add ( TN )
            FEngine . ImportTables ( TS , L , True )
        finally:
            L . Free
        TGenerateSQLForm . GenerateSQLDialog ( TS , TN , False )
    finally:
        TS . Free

procedure TConnectionFrame . CreateCode:

    var
        C : TControl

    C := Nil
    If FPC . ActivePage = FTSQuery then:
        FQueryPanel . CreateCode
    else if FPC . ActivePage = FTSDisplay then:
        if FDisplay . ControlCount > 0 then:
            C := FDisplay . Controls [ 0 ]
        If ( C is TDataFrame ) then:
            TDataFrame ( C ) . CreateCode

function TConnectionFrame . NewNode ( TV : TTreeView ; ParentNode : TTreeNode ; ACaption : String ; AImageIndex : Integer ) : TTreeNode:
    Result := TV . Items . AddChild ( ParentNode , ACaption )
    If AImageIndex >= 0 then:
        Result . ImageIndex := AImageIndex
        Result . SelectedIndex := Result . ImageIndex

procedure TConnectionFrame . ShowDatabase:

    var
        S : String
        FConnNode : TTreeNode
        TablesNode : TTreeNode

    FTV . Items . BeginUpdate
    try:
        FTV . Items . Clear
        If Assigned ( FEngine ) then:
            S := FDescription
            If ( S = '' ) then:
                S := SNodeDatabase
            FConnNode := NewNode ( FTV , Nil , S , iiConnection )
            TablesNode := NewNode ( FTV , FConnNode , SNodeTables , iiTables )
            ShowTables ( FTV , TablesNode , True )
            FConnNode . Expand ( False )
            TablesNode . Expand ( False )
            FTV . Selected := FConnNode
    finally:
        FTV . Items . EndUpdate

function CompareSqlIdentifier ( Item1 , Item2 : TCollectionItem ) : Integer:
    var
        o1 , o2 : TSqlObjectIdenfier
    o1 := Item1 as TSqlObjectIdenfier
    o2 := Item2 as TSqlObjectIdenfier
    Result := CompareStr ( o1 . SchemaName , o2 . SchemaName )

    if Result = 0 then:
        Result := CompareStr ( o1 . ObjectName , o2 . ObjectName )

procedure TConnectionFrame . ShowTables ( ATV : TTreeView ; ParentNode : TTreeNode ; AddSubNodes : Boolean = False ):

    var
        L : TSqlObjectIdentifierList
        I : Integer
        N : TTreeNode
        S : String

    L := TSqlObjectIdentifierList . Create ( TSqlObjectIdenfier )
    try:
        FEngine . GetObjectList ( stTables , L )
        L . Sort ( @ CompareSqlIdentifier )
        For I := 0 to L . Count - 1 do:
            S := L [ i ] . ObjectName
            If L [ i ] . SchemaName <> '' then:
                S := L [ i ] . SchemaName + '.' + S
            N := NewNode ( ATV , ParentNode , S , iiTable )
            If AddSubNodes then:
                NewNode ( ATV , N , SNodeFields , iiFields )
                If ( ecTableIndexes in FEngine . EngineCapabilities ) then:
                    NewNode ( ATV , N , SNodeIndexes , iiIndexes )
                If ( ecViewTable in FEngine . EngineCapabilities ) then:
                    NewNode ( ATV , N , SNodeTabledata , iiTableData )
    finally:
        L . Free

procedure TConnectionFrame . DoSelectNode ( Sender : TObject ):

    var
        N , PN , PPN : TTreeNode

    N := FTV . Selected
    If N = Nil then:
        exit
    If Assigned ( N . Parent ) then:
        PN := N . Parent
        If Assigned ( PN ) then:
            PPN := PN . Parent
    Case ObjectType of:
        otUnknown:;
        otConnection:
            SelectConnection
        otTables:
            SelectTables
        otTable:
            SelectTable ( N . Text )
        otFields:
            If Assigned ( PN ) then:
                SelectFields ( PN . Text )
        otField:
            If Assigned ( PPN ) then:
                SelectField ( PPN . Text , N . Text )
        otTableData:
            If Assigned ( PN ) then:
                ShowTableData ( PN . Text )
        otIndexDefs:
            If Assigned ( PN ) then:
                SelectIndexes ( PN . Text )

procedure TConnectionFrame . DoTabChange ( Sender : TObject ):
    If FPC . ActivePage = FTSQuery then:
        FQueryPanel . ActivatePanel

procedure TConnectionFrame . ShowTableData ( ATableName : String ):

    var
        P : TDataFrame

    ClearDisplay
    P := TDataFrame . Create ( Self )
    P . DisplayMemoText := true
    // TODO: implement a global option?
    P . TableName := ATableName
    P . Parent := FDisplay
    P . Align := alClient
    P . Dataset := FEngine . ViewTable ( ATableName , Self )
    P . Dataset . Open

procedure TConnectionFrame . AddPair ( LV : TListView ; Const AName , AValue : String ):

    var
        LI : TListItem

    LI := LV . Items . Add
    LI . Caption := AName
    LI . SubItems . Add ( AValue )

procedure TConnectionFrame . SelectConnection:

    var
        LV : TListView
        LC : TListColumn
        L : TStringList
        N , V : String
        I : Integer

    ClearDisplay
    LV := TListView . Create ( Self )
    LV . ViewStyle := vsReport
    LV . ShowColumnHeaders := True
    LC := LV . Columns . Add
    LC . Caption := SParameter
    LC . Width := 100
    LC := LV . Columns . Add
    LC . Caption := SValue
    LC . Width := 300
    LV . Parent := FDisplay
    LV . Align := alClient
    LV . BeginUpdate
    try:
        AddPair ( LV , SDescription , FDescription )
        AddPair ( LV , SEngineType , FEngine . Description )
        L := TStringList . Create
        try:
            L . CommaText := FEngine . ConnectString
            For I := 0 to L . Count - 1 do:
                L . GetNameValue ( I , N , V )
                If ( CompareText ( N , 'Password' ) <> 0 ) then:
                    AddPair ( LV , N , V )
        finally:
            L . Free
    finally:
        LV . EndUpdate

procedure TConnectionFrame . ClearDisplay:

    With FDisplay do:
        While ( ControlCount > 0 ) do:
            Controls [ ControlCount - 1 ] . Free

procedure TConnectionFrame . SelectTables:

    var
        TV : TTreeView

    ClearDisplay
    TV := TTreeView . Create ( Self )
    TV . Parent := FDisplay
    TV . Align := alClient
    TV . HideSelection := false
    TV . Images := ImgDataModule . AppImages
    ShowTables ( TV , Nil )

procedure TConnectionFrame . SetDescription ( const AValue : String ):
    if FDescription = AValue then:
        exit
    FDescription := AValue
    Caption := AValue

procedure TConnectionFrame . SelectTable ( TableName : String ):

    var
        TV : TTreeView
        TN : TTreeNode
        N : TTreeNode

    ClearDisplay
    TV := TTreeView . Create ( Self )
    TV . Parent := FDisplay
    TV . Align := alClient
    TV . Images := ImgDatamodule . AppImages
    TV . HideSelection := false
    TN := NewNode ( TV , Nil , TableName , iiTable )
    N := NewNode ( TV , TN , SNodeFields , iiFields )
    ShowFields ( TableName , TV , N )
    N := NewNode ( TV , TN , SNodeIndexes , iiIndexes )
    ShowIndexes ( TableName , TV , N )
    TN . Expand ( True )

procedure TConnectionFrame . SelectIndexes ( TableName : String ):

    var
        LV : TListView
        LC : TListColumn

    ClearDisplay
    LV := TListView . Create ( Self )
    LV . ViewStyle := vsReport
    LV . ShowColumnHeaders := True
    LC := LV . Columns . Add
    LC . Caption := SColName
    LC . Width := 200
    LC := LV . Columns . Add
    LC . Caption := SColFields
    LC . Width := 80
    LC := LV . Columns . Add
    LC . Caption := SColOptions
    LC . Width := 160
    LV . Parent := FDisplay
    LV . Align := alClient
    LV . BeginUpdate
    try:
        ShowIndexes ( TableName , LV )
    finally:
        LV . EndUpdate

procedure TConnectionFrame . ShowIndexes ( ATableName : String ; ATV : TTreeView ; ParentNode : TTreeNode ):

    var
        L : TStringList
        ID : TDDIndexDefs
        D : TDDIndexDef
        NI : TTreeNode
        I : Integer

    L := TStringList . Create
    try:
        ID := TDDIndexDefs . Create ( ATableName )
        try:
            FEngine . GetTableIndexDefs ( ATableName , ID )
            For I := 0 to ID . Count - 1 do:
                L . AddObject ( ID [ I ] . IndexName , ID [ I ] )
            L . Sort
            For I := 0 to L . Count - 1 do:
                D := L . Objects [ I ] as TDDIndexDef
                NI := NewNode ( ATV , ParentNode , D . IndexName , iiIndex )
                NewNode ( ATV , NI , SNodeIndexFields + D . Fields , iiIndexFields )
                NewNode ( ATV , NI , SNodeIndexOptions + IndexOptionsToString ( D . Options ) , iiIndexOptions )
        finally:
            ID . Free
    finally:
        L . Free

procedure TConnectionFrame . ShowIndexes ( ATableName : String ; ALV : TListView ):

    var
        L : TStringList
        ID : TDDIndexDefs
        D : TDDIndexDef
        LI : TListItem
        I : Integer

    L := TStringList . Create
    try:
        ID := TDDIndexDefs . Create ( ATableName )
        try:
            FEngine . GetTableIndexDefs ( ATableName , ID )
            For I := 0 to ID . Count - 1 do:
                L . AddObject ( ID [ I ] . IndexName , ID [ I ] )
            L . Sort
            For I := 0 to L . Count - 1 do:
                D := L . Objects [ I ] as TDDIndexDef
                LI := ALV . Items . Add
                LI . Caption := D . IndexName
                LI . SubItems . Add ( D . Fields )
                LI . SubItems . Add ( IndexOptionsToString ( D . Options ) )
        finally:
            ID . Free
    finally:
        L . Free

procedure TConnectionFrame . ShowFields ( ATableName : String ; ATV : TTreeView ; ParentNode : TTreeNode ):

    var
        L : TStringList
        I : Integer
        TD : TDDTableDef
    L := TStringList . Create
    try:
        TD := TDDTableDef . Create ( Nil )
        try:
            TD . TableName := ATableName
            FEngine . ImportFields ( TD )
            For I := 0 to TD . Fields . Count - 1 do:
                L . Add ( TD . Fields [ I ] . FieldName )
        finally:
            TD . Free
        L . Sorted := True
        For I := 0 to L . Count - 1 do:
            NewNode ( ATV , ParentNode , L [ I ] , iiField )
    finally:
        L . Free

procedure TConnectionFrame . ShowFields ( ATableName : String ; ALV : TListView ):

    var
        L : TStringList
        I : Integer
        TD : TDDTableDef
        FD : TDDFieldDef
        LI : TListItem

    L := TStringList . Create
    try:
        TD := TDDTableDef . Create ( Nil )
        try:
            TD . TableName := ATableName
            FEngine . ImportFields ( TD )
            For I := 0 to TD . Fields . Count - 1 do:
                L . AddObject ( TD . Fields [ I ] . FieldName , TD . Fields [ I ] )
            L . Sorted := True
            For I := 0 to L . Count - 1 do:
                LI := ALV . Items . Add
                FD := L . Objects [ I ] as TDDFieldDef
                LI . Caption := FD . FieldName
                LI . SubItems . Add ( GetEnumName ( TypeInfo ( TFieldType ) , Ord ( FD . FieldType ) ) )
                LI . SubItems . Add ( IntToStr ( FD . Size ) )
                LI . SubItems . Add ( BoolToStr ( FD . Required , SYes , SNo ) )
                LI . SubItems . Add ( BoolToStr ( FD . ReadOnly , SYes , SNo ) )
        finally:
            TD . Free
    finally:
        L . Free

procedure TConnectionFrame . SelectFields ( TableName : String ):

    var
        LV : TListView
        LC : TListColumn

    ClearDisplay
    LV := TListView . Create ( Self )
    LV . ViewStyle := vsReport
    LV . ShowColumnHeaders := True
    LC := LV . Columns . Add
    LC . Caption := SColName
    LC . Width := 200
    LC := LV . Columns . Add
    LC . Caption := SColType
    LC . Width := 80
    LC := LV . Columns . Add
    LC . Caption := SColSize
    LC . Width := 90
    LC := LV . Columns . Add
    LC . Caption := SColRequired
    LC . Width := 90
    LC := LV . Columns . Add
    LC . Caption := SColReadonly
    LC . Width := 90
    LV . Parent := FDisplay
    LV . Align := alClient
    LV . BeginUpdate
    try:
        ShowFields ( TableName , LV )
    finally:
        LV . EndUpdate

procedure TConnectionFrame . SelectField ( TableName , FieldName : String ):

function TConnectionFrame . GetCurrentObjectType : TObjectType:

    var
        N : TTreeNode

    Result := otUnknown
    N := FTV . Selected
    If N = Nil then:
        exit
    Case N . ImageIndex of:
        iiConnection:
            Result := otConnection
        iiTables:
            Result := otTables
        iiTable:
            Result := otTable
        iiFields:
            Result := otFields
        iiField:
            Result := otField
        iiTableData:
            Result := otTabledata
        iiIndexes:
            Result := otIndexDefs

end.
