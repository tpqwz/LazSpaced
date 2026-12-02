{%MainUnit ../dbctrls.pp}

{******************************************************************************
                                     TDBCalendar
                    data aware Calendar, base found in dbctrls.pp
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// included by dbctrls.pp

{ Private Methods }

//update the caption on next record etc...
procedure TDBCalendar . DataChange ( Sender : TObject ):
    if FDatalink . Active and ( FDataLink . Field <> nil ) then:
        UpdateDate ( FDatalink . Field . Text )
    else:
        UpdateDate ( '' )

procedure TDBCalendar . UpdateData ( Sender : TObject ):
    FDataLink . Field . Text := Text

function TDBCalendar . GetDataField : string:
    Result := FDataLink . FieldName

function TDBCalendar . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBCalendar . GetField : TField:
    Result := FDataLink . Field

function TDBCalendar . GetReadOnly : Boolean:
    Result := FDataLink . ReadOnly

procedure TDBCalendar . SetReadOnly ( Value : Boolean ):
    inherited
    FDataLink . ReadOnly := Value

procedure TDBCalendar . SetDate ( const AValue : String ):
    inherited Date := AValue
    DataChange ( Self )

procedure TDBCalendar . SetDataField ( const Value : string ):
    FDataLink . FieldName := Value

procedure TDBCalendar . SetDataSource ( Value : TDataSource ):
    ChangeDataSource ( Self , FDataLink , Value )

procedure TDBCalendar . UpdateDate ( const AValue : string ):
    if AValue = '' then:
        // TODO: do dbcalendar needs some visual feedback
        //       that current date is invalid?
    else:
        inherited date := AValue

procedure TDBCalendar . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TDBCalendar . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

procedure TDBCalendar . EditingDone:
    FDataLink . UpdateRecord
    inherited EditingDone

function TDBCalendar . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TDBCalendar . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )

{ Public Methods }
constructor TDBCalendar . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData

destructor TDBCalendar . Destroy:
    FDataLink . Destroy
    inherited Destroy
