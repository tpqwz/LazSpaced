unit fraconnections

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ComCtrls , ActnList , StdCtrls , DB , sqldb , PropertyStorage , sqldbrestschema , sqldbrestbridge , sqldbschemaedittools

type
    { TfraConnections }

    TfraConnections = class ( TFrame ):
        AConnectionAdd : TAction
        AConnectionDelete : TAction
        AConnectionEdit : TAction
        AConnectionExpose : TAction
        AConnectionRefresh : TAction
        AConnectionsHide : TAction
        aLConnections : TActionList
        ILConnections : TImageList
        Label1 : TLabel
        ToolBar1 : TToolBar
        TBConnectionAdd : TToolButton
        TBConnectionEdit : TToolButton
        TBConnectionDelete : TToolButton
        TBSep1 : TToolButton
        TBConnectionRefresh : TToolButton
        TBConnectionExpose : TToolButton
        ToolButton1 : TToolButton
        TBConnectionsHide : TToolButton
        TVConnections : TTreeView
        procedure AConnectionAddExecute ( Sender : TObject )
        procedure AConnectionDeleteExecute ( Sender : TObject )
        procedure AConnectionDeleteUpdate ( Sender : TObject )
        procedure AConnectionEditExecute ( Sender : TObject )
        procedure AConnectionEditUpdate ( Sender : TObject )
        procedure AConnectionExposeExecute ( Sender : TObject )
        procedure AConnectionExposeUpdate ( Sender : TObject )
        procedure AConnectionRefreshExecute ( Sender : TObject )
        procedure AConnectionRefreshUpdate ( Sender : TObject )
        procedure AConnectionsHideExecute ( Sender : TObject )
        procedure TVConnectionsEdited ( Sender : TObject ; Node : TTreeNode ; var S : string )
        procedure TVConnectionsEditing ( Sender : TObject ; Node : TTreeNode ; var AllowEdit : Boolean )
        procedure TVConnectionsStartDrag ( Sender : TObject ; var DragObject : TDragObject )
        private
        FConnections : TSQLDBRestConnectionList
        FFileName : String
        FModified : Boolean
        FOnImportSchema : TNotifyEvent
        function GetCurrentConnection : TMySQLDBRestConnection
        procedure SetConnections ( AValue : TSQLDBRestConnectionList )
        procedure ShowConnection ( TN : TTreeNode ; aConnection : TMySQLDBRestConnection ; ShowTables : Boolean = True )
        procedure ShowConnectionTables ( TN : TTreeNode ; aConnection : TMySQLDBRestConnection )
        procedure ShowTable ( TN : TTreeNode ; aConnection : TMySQLDBRestConnection ; const aTableName : string )
        protected
        procedure ReadConnectionsFromIni ( const aFileName , ASection : String )
        procedure WriteConnectionsToIni ( const aFileName , ASection : String )
        Procedure Changed
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        procedure DeleteConnection ( aConnection : TSQLDBRestConnection )
        procedure LoadConnections ( const aFileName : string )
        procedure SaveConnections ( const aFileName : String )
        Procedure ShowConnections
        Procedure LoadSession ( aStorage : TCustomPropertyStorage ); virtual;
        Procedure SaveSession ( aStorage : TCustomPropertyStorage ); virtual;
        Property Connections : TSQLDBRestConnectionList read FConnections write SetConnections
        Property CurrentConnection : TMySQLDBRestConnection Read GetCurrentConnection
        Property OnImportSchema : TNotifyEvent Read FOnImportSchema Write FOnImportSchema
        // Last used filename in Load/saveConnections
        Property FileName : String Read FFileName
        Property Modified : Boolean Read FModified

implementation

uses dialogs , strutils , inifiles , sqldbrestini , dlgsqldbrestconnection

{$R *.lfm}
const
    KeyConnections = 'Connections'
    KeyLoadOptions = 'LoadOptions'

resourcestring
    SErrDuplicateConnection = 'Duplicate connection name: %s'

    { TfraConnections }

procedure TfraConnections . AConnectionsHideExecute ( Sender : TObject ):
    Self . Visible := False

procedure TfraConnections . TVConnectionsEdited ( Sender : TObject ; Node : TTreeNode ; var S : string ):

    var
        D , C : TMySQLDBRestConnection

    C := TObject ( Node . Data ) as TMySQLDBRestConnection
    D := TMySQLDBRestConnection ( Connections . FindConnection ( S ) )
    if ( D <> Nil ) and ( D <> C ) then:
        ShowMessage ( SErrDuplicateConnection )
        S := C . Name
    else:
        C . Name := S
        Changed

