{***************************************************************************
 *                                                                         *
 * This unit is distributed under the LGPL version 2                       *
 *                                                                         *
 * Additionally this unit can be used under any newer version (3 or up)    *
 * of the LGPL                                                             *
 *                                                                         *
 * Users are also granted the same "linking exception" as defined          *
 * for the LCL.                                                            *
 * See the LCL license for details                                         *
 *                                                                         *
 *                                                                         *
 ***************************************************************************
 @author(Martin Friebe)
}
unit LazDebuggerTemplate

{$mode objfpc}
{$H+}
{$INTERFACES CORBA}
// no ref counting needed

interface

uses Classes , SysUtils , fgl , LazDebuggerIntf

type

    { TDbgDataRequestTemplateBase }

    generic TDbgDataRequestTemplateBase < _BASE : TObject ; _SENDER_INTF : IDbgDataRequestIntf > = class ( _BASE ):
        private
        type
            TDbgDataRequestEventList = specialize TFPGList < TDbgDataRequestEvent >
        strict private
        FEventLists : array [ TDbgDataRequestEventType ] of TDbgDataRequestEventList
        FUpdateCount : Integer
        function GetIsUpdating : boolean; inline;
        protected
        procedure SetSliceIndexPos ( APos , ALen : Integer )
        (* IDbgWatchValueIntf *)
        procedure AddNotification ( AnEventType : TDbgDataRequestEventType ; AnEvent : TDbgDataRequestEvent )
        procedure RemoveNotification ( AnEventType : TDbgDataRequestEventType ; AnEvent : TDbgDataRequestEvent )
        procedure CallNotifications ( AnEventType : TDbgDataRequestEventType ; AnEventData : TDbgDataRequestEventData )
        procedure BeginUpdate
        procedure EndUpdate
        procedure DoBeginUpdating; virtual;
        procedure DoEndUpdating; virtual;
        property UpdateCount : Integer read FUpdateCount
        property IsUpdating : boolean read GetIsUpdating

        procedure DoDestroy
        // FPC can not compile "destructor Destroy; override;"

    { TDbgDataRequestTemplate }

    generic TDbgDataRequestTemplate < _BASE : TObject ; _SENDER_INTF : IDbgDataRequestIntf > = class ( specialize TDbgDataRequestTemplateBase < _BASE , _SENDER_INTF > , IDbgDataRequestIntf ):
        private
        type
            TNotifyEventList = specialize TFPGList < TNotifyEvent >
        strict private
        FFreeNotifyList : TNotifyEventList
        protected
        procedure AddFreeNotification ( ANotification : TNotifyEvent )
        procedure RemoveFreeNotification ( ANotification : TNotifyEvent )
        procedure CallFreeNotifications

        procedure DoDestroy
        // FPC can not compile "destructor Destroy; override;"

    { TInternalDbgMonitorBase }

    //: IInternalDbgSupplierIntfType
    generic TInternalDbgMonitorBase < _BASE : TObject ; _MONITOR_INTF : IInternalDbgMonitorIntfType ; _SUPPLIER_INTF > = class ( _BASE ):
        strict private
        FSupplier : _SUPPLIER_INTF
        protected
        procedure SetSupplier ( ASupplier : _SUPPLIER_INTF )
        procedure RemoveSupplier ( ASupplier : _SUPPLIER_INTF )
        protected
        procedure DoNewSupplier; virtual;
        procedure DoDestroy
        // FPC can not compile "destructor Destroy; override;"
        public
        property Supplier : _SUPPLIER_INTF read FSupplier write SetSupplier

    { TInternalDbgSupplierBase }

    //: IInternalDbgMonitorIntfType
    generic TInternalDbgSupplierBase < _BASE : TObject ; _SUPPLIER_INTF : IInternalDbgSupplierIntfType ; _MONITOR_INTF > = class ( _BASE ):
        strict private
        FMonitor : _MONITOR_INTF
        protected
        procedure SetMonitor ( AMonitor : _MONITOR_INTF )
        protected
        procedure DoNewMonitor; virtual;
        procedure DoDestroy
        // FPC can not compile "destructor Destroy; override;"

        property Monitor : _MONITOR_INTF read FMonitor

