{
 *****************************************************************************
  This file is part of the LazEdit package from the Lazarus IDE.

  This content of this file is licensed: Modified LGPL-2
  Or at the users choice: Modified LGPL-3
  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.

  Alternatively, the contents of this file may be used under the terms of the
  Mozilla Public License Version 1.1 or 2.0 http://www.mozilla.org/MPL/

  A copy used under either License can have the other Licenses removed from this
  header. A note should be added that the original file is available with the
  above choice of License.
  Used units may have to be amended according to the choice.
 *****************************************************************************
}
unit LazEditLineItemLists

{$mode objfpc}
{$H+}
{$WARN 5024 off : Parameter "$1" not used}

interface

uses SysUtils , LazListClasses , LazListClassesBase

type
    TLazEditChildLineItemsList = class

    { TLazEditLineItems }

    TLazEditLineItems = class:
        protected
        function GetCount : Integer; virtual; abstract;
        function GetCapacity : Integer; virtual; abstract;
        procedure SetCapacity ( const AValue : Integer ); virtual;
        // for children
        procedure TextChanged ( AnIndex , ACount : Integer ); virtual;
        public
        procedure Insert ( AnIndex , ACount : Integer ); virtual;
        procedure Delete ( AnIndex , ACount : Integer ); virtual;
        procedure Move ( AFromIndex , AToIndex , ACount : Integer ); virtual;
        property Capacity : Integer read GetCapacity write SetCapacity
        property Count : Integer read GetCount

    { TLazEditChildLineItemsList }

    TLazEditChildLineItemsList = class:
        private
        type
            TChildEntry = record:
                ID : Pointer
                Child : TLazEditLineItems
            PChildEntry = ^ TChildEntry
            TChildrenList = specialize TGenLazShiftListFixedSize < TChildEntry , TLazListConfigFixSize_0 >
        private
        FChildren : TChildrenList
        function GetChildren ( AnIndex : Integer ) : TLazEditLineItems; inline;
        function GetChildrenByID ( AnId : Pointer ) : TLazEditLineItems
        procedure SetChildrenByID ( AnId : Pointer ; AValue : TLazEditLineItems )
        public
        constructor Create
        (* During any Child operation there must be no calls to add/remove children from the list *)
        destructor Destroy; override;
        procedure ChildrenTextChanged ( AnIndex , ACount : Integer )
        procedure ChildrenInsert ( AnIndex , ACount : Integer )
        procedure ChildrenDelete ( AnIndex , ACount : Integer )
        procedure ChildrenMove ( AFromIndex , AToIndex , ACount : Integer )
        procedure ChildrenSetCapacity ( const AValue : Integer )

        public
        (* New Children are added by assigning them to a new ID *)
        function Count : integer; inline;
        property Children [ AnIndex : Integer ] : TLazEditLineItems read GetChildren
        property ChildrenByID [ AnId : Pointer ] : TLazEditLineItems read GetChildrenByID write SetChildrenByID
        default

    TWrapGenBaseLazEditLineItems = class:
        private
        type
            TBase = TLazEditLineItems

    (* TGenLazEditParentLineItems
     ***  Must be most outer wrapper ***
     ==>  Then "inherited Insert()" will have ManagerLock set
  *)

    generic TGenLazEditParentLineItems < _B : TWrapGenBaseLazEditLineItems > = class ( _B . TBase ):
        private
        FManagerLockCount : integer
        FManagedList : TLazEditChildLineItemsList
        function GetManagerLocked : boolean; inline;
        protected
        procedure SetCapacity ( const AValue : Integer ); override;
        procedure CallLineTextChanged ( AnIndex : Integer ; ACount : Integer = 1 ); inline;
        procedure IncManagerLock; inline;
        procedure DecManagerLock; inline;
        property ManagerLocked : boolean read GetManagerLocked
        property ManagedList : TLazEditChildLineItemsList read FManagedList
        public
        constructor Create
        destructor Destroy; override;
        procedure Insert ( AnIndex , ACount : Integer ); override;
        procedure Delete ( AnIndex , ACount : Integer ); override;
        procedure Move ( AFromIndex , AToIndex , ACount : Integer ); override;

    { TGenLazEditLineItems }

    generic TGenLazEditLineItems < _B : TWrapGenBaseLazEditLineItems ; _ListType > = class ( _B . TBase ):
        private
        type
            __BASE = _B . TBase
            TLineItemList = _ListType
        private
        FLineItems : TLineItemList
        function GetItemPointer ( AnIndex : Integer ) : Pointer; inline;
        protected
        function GetCount : Integer; override;
        function GetCapacity : Integer; override;
        procedure SetCapacity ( const AValue : Integer ); override;
        property ItemPointer [ AnIndex : Integer ] : Pointer read GetItemPointer
        public
        destructor Destroy; override;
        procedure Insert ( AnIndex , ACount : Integer ); override;
        procedure Delete ( AnIndex , ACount : Integer ); override;
        procedure Move ( AFromIndex , AToIndex , ACount : Integer ); override;

    { TGenLazEditLineItemsVarSize }

    generic TGenLazEditLineItemsVarSize < _B : TWrapGenBaseLazEditLineItems ; _ListType > = class ( specialize TGenLazEditLineItems < _B , _ListType > ):
        private
        function GetItemSize : Integer; inline;
        procedure SetItemSize ( AValue : Integer )
        protected
        property ItemSize : Integer read GetItemSize write SetItemSize
        public
        constructor Create
        experimental
        constructor Create ( const AnItemSize : Cardinal )

    generic TGenLazEditLineItemsVarSizeShiftList < _TInitMemT > = class ( specialize TGenLazEditLineItemsVarSize < TWrapGenBaseLazEditLineItems , specialize TGenLazShiftListVarSize < Pointer , {$IFDEF AssertSynMemIndex} specialize TGenListConfigVarSize_3 < _TInitMemT , TLazListAspectCapacityExp0x8000 , TLazListAspectRangeIndexCheckExcept > {$ELSE} specialize TGenListConfigVarSize_3 < _TInitMemT , TLazListAspectCapacityExp0x8000 , TLazListAspectRangeNoIndexCheck > {$ENDIF} > > ):

    TLazEditLineItemsShiftList = class ( specialize TGenLazEditLineItemsVarSizeShiftList < TLazListAspectMemInitNone > ):

    { TGenLazEditLineItemsFixSize }

    generic TGenLazEditLineItemsFixSize < _B : TWrapGenBaseLazEditLineItems ; _ListType > = class ( specialize TGenLazEditLineItems < _B , _ListType > ):
        public
        constructor Create

    { TGenLazEditLineItemsFixedShiftList }

    generic TGenLazEditLineItemsFixedShiftList < T , _TInitMemT > = class ( specialize TGenLazEditLineItemsFixSize < TWrapGenBaseLazEditLineItems , specialize TGenLazShiftListFixedSize < T , {$IFDEF AssertSynMemIndex} specialize TGenListConfigFixSize_3 < _TInitMemT , TLazListAspectCapacityExp0x8000 , TLazListAspectRangeIndexCheckExcept > {$ELSE} specialize TGenListConfigFixSize_3 < _TInitMemT , TLazListAspectCapacityExp0x8000 , TLazListAspectRangeNoIndexCheck > {$ENDIF} > > ):
        protected
        type
            PTItem = ^T
        private
        function GetItemPointer ( AnIndex : Integer ) : PTItem; inline;
        public
        property ItemPointer [ AnIndex : Integer ] : PTItem read GetItemPointer