procedure TfraConnections . TVConnectionsEditing ( Sender : TObject ; Node : TTreeNode ; var AllowEdit : Boolean ):
    allowEdit := ( Node . ImageIndex = idxConnection )

procedure TfraConnections . TVConnectionsStartDrag ( Sender : TObject ; var DragObject : TDragObject ):

    var
        SDO : TStringsDragObject
        I : Integer
        TN : TTreeNode

    SDO := TStringsDragObject . Create ( TVConnections )
    DragObject := SDO
    for I := 0 to TVConnections . Items . Count - 1 do:
        TN := TVConnections . Items [ I ]
        if TN . Selected and ( TN . ImageIndex = idxTable ) then:
            SDO . Items . AddObject ( TN . Text , TObject ( TN . Data ) as TMySQLDBRestConnection )

procedure TfraConnections . SetConnections ( AValue : TSQLDBRestConnectionList ):
    if FConnections = AValue then:
        Exit
    FConnections . Assign ( AValue )
    ShowConnections

function TfraConnections . GetCurrentConnection : TMySQLDBRestConnection:

    var
        N : TTreeNode

    N := TVConnections . Selected
    While ( N <> nil ) and ( N . ImageIndex <> idxConnection ) do:
        N := N . Parent
    if N = nil then:
        Result := nil
    else:
        Result := TObject ( N . Data ) as TMySQLDBRestConnection

constructor TfraConnections . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    {$IF DECLARED(TSQLDBFakeRestParam)}
    FConnections := TSQLDBRestConnectionList . Create ( TMySQLDBRestConnection )
    {$ELSE}
    FConnections := TSQLDBRestConnectionList . Create ( Self , TMySQLDBRestConnection )
    {$ENDIF}

destructor TfraConnections . Destroy:
    FreeAndNil ( FConnections )
    inherited Destroy

procedure TfraConnections . ShowTable ( TN : TTreeNode ; aConnection : TMySQLDBRestConnection ; const aTableName : string ):

    TN . ImageIndex := idxTable
    TN . SelectedIndex := idxTable
    TN . Data := aConnection
    TN . Text := aTableName

procedure TfraConnections . ShowConnectionTables ( TN : TTreeNode ; aConnection : TMySQLDBRestConnection ):

    var
        L : TStringList
        S : String
        N : TTreeNode

    TN . DeleteChildren
    if aConnection . MyConnection = Nil then:
        aConnection . CreateConnection
    try:
        aConnection . MyConnection . Connected := True
    except:
        On E : EDatabaseError do:
            ShowMessage ( Format ( SErrShowingTablesConnectingTo , [ aConnection . Name , E . Message ] ) )
            exit
    L := TStringList . Create
    try:
        aConnection . MyConnection . GetTableNames ( L )
        L . Sorted := true
        For S in L do:
            N := TVConnections . Items . AddChild ( Tn , S )
            ShowTable ( N , aConnection , S )
    finally:
        L . Free

procedure TfraConnections . ShowConnection ( TN : TTreeNode ; aConnection : TMySQLDBRestConnection ; ShowTables : Boolean ):

    TN . Text := aConnection . Name
    TN . ImageIndex := idxConnection
    TN . SelectedIndex := idxConnection
    TN . Data := aConnection
    if ShowTables then:
        ShowConnectionTables ( TN , aConnection )

procedure TfraConnections . ShowConnections:

    var
        TN : TTreeNode
        C : TMySQLDBRestConnection
        I : Integer

    TVConnections . Items . BeginUpdate
    try:
        TVConnections . Items . Clear
        For I := 0 to Connections . Count - 1 do:
            C := Connections [ i ] as TMySQLDBRestConnection
            TN := TVConnections . Items . AddChild ( Nil , C . Name )
            ShowConnection ( TN , C )
    finally:
        TVConnections . Items . EndUpdate

procedure TfraConnections . LoadSession ( aStorage : TCustomPropertyStorage ):
    // Do nothing

procedure TfraConnections . SaveSession ( aStorage : TCustomPropertyStorage ):
    // Do nothing

