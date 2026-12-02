{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    IDE interface to the IDE projects.
}
unit ProjectIntf

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
uses Classes , SysUtils , fgl , Contnrs , System . UITypes , FileUtil , LazFileUtils , LazFileCache , LazMethodList , AvgLvlTree , IDEOptionsIntf , NewItemIntf , ProjPackIntf , ProjectResourcesIntf , CompOptsIntf , BuildStrConsts

const
    FileDescGroupName = 'File'
    FileDescNamePascalUnit = 'Unit'
    FileDescNameLCLForm = 'Form'
    FileDescNameDatamodule = 'Datamodule'
    FileDescNameFrame = 'Frame'
    FileDescNameText = 'Text'

    InheritedItemsGroupName = 'Inherited Items'
    FileDescNameLCLInheritedComponent = 'Inherited Component'

    ProjDescGroupName = 'Project'
    ProjDescNameApplication = 'Application'
    ProjDescNameSimpleProgram = 'Simple Program'
    ProjDescNameProgram = 'Program'
    ProjDescNameConsoleApplication = 'Console application'
    ProjDescNameLibrary = 'Library'
    ProjDescNameCustomProgram = 'Custom Program'
    ProjDescNameEmpty = 'Empty'

type
    TLazProjectFile = class

    { TLazProjectFile }

    TLazProjectFile = class ( TIDEOwnedFile ):
        private
        FCustomData : TStringToStringTree
        FCustomSessionData : TStringToStringTree
        FIsPartOfProject : boolean
        protected
        procedure SetIsPartOfProject ( const AValue : boolean ); virtual;
        procedure CallProjectFileRenamedHandler ( AnOldName , ANewName : String )
        public
        constructor Create
        // sets corresponding codetool buffer and source editor, clears undo history
        destructor Destroy; override;
        procedure SetSourceText ( const SourceText : string ; Beautify : boolean = false ); virtual; abstract;
        function GetSourceText : string; virtual; abstract;
        procedure ClearModifieds; virtual; abstract;
        public
        property IsPartOfProject : boolean read FIsPartOfProject write SetIsPartOfProject
        property CustomData : TStringToStringTree read FCustomData
        // name,value pairs
        property CustomSessionData : TStringToStringTree read FCustomSessionData
        // name,value pairs
    TLazProjectFileClass = class of TLazProjectFile

    { TProjectFileDescriptor

    ResourceClass: When the IDE creates a new unit of this type the IDE will
                   create a direct descendant from this class.
                   You should also register this class, so that, when the IDE
                   opens a unit with such a type
                   (i.e. 'TMyResouceClass1 = class(TMyResouceClass)')
                   it creates the correct class type. Just call somewhere once
                   RegisterClass(ResourceClass);
                   }

    TProjectFileDescriptor = class ( TPersistent ):
        private
        FAddToProject : boolean
        FBuildFileIfActive : boolean
        FDefaultFileExt : string
        FDefaultFilename : string
        FDefaultResFileExt : string
        FDefaultResourceName : string
        FDefaultSourceName : string
        FIsComponent : boolean
        FIsPascalUnit : boolean
        FName : string
        FOwner : TIDEProjPackBase
        FReferenceCount : integer
        FResourceClass : TPersistentClass
        FRequiredPackages : string
        FRunFileIfActive : boolean
        FUseCreateFormStatements : boolean
        FVisibleInNewDialog : boolean
        protected
        procedure SetDefaultFileExt ( const AValue : string ); virtual;
        procedure SetDefaultFilename ( const AValue : string ); virtual;
        procedure SetDefaultResFileExt ( const AValue : string ); virtual;
        procedure SetDefaultSourceName ( const AValue : string ); virtual;
        procedure SetName ( const AValue : string ); virtual;
        procedure SetRequiredPackages ( const AValue : string ); virtual;
        procedure SetResourceClass ( const AValue : TPersistentClass ); virtual;
        public
        constructor Create; virtual;
        function GetLocalizedName : string; virtual;
        function GetLocalizedDescription : string; virtual;
        function GetResourceSource ( const {%H-} ResourceName : string ) : string; virtual;
        procedure Release
        procedure Reference
        function CheckOwner ( {%H-} Quiet : boolean ) : TModalResult; virtual;
        function CreateSource ( const {%H-} aFilename , {%H-} aSourceName , {%H-} aResourceName : string ) : string; virtual;
        procedure UpdateDefaultPascalFileExtension ( const DefPasExt : string ); virtual;
        function Init ( var {%H-} NewFilename : string ; {%H-} NewOwner : TObject ; var {%H-} NewSource : string ; {%H-} Quiet : boolean ) : TModalResult; virtual;
        // ready to open in source editor
        function Initialized ( NewFile : TLazProjectFile ) : TModalResult; virtual;
        // source editor created
        procedure EditorCreated ( NewFile : TLazProjectFile ); virtual;
        // form designer created
        procedure DesignerCreated ( NewFile : TLazProjectFile ); virtual;
        public
        property Owner : TIDEProjPackBase read FOwner write FOwner
        // project, package or nil
        property Name : string read FName write SetName
        property DefaultFilename : string read FDefaultFilename write SetDefaultFilename
        property DefaultFileExt : string read FDefaultFileExt write SetDefaultFileExt
        property DefaultSourceName : string read FDefaultSourceName write SetDefaultSourceName
        property DefaultResFileExt : string read FDefaultResFileExt write SetDefaultResFileExt
        property DefaultResourceName : string read FDefaultResourceName write FDefaultResourceName
        property ResourceClass : TPersistentClass read FResourceClass write SetResourceClass
        property RequiredPackages : string read FRequiredPackages write SetRequiredPackages
        // package names separated by semicolon
        property IsComponent : boolean read FIsComponent
        property UseCreateFormStatements : boolean read FUseCreateFormStatements write FUseCreateFormStatements
        property VisibleInNewDialog : boolean read FVisibleInNewDialog write FVisibleInNewDialog
        property IsPascalUnit : boolean read FIsPascalUnit write FIsPascalUnit
        property AddToProject : boolean read FAddToProject write FAddToProject
        // only if there is choice
        property BuildFileIfActive : boolean read FBuildFileIfActive write FBuildFileIfActive
        property RunFileIfActive : boolean read FRunFileIfActive write FRunFileIfActive
    TProjectFileDescriptorClass = class of TProjectFileDescriptor

    { TNewItemProjectFile - a new item for project file descriptors }

    TNewItemProjectFile = class ( TNewIDEItemTemplate ):
        private
        FDescriptor : TProjectFileDescriptor
        public
        function LocalizedName : string; override;
        function Description : string; override;
        procedure Assign ( Source : TPersistent ); override;
        public
        property Descriptor : TProjectFileDescriptor read FDescriptor write FDescriptor

    { TFileDescPascalUnit }

    TFileDescPascalUnit = class ( TProjectFileDescriptor ):
        public
        constructor Create; override;
        function CreateSource ( const aFilename , aSourceName , aResourceName : string ) : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetUnitDirectives : string; virtual;
        function GetInterfaceUsesSection : string; virtual;
        function GetInterfaceSource ( const {%H-} aFilename , {%H-} aSourceName , {%H-} aResourceName : string ) : string; virtual;
        function GetImplementationSource ( const {%H-} aFilename , {%H-} aSourceName , {%H-} aResourceName : string ) : string; virtual;
        function CheckOwner ( Quiet : boolean ) : TModalResult; override;
        class function CompilerOptionsToUnitDirectives ( CompOpts : TLazCompilerOptions ) : string

    { TFileDescPascalUnitWithResource }

    TFileDescPascalUnitWithResource = class ( TFileDescPascalUnit ):
        private
        FDeclareClassVariable : Boolean
        protected
        function GetResourceType : TProjResourceType; virtual;
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetInterfaceSource ( const {%H-} Filename , {%H-} SourceName , ResourceName : string ) : string; override;
        function GetImplementationSource ( const Filename , {%H-} SourceName , {%H-} ResourceName : string ) : string; override;
        property DeclareClassVariable : Boolean read FDeclareClassVariable write FDeclareClassVariable

    { TProjectFileDescriptors }

    TProjectFileDescriptors = class ( TPersistent ):
        protected
        function GetItems ( Index : integer ) : TProjectFileDescriptor; virtual; abstract;
        public
        function Count : integer; virtual; abstract;
        function GetUniqueName ( const Name : string ) : string; virtual; abstract;
        function IndexOf ( const Name : string ) : integer; virtual; abstract;
        function IndexOf ( FileDescriptor : TProjectFileDescriptor ) : integer; virtual; abstract;
        function FindByName ( const Name : string ) : TProjectFileDescriptor; virtual; abstract;
        procedure RegisterFileDescriptor ( FileDescriptor : TProjectFileDescriptor ); virtual; abstract;
        procedure UnregisterFileDescriptor ( FileDescriptor : TProjectFileDescriptor ); virtual; abstract;
        public
        property Items [ Index : integer ] : TProjectFileDescriptor read GetItems
        default