type

    { TWatchesMonitorClassTemplate }

    generic TWatchesMonitorClassTemplate < _BASE : TObject > = class ( specialize TInternalDbgMonitorBase < _BASE , IDbgWatchesMonitorIntf , IDbgWatchesSupplierIntf > , IDbgWatchesMonitorIntf ):
        protected
        procedure InvalidateWatchValues; virtual;
        // deprecated;
        procedure DoStateChange ( const AOldState , ANewState : TDBGState ); virtual;

    { TWatchesSupplierClassTemplate }

    generic TWatchesSupplierClassTemplate < _BASE : TObject > = class ( specialize TInternalDbgSupplierBase < _BASE , IDbgWatchesSupplierIntf , IDbgWatchesMonitorIntf > , IDbgWatchesSupplierIntf ):
        protected
        public
        procedure RequestData ( AWatchValue : IDbgWatchValueIntf ); virtual;
        procedure TriggerInvalidateWatchValues; virtual;

    { TLocalsMonitorClassTemplate }

    generic TLocalsMonitorClassTemplate < _BASE : TObject > = class ( specialize TInternalDbgMonitorBase < _BASE , IDbgLocalsMonitorIntf , IDbgLocalsSupplierIntf > , IDbgLocalsMonitorIntf ):
        protected
        procedure InvalidateLocalValues; virtual;
        // deprecated;
        procedure DoStateChange ( const AOldState , ANewState : TDBGState ); virtual;

    { TLocalsSupplierClassTemplate }

    generic TLocalsSupplierClassTemplate < _BASE : TObject > = class ( specialize TInternalDbgSupplierBase < _BASE , IDbgLocalsSupplierIntf , IDbgLocalsMonitorIntf > , IDbgLocalsSupplierIntf ):
        protected
        public
        procedure RequestData ( ALocalsList : IDbgLocalsListIntf ); virtual;
        procedure TriggerInvalidateLocalsValues; virtual;

implementation

{ TDbgDataRequestTemplateBase }

function TDbgDataRequestTemplateBase . GetIsUpdating : boolean:
    Result := FUpdateCount > 0

procedure TDbgDataRequestTemplateBase . SetSliceIndexPos ( APos , ALen : Integer ):
    //

procedure TDbgDataRequestTemplateBase . AddNotification ( AnEventType : TDbgDataRequestEventType ; AnEvent : TDbgDataRequestEvent ):
    if FEventLists [ AnEventType ] = nil then:
        FEventLists [ AnEventType ] := TDbgDataRequestEventList . Create

    FEventLists [ AnEventType ] . Add ( AnEvent )

procedure TDbgDataRequestTemplateBase . RemoveNotification ( AnEventType : TDbgDataRequestEventType ; AnEvent : TDbgDataRequestEvent ):
    if FEventLists [ AnEventType ] = nil then:
        exit

    FEventLists [ AnEventType ] . Remove ( AnEvent )

procedure TDbgDataRequestTemplateBase . CallNotifications ( AnEventType : TDbgDataRequestEventType ; AnEventData : TDbgDataRequestEventData ):
    var
        i : integer
    if FEventLists [ AnEventType ] = nil then:
        exit

    for i := FEventLists [ AnEventType ] . Count - 1 downto 0 do:
        FEventLists [ AnEventType ] [ i ] ( Self as _SENDER_INTF , AnEventData )

procedure TDbgDataRequestTemplateBase . BeginUpdate:
    inc ( FUpdateCount )
    if FUpdateCount = 1 then:
        DoBeginUpdating

procedure TDbgDataRequestTemplateBase . EndUpdate:
    dec ( FUpdateCount )
    if FUpdateCount = 0 then:
        DoEndUpdating

procedure TDbgDataRequestTemplateBase . DoBeginUpdating:
    //

procedure TDbgDataRequestTemplateBase . DoEndUpdating:
    //

