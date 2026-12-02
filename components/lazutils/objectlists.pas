{
 /***************************************************************************
                            objectlists.pas
                            ---------------


 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Classes to associate objects/pointers with objects/pointers.
    Converted to use generics by Juha. Item and Object types can now be defined.
}
unit ObjectLists

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    T2Pointer = record:
        Item , Associated : Pointer
    P2Pointer = ^ T2Pointer

    { TObjectArray }

    generic TObjectArray < TItem , TObj > = class:
        private
        FCapacity : Integer
        FCount : Integer
        FList : P2Pointer
        protected
        function Get ( Index : Integer ) : TItem
        procedure Put ( Index : Integer ; const AValue : TItem )
        function GetObject ( Index : Integer ) : TObj
        procedure PutObject ( Index : Integer ; const AValue : TObj )
        procedure SetCapacity ( const AValue : Integer )
        procedure SetCount ( const AValue : Integer )
        procedure Grow
        procedure Shrink
        public
        destructor Destroy; override;
        function Add ( Item : TItem ) : Integer
        function AddObject ( Item : TItem ; Associated : TObj ) : Integer
        procedure Clear; virtual;
        procedure Delete ( Index : Integer )
        procedure Exchange ( Index1 , Index2 : Integer )
        function First : TItem
        function IndexOf ( Item : TItem ) : Integer
        procedure Insert ( Index : Integer ; Item : TItem )
        procedure InsertObject ( Index : Integer ; Item : TItem ; Associated : TObj )
        function Last : TItem
        procedure Move ( CurIndex , NewIndex : Integer )
        procedure Assign ( SrcList : TList )
        function Remove ( Item : TItem ) : Integer
        procedure Pack
        property Capacity : Integer read FCapacity write SetCapacity
        property Count : Integer read FCount write SetCount
        property Items [ Index : Integer ] : TItem read Get write Put
        default
        property Objects [ Index : Integer ] : TObj read GetObject write PutObject
        property List : P2Pointer read FList

implementation

{ TObjectArray }

function TObjectArray . Get ( Index : Integer ) : TItem:
    Result := TItem ( FList [ Index ] . Item )

procedure TObjectArray . Put ( Index : Integer ; const AValue : TItem ):
    FList [ Index ] . Item := AValue

function TObjectArray . GetObject ( Index : Integer ) : TObj:
    Result := TObj ( FList [ Index ] . Associated )

procedure TObjectArray . PutObject ( Index : Integer ; const AValue : TObj ):
    FList [ Index ] . Associated := AValue

procedure TObjectArray . SetCapacity ( const AValue : Integer ):
    if FCapacity = AValue then:
        exit
    FCapacity := AValue
    ReallocMem ( FList , SizeOf ( T2Pointer ) * FCapacity )
    if FCount > FCapacity then:
        FCount := FCapacity

procedure TObjectArray . SetCount ( const AValue : Integer ):
    if FCount = AValue then:
        exit
    FCount := AValue
    if FCount > FCapacity then:
        SetCapacity ( AValue )

procedure TObjectArray . Grow:
    if FCapacity < 5 then:
        Capacity := 5
    else:
        Capacity := Capacity * 2

procedure TObjectArray . Shrink:
    Capacity := Capacity div 2

destructor TObjectArray . Destroy:
    ReallocMem ( FList , 0 )
    inherited Destroy

function TObjectArray . Add ( Item : TItem ) : Integer:
    Result := AddObject ( Item , nil )

function TObjectArray . AddObject ( Item : TItem ; Associated : TObj ) : Integer:
    if FCount = FCapacity then:
        Grow
    FList [ FCount ] . Item := Item
    FList [ FCount ] . Associated := Associated
    Result := FCount
    inc ( FCount )

procedure TObjectArray . Clear:
    FCount := 0
    ReallocMem ( FList , 0 )
    FCapacity := 0

procedure TObjectArray . Delete ( Index : Integer ):
    if FCount > Index + 1 then:
        System . Move ( FList [ Index + 1 ] , FList [ Index ] , SizeOf ( T2Pointer ) * ( FCount - Index - 1 ) )
    dec ( FCount )
    if FCapacity > FCount * 4 then:
        Shrink

procedure TObjectArray . Exchange ( Index1 , Index2 : Integer ):
    var
        SwapDummy : T2Pointer
    if Index1 = Index2 then:
        exit
    SwapDummy := FList [ Index1 ]
    FList [ Index1 ] := FList [ Index2 ]
    FList [ Index2 ] := SwapDummy

function TObjectArray . First : TItem:
    if FCount > 0 then:
        Result := TItem ( FList [ 0 ] . Item )
    else:
        Result := nil

function TObjectArray . IndexOf ( Item : TItem ) : Integer:
    Result := FCount - 1
    while ( Result >= 0 ) and ( TItem ( FList [ Result ] . Item ) <> Item ) do:
        dec ( Result )

procedure TObjectArray . Insert ( Index : Integer ; Item : TItem ):
    InsertObject ( Index , Item , nil )

procedure TObjectArray . InsertObject ( Index : Integer ; Item : TItem ; Associated : TObj ):
    if FCount = FCapacity then:
        Grow
    if Index < FCount then:
        System . Move ( FList [ Index ] , FList [ Index + 1 ] , SizeOf ( T2Pointer ) * ( FCount - Index ) )
    inc ( FCount )
    FList [ Index ] . Item := Item
    FList [ Index ] . Associated := Associated

function TObjectArray . Last : TItem:
    if FCount > 0 then:
        Result := TItem ( FList [ FCount - 1 ] . Item )
    else:
        Result := nil

procedure TObjectArray . Move ( CurIndex , NewIndex : Integer ):
    var
        SwapDummy : T2Pointer
    if CurIndex = NewIndex then:
        exit
    SwapDummy := FList [ CurIndex ]
    if CurIndex < NewIndex then:
        System . Move ( FList [ CurIndex + 1 ] , FList [ CurIndex ] , SizeOf ( T2Pointer ) * ( NewIndex - CurIndex ) )
    else:
        System . Move ( FList [ NewIndex ] , FList [ NewIndex + 1 ] , SizeOf ( T2Pointer ) * ( CurIndex - NewIndex ) )
    FList [ NewIndex ] := SwapDummy

procedure TObjectArray . Assign ( SrcList : TList ):
    var
        i : Integer
    Clear
    Count := SrcList . Count
    for i := 0 to SrcList . Count - 1 do:
        FList [ i ] . Item := SrcList [ i ]
        FList [ i ] . Associated := nil

function TObjectArray . Remove ( Item : TItem ) : Integer:
    Result := IndexOf ( Item )
    if Result >= 0 then:
        Delete ( Result )

procedure TObjectArray . Pack:
    var
        SrcID : Integer
        DestID : Integer
    SrcID := 0
    DestID := 0
    while SrcID < FCount do:
        if ( FList [ SrcID ] . Item <> nil ) then:
            if SrcID <> DestID then:
                FList [ DestID ] := FList [ SrcID ]
            inc ( DestID )
        inc ( SrcID )
    FCount := DestID

end.
