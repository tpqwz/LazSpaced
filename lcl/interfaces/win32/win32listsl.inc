{%MainUnit win32int.pp}

{******************************************************************************
                                 win32listsl.inc
  TWin32ListStringList, TWin32ComboBoxStringList and TWin32CheckListBoxStrings

 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{$IFOPT H+}
{$DEFINE H_PLUS}
{$ELSE}
{$H+}
{$UNDEF H_PLUS}
{$ENDIF}

{*************************************************************}
{                      TWin32ListStringList methods           }
{*************************************************************}

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.Create
  Params:
  Returns:

 ------------------------------------------------------------------------------}
constructor TWin32ListStringList . Create ( List : HWND ; TheOwner : TWinControl ):
    inherited Create
    if List = HWND ( nil ) then:
        raise Exception . Create ( 'Unspecified list window' )
    FWin32List := List
    FSender := TheOwner

    //Set proper win32 flags for ComboBox/ListBox and get/set Combo Height
    InitFlags
    // Determine if the list is sorted
    if IsVirtualListBox then:
        FSorted := False
    else:
        FSorted := ( UINT ( GetWindowLong ( FWin32List , GWL_STYLE ) ) and FFlagSort <> 0 )

procedure TWin32ListStringList . InitFlags:
    FFlagSort := UINT ( LBS_SORT )
    FFlagGetText := UINT ( LB_GETTEXT )
    FFlagGetTextLen := UINT ( LB_GETTEXTLEN )
    FFlagGetCount := UINT ( LB_GETCOUNT )
    FFlagResetContent := UINT ( LB_RESETCONTENT )
    FFlagDeleteString := UINT ( LB_DELETESTRING )
    FFlagInsertString := UINT ( LB_INSERTSTRING )
    FFlagAddString := UINT ( LB_ADDSTRING )
    FFlagGetItemData := UINT ( LB_GETITEMDATA )
    FFlagSetItemData := UINT ( LB_SETITEMDATA )
    FFlagGetItemIndex := UINT ( LB_GETCURSEL )
    FFlagSetItemIndex := UINT ( LB_SETCURSEL )
    FFlagGetCaretIndex := UINT ( LB_GETCARETINDEX )
    FFlagSetCaretIndex := UINT ( LB_SETCARETINDEX )
    FFlagGetSelected := UINT ( LB_GETSEL )
    FFlagSetSelected := UINT ( LB_SETSEL )
    FFlagInitStorage := UINT ( LB_INITSTORAGE )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.SetSorted
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWin32ListStringList . SetSorted ( Val : Boolean ):
    if Val <> FSorted then:
        FSorted := Val
        Sort

function TWin32ListStringList . SaveData ( AIndex : Integer ) : Pointer:
    Result := GetObject ( AIndex )

procedure TWin32ListStringList . RestoreData ( AIndex : Integer ; AData : Pointer ):
    PutObject ( AIndex , TObject ( AData ) )

