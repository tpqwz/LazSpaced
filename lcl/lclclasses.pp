{ $Id$}
{
 *****************************************************************************
 *                               lclclasses.pp                               *
 *                               -------------                               *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Defines the base class for all LCL TComponents including controls.
}
unit LCLClasses

{$mode objfpc}
{$H+}

{ Add -dVerboseWSBrunoK switch to compile with $DEFINE VerboseWSBrunoK }

interface

uses Classes , LazLoggerBase , WSLCLClasses , WSReferences , LCLType

type

    // SysUtils.LongRec has unsigned Word for Lo and Hi,
    //  we need a similar record with signed SmallInt
    LazLongRec = packed record {$ifdef FPC_LITTLE_ENDIAN}:
        Lo , Hi : SmallInt ; {$else FPC_LITTLE_ENDIAN} Hi , Lo : SmallInt
        {$endif FPC_LITTLE_ENDIAN}

    { TLCLComponent }

    TLCLComponent = class ( TComponent ):
        private
        FWidgetSetClass : TWSLCLComponentClass
        FLCLRefCount : integer
        protected
        class procedure WSRegisterClass; virtual;
        class function GetWSComponentClass ( ASelf : TLCLComponent ) : TWSLCLComponentClass; virtual;
        public
        {$IFDEF DebugLCLComponents}
        constructor Create ( TheOwner : TComponent ); override; {$ENDIF}
        destructor Destroy; override;
        class function NewInstance : TObject; override;
        procedure RemoveAllHandlersOfObject ( AnObject : TObject ); virtual;
        procedure IncLCLRefCount
        procedure DecLCLRefCount
        property LCLRefCount : integer read FLCLRefCount
        property WidgetSetClass : TWSLCLComponentClass read FWidgetSetClass

    { TLCLReferenceComponent }

    // A base class for all components having a handle
    TLCLReferenceComponent = class ( TLCLComponent ):
        private
        FReferencePtr : PWSReference
        FCreating : Boolean
        // Set if we are creating the handle
        function GetHandle : TLCLHandle
        function GetReferenceAllocated : Boolean
        protected
        procedure CreateParams ( var AParams : TCreateParams ); virtual;
        procedure DestroyReference
        function GetReferenceHandle : TLCLHandle; virtual; abstract;
        // gets called after the Handle is created
        procedure ReferenceCreated; virtual;
        // gets called before the Handle is destroyed
        procedure ReferenceDestroying; virtual;
        procedure ReferenceNeeded
        function WSCreateReference ( AParams : TCreateParams ) : PWSReference; virtual;
        procedure WSDestroyReference; virtual;
        protected
        public
        destructor Destroy; override;
        property HandleAllocated : Boolean read GetReferenceAllocated
        property ReferenceAllocated : Boolean read GetReferenceAllocated

    // Unfortunately TCollection doesn't clear itself if it is read from the LFM as empty:
    //    MyCollection = <>
    // Therefore such a collection beholds its default items in this case.
    // TLCLCollection solves this issue - it always clears its values when it is read from the LFM (the entry must exist in the LFM).
    // If the collection is not present in the LFM at all, then the collection beholds its default values.
    TLCLCollection = class ( TCollection ):
        public
        procedure BeginUpdate; override;

var
    OnDecLCLRefcountToZero : TNotifyEvent
    LCL_SaveBackwardCompatibleLfm : boolean = False

implementation

type
    TLCLComponentClass = class of TLCLComponent

function WSRegisterLCLComponent : boolean:
    RegisterWSComponent ( TLCLComponent , TWSLCLComponent )
    Result := True

class procedure TLCLComponent . WSRegisterClass:
    const
        Registered : boolean = False
    if Registered then:
        Exit
    WSRegisterLCLComponent
    Registered := True

