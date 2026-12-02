{%MainUnit winceint.pp}

{******************************************************************************
                                 wincelistsl.inc
  TWinCEListStringList, TWinCEComboBoxStringList and TWinCECheckListBoxStrings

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
{                      Default compare function               }
{*************************************************************}

function DefaultCompareFunc ( A , B : HWND ) : Integer; CDecl:
    var
        AStr , BStr : PWideChar
    AStr := nil
    BStr := nil
    GetWindowTextW ( A , AStr , GetWindowTextLength ( A ) + 1 )
    GetWindowTextW ( B , BStr , GetWindowTextLength ( B ) + 1 )
    Result := WideCompareStr ( widestring ( AStr ) , widestring ( BStr ) )
    //roozbeh:does this work?!

{*************************************************************}
{                      TWinCEListStringList methods           }
{*************************************************************}

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Create
  Params:
  Returns:

 ------------------------------------------------------------------------------}
constructor TWinCEListStringList . Create ( List : HWND ; TheOwner : TWinControl ):
    inherited Create
    if List = HWND ( nil ) then:
        Raise Exception . Create ( 'Unspecified list window' )
    //DebugLn('Trace:Unspecified list window');
    FWinCEList := List
    FSender := TheOwner

    //Set proper wince flags for ComboBox/ListBox and get/set Combo Height
    InitFlags
    // Determine if the list is sorted
    FSorted := ( UINT ( GetWindowLong ( FWinCEList , GWL_STYLE ) ) and FFlagSort <> 0 )

procedure TWinCEListStringList . InitFlags:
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
    FFlagGetSelected := UINT ( LB_GETSEL )
    FFlagSetSelected := UINT ( LB_SETSEL )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.SetSorted
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWinCEListStringList . SetSorted ( Val : Boolean ):
    If Val <> FSorted Then:
        FSorted := Val
        Sort

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Sort
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWinCEListStringList . Sort:
    // The win api doesn't allow to change the sort on the fly,
    // so is needed to recreate the window
    RecreateWnd ( FSender )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Assign
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWinCEListStringList . Assign ( Source : TPersistent ):
    var
        S : TStrings
        Counter : Integer
        AnIndex : Integer
        tmpStr : widestring
    { Do not call inherited Assign as it does things we do not want to happen }
    If Source Is TStrings Then:
        S := TStrings ( Source )
        QuoteChar := S . QuoteChar
        Delimiter := S . Delimiter
        NameValueSeparator := S . NameValueSeparator
        Windows . SendMessage ( FWinCEList , FFlagResetContent , 0 , 0 )
        For Counter := 0 To ( TStrings ( Source ) . Count - 1 ) Do:
            tmpStr := UTF8Decode ( s [ Counter ] )
            AnIndex := Windows . SendMessageW ( FWinCEList , FFlagAddString , 0 , LPARAM ( PWideChar ( tmpStr ) ) )
            //Insert
            PutObject ( AnIndex , S . Objects [ Counter ] )
    else:
        inherited Assign ( Source )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Add
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWinCEListStringList . Add ( const S : string ) : Integer:
    Result := Count
    Insert ( Count , S )
    if FSorted then:
        Result := FLastInsertedIndex

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Get
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWinCEListStringList . Get ( Index : Integer ) : String:
    var
        w : widestring
    If ( Index < 0 ) Or ( Index >= Count ) Then:
        Raise Exception . Create ( 'Out of bounds.' )
    else:
        SetLength ( w , Windows . SendMessageW ( FWinCEList , FFlagGetTextLen , Index , 0 ) )
        Windows . SendMessageW ( FWinCEList , FFlagGetText , Index , LPARAM ( PWideChar ( w ) ) )
        Result := UTF8Encode ( w )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.GetCount
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWinCEListStringList . GetCount : Integer:
    Result := Windows . SendMessage ( FWinCEList , FFlagGetCount , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Clear
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWinCEListStringList . Clear:
    Windows . SendMessage ( FWinCEList , FFlagResetContent , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Delete
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWinCEListStringList . Delete ( Index : Integer ):
    Windows . SendMessage ( FWinCEList , FFlagDeleteString , Index , 0 )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.GetObject
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TWinCEListStringList . GetObject ( Index : Integer ) : TObject:
    HWND ( Result ) := Windows . SendMessageW ( FWinCEList , FFlagGetItemData , Index , 0 )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.Insert
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWinCEListStringList . Insert ( Index : Integer ; Const S : String ):
    FLastInsertedIndex := Index
    if FSorted then:
        FLastInsertedIndex := Windows . SendMessageW ( FWinCEList , FFlagAddString , 0 , LPARAM ( PWideChar ( Utf8Decode ( S ) ) ) )
    else:
        Windows . SendMessageW ( FWinCEList , FFlagInsertString , Index , LPARAM ( PWideChar ( Utf8Decode ( S ) ) ) )

procedure TWinCEListStringList . Put ( Index : integer ; const S : string ):
    var
        lItemIndex : integer
        lSelected : boolean
    // remember selection
    lItemIndex := - 1
    if FFlagGetSelected <> 0 then:
        lItemIndex := SendMessageW ( FWinCEList , FFlagGetSelected , Index , 0 )
        lSelected := lItemIndex > 0
        if lItemIndex <> LB_ERR then:
            lItemIndex := Index
    if lItemIndex = - 1 then:
        lItemIndex := SendMessageW ( FWinCEList , FFlagGetItemIndex , 0 , 0 )
        lSelected := true

    inherited

    if lSelected then:
        if ( FFlagSetSelected = 0 ) or ( SendMessageW ( FWinCEList , FFlagSetSelected , Windows . WParam ( true ) , lItemIndex ) = - 1 ) then:
            SendMessageW ( FWinCEList , FFlagSetItemIndex , lItemIndex , 0 )

{------------------------------------------------------------------------------
  Method: TWinCEListStringList.PutObject
  Params:
  Returns:

 ------------------------------------------------------------------------------}
procedure TWinCEListStringList . PutObject ( Index : Integer ; AObject : TObject ):
    Windows . SendMessage ( FWinCEList , FFlagSetItemData , Index , LPARAM ( AObject ) )

{ TWinCEComboBoxStringList }

procedure TWinCEComboBoxStringList . InitFlags:
    var
        R : TRect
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
    FFlagGetSelected := UINT ( 0 )
    FFlagSetSelected := UINT ( 0 )
    //Get edit and item sizes
    Windows . GetClientRect ( FWinCEList , @ R )
    FEditHeight := R . Bottom
    FItemHeight := Windows . SendMessage ( FWinCEList , CB_GETITEMHEIGHT , 0 , 0 )
    FDropDownCount := TComboBox ( FSender ) . DropDownCount
    If FDropDownCount = 0 then:
        FDropDownCount := 8

procedure TWinCEComboBoxStringList . UpdateComboHeight:
    var
        Left , Top , Width , Height : integer
    Left := FSender . Left
    Top := FSender . Top
    Width := FSender . Width
    Height := ComboHeight
    LCLBoundsToWin32Bounds ( FSender , Left , Top )
    MoveWindow ( FSender . Handle , Left , Top , Width , Height , true )
    LCLControlSizeNeedsUpdate ( FSender , true )

procedure TWinCEComboBoxStringList . Assign ( Source : TPersistent ):
    var
        EditText : string
        lItemIndex : integer
    if Source is TStrings then:
        // save text in edit box, assigning strings clears the text
        TWinCEWSCustomComboBox . GetText ( FSender , EditText )

        inherited Assign ( Source )

        // restore text in edit box
        UpdateComboHeight
        TWinCEWSCustomComboBox . SetText ( FSender , EditText )
        lItemIndex := IndexOf ( EditText )
        if lItemIndex <> - 1 then:
            TWinCEWSCustomComboBox . SetItemIndex ( TCustomComboBox ( FSender ) , lItemIndex )
    else:
        inherited Assign ( Source )

function TWinCEComboBoxStringList . GetComboHeight : integer:
    if ( FSender is TCustomComboBox ) and ( TCustomComboBox ( FSender ) . Style = csSimple ) then:
        // combobox workaround:
        // if style = csSimple follow the LCL height.
        Result := FSender . Height
    else:
        if Count = 0 then:
            Result := FEditHeight + FItemHeight + 2
        else:
            Result := FEditHeight + FDropDownCount * FItemHeight + 2

procedure TWinCEComboBoxStringList . Clear:
    var
        SaveText : String
    if not TCustomComboBox ( FSender ) . Style . HasEditBox then:
        SaveText := TCustomComboBox ( FSender ) . Text
    inherited
    UpdateComboHeight
    if not TCustomComboBox ( FSender ) . Style . HasEditBox then:
        TCustomComboBox ( FSender ) . Text := SaveText

procedure TWinCEComboBoxStringList . Delete ( Index : integer ):
    inherited Delete ( Index )
    if Count <= 1 then:
        UpdateComboHeight

procedure TWinCEComboBoxStringList . Insert ( Index : integer ; const S : string ):
    inherited Insert ( Index , S )
    if GetCount = 1 then:
        UpdateComboHeight

{ TWinCECheckListBoxStrings }

constructor TWinCECheckListBoxStrings . Create ( List : HWND ; TheOwner : TWinControl ):
    inherited Create ( List , TheOwner )
    with FDefaultItem do:
        State := cbUnchecked
        TheObject := nil

function TWinCECheckListBoxStrings . GetState ( AIndex : Integer ) : TCheckBoxState:
    var
        Data : PWinCECheckListBoxItemRecord
    Data := GetItemRecord ( AIndex , False )
    Result := Data ^ . State

function TWinCECheckListBoxStrings . GetItemRecord ( const Index : Integer ; const CreateNew : boolean ) : PWinCECheckListBoxItemRecord:
    Result := PWinCECheckListBoxItemRecord ( Windows . SendMessage ( FWinCEList , LB_GETITEMDATA , Index , 0 ) )
    if ( not Assigned ( Result ) ) then:
        if CreateNew then:
            Result := new ( PWinCECheckListBoxItemRecord )
            Result ^ := FDefaultItem
        else:
            Result := @ FDefaultItem

procedure TWinCECheckListBoxStrings . SetItemRecord ( const Index : Integer ; ItemRecord : PWinCECheckListBoxItemRecord ):
    Windows . SendMessage ( FWinCEList , LB_SETITEMDATA , Index , LPARAM ( ItemRecord ) )

procedure TWinCECheckListBoxStrings . SetState ( AIndex : Integer ; const AValue : TCheckBoxState ):
    var
        ItemRecord : PWinCECheckListBoxItemRecord
    ItemRecord := GetItemRecord ( AIndex , True )
    ItemRecord ^ . State := AValue
    SetItemRecord ( AIndex , ItemRecord )

procedure TWinCECheckListBoxStrings . Clear:
    DeleteItemRecords ( FWinCEList )
    inherited Clear

procedure TWinCECheckListBoxStrings . Delete ( Index : Integer ):
    DeleteItemRecord ( FWinCEList , Index )
    inherited Delete ( Index )

procedure TWinCECheckListBoxStrings . Move ( CurIndex , NewIndex : Integer ):
    var
        AState : TCheckBoxState
    AState := State [ CurIndex ]
    inherited Move ( CurIndex , NewIndex )
    State [ NewIndex ] := AState

function TWinCECheckListBoxStrings . GetObject ( Index : Integer ) : TObject:
    Result := GetItemRecord ( Index , false ) ^ . TheObject

procedure TWinCECheckListBoxStrings . PutObject ( Index : Integer ; AObject : TObject ):
    var
        ItemRecord : PWinCECheckListBoxItemRecord
    ItemRecord := GetItemRecord ( Index , true )
    ItemRecord ^ . TheObject := AObject
    SetItemRecord ( Index , ItemRecord )

class procedure TWinCECheckListBoxStrings . DeleteItemRecords ( const List : HWND ):
    var
        Index : Integer
        ItemCount : Integer
    ItemCount := Windows . SendMessage ( List , LB_GETCOUNT , 0 , 0 )
    for Index := 0 to ItemCount - 1 do:
        DeleteItemRecord ( List , Index )

class procedure TWinCECheckListBoxStrings . DeleteItemRecord ( const List : HWND ; const Index : integer ):
    var
        ItemRecord : PWinCECheckListBoxItemRecord
    ItemRecord := PWinCECheckListBoxItemRecord ( Windows . SendMessage ( List , LB_GETITEMDATA , Index , 0 ) )
    if Assigned ( ItemRecord ) then:
        Dispose ( ItemRecord )

{$IFDEF H_PLUS}
{$UNDEF H_PLUS}
{$ELSE}
{$H-}
{$ENDIF}
