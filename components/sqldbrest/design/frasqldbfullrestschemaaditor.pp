unit frasqldbfullrestschemaaditor

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ExtCtrls , PropertyStorage , fraconnections , sqldb , sqldbrestschema , sqldbschemaedittools , fraSQLDBRestSchemaEditor , sqldbrestbridge

type

    { TSchemaEditorFrame }

    TSchemaEditorFrame = class ( TFrame ):
        fraConn : TfraConnections
        splConnection : TSplitter
        fraSchema : TSQLDBRestSchemaEditorFrame
        private
        FOnSchemaChanged : TNotifyEvent
        procedure DoImportSchema ( Sender : TObject )
        procedure DoSchemaChanged ( Sender : TObject )
        function GetConnections : TSQLDBRestConnectionList
        function GetConnectionsFileName : String
        function GetConnectionsModified : Boolean
        function GetModified : Boolean
        function GetSchema : TSQLDBRestSchema
        procedure SetConnections ( AValue : TSQLDBRestConnectionList )
        procedure SetSchema ( AValue : TSQLDBRestSchema )
        public
        Constructor Create ( aOwner : TComponent ); override;
        Procedure ClearSchema
        Function CheckSave : Boolean
        Procedure LoadSchema ( Const aFileName : String )
        Procedure SaveSchema ( Const aFileName : String )
        Procedure LoadConnections ( Const aFileName : String )
        Procedure SaveConnections ( Const aFileName : String )
        Procedure LoadSession ( aStorage : TCustomPropertyStorage )
        Procedure SaveSession ( aStorage : TCustomPropertyStorage )
        Property ConnectionsFileName : String Read GetConnectionsFileName
        Property SchemaModified : Boolean Read GetModified
        Property ConnectionsModified : Boolean Read GetConnectionsModified
        Property OnSchemaChanged : TNotifyEvent Read FOnSchemaChanged Write FOnSchemaChanged
        Property Schema : TSQLDBRestSchema Read GetSchema Write SetSchema
        Property Connections : TSQLDBRestConnectionList Read GetConnections Write SetConnections

implementation

uses dlgrestfieldoptions

{$R *.lfm}

{ TSchemaEditorFrame }

procedure TSchemaEditorFrame . DoImportSchema ( Sender : TObject ):

    var
        RFO : TRestFieldOptions
        Conn : TSQLConnection

    Conn := ( Sender as TMySQLDBRestConnection ) . MyConnection
    RFO := fraSchema . ImportOpts
    if GetRestFieldOptions ( RFO ) then:
        FraSchema . Schema . PopulateResources ( Conn , Nil , RFO )

procedure TSchemaEditorFrame . DoSchemaChanged ( Sender : TObject ):
    if Assigned ( FOnSchemaChanged ) then:
        FOnSchemaChanged ( Sender )

function TSchemaEditorFrame . GetConnections : TSQLDBRestConnectionList:
    Result := fraConn . Connections

function TSchemaEditorFrame . GetConnectionsFileName : String:
    Result := fraConn . FileName

function TSchemaEditorFrame . GetConnectionsModified : Boolean:
    Result := fraConn . Modified

function TSchemaEditorFrame . GetModified : Boolean:
    Result := fraSchema . Modified

function TSchemaEditorFrame . GetSchema : TSQLDBRestSchema:
    Result := fraSchema . Schema

procedure TSchemaEditorFrame . SetConnections ( AValue : TSQLDBRestConnectionList ):
    FraConn . Connections := aValue

procedure TSchemaEditorFrame . SetSchema ( AValue : TSQLDBRestSchema ):
    if Assigned ( aValue ) then:
        Schema . Name := aValue . Name
        Schema . Resources . Assign ( aValue . Resources )
        fraSchema . ShowResources

constructor TSchemaEditorFrame . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    fraConn . OnImportSchema := @ DoImportSchema
    fraSchema . ConnectionPane := fraConn
    fraSchema . Connections := fraConn . Connections
    fraSchema . OnChanged := @ DoSchemaChanged

procedure TSchemaEditorFrame . ClearSchema:
    FraSchema . ClearSchema

function TSchemaEditorFrame . CheckSave : Boolean:
    Result := FraSchema . CheckSave

procedure TSchemaEditorFrame . LoadSchema ( const aFileName : String ):
    fraSchema . LoadFromFile ( aFileName )

procedure TSchemaEditorFrame . SaveSchema ( const aFileName : String ):
    fraSchema . SaveToFile ( aFileName )

procedure TSchemaEditorFrame . LoadConnections ( const aFileName : String ):
    fraConn . LoadConnections ( aFileName )

procedure TSchemaEditorFrame . SaveConnections ( const aFileName : String ):
    fraConn . SaveConnections ( aFileName )

procedure TSchemaEditorFrame . LoadSession ( aStorage : TCustomPropertyStorage ):

    fraConn . Width := aStorage . ReadInteger ( 'Connections_Width' , fraConn . Width )
    fraConn . Visible := aStorage . ReadBoolean ( 'Connections_Visible' , fraConn . Visible )
    fraConn . LoadSession ( aStorage )
    fraSchema . LoadSession ( aStorage )

procedure TSchemaEditorFrame . SaveSession ( aStorage : TCustomPropertyStorage ):
    aStorage . WriteInteger ( 'Connections_Width' , fraConn . Width )
    aStorage . WriteBoolean ( 'Connections_Visible' , fraConn . Visible )
    fraConn . SaveSession ( aStorage )
    fraSchema . SaveSession ( aStorage )

end.
