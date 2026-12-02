unit IdeDebuggerPlugInIntf
{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Abstract:
   Interface for the package IdeDebugger

 The package defines common base interfaces for extensions to the IdeDebugger.

 Each extension has its own sub-classes.

 Any Plugin to the IDE-Debugger is represented by

 - a sub class of TLazDbgIdePlugInRegistryEntry.
   This class is not for instantiation. It just registers Name, ID and a
   method to return one or more interfaces to the plugin

 - an interface derived from ILazDbgIdePlugIn
   This provides all the functionality of the Plugin.
   Each extension has its own base-class derived from this, with methods specific
   to the extension.

 - Additional/optional interfaces for specific tasks
   Those can be retrieved via
     ILazDbgIdePlugIn.GetInterface(...)

   - ILazDbgIdePlugInConfiguration
   - ILazDbgIdePlugInXmlConfiguration
     Providing the ability to change configuration for the plugin

}

{$mode objfpc}
{$H+}
{$INTERFACES CORBA}
{$ModeSwitch typehelpers}

interface

uses Classes , SysUtils , fgl , Laz2_XMLCfg , LazMethodList , Forms

type

    TNullableBool = ( nbUnknown , nbTrue , nbFalse )
    TFrameClass = class of TFrame
    TLazDbgIdePlugInRegistryEntry = class
    TLazDbgIdePlugInRegistryEntryClass = class of TLazDbgIdePlugInRegistryEntry

    (* ILazDbgIdePlugIn
     An instance of the plugin.
     Depending on the extension, each registered TLazDbgIdePlugInRegistryEntry may
     have exactly one such instance.
     Or it can have zero, one or more, which may be either pre-set, or created by
     the user.
     Each instance is gotten by calling TLazDbgIdePlugInRegistryEntry.CreateIdePlugin
     and then applying the relevant settings.
  *)

    ILazDbgIdePlugIn = interface:
        (* GetDisplayName: The name of the instance. If there is only one
       instance per registration entry, then this may be the same as
       TLazDbgIdePlugInRegistryEntry.GetDisplayName
    *)
        [ '{CEE39919-9F31-49DC-B1B8-10ED2C31126A}' ] function GetDisplayName : String
        (* Free
       Release the instance *)
        procedure Free
        function GetRegistryEntry : TLazDbgIdePlugInRegistryEntryClass
        (* GetInterface
       Get optional interfaces *)
        function GetInterface ( const iidstr : shortstring ; out obj ) : boolean
        // provided by TObject

    TLazDbgIdePlugInRegistryEntry = class abstract:
        public
        class function CreateIdePlugIn : ILazDbgIdePlugIn; virtual; abstract;
        class function GetPlugInId : String; virtual; abstract;
        class function GetDisplayName : String; virtual; abstract;

    { TLazDbgIdePlugInRegistry }

    TLazDbgIdePlugInRegistry = class:
        protected
        function GetIdePlugin ( AnIndex : integer ) : TLazDbgIdePlugInRegistryEntryClass; virtual; abstract;
        function GetIdePluginById ( const AnId : String ) : TLazDbgIdePlugInRegistryEntryClass; virtual; abstract;
        public
        function IndexOfPlugInId ( const AnId : String ) : Integer; virtual; abstract;
        function Count : integer; virtual; abstract;
        property IdePlugin [ AnIndex : integer ] : TLazDbgIdePlugInRegistryEntryClass read GetIdePlugin
        default
        property IdePluginById [ AnId : string ] : TLazDbgIdePlugInRegistryEntryClass read GetIdePluginById

    (* *****
   *
   * Generics
   *
   ***** *)

    { TGenLazDbgIdePlugIn }

    generic TGenLazDbgIdePlugIn < BASE : class ; REG_ENTRY : TLazDbgIdePlugInRegistryEntry > = class ( BASE ):
        private
        type
            REG_ENTRY_C = class of REG_ENTRY
        protected
        function GetDisplayName : String; virtual;
        function GetRegistryEntry : TLazDbgIdePlugInRegistryEntryClass; virtual;

    { TGenLazDbgIdeConsoleWindowPlugInRegistry }

    generic TGenLazDbgIdeConsoleWindowPlugInRegistry < ENTRY_C : TLazDbgIdePlugInRegistryEntry > = class ( TLazDbgIdePlugInRegistry ):
        protected
        type
            TRegistrationEntryClass = class of ENTRY_C
        private
        type
            TEntryList = specialize TFPGList < TRegistrationEntryClass >
        public
        type
            TNotificationReason = ( nrAdded , nrRemoved )
        private
        FEntries : TEntryList
        FRegistrationErrors : String
        FNotifications : array [ TNotificationReason ] of TMethodList
        protected
        procedure AddRegistrationError ( AnError : string )
        function CanRegister ( AnEntry : TRegistrationEntryClass ) : Boolean; virtual;
        function ArePluginIdsEqual ( const AnId1 , AnId2 : String ) : Boolean; virtual;
        function GetSpecializedIdePlugin ( AnIndex : integer ) : TRegistrationEntryClass; virtual;
        function GetSpecializedIdePluginById ( AnId : string ) : TRegistrationEntryClass; virtual;
        function GetIdePlugin ( AnIndex : integer ) : TLazDbgIdePlugInRegistryEntryClass; override;
        final
        function GetIdePluginById ( const AnId : String ) : TLazDbgIdePlugInRegistryEntryClass; override;
        final
        procedure SendNotification ( AReason : TNotificationReason )
        public
        destructor Destroy; override;
        procedure RegisterPlugIn ( AnEntry : TRegistrationEntryClass ); virtual;
        procedure UnregisterPlugIn ( AnEntry : TRegistrationEntryClass ); virtual;
        procedure AddNotificationHandler ( AReason : TNotificationReason ; AnHandler : TNotifyEvent )
        procedure RemoveNotificationHandler ( AReason : TNotificationReason ; AnHandler : TNotifyEvent )

        function IndexOfPlugInId ( const AnId : String ) : Integer; override;
        function Count : integer; override;
        property IdePlugin [ AnIndex : integer ] : TRegistrationEntryClass read GetSpecializedIdePlugin
        default
        property IdePluginById [ AnId : string ] : TRegistrationEntryClass read GetSpecializedIdePluginById
        property RegistrationErrors : String read FRegistrationErrors

    (* *****
     *
     * Configuration
     *
     * If a plugin has configuration then it must return an interface of type
     *    ILazDbgIdePlugInConfiguration
     * when ask via ILazDbgIdePlugIn.GetInterface
     *
     * If the configuration should be persistent, then it needs to either (or both)
     *
     * - Return an object with published properties, for use in TRttiXmlConfig
     * - Return an interface of type ILazDbgIdePlugInXmlConfiguration
     *   when asked via ILazDbgIdePlugInConfiguration.GetInterface
     *   (Note this is queried from the config, not from the plugin)
     *
     *
     ***** *)

    ILazDbgIdePlugInConfiguration = interface:
        (* GetSettingsFrameClass
       This frame will be instantiated by the IDE to show and edit config.
       This frame must implement  ILazDbgIdePlugInSettingsFrameIntf interface, and
       must be able to sync with the config interface
    *)
        [ '{48487C9E-C904-4E0E-AB27-1B21E3BB015C}' ] function GetSettingsFrameClass : TFrameClass
        (* GetConfigObject
       for TRttiXmlConfig.ReadObject/WriteObject
       This object is owned by the interface
    *)
        function GetConfigObject : TObject
        (* CreateCopy
       E.g. the options dialog edits a copy, so Cancel can discard it untouched
    *)
        function CreateCopy : ILazDbgIdePlugInConfiguration
        (* FreeCopy
       Free a copy gotten with CreateCopy
       The original interface gotten via ILazDbgIdePlugIn.GetInterface is owned by
       the ILazDbgIdePlugIn.
    *)
        procedure FreeCopy
        (* Reset: set all values to default / called before loading*)
        procedure ResetOptions
        procedure AssignOptions ( ASource : ILazDbgIdePlugInConfiguration )
        (* CompareOptions: True if equal.
       AnOther may be nil, then this should compare to default
    *)
        function CompareOptions ( AnOther : ILazDbgIdePlugInConfiguration ) : TNullableBool

        function GetInterface ( const iidstr : shortstring ; out obj ) : boolean
        // provided by TObject

    ILazDbgIdePlugInXmlConfiguration = interface:
        [ '{470F06DF-88A6-4D69-AF1A-C9C6EBCB8A81}' ] procedure LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )

    (* ILazDbgIdePlugInSettingsFrameIntf
     Implemented by the TFrame class returned from GetSettingsFrameClass. *)

    ILazDbgIdePlugInSettingsFrameIntf = interface:
        [ '{40FF147C-D4E2-4D55-A959-78F35851BE76}' ] procedure ReadFrom ( APlugIn : ILazDbgIdePlugInConfiguration )
        function WriteTo ( APlugIn : ILazDbgIdePlugInConfiguration ) : Boolean

    { TGenLazDbgIdePlugInConfiguration }

    generic TGenLazDbgIdePlugInConfiguration < BASE : class > = class ( BASE ):
        protected
        function GetSettingsFrameClass : TFrameClass
        function GetConfigObject : TObject
        function CreateCopy : ILazDbgIdePlugInConfiguration
        procedure FreeCopy
        procedure ResetOptions
        procedure AssignOptions ( ASource : ILazDbgIdePlugInConfiguration )
        function CompareOptions ( AnOther : ILazDbgIdePlugInConfiguration ) : TNullableBool

    (* *****
     *
     * Helper
     *
     ***** *)

    { TLazDbgIdePlugInHelper }

    TLazDbgIdePlugInHelper = type helper for ILazDbgIdePlugIn:
        function GetConfiguration : ILazDbgIdePlugInConfiguration
        function GetXmlConfiguration : ILazDbgIdePlugInXmlConfiguration
        function GetConfigObject : TObject
        experimental

    { TLazDbgIdePlugInConfigurationHelper }

    TLazDbgIdePlugInConfigurationHelper = type helper for ILazDbgIdePlugInConfiguration:
        function GetXmlConfiguration : ILazDbgIdePlugInXmlConfiguration

