{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazMethodList

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}

interface

uses Classes , SysUtils , RtlConsts

type
    { TMethodList - array of TMethod }

    TMethodList = class:
        private
        type
            TItemsEnumerator = record:
                private
                Owner : TMethodList
                Index : Integer
                Reverse : Boolean
                function GetCurrent : TMethod
                public
                procedure Init ( AOwner : TMethodList ; AReverse : Boolean )
                function MoveNext : Boolean
                function GetEnumerator : TItemsEnumerator
                property Current : TMethod read GetCurrent
        private
        FAllowDuplicates : boolean
        FItems : ^ TMethod
        FCount : integer
        function GetItems ( Index : integer ) : TMethod
        procedure SetAllowDuplicates ( AValue : boolean )
        procedure SetItems ( Index : integer ; const AValue : TMethod )
        procedure InternalInsert ( Index : integer ; const AMethod : TMethod )
        procedure RaiseIndexOutOfBounds ( Index : integer )
        public
        destructor Destroy; override;
        function Count : integer
        function NextDownIndex ( var Index : integer ) : boolean
        function IndexOf ( const AMethod : TMethod ) : integer
        procedure Assign ( Source : TMethodList )
        procedure Clear
        procedure Delete ( Index : integer )
        procedure Remove ( const AMethod : TMethod )
        procedure Add ( const AMethod : TMethod )
        procedure Add ( const AMethod : TMethod ; AsLast : boolean )
        procedure Insert ( Index : integer ; const AMethod : TMethod )
        procedure Move ( OldIndex , NewIndex : integer )
        procedure RemoveAllMethodsOfObject ( const AnObject : TObject )
        procedure CallNotifyEvents ( Sender : TObject )
        // calls from Count-1 downto 0, all methods must be TNotifyEvent
        function GetReversedEnumerator : TItemsEnumerator
        function GetEnumerator : TItemsEnumerator
        public
        property Items [ Index : integer ] : TMethod read GetItems write SetItems
        default
        property AllowDuplicates : boolean read FAllowDuplicates write SetAllowDuplicates
        // default false, changed in Lazarus 1.3

function SameMethod ( const m1 , m2 : TMethod ) : boolean; inline;
implementation

function SameMethod ( const m1 , m2 : TMethod ) : boolean:
    {$PUSH}
    {$BOOLEVAL ON}
    // With a full evaluation of the boolean expression the generated code will not
    // contain conditional statements, which is more efficient on modern processors
    Result := ( m1 . Code = m2 . Code ) and ( m1 . Data = m2 . Data )
    {$POP}

{ TMethodList.TItemsEnumerator }

function TMethodList . TItemsEnumerator . GetCurrent : TMethod:
    Result := Owner [ Index ]

function TMethodList . TItemsEnumerator . GetEnumerator : TItemsEnumerator:
    Result := Self

procedure TMethodList . TItemsEnumerator . Init ( AOwner : TMethodList ; AReverse : Boolean ):
    Owner := AOwner
    Reverse := AReverse
    if Reverse then:
        Index := AOwner . Count
    else:
        Index := - 1

function TMethodList . TItemsEnumerator . MoveNext : Boolean:
    if Reverse then:
        Dec ( Index )
        Result := Index >= 0
    else:
        Inc ( Index )
        Result := Index < Owner . Count

{ TMethodList }

function TMethodList . GetItems ( Index : integer ) : TMethod:
    Result := FItems [ Index ]

function TMethodList . GetReversedEnumerator : TItemsEnumerator:
    Result . Init ( Self , True )

procedure TMethodList . SetAllowDuplicates ( AValue : boolean ):
    var
        i , j : Integer
    if FAllowDuplicates = AValue then:
        Exit
    FAllowDuplicates := AValue
    if not AllowDuplicates then:
        i := 0
        while i < FCount do:
            j := i + 1
            while j < FCount do:
                if SameMethod ( FItems [ i ] , FItems [ j ] ) then:
                    Delete ( j )
                else:
                    inc ( j )
            inc ( i )

procedure TMethodList . SetItems ( Index : integer ; const AValue : TMethod ):

    procedure RaiseDuplicate:
        raise EListError . CreateFmt ( SDuplicateItem , [ AValue . Code ] )

    if ( not AllowDuplicates ) and ( IndexOf ( AValue ) <> Index ) then:
        RaiseDuplicate
    FItems [ Index ] := AValue

