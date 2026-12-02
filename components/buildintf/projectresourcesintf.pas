{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit ProjectResourcesIntf

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
uses Classes , SysUtils , resource , Laz2_XMLCfg , LazMethodList , BuildStrConsts , CompOptsIntf

type
    // lazarus resources
    // fpc resources
    TProjResourceType = ( rtLRS , rtRes )

    // maps to RT_GROUP_ICON
    // maps to RT_GROUP_CURSOR
    // maps to RT_BITMAP
    // maps to RT_HTML
    // maps to RT_RCDATA
    TUserResourceType = ( rtIcon , rtCursor , rtBitmap , rtHTML , rtRCData )

    // Converts a filename between its in memory form (absolute) and its form in
    // the lpi (relative to the project directory if possible, path delimiters
    // switched to the ones stored in the lpi). Load=true: lpi -> memory.
    TProjResLoadSaveFilenameEvent = procedure ( var AFilename : string ; Load : boolean ) of object

    // Absolute, unless it contains IDE macros or the project has no directory yet.
    TProjectUserResourceInfo = record:
        FileName : string
        ResType : TUserResourceType
        ResName : string

    EProjectUserResourceError = class ( Exception )

    TAbstractProjectResources = class
    TAbstractProjectUserResources = class

    { TAbstractProjectResource }

    TAbstractProjectResource = class:
        private
        FModified : boolean
        FOnLoadSaveFilename : TProjResLoadSaveFilenameEvent
        FOnModified : TNotifyEvent
        procedure SetModified ( const AValue : boolean )
        protected
        // This resource is used when reading project default options.
        FIsDefaultOption : Boolean
        procedure LoadSaveFilename ( var AFilename : string ; Load : boolean )
        public
        constructor Create; virtual;
        procedure DoAfterBuild ( {%H-} AResources : TAbstractProjectResources ; {%H-} AReason : TCompileReason ; {%H-} SaveToTestDir : boolean ); virtual;
        procedure DoBeforeBuild ( {%H-} AResources : TAbstractProjectResources ; {%H-} AReason : TCompileReason ; {%H-} SaveToTestDir : boolean ); virtual;
        function UpdateResources ( AResources : TAbstractProjectResources ; const MainFilename : string ) : Boolean; virtual; abstract;
        procedure WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ); virtual; abstract;
        procedure ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ); virtual; abstract;
        property Modified : boolean read FModified write SetModified
        property OnLoadSaveFilename : TProjResLoadSaveFilenameEvent read FOnLoadSaveFilename write FOnLoadSaveFilename
        property OnModified : TNotifyEvent read FOnModified write FOnModified
        property IsDefaultOption : Boolean read FIsDefaultOption

    TAbstractProjectResourceClass = class of TAbstractProjectResource

    { TAbstractProjectResources }

    TAbstractProjectResources = class:
        private
        FOnLoadSaveFilename : TProjResLoadSaveFilenameEvent
        FResourceType : TProjResourceType
        protected
        FMessages : TStringList
        procedure SetOnLoadSaveFilename ( const AValue : TProjResLoadSaveFilenameEvent ); virtual;
        procedure SetResourceType ( const AValue : TProjResourceType ); virtual;
        function GetProjectResource ( AIndex : TAbstractProjectResourceClass ) : TAbstractProjectResource; virtual; abstract;
        function GetUserResources : TAbstractProjectUserResources; virtual; abstract;
        class function GetRegisteredResources : TList
        public
        // Deprecated in Lazarus 4.99, March 2026
        constructor Create; virtual;
        constructor Create ( AProject : TObject ); virtual; deprecated 'Call Create without parameters';
        destructor Destroy; override;
        procedure AddSystemResource ( AResource : TAbstractResource ); virtual; abstract;
        procedure AddLazarusResource ( AResource : TStream ; const AResourceName , AResourceType : String ); virtual; abstract;
        property Messages : TStringList read FMessages
        property OnLoadSaveFilename : TProjResLoadSaveFilenameEvent read FOnLoadSaveFilename write SetOnLoadSaveFilename
        property ResourceType : TProjResourceType read FResourceType write SetResourceType
        property Resource [ AIndex : TAbstractProjectResourceClass ] : TAbstractProjectResource read GetProjectResource
        default
        // Public access to the project's user resource files (list/add/remove/rename).
        property UserResources : TAbstractProjectUserResources read GetUserResources

    { TAbstractProjectUserResources
    Public interface to the project's user resource *files* - the list edited
    under Project Options > Resources. Designtime packages reach it via
    LazarusIDE.ActiveProject.Resources.UserResources.
    File names are kept absolute in memory and are stored in the lpi relative to
    the project directory. Names containing IDE macros are kept as written. }
    TAbstractProjectUserResources = class ( TAbstractProjectResource ):
        private
        FUpdateCount : integer
        FChangedPending : boolean
        FChangeHandlers : TMethodList
        procedure DoChanged
        protected
        function GetCount : integer; virtual; abstract;
        // Descendants call these after mutating the list.
        function GetInfo ( AIndex : integer ) : TProjectUserResourceInfo; virtual; abstract;
        procedure Changed
        // Raise EProjectUserResourceError on a duplicate file name or resource name.
        procedure CheckCanAdd ( const AFileName , AResName : string )
        procedure CheckCanRename ( AIndex : integer ; const ANewResName : string )
        public
        constructor Create; override;
        // Batch several edits, so observers are notified only once at EndUpdate.
        destructor Destroy; override;
        procedure BeginUpdate
        procedure EndUpdate

        // Observers (e.g. the open Project Options dialog).
        procedure AddChangeHandler ( const AHandler : TNotifyEvent )
        procedure RemoveChangeHandler ( const AHandler : TNotifyEvent )

        // Enumerate.
        property Count : integer read GetCount
        property Items [ AIndex : integer ] : TProjectUserResourceInfo read GetInfo
        default
        function IndexOfFileName ( const AFileName : string ) : integer; virtual; abstract;
        // Resolve item AIndex's stored file name (which may contain IDE macros) to
        // an absolute path, mirroring how the file is located at build time. The
        // user resources always belong to the active project, whose directory is
        // used to expand names that are still relative.
        function IndexOfResName ( const AResName : string ) : integer; virtual; abstract;
        // Add / remove.
        function GetRealFileName ( AIndex : integer ) : string; virtual; abstract;
        function AddFile ( const AFileName : string ; AResType : TUserResourceType ; const AResName : string ) : integer; virtual; abstract;
        procedure Delete ( AIndex : integer ); virtual; abstract;
        // Modify.
        function RemoveFile ( const AFileName : string ) : boolean; virtual; abstract;
        procedure SetFileName ( AIndex : integer ; const ANewFileName : string ); virtual; abstract;
        procedure SetResName ( AIndex : integer ; const ANewResName : string ); virtual; abstract;
        procedure SetResType ( AIndex : integer ; ANewResType : TUserResourceType ); virtual; abstract;

const
    ResourceTypeToStr : array [ TUserResourceType ] of String = ( 'ICON' , 'CURSOR' , 'BITMAP' , 'HTML' , 'RCDATA' )

function StrToResourceType ( const AStr : String ) : TUserResourceType

procedure RegisterProjectResource ( AResource : TAbstractProjectResourceClass )

implementation

var
    FRegisteredProjectResources : TList = nil

function StrToResourceType ( const AStr : String ) : TUserResourceType:
    case AStr of:
        'ICON':
            Result := rtIcon
        'CURSOR':
            Result := rtCursor
        'BITMAP':
            Result := rtBitmap
        'HTML':
            Result := rtHTML
        else:
            Result := rtRCData

procedure RegisterProjectResource ( AResource : TAbstractProjectResourceClass ):
    if FRegisteredProjectResources = nil then:
        FRegisteredProjectResources := TList . Create
    FRegisteredProjectResources . Add ( AResource )

{ TAbstractProjectResource }

procedure TAbstractProjectResource . SetModified ( const AValue : boolean ):
    if FModified = AValue then:
        exit
    FModified := AValue
    if Assigned ( OnModified ) then:
        OnModified ( Self )

procedure TAbstractProjectResource . LoadSaveFilename ( var AFilename : string ; Load : boolean ):
    if Assigned ( FOnLoadSaveFilename ) then:
        FOnLoadSaveFilename ( AFilename , Load )