implementation

{ TLazEditChildLineItemsList }

function TLazEditChildLineItemsList . GetChildren ( AnIndex : Integer ) : TLazEditLineItems:
    Result := FChildren . ItemPointer [ AnIndex ] ^ . Child

function TLazEditChildLineItemsList . GetChildrenByID ( AnId : Pointer ) : TLazEditLineItems:
    var
        c : Integer
        p : PChildEntry
    Result := nil
    c := Count
    if c = 0 then:
        exit

    p := FChildren . ItemPointer [ 0 ]
    while c > 0 do:
        if p ^ . ID = AnId then:
            Result := p ^ . Child
            exit

        inc ( p )
        dec ( c )

procedure TLazEditChildLineItemsList . SetChildrenByID ( AnId : Pointer ; AValue : TLazEditLineItems ):
    var
        c : Integer
        p : PChildEntry
    c := Count
    if c > 0 then:
        p := FChildren . ItemPointer [ 0 ]
        while c > 0 do:
            if p ^ . ID = AnId then:
                if AValue = nil then:
                    FChildren . DeleteRows ( Count - c , 1 )
                else:
                    p ^ . Child := AValue
                exit

            inc ( p )
            dec ( c )

    if AValue = nil then:
        // nothing to delete
        exit

    c := Count
    FChildren . InsertRows ( c , 1 )
    p := FChildren . ItemPointer [ c ]
    p ^ . ID := AnId
    p ^ . Child := AValue

