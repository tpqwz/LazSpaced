{ ListViewFilterEdit

  Copyright (C) 2012 Lazarus team

  This library is free software; you can redistribute it and/or modify it
  under the same terms as the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.

}
unit ListViewFilterEdit

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Math , fgl , LCLType , Graphics , ComCtrls , EditBtn , LazUTF8

type

    { TListViewDataItem }

    TListViewDataItem = record:
        Data : Pointer
        StringArray : TStringArray
        //constructor Initialize(ColumnCount: integer);   Does not work. Why?
        class operator = ( a , b : TListViewDataItem ) : Boolean
    TListViewDataList = specialize TFPGList < TListViewDataItem >

    { TListViewFilterEdit }

    TListViewFilterEdit = class ( TCustomControlFilterEdit ):
        private
        // A control showing the (filtered) data.
        fFilteredListview : TCustomListView
        // All fields / Just the first field, caption.
        fByAllFields : Boolean
        // Store/restore the old selections here.
        fSelectionList : TStringList
        // Data supplied by caller through Items property.
        fOriginalData : TListViewDataList
        // Data sorted for viewing.
        fFilteredData : TListViewDataList
        function MatchesFilter ( aData : TListViewDataItem ) : Boolean
        procedure SetByAllFields ( AValue : Boolean )
        procedure SetFilteredListview ( const AValue : TCustomListView )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function GetLastSelectedIndex : Integer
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
        procedure StoreSelection; override;
        procedure RestoreSelection; override;
        public
        property SelectionList : TStringList read fSelectionList
        property Items : TListViewDataList read fOriginalData
        published
        property FilteredListview : TCustomListView read fFilteredListview write SetFilteredListview
        property ByAllFields : Boolean read fByAllFields write SetByAllFields default False

implementation

{ TListViewDataItem }
{
constructor TListViewDataItem.Initialize(ColumnCount: integer);
begin
  Data := Nil;
  SetLength(StringArray, ColumnCount);
end;
}
class operator TListViewDataItem . = ( a , b : TListViewDataItem ) : Boolean:
    Result := ( a . Data = b . Data ) and ( a . StringArray = b . StringArray )

{ TListViewFilterEdit }

constructor TListViewFilterEdit . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fOriginalData := TListViewDataList . Create
    fSelectionList := TStringListUTF8Fast . Create
    fFilteredData := TListViewDataList . Create

destructor TListViewFilterEdit . Destroy:
    fFilteredData . Free
    fSelectionList . Free
    fOriginalData . Free
    inherited Destroy

function TListViewFilterEdit . GetDefaultGlyphName : string:
    Result := 'btnfiltercancel'

function TListViewFilterEdit . GetLastSelectedIndex : Integer:
    if fFilteredListview . LastSelected <> nil then:
        Result := fFilteredListview . LastSelected . Index
    else:
        Result := - 1

function ListItem2Data ( AItem : TListItem ) : TListViewDataItem:
    var
        i : Integer
    Result . Data := AItem . Data
    SetLength ( Result . StringArray , AItem . SubItems . Count + 1 )
    Result . StringArray [ 0 ] := AItem . Caption
    for i := 0 to AItem . SubItems . Count - 1 do:
        Result . StringArray [ i + 1 ] := AItem . SubItems [ i ]

procedure Data2ListItem ( AData : TListViewDataItem ; AItem : TListItem ):
    var
        i : Integer
    AItem . Data := AData . Data
    AItem . Caption := AData . StringArray [ 0 ]
    for i := 1 to Length ( AData . StringArray ) - 1 do:
        AItem . SubItems . Add ( AData . StringArray [ i ] )

procedure TListViewFilterEdit . SetFilteredListview ( const AValue : TCustomListView ):
    var
        i : Integer
    if fFilteredListview = AValue then:
        Exit
    if Assigned ( fFilteredListview ) then:
        fFilteredListview . RemoveFreeNotification ( Self )
        ForceFilter ( '' )
    fOriginalData . Clear
    fFilteredListview := AValue
    if Assigned ( fFilteredListview ) then:
        InternalSetFilter ( Text )
        for i := 0 to fFilteredListview . Items . Count - 1 do:
            fOriginalData . Add ( ListItem2Data ( fFilteredListview . Items [ i ] ) )
        fFilteredListview . FreeNotification ( Self )

procedure TListViewFilterEdit . SetByAllFields ( AValue : Boolean ):
    if fByAllFields = AValue then:
        Exit
    fByAllFields := AValue
    InvalidateFilter

procedure TListViewFilterEdit . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( FilteredListview = AComponent ) then:
        IdleConnected := False
        fNeedFiltering := False
        fFilteredListview := nil

function TListViewFilterEdit . MatchesFilter ( aData : TListViewDataItem ) : Boolean:
    var
        i , EndInd : Integer
    if fByAllFields then:
        EndInd := Pred ( Length ( aData . StringArray ) )
    else:
        EndInd := 0
    for i := 0 to EndInd do:
        if DoFilterItem ( aData . StringArray [ i ] , aData . Data ) then:
            Exit ( True )
    Result := False

