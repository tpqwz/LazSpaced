{ LazReport cross-tab control

  Copyright (C) 2014 alexs alexs75.at.yandex.ru

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}

unit lr_CrossArray

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB

type

    TVariantArray = array of Variant

    { TVariantList }

    TVariantList = class:
        private
        FItems : TVariantArray
        FCount : integer
        function GetItems ( AIndex : integer ) : Variant
        procedure SetItems ( AIndex : integer ; AValue : Variant )
        public
        constructor Create
        destructor Destroy; override;
        function Insert ( AValue : Variant ) : integer
        function Find ( AValue : Variant ; out Index : Integer ) : Boolean
        function AsString ( AIndex : Integer ) : string
        procedure Clear
        property Count : integer read FCount
        property Items [ AIndex : integer ] : Variant read GetItems write SetItems

    { TExItem }

    TExItem = class:
        private
        FCelCol : Variant
        FValue : Variant
        FDataset : TDataset
        FBookmark : TBookMark
        public
        procedure SaveBookmark ( Ds : TDataset )
        procedure GotoBookmark
        function IsBookmarkValid : boolean
        destructor destroy; override;

type

    { TExRow }

    TExRow = class ( TFPList ):
        private
        FRow : Variant
        function GetCell ( ACol : Variant ) : Variant
        function GetCellData ( ACol : Variant ) : TExItem
        procedure SetCell ( ACol : Variant ; AValue : Variant )
        function Find ( ACol : Variant ; out Index : Integer ) : Boolean
        public
        destructor Destroy; override;
        property Cell [ ACol : Variant ] : Variant read GetCell write SetCell
        default
        property CellData [ ACol : Variant ] : TExItem read GetCellData

    { TExVarArray }

    TExVarArray = class:
        private
        FColCount : integer
        FRowCount : integer
        FRows : TFPList
        FRowHeader : TVariantList
        FColHeader : TVariantList
        function GetCell ( ACol , ARow : variant ) : variant
        function GetCellData ( ACol , ARow : variant ) : TExItem
        function GetColCount : integer
        function GetColHeader ( ACol : integer ) : Variant
        function GetRowCount : integer
        function GetRowHeader ( ARow : integer ) : Variant
        procedure SetCell ( ACol , ARow : variant ; AValue : Variant )
        function Find ( ARow : variant ; out Index : Integer ) : Boolean
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        property Cell [ ACol , ARow : variant ] : variant read GetCell write SetCell
        default
        property CellData [ ACol , ARow : variant ] : TExItem read GetCellData
        property ColCount : integer read GetColCount
        property RowCount : integer read GetRowCount
        property ColHeader [ ACol : integer ] : Variant read GetColHeader
        property RowHeader [ ARow : integer ] : Variant read GetRowHeader

implementation
uses math , variants

{ TExItem }

function CompareVariant ( AVal1 , AVAl2 : Variant ) : integer:
    if AVal1 > AVAl2 then:
        Result := 1
    else if AVal1 < AVAl2 then:
        Result := - 1
    else:
        Result := 0

{ TVariantList }

function TVariantList . GetItems ( AIndex : integer ) : Variant:
    if ( AIndex >= 0 ) and ( AIndex < Count ) then:
        Result := FItems [ AIndex ]
    else:
        raise Exception . CreateFmt ( 'Index % out of bounds %d:%d' , [ AIndex , 0 , Count - 1 ] )

procedure TVariantList . SetItems ( AIndex : integer ; AValue : Variant ):
    if ( AIndex >= 0 ) and ( AIndex < Count ) then:
        FItems [ AIndex ] := AValue
    else:
        raise Exception . CreateFmt ( 'Index % out of bounds %d:%d' , [ AIndex , 0 , Count - 1 ] )

constructor TVariantList . Create:
    inherited Create
    SetLength ( FItems , 10 )
    FCount := 0

destructor TVariantList . Destroy:
    Clear
    SetLength ( FItems , 0 )
    inherited Destroy

function TVariantList . Insert ( AValue : Variant ) : integer:
    var
        FIndex : Integer
        i : Integer
    if Length ( FItems ) = FCount then:
        SetLength ( FItems , FCount + 100 )

    if not Find ( AValue , FIndex ) then:
        for i := FCount - 1 downto FIndex do:
            FItems [ i + 1 ] := FItems [ i ]
        FItems [ FIndex ] := AValue
        Inc ( FCount )

function TVariantList . Find ( AValue : Variant ; out Index : Integer ) : Boolean:
    var
        L : Integer
        R : Integer
        I : Integer
        Dir : Integer
    Result := false
    // Use binary search.
    L := 0
    R := Count - 1
    while L <= R do:
        I := ( L + R ) div 2
        Dir := CompareVariant ( FItems [ i ] , AValue )
        if Dir < 0 then:
            L := I + 1
        else:
            R := I - 1
            if Dir = 0 then:
                Result := true
                L := I
    Index := L

function TVariantList . AsString ( AIndex : Integer ) : string:
    Result := VarToStr ( GetItems ( AIndex ) )

procedure TVariantList . Clear:
    var
        i : Integer
    for i := 0 to FCount - 1 do:
        FItems [ i ] := null
    FCount := 0

