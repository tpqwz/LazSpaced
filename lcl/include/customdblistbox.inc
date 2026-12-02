{%MainUnit ../dbctrls.pp}

{******************************************************************************
                                     TDBListBox
                    data aware ListBox, base found in dbctrls.pp
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// included by dbctrls.pp

{ Private Methods }

function TCustomDBListBox . GetDataField : string:
    Result := FDataLink . FieldName

function TCustomDBListBox . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TCustomDBListBox . GetField : TField:
    Result := FDataLink . Field

procedure TCustomDBListBox . SetItems ( Values : TStrings ):
    Items . Assign ( Values )
    DataChange ( Self )

//we want to override the readonly state so we can
//reflect the state of the Datalink/Field
function TCustomDBListBox . GetReadOnly : Boolean:
    //we want to override the readonly state so we can
    //reflect the state of the Datalink/Field
    Result := FDataLink . ReadOnly

procedure TCustomDBListBox . SetReadOnly ( Value : Boolean ):
    //we want to override the readonly state so we can
    //reflect the state of the Datalink/Field, so changing
    //readonly changes the DataLink to ReadOnly, and when Editing
    //changes the 'real' Readonly state will be updated to match
    //according to the editing flag, which will always be false if
    //this is true anyway. so I think all should be happy...
    FDataLink . ReadOnly := Value

procedure TCustomDBListBox . SetDataField ( const Value : string ):
    FDataLink . FieldName := Value

procedure TCustomDBListBox . SetDataSource ( Value : TDataSource ):
    ChangeDataSource ( Self , FDataLink , Value )

procedure TCustomDBListBox . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

{ Protected Methods}
procedure TCustomDBListBox . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    case Key of:
        VK_ESCAPE:
            //cancel out of editing by reset on esc
            FDataLink . Reset
            Key := VK_UNKNOWN
        VK_DOWN , VK_UP:
            FDataLink . Edit

procedure TCustomDBListBox . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    // if the datasource is being removed then we need to make sure
    // we are updated or we can get AV/Seg's *cough* as I foolishly
    // discovered firsthand....
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

{ Public Methods }
constructor TCustomDBListBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData

destructor TCustomDBListBox . Destroy:
    FDataLink . Destroy
    inherited Destroy

function TCustomDBListBox . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TCustomDBListBox . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )
