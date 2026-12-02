unit dlgeditsqldbrestschema

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , XMLPropStorage , frasqldbfullrestschemaaditor , sqldbrestschema , sqldbrestbridge

type

    { TSQLDBRestSchemaEditorForm }

    TSQLDBRestSchemaEditorForm = class ( TForm ):
        BPSchema : TButtonPanel
        fraEditor : TSchemaEditorFrame
        PSSchema : TXMLPropStorage
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure PSSchemaRestoreProperties ( Sender : TObject )
        procedure PSSchemaSaveProperties ( Sender : TObject )
        private
        procedure DoSchemaChanged ( Sender : TObject )
        function GetConnections : TSQLDBRestConnectionList
        function GetConnectionsModified : Boolean
        function GetSchema : TSQLDBRestSchema
        function GetSchemaModified : Boolean
        procedure SetConnections ( AValue : TSQLDBRestConnectionList )
        procedure SetSchema ( AValue : TSQLDBRestSchema )
        procedure UpdateCaption
        public
        Property Schema : TSQLDBRestSchema Read GetSchema Write SetSchema
        Property Connections : TSQLDBRestConnectionList Read GetConnections Write SetConnections
        Property SchemaModified : Boolean Read GetSchemaModified
        Property ConnectionsModified : Boolean Read GetConnectionsModified

var
    SQLDBRestSchemaEditorForm : TSQLDBRestSchemaEditorForm

implementation

uses lazideintf

{$R *.lfm}

{ TSQLDBRestSchemaEditorForm }

procedure TSQLDBRestSchemaEditorForm . FormCreate ( Sender : TObject ):
    PSSchema . FileName := IncludeTrailingPathDelimiter ( LazarusIDE . GetPrimaryConfigPath ) + 'sqldbrestschema.xml'
    PSSchema . Active := True
    PSSchema . Restore
    fraEditor . OnSchemaChanged := @ DoSchemaChanged

procedure TSQLDBRestSchemaEditorForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    fraEditor . CheckSave
    canClose := True
    PSSchema . Save

procedure TSQLDBRestSchemaEditorForm . FormShow ( Sender : TObject ):
    UpdateCaption

procedure TSQLDBRestSchemaEditorForm . PSSchemaRestoreProperties ( Sender : TObject ):
    fraEditor . LoadSession ( PSSchema )

procedure TSQLDBRestSchemaEditorForm . PSSchemaSaveProperties ( Sender : TObject ):
    fraEditor . SaveSession ( PSSchema )

procedure TSQLDBRestSchemaEditorForm . UpdateCaption:

    var
        S : String

    if Assigned ( Schema ) then:
        S := Schema . Name
    else:
        S := 'No schema'
    S := 'Editing schema ' + S
    if fraEditor . SchemaModified then:
        S := S + ' (modified)'
    Caption := S

procedure TSQLDBRestSchemaEditorForm . DoSchemaChanged ( Sender : TObject ):
    UpdateCaption

function TSQLDBRestSchemaEditorForm . GetConnections : TSQLDBRestConnectionList:
    Result := fraEditor . Connections

function TSQLDBRestSchemaEditorForm . GetConnectionsModified : Boolean:
    Result := fraEditor . ConnectionsModified

function TSQLDBRestSchemaEditorForm . GetSchema : TSQLDBRestSchema:
    Result := fraEditor . Schema

function TSQLDBRestSchemaEditorForm . GetSchemaModified : Boolean:
    Result := fraEditor . SchemaModified

procedure TSQLDBRestSchemaEditorForm . SetConnections ( AValue : TSQLDBRestConnectionList ):
    fraEditor . Connections := aValue

procedure TSQLDBRestSchemaEditorForm . SetSchema ( AValue : TSQLDBRestSchema ):
    fraEditor . Schema := aValue
    UpdateCaption

end.