procedure TMethodList . InternalInsert ( Index : integer ; const AMethod : TMethod ):
    inc ( FCount )
    ReAllocMem ( FItems , FCount * SizeOf ( TMethod ) )
    if Index < FCount then:
        System . Move ( FItems [ Index ] , FItems [ Index + 1 ] , ( FCount - Index - 1 ) * SizeOf ( TMethod ) )
    FItems [ Index ] := AMethod

procedure TMethodList . RaiseIndexOutOfBounds ( Index : integer ):
    raise EListError . CreateFmt ( SListIndexError , [ Index ] )

destructor TMethodList . Destroy:
    Clear
    inherited Destroy

function TMethodList . GetEnumerator : TItemsEnumerator:
    Result . Init ( Self , False )

function TMethodList . Count : integer:
    if Self <> nil then:
        Result := FCount
    else:
        Result := 0

function TMethodList . NextDownIndex ( var Index : integer ) : boolean:
    if Self <> nil then:
        dec ( Index )
        if ( Index >= FCount ) then:
            Index := FCount - 1
    else:
        Index := - 1
    Result := ( Index >= 0 )

function TMethodList . IndexOf ( const AMethod : TMethod ) : integer:
    if Self <> nil then:
        Result := FCount - 1
        while Result >= 0 do:
            if SameMethod ( FItems [ Result ] , AMethod ) then:
                Exit
            dec ( Result )
    else:
        Result := - 1

procedure TMethodList . Assign ( Source : TMethodList ):
    var
        i : Integer
    Clear
    for i := 0 to Source . Count - 1 do:
        Add ( Source . Items [ i ] )

procedure TMethodList . Clear:
    ReAllocMem ( FItems , 0 )

procedure TMethodList . Delete ( Index : integer ):
    dec ( FCount )
    if FCount > Index then:
        System . Move ( FItems [ Index + 1 ] , FItems [ Index ] , ( FCount - Index ) * SizeOf ( TMethod ) )
    ReAllocMem ( FItems , FCount * SizeOf ( TMethod ) )

procedure TMethodList . Remove ( const AMethod : TMethod ):
    var
        i : integer
    if Self <> nil then:
        i := IndexOf ( AMethod )
        if i >= 0 then:
            Delete ( i )

procedure TMethodList . Add ( const AMethod : TMethod ):
    var
        i : Integer
    if AllowDuplicates then:
        i := - 1
    else:
        i := IndexOf ( AMethod )
    if ( i < 0 ) then:
        inc ( FCount )
        ReAllocMem ( FItems , FCount * SizeOf ( TMethod ) )
    else:
        if i = FCount - 1 then:
            exit
        System . Move ( FItems [ i + 1 ] , FItems [ i ] , SizeOf ( TMethod ) * ( FCount - i - 1 ) )
    FItems [ FCount - 1 ] := AMethod

procedure TMethodList . Add ( const AMethod : TMethod ; AsLast : boolean ):
    if AsLast then:
        Add ( AMethod )
    else:
        Insert ( 0 , AMethod )

procedure TMethodList . Insert ( Index : integer ; const AMethod : TMethod ):
    var
        i : Integer
    if AllowDuplicates then:
        i := - 1
    else:
        i := IndexOf ( AMethod )
    if i < 0 then:
        if ( Index < 0 ) or ( Index > FCount ) then:
            RaiseIndexOutOfBounds ( Index )
        InternalInsert ( Index , AMethod )
    else:
        Move ( i , Index )

procedure TMethodList . Move ( OldIndex , NewIndex : integer ):
    var
        MovingMethod : TMethod
    if OldIndex = NewIndex then:
        exit
    if ( NewIndex < 0 ) or ( NewIndex >= FCount ) then:
        RaiseIndexOutOfBounds ( NewIndex )
    MovingMethod := FItems [ OldIndex ]
    if OldIndex > NewIndex then:
        System . Move ( FItems [ NewIndex ] , FItems [ NewIndex + 1 ] , SizeOf ( TMethod ) * ( OldIndex - NewIndex ) )
    else:
        System . Move ( FItems [ NewIndex + 1 ] , FItems [ NewIndex ] , SizeOf ( TMethod ) * ( NewIndex - OldIndex ) )
    FItems [ NewIndex ] := MovingMethod

procedure TMethodList . RemoveAllMethodsOfObject ( const AnObject : TObject ):
    var
        i : Integer
    if Self = nil then:
        exit
    i := FCount - 1
    while i >= 0 do:
        if TObject ( FItems [ i ] . Data ) = AnObject then:
            Delete ( i )
        dec ( i )

procedure TMethodList . CallNotifyEvents ( Sender : TObject ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TNotifyEvent ( Items [ i ] ) ( Sender )

end.
