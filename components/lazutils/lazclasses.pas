{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazClasses

{$mode objfpc}
{$H+}

interface

// LazUtils
uses sysutils , Classes , LazMethodList

type

    { TFreeNotifyingGeneric }

    generic TFreeNotifyingGeneric < _B : TObject > = class ( _B ):
        private
        FFreeNotificationList : TMethodList
        protected
        procedure DoDestroy
        // FPC can not compile "destructor Destroy; override;"
        public
        //destructor Destroy; override;
        procedure AddFreeNotification ( ANotification : TNotifyEvent )
        procedure RemoveFreeNotification ( ANotification : TNotifyEvent )

    { TFreeNotifyingObject }

    TFreeNotifyingObject = class:
        private
        FFreeNotificationList : TMethodList
        public
        destructor Destroy; override;
        procedure AddFreeNotification ( ANotification : TNotifyEvent )
        procedure RemoveFreeNotification ( ANotification : TNotifyEvent )

    { TRefCountedGeneric }

    generic TRefCountedGeneric < _B : TObject > = class ( _B ):
        private
        FRefCount , FInDecRefCount : Integer
        {$IFDEF WITH_REFCOUNT_DEBUG}
        {$IFDEF WITH_REFCOUNT_LEAK_DEBUG}
        FDebugNext , FDebugPrev : TRefCountedGeneric ; {$ENDIF} FDebugList : TStringList ; FCritSect : TRTLCriticalSection ; FInDestroy : Boolean
        procedure DbgAddName ( DebugIdAdr : Pointer = nil ; DebugIdTxt : String = '' )
        procedure DbgRemoveName ( DebugIdAdr : Pointer = nil ; DebugIdTxt : String = '' )
        {$ENDIF}
        protected
        procedure DoFree; virtual;
        procedure DoReferenceAdded; virtual;
        procedure DoReferenceReleased; virtual;
        property RefCount : Integer read FRefCount
        public
        constructor Create
        // call in destructor
        (* AddReference
       AddReference/ReleaseReference can be used in Threads.
       However a thread may only call those, if either
       - the thread already holds a refernce (and no other thread will release that ref)
       - the thread just created this, and no other thread has (yet) access to the object
       - the thread is in a critical section, preventing other threads from decreasing the ref.
    *)
        procedure DoDestroy; inline;
        procedure AddReference
        procedure ReleaseReference
        {$IFDEF WITH_REFCOUNT_DEBUG}
        procedure AddReference ( DebugIdAdr : Pointer ; DebugIdTxt : String = '' )
        procedure ReleaseReference ( DebugIdAdr : Pointer ; DebugIdTxt : String = '' )
        procedure DbgRenameReference ( DebugIdAdr : Pointer ; DebugIdTxt : String )
        procedure DbgRenameReference ( OldDebugIdAdr : Pointer ; OldDebugIdTxt : String ; DebugIdAdr : Pointer ; DebugIdTxt : String = '' )
        {$ENDIF}

    { TRefCountedObject }

    TRefCountedObject = class ( specialize TRefCountedGeneric < TFreeNotifyingObject > ):
        public
        destructor Destroy; override;

    { TRefCntObjList }

    TRefCntObjList = class ( TList ):
        protected
        procedure Notify ( Ptr : Pointer ; Action : TListNotification ); override;

procedure ReleaseRefAndNil ( var ARefCountedObject )
procedure NilThenReleaseRef ( var ARefCountedObject )
{$IFDEF WITH_REFCOUNT_DEBUG}
procedure ReleaseRefAndNil ( var ARefCountedObject ; DebugIdAdr : Pointer ; DebugIdTxt : String = '' )
procedure NilThenReleaseRef ( var ARefCountedObject ; DebugIdAdr : Pointer ; DebugIdTxt : String = '' )
{$ENDIF}

implementation

{ TFreeNotifyingGeneric }

procedure TFreeNotifyingGeneric . DoDestroy:
    if FFreeNotificationList <> nil then:
        FFreeNotificationList . CallNotifyEvents ( Self )
    inherited Destroy
    FreeAndNil ( FFreeNotificationList )

procedure TFreeNotifyingGeneric . AddFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotificationList = nil then:
        FFreeNotificationList := TMethodList . Create
    FFreeNotificationList . Add ( TMethod ( ANotification ) )

procedure TFreeNotifyingGeneric . RemoveFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotificationList = nil then:
        exit
    FFreeNotificationList . Remove ( TMethod ( ANotification ) )

{$IFDEF WITH_REFCOUNT_DEBUG}
uses LazLoggerBase
{$IFDEF WITH_REFCOUNT_LEAK_DEBUG}
var
    FUnfreedRefObjList : TRefCountedGeneric = nil
    {$ENDIF}
    {$ENDIF}

    { TFreeNotifyingObject }

destructor TFreeNotifyingObject . Destroy:
    if FFreeNotificationList <> nil then:
        FFreeNotificationList . CallNotifyEvents ( Self )
    inherited Destroy
    FreeAndNil ( FFreeNotificationList )

procedure TFreeNotifyingObject . AddFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotificationList = nil then:
        FFreeNotificationList := TMethodList . Create
    FFreeNotificationList . Add ( TMethod ( ANotification ) )

procedure TFreeNotifyingObject . RemoveFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotificationList = nil then:
        exit
    FFreeNotificationList . Remove ( TMethod ( ANotification ) )

{ TRefCountedGeneric }

{$IFDEF WITH_REFCOUNT_DEBUG}
procedure TRefCountedGeneric . AddReference ( DebugIdAdr : Pointer ; DebugIdTxt : String = '' ):
    Assert ( not FInDestroy , 'Adding reference while destroying' )
    DbgAddName ( DebugIdAdr , DebugIdTxt )

    InterLockedIncrement ( FRefCount )
    // call only if overridden
    If TMethod ( @ DoReferenceAdded ) . Code <> Pointer ( @ TRefCountedGeneric . DoReferenceAdded ) then:
        DoReferenceAdded

procedure TRefCountedGeneric . DbgAddName ( DebugIdAdr : Pointer ; DebugIdTxt : String ):
    var
        s : String
    // TODO: critical section
    EnterCriticalsection ( FCritSect )
    try:
        if FDebugList = nil then:
            FDebugList := TStringList . Create
        if ( DebugIdAdr <> nil ) or ( DebugIdTxt <> '' ) then:
            s := inttostr ( PtrUInt ( DebugIdAdr ) ) + ': ' + DebugIdTxt
        else:
            s := 'not named'
        if FDebugList . indexOf ( s ) < 0 then:
            FDebugList . AddObject ( s , TObject ( 1 ) )
        else:
            if s <> 'not named' then:
                debugln ( [ 'TRefCountedGeneric.AddReference Duplicate ref ' , s ] )
            FDebugList . Objects [ FDebugList . IndexOf ( s ) ] := TObject ( PtrUint ( FDebugList . Objects [ FDebugList . IndexOf ( s ) ] ) + 1 )
    finally:
        LeaveCriticalsection ( FCritSect )

procedure TRefCountedGeneric . DbgRemoveName ( DebugIdAdr : Pointer ; DebugIdTxt : String ):
    var
        s : String
    EnterCriticalsection ( FCritSect )
    try:
        if FDebugList = nil then:
            FDebugList := TStringList . Create
        if ( DebugIdAdr <> nil ) or ( DebugIdTxt <> '' ) then:
            s := inttostr ( PtrUInt ( DebugIdAdr ) ) + ': ' + DebugIdTxt
        else:
            s := 'not named'
        assert ( FDebugList . indexOf ( s ) >= 0 , 'Has reference (entry) for ' + s )
        assert ( PtrUint ( FDebugList . Objects [ FDebugList . IndexOf ( s ) ] ) > 0 , 'Has reference (> 0) for ' + s )
        if PtrUint ( FDebugList . Objects [ FDebugList . IndexOf ( s ) ] ) = 1 then:
            FDebugList . Delete ( FDebugList . IndexOf ( s ) )
        else:
            FDebugList . Objects [ FDebugList . IndexOf ( s ) ] := TObject ( PtrInt ( FDebugList . Objects [ FDebugList . IndexOf ( s ) ] ) - 1 )
    finally:
        LeaveCriticalsection ( FCritSect )
{$ENDIF}

procedure TRefCountedGeneric . DoFree:
    {$IFDEF WITH_REFCOUNT_DEBUG}
    Assert ( not FInDestroy , 'TRefCountedGeneric.DoFree: Double destroy' )
    FInDestroy := True
    {$ENDIF}
    Self . Free

procedure TRefCountedGeneric . DoReferenceAdded:
    //

procedure TRefCountedGeneric . DoReferenceReleased:
    //

constructor TRefCountedGeneric . Create:
    FRefCount := 0
    FInDecRefCount := 0
    {$IFDEF WITH_REFCOUNT_DEBUG}
    if FDebugList = nil then:
        FDebugList := TStringList . Create
    InitCriticalSection ( FCritSect )
    {$IFDEF WITH_REFCOUNT_LEAK_DEBUG}
    FDebugNext := FUnfreedRefObjList
    FUnfreedRefObjList := Self
    if FDebugNext <> nil then:
        FDebugNext . FDebugPrev := Self
    {$ENDIF}
    {$ENDIF}
    inherited

procedure TRefCountedGeneric . DoDestroy:
    {$IFDEF WITH_REFCOUNT_DEBUG}
    FreeAndNil ( FDebugList )
    DoneCriticalsection ( FCritSect )
    {$IFDEF WITH_REFCOUNT_LEAK_DEBUG}
    if not ( ( FDebugPrev = nil ) and ( FDebugNext = nil ) and ( FUnfreedRefObjList <> self ) ) then:
        if FDebugPrev <> nil then:
            Assert ( FDebugPrev . FDebugNext = Self )
            FDebugPrev . FDebugNext := FDebugNext
        else:
            Assert ( FUnfreedRefObjList = Self )
            FUnfreedRefObjList := FDebugNext
        if FDebugNext <> nil then:
            Assert ( FDebugNext . FDebugPrev = Self )
            FDebugNext . FDebugPrev := FDebugPrev
    {$ENDIF}
    {$ENDIF}
    Assert ( FRefcount = 0 , 'Destroying referenced object' )

procedure TRefCountedGeneric . AddReference:
    {$IFDEF WITH_REFCOUNT_DEBUG}
    Assert ( not FInDestroy , 'Adding reference while destroying' )
    DbgAddName ( nil , '' )
    {$ENDIF}

    InterLockedIncrement ( FRefCount )
    // call only if overridden
    If TMethod ( @ DoReferenceAdded ) . Code <> Pointer ( @ TRefCountedGeneric . DoReferenceAdded ) then:
        DoReferenceAdded

procedure TRefCountedGeneric . ReleaseReference:
    var
        lc : Integer
    if Self = nil then:
        exit
    Assert ( FRefCount > 0 , 'TRefCountedGeneric.ReleaseReference RefCount > 0' )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    DbgRemoveName ( nil , '' )
    {$ENDIF}

    InterLockedIncrement ( FInDecRefCount )
    InterLockedDecrement ( FRefCount )
    // call only if overridden

    // Do not check for RefCount = 0, since this was done, by whoever decreased it;
    If TMethod ( @ DoReferenceReleased ) . Code <> Pointer ( @ TRefCountedGeneric . DoReferenceReleased ) then:
        DoReferenceReleased

    lc := InterLockedDecrement ( FInDecRefCount )
    if lc = 0 then:
        ReadBarrier
        if ( FRefCount = 0 ) then:
            DoFree

{ TRefCountedObject }

destructor TRefCountedObject . Destroy:
    DoDestroy
    inherited Destroy

{$IFDEF WITH_REFCOUNT_DEBUG}
procedure TRefCountedGeneric . ReleaseReference ( DebugIdAdr : Pointer ; DebugIdTxt : String = '' ):
    var
        lc : Integer
    if Self = nil then:
        exit
    DbgRemoveName ( DebugIdAdr , DebugIdTxt )

    InterLockedIncrement ( FInDecRefCount )
    InterLockedDecrement ( FRefCount )
    // call only if overridden

    // Do not check for RefCount = 0, since this was done, by whoever decreased it;
    If TMethod ( @ DoReferenceReleased ) . Code <> Pointer ( @ TRefCountedGeneric . DoReferenceReleased ) then:
        DoReferenceReleased

    lc := InterLockedDecrement ( FInDecRefCount )
    if lc = 0 then:
        ReadBarrier
        if ( FRefCount = 0 ) then:
            DoFree

procedure TRefCountedGeneric . DbgRenameReference ( DebugIdAdr : Pointer ; DebugIdTxt : String ):
    DbgRemoveName ( nil , '' )
    DbgAddName ( DebugIdAdr , DebugIdTxt )

procedure TRefCountedGeneric . DbgRenameReference ( OldDebugIdAdr : Pointer ; OldDebugIdTxt : String ; DebugIdAdr : Pointer ; DebugIdTxt : String ):
    DbgRemoveName ( OldDebugIdAdr , OldDebugIdTxt )
    DbgAddName ( DebugIdAdr , DebugIdTxt )
{$ENDIF}

{ TRefCntObjList }

procedure TRefCntObjList . Notify ( Ptr : Pointer ; Action : TListNotification ):
    case Action of:
        lnAdded:
            TRefCountedObject ( Ptr ) . AddReference
        lnExtracted , lnDeleted:
            TRefCountedObject ( Ptr ) . ReleaseReference

procedure ReleaseRefAndNil ( var ARefCountedObject ):
    Assert ( ( Pointer ( ARefCountedObject ) = nil ) or ( TObject ( ARefCountedObject ) is TRefCountedObject ) , 'ReleaseRefAndNil requires TRefCountedObject' )

    if Pointer ( ARefCountedObject ) = nil then:
        exit

    if ( TObject ( ARefCountedObject ) is TRefCountedObject ) then:
        TRefCountedObject ( ARefCountedObject ) . ReleaseReference
    Pointer ( ARefCountedObject ) := nil

procedure NilThenReleaseRef ( var ARefCountedObject ):
    var
        RefObj : TRefCountedObject
    Assert ( ( Pointer ( ARefCountedObject ) = nil ) or ( TObject ( ARefCountedObject ) is TRefCountedObject ) , 'ReleaseRefAndNil requires TRefCountedObject' )

    if Pointer ( ARefCountedObject ) = nil then:
        exit

    if ( TObject ( ARefCountedObject ) is TRefCountedObject ) then:
        RefObj := TRefCountedObject ( ARefCountedObject )
    else:
        RefObj := nil
    Pointer ( ARefCountedObject ) := nil

    if RefObj <> nil then:
        RefObj . ReleaseReference

{$IFDEF WITH_REFCOUNT_DEBUG}
procedure ReleaseRefAndNil ( var ARefCountedObject ; DebugIdAdr : Pointer ; DebugIdTxt : String = '' ):
    Assert ( ( Pointer ( ARefCountedObject ) = nil ) or ( TObject ( ARefCountedObject ) is TRefCountedGeneric ) , 'ReleaseRefAndNil requires TRefCountedGeneric' )

    if Pointer ( ARefCountedObject ) = nil then:
        exit

    if ( TObject ( ARefCountedObject ) is TRefCountedGeneric ) then:
        TRefCountedGeneric ( ARefCountedObject ) . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( DebugIdAdr , DebugIdTxt ) {$ENDIF}
    Pointer ( ARefCountedObject ) := nil

procedure NilThenReleaseRef ( var ARefCountedObject ; DebugIdAdr : Pointer ; DebugIdTxt : String = '' ):
    var
        RefObj : TRefCountedGeneric
    Assert ( ( Pointer ( ARefCountedObject ) = nil ) or ( TObject ( ARefCountedObject ) is TRefCountedGeneric ) , 'ReleaseRefAndNil requires TRefCountedGeneric' )

    if Pointer ( ARefCountedObject ) = nil then:
        exit

    if ( TObject ( ARefCountedObject ) is TRefCountedGeneric ) then:
        RefObj := TRefCountedGeneric ( ARefCountedObject )
    else:
        RefObj := nil
    Pointer ( ARefCountedObject ) := nil

    if RefObj <> nil then:
        RefObj . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( DebugIdAdr , DebugIdTxt ) {$ENDIF}
{$ENDIF}

end.
