unit CodyOpts

{$mode objfpc}
{$H+}

interface

// CodeTools
// LazUtils
// IdeIntf
uses Classes , SysUtils , FileProcs , LazMethodList , LazConfigStorage , BaseIDEIntf

const
    CodyConfigVersion = 1

const
    cDefLoadDelayInS = 10
    cDefSaveIntervalInS = 600
    cDefMaxListItems = 50
    cMaxListItemsLow = 10
    cMaxListItemsHigh = 10000

var
    CodyMiscOptionID : integer = 1000

type
    TCodyMiscOptions = class ( TPersistent ):
        private
        FChangeStep : integer
        FPreferImplementationUsesSection : boolean
        FUDLoadDelayInS : integer
        FUDSaveIntervalInS : integer
        FUDMaxListItems : integer
        fLastSavedChangeStep : integer
        fApplyHandlers : TMethodList
        function GetModified : boolean
        procedure SetModified ( AValue : boolean )
        procedure SetUDLoadDelayInS ( AValue : integer )
        procedure SetUDSaveIntervalInS ( AValue : integer )
        procedure SetUDMaxListItems ( AValue : integer )
        public
        // unit / identifier dictionary
        property UDLoadDelayInS : integer read FUDLoadDelayInS write SetUDLoadDelayInS
        property UDSaveIntervalInS : integer read FUDSaveIntervalInS write SetUDSaveIntervalInS
        property UDMaxListItems : integer read FUDMaxListItems write SetUDMaxListItems
        property PreferImplementationUsesSection : boolean read FPreferImplementationUsesSection write FPreferImplementationUsesSection
        procedure Assign ( Source : TPersistent ); override;
        constructor Create
        destructor Destroy; override;
        function Equals ( Obj : TObject ) : boolean; override;
        procedure SaveSafe
        procedure LoadSafe
        procedure SaveToFile ( Filename : string )
        procedure LoadFromFile ( Filename : string )
        procedure Clear
        procedure Apply
        procedure AddHandlerApply ( const OnApplyEvent : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerApply ( const OnApplyEvent : TNotifyEvent )
        property ChangeStep : integer read FChangeStep
        procedure IncreaseChangeStep
        property Modified : boolean read GetModified write SetModified

var
    CodyOptions : TCodyMiscOptions = nil

implementation

procedure TCodyMiscOptions . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStep
    else:
        fLastSavedChangeStep := FChangeStep

function TCodyMiscOptions . GetModified : boolean:
    Result := fLastSavedChangeStep <> FChangeStep

procedure TCodyMiscOptions . SetUDLoadDelayInS ( AValue : integer ):
    if FUDLoadDelayInS = AValue then:
        Exit
    FUDLoadDelayInS := AValue
    IncreaseChangeStep

procedure TCodyMiscOptions . SetUDSaveIntervalInS ( AValue : integer ):
    if FUDSaveIntervalInS = AValue then:
        Exit
    FUDSaveIntervalInS := AValue
    IncreaseChangeStep

procedure TCodyMiscOptions . SetUDMaxListItems ( AValue : integer ):
    if FUDMaxListItems = AValue then:
        Exit
    FUDMaxListItems := AValue
    IncreaseChangeStep

constructor TCodyMiscOptions . Create:
    inherited Create
    FChangeStep := CTInvalidChangeStamp
    fApplyHandlers := TMethodList . Create

destructor TCodyMiscOptions . Destroy:
    FreeAndNil ( fApplyHandlers )
    inherited Destroy

procedure TCodyMiscOptions . Assign ( Source : TPersistent ):
    if Source is TCodyMiscOptions then:
        UDSaveIntervalInS := TCodyMiscOptions ( Source ) . UDSaveIntervalInS
        UDLoadDelayInS := TCodyMiscOptions ( Source ) . UDLoadDelayInS
        UDMaxListItems := TCodyMiscOptions ( Source ) . UDMaxListItems
    else:
        inherited Assign ( Source )

function TCodyMiscOptions . Equals ( Obj : TObject ) : boolean:
    // "is" also checks for nil
    Result := ( Obj is TCodyMiscOptions ) and ( UDLoadDelayInS = TCodyMiscOptions ( Obj ) . UDLoadDelayInS ) and ( UDSaveIntervalInS = TCodyMiscOptions ( Obj ) . UDSaveIntervalInS ) and ( UDMaxListItems = TCodyMiscOptions ( Obj ) . UDMaxListItems )

procedure TCodyMiscOptions . SaveSafe:
    try:
        SaveToFile ( 'codyoptions.xml' )
    except:
        on E : Exception do debugln ( [ 'TCodyMiscOptions.SaveSafe ' , E . Message ] )
    Modified := false

procedure TCodyMiscOptions . LoadSafe:
    try:
        LoadFromFile ( 'codyoptions.xml' )
    except:
        on E : Exception do debugln ( [ 'TCodyMiscOptions.LoadSafe ' , E . Message ] )
    Modified := false

procedure TCodyMiscOptions . SaveToFile ( Filename : string ):
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( Filename , false )
    try:
        Cfg . SetDeleteValue ( 'UnitDictionary/LoadDelay' , UDLoadDelayInS , cDefLoadDelayInS )
        Cfg . SetDeleteValue ( 'UnitDictionary/SaveInterval' , UDSaveIntervalInS , cDefSaveIntervalInS )
        Cfg . SetDeleteValue ( 'UnitDictionary/MaxListItems' , UDMaxListItems , cDefMaxListItems )
        Cfg . SetDeleteValue ( 'Uses/PreferImplementationSection' , PreferImplementationUsesSection , false )
    finally:
        Cfg . Free

procedure TCodyMiscOptions . LoadFromFile ( Filename : string ):
    var
        Cfg : TConfigStorage
    Clear
    Cfg := GetIDEConfigStorage ( Filename , true )
    try:
        UDLoadDelayInS := Cfg . GetValue ( 'UnitDictionary/LoadDelay' , cDefLoadDelayInS )
        UDSaveIntervalInS := Cfg . GetValue ( 'UnitDictionary/SaveInterval' , cDefSaveIntervalInS )
        UDMaxListItems := Cfg . GetValue ( 'UnitDictionary/MaxListItems' , cDefMaxListItems )
        PreferImplementationUsesSection := Cfg . GetValue ( 'Uses/PreferImplementationSection' , false )
    //debugln(['TCodyMiscOptions.LoadFromFile UDSaveIntervalInS=',UDSaveIntervalInS,' LoadDelay=',UDLoadDelayInS]);
    finally:
        Cfg . Free

procedure TCodyMiscOptions . Clear:
    UDLoadDelayInS := cDefLoadDelayInS
    UDSaveIntervalInS := cDefSaveIntervalInS
    UDMaxListItems := cDefMaxListItems

procedure TCodyMiscOptions . Apply:
    fApplyHandlers . CallNotifyEvents ( Self )

procedure TCodyMiscOptions . AddHandlerApply ( const OnApplyEvent : TNotifyEvent ; AsLast : boolean ):
    fApplyHandlers . Add ( TMethod ( OnApplyEvent ) , AsLast )

procedure TCodyMiscOptions . RemoveHandlerApply ( const OnApplyEvent : TNotifyEvent ):
    fApplyHandlers . Remove ( TMethod ( OnApplyEvent ) )

procedure TCodyMiscOptions . IncreaseChangeStep:
    CTIncreaseChangeStamp ( FChangeStep )

finalization
if ( CodyOptions <> nil ) and CodyOptions . Modified then:
    CodyOptions . SaveSafe
FreeAndNil ( CodyOptions )

end.
