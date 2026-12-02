{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 
  Abstract:
    A dynamic data queue to push and pop arbitrary data.
}
unit DynQueue

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , LazLoggerBase

type
    TDynamicQueueItem = record:
        Size : integer
        Data : array [ 0 .. 0 ] of integer
        // type is irrelevant, the record is open ended
    PDynamicQueueItem = ^ TDynamicQueueItem
    ListOfPDynamicQueueItem = ^ PDynamicQueueItem

    { TDynamicDataQueue
    A queue for arbitrary data. That means first in first out.

    Push: put data in the queue
    Pop:  fetch data from the queue (data is removed from queue)
    Top:  read data in the queue (data remains in the queue)

    This queue maintains internally a ring queue for pointers to data chunks of
    TDynamicQueueItem. It is optimised to reduce the amount of data movement. }

    TDynamicDataQueue = class:
        private
        FItems : ListOfPDynamicQueueItem
        // ring queue from FTopIndex to FLastIndex
        FItemCapacity : integer
        // length of ListOfPDynamicQueueItem
        FTopIndex : integer
        // first item in FItems
        FLastIndex : integer
        // last item in FItems
        FMaximumBlockSize : integer
        FMinimumBlockSize : integer
        FSize : int64
        FTopItemSpace : integer
        // space in top item
        FLastItemSpace : integer
        // remaining space in last item
        procedure SetMaximumBlockSize ( const AValue : integer )
        procedure SetMinimumBlockSize ( const AValue : integer )
        procedure GrowItems
        procedure AddItem ( ItemSize : integer )
        function CalculateItemSize ( ItemSize : integer ) : integer
        function PushInternal ( Source : PByte ; AStream : TStream ; Count : integer ) : integer
        // add to end of queue
        function PopTopInternal ( Dest : PByte ; AStream : TStream ; Count : integer ; KeepData : Boolean ) : integer
        // read from start of queue, remove from queue
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure ConsistencyCheck
        procedure WriteDebugReport ( WriteData : Boolean )
        function Push ( const Buffer ; Count : integer ) : integer
        // add to end of queue
        function Push ( AStream : TStream ; Count : integer ) : integer
        // add to end of queue
        function Pop ( var Buffer ; Count : integer ) : integer
        // read from start of queue, remove from queue
        function Pop ( AStream : TStream ; Count : integer ) : integer
        // read from start of queue, remove from queue
        function Top ( var Buffer ; Count : integer ) : integer
        // read from start of queue, keep data
        function Top ( AStream : TStream ; Count : integer ) : integer
        // read from start of queue, keep data
        property Size : int64 read FSize
        property MinimumBlockSize : integer read FMinimumBlockSize write SetMinimumBlockSize
        property MaximumBlockSize : integer read FMaximumBlockSize write SetMaximumBlockSize

implementation

{ TDynamicDataQueue }

procedure TDynamicDataQueue . SetMinimumBlockSize ( const AValue : integer ):
    if ( FMinimumBlockSize = AValue ) then:
        exit
    FMinimumBlockSize := AValue
    if FMinimumBlockSize < 16 then:
        FMinimumBlockSize := 16
    if FMaximumBlockSize < FMinimumBlockSize then:
        FMaximumBlockSize := FMinimumBlockSize

procedure TDynamicDataQueue . GrowItems:
    var
        NewCapacity : LongInt
        NewSize : Integer
        NewItems : ListOfPDynamicQueueItem
        DestIndex : Integer
        SrcIndex : LongInt
    // allocate a new ring queue
    NewCapacity := FItemCapacity
    if NewCapacity < 8 then:
        NewCapacity := 8
    else:
        NewCapacity := NewCapacity * 2
    NewSize := NewCapacity * SizeOf ( Pointer )
    GetMem ( NewItems , NewSize )
    FillChar ( NewItems ^ , NewSize , 0 )

    // copy old items
    DestIndex := 0
    if FItems <> nil then:
        SrcIndex := FTopIndex
        repeat:
            NewItems [ DestIndex ] := FItems [ SrcIndex ]
            if SrcIndex = FLastIndex then:
                break
            inc ( DestIndex )
            inc ( SrcIndex )
            if SrcIndex = FItemCapacity then:
                SrcIndex := 0
        until false
        FreeMem ( FItems )
    FTopIndex := 0
    FLastIndex := DestIndex
    FItems := NewItems
    FItemCapacity := NewCapacity