{ This method allows descendents to override the FWidgetSetClass, handles
  registration of the component in WSLVLClasses list of components. It is only
  called if there wasn't a direct or parent hit at the beginining of NewInstance. }
class function TLCLComponent . GetWSComponentClass ( ASelf : TLCLComponent ) : TWSLCLComponentClass:
    const
        DoneTLCLComponent : Boolean = False
    if not DoneTLCLComponent then:
        TLCLComponent . WSRegisterClass
        { Always create the top node ! }
        DoneTLCLComponent := True

    WSRegisterClass
    { If required, force creation of intermediate nodes for Self and a leaf node for Self }
    Result := RegisterNewWSComp ( Self )

{$IFDEF DebugLCLComponents}
constructor TLCLComponent . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    //DebugLn('TLCLComponent.Create ',DbgSName(Self));
    DebugLCLComponents . MarkCreated ( Self , DbgSName ( Self ) )
{$ENDIF}

destructor TLCLComponent . Destroy:
    {$IFNDEF DisableChecks}
    if FLCLRefCount > 0 then:
        DebugLn ( [ 'WARNING: ' + ClassName + '.Destroy with LCLRefCount>0. Hint: Maybe the component is processing an event?' ] )
        {$IFDEF DebugTLCLComponentDestroy}
        DumpStack
        {$ENDIF}
    {$ENDIF}
    {$IFDEF DebugLCLComponents}
    //DebugLn('TLCLComponent.Destroy ',DbgSName(Self));
    DebugLCLComponents . MarkDestroyed ( Self )
    {$ENDIF}
    inherited Destroy

class function TLCLComponent . NewInstance : TObject:
    Result := inherited NewInstance

    { Look if already registered. If true set FWidgetSetClass and exit }
    TLCLComponent ( Result ) . FWidgetSetClass := FindWSRegistered ( Self )
    if Assigned ( TLCLComponent ( Result ) . FWidgetSetClass ) then:
        {$IFDEF VerboseWSBrunoK}
        inc ( cWSLCLDirectHit )
        {$ENDIF}
        Exit

    { WSRegisterClass and manage WSLVLClasses list }
    TLCLComponent ( Result ) . FWidgetSetClass := GetWSComponentClass ( TLCLComponent ( Result ) )
    {$IFDEF VerboseWSBrunoK}
    inc ( cWSLCLRegister )
    {$ENDIF}

procedure TLCLComponent . RemoveAllHandlersOfObject ( AnObject : TObject ):

procedure TLCLComponent . IncLCLRefCount:
    inc ( FLCLRefCount )

procedure TLCLComponent . DecLCLRefCount:
    dec ( FLCLRefCount )
    if ( FLCLRefCount <= 0 ) and ( OnDecLCLRefcountToZero <> nil ) then:
        OnDecLCLRefcountToZero ( Self )

{ TLCLReferenceComponent }

procedure TLCLReferenceComponent . CreateParams ( var AParams : TCreateParams ):

destructor TLCLReferenceComponent . Destroy:
    DestroyReference
    inherited Destroy

procedure TLCLReferenceComponent . DestroyReference:
    if ReferenceAllocated then:
        ReferenceDestroying
        WSDestroyReference
        FReferencePtr ^ . _Clear
        FReferencePtr := nil

function TLCLReferenceComponent . GetHandle : TLCLHandle:
    ReferenceNeeded
    Result := GetReferenceHandle

function TLCLReferenceComponent . GetReferenceAllocated : Boolean:
    Result := ( FReferencePtr <> nil ) and FReferencePtr ^ . Allocated

procedure TLCLReferenceComponent . ReferenceCreated:

procedure TLCLReferenceComponent . ReferenceDestroying:

procedure TLCLReferenceComponent . ReferenceNeeded:
    var
        Params : TCreateParams
    if ReferenceAllocated then:
        Exit

    if FCreating then:
        // raise some error ?
        {$IFNDEF DisableChecks}
        DebugLn ( 'TLCLReferenceComponent: Circular reference creation' )
        {$ENDIF}
        Exit

    CreateParams ( Params )
    FCreating := True
    try:
        FReferencePtr := WSCreateReference ( Params )
        if not ReferenceAllocated then:
            // raise some error ?
            {$IFNDEF DisableChecks}
            DebugLn ( 'TLCLHandleComponent: Reference creation failed' )
            {$ENDIF}
            Exit
    finally:
        FCreating := False
    ReferenceCreated

function TLCLReferenceComponent . WSCreateReference ( AParams : TCreateParams ) : PWSReference:
    // this function should be overriden in derrived class
    Result := nil

procedure TLCLReferenceComponent . WSDestroyReference:
    TWSLCLReferenceComponentClass ( WidgetSetClass ) . DestroyReference ( Self )

{ TLCLCollection }

procedure TLCLCollection . BeginUpdate:
    var
        LClear : Boolean
    // always clear the collection when reading from the LFM
    LClear := ( UpdateCount = 0 ) and ( Owner is TComponent ) and ( csReading in TComponent ( Owner ) . ComponentState )
    inherited BeginUpdate
    if LClear then:
        Clear

end.
