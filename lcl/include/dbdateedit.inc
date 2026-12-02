{%MainUnit ../dbextctrls.pp}

{******************************************************************************
 	This file is part of the Lazarus Component Library (LCL)

 	See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************}
// included by dbextctrls.pp

{ Private Methods }

procedure TDBDateEdit . DataChange ( Sender : TObject ):
    if ( FDataLink . Field <> nil ) and ( not FDataLink . Field . IsNull ) then:
        Self . Date := FDataLink . Field . AsDateTime
    else:
        Text := ''

procedure TDBDateEdit . UpdateData ( Sender : TObject ):
    if Text = '' then:
        FDataLink . Field . Clear
    else:
        FDataLink . Field . AsDateTime := Self . Date

function TDBDateEdit . GetDataField : string:
    Result := FDataLink . FieldName

function TDBDateEdit . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBDateEdit . GetField : TField:
    Result := FDataLink . Field

procedure TDBDateEdit . SetDataField ( const Value : string ):
    FDataLink . FieldName := Value

procedure TDBDateEdit . SetDataSource ( Value : TDataSource ):
    ChangeDataSource ( Self , FDataLink , Value )

procedure TDBDateEdit . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

{ Protected Methods}
procedure TDBDateEdit . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited
    if Operation = opRemove then:
        if assigned ( FDataLink ) and ( AComponent = DataSource ) then:
            DataSource := nil

function TDBDateEdit . EditCanModify : Boolean:
    Result := FDataLink . CanModify

procedure TDBDateEdit . EditEnter:
    inherited
    if not FDataLink . Editing then:
        FDataLink . Reset

procedure TDBDateEdit . EditKeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited
    case Key of:
        VK_ESCAPE:
            //cancel out of editing by reset on Esc
            if FDataLink . Editing then:
                FDataLink . Reset
                Key := VK_UNKNOWN
        VK_DELETE , VK_BACK:
            if not FDataLink . Edit then:
                Key := VK_UNKNOWN

procedure TDBDateEdit . EditKeyPress ( var Key : Char ):
    inherited
    case Key of:
        #32 .. #255:
            //standard keys
            if not assigned ( FDataLink . Field ) or not Field . IsValidChar ( Key ) or not FDataLink . Edit then:
                Key := #0

procedure TDBDateEdit . ButtonClick:
    if not Focused then:
        SetFocus
    if FDataLink . CanModify then:
        FDataLink . Edit
    inherited

procedure TDBDateEdit . EditChange:
    if FDataLink . Editing then:
        FDataLink . Modified
    inherited

procedure TDBDateEdit . EditExit:
    inherited
    if FDataLink . Editing then:
        FDataLink . UpdateRecord
    else:
        FDataLink . Reset

procedure TDBDateEdit . Reset:
    FDataLink . Reset
    inherited

{ Public Methods }
constructor TDBDateEdit . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData

destructor TDBDateEdit . Destroy:
    FDataLink . Destroy
    inherited Destroy

function TDBDateEdit . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or assigned ( FDataLink ) and FDataLink . ExecuteAction ( AAction )

function TDBDateEdit . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or assigned ( FDataLink ) and FDataLink . UpdateAction ( AAction )
