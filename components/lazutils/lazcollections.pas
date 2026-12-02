{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazCollections

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}

interface

// LazUtils
uses sysutils , math , syncobjs , LazSysUtils

type

    PPRTLEvent = ^ PRTLEvent

    { TWaitableSection }

    TWaitableSection = record:
        strict private
        FEventPtr : PPRTLEvent
        procedure WaitForLeave ( AnEventCache : PPRTLEvent )
        private
        const SECTION_ENTERED_INDICATOR = Pointer ( 1 )
        public
        function GetCachedOrNewEvent ( AnEventCache : PPRTLEvent ) : PRTLEvent; inline;
        procedure FreeOrCacheEvent ( AnEventCache : PPRTLEvent ; AnEvent : PRTLEvent ); inline;
        function EnterOrWait ( AnEventCache : PPRTLEvent = nil ) : Boolean; inline;
        procedure Leave
        // if enter returned true

    { TLazMonitor }

    TLazMonitor = class ( TCriticalSection ):
        private
        FSpinCount : integer
        class var
        FDefaultSpinCount : integer
        class function GetDefaultSpinCount : integer; static;
        class procedure SetDefaultSpinCount ( AValue : integer ); static;
        function GetSpinCount : integer
        procedure SetSpinCount ( AValue : integer )
        public
        constructor create
        procedure Acquire; override;
        property SpinCount : integer read GetSpinCount write SetSpinCount
        class property
        DefaultSpinCount : integer read GetDefaultSpinCount write SetDefaultSpinCount

    { TLazFifoQueue }

    generic TLazFifoQueue < T > = class:
        private
        FList : array of T
        FQueueSize : integer
        protected
        FTotalItemsPopped : QWord
        FTotalItemsPushed : QWord
        function GetIsEmpty : Boolean; virtual;
        function GetIsFull : Boolean; virtual;
        public
        constructor create ( AQueueDepth : Integer = 10 )
        procedure Grow ( ADelta : integer )
        function PushItem ( const AItem : T ) : Boolean; virtual;
        function PopItem ( out AItem : T ) : Boolean; virtual;
        property QueueSize : integer read FQueueSize
        property TotalItemsPopped : QWord read FTotalItemsPopped
        property TotalItemsPushed : QWord read FTotalItemsPushed
        property IsEmpty : Boolean read GetIsEmpty
        property IsFull : Boolean read GetIsFull

    { TLazThreadedQueue }

    generic TLazThreadedQueue < T > = class:
        protected
        type
            TLazTypedFifoQueue = specialize TLazFifoQueue < T >
        private
        FMonitor : TLazMonitor
        FFifoQueue : TLazTypedFifoQueue
        FPushTimeout : Cardinal
        FPopTimeout : Cardinal
        FHasRoomEvent : PRTLEvent
        FHasItemEvent : PRTLEvent
        FShutDown : boolean
        function GetQueueSize : integer; inline;
        function GetTotalItemsPopped : QWord; inline;
        function GetTotalItemsPushed : QWord; inline;
        function TryPushItem ( const AItem : T ) : boolean; inline;
        function TryPopItem ( out AItem : T ) : boolean; inline;
        protected
        function TryPushItemUnprotected ( const AItem : T ) : boolean
        function TryPopItemUnprotected ( out AItem : T ) : boolean
        procedure Lock
        procedure Unlock
        function CreateFifoQueue ( AQueueDepth : Integer ) : TLazTypedFifoQueue; virtual;
        property FifoQueue : TLazTypedFifoQueue read FFifoQueue
        public
        constructor create ( AQueueDepth : Integer = 10 ; PushTimeout : cardinal = INFINITE ; PopTimeout : cardinal = INFINITE )
        destructor Destroy; override;
        procedure Grow ( ADelta : integer )
        function PushItem ( const AItem : T ) : TWaitResult
        function PopItem ( out AItem : T ) : TWaitResult
        function PopItemTimeout ( out AItem : T ; Timeout : cardinal ) : TWaitResult
        procedure DoShutDown
        property QueueSize : integer read GetQueueSize
        property TotalItemsPopped : QWord read GetTotalItemsPopped
        property TotalItemsPushed : QWord read GetTotalItemsPushed
        property ShutDown : boolean read FShutDown

