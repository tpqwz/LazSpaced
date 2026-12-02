{ If you want to extend the package only access this unit.
}
unit ProjectGroupIntf

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
uses Classes , SysUtils , LazFileUtils , LazFileCache , LazMethodList , LazLoggerBase , PackageIntf , ProjectIntf , IDEExternToolIntf

type
    // nested group
    // build/run file, parameters stored IDE directives
    TPGTargetType = ( ttUnknown , ttProject , ttPackage , ttProjectGroup , ttPascalFile , ttExternalTool )
    TPGTargetTypes = set of TPGTargetType

    TPGTargetAction = ( taOpen , taSettings , taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere , taRun , taInstall , taUninstall )
    TPGTargetActions = set of TPGTargetAction

    TPGActionResult = ( arNotAllowed , arOK , arFailed )
    TPGActionResults = set of TPGActionResult

    TProjectGroup = class
    TPGCompileTarget = class

    { TPGBuildMode }

    TPGBuildMode = class:
        private
        FCompile : boolean
        FIdentifier : string
        FTarget : TPGCompileTarget
        procedure SetCompile ( AValue : boolean )
        public
        constructor Create ( aTarget : TPGCompileTarget ; const anIdentifier : string ; aCompile : boolean )
        property Target : TPGCompileTarget read FTarget
        property Identifier : string read FIdentifier
        property Compile : boolean read FCompile write SetCompile

    { TPGDependency }

    TPGDependency = class:
        private
        FPackageName : string
        FTarget : TPGCompileTarget
        public
        constructor Create ( aTarget : TPGCompileTarget ; const aPkgName : string )
        property Target : TPGCompileTarget read FTarget
        property PackageName : string read FPackageName

    { TPGCompileTarget - a node in the tree, see TPGTargetType }

    TPGCompileTarget = class:
        private
        FActive : Boolean
        FFilename : string
        FTargetType : TPGTargetType
        FMissing : boolean
        protected
        FParent : TPGCompileTarget
        FProjectGroup : TProjectGroup
        function CallRunLazbuildHandlers ( Tool : TAbstractExternalTool ) : boolean; virtual;
        // By default, return all allowed actions for target type.
        function GetAllowedActions : TPGTargetActions; virtual;
        function GetBuildModeCount : integer; virtual; abstract;
        function GetBuildModes ( Index : integer ) : TPGBuildMode; virtual; abstract;
        function GetFileCount : integer; virtual; abstract;
        function GetFiles ( Index : integer ) : string; virtual; abstract;
        function GetRequiredPackageCount : integer; virtual; abstract;
        function GetRequiredPackages ( Index : integer ) : TPGDependency; virtual; abstract;
        function Perform ( AAction : TPGTargetAction ) : TPGActionResult
        function PerformAction ( AAction : TPGTargetAction ) : TPGActionResult; virtual; abstract;
        procedure SetFilename ( const AValue : string ); virtual;
        procedure SetMissing ( const AValue : boolean ); virtual;
        procedure SetTargetType ( AValue : TPGTargetType ); virtual;
        procedure DoDeactivateChildren
        procedure ActiveChanged ( Sender : TPGCompileTarget ); virtual; abstract;
        procedure DoActivate ( DeactivateChildren : boolean )
        procedure DoDeActivate ( DeactivateParents : boolean )
        public
        constructor Create ( aParent : TPGCompileTarget )
        procedure Activate
        procedure DeActivate
        function GetOwnerProjectGroup : TProjectGroup
        function GetRootProjectGroup : TProjectGroup
        function GetNext ( SkipChildren : boolean ) : TPGCompileTarget
        function IndexOfBuildMode ( aName : string ) : integer
        function FindBuildMode ( aName : string ) : TPGBuildMode
        function PerformBuildModeAction ( AAction : TPGTargetAction ; aModeIdentifier : string ) : TPGActionResult; virtual; abstract;
        procedure Modified; virtual; abstract;
        property Parent : TPGCompileTarget read FParent
        property Filename : string read FFilename write SetFilename
        // Absolute, not relative.
        property Missing : boolean read FMissing write SetMissing
        property TargetType : TPGTargetType read FTargetType write SetTargetType
        property Active : Boolean Read FActive
        function GetIndex : Integer
        // Currently allowed actions.
        property AllowedActions : TPGTargetActions Read GetAllowedActions
        //
        property ProjectGroup : TProjectGroup read FProjectGroup
        // only set if TargetType=ttProjectGroup
        property BuildModes [ Index : integer ] : TPGBuildMode read GetBuildModes
        property BuildModeCount : integer read GetBuildModeCount
        property Files [ Index : integer ] : string read GetFiles
        property FileCount : integer read GetFileCount
        property RequiredPackages [ Index : integer ] : TPGDependency read GetRequiredPackages
        property RequiredPackageCount : integer read GetRequiredPackageCount

    TProjectGroupHandler = ( pghDestroy )

    { TProjectGroup }

    TProjectGroup = class ( TPersistent ):
        private
        FHandlers : array [ TProjectGroupHandler ] of TMethodList
        FChangeStamp : int64
        FFileName : String
        FLastSavedChangeStamp : int64
        procedure SetModified ( AValue : Boolean )
        protected
        FSelfTarget : TPGCompileTarget
        FParent : TProjectGroup
        function CallRunLazbuildHandlers ( Target : TPGCompileTarget ; Tool : TAbstractExternalTool ) : boolean; virtual;
        procedure SetFileName ( AValue : String ); virtual;
        function GetModified : Boolean; virtual;
        function GetTargetCount : Integer; virtual; abstract;
        function GetTarget ( Index : Integer ) : TPGCompileTarget; virtual; abstract;
        procedure DoCallNotifyHandler ( HandlerType : TProjectGroupHandler ; Sender : TObject ); overload;
        procedure AddHandler ( HandlerType : TProjectGroupHandler ; const AMethod : TMethod ; AsLast : boolean = false )
        procedure RemoveHandler ( HandlerType : TProjectGroupHandler ; const AMethod : TMethod )
        function GetActiveTarget : TPGCompileTarget; virtual; abstract;
        procedure SetActiveTarget ( AValue : TPGCompileTarget ); virtual; abstract;
        public
        destructor Destroy; override;
        function GetRootGroup : TProjectGroup
        property FileName : String Read FFileName Write SetFileName
        // absolute
        property SelfTarget : TPGCompileTarget read FSelfTarget
        // this group as target
        property Parent : TProjectGroup read FParent
        // actions
        function Perform ( Index : Integer ; AAction : TPGTargetAction ) : TPGActionResult
        function Perform ( Const AFileName : String ; AAction : TPGTargetAction ) : TPGActionResult
        function Perform ( Target : TPGCompileTarget ; AAction : TPGTargetAction ) : TPGActionResult; virtual;
        function ActionAllowsFrom ( Index : Integer ; AAction : TPGTargetAction ) : Boolean; virtual;
        // targets
        function PerformFrom ( AIndex : Integer ; AAction : TPGTargetAction ) : TPGActionResult; virtual;
        function IndexOfTarget ( Const Target : TPGCompileTarget ) : Integer; overload; virtual; abstract;
        function IndexOfTarget ( Const AFilename : String ) : Integer; overload; virtual;
        function AddTarget ( Const AFileName : String ) : TPGCompileTarget; virtual; abstract;
        function InsertTarget ( Const Target : TPGCompileTarget ; Index : Integer ) : Integer; virtual; abstract;
        procedure ExchangeTargets ( ASource , ATarget : Integer ); virtual; abstract;
        procedure RemoveTarget ( Index : Integer ); virtual; abstract;
        procedure RemoveTarget ( Const AFileName : String )
        procedure RemoveTarget ( Target : TPGCompileTarget )
        property Targets [ Index : Integer ] : TPGCompileTarget Read GetTarget
        property TargetCount : Integer Read GetTargetCount
        property ActiveTarget : TPGCompileTarget Read GetActiveTarget Write SetActiveTarget
        // true if something changed
        function UpdateMissing : boolean; virtual; abstract;
        public
        // modified
        procedure IncreaseChangeStamp
        property Modified : Boolean Read GetModified write SetModified
        property ChangeStamp : int64 read FChangeStamp
        public
        // handlers
        procedure RemoveAllHandlersOfObject ( AnObject : TObject )
        procedure AddHandlerOnDestroy ( const OnDestroy : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnDestroy ( const OnDestroy : TNotifyEvent )

    // Remove non-existing targets from group automatically while loading
    // Mark non-existing as Missing.
    // Stop with error on non-existing.
    // load all sub nodes
    // do not show Project Group editor.
    // when showing editor, bring it to front
    TProjectGroupLoadOption = ( pgloRemoveInvalid , pgloSkipInvalid , pgloErrorInvalid , pgloLoadRecursively , pgloSkipDialog , pgloBringToFront )
    TProjectGroupLoadOptions = set of TProjectGroupLoadOption

    // called before running lazbuild
    TPGManagerHandler = ( pgmhRunLazbuild )
    TPGManagerHandlers = set of TPGManagerHandler

    TPGMRunLazbuildEvent = function ( Target : TPGCompileTarget ; Tool : TAbstractExternalTool ) : boolean of object
    // false = abort

    { TProjectGroupManager }

    TProjectGroupManager = Class ( TPersistent ):
        private
        FHandlers : array [ TPGManagerHandler ] of TMethodList
        protected
        function CallRunLazbuildHandlers ( Target : TPGCompileTarget ; Tool : TAbstractExternalTool ) : boolean; virtual;
        function GetCurrentProjectGroup : TProjectGroup; virtual; abstract;
        public
        constructor Create
        destructor Destroy; override;
        function NewProjectGroup ( AddActiveProject : boolean ; BringToFront : boolean = true ) : boolean; virtual; abstract;
        function LoadProjectGroup ( AFileName : string ; AOptions : TProjectGroupLoadOptions ) : boolean; virtual; abstract;
        function SaveProjectGroup : boolean; virtual; abstract;
        function GetSrcPaths : string; virtual; abstract;
        function CanUndo : boolean; virtual; abstract;
        function CanRedo : boolean; virtual; abstract;
        procedure Undo; virtual; abstract;
        procedure Redo; virtual; abstract;
        property CurrentProjectGroup : TProjectGroup Read GetCurrentProjectGroup
        // Always top-level.
        public
        // handlers
        procedure RemoveAllHandlersOfObject ( AnObject : TObject )
        procedure AddHandlerOnRunLazbuild ( const OnRunLazbuild : TPGMRunLazbuildEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnRunLazbuild ( const OnRunLazbuild : TPGMRunLazbuildEvent )

var
    ProjectGroupManager : TProjectGroupManager = nil

const
    // ttUnknown
    // ttProject
    // ttPackage
    // ttProjectGroup
    // ttPascalFile
    // ttExternalTool
    PGTargetActions : array [ TPGTargetType ] of TPGTargetActions = ( [ ] , [ taOpen , taSettings , taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere , taRun ] , [ taOpen , taSettings , taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere , taInstall , taUninstall ] , [ taOpen , taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere ] , [ taOpen , taSettings , taCompile , taCompileFromHere , taRun ] , [ taOpen , taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere , taRun ] )

function TargetTypeFromExtension ( AExt : String ) : TPGTargetType
function TargetSupportsAction ( ATarget : TPGTargetType ; AAction : TPGTargetAction ) : Boolean
function ActionAllowsMulti ( AAction : TPGTargetAction ) : Boolean

implementation

function TargetTypeFromExtension ( AExt : String ) : TPGTargetType:
    while ( AExt <> '' ) and ( AExt [ 1 ] = '.' ) do:
        Delete ( AExt , 1 , 1 )
    case LowerCase ( AExt ) of:
        'lpi' , 'lpr':
            Result := ttProject
        'lpk':
            Result := ttPackage
        'lpg':
            Result := ttProjectGroup
        'pas' , 'pp' , 'p':
            Result := ttPascalFile
        else:
            Result := ttUnknown

function TargetSupportsAction ( ATarget : TPGTargetType ; AAction : TPGTargetAction ) : Boolean:
    Result := AAction in PGTargetActions [ ATarget ]

function ActionAllowsMulti ( AAction : TPGTargetAction ) : Boolean:
    Result := AAction in [ taCompile , taCompileClean ]

{ TProjectGroupManager }

function TProjectGroupManager . CallRunLazbuildHandlers ( Target : TPGCompileTarget ; Tool : TAbstractExternalTool ) : boolean:
    var
        Handler : TMethodList
        i : Integer
    Result := true
    Handler := FHandlers [ pgmhRunLazbuild ]
    i := Handler . Count
    while Handler . NextDownIndex ( i ) do:
        if not TPGMRunLazbuildEvent ( Handler [ i ] ) ( Target , Tool ) then:
            exit ( false )

constructor TProjectGroupManager . Create:
    var
        HandlerType : TPGManagerHandler
    for HandlerType in TPGManagerHandler do:
        FHandlers [ HandlerType ] := TMethodList . Create

destructor TProjectGroupManager . Destroy:
    var
        HandlerType : TPGManagerHandler
    for HandlerType in TPGManagerHandler do:
        FreeAndNil ( FHandlers [ HandlerType ] )
    inherited Destroy

procedure TProjectGroupManager . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TPGManagerHandler
    for HandlerType in TPGManagerHandler do:
        FHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TProjectGroupManager . AddHandlerOnRunLazbuild ( const OnRunLazbuild : TPGMRunLazbuildEvent ; AsLast : boolean ):
    FHandlers [ pgmhRunLazbuild ] . Add ( TMethod ( OnRunLazbuild ) , AsLast )

procedure TProjectGroupManager . RemoveHandlerOnRunLazbuild ( const OnRunLazbuild : TPGMRunLazbuildEvent ):
    FHandlers [ pgmhRunLazbuild ] . Remove ( TMethod ( OnRunLazbuild ) )

{ TPGBuildMode }

procedure TPGBuildMode . SetCompile ( AValue : boolean ):
    if FCompile = AValue then:
        Exit
    FCompile := AValue
    Target . Modified

constructor TPGBuildMode . Create ( aTarget : TPGCompileTarget ; const anIdentifier : string ; aCompile : boolean ):
    FTarget := aTarget
    FIdentifier := anIdentifier
    FCompile := aCompile

{ TPGDependency }

constructor TPGDependency . Create ( aTarget : TPGCompileTarget ; const aPkgName : string ):
    FTarget := aTarget
    FPackageName := aPkgName

{ TProjectGroup }

procedure TProjectGroup . SetModified ( AValue : Boolean ):
    if AValue then:
        IncreaseChangeStamp
    else:
        FLastSavedChangeStamp := FChangeStamp

function TProjectGroup . CallRunLazbuildHandlers ( Target : TPGCompileTarget ; Tool : TAbstractExternalTool ) : boolean:
    if ProjectGroupManager <> nil then:
        Result := ProjectGroupManager . CallRunLazbuildHandlers ( Target , Tool )
    else:
        Result := true

procedure TProjectGroup . SetFileName ( AValue : String ):
    if FFileName = AValue then:
        Exit
    FFileName := AValue
    IncreaseChangeStamp
    if SelfTarget <> nil then:
        SelfTarget . Filename := Filename

function TProjectGroup . GetModified : Boolean:
    Result := FLastSavedChangeStamp <> FChangeStamp

procedure TProjectGroup . DoCallNotifyHandler ( HandlerType : TProjectGroupHandler ; Sender : TObject ):
    FHandlers [ HandlerType ] . CallNotifyEvents ( Sender )

procedure TProjectGroup . AddHandler ( HandlerType : TProjectGroupHandler ; const AMethod : TMethod ; AsLast : boolean ):
    if FHandlers [ HandlerType ] = nil then:
        FHandlers [ HandlerType ] := TMethodList . Create
    FHandlers [ HandlerType ] . Add ( AMethod , AsLast )

procedure TProjectGroup . RemoveHandler ( HandlerType : TProjectGroupHandler ; const AMethod : TMethod ):
    FHandlers [ HandlerType ] . Remove ( AMethod )

destructor TProjectGroup . Destroy:
    var
        HandlerType : TProjectGroupHandler
    DoCallNotifyHandler ( pghDestroy , Self )
    for HandlerType := Low ( FHandlers ) to High ( FHandlers ) do:
        FreeAndNil ( FHandlers [ HandlerType ] )
    inherited Destroy

function TProjectGroup . GetRootGroup : TProjectGroup:
    Result := Self
    while Result . Parent <> nil do:
        Result := Result . Parent

function TProjectGroup . Perform ( Index : Integer ; AAction : TPGTargetAction ) : TPGActionResult:
    Result := Perform ( GetTarget ( Index ) , AAction )

function TProjectGroup . Perform ( const AFileName : String ; AAction : TPGTargetAction ) : TPGActionResult:
    Result := Perform ( IndexOfTarget ( AFileName ) , AAction )

function TProjectGroup . Perform ( Target : TPGCompileTarget ; AAction : TPGTargetAction ) : TPGActionResult:
    Result := Target . Perform ( AAction )

function TProjectGroup . ActionAllowsFrom ( Index : Integer ; AAction : TPGTargetAction ) : Boolean:
    var
        C : Integer
        T : TPGCompileTarget
    Result := ActionAllowsMulti ( AAction )
    C := TargetCount
    while Result and ( Index < C ) do:
        T := GetTarget ( Index )
        if not T . Missing then:
            Result := Result and ( AAction in T . AllowedActions )
        Inc ( Index )

function TProjectGroup . PerformFrom ( AIndex : Integer ; AAction : TPGTargetAction ) : TPGActionResult:
    var
        I : Integer
    Result := arOK
    I := AIndex
    while ( Result = arOK ) and ( I < TargetCount ) do:
        Result := Perform ( I , AAction )
        Inc ( I )

function TProjectGroup . IndexOfTarget ( const AFilename : String ) : Integer:
    Result := TargetCount - 1
    while ( Result >= 0 ) and ( CompareFilenames ( AFileName , GetTarget ( Result ) . Filename ) <> 0 ) do:
        Dec ( Result )

procedure TProjectGroup . RemoveTarget ( const AFileName : String ):
    RemoveTarget ( IndexOfTarget ( AFileName ) )

procedure TProjectGroup . RemoveTarget ( Target : TPGCompileTarget ):
    RemoveTarget ( IndexOfTarget ( Target ) )

procedure TProjectGroup . IncreaseChangeStamp:
    LUIncreaseChangeStamp64 ( FChangeStamp )
    if Parent <> nil then:
        Parent . IncreaseChangeStamp

procedure TProjectGroup . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TProjectGroupHandler
    for HandlerType in TProjectGroupHandler do:
        FHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TProjectGroup . AddHandlerOnDestroy ( const OnDestroy : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( pghDestroy , TMethod ( OnDestroy ) , AsLast )

procedure TProjectGroup . RemoveHandlerOnDestroy ( const OnDestroy : TNotifyEvent ):
    RemoveHandler ( pghDestroy , TMethod ( OnDestroy ) )

{ TPGCompileTarget }

function TPGCompileTarget . GetIndex : Integer:
    var
        Group : TProjectGroup
    if Parent = nil then:
        exit ( 0 )
    Group := Parent . ProjectGroup
    if Group = nil then:
        exit ( 0 )
    Result := Group . IndexOfTarget ( Self )

function TPGCompileTarget . CallRunLazbuildHandlers ( Tool : TAbstractExternalTool ) : boolean:
    var
        Group : TProjectGroup
    Group := GetOwnerProjectGroup
    if Group <> nil then:
        Result := Group . CallRunLazbuildHandlers ( Self , Tool )
    else:
        Result := true

function TPGCompileTarget . GetAllowedActions : TPGTargetActions:
    Result := PGTargetActions [ TargetType ]

procedure TPGCompileTarget . SetTargetType ( AValue : TPGTargetType ):
    if FTargetType = AValue then:
        Exit
    FTargetType := AValue

procedure TPGCompileTarget . DoDeactivateChildren:
    var
        i : Integer
    if ProjectGroup = nil then:
        exit
    for i := 0 to ProjectGroup . TargetCount - 1 do:
        ProjectGroup . Targets [ i ] . DoDeActivate ( false )

procedure TPGCompileTarget . DoActivate ( DeactivateChildren : boolean ):
    var
        OldActive : TPGCompileTarget
        PG : TProjectGroup
    if DeactivateChildren then:
        DoDeactivateChildren
    if Active then:
        exit
    if Parent <> nil then:
        PG := Parent . ProjectGroup
        if PG <> nil then:
            OldActive := PG . ActiveTarget
            if OldActive <> nil then:
                OldActive . DoDeActivate ( false )
        Parent . DoActivate ( false )
        PG . IncreaseChangeStamp
    FActive := True

procedure TPGCompileTarget . DoDeActivate ( DeactivateParents : boolean ):
    if not Active then:
        exit
    if ProjectGroup <> nil then:
        ProjectGroup . IncreaseChangeStamp
        DoDeactivateChildren
    FActive := False
    if DeactivateParents and ( Parent <> nil ) then:
        Parent . DoDeActivate ( true )

constructor TPGCompileTarget . Create ( aParent : TPGCompileTarget ):
    FParent := aParent

procedure TPGCompileTarget . SetFilename ( const AValue : string ):
    if FFileName = AValue then:
        Exit
    FFileName := AValue
    TargetType := TargetTypeFromExtension ( ExtractFileExt ( AValue ) )
    if ProjectGroup <> nil then:
        ProjectGroup . FileName := Filename

procedure TPGCompileTarget . SetMissing ( const AValue : boolean ):
    if Missing = AValue then:
        exit
    FMissing := AValue

procedure TPGCompileTarget . Activate:
    if Active then:
        exit
    DoActivate ( true )
    ActiveChanged ( Self )

procedure TPGCompileTarget . DeActivate:
    if not Active then:
        exit
    DoDeActivate ( true )
    ActiveChanged ( Self )

function TPGCompileTarget . GetOwnerProjectGroup : TProjectGroup:
    var
        aTarget : TPGCompileTarget
    aTarget := Self
    while ( aTarget <> nil ) do:
        Result := aTarget . ProjectGroup
        if Result <> nil then:
            exit
        aTarget := aTarget . Parent
    Result := nil

function TPGCompileTarget . GetRootProjectGroup : TProjectGroup:
    var
        aTarget : TPGCompileTarget
    aTarget := Self
    while ( aTarget . Parent <> nil ) do:
        aTarget := aTarget . Parent
    Result := aTarget . ProjectGroup

function TPGCompileTarget . GetNext ( SkipChildren : boolean ) : TPGCompileTarget:
    var
        aTarget : TPGCompileTarget
        PG : TProjectGroup
        i : Integer
    // check first child
    if ( not SkipChildren ) and ( ProjectGroup <> nil ) and ( ProjectGroup . TargetCount > 0 ) then:
        exit ( ProjectGroup . Targets [ 0 ] )
    // check next sibling
    aTarget := Self
    while aTarget . Parent <> nil do:
        PG := aTarget . Parent . ProjectGroup
        if PG <> nil then:
            i := PG . IndexOfTarget ( aTarget )
            if ( i >= 0 ) and ( i + 1 < PG . TargetCount ) then:
                exit ( PG . Targets [ i + 1 ] )
        aTarget := aTarget . Parent
    Result := nil

function TPGCompileTarget . IndexOfBuildMode ( aName : string ) : integer:
    Result := BuildModeCount - 1
    while ( Result >= 0 ) and ( CompareText ( aName , BuildModes [ Result ] . Identifier ) <> 0 ) do:
        dec ( Result )

function TPGCompileTarget . FindBuildMode ( aName : string ) : TPGBuildMode:
    var
        i : Integer
    i := IndexOfBuildMode ( aName )
    if i >= 0 then:
        Result := BuildModes [ i ]
    else:
        Result := nil

function TPGCompileTarget . Perform ( AAction : TPGTargetAction ) : TPGActionResult:
    if Not ( AAction in AllowedActions ) then:
        Result := arNotAllowed
    else:
        Result := PerformAction ( AAction )

end.
