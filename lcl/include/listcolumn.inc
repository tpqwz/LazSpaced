{%MainUnit ../comctrls.pp}
{ $Id$

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------}
{   TListColumn                                                                }
{------------------------------------------------------------------------------}

procedure TListColumn . Assign ( ASource : TPersistent ):
    var
        Col : TListColumn
    if ASource is TListColumn then:
        Col := TListColumn ( ASource )
        FAlignment := Col . Alignment
        FAutoSize := Col . AutoSize
        FCaption := Col . Caption
        FMaxWidth := Col . MaxWidth
        FMinWidth := Col . MinWidth
        FVisible := Col . Visible
        FWidth := Col . Width
        Changed ( False )
    else:
        inherited Assign ( ASource )

constructor TListColumn . Create ( ACollection : TCollection ):
    FAlignment := taLeftJustify
    FCaption := ''
    FWidth := 50
    FVisible := True
    FMinWidth := 0
    FMaxWidth := 0
    FAutoSize := False
    FTag := 0
    FImageIndex := - 1
    inherited Create ( ACollection )

    if not WSUpdateAllowed then:
        Exit
    WSCreateColumn

destructor TListColumn . Destroy:
    var
        Columns : TListColumns
        idx : Integer
        UpdAllowed : Boolean
        LV : TCustomListView
    idx := Index
    UpdAllowed := WSUpdateAllowed

    if Collection is TListColumns then:
        Columns := TListColumns ( Collection )
        if Columns . FItemNeedsUpdate = Self then:
            Columns . FItemNeedsUpdate := nil
    inherited Destroy

    // MWE: I don't think a changed is needed here
    //Changed(False);

    if not UpdAllowed then:
        Exit

    LV := Columns . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnDelete ( LV , Idx )

procedure TListColumn . WSCreateColumn:
    var
        LV : TCustomListView
        WSC : TWSCustomListViewClass
    LV := TListColumns ( Collection ) . FOwner
    WSC := TWSCustomListViewClass ( LV . WidgetSetClass )
    WSC . ColumnInsert ( LV , Index , Self )
    WSC . ColumnSetAlignment ( LV , Index , Self , FAlignment )
    WSC . ColumnSetAutosize ( LV , Index , Self , FAutosize )
    WSC . ColumnSetCaption ( LV , Index , Self , FCaption )
    WSC . ColumnSetMaxWidth ( LV , Index , Self , FMaxWidth )
    WSC . ColumnSetMinWidth ( LV , Index , Self , FMinWidth )
    if FAutoSize then:
        WSC . ColumnSetAutosize ( LV , Index , Self , FAutosize )
    else:
        WSC . ColumnSetWidth ( LV , Index , Self , FWidth )
    WSC . ColumnSetImage ( LV , Index , Self , FImageIndex )
    WSC . ColumnSetVisible ( LV , Index , Self , FVisible )
    if FSortIndicator <> siNone then:
        WSC . ColumnSetSortIndicator ( LV , Index , Self , FSortIndicator )

procedure TListColumn . WSDestroyColumn:
    var
        LV : TCustomListView
    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnDelete ( LV , Index )

function TListColumn . WSUpdateAllowed : Boolean:
    Result := ( Collection <> nil ) and ( TListColumns ( Collection ) . FOwner <> nil ) and TListColumns ( Collection ) . FOwner . HandleAllocated and not ( csReading in TListColumns ( Collection ) . FOwner . ComponentState ) and not ( csDestroying in TListColumns ( Collection ) . FOwner . ComponentState )

function TListColumn . WSReadAllowed : Boolean:
    Result := ( Collection <> nil ) and ( TListColumns ( Collection ) . FOwner <> nil ) and TListColumns ( Collection ) . FOwner . HandleAllocated and ( [ csReading , csLoading ] * TListColumns ( Collection ) . FOwner . ComponentState = [ ] ) and not ( wcfInitializing in TCustomListView ( TListColumns ( Collection ) . FOwner ) . FWinControlFlags )