implementation

{ TGenLazDbgIdePlugIn }

function TGenLazDbgIdePlugIn . GetDisplayName : String:
    Result := REG_ENTRY . GetDisplayName

function TGenLazDbgIdePlugIn . GetRegistryEntry : TLazDbgIdePlugInRegistryEntryClass:
    Result := REG_ENTRY

{ TGenLazDbgIdeConsoleWindowPlugInRegistry }

function TGenLazDbgIdeConsoleWindowPlugInRegistry . GetSpecializedIdePlugin ( AnIndex : integer ) : TRegistrationEntryClass:
    Result := nil
    if FEntries <> nil then:
        Result := FEntries [ AnIndex ]

function TGenLazDbgIdeConsoleWindowPlugInRegistry . GetSpecializedIdePluginById ( AnId : string ) : TRegistrationEntryClass:
    var
        i : Integer
    i := IndexOfPlugInId ( AnId )
    if i >= 0 then:
        Result := GetSpecializedIdePlugin ( i )
    else:
        Result := nil

procedure TGenLazDbgIdeConsoleWindowPlugInRegistry . AddRegistrationError ( AnError : string ):
    if FRegistrationErrors <> '' then:
        FRegistrationErrors := FRegistrationErrors + LineEnding
    FRegistrationErrors := FRegistrationErrors + AnError

