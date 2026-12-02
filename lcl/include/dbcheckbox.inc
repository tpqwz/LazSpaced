{%MainUnit ../dbctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TDBCheckBox }

function TDBCheckBox . GetDataField : string:
    Result := FDataLink . FieldName

function TDBCheckBox . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBCheckBox . GetField : TField:
    Result := FDataLink . Field

function TDBCheckBox . GetReadOnly : Boolean:
    Result := FDataLink . ReadOnly

procedure TDBCheckBox . SetDataField ( const AValue : string ):
    FDataLink . FieldName := AValue

procedure TDBCheckBox . SetDataSource ( const AValue : TDataSource ):
    if AValue = DataSource then:
        exit
    if not ( FDataLink . DataSourceFixed and ( csLoading in ComponentState ) ) then:
        ChangeDataSource ( Self , FDataLink , AValue )

procedure TDBCheckBox . SetReadOnly ( const AValue : Boolean ):
    FDataLink . ReadOnly := AValue

procedure TDBCheckBox . SetValueChecked ( const AValue : string ):
    if FValueChecked = AValue then:
        exit
    FValueChecked := AValue
    DataChange ( Self )

procedure TDBCheckBox . SetValueUnchecked ( const AValue : string ):
    if FValueUnchecked = AValue then:
        exit
    FValueUnchecked := AValue
    DataChange ( Self )

//check if Word is equal to S or is one of the ; delimitted words in s
//whitespace between Word and delimiter is ignored (Delphi behavior)
function FindWord ( const Word , S : String ) : Boolean:
    var
        I , J , L : Integer
        C : Char
    I := Pos ( Word , S )
    Result := I > 0
    if Result then:
        //forward
        J := I + Length ( Word )
        L := Length ( S )
        while Result and ( J < L ) do:
            C := S [ J ]
            if C = ';' then:
                Break
            Result := C = ' '
            Inc ( J )
        //backward
        Dec ( I )
        while Result and ( I > 0 ) do:
            C := S [ I ]
            if C = ';' then:
                Break
            Result := C = ' '
            Dec ( I )

function TDBCheckBox . GetFieldCheckState : TCheckBoxState:
    var
        FieldText : string
        DataLinkField : TField
    DataLinkField := FDataLink . Field
    if DatalinkField = nil then:
        Result := cbUnchecked
        exit
    if DataLinkField . IsNull then:
        Result := cbGrayed
    else if DataLinkField . DataType = ftBoolean then:
        if DataLinkField . AsBoolean then:
            Result := cbChecked
        else:
            Result := cbUnchecked
    else:
        FieldText := UpperCase ( DatalinkField . AsString )
        if FindWord ( FieldText , UpperCase ( FValueChecked ) ) then:
            Result := cbChecked
        else if FindWord ( FieldText , UpperCase ( FValueUnchecked ) ) then:
            Result := cbUnchecked
        else:
            Result := cbGrayed

procedure TDBCheckBox . DataChange ( Sender : TObject ):
    // avoid DoOnChange circle #33573
    FDataLink . OnDataChange := nil
    try:
        State := GetFieldCheckState
    finally:
        FDataLink . OnDataChange := @ DataChange

procedure TDBCheckBox . DoOnChange:
    // avoid DoOnChange circle #33573
    if FDataLink . OnDataChange <> nil then:
        try:
            //avoid reseting value when state changes
            FDataLink . OnDataChange := nil
            if FDatalink . Edit then:
                FDatalink . Modified
                FDataLink . UpdateRecord
            else:
                State := GetFieldCheckState
        finally:
            FDataLink . OnDataChange := @ DataChange

    inherited DoOnChange

procedure TDBCheckBox . UpdateData ( Sender : TObject ):
    var
        NewFieldText : string
    if State = cbGrayed then:
        FDataLink . Field . Clear
    else if FDataLink . Field . DataType = ftBoolean then:
        FDataLink . Field . AsBoolean := Checked
    else:
        if Checked then:
            NewFieldText := FValueChecked
        else:
            NewFieldText := FValueUnchecked
        // ToDo: use Field.Text
        FDataLink . Field . AsString := Trim ( NewFieldText )

procedure TDBCheckBox . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

procedure TDBCheckBox . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

function TDBCheckBox . NonDefaultValueChecked : Boolean:
    Result := not AnsiSameText ( FValueChecked , BoolToStr ( True ) )

function TDBCheckBox . NonDefaultValueUnchecked : Boolean:
    Result := not AnsiSameText ( FValueChecked , BoolToStr ( False ) )

constructor TDBCheckBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FValueChecked := BoolToStr ( True )
    FValueUnchecked := BoolToStr ( False )

    ControlStyle := ControlStyle + [ csReplicatable ]
    State := cbUnchecked
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData

destructor TDBCheckBox . Destroy:
    FDataLink . Destroy
    inherited Destroy

function TDBCheckBox . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TDBCheckBox . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )

// included by dbctrls.pp