var
    ProjectFileDescriptors : TProjectFileDescriptors
    // will be set by the IDE

function FileDescriptorUnit : TProjectFileDescriptor
function FileDescriptorForm : TProjectFileDescriptor
function FileDescriptorDatamodule : TProjectFileDescriptor
function FileDescriptorText : TProjectFileDescriptor

type
    TCheckCompOptsAndMainSrcForNewUnitEvent = function ( CompOpts : TLazCompilerOptions ) : TModalResult of object
var
    CheckCompOptsAndMainSrcForNewUnitEvent : TCheckCompOptsAndMainSrcForNewUnitEvent
    // set by the IDE
type

    { TProjectDescriptor - Template for initializing new projects }

    // save info about closed files (i.e. once closed the cursor position is lost)
    // save no info about foreign files (not part of project)
    // main unit is pascal, even it does not end in .pas/.pp
    // add new units to main uses section
    // add/remove Application.CreateForm statements
    // add/remove Application.Title:= statement
    // add/remove Application.Scaled:= statement
    // project can be run
    // skip IDE's smart check if compilation is needed and always compile
    // compile design time packages to project
    // put .lrs files in output directory
    // load users default compiler options
    // use legacy file format to maximize compatibility with old Lazarus versions
    TProjectFlag = ( pfSaveClosedUnits , pfSaveOnlyProjectUnits , pfMainUnitIsPascalSource , pfMainUnitHasUsesSectionForAllUnits , pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement , pfRunnable , pfAlwaysBuild , pfUseDesignTimePackages , pfLRSFilesInOutputDirectory , pfUseDefaultCompilerOptions , pfSaveJumpHistory , pfSaveFoldState , pfCompatibilityMode )
    TProjectFlags = set of TProjectFlag

    // save session info in .lpi file
    // save session info in .lps file in project directory
    // save session info in IDE config directory
    // do not save any session info
    TProjectSessionStorage = ( pssInProjectInfo , pssInProjectDir , pssInIDEConfig , pssNone )
    TProjectSessionStorages = set of TProjectSessionStorage

const
    ProjectFlagNames : array [ TProjectFlag ] of string = ( 'SaveClosedFiles' , 'SaveOnlyProjectUnits' , 'MainUnitIsPascalSource' , 'MainUnitHasUsesSectionForAllUnits' , 'MainUnitHasCreateFormStatements' , 'MainUnitHasTitleStatement' , 'MainUnitHasScaledStatement' , 'Runnable' , 'AlwaysBuild' , 'UseDesignTimePackages' , 'LRSInOutputDirectory' , 'UseDefaultCompilerOptions' , 'SaveJumpHistory' , 'SaveFoldState' , 'CompatibilityMode' )
    ProjectSessionStorageNames : array [ TProjectSessionStorage ] of string = ( 'InProjectInfo' , 'InProjectDir' , 'InIDEConfig' , 'None' )

    CompilationExecutableTypeNames : array [ TCompilationExecutableType ] of string = ( 'Program' , 'Library' )

    pssHasSeparateSession = [ pssInProjectDir , pssInIDEConfig ]
    DefaultProjectCleanOutputFileMask = '*'
    DefaultProjectCleanSourcesFileMask = '*.ppu;*.ppl;*.o;*.or'
    DefaultProjectSessionStorage = pssInProjectInfo
    // this value is not saved to the lpi file
    DefaultNewProjectSessionStorage = pssInProjectDir
    // value used for new projects

type
    TLazProject = class
    { TProjectDescriptor
    - to show an option dialog to the user override the DoInitDescriptor
    - to initialize project compiler settings and paths override InitProject
    - to create files on creation override CreateStartFiles
  }

    TProjectDescriptor = class ( TPersistent ):
        private
        FDefaultExt : string
        FFlags : TProjectFlags
        FName : string
        FReferenceCount : integer
        FVisibleInNewDialog : boolean
        protected
        procedure SetName ( const AValue : string ); virtual;
        procedure SetFlags ( const AValue : TProjectFlags ); virtual;
        // put here option dialogs
        function DoInitDescriptor : TModalResult; virtual;
        public
        constructor Create; virtual;
        function GetLocalizedName : string; virtual;
        function GetLocalizedDescription : string; virtual;
        procedure Release
        procedure Reference
        // called while old project is still there, you can start a dialog to ask for settings
        function InitDescriptor : TModalResult
        // called after old project was closed and new was created,
        // you must now setup global flags and compiler options
        // called after all global settings are done, you can now create and open files
        function InitProject ( AProject : TLazProject ) : TModalResult; virtual;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; virtual;
        public
        property Name : string read FName write SetName
        property VisibleInNewDialog : boolean read FVisibleInNewDialog write FVisibleInNewDialog
        property Flags : TProjectFlags read FFlags write SetFlags
        property DefaultExt : string read FDefaultExt write FDefaultExt
    TProjectDescriptorClass = class of TProjectDescriptor

    { TNewItemProject - a new item for project descriptors }

    TNewItemProject = class ( TNewIDEItemTemplate ):
        private
        FDescriptor : TProjectDescriptor
        public
        function LocalizedName : string; override;
        function Description : string; override;
        procedure Assign ( Source : TPersistent ); override;
        public
        property Descriptor : TProjectDescriptor read FDescriptor write FDescriptor

    TRunParamsRedirectMode = ( rprOff , rprOverwrite , rprAppend )

    (* Where the debuggee's console I/O appears. rpcmIdeConsole is capture: the
     streams are taken into the IDE rather than served by a console of the OS.
     What this does not say is which console then displays them -- that is
     ConsoleId below, and it is the only part a registered provider names.

     Two values today. When inherit-versus-new console stops being a hidden
     backend property, rpcmOsConsole splits in two and this gains a value
     rather than changing shape. *)
    TRunParamsConsoleMode = ( rpcmOsConsole , rpcmIdeConsole )

const
    (* Which console serves, once rpcmIdeConsole says it is not the OS. Held as a
     string, not an enum, because console windows are registered at run time
     and identified by an id; the built-in window is merely one of them, and
     has no privileged spelling here.

     An empty string means "follow the IDE-wide default" rather than any
     particular console, the same sentinel role '' plays for
     TProjectDebugLink.DebuggerBackend. Keeping it matters: without it every
     project saved by this version would record an explicit choice and would go
     on ignoring the IDE-wide setting. It is the only reserved value; anything
     else is a plug-in id. *)
    RunParamsConsoleIdDefault = ''

type

    { TAbstractRunParamsOptionsMode }

    TAbstractRunParamsOptionsMode = class ( TPersistent ):
        private
        fName : string

        // local options
        fHostApplicationFilename : string
        fCmdLineParams : string
        fUseDisplay : boolean
        fUseLaunchingApplication : boolean
        fLaunchingApplicationPathPlusParams : string
        fWorkingDirectory : string
        fDisplay : string
        FUseConsoleWinPos : boolean
        FUseConsoleWinSize : boolean
        FUseConsoleWinBuffer : boolean
        FConsoleWinPos : TPoint
        FConsoleWinSize : TPoint
        FConsoleWinBuffer : TPoint

        // environment options
        fUserOverrides : TStringList
        fIncludeSystemVariables : boolean
        protected
        // Redirect
        FRedirectStdIn : TRunParamsRedirectMode
        FRedirectStdOut : TRunParamsRedirectMode
        FRedirectStdErr : TRunParamsRedirectMode
        FFileNameStdIn : String
        FFileNameStdOut : String
        FFileNameStdErr : String
        FConsoleMode : TRunParamsConsoleMode
        FIdeDbgConsoleId : String

        procedure AssignTo ( Dest : TPersistent ); override;
        public
        constructor Create ( const AName : string ); virtual;
        destructor Destroy; override;
        procedure Clear; virtual;
        procedure AssignEnvironmentTo ( Strings : TStrings ); virtual; abstract;
        property Name : string Read fName

        // local options
        property HostApplicationFilename : string Read fHostApplicationFilename Write fHostApplicationFilename
        property CmdLineParams : string Read fCmdLineParams Write fCmdLineParams
        property UseLaunchingApplication : boolean Read fUseLaunchingApplication Write fUseLaunchingApplication
        property LaunchingApplicationPathPlusParams : string Read fLaunchingApplicationPathPlusParams Write fLaunchingApplicationPathPlusParams
        property WorkingDirectory : string Read fWorkingDirectory Write fWorkingDirectory
        property UseDisplay : boolean Read fUseDisplay Write FUseDisplay
        property Display : string Read fDisplay Write fDisplay

        // environment options
        property UserOverrides : TStringList Read fUserOverrides
        property IncludeSystemVariables : boolean Read fIncludeSystemVariables Write fIncludeSystemVariables
        // WindowBounds
        property UseConsoleWinPos : boolean read FUseConsoleWinPos write FUseConsoleWinPos
        property UseConsoleWinSize : boolean read FUseConsoleWinSize write FUseConsoleWinSize
        property UseConsoleWinBuffer : boolean read FUseConsoleWinBuffer write FUseConsoleWinBuffer
        property ConsoleWinPos : TPoint read FConsoleWinPos write FConsoleWinPos
        property ConsoleWinSize : TPoint read FConsoleWinSize write FConsoleWinSize
        property ConsoleWinBuffer : TPoint read FConsoleWinBuffer write FConsoleWinBuffer
        // Redirect
        property RedirectStdIn : TRunParamsRedirectMode read FRedirectStdIn write FRedirectStdIn
        property RedirectStdOut : TRunParamsRedirectMode read FRedirectStdOut write FRedirectStdOut
        property RedirectStdErr : TRunParamsRedirectMode read FRedirectStdErr write FRedirectStdErr
        property FileNameStdIn : String read FFileNameStdIn write FFileNameStdIn
        property FileNameStdOut : String read FFileNameStdOut write FFileNameStdOut
        property FileNameStdErr : String read FFileNameStdErr write FFileNameStdErr
        // Console
        property ConsoleMode : TRunParamsConsoleMode read FConsoleMode write FConsoleMode
        property IdeDbgConsoleId : String read FIdeDbgConsoleId write FIdeDbgConsoleId

    { TAbstractRunParamsOptions }

    TAbstractRunParamsOptions = class ( TPersistent ):
        private
        fActiveModeName : string
        fModes : TObjectList
        function GetCount : Integer
        function GetMode ( AIndex : Integer ) : TAbstractRunParamsOptionsMode; inline;
        protected
        procedure AssignTo ( Dest : TPersistent ); override;
        function CreateMode ( const AName : string ) : TAbstractRunParamsOptionsMode; virtual; abstract;
        procedure SetActiveModeName ( const AValue : string ); virtual;
        public
        constructor Create
        destructor Destroy; override;
        public
        procedure AssignEnvironmentTo ( Strings : TStrings ); virtual; abstract;
        function GetActiveMode : TAbstractRunParamsOptionsMode; virtual; abstract;
        procedure Clear; virtual;
        procedure Delete ( const AIndex : Integer )
        function Add ( const AName : string ) : TAbstractRunParamsOptionsMode
        function Find ( const AName : string ) : TAbstractRunParamsOptionsMode
        function GetOrCreate ( const AName : string ) : TAbstractRunParamsOptionsMode
        public
        property Modes [ AIndex : Integer ] : TAbstractRunParamsOptionsMode read GetMode
        default
        property Count : Integer read GetCount
        property ActiveModeName : string read fActiveModeName write SetActiveModeName

    { TLazProjectBuildMode }

    TLazProjectBuildMode = class ( TComponent ):
        private
        FChangeStamp : int64
        fSavedChangeStamp : int64
        fOnChanged : TMethodList
        function GetModified : boolean
        procedure SetIdentifier ( AValue : string )
        procedure SetInSession ( AValue : boolean )
        procedure SetModified ( AValue : boolean )
        protected
        FIdentifier : string
        FInSession : boolean
        procedure OnItemChanged ( Sender : TObject )
        function GetLazCompilerOptions : TLazCompilerOptions; virtual; abstract;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property ChangeStamp : int64 read FChangeStamp
        procedure IncreaseChangeStamp
        procedure AddOnChangedHandler ( const Handler : TNotifyEvent )
        procedure RemoveOnChangedHandler ( const Handler : TNotifyEvent )
        function GetCaption : string; virtual; abstract;
        property Name
        // See Identifier for the name
        property InSession : boolean read FInSession write SetInSession
        property Identifier : string read FIdentifier write SetIdentifier
        // arbitrary string
        property Modified : boolean read GetModified write SetModified
        property LazCompilerOptions : TLazCompilerOptions read GetLazCompilerOptions

    { TLazProjectBuildModes }

    TLazProjectBuildModes = class ( TComponent ):
        protected
        FChangeStamp : integer
        function GetLazBuildModes ( Index : integer ) : TLazProjectBuildMode; virtual; abstract;
        public
        function Count : integer; virtual; abstract;
        function IndexOf ( anIdentifier : string ) : integer
        property ChangeStamp : integer read FChangeStamp
        property BuildModes [ Index : integer ] : TLazProjectBuildMode read GetLazBuildModes

    { TLazProjectFileList }

    TLazProjectFileList = class ( specialize TFPGList < TLazProjectFile > ):
        public
        type
            TLazProjectFileListEnumerator = object abstract:
                protected
                FList : TLazProjectFileList
                FData : integer
                FCurrent , FNext : TLazProjectFile
                function GetCurrent : TLazProjectFile; virtual; abstract;
                public
                function MoveNext : Boolean; virtual; abstract;
                property Current : TLazProjectFile read GetCurrent
            TLazProjectFileListEnumeration = object abstract:
                protected
                FEnumerator : TLazProjectFileListEnumerator
                public
                //constructor Create;
                function GetEnumerator : TLazProjectFileListEnumerator; virtual; abstract;
        protected
        FOwner : TLazProject
        function GetFilesBelongingToProject : TLazProjectFileListEnumeration; virtual; abstract;
        function GetFilesLoaded : TLazProjectFileListEnumeration; virtual; abstract;
        function GetFilesWithComponent : TLazProjectFileListEnumeration; virtual; abstract;
        function GetFilesWithEditorIndex : TLazProjectFileListEnumeration; virtual; abstract;
        function GetFilesWithRevertLock : TLazProjectFileListEnumeration; virtual; abstract;
        public
        property Owner : TLazProject read FOwner
        property FilesBelongingToProject : TLazProjectFileListEnumeration read GetFilesBelongingToProject
        property FilesWithEditorIndex : TLazProjectFileListEnumeration read GetFilesWithEditorIndex
        property FilesWithComponent : TLazProjectFileListEnumeration read GetFilesWithComponent
        property FilesLoaded : TLazProjectFileListEnumeration read GetFilesLoaded
        property FilesWithRevertLock : TLazProjectFileListEnumeration read GetFilesWithRevertLock

    { TLazProject - interface class to a Lazarus project }

    TProjectFileSearchFlag = ( pfsfResolveFileLinks , pfsfOnlyEditorFiles , pfsfOnlyVirtualFiles , pfsfOnlyProjectFiles )
    TProjectFileSearchFlags = set of TProjectFileSearchFlag

    TProjectExecutableType = ( petNone , petProgram , petLibrary , petPackage , petUnit )

    TLazProject = class ( TIDEProjPackBase ):
        private
        FCleanOutputFileMask : string
        FCleanSourcesFileMask : string
        FCustomData : TStringToStringTree
        FCustomSessionData : TStringToStringTree
        FExecutableType : TProjectExecutableType
        FFPDocPackageName : string
        FNSPrincipalClass : string
        FProjectSessionFile : string
        FScaled : Boolean
        FSessionModified : boolean
        FTitle : String
        FSessionStorage : TProjectSessionStorage
        FFPDocPaths : string
        FUseAppBundle : Boolean
        procedure SetCleanOutputFileMask ( const AValue : string )
        procedure SetCleanSourcesFileMask ( const AValue : string )
        procedure SetFPDocPackageName ( AValue : string )
        procedure SetFPDocPaths ( const AValue : string )
        procedure SetNSPrincipalClass ( AValue : string )
        procedure SetScaled ( const AScaled : Boolean )
        procedure SetUseAppBundle ( AValue : Boolean )
        protected
        FChangeStamp : integer
        FSessionChangeStamp : integer
        FFileVersion : Integer
        FFlags : TProjectFlags
        FResources : TAbstractProjectResources
        FRunParameters : TAbstractRunParamsOptions
        function GetActiveBuildModeID : string; virtual; abstract;
        function GetFileCount : integer; virtual; abstract;
        function GetFiles ( Index : integer ) : TLazProjectFile; virtual; abstract;
        function GetMainFile : TLazProjectFile; virtual; abstract;
        function GetMainFileID : Integer; virtual; abstract;
        function GetModified : boolean; virtual; abstract;
        function GetLazBuildModes : TLazProjectBuildModes; virtual; abstract;
        function GetProjectInfoFile : string; virtual; abstract;
        function GetUseManifest : boolean; virtual; abstract;
        procedure SetActiveBuildModeID ( AValue : string ); virtual; abstract;
        procedure SetExecutableType ( const AValue : TProjectExecutableType ); virtual;
        procedure DoFlagsChanged; virtual;
        procedure SetFlags ( const AValue : TProjectFlags ); virtual;
        procedure SetMainFileID ( const AValue : Integer ); virtual; abstract;
        procedure SetModified ( const AValue : boolean ); virtual; abstract;
        procedure SetProjectInfoFile ( const NewFilename : string ); virtual; abstract;
        procedure SetProjectSessionFile ( const AValue : string ); virtual;
        procedure SetSessionModified ( const AValue : boolean ); virtual;
        procedure SetSessionStorage ( const AValue : TProjectSessionStorage ); virtual;
        procedure SetTitle ( const AValue : String ); virtual;
        procedure SetUseManifest ( AValue : boolean ); virtual; abstract;
        procedure CallProjectDirChangedHandler ( AnOldName , ANewName : String )
        public
        constructor Create ( {%H-} ProjectDescription : TProjectDescriptor ); virtual; reintroduce;
        destructor Destroy; override;
        procedure Clear; virtual;
        procedure IncreaseChangeStamp; inline;
        procedure IncreaseSessionChangeStamp; inline;
        function IsVirtual : boolean; virtual; abstract;
        function CreateProjectFile ( const Filename : string ) : TLazProjectFile; virtual; abstract;
        procedure AddFile ( ProjectFile : TLazProjectFile ; AddToProjectUsesClause : boolean ); virtual; abstract;
        procedure RemoveUnit ( Index : integer ; RemoveFromUsesSection : boolean = true ); virtual; abstract;
        procedure AddSrcPath ( const SrcPathAddition : string ); virtual; abstract;
        procedure AddPackageDependency ( const PackageName : string ); virtual; abstract;
        function RemovePackageDependency ( const PackageName : string ) : boolean; virtual; abstract;
        procedure ClearModifieds ( ClearUnits : boolean )
        function FindFile ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile; virtual; abstract;
        procedure UpdateExecutableType; virtual; abstract;
        function GetShortFilename ( const Filename : string ; UseUp : boolean ) : string; virtual; abstract;
        {TCodeBuffer}
        function GetMainUnitSource : Pointer; virtual; abstract;
        procedure ConvertToLPIFilename ( var AFilename : string ); virtual; abstract;
        procedure ConvertFromLPIFilename ( var AFilename : string ); virtual; abstract;
        procedure LoadDefaultIcon; virtual;
        function GetFPDocPackageName : string
        // Title with macros resolved
        function GetTitle : string; virtual; abstract;
        function GetDefaultTitle : string
        // extract name from lpi file name
        function GetTitleOrName : string
        // GetTitle, if this is '' then GetDefaultTitle
        function UnitWithFilename ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile; virtual; abstract;
        public
        property ActiveBuildModeID : string read GetActiveBuildModeID write SetActiveBuildModeID
        property ChangeStamp : integer read FChangeStamp
        property SessionChangeStamp : integer read FSessionChangeStamp
        property Files [ Index : integer ] : TLazProjectFile read GetFiles
        property FileCount : integer read GetFileCount
        property MainFileID : Integer read GetMainFileID write SetMainFileID
        property MainFile : TLazProjectFile read GetMainFile
        property Title : String read FTitle write SetTitle
        property Scaled : Boolean read FScaled write SetScaled
        property FileVersion : Integer read FFileVersion
        property Flags : TProjectFlags read FFlags write SetFlags
        property ExecutableType : TProjectExecutableType read FExecutableType write SetExecutableType
        // read from MainFile, not saved to lpi
        property ProjectInfoFile : string read GetProjectInfoFile write SetProjectInfoFile
        property ProjectSessionFile : string read FProjectSessionFile write SetProjectSessionFile
        property LazBuildModes : TLazProjectBuildModes read GetLazBuildModes
        property SessionStorage : TProjectSessionStorage read FSessionStorage write SetSessionStorage
        // project data (not units, session), units have their own Modified
        property Modified : boolean read GetModified write SetModified
        // project session data (not units, data), units have their own SessionModified
        property SessionModified : boolean read FSessionModified write SetSessionModified
        property FPDocPaths : string read FFPDocPaths write SetFPDocPaths
        property FPDocPackageName : string read FFPDocPackageName write SetFPDocPackageName
        property CleanOutputFileMask : string read FCleanOutputFileMask write SetCleanOutputFileMask
        // saved in session
        property CleanSourcesFileMask : string read FCleanSourcesFileMask write SetCleanSourcesFileMask
        // saved in session
        property CustomData : TStringToStringTree read FCustomData
        // for machine unspecific data, e.g. x-platform
        property CustomSessionData : TStringToStringTree read FCustomSessionData
        // for machine specific data
        property UseAppBundle : Boolean read FUseAppBundle write SetUseAppBundle
        property NSPrincipalClass : string read FNSPrincipalClass write SetNSPrincipalClass
        property Resources : TAbstractProjectResources read FResources
        property UseManifest : boolean read GetUseManifest write SetUseManifest
        property RunParameters : TAbstractRunParamsOptions read FRunParameters

    TLazProjectClass = class of TLazProject

    TAbstractIDEProjectOptions = class ( TAbstractIDEOptions ):
        public
        function GetProject : TLazProject; virtual; abstract;

    { TProjectDescriptors }

    TProjectDescriptors = class ( TPersistent ):
        protected
        function GetItems ( Index : integer ) : TProjectDescriptor; virtual; abstract;
        public
        function Count : integer; virtual; abstract;
        function GetUniqueName ( const Name : string ) : string; virtual; abstract;
        function IndexOf ( const Name : string ) : integer; virtual; abstract;
        function IndexOf ( Descriptor : TProjectDescriptor ) : integer; virtual; abstract;
        function FindByName ( const Name : string ) : TProjectDescriptor; virtual; abstract;
        procedure RegisterDescriptor ( Descriptor : TProjectDescriptor ); virtual; abstract;
        procedure UnregisterDescriptor ( Descriptor : TProjectDescriptor ); virtual; abstract;
        public
        property Items [ Index : integer ] : TProjectDescriptor read GetItems
        default
    TProjectDescriptorsClass = class of TProjectDescriptors

