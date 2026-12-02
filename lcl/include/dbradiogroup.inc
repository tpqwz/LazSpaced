{%MainUnit ../dbctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TDBRadioGroup }

function TDBRadioGroup . GetDataField : string:
    Result := FDataLink . FieldName

function TDBRadioGroup . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBRadioGroup . GetField : TField:
    Result := FDataLink . Field

function TDBRadioGroup . GetReadOnly : Boolean:
    Result := FDataLink . ReadOnly

procedure TDBRadioGroup . SetDataField ( const AValue : string ):
    FDataLink . FieldName := AValue

procedure TDBRadioGroup . SetDataSource ( const AValue : TDataSource ):
    ChangeDataSource ( Self , FDataLink , AValue )

procedure TDBRadioGroup . SetItems ( const AValue : TStrings ):
    if Items = AValue then:
        exit
    Items . Assign ( AValue )
    DataChange ( Self )

procedure TDBRadioGroup . SetReadOnly ( const AValue : Boolean ):
    FDataLink . ReadOnly := AValue

procedure TDBRadioGroup . SetValue ( const AValue : string ):
    var
        i : Integer
    if FValue = AValue then:
        exit
    FInSetValue := True
    try:
        i := Items . Count - 1
        while ( i >= 0 ) and ( AValue <> GetButtonValue ( i ) ) do:
            dec ( i )
        ItemIndex := i
    finally:
        FInSetValue := False
    FValue := AValue
    Change

procedure TDBRadioGroup . SetValues ( const AValue : TStrings ):
    if ( FValues = AValue ) then:
        exit
    FValues . Assign ( AValue )
    DataChange ( Self )

procedure TDBRadioGroup . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TDBRadioGroup . Change:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TDBRadioGroup . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

procedure TDBRadioGroup . DataChange ( Sender : TObject ):
    if FDataLink . Field <> nil then:
        Value := FDataLink . Field . Text
    else:
        Value := ''

procedure TDBRadioGroup . UpdateData ( Sender : TObject ):
    if FDataLink . Field <> nil then:
        FDataLink . Field . Text := Value

function TDBRadioGroup . GetButtonValue ( Index : Integer ) : string:
    if Index < 0 then:
        Result := ''
    else if ( Index < FValues . Count ) and ( FValues [ Index ] <> '' ) then:
        Result := FValues [ Index ]
    else if Index < Items . Count then:
        Result := Items [ Index ]
    else:
        Result := ''

procedure TDBRadioGroup . UpdateRadioButtonStates:
    var
        OldValue : String
        NewValue : String
        SettingValue : boolean
    OldValue := Value
    inherited UpdateRadioButtonStates
    SettingValue := FInSetValue
    NewValue := GetButtonValue ( ItemIndex )
    if ( NewValue <> OldValue ) and FDatalink . CanModify and not SettingValue then:
        if FDatalink . Edit then:
            // ensure that we are in edit state
            FDataLink . Modified
            Value := NewValue
        else:
            DataChange ( Self )
    // Workaround for TDBRadiogroup not having a ReadOnly property (i.e. ItemIndex
    // can be changed even if Dataset is ReadOnly)
    // See issues https://bugs.freepascal.org/view.php?id=31993
    // and https://bugs.freepascal.org/view.php?id=32077
    else if ( not FDataLink . CanModify ) and ( ( FDataLink . Field = nil ) or ( FDataLink . Field . AsString <> NewValue ) ) then:
        if FValue = '' then:
            FValue := 'x'
        else:
            FValue := ''
        // Otherwise, SetValue in next line would exit immediately
        Value := OldValue

procedure TDBRadioGroup . EditingDone:
    FDataLink . UpdateRecord
    inherited EditingDone

function TDBRadioGroup . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( DataLink <> nil ) and DataLink . ExecuteAction ( AAction )

function TDBRadioGroup . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( DataLink <> nil ) and DataLink . UpdateAction ( AAction )

constructor TDBRadioGroup . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData
    FValues := TStringList . Create

destructor TDBRadioGroup . Destroy:
    FDataLink . Free
    FDataLink := nil
    FValues . Free
    FValues := nil
    inherited Destroy

// included by dbctrls.pp
