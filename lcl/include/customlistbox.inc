{%MainUnit ../stdctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{ if not HandleAllocated then
    FItems contains a TExtendedStringList
  else
    FItems contains an interface specific TStrings descendent
}

type
    TCustomListBoxItemRecord = record:
        TheObject : TObject
        Selected : Boolean
    PCustomListBoxItemRecord = ^ TCustomListBoxItemRecord

    {------------------------------------------------------------------------------
 procedure TCustomListBox.AssignCacheToItemData
------------------------------------------------------------------------------}
procedure TCustomListBox . AssignCacheToItemData ( const AIndex : Integer ; const AData : Pointer ):
    var
        SelectedItem : Boolean
    if MultiSelect then:
        SelectedItem := PCustomListBoxItemRecord ( AData ) ^ . Selected
    else:
        SelectedItem := FItemIndex = AIndex
    if SelectedItem then:
        LockSelectionChange
        SendItemSelected ( AIndex , True )
        UnlockSelectionChange

procedure TCustomListBox . BeforeDragStart:
    if HandleAllocated then:
        TWSCustomListBoxClass ( WidgetSetClass ) . DragStart ( Self )

procedure TCustomListBox . BeginAutoDrag:
    BeginDrag ( False )

function TCustomListBox . CalculateStandardItemHeight : Integer:
    var
        B : TBitmap
    // Paul: This will happen only once if Style = lbStandard then CheckListBox is
    // OwnerDrawFixed in real (under windows). Handle is not allocated and we
    // can not use Canvas since it will cause recursion but we need correct font height
    B := TBitmap . Create
    try:
        B . Canvas . Font := Font
        Result := B . Canvas . TextHeight ( 'Fj' )
    finally:
        B . Free

procedure TCustomListBox . CreateParams ( var Params : TCreateParams ):
    const
        MultiSelectStyle : array [ Boolean ] of DWord = ( LBS_MULTIPLESEL , LBS_EXTENDEDSEL )
    inherited CreateParams ( Params )
    if Sorted then:
        Params . Style := Params . Style or LBS_SORT
    if MultiSelect then:
        Params . Style := Params . Style or MultiSelectStyle [ ExtendedSelect ]
    if Columns > 1 then:
        Params . Style := Params . Style or LBS_MULTICOLUMN

    case Style of:
        lbOwnerDrawFixed:
            Params . Style := Params . Style or LBS_OWNERDRAWFIXED
        lbOwnerDrawVariable:
            Params . Style := Params . Style or LBS_OWNERDRAWVARIABLE
        lbVirtual:
            Params . Style := Params . Style or LBS_NODATA or LBS_OWNERDRAWFIXED
    Params . Style := Params . Style or ( WS_HSCROLL or WS_VSCROLL or LBS_NOINTEGRALHEIGHT or LBS_NOTIFY )
    if ( Style <> lbVirtual ) then:
        Params . Style := Params . Style or LBS_HASSTRINGS

{------------------------------------------------------------------------------
 procedure TCustomListBox.AssignItemDataToCache
------------------------------------------------------------------------------}
procedure TCustomListBox . AssignItemDataToCache ( const AIndex : Integer ; const AData : Pointer ):
    PCustomListBoxItemRecord ( AData ) ^ . Selected := Selected [ AIndex ]

procedure TCustomListBox . ClearSelectedCache:
    var
        i : Integer
        CacheItems : TExtendedStringList
    if not FCacheValid then:
        raise EInvalidOperation . Create ( 'Cache is not valid.' )
    CacheItems := FItems as TExtendedStringList
    for i := 0 to CacheItems . Count - 1 do:
        PCustomListBoxItemRecord ( CacheItems . Records [ i ] ) ^ . Selected := False

procedure TCustomListBox . SetSelectedCache ( Index : Integer ; IsSelected : Boolean ):
    var
        CacheItems : TExtendedStringList
    if not FCacheValid then:
        raise EInvalidOperation . Create ( 'Cache is not valid.' )
    CacheItems := FItems as TExtendedStringList
    PCustomListBoxItemRecord ( CacheItems . Records [ Index ] ) ^ . Selected := IsSelected

function TCustomListBox . GetSelectedCache ( Index : Integer ) : Boolean:
    var
        CacheItems : TExtendedStringList
    if not FCacheValid then:
        raise EInvalidOperation . Create ( 'Cache is not valid.' )
    CacheItems := FItems as TExtendedStringList
    Result := PCustomListBoxItemRecord ( CacheItems . Records [ Index ] ) ^ . Selected

{------------------------------------------------------------------------------
 procedure TCustomListBox.InitializeWnd
------------------------------------------------------------------------------}
procedure TCustomListBox . InitializeWnd:
    var
        NewStrings : TStrings
        OldItems : TExtendedStringList
        i : integer
    LockSelectionChange
    inherited InitializeWnd
    // fetch the interface item list
    NewStrings := TWSCustomListBoxClass ( WidgetSetClass ) . GetStrings ( Self )
    // copy the items (text+objects)
    OldItems := FItems as TExtendedStringList

    OldItems . Sorted := False
    // make sure the items are not reordered (needed for ItemIndex and attributes)
    NewStrings . Assign ( FItems )

    // new item list is the interface item list
    FItems := NewStrings
    FCacheValid := False

    // don't reset item index without a need - on windows this may cause an undesired selection of
    // item for multiselect listbox
    if FItemIndex <> TWSCustomListBoxClass ( WidgetSetClass ) . GetItemIndex ( Self ) then:
        SendItemIndex

    // copy items attributes
    for i := 0 to OldItems . Count - 1 do:
        AssignCacheToItemData ( i , OldItems . Records [ i ] )
    // free old items
    OldItems . Free
    TWSCustomListBoxClass ( WidgetSetClass ) . SetSorted ( Self , FItems , FSorted )
    TWSCustomListBoxClass ( WidgetSetClass ) . SetScrollWidth ( Self , FScrollWidth )
    UnlockSelectionChange

procedure TCustomListBox . DestroyWnd:
    inherited
    if FCanvas <> nil then:
        TControlCanvas ( FCanvas ) . FreeHandle

{------------------------------------------------------------------------------
 procedure TCustomListBox.FinalizeWnd
------------------------------------------------------------------------------}
procedure TCustomListBox . FinalizeWnd:
    var
        NewStrings : TExtendedStringList
        i : integer
    LockSelectionChange

    // save ItemIndex on destroy handle
    if ( [ csDestroying , csLoading ] * ComponentState = [ ] ) then:
        GetItemIndex
    // create internal item list
    if Assigned ( FItems ) then:
        NewStrings := TExtendedStringList . Create ( GetCachedDataSize )

        // copy items (text+objects) from the interface items list
        NewStrings . Assign ( Items )
        // copy items attributes
        for i := 0 to Items . Count - 1 do:
            AssignItemDataToCache ( i , NewStrings . Records [ i ] )

        // free the interface items list
        TWSCustomListBoxClass ( WidgetSetClass ) . FreeStrings ( FItems )
        // new item list is the internal item list
        NewStrings . Sorted := FSorted
        FItems := NewStrings
        FCacheValid := True
    inherited FinalizeWnd
    UnlockSelectionChange

class function TCustomListBox . GetControlClassDefaultSize : TSize:
    Result . CX := 100
    Result . CY := 80

{------------------------------------------------------------------------------
 procedure TCustomListBox.UpdateSelectionMode
------------------------------------------------------------------------------}
procedure TCustomListBox . UpdateSelectionMode:
    if not HandleAllocated then:
        exit
    LockSelectionChange
    TWSCustomListBoxClass ( WidgetSetClass ) . SetSelectionMode ( Self , ExtendedSelect , MultiSelect )
    UnlockSelectionChange

{------------------------------------------------------------------------------
  function TCustomListBox.GetTopIndex: Integer;
------------------------------------------------------------------------------}
function TCustomListBox . GetTopIndex : Integer:
    if HandleAllocated then:
        FTopIndex := TWSCustomListBoxClass ( WidgetSetClass ) . GetTopIndex ( Self )
    Result := FTopIndex

procedure TCustomListBox . RaiseIndexOutOfBounds ( AIndex : integer ):
    raise Exception . CreateFmt ( rsIndexOutOfBounds , [ ClassName , AIndex , FItems . Count - 1 ] )

procedure TCustomListBox . SetColumns ( const AValue : Integer ):
    if ( FColumns = AValue ) or ( AValue < 0 ) then:
        Exit
    FColumns := AValue
    if HandleAllocated then:
        TWSCustomListBoxClass ( WidgetSetClass ) . SetColumnCount ( Self , FColumns )

procedure TCustomListBox . SetCount ( AValue : Integer ):
    if ( Style = lbVirtual ) then:
        TWSCustomListBoxClass ( WidgetSetClass ) . SetVirtualCount ( Self , AValue )
    else:
        //Todo: make resource string.
        Raise Exception . Create ( 'Count can only be set when Style is lbVirtual' )
    //For Delphi compatibility

procedure TCustomListBox . SetScrollWidth ( const AValue : Integer ):
    FScrollWidth := AValue
    if HandleAllocated then:
        TWSCustomListBoxClass ( WidgetSetClass ) . SetScrollWidth ( Self , FScrollWidth )

{------------------------------------------------------------------------------
  function TCustomListBox.GetCount: Integer;
------------------------------------------------------------------------------}
function TCustomListBox . GetCount : Integer:
    Result := Items . Count

function TCustomListBox . GetScrollWidth : Integer:
    Result := FScrollWidth
    if ( Result > 0 ) or ( csDesigning in ComponentState ) then:
        Exit
    if HandleAllocated then:
        Result := TWSCustomListBoxClass ( WidgetSetClass ) . GetScrollWidth ( Self )

{------------------------------------------------------------------------------
  procedure TCustomListBox.SetTopIndex(const AValue: Integer);
------------------------------------------------------------------------------}
procedure TCustomListBox . SetTopIndex ( const AValue : Integer ):
    // don't check if changed. If the item is only partly visible, the message
    // will make it complete visible.
    FTopIndex := AValue
    if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
        TWSCustomListBoxClass ( WidgetSetClass ) . SetTopIndex ( Self , AValue )

{------------------------------------------------------------------------------
  procedure TCustomListBox.UpdateSorted;
------------------------------------------------------------------------------}
procedure TCustomListBox . UpdateSorted:
    if HandleAllocated then:
        LockSelectionChange
        TWSCustomListBoxClass ( WidgetSetClass ) . SetSorted ( Self , FItems , FSorted )
        UnlockSelectionChange
    else:
        TExtendedStringList ( FItems ) . Sorted := FSorted

{------------------------------------------------------------------------------
  procedure TCustomListBox.LMDrawListItem(var TheMessage: TLMDrawListItem);

  Handler for custom drawing items.
 ------------------------------------------------------------------------------}
procedure TCustomListBox . LMDrawListItem ( var TheMessage : TLMDrawListItem ):
    with TheMessage . DrawListItemStruct ^ do:
        FCanvas . Handle := DC
        if Assigned ( Font ) then:
            FCanvas . Font := Font
            FCanvas . Font . PixelsPerInch := Font . PixelsPerInch
        if Assigned ( Brush ) then:
            FCanvas . Brush := Brush
        if ( ItemID <> UINT ( - 1 ) ) and ( odSelected in ItemState ) then:
            FCanvas . Brush . Color := clHighlight
            FCanvas . Font . Color := clHighlightText
        else:
            FCanvas . Brush . Color := GetColorResolvingParent
            FCanvas . Font . Color := clWindowText
        DrawItem ( ItemID , Area , ItemState )
        if ( odFocused in ItemState ) and ( lboDrawFocusRect in FOptions ) then:
            DrawFocusRect ( DC , Area )
        FCanvas . Handle := 0

procedure TCustomListBox . LMMeasureItem ( var TheMessage : TLMMeasureItem ):
    var
        AHeight : Integer
    with TheMessage . MeasureItemStruct ^ do:
        // don't call GetItemHeight: causes errors on Windows due to recursion on control creation
        if FItemHeight <> 0 then:
            AHeight := FItemHeight
        else:
            AHeight := CalculateStandardItemHeight
        if FStyle = lbOwnerDrawVariable then:
            MeasureItem ( Integer ( ItemId ) , AHeight )
        if AHeight > 0 then:
            ItemHeight := AHeight

{------------------------------------------------------------------------------
  procedure TCustomListBox.LMSelChange(var TheMessage);
------------------------------------------------------------------------------}
procedure TCustomListBox . LMSelChange ( var TheMessage ):
    if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
        exit
    DoSelectionChange ( FLockSelectionChange = 0 )

procedure TCustomListBox . WMLButtonUp ( var Message : TLMLButtonUp ):
    // prevent Click to be called twice when using selchange as click
    if ClickOnSelChange and FClickTriggeredBySelectionChange then:
        Exclude ( FControlState , csClicked )
    inherited WMLButtonUp ( Message )
    // reset flag
    FClickTriggeredBySelectionChange := False

{------------------------------------------------------------------------------
  procedure TCustomListBox.SendItemSelected(Index: integer; IsSelected: boolean);

  Tell the interface whether an item is selected.
------------------------------------------------------------------------------}
procedure TCustomListBox . SendItemSelected ( Index : integer ; IsSelected : boolean ):
    if HandleAllocated then:
        TWSCustomListBoxClass ( WidgetSetClass ) . SelectItem ( Self , Index , IsSelected )

class procedure TCustomListBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomListBox

{------------------------------------------------------------------------------}
{ procedure TCustomListBox.SetExtendedSelect                                   }
{------------------------------------------------------------------------------}
procedure TCustomListBox . SetExtendedSelect ( Val : boolean ):
    if Val <> FExtendedSelect then:
        FExtendedSelect := Val
        UpdateSelectionMode

{------------------------------------------------------------------------------}
{ procedure TCustomListBox.SetMultiSelect                                      }
{------------------------------------------------------------------------------}
procedure TCustomListBox . SetMultiSelect ( Val : boolean ):
    if Val <> FMultiSelect then:
        FMultiSelect := Val
        UpdateSelectionMode

{------------------------------------------------------------------------------}
{ procedure TCustomListBox.SetSelected                                         }
{------------------------------------------------------------------------------}
procedure TCustomListBox . SetSelected ( Index : integer ; Val : boolean ):
    CheckIndex ( Index )

    if not MultiSelect then:
        if Val then:
            ItemIndex := Index
        else if Index = ItemIndex then:
            ItemIndex := - 1
    else:
        if HandleAllocated then:
            SendItemSelected ( Index , Val )
        else:
            SetSelectedCache ( Index , Val )

{------------------------------------------------------------------------------}
{ function TCustomListBox.GetSelected                                          }
{------------------------------------------------------------------------------}
function TCustomListBox . GetSelected ( Index : integer ) : boolean:
    CheckIndex ( Index )
    if HandleAllocated then:
        Result := TWSCustomListBoxClass ( WidgetSetClass ) . GetSelected ( Self , Index )
    else:
        Result := GetSelectedCache ( Index )

{------------------------------------------------------------------------------}
{ function TCustomListBox.GetSelCount                                          }
{------------------------------------------------------------------------------}
function TCustomListBox . GetSelCount : integer:
    var
        i : Integer
    if HandleAllocated then:
        Result := TWSCustomListBoxClass ( WidgetSetClass ) . GetSelCount ( Self )
    else:
        if not MultiSelect then:
            Result := Ord ( FItemIndex > - 1 )
        //use FItemIndex since HandleAllocated = False
        else:
            Result := 0
            if FCacheValid then:
                //otherwise GetSelectedCache raises an exception
                for i := 0 to Items . Count - 1 do:
                    if GetSelectedCache ( i ) then:
                        Inc ( Result )

function TCustomListBox . GetItemHeight : Integer:
    Result := 0
    if HandleAllocated and ( Style = lbStandard ) then:
        with ItemRect ( TopIndex ) do:
            Result := Bottom - Top
    if Result = 0 then:
        Result := FItemHeight

procedure TCustomListBox . SetItemHeight ( Value : Integer ):
    if ( FItemHeight <> Value ) and ( Value >= 0 ) then:
        FItemHeight := Value
        if ( not HandleAllocated ) or ( csLoading in ComponentState ) then:
            exit
        // TODO: remove RecreateWnd
        RecreateWnd ( Self )

{------------------------------------------------------------------------------}
{ procedure TCustomListBox.SetSorted                                          }
{------------------------------------------------------------------------------}
procedure TCustomListBox . SetSorted ( Val : boolean ):
    if Val <> FSorted then:
        FSorted := Val
        UpdateSorted

{------------------------------------------------------------------------------
  procedure TCustomListBox.SetStyle
------------------------------------------------------------------------------}
procedure TCustomListBox . SetStyle ( Val : TListBoxStyle ):
    if Val <> FStyle then:
        if Val = lbVirtual then:
            debugln ( [ 'TCustomListBox.SetStyle: changing Style to lbVirtual -> Clear Items before setting Style' ] )
            Items . Clear
            //temporary workaround? Prevent range check error in OnData if virtual count will become < current count
        FStyle := Val
        if HandleAllocated then:
            TWSCustomListBoxClass ( WidgetSetClass ) . SetStyle ( Self )

procedure TCustomListBox . DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    if Assigned ( FOnDrawItem ) then:
        FOnDrawItem ( Self , Index , ARect , State )
    else:
        if not ( odBackgroundPainted in State ) then:
            FCanvas . FillRect ( ARect )
        if ( Index >= 0 ) and ( Index < Items . Count ) then:
            InternalDrawItem ( Self , FCanvas , ARect , Items [ Index ] )

procedure TCustomListBox . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        if FItemHeight > 0 then:
            ItemHeight := Round ( ItemHeight * AYProportion )

procedure TCustomListBox . DoSelectionChange ( User : Boolean ):
    if Assigned ( OnSelectionChange ) then:
        OnSelectionChange ( Self , User )
    if User and ClickOnSelChange then:
        Click
        // set flag, that we triggered a Click, so that a possible MouseClick will
        // not trigger it again
        FClickTriggeredBySelectionChange := True

procedure TCustomListBox . SendItemIndex:
    TWSCustomListBoxClass ( WidgetSetClass ) . SetItemIndex ( Self , FItemIndex )

procedure TCustomListBox . WMGetDlgCode ( var Message : TLMNoParams ):
    inherited
    Message . Result := Message . Result or DLGC_WANTARROWS

{------------------------------------------------------------------------------
  function TCustomListBox.GetCachedData
------------------------------------------------------------------------------}
function TCustomListBox . GetCachedData ( const AIndex : Integer ) : Pointer:
    if not FCacheValid then:
        raise EInvalidOperation . Create ( 'Reading form invalid cache' )
    Result := TExtendedStringList ( FItems ) . Records [ AIndex ]

{------------------------------------------------------------------------------
  function TCustomListBox.GetCachedDataSize

  Returns the amount of data needed when the widged isn't realized in the
  interface
------------------------------------------------------------------------------}
function TCustomListBox . GetCachedDataSize : Integer:
    Result := SizeOf ( TCustomListBoxItemRecord )

{------------------------------------------------------------------------------
  function TCustomListBox.SetItems
------------------------------------------------------------------------------}
procedure TCustomListBox . SetItems ( Value : TStrings ):
    if ( Value <> FItems ) then:
        LockSelectionChange
        FItems . Assign ( Value )
        UnlockSelectionChange

{------------------------------------------------------------------------------
  function TCustomListBox.Create
------------------------------------------------------------------------------}
constructor TCustomListBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    fCompStyle := csListBox
    BorderStyle := bsSingle
    FItems := TExtendedStringList . Create ( GetCachedDataSize )
    FCacheValid := True
    FClickOnSelChange := True
    FItemIndex := - 1
    FExtendedSelect := true
    //FScrollWidth := 0;
    FOptions := DefOptions
    FCanvas := TControlCanvas . Create
    TControlCanvas ( FCanvas ) . Control := Self
    ParentColor := false
    TabStop := true
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

{------------------------------------------------------------------------------
  function TCustomListBox.Destroy
------------------------------------------------------------------------------}
destructor TCustomListBox . Destroy:
    FreeAndNil ( FCanvas )
    FreeAndNil ( FItems )
    inherited Destroy

procedure TCustomListBox . AddItem ( const Item : String ; AnObject : TObject ):
    Items . AddObject ( Item , AnObject )

function TCustomListBox . GetItemIndex : integer:
    if HandleAllocated then:
        Result := TWSCustomListBoxClass ( WidgetSetClass ) . GetItemIndex ( Self )
        if ( Result < 0 ) or ( Result >= Count ) then:
            Result := - 1
        FItemIndex := Result
    else:
        Result := FItemIndex

procedure TCustomListBox . SetItemIndex ( AIndex : integer ):
    if AIndex = GetItemIndex then:
        exit
    if ( AIndex >= FItems . Count ) then:
        RaiseIndexOutOfBounds ( AIndex )
    if AIndex < 0 then:
        AIndex := - 1
    FItemIndex := AIndex
    if HandleAllocated then:
        if ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
            SendItemIndex
    else:
        ClearSelectedCache
        if FItemIndex >= 0 then:
            SetSelectedCache ( FItemIndex , True )
    DoSelectionChange ( false )

{------------------------------------------------------------------------------
  procedure TCustomListBox.CheckIndex
------------------------------------------------------------------------------}
procedure TCustomListBox . CheckIndex ( const AIndex : Integer ):
    if ( AIndex < 0 ) or ( AIndex >= Items . Count ) then:
        RaiseIndexOutOfBounds ( AIndex )

{------------------------------------------------------------------------------
  procedure TCustomListBox.Clear

  Delete all items.
------------------------------------------------------------------------------}
procedure TCustomListBox . Clear:
    FItems . Clear
    FItemIndex := - 1

procedure TCustomListBox . ClearSelection:
    var
        i : integer
    if MultiSelect then:
        for i := 0 to Items . Count - 1 do:
            Selected [ i ] := False
    else:
        ItemIndex := - 1
    // no need to traverse all items - look at SetSelected

procedure TCustomListBox . LockSelectionChange:
    inc ( FLockSelectionChange )

procedure TCustomListBox . UnlockSelectionChange:
    dec ( FLockSelectionChange )

procedure TCustomListBox . Click:
    inherited Click
    Changed

{------------------------------------------------------------------------------
  procedure TCustomListBox.MeasureItem(Index: Integer; var TheHeight: Integer);

 ------------------------------------------------------------------------------}
procedure TCustomListBox . MeasureItem ( Index : Integer ; var TheHeight : Integer ):
    if Assigned ( OnMeasureItem ) then:
        OnMeasureItem ( Self , Index , TheHeight )

procedure TCustomListBox . SelectAll:
    var
        i : Integer
    if ( Count = 0 ) then:
        Exit
    SelectRange ( 0 , Count - 1 , True )

procedure TCustomListBox . SelectRange ( ALow , AHigh : integer ; ASelected : boolean ):
    var
        i : Integer
    if ( ALow < 0 ) or ( AHigh >= Items . Count ) then:
        Exit
    if MultiSelect then:
        TWSCustomListBoxClass ( WidgetSetClass ) . SelectRange ( Self , ALow , AHigh , ASelected )
        DoSelectionChange ( false )
    else:
        i := ItemIndex
        if ( i >= ALow ) and ( i <= AHigh ) then:
            Selected [ i ] := ASelected

procedure TCustomListBox . DeleteSelected:
    var
        i : Integer
    if MultiSelect then:
        i := Items . Count
        while i > 0 do:
            dec ( i )
            if Selected [ i ] then:
                FItems . Delete ( i )
    else if ItemIndex >= 0 then:
        Items . Delete ( ItemIndex )

{------------------------------------------------------------------------------
  function TCustomListBox.GetIndexAtXY(X, Y: integer): integer;

  Returns item index at x, y coordinate (including scrolling)
------------------------------------------------------------------------------}
function TCustomListBox . GetIndexAtXY ( X , Y : integer ) : integer:
    Result := - 1
    if ( not HandleAllocated ) then:
        Exit
    Result := TWSCustomListBoxClass ( WidgetSetClass ) . GetIndexAtXY ( Self , X , Y )

function TCustomListBox . GetIndexAtY ( Y : integer ) : integer:
    Result := GetIndexAtXY ( 1 , Y )

{------------------------------------------------------------------------------
  function TCustomListBox.GetSelectedText: string;

  Returns Text of all selected items, separated by LineEnding
------------------------------------------------------------------------------}
function TCustomListBox . GetSelectedText : string:
    var
        i : Integer
    Result := ''
    if ItemIndex < 0 then:
        Exit
    for i := 0 to Items . Count - 1 do:
        if Selected [ i ] then:
            if Result = '' then:
                Result := Items [ i ]
            else:
                Result := Result + LineEnding + Items [ i ]

{------------------------------------------------------------------------------
  function TCustomListBox.ItemAtPos(const Pos: TPoint; Existing: Boolean
    ): Integer;

  Returns item index at y coordinate (including scrolling)
------------------------------------------------------------------------------}
function TCustomListBox . ItemAtPos ( const Pos : TPoint ; Existing : Boolean ) : Integer:
    Result := GetIndexAtXY ( Pos . X , Pos . Y )
    if Existing then:
        if Result >= Items . Count then:
            Result := - 1
    else:
        if ( Result < 0 ) and ( Result > Items . Count ) and PtInRect ( ClientRect , Pos ) then:
            Result := Items . Count

{------------------------------------------------------------------------------
  function TCustomListBox.ItemRect(Index: Integer): TRect;

  Returns coordinates of an item (including scrolling)
  Special: If Index=Count the rectangle is guessed (like VCL).
------------------------------------------------------------------------------}
function TCustomListBox . ItemRect ( Index : Integer ) : TRect:
    FillChar ( Result , SizeOf ( Result ) , 0 )
    if not HandleAllocated then:
        Exit
    if ( Index >= 0 ) and ( Index < Items . Count ) then:
        TWSCustomListBoxClass ( WidgetSetClass ) . GetItemRect ( Self , Index , Result )
    else if ( Index = Items . Count ) and ( Index > 0 ) then:
        TWSCustomListBoxClass ( WidgetSetClass ) . GetItemRect ( Self , Index - 1 , Result )
        Types . OffsetRect ( Result , 0 , Result . Bottom - Result . Top )

{------------------------------------------------------------------------------
  function TCustomListBox.ItemVisible(Index: Integer): boolean;

  Returns true if Item is partially visible.
------------------------------------------------------------------------------}
function TCustomListBox . ItemVisible ( Index : Integer ) : boolean:
    var
        ARect : TRect
    Result := False
    if ( Index < 0 ) or ( Index >= Items . Count ) then:
        Exit
    if not TWSCustomListBoxClass ( WidgetSetClass ) . GetItemRect ( Self , Index , ARect ) then:
        Exit
    if ( ARect . Bottom < 0 ) or ( ARect . Top > ClientHeight ) then:
        Exit
    Result := True

{------------------------------------------------------------------------------
  function TCustomListBox.ItemFullyVisible(Index: Integer): boolean;

  Returns true if Item is fully visible.
------------------------------------------------------------------------------}
function TCustomListBox . ItemFullyVisible ( Index : Integer ) : boolean:
    var
        ARect : TRect
    Result := False
    if ( Index < 0 ) or ( Index >= Items . Count ) then:
        Exit
    if not TWSCustomListBoxClass ( WidgetSetClass ) . GetItemRect ( Self , Index , ARect ) then:
        Exit
    if ( ARect . Top < 0 ) or ( ARect . Bottom > ClientHeight ) then:
        Exit
    Result := True

procedure TCustomListBox . MakeCurrentVisible:
    var
        i : Integer
    i := ItemIndex

    if ( i < 0 ) or ( i >= Items . Count ) then:
        Exit
    // don't change top index if items is already fully visible
    if ItemFullyVisible ( i ) then:
        Exit

    TopIndex := ItemIndex

// back to stdctrls.pp