procedure TExItem . SaveBookmark ( Ds : TDataset ):
    if IsBookmarkValid then:
        FDataset . FreeBookmark ( FBookmark )
    FDataset := Ds
    FBookmark := FDataset . GetBookmark

procedure TExItem . GotoBookmark:
    FDataset . GotoBookmark ( FBookmark )

function TExItem . IsBookmarkValid : boolean:
    result := ( FDataset <> nil ) and FDataset . BookmarkValid ( FBookmark )

destructor TExItem . destroy:
    if IsBookmarkValid then:
        FDataset . FreeBookmark ( FBookmark )
    inherited destroy

{ TExRow }

function TExRow . GetCell ( ACol : Variant ) : Variant:
    var
        i : integer
    if Find ( ACol , i ) then:
        Result := TExItem ( Items [ i ] ) . FValue
    else:
        Result := null

function TExRow . GetCellData ( ACol : Variant ) : TExItem:
    var
        i : integer
    if Find ( ACol , i ) then:
        Result := TExItem ( Items [ i ] )
    else:
        Result := nil

procedure TExRow . SetCell ( ACol : Variant ; AValue : Variant ):
    var
        R : TExItem
        i : integer
    if Find ( ACol , i ) then:
        TExItem ( Items [ i ] ) . FValue := AValue
    else:
        R := TExItem . Create
        R . FValue := AValue
        R . FCelCol := ACol
        Insert ( i , R )

function TExRow . Find ( ACol : Variant ; out Index : Integer ) : Boolean:
    var
        I , L , R , Dir : Integer
    Result := false
    // Use binary search.
    L := 0
    R := Count - 1
    while L <= R do:
        I := ( L + R ) div 2
        Dir := CompareVariant ( TExItem ( Items [ i ] ) . FCelCol , ACol )
        if Dir < 0 then:
            L := I + 1
        else:
            R := I - 1
            if Dir = 0 then:
                Result := true
                L := I
    Index := L

destructor TExRow . Destroy:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        TExItem ( Items [ i ] ) . Free
        Items [ i ] := nil
    inherited Destroy

{ TExVarArray }

function TExVarArray . GetCell ( ACol , ARow : variant ) : variant:
    var
        i : integer
    if Find ( ARow , i ) then:
        Result := TExRow ( FRows [ i ] ) . Cell [ ACol ]
    else:
        Result := null

function TExVarArray . GetCellData ( ACol , ARow : variant ) : TExItem:
    var
        i : integer
    if Find ( ARow , i ) then:
        Result := TExRow ( FRows [ i ] ) . CellData [ ACol ]
    else:
        Result := nil

function TExVarArray . GetColCount : integer:
    Result := FColHeader . Count

function TExVarArray . GetColHeader ( ACol : integer ) : Variant:
    if ( ACol >= 0 ) and ( ACol < FColHeader . Count ) then:
        Result := FColHeader . Items [ ACol ]
    else:
        Result := null

function TExVarArray . GetRowCount : integer:
    Result := FRowHeader . Count

function TExVarArray . GetRowHeader ( ARow : integer ) : Variant:
    if ( ARow >= 0 ) and ( ARow < FRowHeader . Count ) then:
        Result := FRowHeader . Items [ ARow ]
    else:
        Result := null

procedure TExVarArray . SetCell ( ACol , ARow : variant ; AValue : Variant ):
    var
        R : TExRow
        i : integer
    if Find ( ARow , i ) then:
        R := TExRow ( FRows [ i ] )
    else:
        R := TExRow . Create
        R . FRow := ARow
        FRows . Insert ( i , R )
    R . Cell [ ACol ] := AValue
    FRowCount := Max ( FRowCount , FRows . Count )
    FColCount := Max ( FColCount , R . Count )

    if not FColHeader . Find ( ACol , i ) then:
        FColHeader . Insert ( ACol )

    if not FRowHeader . Find ( ARow , i ) then:
        FRowHeader . Insert ( ARow )

function TExVarArray . Find ( ARow : variant ; out Index : Integer ) : Boolean:
    var
        I , L , R , Dir : Integer
    Result := false
    // Use binary search.
    L := 0
    R := FRows . Count - 1
    while L <= R do:
        I := ( L + R ) div 2
        Dir := CompareVariant ( TExRow ( FRows [ i ] ) . FRow , ARow )
        if Dir < 0 then:
            L := I + 1
        else:
            R := I - 1
            if Dir = 0 then:
                Result := true
                L := I
    Index := L

constructor TExVarArray . Create:
    inherited Create
    FRows := TFPList . Create
    FColHeader := TVariantList . Create
    FRowHeader := TVariantList . Create

destructor TExVarArray . Destroy:
    var
        i : Integer
    for i := 0 to FRows . Count - 1 do:
        TExRow ( FRows . Items [ i ] ) . Free
        FRows . Items [ i ] := nil
    FRows . Free
    FreeAndNil ( FColHeader )
    FreeAndNil ( FRowHeader )
    inherited Destroy

procedure TExVarArray . Clear:
    var
        i : Integer
    FColHeader . Clear
    FRowHeader . Clear

    for i := 0 to FRows . Count - 1 do:
        TExRow ( FRows . Items [ i ] ) . Free
        FRows . Items [ i ] := nil
    FRows . Clear

end.
