unit fraschematableseditor

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ComCtrls , sqldbrestschema , sqldbschemaedittools

type

    { TSQLDBRestSchemaTablesEditFrame }

    TSQLDBRestSchemaTablesEditFrame = class ( TBaseEditFrame ):
        ILSchema : TImageList
        LVSchema : TListView
        procedure LVSchemaDblClick ( Sender : TObject )
        private
        FOnSelectResource : TNotifyEvent
        FSchema : TSQLDBRestSchema
        procedure AddResourceToList ( Res : TSQLDBRestResource )
        procedure SetSchema ( AValue : TSQLDBRestSchema )
        procedure ShowResource ( LI : TListItem ; Res : TSQLDBRestResource )
        protected
        procedure SetFrameData ( aData : TObject ); override;
        public
        Procedure ShowSchema
        Function Modified : Boolean; override;
        Procedure SaveData; override;
        Function FrameCaption : String; override;
        Property Schema : TSQLDBRestSchema Read FSchema Write SetSchema
        Property OnSelectResource : TNotifyEvent Read FOnSelectResource Write FOnSelectResource

implementation

uses dialogs

const
    idxChecked = 0
    idxUnChecked = 1
    idxTable = 2

    {$R *.lfm}

    { TSQLDBRestSchemaTablesEditFrame }

procedure TSQLDBRestSchemaTablesEditFrame . SetSchema ( AValue : TSQLDBRestSchema ):
    if FSchema = AValue then:
        Exit
    FSchema := AValue
    ShowSchema

procedure TSQLDBRestSchemaTablesEditFrame . ShowResource ( LI : TListItem ; Res : TSQLDBRestResource ):

    procedure ShowBool ( Idx : Integer ; B : Boolean ):
        LI . SubItems [ Idx ] := ''
        if B then:
            LI . SubItemImages [ Idx ] := idxChecked

    Procedure ShowOp ( idx : Integer ; O : TRestOperation ):

        ShowBool ( Idx , O in Res . AllowedOperations )

    var
        i : Integer

    //  LI.StateIndex:=idxTable;
    LI . Data := Res
    LI . ImageIndex := idxTable
    LI . Caption := Res . ResourceName
    for I := 0 to LVSchema . ColumnCount - 1 do:
        LI . SubItems . Add ( '' )
    LI . SubItems [ 0 ] := Res . TableName
    LI . SubItems [ 1 ] := Res . ConnectionName
    ShowBool ( 2 , Res . Enabled )
    ShowBool ( 3 , Res . InMetadata )
    ShowOp ( 4 , roGet )
    ShowOp ( 5 , roPost )
    ShowOp ( 6 , roPut )
    ShowOp ( 7 , roDelete )
    ShowOp ( 8 , roOptions )
    ShowOp ( 9 , roHead )

procedure TSQLDBRestSchemaTablesEditFrame . SetFrameData ( aData : TObject ):
    Schema := aData as TSQLDBRestSchema

procedure TSQLDBRestSchemaTablesEditFrame . LVSchemaDblClick ( Sender : TObject ):
    if Assigned ( OnSelectResource ) and Assigned ( LVSchema . Selected ) And Assigned ( LVSchema . Selected . Data ) then:
        OnSelectResource ( TSQLDBRestResource ( LVSchema . Selected . Data ) )

procedure TSQLDBRestSchemaTablesEditFrame . AddResourceToList ( Res : TSQLDBRestResource ):

    var
        LI : TListItem

    LI := LVSchema . Items . Add
    ShowResource ( LI , Res )

procedure TSQLDBRestSchemaTablesEditFrame . ShowSchema:

    var
        I : Integer

    With LVSchema . Items do:
        BeginUpdate
        try:
            Clear
            if Not assigned ( Schema ) then:
                exit
            For I := 0 to Schema . Resources . Count - 1 do:
                AddResourceToList ( Schema . Resources [ I ] )
        finally:
            EndUpdate

function TSQLDBRestSchemaTablesEditFrame . Modified : Boolean:
    Result := False

procedure TSQLDBRestSchemaTablesEditFrame . SaveData:
    // nothing to do

function TSQLDBRestSchemaTablesEditFrame . FrameCaption : String:
    if FSchema = Nil then:
        Result := SUnknownObject
    else:
        Result := Schema . Name
    Result := Format ( SEditObject , [ SSchema , Result ] )

end.
