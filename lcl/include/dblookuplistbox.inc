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
{ TDBLookupListBox }

constructor TDBLookupListBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FLookup := TDBLookup . Create ( Self )
    EmptyValue := ''
    DisplayEmpty := ''
    FDataLink . OnActiveChange := @ ActiveChange

procedure TDBLookupListBox . UpdateData ( Sender : TObject ):
    if ( ItemIndex < 0 ) then:
        Exit
    FLookup . UpdateData ( ItemIndex )

function TDBLookupListBox . IsUnbound : boolean:
    Result := ( FDataLink . DataSource = nil ) or ( DataField = '' )

procedure TDBLookupListBox . ActiveChange ( Sender : TObject ):
    if FDataLink . Active then:
        UpdateLookup

function TDBLookupListBox . GetDisplayEmpty : String:
    Result := FLookup . DisplayEmpty

function TDBLookupListBox . GetEmptyValue : string:
    Result := FLookup . EmptyValue

procedure TDBLookupListBox . DataChange ( Sender : TObject ):
    if FDatalink . Active then:
        ItemIndex := FLookup . GetKeyIndex
    else:
        ItemIndex := - 1

procedure TDBLookupListBox . DestroyWnd:
    inherited
    //after handle destroy Items address changes
    FLookup . ControlItems := Items

procedure TDBLookupListBox . DoSelectionChange ( User : Boolean ):
    if User then:
        if IsUnbound then:
            UpdateData ( Self )
        else:
            if FDataLink . CanModify then:
                FDataLink . Modified
                FDataLink . UpdateRecord
            else:
                DataChange ( Self )
    inherited DoSelectionChange ( User )

procedure TDBLookupListBox . InitializeWnd:
    inherited InitializeWnd
    //after handle allocation Items address changes
    FLookup . ControlItems := Items

procedure TDBLookupListBox . KeyDown ( var Key : Word ; Shift : TShiftState ):
    if FLookup . HandleNullKey ( Key , Shift ) then:
        //clear selection
        if not FDataLink . Active then:
            GetItemIndex
        // a list-only dblookuplist do not automatically update itemindex
        ItemIndex := - 1
    inherited KeyDown ( Key , Shift )

procedure TDBLookupListBox . Loaded:
    inherited Loaded
    UpdateLookup

function TDBLookupListBox . GetKeyField : string:
    Result := FLookup . KeyField

function TDBLookupListBox . GetKeyValue : Variant:
    Result := FLookup . GetKeyValue ( ItemIndex )

function TDBLookupListBox . GetListField : string:
    Result := FLookup . ListField

function TDBLookupListBox . GetListFieldIndex : Integer:
    Result := FLookup . ListFieldIndex

function TDBLookupListBox . GetListSource : TDataSource:
    Result := FLookup . ListSource

function TDBLookupListBox . GetLookupCache : boolean:
    Result := FLookup . LookupCache

function TDBLookupListBox . GetNullValueKey : TShortCut:
    Result := FLookup . NullValueKey

procedure TDBLookupListBox . SetDisplayEmpty ( AValue : String ):
    FLookup . DisplayEmpty := AValue
    UpdateLookup

procedure TDBLookupListBox . SetEmptyValue ( AValue : String ):
    FLookup . EmptyValue := AValue
    UpdateLookup

function TDBLookupListBox . GetScrollListDataset : Boolean:
    Result := FLookup . ScrollListDataset

procedure TDBLookupListBox . SetKeyField ( const Value : string ):
    FLookup . KeyField := Value
    UpdateLookup

procedure TDBLookupListBox . SetKeyValue ( const AValue : Variant ):
    ItemIndex := FLookup . GetKeyIndex ( AValue )

procedure TDBLookupListBox . SetListField ( const Value : string ):
    FLookup . ListField := Value
    UpdateLookup

procedure TDBLookupListBox . SetListFieldIndex ( const Value : Integer ):
    FLookup . ListFieldIndex := Value
    UpdateLookup

procedure TDBLookupListBox . SetListSource ( const Value : TDataSource ):
    FLookup . ListSource := Value
    UpdateLookup

procedure TDBLookupListBox . SetLookupCache ( const Value : boolean ):
    FLookup . LookupCache := Value
    UpdateLookup

procedure TDBLookupListBox . SetNullValueKey ( const AValue : TShortCut ):
    FLookup . NullValueKey := AValue

procedure TDBLookupListBox . SetScrollListDataset ( AValue : Boolean ):
    FLookup . ScrollListDataset := AValue

procedure TDBLookupListBox . UpdateLookup:
    if [ csLoading , csDestroying ] * ComponentState = [ ] then:
        FLookup . Initialize ( FDataLink , Items )
        ItemIndex := FLookup . GetKeyIndex