function TListColumn . GetWidth : TWidth:
    var
        LV : TCustomListView
        WSWidth : integer
    if WSReadAllowed then:
        LV := TListColumns ( Collection ) . FOwner
        WSWidth := TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnGetWidth ( LV , Index , Self )
        // update stored width
        if WSWidth >= 0 then:
            FWidth := WSWidth
    Result := FWidth

procedure TListColumn . SetSortIndicator ( AValue : TSortIndicator ):
    var
        LV : TCustomListView
    if FSortIndicator = AValue then:
        Exit
    FSortIndicator := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetSortIndicator ( LV , Index , Self , FSortIndicator )

procedure TListColumn . SetAlignment ( const AValue : TAlignment ):
    var
        LV : TCustomListView
    if FAlignment = AValue then:
        Exit
    FAlignment := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetAlignment ( LV , Index , Self , FAlignment )

procedure TListColumn . SetCaption ( const AValue : TTranslateString ):
    var
        LV : TCustomListView
    if AValue = FCaption then:
        Exit
    FCaption := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetCaption ( LV , Index , Self , FCaption )
    if FAutoSize then:
        TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetAutosize ( LV , Index , Self , FAutosize )

procedure TListColumn . SetWidth ( const AValue : TWidth ):
    var
        LV : TCustomListView
        W : TWidth
    W := AValue
    if ( MinWidth > 0 ) and ( W < MinWidth ) then:
        W := MinWidth
    else if ( MaxWidth > 0 ) and ( W > MaxWidth ) then:
        W := MaxWidth
    if Width = W then:
        Exit
    // compare with Width instead of FWidth - FWidth is not updated from the WS automatically
    FWidth := W
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    if ( LV <> nil ) or ( LV . WidgetsetClass <> nil ) then:
        // Avoids crash
        TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetWidth ( LV , Index , Self , FWidth )

procedure TListColumn . SetMaxWidth ( const AValue : TWidth ):
    var
        LV : TCustomListView
    if FMaxWidth = AValue then:
        Exit
    FMaxWidth := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetMaxWidth ( LV , Index , Self , FMaxWidth )

procedure TListColumn . SetMinWidth ( const AValue : TWidth ):
    var
        LV : TCustomListView
    if FMinWidth = AValue then:
        Exit
    FMinWidth := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetMinWidth ( LV , Index , Self , FMinWidth )

procedure TListColumn . SetAutoSize ( const AValue : Boolean ):
    var
        LV : TCustomListView
    if FAutoSize = AValue then:
        Exit
    FAutoSize := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetAutosize ( LV , Index , Self , FAutosize )

procedure TListColumn . SetImageIndex ( const AValue : TImageIndex ):
    var
        LV : TCustomListView
    if FImageIndex = AValue then:
        Exit
    FImageIndex := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetImage ( LV , Index , Self , FImageIndex )

procedure TListColumn . SetIndex ( AValue : Integer ):
    var
        OldIndex : Integer
        LV : TCustomListView
    OldIndex := Index
    inherited
    if OldIndex = Index then:
        Exit
    if not WSUpdateAllowed then:
        Exit
    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnMove ( LV , OldIndex , Index , Self )
    { ToDo: Find a way to update columns in the actual ListView. LV.Update; does not work.
    Why doesn't the widgetset call do it? TStatusPanel.SetIndex updates its panels.
    This is an issue when moving items in the collection property editor. }

function TListColumn . GetDisplayName : string:
    Result := Caption
    if Result = '' then:
        Result := inherited GetDisplayName

function TListColumn . GetStoredWidth : Integer:
    Result := FWidth

procedure TListColumn . SetVisible ( const AValue : Boolean ):
    var
        LV : TCustomListView
    if FVisible = AValue then:
        Exit
    FVisible := AValue
    Changed ( False )
    if not WSUpdateAllowed then:
        Exit

    LV := TListColumns ( Collection ) . FOwner
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ColumnSetVisible ( LV , Index , Self , FVisible )