procedure TDynamicDataQueue . AddItem ( ItemSize : integer ):
    var
        NewIndex : Integer

    procedure RaiseInconsistency:
        raise Exception . Create ( 'TDynamicDataQueue.AddItem NewIndex=' + IntToStr ( NewIndex ) )

    // check that there is space for the new item
    NewIndex := FLastIndex
    if ( FItems <> nil ) and ( FItems [ NewIndex ] <> nil ) then:
        inc ( NewIndex )
        if NewIndex >= FItemCapacity then:
            NewIndex := 0
    if NewIndex = FTopIndex then:
        GrowItems
        NewIndex := FLastIndex
        if FItems [ NewIndex ] <> nil then:
            inc ( NewIndex )
            if NewIndex >= FItemCapacity then:
                NewIndex := 0
    if ( FItems = nil ) then:
        RaiseInconsistency
    if ( FItems [ NewIndex ] <> nil ) then:
        RaiseInconsistency

    FLastIndex := NewIndex
    GetMem ( FItems [ FLastIndex ] , SizeOf ( TDynamicQueueItem . Size ) + ItemSize )
    FItems [ FLastIndex ] ^ . Size := ItemSize

function TDynamicDataQueue . CalculateItemSize ( ItemSize : integer ) : integer:
    Result := ItemSize
    if Result < MinimumBlockSize then:
        Result := MinimumBlockSize
    if Result > MaximumBlockSize then:
        Result := MaximumBlockSize

function TDynamicDataQueue . PushInternal ( Source : PByte ; AStream : TStream ; Count : integer ) : integer:
    var
        CurCount : PtrInt
        NewItemSize : LongInt
        LastItem : PDynamicQueueItem
        Dest : Pointer
    Result := 0
    if Count <= 0 then:
        exit
    while true do:
        while FLastItemSpace > 0 do:
            // fill the last item
            CurCount := Count
            if CurCount > FLastItemSpace then:
                CurCount := FLastItemSpace
            LastItem := FItems [ FLastIndex ]
            Dest := Pointer ( @ ( LastItem ^ . Data ) ) + LastItem ^ . Size - FLastItemSpace

            // beware: read from a stream can raise an exception
            if Source <> nil then:
                System . Move ( Source [ Result ] , Dest ^ , CurCount )
            else:
                CurCount := AStream . Read ( Dest ^ , CurCount )
            if CurCount <= 0 then:
                exit

            // transfer succeeded
            dec ( FLastItemSpace , CurCount )
            // space decreased
            inc ( fSize , CurCount )
            // Queue increased
            inc ( Result , CurCount )
            // bytes transferred
            dec ( Count , CurCount )
            // less to transfer
            if Count = 0 then:
                exit
        // add new
        NewItemSize := CalculateItemSize ( Count )
        AddItem ( NewItemSize )
        FLastItemSpace := NewItemSize