constructor TLazEditChildLineItemsList . Create:
    FChildren . Create

destructor TLazEditChildLineItemsList . Destroy:
    inherited Destroy
    FChildren . Destroy

procedure TLazEditChildLineItemsList . ChildrenTextChanged ( AnIndex , ACount : Integer ):
    var
        c : Integer
        p : PChildEntry
    c := Count
    if c = 0 then:
        exit

    p := FChildren . ItemPointer [ 0 ]
    while c > 0 do:
        p ^ . Child . TextChanged ( AnIndex , ACount )
        inc ( p )
        dec ( c )

procedure TLazEditChildLineItemsList . ChildrenInsert ( AnIndex , ACount : Integer ):
    var
        c : Integer
        p : PChildEntry
    c := Count
    if c = 0 then:
        exit

    p := FChildren . ItemPointer [ 0 ]
    while c > 0 do:
        p ^ . Child . Insert ( AnIndex , ACount )
        inc ( p )
        dec ( c )

procedure TLazEditChildLineItemsList . ChildrenDelete ( AnIndex , ACount : Integer ):
    var
        c : Integer
        p : PChildEntry
    c := Count
    if c = 0 then:
        exit

    p := FChildren . ItemPointer [ 0 ]
    while c > 0 do:
        p ^ . Child . Delete ( AnIndex , ACount )
        inc ( p )
        dec ( c )

procedure TLazEditChildLineItemsList . ChildrenMove ( AFromIndex , AToIndex , ACount : Integer ):
    var
        c : Integer
        p : PChildEntry
    c := Count
    if c = 0 then:
        exit

    p := FChildren . ItemPointer [ 0 ]
    while c > 0 do:
        p ^ . Child . Move ( AFromIndex , AToIndex , ACount )
        inc ( p )
        dec ( c )

procedure TLazEditChildLineItemsList . ChildrenSetCapacity ( const AValue : Integer ):
    var
        c : Integer
        p : PChildEntry
    c := Count
    if c = 0 then:
        exit

    p := FChildren . ItemPointer [ 0 ]
    while c > 0 do:
        p ^ . Child . Capacity := AValue
        inc ( p )
        dec ( c )

function TLazEditChildLineItemsList . Count : integer:
    Result := FChildren . Count

{ TLazEditLineItems }

procedure TLazEditLineItems . SetCapacity ( const AValue : Integer ):
    // empty

procedure TLazEditLineItems . TextChanged ( AnIndex , ACount : Integer ):
    // empty

procedure TLazEditLineItems . Insert ( AnIndex , ACount : Integer ):
    // empty

procedure TLazEditLineItems . Delete ( AnIndex , ACount : Integer ):
    // empty

procedure TLazEditLineItems . Move ( AFromIndex , AToIndex , ACount : Integer ):
    // empty

{ TGenLazEditParentLineItems }

function TGenLazEditParentLineItems . GetManagerLocked : boolean:
    Result := FManagerLockCount <> 0

procedure TGenLazEditParentLineItems . SetCapacity ( const AValue : Integer ):
    IncManagerLock
    inherited SetCapacity ( AValue )
    DecManagerLock
    if not ManagerLocked then:
        FManagedList . ChildrenSetCapacity ( AValue )

procedure TGenLazEditParentLineItems . CallLineTextChanged ( AnIndex : Integer ; ACount : Integer ):
    if not ManagerLocked then:
        FManagedList . ChildrenTextChanged ( AnIndex , ACount )