var
    ProjectDescriptors : TProjectDescriptors
    // will be set by the IDE

function ProjectDescriptorApplication : TProjectDescriptor
function ProjectDescriptorProgram : TProjectDescriptor
function ProjectDescriptorConsoleApplication : TProjectDescriptor
function ProjectDescriptorLibrary : TProjectDescriptor
function ProjectDescriptorCustomProgram : TProjectDescriptor
function ProjectDescriptorEmptyProject : TProjectDescriptor

const
    DefaultProjectNoApplicationFlags = [ pfSaveClosedUnits , pfMainUnitIsPascalSource , pfMainUnitHasUsesSectionForAllUnits , pfRunnable , pfLRSFilesInOutputDirectory , pfSaveJumpHistory , pfSaveFoldState ]
    DefaultProjectFlags = DefaultProjectNoApplicationFlags + [ pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement , pfCompatibilityMode ]

function ProjectFlagsToStr ( Flags : TProjectFlags ) : string
function StrToProjectSessionStorage ( const s : string ) : TProjectSessionStorage
function CompilationExecutableTypeNameToType ( const s : string ) : TCompilationExecutableType

procedure RegisterProjectFileDescriptor ( FileDesc : TProjectFileDescriptor )
procedure RegisterProjectDescriptor ( ProjDesc : TProjectDescriptor )
procedure RegisterProjectFileDescriptor ( FileDesc : TProjectFileDescriptor ; const ACategory : String ; DefaultCreateFlag : TNewIDEItemFlag = niifCopy ; const AllowedCreateFlags : TNewIDEItemFlags = [ niifCopy ] )
procedure RegisterProjectDescriptor ( ProjDesc : TProjectDescriptor ; const ACategory : String ; DefaultCreateFlag : TNewIDEItemFlag = niifCopy ; const AllowedCreateFlags : TNewIDEItemFlags = [ niifCopy ] )

{ Call to register a custom form class with the IDE

  RegisterForm parameters:

  Package: The name of the package containing your custom form
  FormClass: The class type of your custom form
  Category: The group under which your form class apears in the New... dialog
  Caption: The name of your form class as it appears in the New... dialog
  Description: A brief summary of your form class as it appears in the New... dialog
  Units: A list of units to add the uses clause of a unit with your form class
    (Typically just the name of the unit defining your form class) }
{procedure RegisterForm(const Package: string; FormClass: TCustomFormClass;
  const Category, Caption, Description, Units: string);
}