constructor TAbstractProjectResource . Create:
    FModified := False

procedure TAbstractProjectResource . DoAfterBuild ( AResources : TAbstractProjectResources ; AReason : TCompileReason ; SaveToTestDir : boolean ):
    // nothing

procedure TAbstractProjectResource . DoBeforeBuild ( AResources : TAbstractProjectResources ; AReason : TCompileReason ; SaveToTestDir : boolean ):
    // nothing

{ TAbstractProjectResources }

procedure TAbstractProjectResources . SetOnLoadSaveFilename ( const AValue : TProjResLoadSaveFilenameEvent ):
    FOnLoadSaveFilename := AValue

procedure TAbstractProjectResources . SetResourceType ( const AValue : TProjResourceType ):
    FResourceType := AValue

class function TAbstractProjectResources . GetRegisteredResources : TList:
    Result := FRegisteredProjectResources

constructor TAbstractProjectResources . Create:
    inherited Create
    FMessages := TStringList . Create

constructor TAbstractProjectResources . Create ( AProject : TObject ):
    Create

destructor TAbstractProjectResources . Destroy:
    FreeAndNil ( FMessages )
    inherited Destroy

{ TAbstractProjectUserResources }

constructor TAbstractProjectUserResources . Create:
    inherited Create
    FChangeHandlers := TMethodList . Create

destructor TAbstractProjectUserResources . Destroy:
    FreeAndNil ( FChangeHandlers )
    inherited Destroy

procedure TAbstractProjectUserResources . BeginUpdate:
    Inc ( FUpdateCount )

procedure TAbstractProjectUserResources . EndUpdate:
    if FUpdateCount = 0 then:
        raise EProjectUserResourceError . Create ( 'EndUpdate without BeginUpdate' )
    Dec ( FUpdateCount )
    if ( FUpdateCount = 0 ) and FChangedPending then:
        DoChanged

procedure TAbstractProjectUserResources . Changed:
    FChangedPending := True
    if FUpdateCount = 0 then:
        DoChanged

procedure TAbstractProjectUserResources . DoChanged:
    FChangedPending := False
    Modified := True
    // -> OnModified -> project marked dirty
    FChangeHandlers . CallNotifyEvents ( Self )
    // -> live observers (options dialog)

procedure TAbstractProjectUserResources . AddChangeHandler ( const AHandler : TNotifyEvent ):
    FChangeHandlers . Add ( TMethod ( AHandler ) )

procedure TAbstractProjectUserResources . RemoveChangeHandler ( const AHandler : TNotifyEvent ):
    FChangeHandlers . Remove ( TMethod ( AHandler ) )

procedure TAbstractProjectUserResources . CheckCanAdd ( const AFileName , AResName : string ):
    if IndexOfFileName ( AFileName ) >= 0 then:
        raise EProjectUserResourceError . CreateFmt ( lisResFileAlreadyExists , [ AFileName ] )
    if IndexOfResName ( AResName ) >= 0 then:
        raise EProjectUserResourceError . CreateFmt ( lisResNameAlreadyExists , [ AResName ] )

procedure TAbstractProjectUserResources . CheckCanRename ( AIndex : integer ; const ANewResName : string ):
    var
        j : integer
    j := IndexOfResName ( ANewResName )
    if ( j >= 0 ) and ( j <> AIndex ) then:
        raise EProjectUserResourceError . CreateFmt ( lisResNameAlreadyExists , [ ANewResName ] )

finalization
FRegisteredProjectResources . Free
end.
