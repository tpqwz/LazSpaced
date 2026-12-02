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

{TCustomDBComboBox}

function TCustomDBComboBox . GetDataField : string:
    Result := FDataLink . FieldName

function TCustomDBComboBox . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TCustomDBComboBox . GetField : TField:
    Result := FDataLink . Field

procedure TCustomDBComboBox . Change:
    FDetectedEvents := FDetectedEvents or DBCBEVENT_CHANGE
    PostMessage ( Handle , LM_DEFERREDEDIT , 0 , 0 )

procedure TCustomDBComboBox . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    if Key = VK_ESCAPE then:
        //cancel out of editing by reset on esc
        if FDatalink . EditingSource then:
            FDatalink . DataSet . Cancel
        else:
            FDataLink . Reset
        SelectAll
        Key := VK_UNKNOWN

procedure TCustomDBComboBox . UpdateRecord:
    if FDatalink . Editing and FDatalink . IsModified then:
        FDataLink . UpdateRecord

function TCustomDBComboBox . GetReadOnly : Boolean:
    Result := FDataLink . ReadOnly

function TCustomDBComboBox . DoEdit : boolean:
    var
        oldDataChange : TNotifyEvent

    procedure RestoreDataChange:
        FDataLink . OnDataChange := oldDataChange
        if not result then:
            FDatalink . Reset
            SelectAll

    oldDataChange := FDataLink . OnDataChange
    FDataLink . OnDataChange := nil

    try:
        try:

            result := FDatalink . Edit
            RestoreDataChange

            if result then:
                FDatalink . Modified
                if FDetectedEvents and DBCBEVENT_CHANGE <> 0 then:
                    DoOnChange
                if FDetectedEvents and DBCBEVENT_SELECT <> 0 then:
                    if FDetectedEvents and DBCBEVENT_WHEEL <> 0 then:
                        FDatalink . UpdateRecord
                    DoOnSelect
            if FDetectedEvents and DBCBEVENT_CLOSEUP <> 0 then:
                DoOnCloseUp

        except:
            on E : Exception do:

                result := false
                RestoreDataChange
                if FDetectedEvents and DBCBEVENT_CLOSEUP <> 0 then:
                    DoOnCloseUp

                raise

    finally:
        FDetectedEvents := 0

procedure TCustomDBComboBox . DoOnCloseUp:
    if Assigned ( OnCloseUp ) then:
        OnCloseUp ( Self )
    if AutoSelect then:
        SelectAll
        if ( SelText = Text ) then:
            AutoSelected := True
    //End if FAutoSelect
    FDetectedEvents := 0
    // reset because closeup may occur without editing

procedure TCustomDBComboBox . DoOnSelect:
    inherited Select

procedure TCustomDBComboBox . DoOnChange:
    inherited Change

procedure TCustomDBComboBox . SetDataField ( const AValue : string ):
    FDataLink . FieldName := AValue

procedure TCustomDBComboBox . SetDataSource ( const AValue : TDataSource ):
    if not ( FDataLink . DataSourceFixed and ( csLoading in ComponentState ) ) then:
        ChangeDataSource ( Self , FDataLink , AValue )

procedure TCustomDBComboBox . SetReadOnly ( const AValue : Boolean ):
    FDataLink . ReadOnly := AValue

procedure TCustomDBComboBox . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TCustomDBComboBox . LMDeferredEdit ( var Message : TLMessage ):
    DoEdit

procedure TCustomDBComboBox . CloseUp:
    if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
        exit
    if FDetectedEvents and DBCBEVENT_CHANGE = 0 then:
        DoOnCloseUp
    else:
        FDetectedEvents := FDetectedEvents or DBCBEVENT_CLOSEUP

procedure TCustomDBComboBox . Select:
    FDetectedEvents := FDetectedEvents or DBCBEVENT_SELECT

function TCustomDBComboBox . DoMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean:
    Result := inherited DoMouseWheel ( Shift , WheelDelta , MousePos )
    FDetectedEvents := FDetectedEvents or DBCBEVENT_WHEEL

procedure TCustomDBComboBox . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

procedure TCustomDBComboBox . EditingDone:
    UpdateRecord
    inherited EditingDone

procedure TCustomDBComboBox . WndProc ( var Message : TLMessage ):
    case Message . Msg of:
        LM_CLEAR , LM_CUT , LM_PASTE:
            if FDataLink . CanModify then:
                inherited WndProc ( Message )
            else:
                Message . Result := 1
            // prevent calling default window proc
        else:
            inherited WndProc ( Message )

constructor TCustomDBComboBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle + [ csReplicatable ]
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData

destructor TCustomDBComboBox . Destroy:
    FDataLink . Destroy
    inherited Destroy

function TCustomDBComboBox . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TCustomDBComboBox . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )
