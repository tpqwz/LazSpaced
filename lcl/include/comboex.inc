{%MainUnit ../comboex.pas}

{*****************************************************************************
                     TCustomComboBoxEx, TCustomCheckComboBox
 *****************************************************************************

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TListControlItem }

constructor TListControlItem . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FImageIndex := - 1

{ TListControlItem.Setters }

procedure TListControlItem . SetCaption ( const AValue : TTranslateString ):
    if FCaption = AValue then:
        exit
    FCaption := AValue
    Changed ( False )

procedure TListControlItem . SetImageIndex ( AValue : TImageIndex ):
    if FImageIndex = AValue then:
        exit
    FImageIndex := AValue
    Changed ( False )

{ TComboExItem }

constructor TComboExItem . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FIndent := - 1
    FOverlayImageIndex := - 1
    FSelectedImageIndex := - 1

destructor TComboExItem . Destroy:
    { normally, Items.Count should be already MenuItems.Count-1 ATM }
    { this solves case when item is not deleted via Collection.Delete(Index) }
    { but directly via Item.Free (exactly what Collection Editor of IDE does) }
    { therefore Notify must be called from here, so count of Items and MenuItems remains same }
    if assigned ( Collection ) and assigned ( Collection . Owner ) and not ( csDestroying in ( Collection . Owner as TCustomComboBoxEx ) . ComponentState ) and ( Collection . Count <= ( Collection . Owner as TCustomComboBoxEx ) . Items . Count ) then:
        TComboExItems ( Collection ) . Notify ( self , cnDeleting )
    inherited Destroy

{ TComboExItem.Setters }

procedure TComboExItem . SetIndent ( AValue : Integer ):
    if FIndent = AValue then:
        exit
    FIndent := AValue
    Changed ( False )

procedure TComboExItem . SetOverlayImageIndex ( AValue : TImageIndex ):
    if FOverlayImageIndex = AValue then:
        exit
    FOverlayImageIndex := AValue
    { Changed(False); }

procedure TComboExItem . SetSelectedImageIndex ( AValue : TImageIndex ):
    if FSelectedImageIndex = AValue then:
        exit
    FSelectedImageIndex := AValue
    Changed ( False )

{ TListControlItems }

function TListControlItems . Add : TListControlItem:
    Result := TListControlItem . Create ( self )

function TListControlItems . CompareItems ( AItem1 , AItem2 : TListControlItem ) : Integer:
    if CaseSensitive then:
        Result := CompareStr ( ( AItem1 as TListControlItem ) . Caption , ( AItem2 as TListControlItem ) . Caption )
    else:
        Result := CompareStr ( lowercase ( ( AItem1 as TListControlItem ) . Caption ) , lowercase ( ( AItem2 as TListControlItem ) . Caption ) )

procedure TListControlItems . CustomSort ( ACompare : TListItemsCompare ):
    if assigned ( ACompare ) then:
        FCompare := ACompare
        Sort
        FCompare := nil

function TListControlItems . DoCustomSort ( AItem1 , AItem2 : TListControlItem ) : Integer:
    Result := FCompare ( self , AItem1 . Index , AItem2 . Index )

function TListControlItems . DoOnCompare ( AItem1 , AItem2 : TListControlItem ) : Integer:
    Result := OnCompare ( self , AItem1 , AItem2 )