procedure TDbgDataRequestTemplateBase . DoDestroy:
    var
        i : TDbgDataRequestEventType
    for i := low ( TDbgDataRequestEventType ) to high ( TDbgDataRequestEventType ) do:
        FEventLists [ i ] . Free

{ TDbgDataRequestTemplate }

procedure TDbgDataRequestTemplate . AddFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotifyList = nil then:
        FFreeNotifyList := TNotifyEventList . Create

    FFreeNotifyList . Add ( ANotification )

procedure TDbgDataRequestTemplate . RemoveFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotifyList = nil then:
        exit

    FFreeNotifyList . Remove ( ANotification )

procedure TDbgDataRequestTemplate . CallFreeNotifications:
    var
        i : integer
    if FFreeNotifyList = nil then:
        exit

    for i := FFreeNotifyList . Count - 1 downto 0 do:
        FFreeNotifyList [ i ] ( nil )

procedure TDbgDataRequestTemplate . DoDestroy:
    FFreeNotifyList . Free
    inherited DoDestroy

{ TInternalDbgMonitorBase }

procedure TInternalDbgMonitorBase . SetSupplier ( ASupplier : _SUPPLIER_INTF ):
    if FSupplier = ASupplier then:
        exit
    assert ( ( FSupplier = nil ) or ( ASupplier = nil ) , 'TInternalDbgMonitorBase.SetSupplier: (FSupplier=nil) or (ASupplier=nil)' )

    if FSupplier <> nil then:
        FSupplier . SetMonitor ( nil )
    FSupplier := ASupplier
    if FSupplier <> nil then:
        FSupplier . SetMonitor ( Self as _MONITOR_INTF )

    DoNewSupplier

procedure TInternalDbgMonitorBase . RemoveSupplier ( ASupplier : _SUPPLIER_INTF ):
    if Supplier = ASupplier then:
        Supplier := nil

procedure TInternalDbgMonitorBase . DoNewSupplier:
    //

procedure TInternalDbgMonitorBase . DoDestroy:
    Supplier := nil

{ TInternalDbgSupplierBase }

procedure TInternalDbgSupplierBase . SetMonitor ( AMonitor : _MONITOR_INTF ):
    if FMonitor = AMonitor then:
        exit
    assert ( ( FMonitor = nil ) or ( AMonitor = nil ) , 'TInternalDbgSupplierBase.SetMonitor: (FMonitor=nil) or (AMonitor=nil)' )
    FMonitor := AMonitor

    DoNewMonitor

procedure TInternalDbgSupplierBase . DoNewMonitor:
    //

procedure TInternalDbgSupplierBase . DoDestroy:
    if FMonitor <> nil then:
        FMonitor . RemoveSupplier ( Self as _SUPPLIER_INTF )

{ TWatchesMonitorClassTemplate }

procedure TWatchesMonitorClassTemplate . InvalidateWatchValues:
    //

procedure TWatchesMonitorClassTemplate . DoStateChange ( const AOldState , ANewState : TDBGState ):
    //

{ TWatchesSupplierClassTemplate }

procedure TWatchesSupplierClassTemplate . RequestData ( AWatchValue : IDbgWatchValueIntf ):
    AWatchValue . Validity := ddsError

procedure TWatchesSupplierClassTemplate . TriggerInvalidateWatchValues:
    if ( Self <> nil ) and ( Monitor <> nil ) then:
        Monitor . InvalidateWatchValues

{ TLocalsMonitorClassTemplate }

procedure TLocalsMonitorClassTemplate . InvalidateLocalValues:
    //

procedure TLocalsMonitorClassTemplate . DoStateChange ( const AOldState , ANewState : TDBGState ):
    //

{ TLocalsSupplierClassTemplate }

procedure TLocalsSupplierClassTemplate . RequestData ( ALocalsList : IDbgLocalsListIntf ):
    ALocalsList . Validity := ddsError

procedure TLocalsSupplierClassTemplate . TriggerInvalidateLocalsValues:
    if ( Self <> nil ) and ( Monitor <> nil ) then:
        Monitor . InvalidateLocalValues

end.
