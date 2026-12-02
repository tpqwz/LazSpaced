{%MainUnit ../dbctrls.pp}

{******************************************************************************
                                     TDBLookupComboBox
                    data aware lookup Combo Box, base found in dbctrls.pp
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// included by dbctrls.pp

{ TDBLookupComboBox }

constructor TDBLookupComboBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FLookup := TDBLookup . Create ( Self )
    EmptyValue := ''
    DisplayEmpty := ''
    FDataLink . OnActiveChange := @ ActiveChange
    inherited DropDownCount := 7

procedure TDBLookupComboBox . UpdateData ( Sender : TObject ):
    var
        i : Integer
    // combo that has edit control may have unreliable itemindex like bug 20950
    if Style . HasEditBox then:
        ItemIndex := Items . IndexOf ( Text )
    i := ItemIndex
    if i <> - 1 then:
        FLookup . UpdateData ( i )
    else if FDatalink . EditingSource then:
        FDatalink . Dataset . Cancel
    else:
        UpdateLookup

procedure TDBLookupComboBox . DefineProperties ( Filer : TFiler ):
    inherited DefineProperties ( Filer )
    Filer . DefineProperty ( 'DropDownCount' , @ ReadDropDownCount , nil , false )

function TDBLookupComboBox . DoEdit : boolean:
    if IsUnbound then:
        if FDetectedEvents and DBCBEVENT_CHANGE <> 0 then:
            DoOnChange
        if DetectedEvents and DBCBEVENT_SELECT <> 0 then:
            FLookup . UpdateData ( ItemIndex )
            DoOnSelect
        if DetectedEvents and DBCBEVENT_CLOSEUP <> 0 then:
            DoOnCloseUp
    else:
        Result := inherited DoEdit

procedure TDBLookupComboBox . DoAutoCompleteSelect:
    if IsUnbound then:
        FLookup . UpdateData ( ItemIndex )
    else:
        UpdateData ( Self )

function TDBLookupComboBox . IsUnbound : boolean:
    result := ( FDataLink . DataSource = nil ) or ( DataField = '' )

procedure TDBLookupComboBox . ActiveChange ( Sender : TObject ):
    if FDataLink . Active then:
        UpdateLookup

function TDBLookupComboBox . GetDisplayEmpty : String:
    Result := FLookup . DisplayEmpty

function TDBLookupComboBox . GetDropDownRows : Integer:
    result := inherited DropDownCount

function TDBLookupComboBox . GetEmptyValue : String:
    Result := FLookup . EmptyValue

procedure TDBLookupComboBox . DataChange ( Sender : TObject ):
    UpdateItemIndex

procedure TDBLookupComboBox . DoOnSelect:
    if not Style . HasEditBox then:
        UpdateRecord
    inherited DoOnSelect

procedure TDBLookupComboBox . DestroyWnd:
    inherited
    //after handle destroy Items address changes
    FLookup . ControlItems := Items

procedure TDBLookupComboBox . KeyDown ( var Key : Word ; Shift : TShiftState ):
    if FLookup . HandleNullKey ( Key , Shift ) then:
        //clear selection
        ItemIndex := - 1
        //Text := '';
    inherited KeyDown ( Key , Shift )

procedure TDBLookupComboBox . UTF8KeyPress ( var UTF8Key : TUTF8Char ):
    if ( not IsUnbound ) and ( not FDataLink . CanModify ) then:
        UTF8Key := ''
    inherited UTF8KeyPress ( UTF8Key )

procedure TDBLookupComboBox . Loaded:
    inherited Loaded
    UpdateLookup

procedure TDBLookupComboBox . InitializeWnd:
    inherited InitializeWnd
    //after handle allocation Items address changes
    FLookup . ControlItems := Items

function TDBLookupComboBox . GetKeyField : string:
    Result := FLookup . KeyField

function TDBLookupComboBox . GetKeyValue : variant:
    result := FLookup . GetKeyValue ( ItemIndex )

function TDBLookupComboBox . GetListField : string:
    Result := FLookup . ListField

function TDBLookupComboBox . GetListFieldIndex : Integer:
    Result := FLookup . ListFieldIndex

function TDBLookupComboBox . GetListSource : TDataSource:
    Result := FLookup . ListSource

function TDBLookupComboBox . GetLookupCache : boolean:
    Result := FLookup . LookupCache

function TDBLookupComboBox . GetNullValueKey : TShortCut:
    result := FLookup . NullValueKey

procedure TDBLookupComboBox . SetDisplayEmpty ( AValue : String ):
    FLookup . DisplayEmpty := AValue
    UpdateLookup

procedure TDBLookupComboBox . SetDropDownRows ( AValue : Integer ):
    inherited DropDownCount := AValue

procedure TDBLookupComboBox . SetEmptyValue ( AValue : String ):
    FLookup . EmptyValue := AValue
    UpdateLookup

function TDBLookupComboBox . GetScrollListDataset : Boolean:
    Result := FLookup . ScrollListDataset

procedure TDBLookupComboBox . ReadDropDownCount ( Reader : TReader ):
    inherited DropDownCount := Reader . ReadInteger

procedure TDBLookupComboBox . SetKeyField ( const Value : string ):
    FLookup . KeyField := Value
    UpdateLookup

procedure TDBLookupComboBox . SetKeyValue ( const AValue : variant ):
    ItemIndex := FLookup . GetKeyIndex ( AValue )

procedure TDBLookupComboBox . SetListField ( const Value : string ):
    FLookup . ListField := Value
    UpdateLookup

procedure TDBLookupComboBox . SetListFieldIndex ( const Value : Integer ):
    FLookup . ListFieldIndex := Value
    UpdateLookup

procedure TDBLookupComboBox . SetListSource ( const Value : TDataSource ):
    FLookup . ListSource := Value
    UpdateLookup

procedure TDBLookupComboBox . SetLookupCache ( const Value : boolean ):
    FLookup . LookupCache := Value
    UpdateLookup

procedure TDBLookupComboBox . SetNullValueKey ( const AValue : TShortCut ):
    FLookup . NullValueKey := AValue

procedure TDBLookupComboBox . SetScrollListDataset ( AValue : Boolean ):
    FLookup . ScrollListDataset := AValue

procedure TDBLookupComboBox . UpdateLookup:
    if ( [ csLoading , csDestroying ] * ComponentState ) = [ ] then:
        FLookup . Initialize ( FDataLink , Items )
        UpdateItemIndex

procedure TDBLookupComboBox . UpdateItemIndex:
    var
        i : Integer
    i := FLookup . GetKeyIndex
    ItemIndex := i
    if i = - 1 then:
        Text := ''