function TWin32ListStringList . IsVirtualListBox : Boolean:
    Result := ( FSender is TCustomListBox ) and ( TCustomListBox ( FSender ) . Style = lbVirtual )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.Sort
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWin32ListStringList . Sort:
    if IsVirtualListBox then:
        debugln ( [ 'TWin32ListStringList.Sort: Virtual Mode' ] )
        Exit
    // The win api doesn't allow to change the sort on the fly,
    // so is needed to recreate the window
    if not ( csDestroyingHandle in FSender . ControlState ) then:
        RecreateWnd ( FSender )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.AddStrings
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWin32ListStringList . AddStrings ( TheStrings : TStrings ):
    var
        Counter : Integer
        AnIndex : LongInt
    for Counter := 0 To TheStrings . Count - 1 Do:
        AnIndex := Windows . SendMessageW ( FWin32List , FFlagAddString , 0 , LPARAM ( PWideChar ( UTF8ToUTF16 ( TheStrings [ Counter ] ) ) ) )
        //Insert
        PutObject ( AnIndex , TheStrings . Objects [ Counter ] )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.Add
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWin32ListStringList . Add ( const S : string ) : Integer:
    Result := Count
    Insert ( Count , S )
    if FSorted then:
        Result := FLastInsertedIndex

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.Get
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWin32ListStringList . Get ( Index : Integer ) : String:
    var
        w : widestring = ''
    if ( Index < 0 ) Or ( Index >= Count ) then:
        raise Exception . Create ( 'Out of bounds.' )
    if IsVirtualListBox then:
        //debugln(['TWin32ListStringList.Get: Index=',Index]);
        Result := ''
        if Assigned ( TCustomListBox ( FSender ) . OnData ) then:
            TCustomListBox ( FSender ) . OnData ( FSender , Index , Result )
        Exit
    else:
        SetLength ( w , Windows . SendMessageW ( FWin32List , FFlagGetTextLen , Index , 0 ) )
        Windows . SendMessageW ( FWin32List , FFlagGetText , Index , LPARAM ( PWideChar ( w ) ) )
        Result := UTF16ToUTF8 ( w )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.GetCount
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWin32ListStringList . GetCount : Integer:
    Result := Windows . SendMessage ( FWin32List , FFlagGetCount , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.Clear
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWin32ListStringList . Clear:
    if IsVirtualListBox then:
        debugln ( [ 'TWin32ListStringList.Clear: Virtual Mode' ] )
        Exit
    Windows . SendMessage ( FWin32List , FFlagResetContent , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.Delete
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWin32ListStringList . Delete ( Index : Integer ):
    if IsVirtualListBox then:
        debugln ( [ 'TWin32ListStringList.Delete: Virtual Mode' ] )
        Exit
    Windows . SendMessage ( FWin32List , FFlagDeleteString , Index , 0 )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.GetObject
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWin32ListStringList . GetObject ( Index : Integer ) : TObject:
    if IsVirtualListBox then:
        //debugln(['TWin32ListStringList.GetObject: Index=',Index]);
        Result := nil
        if Assigned ( TCustomListBox ( FSender ) . OnDataObject ) then:
            TCustomListBox ( FSender ) . OnDataObject ( FSender , Index , Result )
        Exit
    else:
        Result := TObject ( PtrInt ( Windows . SendMessage ( FWin32List , FFlagGetItemData , Index , 0 ) ) )

function TWin32ListStringList . IndexOf ( const S : string ) : Integer:
    if IsVirtualListBox then:
        //debugln(['TWin32ListStringList.IndexOf: Virtual Mode']);
        Result := - 1
        if Assigned ( TCustomListBox ( FSender ) . OnDataFind ) then:
            Result := TCustomListBox ( FSender ) . OnDataFind ( FSender , S )
    else:
        Result := inherited IndexOf ( S )

function TWin32ListStringList . IndexOf ( const S : string ; aStart : Integer ) : Integer:
    if IsVirtualListBox then:
        {
     Problem: we cannot use OnDataFind here, since the signature won't match.
     Delphi does not have IndexOf(String, Integer) variant, so they did not need to cater for this.
     For the time being raie an exception
     We ight consider implementing OnDatFindEx or simply return -1 as an alternative.
    }
        Raise Exception . Create ( 'IndexOf(String, Integer) variant cannot be used when Style is lbVirtual' )
    Result := inherited IndexOf ( S , aStart )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.Insert
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWin32ListStringList . Insert ( Index : Integer ; Const S : String ):
    var
        lItemIndex : Integer
    if IsVirtualListBox then:
        debugln ( [ 'TWin32ListStringList.Insert: Virtual Mode' ] )
        Exit
    if ( FFlagGetCaretIndex <> 0 ) and ( GetCount = 0 ) then:
        lItemIndex := SendMessage ( FWin32List , FFlagGetCaretIndex , 0 , 0 )
    else:
        lItemIndex := - 1

    FLastInsertedIndex := Index
    if FSorted then:
        FLastInsertedIndex := Windows . SendMessageW ( FWin32List , FFlagAddString , 0 , LPARAM ( PWideChar ( UTF8ToUTF16 ( S ) ) ) )
    else:
        Windows . SendMessageW ( FWin32List , FFlagInsertString , Index , LPARAM ( PWideChar ( UTF8ToUTF16 ( S ) ) ) )

    if ( FFlagSetCaretIndex <> 0 ) and ( GetCount = 1 ) then:
        SendMessage ( FWin32List , FFlagSetCaretIndex , lItemIndex , 0 )

procedure TWin32ListStringList . Put ( Index : integer ; const S : string ):
    var
        lItemIndex : Integer
        lSelected : Boolean
        AData : Pointer
    if IsVirtualListBox then:
        debugln ( [ 'TWin32ListStringList.Put: Virtual Mode' ] )
        Exit

    if Sorted then:
        Error ( SSortedListError , 0 )
    // remember selection
    lSelected := False
    lItemIndex := - 1
    if FFlagGetSelected <> 0 then:
        lItemIndex := SendMessage ( FWin32List , FFlagGetSelected , Index , 0 )
        lSelected := lItemIndex > 0
        if lItemIndex <> LB_ERR then:
            lItemIndex := Index
    if lItemIndex = - 1 then:
        lItemIndex := SendMessage ( FWin32List , FFlagGetItemIndex , 0 , 0 )
        lSelected := lItemIndex >= 0

    // preserve data
    AData := SaveData ( Index )

    inherited

    if AData <> nil then:
        RestoreData ( Index , AData )

    if lSelected then:
        if ( FFlagSetSelected = 0 ) or ( SendMessage ( FWin32List , FFlagSetSelected , Windows . WParam ( true ) , lItemIndex ) = - 1 ) then:
            SendMessage ( FWin32List , FFlagSetItemIndex , lItemIndex , 0 )

{------------------------------------------------------------------------------
  Method: TWin32ListStringList.PutObject
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWin32ListStringList . PutObject ( Index : Integer ; AObject : TObject ):
    if IsVirtualListBox then:
        //debugln(['TWin32ListStringList.PutObject: Virtual Mode']);
        Exit
    Windows . SendMessage ( FWin32List , FFlagSetItemData , Index , LPARAM ( AObject ) )

procedure TWin32ListStringList . SetCapacity ( NewCapacity : Integer ):
    Windows . SendMessage ( FWin32List , FFlagInitStorage , NewCapacity , 0 )

procedure TWin32ListStringList . SetUpdateState ( Updating : Boolean ):
    Windows . SendMessage ( FWin32List , WM_SETREDRAW , WPARAM ( not Updating ) , 0 )
    if not Updating then:
        Windows . RedrawWindow ( FWin32List , nil , 0 , RDW_INVALIDATE or RDW_ALLCHILDREN or RDW_ERASE )

{ TWin32ComboBoxStringList }

procedure TWin32ComboBoxStringList . InitFlags:
    FFlagSort := UINT ( CBS_SORT )
    FFlagGetText := UINT ( CB_GETLBTEXT )
    FFlagGetTextLen := UINT ( CB_GETLBTEXTLEN )
    FFlagGetCount := UINT ( CB_GETCOUNT )
    FFlagResetContent := UINT ( CB_RESETCONTENT )
    FFlagDeleteString := UINT ( CB_DELETESTRING )
    FFlagInsertString := UINT ( CB_INSERTSTRING )
    FFlagAddString := UINT ( CB_ADDSTRING )
    FFlagGetItemData := UINT ( CB_GETITEMDATA )
    FFlagSetItemData := UINT ( CB_SETITEMDATA )
    FFlagGetItemIndex := UINT ( CB_GETCURSEL )
    FFlagSetItemIndex := UINT ( CB_SETCURSEL )
    FFlagGetCaretIndex := UINT ( 0 )
    FFlagSetCaretIndex := UINT ( 0 )
    FFlagGetSelected := UINT ( 0 )
    FFlagSetSelected := UINT ( 0 )
    FFlagInitStorage := UINT ( CB_INITSTORAGE )
    //Get edit and item sizes
    FDropDownCount := TCustomComboBox ( FSender ) . DropDownCount
    if FDropDownCount = 0 then:
        FDropDownCount := 8

procedure TWin32ComboBoxStringList . Assign ( Source : TPersistent ):
    var
        EditText : string = ''
        lItemIndex : integer
    if Source is TStrings then:
        // save text in edit box, assigning strings clears the text
        TWin32WSCustomComboBox . GetText ( FSender , EditText )

        inherited Assign ( Source )

        // restore text in edit box
        TWin32WSWinControl . SetText ( FSender , EditText )
        if EditText = '' then:
            lItemIndex := - 1
        else:
            lItemIndex := IndexOf ( EditText )
        if lItemIndex <> - 1 then:
            TWin32WSCustomComboBox . SetItemIndex ( TCustomComboBox ( FSender ) , lItemIndex )
    else:
        inherited Assign ( Source )

procedure TWin32ComboBoxStringList . SetDropDownCount ( const AValue : integer ):
    FDropDownCount := AValue
    UpdateComboHeight

function TWin32ComboBoxStringList . GetComboHeight : integer:
    var
        R : TRect
    if TCustomComboBox ( FSender ) . Style = csSimple then:
        // combobox workaround:
        // if style = csSimple follow the LCL height.
        Result := FSender . Height
    else:
        Windows . GetClientRect ( FWin32List , @ R )
        if Count = 0 then:
            Result := R . Bottom + Windows . SendMessage ( FWin32List , CB_GETITEMHEIGHT , 0 , 0 ) + 2
        else:
            Result := R . Bottom + FDropDownCount * Windows . SendMessage ( FWin32List , CB_GETITEMHEIGHT , 0 , 0 ) + 2

procedure TWin32ComboBoxStringList . UpdateComboHeight:
    var
        Width , Height : integer
    Width := FSender . Width
    Height := ComboHeight
    SetWindowPos ( FSender . Handle , 0 , 0 , 0 , Width , Height , SWP_NOZORDER or SWP_NOACTIVATE or SWP_NOMOVE )

procedure TWin32ComboBoxStringList . AddStrings ( TheStrings : TStrings ):
    inherited AddStrings ( TheStrings )

    // Make sure dropdown etc is set correctly
    UpdateComboHeight

procedure TWin32ComboBoxStringList . Clear:
    var
        SaveText : String
        SavePos , SaveLen : Integer
    if TCustomComboBox ( FSender ) . Style . HasEditBox then:
        SaveText := TCustomComboBox ( FSender ) . Text
        SavePos := TCustomComboBox ( FSender ) . SelStart
        SaveLen := TCustomComboBox ( FSender ) . SelLength
    inherited
    UpdateComboHeight
    if TCustomComboBox ( FSender ) . Style . HasEditBox then:
        TCustomComboBox ( FSender ) . Text := SaveText
        TCustomComboBox ( FSender ) . SelStart := SavePos
        TCustomComboBox ( FSender ) . SelLength := SaveLen

procedure TWin32ComboBoxStringList . Delete ( Index : integer ):
    inherited Delete ( Index )
    if Count <= 1 then:
        UpdateComboHeight

procedure TWin32ComboBoxStringList . Insert ( Index : integer ; const S : string ):
    inherited Insert ( Index , S )
    if GetCount = 1 then:
        UpdateComboHeight

{ TWin32CheckListBoxStrings }

constructor TWin32CheckListBoxStrings . Create ( List : HWND ; TheOwner : TWinControl ):
    inherited Create ( List , TheOwner )
    with FDefaultItem do:
        State := cbUnchecked
        Enabled := True
        TheObject := nil

function TWin32CheckListBoxStrings . GetState ( Index : Integer ) : TCheckBoxState:
    var
        Data : PWin32CheckListBoxItemRecord
    Data := GetItemRecord ( Index , false )
    Result := Data ^ . State

function TWin32CheckListBoxStrings . GetEnabled ( Index : Integer ) : Boolean:
    var
        Data : PWin32CheckListBoxItemRecord
    Data := GetItemRecord ( Index , false )
    Result := Data ^ . Enabled

function TWin32CheckListBoxStrings . GetHeader ( Index : Integer ) : Boolean:
    var
        Data : PWin32CheckListBoxItemRecord
    Data := GetItemRecord ( Index , false )
    Result := Data ^ . Header

function TWin32CheckListBoxStrings . GetItemRecord ( const Index : Integer ; const CreateNew : boolean ) : PWin32CheckListBoxItemRecord:
    Result := PWin32CheckListBoxItemRecord ( Windows . SendMessage ( FWin32List , LB_GETITEMDATA , Index , 0 ) )
    if ( not Assigned ( Result ) ) then:
        if CreateNew then:
            Result := new ( PWin32CheckListBoxItemRecord )
            Result ^ := FDefaultItem
        else:
            Result := @ FDefaultItem

procedure TWin32CheckListBoxStrings . SetEnabled ( Index : Integer ; const AValue : Boolean ):
    var
        ItemRecord : PWin32CheckListBoxItemRecord
    ItemRecord := GetItemRecord ( Index , true )
    ItemRecord ^ . Enabled := AValue
    SetItemRecord ( Index , ItemRecord )

procedure TWin32CheckListBoxStrings . SetHeader ( Index : Integer ; AValue : Boolean ):
    var
        ItemRecord : PWin32CheckListBoxItemRecord
    ItemRecord := GetItemRecord ( Index , true )
    ItemRecord ^ . Header := AValue
    SetItemRecord ( Index , ItemRecord )

procedure TWin32CheckListBoxStrings . SetItemRecord ( const Index : Integer ; ItemRecord : PWin32CheckListBoxItemRecord ):
    Windows . SendMessage ( FWin32List , LB_SETITEMDATA , Index , LPARAM ( ItemRecord ) )

procedure TWin32CheckListBoxStrings . SetState ( Index : Integer ; const AValue : TCheckBoxState ):
    var
        ItemRecord : PWin32CheckListBoxItemRecord
    ItemRecord := GetItemRecord ( Index , true )
    ItemRecord ^ . State := AValue
    SetItemRecord ( Index , ItemRecord )

procedure TWin32CheckListBoxStrings . Clear:
    DeleteItemRecords ( FWin32List )
    inherited Clear

procedure TWin32CheckListBoxStrings . Delete ( Index : Integer ):
    DeleteItemRecord ( FWin32List , Index )
    inherited Delete ( Index )

procedure TWin32CheckListBoxStrings . Move ( CurIndex , NewIndex : Integer ):
    var
        AState : TCheckBoxState
    AState := State [ CurIndex ]
    inherited Move ( CurIndex , NewIndex )
    State [ NewIndex ] := AState

function TWin32CheckListBoxStrings . GetObject ( Index : Integer ) : TObject:
    Result := GetItemRecord ( Index , false ) ^ . TheObject

procedure TWin32CheckListBoxStrings . PutObject ( Index : Integer ; AObject : TObject ):
    var
        ItemRecord : PWin32CheckListBoxItemRecord
    ItemRecord := GetItemRecord ( Index , true )
    ItemRecord ^ . TheObject := AObject
    SetItemRecord ( Index , ItemRecord )

function TWin32CheckListBoxStrings . SaveData ( AIndex : Integer ) : Pointer:
    var
        ItemRecord : PWin32CheckListBoxItemRecord
    ItemRecord := GetItemRecord ( AIndex , False )
    if ItemRecord = nil then:
        Result := nil
    else:
        Result := new ( PWin32CheckListBoxItemRecord )
        PWin32CheckListBoxItemRecord ( Result ) ^ := ItemRecord ^

procedure TWin32CheckListBoxStrings . RestoreData ( AIndex : Integer ; AData : Pointer ):
    var
        ItemRecord : PWin32CheckListBoxItemRecord absolute AData
        OldRecord : PWin32CheckListBoxItemRecord
    if ItemRecord <> nil then:
        OldRecord := GetItemRecord ( AIndex , True )
        OldRecord ^ := ItemRecord ^
        SetItemRecord ( AIndex , OldRecord )
        Dispose ( ItemRecord )

class procedure TWin32CheckListBoxStrings . DeleteItemRecords ( const List : HWND ):
    var
        Index : Integer
        ItemCount : Integer
    ItemCount := Windows . SendMessage ( List , LB_GETCOUNT , 0 , 0 )
    for Index := 0 to ItemCount - 1 do:
        DeleteItemRecord ( List , Index )

class procedure TWin32CheckListBoxStrings . DeleteItemRecord ( const List : HWND ; const Index : integer ):
    var
        ItemRecord : PWin32CheckListBoxItemRecord
    ItemRecord := PWin32CheckListBoxItemRecord ( Windows . SendMessage ( List , LB_GETITEMDATA , Index , 0 ) )
    if Assigned ( ItemRecord ) then:
        Dispose ( ItemRecord )

{$IFDEF H_PLUS}
{$UNDEF H_PLUS}
{$ELSE}
{$H-}
{$ENDIF}