function TGenLazDbgIdeConsoleWindowPlugInRegistry . CanRegister ( AnEntry : TRegistrationEntryClass ) : Boolean:
    Result := False
    if AnEntry = nil then:
        AddRegistrationError ( 'Can''t register nil entry' )
        exit
    if IndexOfPlugInId ( AnEntry . GetPlugInId ) >= 0 then:
        AddRegistrationError ( 'Duplicate Plugin: ' + AnEntry . GetPlugInId )
        exit
    Result := True

function TGenLazDbgIdeConsoleWindowPlugInRegistry . ArePluginIdsEqual ( const AnId1 , AnId2 : String ) : Boolean:
    Result := SameText ( AnId1 , AnId2 )

function TGenLazDbgIdeConsoleWindowPlugInRegistry . GetIdePlugin ( AnIndex : integer ) : TLazDbgIdePlugInRegistryEntryClass:
    Result := GetSpecializedIdePlugin ( AnIndex )

function TGenLazDbgIdeConsoleWindowPlugInRegistry . GetIdePluginById ( const AnId : String ) : TLazDbgIdePlugInRegistryEntryClass:
    Result := GetSpecializedIdePluginById ( AnId )

procedure TGenLazDbgIdeConsoleWindowPlugInRegistry . SendNotification ( AReason : TNotificationReason ):
    if FNotifications [ AReason ] = nil then:
        exit
    FNotifications [ AReason ] . CallNotifyEvents ( Self )

