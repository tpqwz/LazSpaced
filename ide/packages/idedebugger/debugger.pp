{ $Id$ }
{                        ----------------------------------------
                           Debugger.pp  -  Debugger base classes
                         ----------------------------------------

 @created(Wed Feb 25st WET 2001)
 @author(Marc Weustink <marc@@dommelstein.net>)

 This unit contains the base class definitions of the debugger. These
 classes are only definitions. Implemented debuggers should be
 derived from these.

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************
}
unit Debugger

{$mode objfpc}
{$H+}
{$Interfaces CORBA}

{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$IFDEF linux}
{$DEFINE DBG_ENABLE_TERMINAL}
{$ENDIF}

interface

// LazUtils
// IdeIntf
// DebuggerIntf
// IdeDebugger
uses TypInfo , Classes , SysUtils , math , Types , fgl , RegExpr , Laz2_XMLCfg , LazFileUtils , LazUtilities , LazLoggerBase , LazClasses , Maps , LazMethodList , Laz2_XMLWrite , IdeDebuggerWatchValueIntf , DbgIntfMiscClasses , DbgIntfDebuggerBase , ProjectIntf , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazDebuggerValueConverter , LazDebuggerTemplate , LazDebuggerIntfFloatTypes , LazDebuggerIntfExceptions , IdeDebuggerBase , IdeDebuggerWatchResult , IdeDebuggerOpts , IdeDebuggerBackendValueConv , IdeDebuggerUtils , IdeDebuggerValueFormatter , IdeDebuggerDisplayFormats , ProjectDebugLink , IdeDebuggerStringConstants

const
    XMLBreakPointsNode = 'BreakPoints'
    XMLBreakPointGroupsNode = 'BreakPointGroups'
    XMLWatchesNode = 'Watches'
    XMLExceptionsNode = 'Exceptions'

type

    // not jet looked up
    // lookup failed
    TDebuggerLocationType = ( dltUnknown , dltUnresolvable , dltProject , dltPackage )
    // resolved but failed to load
    TDebuggerLocationFlag = ( dlfLoadError , dlfSearchByFunctionName )
    TDebuggerLocationFlags = set of TDebuggerLocationFlag

    { TDebuggerUnitInfo }

    TDebuggerUnitInfo = class ( TRefCountedObject ):
        private
        FFunctionArgs : String
        FSrcClassName : String
        FFileName , FDbgFullName : String
        FFlags : TDebuggerLocationFlags
        FFunctionName : String
        FLocationName , FLocationOwnerName , FLocationFullFile : String
        FLocationType : TDebuggerLocationType
        FSrcLine : Integer
        FUnitName : String
        function GetFileName : String
        function GetDbgFullName : String
        function GetLocationFullFile : String
        function GetLocationName : String
        function GetLocationOwnerName : String
        function GetLocationType : TDebuggerLocationType
        procedure SetLocationFullFile ( AValue : String )
        procedure SetLocationType ( AValue : TDebuggerLocationType )
        public
        constructor Create ( const AFileName : String ; const AFullFileName : String )
        constructor Create ( const AUnitName , AClassName , AFunctionName , AFunctionArgs : String )
        function DebugText : String
        function IsEqual ( const AFileName : String ; const AFullFileName : String ) : boolean
        function IsEqual ( const AUnitName , AClassName , AFunctionName , AFunctionArgs : String ) : boolean
        function IsEqual ( AnOther : TDebuggerUnitInfo ) : boolean
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ); virtual;
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ); virtual;
        property FileName : String read GetFileName
        property SrcLine : Integer read FSrcLine write FSrcLine
        property DbgFullName : String read GetDbgFullName
        property LocationType : TDebuggerLocationType read GetLocationType write SetLocationType
        property LocationOwnerName : String read GetLocationOwnerName
        property LocationName : String read GetLocationName
        property LocationFullFile : String read GetLocationFullFile write SetLocationFullFile
        property Flags : TDebuggerLocationFlags read FFlags write FFlags
        property UnitName : String read FUnitName
        property SrcClassName : String read FSrcClassName
        property FunctionName : String read FFunctionName
        property FunctionArgs : String read FFunctionArgs
        // comma separated list of types. e.g. "integer, boolean"
        // functions have result type at end, after ",,"

    { TDebuggerUnitInfoList }

    TDebuggerUnitInfoList = class ( TRefCntObjList ):
        private
        function GetInfo ( Index : Integer ) : TDebuggerUnitInfo
        procedure PutInfo ( Index : Integer ; AValue : TDebuggerUnitInfo )
        public
        property Items [ Index : Integer ] : TDebuggerUnitInfo read GetInfo write PutInfo
        default

    { TDebuggerUnitInfoProvider }

    TDebuggerUnitInfoProvider = class:
        private
        FList : TDebuggerUnitInfoList
        FLoader : TDebuggerUnitInfo
        function GetInfo ( Index : Integer ) : TDebuggerUnitInfo
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function GetUnitInfoFor ( const AFileName : String ; const AFullFileName : String ) : TDebuggerUnitInfo
        function GetUnitInfoByFunction ( const AUnitName , AClassName , AFunctionName , AFunctionArgs : String ) : TDebuggerUnitInfo
        function IndexOf ( AnInfo : TDebuggerUnitInfo ; AddIfNotExists : Boolean = False ) : Integer
        function Count : integer
        property Items [ Index : Integer ] : TDebuggerUnitInfo read GetInfo
        default
        public
        // Load/Save all entries with ID
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string )

    { ---------------------------------------------------------<br>
  TDebuggerNotification is a reference counted baseclass
  for handling notifications for locals, watches, breakpoints etc.<br>
  ---------------------------------------------------------}

    TDebuggerNotification = class ( TRefCountedObject ):

    TDebuggerChangeNotification = class ( TDebuggerNotification ):
        private
        FOnChange : TNotifyEvent
        FOnCurrent : TNotifyEvent
        protected
        property OnCurrent : TNotifyEvent read FOnCurrent write FOnCurrent
        property OnChange : TNotifyEvent read FOnChange write FOnChange

    { TDebuggerNotificationList }

    TDebuggerNotificationList = class ( TObject ):
        private
        FList : TList
        function GetItem ( AIndex : Integer ) : TDebuggerNotification
        protected
        function NextDownIndex ( var Index : integer ) : boolean
        public
        constructor Create
        destructor Destroy; override;
        procedure Add ( const ANotification : TDebuggerNotification )
        procedure Remove ( const ANotification : TDebuggerNotification )
        function Count : Integer
        procedure Clear
        property Items [ AIndex : Integer ] : TDebuggerNotification read GetItem
        default

    { TDebuggerChangeNotificationList }

    TDebuggerChangeNotificationList = class ( TDebuggerNotificationList ):
        private
        function GetItem ( AIndex : Integer ) : TDebuggerChangeNotification; reintroduce;
        public
        procedure NotifyChange ( Sender : TObject )
        procedure NotifyCurrent ( Sender : TObject )
        property Items [ AIndex : Integer ] : TDebuggerChangeNotification read GetItem
        default

    TIDEBreakPoints = class
    TIDEBreakPointGroup = class
    TIDEBreakPointGroups = class
    TIdeWatch = class
    TIdeWatches = class
    TCurrentWatch = class
    TCurrentWatches = class
    TIdeWatchesMonitor = class
    TIdeLocalsMonitor = class
    TCurrentLocals = class
    TIDELineInfo = class
    TIdeCallStack = class
    TCurrentCallStack = class
    TIdeCallStackMonitor = class
    TIdeThreadsMonitor = class
    TSnapshotManager = class
    TDebugger = class
    TIdeDebugManagerIntf = class

    TOnSaveFilenameToConfig = procedure ( var Filename : string ) of object
    TOnLoadFilenameFromConfig = procedure ( var Filename : string ) of object
    TOnGetGroupByName = function ( const GroupName : string ; ACreateIfNotExists : Boolean = False ) : TIDEBreakPointGroup of object

    TNullableBool = ( nbUnknown , nbTrue , nbFalse )

    { TDebuggerDataSnapShot }

    TDebuggerDataSnapShot = class:
        public
        destructor Destroy; override;
        public
        DataObject : TObject
        SnapShotId : Pointer

    { TDebuggerDataSnapShotList }

    TDebuggerDataSnapShotList = class:
        private
        FList : TList
        function GetSnapShot ( AnID : Pointer ) : TObject
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure AddSnapShot ( AnID : Pointer ; AnObject : TObject )
        procedure RemoveSnapShot ( AnID : Pointer )
        property SnapShot [ AnID : Pointer ] : TObject read GetSnapShot

    {$region Breakpoints **********************************************************}
    (******************************************************************************)
    (**                                                                          **)
    (**   B R E A K P O I N T S                                                  **)
    (**                                                                          **)
    (******************************************************************************)
    (******************************************************************************)

    { TIDEBreakPoint }

    // The TBaseBreakpoint family is the common ancestor for the "public" available
    // TIDEBreakPoint through the DebugBoss as well as the "private" TDBGBreakPoint
    // used by the debugboss itself.
    // The BreakPointGroups are no longer part of the debugger, but they are now
    // managed by the debugboss.

    TIDEBreakPointAction = ( bpaStop , bpaEnableGroup , bpaDisableGroup , bpaLogMessage , bpaEValExpression , bpaLogCallStack , bpaTakeSnapshot )
    TIDEBreakPointActions = set of TIDEBreakPointAction

const
    bpaSkipExcept = bpaStop
    // using the same flag

type

    TIdeTracePoint = class

    { TIDEBreakPointGroupList }

    TIDEBreakPointGroupList = class:
        private
        FList : TFPList
        FOwner : TIdeTracePoint
        function GetItem ( AIndex : Integer ) : TIDEBreakPointGroup
        public
        constructor Create ( AOwner : TIdeTracePoint )
        destructor Destroy; override;
        procedure Assign ( ASrc : TIDEBreakPointGroupList )
        procedure Clear
        function Add ( const AGroup : TIDEBreakPointGroup ) : Integer
        procedure Remove ( const AGroup : TIDEBreakPointGroup )
        function IndexOf ( const AGroup : TIDEBreakPointGroup ) : Integer
        function Count : Integer
        property Items [ AIndex : Integer ] : TIDEBreakPointGroup read GetItem
        default

    { TIdeTracePoint }

    // TODO: change parent to TBreakPointBase, and move any "Master" related code to TIdeBreakPoint
    TIdeTracePoint = class ( TIDEBreakPointBase ):
        private
        FLogEvalExpression : String
        FAutoContinueTime : Cardinal
        FActions : TIDEBreakPointActions
        FDisableGroupList : TIDEBreakPointGroupList
        FEnableGroupList : TIDEBreakPointGroupList
        FGroup : TIDEBreakPointGroup
        FLogMessage : String
        FLogCallStackLimit : Integer

        FLoading : integer
        FUserModified : Boolean

        procedure SetActions ( AValue : TIDEBreakPointActions )
        procedure SetAutoContinueTime ( AValue : Cardinal )
        procedure SetGroup ( AValue : TIDEBreakPointGroup )
        procedure SetLogCallStackLimit ( AValue : Integer )
        procedure SetLogEvalExpression ( AValue : String )
        procedure SetLogMessage ( AValue : String )
        protected
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure SetBreakHitCount ( const AValue : Integer ); override;
        procedure SetInitialEnabled ( const AValue : Boolean ); override;
        //procedure SetEnabled(const AValue: Boolean); override;  // follow initial enabled???
        //procedure SetKind(const AValue: TDBGBreakPointKind);
        procedure SetExpression ( const AValue : String ); override;
        procedure DoUserChanged
        // User changed settings

        procedure DisableGroups
        procedure EnableGroups
        procedure ClearAllGroupLists
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnGetGroup : TOnGetGroupByName )
        procedure SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string )

        public
        property Actions : TIDEBreakPointActions read FActions write SetActions
        property AutoContinueTime : Cardinal read FAutoContinueTime write SetAutoContinueTime
        property Group : TIDEBreakPointGroup read FGroup write SetGroup
        property DisableGroupList : TIDEBreakPointGroupList read FDisableGroupList
        property EnableGroupList : TIDEBreakPointGroupList read FEnableGroupList
        property LogEvalExpression : String read FLogEvalExpression write SetLogEvalExpression
        property LogMessage : String read FLogMessage write SetLogMessage
        property LogCallStackLimit : Integer read FLogCallStackLimit write SetLogCallStackLimit

    TIDEBreakPoint = class ( TIdeTracePoint ):
        private
        function IgnoreAll : boolean; inline;
        protected
        procedure AssignLocationTo ( Dest : TPersistent ); override;
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure DoChanged; override;
        function GetHitCount : Integer; override;
        function GetValid : TValidState; override;
        procedure SetBreakHitCount ( const AValue : Integer ); override;
        procedure SetEnabled ( const AValue : Boolean ); override;
        procedure IgnoreAllChanged
        procedure SetInitialEnabled ( const AValue : Boolean ); override;
        procedure SetExpression ( const AValue : String ); override;
        procedure SetKind ( const AValue : TDBGBreakPointKind )
        // Same as line, but in Subclass: the line in the compiled exe
        function DebugExeLine : Integer; virtual;
        procedure DoHit ( const ACount : Integer ; var AContinue , ANeedInternalPause : Boolean ); override;
        {$IFDEF DBG_BREAKPOINT}
        function DebugText : string
        {$ENDIF}
        public
        destructor Destroy; override;
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnLoadFilename : TOnLoadFilenameFromConfig ; const OnGetGroup : TOnGetGroupByName ); reintroduce;
        procedure SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const OnSaveFilename : TOnSaveFilenameToConfig ); reintroduce;
        procedure SetAddress ( const AValue : TDBGPtr ); override;
        procedure SetSource ( const ASource : String )
        procedure SetLocation ( const ASource : String ; const ALine : Integer ); override;
        procedure SetWatch ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ); override;
        procedure ResetMaster
        property UserModified : Boolean read FUserModified write FUserModified
        // Indicator for TManagedBreakPoints.Update
    TIDEBreakPointClass = class of TIDEBreakPoint

    { TIDEBreakPoints }

    TIDEBreakPointsEvent = procedure ( const ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint ) of object

    TIDEBreakPointsNotification = class ( TDebuggerNotification ):
        private
        FOnAdd : TIDEBreakPointsEvent
        FOnUpdate : TIDEBreakPointsEvent
        //Item will be nil in case all items need to be updated
        FOnRemove : TIDEBreakPointsEvent
        public
        property OnAdd : TIDEBreakPointsEvent read FOnAdd write FOnAdd
        property OnUpdate : TIDEBreakPointsEvent read FOnUpdate write FOnUpdate
        property OnRemove : TIDEBreakPointsEvent read FOnRemove write FonRemove

    TIDEBreakPoints = class ( TBaseBreakPoints ):
        private
        FDebugger : TIdeDebugManagerIntf
        FIgnoreAll : boolean
        FNotificationList : TList
        FMaster : TDBGBreakPoints
        procedure DoFileRenamed ( ASender : TLazProjectFile ; AnOldName , ANewName : String )
        procedure SetMaster ( const AValue : TDBGBreakPoints )
        function GetItem ( const AnIndex : Integer ) : TIDEBreakPoint
        procedure SetItem ( const AnIndex : Integer ; const AValue : TIDEBreakPoint )
        protected
        procedure SetIgnoreAll ( AValue : boolean ); virtual;
        // called when a breakpoint is added
        procedure NotifyAdd ( const ABreakPoint : TIDEBreakPoint ); virtual;
        // called by breakpoint when destructed
        procedure NotifyRemove ( const ABreakpoint : TIDEBreakPoint ); virtual;
        procedure Update ( Item : TCollectionItem ); override;
        public
        constructor Create ( const ABreakPointClass : TIDEBreakPointClass )
        destructor Destroy; override;
        procedure Clear; override;
        procedure TriggerChanged
        function Add ( const ASource : String ; const ALine : Integer ; AnUpdating : Boolean = False ) : TIDEBreakPoint; overload; reintroduce;
        function Add ( const AAddress : TDBGPtr ; AnUpdating : Boolean = False ) : TIDEBreakPoint; overload; reintroduce;
        function Add ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ; AnUpdating : Boolean = False ) : TIDEBreakPoint; overload; reintroduce;
        function Find ( const ASource : String ; const ALine : Integer ) : TIDEBreakPoint; overload;
        function Find ( const ASource : String ; const ALine : Integer ; const AIgnore : TIDEBreakPoint ) : TIDEBreakPoint; overload;
        function Find ( const AAddress : TDBGPtr ) : TIDEBreakPoint; overload;
        function Find ( const AAddress : TDBGPtr ; const AIgnore : TIDEBreakPoint ) : TIDEBreakPoint; overload;
        function Find ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ) : TIDEBreakPoint; overload;
        function Find ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ; const AIgnore : TIDEBreakPoint ) : TIDEBreakPoint; overload;
        procedure AddNotification ( const ANotification : TIDEBreakPointsNotification )
        procedure RemoveNotification ( const ANotification : TIDEBreakPointsNotification )
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnLoadFilename : TOnLoadFilenameFromConfig ; const OnGetGroup : TOnGetGroupByName ); virtual;
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnSaveFilename : TOnSaveFilenameToConfig ); virtual;
        property Master : TDBGBreakPoints read FMaster write SetMaster
        public
        property Debugger : TIdeDebugManagerIntf read FDebugger write FDebugger
        property Items [ const AnIndex : Integer ] : TIDEBreakPoint read GetItem write SetItem
        default
        property IgnoreAll : boolean read FIgnoreAll write SetIgnoreAll

    { TIDEBreakPointGroup }

    TIDEBreakPointGroup = class ( specialize TFreeNotifyingGeneric < TCollectionItem > ):
        private
        FEnabled : Boolean
        FInitialEnabled : Boolean
        FName : String
        FBreakpoints : TList
        // A list of breakpoints that member
        FReferences : TList
        // A list of breakpoints that refer to us through En/disable group
        function GetBreakpoint ( const AIndex : Integer ) : TIdeTracePoint
        procedure SetEnabled ( const AValue : Boolean )
        procedure SetInitialEnabled ( const AValue : Boolean )
        procedure SetName ( const AValue : String )
        protected
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure AddReference ( const ABreakPointList : TIDEBreakPointGroupList )
        procedure RemoveReference ( const ABreakPointList : TIDEBreakPointGroupList )
        public
        function Add ( const ABreakPoint : TIdeTracePoint ) : Integer
        function Count : Integer
        constructor Create ( ACollection : TCollection ); override;
        procedure Delete ( const AIndex : Integer )
        destructor Destroy; override;
        function Remove ( const ABreakPoint : TIdeTracePoint ) : Integer
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ); virtual;
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ); virtual;
        class function CheckName ( const AName : String ) : Boolean
        public
        property Breakpoints [ const AIndex : Integer ] : TIdeTracePoint read GetBreakpoint
        property Enabled : Boolean read FEnabled write SetEnabled
        //property InitialEnabled: Boolean read FInitialEnabled write SetInitialEnabled;
        property Name : String read FName write SetName

    { TIDEBreakPointGroups }

    TIDEBreakPointGroups = class ( TCollection ):
        private
        function GetItem ( const AnIndex : Integer ) : TIDEBreakPointGroup
        procedure SetItem ( const AnIndex : Integer ; const AValue : TIDEBreakPointGroup )
        protected
        public
        constructor Create
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const AClear : boolean = True ); virtual;
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ); virtual;
        function GetGroupByName ( const GroupName : string ; ACreateIfNotExist : boolean = False ) : TIDEBreakPointGroup
        function FindGroupByName ( const GroupName : string ; Ignore : TIDEBreakPointGroup ) : TIDEBreakPointGroup
        function IndexOfGroupWithName ( const GroupName : string ; Ignore : TIDEBreakPointGroup ) : integer
        //    procedure Regroup(SrcGroups: TIDEBreakPointGroups;
        //                      SrcBreakPoints, DestBreakPoints: TIDEBreakPoints);
        procedure InitTargetStart; virtual;
        public
        property Items [ const AnIndex : Integer ] : TIDEBreakPointGroup read GetItem write SetItem
        default

    {%endregion   ^^^^^  Breakpoints  ^^^^^   }

    {%region Watches **************************************************************
 ******************************************************************************
 **                                                                          **
 **   W A T C H E S                                                          **
 **                                                                          **
 ******************************************************************************
 ******************************************************************************}

type

    { IArrayNavSettings }

    IArrayNavSettings = interface:
        [ '{37109E8D-F7EA-4B09-9B95-1DD3770A45F0}' ] function GetDisplayFormat : TWatchDisplayFormat
        procedure SetArrayNavOpts ( const AValue : TWatchDisplayFormatArrayNav )

    TWatchesEvent = procedure ( const ASender : TIdeWatches ; const AWatch : TIdeWatch ) of object

    TWatchesNotification = class ( TDebuggerNotification ):
        private
        FOnAdd : TWatchesEvent
        FOnUpdate : TWatchesEvent
        //Item will be nil in case all items need to be updated
        FOnRemove : TWatchesEvent
        public
        property OnAdd : TWatchesEvent read FOnAdd write FOnAdd
        property OnUpdate : TWatchesEvent read FOnUpdate write FOnUpdate
        property OnRemove : TWatchesEvent read FOnRemove write FonRemove

    { TWatchesNotificationList }

    TWatchesNotificationList = class ( TDebuggerNotificationList ):
        private
        FCurWatch : TCurrentWatch
        procedure DoWatchFreed ( Sender : TObject )
        function GetItem ( AIndex : Integer ) : TWatchesNotification
        public
        procedure NotifyAdd ( const ASender : TCurrentWatches ; const AWatch : TCurrentWatch )
        procedure NotifyUpdate ( const ASender : TCurrentWatches ; const AWatch : TCurrentWatch )
        procedure NotifyRemove ( const ASender : TCurrentWatches ; const AWatch : TCurrentWatch )
        property Items [ AIndex : Integer ] : TWatchesNotification read GetItem
        default

    { TIdeWatchValue }

    TIdeWatchValue = class ( TWatchValue , IWatchAbleResultIntf ):
        private
        function GetChildrenByNameAsArrayEntry ( AName : Int64 ; DerefCount : Integer ) : TObject
        // TIdeWatch;
        function GetChildrenByNameAsField ( AName , AClassName : String ; DerefCount : Integer ) : TObject
        // TIdeWatch;
        function GetWatch : TIdeWatch
        function GetEnabled : Boolean
        protected
        function GetTypeInfo : TDBGType; override;
        function GetValue : String; override;
        function GetResultData : TWatchResultData; override;
        function GetValidity : TDebuggerDataState; override;
        function FindParentValue : TIdeWatchValue
        function MaybeCopyResultForChild : boolean
        procedure RequestData; virtual;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        public
        constructor Create ( AOwnerWatch : TWatch ); override;
        constructor Create ( AOwnerWatch : TIdeWatch ; const AThreadId : Integer ; const AStackFrame : Integer )
        destructor Destroy; override;
        procedure StartEval; virtual;
        procedure Assign ( AnOther : TWatchValue ); override;
        property Watch : TIdeWatch read GetWatch

        function ExpressionForChildField ( AName : String ; AClassName : String = '' ) : String
        function ExpressionForChildEntry ( AnIndex : Int64 ) : String
        function ExpressionForChildEntry ( AnIndex : String ) : String

        function MaybeCopyResult ( ASourceWatch : TIdeWatch ) : boolean

        property ChildrenByNameAsField [ AName , AClassName : String ; DerefCount : Integer ] : TObject read GetChildrenByNameAsField
        property ChildrenByNameAsArrayEntry [ AName : Int64 ; DerefCount : Integer ] : TObject read GetChildrenByNameAsArrayEntry

    //procedure ClearDisplayData; override; // remove from value-list / unless settings/DisplayFormat is stored
    TIdeTempWatchValue = class ( TIdeWatchValue ):

    { TIdeWatchValueList }

    TIdeWatchValueList = class ( TWatchValueList ):
        private
        function GetEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue
        function GetEntryByIdx ( AnIndex : integer ) : TIdeWatchValue
        function GetWatch : TIdeWatch
        protected
        function CreateEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue; override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        public
        constructor Create ( AOwnerWatch : TIdeWatch )
        property EntriesByIdx [ AnIndex : integer ] : TIdeWatchValue read GetEntryByIdx
        property Entries [ const AThreadId : Integer ; const AStackFrame : Integer ] : TIdeWatchValue read GetEntry
        default
        property Watch : TIdeWatch read GetWatch

    { TIdeWatch }

    TIdeWatch = class ( TWatch , IWatchAbleDataIntf , IArrayNavSettings , IFreeNotifyingIntf ):
        private
        FChildWatches : TIdeWatches
        FDisplayName : String
        FTrackingID : string
        FParentWatch : TIdeWatch
        FSliceIndexStartPos , FSliceIndexLen : Integer

        function GetChildWatch ( ADispName , AnExpr : String ) : TIdeWatch
        function GetChildrenByNameAsArrayEntry ( AName : Int64 ; DerefCount : Integer ) : TIdeWatch
        function GetChildrenByNameAsField ( AName , AClassName : String ; DerefCount : Integer ) : TIdeWatch
        function GetTopParentWatch : TIdeWatch
        function GetTrackingID : string
        function GetValue ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue
        function GetAnyValidParentWatchValue ( AThreadId : Integer ; AStackFrame : Integer ; AFollowParentFrame : boolean = False ) : TIdeWatchValue
        function GetWatchDisplayName : String
        procedure SetDisplayName ( AValue : String ); reintroduce;
        function GetEnabled : Boolean
        function GetExpression : String
        // IArrayNavSettings
        procedure SetArrayNavOpts ( const AValue : TWatchDisplayFormatArrayNav )
        protected
        procedure InitChildWatches
        function CreateChildWatches : TIdeWatches; virtual;
        procedure SetParentWatch ( AValue : TIdeWatch ); virtual;
        procedure AssignTo ( Dest : TPersistent ); override;
        function CreateValueList : TWatchValueList; override;
        procedure DoEnableChange; override;
        procedure DoExpressionChange; override;
        procedure DoDisplayFormatChanged; override;
        function GetDisplayFormat : TWatchDisplayFormat; override;
        protected
        procedure DoLoadDisplayFormatFromXMLConfig ( const AConfig : TXMLConfig ; const APath , AOldPath : string ; var ADisplayFormat : TWatchDisplayFormat )
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        procedure ClearValues; override;
        procedure BeginChildUpdate
        procedure EndChildUpdate
        procedure LimitChildWatchCount ( AMaxCnt : Integer ; AKeepIndexEntriesBelow : Int64 = low ( Int64 ) )
        property ChildrenByNameAsField [ AName , AClassName : String ; DerefCount : Integer ] : TIdeWatch read GetChildrenByNameAsField
        property ChildrenByNameAsArrayEntry [ AName : Int64 ; DerefCount : Integer ] : TIdeWatch read GetChildrenByNameAsArrayEntry
        function HasAllValidParents ( AThreadId : Integer ; AStackFrame : Integer ; AFollowParentFrame : boolean = False ) : boolean
        property ParentWatch : TIdeWatch read FParentWatch
        property TopParentWatch : TIdeWatch read GetTopParentWatch
        property DisplayName : String read GetWatchDisplayName write SetDisplayName
        property TrackingID : string read GetTrackingID
        // experimental
        public
        function GetResolvedParentFrameValue ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue
        property Values [ const AThreadId : Integer ; const AStackFrame : Integer ] : TIdeWatchValue read GetValue

    { TIdeWatches }

    TIdeWatches = class ( TWatches ):
        private
        //FParentWatches: TIdeWatches;

        function GetItem ( const AnIndex : Integer ) : TIdeWatch
        procedure SetItem ( const AnIndex : Integer ; const AValue : TIdeWatch )
        protected
        function WatchClass : TWatchClass; override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        public
        {$IfOpt C+}
        function Add : TCollectionItem; reintroduce; {$EndIF}
        function Add ( const AExpression : String ) : TIdeWatch; virtual;
        function Find ( const AExpression : String ) : TIdeWatch; reintroduce;
        property Items [ const AnIndex : Integer ] : TIdeWatch read GetItem write SetItem
        default

    { TCurrentResData }

    TCurrentResData = class ( TObject , IDbgWatchDataIntf ):
        private
        type
            TCurrentResDataFlag = ( crfDone , crfWasDone , crfSubDataCreated , crfFreeResData , crfFreeErrResData , crfIsArrayEntry , crfArrayProtoSet , crfIsAnchestor )
            TCurrentResDataFlags = set of TCurrentResDataFlag
            TCurrentResDataList = specialize TFPGObjectList < TCurrentResData >
        private
        FNewResultData : TWatchResultDataEx
        FStoredResultData , FStoredErrorResultData : TWatchResultDataEx

        // Deref, Array-Element, PChar(in PCharOrString)
        // String(in PCharOrString)
        FSubCurrentData , FSubCurrentDataSecond , FAnchestorCurrentData , FOwnerCurrentData : TCurrentResData
        FCurrentFields : TCurrentResDataList
        FFLags : TCurrentResDataFlags
        FCurrentIdx , FArrayCount : Integer

        // Before creating any non-error
        procedure BeforeCreateValue; inline;
        procedure BeforeCreateError; inline;
        procedure AfterDataCreated; virtual;
        procedure AfterSubDataCreated ( ASubData : TCurrentResData )
        procedure FinishCurrentArrayElement
        function InternalPCharShouldBeStringValue ( APCharResult : TCurrentResData ) : IDbgWatchDataIntf
        procedure WriteFieldsToRes ( AStartIdx : Integer ; AClassResData : TWatchResultDataEx )

        function CreateSubCurrentResData : TCurrentResData; inline;
        procedure InitSubCurrentResData ( ANewCurData : TCurrentResData ); inline;
        procedure MarkResDataAsUsedByOwner
        procedure FreeResultAndSubData
        procedure FreeResultAndSubDataAndDestroy
        public
        destructor Destroy; override;
        procedure Done
        function RootResultData : TCurrentResData
        property NewResultData : TWatchResultDataEx read FNewResultData

        procedure DebugPrint ( AText : String )
        public
        {%region ***** IDbgWatchDataIntf ***** }
        procedure CreatePrePrinted ( AVal : String )
        // ATypes: TLzDbgWatchDataTypes);
        procedure CreateString ( AVal : String )
        // AnEncoding // "pchar data"
        procedure CreateWideString ( AVal : WideString )
        procedure CreateCharValue ( ACharValue : QWord ; AByteSize : Integer = 0 )
        procedure CreateNumValue ( ANumValue : QWord ; ASigned : Boolean ; AByteSize : Integer = 0 )
        procedure CreatePointerValue ( AnAddrValue : TDbgPtr )
        procedure CreateFloatValue ( AFloatValue : Single )
        procedure CreateFloatValue ( AFloatValue : Double )
        procedure CreateFloatValue ( AFloatValue : TDbgExtended )
        procedure CreateFloatValue ( AFloatValue : Extended ; APrecission : TLzDbgFloatPrecission ); deprecated;
        function CreateProcedure ( AVal : TDBGPtr ; AnIsFunction : Boolean ; ALoc , ADesc : String ) : IDbgWatchDataIntf
        function CreateProcedureRef ( AVal : TDBGPtr ; AnIsFunction : Boolean ; ALoc , ADesc : String ) : IDbgWatchDataIntf
        function CreateArrayValue ( AnArrayType : TLzDbgArrayType ; ATotalCount : Integer = 0 ; ALowIdx : Integer = 0 ) : IDbgWatchDataIntf
        procedure CreateBoolValue ( AnOrdBoolValue : QWord ; AByteSize : Integer = 0 )
        procedure CreateEnumValue ( ANumValue : QWord ; AName : String ; AByteSize : Integer = 0 ; AnIsEnumIdent : Boolean = False )
        //    //procedure CreateEnumValue(ANumValue: QWord; const ANames: TStringDynArray; const AOrdValues: TIntegerDynArray);
        procedure CreateSetValue ( const ANames : TStringDynArray )
        //procedure CreateSetValue(const ASetVal: TLzDbgSetData; const ANames: TStringDynArray); //; const AOrdValues: array of Integer);
        function CreateVariantValue ( AName : String = '' ; AVisibility : TLzDbgFieldVisibility = dfvUnknown ) : IDbgWatchDataIntf
        //AOwnFieldCount: Integer = 0;    // Fields declared in this structure (no anchestors)
        //ARecurseFieldCount: Integer = 0 // Fields including anchestors
        procedure CreateStructure ( AStructType : TLzDbgStructType ; ADataAddress : TDBGPtr = 0 )
        function CreateValueHandlerResult ( AValueHandler : ILazDbgValueConverterIntf ) : IDbgWatchDataIntf

        procedure CreateMemDump ( AVal : RawByteString )
        procedure CreateError ( AVal : String ; AnErrorKind : TLzDbgErrorKind = dekUnknown )

        function SetPCharShouldBeStringValue : IDbgWatchDataIntf
        procedure SetTypeName ( ATypeName : String )

        function SetDerefData : IDbgWatchDataIntf
        procedure SetDataAddress ( AnAddr : TDbgPtr )
        function SetNextArrayData : IDbgWatchDataIntf

        function SetAnchestor ( ATypeName : String ) : IDbgWatchDataIntf
        //                       AnAnchestor: IDbgWatchDataIntf  // nil => unknown
        function AddField ( AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ) : IDbgWatchDataIntf
        {%endregion ***** IDbgWatchDataIntf ***** }

    { TCurrentWatchValue }

    TCurrentWatchValue = class ( specialize TDbgDataRequestTemplateBase < TIdeWatchValue , IDbgWatchValueIntf > , IDbgWatchValueIntf ):
        private
        FCurrentResData : TCurrentResData
        FCurrentBackEndExpression : String
        //    FUpdateCount: Integer;
        FDbgBackendConverter : TIdeDbgValueConvertSelector

        FParentFrameEvalIndex : integer
        FParentFrameEvalValue : TCurrentWatchValue
        FParentFrameLimits : TWatchParentSearchLimit
        FParentFrameCallstack : TCurrentCallStack
        FParentFrameNotifyList : TMethodList
        FParentFrameState : set of ( pfInEval , pfNeedEvalAgain , pfDone , pfLocked , pfDestroy )

        procedure DoCallStackCountChanged ( Sender : TObject )
        procedure DoParentFrameValueChanged ( Sender : TObject )

        protected
        (* IDbgWatchValueIntf *)
        procedure DoBeginUpdating; override;
        procedure DoEndUpdating; override;
        function ResData : IDbgWatchDataIntf
        function GetDbgValConverter : ILazDbgValueConvertSelectorIntf
        function GetIntfEvaluateFlags : TWatcheEvaluateFlags
        procedure SetSliceIndexPos ( APos , ALen : Integer )
        function IDbgWatchValueIntf . GetEvaluateFlags = GetIntfEvaluateFlags
        private
        FOnValidityChanged : TNotifyEvent
        FSnapShot : TIdeWatchValue
        procedure SetSnapShot ( const AValue : TIdeWatchValue )
        protected
        procedure MaybeSearchParentFrameValue ( ANewValidity : TDebuggerDataState )
        procedure AddParentFrameNotification ( ANotification : TNotifyEvent )
        procedure RemoveParentFrameNotification ( ANotification : TNotifyEvent )
        procedure SetWatch ( AValue : TWatch ); override;
        function GetBackendExpression : String; reintroduce;
        function GetValidity : TDebuggerDataState; override;
        procedure RequestData; override;
        procedure CancelRequestData
        procedure DoDataValidityChanged ( {%H-} AnOldValidity : TDebuggerDataState ); override;
        function IDbgWatchValueIntf . GetExpression = GetBackendExpression
        public
        constructor Create ( AOwnerWatch : TWatch ); override; overload;
        destructor Destroy; override;
        procedure StartEval; override;
        property SnapShot : TIdeWatchValue read FSnapShot write SetSnapShot
        property OnValidityChanged : TNotifyEvent read FOnValidityChanged write FOnValidityChanged

    { TCurrentWatchValueList }

    TCurrentWatchValueList = class ( TIdeWatchValueList ):
        private
        FSnapShot : TIdeWatchValueList
        procedure SetSnapShot ( const AValue : TIdeWatchValueList )
        protected
        function CreateEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue; override;
        property SnapShot : TIdeWatchValueList read FSnapShot write SetSnapShot
        public
        procedure Clear; override;

    { TCurrentWatch }

    TCurrentWatch = class ( TIdeWatch ):
        private
        FSnapShot : TIdeWatch
        FAdded : Boolean
        function GetDebugger : TIdeDebugManagerIntf
        procedure SetSnapShot ( const AValue : TIdeWatch )
        protected
        function CreateChildWatches : TIdeWatches; override;
        procedure SetParentWatch ( AValue : TIdeWatch ); override;
        function CreateValueList : TWatchValueList; override;
        procedure DoChanged; override;
        procedure DoModified; override;
        procedure RequestData ( AWatchValue : TCurrentWatchValue )
        property SnapShot : TIdeWatch read FSnapShot write SetSnapShot
        public
        destructor Destroy; override;
        procedure LoadFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ); virtual;
        procedure SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ); virtual;
        property Debugger : TIdeDebugManagerIntf read GetDebugger
    TIDEWatchClass = class of TCurrentWatch

    { TCurrentWatches }

    TCurrentWatches = class ( TIdeWatches ):
        private
        FDebuggerIntf : TIdeDebugManagerIntf
        FMonitor : TIdeWatchesMonitor
        FSnapShot : TIdeWatches
        FDestroying : Boolean
        FSkipUpdatedNotification : integer
        procedure SetSnapShot ( const AValue : TIdeWatches )
        procedure WatchesChanged ( Sender : TObject )
        protected
        function GetItem ( const AnIndex : Integer ) : TCurrentWatch
        procedure SetItem ( const AnIndex : Integer ; const AValue : TCurrentWatch )
        protected
        function WatchClass : TWatchClass; override;
        // called when a watch is added
        procedure NotifyAdd ( const AWatch : TCurrentWatch ); virtual;
        // called by watch when destructed
        procedure NotifyRemove ( const AWatch : TCurrentWatch ); virtual;
        procedure DoModified
        procedure Update ( Item : TCollectionItem ); override;
        procedure RequestData ( AWatchValue : TCurrentWatchValue )
        property SnapShot : TIdeWatches read FSnapShot write SetSnapShot
        public
        constructor Create ( AMonitor : TIdeWatchesMonitor )
        // Watch
        destructor Destroy; override;
        function Add ( const AExpression : String ) : TCurrentWatch; override;
        // IDE
        function Find ( const AExpression : String ) : TCurrentWatch; reintroduce;
        procedure LoadFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        procedure SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        public
        property Debugger : TIdeDebugManagerIntf read FDebuggerIntf
        property Items [ const AnIndex : Integer ] : TCurrentWatch read GetItem write SetItem
        default

    { TIdeWatchesMonitor }

    TIdeWatchesMonitor = class ( TWatchesMonitor ):
        private
        FDebuggerIntf : TIdeDebugManagerIntf
        FWatches : TWatches
        FSnapshots : TDebuggerDataSnapShotList
        FOnModified : TNotifyEvent
        FOnWatchesInvalidated : TNotifyEvent
        FIgnoreModified : Integer
        FNotificationList : TWatchesNotificationList
        function GetCurrentWatches : TCurrentWatches
        function GetSnapshot ( AnID : Pointer ) : TIdeWatches
        procedure SetDebugger ( AValue : TIdeDebugManagerIntf )
        protected
        procedure DoStateEnterPause; override;
        procedure DoStateLeavePause; override;
        procedure DoStateLeavePauseClean; override;
        //procedure NotifyChange
        procedure InvalidateWatchValues; override;
        procedure NotifyAdd ( const AWatches : TCurrentWatches ; const AWatch : TCurrentWatch )
        procedure NotifyRemove ( const AWatches : TCurrentWatches ; const AWatch : TCurrentWatch )
        procedure NotifyUpdate ( const AWatches : TCurrentWatches ; const AWatch : TCurrentWatch )
        procedure RequestData ( AWatchValue : TCurrentWatchValue )
        function CreateWatches : TWatches; virtual;
        function CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject
        public
        constructor Create
        destructor Destroy; override;
        procedure AddNotification ( const ANotification : TWatchesNotification )
        procedure RemoveNotification ( const ANotification : TWatchesNotification )
        procedure NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean = False )
        procedure RemoveSnapshot ( AnID : Pointer )
        property Watches : TWatches read FWatches
        property CurrentWatches : TCurrentWatches read GetCurrentWatches
        // FCurrentWatches;
        property Snapshots [ AnID : Pointer ] : TIdeWatches read GetSnapshot
        public
        procedure Clear
        procedure DoModified; override;
        procedure LoadFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string )
        procedure SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string )

        procedure BeginIgnoreModified
        procedure EndIgnoreModified
        property Debugger : TIdeDebugManagerIntf read FDebuggerIntf write SetDebugger
        property OnModified : TNotifyEvent read FOnModified write FOnModified
        // user-modified / xml-storable data modified
        property OnWatchesInvalidated : TNotifyEvent read FOnWatchesInvalidated write FOnWatchesInvalidated
        // user-modified / xml-storable data modified

    IIdeDbgDragDropWatchSource = interface:
        [ '{F23DEB34-C9D7-4E47-A5EC-0B54323919BC}' ] function DragWatchCount ( ASender : TObject ) : integer
        // must call done, after this
        procedure DragWatchInit ( ASender : TObject ; AnIndex : integer ; AWatch : TIdeWatch )
        procedure DragWatchDone ( ASender : TObject )

    {%endregion   ^^^^^  Watches  ^^^^^   }

    {%region Locals ***************************************************************
 ******************************************************************************
 **                                                                          **
 **   L O C A L S                                                            **
 **                                                                          **
 ******************************************************************************
 ******************************************************************************}

    TLocalsNotification = class ( TDebuggerChangeNotification ):
        public
        property OnChange

    TSubLocals = class

    { TIdeLocalsValue }

    TIdeLocalsValue = class ( TLocalsValue , IWatchAbleResultIntf , IWatchAbleDataIntf , IArrayNavSettings , IFreeNotifyingIntf ):
        private
        FSubLocals : TSubLocals
        FDisplayName : String
        private
        // TWatchAble
        procedure LimitChildWatchCount ( AMaxCnt : Integer ; AKeepIndexEntriesBelow : Int64 = low ( Int64 ) ); virtual;
        procedure ClearDisplayData
        // Clear any cached display-data / keep only what's needed for the snapshot

        function GetDisplayName : String
        function GetExpression : String
        function GetEnabled : Boolean
        function GetValidity : TDebuggerDataState; virtual;
        function GetDisplayFormat : TWatchDisplayFormat
        function GetTypeInfo : TDBGType; deprecated;
        function GetChildrenByNameAsArrayEntry ( AName : Int64 ; DerefCount : Integer ) : TObject
        function GetChildrenByNameAsField ( AName , AClassName : String ; DerefCount : Integer ) : TObject

        // IArrayNavSettings
        procedure SetArrayNavOpts ( const AValue : TWatchDisplayFormatArrayNav )
        protected
        function FindParentValue : TIdeLocalsValue; virtual;
        function MaybeCopyResultForChild : boolean

        procedure CreateSubLocals; virtual;
        function GetSubLocal ( ADispName , AnExpr : String ) : TIdeLocalsValue
        protected
        procedure SetDisplayName ( AValue : String ); virtual;
        procedure DoAssign ( AnOther : TDbgEntityValue ); override;
        public
        destructor Destroy; override;
        property DisplayName : String read GetDisplayName write SetDisplayName

    { TIDELocals }

    TIDELocals = class ( TLocals ):
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        function CreateEntry : TDbgEntityValue; override;
        public
        constructor CreateFromXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        procedure SetDataValidity ( {%H-} AValidity : TDebuggerDataState ); override;

    { THistoryLocalValue }

    THistoryLocalValue = class ( TIdeLocalsValue ):
        protected
        FSnapShot : TIdeLocalsValue
        procedure SetSnapShot ( const AValue : TIdeLocalsValue ); virtual;
        procedure CreateSubLocals; override;
        procedure SetDisplayName ( AValue : String ); override;

    { THistoryLocals }

    THistoryLocals = class ( TIDELocals ):
        protected
        FSnapShot : TIDELocals
        procedure SetSnapShot ( const AValue : TIDELocals ); virtual;

    { TSubLocalsValue }

    TSubLocalsValue = class ( specialize TDbgDataRequestTemplateBase < THistoryLocalValue , IDbgWatchValueIntf > , IDbgWatchValueIntf ):
        private
        FValidity : TDebuggerDataState
        FCurrentResData : TCurrentResData
        private
        FOnChange : TNotifyEvent
        // IDbgWatchValueIntf
        function GetEvaluateFlags : TWatcheEvaluateFlags
        function GetDbgValConverter : ILazDbgValueConvertSelectorIntf
        function GetFirstIndexOffs : Int64
        function GetRepeatCount : Integer
        function GetValidity : TDebuggerDataState; override;
        procedure SetTypeInfo ( AValue : TDBGTypeBase )
        procedure SetValidity ( AValue : TDebuggerDataState )
        procedure SetValue ( AValue : String )

        function ResData : IDbgWatchDataIntf
        // new ResData for debugger to fill in
        procedure RequestData
        protected
        procedure DoBeginUpdating; override;
        procedure DoEndUpdating; override;
        protected
        function FindParentValue : TIdeLocalsValue; override;
        function GetResultData : TWatchResultData; override;
        function GetValue : String; override;
        public
        destructor Destroy; override;
        property OnChange : TNotifyEvent read FOnChange write FOnChange

    { TSubLocals }

    TSubLocals = class ( THistoryLocals ):
        private
        FOwnerLocals : TIDELocals
        protected
        function CreateEntry : TDbgEntityValue; override;
        function Add ( const AName : String ) : TIdeLocalsValue; overload;
        procedure SetSnapShot ( const AValue : TIDELocals ); override;
        function TopOwner : TIDELocals
        public
        constructor Create ( AThreadId , AStackFrame : Integer ; AOwnerLocals : TIDELocals )

    TCurrentLocalValue = class ( THistoryLocalValue ):

    { TCurrentLocals }

    TCurrentLocals = class ( specialize TDbgDataRequestTemplateBase < THistoryLocals , IDbgLocalsListIntf > , IDbgLocalsListIntf ):
        private
        FMonitor : TIdeLocalsMonitor
        FDataValidity : TDebuggerDataState
        private
        (* IDbgLocalsListIntf *)
        FCurrentResName : String
        FCurrentResData : TCurrentResData
        FCurrentResList : TRefCntObjList
        FCurrentValidity : TDebuggerDataState
        function GetStackFrame : Integer
        function GetThreadId : Integer
        procedure SetValidity ( AValue : TDebuggerDataState )
        function Add ( AName : String ) : IDbgWatchDataIntf; overload;
        protected
        procedure DoBeginUpdating; override;
        procedure DoEndUpdating; override;
        procedure FinishCurrentRes ( AnInUpdate : Boolean = False )
        function CreateEntry : TDbgEntityValue; override;
        procedure SetSnapShot ( const AValue : TIDELocals ); override;
        property SnapShot : TIDELocals read FSnapShot write SetSnapShot
        public
        constructor Create ( AMonitor : TIdeLocalsMonitor ; AThreadId , AStackFrame : Integer )
        destructor Destroy; override;
        function Count : Integer; override;
        procedure Add ( AnEntry : TDbgEntityValue ); override;
        function Add ( const AName : String ; AValue : TWatchResultData ) : TLocalsValue; override; overload;
        procedure SetDataValidity ( AValidity : TDebuggerDataState ); override;
        property Validity : TDebuggerDataState read FDataValidity

    { TLocalsList }

    { TIDELocalsList }

    TIDELocalsList = class ( TLocalsList ):
        private
        function GetEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIDELocals
        function GetEntryByIdx ( const AnIndex : Integer ) : TIDELocals
        protected
        function CreateEntry ( AThreadId , AStackFrame : Integer ) : TDbgEntityValuesList; override;
        procedure DoAssign ( AnOther : TDbgEntitiesThreadStackList ); override;
        procedure DoAdded ( AnEntry : TDbgEntityValuesList ); override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        public
        property EntriesByIdx [ const AnIndex : Integer ] : TIDELocals read GetEntryByIdx
        property Entries [ const AThreadId : Integer ; const AStackFrame : Integer ] : TIDELocals read GetEntry
        default

    { TCurrentLocalsList }

    TCurrentLocalsList = class ( TIDELocalsList ):
        private
        FMonitor : TIdeLocalsMonitor
        FSnapShot : TIDELocalsList
        procedure SetSnapShot ( const AValue : TIDELocalsList )
        protected
        procedure DoCleared; override;
        procedure DoAdded ( AnEntry : TDbgEntityValuesList ); override;
        function CreateEntry ( AThreadId , AStackFrame : Integer ) : TIDELocals; override;
        property SnapShot : TIDELocalsList read FSnapShot write SetSnapShot
        public
        constructor Create ( AMonitor : TIdeLocalsMonitor )

    { TIdeLocalsMonitor }

    TIdeLocalsMonitor = class ( TLocalsMonitor ):
        private
        FLocalsList : TLocalsList
        FSnapshots : TDebuggerDataSnapShotList
        FNotificationList : TDebuggerChangeNotificationList
        function GetCurrentLocalsList : TCurrentLocalsList
        function GetSnapshot ( AnID : Pointer ) : TIDELocalsList
        protected
        procedure DoStateEnterPause; override;
        procedure DoStateLeavePause; override;
        procedure DoStateLeavePauseClean; override;
        procedure InvalidateLocalValues; override;
        procedure NotifyChange ( ALocals : TCurrentLocals )
        procedure DoNewSupplier; override;
        procedure RequestData ( ALocals : TCurrentLocals )
        function CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject
        function CreateLocalsList : TLocalsList
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure AddNotification ( const ANotification : TLocalsNotification )
        procedure RemoveNotification ( const ANotification : TLocalsNotification )
        procedure NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean = False )
        procedure RemoveSnapshot ( AnID : Pointer )
        property LocalsList : TLocalsList read FLocalsList
        property CurrentLocalsList : TCurrentLocalsList read GetCurrentLocalsList
        property Snapshots [ AnID : Pointer ] : TIDELocalsList read GetSnapshot

    {%endregion   ^^^^^  Locals  ^^^^^   }

    {%region Line Info ************************************************************
 ******************************************************************************
 **                                                                          **
 **   L I N E   I N F O                                                      **
 **                                                                          **
 ******************************************************************************
 ******************************************************************************}

    { TIDELineInfo }

    TIDELineInfoNotification = class ( TDebuggerNotification ):
        private
        FOnChange : TIDELineInfoEvent
        public
        property OnChange : TIDELineInfoEvent read FOnChange write FOnChange

    TIDELineInfo = class ( TBaseLineInfo ):
        private
        FNotificationList : TList
        FMaster : TDBGLineInfo
        procedure LineInfoChanged ( const {%H-} ASender : TObject ; const ASource : String )
        procedure SetMaster ( const AMaster : TDBGLineInfo )
        protected
        function GetSource ( const AIndex : Integer ) : String; override;
        protected
        procedure NotifyChange ( ASource : String )
        public
        constructor Create
        destructor Destroy; override;
        procedure AddNotification ( const ANotification : TIDELineInfoNotification )
        procedure RemoveNotification ( const ANotification : TIDELineInfoNotification )
        function Count : Integer; override;
        function HasAddress ( const AIndex : Integer ; const ALine : Integer ) : Boolean; override;
        function GetInfo ( AAdress : TDbgPtr ; out ASource , ALine , AOffset : Integer ) : Boolean; override;
        function IndexOf ( const ASource : String ) : integer; override;
        procedure Request ( const ASource : String ); override;
        procedure Cancel ( const ASource : String ); override;
        property Master : TDBGLineInfo read FMaster write SetMaster

    {%endregion   ^^^^^  Line Info  ^^^^^   }

    {%region Register *************************************************************
 ******************************************************************************
 **                                                                          **
 **   R E G I S T E R S                                                      **
 **                                                                          **
 ******************************************************************************
 ******************************************************************************}

    TIdeRegistersMonitor = class

    TRegistersNotification = class ( TDebuggerChangeNotification ):
        public
        property OnChange

    { TIDERegisterValue }

    TIDERegisterValue = class ( TRegisterValue ):
        protected
        procedure DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ); override;
        procedure DoDisplayFormatChanged ( {%H-} AnOldFormat : TRegisterDisplayFormat ); override;

    { TIDERegisters }

    TIDERegisters = class ( TRegisters ):
        protected
        function CreateEntry : TDbgEntityValue; override;

    { TCurrentIDERegisters }

    TCurrentIDERegisters = class ( TIDERegisters ):
        private
        FMonitor : TIdeRegistersMonitor
        protected
        procedure DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ); override;
        public
        constructor Create ( AMonitor : TIdeRegistersMonitor ; AThreadId , AStackFrame : Integer )
        function Count : Integer; override;

    TIDERegistersList = class ( TRegistersList ):
        private
        //function GetEntry(const AThreadId: Integer; const AStackFrame: Integer): TIDERegisters;
        //function GetEntryByIdx(const AnIndex: Integer): TIDERegisters;
        protected
        //function CreateEntry(AThreadId, AStackFrame: Integer): TDbgEntityValuesList; override; // TIDERegisters
        //procedure DoAssign(AnOther: TDbgEntitiesThreadStackList); override; // Immutable
        // XML
        public
        //property EntriesByIdx[const AnIndex: Integer]: TIDERegisters read GetEntryByIdx;
        //property Entries[const AThreadId: Integer; const AStackFrame: Integer]: TIDERegisters
        //         read GetEntry; default;

    { TCurrentIDERegistersList }

    TCurrentIDERegistersList = class ( TIDERegistersList ):
        private
        FMonitor : TIdeRegistersMonitor
        protected
        procedure DoCleared; override;
        // TIDERegisters
        function CreateEntry ( AThreadId , AStackFrame : Integer ) : TRegisters; override;
        public
        constructor Create ( AMonitor : TIdeRegistersMonitor )

    { TIdeRegistersMonitor }

    TIdeRegistersMonitor = class ( TRegistersMonitor ):
        private
        FNotificationList : TDebuggerChangeNotificationList
        FFlags : set of ( rmNeedNotifyChange )
        function GetCurrentRegistersList : TCurrentIDERegistersList
        protected
        //procedure DoStateLeavePause; override;
        procedure DoStateEnterPause; override;
        procedure DoStateLeavePauseClean; override;
        procedure DoEndUpdate; override;
        procedure NotifyChange ( ARegisters : TCurrentIDERegisters )
        procedure DoNewSupplier; override;
        procedure RequestData ( ARegisters : TCurrentIDERegisters )
        //function CreateSnapshot(CreateEmpty: Boolean = False): TObject; override;
        function CreateRegistersList : TRegistersList; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure InvalidateItems
        procedure InvalidateRegisterValues; override;
        procedure AddNotification ( const ANotification : TRegistersNotification )
        procedure RemoveNotification ( const ANotification : TRegistersNotification )
        property CurrentRegistersList : TCurrentIDERegistersList read GetCurrentRegistersList
        //property  Snapshots[AnID: Pointer]: TIDERegistersList read GetSnapshot;

    {%endregion   ^^^^^  Register  ^^^^^   }

    {%region Callstack ************************************************************
 ******************************************************************************
 **                                                                          **
 **   C A L L S T A C K                                                      **
 **                                                                          **
 ******************************************************************************
 ******************************************************************************
 * The entries for the callstack are created on demand. This way when the     *
 * first entry is needed, it isn't required to create the whole stack         *
 *                                                                            *
 * TCallStackEntry needs to stay a readonly object so its data can be shared  *
 ******************************************************************************}

    { TCallStackNotification }

    TCallStackNotification = class ( TDebuggerChangeNotification ):
        public
        property OnChange
        property OnCurrent

    { TCallStackEntry }

    { TIdeCallStackEntry }

    TIdeCallStackEntry = class ( TCallStackEntry ):
        private
        FOwner : TIdeCallStack
        FUnitInfo : TDebuggerUnitInfo
        procedure SetUnitInfo ( AUnitInfo : TDebuggerUnitInfo )
        protected
        function GetUnitInfoProvider : TDebuggerUnitInfoProvider; virtual;
        protected
        function GetFunctionName : String; override;
        function GetSource : String; override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        public
        constructor Create ( const AIndex : Integer ; const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const AUnitInfo : TDebuggerUnitInfo ; const ALine : Integer ; AState : TDebuggerDataState = ddsValid ); overload;
        function CreateCopy : TCallStackEntry; override;
        procedure Assign ( AnOther : TCallStackEntry ); override;
        destructor Destroy; override;
        procedure Init ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const AUnitName , AClassName , AProcName , AFunctionArgs : String ; const ALine : Integer ; AState : TDebuggerDataState = ddsValid ); override;
        procedure Init ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const FileName , FullName : String ; const ALine : Integer ; AState : TDebuggerDataState = ddsValid ); override;
        // TODO need a way to call Changed on TCallStack or TThreads // corrently done in SetThreadState
        procedure ClearLocation; override;
        function IsCurrent : Boolean
        procedure MakeCurrent
        property UnitInfo : TDebuggerUnitInfo read FUnitInfo

    { TIdeCallStack }

    TIdeCallStack = class ( TCallStackBase ):
        private
        FList : TList
        protected
        function IndexError ( AIndex : Integer ) : TIdeCallStackEntry

        function GetEntryBase ( AIndex : Integer ) : TCallStackEntry; override;
        function GetRawEntries : TMap; override;
        function GetNewCurrentIndex : Integer; override;
        procedure Clear; virtual;
        function GetCountValidity : TDebuggerDataState; virtual;
        function GetCount : Integer; override;
        procedure SetCount ( {%H-} ACount : Integer ); override;
        function GetEntry ( AIndex : Integer ) : TIdeCallStackEntry; virtual;
        // must be added in correct order
        procedure AddEntry ( AnEntry : TIdeCallStackEntry ); virtual;
        procedure AssignEntriesTo ( AnOther : TIdeCallStack ); virtual;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        public
        procedure DoEntriesCreated; override;
        procedure DoEntriesUpdated; override;
        procedure SetCountValidity ( {%H-} AValidity : TDebuggerDataState ); override;
        procedure SetHasAtLeastCountInfo ( {%H-} AValidity : TDebuggerDataState ; {%H-} AMinCount : Integer = - 1 ); override;
        procedure SetCurrentValidity ( {%H-} AValidity : TDebuggerDataState ); override;
        public
        constructor Create
        function CreateCopy : TCallStackBase; override;
        destructor Destroy; override;
        procedure Assign ( AnOther : TCallStackBase ); override;
        procedure PrepareRange ( {%H-} AIndex , {%H-} ACount : Integer ); override;
        procedure ChangeCurrentIndex ( ANewIndex : Integer ); virtual;
        // Can be faster than getting the full count
        function HasAtLeastCount ( ARequiredMinCount : Integer ) : TNullableBool; virtual;
        function CountLimited ( ALimit : Integer ) : Integer; override;
        function HasEntry ( AIndex : Integer ) : Boolean; virtual;
        property Entries [ AIndex : Integer ] : TIdeCallStackEntry read GetEntry
        property CountValidity : TDebuggerDataState read GetCountValidity

    { TCallStackList }

    TIdeCallStackList = class ( TCallStackList ):
        private
        function GetEntry ( const AIndex : Integer ) : TIdeCallStack
        function GetEntryForThread ( const AThreadId : Integer ) : TIdeCallStack
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        public
        property Entries [ const AIndex : Integer ] : TIdeCallStack read GetEntry
        default
        property EntriesForThreads [ const AThreadId : Integer ] : TIdeCallStack read GetEntryForThread

    { TCurrentCallStack }

    TCurrentCallStack = class ( TIdeCallStack ):
        private
        FMonitor : TIdeCallStackMonitor
        FCountValidity , FAtLeastCountValidity : TDebuggerDataState
        FCurrentValidity : TDebuggerDataState
        FNewCurrentIndex : Integer
        FPreparing : Boolean
        FSnapShot : TIdeCallStack
        FEntries : TMap
        // list of created entries
        FCount , FAtLeastCount , FAtLeastCountOld : Integer
        FLowestUnknown , FHighestUnknown : Integer
        FCountChangedNotifyList : TMethodList
        procedure SetSnapShot ( const AValue : TIdeCallStack )
        protected
        function GetCurrent : Integer; override;
        procedure SetCurrent ( AValue : Integer ); override;
        procedure Clear; override;
        function GetCount : Integer; override;
        function GetCountValidity : TDebuggerDataState; override;
        procedure SetCount ( ACount : Integer ); override;
        function GetEntry ( AIndex : Integer ) : TIdeCallStackEntry; override;
        procedure AddEntry ( AnEntry : TIdeCallStackEntry ); override;
        procedure AssignEntriesTo ( AnOther : TIdeCallStack ); override;
        function GetRawEntries : TMap; override;
        function GetLowestUnknown : Integer; override;
        function GetHighestUnknown : Integer; override;
        function GetNewCurrentIndex : Integer; override;
        procedure AddCountChangedNotification ( ANotification : TNotifyEvent )
        procedure RemoveCountChangedNotification ( ANotification : TNotifyEvent )
        public
        constructor Create ( AMonitor : TIdeCallStackMonitor )
        destructor Destroy; override;
        procedure Assign ( AnOther : TCallStackBase ); override;
        procedure PrepareRange ( AIndex , ACount : Integer ); override;
        procedure ChangeCurrentIndex ( ANewIndex : Integer ); override;
        procedure DoEntriesCreated; override;
        procedure DoEntriesUpdated; override;
        function HasAtLeastCount ( ARequiredMinCount : Integer ) : TNullableBool; override;
        function HasEntry ( AIndex : Integer ) : Boolean; override;
        property NewCurrentIndex : Integer read FNewCurrentIndex
        property SnapShot : TIdeCallStack read FSnapShot write SetSnapShot
        public
        procedure SetCountValidity ( AValidity : TDebuggerDataState ); override;
        procedure SetHasAtLeastCountInfo ( AValidity : TDebuggerDataState ; AMinCount : Integer = - 1 ); override;
        procedure SetCurrentValidity ( AValidity : TDebuggerDataState ); override;

    { TCurrentCallStackList }

    TCurrentCallStackList = class ( TIdeCallStackList ):
        private
        FMonitor : TIdeCallStackMonitor
        FSnapShot : TIdeCallStackList
        procedure SetSnapShot ( const AValue : TIdeCallStackList )
        protected
        function NewEntryForThread ( const AThreadId : Integer ) : TCallStackBase; override;
        property SnapShot : TIdeCallStackList read FSnapShot write SetSnapShot
        public
        constructor Create ( AMonitor : TIdeCallStackMonitor )

    { TIdeCallStackMonitor }

    TIdeCallStackMonitor = class ( TCallStackMonitor ):
        private
        FDebugger : TDebuggerIntf
        FSnapshots : TDebuggerDataSnapShotList
        FNotificationList : TDebuggerChangeNotificationList
        FUnitInfoProvider : TDebuggerUnitInfoProvider
        procedure CallStackClear ( Sender : TObject )
        function GetCurrentCallStackList : TCurrentCallStackList
        function GetSnapshot ( AnID : Pointer ) : TIdeCallStackList
        protected
        procedure DoStateEnterPause; override;
        procedure DoStateLeavePause; override;
        procedure DoStateLeavePauseClean; override;
        procedure DoModified; override;
        procedure RequestCount ( ACallstack : TIdeCallStack )
        procedure RequestAtLeastCount ( ACallstack : TIdeCallStack ; ARequiredMinCount : Integer )
        procedure RequestCurrent ( ACallstack : TIdeCallStack )
        procedure RequestEntries ( ACallstack : TIdeCallStack )
        procedure UpdateCurrentIndex
        procedure DoNewSupplier; override;
        function CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject
        function CreateCallStackList : TCallStackList; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure AddNotification ( const ANotification : TCallStackNotification )
        procedure RemoveNotification ( const ANotification : TCallStackNotification )
        procedure NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean = False )
        procedure RemoveSnapshot ( AnID : Pointer )
        procedure NotifyChange
        // (sender)
        procedure NotifyCurrent
        property CurrentCallStackList : TCurrentCallStackList read GetCurrentCallStackList
        property Snapshots [ AnID : Pointer ] : TIdeCallStackList read GetSnapshot
        // Provided by DebugBoss, to map files to packages or project
        property UnitInfoProvider : TDebuggerUnitInfoProvider read FUnitInfoProvider write FUnitInfoProvider
        property Debugger : TDebuggerIntf read FDebugger write FDebugger

    {%endregion   ^^^^^  Callstack  ^^^^^   }

    {%region      *****  Disassembler  *****   }
    (******************************************************************************)
    (******************************************************************************)
    (**                                                                          **)
    (**   D I S A S S E M B L E R                                                **)
    (**                                                                          **)
    (******************************************************************************)
    (******************************************************************************)

    { TIDEDisassemblerNotification }

    TIDEDisassemblerNotification = class ( TDebuggerNotification ):
        private
        FOnChange : TNotifyEvent
        public
        property OnChange : TNotifyEvent read FOnChange write FOnChange

    TIDEDisassembler = class ( TBaseDisassembler ):
        private
        FNotificationList : TList
        FMaster : TDBGDisassembler
        FInChange : Boolean
        procedure DisassemblerChanged ( Sender : TObject )
        procedure SetMaster ( AMaster : TDBGDisassembler )
        protected
        procedure DoChanged; override;
        function InternalGetEntry ( AIndex : Integer ) : TDisassemblerEntry; override;
        function InternalGetEntryPtr ( AIndex : Integer ) : PDisassemblerEntry; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure AddNotification ( const ANotification : TIDEDisassemblerNotification )
        procedure RemoveNotification ( const ANotification : TIDEDisassemblerNotification )
        procedure Clear; override;
        function PrepareRange ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : Boolean; override;
        property Master : TDBGDisassembler read FMaster write SetMaster

    {%endregion   ^^^^^  Disassembler  ^^^^^   }

    {%region Threads **************************************************************
 ******************************************************************************
 **                                                                          **
 **   T H R E A D S                                                          **
 **                                                                          **
 ******************************************************************************
 ******************************************************************************}

    { TThreadsNotification }

    TThreadsNotification = class ( TDebuggerChangeNotification ):
        public
        property OnChange
        // fires for all changes (incl OnCurrent)
        property OnCurrent

    TIdeThreadEntry = class
    TIdeThreads = class

    { TIdeThreadFrameEntry }

    TIdeThreadFrameEntry = class ( TIdeCallStackEntry ):
        private
        FThread : TIdeThreadEntry
        protected
        function GetUnitInfoProvider : TDebuggerUnitInfoProvider; override;
        public
        function CreateCopy : TCallStackEntry; override;

    { TThreadEntry }

    { TIdeThreadEntry }

    TIdeThreadEntry = class ( TThreadEntry ):
        private
        FThreadOwner : TIdeThreads
        function GetTopFrame : TIdeThreadFrameEntry
        protected
        function CreateStackEntry : TCallStackEntry; override;
        function GetUnitInfoProvider : TDebuggerUnitInfoProvider
        procedure SetThreadState ( AValue : TDbgThreadState ); override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ); reintroduce;
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ); reintroduce;
        public
        procedure SetThreadStateOnly ( AValue : TDbgThreadState ); override;
        function CreateCopy : TThreadEntry; override;
        property TopFrame : TIdeThreadFrameEntry read GetTopFrame

    { TIdeThreads }

    TIdeThreads = class ( TThreads ):
        private
        function GetEntry ( const AnIndex : Integer ) : TIdeThreadEntry
        function GetEntryById ( const AnID : Integer ) : TIdeThreadEntry
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        public
        function CreateEntry ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const FileName , FullName : String ; const ALine : Integer ; const AThreadId , AThreadTargetId : Integer ; const AThreadName : String ; const AThreadState : TDbgThreadState ; AState : TDebuggerDataState = ddsValid ; AThreadNum : Integer = 0 ) : TThreadEntry; override;
        procedure SetValidity ( {%H-} AValidity : TDebuggerDataState ); override;
        property Entries [ const AnIndex : Integer ] : TIdeThreadEntry read GetEntry
        default
        property EntryById [ const AnID : Integer ] : TIdeThreadEntry read GetEntryById

    { TCurrentThreads }

    TCurrentThreads = class ( TIdeThreads ):
        private
        FMonitor : TIdeThreadsMonitor
        FDataValidity : TDebuggerDataState
        FSnapShot : TIdeThreads
        procedure SetSnapShot ( const AValue : TIdeThreads )
        protected
        Paused : Boolean
        // Todo: introduce Supplie.ReadyForRequest
        procedure SetCurrentThreadId ( AValue : Integer ); override;
        property SnapShot : TIdeThreads read FSnapShot write SetSnapShot
        public
        constructor Create ( AMonitor : TIdeThreadsMonitor )
        function Count : Integer; override;
        procedure Clear; override;
        function CreateEntry ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const FileName , FullName : String ; const ALine : Integer ; const AThreadId , AThreadTargetId : Integer ; const AThreadName : String ; const AThreadState : TDbgThreadState ; AState : TDebuggerDataState = ddsValid ; AThreadNum : Integer = 0 ) : TThreadEntry; override;
        procedure SetValidity ( AValidity : TDebuggerDataState ); override;

    { TIdeThreadsMonitor }

    TIdeThreadsMonitor = class ( TThreadsMonitor ):
        private
        FSnapshots : TDebuggerDataSnapShotList
        FUnitInfoProvider : TDebuggerUnitInfoProvider
        FNotificationList : TDebuggerChangeNotificationList
        function GetCurrentThreads : TCurrentThreads
        function GetSnapshot ( AnID : Pointer ) : TIdeThreads
        protected
        procedure DoModified; override;
        procedure DoStateEnterPause; override;
        procedure DoStateLeavePause; override;
        procedure DoStateLeavePauseClean; override;
        procedure DoNewSupplier; override;
        procedure Changed
        procedure RequestData
        function CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject
        function CreateThreads : TThreads; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure AddNotification ( const ANotification : TThreadsNotification )
        procedure RemoveNotification ( const ANotification : TThreadsNotification )
        procedure NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean = False )
        procedure RemoveSnapshot ( AnID : Pointer )
        procedure ChangeCurrentThread ( ANewId : Integer )
        procedure CurrentChanged
        property CurrentThreads : TCurrentThreads read GetCurrentThreads
        property Snapshots [ AnID : Pointer ] : TIdeThreads read GetSnapshot
        // Provided by DebugBoss, to map files to packages or project
        property UnitInfoProvider : TDebuggerUnitInfoProvider read FUnitInfoProvider write FUnitInfoProvider

    {%endregion   ^^^^^  Threads  ^^^^^   }

    {%region   *****  Snapshots  *****   }

    TSnapshotNotification = class ( TDebuggerChangeNotification ):
        public
        property OnChange
        // fires for all changes (incl OnCurrent)
        property OnCurrent

    { TSnapshot }

    TSnapshot = class ( TRefCountedObject ):
        private
        FLocation : TDBGLocationRec
        FTimeStamp : TDateTime
        FSnapMgr : TSnapshotManager
        function GetLocationAsText : String
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil )
        public
        constructor Create ( ASnapMgr : TSnapshotManager )
        destructor Destroy; override;
        property TimeStamp : TDateTime read FTimeStamp
        property Location : TDBGLocationRec read FLocation write FLocation
        property LocationAsText : String read GetLocationAsText
        public
        procedure AddToSnapshots
        procedure AddToHistory
        procedure RemoveFromSnapshots
        procedure RemoveFromHistory
        function IsCurrent : Boolean
        function IsHistory : Boolean
        function IsSnapshot : Boolean

    { TSnapshotList }

    TSnapshotList = class ( TRefCntObjList ):
        private
        function Get ( Index : Integer ) : TSnapshot
        procedure Put ( Index : Integer ; const AValue : TSnapshot )
        public
        property Items [ Index : Integer ] : TSnapshot read Get write Put
        default

    { TSnapshotManager }
    TSnapshotManagerRequestedFlags = set of ( smrThreads , smrCallStack , smrLocals , smrWatches )

    TSnapshotManager = class:
        private
        FDebugger : TDebuggerIntf
        FNotificationList : TDebuggerChangeNotificationList
        FLocals : TIdeLocalsMonitor
        FWatches : TIdeWatchesMonitor
        FCallStack : TIdeCallStackMonitor
        FCallStackNotification : TCallStackNotification
        FThreads : TIdeThreadsMonitor
        procedure SetCallStack ( AValue : TIdeCallStackMonitor )
        procedure DoCallStackChanged ( Sender : TObject )
        private
        FActive : Boolean
        FForcedIdle : Boolean
        FUnitInfoProvider : TDebuggerUnitInfoProvider
        FUpdateLock : Integer
        FUpdateFlags : set of ( ufSnapChanged , ufSnapCurrent , ufInDebuggerIdle )
        FCurrentState : TDBGState
        FRequestsDone : TSnapshotManagerRequestedFlags
        FCurrentSnapshot : TSnapshot
        // snapshot for current pause. Not yet in list
        procedure SetActive ( const AValue : Boolean )
        procedure SetDebugger ( AValue : TDebuggerIntf )
        protected
        FHistoryCapacity : Integer
        FHistoryIndex : Integer
        FHistoryList : TSnapshotList
        FHistorySelected : Boolean
        function GetHistoryEntry ( AIndex : Integer ) : TSnapshot
        procedure SetHistoryIndex ( const AValue : Integer )
        procedure SetHistorySelected ( AValue : Boolean )
        procedure CreateHistoryEntry
        procedure RemoveHistoryEntry ( AIndex : Integer )
        procedure RemoveHistoryEntry ( ASnapShot : TSnapshot )
        procedure RemoveHistoryEntryFromMonitors ( AnEntry : TSnapshot )
        protected
        FSnapshotIndex : Integer
        FSnapshotList : TSnapshotList
        FSnapshotSelected : Boolean
        function GetSnapshotEntry ( AIndex : Integer ) : TSnapshot
        procedure SetSnapshotIndex ( const AValue : Integer )
        procedure SetSnapshotSelected ( AValue : Boolean )
        procedure AddSnapshotEntry ( ASnapShot : TSnapshot )
        procedure RemoveSnapshotEntry ( ASnapShot : TSnapshot )
        procedure AddHistoryEntry ( ASnapShot : TSnapshot )
        protected
        procedure DoSnapShotDestroy ( ASnapShot : TSnapshot )
        procedure BeginUpdate
        procedure EndUpdate
        procedure DoChanged
        procedure DoCurrent
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string )
        public
        constructor Create
        destructor Destroy; override;
        procedure AddNotification ( const ANotification : TSnapshotNotification )
        procedure RemoveNotification ( const ANotification : TSnapshotNotification )
        procedure DoStateChange ( const AOldState : TDBGState )
        procedure DoDebuggerIdle ( AForce : Boolean = False )
        property Active : Boolean read FActive write SetActive
        public
        function SelectedId : Pointer
        function SelectedEntry : TSnapshot
        procedure Clear
        procedure ClearHistory
        procedure ClearSnapshots
        function GetAsXML : String
        procedure SetFromXML ( aXML : String )
        property Current : TSnapshot read FCurrentSnapshot
        public
        property HistoryIndex : Integer read FHistoryIndex write SetHistoryIndex
        property HistoryCapacity : Integer read FHistoryCapacity write FHistoryCapacity
        property HistorySelected : Boolean read FHistorySelected write SetHistorySelected
        property History : TSnapshotList read FHistoryList
        public
        property SnapshotIndex : Integer read FSnapshotIndex write SetSnapshotIndex
        property SnapshotSelected : Boolean read FSnapshotSelected write SetSnapshotSelected
        property Snapshots : TSnapshotList read FSnapshotList
        public
        property Locals : TIdeLocalsMonitor read FLocals write FLocals
        property Watches : TIdeWatchesMonitor read FWatches write FWatches
        property CallStack : TIdeCallStackMonitor read FCallStack write SetCallStack
        property Threads : TIdeThreadsMonitor read FThreads write FThreads
        property Debugger : TDebuggerIntf read FDebugger write SetDebugger
        property UnitInfoProvider : TDebuggerUnitInfoProvider read FUnitInfoProvider write FUnitInfoProvider
    {%endregion   ^^^^^  Snapshots  ^^^^^   }

    {%region Signals / Exceptions *************************************************}
    (******************************************************************************)
    (**                                                                          **)
    (**   S I G N A L S  and  E X C E P T I O N S                                **)
    (**                                                                          **)
    (******************************************************************************)
    (******************************************************************************)

    { TIDESignal }

    TIDESignal = class ( TBaseSignal ):
        private
        FMaster : TDBGSignal
        protected
        procedure AssignTo ( Dest : TPersistent ); override;
        public
        procedure LoadFromXMLConfig ( const {%H-} AXMLConfig : TXMLConfig ; const {%H-} APath : string )
        procedure SaveToXMLConfig ( const {%H-} AXMLConfig : TXMLConfig ; const {%H-} APath : string )
        procedure ResetMaster

    { TIDESignals }

    TIDESignals = class ( TBaseSignals ):
        private
        FMaster : TDBGSignals
        procedure SetMaster ( const AValue : TDBGSignals )
        function GetItem ( const AIndex : Integer ) : TIDESignal
        procedure SetItem ( const AIndex : Integer ; const AValue : TIDESignal )
        protected
        procedure AddDefault
        public
        constructor Create
        procedure Reset; override;
        function Add ( const AName : String ; AID : Integer ) : TIDESignal
        function Find ( const AName : String ) : TIDESignal
        property Master : TDBGSignals read FMaster write SetMaster
        public
        procedure LoadFromXMLConfig ( const {%H-} AXMLConfig : TXMLConfig ; const {%H-} APath : string )
        procedure SaveToXMLConfig ( const {%H-} AXMLConfig : TXMLConfig ; const {%H-} APath : string )
        property Items [ const AIndex : Integer ] : TIDESignal read GetItem write SetItem
        default

    TIDEExceptions = class
    TIDEException = class

    TIDEExceptionsEvent = procedure ( const ASender : TIDEExceptions ; const AnException : TIDEException ) of object

    TIDEExceptionsNotification = class ( TDebuggerNotification ):
        private
        FOnAdd : TIDEExceptionsEvent
        FOnUpdate : TIDEExceptionsEvent
        //Item will be nil in case all items need to be updated
        FOnRemove : TIDEExceptionsEvent
        public
        property OnAdd : TIDEExceptionsEvent read FOnAdd write FOnAdd
        property OnUpdate : TIDEExceptionsEvent read FOnUpdate write FOnUpdate
        property OnRemove : TIDEExceptionsEvent read FOnRemove write FonRemove

    { TIDEException }
    TIDEException = class ( TIdeTracePoint , IDbgExceptionHandler ):
        private
        FName : String

        function GetName : String
        protected
        // return the exception class name
        function GetSource : String; override;
        procedure SetCollection ( Value : TCollection ); override;
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure DoExceptionHit ( var AContinue : Boolean ; out ANeedInternalPause : boolean ; const AnExceptTargetInfo : IDbgTargetExceptionInfo )
        public
        constructor Create ( ACollection : TCollection ); override;
        procedure LoadFromXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ; const OnGetGroup : TOnGetGroupByName )
        procedure SaveToXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string )
        procedure SetName ( const AValue : String ); override;
        procedure ResetHitCount

        property Name : String read GetName write SetName

    { TIDEExceptions }

    TIDEExceptions = class ( TBaseBreakPoints , IDbgExceptionHandlerList ):
        private
        FEventLogHandler : TDebuggerEventLogInterface
        FIgnoreAll : Boolean
        FNotificationList : TList
        FOnBreakPointHit : TDebuggerBreakPointHitEvent

        function GetItem ( const AIndex : Integer ) : TIDEException
        procedure SetItem ( const AIndex : Integer ; const AValue : TIDEException )
        function GetIgnoreAllExceptions : Boolean
        protected
        procedure AssignTo ( Dest : TPersistent ); override;
        // TProjectExceptions
        procedure SetIgnoreAll ( const AValue : Boolean ); virtual;
        procedure AddDefault
        procedure ClearExceptions

        // called when a breakpoint is added
        procedure NotifyAdd ( const AnException : TIDEException ); virtual;
        // called by breakpoint when destructed
        procedure NotifyRemove ( const AnException : TIDEException ); virtual;
        procedure Update ( Item : TCollectionItem ); override;
        public
        function Add ( const AName : String ; AnUpdating : boolean = False ) : TIDEException
        function Find ( const AName : String ) : IDbgExceptionHandler
        function FindExceptionHandler ( const AnExceptTargetInfo : IDbgTargetExceptionInfo ) : IDbgExceptionHandler
        function FindItem ( const AName : String ) : TIDEException
        procedure AddIfNeeded ( AName : string )
        procedure Reset
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; reintroduce;
        procedure ResetHitCounts
        procedure AddNotification ( const ANotification : TIDEExceptionsNotification )
        procedure RemoveNotification ( const ANotification : TIDEExceptionsNotification )

        procedure LoadFromXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ; const OnGetGroup : TOnGetGroupByName )
        procedure SaveToXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string )
        property Items [ const AIndex : Integer ] : TIDEException read GetItem write SetItem
        default
        property IgnoreAll : Boolean read FIgnoreAll write SetIgnoreAll

        property EventLogHandler : TDebuggerEventLogInterface read FEventLogHandler write FEventLogHandler
        property OnBreakPointHit : TDebuggerBreakPointHitEvent read FOnBreakPointHit write FOnBreakPointHit
        // Fires when the program is paused at a breakpoint
    {%endregion   ^^^^^  Signals / Exceptions  ^^^^^   }

    (******************************************************************************)
    (******************************************************************************)
    (**                                                                          **)
    (**   D E B U G G E R                                                        **)
    (**                                                                          **)
    (******************************************************************************)
    (******************************************************************************)

    TIdeDebugManagerIntf = class ( TBaseDebugManagerIntf ):
        protected
        FCallStack : TIdeCallStackMonitor
        FLocals : TIdeLocalsMonitor
        FWatches : TIdeWatchesMonitor
        FThreads : TIdeThreadsMonitor
        FSnapshots : TSnapshotManager
        FCurrentWatches : TCurrentWatches

        function GetState : TDBGState; virtual; abstract;
        public
        property State : TDBGState read GetState
        // The current state of the debugger
        property CallStack : TIdeCallStackMonitor read FCallStack
        property Locals : TIdeLocalsMonitor read FLocals
        property Watches : TIdeWatchesMonitor read FWatches
        property Threads : TIdeThreadsMonitor read FThreads
        property Snapshots : TSnapshotManager read FSnapshots
        property CurrentWatches : TCurrentWatches read FCurrentWatches
        // for the hint

    TDBGEventRec = packed record:
        case Boolean of False : ( Category : Word ; EventType : Word )
        True : ( Ptr : Pointer )

    { TDebugger }

    TDebugger = class ( TDebuggerIntf ):

const
    //    'SendSignal'
    DBGCommandNames : array [ TDBGCommand ] of string = ( 'Run' , 'Pause' , 'Stop' , 'StepOver' , 'StepInto' , 'StepOut' , 'StepTo' , 'ContinueLastStep' , 'RunTo' , 'Jumpto' , 'Attach' , 'AttachToExecStarter' , 'Detach' , 'Break' , 'Watch' , 'Local' , 'Evaluate' , 'Modify' , 'Environment' , 'SetStackFrame' , 'Disassemble' , 'StepOverInstr' , 'StepIntoInstr' , 'SendConsoleInput' )

    DBGStateNames : array [ TDBGState ] of string = ( 'None' , 'Idle' , 'Stop' , 'Pause' , 'InternalPause' , 'Init' , 'Run' , 'Error' , 'Destroying' )

    DBGBreakPointActionNames : array [ TIDEBreakPointAction ] of string = ( 'Stop' , 'EnableGroup' , 'DisableGroup' , 'LogMessage' , 'EvalExpression' , 'LogCallStack' , 'TakeSnapshot' )

function DBGCommandNameToCommand ( const s : string ) : TDBGCommand
function DBGBreakPointActionNameToAction ( const s : string ) : TIDEBreakPointAction

function dbgs ( AFlag : TDebuggerLocationFlag ) : String; overload;
function dbgs ( AFlags : TDebuggerLocationFlags ) : String; overload;
function HasConsoleSupport : Boolean
(******************************************************************************)
(******************************************************************************)
(******************************************************************************)
(******************************************************************************)

implementation

var
    DBG_VERBOSE , DBG_BREAKPOINT , DBG_DATA_MONITORS , DBG_LOCATION_INFO : PLazLoggerLogGroup

function dbgs ( AFlag : TDebuggerLocationFlag ) : String:
    writestr ( Result {%H-} , AFlag )

function dbgs ( AFlags : TDebuggerLocationFlags ) : String:
    var
        i : TDebuggerLocationFlag
    Result := ''
    for i := low ( TDebuggerLocationFlags ) to high ( TDebuggerLocationFlags ) do:
        if i in AFlags then:
            if Result <> '' then:
                Result := Result + ', '
            Result := Result + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

function dbgs ( AFlag : TCurrentResData . TCurrentResDataFlag ) : String:
    writestr ( Result {%H-} , AFlag )

function dbgs ( AFlags : TCurrentResData . TCurrentResDataFlags ) : String:
    var
        i : TCurrentResData . TCurrentResDataFlag
    Result := ''
    for i := low ( TCurrentResData . TCurrentResDataFlags ) to high ( TCurrentResData . TCurrentResDataFlags ) do:
        if i in AFlags then:
            if Result <> '' then:
                Result := Result + ', '
            Result := Result + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

function HasConsoleSupport : Boolean:
    (* Windows is deliberately tested for separately rather than by defining
     DBG_ENABLE_TERMINAL for it. That define also guards the pseudo-terminal
     code, which is a Unix pty and does not build here; the console dialog
     itself has no such dependency and compiles on Windows already. *)
    {$IF defined(DBG_ENABLE_TERMINAL) or defined(MSWINDOWS)}
    Result := True
    {$ELSE}
    Result := False
    {$ENDIF}

function DBGCommandNameToCommand ( const s : string ) : TDBGCommand:
    for Result := Low ( TDBGCommand ) to High ( TDBGCommand ) do:
        if AnsiCompareText ( s , DBGCommandNames [ Result ] ) = 0 then:
            exit
    Result := dcStop

function DBGBreakPointActionNameToAction ( const s : string ) : TIDEBreakPointAction:
    for Result := Low ( TIDEBreakPointAction ) to High ( TIDEBreakPointAction ) do:
        if AnsiCompareText ( s , DBGBreakPointActionNames [ Result ] ) = 0 then:
            exit
    Result := bpaStop

{ TIdeThreadFrameEntry }

function TIdeThreadFrameEntry . GetUnitInfoProvider : TDebuggerUnitInfoProvider:
    assert ( FThread <> nil , 'FThread <> nil' )
    Result := FThread . GetUnitInfoProvider

function TIdeThreadFrameEntry . CreateCopy : TCallStackEntry:
    Result := TIdeThreadFrameEntry . Create
    Result . Assign ( Self )

{ TIDEBreakPointGroupList }

function TIDEBreakPointGroupList . GetItem ( AIndex : Integer ) : TIDEBreakPointGroup:
    Result := TIDEBreakPointGroup ( FList [ AIndex ] )

constructor TIDEBreakPointGroupList . Create ( AOwner : TIdeTracePoint ):
    FList := TFPList . Create
    FOwner := AOwner

destructor TIDEBreakPointGroupList . Destroy:
    inherited Destroy
    FList . Free

procedure TIDEBreakPointGroupList . Assign ( ASrc : TIDEBreakPointGroupList ):
    var
        i : Integer
    Clear
    for i := 0 to ASrc . Count - 1 do:
        Add ( ASrc [ i ] )

procedure TIDEBreakPointGroupList . Clear:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . RemoveReference ( Self )
    FList . Clear

function TIDEBreakPointGroupList . Add ( const AGroup : TIDEBreakPointGroup ) : Integer:
    if ( AGroup = nil ) or ( IndexOf ( AGroup ) >= 0 ) then:
        exit ( - 1 )
    Result := FList . Add ( AGroup )
    AGroup . AddReference ( Self )
    FOwner . DoChanged

procedure TIDEBreakPointGroupList . Remove ( const AGroup : TIDEBreakPointGroup ):
    if ( AGroup = nil ) then:
        exit
    AGroup . RemoveReference ( Self )
    if ( IndexOf ( AGroup ) < 0 ) then:
        exit
    FList . Remove ( AGroup )
    FOwner . DoChanged

function TIDEBreakPointGroupList . IndexOf ( const AGroup : TIDEBreakPointGroup ) : Integer:
    Result := FList . IndexOf ( AGroup )

function TIDEBreakPointGroupList . Count : Integer:
    Result := FList . Count

{ TDebuggerUnitInfoProvider }

function TDebuggerUnitInfoProvider . GetInfo ( Index : Integer ) : TDebuggerUnitInfo:
    Result := FList . Items [ Index ]

constructor TDebuggerUnitInfoProvider . Create:
    FList := TDebuggerUnitInfoList . Create
    FLoader := TDebuggerUnitInfo . Create ( '' , '' )

destructor TDebuggerUnitInfoProvider . Destroy:
    FList . Clear
    inherited Destroy
    FreeAndNil ( FLoader )
    FreeAndNil ( FList )

procedure TDebuggerUnitInfoProvider . Clear:
    FList . Clear

function TDebuggerUnitInfoProvider . GetUnitInfoFor ( const AFileName : String ; const AFullFileName : String ) : TDebuggerUnitInfo:
    var
        i : Integer
    i := FList . Count - 1
    while i >= 0 do:
        if ( not ( dlfSearchByFunctionName in FList [ i ] . Flags ) ) and FList [ i ] . IsEqual ( AFileName , AFullFileName ) then:
            debugln ( DBG_LOCATION_INFO , [ 'TDebuggerLocationProvider.GetLocationInfoFor Found entry for: ' , AFileName , ' / ' , AFullFileName ] )
            exit ( FList [ i ] )
        dec ( i )
    Result := TDebuggerUnitInfo . Create ( AFileName , AFullFileName )
    FList . Add ( Result )
    debugln ( DBG_LOCATION_INFO , [ 'TDebuggerLocationProvider.GetLocationInfoFor Created new entry (Cnt=' , FList . Count , ') for: ' , AFileName , ' / ' , AFullFileName ] )

function TDebuggerUnitInfoProvider . GetUnitInfoByFunction ( const AUnitName , AClassName , AFunctionName , AFunctionArgs : String ) : TDebuggerUnitInfo:
    var
        i : Integer
    i := FList . Count - 1
    while i >= 0 do:
        if ( dlfSearchByFunctionName in FList [ i ] . Flags ) and FList [ i ] . IsEqual ( AUnitName , AClassName , AFunctionName , AFunctionArgs ) then:
            debugln ( DBG_LOCATION_INFO , [ 'TDebuggerLocationProvider.GetLocationInfoFor Found entry for: ' , AUnitName , ' / ' , AClassName , ' / ' , AFunctionName ] )
            exit ( FList [ i ] )
        dec ( i )
    Result := TDebuggerUnitInfo . Create ( AUnitName , AClassName , AFunctionName , AFunctionArgs )
    FList . Add ( Result )
    debugln ( DBG_LOCATION_INFO , [ 'TDebuggerLocationProvider.GetLocationInfoFor Created new entry (Cnt=' , FList . Count , ') for: ' , AUnitName , ' / ' , AClassName , ' / ' , AFunctionName ] )

function TDebuggerUnitInfoProvider . IndexOf ( AnInfo : TDebuggerUnitInfo ; AddIfNotExists : Boolean ) : Integer:
    Result := FList . Count - 1
    while Result >= 0 do:
        if FList [ Result ] . IsEqual ( AnInfo ) then:
            exit
        dec ( Result )
    if AddIfNotExists then:
        Result := FList . Add ( AnInfo )

function TDebuggerUnitInfoProvider . Count : integer:
    Result := FList . Count

procedure TDebuggerUnitInfoProvider . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    var
        i , c : Integer
        Item : TDebuggerUnitInfo
    c := AConfig . GetValue ( APath + 'UnitInfoCount' , 0 )
    for i := 0 to c - 1 do:
        Item := TDebuggerUnitInfo . Create ( '' , '' )
        Item . LoadDataFromXMLConfig ( AConfig , APath + 'UnitInfo_' + IntToStr ( i ) + '/' )
        FList . Add ( Item )

procedure TDebuggerUnitInfoProvider . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    var
        i : Integer
    AConfig . SetValue ( APath + 'UnitInfoCount' , FList . Count )
    for i := 0 to FList . Count - 1 do:
        FList [ i ] . SaveDataToXMLConfig ( AConfig , APath + 'UnitInfo_' + IntToStr ( i ) + '/' )

{ TDebuggerUnitInfoList }

function TDebuggerUnitInfoList . GetInfo ( Index : Integer ) : TDebuggerUnitInfo:
    Result := TDebuggerUnitInfo ( inherited Items [ Index ] )

procedure TDebuggerUnitInfoList . PutInfo ( Index : Integer ; AValue : TDebuggerUnitInfo ):
    inherited Items [ Index ] := AValue

{ TDebuggerUnitInfo }

function TDebuggerUnitInfo . GetFileName : String:
    Result := FFileName

function TDebuggerUnitInfo . GetDbgFullName : String:
    Result := FDbgFullName

function TDebuggerUnitInfo . GetLocationFullFile : String:
    Result := FLocationFullFile

function TDebuggerUnitInfo . GetLocationName : String:
    Result := FLocationName

function TDebuggerUnitInfo . GetLocationOwnerName : String:
    Result := FLocationOwnerName

function TDebuggerUnitInfo . GetLocationType : TDebuggerLocationType:
    Result := FLocationType

procedure TDebuggerUnitInfo . SetLocationFullFile ( AValue : String ):
    FLocationFullFile := AValue

procedure TDebuggerUnitInfo . SetLocationType ( AValue : TDebuggerLocationType ):
    FLocationType := AValue

constructor TDebuggerUnitInfo . Create ( const AFileName : String ; const AFullFileName : String ):
    inherited Create
    FFileName := AFileName
    FDbgFullName := TrimFilename ( AFullFileName )
    FLocationType := dltUnknown

constructor TDebuggerUnitInfo . Create ( const AUnitName , AClassName , AFunctionName , AFunctionArgs : String ):
    inherited Create
    include ( FFlags , dlfSearchByFunctionName )
    FUnitName := AUnitName
    FSrcClassName := AClassName
    FFunctionName := AFunctionName
    FFunctionArgs := AFunctionArgs
    FLocationType := dltUnknown

function TDebuggerUnitInfo . DebugText : String:
    var
        s : String
    writestr ( s {%H-} , FLocationType )
    Result := ' FileName="' + FFileName + '" ' + 'DbgFullName="' + FDbgFullName + '" ' + 'UnitName="' + FUnitName + '" ' + 'ClassName="' + FSrcClassName + '" ' + 'FunctionName="' + FFunctionName + '" ' + 'Flags="' + dbgs ( FFlags ) + '" ' + 'LocationName="' + FLocationName + '" ' + 'LocationOwnerName="' + FLocationOwnerName + '" ' + 'LocationFullFile="' + FLocationFullFile + '" ' + 'LocationType="' + s + '"' + 'FunctionArgs"' + FFunctionArgs + '" '

function TDebuggerUnitInfo . IsEqual ( const AFileName : String ; const AFullFileName : String ) : boolean:
    Result := ( FFileName = AFileName ) and ( FDbgFullName = AFullFileName )

function TDebuggerUnitInfo . IsEqual ( const AUnitName , AClassName , AFunctionName , AFunctionArgs : String ) : boolean:
    Result := ( FUnitName = AUnitName ) and ( FSrcClassName = AClassName ) and ( FFunctionName = AFunctionName ) and ( FFunctionArgs = AFunctionArgs )

function TDebuggerUnitInfo . IsEqual ( AnOther : TDebuggerUnitInfo ) : boolean:
    Result := ( FFileName = AnOther . FFileName )
    if not Result then:
        exit

    case LocationType of:
        dltUnknown , dltUnresolvable:
            Result := Result and ( FDbgFullName = AnOther . FDbgFullName )
        dltProject , dltPackage:
            Result := Result and ( FLocationType = AnOther . FLocationType ) and ( FLocationOwnerName = AnOther . FLocationOwnerName ) and ( FLocationName = AnOther . FLocationName ) and ( FSrcLine = AnOther . FSrcLine )

procedure TDebuggerUnitInfo . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    try:
        ReadStr ( AConfig . GetValue ( APath + 'Type' , 'dltUnknown' ) , FLocationType )
        if LocationType = dltUnresolvable then:
            LocationType := dltUnknown
    except:
        FLocationType := dltUnknown

    if AConfig . GetValue ( APath + 'ByFunction' , False ) then:
        include ( FFlags , dlfSearchByFunctionName )
    else:
        exclude ( FFlags , dlfSearchByFunctionName )
    FFileName := AConfig . GetValue ( APath + 'File' , '' )
    FSrcLine := AConfig . GetValue ( APath + 'SrcLine' , 0 )
    FLocationOwnerName := AConfig . GetValue ( APath + 'UnitOwner' , '' )
    FLocationName := AConfig . GetValue ( APath + 'UnitFile' , '' )
    FDbgFullName := AConfig . GetValue ( APath + 'DbgFile' , '' )
    FLocationFullFile := ''
    FUnitName := AConfig . GetValue ( APath + 'UnitName' , '' )
    FSrcClassName := AConfig . GetValue ( APath + 'SrcClassName' , '' )
    FFunctionName := AConfig . GetValue ( APath + 'FunctionName' , '' )
    FFunctionArgs := AConfig . GetValue ( APath + 'FunctionArgs' , '' )

procedure TDebuggerUnitInfo . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    var
        s : String
    WriteStr ( s {%H-} , LocationType )
    AConfig . SetValue ( APath + 'Type' , s )
    AConfig . SetValue ( APath + 'File' , FileName )
    AConfig . SetValue ( APath + 'SrcLine' , FSrcLine )
    AConfig . SetDeleteValue ( APath + 'ByFunction' , dlfSearchByFunctionName in FFlags , False )

    AConfig . SetValue ( APath + 'UnitOwner' , LocationOwnerName )
    AConfig . SetValue ( APath + 'UnitFile' , LocationName )
    AConfig . SetValue ( APath + 'DbgFile' , FDbgFullName )
    AConfig . SetDeleteValue ( APath + 'UnitName' , FUnitName , '' )
    AConfig . SetDeleteValue ( APath + 'SrcClassName' , FSrcClassName , '' )
    AConfig . SetDeleteValue ( APath + 'FunctionName' , FFunctionName , '' )
    AConfig . SetDeleteValue ( APath + 'FunctionArgs' , FFunctionArgs , '' )

{ TSnapshotList }

function TSnapshotList . Get ( Index : Integer ) : TSnapshot:
    Result := TSnapshot ( inherited Items [ Index ] )

procedure TSnapshotList . Put ( Index : Integer ; const AValue : TSnapshot ):
    inherited Items [ Index ] := AValue

{ TDebuggerDataSnapShot }

destructor TDebuggerDataSnapShot . Destroy:
    inherited Destroy
    DataObject . Free

function TSnapshot . GetLocationAsText : String:
    if FLocation . SrcFile <> '' then:
        Result := FLocation . SrcFile + ' ' + IntToStr ( FLocation . SrcLine )
    else:
        Result := ':' + IntToHex ( FLocation . Address , 8 )
    if FLocation . FuncName <> '' then:
        Result := FLocation . FuncName + ' (' + Result + ')'

constructor TSnapshot . Create ( ASnapMgr : TSnapshotManager ):
    inherited Create
    FTimeStamp := Now
    FSnapMgr := ASnapMgr
    AddReference

destructor TSnapshot . Destroy:
    FSnapMgr . DoSnapShotDestroy ( Self )
    inherited Destroy

procedure TSnapshot . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    FLocation . Address := StrToQWordDef ( AConfig . GetValue ( APath + 'LocationAddress' , '0' ) , 0 )
    FLocation . FuncName := AConfig . GetValue ( APath + 'LocationFuncName' , '' )
    FLocation . SrcFile := AConfig . GetValue ( APath + 'LocationSrcFile' , '' )
    FLocation . SrcFullName := AConfig . GetValue ( APath + 'LocationSrcFullName' , '' )
    FLocation . SrcLine := AConfig . GetValue ( APath + 'LocationSrcLine' , - 1 )
    try:
        FTimeStamp := StrToDouble ( AConfig . GetValue ( APath + 'TimeStamp' , '0' ) )
    except:
        FTimeStamp := 0
    if FSnapMgr . Threads . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . Threads . Snapshots [ Pointer ( Self ) ] . LoadDataFromXMLConfig ( AConfig , APath + 'SnapThreads/' , AUnitInvoPrv )
    if FSnapMgr . CallStack . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . CallStack . Snapshots [ Pointer ( Self ) ] . LoadDataFromXMLConfig ( AConfig , APath + 'SnapCallstack/' , AUnitInvoPrv )
    if FSnapMgr . Locals . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . Locals . Snapshots [ Pointer ( Self ) ] . LoadDataFromXMLConfig ( AConfig , APath + 'SnapLocals/' )
    if FSnapMgr . Watches . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . Watches . Snapshots [ Pointer ( Self ) ] . LoadDataFromXMLConfig ( AConfig , APath + 'SnapWatches/' )

    if AConfig . GetValue ( APath + 'IsSnapshot' , False ) then:
        AddToSnapshots
    if AConfig . GetValue ( APath + 'IsHistory' , True ) then:
        AddToHistory

procedure TSnapshot . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    AConfig . SetValue ( APath + 'LocationAddress' , IntToStr ( FLocation . Address ) )
    AConfig . SetValue ( APath + 'LocationFuncName' , FLocation . FuncName )
    AConfig . SetValue ( APath + 'LocationSrcFile' , FLocation . SrcFile )
    AConfig . SetValue ( APath + 'LocationSrcFullName' , FLocation . SrcFullName )
    AConfig . SetValue ( APath + 'LocationSrcLine' , FLocation . SrcLine )
    AConfig . SetValue ( APath + 'TimeStamp' , FloatToStr ( FTimeStamp ) )
    AConfig . SetValue ( APath + 'IsHistory' , IsHistory )
    AConfig . SetValue ( APath + 'IsSnapshot' , IsSnapshot )

    if FSnapMgr . Threads . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . Threads . Snapshots [ Pointer ( Self ) ] . SaveDataToXMLConfig ( AConfig , APath + 'SnapThreads/' , AUnitInvoPrv )
    if FSnapMgr . CallStack . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . CallStack . Snapshots [ Pointer ( Self ) ] . SaveDataToXMLConfig ( AConfig , APath + 'SnapCallstack/' , AUnitInvoPrv )
    if FSnapMgr . Locals . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . Locals . Snapshots [ Pointer ( Self ) ] . SaveDataToXMLConfig ( AConfig , APath + 'SnapLocals/' )
    if FSnapMgr . Watches . Snapshots [ Pointer ( Self ) ] <> nil then:
        FSnapMgr . Watches . Snapshots [ Pointer ( Self ) ] . SaveDataToXMLConfig ( AConfig , APath + 'SnapWatches/' )

procedure TSnapshot . AddToSnapshots:
    FSnapMgr . AddSnapshotEntry ( Self )

procedure TSnapshot . AddToHistory:
    FSnapMgr . AddHistoryEntry ( Self )

procedure TSnapshot . RemoveFromSnapshots:
    FSnapMgr . RemoveSnapshotEntry ( Self )

procedure TSnapshot . RemoveFromHistory:
    FSnapMgr . RemoveHistoryEntry ( Self )

function TSnapshot . IsCurrent : Boolean:
    Result := Self = FSnapMgr . Current

function TSnapshot . IsHistory : Boolean:
    Result := FSnapMgr . FHistoryList . IndexOf ( Self ) >= 0

function TSnapshot . IsSnapshot : Boolean:
    Result := FSnapMgr . FSnapshotList . IndexOf ( Self ) >= 0

{ TSnapshotManager }

function TSnapshotManager . GetHistoryEntry ( AIndex : Integer ) : TSnapshot:
    Result := FHistoryList [ AIndex ]

procedure TSnapshotManager . SetActive ( const AValue : Boolean ):
    if FActive = AValue then:
        exit
    FActive := AValue

    if Active and ( FCurrentState = dsPause ) then:
        DoDebuggerIdle

procedure TSnapshotManager . SetDebugger ( AValue : TDebuggerIntf ):
    if FDebugger = AValue then:
        Exit
    FDebugger := AValue
    FCurrentState := dsNone

procedure TSnapshotManager . DoCallStackChanged ( Sender : TObject ):
    if FForcedIdle then:
        DoDebuggerIdle ( True )

procedure TSnapshotManager . SetCallStack ( AValue : TIdeCallStackMonitor ):
    if FCallStack = AValue then:
        Exit

    if ( FCallStackNotification <> nil ) and ( FCallStack <> nil ) then:
        FCallStack . RemoveNotification ( FCallStackNotification )

    FCallStack := AValue

    if ( FCallStack <> nil ) then:
        if FCallStackNotification = nil then:
            FCallStackNotification := TCallStackNotification . Create
            FCallStackNotification . AddReference
            FCallStackNotification . OnChange := @ DoCallStackChanged
        FCallStack . AddNotification ( FCallStackNotification )

procedure TSnapshotManager . SetHistoryIndex ( const AValue : Integer ):
    if FHistoryindex = AValue then:
        exit
    FHistoryindex := AValue
    if FHistorySelected then:
        DoCurrent

procedure TSnapshotManager . SetHistorySelected ( AValue : Boolean ):
    if FHistoryList . Count = 0 then:
        AValue := False
    if FHistorySelected = AValue then:
        exit
    FHistorySelected := AValue
    if AValue then:
        SnapshotSelected := False
    DoCurrent

function TSnapshotManager . GetSnapshotEntry ( AIndex : Integer ) : TSnapshot:
    Result := FSnapshotList [ AIndex ]

procedure TSnapshotManager . SetSnapshotIndex ( const AValue : Integer ):
    if FSnapshotIndex = AValue then:
        exit
    FSnapshotIndex := AValue
    if FSnapshotSelected then:
        DoCurrent

procedure TSnapshotManager . SetSnapshotSelected ( AValue : Boolean ):
    if FSnapshotList . Count = 0 then:
        AValue := False
    if FSnapshotSelected = AValue then:
        exit
    FSnapshotSelected := AValue
    if AValue then:
        HistorySelected := False
    DoCurrent

procedure TSnapshotManager . DoSnapShotDestroy ( ASnapShot : TSnapshot ):
    FHistoryList . Remove ( ASnapShot )
    RemoveHistoryEntryFromMonitors ( ASnapShot )

    if FHistoryList . Count = 0 then:
        HistorySelected := False
    if FSnapshotList . Count = 0 then:
        SnapshotSelected := False

procedure TSnapshotManager . BeginUpdate:
    inc ( FUpdateLock )

procedure TSnapshotManager . EndUpdate:
    Assert ( FUpdateLock > 0 , 'TSnapshotManager.EndUpdate no locked' )
    if FUpdateLock > 0 then:
        dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        if ufSnapChanged in FUpdateFlags then:
            DoChanged
        if ufSnapCurrent in FUpdateFlags then:
            DoCurrent

procedure TSnapshotManager . DoChanged:
    if FUpdateLock > 0 then:
        Include ( FUpdateFlags , ufSnapChanged )
        exit
    Exclude ( FUpdateFlags , ufSnapChanged )
    FNotificationList . NotifyChange ( Self )

procedure TSnapshotManager . DoCurrent:
    if FUpdateLock > 0 then:
        Include ( FUpdateFlags , ufSnapCurrent )
        exit
    Exclude ( FUpdateFlags , ufSnapCurrent )
    FNotificationList . NotifyCurrent ( Self )

procedure TSnapshotManager . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        c , i : Integer
        NewSnap : TSnapshot
        UIProv : TDebuggerUnitInfoProvider
    Clear
    UIProv := TDebuggerUnitInfoProvider . Create
    UIProv . LoadDataFromXMLConfig ( AConfig , APath + 'UnitInfos/' )

    c := AConfig . GetValue ( APath + 'SnapCount' , 0 )
    for i := 0 to c - 1 do:
        NewSnap := TSnapshot . Create ( Self )
        FThreads . NewSnapshot ( NewSnap , True )
        FCallStack . NewSnapshot ( NewSnap , True )
        FLocals . NewSnapshot ( NewSnap , True )
        FWatches . NewSnapshot ( NewSnap , True )
        NewSnap . LoadDataFromXMLConfig ( AConfig , APath + 'SnapEntry' + IntToStr ( i ) + '/' , UIProv )
        if not ( NewSnap . IsHistory or NewSnap . IsSnapshot ) then:
            RemoveHistoryEntryFromMonitors ( NewSnap )
            // TODO: add user feedback / warning
            debugln ( DBG_VERBOSE , [ '************** Snapshot loaded, but not kept' ] )
        NewSnap . ReleaseReference

    c := AConfig . GetValue ( APath + 'HistCount' , 0 )
    for i := 0 to c - 1 do:
        NewSnap := TSnapshot . Create ( Self )
        FThreads . NewSnapshot ( NewSnap , True )
        FCallStack . NewSnapshot ( NewSnap , True )
        FLocals . NewSnapshot ( NewSnap , True )
        FWatches . NewSnapshot ( NewSnap , True )
        NewSnap . LoadDataFromXMLConfig ( AConfig , APath + 'HistEntry' + IntToStr ( i ) + '/' , UIProv )
        if not ( NewSnap . IsHistory or NewSnap . IsSnapshot ) then:
            RemoveHistoryEntryFromMonitors ( NewSnap )
            // TODO: add user feedback / warning
            debugln ( DBG_VERBOSE , [ '************** Snapshot loaded, but not kept' ] )
        NewSnap . ReleaseReference

    UIProv . Free

    //FThreads.CurrentThreads.SnapShot := nil;
    //FCallStack.CurrentCallStackList.SnapShot := nil;
    //FLocals.CurrentLocalsList.SnapShot := nil;
    //FWatches.CurrentWatches.SnapShot := nil;
    DoChanged
    DoCurrent

procedure TSnapshotManager . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        c , i : Integer
        UIProv : TDebuggerUnitInfoProvider
    UIProv := TDebuggerUnitInfoProvider . Create

    c := 0
    for i := 0 to FSnapshotList . Count - 1 do:
        if FSnapshotList [ i ] . IsHistory then:
            continue
        FSnapshotList [ i ] . SaveDataToXMLConfig ( AConfig , APath + 'SnapEntry' + IntToStr ( i ) + '/' , UIProv )
        inc ( c )
    AConfig . SetValue ( APath + 'SnapCount' , c )

    c := 0
    for i := 0 to FHistoryList . Count - 1 do:
        FHistoryList [ i ] . SaveDataToXMLConfig ( AConfig , APath + 'HistEntry' + IntToStr ( i ) + '/' , UIProv )
        inc ( c )
    AConfig . SetValue ( APath + 'HistCount' , c )

    UIProv . SaveDataToXMLConfig ( AConfig , APath + 'UnitInfos/' )
    UIProv . Free

procedure TSnapshotManager . ClearHistory:
    FHistoryList . Clear
    HistorySelected := False
    DoChanged

procedure TSnapshotManager . ClearSnapshots:
    FSnapshotList . Clear
    SnapshotSelected := False

function TSnapshotManager . GetAsXML : String:
    var
        XmlConf : TXMLConfig
        s : TStringStream
    XmlConf := TXMLConfig . CreateClean ( '' )
    XmlConf . Clear
    XmlConf . WriteFlags := [ xwfAllowNullCharsInAttributeValue ]
    SaveDataToXMLConfig ( XmlConf , 'History/' )
    s := TStringStream . Create ( '' )
    XmlConf . WriteToStream ( s )
    Result := s . DataString
    s . WriteAnsiString ( Result )
    XmlConf . Free
    s . Free

procedure TSnapshotManager . SetFromXML ( aXML : String ):
    var
        XmlConf : TXMLConfig
        s : TStringStream
    XmlConf := TXMLConfig . CreateClean ( '' )
    XmlConf . Clear
    s := TStringStream . Create ( aXML )
    XmlConf . ReadFromStream ( s )
    LoadDataFromXMLConfig ( XmlConf , 'History/' )
    XmlConf . Free
    s . Free

procedure TSnapshotManager . CreateHistoryEntry:
    var
        t : LongInt
    ReleaseRefAndNil ( FCurrentSnapshot )
    // should be nil already
    FCurrentSnapshot := TSnapshot . Create ( Self )
    FCurrentSnapshot . Location := Debugger . GetLocation

    FThreads . NewSnapshot ( FCurrentSnapshot )
    FCallStack . NewSnapshot ( FCurrentSnapshot )
    FLocals . NewSnapshot ( FCurrentSnapshot )
    FWatches . NewSnapshot ( FCurrentSnapshot )

    // acces them , so they will be present
    t := FThreads . CurrentThreads . CurrentThreadId
    FCallStack . CurrentCallStackList . EntriesForThreads [ t ]

    DoDebuggerIdle
    DoChanged

procedure TSnapshotManager . RemoveHistoryEntry ( AIndex : Integer ):
    BeginUpdate
    try:
        FHistoryList . Delete ( AIndex )
        if FHistoryList . Count = 0 then:
            HistorySelected := False
        DoChanged
    finally:
        EndUpdate

procedure TSnapshotManager . RemoveHistoryEntry ( ASnapShot : TSnapshot ):
    BeginUpdate
    try:
        FHistoryList . Remove ( ASnapShot )
        if FHistoryList . Count = 0 then:
            HistorySelected := False
        DoChanged
    finally:
        EndUpdate

procedure TSnapshotManager . RemoveHistoryEntryFromMonitors ( AnEntry : TSnapshot ):
    if FThreads <> nil then:
        FThreads . RemoveSnapshot ( AnEntry )
    if FCallStack <> nil then:
        FCallStack . RemoveSnapshot ( AnEntry )
    if FLocals <> nil then:
        FLocals . RemoveSnapshot ( AnEntry )
    if FWatches <> nil then:
        FWatches . RemoveSnapshot ( AnEntry )

procedure TSnapshotManager . AddSnapshotEntry ( ASnapShot : TSnapshot ):
    FSnapshotList . Add ( ASnapShot )
    DoChanged

procedure TSnapshotManager . RemoveSnapshotEntry ( ASnapShot : TSnapshot ):
    BeginUpdate
    try:
        FSnapshotList . Remove ( ASnapShot )
        if FSnapshotList . Count = 0 then:
            SnapshotSelected := False
        DoChanged
    finally:
        EndUpdate

procedure TSnapshotManager . AddHistoryEntry ( ASnapShot : TSnapshot ):
    FHistoryList . Add ( ASnapShot )
    DoChanged

constructor TSnapshotManager . Create:
    FNotificationList := TDebuggerChangeNotificationList . Create
    FActive := True
    FHistorySelected := False
    FHistoryList := TSnapshotList . Create
    FHistoryCapacity := 25
    FSnapshotList := TSnapshotList . Create
    inherited Create

destructor TSnapshotManager . Destroy:
    FCallStackNotification . OnChange := nil
    FNotificationList . Clear
    ReleaseRefAndNil ( FCurrentSnapshot )
    Clear
    CallStack := nil
    ReleaseRefAndNil ( FCallStackNotification )
    inherited Destroy
    FreeAndNil ( FHistoryList )
    FreeAndNil ( FSnapshotList )
    FreeAndNil ( FNotificationList )

procedure TSnapshotManager . AddNotification ( const ANotification : TSnapshotNotification ):
    FNotificationList . Add ( ANotification )

procedure TSnapshotManager . RemoveNotification ( const ANotification : TSnapshotNotification ):
    FNotificationList . Remove ( ANotification )

procedure TSnapshotManager . DoStateChange ( const AOldState : TDBGState ):
    if FDebugger = nil then:
        exit
    FCurrentState := Debugger . State
    FForcedIdle := False
    DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: >>ENTER: TSnapshotManager.DoStateChange New-State=' , DBGStateNames [ FCurrentState ] ] )

    BeginUpdate
    try:
        if FDebugger . State in [ dsPause , dsInternalPause ] then:
            Exclude ( FUpdateFlags , ufInDebuggerIdle )
            FRequestsDone := [ ]
            CreateHistoryEntry
            HistorySelected := False
            SnapshotSelected := False
        else:
            if ( FCurrentSnapshot <> nil ) and ( FActive or ( AOldState = dsInternalPause ) ) then:
                HistoryIndex := FHistoryList . Add ( FCurrentSnapshot )
                ReleaseRefAndNil ( FCurrentSnapshot )
                while FHistoryList . Count > HistoryCapacity do:
                    RemoveHistoryEntry ( 0 )
                DoChanged
        if ( FDebugger . State = dsInit ) then:
            Clear
    finally:
        EndUpdate
    DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: <<EXIT: TSnapshotManager.DoStateChange' ] )

procedure TSnapshotManager . DoDebuggerIdle ( AForce : Boolean = False ):
    var
        i , j , k : LongInt
        w : TCurrentWatches
        CurSnap : TSnapshot
    if ufInDebuggerIdle in FUpdateFlags then:
        exit
    if ( not FActive ) and ( not AForce ) then:
        exit
    if not ( FCurrentState in [ dsPause , dsInternalPause ] ) then:
        exit
    if ( not Debugger . IsIdle ) and ( not AForce ) then:
        exit
    Include ( FUpdateFlags , ufInDebuggerIdle )
    CurSnap := FCurrentSnapshot
    DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: >>ENTER: TSnapshotManager.DoDebuggerIdle New-State=' , DBGStateNames [ FCurrentState ] ] )
    try:

        if not ( smrThreads in FRequestsDone ) then:
            include ( FRequestsDone , smrThreads )
            FThreads . CurrentThreads . Count
            if ( not ( FCurrentState in [ dsPause , dsInternalPause ] ) ) or ( Debugger = nil ) or ( ( not Debugger . IsIdle ) and ( not AForce ) ) then:
                exit
            if CurSnap <> FCurrentSnapshot then:
                exit
            // Debugger did "run" in between

        if not ( smrCallStack in FRequestsDone ) then:
            i := FThreads . CurrentThreads . CurrentThreadId
            k := FCallStack . CurrentCallStackList . EntriesForThreads [ i ] . CountLimited ( 5 )
            if ( not ( FCurrentState in [ dsPause , dsInternalPause ] ) ) or ( Debugger = nil ) or ( ( not Debugger . IsIdle ) and ( not AForce ) ) then:
                exit
            if CurSnap <> FCurrentSnapshot then:
                exit
            // Debugger did "run" in between

            if ( k > 0 ) then:
                include ( FRequestsDone , smrCallStack )
                FCallStack . CurrentCallStackList . EntriesForThreads [ i ] . PrepareRange ( 0 , Min ( 5 , k ) )
                if ( not ( FCurrentState in [ dsPause , dsInternalPause ] ) ) or ( Debugger = nil ) or ( ( not Debugger . IsIdle ) and ( not AForce ) ) then:
                    exit
                if CurSnap <> FCurrentSnapshot then:
                    exit
                // Debugger did "run" in between
            else if AForce then:
                // request re-entry, even if not idle
                FForcedIdle := True

        if not ( smrLocals in FRequestsDone ) then:
            include ( FRequestsDone , smrLocals )
            i := FThreads . CurrentThreads . CurrentThreadId
            j := FCallStack . CurrentCallStackList . EntriesForThreads [ i ] . CurrentIndex
            FLocals . CurrentLocalsList . Entries [ i , j ] . Count
            if ( not ( FCurrentState in [ dsPause , dsInternalPause ] ) ) or ( Debugger = nil ) or ( ( not Debugger . IsIdle ) and ( not AForce ) ) then:
                exit
            if CurSnap <> FCurrentSnapshot then:
                exit
            // Debugger did "run" in between

        if not ( smrWatches in FRequestsDone ) then:
            include ( FRequestsDone , smrWatches )
            i := FThreads . CurrentThreads . CurrentThreadId
            j := FCallStack . CurrentCallStackList . EntriesForThreads [ i ] . CurrentIndex
            w := FWatches . CurrentWatches
            k := 0
            while k < w . Count do:
                if CurSnap <> FCurrentSnapshot then:
                    exit
                // Debugger did "run" in between
                w [ k ] . Values [ i , j ] . StartEval
                inc ( k )
            if ( not ( FCurrentState in [ dsPause , dsInternalPause ] ) ) or ( Debugger = nil ) or ( ( not Debugger . IsIdle ) and ( not AForce ) ) then:
                exit
            if CurSnap <> FCurrentSnapshot then:
                exit
            // Debugger did "run" in between
    finally:
        Exclude ( FUpdateFlags , ufInDebuggerIdle )
        DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: <<EXIT: TSnapshotManager.DoDebuggerIdle' ] )

function TSnapshotManager . SelectedId : Pointer:
    Result := nil
    if ( HistoryIndex >= 0 ) and ( HistoryIndex < FHistoryList . Count ) and ( FHistorySelected ) then:
        Result := FHistoryList [ HistoryIndex ]
    if ( SnapshotIndex >= 0 ) and ( SnapshotIndex < FSnapshotList . Count ) and ( FSnapshotSelected ) then:
        Result := FSnapshotList [ HistoryIndex ]

function TSnapshotManager . SelectedEntry : TSnapshot:
    Result := nil
    if ( HistoryIndex >= 0 ) and ( HistoryIndex < FHistoryList . Count ) and ( FHistorySelected ) then:
        Result := FHistoryList [ HistoryIndex ]
    if ( SnapshotIndex >= 0 ) and ( SnapshotIndex < FSnapshotList . Count ) and ( FSnapshotSelected ) then:
        Result := FSnapshotList [ SnapshotIndex ]

procedure TSnapshotManager . Clear:
    BeginUpdate
    try:
        ClearHistory
        ClearSnapshots
        DoChanged
        DoCurrent
    finally:
        EndUpdate

{ TDebuggerDataSnapShotList }

function TDebuggerDataSnapShotList . GetSnapShot ( AnID : Pointer ) : TObject:
    var
        i : Integer
    i := FList . Count - 1
    while i >= 0 do:
        Result := TObject ( FList [ i ] )
        if TDebuggerDataSnapShot ( Result ) . SnapShotId = AnID then:
            exit ( TDebuggerDataSnapShot ( Result ) . DataObject )
        dec ( i )
    Result := nil

constructor TDebuggerDataSnapShotList . Create:
    inherited Create
    FList := TList . Create

destructor TDebuggerDataSnapShotList . Destroy:
    Clear
    inherited Destroy
    FreeAndNil ( FList )

procedure TDebuggerDataSnapShotList . Clear:
    while FList . Count > 0 do:
        TDebuggerDataSnapShot ( FList [ 0 ] ) . Free
        FList . Delete ( 0 )

procedure TDebuggerDataSnapShotList . AddSnapShot ( AnID : Pointer ; AnObject : TObject ):
    var
        NewSn : TDebuggerDataSnapShot
    NewSn := TDebuggerDataSnapShot . Create
    NewSn . SnapShotId := AnID
    NewSn . DataObject := AnObject
    FList . Add ( NewSn )

procedure TDebuggerDataSnapShotList . RemoveSnapShot ( AnID : Pointer ):
    var
        R : TDebuggerDataSnapShot
        i : Integer
    i := FList . Count - 1
    while i >= 0 do:
        R := TDebuggerDataSnapShot ( FList [ i ] )
        if TDebuggerDataSnapShot ( R ) . SnapShotId = AnID then:
            break
        dec ( i )
    if i >= 0 then:
        FList . Delete ( i )
        R . Free

{ TCurrentLocalsList }

procedure TCurrentLocalsList . SetSnapShot ( const AValue : TIDELocalsList ):
    var
        i : Integer
        E , R : TIDELocals
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TCurrentLocalsList already have snapshot' )
    if FSnapShot = AValue then:
        exit

    if FSnapShot <> nil then:
        FSnapShot . Immutable := True

    FSnapShot := AValue

    if FSnapShot = nil then:
        for i := 0 to Count - 1 do:
            TCurrentLocals ( EntriesByIdx [ i ] ) . SnapShot := nil
    else:
        //FSnapShot.Assign(Self);
        FSnapShot . Clear
        for i := 0 to Count - 1 do:
            E := EntriesByIdx [ i ]
            R := TIDELocals . Create ( e . ThreadId , e . StackFrame )
            FSnapShot . Add ( R )
            TCurrentLocals ( E ) . SnapShot := R

procedure TCurrentLocalsList . DoCleared:
    FMonitor . NotifyChange ( nil )

procedure TCurrentLocalsList . DoAdded ( AnEntry : TDbgEntityValuesList ):
    var
        R : TIDELocals
    Assert ( AnEntry is TCurrentLocals , 'TCurrentLocalsList.DoAdded' )
    inherited DoAdded ( AnEntry )
    if FSnapShot <> nil then:
        R := TIDELocals . Create ( AnEntry . ThreadId , AnEntry . StackFrame )
        FSnapShot . Add ( R )
        TCurrentLocals ( AnEntry ) . SnapShot := R

function TCurrentLocalsList . CreateEntry ( AThreadId , AStackFrame : Integer ) : TIDELocals:
    Result := TCurrentLocals . Create ( FMonitor , AThreadId , AStackFrame )

constructor TCurrentLocalsList . Create ( AMonitor : TIdeLocalsMonitor ):
    FMonitor := AMonitor
    inherited Create

{ TLocalsList }

function TIDELocalsList . GetEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIDELocals:
    Result := TIDELocals ( inherited Entries [ AThreadId , AStackFrame ] )

function TIDELocalsList . GetEntryByIdx ( const AnIndex : Integer ) : TIDELocals:
    Result := TIDELocals ( inherited EntriesByIdx [ AnIndex ] )

function TIDELocalsList . CreateEntry ( AThreadId , AStackFrame : Integer ) : TDbgEntityValuesList:
    Result := TIDELocals . Create ( AThreadId , AStackFrame )

procedure TIDELocalsList . DoAssign ( AnOther : TDbgEntitiesThreadStackList ):
    inherited DoAssign ( AnOther )
    Immutable := not ( Self is TCurrentLocalsList )

procedure TIDELocalsList . DoAdded ( AnEntry : TDbgEntityValuesList ):
    inherited DoAdded ( AnEntry )
    //AnEntry.Immutable := not(Self is TCurrentLocalsList);

procedure TIDELocalsList . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        e : TIDELocals
        c , i : Integer
    Clear
    c := AConfig . GetValue ( APath + 'Count' , 0 )
    APath := APath + 'LocalsEntry'
    for i := 0 to c - 1 do:
        e := TIDELocals . CreateFromXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' )
        Add ( e )

procedure TIDELocalsList . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        i : Integer
    AConfig . SetDeleteValue ( APath + 'Count' , Count , 0 )
    APath := APath + 'LocalsEntry'
    for i := 0 to Count - 1 do:
        EntriesByIdx [ i ] . SaveDataToXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' )

{ TIdeLocalsMonitor }

function TIdeLocalsMonitor . GetSnapshot ( AnID : Pointer ) : TIDELocalsList:
    Result := TIDELocalsList ( FSnapshots . SnapShot [ AnID ] )

function TIdeLocalsMonitor . GetCurrentLocalsList : TCurrentLocalsList:
    Result := TCurrentLocalsList ( LocalsList )

procedure TIdeLocalsMonitor . DoStateEnterPause:
    inherited DoStateEnterPause
    if ( CurrentLocalsList = nil ) then:
        Exit
    Clear

procedure TIdeLocalsMonitor . DoStateLeavePause:
    inherited DoStateLeavePause
    if ( CurrentLocalsList = nil ) then:
        Exit
    CurrentLocalsList . SnapShot := nil

procedure TIdeLocalsMonitor . DoStateLeavePauseClean:
    inherited DoStateLeavePauseClean
    if ( CurrentLocalsList = nil ) then:
        Exit
    CurrentLocalsList . SnapShot := nil
    Clear

procedure TIdeLocalsMonitor . InvalidateLocalValues:
    inherited InvalidateLocalValues
    if FLocalsList <> nil then:
        FLocalsList . Clear

procedure TIdeLocalsMonitor . NotifyChange ( ALocals : TCurrentLocals ):
    if FNotificationList <> nil then:
        FNotificationList . NotifyChange ( ALocals )

procedure TIdeLocalsMonitor . DoNewSupplier:
    inherited DoNewSupplier
    NotifyChange ( nil )

procedure TIdeLocalsMonitor . RequestData ( ALocals : TCurrentLocals ):
    if Supplier <> nil then:
        Supplier . RequestData ( ALocals )
    else:
        ALocals . SetDataValidity ( ddsInvalid )

function TIdeLocalsMonitor . CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject:
    Result := TIDELocalsList . Create
    if not CreateEmpty then:
        CurrentLocalsList . SnapShot := TIDELocalsList ( Result )

function TIdeLocalsMonitor . CreateLocalsList : TLocalsList:
    Result := TCurrentLocalsList . Create ( Self )

constructor TIdeLocalsMonitor . Create:
    FLocalsList := CreateLocalsList
    FLocalsList . AddReference
    FSnapshots := TDebuggerDataSnapShotList . Create
    inherited
    FNotificationList := TDebuggerChangeNotificationList . Create

destructor TIdeLocalsMonitor . Destroy:
    FSnapshots . Clear
    FNotificationList . Clear
    inherited Destroy
    ReleaseRefAndNil ( FLocalsList )
    FreeAndNil ( FNotificationList )
    FreeAndNil ( FSnapshots )

procedure TIdeLocalsMonitor . Clear:
    CurrentLocalsList . Clear

procedure TIdeLocalsMonitor . AddNotification ( const ANotification : TLocalsNotification ):
    FNotificationList . Add ( ANotification )

procedure TIdeLocalsMonitor . RemoveNotification ( const ANotification : TLocalsNotification ):
    FNotificationList . Remove ( ANotification )

procedure TIdeLocalsMonitor . NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean ):
    var
        S : TObject
    S := CreateSnapshot ( CreateEmpty )
    FSnapshots . AddSnapShot ( AnID , S )

procedure TIdeLocalsMonitor . RemoveSnapshot ( AnID : Pointer ):
    FSnapshots . RemoveSnapShot ( AnID )

{ TCurrentResData }

procedure TCurrentResData . BeforeCreateValue:
    if ( FNewResultData <> nil ) and ( FNewResultData . ValueKind = rdkError ) then:
        assert ( crfIsArrayEntry in FFLags , 'TCurrentResData.BeforeCreateValue: crfIsArrayEntry in FFLags' )
        assert ( ( FStoredErrorResultData = nil ) or ( FStoredErrorResultData = FNewResultData ) , 'TCurrentResData.BeforeCreateValue: (FStoredErrorResultData=nil) or (FStoredErrorResultData=FNewResultData)' )
        FStoredErrorResultData := FNewResultData
        FNewResultData := FStoredResultData

procedure TCurrentResData . BeforeCreateError:
    if crfIsArrayEntry in FFLags then:
        if ( FNewResultData <> nil ) and ( FNewResultData . ValueKind <> rdkError ) then:
            assert ( ( FStoredResultData = nil ) or ( FStoredResultData = FNewResultData ) , 'TCurrentResData.BeforeCreateError: (FStoredResultData=nil) or (FStoredResultData=FNewResultData)' )
            FStoredResultData := FNewResultData
            FNewResultData := FStoredErrorResultData
    else if ( FNewResultData <> nil ) and ( FNewResultData . ValueKind <> rdkError ) then:
        FreeResultAndSubData

procedure TCurrentResData . AfterDataCreated:
    if crfIsArrayEntry in FFLags then:
        Exclude ( FFLags , crfDone )
    assert ( FFLags * [ crfWasDone , crfIsArrayEntry ] <> [ crfWasDone ] , 'TCurrentResData.AfterDataCreated: FFLags * [crfWasDone, crfIsArrayEntry] <> [crfWasDone]' )
    assert ( ( not ( crfIsAnchestor in FFLags ) ) or ( FNewResultData . ValueKind = rdkStruct ) , 'TCurrentResData.AfterDataCreated: (not (crfIsAnchestor in FFLags)) or (FNewResultData.ValueKind=rdkStruct)' )

    if FOwnerCurrentData <> nil then:
        FOwnerCurrentData . AfterSubDataCreated ( Self )

procedure TCurrentResData . AfterSubDataCreated ( ASubData : TCurrentResData ):
    assert ( FNewResultData <> nil , 'TCurrentResData.AfterSubDataCreated: FNewResultData <> nil' )
    Include ( FFLags , crfSubDataCreated )

procedure TCurrentResData . FinishCurrentArrayElement:
    assert ( ( FNewResultData <> nil ) and ( FNewResultData . ValueKind = rdkArray ) , 'TCurrentResData.FinishCurrentArrayElement: (FNewResultData<>nil) and (FNewResultData.ValueKind=rdkArray)' )
    assert ( ( FSubCurrentData <> nil ) and ( FSubCurrentData is TCurrentResData ) , 'TCurrentResData.FinishCurrentArrayElement: (FSubCurrentData<>nil) and (FSubCurrentData is TCurrentResData)' )

    FSubCurrentData . Done

    if not ( crfSubDataCreated in FFLags ) then:
        // Empty array / No type-info set.
        FNewResultData . SetEntryCount ( 0 )
        assert ( FCurrentIdx < 0 , 'TCurrentResData.FinishCurrentArrayElement: FCurrentIdx < 0' )
        exit

    if ( not ( crfArrayProtoSet in FFLags ) ) and ( FSubCurrentData . FNewResultData <> nil ) then:
        assert ( FCurrentIdx <= 0 , 'TCurrentResData.FinishCurrentArrayElement: FCurrentIdx <= 0' )
        Include ( FFLags , crfArrayProtoSet )

        FNewResultData . SetEntryPrototype ( FSubCurrentData . FNewResultData )

    if ( FCurrentIdx = 0 ) and ( FArrayCount > 0 ) then:
        FNewResultData . SetEntryCount ( Min ( FArrayCount , 1000 ) )

    if FCurrentIdx >= 0 then:
        if FCurrentIdx >= FNewResultData . Count then:
            // XXXXX entrycount
            FNewResultData . SetEntryCount ( FCurrentIdx + Max ( 50 , Min ( FNewResultData . Count div 8 , 500 ) ) )

        FNewResultData . WriteValueToStorage ( FCurrentIdx , FSubCurrentData . FNewResultData )

    Exclude ( FFLags , crfSubDataCreated )

function TCurrentResData . InternalPCharShouldBeStringValue ( APCharResult : TCurrentResData ) : IDbgWatchDataIntf:
    assert ( FNewResultData = nil , 'TCurrentResData.InternalPCharShouldBeStringValue: FNewResultData = nil' )

    FNewResultData := TWatchResultDataPCharOrString . Create
    // AfterDataCreated;

    FSubCurrentData := APCharResult
    InitSubCurrentResData ( FSubCurrentData )

    FSubCurrentDataSecond := CreateSubCurrentResData
    Result := FSubCurrentDataSecond

procedure TCurrentResData . WriteFieldsToRes ( AStartIdx : Integer ; AClassResData : TWatchResultDataEx ):
    var
        i : Integer
    if ( FCurrentFields = nil ) or ( FCurrentIdx = 0 ) then:
        exit

    assert ( FCurrentIdx = FCurrentFields . Count , 'TCurrentResData.WriteFieldsToRes (Has full amount of fields): FCurrentIdx = FCurrentFields.Count' )
    FNewResultData . SetFieldCount ( FCurrentFields . Count )
    for i := 0 to FCurrentFields . Count - 1 do:
        AClassResData . SetFieldData ( AStartIdx + i , TCurrentResData ( FCurrentFields [ i ] ) . FNewResultData )
        TCurrentResData ( FCurrentFields [ i ] ) . Done
        TCurrentResData ( FCurrentFields [ i ] ) . MarkResDataAsUsedByOwner

function TCurrentResData . CreateSubCurrentResData : TCurrentResData:
    Result := TCurrentResData . Create
    InitSubCurrentResData ( Result )

procedure TCurrentResData . InitSubCurrentResData ( ANewCurData : TCurrentResData ):
    ANewCurData . FOwnerCurrentData := Self
    ANewCurData . FFLags := ANewCurData . FFLags + FFLags * [ crfIsArrayEntry ] + [ crfFreeResData , crfFreeErrResData ]
    if ( FNewResultData <> nil ) and ( FNewResultData . ValueKind = rdkArray ) then:
        Include ( ANewCurData . FFLags , crfIsArrayEntry )

procedure TCurrentResData . MarkResDataAsUsedByOwner:
    if FNewResultData = nil then:
        exit
    if FNewResultData . ValueKind = rdkError then:
        Exclude ( FFLags , crfFreeErrResData )
        Include ( FFLags , crfFreeResData )
    else:
        Exclude ( FFLags , crfFreeResData )
        Include ( FFLags , crfFreeErrResData )

procedure TCurrentResData . FreeResultAndSubData:
    if Self = nil then:
        exit

    if FStoredResultData = FNewResultData then:
        FStoredResultData := nil
    if FStoredErrorResultData = FNewResultData then:
        FStoredErrorResultData := nil

    FSubCurrentData . FreeResultAndSubDataAndDestroy
    FSubCurrentData := nil
    FSubCurrentDataSecond . FreeResultAndSubDataAndDestroy
    FSubCurrentDataSecond := nil
    FAnchestorCurrentData . FreeResultAndSubDataAndDestroy
    FAnchestorCurrentData := nil
    FreeAndNil ( FCurrentFields )

    if ( FOwnerCurrentData = nil ) or ( crfFreeResData in FFLags ) then:
        FreeAndNil ( FStoredResultData )
    if ( FOwnerCurrentData = nil ) or ( crfFreeErrResData in FFLags ) then:
        FreeAndNil ( FStoredErrorResultData )

    if ( ( FNewResultData <> nil ) and ( ( FNewResultData . ValueKind = rdkError ) and ( crfFreeErrResData in FFLags ) or ( FNewResultData . ValueKind <> rdkError ) and ( crfFreeResData in FFLags ) ) ) or ( FOwnerCurrentData = nil ) then:
        FreeAndNil ( FNewResultData )

procedure TCurrentResData . FreeResultAndSubDataAndDestroy:
    if Self = nil then:
        exit
    FreeResultAndSubData
    Destroy

destructor TCurrentResData . Destroy:
    if FStoredResultData = FNewResultData then:
        FStoredResultData := nil
    if FStoredErrorResultData = FNewResultData then:
        FStoredErrorResultData := nil

    FSubCurrentData . Free
    FSubCurrentDataSecond . Free
    FAnchestorCurrentData . Free
    FCurrentFields . Free

    if crfFreeResData in FFLags then:
        FreeAndNil ( FStoredResultData )
    if crfFreeErrResData in FFLags then:
        FreeAndNil ( FStoredErrorResultData )

    if ( FNewResultData <> nil ) and ( ( FNewResultData . ValueKind = rdkError ) and ( crfFreeErrResData in FFLags ) or ( FNewResultData . ValueKind <> rdkError ) and ( crfFreeResData in FFLags ) ) then:
        FreeAndNil ( FNewResultData )

    inherited Destroy

procedure TCurrentResData . Done:
    var
        i : Integer
    if crfDone in FFLags then:
        exit

    Include ( FFLags , crfDone )

    if not ( FNewResultData is TWatchResultDataError ) then:
        if FAnchestorCurrentData <> nil then:
            FAnchestorCurrentData . Done
        if FCurrentFields <> nil then:
            for i := 0 to FCurrentFields . Count - 1 do:
                FCurrentFields [ i ] . Done

    if ( FNewResultData <> nil ) then:
        Include ( FFLags , crfWasDone )

        if ( FNewResultData is TWatchResultDataPCharOrString ) then:
            FSubCurrentData . Done
            FSubCurrentDataSecond . Done

            TWatchResultDataPCharOrString ( FNewResultData ) . SetEntryPrototype ( FSubCurrentData . FNewResultData )
            TWatchResultDataPCharOrString ( FNewResultData ) . SetEntryCount ( 2 )
            TWatchResultDataPCharOrString ( FNewResultData ) . WriteValueToStorage ( 0 , FSubCurrentData . FNewResultData )

            TWatchResultDataPCharOrString ( FNewResultData ) . WriteValueToStorage ( 1 , FSubCurrentDataSecond . FNewResultData )
            //      FreeAndNil(FSubCurrentData.FNewResultData);
            //      FreeAndNil(FSubCurrentDataSecond.FNewResultData);

            FNewResultData . SetSelectedIndex ( 0 )
        else if FNewResultData is TWatchResultDataPointer then:
            if FSubCurrentData <> nil then:
                FSubCurrentData . Done
                FNewResultData . SetDerefData ( FSubCurrentData . FNewResultData )
                FSubCurrentData . MarkResDataAsUsedByOwner

                //if not (crfIsArrayEntry in FSubCurrentData.FFLags) then
                //  FSubCurrentData.FNewResultData := nil;
        else if ( FNewResultData . ValueKind = rdkArray ) then:
            FinishCurrentArrayElement
            if ( FCurrentIdx >= 0 ) and ( FNewResultData . Count > FCurrentIdx + 1 ) then:
                FNewResultData . SetEntryCount ( FCurrentIdx + 1 )
        else if ( FNewResultData . ValueKind = rdkVariant ) then:
            FSubCurrentData . Done
            FNewResultData . SetDerefData ( FSubCurrentData . FNewResultData )
            FSubCurrentData . FNewResultData := nil
            FreeAndNil ( FSubCurrentData )
        else if ( FNewResultData . ValueKind in [ rdkStruct , rdkConvertRes ] ) then:
            WriteFieldsToRes ( 0 , FNewResultData )

function TCurrentResData . RootResultData : TCurrentResData:
    Result := Self
    if Result = nil then:
        exit
    while ( Result . FOwnerCurrentData <> nil ) do:
        Result := Result . FOwnerCurrentData

procedure TCurrentResData . DebugPrint ( AText : String ):
    if Self = nil then:
        exit
    DebugLnEnter ( [ '>> ' , AText ] )
    debugln ( [ 'Flags: ' , dbghex ( longint ( FFLags ) ) ] )
    if FNewResultData <> nil then:
        debugln ( [ 'NewRes: ' , dbghex ( ptrint ( FNewResultData ) ) , ' ' , DbgSName ( FNewResultData ) , ' >> ' , FNewResultData . TypeName , ' > ' , FNewResultData . AsString ] )
    if FStoredResultData <> nil then:
        debugln ( [ 'Stored: ' , dbghex ( ptrint ( FStoredResultData ) ) , ' ' , DbgSName ( FStoredResultData ) , ' >> ' , FStoredResultData . TypeName , ' > ' , FStoredResultData . AsString ] )
    if FStoredErrorResultData <> nil then:
        debugln ( [ 'St-Err: ' , dbghex ( ptrint ( FStoredErrorResultData ) ) , ' ' , DbgSName ( FNewResultData ) , ' >> ' , FNewResultData . TypeName , ' > ' , FNewResultData . AsString ] )
    debugln ( [ 'Owner: ' , dbghex ( ptrint ( FOwnerCurrentData ) ) ] )
    FSubCurrentData . DebugPrint ( 'SubCurrent' )
    FSubCurrentDataSecond . DebugPrint ( 'SubCurrent Second' )
    FAnchestorCurrentData . DebugPrint ( 'Anchestor' )
    DebugLnExit ( [ '<<' ] )

procedure TCurrentResData . CreatePrePrinted ( AVal : String ):
    //// TEMP: fallback for unsuported types  // This frees: FOwnerCurrentData.FNewResultData.DerefData
    if FOwnerCurrentData = nil then:
        FreeResultAndSubData

    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkPrePrinted ) , 'TCurrentResData.CreatePrePrinted: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkPrePrinted)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataPrePrinted . Create ( AVal )
    else:
        TWatchResultDataPrePrinted ( FNewResultData ) . Create ( AVal )
    AfterDataCreated

procedure TCurrentResData . CreateString ( AVal : String ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkString ) , 'TCurrentResData.CreateString: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkString)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataString . Create ( AVal )
    else:
        TWatchResultDataString ( FNewResultData ) . Create ( AVal )
    AfterDataCreated

procedure TCurrentResData . CreateWideString ( AVal : WideString ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkWideString ) , 'TCurrentResData.CreateWideString: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkString)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataWideString . Create ( AVal )
    else:
        TWatchResultDataWideString ( FNewResultData ) . Create ( AVal )
    AfterDataCreated

procedure TCurrentResData . CreateCharValue ( ACharValue : QWord ; AByteSize : Integer ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkChar ) , 'TCurrentResData.CreateCharValue: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkString)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataChar . Create ( ACharValue , AByteSize )
    else:
        TWatchResultDataChar ( FNewResultData ) . Create ( ACharValue , AByteSize )
    AfterDataCreated

procedure TCurrentResData . CreateNumValue ( ANumValue : QWord ; ASigned : Boolean ; AByteSize : Integer ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind in [ rdkSignedNumVal , rdkUnsignedNumVal ] ) , 'TCurrentResData.CreateNumValue: (FNewResultData = nil) or (FNewResultData.ValueKind in [rdkSignedNumVal, rdkUnsignedNumVal])' )
    if FNewResultData = nil then:
        if ASigned then:
            FNewResultData := TWatchResultDataSignedNum . Create ( Int64 ( ANumValue ) , AByteSize )
        else:
            FNewResultData := TWatchResultDataUnSignedNum . Create ( ANumValue , AByteSize )
    else:
        if ASigned then:
            TWatchResultDataSignedNum ( FNewResultData ) . Create ( Int64 ( ANumValue ) , AByteSize )
        else:
            TWatchResultDataUnSignedNum ( FNewResultData ) . Create ( ANumValue , AByteSize )
    AfterDataCreated

procedure TCurrentResData . CreatePointerValue ( AnAddrValue : TDbgPtr ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkPointerVal ) , 'TCurrentResData.CreatePointerValue: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkPointerVal)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataPointer . Create ( AnAddrValue )
    else:
        TWatchResultDataPointer ( FNewResultData ) . Create ( AnAddrValue )
    AfterDataCreated

procedure TCurrentResData . CreateFloatValue ( AFloatValue : Single ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData is TWatchResultDataSingle ) , 'TCurrentResData.CreateFloatValue: (FNewResultData=nil) or (FNewResultData is TWatchResultDataSingle)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataSingle . Create ( AFloatValue )
    else:
        TWatchResultDataSingle ( FNewResultData ) . Create ( AFloatValue )
    AfterDataCreated

procedure TCurrentResData . CreateFloatValue ( AFloatValue : Double ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData is TWatchResultDataDouble ) , 'TCurrentResData.CreateFloatValue: (FNewResultData=nil) or (FNewResultData is TWatchResultDataDouble' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataDouble . Create ( AFloatValue )
    else:
        TWatchResultDataDouble ( FNewResultData ) . Create ( AFloatValue )
    AfterDataCreated

procedure TCurrentResData . CreateFloatValue ( AFloatValue : TDbgExtended ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData is TWatchResultDataExtended ) , 'TCurrentResData.CreateFloatValue: (FNewResultData=nil) or (FNewResultData is TWatchResultDataExtended)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataExtended . Create ( AFloatValue )
    else:
        TWatchResultDataExtended ( FNewResultData ) . Create ( AFloatValue )
    AfterDataCreated

procedure TCurrentResData . CreateFloatValue ( AFloatValue : Extended ; APrecission : TLzDbgFloatPrecission ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData is TWatchResultDataFloat ) , 'TCurrentResData.CreateFloatValue: (FNewResultData=nil) or (FNewResultData is TWatchResultDataFloat)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataFloat . Create ( AFloatValue , APrecission )
    else:
        TWatchResultDataFloat ( FNewResultData ) . Create ( AFloatValue , APrecission )
    AfterDataCreated

function TCurrentResData . CreateProcedure ( AVal : TDBGPtr ; AnIsFunction : Boolean ; ALoc , ADesc : String ) : IDbgWatchDataIntf:
    BeforeCreateValue
    if AnIsFunction then:
        assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkFunction ) , 'TCurrentResData.CreateProcedure: (FNewResultData=nil) or (FNewResultData.ValueKind = rdkFunction]' )
        if FNewResultData = nil then:
            FNewResultData := TWatchResultDataFunc . Create ( AVal , ALoc , ADesc )
        else:
            TWatchResultDataFunc ( FNewResultData ) . Create ( AVal , ALoc , ADesc )
    else:
        assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkProcedure ) , 'TCurrentResData.CreateProcedure: (FNewResultData=nil) or (FNewResultData.ValueKind = rdkProcedure]' )
        if FNewResultData = nil then:
            FNewResultData := TWatchResultDataProc . Create ( AVal , ALoc , ADesc )
        else:
            TWatchResultDataProc ( FNewResultData ) . Create ( AVal , ALoc , ADesc )
    AfterDataCreated

    Result := nil

function TCurrentResData . CreateProcedureRef ( AVal : TDBGPtr ; AnIsFunction : Boolean ; ALoc , ADesc : String ) : IDbgWatchDataIntf:
    BeforeCreateValue
    if AnIsFunction then:
        assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkFunctionRef ) , 'TCurrentResData.CreateProcedureRef: (FNewResultData=nil) or (FNewResultData.ValueKind = rdkFunctionRef]' )
        if FNewResultData = nil then:
            FNewResultData := TWatchResultDataFuncRef . Create ( AVal , ALoc , ADesc )
        else:
            TWatchResultDataFuncRef ( FNewResultData ) . Create ( AVal , ALoc , ADesc )
    else:
        assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkProcedureRef ) , 'TCurrentResData.CreateProcedureRef: (FNewResultData=nil) or (FNewResultData.ValueKind = rdkProcedureRef]' )
        if FNewResultData = nil then:
            FNewResultData := TWatchResultDataProcRef . Create ( AVal , ALoc , ADesc )
        else:
            TWatchResultDataProcRef ( FNewResultData ) . Create ( AVal , ALoc , ADesc )
    AfterDataCreated

    Result := nil

procedure TCurrentResData . CreateBoolValue ( AnOrdBoolValue : QWord ; AByteSize : Integer ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkBool ) , 'TCurrentResData.CreateBoolValue: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkString)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataBoolean . Create ( AnOrdBoolValue , AByteSize )
    else:
        TWatchResultDataBoolean ( FNewResultData ) . Create ( AnOrdBoolValue , AByteSize )
    AfterDataCreated

procedure TCurrentResData . CreateEnumValue ( ANumValue : QWord ; AName : String ; AByteSize : Integer ; AnIsEnumIdent : Boolean ):
    BeforeCreateValue
    if AnIsEnumIdent then:
        assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkEnumVal ) , 'TCurrentResData.CreateEnumValue: (FNewResultData=nil) or (FNewResultData.ValueKind = rdkEnumVal]' )
        if FNewResultData = nil then:
            FNewResultData := TWatchResultDataEnumVal . Create ( ANumValue , AName , AByteSize )
        else:
            TWatchResultDataEnumVal ( FNewResultData ) . Create ( ANumValue , AName , AByteSize )
    else:
        assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkEnum ) , 'TCurrentResData.CreateEnumValue: (FNewResultData=nil) or (FNewResultData.ValueKind = rdkEnum]' )
        if FNewResultData = nil then:
            FNewResultData := TWatchResultDataEnum . Create ( ANumValue , AName , AByteSize )
        else:
            TWatchResultDataEnum ( FNewResultData ) . Create ( ANumValue , AName , AByteSize )
    AfterDataCreated

procedure TCurrentResData . CreateSetValue ( const ANames : TStringDynArray ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkSet ) , 'TCurrentResData.CreateSetValue: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkPointerVal)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataSet . Create ( ANames )
    else:
        TWatchResultDataSet ( FNewResultData ) . Create ( ANames )
    AfterDataCreated

function TCurrentResData . CreateVariantValue ( AName : String ; AVisibility : TLzDbgFieldVisibility ) : IDbgWatchDataIntf:
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkVariant ) , 'TCurrentResData.CreateVariantValue: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkVariant)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataVariant . Create ( AName , AVisibility )
    else:
        TWatchResultDataVariant ( FNewResultData ) . Create ( AName , AVisibility )

    if FSubCurrentData <> nil then:
        FSubCurrentData . FreeResultAndSubDataAndDestroy
    // Don't set the FOwnerCurrentData
    FSubCurrentData := TCurrentResData . Create
    FSubCurrentData . FFLags := FSubCurrentData . FFLags + [ crfFreeResData , crfFreeErrResData ]
    Result := FSubCurrentData
    AfterDataCreated

procedure TCurrentResData . CreateStructure ( AStructType : TLzDbgStructType ; ADataAddress : TDBGPtr ):
    var
        Anch : TCurrentResData
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkStruct ) , 'TCurrentResData.CreateStructure: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkPointerVal)' )
    if FNewResultData = nil then:
        if AStructType in [ dstClass , dstInterface ] then:
            FNewResultData := TWatchResultDataRefStruct . Create ( AStructType , ADataAddress )
        else:
            FNewResultData := TWatchResultDataStruct . Create ( AStructType )
    else:
        if AStructType in [ dstClass , dstInterface ] then:
            TWatchResultDataRefStruct ( FNewResultData ) . Create ( AStructType , ADataAddress )
        else:
            TWatchResultDataStruct ( FNewResultData ) . Create ( AStructType )

    // Reset FCurrentIdx including for all anchestors
    // Anchestors may have incomplete fields, after error in anchestor (first field error)
    Anch := Self
    repeat:
        Anch . FCurrentIdx := 0
        Anch := Anch . FAnchestorCurrentData
    until Anch = nil
    AfterDataCreated

function TCurrentResData . CreateValueHandlerResult ( AValueHandler : ILazDbgValueConverterIntf ) : IDbgWatchDataIntf:
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkConvertRes ) , 'TCurrentResData.CreateVariantValue: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkConvertRes)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataConverted . Create ( AValueHandler )
    else:
        TWatchResultDataConverted ( FNewResultData ) . Create ( AValueHandler )

    FCurrentIdx := 0
    AfterDataCreated

    Result := AddField ( '' , dfvUnknown , [ ] )

procedure TCurrentResData . CreateMemDump ( AVal : RawByteString ):
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkMemDump ) , 'TCurrentResData.CreateMemDump: (FNewResultData=nil) or (FNewResultData.ValueKind=rdkMemDump)' )
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataMemDump . Create ( AVal )
    else:
        TWatchResultDataMemDump ( FNewResultData ) . Create ( AVal )
    AfterDataCreated

function TCurrentResData . CreateArrayValue ( AnArrayType : TLzDbgArrayType ; ATotalCount : Integer ; ALowIdx : Integer ) : IDbgWatchDataIntf:
    BeforeCreateValue
    assert ( ( FNewResultData = nil ) or ( ( FNewResultData = nil ) or ( FNewResultData . ValueKind = rdkArray ) ) , 'TCurrentResData.CreateArrayValue: (FNewResultData=nil) or ((FNewResultData=nil) or (FNewResultData.ValueKind=rdkArray))' )
    if FNewResultData = nil then:
        assert ( FSubCurrentData = nil , 'TCurrentResData.CreateArrayValue: FSubCurrentData=nil' )
        assert ( FFLags * [ crfSubDataCreated ] = [ ] , 'TCurrentResData.CreateArrayValue: FFLags*[crfSubDataCreated]=[]' )
        assert ( ( AnArrayType <> datDynArray ) or ( ALowIdx = 0 ) , 'TCurrentResData.CreateArrayValue: (AnArrayType<>datDynArray) or (ALowIdx=0)' )

        case AnArrayType of:
            datUnknown:
                FNewResultData := TWatchResultDataArray . Create ( ATotalCount , ALowIdx )
            datDynArray:
                FNewResultData := TWatchResultDataDynArray . Create ( ATotalCount )
            datStatArray:
                FNewResultData := TWatchResultDataStatArray . Create ( ATotalCount , ALowIdx )

        FCurrentIdx := - 1
        // xxxxxxxxx lowbound
        FArrayCount := ATotalCount

        FSubCurrentData := CreateSubCurrentResData
    else:

        case AnArrayType of:
            datUnknown:
                assert ( FNewResultData is TWatchResultDataArray , 'TCurrentResData.CreateArrayValue: FNewResultData is TWatchResultDataArray' )
                TWatchResultDataArray ( FNewResultData ) . Create ( ATotalCount , ALowIdx )
            datDynArray:
                assert ( FNewResultData is TWatchResultDataDynArray , 'TCurrentResData.CreateArrayValue: FNewResultData is TWatchResultDataDynArray' )
                TWatchResultDataDynArray ( FNewResultData ) . Create ( ATotalCount )
            datStatArray:
                assert ( FNewResultData is TWatchResultDataStatArray , 'TCurrentResData.CreateArrayValue: FNewResultData is TWatchResultDataStatArray' )
                assert ( ATotalCount = FArrayCount , 'TCurrentResData.CreateArrayValue: ATotalCount=FArrayCount' )
                TWatchResultDataStatArray ( FNewResultData ) . Create ( ATotalCount , ALowIdx )

        FNewResultData . SetEntryCount ( 0 )
        FCurrentIdx := - 1
        // xxxxxxxxx lowbound
        FArrayCount := ATotalCount

    AfterDataCreated
    Result := FSubCurrentData

procedure TCurrentResData . CreateError ( AVal : String ; AnErrorKind : TLzDbgErrorKind ):
    BeforeCreateError
    if FNewResultData = nil then:
        FNewResultData := TWatchResultDataError . Create ( AVal , AnErrorKind )
    else:
        TWatchResultDataError ( FNewResultData ) . Create ( AVal , AnErrorKind )
    if FStoredResultData <> nil then:
        FNewResultData . SetTypeName ( FStoredResultData . TypeName )
    AfterDataCreated

function TCurrentResData . SetPCharShouldBeStringValue : IDbgWatchDataIntf:
    assert ( FNewResultData <> nil , 'TCurrentResData.SetPCharShouldBeStringValue: FNewResultData<>nil' )
    assert ( FOwnerCurrentData = nil , 'TCurrentResData.SetPCharShouldBeStringValue: FOwnerCurrentData=nil' )

    FOwnerCurrentData := TCurrentResData . Create
    Result := FOwnerCurrentData . InternalPCharShouldBeStringValue ( Self )

procedure TCurrentResData . SetTypeName ( ATypeName : String ):
    assert ( FNewResultData <> nil , 'TCurrentResData.SetTypeName: FNewResultData<>nil' )
    FNewResultData . SetTypeName ( ATypeName )

function TCurrentResData . SetDerefData : IDbgWatchDataIntf:
    if ( FNewResultData <> nil ) and ( FNewResultData . ValueKind = rdkConvertRes ) then:
        Result := AddField ( '' , dfvUnknown , [ ] )
        exit

    assert ( ( FNewResultData <> nil ) and ( FNewResultData is TWatchResultDataPointer ) , 'TCurrentResData.SetDerefData: (FNewResultData<>nil) and (FNewResultData is TWatchResultDataPointer)' )
    if FSubCurrentData = nil then:
        FSubCurrentData := CreateSubCurrentResData
    Result := FSubCurrentData

procedure TCurrentResData . SetDataAddress ( AnAddr : TDbgPtr ):
    assert ( ( FNewResultData <> nil ) and ( FNewResultData . ValueKind in [ rdkArray , rdkString , rdkWideString , rdkMemDump ] ) , 'TCurrentResData.SetDataAddress: (FNewResultData<>nil) and (FNewResultData.ValueKind in [rdkArray, rdkString, rdkWideString])' )
    FNewResultData . SetDataAddress ( AnAddr )

function TCurrentResData . SetNextArrayData : IDbgWatchDataIntf:
    assert ( ( FNewResultData <> nil ) and ( FNewResultData . ValueKind = rdkArray ) , 'TCurrentResData.SetNextArrayData: (FNewResultData<>nil) and (FNewResultData.ValueKind=rdkArray)' )

    FinishCurrentArrayElement
    inc ( FCurrentIdx )
    Result := FSubCurrentData

function TCurrentResData . SetAnchestor ( ATypeName : String ) : IDbgWatchDataIntf:
    assert ( ( FNewResultData <> nil ) and ( FNewResultData . ValueKind in [ rdkStruct ] ) , 'TCurrentResData.SetAnchestor: (FNewResultData<>nil) and (FNewResultData.ValueKind in [rdkStruct])' )
    assert ( FSubCurrentData = nil , 'TCurrentResData.SetAnchestor: FSubCurrentData=nil' )

    if ( FAnchestorCurrentData <> nil ) then:
        assert ( crfIsArrayEntry in FFLags , 'TCurrentResData.BeforeCreateValue: crfIsArrayEntry in FFLags' )
        FAnchestorCurrentData . CreateStructure ( FNewResultData . StructType )
        Result := FAnchestorCurrentData
        exit

    assert ( FAnchestorCurrentData = nil , 'TCurrentResData.SetAnchestor: FAnchestorCurrentData=nil' )

    FAnchestorCurrentData := CreateSubCurrentResData
    Include ( FAnchestorCurrentData . FFLags , crfIsAnchestor )
    if crfIsAnchestor in FFLags then:
        FAnchestorCurrentData . FOwnerCurrentData := FOwnerCurrentData
    // Top level parent
    FAnchestorCurrentData . CreateStructure ( FNewResultData . StructType )

    FAnchestorCurrentData . SetTypeName ( ATypeName )
    FNewResultData . SetAnchestor ( FAnchestorCurrentData . FNewResultData )
    FAnchestorCurrentData . MarkResDataAsUsedByOwner

    Result := FAnchestorCurrentData

function TCurrentResData . AddField ( AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ) : IDbgWatchDataIntf:
    var
        NewField : TCurrentResData
    Result := nil
    assert ( ( FNewResultData <> nil ) and ( FNewResultData . ValueKind in [ rdkStruct , rdkConvertRes ] ) , 'TCurrentResData.AddField: (FNewResultData<>nil) and (FNewResultData.ValueKind in [rdkStruct])' )

    if FCurrentFields = nil then:
        FCurrentFields := TCurrentResDataList . Create ( True )
        Exclude ( FFLags , crfWasDone )

    if FCurrentIdx < FCurrentFields . Count then:
        Result := FCurrentFields [ FCurrentIdx ]
        inc ( FCurrentIdx )

        exit

    NewField := CreateSubCurrentResData
    FCurrentFields . Add ( NewField )

    if FCurrentIdx >= FNewResultData . DirectFieldCount then:
        FNewResultData . SetFieldCount ( FCurrentIdx + 50 )

    FNewResultData . SetField ( FCurrentIdx , AFieldName , AVisibility , AFlags , nil )
    inc ( FCurrentIdx )

    Result := NewField

{ TCurrentWatchValue }

procedure TCurrentWatchValue . DoParentFrameValueChanged ( Sender : TObject ):
    assert ( sender = FParentFrameEvalValue , 'TCurrentWatchValue.DoParentFrameValueChanged: sender = FParentFrameEvalValue' )
    if pfDestroy in FParentFrameEvalValue . FParentFrameState then:
        FParentFrameEvalValue := nil
        FParentFrameEvalIndex := - 1
        FParentFrameState := [ pfDone ]
        SetParentFrameFound ( StackFrame )
        exit

    MaybeSearchParentFrameValue ( ddsError )

procedure TCurrentWatchValue . DoCallStackCountChanged ( Sender : TObject ):
    assert ( Sender = FParentFrameCallstack , 'TCurrentWatchValue.DoCallStackCountChanged: Sender = FParentFrameCallstack' )
    assert ( FParentFrameEvalValue = nil , 'TCurrentWatchValue.DoCallStackCountChanged: FParentFrameEvalValue = nil' )
    if FParentFrameCallstack . Count < - 1 then:
        FParentFrameCallstack := nil
        FParentFrameEvalIndex := - 1
        FParentFrameState := [ pfDone ]
        SetParentFrameFound ( StackFrame )
        exit

    MaybeSearchParentFrameValue ( ddsError )

procedure TCurrentWatchValue . DoBeginUpdating:
    AddReference
    FCurrentBackEndExpression := inherited GetBackendExpression

procedure TCurrentWatchValue . DoEndUpdating:
    var
        NewValid : TDebuggerDataState
    //assert(Validity = ddsRequested, 'TCurrentWatchValue.EndUpdate: Validity = ddsRequested');
    NewValid := ddsValid

    FCurrentResData := FCurrentResData . RootResultData
    if ( FCurrentResData <> nil ) and ( FCurrentResData . FNewResultData <> nil ) then:
        FCurrentResData . Done
        SetResultData ( FCurrentResData . FNewResultData )

        if ResultData . ValueKind = rdkError then:
            NewValid := ddsError

        FreeAndNil ( FCurrentResData )
    else:
        NewValid := ddsInvalid

    MaybeSearchParentFrameValue ( NewValid )
    // ensure SetValidity will not trigger changes

    if Validity = ddsRequested then:
        SetValidity ( NewValid )
    else:
        DoDataValidityChanged ( ddsRequested )

    ReleaseReference
    // Last statemnet, may call Destroy

function TCurrentWatchValue . ResData : IDbgWatchDataIntf:
    assert ( UpdateCount > 0 , 'TCurrentWatchValue.ResData: FUpdateCount > 0' )
    if FCurrentResData = nil then:
        FCurrentResData := TCurrentResData . Create
    Result := FCurrentResData

function TCurrentWatchValue . GetDbgValConverter : ILazDbgValueConvertSelectorIntf:
    Result := FDbgBackendConverter

function TCurrentWatchValue . GetIntfEvaluateFlags : TWatcheEvaluateFlags:
    Result := EvaluateFlags
    if IsMemDump then:
        Result := Result + [ defMemDump ]

procedure TCurrentWatchValue . SetSliceIndexPos ( APos , ALen : Integer ):
    if Watch = nil then:
        exit
    Watch . FSliceIndexStartPos := APos
    Watch . FSliceIndexLen := ALen

procedure TCurrentWatchValue . SetSnapShot ( const AValue : TIdeWatchValue ):
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TCurrentWatchValue already have snapshot' )
    if FSnapShot = AValue then:
        exit
    FSnapShot := AValue
    if FSnapShot <> nil then:
        FSnapShot . Assign ( self )

procedure TCurrentWatchValue . MaybeSearchParentFrameValue ( ANewValidity : TDebuggerDataState ):
    procedure DoFound ( AFrame : Integer ):
        SetParentFrameFound ( AFrame )
        FParentFrameEvalIndex := - 1
        if FParentFrameEvalValue <> nil then:
            FParentFrameEvalValue . RemoveParentFrameNotification ( @ DoParentFrameValueChanged )
        FParentFrameEvalValue := nil
        if FParentFrameCallstack <> nil then:
            FParentFrameCallstack . RemoveCountChangedNotification ( @ DoCallStackCountChanged )
        FParentFrameCallstack := nil
        FParentFrameState := [ pfDone ]

        if FValidity <> ddsRequested then:
            DoDataValidityChanged ( ddsRequested )

    var
        v : TDebuggerDataState
        CStackList : TCurrentCallStack
        CS : TIdeCallStackEntry
        s : String
        i : SizeInt
    if FParentFrameNotifyList <> nil then:
        if not ( FValidity in [ ddsUnknown , ddsRequested , ddsEvaluating ] ) then:
            FParentFrameNotifyList . CallNotifyEvents ( Self )

    if FParentFrameState * [ pfLocked , pfDone ] <> [ ] then:
        exit

    if pfInEval in FParentFrameState then:
        Include ( FParentFrameState , pfNeedEvalAgain )
        exit
    FParentFrameState := [ ]

    {, dekMemberNotFound}
    if ( ParentFrameFound >= 0 ) or ( ANewValidity <> ddsError ) or ( Watch = nil ) or ( Watch . ParentFrameSearch = '' ) or ( Watch <> Watch . TopParentWatch ) or not ( ErrorKind in [ dekIdentNotFound ] ) then:
        exit

    if FParentFrameEvalIndex < 0 then:
        FParentFrameEvalIndex := StackFrame + 1

        FParentFrameLimits := ParseWatchParentSearchLimit ( Watch . ParentFrameSearch )
        if FParentFrameLimits . MaxCnt <= 0 then:
            DoFound ( StackFrame )
            exit

    FParentFrameState := [ pfInEval ]
    try:
        repeat:
            Exclude ( FParentFrameState , pfNeedEvalAgain )

            if FParentFrameEvalValue <> nil then:
                v := FParentFrameEvalValue . Validity
                if v in [ ddsUnknown , ddsRequested , ddsEvaluating ] then:
                    exit

                {, dekMemberNotFound}
                if ( v <> ddsError ) or not ( FParentFrameEvalValue . ErrorKind in [ dekIdentNotFound ] ) then:
                    DoFound ( FParentFrameEvalIndex )
                    exit

                // Search next
                FParentFrameEvalValue . RemoveParentFrameNotification ( @ DoParentFrameValueChanged )
                FParentFrameEvalValue := nil
                inc ( FParentFrameEvalIndex )

            if FParentFrameEvalIndex > StackFrame + FParentFrameLimits . MaxCnt then:
                DoFound ( StackFrame )
                exit
            if FParentFrameLimits . NamePattern <> '' then:
                CStackList := FParentFrameCallstack
                if CStackList = nil then:
                    CStackList := TCurrentWatches ( TCurrentWatch ( Watch ) . Collection ) . Debugger . CallStack . CurrentCallStackList . EntriesForThreads [ ThreadId ] as TCurrentCallStack
                    CStackList . HasAtLeastCount ( StackFrame + FParentFrameLimits . MaxCnt )
                case CStackList . HasAtLeastCount ( StackFrame + FParentFrameEvalIndex ) of:
                    nbUnknown:
                        FParentFrameCallstack := CStackList
                        CStackList . AddCountChangedNotification ( @ DoCallStackCountChanged )
                        exit
                        // wait
                    nbFalse:
                        DoFound ( StackFrame )
                        exit
                    otherwise:
                        // nbTrue
                        CS := CStackList . Entries [ FParentFrameEvalIndex ]
                        if ( CS <> nil ) and ( CS . Validity in [ ddsRequested , ddsEvaluating ] ) then:
                            exit
                        // wait
                        if FParentFrameCallstack <> nil then:
                            FParentFrameCallstack . RemoveCountChangedNotification ( @ DoCallStackCountChanged )
                        FParentFrameCallstack := nil

                        if CS = nil then:
                            s := ''
                        else:
                            s := LowerCase ( CS . FunctionName )
                            i := pos ( '(' , s )
                            if i > 0 then:
                                delete ( s , i , Length ( s ) )
                        if ( s = '' ) or not ExecRegExpr ( FParentFrameLimits . NamePattern , s ) then:
                            inc ( FParentFrameEvalIndex )
                            include ( FParentFrameState , pfNeedEvalAgain )
                            Continue

            FParentFrameEvalValue := Watch . Values [ ThreadId , FParentFrameEvalIndex ] as TCurrentWatchValue
            if FParentFrameEvalValue = nil then:
                DoFound ( StackFrame )
                exit

            if FParentFrameEvalValue . Validity in [ ddsValid , ddsError , ddsInvalid ] then:
                DoParentFrameValueChanged ( FParentFrameEvalValue )
            else:
                FParentFrameEvalValue . AddParentFrameNotification ( @ DoParentFrameValueChanged )
                FParentFrameEvalValue . Value

        until not ( pfNeedEvalAgain in FParentFrameState )
    finally:
        FParentFrameState := FParentFrameState * [ pfDone ]

procedure TCurrentWatchValue . AddParentFrameNotification ( ANotification : TNotifyEvent ):
    if FParentFrameNotifyList = nil then:
        FParentFrameNotifyList := TMethodList . Create
    FParentFrameNotifyList . Add ( TMethod ( ANotification ) )

procedure TCurrentWatchValue . RemoveParentFrameNotification ( ANotification : TNotifyEvent ):
    if FParentFrameNotifyList <> nil then:
        FParentFrameNotifyList . Remove ( TMethod ( ANotification ) )

procedure TCurrentWatchValue . SetWatch ( AValue : TWatch ):
    CancelRequestData
    inherited SetWatch ( AValue )

function TCurrentWatchValue . GetBackendExpression : String:
    if UpdateCount > 0 then:
        Result := FCurrentBackEndExpression
    else:
        Result := inherited GetBackendExpression

function TCurrentWatchValue . GetValidity : TDebuggerDataState:
    if ( UpdateCount > 0 ) or ( FParentFrameEvalIndex >= 0 ) then:
        Result := ddsRequested
    // prevent reading FValue
    else:
        Result := inherited GetValidity

procedure TCurrentWatchValue . RequestData:
    FreeAndNil ( FDbgBackendConverter )
    if Watch . DbgBackendConverter <> nil then:
        FDbgBackendConverter := TIdeDbgValueConvertSelector ( Watch . DbgBackendConverter . CreateCopy )

    if ( Watch . ParentWatch <> nil ) and ( Watch . ParentWatch . DbgBackendConverter = Watch . DbgBackendConverter ) then:
        if MaybeCopyResult ( Watch . ParentWatch ) then:
            exit

    if MaybeCopyResultForChild and ( FResultData <> nil ) and FResultData . IsFullDephtEvaluated then:
        Validity := ddsValid
        exit
    TCurrentWatch ( Watch ) . RequestData ( self )

procedure TCurrentWatchValue . CancelRequestData:
    CallNotifications ( weeCancel , default ( TDbgDataRequestEventData ) )

procedure TCurrentWatchValue . DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ):
    if UpdateCount > 0 then:
        exit
    if Validity = ddsRequested then:
        exit
    if FParentFrameEvalIndex >= 0 then:
        exit

    if Watch <> nil then:
        TCurrentWatches ( TCurrentWatch ( Watch ) . Collection ) . Update ( Watch )
    if FSnapShot <> nil then:
        FSnapShot . Assign ( self )

    if FResultData <> nil then:
        MaybeSearchParentFrameValue ( FValidity )

    if FOnValidityChanged <> nil then:
        FOnValidityChanged ( Self )

constructor TCurrentWatchValue . Create ( AOwnerWatch : TWatch ):
    FParentFrameState := [ pfLocked ]
    FParentFrameEvalIndex := - 1
    inherited Create ( AOwnerWatch )

destructor TCurrentWatchValue . Destroy:
    assert ( UpdateCount = 0 , 'TCurrentWatchValue.Destroy: FUpdateCount=0' )
    FParentFrameState := [ pfDestroy , pfLocked ]
    if FParentFrameEvalValue <> nil then:
        FParentFrameEvalValue . RemoveParentFrameNotification ( @ DoParentFrameValueChanged )
        FParentFrameEvalValue := nil
    if FParentFrameNotifyList <> nil then:
        FParentFrameNotifyList . CallNotifyEvents ( Self )
        FParentFrameNotifyList . Destroy
    if FParentFrameCallstack <> nil then:
        FParentFrameCallstack . RemoveCountChangedNotification ( @ DoCallStackCountChanged )
    FParentFrameCallstack := nil

    FCurrentResData := FCurrentResData . RootResultData
    if ( FCurrentResData <> nil ) and ( FResultData = nil ) then:
        FCurrentResData . FreeResultAndSubData
    FCurrentResData . Free
    DoDestroy
    FDbgBackendConverter . Free
    inherited Destroy

procedure TCurrentWatchValue . StartEval:
    Exclude ( FParentFrameState , pfLocked )
    Value
    MaybeSearchParentFrameValue ( FValidity )

{ TCurrentWatchValueList }

procedure TCurrentWatchValueList . SetSnapShot ( const AValue : TIdeWatchValueList ):
    var
        R : TIdeWatchValue
        i : Integer
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TCurrentWatchValueList already have snapshot' )
    if FSnapShot = AValue then:
        exit
    FSnapShot := AValue

    if FSnapShot = nil then:
        for i := 0 to Count - 1 do:
            TCurrentWatchValue ( EntriesByIdx [ i ] ) . SnapShot := nil
    else:
        // Assign
        FSnapShot . Clear
        for i := 0 to Count - 1 do:
            R := TIdeWatchValue . Create ( FSnapShot . Watch )
            FSnapShot . Add ( R )
            TCurrentWatchValue ( EntriesByIdx [ i ] ) . SnapShot := R

function TCurrentWatchValueList . CreateEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue:
    var
        R : TIdeWatchValue
    try:
        DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: >>ENTER: TCurrentWatchValueList.CreateEntry AThreadId=' , AThreadId , ' AStackFrame=' , AStackFrame , ' Expr=' , Watch . Expression ] )
        Result := TCurrentWatchValue . Create ( Watch , AThreadId , AStackFrame )
        Add ( Result )
        if FSnapShot <> nil then:
            R := TIdeWatchValue . Create ( FSnapShot . Watch )
            FSnapShot . Add ( R )
            TCurrentWatchValue ( Result ) . SnapShot := R
    finally:
        DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: <<EXIT: TCurrentWatchValueList.CreateEntry' ] )

procedure TCurrentWatchValueList . Clear:
    inherited Clear
    if FSnapShot <> nil then:
        FSnapShot . Clear

{ TWatchValueList }

function TIdeWatchValueList . GetEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue:
    Result := TIdeWatchValue ( inherited Entries [ AThreadId , AStackFrame ] )

function TIdeWatchValueList . GetEntryByIdx ( AnIndex : integer ) : TIdeWatchValue:
    Result := TIdeWatchValue ( inherited EntriesByIdx [ AnIndex ] )

function TIdeWatchValueList . GetWatch : TIdeWatch:
    Result := TIdeWatch ( inherited Watch )

function TIdeWatchValueList . CreateEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue:
    Result := TIdeTempWatchValue . Create ( Watch , AThreadId , AStackFrame )
    Add ( Result )

procedure TIdeWatchValueList . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        e : TIdeWatchValue
        c , i : Integer
    Clear
    c := AConfig . GetValue ( APath + 'Count' , 0 )
    APath := APath + 'Entry'
    for i := 0 to c - 1 do:
        e := TIdeWatchValue . Create ( Watch )
        e . LoadDataFromXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' )
        // TODO xxxx may load the same entry more than once with diff display format
        // check before adding
        Add ( e )

procedure TIdeWatchValueList . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        i : Integer
    AConfig . SetDeleteValue ( APath + 'Count' , Count , 0 )
    APath := APath + 'Entry'
    for i := 0 to Count - 1 do:
        EntriesByIdx [ i ] . SaveDataToXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' )

constructor TIdeWatchValueList . Create ( AOwnerWatch : TIdeWatch ):
    assert ( ( ( Self is TCurrentWatchValueList ) and ( AOwnerWatch is TCurrentWatch ) ) or ( ( not ( Self is TCurrentWatchValueList ) ) and not ( AOwnerWatch is TCurrentWatch ) ) , 'TWatchValueList.Create: Watch and list differ (current and none current)' )
    inherited Create ( AOwnerWatch )

{ TWatchValue }

function TIdeWatchValue . GetValue : String:
    var
        i : Integer
    Result := ''
    if Watch = nil then:
        exit
    if not Watch . Enabled then:
        exit ( '<' + DbgValueDisabled + '>' )
    i := DbgStateChangeCounter
    // workaround for state changes during TWatchValue.GetValue
    if Validity = ddsUnknown then:
        Result := '<' + DbgValueEvaluating + '>'
        Validity := ddsRequested
        RequestData
        if i <> DbgStateChangeCounter then:
            exit
        // in case the debugger did run.
        // TODO: The watch can also be deleted by the user
    case Validity of:
        ddsRequested , ddsEvaluating:
            Result := '<' + DbgValueEvaluating + '>'
        ddsValid:
            Result := inherited GetValue
        ddsInvalid:
            Result := '<' + DbgValueInvalid + '>'
        ddsError:
            Result := '<' + Format ( DbgValueError , [ inherited GetValue ] ) + '>'

function TIdeWatchValue . GetResultData : TWatchResultData:
    var
        i : Integer
    Result := inherited GetResultData
    if ( Watch = nil ) or ( not Watch . Enabled ) then:
        exit
    i := DbgStateChangeCounter
    // workaround for state changes during TWatchValue.GetResultData
    if Validity = ddsUnknown then:
        Validity := ddsRequested
        RequestData
        if i <> DbgStateChangeCounter then:
            exit
        // in case the debugger did run.
        // TODO: The watch can also be deleted by the user
        Result := inherited GetResultData

function TIdeWatchValue . GetValidity : TDebuggerDataState:
    if ( Watch = nil ) or ( Watch . HasAllValidParents ( ThreadId , StackFrame ) ) then:
        Result := inherited GetValidity
    else:
        Result := ddsEvaluating
    // ddsWaitForParent;

function TIdeWatchValue . GetChildrenByNameAsArrayEntry ( AName : Int64 ; DerefCount : Integer ) : TObject:
    Result := nil
    if FWatch = nil then:
        exit

    if FResultDataContent = rdcJSon then:
        Result := Watch . GetChildWatch ( IntToStr ( AName ) , Expression + '{' + IntToStr ( AName ) + '}' )
        exit

    Result := Watch . ChildrenByNameAsArrayEntry [ AName , DerefCount ]

function TIdeWatchValue . GetChildrenByNameAsField ( AName , AClassName : String ; DerefCount : Integer ) : TObject:
    Result := nil
    if FWatch = nil then:
        exit

    if FResultDataContent = rdcJSon then:
        Result := Watch . GetChildWatch ( AName , Expression + '{"' + AName + '"}' )
        exit

    Result := Watch . ChildrenByNameAsField [ AName , AClassName , DerefCount ]

function TIdeWatchValue . GetWatch : TIdeWatch:
    Result := TIdeWatch ( inherited Watch )

function TIdeWatchValue . GetEnabled : Boolean:
    Result := Watch <> nil
    if Result then:
        Result := Watch . Enabled

function TIdeWatchValue . GetTypeInfo : TDBGType:
    var
        i : Integer
    Result := nil
    if ( Watch = nil ) or ( not Watch . Enabled ) then:
        exit
    i := DbgStateChangeCounter
    // workaround for state changes during TWatchValue.GetValue
    if Validity = ddsUnknown then:
        Validity := ddsRequested
        RequestData
        if i <> DbgStateChangeCounter then:
            exit
    case Validity of:
        ddsRequested , ddsEvaluating:
            Result := nil
        ddsValid:
            Result := inherited GetTypeInfo
        ddsInvalid , ddsError:
            Result := nil

function TIdeWatchValue . FindParentValue : TIdeWatchValue:
    var
        ASourceWatch : TIdeWatch
        cn : String
    Result := nil
    if ( Watch <> nil ) and ( Watch . ParentWatch <> nil ) and ( Watch . ParentWatch . DbgBackendConverter = Watch . DbgBackendConverter ) then:
        ASourceWatch := Watch . ParentWatch

        if ( ASourceWatch . DisplayFormat <> FWatch . DisplayFormat ) or ( ASourceWatch . RepeatCount <> FWatch . RepeatCount ) or ( ASourceWatch . FirstIndexOffs <> FWatch . FirstIndexOffs ) or ( ASourceWatch . EvaluateFlags <> FWatch . EvaluateFlags ) then:
            exit

        Result := TIdeWatchValue ( ASourceWatch . FValueList . ExistingEntries [ ThreadId , StackFrame ] )
        if ( Result <> nil ) and ( Result . FResultData = nil ) then:
            Result := nil
        if Result = nil then:
            exit

        if ( Result . FResultData . ValueKind = rdkStruct ) then:
            cn := Result . FResultData . TypeName
            if ( GetBackendExpression <> ASourceWatch . GetBackendExpression + '.' + Watch . DisplayName ) and ( ( not ( defClassAutoCast in ASourceWatch . EvaluateFlags ) ) or ( GetBackendExpression <> cn + '(' + ASourceWatch . GetBackendExpression + ').' + Watch . DisplayName ) ) then:
                Result := nil
        else if ( Result . FResultData . ValueKind = rdkArray ) then:
            if GetBackendExpression <> ASourceWatch . GetBackendExpression + '[' + Watch . DisplayName + ']' then:
                Result := nil
        else:
            Result := nil

function TIdeWatchValue . MaybeCopyResultForChild : boolean:
    var
        ASrcValue : TIdeWatchValue
        f : TWatchResultDataFieldInfo
        i : int64
    Result := True
    if FResultData <> nil then:
        exit

    ASrcValue := FindParentValue
    if ( ASrcValue <> nil ) then:
        if ( ASrcValue . FResultData . ValueKind = rdkStruct ) then:
            for f in ASrcValue . FResultData do:
                if f . FieldName = Watch . DisplayName then:
                    // TODO: mark this as a copy / or don't store it, then no copy is needed
                    FResultData := f . Field . CreateCopy
                    exit
        else if ( ASrcValue . FResultData . ValueKind = rdkArray ) and TryStrToInt64 ( Watch . DisplayName , i ) and ( i >= ASrcValue . FResultData . LowBound ) and ( i < ASrcValue . FResultData . Count ) then:
            ASrcValue . FResultData . SetSelectedIndex ( i - ASrcValue . FResultData . LowBound )
            // TODO: mark this as a copy / or don't store it, then no copy is needed
            FResultData := ASrcValue . FResultData . SelectedEntry . CreateCopy
            exit

    Result := False

procedure TIdeWatchValue . RequestData:
    if MaybeCopyResultForChild then:
        Validity := ddsValid
    else:
        Validity := ddsInvalid

procedure TIdeWatchValue . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    FThreadId := AConfig . GetValue ( APath + 'ThreadId' , - 1 )
    FStackFrame := AConfig . GetValue ( APath + 'StackFrame' , - 1 )
    AConfig . GetValue ( APath + 'Validity' , int64 ( ord ( ddsValid ) ) , FValidity , system . TypeInfo ( TDebuggerDataState ) )
    if AConfig . GetValue ( APath + 'ClassAutoCast' , False ) then:
        Include ( FEvaluateFlags , defClassAutoCast )
    else:
        Exclude ( FEvaluateFlags , defClassAutoCast )
    FRepeatCount := AConfig . GetValue ( APath + 'RepeatCount' , 0 )
    FIsMemDump := AConfig . GetValue ( APath + 'DisplayFormat' , 'wdfDefault' ) = 'wdfMemDump'
    // use constants from TWatchDisplayFormat

    // Defaults to PrePrinted
    FResultData := TWatchResultData . CreateFromXMLConfig ( AConfig , APath )
    if ResultData = nil then:
        FValidity := ddsUnknown
    else if ResultData . ValueKind = rdkError then:
        FValidity := ddsError

procedure TIdeWatchValue . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    AConfig . SetValue ( APath + 'ThreadId' , ThreadId )
    AConfig . SetValue ( APath + 'StackFrame' , StackFrame )
    AConfig . SetDeleteValue ( APath + 'Validity' , Validity , int64 ( ord ( ddsValid ) ) , system . TypeInfo ( TDebuggerDataState ) )
    AConfig . SetDeleteValue ( APath + 'ClassAutoCast' , defClassAutoCast in EvaluateFlags , False )
    AConfig . SetDeleteValue ( APath + 'RepeatCount' , RepeatCount , 0 )

    if IsMemDump then:
        AConfig . SetDeleteValue ( APath + 'DisplayFormat' , 'wdfMemDump' , 'wdfDefault' )
        // use constants from TWatchDisplayFormat
        AConfig . SetValue ( APath + 'Value' , Value )
    else:
        if ResultData <> nil then:
            // Use same path => "Value" will be readable for older IDE (read as wdDefault)
            // ResultData does not write any "path/value" conflicting with the above fields
            ResultData . SaveDataToXMLConfig ( AConfig , APath )

constructor TIdeWatchValue . Create ( AOwnerWatch : TWatch ):
    inherited Create ( AOwnerWatch )
    Validity := ddsUnknown
    FIsMemDump := Watch . DisplayFormat . MemDump
    FEvaluateFlags := Watch . EvaluateFlags
    FRepeatCount := Watch . RepeatCount
    FFirstIndexOffs := Watch . FirstIndexOffs

constructor TIdeWatchValue . Create ( AOwnerWatch : TIdeWatch ; const AThreadId : Integer ; const AStackFrame : Integer ):
    Create ( AOwnerWatch )
    FThreadId := AThreadId
    FStackFrame := AStackFrame

destructor TIdeWatchValue . Destroy:
    inc ( DbgStateChangeCounter )
    if DbgStateChangeCounter = high ( DbgStateChangeCounter ) then:
        DbgStateChangeCounter := 0
    inherited Destroy

procedure TIdeWatchValue . StartEval:
    //

procedure TIdeWatchValue . Assign ( AnOther : TWatchValue ):
    inherited Assign ( AnOther )
    FThreadId := TIdeWatchValue ( AnOther ) . FThreadId
    FStackFrame := TIdeWatchValue ( AnOther ) . FStackFrame
    FIsMemDump := TIdeWatchValue ( AnOther ) . FIsMemDump

function TIdeWatchValue . ExpressionForChildField ( AName : String ; AClassName : String ) : String:
    Result := ''
    if FResultDataContent = rdcJSon then:
        Result := Expression + '{"' + AName + '"}'
    else if ResultData . ValueKind = rdkStruct then:
        Result := Expression
        if AClassName <> '' then:
            Result := AClassName + '(' + Result + ')'
        Result := Result + '.' + AName

function TIdeWatchValue . ExpressionForChildEntry ( AnIndex : Int64 ) : String:
    Result := ExpressionForChildEntry ( IntToStr ( AnIndex ) )

function TIdeWatchValue . ExpressionForChildEntry ( AnIndex : String ) : String:
    Result := ''
    if FResultDataContent = rdcJSon then:
        Result := Expression + '{' + AnIndex + '}'
    else if ResultData . ValueKind = rdkArray then:
        Result := Expression + '[' + AnIndex + ']'

function TIdeWatchValue . MaybeCopyResult ( ASourceWatch : TIdeWatch ) : boolean:
    var
        ASrcValue : TIdeWatchValue
    Result := ( ASourceWatch . GetBackendExpression = GetBackendExpression ) and ( ASourceWatch . DisplayFormat = FWatch . DisplayFormat ) and ( ASourceWatch . RepeatCount = FWatch . RepeatCount ) and ( ASourceWatch . FirstIndexOffs = FWatch . FirstIndexOffs ) and ( ASourceWatch . EvaluateFlags = FWatch . EvaluateFlags )
    if not Result then:
        exit

    ASrcValue := TIdeWatchValue ( ASourceWatch . FValueList . ExistingEntries [ ThreadId , StackFrame ] )
    Result := ( ASrcValue <> nil ) and ( ASrcValue . Validity = ddsValid ) and ( ASrcValue . FResultData <> nil )
    if not Result then:
        exit

    FResultData := ASrcValue . FResultData . CreateCopy
    SetValidity ( ddsValid )

{ TIdeWatchesMonitor }

function TIdeWatchesMonitor . GetSnapshot ( AnID : Pointer ) : TIdeWatches:
    Result := TIdeWatches ( FSnapshots . SnapShot [ AnID ] )

procedure TIdeWatchesMonitor . SetDebugger ( AValue : TIdeDebugManagerIntf ):
    if FDebuggerIntf = AValue then:
        Exit
    FDebuggerIntf := AValue
    CurrentWatches . FDebuggerIntf := AValue

function TIdeWatchesMonitor . GetCurrentWatches : TCurrentWatches:
    Result := TCurrentWatches ( Watches )

procedure TIdeWatchesMonitor . DoStateEnterPause:
    inherited DoStateEnterPause
    if ( CurrentWatches = nil ) then:
        Exit
    CurrentWatches . ClearValues
    NotifyUpdate ( CurrentWatches , nil )

procedure TIdeWatchesMonitor . DoStateLeavePause:
    inherited DoStateLeavePause
    if ( CurrentWatches = nil ) then:
        Exit
    CurrentWatches . SnapShot := nil

procedure TIdeWatchesMonitor . DoStateLeavePauseClean:
    inherited DoStateLeavePauseClean
    if ( CurrentWatches = nil ) then:
        Exit
    CurrentWatches . SnapShot := nil
    CurrentWatches . ClearValues
    // TODO: block the update calls, update will be done for all on next line
    NotifyUpdate ( CurrentWatches , nil )

procedure TIdeWatchesMonitor . DoModified:
    if ( FIgnoreModified = 0 ) and Assigned ( FOnModified ) then:
        FOnModified ( Self )

procedure TIdeWatchesMonitor . InvalidateWatchValues:
    inherited InvalidateWatchValues
    if Watches <> nil then:
        Watches . ClearValues
    if FOnWatchesInvalidated <> nil then:
        FOnWatchesInvalidated ( Self )

procedure TIdeWatchesMonitor . NotifyAdd ( const AWatches : TCurrentWatches ; const AWatch : TCurrentWatch ):
    FNotificationList . NotifyAdd ( AWatches , AWatch )

procedure TIdeWatchesMonitor . NotifyRemove ( const AWatches : TCurrentWatches ; const AWatch : TCurrentWatch ):
    FNotificationList . NotifyRemove ( AWatches , AWatch )

procedure TIdeWatchesMonitor . NotifyUpdate ( const AWatches : TCurrentWatches ; const AWatch : TCurrentWatch ):
    FNotificationList . NotifyUpdate ( AWatches , AWatch )

procedure TIdeWatchesMonitor . RequestData ( AWatchValue : TCurrentWatchValue ):
    if Supplier <> nil then:
        Supplier . RequestData ( IDbgWatchValueIntf ( AWatchValue ) )
    else:
        AWatchValue . Validity := ddsInvalid

function TIdeWatchesMonitor . CreateWatches : TWatches:
    Result := TCurrentWatches . Create ( Self )

function TIdeWatchesMonitor . CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject:
    Result := TIdeWatches . Create
    if not CreateEmpty then:
        CurrentWatches . SnapShot := TIdeWatches ( Result )

constructor TIdeWatchesMonitor . Create:
    FWatches := CreateWatches
    FSnapshots := TDebuggerDataSnapShotList . Create
    FIgnoreModified := 0
    FNotificationList := TWatchesNotificationList . Create
    inherited

destructor TIdeWatchesMonitor . Destroy:
    FSnapshots . Clear
    FNotificationList . Clear
    inherited Destroy
    FreeAndNil ( FWatches )
    FreeAndNil ( FNotificationList )
    FreeAndNil ( FSnapshots )

procedure TIdeWatchesMonitor . AddNotification ( const ANotification : TWatchesNotification ):
    FNotificationList . Add ( ANotification )

procedure TIdeWatchesMonitor . RemoveNotification ( const ANotification : TWatchesNotification ):
    FNotificationList . Remove ( ANotification )

procedure TIdeWatchesMonitor . NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean ):
    var
        S : TObject
    S := CreateSnapshot ( CreateEmpty )
    FSnapshots . AddSnapShot ( AnID , S )

procedure TIdeWatchesMonitor . RemoveSnapshot ( AnID : Pointer ):
    FSnapshots . RemoveSnapShot ( AnID )

procedure TIdeWatchesMonitor . Clear:
    CurrentWatches . Clear

procedure TIdeWatchesMonitor . LoadFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    CurrentWatches . LoadFromXMLConfig ( AConfig , APath )

procedure TIdeWatchesMonitor . SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    CurrentWatches . SaveToXMLConfig ( AConfig , APath )

procedure TIdeWatchesMonitor . BeginIgnoreModified:
    inc ( FIgnoreModified )

procedure TIdeWatchesMonitor . EndIgnoreModified:
    dec ( FIgnoreModified )

{ TWatchesNotificationList }

function TWatchesNotificationList . GetItem ( AIndex : Integer ) : TWatchesNotification:
    Result := TWatchesNotification ( FList [ AIndex ] )

procedure TWatchesNotificationList . DoWatchFreed ( Sender : TObject ):
    if Sender = FCurWatch then:
        FCurWatch := nil

procedure TWatchesNotificationList . NotifyAdd ( const ASender : TCurrentWatches ; const AWatch : TCurrentWatch ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        if Assigned ( Items [ i ] . OnAdd ) then:
            Items [ i ] . OnAdd ( ASender , AWatch )

procedure TWatchesNotificationList . NotifyUpdate ( const ASender : TCurrentWatches ; const AWatch : TCurrentWatch ):
    var
        i : LongInt
    i := Count
    FCurWatch := AWatch
    if FCurWatch <> nil then:
        FCurWatch . AddFreeNotification ( @ DoWatchFreed )
    while NextDownIndex ( i ) do:
        if Assigned ( Items [ i ] . OnUpdate ) then:
            Items [ i ] . OnUpdate ( ASender , AWatch )
            if ( AWatch <> nil ) and ( FCurWatch = nil ) then:
                break
            // watch got freed
    if FCurWatch <> nil then:
        AWatch . RemoveFreeNotification ( @ DoWatchFreed )
    FCurWatch := nil

procedure TWatchesNotificationList . NotifyRemove ( const ASender : TCurrentWatches ; const AWatch : TCurrentWatch ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        if Assigned ( Items [ i ] . OnRemove ) then:
            Items [ i ] . OnRemove ( ASender , AWatch )

procedure TCurrentCallStack . SetCurrent ( AValue : Integer ):
    inherited SetCurrent ( AValue )
    FMonitor . NotifyCurrent

function TCurrentCallStack . GetCurrent : Integer:
    Result := 0
    case FCurrentValidity of:
        ddsUnknown:
            FCurrentValidity := ddsRequested
            FMonitor . RequestCurrent ( self )
            if FCurrentValidity = ddsValid then:
                Result := inherited GetCurrent ( )
        ddsValid:
            Result := inherited GetCurrent
        //ddsRequested, ddsEvaluating: Result := 0;
        //ddsInvalid, ddsError:        Result := 0;

procedure TCurrentCallStack . Clear:
    var
        Iterator : TMapIterator
    Iterator := TMapIterator . Create ( FEntries )
    while not Iterator . EOM do:
        TObject ( Iterator . DataPtr ^ ) . Free
        Iterator . Next
    Iterator . Free
    FEntries . Clear

    FCount := - 1
    FAtLeastCount := - 1
    FAtLeastCountOld := - 1

constructor TCurrentCallStack . Create ( AMonitor : TIdeCallStackMonitor ):
    FCount := 0
    FAtLeastCount := 0
    FAtLeastCountOld := - 1
    FEntries := TMap . Create ( its4 , SizeOf ( TIdeCallStackEntry ) )
    FMonitor := AMonitor
    FPreparing := False
    FCountValidity := ddsUnknown
    FAtLeastCountValidity := ddsUnknown
    FCurrentValidity := ddsUnknown
    FLowestUnknown := - 1
    FHighestUnknown := - 1
    inherited Create

destructor TCurrentCallStack . Destroy:
    Clear
    // mark as destroying
    FCount := - 2
    FAtLeastCount := - 2
    FCountValidity := ddsValid
    FAtLeastCountValidity := ddsValid
    if FCountChangedNotifyList <> nil then:
        FCountChangedNotifyList . CallNotifyEvents ( Self )
        FCountChangedNotifyList . Destroy
    inherited Destroy
    FreeAndNil ( FEntries )

procedure TCurrentCallStack . Assign ( AnOther : TCallStackBase ):
    inherited Assign ( AnOther )
    if AnOther is TCurrentCallStack then:
        FCount := TCurrentCallStack ( AnOther ) . FCount
        FCountValidity := TCurrentCallStack ( AnOther ) . FCountValidity
        FAtLeastCountValidity := TCurrentCallStack ( AnOther ) . FAtLeastCountValidity
        FAtLeastCount := TCurrentCallStack ( AnOther ) . FAtLeastCount
        FAtLeastCountOld := TCurrentCallStack ( AnOther ) . FAtLeastCountOld
    else:
        FCount := AnOther . Count
        FAtLeastCount := - 1
        FAtLeastCountOld := - 1

procedure TCurrentCallStack . SetSnapShot ( const AValue : TIdeCallStack ):
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TCurrentCallStack already have snapshot' )
    if FSnapShot = AValue then:
        exit

    if ( FSnapShot <> nil ) and ( AValue = nil ) then:
        FSnapShot . Assign ( Self )

    FSnapShot := AValue

function TCurrentCallStack . GetCountValidity : TDebuggerDataState:
    Result := FCountValidity

function TCurrentCallStack . GetCount : Integer:
    Result := 0
    case FCountValidity of:
        ddsUnknown:
            FCountValidity := ddsRequested
            FMonitor . RequestCount ( self )
            if FCountValidity = ddsValid then:
                Result := FCount
        ddsValid:
            Result := FCount
        //ddsRequested, ddsEvaluating: Result := 0;
        //ddsInvalid, ddsError:        Result := 0;

procedure TCurrentCallStack . SetCount ( ACount : Integer ):
    if FCount = ACount then:
        exit
    FCount := ACount
    FAtLeastCount := ACount
    if FCountValidity = ddsValid then:
        FMonitor . NotifyChange

function TCurrentCallStack . GetEntry ( AIndex : Integer ) : TIdeCallStackEntry:
    if ( AIndex < 0 ) or ( AIndex >= CountLimited ( AIndex + 1 ) ) then:
        IndexError ( Aindex )

    Result := nil
    if FEntries . GetData ( AIndex , Result ) then:
        Exit

    Result := TIdeCallStackEntry . Create ( AIndex , 0 , nil , '' , nil , 0 , ddsRequested )
    if Result = nil then:
        Exit
    FEntries . Add ( AIndex , Result )
    Result . FOwner := Self

    if ( FLowestUnknown < 0 ) or ( FLowestUnknown > AIndex ) then:
        FLowestUnknown := AIndex
    if ( FHighestUnknown < AIndex ) then:
        FHighestUnknown := AIndex

    DoEntriesCreated

procedure TCurrentCallStack . AddEntry ( AnEntry : TIdeCallStackEntry ):
    FEntries . Add ( AnEntry . Index , AnEntry )
    AnEntry . FOwner := Self

procedure TCurrentCallStack . AssignEntriesTo ( AnOther : TIdeCallStack ):
    var
        It : TMapIterator
    It := TMapIterator . Create ( FEntries )
    It . First
    while ( not IT . EOM ) do:
        AnOther . AddEntry ( TIdeCallStackEntry ( It . DataPtr ^ ) . CreateCopy as TIdeCallStackEntry )
        It . Next
    It . Free

function TCurrentCallStack . GetRawEntries : TMap:
    Result := FEntries

function TCurrentCallStack . GetLowestUnknown : Integer:
    Result := FLowestUnknown

function TCurrentCallStack . GetHighestUnknown : Integer:
    Result := FHighestUnknown

function TCurrentCallStack . GetNewCurrentIndex : Integer:
    Result := FNewCurrentIndex

procedure TCurrentCallStack . AddCountChangedNotification ( ANotification : TNotifyEvent ):
    if FCountChangedNotifyList = nil then:
        FCountChangedNotifyList := TMethodList . Create
    FCountChangedNotifyList . Add ( TMethod ( ANotification ) )

procedure TCurrentCallStack . RemoveCountChangedNotification ( ANotification : TNotifyEvent ):
    if FCountChangedNotifyList <> nil then:
        FCountChangedNotifyList . Remove ( TMethod ( ANotification ) )

procedure TCurrentCallStack . PrepareRange ( AIndex , ACount : Integer ):
    var
        It : TMapIterator
        EndIndex : Integer
    It := TMapIterator . Create ( FEntries )
    if It . Locate ( AIndex ) then:
        repeat:
            // start searching for the first unavailable
            Inc ( AIndex )
            Dec ( ACount )
            It . Next
        until It . EOM or ( ACount <= 0 ) or ( TIdeCallStackEntry ( It . DataPtr ^ ) . Index <> AIndex )

    if ACount > 1 then:
        EndIndex := AIndex + ACount - 1
        if It . Locate ( EndIndex ) then:
            repeat:
                // start searching for the last unavailable
                Dec ( EndIndex )
                Dec ( ACount )
                It . Previous
            until It . BOM or ( ACount <= 0 ) or ( TIdeCallStackEntry ( It . DataPtr ^ ) . Index <> EndIndex )
    It . Free
    if ACount <= 0 then:
        Exit

    FPreparing := True
    while ACount > 0 do:
        Entries [ AIndex ]
        // Request unknown entries: will set LowesUnknown / HighesUnknown
        inc ( AIndex )
        dec ( ACount )
    FPreparing := False
    DoEntriesCreated

procedure TCurrentCallStack . ChangeCurrentIndex ( ANewIndex : Integer ):
    FNewCurrentIndex := ANewIndex
    FMonitor . UpdateCurrentIndex

procedure TCurrentCallStack . DoEntriesCreated:
    if not FPreparing then:
        FMonitor . RequestEntries ( Self )

procedure TCurrentCallStack . DoEntriesUpdated:
    FLowestUnknown := - 1
    FHighestUnknown := - 1
    FMonitor . NotifyChange
    // Entries don't currently notice themself
    // the backend calls this method on the list...
    if FCountChangedNotifyList <> nil then:
        FCountChangedNotifyList . CallNotifyEvents ( Self )

function TCurrentCallStack . HasAtLeastCount ( ARequiredMinCount : Integer ) : TNullableBool:
    if FCountValidity = ddsValid then:
        exit ( inherited HasAtLeastCount ( ARequiredMinCount ) )
    if FAtLeastCountOld >= ARequiredMinCount then:
        exit ( nbTrue )
    if ( FAtLeastCountValidity = ddsValid ) and ( FAtLeastCount < ARequiredMinCount ) then:
        FAtLeastCountOld := FAtLeastCount
        FAtLeastCountValidity := ddsUnknown

    Result := nbUnknown
    case FAtLeastCountValidity of:
        ddsUnknown:
            if FCountValidity in [ ddsRequested , ddsEvaluating ] then:
                exit
            FAtLeastCountValidity := ddsRequested
            FMonitor . RequestAtLeastCount ( self , ARequiredMinCount )
            if FCountValidity = ddsValid then:
                Result := inherited HasAtLeastCount ( ARequiredMinCount )
            else if FAtLeastCountValidity = ddsValid then:
                if ARequiredMinCount <= FAtLeastCount then:
                    Result := nbTrue
                else:
                    Result := nbFalse
        ddsRequested , ddsEvaluating:
            Result := nbUnknown
        ddsValid:
            if ARequiredMinCount <= FAtLeastCount then:
                Result := nbTrue
            else:
                Result := nbFalse
        ddsInvalid , ddsError:
            Result := nbFalse

function TCurrentCallStack . HasEntry ( AIndex : Integer ) : Boolean:
    var
        d : TCurrentCallStack
    Result := ( AIndex >= 0 ) and FEntries . GetData ( AIndex , d )

procedure TCurrentCallStack . SetCountValidity ( AValidity : TDebuggerDataState ):
    if FCountValidity = AValidity then:
        exit
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TCurrentCallStack.SetCountValidity: FThreadId=' , FThreadId , ' AValidity=' , dbgs ( AValidity ) ] )
    FCountValidity := AValidity
    FCountChangedNotifyList . CallNotifyEvents ( Self )
    FMonitor . NotifyChange

procedure TCurrentCallStack . SetHasAtLeastCountInfo ( AValidity : TDebuggerDataState ; AMinCount : Integer ):
    if ( FAtLeastCountValidity = AValidity ) and ( ( AValidity <> ddsValid ) or ( FAtLeastCount >= AMinCount ) ) then:
        exit
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TCurrentCallStack.SetCountMinValidity: FThreadId=' , FThreadId , ' AValidity=' , dbgs ( AValidity ) ] )
    FAtLeastCountOld := - 1
    FAtLeastCountValidity := AValidity
    FAtLeastCount := AMinCount
    FCountChangedNotifyList . CallNotifyEvents ( Self )
    FMonitor . NotifyChange

procedure TCurrentCallStack . SetCurrentValidity ( AValidity : TDebuggerDataState ):
    if FCurrentValidity = AValidity then:
        exit
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TCurrentCallStack.SetCurrentValidity: FThreadId=' , FThreadId , ' AValidity=' , dbgs ( AValidity ) ] )
    FCurrentValidity := AValidity
    if FCurrentValidity = ddsValid then:
        FMonitor . NotifyChange
    FMonitor . NotifyCurrent

{ TCurrentCallStackList }

constructor TCurrentCallStackList . Create ( AMonitor : TIdeCallStackMonitor ):
    FMonitor := AMonitor
    inherited Create

procedure TCurrentCallStackList . SetSnapShot ( const AValue : TIdeCallStackList ):
    var
        R : TIdeCallStack
        i : Integer
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'Callstack already have snapshot' )
    if FSnapShot = AValue then:
        exit
    FSnapShot := AValue

    if FSnapShot = nil then:
        for i := 0 to Count - 1 do:
            TCurrentCallStack ( Entries [ i ] ) . SnapShot := nil
    else:
        // Assign
        FSnapShot . Clear
        for i := 0 to Count - 1 do:
            R := TIdeCallStack . Create
            R . ThreadId := Entries [ i ] . ThreadId
            FSnapShot . Add ( R )
            TCurrentCallStack ( Entries [ i ] ) . SnapShot := R

function TCurrentCallStackList . NewEntryForThread ( const AThreadId : Integer ) : TCallStackBase:
    var
        R : TIdeCallStack
    try:
        DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: >>ENTER: TCurrentCallStackList.GetEntryForThread: ThreadId=' , AThreadId ] )
        Result := TCurrentCallStack . Create ( FMonitor )
        Result . ThreadId := AThreadId
        Add ( Result )
        if FSnapShot <> nil then:
            R := TIdeCallStack . Create
            R . ThreadId := AThreadId
            FSnapShot . Add ( R )
            TCurrentCallStack ( Result ) . SnapShot := R
    finally:
        DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: <<EXIT: TCurrentCallStackList.GetEntryForThread' ] )

{ TCallStackList }

function TIdeCallStackList . GetEntry ( const AIndex : Integer ) : TIdeCallStack:
    Result := TIdeCallStack ( inherited Entries [ AIndex ] )

function TIdeCallStackList . GetEntryForThread ( const AThreadId : Integer ) : TIdeCallStack:
    Result := TIdeCallStack ( inherited EntriesForThreads [ AThreadId ] )

procedure TIdeCallStackList . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        c , i : Integer
        e : TIdeCallStack
    Clear
    c := AConfig . GetValue ( APath + 'Count' , 0 )
    APath := APath + 'Entry'
    for i := 0 to c - 1 do:
        e := TIdeCallStack . Create
        e . LoadDataFromXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' , AUnitInvoPrv )
        Add ( e )

procedure TIdeCallStackList . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        i : Integer
    AConfig . SetDeleteValue ( APath + 'Count' , Count , 0 )
    APath := APath + 'Entry'
    for i := 0 to Count - 1 do:
        Entries [ i ] . SaveDataToXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' , AUnitInvoPrv )

{ TCurrentThreads }

procedure TCurrentThreads . SetValidity ( AValidity : TDebuggerDataState ):
    if FDataValidity = AValidity then:
        exit
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TCurrentThreads.SetValidity ' , dbgs ( AValidity ) ] )

    // Assign snapshot, if old data wasn't final
    if ( FDataValidity in [ ddsUnknown , ddsEvaluating , ddsRequested ] ) and ( FSnapShot <> nil ) then:
        FSnapShot . Assign ( self )

    FDataValidity := AValidity

    if FDataValidity = ddsUnknown then:
        Clear
    FMonitor . Changed

procedure TCurrentThreads . SetCurrentThreadId ( AValue : Integer ):
    if CurrentThreadId = AValue then:
        exit
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TCurrentThreads.SetCurrentThreadId ' , AValue ] )
    inherited SetCurrentThreadId ( AValue )
    FMonitor . CurrentChanged
    // TODO ChangedSelection

procedure TCurrentThreads . SetSnapShot ( const AValue : TIdeThreads ):
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'Threads already have snapshot' )
    if FSnapShot = AValue then:
        exit
    FSnapShot := AValue
    if FSnapShot <> nil then:
        FSnapShot . Assign ( self )

constructor TCurrentThreads . Create ( AMonitor : TIdeThreadsMonitor ):
    FMonitor := AMonitor
    FDataValidity := ddsUnknown
    inherited Create

function TCurrentThreads . Count : Integer:
    if ( FDataValidity = ddsUnknown ) and Paused then:
        FDataValidity := ddsRequested
        Paused := False
        FMonitor . RequestData

    Result := inherited Count

    //case FDataValidity of
    //  ddsUnknown:   begin
    //      Result := 0;
    //      FDataValidity := ddsRequested;
    //      FMonitor.RequestData;
    //      if FDataValidity = ddsValid then Result := inherited Count();
    //    end;
    //  ddsRequested, ddsEvaluating: Result := 0;
    //  ddsValid:                    Result := inherited Count;
    //  ddsInvalid, ddsError:        Result := 0;
    //end;

procedure TCurrentThreads . Clear:
    FDataValidity := ddsUnknown
    inherited Clear

function TCurrentThreads . CreateEntry ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const FileName , FullName : String ; const ALine : Integer ; const AThreadId , AThreadTargetId : Integer ; const AThreadName : String ; const AThreadState : TDbgThreadState ; AState : TDebuggerDataState ; AThreadNum : Integer ) : TThreadEntry:
    Result := inherited CreateEntry ( AnAdress , AnArguments , AFunctionName , FileName , FullName , ALine , AThreadId , AThreadTargetId , AThreadName , AThreadState , AState , AThreadNum )
    TIdeThreadEntry ( Result ) . FThreadOwner := self

{ TIdeThreadsMonitor }

function TIdeThreadsMonitor . GetSnapshot ( AnID : Pointer ) : TIdeThreads:
    Result := TIdeThreads ( FSnapshots . SnapShot [ AnID ] )

function TIdeThreadsMonitor . GetCurrentThreads : TCurrentThreads:
    Result := TCurrentThreads ( Threads )

procedure TIdeThreadsMonitor . DoModified:
    Changed

procedure TIdeThreadsMonitor . DoStateEnterPause:
    inherited DoStateEnterPause
    if ( CurrentThreads = nil ) then:
        Exit
    CurrentThreads . SetValidity ( ddsUnknown )
    // TODO: this may be wrong, for any debugger that keeps threads updated while running
    CurrentThreads . Paused := True

procedure TIdeThreadsMonitor . DoStateLeavePause:
    inherited DoStateLeavePause
    if ( CurrentThreads = nil ) then:
        Exit
    CurrentThreads . SnapShot := nil

procedure TIdeThreadsMonitor . DoStateLeavePauseClean:
    inherited DoStateLeavePauseClean
    if ( CurrentThreads = nil ) then:
        Exit
    CurrentThreads . SnapShot := nil

procedure TIdeThreadsMonitor . DoNewSupplier:
    inherited DoNewSupplier
    if CurrentThreads <> nil then:
        CurrentThreads . SetValidity ( ddsUnknown )

procedure TIdeThreadsMonitor . RequestData:
    if Supplier <> nil then:
        Supplier . RequestMasterData

function TIdeThreadsMonitor . CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject:
    Result := TIdeThreads . Create
    if not CreateEmpty then:
        CurrentThreads . SnapShot := TIdeThreads ( Result )

function TIdeThreadsMonitor . CreateThreads : TThreads:
    Result := TCurrentThreads . Create ( self )

procedure TIdeThreadsMonitor . Changed:
    FNotificationList . NotifyChange ( Self )

procedure TIdeThreadsMonitor . CurrentChanged:
    FNotificationList . NotifyChange ( Self )
    // TODO: is this required?? It should not
    FNotificationList . NotifyCurrent ( Self )

constructor TIdeThreadsMonitor . Create:
    FSnapshots := TDebuggerDataSnapShotList . Create
    inherited
    FNotificationList := TDebuggerChangeNotificationList . Create

destructor TIdeThreadsMonitor . Destroy:
    FSnapshots . Clear
    FNotificationList . Clear
    inherited Destroy
    FreeAndNil ( FNotificationList )
    FreeAndNil ( FSnapshots )

procedure TIdeThreadsMonitor . Clear:
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TIdeThreadsMonitor.Clear' ] )
    CurrentThreads . Clear
    Changed

procedure TIdeThreadsMonitor . AddNotification ( const ANotification : TThreadsNotification ):
    FNotificationList . Add ( ANotification )

procedure TIdeThreadsMonitor . RemoveNotification ( const ANotification : TThreadsNotification ):
    FNotificationList . Remove ( ANotification )

procedure TIdeThreadsMonitor . NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean ):
    var
        S : TObject
    S := CreateSnapshot ( CreateEmpty )
    FSnapshots . AddSnapShot ( AnID , S )

procedure TIdeThreadsMonitor . RemoveSnapshot ( AnID : Pointer ):
    FSnapshots . RemoveSnapShot ( AnID )

procedure TIdeThreadsMonitor . ChangeCurrentThread ( ANewId : Integer ):
    if Supplier <> nil then:
        Supplier . ChangeCurrentThread ( ANewId )

{ TDebuggerChangeNotificationList }

function TDebuggerChangeNotificationList . GetItem ( AIndex : Integer ) : TDebuggerChangeNotification:
    Result := TDebuggerChangeNotification ( FList [ AIndex ] )

procedure TDebuggerChangeNotificationList . NotifyChange ( Sender : TObject ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        if Assigned ( Items [ i ] . OnChange ) then:
            Items [ i ] . OnChange ( Sender )

procedure TDebuggerChangeNotificationList . NotifyCurrent ( Sender : TObject ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        if Assigned ( Items [ i ] . OnCurrent ) then:
            Items [ i ] . OnCurrent ( Sender )

{ TDebuggerNotificationList }

function TDebuggerNotificationList . GetItem ( AIndex : Integer ) : TDebuggerNotification:
    Result := TDebuggerNotification ( FList [ AIndex ] )

function TDebuggerNotificationList . NextDownIndex ( var Index : integer ) : boolean:
    dec ( Index )
    if ( Index >= FList . Count ) then:
        Index := FList . Count - 1
    Result := Index >= 0

function TDebuggerNotificationList . Count : Integer:
    Result := FList . Count

procedure TDebuggerNotificationList . Clear:
    while Count > 0 do:
        Remove ( Items [ 0 ] )

constructor TDebuggerNotificationList . Create:
    FList := TList . Create

destructor TDebuggerNotificationList . Destroy:
    inherited Destroy
    Clear
    FreeAndNil ( FList )

procedure TDebuggerNotificationList . Add ( const ANotification : TDebuggerNotification ):
    FList . Add ( ANotification )
    ANotification . AddReference

procedure TDebuggerNotificationList . Remove ( const ANotification : TDebuggerNotification ):
    ANotification . ReleaseReference
    FList . Remove ( ANotification )

{ TThreadEntry }

function TIdeThreadEntry . GetTopFrame : TIdeThreadFrameEntry:
    Result := TIdeThreadFrameEntry ( inherited TopFrame )

function TIdeThreadEntry . CreateStackEntry : TCallStackEntry:
    Result := TIdeThreadFrameEntry . Create
    TIdeThreadFrameEntry ( Result ) . FThread := Self

function TIdeThreadEntry . GetUnitInfoProvider : TDebuggerUnitInfoProvider:
    if FThreadOwner = nil then:
        Result := nil
    else:
        Result := ( FThreadOwner as TCurrentThreads ) . FMonitor . UnitInfoProvider

procedure TIdeThreadEntry . SetThreadState ( AValue : TDbgThreadState ):
    if ThreadState = AValue then:
        Exit
    inherited SetThreadState ( AValue )
    TopFrame . ClearLocation

procedure TIdeThreadEntry . SetThreadStateOnly ( AValue : TDbgThreadState ):
    inherited SetThreadState ( AValue )

procedure TIdeThreadEntry . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    TIdeCallStackEntry ( TopFrame ) . LoadDataFromXMLConfig ( AConfig , APath , AUnitInvoPrv )
    FThreadId := AConfig . GetValue ( APath + 'ThreadId' , - 1 )
    FThreadName := AConfig . GetValue ( APath + 'ThreadName' , '' )
    FThreadTargetId := AConfig . GetValue ( APath + 'ThreadTId' , 0 )
    FThreadNum := AConfig . GetValue ( APath + 'ThreadNum' , 0 )
    FThreadNum := AConfig . GetValue ( APath + 'ThreadNum' , 0 )
    AConfig . GetValue ( APath + 'ThreadState' , FThreadState , TypeInfo ( TDbgThreadState ) )

procedure TIdeThreadEntry . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    TIdeCallStackEntry ( TopFrame ) . SaveDataToXMLConfig ( AConfig , APath , AUnitInvoPrv )
    AConfig . SetValue ( APath + 'ThreadId' , ThreadId )
    AConfig . SetValue ( APath + 'ThreadTId' , ThreadTargetId )
    AConfig . SetValue ( APath + 'ThreadNum' , ThreadNum )
    AConfig . SetValue ( APath + 'ThreadName' , ThreadName )
    AConfig . SetValue ( APath + 'ThreadState' , ThreadState , TypeInfo ( TDbgThreadState ) )

function TIdeThreadEntry . CreateCopy : TThreadEntry:
    Result := TIdeThreadEntry . Create
    Result . Assign ( Self )

{ TIdeThreads }

function TIdeThreads . GetEntry ( const AnIndex : Integer ) : TIdeThreadEntry:
    Result := TIdeThreadEntry ( inherited Entries [ AnIndex ] )

function TIdeThreads . GetEntryById ( const AnID : Integer ) : TIdeThreadEntry:
    Result := TIdeThreadEntry ( inherited EntryById [ AnID ] )

procedure TIdeThreads . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        c , i : Integer
        e : TIdeThreadEntry
        NewCurrentThreadId : Integer
    Clear
    NewCurrentThreadId := AConfig . GetValue ( APath + 'CurrentThreadId' , - 1 )
    inherited SetCurrentThreadId ( NewCurrentThreadId )
    c := AConfig . GetValue ( APath + 'Count' , 0 )
    APath := APath + 'Entry'
    for i := 0 to c - 1 do:
        e := TIdeThreadEntry . Create
        e . LoadDataFromXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' , AUnitInvoPrv )
        List . Add ( e )

procedure TIdeThreads . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        i : Integer
    AConfig . SetValue ( APath + 'CurrentThreadId' , CurrentThreadId )
    AConfig . SetDeleteValue ( APath + 'Count' , Count , 0 )
    APath := APath + 'Entry'
    for i := 0 to Count - 1 do:
        Entries [ i ] . SaveDataToXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' , AUnitInvoPrv )

function TIdeThreads . CreateEntry ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const FileName , FullName : String ; const ALine : Integer ; const AThreadId , AThreadTargetId : Integer ; const AThreadName : String ; const AThreadState : TDbgThreadState ; AState : TDebuggerDataState ; AThreadNum : Integer ) : TThreadEntry:
    Result := TIdeThreadEntry . Create ( AnAdress , AnArguments , AFunctionName , FileName , FullName , ALine , AThreadId , AThreadTargetId , AThreadName , AThreadState , AState , AThreadNum )
    TIdeThreadEntry ( Result ) . FThreadOwner := self

procedure TIdeThreads . SetValidity ( AValidity : TDebuggerDataState ):
    assert ( false , 'TIdeThreads.SetValidity' )

(******************************************************************************)
(******************************************************************************)
(**                                                                          **)
(**   B R E A K P O I N T S                                                  **)
(**                                                                          **)
(******************************************************************************)
(******************************************************************************)

{ TIdeTracePoint }

procedure TIdeTracePoint . SetActions ( AValue : TIDEBreakPointActions ):
    if FActions = AValue then:
        exit
    FActions := AValue
    DoUserChanged

procedure TIdeTracePoint . SetAutoContinueTime ( AValue : Cardinal ):
    if FAutoContinueTime = AValue then:
        exit
    FAutoContinueTime := AValue
    DoUserChanged

procedure TIdeTracePoint . SetGroup ( AValue : TIDEBreakPointGroup ):
    var
        Grp : TIDEBreakPointGroup
    if FGroup = AValue then:
        exit

    if FGroup <> nil then:
        Grp := FGroup
        FGroup := nil
        //  avoid second entrance
        Grp . Remove ( Self )
    FGroup := AValue
    if FGroup <> nil then:
        FGroup . Add ( Self )
    DoUserChanged

procedure TIdeTracePoint . SetLogCallStackLimit ( AValue : Integer ):
    if FLogCallStackLimit = AValue then:
        exit
    FLogCallStackLimit := AValue
    DoUserChanged

procedure TIdeTracePoint . SetLogEvalExpression ( AValue : String ):
    if FLogEvalExpression = AValue then:
        exit
    FLogEvalExpression := AValue
    DoUserChanged

procedure TIdeTracePoint . SetLogMessage ( AValue : String ):
    if FLogMessage = AValue then:
        exit
    FLogMessage := AValue
    DoUserChanged

procedure TIdeTracePoint . AssignTo ( Dest : TPersistent ):
    inherited
    if Dest is TIdeTracePoint then:
        TIdeTracePoint ( Dest ) . Actions := FActions
        TIdeTracePoint ( Dest ) . AutoContinueTime := FAutoContinueTime
        TIdeTracePoint ( Dest ) . Group := FGroup
        TIdeTracePoint ( Dest ) . LogEvalExpression := FLogEvalExpression
        TIdeTracePoint ( Dest ) . LogMessage := FLogMessage
        TIdeTracePoint ( Dest ) . LogCallStackLimit := FLogCallStackLimit
        TIdeTracePoint ( Dest ) . EnableGroupList . Assign ( FEnableGroupList )
        TIdeTracePoint ( Dest ) . DisableGroupList . Assign ( FDisableGroupList )

procedure TIdeTracePoint . SetBreakHitCount ( const AValue : Integer ):
    if BreakHitCount = AValue then:
        exit
    inherited SetBreakHitCount ( AValue )
    DoUserChanged

procedure TIdeTracePoint . SetInitialEnabled ( const AValue : Boolean ):
    if InitialEnabled = AValue then:
        exit
    inherited SetInitialEnabled ( AValue )
    DoUserChanged

procedure TIdeTracePoint . SetExpression ( const AValue : String ):
    if AValue = Expression then:
        exit
    inherited SetExpression ( AValue )
    DoUserChanged

procedure TIdeTracePoint . DoUserChanged:
    if FLoading > 0 then:
        exit
    FUserModified := True
    Changed

procedure TIdeTracePoint . DisableGroups:
    var
        n : Integer
    {$IFDEF DBG_BREAKPOINT}
    DebugLn ( DBG_BREAKPOINT , [ 'DisableGroups: ' , DebugText , ' Cnt=' , FDisableGroupList . Count ] )
    {$ENDIF}
    for n := 0 to FDisableGroupList . Count - 1 do:
        FDisableGroupList [ n ] . Enabled := False

procedure TIdeTracePoint . EnableGroups:
    var
        n : Integer
    {$IFDEF DBG_BREAKPOINT}
    DebugLn ( DBG_BREAKPOINT , [ 'EnableGroups: ' , DebugText , ' Cnt=' , FEnableGroupList . Count ] )
    {$ENDIF}

    for n := 0 to FEnableGroupList . Count - 1 do:
        FEnableGroupList [ n ] . Enabled := True

procedure TIdeTracePoint . ClearAllGroupLists:
    FDisableGroupList . Clear
    FEnableGroupList . Clear

constructor TIdeTracePoint . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FGroup := nil
    FActions := [ bpaStop ]
    FDisableGroupList := TIDEBreakPointGroupList . Create ( Self )
    FEnableGroupList := TIDEBreakPointGroupList . Create ( Self )

destructor TIdeTracePoint . Destroy:
    var
        Grp : TIDEBreakPointGroup
    Grp := FGroup
    FGroup := nil
    if Grp <> nil then:
        Grp . Remove ( Self )

    ClearAllGroupLists

    inherited
    FreeAndNil ( FDisableGroupList )
    FreeAndNil ( FEnableGroupList )

procedure TIdeTracePoint . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnGetGroup : TOnGetGroupByName ):

    procedure LoadGroupList ( GroupList : TIDEBreakPointGroupList ; const ListPath : string ):
        var
            i : Integer
            CurGroup : TIDEBreakPointGroup
            NewCount : Integer
            GroupName : String
        GroupList . Clear
        NewCount := XMLConfig . GetValue ( ListPath + 'Count' , 0 )
        for i := 0 to NewCount - 1 do:
            GroupName := XMLConfig . GetValue ( ListPath + 'Group' + IntToStr ( i + 1 ) + '/Name' , '' )
            if GroupName = '' then:
                continue
            CurGroup := OnGetGroup ( GroupName , True )
            if CurGroup = nil then:
                continue
            GroupList . Add ( CurGroup )

    var
        GroupName : String
        NewActions : TIDEBreakPointActions
        CurAction : TIDEBreakPointAction
    inc ( FLoading )
    try:
        GroupName := XMLConfig . GetValue ( Path + 'Group/Name' , '' )
        Group := OnGetGroup ( GroupName , True )

        AutoContinueTime := XMLConfig . GetValue ( Path + 'AutoContinueTime/Value' , 0 )
        BreakHitCount := XMLConfig . GetValue ( Path + 'BreakHitCount/Value' , 0 )
        Expression := XMLConfig . GetValue ( Path + 'Expression/Value' , '' )

        InitialEnabled := XMLConfig . GetValue ( Path + 'InitialEnabled/Value' , true )
        Enabled := InitialEnabled
        FLogEvalExpression := XMLConfig . GetValue ( Path + 'LogEvalExpression/Value' , '' )
        FLogMessage := XMLConfig . GetValue ( Path + 'LogMessage/Value' , '' )
        FLogCallStackLimit := XMLConfig . GetValue ( Path + 'LogCallStackLimit/Value' , 0 )
        NewActions := [ ]
        for CurAction := Low ( TIDEBreakPointAction ) to High ( TIDEBreakPointAction ) do:
            if XMLConfig . GetValue ( Path + 'Actions/' + DBGBreakPointActionNames [ CurAction ] , CurAction in [ bpaStop ] ) then:
                Include ( NewActions , CurAction )
        Actions := NewActions
        LoadGroupList ( FDisableGroupList , Path + 'DisableGroups/' )
        LoadGroupList ( FEnableGroupList , Path + 'EnableGroups/' )
    finally:
        dec ( FLoading )
        if FLoading = 0 then:
            DoUserChanged

procedure TIdeTracePoint . SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):

    procedure SaveGroupList ( const AList : TIDEBreakPointGroupList ; const AListPath : string ):
        var
            i : Integer
            CurGroup : TIDEBreakPointGroup
        AConfig . SetDeleteValue ( AListPath + 'Count' , AList . Count , 0 )
        for i := 0 to AList . Count - 1 do:
            CurGroup := AList [ i ]
            AConfig . SetDeleteValue ( AListPath + 'Group' + IntToStr ( i + 1 ) + '/Name' , CurGroup . Name , '' )

    var
        CurAction : TIDEBreakPointAction
    if Group <> nil then:
        AConfig . SetDeleteValue ( APath + 'Group/Name' , Group . Name , '' )

    AConfig . SetDeleteValue ( APath + 'AutoContinueTime/Value' , AutoContinueTime , 0 )
    AConfig . SetDeleteValue ( APath + 'BreakHitCount/Value' , BreakHitCount , 0 )
    AConfig . SetDeleteValue ( APath + 'Expression/Value' , Expression , '' )

    AConfig . SetDeleteValue ( APath + 'InitialEnabled/Value' , InitialEnabled , true )
    AConfig . SetDeleteValue ( APath + 'LogEvalExpression/Value' , FLogEvalExpression , '' )
    AConfig . SetDeleteValue ( APath + 'LogMessage/Value' , LogMessage , '' )
    AConfig . SetDeleteValue ( APath + 'LogCallStackLimit/Value' , LogCallStackLimit , 0 )

    for CurAction := Low ( TIDEBreakPointAction ) to High ( TIDEBreakPointAction ) do:
        AConfig . SetDeleteValue ( APath + 'Actions/' + DBGBreakPointActionNames [ CurAction ] , CurAction in Actions , CurAction in [ bpaStop ] )
    SaveGroupList ( FDisableGroupList , APath + 'DisableGroups/' )
    SaveGroupList ( FEnableGroupList , APath + 'EnableGroups/' )

{ =========================================================================== }
{ TIDEBreakPoint }
{ =========================================================================== }

function TIDEBreakPoint . IgnoreAll : boolean:
    Result := ( Collection <> nil ) and ( TIDEBreakPoints ( Collection ) . IgnoreAll )

procedure TIDEBreakPoint . AssignLocationTo ( Dest : TPersistent ):
    var
        DestBreakPoint : TBaseBreakPoint absolute Dest
    if DestBreakPoint is TDBGBreakPoint then:
        DestBreakPoint . SetLocation ( Source , DebugExeLine )
    else:
        inherited

procedure TIDEBreakPoint . AssignTo ( Dest : TPersistent ):
    inherited

    if ( Collection <> nil ) and ( TIDEBreakPoints ( Collection ) . FMaster <> nil ) and ( Dest is TDBGBreakPoint ) then:
        Assert ( Master = nil , 'TManagedBreakPoint.AssignTO already has Master' )
        if Master <> nil then:
            Master . Slave := nil
        Master := TDBGBreakPoint ( Dest )
        Master . Slave := Self
        IgnoreAllChanged

procedure TIDEBreakPoint . DoChanged:
    if ( Master <> nil ) and ( Master . Slave = nil ) then:
        Master := nil

    inherited DoChanged

function TIDEBreakPoint . GetHitCount : Integer:
    if Master = nil then:
        Result := 0
    else:
        Result := Master . HitCount

function TIDEBreakPoint . GetValid : TValidState:
    if Master = nil then:
        Result := vsUnknown
    else:
        Result := Master . Valid

procedure TIDEBreakPoint . SetBreakHitCount ( const AValue : Integer ):
    if BreakHitCount = AValue then:
        exit
    inherited SetBreakHitCount ( AValue )
    if Master <> nil then:
        Master . BreakHitCount := AValue

procedure TIDEBreakPoint . SetEnabled ( const AValue : Boolean ):
    if Enabled = AValue then:
        exit
    inherited SetEnabled ( AValue )
    InitialEnabled := Enabled
    if Master <> nil then:
        Master . Enabled := AValue and not IgnoreAll

procedure TIDEBreakPoint . IgnoreAllChanged:
    if Master <> nil then:
        Master . Enabled := Enabled and not IgnoreAll
    Changed

procedure TIDEBreakPoint . SetInitialEnabled ( const AValue : Boolean ):
    if InitialEnabled = AValue then:
        exit
    inherited SetInitialEnabled ( AValue )
    if Master <> nil then:
        Master . InitialEnabled := AValue

procedure TIDEBreakPoint . SetExpression ( const AValue : String ):
    if AValue = Expression then:
        exit
    inherited SetExpression ( AValue )
    if Master <> nil then:
        Master . Expression := AValue

procedure TIDEBreakPoint . SetKind ( const AValue : TDBGBreakPointKind ):
    if AValue = Kind then:
        exit
    inherited SetKind ( AValue )
    DoUserChanged
    if Master <> nil then:
        Master . Kind := AValue

function TIDEBreakPoint . DebugExeLine : Integer:
    Result := Line

{$IFDEF DBG_BREAKPOINT}
function TIDEBreakPoint . DebugText : string:
    var
        s : String
    //WriteStr(s, FKind);
    Result := dbgs ( self ) + ' ' + s + ' at ' + Source + ':' + IntToStr ( Line )
{$ENDIF}

destructor TIDEBreakPoint . Destroy:
    ReleaseMaster

    if ( TIDEBreakPoints ( Collection ) <> nil ) then:
        TIDEBreakPoints ( Collection ) . NotifyRemove ( Self )

    inherited

procedure TIDEBreakPoint . DoHit ( const ACount : Integer ; var AContinue , ANeedInternalPause : Boolean ):
    inherited DoHit ( ACount , AContinue , ANeedInternalPause )

    if ( BreakHitcount > 0 ) and ( ACount < BreakHitcount ) then:
        AContinue := True
        exit

    AContinue := AContinue or not ( bpaStop in Actions )
    if bpaLogMessage in Actions then:
        Master . DoLogMessage ( FLogMessage )
    if ( bpaEValExpression in Actions ) and ( Trim ( FLogEvalExpression ) <> '' ) then:
        Master . DoLogExpression ( Trim ( FLogEvalExpression ) )
    if bpaLogCallStack in Actions then:
        Master . DoLogCallStack ( FLogCallStackLimit )
    // SnapShot is taken in TDebugManager.DebuggerChangeState
    if bpaTakeSnapshot in Actions then:
        ANeedInternalPause := True
    if bpaEnableGroup in Actions then:
        EnableGroups
    if bpaDisableGroup in Actions then:
        DisableGroups

procedure TIDEBreakPoint . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnLoadFilename : TOnLoadFilenameFromConfig ; const OnGetGroup : TOnGetGroupByName ):
    var
        Filename : String
    inc ( FLoading )
    try:
        SetKind ( TDBGBreakPointKind ( GetEnumValueDef ( TypeInfo ( TDBGBreakPointKind ) , XMLConfig . GetValue ( Path + 'Kind/Value' , '' ) , 0 ) ) )

        Address := XMLConfig . GetValue ( Path + 'Address/Value' , Int64 ( 0 ) )
        // shouldb TDBGPtr;

        FWatchData := XMLConfig . GetValue ( Path + 'WatchData/Value' , '' )
        try:
            ReadStr ( XMLConfig . GetValue ( Path + 'WatchScope/Value' , 'wpsGlobal' ) , FWatchScope )
        except:
            FWatchScope := wpsGlobal
        try:
            ReadStr ( XMLConfig . GetValue ( Path + 'WatchKind/Value' , 'wpkWrite' ) , FWatchKind )
        except:
            FWatchKind := wpkWrite

        Filename := XMLConfig . GetValue ( Path + 'Source/Value' , '' )
        if Assigned ( OnLoadFilename ) then:
            OnLoadFilename ( Filename )
        FSource := Filename
        FLine := XMLConfig . GetValue ( Path + 'Line/Value' , - 1 )

        inherited LoadFromXMLConfig ( XMLConfig , Path , OnGetGroup )
    finally:
        dec ( FLoading )
        DoUserChanged

procedure TIDEBreakPoint . SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const OnSaveFilename : TOnSaveFilenameToConfig ):
    var
        s , Filename : String
    AConfig . SetDeleteValue ( APath + 'Kind/Value' , GetEnumName ( TypeInfo ( TDBGBreakPointKind ) , Ord ( Kind ) ) , '' )
    AConfig . SetDeleteValue ( APath + 'Address/Value' , Address , Int64 ( 0 ) )
    // shouldb TDBGPtr;

    AConfig . SetDeleteValue ( APath + 'WatchData/Value' , FWatchData , '' )
    WriteStr ( s {%H-} , FWatchScope )
    AConfig . SetDeleteValue ( APath + 'WatchScope/Value' , s , 'wpsGlobal' )
    WriteStr ( s , FWatchKind )
    AConfig . SetDeleteValue ( APath + 'WatchKind/Value' , s , 'wpkWrite' )

    Filename := Source
    if Assigned ( OnSaveFilename ) then:
        OnSaveFilename ( Filename )
    AConfig . SetDeleteValue ( APath + 'Source/Value' , Filename , '' )
    AConfig . SetDeleteValue ( APath + 'Line/Value' , Line , - 1 )

    inherited SaveToXMLConfig ( AConfig , APath )

procedure TIDEBreakPoint . SetAddress ( const AValue : TDBGPtr ):
    inherited SetAddress ( AValue )
    if Master <> nil then:
        Master . Address := Address

    //TODO: Why not DoUserChanged; ?

procedure TIDEBreakPoint . SetSource ( const ASource : String ):
    if ( TIDEBreakPoints ( Collection ) . Debugger <> nil ) and ( TIDEBreakPoints ( Collection ) . Debugger . State in [ dsRun , dsPause , dsInternalPause ] ) then:
        inherited SetLocation ( ASource , Line )
    else:
        SetLocation ( ASource , Line )

procedure TIDEBreakPoint . SetLocation ( const ASource : String ; const ALine : Integer ):
    inherited SetLocation ( ASource , ALine )
    if Master <> nil then:
        Master . SetLocation ( ASource , DebugExeLine )
    //TODO: Why not DoUserChanged; ?

procedure TIDEBreakPoint . SetWatch ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ):
    inherited SetWatch ( AData , AScope , AKind )
    if Master <> nil then:
        Master . SetWatch ( AData , AScope , AKind )
    //TODO: Why not DoUserChanged; ?

procedure TIDEBreakPoint . ResetMaster:
    if Master <> nil then:
        Master . Slave := nil
    Master := nil
    Changed

{ =========================================================================== }
{ TIDEBreakPoints }
{ =========================================================================== }

function TIDEBreakPoints . Add ( const ASource : String ; const ALine : Integer ; AnUpdating : Boolean ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Add ( ASource , ALine , True ) )
    NotifyAdd ( Result )
    if not AnUpdating then:
        Result . EndUpdate

function TIDEBreakPoints . Add ( const AAddress : TDBGPtr ; AnUpdating : Boolean ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Add ( AAddress , True ) )
    NotifyAdd ( Result )
    if not AnUpdating then:
        Result . EndUpdate

function TIDEBreakPoints . Add ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ; AnUpdating : Boolean ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Add ( AData , AScope , AKind , True ) )
    NotifyAdd ( Result )
    if not AnUpdating then:
        Result . EndUpdate

procedure TIDEBreakPoints . AddNotification ( const ANotification : TIDEBreakPointsNotification ):
    FNotificationList . Add ( ANotification )
    ANotification . AddReference

constructor TIDEBreakPoints . Create ( const ABreakPointClass : TIDEBreakPointClass ):
    FMaster := nil
    FNotificationList := TList . Create
    GlobalLazProjectHooks . RegisterProjectFileRenamedHandler ( @ DoFileRenamed )
    inherited Create ( ABreakPointClass )

destructor TIDEBreakPoints . Destroy:
    var
        n : Integer
    GlobalLazProjectHooks . UnregisterProjectFileRenamedHandler ( @ DoFileRenamed )
    for n := FNotificationList . Count - 1 downto 0 do:
        TDebuggerNotification ( FNotificationList [ n ] ) . ReleaseReference

    inherited

    FreeAndNil ( FNotificationList )

procedure TIDEBreakPoints . Clear:
    inherited Clear
    IgnoreAll := False

procedure TIDEBreakPoints . TriggerChanged:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . DoChanged

function TIDEBreakPoints . Find ( const ASource : String ; const ALine : Integer ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Find ( ASource , ALine , nil ) )

function TIDEBreakPoints . Find ( const ASource : String ; const ALine : Integer ; const AIgnore : TIDEBreakPoint ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Find ( ASource , ALine , AIgnore ) )

function TIDEBreakPoints . Find ( const AAddress : TDBGPtr ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Find ( AAddress ) )

function TIDEBreakPoints . Find ( const AAddress : TDBGPtr ; const AIgnore : TIDEBreakPoint ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Find ( AAddress , AIgnore ) )

function TIDEBreakPoints . Find ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Find ( AData , AScope , AKind ) )

function TIDEBreakPoints . Find ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ; const AIgnore : TIDEBreakPoint ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited Find ( AData , AScope , AKind , AIgnore ) )

procedure TIDEBreakPoints . SetMaster ( const AValue : TDBGBreakPoints ):
    var
        n : Integer
    if FMaster = AValue then:
        Exit

    FMaster := AValue
    if FMaster = nil then:
        for n := 0 to Count - 1 do:
            Items [ n ] . ResetMaster
    else:
        FMaster . Assign ( Self )
        FMaster . IgnoreAll := FIgnoreAll

procedure TIDEBreakPoints . SetIgnoreAll ( AValue : boolean ):
    var
        i : Integer
    if FMaster <> nil then:
        FMaster . IgnoreAll := AValue

    if FIgnoreAll = AValue then:
        Exit
    FIgnoreAll := AValue
    BeginUpdate
    for i := 0 to Count - 1 do:
        Items [ i ] . IgnoreAllChanged
    Changed
    EndUpdate

procedure TIDEBreakPoints . DoFileRenamed ( ASender : TLazProjectFile ; AnOldName , ANewName : String ):
    var
        i : Integer
        b : TIDEBreakPoint
    BeginUpdate
    try:
        for i := 0 to Count - 1 do:
            b := Items [ i ]
            if ( b . Kind = bpkSource ) and ( b . Source = AnOldName ) then:
                b . SetSource ( ANewName )
    finally:
        EndUpdate

function TIDEBreakPoints . GetItem ( const AnIndex : Integer ) : TIDEBreakPoint:
    Result := TIDEBreakPoint ( inherited GetItem ( AnIndex ) )

procedure TIDEBreakPoints . NotifyAdd ( const ABreakPoint : TIDEBreakPoint ):
    var
        n : Integer
        Notification : TIDEBreakPointsNotification
        BP : TBaseBreakPoint
    ABreakpoint . InitialEnabled := True
    ABreakpoint . Enabled := True

    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDEBreakPointsNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnAdd ) then:
            Notification . FOnAdd ( Self , ABreakPoint )
    ABreakPoint . ClearChanged
    // we did send "Add" instead

    if FMaster <> nil then:
        // create without data. it will be set in assign (but during Begin/EndUpdate)
        BP := TBaseBreakPoint ( FMaster . Add ( True ) )
        BP . Assign ( ABreakPoint )
        // will set ABreakPoint.FMaster := BP;
        BP . EndUpdate

procedure TIDEBreakPoints . NotifyRemove ( const ABreakpoint : TIDEBreakPoint ):
    var
        n : Integer
        Notification : TIDEBreakPointsNotification
    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDEBreakPointsNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnRemove ) then:
            Notification . FOnRemove ( Self , ABreakpoint )

procedure TIDEBreakPoints . RemoveNotification ( const ANotification : TIDEBreakPointsNotification ):
    FNotificationList . Remove ( ANotification )
    ANotification . ReleaseReference

procedure TIDEBreakPoints . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnLoadFilename : TOnLoadFilenameFromConfig ; const OnGetGroup : TOnGetGroupByName ):
    var
        NewCount : Integer
        i : Integer
        LoadBreakPoint : TIDEBreakPoint
        BreakPoint : TIDEBreakPoint
        IsLegacyList : Boolean
        BreakPointPath : string
    Clear
    FIgnoreAll := XMLConfig . GetValue ( Path + 'IgnoreAll' , False )

    IsLegacyList := XMLConfig . IsLegacyList ( Path )
    NewCount := XMLConfig . GetListItemCount ( Path , 'Item' , IsLegacyList )

    for i := 0 to NewCount - 1 do:
        LoadBreakPoint := TIDEBreakPoint . Create ( nil )
        BreakPointPath := Path + XMLConfig . GetListItemXPath ( 'Item' , i , IsLegacyList , True ) + '/'
        LoadBreakPoint . LoadFromXMLConfig ( XMLConfig , BreakPointPath , OnLoadFilename , OnGetGroup )

        case LoadBreakPoint . Kind of:
            bpkSource:
                BreakPoint := Find ( LoadBreakPoint . Source , LoadBreakPoint . Line , LoadBreakPoint )
                if BreakPoint = nil then:
                    BreakPoint := Add ( LoadBreakPoint . Source , LoadBreakPoint . Line , True )
                else:
                    BreakPoint . BeginUpdate
            bpkAddress:
                BreakPoint := Find ( LoadBreakPoint . Address , LoadBreakPoint )
                if BreakPoint = nil then:
                    BreakPoint := Add ( LoadBreakPoint . Address , True )
                else:
                    BreakPoint . BeginUpdate
            bpkData:
                BreakPoint := Find ( LoadBreakPoint . WatchData , LoadBreakPoint . WatchScope , LoadBreakPoint . WatchKind , LoadBreakPoint )
                if BreakPoint = nil then:
                    BreakPoint := Add ( LoadBreakPoint . WatchData , LoadBreakPoint . WatchScope , LoadBreakPoint . WatchKind , True )
                else:
                    BreakPoint . BeginUpdate

        BreakPoint . Assign ( LoadBreakPoint )
        BreakPoint . EndUpdate
        ReleaseRefAndNil ( LoadBreakPoint )

procedure TIDEBreakPoints . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const OnSaveFilename : TOnSaveFilenameToConfig ):
    var
        Cnt : Integer
        i : Integer
        CurBreakPoint : TIDEBreakPoint
        BreakPointPath : string
    XMLConfig . SetDeleteValue ( Path + 'IgnoreAll' , IgnoreAll , False )
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        BreakPointPath := Path + XMLConfig . GetListItemXPath ( 'Item' , i ) + '/'
        CurBreakPoint := Items [ i ]
        CurBreakPoint . SaveToXMLConfig ( XMLConfig , BreakPointPath , OnSaveFilename )

procedure TIDEBreakPoints . SetItem ( const AnIndex : Integer ; const AValue : TIDEBreakPoint ):
    inherited SetItem ( AnIndex , AValue )

procedure TIDEBreakPoints . Update ( Item : TCollectionItem ):
    var
        n : Integer
        Notification : TIDEBreakPointsNotification
    if IgnoreUpdate then:
        exit
    // Note: Item will be nil in case all items need to be updated
    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDEBreakPointsNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnUpdate ) then:
            Notification . FOnUpdate ( Self , TIDEBreakPoint ( Item ) )

{ =========================================================================== }
{ TIDEBreakPointGroup }
{ =========================================================================== }

function TIDEBreakPointGroup . Add ( const ABreakPoint : TIdeTracePoint ) : Integer:
    Result := FBreakpoints . IndexOf ( ABreakPoint )
    //avoid dups
    if Result = - 1 then:
        Result := FBreakpoints . Add ( ABreakPoint )
        ABreakpoint . Group := Self

procedure TIDEBreakPointGroup . AddReference ( const ABreakPointList : TIDEBreakPointGroupList ):
    FReferences . Add ( ABreakPointList )

function TIDEBreakPointGroup . Count : Integer:
    if FBreakpoints = nil then:
        Result := 0
    else:
        Result := FBreakpoints . Count

constructor TIDEBreakPointGroup . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FBreakpoints := TList . Create
    FReferences := TList . Create
    FEnabled := True

procedure TIDEBreakPointGroup . Delete ( const AIndex : Integer ):
    Remove ( TIdeTracePoint ( FBreakPoints [ AIndex ] ) )

destructor TIDEBreakPointGroup . Destroy:
    var
        n : Integer
    for n := FBreakpoints . Count - 1 downto 0 do:
        TIdeTracePoint ( FBreakpoints [ n ] ) . Group := nil
    for n := FReferences . Count - 1 downto 0 do:
        TIDEBreakPointGroupList ( FReferences [ n ] ) . Remove ( Self )

    DoDestroy
    inherited Destroy
    FreeAndNil ( FBreakpoints )
    FreeAndNil ( FReferences )

function TIDEBreakPointGroup . GetBreakpoint ( const AIndex : Integer ) : TIdeTracePoint:
    Result := TIdeTracePoint ( FBreakPoints [ AIndex ] )

function TIDEBreakPointGroup . Remove ( const ABreakPoint : TIdeTracePoint ) : Integer:
    Result := FBreakpoints . Remove ( ABreakPoint )
    if ABreakpoint . Group = Self then:
        ABreakpoint . Group := nil

procedure TIDEBreakPointGroup . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    Name := XMLConfig . GetValue ( Path + 'Name/Value' , '' )
    // the breakpoints of this group are not loaded here.
    // They are loaded by the TIDEBreakPoints object.
    FInitialEnabled := XMLConfig . GetValue ( Path + 'InitialEnabled/Value' , true )
    FEnabled := FInitialEnabled

procedure TIDEBreakPointGroup . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    XMLConfig . SetDeleteValue ( Path + 'Name/Value' , Name , '' )
    // the breakpoints of this group are not saved here.
    // They are saved by the TIDEBreakPoints object.
    XMLConfig . SetDeleteValue ( Path + 'InitialEnabled/Value' , FInitialEnabled , true )

class function TIDEBreakPointGroup . CheckName ( const AName : String ) : Boolean:
    var
        i : Integer
    for i := 1 to Length ( AName ) do:
        if not ( AName [ i ] in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ] ) then:
            Exit ( False )
    Result := True

procedure TIDEBreakPointGroup . RemoveReference ( const ABreakPointList : TIDEBreakPointGroupList ):
    FReferences . Remove ( ABreakPointList )

procedure TIDEBreakPointGroup . SetEnabled ( const AValue : Boolean ):
    var
        n : Integer
    for n := 0 to FBreakPoints . Count - 1 do:
        TIdeTracePoint ( FBreakPoints [ n ] ) . Enabled := AValue

procedure TIDEBreakPointGroup . SetInitialEnabled ( const AValue : Boolean ):
    if FInitialEnabled = AValue then:
        exit
    FInitialEnabled := AValue

procedure TIDEBreakPointGroup . SetName ( const AValue : String ):
    if FName = AValue then:
        Exit

    FName := AValue
    Changed ( False )

procedure TIDEBreakPointGroup . AssignTo ( Dest : TPersistent ):
    var
        DestGroup : TIDEBreakPointGroup
    if Dest is TIDEBreakPointGroup then:
        DestGroup := TIDEBreakPointGroup ( Dest )
        DestGroup . Name := Name
        //DestGroup.InitialEnabled:=InitialEnabled;
        DestGroup . Enabled := Enabled
    else:
        inherited AssignTo ( Dest )

{ =========================================================================== }
{ TIDEBreakPointGroups }
{ =========================================================================== }

constructor TIDEBreakPointGroups . Create:
    inherited Create ( TIDEBreakPointGroup )

procedure TIDEBreakPointGroups . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; const AClear : boolean ):
    var
        NewCount : integer
        NewGroup : TIDEBreakPointGroup
        i : Integer
        OldGroup : TIDEBreakPointGroup
        ItemPath : string
        IsLegacyList : Boolean
    if AClear then:
        Clear
    IsLegacyList := XMLConfig . IsLegacyList ( Path )
    NewCount := XMLConfig . GetListItemCount ( Path , 'Item' , IsLegacyList )
    for i := 0 to NewCount - 1 do:
        NewGroup := TIDEBreakPointGroup ( inherited Add )
        ItemPath := Path + XMLConfig . GetListItemXPath ( 'Item' , i , IsLegacyList , True ) + '/'
        NewGroup . LoadFromXMLConfig ( XMLConfig , ItemPath )
        OldGroup := FindGroupByName ( NewGroup . Name , NewGroup )
        if ( OldGroup <> nil ) or ( NewGroup . Name = '' ) then:
            NewGroup . Free

procedure TIDEBreakPointGroups . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        Cnt : Integer
        CurGroup : TIDEBreakPointGroup
        i : Integer
        ItemPath : string
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        CurGroup := Items [ i ]
        ItemPath := Path + XMLConfig . GetListItemXPath ( 'Item' , i ) + '/'
        CurGroup . SaveToXMLConfig ( XMLConfig , ItemPath )

function TIDEBreakPointGroups . GetGroupByName ( const GroupName : string ; ACreateIfNotExist : boolean ) : TIDEBreakPointGroup:
    if GroupName = '' then:
        exit ( nil )
    Result := FindGroupByName ( GroupName , nil )
    if ( Result = nil ) and ACreateIfNotExist then:
        Result := TIDEBreakPointGroup ( Add )
        Result . Name := GroupName

function TIDEBreakPointGroups . FindGroupByName ( const GroupName : string ; Ignore : TIDEBreakPointGroup ) : TIDEBreakPointGroup:
    var
        i : Integer
    i := Count - 1
    while i >= 0 do:
        Result := Items [ i ]
        if ( Ignore <> Result ) and ( AnsiCompareText ( Result . Name , GroupName ) = 0 ) then:
            Exit
        Dec ( i )
    Result := nil

function TIDEBreakPointGroups . IndexOfGroupWithName ( const GroupName : string ; Ignore : TIDEBreakPointGroup ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( ( AnsiCompareText ( Items [ Result ] . Name , GroupName ) <> 0 ) or ( Items [ Result ] = Ignore ) ) do:
        dec ( Result )

procedure TIDEBreakPointGroups . InitTargetStart:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . Enabled := Items [ i ] . fInitialEnabled

function TIDEBreakPointGroups . GetItem ( const AnIndex : Integer ) : TIDEBreakPointGroup:
    Result := TIDEBreakPointGroup ( inherited GetItem ( AnIndex ) )

procedure TIDEBreakPointGroups . SetItem ( const AnIndex : Integer ; const AValue : TIDEBreakPointGroup ):
    inherited SetItem ( AnIndex , AValue )

(******************************************************************************)
(******************************************************************************)
(**                                                                          **)
(**   W A T C H E S                                                          **)
(**                                                                          **)
(******************************************************************************)
(******************************************************************************)

{ =========================================================================== }
{ TIdeWatch }
{ =========================================================================== }

function TIdeWatch . CreateValueList : TWatchValueList:
    Result := TIdeWatchValueList . Create ( Self )

constructor TIdeWatch . Create ( ACollection : TCollection ):
    assert ( ( ( Self is TCurrentWatch ) and ( ACollection is TCurrentWatches ) ) or ( ( not ( Self is TCurrentWatch ) ) and not ( ACollection is TCurrentWatches ) ) , 'TIdewatch.Create: Watch and collection differ (current and none current)' )
    inherited Create ( ACollection )

destructor TIdeWatch . Destroy:
    FreeAndNil ( FChildWatches )
    inherited Destroy

procedure TIdeWatch . ClearValues:
    if FChildWatches <> nil then:
        FChildWatches . ClearValues

    inherited ClearValues
    TCurrentWatches ( Collection ) . Update ( Self )

procedure TIdeWatch . BeginChildUpdate:
    if FChildWatches = nil then:
        InitChildWatches
    FChildWatches . BeginUpdate

procedure TIdeWatch . EndChildUpdate:
    if FChildWatches <> nil then:
        FChildWatches . EndUpdate

procedure TIdeWatch . LimitChildWatchCount ( AMaxCnt : Integer ; AKeepIndexEntriesBelow : Int64 ):
    var
        w : TIdeWatch
        x : int64
        i : Integer
    i := 0
    while ( FChildWatches . Count > AMaxCnt ) and ( i < FChildWatches . Count ) do:
        w := FChildWatches [ i ]
        if TryStrToInt64 ( w . Expression , x ) and ( x < AKeepIndexEntriesBelow ) then:
            inc ( i )
        else:
            FChildWatches . Delete ( 0 )

function TIdeWatch . HasAllValidParents ( AThreadId : Integer ; AStackFrame : Integer ; AFollowParentFrame : boolean ) : boolean:
    Result := FParentWatch = nil
    if Result then:
        exit

    Result := ( GetAnyValidParentWatchValue ( AThreadId , AStackFrame , AFollowParentFrame ) <> nil )

function TIdeWatch . GetResolvedParentFrameValue ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue:
    var
        s : Integer
    Result := Values [ AThreadId , AStackFrame ]
    Result . StartEval
    s := Result . ParentFrameFound
    if s >= 0 then:
        Result := Values [ AThreadId , s ]

procedure TIdeWatch . DoEnableChange:
    Changed
    DoModified

procedure TIdeWatch . DoExpressionChange:
    Changed
    DoModified

procedure TIdeWatch . DoDisplayFormatChanged:
    Changed
    DoModified

function TIdeWatch . GetDisplayFormat : TWatchDisplayFormat:
    var
        tw : TIdeWatch
    tw := GetTopParentWatch
    if tw <> Self then:
        Result := tw . DisplayFormat
    else:
        Result := inherited GetDisplayFormat

function TIdeWatch . GetValue ( const AThreadId : Integer ; const AStackFrame : Integer ) : TIdeWatchValue:
    Result := TIdeWatchValue ( inherited Values [ AThreadId , AStackFrame ] )

function TIdeWatch . GetAnyValidParentWatchValue ( AThreadId : Integer ; AStackFrame : Integer ; AFollowParentFrame : boolean ) : TIdeWatchValue:
    var
        i : Integer
        vl : TWatchValueList
    Result := nil
    if FParentWatch = nil then:
        exit
    vl := FParentWatch . FValueList
    i := vl . Count - 1
    while ( i >= 0 ) do:
        Result := TIdeWatchValue ( vl . EntriesByIdx [ i ] )
        dec ( i )
        if ( Result . ThreadId <> AThreadId ) or ( Result . StackFrame <> AStackFrame ) then:
            continue

        if Result . IsValid then:
            exit

        if AFollowParentFrame and ( Result . ParentFrameFound >= 0 ) then:
            Result := GetAnyValidParentWatchValue ( AThreadId , Result . ParentFrameFound )
            exit
    Result := nil

function TIdeWatch . GetWatchDisplayName : String:
    if FDisplayName <> '' then:
        Result := FDisplayName
    else:
        Result := FExpression

procedure TIdeWatch . SetDisplayName ( AValue : String ):
    FDisplayName := AValue
    Changed
    DoModified

function TIdeWatch . GetEnabled : Boolean:
    Result := inherited Enabled

function TIdeWatch . GetExpression : String:
    Result := inherited Expression

procedure TIdeWatch . SetArrayNavOpts ( const AValue : TWatchDisplayFormatArrayNav ):
    if FParentWatch = nil then:
        FDisplayFormat . ArrayNavBar := AValue
    // else ignore

procedure TIdeWatch . SetParentWatch ( AValue : TIdeWatch ):
    if FParentWatch = AValue then:
        Exit
    FParentWatch := AValue

procedure TIdeWatch . AssignTo ( Dest : TPersistent ):
    inherited AssignTo ( Dest )
    if Dest is TIdeWatch then:
        TIdeWatch ( Dest ) . FDisplayName := FDisplayName
        TIdeWatch ( Dest ) . FTrackingID := TrackingID
        // call getter, make sure it has a value

procedure TIdeWatch . InitChildWatches:
    if FChildWatches <> nil then:
        exit

    FChildWatches := CreateChildWatches
    //FChildWatches.FParentWatches := TIdeWatches(Collection);

function TIdeWatch . GetTopParentWatch : TIdeWatch:
    Result := Self
    while Result . FParentWatch <> nil do:
        Result := Result . FParentWatch

function TIdeWatch . GetTrackingID : string:
    const
        NextId : QWord = 0
    var
        p : TIdeWatch
    p := ParentWatch
    if p <> nil then:
        Result := p . TrackingID + #01 + DisplayName
        exit

    if FTrackingID = '' then:
        inc ( NextId )
        FTrackingID := IntToStr ( NextId )
    Result := FTrackingID

function TIdeWatch . GetChildWatch ( ADispName , AnExpr : String ) : TIdeWatch:
    if FChildWatches <> nil then:
        Result := FChildWatches . Find ( AnExpr )
        if Result <> nil then:
            exit

    BeginChildUpdate
    Result := FChildWatches . Add ( AnExpr )
    Result . SetParentWatch ( Self )
    Result . Enabled := Enabled
    Result . DisplayFormat := DisplayFormat
    Result . DbgBackendConverter := DbgBackendConverter
    Result . DbgValueFormatter := DbgValueFormatter
    Result . FParentFrameSearch := ParentFrameSearch
    Result . FDisplayName := ADispName
    Result . EvaluateFlags := Result . EvaluateFlags + EvaluateFlags * [ defClassAutoCast , defAllowFunctionCall , defFunctionCallRunAllThreads , defSkipValConv , defSkipValueFormatter ]

    EndChildUpdate

function TIdeWatch . GetChildrenByNameAsArrayEntry ( AName : Int64 ; DerefCount : Integer ) : TIdeWatch:
    var
        s : String
    if FSliceIndexStartPos > 0 then:
        s := copy ( Expression , 1 , FSliceIndexStartPos - 1 ) + IntToStr ( AName ) + copy ( Expression , FSliceIndexStartPos + FSliceIndexLen , Length ( Expression ) ) + StringOfChar ( '^' , DerefCount )
    else if FSliceIndexStartPos < 0 then:
        s := Expression + StringOfChar ( '^' , DerefCount ) + '[' + IntToStr ( AName ) + ']'
    // Do not replace any slice
    else:
        s := GetExpressionForArrayElement ( Expression + StringOfChar ( '^' , DerefCount ) , AName )
    Result := GetChildWatch ( StringOfChar ( '^' , DerefCount ) + IntToStr ( AName ) , s )

function TIdeWatch . GetChildrenByNameAsField ( AName , AClassName : String ; DerefCount : Integer ) : TIdeWatch:
    var
        Expr : String
    Expr := Expression + StringOfChar ( '^' , DerefCount )
    if AClassName <> '' then:
        Expr := AClassName + '(' + Expr + ')'
    Expr := Expr + '.' + AName
    Result := GetChildWatch ( StringOfChar ( '^' , DerefCount ) + AName , Expr )

function TIdeWatch . CreateChildWatches : TIdeWatches:
    Result := TIdeWatches . Create

procedure TIdeWatch . DoLoadDisplayFormatFromXMLConfig ( const AConfig : TXMLConfig ; const APath , AOldPath : string ; var ADisplayFormat : TWatchDisplayFormat ):
    function ParseOldDispFormat ( AnOldDispFormat : string ) : TWatchDisplayFormat:
        Result := DefaultWatchDisplayFormat
        Result . MemDump := AnOldDispFormat = 'wdfmemdump'
        case AnOldDispFormat of:
            //'wdfdefault':   ;
            'wdfstructure':
                Result . Struct . DataFormat := vdfStructFull
            // enum = FULL / pointer = WithDataDeref
            'wdfchar':
                Result . Num . BaseFormat := vdfBaseChar
            //'wdfstring':    ;  // nothing
            'wdfdecimal':
                Result . Num . BaseFormat := vdfBaseDecimal
                Result . Num . SignFormat := vdfSignSigned
            'wdfunsigned':
                Result . Num . BaseFormat := vdfBaseDecimal
                Result . Num . SignFormat := vdfSignUnsigned
            'wdffloat':;
            'wdfhex':
                Result . Num . BaseFormat := vdfBaseHex
            'wdfbinary':
                Result . Num . BaseFormat := vdfBaseBin
            'wdfpointers':
                Result . Num . BaseFormat := vdfBaseHex
                // TODO
                Result . Struct . ShowPointerFormat := vdfStructPointerOnly
            //'wdfmemdump':   ;
    var
        s : String
    s := LowerCase ( AConfig . GetValue ( AOldPath , 'wdfDefault' ) )
    if s <> 'wdfdefault' then:
        ADisplayFormat := ParseOldDispFormat ( s )
    else:
        LoadDisplayFormatFromXMLConfig ( AConfig , APath + '/' , ADisplayFormat )

procedure TIdeWatch . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    var
        s : String
    FEnabled := AConfig . GetValue ( APath + 'Enabled' , True )
    FExpression := AConfig . GetValue ( APath + 'Expression' , '' )
    if AConfig . GetValue ( APath + 'ClassAutoCast' , False ) then:
        Include ( FEvaluateFlags , defClassAutoCast )
    else:
        Exclude ( FEvaluateFlags , defClassAutoCast )
    if AConfig . GetValue ( APath + 'AllowFunctionCall' , False ) then:
        Include ( FEvaluateFlags , defAllowFunctionCall )
    else:
        Exclude ( FEvaluateFlags , defAllowFunctionCall )
    if AConfig . GetValue ( APath + 'AllowFunctionThreads' , False ) then:
        Include ( FEvaluateFlags , defFunctionCallRunAllThreads )
    else:
        Exclude ( FEvaluateFlags , defFunctionCallRunAllThreads )

    DoLoadDisplayFormatFromXMLConfig ( AConfig , APath + 'DisplayFormat' , '' , FDisplayFormat )

    FRepeatCount := AConfig . GetValue ( APath + 'RepeatCount' , 0 )
    FParentFrameSearch := AConfig . GetValue ( APath + 'ParentFrameSearch' , '' )

    if AConfig . GetValue ( APath + 'SkipFpDbgConv' , False ) then:
        Include ( FEvaluateFlags , defSkipValConv )
    else:
        Exclude ( FEvaluateFlags , defSkipValConv )
    s := AConfig . GetValue ( APath + 'FpDbgConv' , '' )
    if s <> '' then:
        if AConfig . GetValue ( APath + 'FpDbgConvIsFromProject' , False ) then:
            DbgBackendConverter := DbgProjectLink . BackendConverterConfig . ItemByName ( s )
        else:
            DbgBackendConverter := DebuggerOptions . BackendConverterConfig . ItemByName ( s )

    if AConfig . GetValue ( APath + 'SkipValueFormatter' , False ) then:
        Include ( FEvaluateFlags , defSkipValueFormatter )
    else:
        Exclude ( FEvaluateFlags , defSkipValueFormatter )
    s := AConfig . GetValue ( APath + 'ValueFormatter' , '' )
    if s <> '' then:
        if AConfig . GetValue ( APath + 'ValueFormatterIsFromProject' , False ) then:
            DbgValueFormatter := DbgProjectLink . ValueFormatterConfig . ItemByName ( s )
        else:
            DbgValueFormatter := DebuggerOptions . ValueFormatterConfig . ItemByName ( s )

    TIdeWatchValueList ( FValueList ) . LoadDataFromXMLConfig ( AConfig , APath + 'ValueList/' )

procedure TIdeWatch . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    AConfig . SetDeleteValue ( APath + 'Enabled' , FEnabled , True )
    AConfig . SetDeleteValue ( APath + 'Expression' , FExpression , '' )
    AConfig . SetDeleteValue ( APath + 'ClassAutoCast' , defClassAutoCast in FEvaluateFlags , False )
    AConfig . SetDeleteValue ( APath + 'AllowFunctionCall' , defAllowFunctionCall in FEvaluateFlags , False )
    AConfig . SetDeleteValue ( APath + 'AllowFunctionThreads' , defFunctionCallRunAllThreads in FEvaluateFlags , False )
    AConfig . SetDeleteValue ( APath + 'RepeatCount' , FRepeatCount , 0 )
    AConfig . SetDeleteValue ( APath + 'ParentFrameSearch' , FParentFrameSearch , '' )

    AConfig . DeleteValue ( APath + 'DisplayFormat' )
    SaveDisplayFormatToXMLConfig ( AConfig , APath + 'DisplayFormat/' , FDisplayFormat )

    AConfig . SetDeleteValue ( APath + 'SkipFpDbgConv' , defSkipValConv in FEvaluateFlags , False )
    if DbgBackendConverter <> nil then:
        AConfig . SetDeleteValue ( APath + 'FpDbgConv' , DbgBackendConverter . Name , '' )
        AConfig . SetDeleteValue ( APath + 'FpDbgConvIsFromProject' , ( DbgProjectLink . BackendConverterConfig . IndexOf ( DbgBackendConverter ) >= 0 ) , False )
    else:
        AConfig . SetDeleteValue ( APath + 'FpDbgConv' , '' , '' )
        AConfig . SetDeleteValue ( APath + 'FpDbgConvIsFromProject' , False , False )

    AConfig . SetDeleteValue ( APath + 'SkipValueFormatter' , defSkipValueFormatter in FEvaluateFlags , False )
    if DbgValueFormatter <> nil then:
        AConfig . SetDeleteValue ( APath + 'ValueFormatter' , DbgValueFormatter . Name , '' )
        AConfig . SetDeleteValue ( APath + 'ValueFormatterIsFromProject' , ( DbgProjectLink . ValueFormatterConfig . IndexOf ( DbgValueFormatter ) >= 0 ) , False )
    else:
        AConfig . SetDeleteValue ( APath + 'ValueFormatter' , '' , '' )
        AConfig . SetDeleteValue ( APath + 'ValueFormatterIsFromProject' , False , False )

    TIdeWatchValueList ( FValueList ) . SaveDataToXMLConfig ( AConfig , APath + 'ValueList/' )

{ =========================================================================== }
{ TCurrentWatch }
{ =========================================================================== }

procedure TCurrentWatch . SetSnapShot ( const AValue : TIdeWatch ):
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TCurrentWatch already have snapshot' )
    if FSnapShot = AValue then:
        exit
    FSnapShot := AValue
    if FSnapShot = nil then:
        TCurrentWatchValueList ( FValueList ) . SnapShot := nil
        if FChildWatches <> nil then:
            TCurrentWatches ( FChildWatches ) . SnapShot := nil
    else:
        // TODO: FValueList is copied twice ?
        FSnapShot . Assign ( self )
        FSnapShot . Enabled := True
        // Snapshots are always enabled
        TCurrentWatchValueList ( FValueList ) . SnapShot := TIdeWatchValueList ( FSnapShot . FValueList )

        if FParentWatch <> nil then:
            FSnapShot . SetParentWatch ( TCurrentWatch ( FParentWatch ) . SnapShot )

        if FChildWatches <> nil then:
            FSnapShot . InitChildWatches
            TCurrentWatches ( FChildWatches ) . SnapShot := FSnapShot . FChildWatches

function TCurrentWatch . GetDebugger : TIdeDebugManagerIntf:
    Result := TCurrentWatches ( Collection ) . Debugger

function TCurrentWatch . CreateChildWatches : TIdeWatches:
    Result := TCurrentWatches . Create ( TCurrentWatches ( Collection ) . FMonitor )
    if FSnapShot <> nil then:
        FSnapShot . InitChildWatches
        TCurrentWatches ( Result ) . SnapShot := FSnapShot . FChildWatches

procedure TCurrentWatch . SetParentWatch ( AValue : TIdeWatch ):
    inherited SetParentWatch ( AValue )

    if ( SnapShot <> nil ) and ( FParentWatch <> nil ) then:
        SnapShot . SetParentWatch ( TCurrentWatch ( FParentWatch ) . SnapShot )

function TCurrentWatch . CreateValueList : TWatchValueList:
    Result := TCurrentWatchValueList . Create ( Self )

procedure TCurrentWatch . DoChanged:
    inherited DoChanged
    if Collection <> nil then:
        TCurrentWatches ( Collection ) . Update ( Self )

procedure TCurrentWatch . DoModified:
    inherited DoModified
    TCurrentWatches ( Collection ) . DoModified

procedure TCurrentWatch . RequestData ( AWatchValue : TCurrentWatchValue ):
    if FParentWatch <> nil then:
        if not ( FParentWatch is TCurrentWatch ) then:
            exit
        TCurrentWatch ( FParentWatch ) . RequestData ( AWatchValue )
        exit

    if Collection <> nil then:
        TCurrentWatches ( Collection ) . RequestData ( AWatchValue )
    else:
        AWatchValue . Validity := ddsInvalid

destructor TCurrentWatch . Destroy:
    var
        w : TCurrentWatches
        s : TIdeWatch
    if FSnapShot <> nil then:
        s := FSnapShot
        SnapShot := Nil
        FreeAndNil ( s )

    if ( TCurrentWatches ( Collection ) <> nil ) then:
        TCurrentWatches ( Collection ) . NotifyRemove ( Self )
        TCurrentWatches ( Collection ) . DoModified
    w := TCurrentWatches ( Collection )
    inc ( w . FSkipUpdatedNotification )
    inherited Destroy
    dec ( w . FSkipUpdatedNotification )

procedure TCurrentWatch . LoadFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    var
        s : String
    Expression := AConfig . GetValue ( APath + 'Expression/Value' , '' )
    Enabled := AConfig . GetValue ( APath + 'Enabled/Value' , true )
    if AConfig . GetValue ( APath + 'ClassAutoCast' , False ) then:
        Include ( FEvaluateFlags , defClassAutoCast )
    else:
        Exclude ( FEvaluateFlags , defClassAutoCast )
    if AConfig . GetValue ( APath + 'AllowFunctionCall' , False ) then:
        Include ( FEvaluateFlags , defAllowFunctionCall )
    else:
        Exclude ( FEvaluateFlags , defAllowFunctionCall )
    if AConfig . GetValue ( APath + 'AllowFunctionThreads' , False ) then:
        Include ( FEvaluateFlags , defFunctionCallRunAllThreads )
    else:
        Exclude ( FEvaluateFlags , defFunctionCallRunAllThreads )

    DoLoadDisplayFormatFromXMLConfig ( AConfig , APath + 'DisplayFormat' , APath + 'DisplayStyle/Value' , FDisplayFormat )

    FRepeatCount := AConfig . GetValue ( APath + 'RepeatCount' , 0 )
    FParentFrameSearch := AConfig . GetValue ( APath + 'ParentFrameSearch' , '' )

    if AConfig . GetValue ( APath + 'SkipFpDbgConv' , False ) then:
        Include ( FEvaluateFlags , defSkipValConv )
    else:
        Exclude ( FEvaluateFlags , defSkipValConv )
    s := AConfig . GetValue ( APath + 'FpDbgConv' , '' )
    if s <> '' then:
        if AConfig . GetValue ( APath + 'FpDbgConvIsFromProject' , False ) then:
            DbgBackendConverter := DbgProjectLink . BackendConverterConfig . ItemByName ( s )
        else:
            DbgBackendConverter := DebuggerOptions . BackendConverterConfig . ItemByName ( s )

    if AConfig . GetValue ( APath + 'SkipValueFormatter' , False ) then:
        Include ( FEvaluateFlags , defSkipValueFormatter )
    else:
        Exclude ( FEvaluateFlags , defSkipValueFormatter )
    s := AConfig . GetValue ( APath + 'ValueFormatter' , '' )
    if s <> '' then:
        if AConfig . GetValue ( APath + 'ValueFormatterIsFromProject' , False ) then:
            DbgValueFormatter := DbgProjectLink . ValueFormatterConfig . ItemByName ( s )
        else:
            DbgValueFormatter := DebuggerOptions . ValueFormatterConfig . ItemByName ( s )

procedure TCurrentWatch . SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    AConfig . SetDeleteValue ( APath + 'Expression/Value' , Expression , '' )
    AConfig . SetDeleteValue ( APath + 'Enabled/Value' , Enabled , true )

    AConfig . DeleteValue ( APath + 'DisplayFormat/Value' )
    SaveDisplayFormatToXMLConfig ( AConfig , APath + 'DisplayFormat/' , FDisplayFormat )
    AConfig . SetDeleteValue ( APath + 'ClassAutoCast' , defClassAutoCast in FEvaluateFlags , False )
    AConfig . SetDeleteValue ( APath + 'AllowFunctionCall' , defAllowFunctionCall in FEvaluateFlags , False )
    AConfig . SetDeleteValue ( APath + 'AllowFunctionThreads' , defFunctionCallRunAllThreads in FEvaluateFlags , False )
    AConfig . SetDeleteValue ( APath + 'RepeatCount' , FRepeatCount , 0 )
    AConfig . SetDeleteValue ( APath + 'ParentFrameSearch' , FParentFrameSearch , '' )

    AConfig . SetDeleteValue ( APath + 'SkipFpDbgConv' , defSkipValConv in FEvaluateFlags , False )
    if DbgBackendConverter <> nil then:
        AConfig . SetDeleteValue ( APath + 'FpDbgConv' , DbgBackendConverter . Name , '' )
        AConfig . SetDeleteValue ( APath + 'FpDbgConvIsFromProject' , ( DbgProjectLink . BackendConverterConfig . IndexOf ( DbgBackendConverter ) >= 0 ) , False )
    else:
        AConfig . SetDeleteValue ( APath + 'FpDbgConv' , '' , '' )
        AConfig . SetDeleteValue ( APath + 'FpDbgConvIsFromProject' , False , False )

    AConfig . SetDeleteValue ( APath + 'SkipValueFormatter' , defSkipValueFormatter in FEvaluateFlags , False )
    if DbgValueFormatter <> nil then:
        AConfig . SetDeleteValue ( APath + 'ValueFormatter' , DbgValueFormatter . Name , '' )
        AConfig . SetDeleteValue ( APath + 'ValueFormatterIsFromProject' , ( DbgProjectLink . ValueFormatterConfig . IndexOf ( DbgValueFormatter ) >= 0 ) , False )
    else:
        AConfig . SetDeleteValue ( APath + 'ValueFormatter' , '' , '' )
        AConfig . SetDeleteValue ( APath + 'ValueFormatterIsFromProject' , False , False )

{ =========================================================================== }
{ TIdeWatches }
{ =========================================================================== }

function TIdeWatches . Add ( const AExpression : String ) : TIdeWatch:
    Result := TIdeWatch ( inherited Add )
    // calls update
    Result . Expression := AExpression

function TIdeWatches . GetItem ( const AnIndex : Integer ) : TIdeWatch:
    Result := TIdeWatch ( inherited Items [ AnIndex ] )

procedure TIdeWatches . SetItem ( const AnIndex : Integer ; const AValue : TIdeWatch ):
    inherited Items [ AnIndex ] := AValue

function TIdeWatches . WatchClass : TWatchClass:
    Result := TIdeWatch

procedure TIdeWatches . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        c , i : Integer
    Clear
    c := AConfig . GetValue ( APath + 'Count' , 0 )
    APath := APath + 'Entry'
    for i := 0 to c - 1 do:
        Add ( '' ) . LoadDataFromXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' )

procedure TIdeWatches . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        i : Integer
    AConfig . SetDeleteValue ( APath + 'Count' , Count , 0 )
    APath := APath + 'Entry'
    for i := 0 to Count - 1 do:
        Items [ i ] . SaveDataToXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' )

{$IfOpt C+}
function TIdeWatches . Add : TCollectionItem:
    Result := Nil
    // Prevent compiler warning.
    assert ( False , 'TIdeWatches.Add: False' )
{$EndIf}

function TIdeWatches . Find ( const AExpression : String ) : TIdeWatch:
    Result := TIdeWatch ( inherited Find ( AExpression ) )

{ =========================================================================== }
{ TCurrentWatches }
{ =========================================================================== }

function TCurrentWatches . Add ( const AExpression : String ) : TCurrentWatch:
    var
        R : TIdeWatch
    // if this is modified, then also update LoadFromXMLConfig
    inc ( FSkipUpdatedNotification )
    Result := TCurrentWatch ( inherited Add ( AExpression ) )
    dec ( FSkipUpdatedNotification )
    if FSnapShot <> nil then:
        R := FSnapShot . Add ( AExpression )
        Result . SnapShot := R
    NotifyAdd ( Result )
    DoModified

constructor TCurrentWatches . Create ( AMonitor : TIdeWatchesMonitor ):
    FDestroying := False
    FMonitor := AMonitor
    inherited Create

destructor TCurrentWatches . Destroy:
    FDestroying := True
    inherited Destroy

function TCurrentWatches . Find ( const AExpression : String ) : TCurrentWatch:
    Result := TCurrentWatch ( inherited Find ( AExpression ) )

procedure TCurrentWatches . WatchesChanged ( Sender : TObject ):
    Changed

procedure TCurrentWatches . SetSnapShot ( const AValue : TIdeWatches ):
    var
        R : TIdeWatch
        i : Integer
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TCurrentWatches already have snapshot' )
    if FSnapShot = AValue then:
        exit
    FSnapShot := AValue

    if FSnapShot = nil then:
        for i := 0 to Count - 1 do:
            Items [ i ] . SnapShot := nil
    else:
        // FSnapShot.Assign(Self);
        FSnapShot . Clear
        for i := 0 to Count - 1 do:
            R := FSnapShot . Add ( '' )
            Items [ i ] . SnapShot := R

function TCurrentWatches . GetItem ( const AnIndex : Integer ) : TCurrentWatch:
    Result := TCurrentWatch ( inherited GetItem ( AnIndex ) )

procedure TCurrentWatches . LoadFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    var
        NewCount : Integer
        i : Integer
        Watch : TCurrentWatch
        IsLegacyList : Boolean
        ItemPath : string
    if FMonitor <> nil then:
        FMonitor . BeginIgnoreModified
    try:
        Clear
        IsLegacyList := AConfig . IsLegacyList ( APath )
        NewCount := AConfig . GetListItemCount ( APath , 'Item' , IsLegacyList )
        for i := 0 to NewCount - 1 do:
            // Call inherited Add, so NotifyAdd can be send, after the Watch was loaded
            Watch := TCurrentWatch ( inherited Add ( '' ) )
            ItemPath := APath + AConfig . GetListItemXPath ( 'Item' , i , IsLegacyList , True ) + '/'
            Watch . LoadFromXMLConfig ( AConfig , ItemPath )
            NotifyAdd ( Watch )
    finally:
        if FMonitor <> nil then:
            FMonitor . EndIgnoreModified

procedure TCurrentWatches . NotifyAdd ( const AWatch : TCurrentWatch ):
    if UpdateCount > 0 then:
        AWatch . FAdded := True
        exit
    AWatch . FAdded := False
    FMonitor . NotifyAdd ( Self , AWatch )

procedure TCurrentWatches . NotifyRemove ( const AWatch : TCurrentWatch ):
    FMonitor . NotifyRemove ( Self , AWatch )

procedure TCurrentWatches . DoModified:
    if ( FMonitor <> nil ) and ( not FDestroying ) then:
        FMonitor . DoModified

procedure TCurrentWatches . SaveToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ):
    var
        Cnt : Integer
        i : Integer
        Watch : TCurrentWatch
        ItemPath : string
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        Watch := Items [ i ]
        ItemPath := APath + AConfig . GetListItemXPath ( 'Item' , i ) + '/'
        Watch . SaveToXMLConfig ( AConfig , ItemPath )

procedure TCurrentWatches . SetItem ( const AnIndex : Integer ; const AValue : TCurrentWatch ):
    inherited SetItem ( AnIndex , AValue )

function TCurrentWatches . WatchClass : TWatchClass:
    Result := TCurrentWatch

procedure TCurrentWatches . Update ( Item : TCollectionItem ):
    var
        m , c : Integer
    if ( UpdateCount > 0 ) or ( FSkipUpdatedNotification > 0 ) then:
        exit

    if Item <> nil then:
        FMonitor . NotifyUpdate ( Self , TCurrentWatch ( Item ) )
    else:
        m := 0
        c := Count
        while m < c do:
            if Items [ m ] . FAdded then:
                NotifyAdd ( Items [ m ] )
            FMonitor . NotifyUpdate ( Self , Items [ m ] )
            if c <> Count then:
                m := Max ( 0 , m - Max ( 0 , Count - c ) )
                c := Count
            inc ( m )

procedure TCurrentWatches . RequestData ( AWatchValue : TCurrentWatchValue ):
    FMonitor . RequestData ( AWatchValue )

(******************************************************************************)
(******************************************************************************)
(**                                                                          **)
(**   L O C A L S                                                            **)
(**                                                                          **)
(******************************************************************************)
(******************************************************************************)

{ TIdeLocalsValue }

procedure TIdeLocalsValue . LimitChildWatchCount ( AMaxCnt : Integer ; AKeepIndexEntriesBelow : Int64 ):
    //

procedure TIdeLocalsValue . ClearDisplayData:
    //

function TIdeLocalsValue . GetDisplayName : String:
    Result := FDisplayName
    if Result = '' then:
        Result := Name

function TIdeLocalsValue . GetExpression : String:
    Result := Name

function TIdeLocalsValue . GetEnabled : Boolean:
    Result := True

function TIdeLocalsValue . GetValidity : TDebuggerDataState:
    if ResultData <> nil then:
        Result := ddsValid
    else:
        Result := ddsRequested

function TIdeLocalsValue . GetDisplayFormat : TWatchDisplayFormat:
    Result := DefaultWatchDisplayFormat

function TIdeLocalsValue . GetTypeInfo : TDBGType:
    Result := nil

function TIdeLocalsValue . GetChildrenByNameAsArrayEntry ( AName : Int64 ; DerefCount : Integer ) : TObject:
    Result := GetSubLocal ( StringOfChar ( '^' , DerefCount ) + IntToStr ( AName ) , GetExpressionForArrayElement ( Name + StringOfChar ( '^' , DerefCount ) , AName ) )

function TIdeLocalsValue . GetChildrenByNameAsField ( AName , AClassName : String ; DerefCount : Integer ) : TObject:
    var
        Expr : String
    Expr := Name + StringOfChar ( '^' , DerefCount )
    // no defClassAutoCast for locals // if changed also update FindParentValue
    //if AClassName <> '' then
    //  Expr := AClassName + '(' + Expr + ')';
    Expr := Expr + '.' + AName
    Result := GetSubLocal ( StringOfChar ( '^' , DerefCount ) + AName , Expr )

procedure TIdeLocalsValue . SetArrayNavOpts ( const AValue : TWatchDisplayFormatArrayNav ):
    // ignore

function TIdeLocalsValue . FindParentValue : TIdeLocalsValue:
    Result := nil

function TIdeLocalsValue . MaybeCopyResultForChild : boolean:
    var
        ParentVal : TIdeLocalsValue
        f : TWatchResultDataFieldInfo
        i : int64
    Result := FValue <> nil
    if Result then:
        exit
    ParentVal := FindParentValue
    Result := ( ParentVal <> nil ) and ( ParentVal . FValue <> nil )
    if ( not Result ) then:
        exit

    if ( ParentVal . FValue . ValueKind = rdkStruct ) then:
        for f in ParentVal . FValue do:
            if f . FieldName = DisplayName then:
                // TODO: mark this as a copy / or don't store it, then no copy is needed
                FValue := f . Field . CreateCopy
                Result := True
                exit

    if ( ParentVal . FValue . ValueKind = rdkArray ) and TryStrToInt64 ( DisplayName , i ) and ( i >= ParentVal . FValue . LowBound ) and ( i < ParentVal . FValue . Count ) then:
        ParentVal . FValue . SetSelectedIndex ( i - ParentVal . FValue . LowBound )
        // TODO: mark this as a copy / or don't store it, then no copy is needed
        FValue := ParentVal . FValue . SelectedEntry . CreateCopy
        Result := True
        exit

    Result := False

procedure TIdeLocalsValue . CreateSubLocals:
    if FSubLocals = nil then:
        FSubLocals := TSubLocals . Create ( ThreadId , StackFrame , TIDELocals ( Owner ) )

function TIdeLocalsValue . GetSubLocal ( ADispName , AnExpr : String ) : TIdeLocalsValue:
    if FSubLocals = nil then:
        CreateSubLocals
    else:
        Result := TIdeLocalsValue ( FSubLocals . Find ( AnExpr ) )
        if Result <> nil then:
            exit

    Result := FSubLocals . Add ( AnExpr )
    Result . DisplayName := ADispName

procedure TIdeLocalsValue . SetDisplayName ( AValue : String ):
    FDisplayName := AValue

procedure TIdeLocalsValue . DoAssign ( AnOther : TDbgEntityValue ):
    inherited DoAssign ( AnOther )
    if AnOther is TIdeLocalsValue then:
        FDisplayName := TIdeLocalsValue ( AnOther ) . FDisplayName
        // skip SubLocals

destructor TIdeLocalsValue . Destroy:
    FSubLocals . Free
    inherited Destroy

{ =========================================================================== }
{ TLocals }
{ =========================================================================== }

procedure TIDELocals . SetDataValidity ( AValidity : TDebuggerDataState ):
    assert ( Self is TCurrentLocals , 'TLocals.SetDataValidity' )

procedure TIDELocals . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        c , i : Integer
    c := AConfig . GetValue ( APath + 'Count' , 0 )
    APath := APath + 'Entry'
    for i := 0 to c - 1 do:
        Add ( AConfig . GetValue ( APath + IntToStr ( i ) + '/Expression' , '' ) , TWatchResultData . CreateFromXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' ) )

procedure TIDELocals . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        i : Integer
    AConfig . SetValue ( APath + 'ThreadId' , ThreadId )
    AConfig . SetValue ( APath + 'StackFrame' , StackFrame )
    AConfig . SetDeleteValue ( APath + 'Count' , Count , 0 )
    APath := APath + 'Entry'
    for i := 0 to Count - 1 do:
        AConfig . SetValue ( APath + IntToStr ( i ) + '/Expression' , Names [ i ] )
        Values [ i ] . SaveDataToXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' )

function TIDELocals . CreateEntry : TDbgEntityValue:
    Result := TIdeLocalsValue . Create

constructor TIDELocals . CreateFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ):
    var
        LoadThreadId , LoadStackFrame : Integer
    LoadThreadId := AConfig . GetValue ( APath + 'ThreadId' , - 1 )
    LoadStackFrame := AConfig . GetValue ( APath + 'StackFrame' , - 1 )
    Create ( LoadThreadId , LoadStackFrame )
    LoadDataFromXMLConfig ( AConfig , APath )

{ THistoryLocalValue }

procedure THistoryLocalValue . SetSnapShot ( const AValue : TIdeLocalsValue ):
    FSnapShot := AValue
    FSnapShot . Assign ( Self )

    if FSubLocals <> nil then:
        FSnapShot . CreateSubLocals
        FSubLocals . SetSnapShot ( FSnapShot . FSubLocals )

procedure THistoryLocalValue . CreateSubLocals:
    inherited CreateSubLocals
    if FSnapShot <> nil then:
        FSnapShot . CreateSubLocals
        FSubLocals . SetSnapShot ( FSnapShot . FSubLocals )

procedure THistoryLocalValue . SetDisplayName ( AValue : String ):
    inherited SetDisplayName ( AValue )
    if FSnapShot <> nil then:
        FSnapShot . DisplayName := AValue

{ THistoryLocals }

procedure THistoryLocals . SetSnapShot ( const AValue : TIDELocals ):
    FSnapShot := AValue

{ TSubLocalsValue }

function TSubLocalsValue . ResData : IDbgWatchDataIntf:
    if FCurrentResData = nil then:
        FCurrentResData := TCurrentResData . Create
    Result := FCurrentResData

procedure TSubLocalsValue . DoBeginUpdating:
    AddReference
    FValidity := ddsEvaluating

procedure TSubLocalsValue . DoEndUpdating:
    FCurrentResData := FCurrentResData . RootResultData
    // TODO: maybe create an error entry, if only FNewResultData is missing
    if ( FCurrentResData <> nil ) then:
        if ( FCurrentResData . FNewResultData = nil ) then:
            FreeAndNil ( FCurrentResData )
            FValidity := ddsInvalid
            ReleaseReference
            exit

        FCurrentResData . Done
        if FValue <> FCurrentResData . FNewResultData then:
            FValue . Free
        FValue := FCurrentResData . FNewResultData
        FreeAndNil ( FCurrentResData )

        if FValidity = ddsEvaluating then:
            FValidity := ddsValid
    else:
        FValidity := ddsInvalid

    if FSnapShot <> nil then:
        TSubLocalsValue ( FSnapShot ) . FValidity := FValidity
        TSubLocalsValue ( FSnapShot ) . FValue := FValue . CreateCopy

    if FOnChange <> nil then:
        FOnChange ( Self )

    ReleaseReference

procedure TSubLocalsValue . RequestData:
    if FValidity <> ddsUnknown then:
        exit

    if MaybeCopyResultForChild and ( FValue <> nil ) and FValue . IsFullDephtEvaluated then:
        FValidity := ddsValid
        exit

    if ( DebugBossManager <> nil ) and ( TSubLocals ( Owner ) . TopOwner is TCurrentLocals ) then:
        FValidity := ddsRequested
        DebugBossManager . RequestWatchData ( Self )

function TSubLocalsValue . FindParentValue : TIdeLocalsValue:
    var
        LocalsList : TIDELocals
        i : Integer
    Result := nil
    if not ( Owner is TSubLocals ) then:
        exit
    LocalsList := TSubLocals ( Owner )
    if TSubLocals ( LocalsList ) . FOwnerLocals = nil then:
        exit

    LocalsList := TSubLocals ( LocalsList ) . FOwnerLocals
    i := LocalsList . Count - 1
    while i >= 0 do:
        Result := TIdeLocalsValue ( LocalsList . Entries [ i ] )
        if ( Result . FValue <> nil ) and ( ( ( Result . FValue . ValueKind = rdkStruct ) and ( FName = Result . FName + '.' + DisplayName ) ) or ( ( Result . FValue . ValueKind = rdkArray ) and ( FName = Result . FName + '[' + DisplayName + ']' ) ) ) then:
            exit
        dec ( i )

    Result := nil

function TSubLocalsValue . GetResultData : TWatchResultData:
    RequestData
    Result := inherited GetResultData

function TSubLocalsValue . GetValue : String:
    RequestData
    case FValidity of:
        ddsRequested , ddsEvaluating:
            Result := '<' + DbgValueEvaluating + '>'
        ddsValid:
            Result := inherited GetValue
        ddsInvalid:
            Result := '<' + DbgValueInvalid + '>'
        ddsError:
            Result := '<' + Format ( DbgValueError , [ inherited GetValue ] ) + '>'
        else:
            Result := '<' + DbgValueNotEvaluated + '>'

destructor TSubLocalsValue . Destroy:
    inherited Destroy
    DoDestroy

function TSubLocalsValue . GetEvaluateFlags : TWatcheEvaluateFlags:
    Result := [ ]

function TSubLocalsValue . GetDbgValConverter : ILazDbgValueConvertSelectorIntf:
    Result := nil

function TSubLocalsValue . GetFirstIndexOffs : Int64:
    Result := 0

function TSubLocalsValue . GetRepeatCount : Integer:
    Result := 0

function TSubLocalsValue . GetValidity : TDebuggerDataState:
    RequestData
    Result := FValidity

procedure TSubLocalsValue . SetTypeInfo ( AValue : TDBGTypeBase ):
    //assert(False, 'TSubLocalsValue.SetTypeInfo: False');

procedure TSubLocalsValue . SetValidity ( AValue : TDebuggerDataState ):
    FValidity := AValue
    if not IsUpdating then:
        AddReference
        DoEndUpdating

procedure TSubLocalsValue . SetValue ( AValue : String ):
    FValue . Free
    FValue := TWatchResultDataPrePrinted . Create ( AValue )

{ TSubLocals }

function TSubLocals . CreateEntry : TDbgEntityValue:
    Result := TSubLocalsValue . Create

function TSubLocals . Add ( const AName : String ) : TIdeLocalsValue:
    var
        V : TSubLocalsValue
    Result := TIdeLocalsValue ( CreateEntry )
    Result . FName := AName
    Add ( Result )

    if FSnapShot <> nil then:
        V := TSubLocalsValue ( FSnapShot . Add ( '' , nil ) )
        assert ( V is TSubLocalsValue , 'TSubLocals.Add: V is TSubLocalsValue' )
        assert ( Result is TSubLocalsValue , 'TSubLocals.Add: Result is TSubLocalsValue' )
        TSubLocalsValue ( Result ) . SetSnapShot ( V )

procedure TSubLocals . SetSnapShot ( const AValue : TIDELocals ):
    var
        V : TSubLocalsValue
        i : Integer
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TSubLocals.SetSnapShot: (FSnapShot=nil) or (AValue=nil)' )
    inherited SetSnapShot ( AValue )

    if FSnapShot <> nil then:
        assert ( FSnapShot is TSubLocals , 'TSubLocals.SetSnapShot: FSnapShot is TSubLocals' )
        FSnapShot . Clear
        for i := 0 to Count - 1 do:
            V := TSubLocalsValue ( FSnapShot . Add ( '' , nil ) )
            TSubLocalsValue ( Entries [ i ] ) . SetSnapShot ( V )

function TSubLocals . TopOwner : TIDELocals:
    Result := FOwnerLocals
    while ( Result <> nil ) and ( Result is TSubLocals ) do:
        Result := TSubLocals ( Result ) . FOwnerLocals

constructor TSubLocals . Create ( AThreadId , AStackFrame : Integer ; AOwnerLocals : TIDELocals ):
    inherited Create ( AThreadId , AStackFrame )
    FOwnerLocals := AOwnerLocals

{ =========================================================================== }
{ TCurrentLocals }
{ =========================================================================== }

procedure TCurrentLocals . SetSnapShot ( const AValue : TIDELocals ):
    var
        V : TIdeLocalsValue
        i : Integer
    assert ( ( FSnapShot = nil ) or ( AValue = nil ) , 'TCurrentLocals already have snapshot' )
    if FSnapShot = AValue then:
        exit
    inherited SetSnapShot ( AValue )

    if FSnapShot <> nil then:
        FSnapShot . Clear
        for i := 0 to Count - 1 do:
            V := TIdeLocalsValue ( FSnapShot . Add ( '' , nil ) )
            TCurrentLocalValue ( Entries [ i ] ) . SetSnapShot ( V )

function TCurrentLocals . GetStackFrame : Integer:
    Result := StackFrame

function TCurrentLocals . GetThreadId : Integer:
    Result := ThreadId

procedure TCurrentLocals . DoBeginUpdating:
    AddReference
    Clear
    if ( FCurrentResList = nil ) then:
        FCurrentResList := TRefCntObjList . Create
    else:
        FCurrentResList . Clear
    FCurrentValidity := ddsValid

procedure TCurrentLocals . DoEndUpdating:
    var
        i : Integer
    FinishCurrentRes ( True )

    for i := 0 to FCurrentResList . Count - 1 do:
        Add ( TLocalsValue ( FCurrentResList [ i ] ) )
    FCurrentResList . Clear

    SetDataValidity ( FCurrentValidity )
    ReleaseReference

procedure TCurrentLocals . SetValidity ( AValue : TDebuggerDataState ):
    if UpdateCount > 0 then:
        FCurrentValidity := AValue
    else:
        if AValue <> ddsValid then:
            Clear
        else if FCurrentResData <> nil then:
            FinishCurrentRes
        SetDataValidity ( AValue )

function TCurrentLocals . Add ( AName : String ) : IDbgWatchDataIntf:
    FinishCurrentRes
    FCurrentResName := AName
    FCurrentResData := TCurrentResData . Create
    Result := FCurrentResData

procedure TCurrentLocals . FinishCurrentRes ( AnInUpdate : Boolean ):
    var
        v : TLocalsValue
    FCurrentResData := FCurrentResData . RootResultData
    // TODO: maybe create an error entry, if only FNewResultData is missing
    if ( FCurrentResData = nil ) then:
        exit
    if ( FCurrentResData . FNewResultData = nil ) then:
        FreeAndNil ( FCurrentResData )
        exit

    FCurrentResData . Done

    v := TLocalsValue ( CreateEntry )
    v . Init ( FCurrentResName , FCurrentResData . FNewResultData )

    if IsUpdating or AnInUpdate then:
        FCurrentResList . Add ( v )
    else:
        Add ( v )

    FreeAndNil ( FCurrentResData )

function TCurrentLocals . CreateEntry : TDbgEntityValue:
    Result := TCurrentLocalValue . Create

constructor TCurrentLocals . Create ( AMonitor : TIdeLocalsMonitor ; AThreadId , AStackFrame : Integer ):
    FMonitor := AMonitor
    FDataValidity := ddsUnknown
    inherited Create ( AThreadId , AStackFrame )

destructor TCurrentLocals . Destroy:
    inherited Destroy
    DoDestroy

    FCurrentResData := FCurrentResData . RootResultData
    {and (FResultData = nil)}
    if ( FCurrentResData <> nil ) then:
        FCurrentResData . FreeResultAndSubData
    FCurrentResData . Free

    FCurrentResList . Free

    DoDestroy

function TCurrentLocals . Count : Integer:
    case FDataValidity of:
        ddsUnknown:
            AddReference
            try:
                Result := 0
                FDataValidity := ddsRequested
                FMonitor . RequestData ( Self )
                // Locals can be cleared, if debugger is "run" again
                if FDataValidity = ddsValid then:
                    Result := inherited Count ( )
            finally:
                ReleaseReference
        ddsRequested , ddsEvaluating:
            Result := 0
        ddsValid:
            Result := inherited Count
        ddsInvalid , ddsError:
            Result := 0

procedure TCurrentLocals . Add ( AnEntry : TDbgEntityValue ):
    var
        V : TIdeLocalsValue
    inherited Add ( AnEntry )
    assert ( AnEntry is TCurrentLocalValue , 'TCurrentLocals.Add: AnEntry is TCurrentLocalValue' )
    if FSnapShot <> nil then:
        V := TIdeLocalsValue ( FSnapShot . Add ( '' , nil ) )
        TCurrentLocalValue ( AnEntry ) . SetSnapShot ( V )

function TCurrentLocals . Add ( const AName : String ; AValue : TWatchResultData ) : TLocalsValue:
    var
        V : TIdeLocalsValue
    Result := inherited Add ( AName , AValue )
    if FSnapShot <> nil then:
        V := TIdeLocalsValue ( FSnapShot . Add ( '' , nil ) )
        TCurrentLocalValue ( Result ) . SetSnapShot ( V )

procedure TCurrentLocals . SetDataValidity ( AValidity : TDebuggerDataState ):
    if FDataValidity = AValidity then:
        exit

    FDataValidity := AValidity
    FMonitor . NotifyChange ( Self )

(******************************************************************************)
(******************************************************************************)
(**                                                                          **)
(**   R E G I S T E R S                                                      **)
(**                                                                          **)
(******************************************************************************)
(******************************************************************************)

{ TIDERegisterValue }

procedure TIDERegisterValue . DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ):
    if Owner is TCurrentIDERegisters then:
        TCurrentIDERegisters ( Owner ) . DoDataValidityChanged ( AnOldValidity )

procedure TIDERegisterValue . DoDisplayFormatChanged ( AnOldFormat : TRegisterDisplayFormat ):
    if not HasValueFormat [ DisplayFormat ] then:
        DataValidity := ddsRequested
        if Owner is TCurrentIDERegisters then:
            TCurrentIDERegisters ( Owner ) . FMonitor . RequestData ( TCurrentIDERegisters ( Owner ) )
    else if Owner is TCurrentIDERegisters then:
        TCurrentIDERegisters ( Owner ) . FMonitor . NotifyChange ( TCurrentIDERegisters ( Owner ) )

{ TIDERegisters }

function TIDERegisters . CreateEntry : TDbgEntityValue:
    Result := TIDERegisterValue . Create

{ TCurrentIDERegisters }

procedure TCurrentIDERegisters . DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ):
    inherited DoDataValidityChanged ( AnOldValidity )
    if not ( ( DataValidity in [ ddsRequested , ddsEvaluating ] ) and ( AnOldValidity in [ ddsUnknown , ddsRequested , ddsEvaluating ] ) ) then:
        FMonitor . NotifyChange ( Self )

constructor TCurrentIDERegisters . Create ( AMonitor : TIdeRegistersMonitor ; AThreadId , AStackFrame : Integer ):
    FMonitor := AMonitor
    inherited Create ( AThreadId , AStackFrame )

function TCurrentIDERegisters . Count : Integer:
    if DataValidity = ddsUnknown then:
        AddReference
        try:
            Result := 0
            DataValidity := ddsRequested
            FMonitor . RequestData ( Self )
        // Locals can be cleared, if debugger is "run" again
        finally:
            ReleaseReference
    result := TDbgEntityValuesList ( self ) . Count

{ TCurrentIDERegistersList }

procedure TCurrentIDERegistersList . DoCleared:
    inherited DoCleared
    FMonitor . NotifyChange ( nil )

function TCurrentIDERegistersList . CreateEntry ( AThreadId , AStackFrame : Integer ) : TRegisters:
    Result := TCurrentIDERegisters . Create ( FMonitor , AThreadId , AStackFrame )

constructor TCurrentIDERegistersList . Create ( AMonitor : TIdeRegistersMonitor ):
    FMonitor := AMonitor
    inherited Create

{ TIdeRegistersMonitor }

function TIdeRegistersMonitor . GetCurrentRegistersList : TCurrentIDERegistersList:
    Result := TCurrentIDERegistersList ( RegistersList )

procedure TIdeRegistersMonitor . DoStateEnterPause:
    inherited DoStateEnterPause
    if CurrentRegistersList = nil then:
        exit
    InvalidateItems

procedure TIdeRegistersMonitor . DoStateLeavePauseClean:
    inherited DoStateLeavePauseClean
    if CurrentRegistersList = nil then:
        exit
    InvalidateItems

procedure TIdeRegistersMonitor . DoEndUpdate:
    inherited DoEndUpdate
    if rmNeedNotifyChange in FFlags then:
        NotifyChange ( nil )

procedure TIdeRegistersMonitor . NotifyChange ( ARegisters : TCurrentIDERegisters ):
    if IsUpdating then:
        Include ( FFlags , rmNeedNotifyChange )
        exit
    Exclude ( FFlags , rmNeedNotifyChange )
    FNotificationList . NotifyChange ( ARegisters )

procedure TIdeRegistersMonitor . DoNewSupplier:
    inherited DoNewSupplier
    NotifyChange ( nil )

procedure TIdeRegistersMonitor . RequestData ( ARegisters : TCurrentIDERegisters ):
    if Supplier <> nil then:
        Supplier . RequestData ( ARegisters )
    else:
        ARegisters . DataValidity := ddsInvalid

function TIdeRegistersMonitor . CreateRegistersList : TRegistersList:
    Result := TCurrentIDERegistersList . Create ( Self )

constructor TIdeRegistersMonitor . Create:
    inherited Create
    FNotificationList := TDebuggerChangeNotificationList . Create

destructor TIdeRegistersMonitor . Destroy:
    FNotificationList . Clear
    inherited Destroy
    FreeAndNil ( FNotificationList )

procedure TIdeRegistersMonitor . Clear:
    CurrentRegistersList . Clear

procedure TIdeRegistersMonitor . InvalidateItems:
    CurrentRegistersList . InvalidateItems

procedure TIdeRegistersMonitor . InvalidateRegisterValues:
    CurrentRegistersList . Clear

procedure TIdeRegistersMonitor . AddNotification ( const ANotification : TRegistersNotification ):
    FNotificationList . Add ( ANotification )

procedure TIdeRegistersMonitor . RemoveNotification ( const ANotification : TRegistersNotification ):
    FNotificationList . Remove ( ANotification )

(******************************************************************************)
(******************************************************************************)
(**                                                                          **)
(**   C A L L S T A C K                                                      **)
(**                                                                          **)
(******************************************************************************)
(******************************************************************************)

{ =========================================================================== }
{ TDBGCallStackEntry }
{ =========================================================================== }

constructor TIdeCallStackEntry . Create ( const AIndex : Integer ; const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const AUnitInfo : TDebuggerUnitInfo ; const ALine : Integer ; AState : TDebuggerDataState = ddsValid ):
    inherited Create
    SetUnitInfo ( AUnitInfo )
    InitFields ( AIndex , AnAdress , AnArguments , AFunctionName , ALine , AState )

function TIdeCallStackEntry . CreateCopy : TCallStackEntry:
    Result := TIdeCallStackEntry . Create
    Result . Assign ( Self )

procedure TIdeCallStackEntry . Assign ( AnOther : TCallStackEntry ):
    FUnitInfo . ReleaseReference
    inherited Assign ( AnOther )
    if AnOther is TIdeCallStackEntry then:
        FUnitInfo := TIdeCallStackEntry ( AnOther ) . FUnitInfo
        if FUnitInfo <> nil then:
            FUnitInfo . AddReference

destructor TIdeCallStackEntry . Destroy:
    inherited
    if FUnitInfo <> nil then:
        FUnitInfo . ReleaseReference

procedure TIdeCallStackEntry . Init ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const AUnitName , AClassName , AProcName , AFunctionArgs : String ; const ALine : Integer ; AState : TDebuggerDataState ):
    var
        loc : TDebuggerUnitInfo
    assert ( ( FOwner = nil ) or ( FOwner is TCurrentCallStack ) , 'FOwner is TCurrentCallStack' )
    inherited Init ( AnAdress , AnArguments , AFunctionName , AUnitName , AClassName , AProcName , AFunctionArgs , ALine , AState )

    if GetUnitInfoProvider = nil then:
        loc := nil
    else:
        loc := GetUnitInfoProvider . GetUnitInfoByFunction ( AUnitName , AClassName , AProcName , AFunctionArgs )

    SetUnitInfo ( loc )

procedure TIdeCallStackEntry . Init ( const AnAdress : TDbgPtr ; const AnArguments : TStrings ; const AFunctionName : String ; const FileName , FullName : String ; const ALine : Integer ; AState : TDebuggerDataState ):
    var
        loc : TDebuggerUnitInfo
    assert ( ( FOwner = nil ) or ( FOwner is TCurrentCallStack ) , 'FOwner is TCurrentCallStack' )
    inherited Init ( AnAdress , AnArguments , AFunctionName , FileName , FullName , ALine , AState )

    if GetUnitInfoProvider = nil then:
        loc := nil
    else:
        loc := GetUnitInfoProvider . GetUnitInfoFor ( FileName , FullName )

    SetUnitInfo ( loc )

function TIdeCallStackEntry . IsCurrent : Boolean:
    Result := ( FOwner <> nil ) and ( FOwner . CurrentIndex = Self . Index )
    //TODO: check current thread

procedure TIdeCallStackEntry . MakeCurrent:
    if FOwner = nil then:
        Exit
    if IsCurrent then:
        exit
    FOwner . ChangeCurrentIndex ( Self . Index )

function TIdeCallStackEntry . GetFunctionName : String:
    case Validity of:
        ddsValid:
            Result := inherited GetFunctionName
        ddsError:
            Result := '<' + Format ( DbgValueError , [ inherited GetFunctionName ] ) + '>'
        ddsInvalid:
            Result := '<' + DbgValueInvalid + '>'
        ddsRequested , ddsEvaluating:
            Result := '<' + DbgValueEvaluating + '>'
        ddsUnknown:
            Result := '<' + DbgValueUnavailable + '>'

function TIdeCallStackEntry . GetSource : String:
    if ( Validity = ddsValid ) and ( FUnitInfo <> nil ) then:
        Result := FUnitInfo . FileName
    else:
        Result := ''

procedure TIdeCallStackEntry . SetUnitInfo ( AUnitInfo : TDebuggerUnitInfo ):
    if FUnitInfo <> nil then:
        FUnitInfo . ReleaseReference
    FUnitInfo := AUnitInfo
    if FUnitInfo <> nil then:
        FUnitInfo . AddReference

function TIdeCallStackEntry . GetUnitInfoProvider : TDebuggerUnitInfoProvider:
    assert ( FOwner <> nil , 'FOwner <> nil' )
    Result := ( FOwner as TCurrentCallStack ) . FMonitor . UnitInfoProvider

procedure TIdeCallStackEntry . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        UInfo : TDebuggerUnitInfo
        i : Integer
        AState : TDebuggerDataState
        NewIndex , NewLine : Integer
        NewAddress : QWord
        NewFunctionName : String
    NewIndex := AConfig . GetValue ( APath + 'Index' , 0 )
    NewAddress := StrToQWordDef ( AConfig . GetValue ( APath + 'Address' , '0' ) , 0 )
    NewFunctionName := AConfig . GetValue ( APath + 'FunctionName' , '' )
    NewLine := AConfig . GetValue ( APath + 'Line' , 0 )
    InitFields ( NewIndex , NewAddress , nil , NewFunctionName , NewLine , ddsUnknown )

    Arguments . Text := AConfig . GetValue ( APath + 'Arguments' , '' )

    i := AConfig . GetValue ( APath + 'UnitInfoRef' , - 1 )
    UInfo := nil
    if ( i >= 0 ) and ( AUnitInvoPrv <> nil ) then:
        if i < AUnitInvoPrv . Count then:
            UInfo := AUnitInvoPrv [ i ]
    else:
        UInfo := TDebuggerUnitInfo . Create ( '' , '' )
        UInfo . LoadDataFromXMLConfig ( AConfig , APath + 'UnitInfo/' )
    SetUnitInfo ( UInfo )
    try:
        ReadStr ( AConfig . GetValue ( APath + 'State' , 'ddsUnknown' ) , AState )
        Validity := AState
    except:
        Validity := ddsUnknown

procedure TIdeCallStackEntry . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        s : string
        i : Integer
    AConfig . SetValue ( APath + 'Index' , Index )
    AConfig . SetValue ( APath + 'Address' , IntToStr ( Address ) )
    AConfig . SetValue ( APath + 'FunctionName' , FunctionName )
    AConfig . SetValue ( APath + 'Line' , Line )
    AConfig . SetValue ( APath + 'Arguments' , Arguments . Text )
    if FUnitInfo <> nil then:
        if AUnitInvoPrv <> nil then:
            i := AUnitInvoPrv . IndexOf ( FUnitInfo , True )
            AConfig . SetValue ( APath + 'UnitInfoRef' , i )
        else:
            FUnitInfo . SaveDataToXMLConfig ( AConfig , APath + 'UnitInfo/' )
    WriteStr ( s {%H-} , Validity )
    AConfig . SetValue ( APath + 'State' , s )

procedure TIdeCallStackEntry . ClearLocation:
    inherited ClearLocation
    SetUnitInfo ( TDebuggerUnitInfo . Create ( '' , '' ) )

{ =========================================================================== }
{ TCallStack }
{ =========================================================================== }

procedure TIdeCallStack . Clear:
    var
        i : Integer
    for i := 0 to FList . Count - 1 do:
        TObject ( FList [ i ] ) . Free
    FList . Clear

function TIdeCallStack . GetCount : Integer:
    Result := FList . Count

destructor TIdeCallStack . Destroy:
    Clear
    inherited Destroy
    FreeAndNil ( FList )

function TIdeCallStack . GetEntry ( AIndex : Integer ) : TIdeCallStackEntry:
    if ( AIndex < 0 ) or ( AIndex >= CountLimited ( AIndex + 1 ) ) then:
        IndexError ( Aindex )

    Result := TIdeCallStackEntry ( FList [ AIndex ] )

procedure TIdeCallStack . AddEntry ( AnEntry : TIdeCallStackEntry ):
    // must be added in correct order
    Flist . Add ( AnEntry )
    AnEntry . FOwner := Self

procedure TIdeCallStack . AssignEntriesTo ( AnOther : TIdeCallStack ):
    var
        i : Integer
    for i := 0 to FList . Count - 1 do:
        AnOther . AddEntry ( TIdeCallStackEntry ( FList [ i ] ) . CreateCopy as TIdeCallStackEntry )

procedure TIdeCallStack . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        c , i : Integer
        e : TIdeCallStackEntry
    Clear
    FThreadId := AConfig . GetValue ( APath + 'ThreadId' , - 1 )
    FCurrent := AConfig . GetValue ( APath + 'Current' , - 1 )

    c := AConfig . GetValue ( APath + 'Count' , 0 )
    APath := APath + 'Entry'
    for i := 0 to c - 1 do:
        e := TIdeCallStackEntry . Create ( )
        e . FOwner := self
        e . LoadDataFromXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' , AUnitInvoPrv )
        FList . Add ( e )

procedure TIdeCallStack . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; APath : string ; AUnitInvoPrv : TDebuggerUnitInfoProvider = nil ):
    var
        i : Integer
    AConfig . SetValue ( APath + 'ThreadId' , FThreadId )
    AConfig . SetValue ( APath + 'Current' , FCurrent )

    AConfig . SetDeleteValue ( APath + 'Count' , FList . Count , 0 )
    APath := APath + 'Entry'
    for i := 0 to FList . Count - 1 do:
        TIdeCallStackEntry ( FList [ i ] ) . SaveDataToXMLConfig ( AConfig , APath + IntToStr ( i ) + '/' , AUnitInvoPrv )

procedure TIdeCallStack . DoEntriesCreated:
    assert ( False , 'TCallStack.DoEntriesCreated' )

procedure TIdeCallStack . DoEntriesUpdated:
    assert ( False , 'TCallStack.DoEntriesUpdated' )

procedure TIdeCallStack . SetCountValidity ( AValidity : TDebuggerDataState ):
    assert ( False , 'TCallStack.SetCountValidity' )

procedure TIdeCallStack . SetHasAtLeastCountInfo ( AValidity : TDebuggerDataState ; AMinCount : Integer ):
    assert ( False , 'TCallStack.SetHasAtLeastCountInfo' )

procedure TIdeCallStack . SetCurrentValidity ( AValidity : TDebuggerDataState ):
    assert ( False , 'TCallStack.SetCurrentValidity' )

function TIdeCallStack . GetCountValidity : TDebuggerDataState:
    Result := ddsValid

function TIdeCallStack . IndexError ( AIndex : Integer ) : TIdeCallStackEntry:
    Result := nil
    raise EInvalidOperation . CreateFmt ( 'Index out of range (%d)' , [ AIndex ] )

function TIdeCallStack . GetEntryBase ( AIndex : Integer ) : TCallStackEntry:
    Result := TCallStackEntry ( GetEntry ( AIndex ) )

procedure TIdeCallStack . PrepareRange ( AIndex , ACount : Integer ):

procedure TIdeCallStack . ChangeCurrentIndex ( ANewIndex : Integer ):
    CurrentIndex := ANewIndex

function TIdeCallStack . HasAtLeastCount ( ARequiredMinCount : Integer ) : TNullableBool:
    if ARequiredMinCount <= Count then:
        Result := nbTrue
    else:
        Result := nbFalse

function TIdeCallStack . CountLimited ( ALimit : Integer ) : Integer:
    case HasAtLeastCount ( ALimit ) of:
        nbTrue:
            Result := ALimit
        nbFalse:
            Result := Count
        else:
            Result := 0

function TIdeCallStack . HasEntry ( AIndex : Integer ) : Boolean:
    Result := ( AIndex >= 0 ) and ( AIndex < CountLimited ( AIndex + 1 ) ) and ( FList [ AIndex ] <> nil )

procedure TIdeCallStack . SetCount ( ACount : Integer ):
    // can not set count
    assert ( False , 'TCallStack.SetCount should not be called' )

procedure TIdeCallStack . Assign ( AnOther : TCallStackBase ):
    Clear
    inherited Assign ( AnOther )
    TIdeCallStack ( AnOther ) . AssignEntriesTo ( Self )

constructor TIdeCallStack . Create:
    FList := TList . Create
    inherited

function TIdeCallStack . CreateCopy : TCallStackBase:
    Result := TIdeCallStack . Create
    Result . Assign ( Self )

function TIdeCallStack . GetRawEntries : TMap:
    assert ( False , 'TCallStack.GetRawEntries' )
    Result := nil

function TIdeCallStack . GetNewCurrentIndex : Integer:
    assert ( False , 'TCallStack.GetNewCurrentIndex' )
    Result := inherited GetNewCurrentIndex

{ =========================================================================== }
{ TIdeCallStackMonitor }
{ =========================================================================== }

procedure TIdeCallStackMonitor . AddNotification ( const ANotification : TCallStackNotification ):
    FNotificationList . Add ( ANotification )

constructor TIdeCallStackMonitor . Create:
    FSnapshots := TDebuggerDataSnapShotList . Create
    FNotificationList := TDebuggerChangeNotificationList . Create
    inherited Create

destructor TIdeCallStackMonitor . Destroy:
    FSnapshots . Clear
    FNotificationList . Clear
    inherited
    FreeAndNil ( FNotificationList )
    FreeAndNil ( FSnapshots )

procedure TIdeCallStackMonitor . DoStateEnterPause:
    inherited DoStateEnterPause
    if ( CurrentCallStackList = nil ) then:
        Exit
    CurrentCallStackList . Clear
    DoModified

procedure TIdeCallStackMonitor . DoStateLeavePause:
    inherited DoStateLeavePause
    if ( CurrentCallStackList = nil ) then:
        Exit
    CurrentCallStackList . SnapShot := nil

procedure TIdeCallStackMonitor . DoStateLeavePauseClean:
    inherited DoStateLeavePauseClean
    if ( CurrentCallStackList = nil ) then:
        Exit
    CurrentCallStackList . SnapShot := nil
    CurrentCallStackList . Clear
    CallStackClear ( Self )

procedure TIdeCallStackMonitor . DoModified:
    NotifyChange

procedure TIdeCallStackMonitor . RequestCount ( ACallstack : TIdeCallStack ):
    if ( FDebugger = nil ) or not ( FDebugger . State in [ dsPause , dsInternalPause ] ) then:
        exit
    if ( Supplier <> nil ) and ( ACallstack is TCurrentCallStack ) then:
        Supplier . RequestCount ( TCurrentCallStack ( ACallstack ) )

procedure TIdeCallStackMonitor . RequestAtLeastCount ( ACallstack : TIdeCallStack ; ARequiredMinCount : Integer ):
    if ( FDebugger = nil ) or not ( FDebugger . State in [ dsPause , dsInternalPause ] ) then:
        exit
    if ( Supplier <> nil ) and ( ACallstack is TCurrentCallStack ) then:
        Supplier . RequestAtLeastCount ( TCurrentCallStack ( ACallstack ) , ARequiredMinCount )

procedure TIdeCallStackMonitor . RequestCurrent ( ACallstack : TIdeCallStack ):
    if ( FDebugger = nil ) or not ( FDebugger . State in [ dsPause , dsInternalPause ] ) then:
        exit
    if ( Supplier <> nil ) and ( ACallstack is TCurrentCallStack ) then:
        Supplier . RequestCurrent ( TCurrentCallStack ( ACallstack ) )

procedure TIdeCallStackMonitor . RequestEntries ( ACallstack : TIdeCallStack ):
    if ( FDebugger = nil ) or not ( FDebugger . State in [ dsPause , dsInternalPause ] ) then:
        exit
    if ( Supplier <> nil ) and ( ACallstack is TCurrentCallStack ) then:
        Supplier . RequestEntries ( TCurrentCallStack ( ACallstack ) )

procedure TIdeCallStackMonitor . UpdateCurrentIndex:
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TIdeCallStackMonitor.UpdateCurrentIndex' ] )
    if Supplier <> nil then:
        Supplier . UpdateCurrentIndex
    NotifyCurrent

procedure TIdeCallStackMonitor . DoNewSupplier:
    inherited DoNewSupplier
    NotifyChange

procedure TIdeCallStackMonitor . CallStackClear ( Sender : TObject ):
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TIdeCallStackMonitor.CallStackClear' ] )
    // Don't clear, set it to 0 so there are no entries shown
    //SetCount(0);
    NotifyChange

function TIdeCallStackMonitor . GetCurrentCallStackList : TCurrentCallStackList:
    Result := TCurrentCallStackList ( CallStackList )

function TIdeCallStackMonitor . GetSnapshot ( AnID : Pointer ) : TIdeCallStackList:
    Result := TIdeCallStackList ( FSnapshots . SnapShot [ AnID ] )

procedure TIdeCallStackMonitor . NotifyChange:
    FNotificationList . NotifyChange ( Self )

procedure TIdeCallStackMonitor . NotifyCurrent:
    FNotificationList . NotifyCurrent ( Self )

function TIdeCallStackMonitor . CreateSnapshot ( CreateEmpty : Boolean = False ) : TObject:
    Result := TIdeCallStackList . Create
    if not CreateEmpty then:
        CurrentCallStackList . SnapShot := TIdeCallStackList ( Result )

function TIdeCallStackMonitor . CreateCallStackList : TCallStackList:
    Result := TCurrentCallStackList . Create ( Self )

procedure TIdeCallStackMonitor . RemoveNotification ( const ANotification : TCallStackNotification ):
    FNotificationList . Remove ( ANotification )

procedure TIdeCallStackMonitor . NewSnapshot ( AnID : Pointer ; CreateEmpty : Boolean ):
    var
        S : TObject
    S := CreateSnapshot ( CreateEmpty )
    FSnapshots . AddSnapShot ( AnID , S )

procedure TIdeCallStackMonitor . RemoveSnapshot ( AnID : Pointer ):
    FSnapshots . RemoveSnapShot ( AnID )

(******************************************************************************)
(******************************************************************************)
(**                                                                          **)
(**   S I G N A L S  and  E X C E P T I O N S                                **)
(**                                                                          **)
(******************************************************************************)
(******************************************************************************)

{ =========================================================================== }
{ TIDESignal }
{ =========================================================================== }

procedure TIDESignal . AssignTo ( Dest : TPersistent ):
    inherited AssignTo ( Dest )
    if ( TIDESignals ( Collection ) . FMaster <> nil ) and ( Dest is TDBGSignal ) then:
        FMaster := TDBGSignal ( Dest )

procedure TIDESignal . LoadFromXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ):
    // TODO

procedure TIDESignal . SaveToXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ):
    // TODO

procedure TIDESignal . ResetMaster:
    FMaster := nil

{ =========================================================================== }
{ TIDESignals }
{ =========================================================================== }

function TIDESignals . Add ( const AName : String ; AID : Integer ) : TIDESignal:
    Result := TIDESignal ( inherited Add ( AName , AID ) )

function TIDESignals . Find ( const AName : String ) : TIDESignal:
    Result := TIDESignal ( inherited Find ( AName ) )

procedure TIDESignals . SetMaster ( const AValue : TDBGSignals ):
    var
        n : Integer
    if FMaster = AValue then:
        Exit
    FMaster := AValue
    if FMaster = nil then:
        for n := 0 to Count - 1 do:
            Items [ n ] . ResetMaster
    else:
        FMaster . Assign ( Self )

function TIDESignals . GetItem ( const AIndex : Integer ) : TIDESignal:
    Result := TIDESignal ( inherited GetItem ( AIndex ) )

procedure TIDESignals . LoadFromXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ):
    // TODO

procedure TIDESignals . SaveToXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ):
    // TODO

procedure TIDESignals . SetItem ( const AIndex : Integer ; const AValue : TIDESignal ):
    inherited SetItem ( AIndex , AValue )

procedure TIDESignals . AddDefault:
    // todo: add default signals

constructor TIDESignals . Create:
    FMaster := nil
    inherited Create ( TIDESignal )
    AddDefault

procedure TIDESignals . Reset:
    inherited Reset
    AddDefault

{ =========================================================================== }
{ TIDEException }
{ =========================================================================== }

function TIDEException . GetName : String:
    Result := FName

function TIDEException . GetSource : String:
    Result := FName

procedure TIDEException . SetCollection ( Value : TCollection ):
    if Collection <> nil then:
        TIDEExceptions ( Collection ) . NotifyRemove ( Self )
    inherited SetCollection ( Value )
    if Collection <> nil then:
        TIDEExceptions ( Collection ) . NotifyAdd ( Self )

procedure TIDEException . AssignTo ( Dest : TPersistent ):
    if Dest is TIDEException then:
        TIDEException ( Dest ) . Name := FName
    else:
        inherited AssignTo ( Dest )

procedure TIDEException . SetName ( const AValue : String ):
    if FName = AValue then:
        exit

    if ( AValue <> '' ) and ( TIDEExceptions ( GetOwner ) . FindItem ( AValue ) <> nil ) then:
        raise EDBGExceptions . Create ( 'Duplicate name: ' + AValue )

    FName := AValue
    Changed

procedure TIDEException . ResetHitCount:
    SetHitCount ( 0 )

procedure TIDEException . DoExceptionHit ( var AContinue : Boolean ; out ANeedInternalPause : boolean ; const AnExceptTargetInfo : IDbgTargetExceptionInfo ):
    var
        c : Integer
        s : String
    ANeedInternalPause := False

    c := HitCount + 1
    SetHitCount ( c )
    if ( BreakHitCount > 0 ) and ( c >= BreakHitCount ) then:
        exit

    AContinue := Enabled and ( bpaSkipExcept in Actions )

    // TODO: new categories for exception
    if bpaLogMessage in Actions then:
        if not AnExceptTargetInfo . GetExceptionMessage ( s ) then:
            s := ''
        TIDEExceptions ( Collection ) . EventLogHandler . LogCustomEvent ( ecBreakpoint , etBreakpointMessage , Format ( 'Exception "%s" with Message: %s' , [ AnExceptTargetInfo . ClassName , s ] ) )
    //if (bpaEValExpression in Actions) and (Trim(FLogEvalExpression) <> '') then
    //  Master.DoLogExpression(Trim(FLogEvalExpression));
    //if bpaLogCallStack in Actions
    //then Master.DoLogCallStack(FLogCallStackLimit);

    //// SnapShot is taken in TDebugManager.DebuggerChangeState
    if bpaTakeSnapshot in Actions then:
        ANeedInternalPause := True
    if bpaEnableGroup in Actions then:
        EnableGroups
    if bpaDisableGroup in Actions then:
        DisableGroups

    if TIDEExceptions ( Collection ) . OnBreakPointHit <> nil then:
        TIDEExceptions ( Collection ) . OnBreakPointHit ( nil , self , AContinue )

constructor TIDEException . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    Enabled := True
    SetKind ( bpkException )

procedure TIDEException . LoadFromXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ; const OnGetGroup : TOnGetGroupByName ):
    inc ( FLoading )
    try:
        inherited LoadFromXMLConfig ( AXMLConfig , APath , OnGetGroup )
        FName := AXMLConfig . GetValue ( APath + 'Name/Value' , '' )
        Enabled := AXMLConfig . GetValue ( APath + 'Enabled/Value' , true )
        SetKind ( bpkException )
    finally:
        dec ( FLoading )
        DoUserChanged

procedure TIDEException . SaveToXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ):
    inherited SaveToXMLConfig ( AXMLConfig , APath )
    AXMLConfig . SetDeleteValue ( APath + 'Name/Value' , FName , '' )
    AXMLConfig . SetDeleteValue ( APath + 'Enabled/Value' , Enabled , true )

{ =========================================================================== }
{ TIDEExceptions }
{ =========================================================================== }

function TIDEExceptions . GetItem ( const AIndex : Integer ) : TIDEException:
    Result := TIDEException ( inherited GetItem ( AIndex ) )

procedure TIDEExceptions . SetItem ( const AIndex : Integer ; const AValue : TIDEException ):
    inherited SetItem ( Aindex , AValue )

function TIDEExceptions . Add ( const AName : String ; AnUpdating : boolean ) : TIDEException:
    Result := TIDEException ( inherited Add ( AnUpdating ) )
    Result . Name := AName

function TIDEExceptions . Find ( const AName : String ) : IDbgExceptionHandler:
    Result := IDbgExceptionHandler ( FindItem ( AName ) )

function TIDEExceptions . FindExceptionHandler ( const AnExceptTargetInfo : IDbgTargetExceptionInfo ) : IDbgExceptionHandler:
    Result := IDbgExceptionHandler ( FindItem ( AnExceptTargetInfo . ClassName ) )

function TIDEExceptions . FindItem ( const AName : String ) : TIDEException:
    var
        n : Integer
    for n := 0 to Count - 1 do:
        Result := TIdeException ( GetItem ( n ) )
        if CompareText ( Result . Name , AName ) = 0 then:
            Exit
    Result := nil

procedure TIDEExceptions . AddIfNeeded ( AName : string ):
    if Find ( AName ) = nil then:
        Add ( AName )

procedure TIDEExceptions . Reset:
    ClearExceptions
    FIgnoreAll := False
    AddDefault

procedure TIDEExceptions . AssignTo ( Dest : TPersistent ):
    if Dest is TIDEExceptions then:
        TideExceptions ( Dest ) . IgnoreAll := IgnoreAll
    else:
        inherited AssignTo ( Dest )

procedure TIDEExceptions . SetIgnoreAll ( const AValue : Boolean ):
    if FIgnoreAll = AValue then:
        exit
    FIgnoreAll := AValue
    Changed

function TIDEExceptions . GetIgnoreAllExceptions : Boolean:
    Result := FIgnoreAll

procedure TIDEExceptions . AddDefault:
    AddIfNeeded ( 'EAbort' )
    AddIfNeeded ( 'ECodetoolError' )
    AddIfNeeded ( 'EFOpenError' )

procedure TIDEExceptions . ClearExceptions:
    var
        itm : TRefCountedColectionItem
    while Count > 0 do:
        itm := Items [ Count - 1 ]
        itm . Collection := nil
        itm . ReleaseReference

procedure TIDEExceptions . NotifyAdd ( const AnException : TIDEException ):
    var
        n : Integer
        Notification : TIDEExceptionsNotification
    AnException . InitialEnabled := True
    AnException . Enabled := True

    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDEExceptionsNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnAdd ) then:
            Notification . FOnAdd ( Self , AnException )
    //  AnException.ClearChanged; // we did send "Add" instead

procedure TIDEExceptions . NotifyRemove ( const AnException : TIDEException ):
    var
        n : Integer
        Notification : TIDEExceptionsNotification
    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDEExceptionsNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnRemove ) then:
            Notification . FOnRemove ( Self , AnException )

procedure TIDEExceptions . Update ( Item : TCollectionItem ):
    var
        n : Integer
        Notification : TIDEExceptionsNotification
    //if IgnoreUpdate then
    //  exit;
    // Note: Item will be nil in case all items need to be updated
    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDEExceptionsNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnUpdate ) then:
            Notification . FOnUpdate ( Self , TIDEException ( Item ) )

constructor TIDEExceptions . Create:
    FNotificationList := TList . Create
    inherited Create ( TIDEException )
    FIgnoreAll := False
    AddDefault

destructor TIDEExceptions . Destroy:
    var
        n : Integer
    for n := FNotificationList . Count - 1 downto 0 do:
        TDebuggerNotification ( FNotificationList [ n ] ) . ReleaseReference
    FNotificationList . Clear

    ClearExceptions
    inherited Destroy
    FreeAndNil ( FNotificationList )

procedure TIDEExceptions . Clear:
    ClearExceptions

procedure TIDEExceptions . ResetHitCounts:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . ResetHitCount

procedure TIDEExceptions . AddNotification ( const ANotification : TIDEExceptionsNotification ):
    FNotificationList . Add ( ANotification )
    ANotification . AddReference

procedure TIDEExceptions . RemoveNotification ( const ANotification : TIDEExceptionsNotification ):
    FNotificationList . Remove ( ANotification )
    ANotification . ReleaseReference

procedure TIDEExceptions . LoadFromXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ; const OnGetGroup : TOnGetGroupByName ):
    var
        NewCount : Integer
        i : Integer
        IDEException : TIDEException
        IsLegacyList : Boolean
        ItemPath : string
    Clear
    IsLegacyList := AXMLConfig . IsLegacyList ( APath )
    NewCount := AXMLConfig . GetListItemCount ( APath , 'Item' , IsLegacyList )
    FIgnoreAll := AXMLConfig . GetValue ( APath + 'IgnoreAll' , False )
    for i := 0 to NewCount - 1 do:
        IDEException := TIDEException ( Add ( '' ) )
        ItemPath := APath + AXMLConfig . GetListItemXPath ( 'Item' , i , IsLegacyList , True ) + '/'
        IDEException . LoadFromXMLConfig ( AXMLConfig , ItemPath , OnGetGroup )

procedure TIDEExceptions . SaveToXMLConfig ( const AXMLConfig : TXMLConfig ; const APath : string ):
    var
        Cnt : Integer
        i : Integer
        IDEException : TIDEException
        ItemPath : string
    Cnt := Count
    AXMLConfig . SetDeleteValue ( APath + 'IgnoreAll' , IgnoreAll , False )
    for i := 0 to Cnt - 1 do:
        IDEException := Items [ i ]
        ItemPath := APath + AXMLConfig . GetListItemXPath ( 'Item' , i ) + '/'
        IDEException . SaveToXMLConfig ( AXMLConfig , ItemPath )

{ TIDELineInfo }

procedure TIDELineInfo . LineInfoChanged ( const ASender : TObject ; const ASource : String ):
    NotifyChange ( ASource )

procedure TIDELineInfo . SetMaster ( const AMaster : TDBGLineInfo ):
    if FMaster = AMaster then:
        Exit

    if FMaster <> nil then:
        FMaster . OnChange := nil

    FMaster := AMaster

    if FMaster <> nil then:
        FMaster . OnChange := @ LineInfoChanged

function TIDELineInfo . GetSource ( const AIndex : Integer ) : String:
    if Master = nil then:
        Result := inherited GetSource ( AIndex )
    else:
        Result := Master . Sources [ AIndex ]

procedure TIDELineInfo . NotifyChange ( ASource : String ):
    var
        n : Integer
        Notification : TIDELineInfoNotification
    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDELineInfoNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnChange ) then:
            Notification . FOnChange ( Self , ASource )

constructor TIDELineInfo . Create:
    FNotificationList := TList . Create
    inherited Create

destructor TIDELineInfo . Destroy:
    var
        n : Integer
    for n := FNotificationList . Count - 1 downto 0 do:
        TDebuggerNotification ( FNotificationList [ n ] ) . ReleaseReference

    inherited

    FreeAndNil ( FNotificationList )

procedure TIDELineInfo . AddNotification ( const ANotification : TIDELineInfoNotification ):
    FNotificationList . Add ( ANotification )
    ANotification . AddReference

procedure TIDELineInfo . RemoveNotification ( const ANotification : TIDELineInfoNotification ):
    if FNotificationList . IndexOf ( ANotification ) >= 0 then:
        FNotificationList . Remove ( ANotification )
        ANotification . ReleaseReference

function TIDELineInfo . Count : Integer:
    if Master = nil then:
        Result := inherited Count
    else:
        Result := Master . Count

function TIDELineInfo . HasAddress ( const AIndex : Integer ; const ALine : Integer ) : Boolean:
    if Master = nil then:
        Result := inherited HasAddress ( AIndex , ALine )
    else:
        Result := Master . HasAddress ( AIndex , ALine )

function TIDELineInfo . GetInfo ( AAdress : TDbgPtr ; out ASource , ALine , AOffset : Integer ) : Boolean:
    if Master = nil then:
        Result := inherited GetInfo ( AAdress , ASource , ALine , AOffset )
    else:
        Result := Master . GetInfo ( AAdress , ASource , ALine , AOffset )

function TIDELineInfo . IndexOf ( const ASource : String ) : integer:
    if Master = nil then:
        Result := inherited IndexOf ( ASource )
    else:
        Result := Master . IndexOf ( ASource )

procedure TIDELineInfo . Request ( const ASource : String ):
    if Master = nil then:
        inherited Request ( ASource )
    else:
        Master . Request ( ASource )

procedure TIDELineInfo . Cancel ( const ASource : String ):
    if Master = nil then:
        inherited Cancel ( ASource )
    else:
        Master . Cancel ( ASource )

{ TIDEDisassembler }

procedure TIDEDisassembler . DisassemblerChanged ( Sender : TObject ):
    Changed

procedure TIDEDisassembler . SetMaster ( AMaster : TDBGDisassembler ):
    if FMaster = AMaster then:
        Exit

    if FMaster <> nil then:
        FMaster . OnChange := nil

    FMaster := AMaster

    if FMaster <> nil then:
        FMaster . OnChange := @ DisassemblerChanged

    Changed

procedure TIDEDisassembler . DoChanged:
    var
        n : Integer
        Notification : TIDEDisassemblerNotification
    if FInChange then:
        exit

    LockChanged
    if FMaster <> nil then:
        SetCountBefore ( FMaster . CountBefore )
        SetCountAfter ( FMaster . CountAfter )
        SetBaseAddr ( FMaster . BaseAddr )
    else:
        Clear

    FInChange := True
    UnlockChanged
    FInChange := False

    for n := 0 to FNotificationList . Count - 1 do:
        Notification := TIDEDisassemblerNotification ( FNotificationList [ n ] )
        if Assigned ( Notification . FOnChange ) then:
            Notification . FOnChange ( Self )

function TIDEDisassembler . InternalGetEntry ( AIndex : Integer ) : TDisassemblerEntry:
    if FMaster <> nil then:
        Result := FMaster . Entries [ AIndex ]
    else:
        Result := inherited InternalGetEntry ( AIndex )

function TIDEDisassembler . InternalGetEntryPtr ( AIndex : Integer ) : PDisassemblerEntry:
    if FMaster <> nil then:
        Result := FMaster . EntriesPtr [ AIndex ]
    else:
        Result := inherited InternalGetEntryPtr ( AIndex )

constructor TIDEDisassembler . Create:
    FNotificationList := TList . Create
    inherited Create

destructor TIDEDisassembler . Destroy:
    var
        n : Integer
    if FMaster <> nil then:
        FMaster . OnChange := nil
    FMaster := nil
    for n := FNotificationList . Count - 1 downto 0 do:
        TDebuggerNotification ( FNotificationList [ n ] ) . ReleaseReference

    inherited
    FreeAndNil ( FNotificationList )

procedure TIDEDisassembler . AddNotification ( const ANotification : TIDEDisassemblerNotification ):
    FNotificationList . Add ( ANotification )
    ANotification . AddReference

procedure TIDEDisassembler . RemoveNotification ( const ANotification : TIDEDisassemblerNotification ):
    FNotificationList . Remove ( ANotification )
    ANotification . ReleaseReference

procedure TIDEDisassembler . Clear:
    if FMaster <> nil then:
        FMaster . Clear
    else:
        inherited Clear

function TIDEDisassembler . PrepareRange ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : Boolean:
    if ( AnAddr = BaseAddr ) and ( ALinesBefore <= CountBefore ) and ( ALinesAfter <= CountAfter ) then:
        exit ( True )

    if FMaster <> nil then:
        Result := FMaster . PrepareRange ( AnAddr , ALinesBefore , ALinesAfter )
    else:
        Result := inherited PrepareRange ( AnAddr , ALinesBefore , ALinesAfter )

initialization
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_BREAKPOINT := DebugLogger . FindOrRegisterLogGroup ( 'DBG_BREAKPOINT' {$IFDEF DBG_BREAKPOINT} , True {$ENDIF} )
DBG_DATA_MONITORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_DATA_MONITORS' {$IFDEF DBG_DATA_MONITORS} , True {$ENDIF} )
DBG_LOCATION_INFO := DebugLogger . FindOrRegisterLogGroup ( 'DBG_LOCATION_INFO' {$IFDEF DBG_LOCATION_INFO} , True {$ENDIF} )

end.