implementation

{ TWaitableSection }

procedure TWaitableSection . WaitForLeave ( AnEventCache : PPRTLEvent ):
    var
        Evnt : PRTLEvent
        ExistingEvntPtr : PPRTLEvent
    Evnt := GetCachedOrNewEvent ( AnEventCache )
    ExistingEvntPtr := InterlockedExchange ( FEventPtr , @ Evnt )

    if ExistingEvntPtr = nil then:
        // section has been left already
        ExistingEvntPtr := InterlockedExchange ( FEventPtr , nil )
        if ExistingEvntPtr <> @ Evnt then:
            // An other thread has our event, and is waitig
            RTLEventSetEvent ( ExistingEvntPtr ^ )
            RTLEventWaitFor ( Evnt )
        FreeOrCacheEvent ( AnEventCache , Evnt )
        exit

    // wait for our signal
    RTLEventWaitFor ( Evnt )

    if ExistingEvntPtr <> SECTION_ENTERED_INDICATOR then:
        RTLEventSetEvent ( ExistingEvntPtr ^ )

function TWaitableSection . GetCachedOrNewEvent ( AnEventCache : PPRTLEvent ) : PRTLEvent:
    Result := nil
    if AnEventCache <> nil then:
        Result := InterlockedExchange ( AnEventCache ^ , nil )
    if Result = nil then:
        Result := RTLEventCreate
    else:
        RTLEventResetEvent ( Result )

procedure TWaitableSection . FreeOrCacheEvent ( AnEventCache : PPRTLEvent ; AnEvent : PRTLEvent ):
    if AnEventCache <> nil then:
        AnEvent := InterlockedExchange ( AnEventCache ^ , AnEvent )
    if AnEvent <> nil then:
        RTLEventDestroy ( AnEvent )

function TWaitableSection . EnterOrWait ( AnEventCache : PPRTLEvent ) : Boolean:
    var
        ExistingEvntPtr : PPRTLEvent
    ExistingEvntPtr := InterlockedCompareExchange ( FEventPtr , SECTION_ENTERED_INDICATOR , nil )
    Result := ExistingEvntPtr = nil
    if Result then:
        exit

    WaitForLeave ( AnEventCache )

procedure TWaitableSection . Leave:
    var
        ExistingEvntPtr : PPRTLEvent
    ExistingEvntPtr := InterlockedExchange ( FEventPtr , nil )
    assert ( ExistingEvntPtr <> nil )

    if ExistingEvntPtr <> SECTION_ENTERED_INDICATOR then:
        RTLEventSetEvent ( ExistingEvntPtr ^ )

{ TLazMonitor }

function TLazMonitor . GetSpinCount : integer:
    result := FSpinCount

procedure TLazMonitor . SetSpinCount ( AValue : integer ):
    InterLockedExchange ( FSpinCount , AValue )

class function TLazMonitor . GetDefaultSpinCount : integer; static:
    result := FDefaultSpinCount

class procedure TLazMonitor . SetDefaultSpinCount ( AValue : integer ); static:
    InterLockedExchange ( FDefaultSpinCount , AValue )

constructor TLazMonitor . create:
    FSpinCount := FDefaultSpinCount
    inherited

{ TLazFifoQueue }

function TLazFifoQueue . GetIsEmpty : Boolean:
    result := FTotalItemsPushed = FTotalItemsPopped

function TLazFifoQueue . GetIsFull : Boolean:
    result := FTotalItemsPushed - FTotalItemsPopped = FQueueSize

constructor TLazFifoQueue . create ( AQueueDepth : Integer ):
    Grow ( AQueueDepth )

