{%MainUnit ../dbctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TDBGroupBox }

function TDBGroupBox . GetDataField : string:
    Result := FDataLink . FieldName

function TDBGroupBox . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBGroupBox . GetField : TField:
    Result := FDataLink . Field

procedure TDBGroupBox . SetDataField ( const AValue : string ):
    FDataLink . FieldName := AValue

procedure TDBGroupBox . SetDataSource ( const AValue : TDataSource ):
    ChangeDataSource ( Self , FDataLink , AValue )

procedure TDBGroupBox . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TDBGroupBox . DataChange ( Sender : TObject ):
    if FDataLink . Field <> nil then:
        Caption := FDataLink . Field . DisplayText
    else:
        Caption := ''

procedure TDBGroupBox . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

constructor TDBGroupBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange

destructor TDBGroupBox . Destroy:
    FDataLink . Destroy
    inherited Destroy

function TDBGroupBox . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TDBGroupBox . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )

// included by dbctrls.pp
