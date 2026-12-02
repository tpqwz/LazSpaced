{%MainUnit ../dbctrls.pp}

{******************************************************************************
                                     TDBText
                    data aware label, base found in dbctrls.pp
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// included by dbctrls.pp

{ Private Methods}

//update the caption on next record etc...
procedure TDBText . DataChange ( Sender : TObject ):
    if FDataLink . Field <> nil then:
        Caption := FDataLink . Field . DisplayText
    // This designing check avoids getting a 1x1 control in design mode,
    // see http://bugs.freepascal.org/view.php?id=19021
    else if csDesigning in ComponentState then:
        Caption := Name
    else:
        Caption := ''

function TDBText . GetDataField : string:
    Result := FDataLink . FieldName

function TDBText . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBText . GetField : TField:
    Result := FDataLink . Field

procedure TDBText . SetDataField ( const Value : string ):
    FDataLink . FieldName := Value

procedure TDBText . SetDataSource ( Value : TDataSource ):
    ChangeDataSource ( Self , FDataLink , Value )

procedure TDBText . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TDBText . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    // if the datasource is being removed then we need to make sure
    // we are updated or we can get AV/Seg's *cough* as I foolishly
    // discovered firsthand....
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

class procedure TDBText . WSRegisterClass:
    const
        Done : Boolean = False
    if Done then:
        Exit
    inherited WSRegisterClass
    RegisterPropertyToSkip ( TDBText , 'Caption' , 'Removed in 0.9.29. DB control should not save/load their data from stream.' , '' )
    Done := True

procedure TDBText . Loaded:
    inherited Loaded
    if csDesigning in ComponentState then:
        Caption := Name

{ Public Methods}
constructor TDBText . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange

destructor TDBText . Destroy:
    FDataLink . Free
    inherited Destroy

function TDBText . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TDBText . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )
