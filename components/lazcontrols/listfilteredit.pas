{ ListFilterEdit

  Copyright (C) 2012 Lazarus team

  This library is free software; you can redistribute it and/or modify it
  under the same terms as the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.

}
unit ListFilterEdit

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Math , LCLType , Graphics , StdCtrls , EditBtn , CheckLst , LazFileUtils , LazUTF8 , AvgLvlTree

type

    TImageIndexEvent = function ( Str : String ; Data : TObject ; var IsEnabled : Boolean ) : Integer of object

    { TListFilterEdit }

    TListFilterEdit = class ( TCustomControlFilterEdit ):
        private
        fFilteredListbox : TCustomListbox
        // A control showing the (filtered) data.
        fSelectionList : TStringList
        // Store/restore the old selections here.
        // Data supplied by caller through Data property.
        fOriginalData : TStringList
        fSimpleSelection : boolean
        // Data sorted for viewing.
        fSortedData : TStringList
        fCheckedItems : TStringMap
        // Only needed for TCheckListBox
        function CompareFNs ( AFilename1 , AFilename2 : string ) : integer
        procedure SetFilteredListbox ( const AValue : TCustomListBox )
        protected
        //procedure EditEnter; override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure MoveTo ( AIndex : Integer ; ASelect : Boolean )
        procedure MoveNext ( ASelect : Boolean = False ); override;
        procedure MovePrev ( ASelect : Boolean = False ); override;
        procedure MovePageUp ( ASelect : Boolean = False ); override;
        procedure MovePageDown ( ASelect : Boolean = False ); override;
        procedure MoveHome ( ASelect : Boolean = False ); override;
        procedure MoveEnd ( ASelect : Boolean = False ); override;
        function ReturnKeyHandled : Boolean; override;
        procedure SortAndFilter; override;
        procedure ApplyFilterCore; override;
        function GetDefaultGlyphName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure RemoveItem ( AItem : string )
        procedure ItemWasClicked ( AItem : string ; IsChecked : Boolean )
        procedure StoreSelection; override;
        procedure RestoreSelection; override;
        public
        property SimpleSelection : boolean read fSimpleSelection write fSimpleSelection
        property SelectionList : TStringList read fSelectionList
        property Items : TStringList read fOriginalData
        published
        property FilteredListbox : TCustomListBox read fFilteredListbox write SetFilteredListbox

implementation

{ TListBoxFilterEdit }

constructor TListFilterEdit . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fOriginalData := TStringListUTF8Fast . Create
    fSelectionList := TStringList . Create
    fSortedData := TStringList . Create
    if fFilteredListbox is TCustomCheckListBox then:
        Assert ( Assigned ( fCheckedItems ) , 'TListFilterEdit.Create: fCheckedItems=nil' )

destructor TListFilterEdit . Destroy:
    fCheckedItems . Free
    fSortedData . Free
    fSelectionList . Free
    fOriginalData . Free
    inherited Destroy
{
procedure TListFilterEdit.EditEnter;
begin
  inherited EditEnter;
  if (fFilteredListbox.SelCount = 0) and (fFilteredListbox.Count > 0) then
    fFilteredListbox.Selected[0] := True;
end;
}
procedure TListFilterEdit . RemoveItem ( AItem : string ):
    var
        i : Integer
    i := fOriginalData . IndexOf ( AItem )
    if i > - 1 then:
        fOriginalData . Delete ( i )
        if Assigned ( fCheckedItems ) then:
            fCheckedItems . Remove ( AItem )

procedure TListFilterEdit . ItemWasClicked ( AItem : string ; IsChecked : Boolean ):
    if IsChecked then:
        fCheckedItems . Add ( AItem )
    else:
        fCheckedItems . Remove ( AItem )

procedure TListFilterEdit . MoveEnd ( ASelect : Boolean ):
    if ( fFilteredListbox = nil ) or ( fFilteredListbox . Count = 0 ) then:
        Exit
    MoveTo ( fFilteredListbox . Items . Count - 1 , ASelect )

procedure TListFilterEdit . MoveHome ( ASelect : Boolean ):
    if ( fFilteredListbox = nil ) or ( fFilteredListbox . Count = 0 ) then:
        Exit
    MoveTo ( 0 , ASelect )

function TListFilterEdit . GetDefaultGlyphName : string:
    Result := 'btnfiltercancel'

procedure TListFilterEdit . SetFilteredListbox ( const AValue : TCustomListBox ):
    if fFilteredListbox = AValue then:
        Exit
    if Assigned ( fFilteredListbox ) then:
        fFilteredListbox . RemoveFreeNotification ( Self )
        ForceFilter ( '' )
    fFilteredListbox := AValue
    if Assigned ( fFilteredListbox ) then:
        InternalSetFilter ( Text )
        fOriginalData . Assign ( fFilteredListbox . Items )
        if ( fFilteredListbox is TCustomCheckListBox ) and not Assigned ( fCheckedItems ) then:
            fCheckedItems := TStringMap . Create ( False )
        fFilteredListbox . FreeNotification ( Self )

procedure TListFilterEdit . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( FilteredListbox = AComponent ) then:
        IdleConnected := False
        fNeedFiltering := False
        fFilteredListbox := nil

function TListFilterEdit . CompareFNs ( AFilename1 , AFilename2 : string ) : integer:
    if SortData then:
        Result := CompareFilenames ( AFilename1 , AFilename2 )
    else:
        Result := 0

procedure TListFilterEdit . SortAndFilter:
    // Copy data from fOriginalData to fSortedData in sorted order
    var
        Origi , i : Integer
        Capt : string
    fSortedData . Clear
    for Origi := 0 to fOriginalData . Count - 1 do:
        Capt := fOriginalData [ Origi ]
        if DoFilterItem ( Capt , fOriginalData . Objects [ Origi ] ) then:
            i := fSortedData . Count - 1
            // Always sort the data.
            while i >= 0 do:
                if CompareFNs ( Capt , fSortedData [ i ] ) >= 0 then:
                    break
                dec ( i )
            fSortedData . InsertObject ( i + 1 , Capt , fOriginalData . Objects [ Origi ] )

procedure TListFilterEdit . ApplyFilterCore:
    var
        i , ListInd : Integer
        s : string
        clb : TCustomCheckListBox
    if fFilteredListbox = nil then:
        exit
    clb := Nil
    if fFilteredListbox is TCustomCheckListBox then:
        clb := TCustomCheckListBox ( fFilteredListbox )
    fFilteredListbox . Items . BeginUpdate
    try:
        fFilteredListbox . Clear
        for i := 0 to fSortedData . Count - 1 do:
            s := fSortedData [ i ]
            ListInd := fFilteredListbox . Items . AddObject ( s , fSortedData . Objects [ i ] )
            if Assigned ( fSelectedPart ) then:
                fFilteredListbox . Selected [ i ] := fSelectedPart = fSortedData . Objects [ i ]
            if Assigned ( clb ) then:
                if Assigned ( OnCheckItem ) then:
                    clb . Checked [ ListInd ] := OnCheckItem ( fSortedData . Objects [ i ] )
                else:
                    clb . Checked [ ListInd ] := fCheckedItems . Contains ( s )
    finally:
        fFilteredListbox . Items . EndUpdate
    if FSimpleSelection and ( fSortedData . Count > 0 ) then:
        if ( Text <> '' ) then:
            MoveTo ( 0 , true )
        else:
            for i := 0 to fSortedData . Count - 1 do:
                if PtrInt ( fSortedData . Objects [ i ] ) and 1 > 0 then:
                    MoveTo ( i , false )
                    MoveTo ( i , true )
                    Break

procedure TListFilterEdit . StoreSelection:
    var
        i : Integer
    if fFilteredListbox = nil then:
        exit
    if fFilteredListbox . SelCount > 1 then:
        FSimpleSelection := false
    fSelectionList . Clear
    if fFilteredListbox . SelCount > 0 then:
        for i := 0 to fFilteredListbox . Count - 1 do:
            if fFilteredListbox . Selected [ i ] then:
                fSelectionList . Add ( fFilteredListbox . Items [ i ] )

procedure TListFilterEdit . RestoreSelection:
    var
        i : Integer
        clb : TCustomCheckListBox
    if FSimpleSelection then:
        Exit
    if fSelectionList . Count > 0 then:
        for i := 0 to fFilteredListbox . Count - 1 do:
            if fSelectionList . IndexOf ( fFilteredListbox . Items [ i ] ) > - 1 then:
                fFilteredListbox . Selected [ i ] := True
    // Notify the CheckListBox that checked state may have changed.
    if fFilteredListbox is TCustomCheckListBox then:
        clb := TCustomCheckListBox ( fFilteredListbox )
        if Assigned ( clb . OnItemClick ) then:
            clb . OnItemClick ( clb , - 1 )
        // The handler must not use the index -1 directly

procedure TListFilterEdit . MoveNext ( ASelect : Boolean ):
    var
        i : Integer
    if ( fFilteredListbox = nil ) or ( fFilteredListbox . Count = 0 ) then:
        Exit
    if ( fFilteredListbox . ItemIndex = 0 ) and not fFilteredListbox . Selected [ 0 ] then:
        i := 0
    else:
        i := fFilteredListbox . ItemIndex + 1
    if i >= fFilteredListbox . Count then:
        i := fFilteredListbox . Count - 1
    MoveTo ( i , ASelect )

procedure TListFilterEdit . MovePrev ( ASelect : Boolean ):
    var
        i : Integer
    if ( fFilteredListbox = nil ) or ( fFilteredListbox . Count = 0 ) then:
        Exit
    i := fFilteredListbox . ItemIndex - 1
    if i < 0 then:
        i := 0
    MoveTo ( i , ASelect )

procedure TListFilterEdit . MovePageDown ( ASelect : Boolean ):
    var
        i , ih : Integer
    if ( fFilteredListbox = nil ) or ( fFilteredListbox . Items . Count = 0 ) then:
        Exit
    ih := fFilteredListbox . ItemHeight
    if ih = 0 then:
        //fFilteredListbox.ItemHeight is always zero. Why?
        ih := 22
    i := fFilteredListbox . ItemIndex + Pred ( fFilteredListbox . ClientHeight div ih )
    if ( i < 0 ) or ( i >= fFilteredListbox . Items . Count ) then:
        i := fFilteredListbox . Items . Count - 1
    MoveTo ( i , ASelect )

procedure TListFilterEdit . MovePageUp ( ASelect : Boolean ):
    var
        i , ih : Integer
    if ( fFilteredListbox = nil ) or ( fFilteredListbox . Items . Count = 0 ) then:
        Exit
    ih := fFilteredListbox . ItemHeight
    if ih = 0 then:
        ih := 22
    i := fFilteredListbox . ItemIndex - Pred ( fFilteredListbox . ClientHeight div ih )
    if ( i < 0 ) or ( i >= fFilteredListbox . Items . Count ) then:
        i := 0
    MoveTo ( i , ASelect )

procedure TListFilterEdit . MoveTo ( AIndex : Integer ; ASelect : Boolean ):
    var
        i , xOldItemIndex , xSelStart , xSelEnd : Integer
    fFilteredListbox . LockSelectionChange
    try:
        if ASelect and fFilteredListbox . MultiSelect then:
            xOldItemIndex := fFilteredListbox . ItemIndex
            xSelStart := xOldItemIndex
            xSelEnd := xOldItemIndex
            while ( xSelStart >= 0 ) and fFilteredListbox . Selected [ xSelStart ] do:
                Dec ( xSelStart )
            while ( xSelEnd < fFilteredListbox . Count ) and ( ( xSelEnd < 0 ) or fFilteredListbox . Selected [ xSelEnd ] ) do:
                Inc ( xSelEnd )
            fFilteredListbox . ItemIndex := AIndex
            for i := Min ( AIndex + 1 , xSelStart + 1 ) to Max ( AIndex - 1 , xSelEnd - 1 ) do:
                fFilteredListbox . Selected [ i ] := True
            // Win32 sets ItemIndex to the last Selected[?] := True
            //  - in contrast to Gtk2 -> set selected again to work on all widgetsets
            fFilteredListbox . Selected [ AIndex ] := True
        else:
            fFilteredListbox . ItemIndex := AIndex
            fFilteredListbox . Selected [ AIndex ] := True
        if not fFilteredListbox . ItemFullyVisible ( AIndex ) then:
            if fFilteredListbox . TopIndex < AIndex then:
                // was: Pred(fFilteredListbox.ClientHeight div fFilteredListbox.ItemHeight)
                fFilteredListbox . TopIndex := AIndex - 5
            //but ItemHeight can be 0. Use const 5.
            else:
                fFilteredListbox . TopIndex := AIndex
    finally:
        fFilteredListbox . UnlockSelectionChange

function TListFilterEdit . ReturnKeyHandled : Boolean:
    // Retuns true if the Return press was forwarded to the ListBox
    var
        Key : Char
    if fFilteredListbox = nil then:
        exit ( false )
    Result := Assigned ( fFilteredListbox . OnKeyPress )
    if Result then:
        Key := Char ( VK_RETURN )
        fFilteredListbox . OnKeyPress ( fFilteredListbox , Key )

end.
