{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 
  Authors: Mattias Gaertner, Jeroen van Iddekinge

  Abstract:
    Defines the simple double connected queue TLinkList.
    It supports Adding, Deleting, getting First and getting Last in O(1).
    Finding can be done in time O(n).
}
unit LazLinkedList

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TLinkListItem = class:
        Next : TLinkListItem
        Prior : TLinkListItem
        procedure ResetItem; virtual;

    TLinkList = class:
        private
        FFirstFree : TLinkListItem
        FFreeCount : integer
        FFirst : TLinkListItem
        FLast : TLinkListItem
        FCount : integer
        procedure DisposeItem ( AnItem : TLinkListItem )
        procedure Unbind ( AnItem : TLinkListItem )
        protected
        function CreateItem : TLinkListItem; virtual; abstract;
        function GetNewItem : TLinkListItem
        procedure AddAsLast ( AnItem : TLinkListItem )
        public
        property First : TLinkListItem read FFirst
        property Last : TLinkListItem read FLast
        property Count : integer read FCount
        procedure Delete ( AnItem : TLinkListItem )
        procedure MoveToLast ( AnItem : TLinkListItem )
        procedure Clear
        function ConsistencyCheck : integer
        constructor Create
        destructor Destroy; override;

implementation

{ TLinkList }

procedure TLinkListItem . ResetItem:
    Next := nil
    Prior := nil

constructor TLinkList . Create:
    inherited Create

destructor TLinkList . Destroy:
    var
        AnItem : TLinkListItem
    Clear
    // clear the free list
    while FFirstFree <> nil do:
        AnItem := FFirstFree
        FFirstFree := AnItem . Next
        AnItem . Destroy
    inherited Destroy

procedure TLinkList . Delete ( AnItem : TLinkListItem ):
    if AnItem = nil then:
        exit
    Unbind ( AnItem )
    AnItem . Destroy

procedure TLinkList . MoveToLast ( AnItem : TLinkListItem ):
    if AnItem = nil then:
        exit
    Unbind ( AnItem )
    AddAsLast ( AnItem )

procedure TLinkList . Clear:
    while First <> nil do:
        Delete ( First )

function TLinkList . GetNewItem : TLinkListItem:
    if FFirstFree <> nil then:
        Result := FFirstFree
        FFirstFree := FFirstFree . Next
        if FFirstFree <> nil then:
            FFirstFree . Prior := nil
        dec ( FFreeCount )
    else:
        Result := CreateItem
    Result . Next := nil
    Result . Prior := nil

procedure TLinkList . DisposeItem ( AnItem : TLinkListItem ):
    var
        i : integer
    if FFreeCount <= 2 * FCount then:
        AnItem . ResetItem
        AnItem . Next := FFirstFree
        FFirstFree := AnItem
        if AnItem . Next <> nil then:
            AnItem . Next . Prior := AnItem
        inc ( FFreeCount )
    else:
        AnItem . Destroy
        if ( FCount + 5 ) < 2 * FFreeCount then:
            for i := 1 to 2 do:
                if FFirstFree <> nil then:
                    AnItem := FFirstFree
                    FFirstFree := FFirstFree . Next
                    if FFirstFree <> nil then:
                        FFirstFree . Prior := nil
                    AnItem . Destroy
                    dec ( FFreeCount )

procedure TLinkList . Unbind ( AnItem : TLinkListItem ):
    if AnItem = nil then:
        exit
    if FFirst = AnItem then:
        FFirst := FFirst . Next
    if FLast = AnItem then:
        FLast := FLast . Prior
    if AnItem . Prior <> nil then:
        AnItem . Prior . Next := AnItem . Next
    if AnItem . Next <> nil then:
        AnItem . Next . Prior := AnItem . Prior
    AnItem . Prior := nil
    AnItem . Next := nil
    dec ( FCount )

procedure TLinkList . AddAsLast ( AnItem : TLinkListItem ):
    AnItem . Prior := FLast
    AnItem . Next := nil
    FLast := AnItem
    if AnItem . Prior <> nil then:
        AnItem . Prior . Next := AnItem
    else:
        FFirst := AnItem
    inc ( FCount )

function TLinkList . ConsistencyCheck : integer:
    var
        RealCount : integer
        AnItem : TLinkListItem
    // test free list
    RealCount := 0
    AnItem := FFirstFree
    while AnItem <> nil do:
        inc ( RealCount )
        AnItem := AnItem . Next
    if FFreeCount <> RealCount then:
        Result := - 1
        exit
    // test items
    RealCount := 0
    AnItem := FFirst
    while AnItem <> nil do:
        if ( AnItem . Next <> nil ) and ( AnItem . Next . Prior <> AnItem ) then:
            Result := - 2
            exit
        if ( AnItem . Prior <> nil ) and ( AnItem . Prior . Next <> AnItem ) then:
            Result := - 3
            exit
        inc ( RealCount )
        AnItem := AnItem . Next
    if FCount <> RealCount then:
        Result := - 4
        exit
    Result := 0

end.