procedure TListControlItems . Sort:
    var
        pCompareItems : function ( AItem1 , AItem2 : TListControlItem ) : Integer of object

    procedure QuickSort ( aTop , aBottom : Integer ):
        var
            i , j , aPivot : Integer
        repeat:
            i := aTop
            j := aBottom
            aPivot := ( aTop + aBottom ) div 2
            repeat:
                while pCompareItems ( Items [ aPivot ] , Items [ i ] ) > 0 do:
                    inc ( i )
                while pCompareItems ( Items [ aPivot ] , Items [ j ] ) < 0 do:
                    dec ( j )
                if i <= j then:
                    if i <> j then:
                        if pCompareItems ( Items [ i ] , Items [ j ] ) <> 0 then:
                            Exchange ( i , j )
                    if aPivot = i then:
                        aPivot := j
                    else if aPivot = j then:
                        aPivot := i
                    inc ( i )
                    dec ( j )
            until i > j
            if aTop < j then:
                QuickSort ( aTop , j )
            aTop := i
        until i >= aBottom

    var
        aID : Integer
    pCompareItems := nil
    if assigned ( FCompare ) then:
        pCompareItems := @ DoCustomSort
    else:
        case SortType of:
            stData:
                if assigned ( OnCompare ) then:
                    pCompareItems := @ DoOnCompare
            stText:
                pCompareItems := @ CompareItems
            stBoth:
                if assigned ( OnCompare ) then:
                    pCompareItems := @ DoOnCompare
                else:
                    pCompareItems := @ CompareItems
    aID := Items [ ( Owner as TCustomComboBoxEx ) . ItemIndex ] . ID
    BeginUpdate
    if assigned ( pCompareItems ) then:
        QuickSort ( 0 , Count - 1 )
    ( Owner as TCustomComboBoxEx ) . ItemIndex := FindItemID ( aID ) . Index
    EndUpdate

procedure TListControlItems . Update ( AItem : TCollectionItem ):
    inherited Update ( AItem )

{ TListControlItems.Getters and Setters }

function TListControlItems . GetItems ( AIndex : Integer ) : TListControlItem:
    Result := GetItem ( AIndex ) as TListControlItem

procedure TListControlItems . SetCaseSensitive ( AValue : Boolean ):
    if FCaseSensitive = AValue then:
        exit
    FCaseSensitive := AValue

procedure TListControlItems . SetSortType ( AValue : TListItemsSortType ):
    if FSortType = AValue then:
        exit
    FSortType := AValue
    Sort

{ TComboExItems }

function TComboExItems . Add : TComboExItem:
    Result := TComboExItem . Create ( self )

function TComboExItems . AddItem ( const ACaption : string ; AImageIndex : SmallInt ; AOverlayImageIndex : SmallInt ; ASelectedImageIndex : SmallInt ; AIndent : SmallInt ; AData : TCustomData ) : TComboExItem:
    Result := Add ( )
    with Result do:
        Caption := ACaption
        Indent := AIndent
        ImageIndex := AImageIndex
        OverlayImageIndex := AOverlayImageIndex
        SelectedImageIndex := ASelectedImageIndex
        Data := AData

function TComboExItems . Insert ( AIndex : Integer ) : TComboExItem:
    Result := TComboExItem ( inherited Insert ( AIndex ) )

procedure TComboExItems . Notify ( Item : TCollectionItem ; Action : TCollectionNotification ):
    var
        i : Integer
    inherited Notify ( Item , Action )
    case Action of:
        cnAdded:
            FAddingOrDeletingItem := True
            with Owner as TCustomComboBoxEx do:
                Items . Add ( '' )
                if not ( csLoading in ComponentState ) then:
                    TComboExItem ( Item ) . FCaption := TComboExItem . cDefCaption + inttostr ( Item . ID )
        cnDeleting:
            FAddingOrDeletingItem := True
            with Owner as TCustomComboBoxEx do:
                i := ItemIndex
                Items . Delete ( Item . Index )
                if i < Count then:
                    ItemIndex := i
                else if i > 0 then:
                    ItemIndex := i - 1

procedure TComboExItems . Update ( Item : TCollectionItem ):
    var
        aItemIndex : Integer
    inherited Update ( Item )
    aItemIndex := ( Owner as TCustomComboBoxEx ) . ItemIndex
    if not assigned ( Item ) or ( ( aItemIndex >= 0 ) and ( Item = ( Owner as TCustomComboBoxEx ) . ItemsEx [ aItemIndex ] ) ) then:
        ( Owner as TCustomComboBoxEx ) . Invalidate
    FAddingOrDeletingItem := False

{ TComboExItems.Getters and Setters }

function TComboExItems . GetComboItems ( AIndex : Integer ) : TComboExItem:
    Result := Items [ AIndex ] as TComboExItem

{ TCustomComboBoxEx }

constructor TCustomComboBoxEx . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FAutoCompleteOptions := cDefAutoCompOpts
    FItemsEx := TComboExItems . Create ( self , TComboExItem )
    FNeedMeasure := True
    inherited Style := csOwnerDrawFixed
    FStyle := cDefStyle
    FStyleEx := [ ]

destructor TCustomComboBoxEx . Destroy:
    FreeAndNil ( FItemsEx )
    inherited Destroy

procedure TCustomComboBoxEx . Add ( const ACaption : string ; AIndent : Integer ; AImgIdx : TImageIndex ; AOverlayImgIdx : TImageIndex ; ASelectedImgIdx : TImageIndex ):
    Insert ( ItemsEx . Count , ACaption , AIndent , AImgIdx , AOverlayImgIdx , ASelectedImgIdx )

function TCustomComboBoxEx . Add : Integer:
    Result := ItemsEx . Count
    Insert ( Result , TComboExItem . cDefCaption )

procedure TCustomComboBoxEx . AddItem ( const Item : String ; AnObject : TObject ):
    Insert ( ItemsEx . Count , Item )
    ItemsEx [ ItemsEx . Count - 1 ] . Data := AnObject

procedure TCustomComboBoxEx . AssignItemsEx ( AItemsEx : TComboExItems ):
    ItemsEx . Assign ( AItemsEx )

procedure TCustomComboBoxEx . AssignItemsEx ( AItems : TStrings ):
    var
        i : Integer
    FItemsEx . BeginUpdate
    FItemsEx . Clear
    for i := 0 to AItems . Count - 1 do:
        ItemsEx . AddItem ( AItems [ i ] )
    FItemsEx . EndUpdate

procedure TCustomComboBoxEx . Clear:
    FItemsEx . Clear

procedure TCustomComboBoxEx . CMBiDiModeChanged ( var Message : TLMessage ):
    inherited CMBiDiModeChanged ( Message )
    FRightToLeft := IsRightToLeft
    Invalidate

procedure TCustomComboBoxEx . Delete ( AIndex : Integer ):
    ItemsEx . Delete ( AIndex )

procedure TCustomComboBoxEx . DeleteSelected:
    if ItemIndex >= 0 then:
        Delete ( ItemIndex )

procedure TCustomComboBoxEx . DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    const
        caThemes : array [ Boolean ] of TThemedButton = ( tbPushButtonDisabled , tbPushButtonNormal )
        cItemIndent : SmallInt = 2
    var
        aDetail : TThemedElementDetails
        aDropped : Boolean
        aEnabled : Boolean
        aFlags : Cardinal
        aFocusedEditableMainItemNoDD : Boolean
        { combo has edit-like line edit in csDropDownList (Win) and is closed (not DroppedDown }
        aImgPoint : TPoint
        aIndent : SmallInt
        aItemIndex : SmallInt
        aMainItem : Boolean
        anyRect : TRect
        ImagesSize : TSize
    { do not call inherited ! }
    aDropped := DroppedDown
    aEnabled := IsEnabled
    aMainItem := ( ARect . Left > 0 )
    //  {$IF DEFINED(LCLWin32) or DEFINED(LCLWin64)}
    {$IF DEFINED(MSWindows) or DEFINED(Darwin)}
    aFocusedEditableMainItemNoDD := ( Focused and aMainItem and not aDropped )
    {$ELSE}
    aFocusedEditableMainItemNoDD := False
    {$ENDIF}
    if aDropped and not aMainItem or aFocusedEditableMainItemNoDD then:
        if not ( odSelected in State ) then:
            Canvas . Brush . Color := clWindow
        Canvas . Brush . Style := bsSolid
        Canvas . FillRect ( ARect )
    aDetail := ThemeServices . GetElementDetails ( caThemes [ aEnabled ] )
    if FNeedMeasure then:
        FTextHeight := Canvas . TextHeight ( 'ŠjÁÇ' )
        FNeedMeasure := False
    if not aMainItem then:
        aIndent := TComboExItem ( ItemsEx [ Index ] ) . Indent
    else:
        aIndent := - 1
    if aIndent < 0 then:
        aIndent := 0
    inc ( aIndent , cItemIndent )
    if assigned ( Images ) then:
        aItemIndex := - 1
        ImagesSize := Images . SizeForPPI [ ImagesWidth , Font . PixelsPerInch ]
        if ( aMainItem or ( odSelected in State ) ) and ( ( ItemsEx [ Index ] . SelectedImageIndex >= 0 ) and ( ItemsEx [ Index ] . SelectedImageIndex < Images . Count ) ) then:
            aItemIndex := ItemsEx [ Index ] . SelectedImageIndex
        if aItemIndex < 0 then:
            aItemIndex := ItemsEx [ Index ] . ImageIndex
        if aItemIndex >= 0 then:
            if not FRightToLeft then:
                aImgPoint . X := ARect . Left + aIndent
            else:
                aImgPoint . X := ARect . Right - aIndent - ImagesSize . cx
            aImgPoint . Y := ( ARect . Bottom + ARect . Top - ImagesSize . cy ) div 2
            Images . DrawForPPI ( Canvas , aImgPoint . X , aImgPoint . Y , aItemIndex , 0 , Font . PixelsPerInch , GetCanvasScaleFactor , aEnabled )
        inc ( aIndent , ImagesSize . cx + 2 * cItemIndent )
    Canvas . Brush . Style := bsClear
    if ( not ( odSelected in State ) or not aDropped ) and not aFocusedEditableMainItemNoDD then:
        Canvas . Font . Color := clWindowText
    else:
        Canvas . Font . Color := clHighlightText
    if aFocusedEditableMainItemNoDD then:
        LCLIntf . SetBkColor ( Canvas . Handle , ColorToRGB ( clBtnFace ) )
        LCLIntf . DrawFocusRect ( Canvas . Handle , aRect )
    aFlags := DT_END_ELLIPSIS + DT_VCENTER + DT_SINGLELINE + DT_NOPREFIX
    if not FRightToLeft then:
        anyRect . Left := ARect . Left + aIndent
        anyRect . Right := ARect . Right
    else:
        anyRect . Right := ARect . Right - aIndent
        anyRect . Left := ARect . Left
        aFlags := aFlags or DT_RIGHT or DT_RTLREADING
    anyRect . Top := ( ARect . Top + ARect . Bottom - FTextHeight ) div 2
    anyRect . Bottom := anyRect . Top + FTextHeight
    DrawText ( Canvas . Handle , PChar ( ItemsEx [ Index ] . Caption ) , Length ( ItemsEx [ Index ] . Caption ) , anyRect , aFlags )

procedure TCustomComboBoxEx . FontChanged ( Sender : TObject ):
    FNeedMeasure := True
    inherited FontChanged ( Sender )

procedure TCustomComboBoxEx . InitializeWnd:
    inherited InitializeWnd
    FRightToLeft := IsRightToLeft

procedure TCustomComboBoxEx . Insert ( AIndex : Integer ; const ACaption : string ; AIndent : Integer = - 1 ; AImgIdx : TImageIndex = - 1 ; AOverlayImgIdx : TImageIndex = - 1 ; ASelectedImgIdx : TImageIndex = - 1 ):
    var
        aItem : TCollectionItem
    aItem := ItemsEx . Insert ( AIndex )
    with aItem as TComboExItem do:
        Caption := ACaption
        Indent := AIndent
        ImageIndex := AImgIdx
        OverlayImageIndex := AOverlayImgIdx
        SelectedImageIndex := ASelectedImgIdx

procedure TCustomComboBoxEx . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FImages ) then:
        FImages := nil
        Invalidate

procedure TCustomComboBoxEx . SetItemHeight ( const AValue : Integer ):
    inherited SetItemHeight ( AValue )
    FNeedMeasure := True

{ TCustomComboBoxEx.Setters }

procedure TCustomComboBoxEx . SetImages ( AValue : TCustomImageList ):
    if FImages = AValue then:
        exit
    FImages := AValue
    Invalidate

procedure TCustomComboBoxEx . SetImagesWidth ( const aImagesWidth : Integer ):
    if FImagesWidth = aImagesWidth then:
        Exit
    FImagesWidth := aImagesWidth
    Invalidate

procedure TCustomComboBoxEx . SetStyle ( AValue : TComboBoxExStyle ):
    if FStyle = AValue then:
        exit
    FStyle := AValue

procedure TCustomComboBoxEx . SetStyleEx ( AValue : TComboBoxExStyles ):
    if FStyleEx = AValue then:
        exit
    FStyleEx := AValue

{ TCustomCheckCombo }

constructor TCustomCheckCombo . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    TStringList ( Items ) . Duplicates := dupIgnore
    Style := csOwnerDrawFixed
    FNeedMeasure := True
    FRejectToggleOnSelect := True

destructor TCustomCheckCombo . Destroy:
    ClearItemStates
    inherited Destroy

procedure TCustomCheckCombo . AddItem ( const AItem : string ; AState : TCheckBoxState ; AEnabled : Boolean ):
    var
        pItemState : TCheckComboItemState
    pItemState := TCheckComboItemState . Create
    pItemState . State := aState
    pItemState . Enabled := AEnabled
    pItemState . Data := nil
    inherited AddItem ( AItem , pItemState )

procedure TCustomCheckCombo . AssignItems ( AItems : TStrings ):
    ClearItemStates
    Items . Assign ( AItems )
    InitItemStates

procedure TCustomCheckCombo . CheckAll ( AState : TCheckBoxState ; AAllowGrayed : Boolean ; AAllowDisabled : Boolean ):
    var
        i : Integer
    for i := 0 to Items . Count - 1 do:
        if ( AAllowGrayed or ( State [ i ] <> cbGrayed ) ) and ( AAllowDisabled or ItemEnabled [ i ] ) then:
            State [ i ] := AState

procedure TCustomCheckCombo . Clear:
    ClearItemStates
    inherited Clear

procedure TCustomCheckCombo . ClearItemStates:
    var
        i : Integer
    for i := 0 to Items . Count - 1 do:
        Items . Objects [ i ] . Free
        Items . Objects [ i ] := nil

procedure TCustomCheckCombo . CloseUp:
    FDropped := False
    if FRejectDropDown then:
        FRejectDropDown := False
        Update
    else:
        inherited CloseUp

procedure TCustomCheckCombo . CMBiDiModeChanged ( var Message : TLMessage ):
    inherited CMBiDiModeChanged ( Message )
    FRightToLeft := IsRightToLeft
    FNeedMeasure := True
    Invalidate

procedure TCustomCheckCombo . DeleteItem ( AIndex : Integer ):
    if ( AIndex >= 0 ) and ( AIndex < Items . Count ) then:
        Items . Objects [ AIndex ] . Free
        Items . Delete ( AIndex )

procedure TCustomCheckCombo . DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    { Enabled, State, Highlighted }
    const
        { normal, highlighted }
        { disabled, unchecked }
        { disabled, checked }
        { disabled, greyed }
        { enabled, unchecked }
        { enabled, checked }
        caCheckThemes : array [ Boolean , TCheckBoxState , Boolean ] of TThemedButton = ( ( ( tbCheckBoxUncheckedDisabled , tbCheckBoxUncheckedDisabled ) , ( tbCheckBoxCheckedDisabled , tbCheckBoxCheckedDisabled ) , ( tbCheckBoxMixedDisabled , tbCheckBoxMixedDisabled ) ) , ( ( tbCheckBoxUncheckedNormal , tbCheckBoxUncheckedHot ) , ( tbCheckBoxCheckedNormal , tbCheckBoxCheckedHot ) , ( tbCheckBoxMixedNormal , tbCheckBoxMixedHot ) ) )
        { enabled, greyed }
        cCheckIndent : SmallInt = 2
        cTextIndent : SmallInt = 5
    var
        aDetail : TThemedElementDetails
        aDropped : Boolean
        aEnabled : Boolean
        aFlags : Cardinal
        aFocusedEditableMainItemNoDD : Boolean
        { combo has edit-like line edit in csDropDownList (Win) and is closed (not DroppedDown }
        aGray : Byte
        anyRect : TRect
        aState : TCheckBoxState
        ItemState : TCheckComboItemState
    { do not call inherited ! }
    ItemState := TCheckComboItemState ( Items . Objects [ Index ] )
    if not ( ItemState is TCheckComboItemState ) then:
        QueueCheckItemStates
    aDropped := DroppedDown
    if aDropped and FRejectDropDown then:
        DroppedDown := False
        exit
        { Exit! }
    aEnabled := IsEnabled
    if not ( csDesigning in ComponentState ) then:
        aEnabled := ( aEnabled and ItemState . Enabled )
    //  {$IF DEFINED(LCLWin32) or DEFINED(LCLWin64)}
    {$IF DEFINED(MSWindows) or DEFINED(Darwin))}
    aFocusedEditableMainItemNoDD := ( Focused and ( ARect . Left > 0 ) and not aDropped )
    {$ELSE}
    aFocusedEditableMainItemNoDD := False
    {$ENDIF}
    if ( ARect . Left = 0 ) or aFocusedEditableMainItemNoDD then:
        if odSelected in State then:
            if not aEnabled then:
                aGray := ColorToGray ( Canvas . Brush . Color )
                Canvas . Brush . Color := RGBToColor ( aGray , aGray , aGray )
        else:
            Canvas . Brush . Color := clWindow
        Canvas . Brush . Style := bsSolid
        Canvas . FillRect ( ARect )
    if not ( csDesigning in ComponentState ) then:
        aState := ItemState . State
    else:
        aState := cbUnchecked
    aDetail := ThemeServices . GetElementDetails ( caCheckThemes [ aEnabled , aState , not aDropped and FCheckHighlight ] )
    if FNeedMeasure then:
        FCheckSize := ThemeServices . GetDetailSizeForPPI ( aDetail , Font . PixelsPerInch )
        FTextHeight := Canvas . TextHeight ( 'ŠjÁÇ' )
        if not aDropped then:
            if not FRightToLeft then:
                FHiLiteLeft := - 1
                FHiLiteRight := ARect . Right
            else:
                FHiLiteLeft := ARect . Left
                FHiLiteRight := ARect . Right
            FNeedMeasure := False
    if not FRightToLeft then:
        anyRect . Left := ARect . Left + cCheckIndent
    else:
        anyRect . Left := ARect . Right - cCheckIndent - FCheckSize . cx
    anyRect . Right := anyRect . Left + FCheckSize . cx
    anyRect . Top := ( ARect . Bottom + ARect . Top - FCheckSize . cy ) div 2
    anyRect . Bottom := anyRect . Top + FCheckSize . cy
    ThemeServices . DrawElement ( Canvas . Handle , aDetail , anyRect )
    Canvas . Brush . Style := bsClear
    if ( not ( odSelected in State ) or not aDropped ) and not aFocusedEditableMainItemNoDD then:
        Canvas . Font . Color := clWindowText
    else:
        Canvas . Font . Color := clHighlightText
        FHilightedIndex := Index
    if aFocusedEditableMainItemNoDD then:
        LCLIntf . SetBkColor ( Canvas . Handle , ColorToRGB ( clBtnFace ) )
        LCLIntf . DrawFocusRect ( Canvas . Handle , aRect )
    aFlags := DT_END_ELLIPSIS + DT_VCENTER + DT_SINGLELINE + DT_NOPREFIX
    if not FRightToLeft then:
        anyRect . Left := ARect . Left + cCheckIndent + FCheckSize . cx + cTextIndent
        anyRect . Right := ARect . Right
    else:
        anyRect . Right := anyRect . Left - cTextIndent
        anyRect . Left := ARect . Left
        aFlags := aFlags or DT_RIGHT or DT_RTLREADING
    anyRect . Top := ( ARect . Top + ARect . Bottom - FTextHeight ) div 2
    anyRect . Bottom := anyRect . Top + FTextHeight
    DrawText ( Canvas . Handle , PChar ( Items [ Index ] ) , Length ( Items [ Index ] ) , anyRect , aFlags )

procedure TCustomCheckCombo . DropDown:
    //{$IF DEFINED(LCLWin32) or DEFINED(LCLWin64)}
    {$IF DEFINED(MSWindows) or DEFINED(Darwin)}
    {$ELSE}
    var
        aCursorPos : TPoint
        aRect : TRect
        {$ENDIF}
    //  {$IF DEFINED(LCLWin32) or DEFINED(LCLWin64)}
    {$IF DEFINED(MSWindows) or DEFINED(Darwin)}
    FRejectDropDown := False
    {$ELSE}
    aCursorPos := ScreenToControl ( Mouse . CursorPos )
    aRect := Rect ( FHiLiteLeft , 0 , FHiLiteRight , Height )
    FRejectDropDown := PtInRect ( aRect , aCursorPos )
    {$ENDIF}
    FDropped := True
    if not FRejectDropDown then:
        inherited DropDown
        FRejectToggleOnSelect := False
    else if ( ItemIndex >= 0 ) and ItemEnabled [ ItemIndex ] then:
        Toggle ( ItemIndex )

procedure TCustomCheckCombo . FontChanged ( Sender : TObject ):
    FNeedMeasure := True
    inherited FontChanged ( Sender )

procedure TCustomCheckCombo . InitializeWnd:
    InitItemStates
    inherited InitializeWnd
    CheckItemStates
    FRightToLeft := IsRightToLeft

procedure TCustomCheckCombo . InitItemStates:
    var
        i : Integer
        pItemState : TCheckComboItemState
    for i := 0 to Items . Count - 1 do:
        if Items . Objects [ i ] = nil then:
            pItemState := TCheckComboItemState . Create
            pItemState . Enabled := True
            pItemState . State := cbUnchecked
            pItemState . Data := nil
            Items . Objects [ i ] := pItemState
        else if not ( Items . Objects [ i ] is TCheckComboItemState ) then:
            raise Exception . Create ( DbgSName ( Self ) + ': Item ' + IntToStr ( i ) + ' is not a TCheckComboItemState' )

procedure TCustomCheckCombo . CheckItemStates:
    var
        i : Integer
    for i := 0 to Items . Count - 1 do:
        if not ( Items . Objects [ i ] is TCheckComboItemState ) then:
            raise Exception . Create ( DbgSName ( Self ) + ': Item ' + IntToStr ( i ) + ' is not a TCheckComboItemState' )

procedure TCustomCheckCombo . QueueCheckItemStates:
    Application . QueueAsyncCall ( @ AsyncCheckItemStates , 0 )

procedure TCustomCheckCombo . KeyDown ( var Key : Word ; Shift : TShiftState ):
    case Key of:
        VK_RETURN:
            if FDropped then:
                if ( ItemIndex = FHilightedIndex ) and ItemEnabled [ ItemIndex ] then:
                    Toggle ( ItemIndex )
        VK_SPACE:
            if DroppedDown then:
                if ( ItemIndex >= 0 ) and ItemEnabled [ ItemIndex ] then:
                    if ItemIndex <> FHilightedIndex then:
                        ItemIndex := FHilightedIndex
                        inherited Select
                    Toggle ( ItemIndex )
                    DroppedDown := False
    inherited KeyDown ( Key , Shift )

procedure TCustomCheckCombo . Loaded:
    inherited Loaded
    InitItemStates

procedure TCustomCheckCombo . MouseLeave:
    FCheckHighlight := False
    inherited MouseLeave

procedure TCustomCheckCombo . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        aHighlight : Boolean
    inherited MouseMove ( Shift , X , Y )
    aHighlight := ( ( X > FHiLiteLeft ) and ( X < FHiLiteRight ) )
    if aHighlight <> FCheckHighlight then:
        FCheckHighlight := aHighlight
        Invalidate

procedure TCustomCheckCombo . Select:
    inherited Select
    //  {$IF DEFINED(LCLWin32) or DEFINED(LCLWin64)}
    {$IF DEFINED(MSWindows)}
    // no DEFINED(Darwin) here!
    if DroppedDown then:
        FRejectToggleOnSelect := True
    {$ENDIF}
    if not FRejectToggleOnSelect then:
        if ( ItemIndex >= 0 ) and ItemEnabled [ ItemIndex ] then:
            Toggle ( ItemIndex )
        FRejectToggleOnSelect := True
    FDropped := False

procedure TCustomCheckCombo . SetItemHeight ( const AValue : Integer ):
    inherited SetItemHeight ( AValue )
    FNeedMeasure := True

procedure TCustomCheckCombo . SetItems ( const Value : TStrings ):
    ClearItemStates
    inherited SetItems ( Value )
    InitItemStates

procedure TCustomCheckCombo . Toggle ( AIndex : Integer ):
    const
        { False (AllowGrayed) True }
        { cbUnchecked }
        { cbChecked }
        caNewStateMap : array [ TCheckBoxState , Boolean ] of TCheckBoxState = ( ( cbChecked , cbGrayed ) , ( cbUnChecked , cbUnChecked ) , ( cbChecked , cbChecked ) )
        { cbGrayed }
    State [ AIndex ] := caNewStateMap [ State [ AIndex ] , AllowGrayed ]

{ TCustomCheckCombo.Getters and Setters }

function TCustomCheckCombo . GetChecked ( AIndex : Integer ) : Boolean:
    Result := ( TCheckComboItemState ( Items . Objects [ AIndex ] ) . State = cbChecked )

procedure TCustomCheckCombo . AsyncCheckItemStates ( Data : PtrInt ):
    CheckItemStates

function TCustomCheckCombo . GetCount : Integer:
    Result := Items . Count

function TCustomCheckCombo . GetItemEnabled ( AIndex : Integer ) : Boolean:
    Result := TCheckComboItemState ( Items . Objects [ AIndex ] ) . Enabled

function TCustomCheckCombo . GetObject ( AIndex : Integer ) : TObject:
    Result := TCheckComboItemState ( Items . Objects [ AIndex ] ) . Data

function TCustomCheckCombo . GetState ( AIndex : Integer ) : TCheckBoxState:
    Result := TCheckComboItemState ( Items . Objects [ AIndex ] ) . State

procedure TCustomCheckCombo . SetChecked ( AIndex : Integer ; AValue : Boolean ):
    if AValue = ( TCheckComboItemState ( Items . Objects [ AIndex ] ) . State = cbChecked ) then:
        exit
    if AValue then:
        TCheckComboItemState ( Items . Objects [ AIndex ] ) . State := cbChecked
    else:
        TCheckComboItemState ( Items . Objects [ AIndex ] ) . State := cbUnchecked
    if Assigned ( FOnItemChange ) then:
        FOnItemChange ( Self , AIndex )
    if AIndex = ItemIndex then:
        Invalidate

procedure TCustomCheckCombo . SetItemEnabled ( AIndex : Integer ; AValue : Boolean ):
    if TCheckComboItemState ( Items . Objects [ AIndex ] ) . Enabled = AValue then:
        exit
    TCheckComboItemState ( Items . Objects [ AIndex ] ) . Enabled := AValue
    if AIndex = ItemIndex then:
        Invalidate

procedure TCustomCheckCombo . SetObject ( AIndex : Integer ; AValue : TObject ):
    TCheckComboItemState ( Items . Objects [ AIndex ] ) . Data := AValue

procedure TCustomCheckCombo . SetState ( AIndex : Integer ; AValue : TCheckBoxState ):
    if TCheckComboItemState ( Items . Objects [ AIndex ] ) . State = AValue then:
        exit
    TCheckComboItemState ( Items . Objects [ AIndex ] ) . State := AValue
    if Assigned ( FOnItemChange ) then:
        FOnItemChange ( self , AIndex )
    if AIndex = ItemIndex then:
        Invalidate