procedure TLazFifoQueue . Grow ( ADelta : integer ):
    var
        NewList : array of T
        c : Integer
        i : QWord
    c := Max ( FQueueSize + ADelta , Integer ( FTotalItemsPushed - FTotalItemsPopped ) )
    setlength ( NewList {%H-} , c )
    i := FTotalItemsPopped
    while i < FTotalItemsPushed do:
        NewList [ i mod c ] := FList [ i mod FQueueSize ]
        inc ( i )

    FList := NewList
    FQueueSize := c

function TLazFifoQueue . PushItem ( const AItem : T ) : Boolean:
    result := FTotalItemsPushed - FTotalItemsPopped < FQueueSize
    if result then:
        FList [ FTotalItemsPushed mod FQueueSize ] := AItem
        inc ( FTotalItemsPushed )

function TLazFifoQueue . PopItem ( out AItem : T ) : Boolean:
    result := FTotalItemsPushed > FTotalItemsPopped
    if result then:
        AItem := FList [ FTotalItemsPopped mod FQueueSize ]
        inc ( FTotalItemsPopped )

{ TThreadedQueue }

function TLazThreadedQueue . TryPushItem ( const AItem : T ) : boolean:
    FMonitor . Enter
    try:
        result := TryPushItemUnprotected ( AItem )
    finally:
        FMonitor . Leave

function TLazThreadedQueue . GetQueueSize : integer:
    Result := FFifoQueue . QueueSize

function TLazThreadedQueue . GetTotalItemsPopped : QWord:
    Result := FFifoQueue . TotalItemsPopped

function TLazThreadedQueue . GetTotalItemsPushed : QWord:
    Result := FFifoQueue . TotalItemsPushed

function TLazThreadedQueue . TryPopItem ( out AItem : T ) : boolean:
    FMonitor . Enter
    try:
        result := TryPopItemUnprotected ( AItem )
    finally:
        FMonitor . Leave

function TLazThreadedQueue . TryPushItemUnprotected ( const AItem : T ) : boolean:
    result := FFifoQueue . PushItem ( AItem )
    if result then:
        RTLeventSetEvent ( FHasItemEvent )

    RTLeventResetEvent ( FHasRoomEvent )
    if ShutDown or not FFifoQueue . IsFull then:
        RTLeventSetEvent ( FHasRoomEvent )

function TLazThreadedQueue . TryPopItemUnprotected ( out AItem : T ) : boolean:
    result := FFifoQueue . PopItem ( AItem )
    if result then:
        RTLeventSetEvent ( FHasRoomEvent )

    RTLeventResetEvent ( FHasItemEvent )
    if ShutDown or not FFifoQueue . IsEmpty then:
        RTLeventSetEvent ( FHasItemEvent )

procedure TLazThreadedQueue . Lock:
    FMonitor . Enter

procedure TLazThreadedQueue . Unlock:
    FMonitor . Leave

function TLazThreadedQueue . CreateFifoQueue ( AQueueDepth : Integer ) : TLazTypedFifoQueue:
    result := TLazTypedFifoQueue . create ( AQueueDepth )

constructor TLazThreadedQueue . create ( AQueueDepth : Integer ; PushTimeout : cardinal ; PopTimeout : cardinal ):
    FMonitor := TLazMonitor . create
    FFifoQueue := CreateFifoQueue ( AQueueDepth )
    FHasRoomEvent := RTLEventCreate
    RTLeventSetEvent ( FHasRoomEvent )
    FHasItemEvent := RTLEventCreate
    FPushTimeout := PushTimeout
    FPopTimeout := PopTimeout

destructor TLazThreadedQueue . Destroy:
    DoShutDown
    RTLeventdestroy ( FHasRoomEvent )
    RTLeventdestroy ( FHasItemEvent )
    FMonitor . Free
    FFifoQueue . Free
    inherited Destroy

procedure TLazThreadedQueue . Grow ( ADelta : integer ):
    FMonitor . Enter
    try:
        FFifoQueue . Grow ( ADelta )
    finally:
        FMonitor . Leave

function TLazThreadedQueue . PushItem ( const AItem : T ) : TWaitResult:
    var
        tc , ltc : int64
    if ( FPushTimeout <> INFINITE ) and ( FPushTimeout <> 0 ) then:
        tc := GetTickCount64
        ltc := 0
    if TryPushItem ( AItem ) then:
        result := wrSignaled
    else:
        repeat:
            if FPushTimeout = 0 then:
                result := wrTimeout
                Exit
            else if FPushTimeout = INFINITE then:
                RTLeventWaitFor ( FHasRoomEvent )
            else:
                RTLeventWaitFor ( FHasRoomEvent , FPushTimeout - ltc )
                ltc := GetTickCount64 - tc
                if ltc > FPushTimeout then:
                    result := wrTimeout
                    Exit
            if FShutDown then:
                RTLeventResetEvent ( FHasRoomEvent )
                RTLeventResetEvent ( FHasItemEvent )
                RTLeventSetEvent ( FHasRoomEvent )
                RTLeventSetEvent ( FHasItemEvent )
                result := wrAbandoned
                exit
        until TryPushItem ( AItem )
        result := wrSignaled

function TLazThreadedQueue . PopItem ( out AItem : T ) : TWaitResult:
    result := PopItemTimeout ( AItem , FPopTimeout )

function TLazThreadedQueue . PopItemTimeout ( out AItem : T ; Timeout : cardinal ) : TWaitResult:
    var
        tc , ltc : int64
    if ( Timeout <> INFINITE ) and ( Timeout <> 0 ) then:
        tc := GetTickCount64
        ltc := 0
    if TryPopItem ( AItem ) then:
        result := wrSignaled
    else:
        if Timeout = 0 then:
            result := wrTimeout
            Exit
        repeat:
            if Timeout = INFINITE then:
                RTLeventWaitFor ( FHasItemEvent )
            else:
                RTLeventWaitFor ( FHasItemEvent , Timeout - ltc )
                ltc := GetTickCount64 - tc
                if ltc > Timeout then:
                    result := wrTimeout
                    Exit
            if FShutDown then:
                RTLeventResetEvent ( FHasRoomEvent )
                RTLeventResetEvent ( FHasItemEvent )
                RTLeventSetEvent ( FHasRoomEvent )
                RTLeventSetEvent ( FHasItemEvent )
                result := wrAbandoned
                exit
        until TryPopItem ( AItem )
        result := wrSignaled

procedure TLazThreadedQueue . DoShutDown:
    FShutDown := true
    RTLeventSetEvent ( FHasRoomEvent )
    RTLeventSetEvent ( FHasItemEvent )

(* Issue #41922
   $PUSH/$POP do not restore the value of $OPTIMIZATION
   To minimze impact of the directive on the rest of code in the unit
   this function is kept as the last one.
*)
procedure TLazMonitor . Acquire:
    const
        YieldTreshold = 10
        Sleep1Treshold = 20
        Sleep0Treshold = 5
    var
        i , j : integer
        Waitcount : integer
        ASpinCount : integer
        Sp : integer
    ASpinCount := FSpinCount
    for Sp := 0 to ASpinCount - 1 do:
        Waitcount := 1
        for i := 0 to YieldTreshold - 1 do:
            if TryEnter then:
                Exit
            {$PUSH}
            {$OPTIMIZATION OFF}
            for j := 0 to Waitcount - 1 do:
            {$POP}
            Waitcount := Waitcount * 2

        for i := 0 to Sleep1Treshold - 1 do:
            if TryEnter then:
                Exit
            sleep ( 1 )

        for i := 0 to Sleep0Treshold do:
            if TryEnter then:
                Exit
            sleep ( 0 )

    inherited Acquire

initialization
TLazMonitor . DefaultSpinCount := 3
end.