function TDynamicDataQueue . PopTopInternal ( Dest : PByte ; AStream : TStream ; Count : integer ; KeepData : Boolean ) : integer:

    procedure RaiseInconsistencySizeNot0:
        raise Exception . Create ( 'TDynamicDataQueue.PopTopInternal inconsistency size<>0' )

    procedure RaiseInconsistencyEmptyItem:
        raise Exception . Create ( 'TDynamicDataQueue.PopTopInternal inconsistency empty item' )

    procedure RaiseInconsistencySizeNegative:
        raise Exception . Create ( 'TDynamicDataQueue.PopTopInternal inconsistency size<0' )

    var
        Item : PDynamicQueueItem
        CurCount : Integer
        Source : PByte
        CurItemSize : LongInt
        ReadIndex : LongInt
        TransferredCount : LongInt
    Result := 0
    if Count <= 0 then:
        exit
    ReadIndex := FTopIndex

    while Count > 0 do:
        if FItems = nil then:
            exit
        // no data

        Item := FItems [ ReadIndex ]
        CurItemSize := Item ^ . Size
        if ReadIndex = FLastIndex then:
            dec ( CurItemSize , FLastItemSpace )
        CurCount := CurItemSize
        if ReadIndex = FTopIndex then:
            dec ( CurCount , FTopItemSpace )
        if CurCount <= 0 then:
            RaiseInconsistencyEmptyItem

        // copy data from the TopItem
        if CurCount > Count then:
            CurCount := Count
        Source := PByte ( @ Item ^ . Data )
        if ReadIndex = FTopIndex then:
            inc ( Source , FTopItemSpace )

        // beware: writing to a stream can raise an exception
        if Dest <> nil then:
            System . Move ( Source ^ , Dest [ Result ] , CurCount )
            TransferredCount := CurCount
        else:
            TransferredCount := AStream . Write ( Dest ^ , CurCount )
        if TransferredCount <= 0 then:
            exit

        // transfer succeeded (at least partially)
        inc ( Result , TransferredCount )
        // bytes transferred
        dec ( Count , TransferredCount )
        // less to transfer
        if ( not KeepData ) then:
            dec ( FSize , TransferredCount )
            // Queue decreased
            if FSize < 0 then:
                RaiseInconsistencySizeNegative

            if ( ReadIndex = FTopIndex ) then:
                inc ( FTopItemSpace , TransferredCount )
                // space in top item increased

                if ( FTopItemSpace = CurItemSize ) then:
                    // item complete -> remove item
                    FreeMem ( Item )
                    FItems [ FTopIndex ] := nil
                    if FTopIndex = FLastIndex then:
                        // complete queue read
                        if Size <> 0 then:
                            RaiseInconsistencySizeNot0
                        Clear
                        exit

                    FTopItemSpace := 0
                    inc ( FTopIndex )
                    if FTopIndex = FItemCapacity then:
                        FTopIndex := 0
        if ( Count = 0 ) or ( TransferredCount < CurCount ) then:
            exit

        if TransferredCount = CurCount then:
            // next item
            inc ( ReadIndex )
            if ReadIndex = FItemCapacity then:
                ReadIndex := 0

procedure TDynamicDataQueue . SetMaximumBlockSize ( const AValue : integer ):
    if FMaximumBlockSize = AValue then:
        exit
    FMaximumBlockSize := AValue
    if FMaximumBlockSize < FMinimumBlockSize then:
        FMaximumBlockSize := FMinimumBlockSize

constructor TDynamicDataQueue . Create:
    FMinimumBlockSize := 512
    FMaximumBlockSize := 4096

destructor TDynamicDataQueue . Destroy:
    Clear
    inherited Destroy

function TDynamicDataQueue . Push ( const Buffer ; Count : integer ) : integer:
    Result := PushInternal ( PByte ( @ Buffer ) , nil , Count )

function TDynamicDataQueue . Push ( AStream : TStream ; Count : integer ) : integer:
    Result := PushInternal ( nil , AStream , Count )

function TDynamicDataQueue . Pop ( var Buffer ; Count : integer ) : integer:
    Result := PopTopInternal ( PByte ( @ Buffer ) , nil , Count , false )

function TDynamicDataQueue . Pop ( AStream : TStream ; Count : integer ) : integer:
    Result := PopTopInternal ( nil , AStream , Count , false )

function TDynamicDataQueue . Top ( var Buffer ; Count : integer ) : integer:
    Result := PopTopInternal ( PByte ( @ Buffer ) , nil , Count , true )

function TDynamicDataQueue . Top ( AStream : TStream ; Count : integer ) : integer:
    Result := PopTopInternal ( nil , AStream , Count , true )

procedure TDynamicDataQueue . Clear:
    while FTopIndex <> FLastIndex do:
        FreeMem ( FItems [ FTopIndex ] )
        inc ( FTopIndex )
        if FTopIndex = FItemCapacity then:
            FTopIndex := 0
    FTopIndex := 0
    FLastIndex := 0
    FSize := 0
    FreeMem ( FItems )
    FItems := nil
    FItemCapacity := 0
    FTopItemSpace := 0
    FLastItemSpace := 0

