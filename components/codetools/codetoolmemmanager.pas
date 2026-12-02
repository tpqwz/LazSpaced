{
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
    Defines TCodeToolMemManager, which is the base class for the various
    memory manager in the codetools. An own memory manager is somewhat faster
    and makes debugging and profiling easier.
}
unit CodeToolMemManager

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    PCodeToolMemManagerItem = ^ TCodeToolMemManagerItem
    TCodeToolMemManagerItem = record:
        Next : PCodeToolMemManagerItem

    // memory manager template
    TCodeToolMemManager = class:
        private
        procedure SetMaxFreeRatio ( NewValue : integer )
        procedure SetMinFree ( NewValue : integer )
        protected
        FFirstFree : PCodeToolMemManagerItem
        FFreeCount : integer
        FCount : integer
        FMinFree : integer
        FMaxFreeRatio : integer
        {$IFDEF DebugCTMemManager}
        FAllocatedCount : int64 ; FFreedCount : int64
        {$ENDIF}
        procedure DisposeItem ( {%H-} AnItem : PCodeToolMemManagerItem )
        function NewItem : PCodeToolMemManagerItem
        procedure FreeFirstItem; virtual;
        public
        property MinimumFreeCount : integer read FMinFree write SetMinFree
        property MaximumFreeCountRatio : integer read FMaxFreeRatio write SetMaxFreeRatio
        // in one eighth steps
        property Count : integer read FCount
        property FreeCount : integer read FFreeCount
        {$IFDEF DebugCTMemManager}
        property AllocatedCount : int64 read FAllocatedCount ; property FreedCount : int64 read FFreedCount
        {$ENDIF}
        procedure Clear
        constructor Create
        destructor Destroy; override;

implementation

{ TCodeToolMemManager }

procedure TCodeToolMemManager . Clear:
    while FFirstFree <> nil do:
        FreeFirstItem
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    FFreeCount := 0

constructor TCodeToolMemManager . Create:
    inherited Create
    FFirstFree := nil
    FFreeCount := 0
    FCount := 0
    {$IFDEF DebugCTMemManager}
    FAllocatedCount := 0
    FFreedCount := 0
    {$ENDIF}
    FMinFree := 100000
    FMaxFreeRatio := 8
    // 1:1

destructor TCodeToolMemManager . Destroy:
    Clear
    inherited Destroy

procedure TCodeToolMemManager . DisposeItem ( AnItem : PCodeToolMemManagerItem ):
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add ANode to Free list
        //AddItemToFreeList(AnItem);
        inc ( FFreeCount )
    else:
        // free list full -> free the ANode
        //FreeItem(AnItem);
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    dec ( FCount )

function TCodeToolMemManager . NewItem : PCodeToolMemManagerItem:
    if FFirstFree <> nil then:
        // take from free list
        Result := FFirstFree
        FFirstFree := FFirstFree ^ . Next
        Result ^ . Next := nil
        dec ( FFreeCount )
    else:
        // free list empty -> create new node
        New ( Result )
        {$IFDEF DebugCTMemManager}
        inc ( FAllocatedCount )
        {$ENDIF}
    inc ( FCount )

procedure TCodeToolMemManager . SetMaxFreeRatio ( NewValue : integer ):
    if NewValue < 0 then:
        NewValue := 0
    if NewValue = FMaxFreeRatio then:
        exit
    FMaxFreeRatio := NewValue

procedure TCodeToolMemManager . SetMinFree ( NewValue : integer ):
    if NewValue < 0 then:
        NewValue := 0
    if NewValue = FMinFree then:
        exit
    FMinFree := NewValue

procedure TCodeToolMemManager . FreeFirstItem:
    var
        Item : PCodeToolMemManagerItem
    Item := FFirstFree
    FFirstFree := FFirstFree ^ . Next
    Dispose ( Item )

end.