type
    TLazProjectNotifyHandler = procedure ( ASender : TLazProject ) of object
    TLazProjectDirectoryChangedHandler = procedure ( ASender : TLazProject ; AnOldName , ANewName : String ) of object
    TLazProjectFileRenamedChangedHandler = procedure ( ASender : TLazProjectFile ; AnOldName , ANewName : String ) of object

    { TGlobalLazProjectHooks }

    TGlobalLazProjectHooks = class:
        private
        class var
        TheInstance : TGlobalLazProjectHooks
        private
        type
            TNewProjectList = specialize TFPGList < TLazProjectNotifyHandler >
            TDirChangedList = specialize TFPGList < TLazProjectDirectoryChangedHandler >
            TFileNameChangedList = specialize TFPGList < TLazProjectFileRenamedChangedHandler >
        private
        FNewProjectList : TNewProjectList
        FDirChangedList : TDirChangedList
        FFileNameChangedList : TFileNameChangedList
        protected
        procedure CallNewProjectHandler ( ASender : TLazProject )
        procedure CallProjectDirectoryChangedHandler ( ASender : TLazProject ; AnOldName , ANewName : String )
        procedure CallProjectFileRenamedHandler ( ASender : TLazProjectFile ; AnOldName , ANewName : String )
        public
        destructor Destroy; override;
        procedure RegisterNewProjectHandler ( AHandler : TLazProjectNotifyHandler )
        procedure UnregisterNewProjectHandler ( AHandler : TLazProjectNotifyHandler )
        procedure RegisterProjectDirectoryChangedHandler ( AHandler : TLazProjectDirectoryChangedHandler )
        procedure UnregisterProjectDirectoryChangedHandler ( AHandler : TLazProjectDirectoryChangedHandler )
        procedure RegisterProjectFileRenamedHandler ( AHandler : TLazProjectFileRenamedChangedHandler )
        procedure UnregisterProjectFileRenamedHandler ( AHandler : TLazProjectFileRenamedChangedHandler )

function GetGlobalLazProjectHooks : TGlobalLazProjectHooks

function GetLazProject1 : TLazProject; inline;
procedure SetLazProject1 ( AProject : TLazProject ); inline;
property LazProject1 : TLazProject read GetLazProject1 write SetLazProject1

property GlobalLazProjectHooks : TGlobalLazProjectHooks read GetGlobalLazProjectHooks

implementation
var
    TheLazProject1 : TLazProject = nil
    // the main project

procedure RegisterProjectFileDescriptor ( FileDesc : TProjectFileDescriptor ):
    RegisterProjectFileDescriptor ( FileDesc , FileDescGroupName )

procedure RegisterProjectFileDescriptor ( FileDesc : TProjectFileDescriptor ; const ACategory : String ; DefaultCreateFlag : TNewIDEItemFlag ; const AllowedCreateFlags : TNewIDEItemFlags ):
    var
        NewItemFile : TNewItemProjectFile
    ProjectFileDescriptors . RegisterFileDescriptor ( FileDesc )
    if FileDesc . VisibleInNewDialog then:
        NewItemFile := TNewItemProjectFile . Create ( FileDesc . Name , DefaultCreateFlag , AllowedCreateFlags )
        NewItemFile . Descriptor := FileDesc
        RegisterNewDialogItem ( ACategory , NewItemFile )

procedure RegisterProjectDescriptor ( ProjDesc : TProjectDescriptor ):
    RegisterProjectDescriptor ( ProjDesc , ProjDescGroupName )

procedure RegisterProjectDescriptor ( ProjDesc : TProjectDescriptor ; const ACategory : String ; DefaultCreateFlag : TNewIDEItemFlag ; const AllowedCreateFlags : TNewIDEItemFlags ):
    var
        NewItemProject : TNewItemProject
    ProjectDescriptors . RegisterDescriptor ( ProjDesc )
    if ProjDesc . VisibleInNewDialog then:
        NewItemProject := TNewItemProject . Create ( ProjDesc . Name , DefaultCreateFlag , AllowedCreateFlags )
        NewItemProject . Descriptor := ProjDesc
        RegisterNewDialogItem ( ACategory , NewItemProject )

function FileDescriptorUnit : TProjectFileDescriptor:
    Result := ProjectFileDescriptors . FindByName ( FileDescNamePascalUnit )

function FileDescriptorForm : TProjectFileDescriptor:
    Result := ProjectFileDescriptors . FindByName ( FileDescNameLCLForm )

function FileDescriptorDatamodule : TProjectFileDescriptor:
    Result := ProjectFileDescriptors . FindByName ( FileDescNameDatamodule )

function FileDescriptorText : TProjectFileDescriptor:
    Result := ProjectFileDescriptors . FindByName ( FileDescNameText )

function ProjectDescriptorApplication : TProjectDescriptor:
    Result := ProjectDescriptors . FindByName ( ProjDescNameApplication )

function ProjectDescriptorProgram : TProjectDescriptor:
    Result := ProjectDescriptors . FindByName ( ProjDescNameProgram )

function ProjectDescriptorConsoleApplication : TProjectDescriptor:
    Result := ProjectDescriptors . FindByName ( ProjDescNameConsoleApplication )

function ProjectDescriptorLibrary : TProjectDescriptor:
    Result := ProjectDescriptors . FindByName ( ProjDescNameLibrary )

function ProjectDescriptorCustomProgram : TProjectDescriptor:
    Result := ProjectDescriptors . FindByName ( ProjDescNameCustomProgram )

function ProjectDescriptorEmptyProject : TProjectDescriptor:
    Result := ProjectDescriptors . FindByName ( ProjDescNameEmpty )

function ProjectFlagsToStr ( Flags : TProjectFlags ) : string:
    var
        f : TProjectFlag
    Result := ''
    for f := Low ( TProjectFlag ) to High ( TProjectFlag ) do:
        if f in Flags then:
            if Result = '' then:
                Result := Result + ','
            Result := Result + ProjectFlagNames [ f ]

function StrToProjectSessionStorage ( const s : string ) : TProjectSessionStorage:
    for Result := Low ( TProjectSessionStorage ) to High ( TProjectSessionStorage ) do:
        if CompareText ( s , ProjectSessionStorageNames [ Result ] ) = 0 then:
            exit
    Result := pssInProjectInfo

function CompilationExecutableTypeNameToType ( const s : string ) : TCompilationExecutableType:
    for Result := Low ( TCompilationExecutableType ) to High ( TCompilationExecutableType ) do:
        if CompareText ( s , CompilationExecutableTypeNames [ Result ] ) = 0 then:
            exit
    Result := cetProgram

{ TAbstractRunParamsOptionsMode }

constructor TAbstractRunParamsOptionsMode . Create ( const AName : string ):
    inherited Create

    fName := AName
    fUserOverrides := TStringList . Create

    Clear

procedure TAbstractRunParamsOptionsMode . AssignTo ( Dest : TPersistent ):
    var
        ADest : TAbstractRunParamsOptionsMode
    if Dest is TAbstractRunParamsOptionsMode then:
        ADest := TAbstractRunParamsOptionsMode ( Dest )

        ADest . HostApplicationFilename := HostApplicationFilename
        ADest . CmdLineParams := CmdLineParams
        ADest . UseDisplay := UseDisplay
        ADest . UseLaunchingApplication := UseLaunchingApplication
        ADest . LaunchingApplicationPathPlusParams := LaunchingApplicationPathPlusParams
        ADest . WorkingDirectory := WorkingDirectory
        ADest . Display := Display
        ADest . UseConsoleWinPos := UseConsoleWinPos
        ADest . UseConsoleWinSize := UseConsoleWinSize
        ADest . UseConsoleWinBuffer := UseConsoleWinBuffer
        ADest . ConsoleWinPos := ConsoleWinPos
        ADest . ConsoleWinSize := ConsoleWinSize
        ADest . ConsoleWinBuffer := ConsoleWinBuffer
        // Redirect
        ADest . FRedirectStdIn := FRedirectStdIn
        ADest . FRedirectStdOut := FRedirectStdOut
        ADest . FRedirectStdErr := FRedirectStdErr
        ADest . FFileNameStdIn := FFileNameStdIn
        ADest . FFileNameStdOut := FFileNameStdOut
        ADest . FFileNameStdErr := FFileNameStdErr
        // Console
        ADest . FConsoleMode := FConsoleMode
        ADest . FIdeDbgConsoleId := FIdeDbgConsoleId

        ADest . UserOverrides . Assign ( UserOverrides )
        ADest . IncludeSystemVariables := IncludeSystemVariables
    else:
        inherited AssignTo ( Dest )

procedure TAbstractRunParamsOptionsMode . Clear:
    // local options
    fHostApplicationFilename := ''
    fCmdLineParams := ''
    fUseLaunchingApplication := False
    fLaunchingApplicationPathPlusParams := ''
    // TODO: guess are we under gnome or kde so query for gnome-terminal or konsole.
    fWorkingDirectory := ''
    fUseDisplay := False
    fDisplay := ':0'
    FUseConsoleWinPos := False
    FUseConsoleWinSize := False
    FUseConsoleWinBuffer := False
    FConsoleWinPos := Default ( TPoint )
    FConsoleWinSize := Default ( TPoint )
    FConsoleWinBuffer := Default ( TPoint )
    // Redirect
    FRedirectStdIn := rprOff
    FRedirectStdOut := rprOff
    FRedirectStdErr := rprOff
    FFileNameStdIn := ''
    FFileNameStdOut := ''
    FFileNameStdErr := ''
    // Console
    FConsoleMode := rpcmOsConsole
    FIdeDbgConsoleId := RunParamsConsoleIdDefault

    // environment options
    fUserOverrides . Clear
    fIncludeSystemVariables := False