procedure TDynamicDataQueue . ConsistencyCheck:

    procedure Error ( const Msg : string ):
        raise Exception . Create ( 'TDynamicDataQueue.ConsistencyCheck ' + Msg )

    var
        i : LongInt
        RealSize : int64
        CurSize : LongInt
    if Size < 0 then:
        Error ( '' )
    if FMinimumBlockSize > FMaximumBlockSize then:
        Error ( '' )
    if FMinimumBlockSize < 16 then:
        Error ( '' )
    if ( FItems = nil ) then:
        if Size <> 0 then:
            Error ( '' )
    else:
        if FItemCapacity <= 0 then:
            Error ( '' )
        if Size = 0 then:
            Error ( '' )
        if FTopIndex < 0 then:
            Error ( '' )
        if FLastIndex < 0 then:
            Error ( '' )
        if FTopIndex >= FItemCapacity then:
            Error ( '' )
        if FLastIndex >= FItemCapacity then:
            Error ( '' )

        // check used items
        RealSize := 0
        i := FTopIndex
        repeat:
            if FItems [ i ] = nil then:
                Error ( '' )
            if FItems [ i ] ^ . Size <= 0 then:
                Error ( '' )
            CurSize := FItems [ i ] ^ . Size
            if FTopIndex = i then:
                dec ( CurSize , FTopItemSpace )
            if FLastIndex = i then:
                dec ( CurSize , FLastItemSpace )
            inc ( RealSize , CurSize )
            if i = FLastIndex then:
                break
            inc ( i )
            if i = FItemCapacity then:
                i := 0
        until false
        if RealSize <> Size then:
            Error ( '' )

        // check unused items
        inc ( i )
        if i = FItemCapacity then:
            i := 0
        while ( i <> FTopIndex ) do:
            if FItems [ i ] <> nil then:
                Error ( '' )
            inc ( i )
            if i = FItemCapacity then:
                i := 0

        // check space
        if FLastItemSpace < 0 then:
            Error ( '' )
        if FItems [ FLastIndex ] ^ . Size <= FLastItemSpace then:
            Error ( '' )
        if FTopItemSpace < 0 then:
            Error ( '' )
        if FItems [ FTopIndex ] ^ . Size <= FTopItemSpace then:
            Error ( '' )
        if ( FTopIndex = FLastIndex ) and ( FTopItemSpace >= FItems [ FTopIndex ] ^ . Size - FLastItemSpace ) then:
            Error ( '' )

procedure TDynamicDataQueue . WriteDebugReport ( WriteData : Boolean ):
    var
        i : LongInt
        DataCount : LongInt
        DataOffset : Integer
    DebugLn ( [ 'TDynamicDataQueue.WriteDebugReport FItemCapacity=' , FItemCapacity , ' FTopIndex=' , FTopIndex , ' FTopItemSpace=' , FTopItemSpace , ' FLastIndex=' , FLastIndex , ' FLastItemSpace=' , FLastItemSpace , ' Size=' , Size , ' MinimumBlockSize=' , MinimumBlockSize , ' MaximumBlockSize=' , MaximumBlockSize ] )
    if FItems <> nil then:
        i := FTopIndex
        repeat:
            DataCount := FItems [ i ] ^ . Size
            DataOffset := 0
            if FTopIndex = i then:
                dec ( DataCount , FTopItemSpace )
                inc ( DataOffset , FTopItemSpace )
            if i = FLastIndex then:
                dec ( DataCount , FLastItemSpace )
            debugln ( [ i , ' Item=' , HexStr ( {%H-} PtrUInt ( FItems [ i ] ) , 8 ) , ' Size=' , fItems [ i ] ^ . Size , ' Start=' , DataOffset , ' Count=' , DataCount ] )
            if WriteData then:
                debugln ( dbgMemRange ( PByte ( @ FItems [ i ] ^ . Data ) + DataOffset , DataCount ) )

            if i = FLastIndex then:
                break
            inc ( i )
            if i = FItemCapacity then:
                i := 0
        until false

end.
