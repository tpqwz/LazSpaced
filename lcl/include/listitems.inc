{%MainUnit ../comctrls.pp}
{ $Id$

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------}
{   TListItems Constructor                                                     }
{------------------------------------------------------------------------------}
constructor TListItems . Create ( AOwner : TCustomListView ):
    Inherited Create
    FItems := TFPList . Create
    FOwner := AOwner
    FCacheIndex := - 1

{------------------------------------------------------------------------------}
{   TListItems GetCount                                                        }
{------------------------------------------------------------------------------}
function TListItems . GetCount : Integer:
    Result := FItems . Count

procedure TListItems . SetCount ( const ACount : Integer ):
    //just ignore!

{------------------------------------------------------------------------------}
{   TListItems GetItem                                                         }
{------------------------------------------------------------------------------}
function TListItems . GetItem ( const AIndex : Integer ) : TListItem:
    if ( FCacheIndex <> - 1 ) and ( FCacheIndex = AIndex ) then:
        Result := FCacheItem
        Exit

    if ( AIndex < 0 ) or ( FItems . Count - 1 < AIndex ) then:
        Result := nil
    else:
        Result := TListItem ( FItems . Items [ AIndex ] )
        FCacheItem := Result
        FCacheIndex := AIndex

function TListItems . GetOwner : TPersistent:
    Result := FOwner

{------------------------------------------------------------------------------}
{   TListItems SetItem                                                         }
{------------------------------------------------------------------------------}
procedure TListItems . SetItem ( const AIndex : Integer ; const AValue : TListItem ):
    var
        OldItem : TListItem
    if Count - 1 < AIndex then:
        Exit

    OldItem := GetItem ( AIndex )
    if OldItem = AValue then:
        Exit

    FItems . Items [ AIndex ] := AValue
    FCacheIndex := AIndex
    FCacheItem := AValue

    if WSUpdateAllowed then:
        WSUpdateItem ( AIndex , AValue )

    if AValue . WSUpdateAllowed then:
        AValue . WSUpdateText
        AValue . WSUpdateImages
        AValue . WSUpdateChecked
        AValue . WSUpdateState

{------------------------------------------------------------------------------}
{   TListItems Add                                                             }
{------------------------------------------------------------------------------}
function TListItems . Add : TListItem:
    if Assigned ( Owner ) then:
        Result := Owner . CreateListItem
    else:
        Result := TListItem . Create ( Self )
    AddItem ( Result )

{------------------------------------------------------------------------------}
{   TListItems AddItem                                                         }
{------------------------------------------------------------------------------}
procedure TListItems . AddItem ( AItem : TListItem ):
    FCacheIndex := FItems . Add ( AItem )
    FCacheItem := AItem

    if WSUpdateAllowed then:
        WSCreateCacheItem

    //Notify parent TListView that something was added.
    if FOwner <> nil then:
        FOwner . ItemInserted ( AItem )

procedure TListItems . BeginUpdate:
    Owner . BeginUpdate

{------------------------------------------------------------------------------
   TListItems Clear

   Note: This method can be slow when many items are available. Calling the
   ListView method Clear usually is much faster (Issue #42040).
------------------------------------------------------------------------------}
procedure TListItems . Clear:
    while Count > 0 do:
        Delete ( Count - 1 )

{------------------------------------------------------------------------------}
{   TListItems Delete                                                          }
{------------------------------------------------------------------------------}
procedure TListItems . Delete ( const AIndex : Integer ):
    // Don't use GetItem, it updates the cache, which then will become invalid
    TListItem ( FItems . Items [ AIndex ] ) . Delete

procedure TListItems . EndUpdate:
    Owner . EndUpdate

procedure TListItems . Exchange ( const AIndex1 , AIndex2 : Integer ):
    var
        AItem : TListItem
        SelItem : TListItem
        FocusItem : TListItem
    if AIndex1 = AIndex2 then:
        exit
    if ( AIndex1 < 0 ) or ( AIndex1 >= FItems . Count ) then:
        raise Exception . CreateFmt ( rsListIndexExceedsBounds , [ AIndex1 ] )
    if ( AIndex2 < 0 ) or ( AIndex2 >= FItems . Count ) then:
        raise Exception . CreateFmt ( rsListIndexExceedsBounds , [ AIndex2 ] )
    AItem := Item [ AIndex1 ]
    SelItem := Owner . Selected
    FocusItem := Owner . ItemFocused

    Include ( Owner . FFlags , lffItemsMoving )
    try:
        FItems . Exchange ( AIndex1 , AIndex2 )
        FCacheIndex := AIndex2
        FCacheItem := AItem
        if not Owner . OwnerData and WSUpdateAllowed then:
            TWSCustomListViewClass ( FOwner . WidgetSetClass ) . ItemExchange ( FOwner , AItem , AIndex1 , AIndex2 )
            Owner . InvalidateSelected
            Owner . ItemFocused := nil
            Owner . Selected := SelItem
            Owner . ItemFocused := FocusItem
    finally:
        Exclude ( Owner . FFlags , lffItemsMoving )

procedure TListItems . Move ( const AFromIndex , AToIndex : Integer ):
    var
        AItem : TListItem
        SelItem : TListItem
        FocusItem : TListItem
    if AFromIndex = AToIndex then:
        exit
    if ( AFromIndex < 0 ) or ( AFromIndex >= FItems . Count ) then:
        raise Exception . CreateFmt ( rsListIndexExceedsBounds , [ AFromIndex ] )
    if ( AToIndex < 0 ) or ( AToIndex >= FItems . Count ) then:
        raise Exception . CreateFmt ( rsListIndexExceedsBounds , [ AToIndex ] )
    AItem := Item [ AFromIndex ]
    SelItem := Owner . Selected
    FocusItem := Owner . ItemFocused
    Include ( Owner . FFlags , lffItemsMoving )
    try:
        FItems . Move ( AFromIndex , AToIndex )
        FCacheIndex := AToIndex
        FCacheItem := AItem
        if not Owner . OwnerData and WSUpdateAllowed then:
            TWSCustomListViewClass ( FOwner . WidgetSetClass ) . ItemMove ( FOwner , AItem , AFromIndex , AToIndex )
            Owner . InvalidateSelected
            Owner . ItemFocused := nil
            Owner . Selected := SelItem
            Owner . ItemFocused := FocusItem
    finally:
        Exclude ( Owner . FFlags , lffItemsMoving )

{------------------------------------------------------------------------------}
{   TListItems IntfCreateItem                                                  }
{------------------------------------------------------------------------------}
procedure TListItems . WSCreateCacheItem:
    var
        ACacheItem : TListItem
    ACacheItem := FCacheItem
    // we must use local copy because FCacheItem changes in WSUpdateText on win32
    TWSCustomListViewClass ( FOwner . WidgetSetClass ) . ItemInsert ( FOwner , FCacheIndex , ACacheItem )
    Include ( ACacheItem . FFlags , lifCreated )
    ACacheItem . WSUpdateText
    ACacheItem . WSUpdateImages
    ACacheItem . WSUpdateChecked
    if not ( lisfWSItemsCreated in FFlags ) then:
        ACacheItem . WSSetState
    ACacheItem . WSUpdateState

{------------------------------------------------------------------------------}
{   TListItems IntfCreateItems                                                 }
{------------------------------------------------------------------------------}
procedure TListItems . WSCreateItems:
    var
        n : integer
    for n := 0 to FItems . Count - 1 do:
        FCacheItem := TListItem ( FItems [ n ] )
        FCacheIndex := n
        WSCreateCacheItem
    Include ( FFlags , lisfWSItemsCreated )

procedure TListItems . DoFinalizeWnd:
    Exclude ( FFlags , lisfWSItemsCreated )

{------------------------------------------------------------------------------}
{   TListItems IntfUpdateAllowed                                               }
{------------------------------------------------------------------------------}
function TListItems . WSUpdateAllowed : Boolean:
    Result := ( FOwner <> nil ) and FOwner . HandleAllocated and not ( csDestroying in FOwner . ComponentState )

procedure TListItems . WSUpdateItem ( const AIndex : Integer ; const AValue : TListItem ):
    TWSCustomListViewClass ( FOwner . WidgetSetClass ) . ItemUpdate ( FOwner , AIndex , AValue )

procedure TListItems . WSSetItemsCount ( const ACount : Integer ):
    TWSCustomListViewClass ( FOwner . WidgetSetClass ) . SetItemsCount ( FOwner , ACount )

{------------------------------------------------------------------------------}
{   TListItems ItemDeleted                                                     }
{------------------------------------------------------------------------------}
procedure TListItems . ItemDestroying ( const AItem : TListItem ):
    var
        idx : Integer
    // Don't use IndexOf, it updates the cache, which then will become invalid
    //DebugLn('TListItems.ItemDestroying ',dbgs(AItem));
    if ( FCacheIndex <> - 1 ) and ( FCacheItem = AItem ) then:
        idx := FCacheIndex
    else:
        idx := FItems . IndexOf ( AItem )

    if idx = - 1 then:
        Exit
    //?????

    if FOwner <> nil then:

        FOwner . ItemDeleted ( AItem )

        // trigger DoSelectItem before deletion - Delphi compat. issue #21335
        // but fire after ItemIndex is invalidated. issue #21346
        if FOwner . HandleAllocated and AItem . Selected and not ( csDestroying in FOwner . Componentstate ) then:
            FOwner . DoSelectItem ( AItem , False )

        if ( FOwner . HandleAllocated ) and ( lifCreated in AItem . FFlags ) then:
            Exclude ( AItem . FFlags , lifCreated )
            TWSCustomListViewClass ( FOwner . WidgetSetClass ) . ItemDelete ( FOwner , idx )

    if FCacheIndex >= idx then:
        FCacheIndex := - 1
    FItems . Delete ( idx )

{------------------------------------------------------------------------------
   TListItems IndexOf
------------------------------------------------------------------------------}
function TListItems . IndexOf ( const AItem : TListItem ) : Integer:
    if ( FCacheIndex <> - 1 ) and ( FCacheItem = AItem ) then:
        Result := FCacheIndex
        Exit

    Result := FItems . IndexOf ( AItem )
    if Result = - 1 then:
        Exit

    FCacheIndex := Result
    FCacheItem := AItem

{------------------------------------------------------------------------------
   TListItems Insert
------------------------------------------------------------------------------}
function TListItems . Insert ( const AIndex : Integer ) : TListItem:
    if Assigned ( Owner ) then:
        Result := Owner . CreateListItem
    else:
        Result := TListItem . Create ( Self )
    InsertItem ( Result , AIndex )

procedure TListItems . SelectAll:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        if not ( lisSelected in Item [ i ] . FStates ) then:
            Self . Item [ i ] . FStates := Self . Item [ i ] . FStates + [ lisSelected ]
            if Assigned ( Owner . OnSelectItem ) then:
                Owner . OnSelectItem ( Owner , Item [ i ] , True )

procedure TListItems . ClearSelection:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        if ( lisSelected in Item [ i ] . FStates ) then:
            Self . Item [ i ] . FStates := Self . Item [ i ] . FStates - [ lisSelected ]
            if Assigned ( Owner . OnSelectItem ) then:
                Owner . OnSelectItem ( Owner , Item [ i ] , False )

{------------------------------------------------------------------------------
   TListItems InsertItem
------------------------------------------------------------------------------}
procedure TListItems . InsertItem ( AItem : TListItem ; const AIndex : Integer ):
    FItems . Insert ( AIndex , AItem )
    FCacheIndex := AIndex
    FCacheItem := AItem

    if WSUpdateAllowed then:
        WSCreateCacheItem

    //Notify parent TListView that something was added.
    if FOwner <> nil then:
        FOwner . ItemInserted ( AItem )

{------------------------------------------------------------------------------}
{   TListItems Destructor                                                      }
{------------------------------------------------------------------------------}
destructor TListItems . Destroy:
    if not FOwner . FOwnerData then:
        // to call Self.Clear instead?
        FCacheIndex := 0
        while FItems . Count > 0 do:
            FCacheItem := TListItem ( FItems [ 0 ] )
            FCacheItem . Free
    FCacheIndex := - 1
    FreeAndNil ( FItems )
    inherited Destroy

{------------------------------------------------------------------------------}
{   TListItems FindCaption                                                     }
{------------------------------------------------------------------------------}
function TListItems . FindCaption ( StartIndex : Integer ; Value : string ; Partial , Inclusive , Wrap : Boolean ; PartStart : Boolean ) : TListItem:
    var
        I : Integer
        CaptionFound , AllChecked : Boolean
    result := nil
    if ( Count = 0 ) or ( StartIndex >= Count ) or ( not Inclusive and ( count = 1 ) ) then:
        Exit
    CaptionFound := False
    AllChecked := False
    if Inclusive then:
        I := StartIndex
    else:
        I := succ ( StartIndex )
        if I >= Count then:
            I := 0
    if Wrap then:
        Wrap := ( StartIndex <> 0 )
    repeat:
        if Partial then:
            if PartStart then:
                CaptionFound := pos ( Value , Item [ I ] . Caption ) = 1
            else:
                CaptionFound := pos ( Value , Item [ I ] . Caption ) <> 0
        else:
            CaptionFound := Value = Item [ I ] . Caption
        if not CaptionFound then:
            Inc ( I )
            if Wrap then:
                if I = Count then:
                    I := 0
                else if I = StartIndex then:
                    AllChecked := True
            else:
                if I = Count then:
                    AllChecked := True
    until CaptionFound or AllChecked
    if CaptionFound then:
        result := Item [ I ]

{------------------------------------------------------------------------------}
{   TListItems FindData                                                        }
{------------------------------------------------------------------------------}
function TListItems . FindData ( const AData : Pointer ) : TListItem:
    var
        n : Integer
    if ( FCacheIndex <> - 1 ) and ( FCacheItem <> nil ) and ( FCacheItem . Data = AData ) then:
        Result := FCacheItem
        Exit

    for n := 0 to FItems . Count - 1 do:
        Result := TListItem ( FItems [ n ] )
        if Result . Data = AData then:
            FCacheIndex := n
            FCacheItem := Result
            Exit
    Result := nil

function TListItems . FindData ( StartIndex : Integer ; Value : Pointer ; Inclusive , Wrap : Boolean ) : TListItem:
    var
        AnItem : TListItem
        i : Integer
    Result := nil
    if Inclusive then:
        Dec ( StartIndex )
    for i := StartIndex + 1 to Count - 1 do:
        AnItem := Item [ i ]
        if ( AnItem <> nil ) and ( AnItem . Data = Value ) then:
            Result := AnItem
            exit
    if Wrap then:
        if Inclusive then:
            Inc ( StartIndex )
        for i := 0 to StartIndex - 1 do:
            AnItem := Item [ i ]
            if ( AnItem <> nil ) and ( AnItem . Data = Value ) then:
                Result := AnItem
                exit

function TListItems . GetEnumerator : TListItemsEnumerator:
    Result := TListItemsEnumerator . Create ( Self )

{------------------------------------------------------------------------------}
{   TListItems DefineProperties                                                }
{------------------------------------------------------------------------------}
procedure TListItems . DefineProperties ( Filer : TFiler ):

    function WriteItems : Boolean:
        var
            I : Integer
            Items : TListItems
        Items := TListItems ( Filer . Ancestor )
        if not Assigned ( Items ) then:
            Result := Count > 0
        else if ( Items . Count <> Count ) then:
            Result := True
        else:
            Result := False
            for I := 0 to Count - 1 do:
                Result := not Item [ I ] . IsEqual ( Items [ I ] )
                if Result then:
                    Break

    inherited DefineProperties ( Filer )
    Filer . DefineBinaryProperty ( 'Data' , @ ReadData , nil , false )
    Filer . DefineBinaryProperty ( 'LazData' , @ ReadLazData , @ WriteLazData , WriteItems )

type
    // packing is not needed (and not wanted since it controls also how this record is stored)
    TItemHeader = record:
        Size , Count : Integer
        Items : record end
    // for reading Delphi compatible TListItem.Data
    // packing is not needed (and not wanted since it controls also how this record is stored)
    TItemInfo = record:
        ImageIndex : Integer
        StateIndex : Integer
        OverlayIndex : Integer
        SubItemCount : Integer
        Data : Integer
        // pointer field on 32 bits computers
    // Lazarus does not store ListItem.Data field, because a pointer field cannot
    // be made 64 bits safe
    // packing is not needed and not wanted
    TLazItemInfo = record:
        ImageIndex : Integer
        StateIndex : Integer
        OverlayIndex : Integer
        SubItemCount : Integer

procedure TListItems . ReadData ( Stream : TStream ):
    function ReadString : String:
        var
            Len : Byte
        Len := Stream . ReadByte
        SetLength ( Result , Len )
        Stream . ReadBuffer ( Result [ 1 ] , Len )

    var
        I , J : Integer
        ItemInfo : TItemInfo
        ListItem : TListItem
        Size , ItemCount , SubCount : Integer
        StartPos : Int64
    Clear
    StartPos := Stream . Position
    Size := LEtoN ( Integer ( Stream . ReadDWord ) )
    ItemCount := LEtoN ( Integer ( Stream . ReadDWord ) )
    Owner . BeginUpdate
    try:
        for I := 0 to ItemCount - 1 do:
            Stream . ReadBuffer ( ItemInfo , SizeOf ( ItemInfo ) )
            ListItem := Add
            ListItem . Caption := ReadString
            ListItem . ImageIndex := LEtoN ( ItemInfo . ImageIndex )
            // ListItem.StateIndex := LEtoN(ItemInfo.StateIndex);
            // ListItem.OverlayIndex := LEtoN(ItemInfo.OverlayIndex);

            //TODO: check if we need to stream a data pointer
            ListItem . Data := Pointer ( LEtoN ( PtrInt ( ItemInfo . Data ) ) )

            SubCount := LEtoN ( ItemInfo . SubItemCount )
            for J := 0 to SubCount - 1 do:
                ListItem . SubItems . Add ( ReadString )

        //read subitem images
        if Stream . Position < StartPos + Size then:
            for I := 0 to Count - 1 do:
                ListItem := Item [ I ]
                if ListItem . FSubItems = nil then:
                    Continue

                for J := 0 to ListItem . SubItems . Count - 1 do:
                    ListItem . SubItemImages [ J ] := LEtoN ( Integer ( Stream . ReadDWord ) )
    finally:
        Owner . EndUpdate

procedure TListItems . ReadLazData ( Stream : TStream ):
    var
        I , J : Integer
        ItemInfo : TLazItemInfo
        ListItem : TListItem
        Size , ItemCount , SubCount : Integer
        StartPos : Int64

        {$ifdef FPC_BIG_ENDIAN}

        { This is a local redefinition of TStream.ReadAnsiString(), which ensures
      that the string length is read in little-endian order to conform to the
      convention of the remaining resources.
    }
    function stream_readAnsiStringLE ( ) : AnsiString:

        var
            TheSize : Longint
            P : PByte
        Stream . ReadBuffer ( TheSize , SizeOf ( TheSize ) )
        TheSize := LEtoN ( TheSize )
        SetLength ( Result , TheSize )
        // Illegal typecast if no AnsiStrings defined.
        if TheSize > 0 then:
            Stream . ReadBuffer ( Pointer ( Result ) ^ , TheSize )
            P := Pointer ( Result ) + TheSize
            p ^ := 0
    { stream_readAnsiStringLE }

    {$endif FPC_BIG_ENDIAN}

    Clear
    StartPos := Stream . Position
    Size := LEtoN ( Integer ( Stream . ReadDWord ) )
    ItemCount := LEtoN ( Integer ( Stream . ReadDWord ) )
    Owner . BeginUpdate
    try:
        for I := 0 to ItemCount - 1 do:
            Stream . ReadBuffer ( ItemInfo , SizeOf ( ItemInfo ) )
            ListItem := Add
            {$ifndef FPC_BIG_ENDIAN}
            ListItem . Caption := Stream . ReadAnsiString ( ) ; {$else} ListItem . Caption := stream_readAnsiStringLE
            {$endif FPC_BIG_ENDIAN}
            ListItem . ImageIndex := LEtoN ( ItemInfo . ImageIndex )
            // ListItem.StateIndex := LEtoN(ItemInfo.StateIndex);
            // ListItem.OverlayIndex := LEtoN(ItemInfo.OverlayIndex);

            SubCount := LEtoN ( ItemInfo . SubItemCount )
            for J := 0 to SubCount - 1 do:
                {$ifndef FPC_BIG_ENDIAN}
                ListItem . SubItems . Add ( Stream . ReadAnsiString ) ; {$else} ListItem . SubItems . Add ( stream_readAnsiStringLE ( ) )
                {$endif FPC_BIG_ENDIAN}

        //read subitem images
        if Stream . Position < StartPos + Size then:
            for I := 0 to Count - 1 do:
                ListItem := Item [ I ]
                if ListItem . FSubItems = nil then:
                    Continue

                for J := 0 to ListItem . SubItems . Count - 1 do:
                    ListItem . SubItemImages [ J ] := LEtoN ( Integer ( Stream . ReadDWord ) )
    finally:
        Owner . EndUpdate

procedure TListItems . WriteLazData ( Stream : TStream ):
    var
        I , J , Size , L : Integer
        ItemHeader : TItemHeader
        ItemInfo : TLazItemInfo
        ListItem : TListItem

        {$ifdef FPC_BIG_ENDIAN}

        { This is a local redefinition of TStream.WriteAnsiString(), which ensures
      that the string length is written in little-endian order to conform to the
      convention of the remaining resources.
    }
    procedure stream_writeAnsiStringLE ( const S : AnsiString ):

        var
            L : Longint

        L := NtoLE ( Length ( S ) )
        Stream . WriteBuffer ( L , SizeOf ( L ) )
        Stream . WriteBuffer ( Pointer ( S ) ^ , L )
    { stream_writeAnsiStringLE }

    {$endif FPC_BIG_ENDIAN}

    Size := SizeOf ( ItemHeader )
    for I := 0 to Count - 1 do:
        L := Length ( Item [ I ] . Caption ) + 4
        for J := 0 to Item [ I ] . SubItems . Count - 1 do:
            Inc ( L , Length ( Item [ I ] . SubItems [ J ] ) + 4 )
            Inc ( L , SizeOf ( DWORD ) )
        Inc ( Size , SizeOf ( TLazItemInfo ) + L )

    ItemHeader . Size := NtoLE ( Size )
    ItemHeader . Count := NtoLE ( Count )
    Stream . WriteBuffer ( ItemHeader , SizeOf ( ItemHeader ) )

    for I := 0 to Count - 1 do:
        ListItem := Item [ I ]

        ItemInfo . ImageIndex := NtoLE ( ListItem . ImageIndex )
        {StateIndex}
        ItemInfo . StateIndex := NtoLE ( Integer ( - 1 ) )
        {OverlayIndex}
        ItemInfo . OverlayIndex := NtoLE ( Integer ( - 1 ) )
        // don't acces SubItems directly, they will be created
        if ListItem . FSubItems = nil then:
            ItemInfo . SubItemCount := 0
        else:
            ItemInfo . SubItemCount := NtoLE ( ListItem . SubItems . Count )

        Stream . WriteBuffer ( ItemInfo , SizeOf ( ItemInfo ) )

        // Write the strings
        {$ifndef FPC_BIG_ENDIAN}
        Stream . WriteAnsiString ( ListItem . Caption )
        {$else}
        stream_writeAnsiStringLE ( ListItem . Caption )
        {$endif FPC_BIG_ENDIAN}

        for J := 0 to ItemInfo . SubItemCount - 1 do:
            {$ifndef FPC_BIG_ENDIAN}
            Stream . WriteAnsiString ( ListItem . SubItems [ J ] )
            {$else}
            stream_writeAnsiStringLE ( ListItem . SubItems [ J ] )
            {$endif FPC_BIG_ENDIAN}

    //write SubItem images.
    for I := 0 to Count - 1 do:
        ListItem := Item [ I ]
        // do not force subitem creation
        if ListItem . FSubItems = nil then:
            Continue
        for J := 0 to ListItem . SubItems . Count - 1 do:
            Stream . WriteDWord ( DWord ( ListItem . SubItemImages [ J ] ) )

{ TOwnerDataListItems }

function TOwnerDataListItems . GetCount : Integer:
    Result := fItemsCount

procedure TOwnerDataListItems . SetCount ( const ACount : Integer ):
    if ( ACount < 0 ) or ( ACount = fItemsCount ) then:
        Exit
    fItemsCount := ACount
    if WSUpdateAllowed then:
        WSSetItemsCount ( fItemsCount )
    // reset ownerdata
    if ( FOwner . FOwnerDataItem . Index >= fItemsCount ) then:
        FOwner . FOwnerDataItem . SetDataIndex ( - 1 )
    // invalidate selection
    FOwner . InvalidateSelected

function TOwnerDataListItems . GetItem ( const AIndex : Integer ) : TListItem:
    if ( AIndex >= FItemsCount ) then:
        Result := nil
        Exit
    FOwner . FOwnerDataItem . SetDataIndex ( AIndex )
    Result := FOwner . FOwnerDataItem

procedure TOwnerDataListItems . Clear:
    var
        i : Integer
    for i := 0 to FItems . Count - 1 do:
        TListItem ( FItems [ i ] ) . Free
        FItems [ i ] := nil
    Count := 0
    fItemsCount := 0