destructor TAbstractRunParamsOptionsMode . Destroy:
    fUserOverrides . Free

    inherited Destroy

{ TAbstractRunParamsOptions }

// inline
function TAbstractRunParamsOptions . GetMode ( AIndex : Integer ) : TAbstractRunParamsOptionsMode:
    Result := TAbstractRunParamsOptionsMode ( fModes [ AIndex ] )

constructor TAbstractRunParamsOptions . Create:
    inherited Create

    fModes := TObjectList . Create ( True )

function TAbstractRunParamsOptions . Add ( const AName : string ) : TAbstractRunParamsOptionsMode:
    if Find ( AName ) <> nil then:
        raise Exception . CreateFmt ( 'RunParams Options: mode "%s" already exists.' , [ AName ] )
    Result := CreateMode ( AName )
    fModes . Add ( Result )

procedure TAbstractRunParamsOptions . AssignTo ( Dest : TPersistent ):
    var
        ADest : TAbstractRunParamsOptions
        I : Integer
    if Dest is TAbstractRunParamsOptions then:
        ADest := TAbstractRunParamsOptions ( Dest )
        ADest . Clear
        for I := 0 to Count - 1 do:
            ADest . Add ( Modes [ I ] . Name ) . Assign ( Modes [ I ] )
    else:
        inherited AssignTo ( Dest )

procedure TAbstractRunParamsOptions . SetActiveModeName ( const AValue : string ):
    fActiveModeName := AValue

procedure TAbstractRunParamsOptions . Clear:
    ActiveModeName := ''
    fModes . Clear

procedure TAbstractRunParamsOptions . Delete ( const AIndex : Integer ):
    if CompareText ( Modes [ AIndex ] . Name , ActiveModeName ) = 0 then:
        ActiveModeName := ''
    fModes . Delete ( aIndex )

destructor TAbstractRunParamsOptions . Destroy:
    FreeAndNil ( fModes )
    inherited Destroy

function TAbstractRunParamsOptions . Find ( const AName : string ) : TAbstractRunParamsOptionsMode:
    var
        I : Integer
    if AName = '' then:
        exit ( nil )
    for I := 0 to Count - 1 do:
        if CompareText ( Modes [ I ] . Name , AName ) = 0 then:
            Exit ( Modes [ I ] )
    Result := nil

function TAbstractRunParamsOptions . GetCount : Integer:
    Result := fModes . Count

function TAbstractRunParamsOptions . GetOrCreate ( const AName : string ) : TAbstractRunParamsOptionsMode:
    Result := Find ( aName )
    if Result = nil then:
        Result := Add ( AName )

{ TLazProjectBuildModes }

