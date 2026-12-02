{%MainUnit ../stdctrls.pp}

{******************************************************************************
                               TCustomComboBox
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

{------------------------------------------------------------------------------
  Method: TCustomComboBox.CreateWnd
  Params: ---
  Returns: Nothing

  Create the underlying interface-object.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . InitializeWnd:
    var
        NewStrings : TStrings
        ASelStart , ASelLength : integer
    inherited InitializeWnd

    // get the interface based item list
    NewStrings := TWSCustomComboBoxClass ( WidgetSetClass ) . GetItems ( Self )
    // then delete internal list
    if ( FItems <> NewStrings ) and ( FItems <> nil ) then:
        NewStrings . Assign ( FItems )
        if NewStrings is TStringList then:
            TStringList ( NewStrings ) . Sorted := self . Sorted
        FItems . Free
    // and use the interface based list
    FItems := NewStrings

    if ( FItemIndex > - 1 ) and ( FItemIndex < FItems . Count ) then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetItemIndex ( Self , FItemIndex )
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetStyle ( Self , FStyle )
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetArrowKeysTraverseList ( Self , FArrowKeysTraverseList )
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetReadOnly ( Self , FReadOnly )
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetMaxLength ( Self , FMaxLength )
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetDropDownCount ( Self , FDropDownCount )
    if WidgetSet . GetLCLCapability ( lcTextHint ) = LCL_CAPABILITY_YES then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetTextHint ( Self , FTextHint )
    else:
        ShowEmulatedTextHintIfYouCan

    if FSelLength <> 0 then:
        ASelStart := FSelStart
        ASelLength := FSelLength
        SelStart := ASelStart
        SelLength := ASelLength

{------------------------------------------------------------------------------
  Method: TCustomComboBox.DestroyWnd
  Params: ---
  Returns: Nothing

  Destroy the underlying interface-object.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . DestroyWnd:
    var
        NewStrings : TStrings
    if not HandleAllocated then:
        LazTracer . RaiseGDBException ( '' )
    // store itemindex
    FItemIndex := TWSCustomComboBoxClass ( WidgetSetClass ) . GetItemIndex ( Self )
    // create an internal list for storing items internally
    NewStrings := TStringList . Create
    // copy from interface based list
    if FItems <> nil then:
        NewStrings . Assign ( FItems )
        // delete interface based list
        TWSCustomComboBoxClass ( WidgetSetClass ) . FreeItems ( FItems )
    // and use the internal list
    FItems := NewStrings
    TStringList ( FItems ) . Sorted := Sorted

    inherited DestroyWnd

    if FCanvas <> nil then:
        TControlCanvas ( FCanvas ) . FreeHandle

procedure TCustomComboBox . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        if Style . IsOwnerDrawn and ( FItemHeight > 0 ) then:
            ItemHeight := Round ( ItemHeight * AYProportion )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.DrawItem(Index: Integer; Rect: TRect;
    State: TOwnerDrawState);
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    //TControlCanvas(FCanvas).UpdateTextFlags;
    if Assigned ( FOnDrawItem ) then:
        FOnDrawItem ( Self , Index , ARect , State )
    else:
        if not ( odBackgroundPainted in State ) then:
            FCanvas . FillRect ( ARect )
        InternalDrawItem ( Self , FCanvas , ARect , Items [ Index ] )

class function TCustomComboBox . GetControlClassDefaultSize : TSize:
    Result . CX := 100
    Result . CY := 25

procedure TCustomComboBox . DoEnter:
    inherited DoEnter
    //AutoSelect when DoEnter is fired by keyboard
    if not Style . HasEditBox then:
        Exit
    //Non editable style
    if ( FAutoSelect and not ( csLButtonDown in ControlState ) ) then:
        SelectAll
        if ( SelText = Text ) then:
            FAutoSelected := True
    //End if (((Style = csDropDown) or.........

procedure TCustomComboBox . DoExit:
    FAutoSelected := False
    inherited DoExit

// this is a select triggered by autocomplete
procedure TCustomComboBox . DoAutoCompleteSelect:
    Select

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetSorted
  Params: val - true means "sort" the combo
  Returns: Nothing

  Set the "sorted" property of the combobox and Sort the current entries.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetSorted ( Val : boolean ):
    if ( Val <> FSorted ) then:
        FSorted := Val
        UpdateSorted

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetMaxLength
  Params: val -
  Returns: Nothing

  Set the maximum length for user input.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetMaxLength ( AValue : integer ):
    if AValue < 0 then:
        AValue := 0
    if AValue <> MaxLength then:
        FMaxlength := AValue
        if HandleAllocated then:
            TWSCustomComboBoxClass ( WidgetSetClass ) . SetMaxLength ( Self , AValue )

{------------------------------------------------------------------------------
  Method: TCustomComboBox.GetMaxLength
  Params: ---
  Returns: the maximum length of user input

  Get the maximum length for user input.
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetMaxLength : integer:
    if HandleAllocated then:
        FMaxLength := TWSCustomComboBoxClass ( WidgetSetClass ) . GetMaxLength ( Self )
    Result := FMaxLength

{------------------------------------------------------------------------------
  Method: TCustomComboBox.LMChanged
  Params: msg -
  Returns: Nothing

  Call handler for "OnChange"-event if one is assigned.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . LMChanged ( var Msg ):
    Change

{------------------------------------------------------------------------------
  procedure TCustomComboBox.Change;

  Called on change
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . Change:
    inherited Changed
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.Select;

  Called whenever User changes the ItemIndex
  For Delphi compatibility ignore when user unselects by changing Text.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . Select:
    if Assigned ( FOnSelect ) and ( ItemIndex >= 0 ) then:
        FOnSelect ( Self )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.DropDown;

  Called whenever the list popups.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . DropDown:
    if Assigned ( FOnDropDown ) then:
        FOnDropDown ( Self )

procedure TCustomComboBox . GetItems:
    if Assigned ( FOnGetItems ) then:
        FOnGetItems ( Self )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.CloseUp;

  Called whenever the list hides.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . CloseUp:
    if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
        exit
    if Style . HasEditBox then:
        EditingDone
        FEditingDone := False
    if Assigned ( FOnCloseUp ) then:
        FOnCloseUp ( Self )
    if FAutoSelect then:
        SelectAll
        if ( SelText = Text ) then:
            FAutoSelected := True
    //End if FAutoSelect

{------------------------------------------------------------------------------
  procedure TCustomComboBox.AdjustDropDown;

 ------------------------------------------------------------------------------}
procedure TCustomComboBox . AdjustDropDown:
    var
        Count , MinItemsWidth , MinItemsHeight : Integer
    if ( not HandleAllocated ) then:
        exit
    Count := Items . Count
    if Count > DropDownCount then:
        Count := DropDownCount
    if Count < 1 then:
        Count := 1
    MinItemsWidth := ItemWidth
    MinItemsHeight := Count * ItemHeight
    SetComboMinDropDownSize ( Handle , MinItemsWidth , MinItemsHeight , Count )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.IntfGetItems

  Called whenever the items can be just-in-time populated.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . IntfGetItems:
    GetItems

{------------------------------------------------------------------------------
  Method: TCustomComboBox.GetSelText
  Params: ---
  Returns: selected text

  Returns the selected part of text-field.
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetSelText : string:
    //debugln('TCustomComboBox.GetSelText ');
    if FStyle . HasEditBox then:
        Result := UTF8Copy ( Text , SelStart + 1 , SelLength )
    else:
        Result := ''

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetSelText
  Params: val - new string for text-field
  Returns: nothings

  Replace the selected part of text-field with "val".
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetSelText ( const Val : string ):
    var
        OldText , NewText : string
        OldSelStart : integer
    //debugln('TCustomComboBox.SetSelText ',Val);
    if FStyle . HasEditBox then:
        OldText := Text
        OldSelStart := SelStart
        NewText := UTF8Copy ( OldText , 1 , OldSelStart ) + Val + UTF8Copy ( OldText , OldSelStart + SelLength + 1 , MaxInt )
        Text := NewText
        SelStart := OldSelStart
        SelLength := UTF8Length ( Val )

{------------------------------------------------------------------------------
  Method: TCustomComboBox.GetSelStart
  Params: ---
  Returns: starting index of selected text

  Returns starting index of selected text
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetSelStart : integer:
    if HandleAllocated then:
        FSelStart := TWSCustomComboBoxClass ( WidgetSetClass ) . GetSelStart ( Self )
    Result := FSelStart

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetSelStart
  Params: val -
  Returns: nothing

  Sets starting index for selected text.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetSelStart ( Val : integer ):
    FSelStart := Val
    if HandleAllocated then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetSelStart ( Self , Val )

{------------------------------------------------------------------------------
  Method: TCustomComboBox.GetSelLength
  Params: ---
  Returns: length of selected text

  Returns length of selected text
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetSelLength : integer:
    if HandleAllocated then:
        FSelLength := TWSCustomComboBoxClass ( WidgetSetClass ) . GetSelLength ( Self )
    Result := FSelLength

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetSelLength
  Params: val -
  Returns: nothing

  Sets length of selected text.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetSelLength ( Val : integer ):
    FSelLength := Val
    if HandleAllocated then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetSelLength ( Self , Val )

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SelectAll
  Params: -
  Returns: nothing

  Select entire text.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SelectAll:
    var
        CurText : String
    //debugln('TCustomComboBox.SelectAll ');
    if FStyle . HasEditBox then:
        CurText := Text
        if ( CurText <> '' ) then:
            SetSelStart ( 0 )
            SetSelLength ( UTF8Length ( CurText ) )

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetStyle
  Params: val - new style for combobox
  Returns: nothing

  Sets a new style for the combobox.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetStyle ( Val : TComboBoxStyle ):
    if Val <> FStyle then:
        FStyle := Val
        if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
            TWSCustomComboBoxClass ( WidgetSetClass ) . SetStyle ( Self , Val )

function TCustomComboBox . RealGetText : TCaption:
    if FEmulatedTextHintStatus = thsShowing then:
        Result := ''
    else:
        Result := inherited RealGetText

procedure TCustomComboBox . RealSetText ( const AValue : TCaption ):
    // If the text AValue occurs in the list of strings, then sets the itemindex,
    //  otherwise does the default action
    UpdateItemIndex ( AValue )
    if AValue <> '' then:
        HideEmulatedTextHint
    inherited

function TCustomComboBox . MatchListItem ( const AValue : TCaption ) : Integer:
    var
        matchText : String
        caseSensitive : Boolean
        i : Integer

    function match ( itemText : String ) : Boolean:
        if not caseSensitive then:
            itemText := UTF8UpperCase ( itemText )
        Result := ( matchText = itemText )
    Result := - 1
    if AValue = '' then:
        Exit
    if FItems . Count = 0 then:
        Exit
    caseSensitive := cbactSearchCaseSensitive in FAutoCompleteText
    if caseSensitive then:
        matchText := AValue
    else:
        matchText := UTF8UpperCase ( AValue )
    if cbactSearchAscending in FAutoCompleteText then:
        for i := 0 to FItems . Count - 1 do:
            if match ( FItems [ i ] ) then:
                Result := i
                break
    else:
        for i := FItems . Count - 1 downto 0 do:
            if match ( FItems [ i ] ) then:
                Result := i
                break

procedure TCustomComboBox . SetArrowKeysTraverseList ( Value : Boolean ):
    if Value <> FArrowKeysTraverseList then:
        FArrowKeysTraverseList := Value
        if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
            TWSCustomComboBoxClass ( WidgetSetClass ) . SetArrowKeysTraverseList ( Self , Value )

procedure TCustomComboBox . WMChar ( var Message : TLMChar ):
    // all normal characters are handled by the ComboBox
    //debugln('TCustomEdit.WMChar ',DbgSName(Self),' ',dbgs(Message.CharCode));
    if KeyDataToShiftState ( Message . KeyData ) * [ ssCtrl , ssAlt ] = [ ] then:
        Message . Result := 1
    // eat normal keys, so they don't trigger accelerators
    else:
        inherited WMChar ( Message )

procedure TCustomComboBox . WMKillFocus ( var Message : TLMKillFocus ):
    inherited WMKillFocus ( Message )
    ShowEmulatedTextHintIfYouCan

procedure TCustomComboBox . WMSetFocus ( var Message : TLMSetFocus ):
    HideEmulatedTextHint
    inherited WMSetFocus ( Message )

procedure TCustomComboBox . SetCharCase ( eccCharCase : TEditCharCase ):
    if ( FCharCase <> eccCharCase ) then:
        FCharCase := eccCharCase
        case FCharCase of:
            ecUpperCase:
                Text := UTF8UpperCase ( Text )
            ecLowerCase:
                Text := UTF8Lowercase ( Text )

class procedure TCustomComboBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomComboBox
    RegisterPropertyToSkip ( TCustomComboBox , 'BevelInner' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomComboBox , 'BevelKind' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomComboBox , 'BevelOuter' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomComboBox , 'ImeMode' , 'VCL compatibility property' , '' )

function TCustomComboBox . CanShowEmulatedTextHint : Boolean:
    Result := HandleAllocated and ( WidgetSet . GetLCLCapability ( lcTextHint ) = LCL_CAPABILITY_NO ) and ( ( [ csDesigning , csLoading ] * ComponentState ) = [ ] ) and ( FTextHint <> '' ) and ( Text = '' ) and not Focused

procedure TCustomComboBox . CreateParams ( var Params : TCreateParams ):
    const
        ComboBoxStyles : array [ TComboBoxStyle ] of dword = ( CBS_DROPDOWN , CBS_SIMPLE , CBS_DROPDOWNLIST , CBS_OWNERDRAWFIXED or CBS_DROPDOWNLIST , CBS_OWNERDRAWVARIABLE or CBS_DROPDOWNLIST , CBS_OWNERDRAWFIXED or CBS_DROPDOWN , CBS_OWNERDRAWVARIABLE or CBS_DROPDOWN )
    inherited CreateParams ( Params )
    Params . Style := Params . Style or ( WS_VSCROLL or CBS_AUTOHSCROLL or CBS_HASSTRINGS ) or ComboBoxStyles [ Style ]

    if Sorted then:
        Params . Style := Params . Style or CBS_SORT

procedure TCustomComboBox . KeyDown ( var Key : Word ; Shift : TShiftState ):
    var
        UserDropDown , PreventDropDown : Boolean
    FEditingDone := Key = VK_RETURN
    UserDropDown := ( Key = VK_DOWN ) and ( ssAlt in Shift )
    if Style = csSimple then:
        PreventDropDown := Key in [ VK_RETURN , VK_ESCAPE ]
    else:
        PreventDropDown := Key in [ VK_TAB , VK_RETURN , VK_ESCAPE ]
    if PreventDropDown then:
        DroppedDown := False
    // if AutoDropDown then don't close DropDown, like in Delphi, issue #31247
    if AutoDropDown then:
        PreventDropDown := PreventDropDown or ( ssAlt in Shift ) or ( not ( Key in [ VK_SPACE , VK_PRIOR , VK_NEXT , VK_UP , VK_DOWN , VK_0 .. VK_Z , VK_NUMPAD0 .. VK_DIVIDE ] ) )

    if AutoDropDown or UserDropDown or FReturnArrowState then:
        if PreventDropDown then:
            if FReturnArrowState then:
                ArrowKeysTraverseList := False
                //we need?? this here, else we cannot traverse popup list
                FReturnArrowState := False
        else:
            if not ArrowKeysTraverseList then:
                ArrowKeysTraverseList := True
                //we need?? this here, else we cannot traverse popup list
                FReturnArrowState := True
                Key := VK_UNKNOWN
            DroppedDown := True
            if UserDropDown then:
                Key := VK_UNKNOWN
    if Key <> VK_UNKNOWN then:
        inherited KeyDown ( Key , Shift )

procedure TCustomComboBox . KeyUp ( var Key : Word ; Shift : TShiftState ):
    var
        iSelStart : Integer
        // char position
        sText , sCompleteText , sPrefixText : string
    inherited KeyUp ( Key , Shift )
    sText := Text
    //SelectAll when hitting return key for AutoSelect feature
    if ( Key = VK_RETURN ) then:
        if AutoComplete and Style . HasEditBox then:
            // Only happens with alpha-numeric keys and return key and editable Style
            SelectAll
        if FAutoSelect then:
            SelectAll
            if ( SelText = sText ) then:
                FAutoSelected := True
    else if AutoComplete and Style . HasEditBox then:
        //Only happens with alpha-numeric keys and return key and editable Style
        //DebugLn(['TCustomComboBox.KeyUp ',Key,' ',IsEditableTextKey(Key)]);
        if IsEditableTextKey ( Key ) then:
            iSelStart := SelStart
            //Capture original cursor position
            //DebugLn(['TCustomComboBox.UTF8KeyPress SelStart=',SelStart,' Text=',Text]);
            //End of line completion
            if ( iSelStart < UTF8Length ( sText ) ) and ( cbactEndOfLineComplete in FAutoCompleteText ) then:
                Exit
            sPrefixText := UTF8Copy ( sText , 1 , iSelStart )
            sCompleteText := GetCompleteText ( sText , iSelStart , cbactSearchCaseSensitive in FAutoCompleteText , cbactSearchAscending in FAutoCompleteText , Items )
            //DebugLn(['TCustomComboBox.UTF8KeyPress sCompleteText=',sCompleteText,' Text=',Text]);
            // !! must check ItemIndex to be updated, see #41358
            // check `Utf8TextLen = 1` is unnecessary, issue #34566 is covered
            if UpdateItemIndex ( sCompleteText ) or ( sCompleteText <> sText ) then:
                sText := sCompleteText
                if [ cbactEndOfLineComplete , cbactRetainPrefixCase ] <= FAutoCompleteText then:
                    //Retain Prefix Character cases
                    UTF8Delete ( sText , 1 , iSelStart )
                    UTF8Insert ( sPrefixText , sText , 1 )
                Text := sText
                SelStart := iSelStart
                SelLength := UTF8Length ( sText )
                DoAutoCompleteSelect

procedure TCustomComboBox . UTF8KeyPress ( var UTF8Key : TUTF8Char ):
    //First invoke OnUtf8KeyPress, or else CharCase may be reverted again
    inherited UTF8KeyPress ( UTF8Key )
    //Convert character cases if FCharCase is not ecNormalCase
    case FCharCase of:
        ecLowerCase:
            UTF8Key := UTF8LowerCase ( UTF8Key )
        ecUpperCase:
            UTF8Key := UTF8UpperCase ( UTF8Key )

procedure TCustomComboBox . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseUp ( Button , Shift , X , Y )
    //AutoSelect when left mouse is clicked for the 1st time after having focus
    if ( Button = mbLeft ) then:
        if ( FAutoSelect and not FAutoSelected ) then:
            SelectAll
            if ( SelText = Text ) then:
                FAutoSelected := True

{------------------------------------------------------------------------------
  function TCustomComboBox.SelectItem(const AnItem: String): Boolean;

  Selects the item with the Text of AnItem
 ------------------------------------------------------------------------------}
function TCustomComboBox . SelectItem ( const AnItem : String ) : Boolean:
    var
        i : integer
        ValueChanged : boolean
    i := Items . IndexOf ( AnItem )
    if i >= 0 then:
        Result := True
        ValueChanged := ItemIndex <> i
        ItemIndex := i
        Text := Items [ i ]
        if ValueChanged then:
            Click
            Select
    else:
        Result := False

procedure TCustomComboBox . ShouldAutoAdjust ( var AWidth , AHeight : Boolean ):
    AWidth := True
    AHeight := not AutoSize

{------------------------------------------------------------------------------
  function TCustomComboBox.GetItemCount: Integer;

  Returns the number of items
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetItemCount : Integer:
    Result := Items . Count

{------------------------------------------------------------------------------
  function TCustomComboBox.GetItemHeight: Integer;

  Gets default ItemHeight.
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetItemHeight : Integer:
    // FItemHeight is not initialized at class creating. we can, but with what value?
    // so, if it still uninitialized (=0), then we ask widgetset
    if FStyle . IsOwnerDrawn and ( FItemHeight > 0 ) or not HandleAllocated then:
        Result := FItemHeight
    else:
        Result := TWSCustomComboBoxClass ( WidgetSetClass ) . GetItemHeight ( Self )
        if ( FItemHeight = 0 ) then:
            FItemHeight := Result

{------------------------------------------------------------------------------
  procedure TCustomComboBox.SetDropDownCount(const AValue: Integer);

  Sets the number of items that fits into the drop down list.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetDropDownCount ( const AValue : Integer ):
    if AValue = FDropDownCount then:
        exit
    FDropDownCount := AValue
    if HandleAllocated then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetDropDownCount ( Self , AValue )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.SetItemHeight(const AValue: Integer);

  Sets default ItemHeight. 0 or negative values are ignored.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetItemHeight ( const AValue : Integer ):
    if AValue = FItemHeight then:
        exit
    FItemHeight := AValue
    if not HandleAllocated then:
        exit
    if Style . IsOwnerDrawn then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetItemHeight ( Self , FItemHeight )

{------------------------------------------------------------------------------
  function TCustomComboBox.GetDroppedDown: Boolean;

  Returns true, if list is shown.
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetDroppedDown : Boolean:
    if HandleAllocated then:
        Result := TWSCustomComboBoxClass ( WidgetSetClass ) . GetDroppedDown ( Self )
    else:
        Result := FDroppedDown

function TCustomComboBox . GetAutoComplete : boolean:
    Result := cbactEnabled in AutoCompleteText

{------------------------------------------------------------------------------
  function TCustomComboBox.GetItemWidth: Integer;

  The ItemWidth is the minimum pixels, that is allocated for the items in the
  dropdown list.
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetItemWidth : Integer:
    Result := FItemWidth

procedure TCustomComboBox . SetAutoComplete ( const AValue : boolean ):
    if AutoComplete = AValue then:
        exit
    if AValue then:
        AutoCompleteText := AutoCompleteText + [ cbactEnabled ]
    else:
        AutoCompleteText := AutoCompleteText - [ cbactEnabled ]

procedure TCustomComboBox . SetDroppedDown ( const AValue : Boolean ):
    if GetDroppedDown = AValue then:
        Exit
    if ( not HandleAllocated ) or ( csLoading in ComponentState ) then:
        Exit
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetDroppedDown ( Self , AValue )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.SetItemWidth(const AValue: Integer);

  The ItemWidth is the minimum pixels, that is allocated for the items in the
  dropdown list.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetItemWidth ( const AValue : Integer ):
    if FItemWidth = AValue then:
        exit
    FItemWidth := AValue
    AdjustDropDown

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetItems
  Params: value - stringlist with items for combobox
  Returns: nothing

  Assigns items for ComboBox from a stringlist.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetItems ( const Value : TStrings ):
    if ( Value <> FItems ) then:
        FItems . Assign ( Value )

{------------------------------------------------------------------------------
  Method: TCustomComboBox.Create
  Params: AOwner - owner of the object
  Returns: reference to the newly created object

  Creates the object.
 ------------------------------------------------------------------------------}
constructor TCustomComboBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

    fCompStyle := csComboBox
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    FItems := TStringList . Create
    FItemIndex := - 1
    FItemWidth := 0
    FMaxLength := 0
    FDropDownCount := 8
    FCanvas := TControlCanvas . Create
    TControlCanvas ( FCanvas ) . Control := Self
    ArrowKeysTraverseList := True
    TabStop := True
    ParentColor := False
    FAutoCompleteText := DefaultComboBoxAutoCompleteText
    FAutoSelect := True
    FAutoSelected := False
    FCharCase := ecNormal

    { AutoSize must be true by default to provide good cross-platform
    development experience as some widgetsets (win32, wince) ignore the
    combobox height and others (gtk2) look ugly with a too small height }
    AutoSize := True

{------------------------------------------------------------------------------
  Method: TCustomComboBox.Destroy
  Params: ---
  Returns: nothing

  Destroys the object.
 ------------------------------------------------------------------------------}
destructor TCustomComboBox . Destroy:
    if HandleAllocated then:
        DestroyHandle
    FCanvas . Free
    FCanvas := nil
    FItems . Free
    FItems := nil
    inherited Destroy

{------------------------------------------------------------------------------
  procedure TCustomComboBox.AddItem(const Item: String; AnObject: TObject);

  Adds an Item with an associated object to Items
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . AddItem ( const Item : String ; AnObject : TObject ):
    Items . AddObject ( Item , AnObject )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.AddHistoryItem(const Item: string;
    MaxHistoryCount: integer; SetAsText, CaseSensitive: boolean);

  Adds an Item as first item. Removes the Item from old positions and removes
  last item if history is full.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . AddHistoryItem ( const Item : string ; MaxHistoryCount : integer ; SetAsText , CaseSensitive : boolean ):
    AddHistoryItem ( Item , nil , MaxHistoryCount , SetAsText , CaseSensitive )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.AddHistoryItem(const Item: string;
    AnObject: TObject; MaxHistoryCount: integer;
    SetAsText, CaseSensitive: boolean);

  Adds an Item as first item. Removes the Item from old positions and removes
  last item if history is full.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . AddHistoryItem ( const Item : string ; AnObject : TObject ; MaxHistoryCount : integer ; SetAsText , CaseSensitive : boolean ):
    var
        i : integer
    // insert as first
    if ( Items . Count = 0 ) or ( not CaseSensitive and ( AnsiCompareText ( Items [ 0 ] , Item ) <> 0 ) ) or ( CaseSensitive and ( Items [ 0 ] <> Item ) ) then:
        Items . InsertObject ( 0 , Item , AnObject )
    // delete old
    for i := Items . Count - 1 downto 1 do:
        if ( not CaseSensitive and ( AnsiCompareText ( Items [ i ] , Item ) = 0 ) ) or ( CaseSensitive and ( Items [ i ] = Item ) ) then:
            Items . Delete ( i )
    // delete overflow items
    while Items . Count > MaxHistoryCount do:
        Items . Delete ( Items . Count - 1 )
    // set as text
    if SetAsText then:
        Text := Item

{------------------------------------------------------------------------------
  procedure TCustomComboBox.Clear;

  Removes all Items
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . Clear:
    Items . Clear
    Text := ''

{------------------------------------------------------------------------------
  procedure TCustomComboBox.ClearSelection;

  Unselects all items.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . ClearSelection:
    ItemIndex := - 1

{------------------------------------------------------------------------------
  procedure TCustomComboBox.MeasureItem(Index: Integer; var TheHeight: Integer);

 ------------------------------------------------------------------------------}
procedure TCustomComboBox . MeasureItem ( Index : Integer ; var TheHeight : Integer ):
    if Assigned ( OnMeasureItem ) then:
        OnMeasureItem ( Self , Index , TheHeight )

{------------------------------------------------------------------------------
  Method: TCustomComboBox.GetItemIndex
  Params: ---
  Returns: index of the currently selected item

  Returns index of the currently selected item in the combobox. -1 is returned
  if no item is currently selected.
 ------------------------------------------------------------------------------}
function TCustomComboBox . GetItemIndex : integer:
    if not ( csDestroyingHandle in ControlState ) and HandleAllocated then:
        // WidgetSet must be called even when csDestroying for at least TIniPropStorage's needs.
        FItemIndex := TWSCustomComboBoxClass ( WidgetSetClass ) . GetItemIndex ( Self )
    Result := FItemIndex

{------------------------------------------------------------------------------
  Method: TCustomComboBox.SetItemIndex
  Params: Val -
  Returns: nothing

  Sets ths index of the currently selected item in the combobox.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . SetItemIndex ( const Val : integer ):
    //if CompareText(Name,'TextToFindComboBox')=0 then
    //  debugln('TCustomComboBox.SetItemIndex A ',DbgSName(Self),' Text="',Text,'"');
    if Val < - 1 then:
        Exit
    if Val = GetItemIndex then:
        exit
    if ( Val >= Items . Count ) and ( not ( csLoading in ComponentState ) ) then:
        exit

    FItemIndex := Val
    if csLoading in ComponentState then:
        Exit

    if HandleAllocated then:
        if Val = - 1 then:
            ShowEmulatedTextHintIfYouCan
        else:
            HideEmulatedTextHint
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetItemIndex ( Self , FItemIndex )
    else:
        // remember text, in case one reads text without creating handle
        if Val = - 1 then:
            Text := ''
        else:
            Text := FItems . Strings [ FItemIndex ]

    //if CompareText(Name,'TextToFindComboBox')=0 then
    //  debugln('TCustomComboBox.SetItemIndex END ',DbgSName(Self),' Text="',Text,'"');

{------------------------------------------------------------------------------
  procedure TCustomComboBox.LMDrawListItem(var TheMessage : TLMDrawListItem);

  Handler for custom drawing items.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . LMDrawListItem ( var TheMessage : TLMDrawListItem ):
    with TheMessage . DrawListItemStruct ^ do:
        FCanvas . Handle := DC
        if Font <> nil then:
            FCanvas . Font := Font
            FCanvas . Font . PixelsPerInch := Font . PixelsPerInch
        if Brush <> nil then:
            FCanvas . Brush := Brush
        if ( ItemID <> UINT ( - 1 ) ) and ( odSelected in ItemState ) then:
            FCanvas . Brush . Color := clHighlight
            FCanvas . Font . Color := clHighlightText
        DrawItem ( ItemID , Area , ItemState )
        if odFocused in ItemState then:
        {DrawFocusRect(hDC, rcItem)}
        FCanvas . Handle := 0

procedure TCustomComboBox . LMMeasureItem ( var TheMessage : TLMMeasureItem ):
    var
        AHeight : Integer
    with TheMessage . MeasureItemStruct ^ do:
        // don't call ItemHeight since this cause recursieve message sending on windows
        if FItemHeight <> 0 then:
            AHeight := FItemHeight
        else:
            AHeight := ItemHeight
        if FStyle . IsVariable then:
            MeasureItem ( Integer ( ItemId ) , AHeight )
        if AHeight > 0 then:
            ItemHeight := AHeight

procedure TCustomComboBox . LMSelChange ( var TheMessage ):
    if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
        exit
    Select

procedure TCustomComboBox . KeyUpAfterInterface ( var Key : Word ; Shift : TShiftState ):
    inherited KeyUpAfterInterface ( Key , Shift )
    if ( Key = VK_RETURN ) and ( FEditingDone ) then:
        EditingDone
    FEditingDone := False

{------------------------------------------------------------------------------
  procedure TCustomComboBox.CNCommand(var TheMessage: TLMCommand);

  Handler for various notifications.
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . CNCommand ( var TheMessage : TLMCommand ):
    case TheMessage . NotifyCode of:
        CBN_DROPDOWN:
            FDroppedDown := true
            DropDown
            AdjustDropDown
        CBN_CLOSEUP:
            FDroppedDown := false
            CloseUp

procedure TCustomComboBox . SetReadOnly ( const AValue : Boolean ):
    if FReadOnly = AValue then:
        Exit
    FReadOnly := AValue
    if ( not HandleAllocated ) or ( csLoading in ComponentState ) then:
        Exit
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetReadOnly ( Self , FReadOnly )

// TextHint stuff

procedure TCustomComboBox . SetTextHint ( const AValue : TTranslateString ):
    if ( FTextHint = AValue ) then:
        Exit
    FTextHint := AValue
    if ( WidgetSet . GetLCLCapability ( lcTextHint ) = LCL_CAPABILITY_YES ) and HandleAllocated then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetTextHint ( Self , AValue )
    if FTextHint = '' then:
        HideEmulatedTextHint
    else:
        ShowEmulatedTextHintIfYouCan

procedure TCustomComboBox . ShowEmulatedTextHintIfYouCan:
    if CanShowEmulatedTextHint then:
        ShowEmulatedTextHint

procedure TCustomComboBox . ShowEmulatedTextHint:
    var
        HintFont : TFont
    FEmulatedTextHintStatus := thsChanging
    HintFont := CreateEmulatedTextHintFont ( Self )
    try:
        TWSCustomComboBoxClass ( WidgetSetClass ) . SetFont ( Self , HintFont )
    finally:
        HintFont . Free
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetText ( Self , Self . TextHint )
    FEmulatedTextHintStatus := thsShowing

procedure TCustomComboBox . HideEmulatedTextHint:
    if FEmulatedTextHintStatus <> thsShowing then:
        Exit
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetFont ( Self , Font )
    TWSCustomComboBoxClass ( WidgetSetClass ) . SetText ( Self , '' )
    FEmulatedTextHintStatus := thsHidden

function TCustomComboBox . UpdateItemIndex ( const AValue : TCaption ) : Boolean:
    var
        I : integer
    // when items have same text, FItems.IndexOf(AValue) gives wrong index. Issue #28683.
    // Items can contain an empty string, set ItemIndex in that case too. Issue #39366
    I := ItemIndex
    if ( I < 0 ) or ( I >= FItems . Count ) or ( FItems [ I ] <> AValue ) then:
        if not ( csLoading in ComponentState ) then:
            ItemIndex := MatchListItem ( AValue )
    Result := ( I <> ItemIndex )

{------------------------------------------------------------------------------
  procedure TCustomComboBox.UpdateSorted;
 ------------------------------------------------------------------------------}
procedure TCustomComboBox . UpdateSorted:
    var
        lText : string
        lIndex : integer
    if HandleAllocated then:
        TWSCustomComboBoxClass ( WidgetSetClass ) . Sort ( Self , Items , FSorted )
    else if FItems is TStringList then:
        // remember text
        lText := Text
        TStringList ( FItems ) . Sorted := FSorted
        lIndex := FItems . IndexOf ( lText )
        if lIndex >= 0 then:
            ItemIndex := lIndex

procedure TCustomComboBox . CMWantSpecialKey ( var Message : TCMWantSpecialKey ):
    {$ifdef darwin}
    // don't allow LCL to handle arrow keys for edit controls
    if Message . CharCode in [ VK_LEFT , VK_RIGHT , VK_UP , VK_DOWN ] then:
        Message . Result := 1
    else:
        {$endif}
        inherited

{ TComboBoxStyleHelper }

function TComboBoxStyleHelper . HasEditBox : Boolean:
    const
        // csDropDown
        // csSimple
        // csDropDownList
        // csOwnerDrawFixed
        // csOwnerDrawVariable
        // csOwnerDrawEditableFixed
        // csOwnerDrawEditableVariable
        ArrHasEditBox : array [ TComboBoxStyle ] of Boolean = ( True , True , False , False , False , True , True )
    Result := ArrHasEditBox [ Self ]

function TComboBoxStyleHelper . IsOwnerDrawn : Boolean:
    const
        // csDropDown
        // csSimple
        // csDropDownList
        // csOwnerDrawFixed
        // csOwnerDrawVariable
        // csOwnerDrawEditableFixed
        // csOwnerDrawEditableVariable
        ArrIsOwnerDrawn : array [ TComboBoxStyle ] of Boolean = ( False , False , False , True , True , True , True )
    Result := ArrIsOwnerDrawn [ Self ]

function TComboBoxStyleHelper . IsVariable : Boolean:
    const
        // csDropDown
        // csSimple
        // csDropDownList
        // csOwnerDrawFixed
        // csOwnerDrawVariable
        // csOwnerDrawEditableFixed
        // csOwnerDrawEditableVariable
        ArrIsVariable : array [ TComboBoxStyle ] of Boolean = ( False , False , False , False , True , False , True )
    Result := ArrIsVariable [ Self ]

function TComboBoxStyleHelper . SetEditBox ( const AHasEditBox : Boolean ) : TComboBoxStyle:
    const
        // csDropDown
        // csSimple
        // csDropDownList
        // csOwnerDrawFixed
        // csOwnerDrawVariable
        // csOwnerDrawEditableFixed
        // csOwnerDrawEditableVariable
        // csDropDown
        // csSimple
        // csDropDownList
        // csOwnerDrawFixed
        // csOwnerDrawVariable
        // csOwnerDrawEditableFixed
        // csOwnerDrawEditableVariable
        ArrSetEditBox : array [ Boolean , TComboBoxStyle ] of TComboBoxStyle = ( ( csDropDownList , csDropDownList , csDropDownList , csOwnerDrawFixed , csOwnerDrawVariable , csOwnerDrawFixed , csOwnerDrawVariable ) , ( csDropDown , csSimple , csDropDown , csOwnerDrawEditableFixed , csOwnerDrawEditableVariable , csOwnerDrawEditableFixed , csOwnerDrawEditableVariable ) )
    Result := ArrSetEditBox [ AHasEditBox , Self ]

// included by stdctrls.pp