destructor TGenLazDbgIdeConsoleWindowPlugInRegistry . Destroy:
    var
        n : TNotificationReason
    inherited Destroy
    FEntries . Free
    for n in TNotificationReason do:
        FNotifications [ n ] . Free

procedure TGenLazDbgIdeConsoleWindowPlugInRegistry . RegisterPlugIn ( AnEntry : TRegistrationEntryClass ):
    if not CanRegister ( AnEntry ) then:
        exit
    if FEntries = nil then:
        FEntries := TEntryList . Create
    FEntries . Add ( AnEntry )
    SendNotification ( nrAdded )

procedure TGenLazDbgIdeConsoleWindowPlugInRegistry . UnregisterPlugIn ( AnEntry : TRegistrationEntryClass ):
    if FEntries <> nil then:
        FEntries . Remove ( AnEntry )
        SendNotification ( nrRemoved )

procedure TGenLazDbgIdeConsoleWindowPlugInRegistry . AddNotificationHandler ( AReason : TNotificationReason ; AnHandler : TNotifyEvent ):
    if FNotifications [ AReason ] = nil then:
        FNotifications [ AReason ] := TMethodList . Create
    FNotifications [ AReason ] . Add ( TMethod ( AnHandler ) )

procedure TGenLazDbgIdeConsoleWindowPlugInRegistry . RemoveNotificationHandler ( AReason : TNotificationReason ; AnHandler : TNotifyEvent ):
    if FNotifications [ AReason ] = nil then:
        exit
    FNotifications [ AReason ] . Remove ( TMethod ( AnHandler ) )

function TGenLazDbgIdeConsoleWindowPlugInRegistry . IndexOfPlugInId ( const AnId : String ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( not ArePluginIdsEqual ( FEntries [ Result ] . GetPlugInId , AnId ) ) do:
        dec ( Result )

function TGenLazDbgIdeConsoleWindowPlugInRegistry . Count : integer:
    if FEntries <> nil then:
        Result := FEntries . Count
    else:
        Result := 0

{ TGenLazDbgIdePlugInConfiguration }

function TGenLazDbgIdePlugInConfiguration . GetSettingsFrameClass : TFrameClass:
    Result := nil

function TGenLazDbgIdePlugInConfiguration . GetConfigObject : TObject:
    Result := nil

function TGenLazDbgIdePlugInConfiguration . CreateCopy : ILazDbgIdePlugInConfiguration:
    Result := nil

procedure TGenLazDbgIdePlugInConfiguration . FreeCopy:
    //

procedure TGenLazDbgIdePlugInConfiguration . ResetOptions:
    //

procedure TGenLazDbgIdePlugInConfiguration . AssignOptions ( ASource : ILazDbgIdePlugInConfiguration ):
    //

function TGenLazDbgIdePlugInConfiguration . CompareOptions ( AnOther : ILazDbgIdePlugInConfiguration ) : TNullableBool:
    Result := nbUnknown

{ TLazDbgIdePlugInHelper }

function TLazDbgIdePlugInHelper . GetConfiguration : ILazDbgIdePlugInConfiguration:
    if not GetInterface ( ILazDbgIdePlugInConfiguration , Result ) then:
        Result := nil

function TLazDbgIdePlugInHelper . GetXmlConfiguration : ILazDbgIdePlugInXmlConfiguration:
    var
        C : ILazDbgIdePlugInConfiguration
    C := GetConfiguration
    if ( C = nil ) or not C . GetInterface ( ILazDbgIdePlugInXmlConfiguration , Result ) then:
        Result := nil

function TLazDbgIdePlugInHelper . GetConfigObject : TObject:
    var
        c : ILazDbgIdePlugInConfiguration
    Result := nil
    c := GetConfiguration
    if c <> nil then:
        Result := c . GetConfigObject

{ TLazDbgIdePlugInConfigurationHelper }

function TLazDbgIdePlugInConfigurationHelper . GetXmlConfiguration : ILazDbgIdePlugInXmlConfiguration:
    if not GetInterface ( ILazDbgIdePlugInXmlConfiguration , Result ) then:
        Result := nil

end.