function TLazProjectBuildModes . IndexOf ( anIdentifier : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( CompareText ( BuildModes [ Result ] . Identifier , anIdentifier ) <> 0 ) do:
        dec ( Result )

{ TProjectFileDescriptor }

procedure TProjectFileDescriptor . SetResourceClass ( const AValue : TPersistentClass ):
    if FResourceClass = AValue then:
        exit
    FResourceClass := AValue
    FIsComponent := ( FResourceClass <> nil ) and ( FResourceClass . InheritsFrom ( TComponent ) )
    if FResourceClass = nil then:
        FDefaultResourceName := ''
    else:
        FDefaultResourceName := copy ( FResourceClass . ClassName , 2 , length ( FResourceClass . ClassName ) - 1 ) + '1'

procedure TProjectFileDescriptor . SetDefaultFileExt ( const AValue : string ):
    FDefaultFileExt := AValue

procedure TProjectFileDescriptor . SetDefaultResFileExt ( const AValue : string ):
    FDefaultResFileExt := AValue

procedure TProjectFileDescriptor . SetDefaultSourceName ( const AValue : string ):
    FDefaultSourceName := AValue

procedure TProjectFileDescriptor . SetRequiredPackages ( const AValue : string ):
    FRequiredPackages := AValue

procedure TProjectFileDescriptor . SetDefaultFilename ( const AValue : string ):
    if FDefaultFilename = AValue then:
        exit
    FDefaultFilename := AValue
    DefaultFileExt := ExtractFileExt ( FDefaultFilename )
    FIsPascalUnit := FilenameHasPascalExt ( DefaultFileExt )

procedure TProjectFileDescriptor . SetName ( const AValue : string ):
    FName := AValue

constructor TProjectFileDescriptor . Create:
    FReferenceCount := 1
    DefaultResFileExt := '.lrs'
    AddToProject := true
    VisibleInNewDialog := true

function TProjectFileDescriptor . GetLocalizedName : string:
    Result := Name

function TProjectFileDescriptor . GetLocalizedDescription : string:
    Result := GetLocalizedName

function TProjectFileDescriptor . GetResourceSource ( const ResourceName : string ) : string:
    // This function can override the automatic creation of the .lfm file source.
    Result := ''
    // if empty, the IDE will create the source automatically

procedure TProjectFileDescriptor . Release:
    //debugln('TProjectFileDescriptor.Release A ',Name,' ',dbgs(FReferenceCount));
    if FReferenceCount <= 0 then:
        raise Exception . Create ( '' )
    dec ( FReferenceCount )
    if FReferenceCount = 0 then:
        Free

procedure TProjectFileDescriptor . Reference:
    inc ( FReferenceCount )

function TProjectFileDescriptor . CheckOwner ( Quiet : boolean ) : TModalResult:
    Result := mrOk

function TProjectFileDescriptor . CreateSource ( const aFilename , aSourceName , aResourceName : string ) : string:
    Result := ''

procedure TProjectFileDescriptor . UpdateDefaultPascalFileExtension ( const DefPasExt : string ):
    if DefPasExt = '' then:
        exit
    if FilenameHasPascalExt ( DefaultFileExt ) then:
        DefaultFileExt := DefPasExt
    if FilenameHasPascalExt ( DefaultFilename ) then:
        DefaultFilename := ChangeFileExt ( DefaultFilename , DefPasExt )

function TProjectFileDescriptor . Init ( var NewFilename : string ; NewOwner : TObject ; var NewSource : string ; Quiet : boolean ) : TModalResult:
    Result := mrOk

function TProjectFileDescriptor . Initialized ( NewFile : TLazProjectFile ) : TModalResult:
    if NewFile = nil then:
    Result := mrOk

procedure TProjectFileDescriptor . EditorCreated ( NewFile : TLazProjectFile ):
    if NewFile = nil then:

procedure TProjectFileDescriptor . DesignerCreated ( NewFile : TLazProjectFile ):
    if NewFile = nil then:

{ TFileDescPascalUnit }

constructor TFileDescPascalUnit . Create:
    inherited Create
    Name := FileDescNamePascalUnit
    DefaultFilename := 'unit.pas'
    DefaultSourceName := 'Unit1'
    IsPascalUnit := true

function TFileDescPascalUnit . CreateSource ( const aFilename , aSourceName , aResourceName : string ) : string:
    const
        LE = LineEnding
    Result := 'unit ' + aSourceName + ';' + LE + LE + GetUnitDirectives + LE + LE + 'interface' + LE + LE + 'uses' + LE + ' ' + GetInterfaceUsesSection + ';' + LE + LE + GetInterfaceSource ( aFilename , aSourceName , aResourceName ) + 'implementation' + LE + LE + GetImplementationSource ( aFilename , aSourceName , aResourceName ) + 'end.' + LE + LE

function TFileDescPascalUnit . GetLocalizedName : string:
    Result := lirsUnit

function TFileDescPascalUnit . GetLocalizedDescription : string:
    Result := lisCreateANewPascalUnit

function TFileDescPascalUnit . GetUnitDirectives : string:
    Result := '{$mode objfpc}{$H+}'
    if Owner is TLazProject then:
        Result := CompilerOptionsToUnitDirectives ( Owner . LazCompilerOptions )

function TFileDescPascalUnit . GetInterfaceUsesSection : string:
    Result := 'Classes, SysUtils'

function TFileDescPascalUnit . GetInterfaceSource ( const aFilename , aSourceName , aResourceName : string ) : string:
    Result := ''

function TFileDescPascalUnit . GetImplementationSource ( const aFilename , aSourceName , aResourceName : string ) : string:
    Result := ''

function TFileDescPascalUnit . CheckOwner ( Quiet : boolean ) : TModalResult:
    Result := inherited CheckOwner ( Quiet )
    if Result <> mrOK then:
        exit
    if Owner = nil then:
        exit
    if Assigned ( CheckCompOptsAndMainSrcForNewUnitEvent ) then:
        if Owner is TLazProject then:
            Result := CheckCompOptsAndMainSrcForNewUnitEvent ( Owner . LazCompilerOptions )

class function TFileDescPascalUnit . CompilerOptionsToUnitDirectives ( CompOpts : TLazCompilerOptions ) : string:
    var
        SyntaxMode : String
    Result := '{$mode objfpc}{$H+}'
    if CompOpts = nil then:
        exit
    SyntaxMode := CompOpts . SyntaxMode
    if SyntaxMode <> '' then:
        Result := '{$mode ' + SyntaxMode + '}'
        if CompOpts . UseAnsiStrings and ( CompareText ( SyntaxMode , 'Delphi' ) <> 0 ) then:
            Result := Result + '{$H+}'

{ TFileDescPascalUnitWithResource }

function TFileDescPascalUnitWithResource . GetResourceType : TProjResourceType:
    Result := rtRes

constructor TFileDescPascalUnitWithResource . Create:
    inherited Create
    FDeclareClassVariable := True

function TFileDescPascalUnitWithResource . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection
    if GetResourceType = rtLRS then:
        Result := Result + ', LResources'

function TFileDescPascalUnitWithResource . GetInterfaceSource ( const Filename , SourceName , ResourceName : string ) : string:
    const
        LE = LineEnding
    Result := 'type' + LE + ' T' + ResourceName + ' = class(' + ResourceClass . ClassName + ')' + LE + ' private' + LE + LE + ' public' + LE + LE + ' end;' + LE + LE

    if DeclareClassVariable then:
        Result := Result + 'var' + LE + ' ' + ResourceName + ': T' + ResourceName + ';' + LE + LE

function TFileDescPascalUnitWithResource . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    const
        LE = LineEnding
    var
        ResourceFilename : String
    case GetResourceType of:
        rtLRS:
            ResourceFilename := TrimFilename ( ExtractFilenameOnly ( Filename ) + DefaultResFileExt )
            Result := 'initialization' + LE + ' {$I ' + ResourceFilename + '}' + LE + LE
        rtRes:
            Result := '{$R *.lfm}' + LE + LE
        else:
            Result := ''

{ TProjectDescriptor }

procedure TProjectDescriptor . SetFlags ( const AValue : TProjectFlags ):
    FFlags := AValue

function TProjectDescriptor . DoInitDescriptor : TModalResult:
    Result := mrOk

procedure TProjectDescriptor . SetName ( const AValue : string ):
    if FName = AValue then:
        exit
    FName := AValue

constructor TProjectDescriptor . Create:
    FReferenceCount := 1
    FFlags := DefaultProjectFlags
    fVisibleInNewDialog := true
    FDefaultExt := '.pas'

function TProjectDescriptor . GetLocalizedName : string:
    Result := Name

function TProjectDescriptor . GetLocalizedDescription : string:
    Result := GetLocalizedName

procedure TProjectDescriptor . Release:
    //debugln('TProjectDescriptor.Release A ',Name,' ',dbgs(FReferenceCount));
    if FReferenceCount = 0 then:
        raise Exception . Create ( '' )
    dec ( FReferenceCount )
    if FReferenceCount = 0 then:
        Free

procedure TProjectDescriptor . Reference:
    inc ( FReferenceCount )

function TProjectDescriptor . InitDescriptor : TModalResult:
    Result := DoInitDescriptor

function TProjectDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    AProject . Title := 'project1'
    AProject . Flags := Flags
    Result := mrOk

function TProjectDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := mrOk

{ TLazProjectBuildMode }

function TLazProjectBuildMode . GetModified : boolean:
    Result := fSavedChangeStamp <> FChangeStamp

procedure TLazProjectBuildMode . SetIdentifier ( AValue : string ):
    // A GUI etc. must prevent an empty name.
    //Assert(AValue<>'', 'TLazProjectBuildMode.SetIdentifier: BuildMode must have a name.');
    if FIdentifier = AValue then:
        exit
    FIdentifier := AValue
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TLazProjectBuildMode.SetIdentifier ' , AValue ] )
    {$ENDIF}
    IncreaseChangeStamp

procedure TLazProjectBuildMode . SetInSession ( AValue : boolean ):
    if FInSession = AValue then:
        exit
    FInSession := AValue
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TLazProjectBuildMode.SetInSession ' , AValue ] )
    {$ENDIF}
    IncreaseChangeStamp

procedure TLazProjectBuildMode . OnItemChanged ( Sender : TObject ):
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TLazProjectBuildMode.OnItemChanged ' , DbgSName ( Sender ) ] )
    {$ENDIF}
    IncreaseChangeStamp

procedure TLazProjectBuildMode . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStamp
    else:
        fSavedChangeStamp := FChangeStamp
        LazCompilerOptions . Modified := false

constructor TLazProjectBuildMode . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fOnChanged := TMethodList . Create
    FChangeStamp := LUInvalidChangeStamp64
    fSavedChangeStamp := FChangeStamp

destructor TLazProjectBuildMode . Destroy:
    FreeAndNil ( fOnChanged )
    inherited Destroy

procedure TLazProjectBuildMode . IncreaseChangeStamp:
    {$IFDEF VerboseIDEModified}
    if not Modified then:
        debugln ( [ 'TLazProjectBuildMode.IncreaseChangeStamp ' ] )
    {$ENDIF}
    LUIncreaseChangeStamp64 ( FChangeStamp )
    if fOnChanged <> nil then:
        fOnChanged . CallNotifyEvents ( Self )

procedure TLazProjectBuildMode . AddOnChangedHandler ( const Handler : TNotifyEvent ):
    fOnChanged . Add ( TMethod ( Handler ) )

procedure TLazProjectBuildMode . RemoveOnChangedHandler ( const Handler : TNotifyEvent ):
    fOnChanged . Remove ( TMethod ( Handler ) )

{ TLazProject }

procedure TLazProject . SetFlags ( const AValue : TProjectFlags ):
    if FFlags = AValue then:
        exit
    FFlags := AValue
    Modified := true
    DoFlagsChanged

procedure TLazProject . SetSessionStorage ( const AValue : TProjectSessionStorage ):
    if FSessionStorage = AValue then:
        exit
    FSessionStorage := AValue
    Modified := true

procedure TLazProject . SetSessionModified ( const AValue : boolean ):
    if FSessionModified = AValue then:
        exit
    FSessionModified := AValue

procedure TLazProject . SetProjectSessionFile ( const AValue : string ):
    if FProjectSessionFile = AValue then:
        exit
    FProjectSessionFile := AValue
    SessionModified := true

procedure TLazProject . SetScaled ( const AScaled : Boolean ):
    if FScaled = aScaled then:
        Exit
    FScaled := aScaled
    Modified := true

procedure TLazProject . SetFPDocPaths ( const AValue : string ):
    if FFPDocPaths = AValue then:
        exit
    FFPDocPaths := AValue
    Modified := true

procedure TLazProject . SetNSPrincipalClass ( AValue : string ):
    if FNSPrincipalClass = AValue then:
        Exit
    FNSPrincipalClass := AValue
    Modified := True

procedure TLazProject . SetUseAppBundle ( AValue : Boolean ):
    if FUseAppBundle = AValue then:
        Exit
    FUseAppBundle := AValue
    Modified := true

procedure TLazProject . SetCleanOutputFileMask ( const AValue : string ):
    if FCleanOutputFileMask = AValue then:
        exit
    FCleanOutputFileMask := AValue
    SessionModified := true

procedure TLazProject . SetCleanSourcesFileMask ( const AValue : string ):
    if FCleanSourcesFileMask = AValue then:
        exit
    FCleanSourcesFileMask := AValue
    SessionModified := true

procedure TLazProject . SetFPDocPackageName ( AValue : string ):
    if FFPDocPackageName = AValue then:
        Exit
    FFPDocPackageName := AValue
    Modified := true

procedure TLazProject . SetExecutableType ( const AValue : TProjectExecutableType ):
    if FExecutableType = AValue then:
        exit
    FExecutableType := AValue
    // not saved to lpi, so do not set Modified

procedure TLazProject . DoFlagsChanged:
    //

procedure TLazProject . SetTitle ( const AValue : String ):
    if FTitle = AValue then:
        exit
    FTitle := AValue
    Modified := true

procedure TLazProject . CallProjectDirChangedHandler ( AnOldName , ANewName : String ):
    if TGlobalLazProjectHooks . TheInstance <> nil then:
        GlobalLazProjectHooks . TheInstance . CallProjectDirectoryChangedHandler ( Self , AnOldName , ANewName )

constructor TLazProject . Create ( ProjectDescription : TProjectDescriptor ):
    inherited Create ( nil )
    FSessionStorage := DefaultNewProjectSessionStorage
    FCleanOutputFileMask := DefaultProjectCleanOutputFileMask
    FCleanSourcesFileMask := DefaultProjectCleanSourcesFileMask
    FCustomData := TStringToStringTree . Create ( true )
    FCustomSessionData := TStringToStringTree . Create ( true )

destructor TLazProject . Destroy:
    if TheLazProject1 = Self then:
        TheLazProject1 := nil
    FreeAndNil ( FCustomData )
    FreeAndNil ( FCustomSessionData )
    inherited Destroy

procedure TLazProject . Clear:
    FCleanOutputFileMask := DefaultProjectCleanOutputFileMask
    FCleanSourcesFileMask := DefaultProjectCleanSourcesFileMask
    FCustomData . Clear
    FCustomSessionData . Clear
    FExecutableType := petNone
    FTitle := ''
    FSessionStorage := DefaultNewProjectSessionStorage
    FFPDocPaths := ''
    FFPDocPackageName := ''

procedure TLazProject . ClearModifieds ( ClearUnits : boolean ):
    var
        i : Integer
    Modified := false
    SessionModified := false
    if ClearUnits then:
        for i := 0 to FileCount - 1 do:
            Files [ i ] . ClearModifieds

procedure TLazProject . LoadDefaultIcon:

function TLazProject . GetFPDocPackageName : string:
    if FPDocPackageName <> '' then:
        Result := FPDocPackageName
    else:
        Result := ExtractFileNameOnly ( ProjectInfoFile )

function TLazProject . GetDefaultTitle : string:
    Result := ExtractFileNameOnly ( ProjectInfoFile )

function TLazProject . GetTitleOrName : string:
    Result := GetTitle
    if Result = '' then:
        Result := GetDefaultTitle

procedure TLazProject . IncreaseChangeStamp:
    LUIncreaseChangeStamp ( FChangeStamp )

procedure TLazProject . IncreaseSessionChangeStamp:
    LUIncreaseChangeStamp ( FSessionChangeStamp )

{
constructor TLazUnitEditorInfo.Create(aUnitInfo: TLazProjectFile);
begin
  FUnitInfo:=aUnitInfo;
end;

constructor TLazUnitEditorInfoList.Create(aUnitInfo: TLazProjectFile);
begin
  FUnitInfo:=aUnitInfo;
end;
}
{ TLazProjectFile }

procedure TLazProjectFile . SetIsPartOfProject ( const AValue : boolean ):
    FIsPartOfProject := AValue

procedure TLazProjectFile . CallProjectFileRenamedHandler ( AnOldName , ANewName : String ):
    if TGlobalLazProjectHooks . TheInstance <> nil then:
        GlobalLazProjectHooks . TheInstance . CallProjectFileRenamedHandler ( Self , AnOldName , ANewName )

constructor TLazProjectFile . Create:
    FCustomData := TStringToStringTree . Create ( true )
    FCustomSessionData := TStringToStringTree . Create ( true )

destructor TLazProjectFile . Destroy:
    FreeAndNil ( FCustomData )
    FreeAndNil ( FCustomSessionData )
    inherited Destroy

{ TNewItemProjectFile }

function TNewItemProjectFile . LocalizedName : string:
    Result := Descriptor . GetLocalizedName

function TNewItemProjectFile . Description : string:
    Result := Descriptor . GetLocalizedDescription

procedure TNewItemProjectFile . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TNewItemProjectFile then:
        FDescriptor := TNewItemProjectFile ( Source ) . Descriptor

{ TNewItemProject }

function TNewItemProject . LocalizedName : string:
    Result := Descriptor . GetLocalizedName

function TNewItemProject . Description : string:
    Result := Descriptor . GetLocalizedDescription

procedure TNewItemProject . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TNewItemProject then:
        FDescriptor := TNewItemProject ( Source ) . Descriptor

{ TCustomFormDescriptor }
{
type
  TCustomFormDescriptor = class(TFileDescPascalUnitWithResource)
  private
    FCaption: string;
    FDescription: string;
    FUnits: string;
  public
    constructor Create(const Package: string; FormClass: TCustomFormClass; const Caption, Description, Units: string); reintroduce;
    function GetResourceType: TProjResourceType; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function GetInterfaceUsesSection: string; override;
  end;

constructor TCustomFormDescriptor.Create(const Package: string; FormClass: TCustomFormClass;
  const Caption, Description, Units: string);
begin
  inherited Create;
  RequiredPackages := 'LCL;' + Package;
  ResourceClass := FormClass;
  Name := Caption;
  UseCreateFormStatements := True;
  FCaption := Caption;
  FDescription := Description;
  FUnits := Units;
end;

function TCustomFormDescriptor.GetResourceType: TProjResourceType;
begin
  Result := rtRes;
end;

function TCustomFormDescriptor.GetLocalizedName: string;
begin
  Result := FCaption;
end;

function TCustomFormDescriptor.GetLocalizedDescription: string;
begin
  Result:= FDescription;
end;

function TCustomFormDescriptor.GetInterfaceUsesSection: string;
begin
  Result := inherited GetInterfaceUsesSection
    + ', Controls, Forms,'#13#10 + '  ' + FUnits;
end;
}
{ RegisterForm }
{
procedure RegisterForm(const Package: string; FormClass: TCustomFormClass;
  const Category, Caption, Description, Units: string);
begin
  RegisterNoIcon([FormClass]);
  if NewIDEItems.IndexOf(Category) < 0 then
    RegisterNewItemCategory(TNewIDEItemCategory.Create(Category));
  RegisterProjectFileDescriptor(TCustomFormDescriptor.Create(Package, FormClass,
    Caption, Description, Units), Category);
end;
}

{ TGlobalLazProjectHooks }

function GetGlobalLazProjectHooks : TGlobalLazProjectHooks:
    if TGlobalLazProjectHooks . TheInstance = nil then:
        TGlobalLazProjectHooks . TheInstance := TGlobalLazProjectHooks . Create
    Result := TGlobalLazProjectHooks . TheInstance

function GetLazProject1 : TLazProject:
    Result := TheLazProject1

procedure SetLazProject1 ( AProject : TLazProject ):
    TheLazProject1 := AProject
    if TGlobalLazProjectHooks . TheInstance <> nil then:
        GlobalLazProjectHooks . CallNewProjectHandler ( TheLazProject1 )

procedure TGlobalLazProjectHooks . CallNewProjectHandler ( ASender : TLazProject ):
    var
        i : Integer
        h : TLazProjectNotifyHandler
    if FNewProjectList = nil then:
        exit
    i := FNewProjectList . Count - 1
    while i >= 0 do:
        h := FNewProjectList [ i ]
        h ( ASender )
        dec ( i )

procedure TGlobalLazProjectHooks . CallProjectDirectoryChangedHandler ( ASender : TLazProject ; AnOldName , ANewName : String ):
    var
        i : Integer
        h : TLazProjectDirectoryChangedHandler
    if FDirChangedList = nil then:
        exit
    i := FDirChangedList . Count - 1
    while i >= 0 do:
        h := FDirChangedList [ i ]
        h ( ASender , AnOldName , ANewName )
        dec ( i )

procedure TGlobalLazProjectHooks . CallProjectFileRenamedHandler ( ASender : TLazProjectFile ; AnOldName , ANewName : String ):
    var
        i : Integer
        h : TLazProjectFileRenamedChangedHandler
    if FFileNameChangedList = nil then:
        exit
    i := FFileNameChangedList . Count - 1
    while i >= 0 do:
        h := FFileNameChangedList [ i ]
        h ( ASender , AnOldName , ANewName )
        dec ( i )

destructor TGlobalLazProjectHooks . Destroy:
    inherited Destroy
    FNewProjectList . Free
    FDirChangedList . Free
    FFileNameChangedList . Free

procedure TGlobalLazProjectHooks . RegisterNewProjectHandler ( AHandler : TLazProjectNotifyHandler ):
    if FNewProjectList = nil then:
        FNewProjectList := TNewProjectList . Create
    FNewProjectList . Add ( AHandler )

procedure TGlobalLazProjectHooks . UnregisterNewProjectHandler ( AHandler : TLazProjectNotifyHandler ):
    if FNewProjectList = nil then:
        exit
    FNewProjectList . Remove ( AHandler )

procedure TGlobalLazProjectHooks . RegisterProjectDirectoryChangedHandler ( AHandler : TLazProjectDirectoryChangedHandler ):
    if FDirChangedList = nil then:
        FDirChangedList := TDirChangedList . Create
    FDirChangedList . Add ( AHandler )

procedure TGlobalLazProjectHooks . UnregisterProjectDirectoryChangedHandler ( AHandler : TLazProjectDirectoryChangedHandler ):
    if FDirChangedList = nil then:
        exit
    FDirChangedList . Remove ( AHandler )

procedure TGlobalLazProjectHooks . RegisterProjectFileRenamedHandler ( AHandler : TLazProjectFileRenamedChangedHandler ):
    if FFileNameChangedList = nil then:
        FFileNameChangedList := TFileNameChangedList . Create
    FFileNameChangedList . Add ( AHandler )

procedure TGlobalLazProjectHooks . UnregisterProjectFileRenamedHandler ( AHandler : TLazProjectFileRenamedChangedHandler ):
    if FFileNameChangedList = nil then:
        exit
    FFileNameChangedList . Remove ( AHandler )

initialization
ProjectFileDescriptors := nil
finalization
GlobalLazProjectHooks . TheInstance . Free
GlobalLazProjectHooks . TheInstance := nil
end.
