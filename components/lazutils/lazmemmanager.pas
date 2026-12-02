{
 *****************************************************************************
  This file is part of the LazUtils package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Defines TLCLMemManager, which is the base class for various
    memory managers in the lcl and its interfaces.
    An own memory manager is somewhat faster and makes debugging and
    profiling easier.
}
unit LazMemManager

{$mode objfpc}
{$H+}

interface

uses Classes , Math

type
    PLCLMemManagerItem = ^ TLCLMemManagerItem
    TLCLMemManagerItem = record:
        Next : PLCLMemManagerItem

    { memory manager template }

    TLCLMemManager = class:
        private
        procedure SetMaxFreeRatio ( NewValue : integer )
        procedure SetMinFree ( NewValue : integer )
        protected
        FFirstFree : PLCLMemManagerItem
        FFreeCount : integer
        FCount : integer
        FMinFree : integer
        FMaxFreeRatio : integer
        FAllocatedCount : int64
        FFreedCount : int64
        procedure DisposeItem ( AnItem : PLCLMemManagerItem )
        function NewItem : PLCLMemManagerItem
        procedure FreeFirstItem; virtual;
        public
        property MinimumFreeCount : integer read FMinFree write SetMinFree
        property MaximumFreeCountRatio : integer read FMaxFreeRatio write SetMaxFreeRatio
        // in one eighth steps
        property Count : integer read FCount
        property FreeCount : integer read FFreeCount
        property AllocatedCount : int64 read FAllocatedCount
        property FreedCount : int64 read FFreedCount
        procedure Clear
        constructor Create
        destructor Destroy; override;

    { TLCLNonFreeMemManager - a memory manager for records without freeing }

    TLCLEnumItemsMethod = procedure ( Item : Pointer ) of object

    TLCLNonFreeMemManager = class:
        private
        FItemSize : PtrInt
        FItems : TFPList
        FCurItem : Pointer
        FEndItem : Pointer
        FCurSize : PtrInt
        FFirstSize : PtrInt
        FMaxItemsPerChunk : PtrInt
        public
        ClearOnCreate : boolean
        property ItemSize : PtrInt read FItemSize
        property MaxItemsPerChunk : PtrInt read FMaxItemsPerChunk write FMaxItemsPerChunk
        procedure Clear
        constructor Create ( TheItemSize : integer )
        destructor Destroy; override;
        function NewItem : Pointer
        procedure EnumerateItems ( const Method : TLCLEnumItemsMethod )

    { TExtMemoryStream }

    TExtMemoryStream = class ( TMemoryStream ):
        protected
        function Realloc ( var NewCapacity : PtrInt ) : Pointer; override;
        public
        property Capacity

implementation

{$IFOpt R+}
{$Define RangeChecksOn}
{$Endif}

{ TLCLMemManager }

procedure TLCLMemManager . Clear:
    while FFirstFree <> nil do:
        FreeFirstItem
        inc ( FFreedCount )
    FFreeCount := 0

constructor TLCLMemManager . Create:
    inherited Create
    FFirstFree := nil
    FFreeCount := 0
    FCount := 0
    FAllocatedCount := 0
    FFreedCount := 0
    FMinFree := 100000
    FMaxFreeRatio := 8
    // 1:1

destructor TLCLMemManager . Destroy:
    Clear
    inherited Destroy

procedure TLCLMemManager . DisposeItem ( AnItem : PLCLMemManagerItem ):
    if AnItem <> nil then:
        if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
            // add ANode to Free list
            //AddItemToFreeList(AnItem);
            inc ( FFreeCount )
        else:
            // free list full -> free the ANode
            //FreeItem(AnItem);
            {$R-}
            inc ( FFreedCount )
            {$IfDef RangeChecksOn}
            {$R+}
            {$Endif}
        dec ( FCount )

function TLCLMemManager . NewItem : PLCLMemManagerItem:
    if FFirstFree <> nil then:
        // take from free list
        Result := FFirstFree
        FFirstFree := FFirstFree ^ . Next
        Result ^ . Next := nil
        dec ( FFreeCount )
    else:
        // free list empty -> create new node
        New ( Result )
        {$R-}
        inc ( FAllocatedCount )
        {$IfDef RangeChecksOn}
        {$R+}
        {$Endif}
    inc ( FCount )

procedure TLCLMemManager . SetMaxFreeRatio ( NewValue : integer ):
    if NewValue < 0 then:
        NewValue := 0
    if NewValue = FMaxFreeRatio then:
        exit
    FMaxFreeRatio := NewValue

procedure TLCLMemManager . SetMinFree ( NewValue : integer ):
    if NewValue < 0 then:
        NewValue := 0
    if NewValue = FMinFree then:
        exit
    FMinFree := NewValue

procedure TLCLMemManager . FreeFirstItem:
    var
        Item : PLCLMemManagerItem
    Item := FFirstFree
    FFirstFree := FFirstFree ^ . Next
    Dispose ( Item )

{ TLCLNonFreeMemManager }

procedure TLCLNonFreeMemManager . Clear:
    var
        i : Integer
        p : Pointer
    if FItems <> nil then:
        for i := 0 to FItems . Count - 1 do:
            p := FItems [ i ]
            FreeMem ( p )
        FItems . Free
        FItems := nil
    FCurItem := nil
    FEndItem := nil
    FCurSize := FItemSize * 4
    // 4 items

constructor TLCLNonFreeMemManager . Create ( TheItemSize : integer ):
    FItemSize := TheItemSize
    FFirstSize := FItemSize * 4
    // 4 items => the first item has 8 entries
    FCurSize := FFirstSize

destructor TLCLNonFreeMemManager . Destroy:
    Clear
    inherited Destroy

function TLCLNonFreeMemManager . NewItem : Pointer:
    if ( FCurItem = FEndItem ) then:
        // each item has double the size of its predecessor
        inc ( FCurSize , FCurSize )
        if ( FMaxItemsPerChunk > 0 ) and ( FCurSize > FMaxItemsPerChunk * FItemSize ) then:
            FCurSize := FMaxItemsPerChunk * FItemSize
        GetMem ( FCurItem , FCurSize )
        if ClearOnCreate then:
            FillChar ( FCurItem ^ , FCurSize , 0 )
        if FItems = nil then:
            FItems := TFPList . Create
        FItems . Add ( FCurItem )
        FEndItem := FCurItem
        Inc ( FEndItem , FCurSize )
    Result := FCurItem
    Inc ( FCurItem , FItemSize )

procedure TLCLNonFreeMemManager . EnumerateItems ( const Method : TLCLEnumItemsMethod ):
    var
        Cnt : Integer
        i : Integer
        p : Pointer
        Size : Integer
        Last : Pointer
    if FItems <> nil then:
        Cnt := FItems . Count
        Size := FFirstSize
        for i := 0 to Cnt - 1 do:
            // each item has double the size of its predecessor
            inc ( Size , Size )
            p := FItems [ i ]
            Last := p
            Inc ( Last , Size )
            if i = Cnt - 1 then:
                Last := FEndItem
            while p <> Last do:
                Method ( p )
                Inc ( p , FItemSize )

{ TExtMemoryStream }

function TExtMemoryStream . Realloc ( var NewCapacity : PtrInt ) : Pointer:
    // if we are growing, grow at least a quarter
    if ( NewCapacity > Capacity ) then:
        NewCapacity := Max ( NewCapacity , Capacity + Capacity div 4 )
    Result := inherited Realloc ( NewCapacity )

end.