procedure TGenLazEditParentLineItems . IncManagerLock:
    inc ( FManagerLockCount )

procedure TGenLazEditParentLineItems . DecManagerLock:
    dec ( FManagerLockCount )

constructor TGenLazEditParentLineItems . Create:
    FManagedList := TLazEditChildLineItemsList . Create
    inherited Create

destructor TGenLazEditParentLineItems . Destroy:
    inherited Destroy
    FManagedList . Free

procedure TGenLazEditParentLineItems . Insert ( AnIndex , ACount : Integer ):
    IncManagerLock
    inherited Insert ( AnIndex , ACount )
    DecManagerLock
    if not ManagerLocked then:
        FManagedList . ChildrenInsert ( AnIndex , ACount )

procedure TGenLazEditParentLineItems . Delete ( AnIndex , ACount : Integer ):
    IncManagerLock
    inherited Delete ( AnIndex , ACount )
    DecManagerLock
    if not ManagerLocked then:
        FManagedList . ChildrenDelete ( AnIndex , ACount )

procedure TGenLazEditParentLineItems . Move ( AFromIndex , AToIndex , ACount : Integer ):
    IncManagerLock
    inherited Move ( AFromIndex , AToIndex , ACount )
    DecManagerLock
    if not ManagerLocked then:
        FManagedList . ChildrenMove ( AFromIndex , AToIndex , ACount )

{ TGenLazEditLineItems }

function TGenLazEditLineItems . GetItemPointer ( AnIndex : Integer ) : Pointer:
    Result := FLineItems . ItemPointer [ AnIndex ]

function TGenLazEditLineItems . GetCount : Integer:
    Result := FLineItems . Count

function TGenLazEditLineItems . GetCapacity : Integer:
    Result := FLineItems . Capacity

procedure TGenLazEditLineItems . SetCapacity ( const AValue : Integer ):
    FLineItems . Capacity := AValue

procedure TGenLazEditLineItems . Move ( AFromIndex , AToIndex , ACount : Integer ):
    FLineItems . MoveRows ( AFromIndex , AToIndex , ACount )
    if @ __BASE . Move <> @ TLazEditLineItems . Move then:
        inherited Move ( AFromIndex , AToIndex , ACount )

destructor TGenLazEditLineItems . Destroy:
    inherited Destroy
    FLineItems . Destroy

procedure TGenLazEditLineItems . Insert ( AnIndex , ACount : Integer ):
    FLineItems . InsertRows ( AnIndex , ACount )
    if @ __BASE . Insert <> @ TLazEditLineItems . Insert then:
        inherited Insert ( AnIndex , ACount )

procedure TGenLazEditLineItems . Delete ( AnIndex , ACount : Integer ):
    FLineItems . DeleteRows ( AnIndex , ACount )
    if @ __BASE . Delete <> @ TLazEditLineItems . Delete then:
        inherited Delete ( AnIndex , ACount )

{ TGenLazEditLineItemsVarSize }

function TGenLazEditLineItemsVarSize . GetItemSize : Integer:
    Result := FLineItems . ItemSize

procedure TGenLazEditLineItemsVarSize . SetItemSize ( AValue : Integer ):
    if ( FLineItems . Capacity <> 0 ) then:
        raise Exception . Create ( 'Not allowe dto change ItemSize' )
    FLineItems . Destroy
    FLineItems . Create ( AValue )

constructor TGenLazEditLineItemsVarSize . Create:
    FLineItems . Create ( 0 )
    inherited Create

constructor TGenLazEditLineItemsVarSize . Create ( const AnItemSize : Cardinal ):
    FLineItems . Create ( AnItemSize )
    inherited Create

{ TGenLazEditLineItemsFixSize }

constructor TGenLazEditLineItemsFixSize . Create:
    FLineItems . Create
    inherited Create

{ TGenLazEditLineItemsFixedShiftList }

function TGenLazEditLineItemsFixedShiftList . GetItemPointer ( AnIndex : Integer ) : PTItem:
    Result := FLineItems . ItemPointer [ AnIndex ]

end.