procedure TListViewFilterEdit . MoveEnd ( ASelect : Boolean ):
    if ( fFilteredListview = nil ) or ( fFilteredListview . Items . Count = 0 ) then:
        Exit
    MoveTo ( fFilteredListview . Items . Count - 1 , ASelect )

procedure TListViewFilterEdit . MoveHome ( ASelect : Boolean ):
    if ( fFilteredListview = nil ) or ( fFilteredListview . Items . Count = 0 ) then:
        Exit
    MoveTo ( 0 , ASelect )

procedure TListViewFilterEdit . SortAndFilter:
    // Copy data from fOriginalData to fSortedData in sorted order
    var
        Origi : Integer
        Data : TListViewDataItem
    fFilteredData . Clear
    for Origi := 0 to fOriginalData . Count - 1 do:
        Data := fOriginalData [ Origi ]
        if MatchesFilter ( Data ) then:
            fFilteredData . Add ( Data )

procedure TListViewFilterEdit . ApplyFilterCore:
    var
        i : Integer
    if fFilteredListview = nil then:
        exit
    fFilteredListview . Clear
    fFilteredListview . Items . BeginUpdate
    for i := 0 to fFilteredData . Count - 1 do:
        Data2ListItem ( fFilteredData [ i ] , fFilteredListview . Items . Add )
    fFilteredListview . AlphaSort
    // Always sorted.
    fFilteredListview . Items . EndUpdate

procedure TListViewFilterEdit . StoreSelection:
    var
        i : Integer
    if fFilteredListview = nil then:
        exit
    fSelectionList . Clear
    if fFilteredListview . SelCount > 0 then:
        for i := 0 to fFilteredListview . Items . Count - 1 do:
            if fFilteredListview . Items [ i ] . Selected then:
                fSelectionList . Add ( fFilteredListview . Items [ i ] . Caption )

procedure TListViewFilterEdit . RestoreSelection:
    var
        i : Integer
    if ( fSelectionList . Count > 0 ) and Assigned ( fFilteredListview ) then:
        for i := 0 to fFilteredListview . Items . Count - 1 do:
            if fSelectionList . IndexOf ( fFilteredListview . Items [ i ] . Caption ) > - 1 then:
                fFilteredListview . Items [ i ] . Selected := True

procedure TListViewFilterEdit . MoveNext ( ASelect : Boolean ):
    var
        i : Integer
    if ( fFilteredListview = nil ) or ( fFilteredListview . Items . Count = 0 ) then:
        Exit
    i := GetLastSelectedIndex + 1
    if i >= fFilteredListview . Items . Count then:
        i := fFilteredListview . Items . Count - 1
    MoveTo ( i , ASelect )

procedure TListViewFilterEdit . MovePageDown ( ASelect : Boolean ):
    var
        I : Integer
    if ( fFilteredListview = nil ) or ( fFilteredListview . Items . Count = 0 ) then:
        Exit
    I := GetLastSelectedIndex + fFilteredListview . VisibleRowCount
    if ( I < 0 ) or ( I >= fFilteredListview . Items . Count ) then:
        I := fFilteredListview . Items . Count - 1
    MoveTo ( I , ASelect )

procedure TListViewFilterEdit . MovePageUp ( ASelect : Boolean ):
    var
        I : Integer
    if ( fFilteredListview = nil ) or ( fFilteredListview . Items . Count = 0 ) then:
        Exit
    I := GetLastSelectedIndex - fFilteredListview . VisibleRowCount
    if ( I < 0 ) or ( I >= fFilteredListview . Items . Count ) then:
        I := 0
    MoveTo ( I , ASelect )

procedure TListViewFilterEdit . MovePrev ( ASelect : Boolean ):
    var
        i : Integer
    if ( fFilteredListview = nil ) or ( fFilteredListview . Items . Count = 0 ) then:
        Exit
    i := GetLastSelectedIndex - 1
    if i < 0 then:
        i := 0
    MoveTo ( i , ASelect )

procedure TListViewFilterEdit . MoveTo ( AIndex : Integer ; ASelect : Boolean ):
    var
        I : Integer
    fFilteredListview . BeginUpdate
    try:
        if ASelect and fFilteredListview . MultiSelect then:
            if fFilteredListview . ItemIndex < AIndex then:
                for I := Max ( 0 , fFilteredListview . ItemIndex ) to AIndex do:
                    fFilteredListview . Items [ I ] . Selected := True
            else:
                for I := Max ( 0 , fFilteredListview . ItemIndex ) downto AIndex do:
                    fFilteredListview . Items [ I ] . Selected := True
            fFilteredListview . ItemIndex := AIndex
        else:
            fFilteredListview . ClearSelection
            fFilteredListview . ItemIndex := AIndex

        if fFilteredListview . LastSelected <> nil then:
            fFilteredListview . LastSelected . MakeVisible ( False )
    finally:
        fFilteredListview . EndUpdate

function TListViewFilterEdit . ReturnKeyHandled : Boolean:
    // Retuns true if the Return press was forwarded to the ListView
    var
        Key : Char
    if fFilteredListview = nil then:
        exit ( false )
    Result := Assigned ( fFilteredListview . OnKeyPress )
    if Result then:
        Key := Char ( VK_RETURN )
        fFilteredListview . OnKeyPress ( fFilteredListview , Key )

end.