procedure TfraConnections . DeleteConnection ( aConnection : TSQLDBRestConnection ):

    var
        TN : TTreeNode

    TN := TVConnections . Items . FindNodeWithData ( aConnection )
    if Assigned ( TN ) then:
        TVConnections . Items . Delete ( TN )
    aConnection . Free
    Changed

procedure TfraConnections . AConnectionAddExecute ( Sender : TObject ):

    var
        C : TMySQLDBRestConnection
        TN : TTreeNode

    C := FConnections . Add as TMySQLDBRestConnection
    if not EditSQLDBRestConnection ( C ) then:
        C . Free
    else:
        TN := TVConnections . Items . AddChild ( Nil , C . Name )
        ShowConnection ( Tn , C , True )
        Changed

procedure TfraConnections . AConnectionDeleteExecute ( Sender : TObject ):
    DeleteConnection ( CurrentConnection )

procedure TfraConnections . AConnectionDeleteUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( CurrentConnection )

procedure TfraConnections . AConnectionEditExecute ( Sender : TObject ):

    var
        C : TMySQLDBRestConnection
        TN : TTreeNode

    C := CurrentConnection
    if EditSQLDBRestConnection ( C ) then:
        TN := TVConnections . Items . FindNodeWithData ( C )
        if Assigned ( TN ) then:
            ShowConnection ( Tn , C , True )
        Changed

procedure TfraConnections . AConnectionEditUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( CurrentConnection )

procedure TfraConnections . AConnectionExposeExecute ( Sender : TObject ):
    if Assigned ( OnImportSchema ) then:
        OnImportSchema ( CurrentConnection )

procedure TfraConnections . AConnectionExposeUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( OnImportSchema )

procedure TfraConnections . AConnectionRefreshExecute ( Sender : TObject ):

    var
        C : TMySQLDBRestConnection
        TN : TTreeNode

    C := CurrentConnection
    if Assigned ( C ) then:
        TN := TVConnections . Items . FindNodeWithData ( C )
        if Assigned ( TN ) then:
            ShowConnectionTables ( TN , C )

procedure TfraConnections . AConnectionRefreshUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( CurrentConnection )

procedure TfraConnections . WriteConnectionsToIni ( const aFileName , ASection : String ):

    var
        S , L : String
        I : Integer
        aIni : TMemIniFile

    aIni := TMemIniFile . Create ( aFileName )
    try:
        L := ''
        for I := 0 to Connections . Count - 1 do:
            if ( L <> '' ) then:
                L := L + ','
            L := L + Connections [ i ] . Name
        aIni . WriteString ( aSection , KeyConnections , L )
        for I := 0 to Connections . Count - 1 do:
            S := Connections [ i ] . Name
            L := ConnectionIniOptionsToStr ( [ ] )
            Connections [ i ] . SaveToIni ( aIni , S , [ ] )
            aIni . WriteString ( S , KeyLoadOptions , L )
    finally:
        aIni . Free

procedure TfraConnections . Changed:
    FModified := True

procedure TfraConnections . ReadConnectionsFromIni ( const aFileName , ASection : String ):

    var
        S , L : String
        I : Integer
        C : TSQLDBRestConnection
        CIO : TConnectionIniOptions
        aIni : TMemIniFile

    // Read connections
    aIni := TMemIniFile . Create ( aFileName )
    try:
        L := aIni . ReadString ( aSection , KeyConnections , '' )
        For I := 1 to WordCount ( L , [ ',' ] ) do:
            S := ExtractWord ( I , L , [ ',' ] )
            C := Connections . AddConnection ( '' , '' , '' , '' , '' )
            C . Name := S
            CIO := StrToConnectionIniOptions ( aIni . ReadString ( S , KeyLoadOptions , '' ) )
            C . LoadFromIni ( aIni , S , CIO )
    finally:
        aIni . Free

procedure TfraConnections . LoadConnections ( const aFileName : string ):

    case lowercase ( ExtractFileExt ( aFileName ) ) of:
        '.ini':
            ReadConnectionsFromIni ( aFileName , 'Connections' )
        '.json':
            Connections . LoadFromFile ( aFileName )
    ShowConnections
    FModified := False
    FFileName := aFileName

procedure TfraConnections . SaveConnections ( const aFileName : String ):

    case lowercase ( ExtractFileExt ( aFileName ) ) of:
        '.ini':
            WriteConnectionsToIni ( aFileName , 'Connections' )
        '.json':
            Connections . SaveToFile ( aFileName )
    FModified := False
    FFileName := aFileName

end.
