{
 /***************************************************************************
                            packagesystem.pas
                            -----------------


 ***************************************************************************/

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

  Author: Mattias Gaertner

  Abstract:
    The package registration.
}
unit PackageSystem

{$mode objfpc}
{$H+}

interface

{off $DEFINE IDE_MEM_CHECK}
{$DEFINE StopOnRegError}

// FPC
// LazUtils
// codetools
// BuildIntf
// Package registration
// IdeConfig
// IdePackager
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , Contnrs , StrUtils , AVL_Tree , fpmkunit , System . UITypes , FileUtil , LazFileCache , LazLoggerBase , LazUtilities , LazFileUtils , LazUTF8 , Laz2_XMLCfg , Laz2_XMLRead , LazStringUtils , LazTracer , AvgLvlTree , FPCAdds , UTF8Process , FileProcs , DefineTemplates , CodeToolManager , CodeCache , DirectoryCacher , CTFileChksums , BasicCodeTools , NonPascalCodeTools , SourceChanger , IDEExternToolIntf , MacroDefIntf , MacroIntf , ProjectIntf , CompOptsIntf , LazMsgWorker , FppkgIntf , PackageDependencyIntf , PackageLinkIntf , PackageIntf , ComponentReg , LazarusPackageIntf , EnvironmentOpts , LazConf , TransferMacros , IDEProcs , DialogProcs , SearchPathProcs , ParsedCompilerOpts , CompilerOptions , FppkgHelper , IdeConfStrConsts , IDETranslations , IdePackagerStrConsts , PackageLinks , PackageDefs , PkgSysBasePkgs

const
    MakefileCompileVersion = 2
    // 2 : changed macro format from %() to $()

    FPCMsgIDCompiling = 3104

type
    // check if .lpk file exists
    TFindPackageFlag = ( fpfSearchInInstalledPckgs , fpfSearchInAutoInstallPckgs , fpfSearchInPckgsWithEditor , fpfSearchInLoadedPkgs , fpfSearchInPkgLinks , fpfPkgLinkMustExist , fpfIgnoreVersion )
    TFindPackageFlags = set of TFindPackageFlag

const
    fpfSearchEverywhere = [ fpfSearchInInstalledPckgs , fpfSearchInAutoInstallPckgs , fpfSearchInPckgsWithEditor , fpfSearchInPkgLinks , fpfSearchInLoadedPkgs ]
    fpfSearchAllExisting = fpfSearchEverywhere + [ fpfPkgLinkMustExist ]

type
    TPkgUninstallFlag = ( puifDoNotConfirm , puifDoNotBuildIDE )
    // write debug messsages what packages are searched and found
    TPkgVerbosityFlag = ( pvPkgSearch )
    TPkgVerbosityFlags = set of TPkgVerbosityFlag
    TPkgUninstallFlags = set of TPkgUninstallFlag
    // Events
    TShowMsgEvent = function ( aUrgency : TMessageLineUrgency ; aMsg , aSrcFilename : string ; aLineNumber , aColumn : integer ; aViewCaption : string ) : TMessageLine of object
    TPkgAddedEvent = procedure ( APackage : TLazPackage ) of object
    TPkgBeforeCompileEvent = function ( aPkgList : TFPList ) : TModalResult of object
    TPkgBuildingEvent = function ( APackage : TIDEPackage ) : TModalResult of object
    TPkgDeleteEvent = procedure ( APackage : TLazPackage ) of object
    TPkgUninstallEvent = function ( APackage : TLazPackage ; Flags : TPkgUninstallFlags ; ShowAbort : boolean ) : TModalResult of object
    TPkgTranslateEvent = procedure ( APackage : TLazPackage ) of object
    TDependencyModifiedEvent = procedure ( ADependency : TPkgDependency ) of object
    TPkgGraphEndUpdateEvent = procedure ( Sender : TObject ; GraphChanged : boolean ) of object
    TFindFPCUnitEvent = procedure ( const AUnitName , Directory : string ; var Filename : string ) of object
    TPkgDeleteAmbiguousFiles = function ( const Filename : string ) : TModalResult of object
    TOnCheckInterPkgFiles = function ( IDEObject : TObject ; PkgList : TFPList ; out FilesChanged : boolean ) : boolean of object
    TSrcEditFileIsModifiedEvent = function ( const SrcFilename : string ) : boolean of object

    { TLazPkgGraphBuildItem }

    TLazPkgGraphBuildItem = class ( TComponent ):
        private
        FLazPackage : TLazPackage
        fTools : TFPList
        // list of TExternalTools
        function GetTools ( Index : integer ) : TAbstractExternalTool
        procedure SetLazPackage ( AValue : TLazPackage )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Clear
        function Add ( Tool : TAbstractExternalTool ) : integer
        function Count : integer; inline;
        function GetDummyTool : TAbstractExternalTool
        function GetFirstOrDummy : TAbstractExternalTool
        function GetLastOrDummy : TAbstractExternalTool
        property Tools [ Index : integer ] : TAbstractExternalTool read GetTools
        default
        property LazPackage : TLazPackage read FLazPackage write SetLazPackage

    { TLazPkgGraphExtToolData }

    TLazPkgGraphExtToolData = class ( TIDEExternalToolData ):
        public
        Pkg : TLazPackage
        BuildItem : TLazPkgGraphBuildItem
        SrcPPUFilename : string
        CompilerFilename : string
        CompilerParams : TStrings
        ErrorMessage : string
        Pass : integer
        // when compiling multiple times, this is the pass number
        constructor Create ( aKind , aModuleName , aFilename : string ); override;
        destructor Destroy; override;

    TLazPackageGraph = class

    { TLazPackageGraphFileCachePackageInfo }

    TLazPackageGraphFileCachePackageInfo = record:
        FileName : string
        ChangeStamp : Integer

    { TLazPackageGraphFileCache }

    TLazPackageGraphFileCache = class ( TObject ):
        private
        FGraph : TLazPackageGraph
        FPackageInfo : array of TLazPackageGraphFileCachePackageInfo
        FFilesList : TFilenameToPointerTree
        FRemovedFilesList : TFilenameToPointerTree
        function NeedsUpdate : Boolean
        procedure Update
        public
        constructor Create ( AOwner : TLazPackageGraph )
        destructor Destroy; override;
        public
        function FindFileInAllPackages ( TheFilename : string ; IgnoreDeleted , FindVirtualFile : boolean ) : TPkgFile

    { TLazPackageGraph }

    TLazPackageGraph = class ( TPackageGraphInterface ):
        private
        FAbortRegistration : boolean
        FBuildRelease : boolean
        fChanged : boolean
        FErrorMsg : string
        FItems : TFPList
        // unsorted list of TLazPackage
        FLazarusBasePackages : TFPList
        // Lazarus Base Packages
        FCodeToolsPackage : TLazPackage
        FFCLPackage : TLazPackage
        FBuildIntfPackage : TLazPackage
        FIDEIntfPackage : TLazPackage
        FDebuggerIntfPackage : TLazPackage
        FIdePackagerPackage : TLazPackage
        FIdeProjectPackage : TLazPackage
        FIdeSyneditPackage : TLazPackage
        FIdeHelpUtilsPackage : TLazPackage
        FIdeUtilsPkgPackage : TLazPackage
        FLazDebuggerIntfPackage : TLazPackage
        FLazDebuggerGdbmiPackage : TLazPackage
        FIdeDebuggerPackage : TLazPackage
        FIdeConfigPackage : TLazPackage
        FLazUtilsPackage : TLazPackage
        FLCLBasePackage : TLazPackage
        FLCLPackage : TLazPackage
        FSynEditPackage : TLazPackage
        FLazControlsPackage : TLazPackage
        // Events
        FOnAddPackage : TPkgAddedEvent
        FOnBeforeCompilepackages : TPkgBeforeCompileEvent
        FOnPackageBuilding : TPkgBuildingEvent
        FOnBeginUpdate : TNotifyEvent
        FOnChangePackageName : TPkgChangeNameEvent
        FOnCheckInterPkgFiles : TOnCheckInterPkgFiles
        FOnDeleteAmbiguousFiles : TPkgDeleteAmbiguousFiles
        FOnDeletePackage : TPkgDeleteEvent
        FOnDependencyModified : TDependencyModifiedEvent
        FOnEndUpdate : TPkgGraphEndUpdateEvent
        FOnSrcEditFileIsModified : TSrcEditFileIsModifiedEvent
        FOnTranslatePackage : TPkgTranslateEvent
        FOnUninstallPackage : TPkgUninstallEvent
        //
        FQuietRegistration : boolean
        FRegistrationFile : TPkgFile
        FRegistrationPackage : TLazPackage
        FRegistrationUnitName : string
        FSrcBasePackages : TStringListUTF8Fast
        FSrcBasePackagesFilename : string
        FSrcBasePackagesFileChangeStep : integer
        FTree : TAVLTree
        // sorted tree of TLazPackage
        FUpdateLock : integer
        FLockedChangeStamp : int64
        FHasCompiledFpmakePackages : Boolean
        FVerbosity : TPkgVerbosityFlags
        FFindFileCache : TLazPackageGraphFileCache
        FNewPackageClass : TLazPackageClass
        FFileChecksums : TFileChecksums
        function CreateDefaultPackage : TLazPackage
        function GetCount : Integer
        function GetPackages ( Index : integer ) : TLazPackage
        procedure DoDependencyChanged ( Dependency : TPkgDependency )
        procedure SetRegistrationPackage ( const AValue : TLazPackage )
        procedure UpdateBrokenDependenciesToPackage ( APackage : TLazPackage )
        function OpenDependencyWithPackageLink ( Dependency : TPkgDependency ; PkgLink : TPackageLink ; ShowAbort : boolean ) : TModalResult
        function DeleteAmbiguousFiles ( const Filename : string ) : TModalResult
        procedure AddMessage ( TheUrgency : TMessageLineUrgency ; const Msg , Filename : string )
        function OutputDirectoryIsWritable ( APackage : TLazPackage ; Directory : string ; Verbose : boolean ) : boolean
        function GetPackageCompilerParams ( APackage : TLazPackage ) : TStrings
        function CheckIfCurPkgOutDirNeedsCompile ( APackage : TLazPackage ; CheckDependencies , SkipDesignTimePackages , GroupCompile : boolean ; out NeedBuildAllFlag , ConfigChanged , DependenciesChanged : boolean ; var Note : string ) : TModalResult
        function LoadPackageCompiledStateFile ( APackage : TLazPackage ; o : TPkgOutputDir ; StateFile : string ; IgnoreErrors , ShowAbort : boolean ) : TModalResult
        procedure InvalidateStateFile ( APackage : TLazPackage )
        procedure ExtToolBuildStopped ( Sender : TObject )
        procedure PkgModify ( Sender : TObject )
        protected
        function GetIdePkgs ( Index : integer ) : TIDEPackage; override;
        procedure IncChangeStamp; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Delete ( Index : integer )
        // number of Packages
        function Count : integer; override;
        procedure BeginUpdate ( Change : boolean )
        procedure EndUpdate
        function Updating : boolean
        procedure RebuildDefineTemplates
        function MacroFunctionPkgDir ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFunctionPkgSrcPath ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFunctionPkgUnitPath ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFunctionPkgIncPath ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFunctionPkgName ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFunctionPkgOutDir ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFunctionCTPkgDir ( Data : Pointer ) : boolean
        function MacroFunctionCTPkgSrcPath ( Data : Pointer ) : boolean
        function MacroFunctionCTPkgUnitPath ( Data : Pointer ) : boolean
        function MacroFunctionCTPkgIncPath ( Data : Pointer ) : boolean
        function MacroFunctionCTPkgName ( Data : Pointer ) : boolean
        function MacroFunctionCTPkgOutDir ( Data : Pointer ) : boolean
        function GetPackageFromMacroParameter ( const TheID : string ; out APackage : TLazPackage ) : boolean
        function SrcEditFileIsModified ( const SrcFilename : string ) : boolean
        function GetCompilerChecksum ( const aCompilerFilename : string ; out Checksum : string ) : TFileChecksums . TState
        function GetCompilerVersion ( out aVersion : string ) : boolean
        public
        // searching
        function CheckIfPackageCanBeClosed ( APackage : TLazPackage ) : boolean
        function CreateUniquePkgName ( Prefix : string ; IgnorePackage : TLazPackage ) : string
        function CreateUniqueUnitName ( const Prefix : string ) : string
        function DependencyExists ( Dependency : TPkgDependency ; Flags : TFindPackageFlags ) : boolean
        function FindBrokenDependencyPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList
        function FindAllBrokenDependencies ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList
        function FindCycleDependencyPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList
        function FindPath ( StartPackage : TLazPackage ; StartDependency : TPkgDependency ; const EndPackageName : string ) : TFPList
        function FindPkgOutputInFPCSearchPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList
        // find a package with auto compile and output dir is in FPC default search path
        function FindUnsavedDependencyPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList
        function FindNotInstalledRegisterUnits ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList
        function FindAutoInstallDependencyPath ( ChildPackage : TLazPackage ) : TFPList
        function FindAmbiguousUnits ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; out File1 , File2 : TPkgFile ; out ConflictPkg : TLazPackage ) : boolean
        function FindFPCConflictUnit ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; const Directory : string ; OnFindFPCUnit : TFindFPCUnitEvent ; var File1 : TPkgFile ; var ConflictPkg : TLazPackage ) : boolean
        function FindFileInAllPackages ( const TheFilename : string ; IgnoreDeleted , FindVirtualFile : boolean ) : TPkgFile
        procedure FindPossibleOwnersOfUnit ( const TheFilename : string ; OwnerList : TFPList )
        function FindLowestPkgNodeByName ( const PkgName : string ) : TAVLTreeNode
        function FindNextSameName ( ANode : TAVLTreeNode ) : TAVLTreeNode
        function FindNodeOfDependency ( Dependency : TPkgDependency ; Flags : TFindPackageFlags ) : TAVLTreeNode
        function FindOpenPackage ( Dependency : TPkgDependency ; Flags : TFindPackageFlags ) : TLazPackage
        function FindPackageWithName ( const PkgName : string ; IgnorePackage : TLazPackage ) : TLazPackage
        function FindPackageWithFilename ( const TheFilename : string ) : TLazPackage
        function FindPackageWithID ( PkgID : TLazPackageID ) : TLazPackage
        function FindPackageWithIDMask ( PkgIDMask : TLazPackageID ) : TLazPackage
        function FindPackageProvidingName ( FirstDependency : TPkgDependency ; const Name : string ) : TLazPackage
        function FindDependencyRecursively ( FirstDependency : TPkgDependency ; PkgID : TLazPackageID ) : TPkgDependency
        function FindDependencyRecursively ( FirstDependency : TPkgDependency ; const PkgName : string ) : TPkgDependency
        function FindLCLDependency ( FirstDependency : TPkgDependencyID ) : TPkgDependencyID; override;
        function FindConflictRecursively ( FirstDependency : TPkgDependency ; PkgID : TLazPackageID ) : TPkgDependency
        function FindRuntimePkgOnlyRecursively ( FirstDependency : TPkgDependency ) : TPkgDependency
        function FindUnit ( StartPackage : TLazPackage ; const TheUnitName : string ; WithRequiredPackages , IgnoreDeleted : boolean ) : TPkgFile
        function FindUnitInAllPackages ( const TheUnitName : string ; IgnoreDeleted : boolean ) : TPkgFile
        function FindUnitInInstalledPackages ( const TheUnitName : string ; IgnoreDeleted : boolean ) : TPkgFile
        function GetMapSourceDirectoryToPackage ( IgnorePackage : TLazPackage = nil ) : TFilenameToPointerTree
        function EstimateCompileLoad ( APackage : TLazPackage ) : int64
        function PackageCanBeReplaced ( OldPackage , NewPackage : TLazPackage ) : boolean
        function PackageIsNeeded ( APackage : TLazPackage ) : boolean
        function PackageNameExists ( const PkgName : string ; IgnorePackage : TLazPackage ) : boolean
        procedure GetConnectionsTree ( FirstDependency : TPkgDependency ; var PkgList : TFPList ; var Tree : TPkgPairTree )
        function GetBrokenDependenciesWhenChangingPkgID ( APackage : TLazPackage ; const NewName : string ; NewVersion : TPkgVersion ) : TFPList
        procedure GetPackagesChangedOnDisk ( out ListOfPackages : TStringList ; IgnoreModifiedFlag : boolean = False )
        // returns list of new filename and TLazPackage
        // if not nil then ignore FirstDependency and do not add APackage to Result
        // for single search use FindDependencyRecursively
        procedure GetAllRequiredPackages ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; out List , FPMakeList : TFPList ; Flags : TPkgIntfRequiredFlags = [ ] ; MinPolicy : TPackageUpdatePolicy = low ( TPackageUpdatePolicy ) ); overload;
        // if not nil then ignore FirstDependency and do not add APackage to Result
        procedure GetAllRequiredPackages ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; out List : TFPList ; Flags : TPkgIntfRequiredFlags = [ ] ; MinPolicy : TPackageUpdatePolicy = low ( TPackageUpdatePolicy ) ); overload;
        procedure SortDependencyListTopologicallyOld ( var FirstDependency : TPkgDependency ; TopLevelFirst : boolean )
        procedure IterateAllComponentClasses ( Event : TIterateComponentClassesEvent )
        procedure IterateComponentClasses ( APackage : TLazPackage ; Event : TIterateComponentClassesEvent ; WithUsedPackages , WithRequiredPackages : boolean )
        procedure IteratePackages ( Flags : TFindPackageFlags ; Event : TIteratePackagesEvent )
        procedure IteratePackagesSorted ( Flags : TFindPackageFlags ; Event : TIteratePackagesEvent )
        procedure MarkAllPackagesAsNotVisited
        procedure MarkAllDependencies ( MarkPackages : boolean ; AddMarkerFlags , RemoveMarkerFlags : TPkgMarkerFlags )
        procedure MarkAllRequiredPackages ( FirstDependency : TPkgDependency )
        procedure MarkNeededPackages
        procedure ConsistencyCheck
        public
        // packages handling
        function CreateNewPackage ( const Prefix : string ) : TLazPackage
        procedure AddPackage ( APackage : TLazPackage )
        procedure ReplacePackage ( var OldPackage : TLazPackage ; NewPackage : TLazPackage )
        procedure ClosePackage ( APackage : TLazPackage )
        procedure CloseUnneededPackages
        procedure ChangePackageID ( APackage : TLazPackage ; const NewName : string ; NewVersion : TPkgVersion ; RenameDependencies , RenameMacros : boolean )
        function SavePackageCompiledState ( APackage : TLazPackage ; const CompilerFilename : string ; CompilerParams : TStrings ; Complete , MainPPUExists , ShowAbort : boolean ) : TModalResult
        function LoadPackageCompiledState ( APackage : TLazPackage ; IgnoreErrors , ShowAbort : boolean ) : TModalResult
        procedure SetFlagDependenciesNeedBuild ( Pkg : TLazPackage )
        function CheckCompileNeedDueToFPCUnits ( TheOwner : TObject ; StateFileAge : int64 ; var Note : string ) : boolean
        function CheckCompileNeedDueToDependencies ( TheOwner : TObject ; FirstDependency : TPkgDependency ; SkipDesignTimePackages : boolean ; StateFileAge : int64 ; var Note : string ) : TModalResult
        // pass true to force a build
        function CheckIfPackageNeedsCompilation ( APackage : TLazPackage ; SkipDesignTimePackages , GroupCompile : boolean ; var NeedBuildAllFlag : boolean ; var Note : string ) : TModalResult
        function PreparePackageOutputDirectory ( APackage : TLazPackage ; CleanUp : boolean ) : TModalResult
        function GetFallbackOutputDir ( APackage : TLazPackage ) : string
        function CheckAmbiguousPackageUnits ( APackage : TLazPackage ) : TModalResult
        function SavePackageMainSource ( APackage : TLazPackage ; {%H-} Flags : TPkgCompileFlags ; ShowAbort : boolean ) : TModalResult
        function CompileRequiredPackages ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; SkipDesignTimePackages , BuildTwice : boolean ; Policy : TPackageUpdatePolicy ) : TModalResult
        function CompilePackage ( APackage : TLazPackage ; Flags : TPkgCompileFlags ; ShowAbort : boolean ; BuildItem : TLazPkgGraphBuildItem = nil ) : TModalResult
        function CompilePackageUsingFPMake ( APackageName : string ; Flags : TPkgCompileFlags ; ShowAbort : boolean ; BuildItem : TLazPkgGraphBuildItem = nil ) : TModalResult
        function ConvertPackageRSTFiles ( APackage : TLazPackage ) : TModalResult
        function WriteMakefileCompiled ( APackage : TLazPackage ; TargetCompiledFile , UnitPath , IncPath , OtherOptions : string ) : TModalResult
        function WriteMakeFile ( APackage : TLazPackage ; UserRequest : boolean ) : TModalResult
        function WriteFpmake ( APackage : TLazPackage ; UserRequest : boolean ) : TModalResult
        function CleanMakefileParams ( Params : string ) : string
        procedure CleanMakefileParams ( List : TStrings )
        public
        // installed packages
        FirstInstallDependency : TPkgDependency
        function ParseBasePackages ( Verbose : boolean ) : boolean
        // read list from current sources
        function SrcBasePackagesNeedLazbuild : string
        // check if compiled-in and source base pkg list differ -> a built using make is needed
        procedure LoadStaticBasePackages
        procedure LoadAutoInstallPackages ( PkgList : TStringList )
        procedure LoadReleasePackages
        procedure SortAutoInstallDependencies
        function GetIDEInstallPackageOptions ( var InheritedOptionStrings : TInheritedCompOptsStrings ) : string
        function SaveAutoInstallConfig : TModalResult
        // for the uses section
        function IsCompiledInBasePackage ( PackageName : string ) : boolean
        procedure FreeAutoInstallDependencies
        procedure WarnSuspiciousCompilerOptions ( ViewCaption , Target : string ; CompilerParams : TStrings )
        public
        // registration
        procedure RegisterUnitHandler ( const TheUnitName : string ; RegisterProc : TRegisterProc )
        procedure RegisterComponentsHandler ( const Page : string ; ComponentClasses : array of TComponentClass )
        procedure RegistrationError ( const Msg : string )
        procedure RegisterStaticPackage ( APackage : TLazPackage ; RegisterProc : TRegisterProc )
        procedure CallRegisterProc ( RegisterProc : TRegisterProc )
        public
        // dependency handling
        procedure AddDependencyToPackage ( APackage : TLazPackage ; Dependency : TPkgDependency )
        procedure AddDependencyToPackage ( APackage , RequiredPackage : TLazPackage )
        procedure RemoveDependencyFromPackage ( APackage : TLazPackage ; Dependency : TPkgDependency ; AddToRemovedList : boolean )
        function OpenDependency ( Dependency : TPkgDependency ; ShowAbort : boolean ; IgnorePackage : TLazPackage = nil ) : TLoadPackageResult
        function FindAlternativeLPK ( APackage : TLazPackage ) : string
        procedure OpenInstalledDependency ( Dependency : TPkgDependency ; InstallType : TPackageInstallType ; var Quiet : boolean )
        procedure OpenRequiredDependencyList ( FirstDependency : TPkgDependency )
        procedure MoveRequiredDependencyUp ( ADependency : TPkgDependency )
        procedure MoveRequiredDependencyDown ( ADependency : TPkgDependency )
        public
        // properties
        property AbortRegistration : boolean read FAbortRegistration write FAbortRegistration
        property QuietRegistration : boolean read FQuietRegistration write FQuietRegistration
        property ErrorMsg : string read FErrorMsg write FErrorMsg
        property Packages [ Index : integer ] : TLazPackage read GetPackages
        default
        // see Count for the number
        property UpdateLock : integer read FUpdateLock
        property Verbosity : TPkgVerbosityFlags read FVerbosity write FVerbosity
        property NewPackageClass : TLazPackageClass read FNewPackageClass write FNewPackageClass
        property BuildRelease : boolean read FBuildRelease write FBuildRelease
        // store compiler checksum instead of date

        // base packages
        property SrcBasePackages : TStringListUTF8Fast read FSrcBasePackages
        property FCLPackage : TLazPackage read FFCLPackage
        property LCLBasePackage : TLazPackage read FLCLBasePackage
        property LCLPackage : TLazPackage read FLCLPackage
        property SynEditPackage : TLazPackage read FSynEditPackage
        property LazControlsPackage : TLazPackage read FLazControlsPackage
        property LazUtilsPackage : TLazPackage read FLazUtilsPackage
        property CodeToolsPackage : TLazPackage read FCodeToolsPackage
        property BuildIntfPackage : TLazPackage read FBuildIntfPackage
        property IDEIntfPackage : TLazPackage read FIDEIntfPackage
        property LazDebuggerIntfPackage : TLazPackage read FLazDebuggerIntfPackage
        property DebuggerIntfPackage : TLazPackage read FDebuggerIntfPackage
        property LazDebuggerGdbmiPackage : TLazPackage read FLazDebuggerGdbmiPackage
        property IdeDebuggerPackage : TLazPackage read FIdeDebuggerPackage
        property IdeSyneditPackage : TLazPackage read FIdeSyneditPackage
        property IdeHelpUtilsPackage : TLazPackage read FIdeHelpUtilsPackage
        property IdeUtilsPkgPackage : TLazPackage read FIdeUtilsPkgPackage
        property IdeConfigPackage : TLazPackage read FIdeConfigPackage
        property IdePackagerPackage : TLazPackage read FIdePackagerPackage
        property IdeProjectPackage : TLazPackage read FIdeProjectPackage
        property LazarusBasePackages : TFPList read FLazarusBasePackages

        // events
        property OnAddPackage : TPkgAddedEvent read FOnAddPackage write FOnAddPackage
        property OnBeforeCompilePackages : TpkgBeforeCompileEvent read FOnBeforeCompilePackages write FOnBeforeCompilePackages
        property OnPackageBuilding : TPkgBuildingEvent read FOnPackageBuilding write FOnPackageBuilding
        property OnBeginUpdate : TNotifyEvent read FOnBeginUpdate write FOnBeginUpdate
        property OnChangePackageName : TPkgChangeNameEvent read FOnChangePackageName write FOnChangePackageName
        property OnCheckInterPkgFiles : TOnCheckInterPkgFiles read FOnCheckInterPkgFiles write FOnCheckInterPkgFiles
        property OnDeleteAmbiguousFiles : TPkgDeleteAmbiguousFiles read FOnDeleteAmbiguousFiles write FOnDeleteAmbiguousFiles
        property OnDeletePackage : TPkgDeleteEvent read FOnDeletePackage write FOnDeletePackage
        property OnDependencyModified : TDependencyModifiedEvent read FOnDependencyModified write FOnDependencyModified
        property OnEndUpdate : TPkgGraphEndUpdateEvent read FOnEndUpdate write FOnEndUpdate
        property OnSrcEditFileIsModified : TSrcEditFileIsModifiedEvent read FOnSrcEditFileIsModified write FOnSrcEditFileIsModified
        property OnTranslatePackage : TPkgTranslateEvent read FOnTranslatePackage write FOnTranslatePackage
        property OnUninstallPackage : TPkgUninstallEvent read FOnUninstallPackage write FOnUninstallPackage
        // set during calling Register procedures
        property RegistrationFile : TPkgFile read FRegistrationFile
        property RegistrationPackage : TLazPackage read FRegistrationPackage write SetRegistrationPackage
        property RegistrationUnitName : string read FRegistrationUnitName

var
    PackageGraph : TLazPackageGraph = nil

function ExtractFPCParamsForBuildAll ( CompParams : TStrings ) : TStrings
function ExtractMakefileCompiledParams ( CompParams : TStrings ; CreateReduced : boolean = false ; BaseDir : string = '' ; MakeRelative : boolean = false ) : TStringList
function FPCParamNeedsBuildAll ( const Param : String ) : boolean
function FPCParamForBuildAllHasChanged ( OldParams , NewParams : TStrings ) : boolean
function RemoveFPCVerbosityParams ( CompParams : TStrings ) : TStrings
function WriteCompilerCfgFile ( CfgFilename : string ; CompilerParams : TStrings ; out CmdLineParams : TStrings ) : TCodeBuffer
// Result=nil means read error, caller must call Result.Save

implementation

procedure RegisterComponentsGlobalHandler ( const Page : string ; ComponentClasses : array of TComponentClass ):
    PackageGraph . RegisterComponentsHandler ( Page , ComponentClasses )

procedure RegisterNoIconGlobalHandler ( ComponentClasses : array of TComponentClass ):
    PackageGraph . RegisterComponentsHandler ( '' , ComponentClasses )

function ExtractFPCParamsForBuildAll ( CompParams : TStrings ) : TStrings:
    var
        i : integer
        p : String
    Result := TStringList . Create
    for i := 0 to CompParams . Count - 1 do:
        p := CompParams [ i ]
        if FPCParamNeedsBuildAll ( p ) then:
            Result . Add ( p )

function ExtractMakefileCompiledParams ( CompParams : TStrings ; CreateReduced : boolean ; BaseDir : string ; MakeRelative : boolean ) : TStringList:
    var
        AllPaths : TStringList
        Path : String
        Reduced : String

    procedure AddSearchPath ( Typ : string ):
        AllPaths . Values [ Typ ] := MergeSearchPaths ( AllPaths . Values [ Typ ] , Path )

    var
        i : integer
        Param : String
    Result := TStringList . Create
    Reduced := ''
    AllPaths := Result
    for i := 0 to CompParams . Count - 1 do:
        Param := CompParams [ i ]
        if ( length ( Param ) > 1 ) and ( Param [ 1 ] = '-' ) then:
            case Param [ 2 ] of:
                'F':
                    // search paths
                    if length ( Param ) > 3 then:
                        Path := copy ( Param , 4 , length ( Param ) )
                        if ( Path [ 1 ] in [ '''' , '"' ] ) then:
                            Path := AnsiDequotedStr ( Path , Path [ 1 ] )
                        case Param [ 3 ] of:
                            'u':
                                AddSearchPath ( 'UnitPath' )
                                continue
                            'U':
                                AllPaths . Values [ 'UnitOutputDir' ] := Path
                                continue
                            'i':
                                AddSearchPath ( 'IncPath' )
                                continue
                            'o':
                                AddSearchPath ( 'ObjectPath' )
                                continue
                            'l':
                                AddSearchPath ( 'LibPath' )
                                continue
                'v':
                    // verbosity
                    continue
                'i' , 'l':
                    // information
                    continue
                'B':
                    // build clean
                    continue
                'C':
                    if ( Param = '-Cg' ) and TargetNeedsFPCOptionCG ( FPCAdds . GetCompiledTargetOS , FPCAdds . GetCompiledTargetCPU ) then:
                        // the -Cg parameter is added automatically on Linux, but not in the
                        // Makefile.compiled, because that is platform independent.
                        // -> ignore
                        continue
        if Reduced <> '' then:
            Reduced += ' '
        Reduced += Param
    if BaseDir <> '' then:
        for i := 0 to AllPaths . Count - 1 do:
            Path := AllPaths . ValueFromIndex [ i ]
            if MakeRelative then:
                AllPaths [ i ] := AllPaths . Names [ i ] + '=' + CreateRelativeSearchPath ( Path , BaseDir )
            else:
                AllPaths [ i ] := AllPaths . Names [ i ] + '=' + CreateAbsoluteSearchPath ( Path , BaseDir )
    if CreateReduced then:
        AllPaths . Values [ 'Reduced' ] := UTF8Trim ( Reduced , [ ] )

function FPCParamNeedsBuildAll ( const Param : String ) : boolean:
    { Some compiler flags require a clean build -B, because the compiler
  does not recompile/update some ppu itself.
  Remove all flags that do not require build all:
  -B  build all
  -e  executable
  -E omit linking stage
  -F  file name and paths
  -I  includepath
  -i  information
  -k  linker flags
  -l  logo
  -o  name of the executable
  -P  target cpu
  -s  quick build option, do not call assembler and linker
  -T  target OS
  -v  verbosity
  -V  Append '-<x>' to the used compiler binary name
  -X  Executable options
  }
    Result := ( length ( Param ) <= 2 ) or ( Param [ 1 ] <> '-' ) or not ( Param [ 2 ] in [ 'l' , 'F' , 'B' , 'E' , 'e' , 'I' , 'i' , 'o' , 's' , 'T' , 'P' , 'v' , 'X' , 'k' ] )

function FPCParamForBuildAllHasChanged ( OldParams , NewParams : TStrings ) : boolean:
    var
        i , j , OldCount , NewCount : Integer
    i := 0
    j := 0
    if OldParams <> nil then:
        OldCount := OldParams . Count
    else:
        OldCount := 0
    if NewParams <> nil then:
        NewCount := NewParams . Count
    else:
        NewCount := 0
    repeat:
        while ( i < OldCount ) and not FPCParamNeedsBuildAll ( OldParams [ i ] ) do:
            inc ( i )
        while ( j < NewCount ) and not FPCParamNeedsBuildAll ( NewParams [ j ] ) do:
            inc ( j )
        if i = OldCount then:
            if j = NewCount then:
                exit ( false )
            // nothing relevant changed
            else:
                exit ( true )
            // new relevant param
        else:
            if j = NewCount then:
                exit ( true )
            // a relevant param vanished
            else if OldParams [ i ] <> NewParams [ j ] then:
                exit ( true )
            // relevant param changed
        inc ( i )
        inc ( j )
    until false

function RemoveFPCVerbosityParams ( CompParams : TStrings ) : TStrings:
    { Some compiler flags have no impact on the produced files.
  Remove all flags that do not require a rebuild:
  -l -B -i -v }
    var
        i : integer
        Param : String
    Result := TStringListUTF8Fast . Create
    for i := 0 to CompParams . Count - 1 do:
        Param := CompParams [ i ]
        if ( length ( Param ) > 1 ) and ( Param [ 1 ] = '-' ) and ( Param [ 2 ] in [ 'l' , 'B' , 'i' , 'v' ] ) then:
            // verbosity
        else:
            Result . Add ( Param )

function WriteCompilerCfgFile ( CfgFilename : string ; CompilerParams : TStrings ; out CmdLineParams : TStrings ) : TCodeBuffer:

    function GetPathOpt ( const Param : string ) : char:
        Result := ' '
        if length ( Param ) < 3 then:
            exit
        if ( Param [ 1 ] <> '-' ) or ( Param [ 2 ] <> 'F' ) then:
            exit
        Result := Param [ 3 ]

    var
        Src , Param : String
        i , First , Cnt , j : Integer
        Opt : Char
    Result := nil

    // search paths like -Fu have reverse order in fpc's cfg file
    // otherwise the params must keep the order!
    // For example linker options -k must keep the order
    // and an -FU after -Fu must stay after -Fu

    // create Src and CmdLineParams
    CmdLineParams := TStringListUTF8Fast . Create
    CmdLineParams . Add ( '@' + CfgFilename )
    Src := '# Auto generated by Lazarus. Do not edit.' + LineEnding
    Cnt := CompilerParams . Count
    i := 0
    while i < Cnt do:
        Param := CompilerParams [ i ]
        if ( Param = '-n' ) or ( Param [ 1 ] <> '-' ) then:
            CmdLineParams . Add ( Param )
        else:
            Opt := GetPathOpt ( Param )
            if Opt <> ' ' then:
                // path option -F<Opt>
                // -> add in reverse order
                First := i
                while ( i + 1 < Cnt ) and ( GetPathOpt ( CompilerParams [ i + 1 ] ) = Opt ) do:
                    inc ( i )
                for j := i downto First do:
                    Src += CompilerParams [ j ] + LineEnding
            else:
                Src += Param + LineEnding
        inc ( i )

    // clean up CompilerParams
    for i := CompilerParams . Count - 1 downto 0 do:
        Param := CompilerParams [ i ]
        if ( Param = '-n' ) or ( Param [ 1 ] <> '-' ) then:
            continue
        CompilerParams . Delete ( i )

    Result := CodeToolBoss . LoadFile ( CfgFilename , true , true )
    if ( Result = nil ) and FileExistsCached ( CfgFilename ) then:
        exit
    // failed loading old cfg
    if ( Result <> nil ) and ( Result . Source = Src ) then:
        exit
    // nothing changed -> skip
    if Result = nil then:
        Result := CodeToolBoss . CreateFile ( CfgFilename )
    Result . Source := Src

{ TLazPackageGraphFileCache }

constructor TLazPackageGraphFileCache . Create ( AOwner : TLazPackageGraph ):
    inherited Create

    FGraph := AOwner
    SetLength ( FPackageInfo , 0 )
    FFilesList := TFilenameToPointerTree . Create ( false )
    FRemovedFilesList := TFilenameToPointerTree . Create ( false )

destructor TLazPackageGraphFileCache . Destroy:
    SetLength ( FPackageInfo , 0 )
    FreeAndNil ( FFilesList )
    FreeAndNil ( FRemovedFilesList )

    inherited Destroy

function TLazPackageGraphFileCache . FindFileInAllPackages ( TheFilename : string ; IgnoreDeleted , FindVirtualFile : boolean ) : TPkgFile:

    procedure FindFileInStrList ( const Files : TFilenameToPointerTree ):
        Result := TPkgFile ( Files [ TheFilename ] )
        if ( Result <> nil ) and ( not FindVirtualFile ) and ( not FilenameIsAbsolute ( Result . Filename ) ) then:
            Result := nil

    Result := nil

    if NeedsUpdate then:
        Update

    FindFileInStrList ( FFilesList )
    if Result <> nil then:
        Exit
    if not IgnoreDeleted then:
        FindFileInStrList ( FRemovedFilesList )

function TLazPackageGraphFileCache . NeedsUpdate : Boolean:
    var
        I : Integer
    if FGraph . Count <> Length ( FPackageInfo ) then:
        Exit ( True )

    for I := 0 to FGraph . Count - 1 do:
        if ( FPackageInfo [ I ] . ChangeStamp <> FGraph [ I ] . ChangeStamp ) or ( FPackageInfo [ I ] . FileName <> FGraph [ I ] . Filename ) then:
            Exit ( True )

    Result := False

procedure TLazPackageGraphFileCache . Update:
    var
        I , L : Integer
        xPck : TLazPackage
        PkgFile : TPkgFile
    SetLength ( FPackageInfo , FGraph . Count )
    FFilesList . Clear
    FRemovedFilesList . Clear
    for I := 0 to FGraph . Count - 1 do:
        xPck := FGraph [ I ]
        FPackageInfo [ I ] . ChangeStamp := xPck . ChangeStamp
        FPackageInfo [ I ] . FileName := xPck . Filename

        for L := 0 to xPck . FileCount - 1 do:
            PkgFile := xPck . Files [ L ]
            FFilesList [ PkgFile . GetFullFilename ] := PkgFile
            FFilesList [ PkgFile . Filename ] := PkgFile
        for L := 0 to xPck . RemovedFilesCount - 1 do:
            PkgFile := xPck . RemovedFiles [ L ]
            FRemovedFilesList [ PkgFile . GetFullFilename ] := PkgFile
            FRemovedFilesList [ PkgFile . Filename ] := PkgFile

{ TLazPkgGraphBuildItem }

// inline
function TLazPkgGraphBuildItem . Count : integer:
    Result := fTools . Count

function TLazPkgGraphBuildItem . GetDummyTool : TAbstractExternalTool:
    Result := ExternalToolList . AddDummy ( 'Dummy tool for building package ' + LazPackage . Name )
    Add ( Result )

function TLazPkgGraphBuildItem . GetFirstOrDummy : TAbstractExternalTool:
    if Count > 0 then:
        Result := TAbstractExternalTool ( fTools [ 0 ] )
    else:
        Result := GetDummyTool

function TLazPkgGraphBuildItem . GetLastOrDummy : TAbstractExternalTool:
    if Count > 0 then:
        Result := TAbstractExternalTool ( fTools [ Count - 1 ] )
    else:
        Result := GetDummyTool

function TLazPkgGraphBuildItem . GetTools ( Index : integer ) : TAbstractExternalTool:
    Result := TAbstractExternalTool ( fTools [ Index ] )

procedure TLazPkgGraphBuildItem . SetLazPackage ( AValue : TLazPackage ):
    if FLazPackage = AValue then:
        Exit
    if FLazPackage <> nil then:
        FLazPackage . RemoveFreeNotification ( Self )
    FLazPackage := AValue
    if FLazPackage <> nil then:
        FLazPackage . FreeNotification ( Self )

procedure TLazPkgGraphBuildItem . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if LazPackage = AComponent then:
            LazPackage := nil

constructor TLazPkgGraphBuildItem . Create ( AOwner : TComponent ):
    inherited
    fTools := TFPList . Create

destructor TLazPkgGraphBuildItem . Destroy:
    Clear
    FreeAndNil ( fTools )
    inherited Destroy

procedure TLazPkgGraphBuildItem . Clear:
    var
        i : Integer
        Tool : TAbstractExternalTool
    {$IFDEF VerboseCheckInterPkgFiles}
    debugln ( [ 'TLazPkgGraphBuildItem.Clear ' , LazPackage . IDAsString ] )
    {$ENDIF}
    for i := Count - 1 downto 0 do:
        Tool := Tools [ i ]
        if Tool . Data is TLazPkgGraphExtToolData then:
            TLazPkgGraphExtToolData ( Tool . Data ) . BuildItem := nil
        Tool . Release ( Self )
    fTools . Clear

function TLazPkgGraphBuildItem . Add ( Tool : TAbstractExternalTool ) : integer:
    if Tool = nil then:
        exit ( - 1 )
    Tool . Reference ( Self , 'TLazPkgGraphBuildItem.Add' )
    if Tool . Data is TLazPkgGraphExtToolData then:
        TLazPkgGraphExtToolData ( Tool . Data ) . BuildItem := Self
    Result := fTools . Add ( Tool )

{ TLazPkgGraphExtToolData }

constructor TLazPkgGraphExtToolData . Create ( aKind , aModuleName , aFilename : string ):
    inherited Create ( aKind , aModuleName , aFilename )
    CompilerParams := TStringListUTF8Fast . Create

destructor TLazPkgGraphExtToolData . Destroy:
    FreeAndNil ( CompilerParams )
    inherited Destroy

{ TLazPackageGraph }

procedure TLazPackageGraph . DoDependencyChanged ( Dependency : TPkgDependency ):
    fChanged := true
    if Assigned ( OnDependencyModified ) then:
        OnDependencyModified ( Dependency )

function TLazPackageGraph . GetIdePkgs ( Index : integer ) : TIDEPackage:
    Result := TIDEPackage ( FItems [ Index ] )

function TLazPackageGraph . GetPackages ( Index : integer ) : TLazPackage:
    Result := TLazPackage ( FItems [ Index ] )

procedure TLazPackageGraph . SetRegistrationPackage ( const AValue : TLazPackage ):
    if FRegistrationPackage = AValue then:
        exit
    FRegistrationPackage := AValue
    LazarusPackageIntf . RegisterUnitProc := @ RegisterUnitHandler
    RegisterComponentsProc := @ RegisterComponentsGlobalHandler
    RegisterNoIconProc := @ RegisterNoIconGlobalHandler

procedure TLazPackageGraph . UpdateBrokenDependenciesToPackage ( APackage : TLazPackage ):
    var
        ANode : TAVLTreeNode
        Dependency : TPkgDependency
    BeginUpdate ( false )
    ANode := FindLowestPkgDependencyNodeWithName ( APackage . Name )
    while ANode <> nil do:
        Dependency := TPkgDependency ( ANode . Data )
        if ( Dependency . LoadPackageResult <> lprSuccess ) and Dependency . IsCompatible ( APackage ) then:
            Dependency . LoadPackageResult := lprUndefined
            OpenDependency ( Dependency , false )
        ANode := FindNextPkgDependencyNodeWithSameName ( ANode )
    EndUpdate

function TLazPackageGraph . OpenDependencyWithPackageLink ( Dependency : TPkgDependency ; PkgLink : TPackageLink ; ShowAbort : boolean ) : TModalResult:
    var
        AFilename : String
        NewPackage , OldPackage : TLazPackage
        XMLConfig : TXMLConfig
        Code : TCodeBuffer
    NewPackage := nil
    XMLConfig := nil
    BeginUpdate ( false )
    try:
        AFilename := PkgLink . GetEffectiveFilename
        if pvPkgSearch in Verbosity then:
            debugln ( [ 'Info: (lazarus) Open dependency: trying "' + Dependency . PackageName + '" in ' + dbgs ( PkgLink . Origin ) + ' links: "' + PkgLink . GetEffectiveFilename + '" ...' ] )
        //debugln(['TLazPackageGraph.OpenDependencyWithPackageLink AFilename=',AFilename,' ',PkgLink.Origin=ploGlobal]);
        if not FileExistsUTF8 ( AFilename ) then:
            DebugLn ( 'Note: (lazarus) Invalid Package Link: file "' + AFilename + '" does not exist.' )
            PkgLink . LPKFileDateValid := false
            exit ( mrCancel )
        if DirectoryExistsUTF8 ( AFilename ) then:
            DebugLn ( 'Note: (lazarus) Invalid Package Link: file "' + AFilename + '" is a directory.' )
            PkgLink . LPKFileDateValid := false
            exit ( mrCancel )
        if pvPkgSearch in Verbosity then:
            debugln ( [ 'Info: (lazarus) Open dependency: package file found: "' + AFilename + '". Parsing lpk ...' ] )
        try:
            PkgLink . LPKFileDate := FileDateToDateTimeDef ( FileAgeUTF8 ( AFilename ) )
            PkgLink . LPKFileDateValid := true
            XMLConfig := TXMLConfig . Create ( nil )
            NewPackage := NewPackageClass . Create
            NewPackage . BeginUpdate ( 'TLazPackageGraph.OpenDependencyWithPackageLink' )
            NewPackage . Filename := AFilename
            NewPackage . OnModifySilently := @ PkgModify
            Result := LoadXMLConfigFromCodeBuffer ( AFilename , XMLConfig , Code , [ lbfUpdateFromDisk , lbfRevert ] , ShowAbort )
            if Result <> mrOk then:
                exit
            NewPackage . LoadFromXMLConfig ( XMLConfig , 'Package/' )
            NewPackage . LPKSource := Code
        except:
            on E : Exception do:
                DebugLn ( 'Error: (lazarus) unable to read file "' + AFilename + '" ' , E . Message )
                exit ( mrCancel )
        if not NewPackage . IsMakingSense then:
            DebugLn ( 'Error: (lazarus) invalid package file "' + AFilename + '".' )
            exit ( mrCancel )
        if SysUtils . CompareText ( PkgLink . Name , NewPackage . Name ) <> 0 then:
            DebugLn ( 'Error: (lazarus) package file "' + AFilename + '" and name "' + NewPackage . Name + '" mismatch.' )
            exit ( mrCancel )
        OldPackage := FindPackageWithName ( NewPackage . Name , NewPackage )
        if ( OldPackage <> nil ) and not PackageCanBeReplaced ( OldPackage , NewPackage ) then:
            debugln ( 'Error: (lazarus) Open dependency [' + Dependency . PackageName + ']: Failed to replace "' + OldPackage . Filename + '" with "' + NewPackage . Filename + '"' )
            CTDumpStack
            exit ( mrCancel )

        // ok
        if pvPkgSearch in Verbosity then:
            debugln ( 'Info: (lazarus) Open dependency [' + Dependency . PackageName + ']: Successfully loaded "' + NewPackage . Filename + '"' )
        Result := mrOk
        Dependency . RequiredPackage := NewPackage
        Dependency . LoadPackageResult := lprSuccess
        if OldPackage = nil then:
            AddPackage ( NewPackage )
        else:
            ReplacePackage ( OldPackage , NewPackage )
    finally:
        if Assigned ( NewPackage ) then:
            NewPackage . EndUpdate ( 'TLazPackageGraph.OpenDependencyWithPackageLink' )
        if Result <> mrOk then:
            NewPackage . Free
        EndUpdate
        FreeAndNil ( XMLConfig )

function TLazPackageGraph . DeleteAmbiguousFiles ( const Filename : string ) : TModalResult:
    if Assigned ( OnDeleteAmbiguousFiles ) then:
        Result := OnDeleteAmbiguousFiles ( Filename )
    else:
        Result := mrOk

procedure TLazPackageGraph . AddMessage ( TheUrgency : TMessageLineUrgency ; const Msg , Filename : string ):
    if Assigned ( OnShowMessage ) then:
        OnShowMessage ( TheUrgency , Msg , Filename , 0 , 0 , '' )
    else:
        DebugLn ( [ MessageLineUrgencyNames [ TheUrgency ] , ': (lazarus) ' , Msg , ' Filename="' , Filename , '"' ] )

function TLazPackageGraph . OutputDirectoryIsWritable ( APackage : TLazPackage ; Directory : string ; Verbose : boolean ) : boolean:
    var
        CurDir : String
    Result := false
    //debugln(['TLazPackageGraph.OutputDirectoryIsWritable ',Directory]);
    if not FilenameIsAbsolute ( Directory ) then:
        exit
    Directory := ChompPathDelim ( Directory )
    if DirPathExistsCached ( Directory ) then:
        // the directory exist => check writable
        Result := DirectoryIsWritableCached ( Directory )
        exit
    // the directory does not exist => check parent directory for writable
    CurDir := Directory
    repeat:
        CurDir := ChompPathDelim ( ExtractFilePath ( CurDir ) )
    until ( CurDir = '' ) or ( CurDir = Directory ) or DirPathExistsCached ( CurDir )
    if not DirectoryIsWritableCached ( CurDir ) then:
        exit ( false )
    // the directory does not exist, and its parent is writable => try creating it
    if not ForceDirectoriesUTF8 ( Directory ) then:
        if Verbose then:
            LazMessageWorker ( lisPkgMangUnableToCreateDirectory , Format ( lisPkgMangUnableToCreateOutputDirectoryForPackage , [ Directory , LineEnding , APackage . IDAsString ] ) , mtError , [ mbCancel ] )
        debugln ( [ 'Error: (lazarus) unable to create package output directory "' , Directory , '" of package "' , APackage . IDAsString , '"' ] )
        exit
    Result := true

function TLazPackageGraph . GetPackageCompilerParams ( APackage : TLazPackage ) : TStrings:
    Result := APackage . CompilerOptions . MakeCompilerParams ( APackage . CompilerOptions . DefaultMakeOptionsFlags + [ ccloAbsolutePaths ] )
    Result . Add ( CreateRelativePath ( APackage . GetSrcFilename , APackage . Directory ) )

constructor TLazPackageGraph . Create:
    OnGetAllRequiredPackages := @ GetAllRequiredPackages
    FTree := TAVLTree . Create ( @ CompareLazPackageID )
    FItems := TFPList . Create
    FLazarusBasePackages := TFPList . Create
    FSrcBasePackages := TStringListUTF8Fast . Create
    FNewPackageClass := TLazPackage
    // Will be changed by the IDE.
    if GlobalMacroList <> nil then:
        GlobalMacroList . Add ( TTransferMacro . Create ( 'PkgDir' , '' , lisPkgMacroPackageDirectoryParameterIsPackageID , @ MacroFunctionPkgDir , [ ] ) )
        GlobalMacroList . Add ( TTransferMacro . Create ( 'PkgSrcPath' , '' , lisPkgMacroPackageSourceSearchPathParameterIsPackageID , @ MacroFunctionPkgSrcPath , [ ] ) )
        GlobalMacroList . Add ( TTransferMacro . Create ( 'PkgUnitPath' , '' , lisPkgMacroPackageUnitSearchPathParameterIsPackageID , @ MacroFunctionPkgUnitPath , [ ] ) )
        GlobalMacroList . Add ( TTransferMacro . Create ( 'PkgIncPath' , '' , lisPkgMacroPackageIncludeFilesSearchPathParameterIsPackageID , @ MacroFunctionPkgIncPath , [ ] ) )
        GlobalMacroList . Add ( TTransferMacro . Create ( 'PkgName' , '' , lisPkgMacroPackageNameParameterIsPackageID , @ MacroFunctionPkgName , [ ] ) )
        GlobalMacroList . Add ( TTransferMacro . Create ( 'PkgOutDir' , '' , lisPkgMacroPackageOutputDirectoryParameterIsPackageID , @ MacroFunctionPkgOutDir , [ ] ) )

destructor TLazPackageGraph . Destroy:
    if LazarusPackageIntf . RegisterUnitProc = @ RegisterUnitHandler then:
        LazarusPackageIntf . RegisterUnitProc := nil
    if RegisterComponentsProc = @ RegisterComponentsGlobalHandler then:
        RegisterComponentsProc := nil
    if RegisterNoIconProc = @ RegisterNoIconGlobalHandler then:
        RegisterNoIconProc := nil
    if OnGetAllRequiredPackages = @ GetAllRequiredPackages then:
        OnGetAllRequiredPackages := nil
    Clear
    FreeAndNil ( FLazarusBasePackages )
    FreeAndNil ( FSrcBasePackages )
    FreeAndNil ( FItems )
    FreeAndNil ( FTree )
    FreeAndNil ( FFindFileCache )
    FreeAndNil ( FFileChecksums )
    inherited Destroy

procedure TLazPackageGraph . Clear:
    var
        i : Integer
    FLazarusBasePackages . Clear
    for i := FItems . Count - 1 downto 0 do:
        Delete ( i )

procedure TLazPackageGraph . Delete ( Index : integer ):
    var
        CurPkg : TLazPackage
    CurPkg := Packages [ Index ]
    if lpfDestroying in CurPkg . Flags then:
        exit

    BeginUpdate ( true )
    CurPkg . Flags := CurPkg . Flags + [ lpfDestroying ]
    CurPkg . DefineTemplates . Active := false

    if Assigned ( OnDeletePackage ) then:
        OnDeletePackage ( CurPkg )

    if CurPkg = FCLPackage then:
        FFCLPackage := nil
    else if CurPkg = BuildIntfPackage then:
        FBuildIntfPackage := nil
    else if CurPkg = LCLBasePackage then:
        FLCLBasePackage := nil
    else if CurPkg = LCLPackage then:
        FLCLPackage := nil
    else if CurPkg = IDEIntfPackage then:
        FIDEIntfPackage := nil
    else if CurPkg = LazDebuggerIntfPackage then:
        FLazDebuggerIntfPackage := nil
    else if CurPkg = DebuggerIntfPackage then:
        FDebuggerIntfPackage := nil
    else if CurPkg = LazDebuggerGdbmiPackage then:
        FLazDebuggerGdbmiPackage := nil
    else if CurPkg = IdeSyneditPackage then:
        FIdeSyneditPackage := nil
    else if CurPkg = IdeHelpUtilsPackage then:
        FIdeHelpUtilsPackage := nil
    else if CurPkg = IdeUtilsPkgPackage then:
        FIdeUtilsPkgPackage := nil
    else if CurPkg = IdeConfigPackage then:
        FIdeConfigPackage := nil
    else if CurPkg = IdePackagerPackage then:
        FIdePackagerPackage := nil
    else if CurPkg = IdeProjectPackage then:
        FIdeProjectPackage := nil
    else if CurPkg = IdeDebuggerPackage then:
        FIdeDebuggerPackage := nil
    else if CurPkg = SynEditPackage then:
        FSynEditPackage := nil
    else if CurPkg = LazControlsPackage then:
        FLazControlsPackage := nil
    else if CurPkg = LazUtilsPackage then:
        FLazUtilsPackage := nil
    else if CurPkg = CodeToolsPackage then:
        FCodeToolsPackage := nil
    FLazarusBasePackages . Remove ( CurPkg )

    FItems . Delete ( Index )
    FTree . Remove ( CurPkg )
    CurPkg . Free
    EndUpdate

function TLazPackageGraph . Count : integer:
    Result := FItems . Count

procedure TLazPackageGraph . BeginUpdate ( Change : boolean ):
    inc ( FUpdateLock )
    if FUpdateLock = 1 then:
        fChanged := Change
        FLockedChangeStamp := 0
        FHasCompiledFpmakePackages := False
        if Assigned ( OnBeginUpdate ) then:
            OnBeginUpdate ( Self )
    else:
        fChanged := fChanged or Change

procedure TLazPackageGraph . EndUpdate:
    if FUpdateLock <= 0 then:
        RaiseGDBException ( 'TLazPackageGraph.EndUpdate' )
    dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        if FLockedChangeStamp > 0 then:
            IncChangeStamp
        if Assigned ( OnEndUpdate ) then:
            OnEndUpdate ( Self , fChanged )

function TLazPackageGraph . Updating : boolean:
    Result := FUpdateLock > 0

procedure TLazPackageGraph . RebuildDefineTemplates:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Packages [ i ] . DefineTemplates . AllChanged ( false )

function TLazPackageGraph . MacroFunctionPkgDir ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    var
        APackage : TLazPackage
    if GetPackageFromMacroParameter ( s , APackage ) then:
        Result := APackage . Directory
    else:
        Result := ''

function TLazPackageGraph . MacroFunctionPkgSrcPath ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    var
        APackage : TLazPackage
    if GetPackageFromMacroParameter ( s , APackage ) then:
        Result := APackage . SourceDirectories . CreateSearchPathFromAllFiles
    else:
        Result := ''

function TLazPackageGraph . MacroFunctionPkgUnitPath ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    var
        APackage : TLazPackage
    if GetPackageFromMacroParameter ( s , APackage ) then:
        Result := APackage . GetUnitPath ( false )
    else:
        Result := ''

function TLazPackageGraph . MacroFunctionPkgIncPath ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    var
        APackage : TLazPackage
    if GetPackageFromMacroParameter ( s , APackage ) then:
        Result := APackage . GetIncludePath ( false )
    else:
        Result := ''

function TLazPackageGraph . MacroFunctionPkgName ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Result := s

function TLazPackageGraph . MacroFunctionPkgOutDir ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    var
        APackage : TLazPackage
    if GetPackageFromMacroParameter ( s , APackage ) then:
        Result := APackage . GetOutputDirectory
    else:
        Result := ''

function TLazPackageGraph . MacroFunctionCTPkgDir ( Data : Pointer ) : boolean:
    var
        FuncData : PReadFunctionData
        APackage : TLazPackage
    FuncData := PReadFunctionData ( Data )
    Result := GetPackageFromMacroParameter ( FuncData ^ . Param , APackage )
    if Result then:
        FuncData ^ . Result := APackage . Directory

function TLazPackageGraph . MacroFunctionCTPkgSrcPath ( Data : Pointer ) : boolean:
    var
        FuncData : PReadFunctionData
        APackage : TLazPackage
    FuncData := PReadFunctionData ( Data )
    Result := GetPackageFromMacroParameter ( FuncData ^ . Param , APackage )
    if Result then:
        FuncData ^ . Result := APackage . GetUnitPath ( false ) + ';' + APackage . GetSrcPath ( false )

function TLazPackageGraph . MacroFunctionCTPkgUnitPath ( Data : Pointer ) : boolean:
    var
        FuncData : PReadFunctionData
        APackage : TLazPackage
    FuncData := PReadFunctionData ( Data )
    Result := GetPackageFromMacroParameter ( FuncData ^ . Param , APackage )
    if Result then:
        FuncData ^ . Result := APackage . GetUnitPath ( false )

function TLazPackageGraph . MacroFunctionCTPkgIncPath ( Data : Pointer ) : boolean:
    var
        FuncData : PReadFunctionData
        APackage : TLazPackage
    FuncData := PReadFunctionData ( Data )
    Result := GetPackageFromMacroParameter ( FuncData ^ . Param , APackage )
    if Result then:
        FuncData ^ . Result := APackage . GetIncludePath ( false )

function TLazPackageGraph . MacroFunctionCTPkgName ( Data : Pointer ) : boolean:
    var
        FuncData : PReadFunctionData
    FuncData := PReadFunctionData ( Data )
    FuncData ^ . Result := GetIdentifier ( PChar ( FuncData ^ . Param ) )
    Result := true

function TLazPackageGraph . MacroFunctionCTPkgOutDir ( Data : Pointer ) : boolean:
    var
        FuncData : PReadFunctionData
        APackage : TLazPackage
    FuncData := PReadFunctionData ( Data )
    Result := GetPackageFromMacroParameter ( FuncData ^ . Param , APackage )
    if Result then:
        FuncData ^ . Result := APackage . GetOutputDirectory

function TLazPackageGraph . GetPackageFromMacroParameter ( const TheID : string ; out APackage : TLazPackage ) : boolean:
    var
        PkgID : TLazPackageID
    PkgID := TLazPackageID . Create
    if PkgID . StringToID ( TheID ) then:
        APackage := FindPackageWithIDMask ( PkgID )
        if APackage = nil then:
            DebugLn ( 'Warning: (lazarus) unknown macro package id "' , TheID , '"' )
    else:
        APackage := nil
        DebugLn ( 'Warning: (lazarus) invalid macro package id "' , TheID , '"' )
    PkgID . Free
    Result := APackage <> nil

function TLazPackageGraph . SrcEditFileIsModified ( const SrcFilename : string ) : boolean:
    if Assigned ( OnSrcEditFileIsModified ) then:
        Result := OnSrcEditFileIsModified ( SrcFilename )
    else:
        Result := false

function TLazPackageGraph . GetCompilerChecksum ( const aCompilerFilename : string ; out Checksum : string ) : TFileChecksums . TState:
    if FFileCheckSums = nil then:
        FFileChecksums := TFileChecksums . Create
    Result := FFileChecksums . GetChecksum ( aCompilerFilename , Checksum )

function TLazPackageGraph . GetCompilerVersion ( out aVersion : string ) : boolean:
    aVersion := '$(FPCVer)'
    Result := IDEMacros . SubstituteMacros ( aVersion )
    if not Result then:
        aVersion := ''
    else if aVersion = '' then:
        Result := false

function TLazPackageGraph . FindLowestPkgNodeByName ( const PkgName : string ) : TAVLTreeNode:
    var
        PriorNode : TAVLTreeNode
    Result := nil
    if PkgName = '' then:
        exit
    Result := FTree . FindKey ( PChar ( PkgName ) , @ CompareNameWithPackageID )
    while Result <> nil do:
        PriorNode := FTree . FindPrecessor ( Result )
        if ( PriorNode = nil ) or ( SysUtils . CompareText ( PkgName , TLazPackage ( PriorNode . Data ) . Name ) <> 0 ) then:
            break
        Result := PriorNode

function TLazPackageGraph . FindNextSameName ( ANode : TAVLTreeNode ) : TAVLTreeNode:
    var
        NextNode : TAVLTreeNode
    Result := nil
    if ANode = nil then:
        exit
    NextNode := FTree . FindSuccessor ( ANode )
    if ( NextNode = nil ) or ( SysUtils . CompareText ( TLazPackage ( ANode . Data ) . Name , TLazPackage ( NextNode . Data ) . Name ) <> 0 ) then:
        exit
    Result := NextNode

function TLazPackageGraph . FindNodeOfDependency ( Dependency : TPkgDependency ; Flags : TFindPackageFlags ) : TAVLTreeNode:
    var
        CurPkg : TLazPackage
    // search in all packages with the same name
    Result := FindLowestPkgNodeByName ( Dependency . PackageName )
    while Result <> nil do:
        CurPkg := TLazPackage ( Result . Data )
        // check version
        if ( not ( fpfIgnoreVersion in Flags ) ) and ( not Dependency . IsCompatible ( CurPkg ) ) then:
            Result := FindNextSameName ( Result )
            continue
        // check loaded packages
        if ( fpfSearchInLoadedPkgs in Flags ) then:
            exit
        // check installed packages
        if ( fpfSearchInInstalledPckgs in Flags ) and ( CurPkg . Installed <> pitNope ) then:
            exit
        // check autoinstall packages
        if ( fpfSearchInAutoInstallPckgs in Flags ) and ( CurPkg . AutoInstall <> pitNope ) then:
            exit
        // check packages with opened editor
        if ( fpfSearchInPckgsWithEditor in Flags ) and CurPkg . HasEditor then:
            exit
        // search next package node with same name
        Result := FindNextSameName ( Result )

function TLazPackageGraph . FindOpenPackage ( Dependency : TPkgDependency ; Flags : TFindPackageFlags ) : TLazPackage:
    var
        ANode : TAVLTreeNode
    ANode := FindNodeOfDependency ( Dependency , Flags )
    if ANode <> nil then:
        Result := TLazPackage ( ANode . Data )
    else:
        Result := nil

function TLazPackageGraph . FindPackageWithName ( const PkgName : string ; IgnorePackage : TLazPackage ) : TLazPackage:
    var
        ANode : TAVLTreeNode
    Result := nil
    ANode := FindLowestPkgNodeByName ( PkgName )
    if ANode <> nil then:
        Result := TLazPackage ( ANode . Data )
        if Result = IgnorePackage then:
            Result := nil
            ANode := FindNextSameName ( ANode )
            if ANode <> nil then:
                Result := TLazPackage ( ANode . Data )

function TLazPackageGraph . FindPackageWithID ( PkgID : TLazPackageID ) : TLazPackage:
    var
        ANode : TAVLTreeNode
    ANode := FTree . Find ( PkgID )
    if ANode <> nil then:
        Result := TLazPackage ( ANode . Data )
    else:
        Result := nil

function TLazPackageGraph . FindPackageWithIDMask ( PkgIDMask : TLazPackageID ) : TLazPackage:
    var
        ANode : TAVLTreeNode
    ANode := FTree . FindKey ( PkgIDMask , @ ComparePkgIDMaskWithPackageID )
    if ANode <> nil then:
        Result := TLazPackage ( ANode . Data )
    else:
        Result := nil

function TLazPackageGraph . FindPackageProvidingName ( FirstDependency : TPkgDependency ; const Name : string ) : TLazPackage:

    function Search ( ADependency : TPkgDependency ; out Found : TLazPackage ) : boolean:
        Found := nil
        while ADependency <> nil do:
            Found := ADependency . RequiredPackage
            //DebugLn(['Search ',Found.Name,' ',Found.ProvidesPackage(Name),' "',Found.Provides.Text,'"']);
            if ( Found <> nil ) and ( not ( lpfVisited in Found . Flags ) ) then:
                Found . Flags := Found . Flags + [ lpfVisited ]
                if Found . ProvidesPackage ( Name ) or Search ( Found . FirstRequiredDependency , Found ) then:
                    exit ( true )
            ADependency := ADependency . NextRequiresDependency
        Found := nil
        Result := false

    MarkAllPackagesAsNotVisited
    Search ( FirstDependency , Result )

function TLazPackageGraph . FindDependencyRecursively ( FirstDependency : TPkgDependency ; PkgID : TLazPackageID ) : TPkgDependency:
    // returns one compatible dependency for PkgID

    function Find ( CurDependency : TPkgDependency ) : TPkgDependency:
        var
            RequiredPackage : TLazPackage
        while CurDependency <> nil do:
            if CurDependency . IsCompatible ( PkgID ) then:
                Result := CurDependency
                exit
            if ( CurDependency . DependencyType = pdtLazarus ) and ( CurDependency . LoadPackageResult = lprSuccess ) then:
                RequiredPackage := CurDependency . RequiredPackage
                if ( not ( lpfVisited in RequiredPackage . Flags ) ) then:
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    Result := Find ( RequiredPackage . FirstRequiredDependency )
                    if Result <> nil then:
                        exit
            CurDependency := CurDependency . NextRequiresDependency
        Result := nil

    if FirstDependency = nil then:
        exit ( nil )
    MarkAllPackagesAsNotVisited
    Result := Find ( FirstDependency )

function TLazPackageGraph . FindDependencyRecursively ( FirstDependency : TPkgDependency ; const PkgName : string ) : TPkgDependency:
    // returns one compatible dependency for PkgName

    function Find ( CurDependency : TPkgDependency ) : TPkgDependency:
        var
            RequiredPackage : TLazPackage
        while CurDependency <> nil do:
            if SysUtils . CompareText ( CurDependency . PackageName , PkgName ) = 0 then:
                Result := CurDependency
                exit
            if ( CurDependency . DependencyType = pdtLazarus ) and ( CurDependency . LoadPackageResult = lprSuccess ) then:
                RequiredPackage := CurDependency . RequiredPackage
                if ( not ( lpfVisited in RequiredPackage . Flags ) ) then:
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    Result := Find ( RequiredPackage . FirstRequiredDependency )
                    if Result <> nil then:
                        exit
            CurDependency := CurDependency . NextRequiresDependency
        Result := nil

    if FirstDependency = nil then:
        exit ( nil )
    MarkAllPackagesAsNotVisited
    Result := Find ( FirstDependency )

function TLazPackageGraph . FindLCLDependency ( FirstDependency : TPkgDependencyID ) : TPkgDependencyID:
    Result := FindDependencyRecursively ( TPkgDependency ( FirstDependency ) , LCLPackage )

function TLazPackageGraph . FindConflictRecursively ( FirstDependency : TPkgDependency ; PkgID : TLazPackageID ) : TPkgDependency:
    // returns one conflicting dependency for PkgID

    function Find ( CurDependency : TPkgDependency ) : TPkgDependency:
        var
            RequiredPackage : TLazPackage
        while CurDependency <> nil do:
            if ( SysUtils . CompareText ( CurDependency . PackageName , PkgID . Name ) = 0 ) and ( not CurDependency . IsCompatible ( PkgID ) ) then:
                Result := CurDependency
                exit
            if CurDependency . LoadPackageResult = lprSuccess then:
                RequiredPackage := CurDependency . RequiredPackage
                if Assigned ( RequiredPackage ) and ( not ( lpfVisited in RequiredPackage . Flags ) ) then:
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    Result := Find ( RequiredPackage . FirstRequiredDependency )
                    if Result <> nil then:
                        exit
            CurDependency := CurDependency . NextRequiresDependency
        Result := nil

    if FirstDependency = nil then:
        exit ( nil )
    MarkAllPackagesAsNotVisited
    Result := Find ( FirstDependency )

function TLazPackageGraph . FindRuntimePkgOnlyRecursively ( FirstDependency : TPkgDependency ) : TPkgDependency:
    // returns one dependency using a runtime only package

    function Find ( CurDependency : TPkgDependency ) : TPkgDependency:
        var
            RequiredPackage : TLazPackage
        while CurDependency <> nil do:
            if ( CurDependency . LoadPackageResult = lprSuccess ) and ( CurDependency . DependencyType = pdtLazarus ) then:
                RequiredPackage := CurDependency . RequiredPackage
                if ( not ( lpfVisited in RequiredPackage . Flags ) ) then:
                    if RequiredPackage . PackageType = lptRunTimeOnly then:
                        exit ( CurDependency )
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    Result := Find ( RequiredPackage . FirstRequiredDependency )
                    if Result <> nil then:
                        exit
            CurDependency := CurDependency . NextRequiresDependency
        Result := nil

    if FirstDependency = nil then:
        exit ( nil )
    MarkAllPackagesAsNotVisited
    Result := Find ( FirstDependency )

function TLazPackageGraph . FindUnit ( StartPackage : TLazPackage ; const TheUnitName : string ; WithRequiredPackages , IgnoreDeleted : boolean ) : TPkgFile:
    var
        ADependency : TPkgDependency
        ARequiredPackage : TLazPackage
    Result := StartPackage . FindUnit ( TheUnitName , IgnoreDeleted )
    if Result <> nil then:
        exit
    // search also in all required packages
    if WithRequiredPackages then:
        ADependency := StartPackage . FirstRequiredDependency
        while ADependency <> nil do:
            ARequiredPackage := FindOpenPackage ( ADependency , [ fpfSearchInInstalledPckgs ] )
            if ARequiredPackage <> nil then:
                Result := ARequiredPackage . FindUnit ( TheUnitName , IgnoreDeleted )
                if Result <> nil then:
                    exit
            ADependency := ADependency . NextRequiresDependency

function TLazPackageGraph . FindUnitInAllPackages ( const TheUnitName : string ; IgnoreDeleted : boolean ) : TPkgFile:
    var
        Cnt : Integer
        i : Integer
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        Result := FindUnit ( Packages [ i ] , TheUnitName , false , IgnoreDeleted )
        if Result <> nil then:
            exit
    Result := nil

function TLazPackageGraph . FindUnitInInstalledPackages ( const TheUnitName : string ; IgnoreDeleted : boolean ) : TPkgFile:
    var
        Cnt : Integer
        i : Integer
        Pkg : TLazPackage
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        Pkg := Packages [ i ]
        if Pkg . Installed = pitNope then:
            continue
        Result := FindUnit ( Pkg , TheUnitName , false , IgnoreDeleted )
        if Result <> nil then:
            exit
    Result := nil

function TLazPackageGraph . GetMapSourceDirectoryToPackage ( IgnorePackage : TLazPackage ) : TFilenameToPointerTree:
    var
        i : Integer
        aPackage : TLazPackage
        SearchPath : String
        p : Integer
        Dir : String
    Result := TFilenameToPointerTree . Create ( false )
    for i := 0 to Count - 1 do:
        aPackage := Packages [ i ]
        if aPackage . IsVirtual then:
            continue
        if aPackage = IgnorePackage then:
            continue
        SearchPath := aPackage . SourceDirectories . CreateSearchPathFromAllFiles
        p := 1
        repeat:
            Dir := GetNextDirectoryInSearchPath ( SearchPath , p )
            if Dir = '' then:
                break
            Dir := ChompPathDelim ( Dir )
            Result [ Dir ] := aPackage
        until false

function TLazPackageGraph . EstimateCompileLoad ( APackage : TLazPackage ) : int64:
    var
        PkgFile : TPkgFile
        i : Integer
    Result := 1
    for i := 0 to APackage . FileCount - 1 do:
        PkgFile := APackage . Files [ i ]
        if PkgFile . FileType in [ pftUnit , pftMainUnit , pftInclude , pftLFM ] then:
            inc ( Result , CodeToolBoss . DirectoryCachePool . FileSize ( PkgFile . Filename ) )

function TLazPackageGraph . FindFileInAllPackages ( const TheFilename : string ; IgnoreDeleted , FindVirtualFile : boolean ) : TPkgFile:
    if FFindFileCache = nil then:
        FFindFileCache := TLazPackageGraphFileCache . Create ( Self )

    Result := FFindFileCache . FindFileInAllPackages ( TheFilename , IgnoreDeleted , FindVirtualFile )

procedure TLazPackageGraph . FindPossibleOwnersOfUnit ( const TheFilename : string ; OwnerList : TFPList ):
    var
        Cnt : Integer
        i : Integer
        APackage : TLazPackage
        SrcDir : String

    function SrcDirInPath ( Dirs : String ) : boolean:
        Result := FindPathInSearchPath ( PChar ( SrcDir ) , length ( SrcDir ) , PChar ( Dirs ) , length ( Dirs ) ) <> nil

    if not FilenameIsAbsolute ( TheFilename ) then:
        exit
    Cnt := Count
    SrcDir := ExtractFilePath ( TheFilename )
    for i := 0 to Cnt - 1 do:
        APackage := Packages [ i ]
        if APackage . IsVirtual then:
            continue
        // source directories + unit path without inherited paths + base directory + output directory
        if SrcDirInPath ( APackage . CompilerOptions . GetParsedPath ( pcosUnitPath , icoNone , false , true ) ) or SrcDirInPath ( APackage . SourceDirectories . CreateSearchPathFromAllFiles ) or SrcDirInPath ( APackage . GetOutputDirectory ) then:
            OwnerList . Add ( APackage )

function TLazPackageGraph . FindPackageWithFilename ( const TheFilename : string ) : TLazPackage:
    var
        Cnt : Integer
        i : Integer
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        Result := Packages [ i ]
        if Result . IsVirtual then:
            continue
        if CompareFilenames ( TheFilename , Result . Filename ) = 0 then:
            exit
    Result := nil

function TLazPackageGraph . CreateUniqueUnitName ( const Prefix : string ) : string:
    Result := Prefix
    while FindUnitInAllPackages ( Result , false ) <> nil do:
        Result := CreateNextIdentifier ( Result )

function TLazPackageGraph . PackageNameExists ( const PkgName : string ; IgnorePackage : TLazPackage ) : boolean:
    var
        ANode : TAVLTreeNode
    Result := false
    if PkgName <> '' then:
        ANode := FindLowestPkgNodeByName ( PkgName )
        if ( ANode <> nil ) and ( IgnorePackage = TLazPackage ( ANode . Data ) ) then:
            ANode := FindNextSameName ( ANode )
        Result := ANode <> nil

procedure TLazPackageGraph . PkgModify ( Sender : TObject ):
    IncChangeStamp

function TLazPackageGraph . DependencyExists ( Dependency : TPkgDependency ; Flags : TFindPackageFlags ) : boolean:
    Result := true
    if FindNodeOfDependency ( Dependency , Flags ) <> nil then:
        exit
    if FindPackageWithName ( Dependency . PackageName , nil ) = nil then:
        // no package with same name open
        // -> try package links
        if fpfSearchInPkgLinks in Flags then:
            if LazPackageLinks . FindLinkWithDependency ( Dependency ) <> nil then:
                exit
    else:
        // there is already a package with this name open, but the wrong version
    Result := false

function TLazPackageGraph . CreateUniquePkgName ( Prefix : string ; IgnorePackage : TLazPackage ) : string:
    var
        i : Integer
    if not IsValidPkgName ( Prefix ) then:
        RaiseGDBException ( 'invalid pkg name "' + Prefix + '"' )
    // try Prefix alone
    if not PackageNameExists ( Prefix , IgnorePackage ) then:
        Result := Prefix
    else:
        // try Prefix + number
        i := 1
        while PackageNameExists ( Prefix + IntToStr ( i ) , IgnorePackage ) do:
            inc ( i )
        Result := Prefix + IntToStr ( i )

function TLazPackageGraph . CreateNewPackage ( const Prefix : string ) : TLazPackage:
    BeginUpdate ( true )
    Result := NewPackageClass . CreateAndClear
    Result . OnModifySilently := @ PkgModify
    Result . Name := CreateUniquePkgName ( Prefix , nil )
    AddPackage ( Result )
    EndUpdate

procedure TLazPackageGraph . ConsistencyCheck:
    CheckList ( FItems , true , true , true )

procedure TLazPackageGraph . RegisterUnitHandler ( const TheUnitName : string ; RegisterProc : TRegisterProc ):
    if AbortRegistration then:
        exit

    ErrorMsg := ''
    FRegistrationFile := nil
    FRegistrationUnitName := ''

    // check package
    if FRegistrationPackage = nil then:
        RegistrationError ( 'Unit: ' + TheUnitName )
        exit
    try:
        // check unitname
        FRegistrationUnitName := TheUnitName
        if not IsValidUnitName ( FRegistrationUnitName ) then:
            RegistrationError ( Format ( lisPkgSysInvalidUnitname , [ FRegistrationUnitName ] ) )
            exit
        // check unit file
        FRegistrationFile := FindUnit ( FRegistrationPackage , FRegistrationUnitName , true , true )
        if FRegistrationFile = nil then:
            if not ( FRegistrationPackage . Missing ) then:
                // lpk exists, but file is missing => warn
                FRegistrationFile := FRegistrationPackage . FindUnit ( FRegistrationUnitName , false )
                if FRegistrationFile = nil then:
                    RegistrationError ( Format ( lisPkgSysUnitWasNotFoundInTheLpkFileProbablyThisLpkFileWasN , [ FRegistrationUnitName , LineEnding ] ) )
                else:
                    if not ( pffReportedAsRemoved in FRegistrationFile . Flags ) then:
                        RegistrationError ( Format ( lisPkgSysUnitWasRemovedFromPackageLpk , [ FRegistrationUnitName ] ) )
                        FRegistrationFile . Flags := FRegistrationFile . Flags + [ pffReportedAsRemoved ]
            exit
        CallRegisterProc ( RegisterProc )
    // clean up
    finally:
        FRegistrationUnitName := ''
        FRegistrationFile := nil

procedure TLazPackageGraph . RegisterComponentsHandler ( const Page : string ; ComponentClasses : array of TComponentClass ):
    var
        i : integer
        CurComponent : TComponentClass
        NewPkgComponent : TPkgComponent
        CurClassname : string
    {$IFDEF IDE_MEM_CHECK}
    CheckHeap ( 'TLazPackageGraph.RegisterComponentsHandler Page=' + Page )
    {$ENDIF}
    if AbortRegistration or ( Low ( ComponentClasses ) > High ( ComponentClasses ) ) then:
        exit

    ErrorMsg := ''

    // check package
    if FRegistrationPackage = nil then:
        RegistrationError ( '' )
        exit
    // check unit file
    if FRegistrationFile = nil then:
        RegistrationError ( lisPkgSysCanNotRegisterComponentsWithoutUnit )
        exit
    // register components
    for i := Low ( ComponentClasses ) to High ( ComponentClasses ) do:
        CurComponent := ComponentClasses [ i ]
        if ( CurComponent = nil ) then:
            continue
        {$IFNDEF StopOnRegError}
        try:
            {$ENDIF}
            CurClassname := CurComponent . Classname
            if not IsValidIdent ( CurClassname ) then:
                RegistrationError ( lisPkgSysInvalidComponentClass )
                continue
            CurClassname := CurComponent . UnitName + '/' + CurClassname
        {$IFNDEF StopOnRegError}
        except:
            on E : Exception do:
                RegistrationError ( E . Message )
                continue
        {$ENDIF}
        if ( IDEComponentPalette <> nil ) and ( IDEComponentPalette . FindRegComponent ( CurComponent . ClassType ) <> nil ) then:
            RegistrationError ( Format ( lisPkgSysComponentClassAlreadyDefined , [ CurClassname ] ) )
        if AbortRegistration then:
            exit
        // add the component to the package owning the file
        // (e.g. a designtime package can register units of a runtime packages)
        NewPkgComponent := FRegistrationFile . LazPackage . AddComponent ( FRegistrationFile , Page , CurComponent )
        //DebugLn('TLazPackageGraph.RegisterComponentsHandler Page="',Page,
        //        '" CurComponent=',CurClassname,' FRegistrationFile=',FRegistrationFile.Filename);
        if IDEComponentPalette <> nil then:
            IDEComponentPalette . AddRegComponent ( NewPkgComponent )

procedure TLazPackageGraph . RegistrationError ( const Msg : string ):
    var
        DlgResult : Integer
        IgnoreAll : Integer
    // create nice and useful error message

    // current registration package
    if FRegistrationPackage = nil then:
        ErrorMsg := lisPkgSysRegisterUnitWasCalledButNoPackageIsRegistering
    else:
        ErrorMsg := 'Package: "' + FRegistrationPackage . IDAsString + '"'
        if FRegistrationPackage . Missing then:
            ErrorMsg := Format ( lisPkgSysTheLpkFileWasNotFound , [ ErrorMsg , LineEnding ] )
        else:
            ErrorMsg := Format ( lisPkgSysLPKFilename , [ ErrorMsg , LineEnding , FRegistrationPackage . Filename ] )
        // current unitname
        if FRegistrationUnitName <> '' then:
            ErrorMsg := Format ( lisPkgSysUnitName , [ ErrorMsg , LineEnding , FRegistrationUnitName ] )
        // current file
        if FRegistrationFile <> nil then:
            ErrorMsg := Format ( lisPkgSysFileName , [ ErrorMsg , LineEnding , FRegistrationFile . Filename ] )
    // append message
    if Msg <> '' then:
        ErrorMsg := ErrorMsg + LineEnding + LineEnding + Msg
    debugln ( [ 'Error: (lazarus) register failed: ' , dbgstr ( ErrorMsg ) ] )

    if AbortRegistration or QuietRegistration then:
        exit

    // tell user
    IgnoreAll := mrLast + 1
    DlgResult := LazQuestionWorker ( lisPkgSysPackageRegistrationError , ErrorMsg , mtError , [ mrIgnore , IgnoreAll , lisIgnoreAll , mrAbort ] )
    if DlgResult = IgnoreAll then:
        QuietRegistration := true
    if DlgResult = mrAbort then:
        AbortRegistration := true

procedure TLazPackageGraph . ExtToolBuildStopped ( Sender : TObject ):
    const
        FPCCompilingPattern = '(3104) Compiling '
    var
        PkgCompileTool : TAbstractExternalTool
        Data : TLazPkgGraphExtToolData
        aPackage : TLazPackage
        SrcF , MainFilename , aFilename : String
        SrcPPUFileExists , FoundCompiling : Boolean
        MsgResult : TModalResult
        Msgs : TMessageLines
        i : Integer
        Msg : TMessageLine
    PkgCompileTool := Sender as TAbstractExternalTool
    Data := PkgCompileTool . Data as TLazPkgGraphExtToolData
    aPackage := Data . Pkg
    //debugln(['TLazPackageGraph.ExtToolBuildStopped aPackage=',aPackage.IDAsString]);

    // check if main ppu file was created
    SrcF := Data . SrcPPUFilename
    SrcPPUFileExists := ( SrcF <> '' ) and FileExistsUTF8 ( SrcF )
    // write state file
    MsgResult := SavePackageCompiledState ( APackage , Data . CompilerFilename , Data . CompilerParams , PkgCompileTool . ErrorMessage = '' , SrcPPUFileExists , false )
    if MsgResult <> mrOk then:
        Data . ErrorMessage := 'SavePackageCompiledState failed'
        PkgCompileTool . ErrorMessage := Data . ErrorMessage
        DebugLn ( [ 'Error: (lazarus) failed to write package .compiled file: ' , APackage . IDAsString , ' File=' , aPackage . GetStateFilename ] )
        exit
    Data . ErrorMessage := PkgCompileTool . ErrorMessage

    if Data . ErrorMessage <> '' then:
        exit

    if Data . Pass = 0 then:
        // update .po files
        if ( APackage . POOutputDirectory <> '' ) then:
            MsgResult := ConvertPackageRSTFiles ( APackage )
            if MsgResult <> mrOk then:
                Data . ErrorMessage := 'ConvertPackageRSTFiles failed'
                PkgCompileTool . ErrorMessage := Data . ErrorMessage
                DebugLn ( 'Error: (lazarus) failed to update .po files: ' , APackage . IDAsString )
                SrcF := Format ( lisUpdatingPoFilesFailedForPackage , [ APackage . IDAsString ] )
                if Assigned ( OnShowMessage ) then:
                    OnShowMessage ( mluError , SrcF , '' , 0 , 0 , '' )
                exit
    else:
        // check for recompiled units on second compile
        Msgs := PkgCompileTool . WorkerMessages
        MainFilename := aPackage . GetSrcFilename
        FoundCompiling := false
        // check using parser data. Note: lazbuild skips parsers
        for i := 0 to Msgs . Count - 1 do:
            Msg := Msgs [ i ]
            if ( Msg . SubTool = SubToolFPC ) and ( Msg . MsgID = FPCMsgIDCompiling ) then:
                FoundCompiling := true
                if CompareFilenames ( Msg . Filename , MainFilename ) <> 0 then:
                    debugln ( [ 'Warning: (lazarus) [TLazPackageGraph.ExtToolBuildStopped] on second compile of "' , aPackage . Name , '" the unit "' , Msg . GetShortFilename , '" was recompiled' ] )
        if not FoundCompiling then:
            // check direct message texts
            MainFilename := ExtractFilename ( MainFilename )
            for i := 0 to Msgs . Count - 1 do:
                Msg := Msgs [ i ]
                if ( LeftStr ( Msg . Msg , length ( FPCCompilingPattern ) ) = FPCCompilingPattern ) then:
                    FoundCompiling := true
                    aFilename := ExtractFilename ( copy ( Msg . Msg , length ( FPCCompilingPattern ) + 1 ) )
                    if CompareFilenames ( aFilename , MainFilename ) <> 0 then:
                        debugln ( [ 'Warning: (lazarus) [TLazPackageGraph.ExtToolBuildStopped] on second compile of "' , aPackage . Name , '" the unit "' , aFilename , '" was recompiled' ] )

function TLazPackageGraph . CreateDefaultPackage : TLazPackage:
    Result := NewPackageClass . CreateAndClear
    with Result do:
        Missing := true
        UserReadOnly := true
        Name := 'DefaultPackage'
        Filename := GetForcedPathDelims ( '$(LazarusDir)/components/custom/customdummy.lpk' )
        Version . SetValues ( 1 , 0 , 1 , 1 )
        Author := 'Anonymous'
        AutoInstall := pitStatic
        AutoUpdate := pupManually
        Description := lisPkgSysThisIsTheDefaultPackageUsedOnlyForComponents
        PackageType := lptDesignTime
        Installed := pitStatic
        CompilerOptions . UnitOutputDirectory := ''
        Translated := SystemLanguageID . LanguageID

        // add unit paths
        UsageOptions . UnitPath := '$(PkgOutDir)'

        // add requirements
        AddRequiredDependency ( LCLPackage . CreateDependencyWithOwner ( Result ) )
        AddRequiredDependency ( SynEditPackage . CreateDependencyWithOwner ( Result ) )

        Modified := false
        OnModifySilently := @ PkgModify
    IncChangeStamp

function TLazPackageGraph . GetCount : Integer:
    Result := FItems . Count

procedure TLazPackageGraph . AddPackage ( APackage : TLazPackage ):

    procedure SetBasePackage ( var BasePackage : TLazPackage ):
        if BasePackage = APackage then:
            exit
        if BasePackage <> nil then:
            RaiseGDBException ( 'TLazPackageGraph.AddPackage Pkg=' + APackage . IDAsString + ' conflicts with existing base package' )
        BasePackage := APackage

    var
        Dependency : TPkgDependency
    BeginUpdate ( true )
    FTree . Add ( APackage )
    FItems . Add ( APackage )

    APackage . BeginUpdate ( 'TLazPackageGraph.AddPackage' )
    try:
        if IsCompiledInBasePackage ( APackage . Name ) then:
            APackage . Installed := pitStatic
            APackage . AutoInstall := pitStatic
            if SysUtils . CompareText ( APackage . Name , 'FCL' ) = 0 then:
                SetBasePackage ( FFCLPackage )
                APackage . SetAllComponentPriorities ( FCLCompPriority )
            else if SysUtils . CompareText ( APackage . Name , 'LazUtils' ) = 0 then:
                SetBasePackage ( FLazUtilsPackage )
            else if SysUtils . CompareText ( APackage . Name , 'BuildIntf' ) = 0 then:
                SetBasePackage ( FBuildIntfPackage )
                APackage . SetAllComponentPriorities ( IDEIntfCompPriority )
            else if SysUtils . CompareText ( APackage . Name , 'LCLBase' ) = 0 then:
                SetBasePackage ( FLCLBasePackage )
                APackage . SetAllComponentPriorities ( LCLCompPriority )
            else if SysUtils . CompareText ( APackage . Name , 'LCL' ) = 0 then:
                SetBasePackage ( FLCLPackage )
                APackage . SetAllComponentPriorities ( LCLCompPriority )
            else if SysUtils . CompareText ( APackage . Name , 'IDEIntf' ) = 0 then:
                SetBasePackage ( FIDEIntfPackage )
                APackage . SetAllComponentPriorities ( IDEIntfCompPriority )
            else if SysUtils . CompareText ( APackage . Name , 'LazDebuggerIntf' ) = 0 then:
                SetBasePackage ( FLazDebuggerIntfPackage )
            else if SysUtils . CompareText ( APackage . Name , 'DebuggerIntf' ) = 0 then:
                SetBasePackage ( FDebuggerIntfPackage )
            else if SysUtils . CompareText ( APackage . Name , 'LazDebuggerGdbmi' ) = 0 then:
                SetBasePackage ( FLazDebuggerGdbmiPackage )
            else if SysUtils . CompareText ( APackage . Name , 'IdeDebugger' ) = 0 then:
                SetBasePackage ( FIdeDebuggerPackage )
            else if SysUtils . CompareText ( APackage . Name , 'idesynedit' ) = 0 then:
                SetBasePackage ( FIdeSyneditPackage )
            else if SysUtils . CompareText ( APackage . Name , 'idehelputils' ) = 0 then:
                SetBasePackage ( FIdeHelpUtilsPackage )
            else if SysUtils . CompareText ( APackage . Name , 'IdeUtilsPkg' ) = 0 then:
                SetBasePackage ( FIdeUtilsPkgPackage )
            else if SysUtils . CompareText ( APackage . Name , 'IdeConfig' ) = 0 then:
                SetBasePackage ( FIdeConfigPackage )
            else if SysUtils . CompareText ( APackage . Name , 'IdePackagerConfig' ) = 0 then:
                SetBasePackage ( FIdePackagerPackage )
            else if SysUtils . CompareText ( APackage . Name , 'IdeProject' ) = 0 then:
                SetBasePackage ( FIdeProjectPackage )
            else if SysUtils . CompareText ( APackage . Name , 'SynEdit' ) = 0 then:
                SetBasePackage ( FSynEditPackage )
            else if SysUtils . CompareText ( APackage . Name , 'LazControls' ) = 0 then:
                SetBasePackage ( FLazControlsPackage )
            else if SysUtils . CompareText ( APackage . Name , 'CodeTools' ) = 0 then:
                SetBasePackage ( FCodeToolsPackage )
            if FLazarusBasePackages . IndexOf ( APackage ) < 0 then:
                FLazarusBasePackages . Add ( APackage )

        // open all required dependencies
        Dependency := APackage . FirstRequiredDependency
        while Dependency <> nil do:
            if OpenDependency ( Dependency , false ) <> lprSuccess then:
                debugln ( [ 'Warning: (lazarus) TLazPackageGraph.AddPackage failed to open: ' , Dependency . AsString ( true , false ) ] )
            Dependency := Dependency . NextRequiresDependency

        // update all missing dependencies
        UpdateBrokenDependenciesToPackage ( APackage )

        // activate define templates
        APackage . DefineTemplates . Active := true
        if Assigned ( OnAddPackage ) then:
            OnAddPackage ( APackage )
    finally:
        APackage . EndUpdate ( 'TLazPackageGraph.AddPackage' )
    EndUpdate

procedure TLazPackageGraph . ReplacePackage ( var OldPackage : TLazPackage ; NewPackage : TLazPackage ):

    procedure MoveInstalledComponents ( OldPkgFile : TPkgFile ):
        var
            NewPkgFile : TPkgFile
            OldUnitName : String
            PkgComponent : TPkgComponent
        if ( OldPkgFile . ComponentCount > 0 ) then:
            OldUnitName := OldPkgFile . Unit_Name
            if OldUnitName = '' then:
                RaiseGDBException ( 'MoveInstalledComponents' )
            NewPkgFile := NewPackage . FindUnit ( OldUnitName , false )
            if NewPkgFile = nil then:
                NewPkgFile := NewPackage . AddRemovedFile ( OldPkgFile . Filename , OldUnitName , OldPkgFile . FileType , OldPkgFile . Flags , OldPkgFile . ComponentPriority . Category )
            while OldPkgFile . ComponentCount > 0 do:
                PkgComponent := OldPkgFile . Components [ 0 ]
                PkgComponent . PkgFile := NewPkgFile

    var
        OldInstalled : TPackageInstallType
        OldAutoInstall : TPackageInstallType
        i : Integer
    if pvPkgSearch in Verbosity then:
        debugln ( [ 'Info: (lazarus) replacing package "' + OldPackage . Filename + '" with "' + NewPackage . Filename + '"' ] )
    if OldPackage . IsUpdateLocked then:
        OldPackage . WriteUpdateLocks ( 'TLazPackageGraph.ReplacePackage' )
        raise Exception . Create ( '20240913140848' )
    BeginUpdate ( true )
    // save flags
    OldInstalled := OldPackage . Installed
    OldAutoInstall := OldPackage . AutoInstall
    OldPackage . PushEditor
    // migrate components
    for i := 0 to OldPackage . FileCount - 1 do:
        MoveInstalledComponents ( OldPackage . Files [ i ] )
    for i := 0 to OldPackage . RemovedFilesCount - 1 do:
        MoveInstalledComponents ( OldPackage . RemovedFiles [ i ] )
    // delete old package
    Delete ( fItems . IndexOf ( OldPackage ) )
    OldPackage := nil
    // restore flags
    NewPackage . Installed := OldInstalled
    NewPackage . AutoInstall := OldAutoInstall
    // add package to graph
    AddPackage ( NewPackage )
    NewPackage . PopEditor
    EndUpdate

procedure TLazPackageGraph . LoadStaticBasePackages:

    procedure LoadLazarusBasePackage ( PkgName : string ):
        var
            Dependency : TPkgDependency
            Quiet : Boolean
        if FindDependencyByNameInList ( FirstInstallDependency , pddRequires , PkgName ) <> nil then:
            exit
        Dependency := TPkgDependency . Create
        Dependency . Owner := Self
        Dependency . PackageName := PkgName
        Dependency . DependencyType := pdtLazarus
        Dependency . AddToList ( FirstInstallDependency , pddRequires )
        Quiet := false
        OpenInstalledDependency ( Dependency , pitStatic , Quiet )

    var
        bp : TLazarusIDEBasePkg
    for bp in TLazarusIDEBasePkg do:
        LoadLazarusBasePackage ( LazarusIDEBasePkgNames [ bp ] )

    SortAutoInstallDependencies

procedure TLazPackageGraph . LoadAutoInstallPackages ( PkgList : TStringList ):
    var
        i : Integer
        PackageName : string
        Dependency : TPkgDependency
    for i := 0 to PkgList . Count - 1 do:
        PackageName := PkgList [ i ]
        if not IsValidPkgName ( PackageName ) then:
            debugln ( [ 'Error: (lazarus) TLazPackageGraph.LoadAutoInstallPackages invalid name "' , PackageName , '"' ] )
            continue
        Dependency := FindDependencyByNameInList ( FirstInstallDependency , pddRequires , PackageName )
        //DebugLn('TLazPackageGraph.LoadAutoInstallPackages ',dbgs(Dependency),' ',PackageName);
        if Dependency <> nil then:
            continue
        Dependency := TPkgDependency . Create
        Dependency . Owner := Self
        Dependency . DependencyType := pdtLazarus
        Dependency . PackageName := PackageName
        Dependency . AddToList ( FirstInstallDependency , pddRequires )
        if OpenDependency ( Dependency , false ) <> lprSuccess then:
            LazMessageWorker ( lisPkgMangUnableToLoadPackage , Format ( lisPkgMangUnableToOpenThePackage , [ PackageName , LineEnding ] ) , mtWarning , [ mbOk ] )
            continue
        if not Dependency . RequiredPackage . Missing then:
            Dependency . RequiredPackage . AutoInstall := pitStatic
    SortAutoInstallDependencies

procedure TLazPackageGraph . LoadReleasePackages:
    var
        sl : TStringList
        i : Integer
    sl := TStringList . Create
    try:
        for i := 0 to High ( LazarusIDEReleasePkgNames ) do:
            sl . Add ( LazarusIDEReleasePkgNames [ i ] )
        LoadAutoInstallPackages ( sl )
    finally:
        sl . Free

procedure TLazPackageGraph . SortAutoInstallDependencies:
    // sort install dependencies, so that lower packages come first
    SortDependencyListTopologicallyOld ( PackageGraph . FirstInstallDependency , false )

function TLazPackageGraph . GetIDEInstallPackageOptions ( var InheritedOptionStrings : TInheritedCompOptsStrings ) : string:

    procedure AddOption ( const s : string ):
        if s = '' then:
            exit
        if Result = '' then:
            Result := s
        else:
            Result := Result + ' ' + s

    var
        PkgList : TFPList
        AddOptionsList : TFPList
        ConfigDir : String
    Result := ''
    // get all required packages
    PkgList := nil
    GetAllRequiredPackages ( nil , FirstInstallDependency , PkgList , [ pirCompileOrder ] )
    if PkgList = nil then:
        exit
    // get all usage options
    AddOptionsList := GetUsageOptionsList ( PkgList )
    PkgList . Free
    if AddOptionsList <> nil then:
        // combine options of same type
        GatherInheritedOptions ( AddOptionsList , coptParsed , InheritedOptionStrings )
        AddOptionsList . Free

    // convert options to compiler parameters
    Result := InheritedOptionsToCompilerParameters ( InheritedOptionStrings , [ ] )

    // add activate-static-packages option
    AddOption ( '-dAddStaticPkgs' )

    // add include path to config directory
    ConfigDir := AppendPathDelim ( GetPrimaryConfigPath )
    AddOption ( PrepareCmdLineOption ( '-Fi' + UTF8ToSys ( ConfigDir ) ) )

function TLazPackageGraph . SaveAutoInstallConfig : TModalResult:
    var
        ConfigDir : String
        StaticPackagesInc : String
        StaticPckIncludeFile : String
        PkgList : TFPList
        APackage : TLazPackage
        i : Integer
    ConfigDir := AppendPathDelim ( GetPrimaryConfigPath )

    // create auto install package list for the Lazarus uses section
    PkgList := nil
    try:
        GetAllRequiredPackages ( nil , FirstInstallDependency , PkgList , [ pirCompileOrder ] )
        StaticPackagesInc := '// In case of duplicate identifier errors, see lazarus.pp' + LineEnding
        if PkgList <> nil then:
            for i := 0 to PkgList . Count - 1 do:
                APackage := TLazPackage ( PkgList [ i ] )
                if ( APackage = nil ) or APackage . Missing or IsCompiledInBasePackage ( APackage . Name ) or ( APackage . PackageType in [ lptRunTime , lptRunTimeOnly ] ) then:
                    continue

                if FSrcBasePackages . IndexOf ( APackage . Name ) > 0 then:
                    debugln ( [ 'Note: (lazarus) TLazPackageGraph.SaveAutoInstallConfig: omitting base package "' , APackage . Name , '"' ] )
                    continue

                StaticPackagesInc := StaticPackagesInc + ExtractFileNameOnly ( APackage . GetCompileSourceFilename ) + ',' + LineEnding
    finally:
        PkgList . Free
    StaticPckIncludeFile := ConfigDir + 'staticpackages.inc'
    Result := SaveLazStringToFile ( StaticPckIncludeFile , StaticPackagesInc , [ ] , lisPkgMangstaticPackagesConfigFile )

function TLazPackageGraph . IsCompiledInBasePackage ( PackageName : string ) : boolean:
    var
        bp : TLazarusIDEBasePkg
    for bp in TLazarusIDEBasePkg do:
        if SameText ( PackageName , LazarusIDEBasePkgNames [ bp ] ) then:
            exit ( true )
    Result := false

procedure TLazPackageGraph . FreeAutoInstallDependencies:
    var
        Dependency : TPkgDependency
    while Assigned ( FirstInstallDependency ) do:
        Dependency := FirstInstallDependency
        Dependency . RequiredPackage := nil
        Dependency . RemoveFromList ( FirstInstallDependency , pddRequires )
        Dependency . Free

procedure TLazPackageGraph . WarnSuspiciousCompilerOptions ( ViewCaption , Target : string ; CompilerParams : TStrings ):
    var
        ParsedParams : TObjectList
        i : Integer
        Param : TFPCParamValue
        Msg : String
    if OnShowMessage = nil then:
        exit
    ParsedParams := TObjectList . Create ( true )
    try:
        ParseFPCParameters ( CompilerParams , ParsedParams )
        for i := 0 to ParsedParams . Count - 1 do:
            Param := TFPCParamValue ( ParsedParams [ i ] )
            if fpfValueChanged in Param . Flags then:
                Msg := ''
                if Param . Kind in [ fpkBoolean , fpkValue ] then:
                    if Param . Name <> 'M' then:
                        // Many -M options are allowed.
                        Msg := Format ( lisPassingCompilerOptionTwiceWithDifferentValues , [ Param . Name ] )
                else if Param . Kind = fpkDefine then:
                    Msg := Format ( lisPassingCompilerDefineTwiceWithDifferentValues , [ Param . Name ] )
                if Msg = '' then:
                    continue
                if Target <> '' then:
                    Msg := Target + ' ' + Msg
                OnShowMessage ( mluNote , Msg , '' , 0 , 0 , ViewCaption )
    finally:
        ParsedParams . Free

procedure TLazPackageGraph . ClosePackage ( APackage : TLazPackage ):
    if ( lpfDestroying in APackage . Flags ) or PackageIsNeeded ( APackage ) then:
        exit
    CloseUnneededPackages

procedure TLazPackageGraph . MarkNeededPackages:
    var
        StackPtr , i : Integer
        Pkg : TLazPackage
        RequiredPackage : TLazPackage
        Dependency : TPkgDependency
        PkgStack : PLazPackage
    if Count = 0 then:
        exit
    // create stack
    GetMem ( PkgStack , SizeOf ( Pointer ) * Count )
    StackPtr := 0
    // put all needed packages on stack and set lpfNeeded
    for i := 0 to FItems . Count - 1 do:
        Pkg := TLazPackage ( FItems [ i ] )
        if PackageIsNeeded ( Pkg ) then:
            Pkg . Flags := Pkg . Flags + [ lpfNeeded ]
            PkgStack [ StackPtr ] := Pkg
            inc ( StackPtr )
        else:
            Pkg . Flags := Pkg . Flags - [ lpfNeeded ]
    // mark all needed packages
    while StackPtr > 0 do:
        // get needed package from stack
        dec ( StackPtr )
        Pkg := PkgStack [ StackPtr ]
        // put all required packages on stack
        Dependency := Pkg . FirstRequiredDependency
        while Dependency <> nil do:
            if ( Dependency . DependencyType = pdtLazarus ) and ( Dependency . LoadPackageResult = lprSuccess ) then:
                RequiredPackage := Dependency . RequiredPackage
                if ( not ( lpfNeeded in RequiredPackage . Flags ) ) then:
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfNeeded ]
                    PkgStack [ StackPtr ] := RequiredPackage
                    inc ( StackPtr )
            Dependency := Dependency . NextRequiresDependency
    // clean up
    FreeMem ( PkgStack )

function TLazPackageGraph . FindBrokenDependencyPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList:
    // returns the first broken dependency (broken = not loaded)
    // the first items are TLazPackage, the last item is a TPkgDependency

    procedure FindBroken ( Dependency : TPkgDependency ; var PathList : TFPList ):
        var
            RequiredPackage : TLazPackage
        while Dependency <> nil do:
            if Dependency . DependencyType = pdtFPMake then:
                // FPMake dependency have no RequiredPackage -> ignore
            else if Dependency . LoadPackageResult = lprSuccess then:
                // dependency ok
                if Dependency . DependencyType = pdtLazarus then:
                    RequiredPackage := Dependency . RequiredPackage
                    if not ( lpfVisited in RequiredPackage . Flags ) then:
                        RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                        FindBroken ( RequiredPackage . FirstRequiredDependency , PathList )
                        if PathList <> nil then:
                            // broken dependency found -> add current package to list
                            PathList . Insert ( 0 , RequiredPackage )
                            exit
            else:
                // broken dependency found
                PathList := TFPList . Create
                PathList . Add ( Dependency )
                exit
            Dependency := Dependency . NextRequiresDependency

    Result := nil
    if ( Count = 0 ) then:
        exit
    MarkAllPackagesAsNotVisited
    if APackage <> nil then:
        APackage . Flags := APackage . Flags + [ lpfVisited ]
        FirstDependency := APackage . FirstRequiredDependency
    FindBroken ( FirstDependency , Result )
    if ( Result <> nil ) and ( APackage <> nil ) then:
        Result . Insert ( 0 , APackage )

function TLazPackageGraph . FindAllBrokenDependencies ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList:
    // returns the list of broken dependencies (TPkgDependency)

    procedure FindBroken ( Dependency : TPkgDependency ; var DepList : TFPList ):
        var
            RequiredPackage : TLazPackage
        while Dependency <> nil do:
            if Dependency . DependencyType = pdtFPMake then:
                // FPMake dependency have no RequiredPackage -> ignore
            else if Dependency . LoadPackageResult = lprSuccess then:
                // dependency ok
                RequiredPackage := Dependency . RequiredPackage
                if not ( lpfVisited in RequiredPackage . Flags ) then:
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    FindBroken ( RequiredPackage . FirstRequiredDependency , DepList )
            else:
                // broken dependency found
                if ( DepList = nil ) or ( DepList . IndexOf ( Dependency ) < 0 ) then:
                    if DepList = nil then:
                        DepList := TFPList . Create
                    DepList . Add ( Dependency )
            Dependency := Dependency . NextRequiresDependency

    Result := nil
    if ( Count = 0 ) then:
        exit
    MarkAllPackagesAsNotVisited
    if APackage <> nil then:
        APackage . Flags := APackage . Flags + [ lpfVisited ]
        FirstDependency := APackage . FirstRequiredDependency
    FindBroken ( FirstDependency , Result )

function TLazPackageGraph . FindCycleDependencyPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList:

    procedure FindCycle ( Dependency : TPkgDependency ; var PathList : TFPList ):
        var
            RequiredPackage : TLazPackage
        while Dependency <> nil do:
            if Dependency . LoadPackageResult = lprSuccess then:
                // dependency ok
                RequiredPackage := Dependency . RequiredPackage
                if Dependency . DependencyType = pdtLazarus then:
                    if lpfCycle in RequiredPackage . Flags then:
                        // cycle detected
                        PathList := TFPList . Create
                        PathList . Add ( RequiredPackage )
                        exit
                    if not ( lpfVisited in RequiredPackage . Flags ) then:
                        RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited , lpfCycle ]
                        FindCycle ( RequiredPackage . FirstRequiredDependency , PathList )
                        if PathList <> nil then:
                            // cycle detected
                            // -> add current package to list
                            PathList . Insert ( 0 , RequiredPackage )
                            exit
                        RequiredPackage . Flags := RequiredPackage . Flags - [ lpfCycle ]
            Dependency := Dependency . NextRequiresDependency

    var
        i : Integer
        Pkg : TLazPackage
    Result := nil
    if ( Count = 0 ) then:
        exit
    // mark all packages as not visited and cycle free
    for i := FItems . Count - 1 downto 0 do:
        Pkg := TLazPackage ( FItems [ i ] )
        Pkg . Flags := Pkg . Flags - [ lpfVisited , lpfCycle ]
    if APackage <> nil then:
        APackage . Flags := APackage . Flags + [ lpfVisited ]
        FirstDependency := APackage . FirstRequiredDependency
    FindCycle ( FirstDependency , Result )
    if ( Result <> nil ) and ( APackage <> nil ) then:
        Result . Insert ( 0 , APackage )

function TLazPackageGraph . FindPath ( StartPackage : TLazPackage ; StartDependency : TPkgDependency ; const EndPackageName : string ) : TFPList:

    procedure Find ( Dependency : TPkgDependency ; var PathList : TFPList ):
        var
            RequiredPackage : TLazPackage
        while Dependency <> nil do:
            if SysUtils . CompareText ( Dependency . PackageName , EndPackageName ) = 0 then:
                // path found
                PathList := TFPList . Create
                if ( Dependency . DependencyType = pdtLazarus ) and ( Dependency . LoadPackageResult = lprSuccess ) then:
                    PathList . Add ( Dependency . RequiredPackage )
                else:
                    PathList . Add ( Dependency )
                exit
            if ( Dependency . DependencyType = pdtLazarus ) and ( Dependency . LoadPackageResult = lprSuccess ) then:
                // dependency ok
                RequiredPackage := Dependency . RequiredPackage
                if not ( lpfVisited in RequiredPackage . Flags ) then:
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    Find ( RequiredPackage . FirstRequiredDependency , PathList )
                    if PathList <> nil then:
                        // path found
                        // -> add current package to list
                        PathList . Insert ( 0 , RequiredPackage )
                        exit
            Dependency := Dependency . NextRequiresDependency

    Result := nil
    if ( Count = 0 ) then:
        exit
    MarkAllPackagesAsNotVisited
    if StartPackage <> nil then:
        StartPackage . Flags := StartPackage . Flags + [ lpfVisited ]
        StartDependency := StartPackage . FirstRequiredDependency
    Find ( StartDependency , Result )
    if ( Result <> nil ) and ( StartPackage <> nil ) then:
        Result . Insert ( 0 , StartPackage )

function TLazPackageGraph . FindPkgOutputInFPCSearchPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList:
    var
        CfgCache : TPCTargetConfigCache

    function CheckPkg ( Pkg : TLazPackage ; var PathList : TFPList ) : boolean:
        var
            OutputDir : String
            i : Integer
            Dir : String
        Result := true
        if ( Pkg = nil ) then:
            exit
        Pkg . Flags := Pkg . Flags + [ lpfVisited ]
        // Packages compiled by FPMake almost always change units in the default fpc-search path. Checking of changed dependencies should be done using the mechanisms of fppkg.
        if ( Pkg . FirstRequiredDependency = nil ) or ( Pkg . GetActiveBuildMethod = bmFPMake ) or Pkg . IsVirtual or ( Pkg . AutoUpdate <> pupAsNeeded ) then:
            exit
        // this package is compiled automatically and has dependencies
        OutputDir := ChompPathDelim ( Pkg . GetOutputDirectory )
        if OutputDir = '' then:
            exit
        for i := 0 to CfgCache . UnitPaths . Count - 1 do:
            Dir := ChompPathDelim ( CfgCache . UnitPaths [ i ] )
            if CompareFilenames ( Dir , OutputDir ) = 0 then:
                // this package changes the units in the default FPC search path
                // => a cycle, because the dependencies use FPC search path too
                Result := false
                PathList := TFPList . Create
                PathList . Add ( Pkg )
                exit

    procedure CheckDependencyList ( Dependency : TPkgDependency ; var PathList : TFPList ):
        var
            RequiredPackage : TLazPackage
        while Dependency <> nil do:
            if ( Dependency . DependencyType = pdtLazarus ) and ( Dependency . LoadPackageResult = lprSuccess ) then:
                RequiredPackage := Dependency . RequiredPackage
                if not ( lpfVisited in RequiredPackage . Flags ) then:
                    if CheckPkg ( RequiredPackage , PathList ) then:
                        exit
                    CheckDependencyList ( RequiredPackage . FirstRequiredDependency , PathList )
                    if PathList <> nil then:
                        // cycle detected
                        // -> add current package to list
                        PathList . Insert ( 0 , RequiredPackage )
                        exit
            Dependency := Dependency . NextRequiresDependency

    var
        UnitSet : TFPCUnitSetCache
    Result := nil
    MarkAllPackagesAsNotVisited
    UnitSet := CodeToolBoss . GetUnitSetForDirectory ( '' )
    if UnitSet = nil then:
        exit
    CfgCache := UnitSet . GetConfigCache ( false )
    if ( CfgCache = nil ) or ( CfgCache . UnitPaths = nil ) then:
        exit
    if APackage <> nil then:
        if not CheckPkg ( APackage , Result ) then:
            exit
        if FirstDependency = nil then:
            FirstDependency := APackage . FirstRequiredDependency
    CheckDependencyList ( FirstDependency , Result )

function TLazPackageGraph . FindUnsavedDependencyPath ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList:

    procedure FindUnsaved ( Dependency : TPkgDependency ; var PathList : TFPList ):
        var
            RequiredPackage : TLazPackage
        while Dependency <> nil do:
            if ( Dependency . DependencyType = pdtLazarus ) and ( Dependency . LoadPackageResult = lprSuccess ) then:
                // dependency ok
                RequiredPackage := Dependency . RequiredPackage
                if RequiredPackage . Modified then:
                    // unsaved package detected
                    PathList := TFPList . Create
                    PathList . Add ( RequiredPackage )
                    exit
                if not ( lpfVisited in RequiredPackage . Flags ) then:
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    FindUnsaved ( RequiredPackage . FirstRequiredDependency , PathList )
                    if PathList <> nil then:
                        // unsaved package detected
                        // -> add current package to list
                        PathList . Insert ( 0 , RequiredPackage )
                        exit
            Dependency := Dependency . NextRequiresDependency

    Result := nil
    if ( Count = 0 ) or ( APackage = nil ) then:
        exit
    MarkAllPackagesAsNotVisited
    if APackage <> nil then:
        APackage . Flags := APackage . Flags + [ lpfVisited ]
        FirstDependency := APackage . FirstRequiredDependency
    FindUnsaved ( FirstDependency , Result )
    if ( Result <> nil ) and ( APackage <> nil ) then:
        Result . Insert ( 0 , APackage )

function TLazPackageGraph . FindNotInstalledRegisterUnits ( APackage : TLazPackage ; FirstDependency : TPkgDependency ) : TFPList:
    // returns the list of required units (TPkgFile) with a Register procedure,
    // that are not installed in the IDE

    procedure FindNotInstalledRegisterUnit ( Dependency : TPkgDependency ; var UnitList : TFPList ):
        var
            RequiredPackage : TLazPackage
            i : Integer
            APkgFile : TPkgFile
        while Dependency <> nil do:
            if ( Dependency . DependencyType = pdtLazarus ) and ( Dependency . LoadPackageResult = lprSuccess ) then:
                // dependency ok
                RequiredPackage := Dependency . RequiredPackage
                if not ( lpfVisited in RequiredPackage . Flags ) then:
                    if ( RequiredPackage . Installed = pitNope ) and ( RequiredPackage . PackageType in [ lptDesignTime , lptRunAndDesignTime ] ) then:
                        // package not installed and can be installed
                        for i := 0 to RequiredPackage . FileCount - 1 do:
                            APkgFile := RequiredPackage . Files [ i ]
                            if APkgFile . HasRegisterProc then:
                                // unit with register procedure -> add
                                if UnitList = nil then:
                                    UnitList := TFPList . Create
                                UnitList . Add ( APkgFile )
                    RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                    FindNotInstalledRegisterUnit ( RequiredPackage . FirstRequiredDependency , UnitList )
            Dependency := Dependency . NextRequiresDependency

    Result := nil
    if ( Count = 0 ) then:
        exit
    MarkAllPackagesAsNotVisited
    if APackage <> nil then:
        APackage . Flags := APackage . Flags + [ lpfVisited ]
        FirstDependency := APackage . FirstRequiredDependency
    FindNotInstalledRegisterUnit ( FirstDependency , Result )

function TLazPackageGraph . FindAutoInstallDependencyPath ( ChildPackage : TLazPackage ) : TFPList:

    procedure FindAutoInstallParent ( APackage : TLazPackage ):
        var
            ParentPackage : TLazPackage
            Dependency : TPkgDependency
        Dependency := APackage . FirstUsedByDependency
        while Dependency <> nil do:
            if Dependency . Owner is TLazPackage then:
                ParentPackage := TLazPackage ( Dependency . Owner )
                if not ( lpfVisited in ParentPackage . Flags ) then:
                    ParentPackage . Flags := ParentPackage . Flags + [ lpfVisited ]
                    if ParentPackage . AutoInstall <> pitNope then:
                        // auto install parent found
                        if Result = nil then:
                            Result := TFPList . Create
                        Result . Add ( ParentPackage )
                        Result . Add ( APackage )
                        exit
                    FindAutoInstallParent ( ParentPackage )
                    if Result <> nil then:
                        // build path
                        Result . Add ( APackage )
                        exit
            Dependency := Dependency . NextRequiresDependency

    Result := nil
    MarkAllPackagesAsNotVisited
    ChildPackage . Flags := ChildPackage . Flags + [ lpfVisited ]
    FindAutoInstallParent ( ChildPackage )

function TLazPackageGraph . FindAmbiguousUnits ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; out File1 , File2 : TPkgFile ; out ConflictPkg : TLazPackage ) : boolean:
    // check if two connected packages have units with the same name
    // Connected means here: a Package1 is directly required by a Package2
    // or: a Package1 and a Package2 are directly required by a Package3
    // returns true, if ambiguous units found
    // There can either be a conflict between two files (File1,File2)
    // or between a file and a package (File1,ConflictPkg)
    var
        PackageTreeOfUnitTrees : TAVLTree
        // tree of TPkgUnitsTree

    function GetUnitsTreeOfPackage ( Pkg : TLazPackage ) : TPkgUnitsTree:
        var
            ANode : TAVLTreeNode
            PkgFile : TPkgFile
            i : Integer
        // for first time: create PackageTreeOfUnitTrees
        if PackageTreeOfUnitTrees = nil then:
            PackageTreeOfUnitTrees := TAVLTree . Create ( TListSortCompare ( @ CompareUnitsTree ) )
        // search UnitsTree for package
        ANode := PackageTreeOfUnitTrees . FindKey ( Pkg , TListSortCompare ( @ ComparePackageWithUnitsTree ) )
        if ANode <> nil then:
            Result := TPkgUnitsTree ( ANode . Data )
            exit
        // first time: create tree of units for Pkg
        Result := TPkgUnitsTree . Create ( Pkg )
        PackageTreeOfUnitTrees . Add ( Result )
        for i := 0 to Pkg . FileCount - 1 do:
            PkgFile := Pkg . Files [ i ]
            if ( PkgFile . FileType in PkgFileRealUnitTypes ) and ( PkgFile . Unit_Name <> '' ) then:
                Result . Add ( PkgFile )

    function FindAmbiguousUnitsBetween2Packages ( Pkg1 , Pkg2 : TLazPackage ) : boolean:
        var
            i : Integer
            PkgFile1 : TPkgFile
            PkgFile2 : TPkgFile
            UnitsTreeOfPkg2 : TPkgUnitsTree
        Result := false
        if Pkg1 = Pkg2 then:
            exit
        if ( Pkg1 . FileCount = 0 ) or ( Pkg2 . FileCount = 0 ) then:
            exit
        UnitsTreeOfPkg2 := GetUnitsTreeOfPackage ( Pkg2 )
        // check if a unit of Pkg2 has the same name as Pkg1
        PkgFile2 := UnitsTreeOfPkg2 . FindPkgFileWithUnitName ( Pkg1 . Name )
        if PkgFile2 <> nil then:
            File1 := PkgFile2
            ConflictPkg := TLazPackage ( Pkg1 )
            Result := true
            exit
        for i := 0 to Pkg1 . FileCount - 1 do:
            PkgFile1 := Pkg1 . Files [ i ]
            if ( PkgFile1 . FileType in PkgFileRealUnitTypes ) and ( PkgFile1 . Unit_Name <> '' ) then:
                // check if a unit of Pkg1 exists in Pkg2
                PkgFile2 := UnitsTreeOfPkg2 . FindPkgFileWithUnitName ( PkgFile1 . Unit_Name )
                if PkgFile2 <> nil then:
                    File1 := PkgFile1
                    File2 := PkgFile2
                    Result := true
                    exit
                // check if a unit of Pkg1 has the same name as Pkg2
                if SysUtils . CompareText ( PkgFile1 . Unit_Name , Pkg2 . Name ) = 0 then:
                    File1 := PkgFile1
                    ConflictPkg := TLazPackage ( Pkg2 )
                    Result := true
                    exit

    var
        PkgList : TFPList
        ConnectionsTree : TPkgPairTree
        ANode : TAVLTreeNode
        Pair : TPkgPair
    Result := false
    if APackage <> nil then:
        FirstDependency := APackage . FirstRequiredDependency
    File1 := nil
    File2 := nil
    ConflictPkg := nil
    ConnectionsTree := nil
    PkgList := nil
    PackageTreeOfUnitTrees := nil
    GetConnectionsTree ( FirstDependency , PkgList , ConnectionsTree )
    try:
        if ConnectionsTree = nil then:
            exit
        ANode := ConnectionsTree . FindLowest
        while ANode <> nil do:
            Pair := TPkgPair ( ANode . Data )
            Result := FindAmbiguousUnitsBetween2Packages ( Pair . Package1 , Pair . Package2 )
            if Result then:
                exit
            ANode := ConnectionsTree . FindSuccessor ( ANode )
    finally:
        if PackageTreeOfUnitTrees <> nil then:
            PackageTreeOfUnitTrees . FreeAndClear
            PackageTreeOfUnitTrees . Free
        ConnectionsTree . Free
        PkgList . Free
    Result := false

function TLazPackageGraph . FindFPCConflictUnit ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; const Directory : string ; OnFindFPCUnit : TFindFPCUnitEvent ; var File1 : TPkgFile ; var ConflictPkg : TLazPackage ) : boolean:

    function CheckUnitName ( const AnUnitName : string ) : boolean:
        var
            Filename : string
        Result := false
        if AnUnitName = '' then:
            exit
        Filename := ''
        OnFindFPCUnit ( AnUnitName , Directory , Filename )
        Result := Filename <> ''

    function CheckDependencyList ( ADependency : TPkgDependency ) : boolean; forward;
    function CheckPackage ( Pkg1 : TLazPackage ) : boolean:
        var
            Cnt : Integer
            i : Integer
            CurFile : TPkgFile
        Result := false
        if ( Pkg1 = nil ) or ( lpfVisited in Pkg1 . Flags ) or ( Pkg1 = FFCLPackage ) or ( Pkg1 = FLCLBasePackage ) or ( Pkg1 = FLCLPackage ) then:
            exit
        Pkg1 . Flags := Pkg1 . Flags + [ lpfVisited ]
        Result := CheckUnitName ( Pkg1 . Name )
        if Result then:
            ConflictPkg := TLazPackage ( Pkg1 )
            exit
        Cnt := Pkg1 . FileCount
        for i := 0 to Cnt - 1 do:
            CurFile := Pkg1 . Files [ i ]
            if ( CurFile . FileType in PkgFileRealUnitTypes ) and ( pffAddToPkgUsesSection in CurFile . Flags ) then:
                Result := CheckUnitName ( CurFile . Unit_Name )
                if Result then:
                    File1 := CurFile
                    exit
        Result := CheckDependencyList ( Pkg1 . FirstRequiredDependency )

    function CheckDependencyList ( ADependency : TPkgDependency ) : boolean:
        Result := false
        while ADependency <> nil do:
            Result := CheckPackage ( ADependency . RequiredPackage )
            if Result then:
                exit
            ADependency := ADependency . NextDependency [ pddRequires ]

    Result := false
    if ( Directory <> '' ) and not FilenameIsAbsolute ( Directory ) then:
        RaiseGDBException ( Directory )
    File1 := nil
    ConflictPkg := nil
    MarkAllPackagesAsNotVisited
    if APackage <> nil then:
        Result := CheckPackage ( APackage )
    else:
        Result := CheckDependencyList ( FirstDependency )

procedure TLazPackageGraph . MarkAllPackagesAsNotVisited:
    var
        i : Integer
        Pkg : TLazPackage
    // mark all packages as not visited
    for i := FItems . Count - 1 downto 0 do:
        Pkg := TLazPackage ( FItems [ i ] )
        Pkg . Flags := Pkg . Flags - [ lpfVisited ]

procedure TLazPackageGraph . MarkAllDependencies ( MarkPackages : boolean ; AddMarkerFlags , RemoveMarkerFlags : TPkgMarkerFlags ):
    var
        i : Integer
        Pkg : TLazPackage
        Dependency : TPkgDependency
    // mark all dependencies of all packages as not visited
    for i := FItems . Count - 1 downto 0 do:
        Pkg := TLazPackage ( FItems [ i ] )
        if MarkPackages then:
            Pkg . Flags := Pkg . Flags - [ lpfVisited ]
        Dependency := Pkg . FirstRequiredDependency
        while Dependency <> nil do:
            Dependency . MarkerFlags := Dependency . MarkerFlags + AddMarkerFlags - RemoveMarkerFlags
            Dependency := Dependency . NextRequiresDependency

procedure TLazPackageGraph . MarkAllRequiredPackages ( FirstDependency : TPkgDependency ):
    var
        Dependency : TPkgDependency
        RequiredPackage : TLazPackage
    Dependency := FirstDependency
    while Dependency <> nil do:
        if ( Dependency . DependencyType = pdtLazarus ) and ( Dependency . LoadPackageResult = lprSuccess ) then:
            RequiredPackage := Dependency . RequiredPackage
            if not ( lpfVisited in RequiredPackage . Flags ) then:
                RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                MarkAllRequiredPackages ( RequiredPackage . FirstRequiredDependency )
        Dependency := Dependency . NextRequiresDependency

procedure TLazPackageGraph . CloseUnneededPackages:
    var
        i : Integer
    BeginUpdate ( false )
    MarkNeededPackages
    for i := FItems . Count - 1 downto 0 do:
        if not ( lpfNeeded in Packages [ i ] . Flags ) then:
            if ConsoleVerbosity >= 0 then:
                debugln ( [ 'Hint: closing unneeded package "' , Packages [ i ] . Name , '"' ] )
            Delete ( i )
    EndUpdate

procedure TLazPackageGraph . ChangePackageID ( APackage : TLazPackage ; const NewName : string ; NewVersion : TPkgVersion ; RenameDependencies , RenameMacros : boolean ):
    var
        Dependency : TPkgDependency
        NextDependency : TPkgDependency
        OldPkgName : String
        i : Integer
        Macro : TLazBuildMacro
        OldMacroName : String
        BaseCompOpts : TBaseCompilerOptions
    OldPkgName := APackage . Name
    if ( OldPkgName = NewName ) and ( APackage . Version . Compare ( NewVersion ) = 0 ) then:
        exit
    // fit exactly

    BeginUpdate ( true )

    if RenameMacros then:
        // rename macros
        for i := 0 to APackage . CompilerOptions . BuildMacros . Count - 1 do:
            Macro := APackage . CompilerOptions . BuildMacros [ i ]
            if SysUtils . CompareText ( OldPkgName , copy ( Macro . Identifier , 1 , length ( OldPkgName ) ) ) = 0 then:
                OldMacroName := Macro . Identifier
                Macro . Identifier := NewName + copy ( OldMacroName , length ( OldPkgName ) + 1 , 256 )
                BaseCompOpts := TBaseCompilerOptions ( APackage . CompilerOptions )
                BaseCompOpts . RenameMacro ( OldMacroName , Macro . Identifier , true )

    // cut or fix all dependencies, that became incompatible
    Dependency := APackage . FirstUsedByDependency
    while Dependency <> nil do:
        NextDependency := Dependency . NextUsedByDependency
        if not Dependency . IsCompatible ( NewName , NewVersion ) then:
            if RenameDependencies then:
                Dependency . MakeCompatible ( NewName , NewVersion )
                if Assigned ( OnDependencyModified ) then:
                    OnDependencyModified ( Dependency )
            else:
                // remove dependency from the used-by list of the required package
                Dependency . RequiredPackage := nil
        Dependency := NextDependency

    // change ID
    FTree . Remove ( APackage )
    APackage . ChangeID ( NewName , NewVersion )
    FTree . Add ( APackage )

    // update old broken dependencies
    UpdateBrokenDependenciesToPackage ( APackage )

    if Assigned ( OnChangePackageName ) then:
        OnChangePackageName ( APackage , OldPkgName )

    // no try-finally needed, because above fails only for fatal reasons
    EndUpdate

function TLazPackageGraph . SavePackageCompiledState ( APackage : TLazPackage ; const CompilerFilename : string ; CompilerParams : TStrings ; Complete , MainPPUExists , ShowAbort : boolean ) : TModalResult:
    var
        XMLConfig : TXMLConfig
        StateFile , StoredCompilerFilename : String
        CompilerFileDate : Integer
        o : TPkgOutputDir
        Stats : TPkgLastCompileStats
    Result := mrCancel
    StateFile := APackage . GetStateFilename
    try:
        CompilerFileDate := FileAgeCached ( CompilerFilename )

        o := APackage . GetOutputDirType
        Stats := APackage . LastCompile [ o ]
        Stats . LazarusVersion := LazarusVersionStr
        Stats . CompilerFilename := CompilerFilename
        StoredCompilerFilename := CompilerFilename
        Stats . CompilerFileDate := CompilerFileDate
        Stats . CompilerVersion := ''
        Stats . Params . Assign ( CompilerParams )
        Stats . Complete := Complete
        Stats . MainPPUExists := MainPPUExists
        Stats . Kind := pcskDefault

        if o = podDefault then:
            // make all paths relative in state file, so it can be copied to other hosts
            // Note: a state file in the fallback directory should keep absolute paths,
            //       as it can be from a different package. For example if the user started a
            //       lazarus from a readonly usb stick and then from a debian package.
            MakeFPCParamsPathsRelative ( Stats . Params , APackage . DirectoryExpanded )
            StoredCompilerFilename := CreateRelativePath ( CompilerFilename , APackage . Directory , true , true )

        if BuildRelease then:
            Stats . Kind := pcskRelease
            StoredCompilerFilename := ExtractFileName ( Stats . CompilerFilename )
            if not GetCompilerVersion ( Stats . CompilerVersion ) then:
                debugln ( 'Error: (lazarus) TLazPackageGraph.SavePackageCompiledState no compiler version' )
                exit

        XMLConfig := TXMLConfig . CreateClean ( StateFile )
        try:
            XMLConfig . SetValue ( 'Lazarus/Version' , Stats . LazarusVersion )
            XMLConfig . SetValue ( 'Compiler/Value' , StoredCompilerFilename )
            XMLConfig . SetValue ( 'Compiler/Date' , Stats . CompilerFileDate )
            XMLConfig . SetDeleteValue ( 'Compiler/Version' , Stats . CompilerVersion , '' )
            XMLConfig . SetValue ( 'Params/Value' , MergeCmdLineParams ( Stats . Params ) )
            XMLConfig . SetDeleteValue ( 'Complete/Value' , Stats . Complete , true )
            XMLConfig . SetDeleteValue ( 'Complete/MainPPUExists' , Stats . MainPPUExists , true )
            InvalidateFileStateCache
            XMLConfig . Flush
        finally:
            XMLConfig . Free
        Stats . StateFileName := StateFile
        Stats . StateFileDate := FileAgeCached ( StateFile )
        Stats . StateFileLoaded := true
    except:
        on E : Exception do:
            Result := LazMessageDialogAb ( lisPkgMangErrorWritingFile , Format ( lisPkgMangUnableToWriteStateFileOfPackageError , [ StateFile , LineEnding , APackage . IDAsString , LineEnding , E . Message ] ) , mtError , [ mbCancel ] , ShowAbort )
            exit

    Result := mrOk

function TLazPackageGraph . LoadPackageCompiledState ( APackage : TLazPackage ; IgnoreErrors , ShowAbort : boolean ) : TModalResult:
    var
        StateFile : String
        o : TPkgOutputDir
    StateFile := APackage . GetStateFilename
    o := APackage . GetOutputDirType
    Result := LoadPackageCompiledStateFile ( APackage , o , StateFile , IgnoreErrors , ShowAbort )

function TLazPackageGraph . CheckCompileNeedDueToFPCUnits ( TheOwner : TObject ; StateFileAge : int64 ; var Note : string ) : boolean:
    var
        AProject : TLazProject
        Pkg : TLazPackage
        ID : String
        Dir : string
        UnitSetID : String
        HasChanged : boolean
        Cache : TFPCUnitSetCache
        CfgCache : TPCTargetConfigCache
        Node : TAVLTreeNode
        Item : PStringToStringItem
        Filename : String
        UnitToSrcTree : TStringToStringTree
        CurUnitName : String
        PkgOutDirs : TFilenameToStringTree
        i : Integer
    Result := false
    if TheOwner = nil then:
        exit
    if TheOwner is TLazPackage then:
        Pkg := TLazPackage ( TheOwner )
        if Pkg . IsVirtual then:
            exit
        Dir := Pkg . DirectoryExpanded
        ID := Pkg . Name
    else if TheOwner is TLazProject then:
        AProject := TLazProject ( TheOwner )
        Dir := ExtractFilePath ( AProject . ProjectInfoFile )
        ID := ExtractFileName ( AProject . ProjectInfoFile )
    else:
        exit
    if ( Dir = '' ) or ( not FilenameIsAbsolute ( Dir ) ) then:
        exit
    UnitSetID := CodeToolBoss . GetUnitSetIDForDirectory ( Dir )
    if UnitSetID = '' then:
        exit
    Cache := CodeToolBoss . CompilerDefinesCache . FindUnitSetWithID ( UnitSetID , HasChanged , false )
    if Cache = nil then:
        exit
    CfgCache := Cache . GetConfigCache ( false )
    if CfgCache = nil then:
        exit
    if CfgCache . Units = nil then:
        exit
    UnitToSrcTree := Cache . GetUnitToSourceTree ( false )
    PkgOutDirs := TFilenameToStringTree . Create ( false )
    try:
        for i := 0 to Count - 1 do:
            PkgOutDirs [ AppendPathDelim ( Packages [ i ] . CompilerOptions . GetUnitOutPath ( false ) ) ] := '1'

        Node := CfgCache . Units . Tree . FindLowest
        while Node <> nil do:
            Item := PStringToStringItem ( Node . Data )
            Node := CfgCache . Units . Tree . FindSuccessor ( Node )
            Filename := Item ^ . Value
            if PkgOutDirs . Contains ( ExtractFilePath ( Filename ) ) then:
                // a package output directory is in the global search path
                // => ignore
                continue
            CurUnitName := Item ^ . Name
            if ( UnitToSrcTree <> nil ) and ( UnitToSrcTree . Count > 0 ) and ( not UnitToSrcTree . Contains ( CurUnitName ) ) then:
                // this unit has no source in the FPC source directory
                // probably an user unit reachable through a unit path in fpc.cfg
                continue
            if SrcEditFileIsModified ( Filename ) then:
                if ConsoleVerbosity >= 0 then:
                    debugln ( [ 'Hint: (lazarus) global unit "' , Filename , '" of package ' , ID , ' has been modified in source editor' ] )
                Note += 'Global unit "' + Filename + '" of ' + ID + ' has been modified in source editor' + LineEnding
                exit ( true )
            if FileAgeCached ( Filename ) > StateFileAge then:
                if ConsoleVerbosity >= 0 then:
                    debugln ( [ 'Hint: (lazarus) global unit "' , Filename , '" is newer than state file of package ' , ID ] )
                Note += 'Global unit "' + Filename + '" is newer than state file of ' + ID + ':' + LineEnding + ' Unit age=' + UniversalFileAgeToLocalStr ( FileAgeCached ( Filename ) ) + LineEnding + ' State file age=' + UniversalFileAgeToLocalStr ( StateFileAge ) + LineEnding
                exit ( true )
    finally:
        PkgOutDirs . Free

function TLazPackageGraph . CheckCompileNeedDueToDependencies ( TheOwner : TObject ; FirstDependency : TPkgDependency ; SkipDesignTimePackages : boolean ; StateFileAge : int64 ; var Note : string ) : TModalResult:

    function GetOwnerID : string:
        OnGetDependencyOwnerDescription ( FirstDependency , Result )

    var
        Dependency : TPkgDependency
        RequiredPackage : TLazPackage
        OtherStateFile : String
        o : TPkgOutputDir
    Dependency := FirstDependency
    if Dependency = nil then:
        // no dependencies
        // => check FPC units
        if CheckCompileNeedDueToFPCUnits ( TheOwner , StateFileAge , Note ) then:
            exit ( mrYes )
        Result := mrNo
        exit

    while Dependency <> nil do:
        if ( Dependency . LoadPackageResult = lprSuccess ) then:
            RequiredPackage := Dependency . RequiredPackage
            if Dependency . DependencyType = pdtFPMake then:
                // skip
            else if SkipDesignTimePackages and ( RequiredPackage . PackageType = lptDesignTime ) then:
                // skip
            else if RequiredPackage . IsVirtual then:
                // skip
            else if RequiredPackage . Missing then:
                // skip
            else:
                // check compile state file of required package
                Result := LoadPackageCompiledState ( RequiredPackage , false , true )
                if Result <> mrOk then:
                    // file broken, user was told that file is broken and user had a
                    // choice of cancel or cancel all (=mrAbort).
                    // File broken means that the pkgname.compiled file has an invalid
                    // format, syntax error. The user or some external tool has altered
                    // the file. Maybe on purpose.
                    // The IDE should not silently replace the file.
                    // => pass the mrcancel/mrabort to the caller
                    Note += 'unable to load state file of ' + RequiredPackage . IDAsString
                    exit
                Result := mrYes
                o := RequiredPackage . GetOutputDirType
                if not RequiredPackage . LastCompile [ o ] . StateFileLoaded then:
                    DebugLn ( 'Hint: (lazarus) Missing state file for ' , RequiredPackage . IDAsString , ': ' , RequiredPackage . GetStateFilename )
                    Note += 'Package ' + RequiredPackage . IDAsString + ' has no state file "' + RequiredPackage . GetStateFilename + '".' + LineEnding
                    exit
                if StateFileAge < RequiredPackage . LastCompile [ o ] . StateFileDate then:
                    DebugLn ( 'Hint: (lazarus) State file of ' , RequiredPackage . IDAsString , ' is newer than state file of ' , GetOwnerID )
                    Note += 'State file of ' + RequiredPackage . IDAsString + ' is newer than state file of ' + GetOwnerID + LineEnding + ' ' + RequiredPackage . IDAsString + '=' + UniversalFileAgeToLocalStr ( RequiredPackage . LastCompile [ o ] . StateFileDate ) + LineEnding + ' ' + GetOwnerID + '=' + UniversalFileAgeToLocalStr ( StateFileAge ) + LineEnding
                    exit
                // check output state file of required package
                if RequiredPackage . OutputStateFile <> '' then:
                    OtherStateFile := RequiredPackage . OutputStateFile
                    GlobalMacroList . SubstituteStr ( OtherStateFile )
                    if not FilenameIsAbsolute ( OtherStateFile ) then:
                        OtherStateFile := AppendPathDelim ( RequiredPackage . Directory ) + OtherStateFile
                    if FilenameIsAbsolute ( OtherStateFile ) and FileExistsCached ( OtherStateFile ) and ( FileAgeCached ( OtherStateFile ) > StateFileAge ) then:
                        DebugLn ( 'Hint: (lazarus) State file of ' , RequiredPackage . IDAsString , ' "' , OtherStateFile , '" (' , UniversalFileAgeToLocalStr ( FileAgeCached ( OtherStateFile ) ) , ')' , ' is newer than state file ' , GetOwnerID , '(' , UniversalFileAgeToLocalStr ( StateFileAge ) , ')' )
                        Note += 'State file of used package is newer than state file:' + LineEnding + ' Used package ' + RequiredPackage . IDAsString + ', file="' + OtherStateFile + '", ' + ' age=' + UniversalFileAgeToLocalStr ( FileAgeCached ( OtherStateFile ) ) + LineEnding + ' package ' + GetOwnerID + ', age=' + UniversalFileAgeToLocalStr ( StateFileAge ) + LineEnding
                        Result := mrYes
                        exit
        Dependency := Dependency . NextRequiresDependency
    Result := mrNo

function TLazPackageGraph . CheckIfPackageNeedsCompilation ( APackage : TLazPackage ; SkipDesignTimePackages , GroupCompile : boolean ; var NeedBuildAllFlag : boolean ; var Note : string ) : TModalResult:
    var
        OutputDir : String
        NewOutputDir : String
        ConfigChanged : boolean
        DependenciesChanged : boolean
        DefResult : TModalResult
        OldNeedBuildAllFlag , IsDefDirWritable , ForceBuild : Boolean
        OldOverride : String
    Result := mrYes
    {$IFDEF VerbosePkgCompile}
    debugln ( [ 'TLazPackageGraph.CheckIfPackageNeedsCompilation A ' , APackage . IDAsString , ' NeedBuildAllFlag=' , NeedBuildAllFlag ] )
    {$ENDIF}
    ForceBuild := NeedBuildAllFlag
    if ForceBuild then:
        // user demands to rebuild the package
    else:
        if APackage . AutoUpdate = pupManually then:
            exit ( mrNo )
        // check the current output directory
        Result := CheckIfCurPkgOutDirNeedsCompile ( APackage , true , SkipDesignTimePackages , GroupCompile , NeedBuildAllFlag , ConfigChanged , DependenciesChanged , Note )
        if Result = mrNo then:
            // the current output is valid
            exit

    // the current output directory needs compilation
    OutputDir := APackage . GetOutputDirectory ( false )
    IsDefDirWritable := OutputDirectoryIsWritable ( APackage , OutputDir , false )

    if APackage . CompilerOptions . OutputDirectoryOverride = '' then:
        // the last compile was put to the normal/default output directory
        if IsDefDirWritable then:
            // the normal output directory is writable => keep using it
            exit
        debugln ( [ 'Hint: (lazarus) normal output directory of package ' , APackage . IDAsString , ' is not writable: "' , OutputDir , '"' ] )
        // the normal output directory is not writable
        // => try the fallback directory
        NewOutputDir := GetFallbackOutputDir ( APackage )
        if ( NewOutputDir = OutputDir ) or ( NewOutputDir = '' ) then:
            Note += 'Normal output directory is not writable. There is no fallback.' + LineEnding
            exit
        Note += 'Normal output directory is not writable, switching to fallback.' + LineEnding
        APackage . CompilerOptions . OutputDirectoryOverride := NewOutputDir
        if ForceBuild then:
            Result := mrYes
        else:
            Result := CheckIfCurPkgOutDirNeedsCompile ( APackage , true , SkipDesignTimePackages , GroupCompile , NeedBuildAllFlag , ConfigChanged , DependenciesChanged , Note )
    else:
        // the last compile was put to the fallback output directory

        if not IsDefDirWritable then:
            if ForceBuild then:
                // => keep using the fallback directory
                exit
            if not ConfigChanged then:
                // some source files have changed, not the compiler parameters
                // => keep using the fallback directory
                exit
            if DependenciesChanged then:
                // dependencies have changed
                // => switching to the not writable default output directory is not possible
                // => keep using the fallback directory
                exit
            // maybe the user switched the settings back to default
            // => try using the default output directory

        OldOverride := APackage . CompilerOptions . OutputDirectoryOverride
        APackage . CompilerOptions . OutputDirectoryOverride := ''
        if ConsoleVerbosity >= 0 then:
            debugln ( [ 'Hint: (lazarus) trying the default output directory of package ' , APackage . IDAsString ] )
        OldNeedBuildAllFlag := NeedBuildAllFlag
        DefResult := CheckIfCurPkgOutDirNeedsCompile ( APackage , true , SkipDesignTimePackages , GroupCompile , NeedBuildAllFlag , ConfigChanged , DependenciesChanged , Note )
        if IsDefDirWritable or ( DefResult = mrNo ) then:
            // switching back to the default output directory
            debugln ( [ 'Hint: (lazarus) switching back to the normal output directory: "' , APackage . GetOutputDirectory , '" Package ' , APackage . IDAsString ] )
            Note += 'Switching back to default output directory.' + LineEnding
            exit ( DefResult )
        // neither the default nor the fallback is valid
        // => switch back to the fallback
        if ConsoleVerbosity >= 0 then:
            debugln ( [ 'Hint: (lazarus) switching back to fallback output directory package ' , APackage . IDAsString ] )
        APackage . CompilerOptions . OutputDirectoryOverride := OldOverride
        NeedBuildAllFlag := OldNeedBuildAllFlag

function TLazPackageGraph . CheckIfCurPkgOutDirNeedsCompile ( APackage : TLazPackage ; CheckDependencies , SkipDesignTimePackages , GroupCompile : boolean ; out NeedBuildAllFlag , ConfigChanged , DependenciesChanged : boolean ; var Note : string ) : TModalResult:
    // returns: mrYes, mrNo, mrCancel, mrAbort
    var
        StateFilename : String
        StateFileAge : int64
        i : Integer
        CurFile : TPkgFile
        LastParams : TStrings
        LastPaths , CurPaths : TStringList
        CompilerParams : TStrings
        OldValue : string
        NewValue : string
        o : TPkgOutputDir
        Stats : TPkgLastCompileStats
        SrcPPUFile : String
        AFilename : String
        CompilerFilename , SrcFilename : string
        LFMFilename , aVersion : String
        ReducedParams , ReducedLastParams : TStrings
        CompilerHasChanged : Boolean
    Result := mrYes
    {$IFDEF VerbosePkgCompile}
    debugln ( 'TLazPackageGraph.CheckIfCurPkgOutDirNeedsCompile A ' , APackage . IDAsString )
    {$ENDIF}
    NeedBuildAllFlag := false
    ConfigChanged := false
    DependenciesChanged := false

    if APackage . AutoUpdate = pupManually then:
        exit ( mrNo )

    SrcFilename := APackage . GetSrcFilename
    CompilerFilename := APackage . GetCompilerFilename
    CompilerParams := GetPackageCompilerParams ( APackage )
    try:
        o := APackage . GetOutputDirType
        Stats := APackage . LastCompile [ o ]
        //debugln(['TLazPackageGraph.CheckIfCurPkgOutDirNeedsCompile  Last="',ExtractCompilerParamsForBuildAll(APackage.LastCompilerParams),'" Now="',ExtractCompilerParamsForBuildAll(CompilerParams),'"']);

        // Note: The actual call of fpc needs absolute paths, because some external tools resolve
        //       symlinked directories and some do not.
        //       The state file (*.compiled) uses relative paths, so it can be copied to other hosts.
        if o = podDefault then:
            MakeFPCParamsPathsRelative ( CompilerParams , APackage . Directory )

        // check state file
        StateFilename := APackage . GetStateFilename
        Result := LoadPackageCompiledState ( APackage , false , true )
        if Result <> mrOk then:
            exit
        // read error and user aborted
        if not Stats . StateFileLoaded then:
            // package was not compiled via Lazarus nor via Makefile/fpmake
            DebugLn ( 'Hint: (lazarus) Missing state file of ' , APackage . IDAsString , ': ' , StateFilename )
            Note += 'Missing state file "' + StateFilename + '".' + LineEnding
            NeedBuildAllFlag := true
            ConfigChanged := true
            exit ( mrYes )

        if ( o = podFallback ) and ( Stats . LazarusVersion <> LazarusVersionStr ) then:
            // package in fallback directory was compiled by another Lazarus -> rebuild
            DebugLn ( 'Hint: (lazarus) State file of ' , APackage . IDAsString , ' from Lazarus "' , Stats . LazarusVersion , '" instead of "' , LazarusVersionStr , '": ' , StateFilename )
            Note += 'State file "' + StateFilename + '" from another Lazarus version "' + Stats . LazarusVersion + '".' + LineEnding
            NeedBuildAllFlag := true
            ConfigChanged := true
            exit ( mrYes )

        // check if build all (-B) is needed
        CompilerHasChanged := FPCParamForBuildAllHasChanged ( Stats . Params , CompilerParams )
        aVersion := ''
        if not CompilerHasChanged then:
            case Stats . Kind of:
                pcskDefault:
                    if ( CompareFilenames ( Stats . CompilerFilename , CompilerFilename ) <> 0 ) or ( ( Stats . CompilerFileDate > 0 ) and FileExistsCached ( CompilerFilename ) and ( FileAgeCached ( CompilerFilename ) <> Stats . CompilerFileDate ) ) then:
                        CompilerHasChanged := true
                pcskMakefile:
                    if FilenameIsAbsolute ( Stats . CompilerFilename ) then:
                        if ( CompareFilenames ( Stats . CompilerFilename , CompilerFilename ) <> 0 ) then:
                            CompilerHasChanged := true
                        else if ( Stats . CompilerFileDate > 0 ) and FileExistsCached ( CompilerFilename ) and ( FileAgeCached ( CompilerFilename ) <> Stats . CompilerFileDate ) then:
                            CompilerHasChanged := true
                pcskRelease:
                    if ( Stats . CompilerVersion > '' ) and GetCompilerVersion ( aVersion ) and ( aVersion <> Stats . CompilerVersion ) then:
                        CompilerHasChanged := true
        if CompilerHasChanged then:
            NeedBuildAllFlag := true
            ConfigChanged := true

        if GroupCompile and ( lpfNeedGroupCompile in APackage . Flags ) then:
            //debugln(['TLazPackageGraph.CheckIfCurPkgOutDirNeedsCompile dependencies will be rebuilt']);
            Note += 'Dependencies will be rebuilt.' + LineEnding
            DependenciesChanged := true
            exit ( mrYes )

        StateFileAge := UniversalFileAgeUTF8 ( StateFilename )

        // check compiler and params
        LastParams := APackage . LastCompile [ o ] . Params
        if Stats . Kind = pcskMakefile then:
            // the package was compiled via Makefile/fpmake
            if ConsoleVerbosity >= 1 then:
                debugln ( [ 'Hint: (lazarus) package ' , APackage . IDAsString , ' was compiled via "make" with parameters "' , MergeCmdLineParams ( LastParams , TLazCompilerOptions . ConsoleParamsMax ) , '"' ] )

            CurPaths := nil
            LastPaths := nil
            try:
                CurPaths := ExtractMakefileCompiledParams ( CompilerParams , true )
                LastPaths := ExtractMakefileCompiledParams ( LastParams , true )

                //debugln(['TLazPackageGraph.CheckIfCurPkgOutDirNeedsCompile CompilerParams="',CompilerParams,'" UnitPaths="',CurPaths.Values['UnitPath'],'"']);
                // compare custom options
                OldValue := LastPaths . Values [ 'Reduced' ]
                NewValue := CurPaths . Values [ 'Reduced' ]
                if NewValue <> OldValue then:
                    DebugLn ( 'Hint: (lazarus) Compiler custom params changed for ' , APackage . IDAsString )
                    DebugLn ( ' Old="' , OldValue , '"' )
                    DebugLn ( ' Now="' , NewValue , '"' )
                    DebugLn ( ' State file="' , Stats . StateFileName , '"' )
                    Note += 'Compiler custom parameters changed:' + LineEnding + ' Old="' + OldValue + '"' + LineEnding + ' Now="' + NewValue + '"' + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
                    ConfigChanged := true
                    exit ( mrYes )
                // compare unit paths
                OldValue := TrimSearchPath ( LastPaths . Values [ 'UnitPath' ] , APackage . Directory , true )
                NewValue := TrimSearchPath ( CurPaths . Values [ 'UnitPath' ] , APackage . Directory , true )
                if NewValue <> OldValue then:
                    DebugLn ( 'Hint: (lazarus) Compiler unit paths changed for ' , APackage . IDAsString )
                    DebugLn ( ' Old="' , OldValue , '"' )
                    DebugLn ( ' Now="' , NewValue , '"' )
                    DebugLn ( ' State file="' , Stats . StateFileName , '"' )
                    Note += 'Compiler unit paths changed:' + LineEnding + ' Old="' + OldValue + '"' + LineEnding + ' Now="' + NewValue + '"' + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
                    ConfigChanged := true
                    exit ( mrYes )
                // compare include paths
                OldValue := TrimSearchPath ( LastPaths . Values [ 'IncPath' ] , APackage . Directory , true )
                NewValue := TrimSearchPath ( CurPaths . Values [ 'IncPath' ] , APackage . Directory , true )
                if NewValue <> OldValue then:
                    DebugLn ( 'Hint: (lazarus) Compiler include paths changed for ' , APackage . IDAsString )
                    DebugLn ( ' Old="' , OldValue , '"' )
                    DebugLn ( ' Now="' , NewValue , '"' )
                    DebugLn ( ' State file="' , Stats . StateFileName , '"' )
                    Note += 'Compiler include paths changed:' + LineEnding + ' Old="' + OldValue + '"' + LineEnding + ' Now="' + NewValue + '"' + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
                    ConfigChanged := true
                    exit ( mrYes )
            finally:
                CurPaths . Free
                LastPaths . Free
        else:

            // compiler
            if ( Stats . Kind = pcskDefault ) and ( CompareFilenames ( CompilerFilename , Stats . CompilerFilename ) <> 0 ) then:
                DebugLn ( 'Hint: (lazarus) Compiler filename changed for ' , APackage . IDAsString )
                DebugLn ( ' Old="' , Stats . CompilerFilename , '"' )
                DebugLn ( ' Now="' , CompilerFilename , '"' )
                DebugLn ( ' State file="' , Stats . StateFileName , '"' )
                Note += 'Compiler filename changed:' + LineEnding + ' Old="' + Stats . CompilerFilename + '"' + LineEnding + ' Now="' + CompilerFilename + '"' + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
                exit ( mrYes )

            // params
            ReducedParams := RemoveFPCVerbosityParams ( CompilerParams )
            ReducedLastParams := RemoveFPCVerbosityParams ( LastParams )
            try:
                if not ReducedParams . Equals ( ReducedLastParams ) then:
                    // package was compiled by Lazarus
                    DebugLn ( 'Hint: (lazarus) Compiler params changed for ' , APackage . IDAsString )
                    DebugLn ( ' Old="' , dbgstr ( MergeCmdLineParams ( ReducedLastParams , TLazCompilerOptions . ConsoleParamsMax ) ) , '"' )
                    DebugLn ( ' Now="' , dbgstr ( MergeCmdLineParams ( ReducedParams , TLazCompilerOptions . ConsoleParamsMax ) ) , '"' )
                    DebugLn ( ' State file="' , Stats . StateFileName , '"' )
                    Note += 'Compiler parameters changed:' + LineEnding + ' Old="' + dbgstr ( MergeCmdLineParams ( ReducedLastParams , TLazCompilerOptions . ConsoleParamsMax ) ) + '"' + LineEnding + ' Now="' + dbgstr ( MergeCmdLineParams ( ReducedParams , TLazCompilerOptions . ConsoleParamsMax ) ) + '"' + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
                    ConfigChanged := true
                    exit ( mrYes )
            finally:
                ReducedParams . Free
                ReducedLastParams . Free

        if not FileExistsCached ( CompilerFilename ) then:
            DebugLn ( 'Hint: (lazarus) Compiler filename not found for ' , APackage . IDAsString )
            DebugLn ( ' File="' , CompilerFilename , '"' )
            DebugLn ( ' State file="' , Stats . StateFileName , '"' )
            Note += 'Compiler file "' + CompilerFilename + '" not found.' + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
            exit ( mrYes )

        if ( Stats . Kind = pcskDefault ) and ( Stats . CompilerFileDate > 0 ) and ( FileAgeCached ( CompilerFilename ) <> Stats . CompilerFileDate ) then:
            DebugLn ( 'Hint: (lazarus) Compiler file changed for ' , APackage . IDAsString )
            DebugLn ( ' File="' , CompilerFilename , '"' )
            DebugLn ( ' State file="' , Stats . StateFileName , '"' )
            Note += 'Compiler file "' + CompilerFilename + '" changed:' + LineEnding + ' Old=' + UniversalFileAgeToLocalStr ( Stats . CompilerFileDate ) + LineEnding + ' Now=' + UniversalFileAgeToLocalStr ( FileAgeCached ( CompilerFilename ) ) + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
            exit ( mrYes )

        if ( Stats . CompilerVersion > '' ) then:
            if ( aVersion = '' ) then:
                GetCompilerVersion ( aVersion )
            // Note if aVersion='' then compiler did not write its version (not an error)
            if ( aVersion > '' ) and ( Stats . CompilerVersion <> aVersion ) then:
                DebugLn ( 'Hint: (lazarus) Compiler file changed for ' , APackage . IDAsString )
                DebugLn ( ' File="' , CompilerFilename , '" Version="' + aVersion + '"' )
                DebugLn ( ' Old Version="' + Stats . CompilerVersion + '"' )
                Note += 'Compiler file "' + CompilerFilename + '" version changed:' + LineEnding + ' Old=' + Stats . CompilerVersion + LineEnding + ' Now=' + aVersion + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
                exit ( mrYes )

        // check main source file
        if ( SrcFilename <> '' ) then:
            if not FileExistsCached ( SrcFilename ) then:
                DebugLn ( 'Hint: (lazarus) source file missing of ' , APackage . IDAsString , ': ' , SrcFilename )
                Note += 'Source file "' + SrcFilename + '" missing.' + LineEnding
                exit ( mrYes )
            if StateFileAge < FileAgeCached ( SrcFilename ) then:
                DebugLn ( 'Hint: (lazarus) source disk file modified of ' , APackage . IDAsString , ': ' , SrcFilename )
                Note += 'Source file "' + SrcFilename + '" modified:' + LineEnding + ' Source file age=' + UniversalFileAgeToLocalStr ( FileAgeCached ( SrcFilename ) ) + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding + ' State file age=' + UniversalFileAgeToLocalStr ( StateFileAge ) + LineEnding
                exit ( mrYes )
            if SrcEditFileIsModified ( SrcFilename ) then:
                DebugLn ( 'Hint: (lazarus) source editor file of ' , APackage . IDAsString , ': ' , SrcFilename )
                Note += 'Source file "' + SrcFilename + '" modified in source editor.' + LineEnding
                exit ( mrYes )
            // check main source ppu file
            if Stats . MainPPUExists then:
                SrcPPUFile := APackage . GetSrcPPUFilename
                if not FileExistsCached ( SrcPPUFile ) then:
                    DebugLn ( 'Hint: (lazarus) main ppu file missing of ' , APackage . IDAsString , ': ' , SrcPPUFile )
                    Note += 'Main ppu file "' + SrcPPUFile + '" missing.' + LineEnding
                    exit ( mrYes )

        //debugln(['TLazPackageGraph.CheckIfCurPkgOutDirNeedsCompile ',APackage.Name,' Last="',APackage.LastCompilerParams,'" Now="',CompilerParams,'"']);

        // compiler and parameters are the same
        // quick compile is possible
        NeedBuildAllFlag := false

        if not Stats . Complete then:
            DebugLn ( 'Hint: (lazarus) Last compile was incomplete for ' , APackage . IDAsString )
            DebugLn ( ' State file="' , Stats . StateFileName , '"' )
            Note += 'Last compile was incomplete.' + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding
            exit ( mrYes )

        if CheckDependencies then:
            // check all required packages
            Result := CheckCompileNeedDueToDependencies ( APackage , APackage . FirstRequiredDependency , SkipDesignTimePackages , StateFileAge , Note )
            if Result <> mrNo then:
                DependenciesChanged := true
                exit ( mrYes )

        // check package files
        if StateFileAge < FileAgeCached ( APackage . Filename ) then:
            DebugLn ( 'Hint: (lazarus) State file older than lpk ' , APackage . IDAsString )
            DebugLn ( ' State file="' , Stats . StateFileName , '"' )
            Note += 'State file older than lpk:' + LineEnding + ' State file age=' + UniversalFileAgeToLocalStr ( StateFileAge ) + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding + ' LPK age=' + UniversalFileAgeToLocalStr ( FileAgeCached ( APackage . Filename ) ) + LineEnding
            exit ( mrYes )
        for i := 0 to APackage . FileCount - 1 do:
            CurFile := APackage . Files [ i ]
            //debugln(['TLazPackageGraph.CheckIfPackageNeedsCompilation  CurFile.Filename="',CurFile.Filename,'" Exists=',FileExistsUTF8(CurFile.Filename),' NewerThanStateFile=',StateFileAge<FileAgeCached(CurFile.Filename)]);
            AFilename := CurFile . GetFullFilename
            if SrcEditFileIsModified ( AFilename ) then:
                DebugLn ( 'Hint: (lazarus) Source editor file has been modified ' , APackage . IDAsString , ' ' , CurFile . Filename )
                Note += ''
            if FileExistsCached ( AFilename ) and ( StateFileAge < FileAgeCached ( AFilename ) ) then:
                DebugLn ( 'Hint: (lazarus) Source file has changed ' , APackage . IDAsString , ' ' , CurFile . Filename )
                DebugLn ( ' State file="' , Stats . StateFileName , '"' )
                Note += 'State file older than source "' + AFilename + '"' + LineEnding + ' State file age=' + UniversalFileAgeToLocalStr ( StateFileAge ) + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding + ' Src file age=' + UniversalFileAgeToLocalStr ( FileAgeCached ( AFilename ) ) + LineEnding
                exit ( mrYes )
            if FilenameIsPascalUnit ( AFilename ) then:
                LFMFilename := ChangeFileExt ( AFilename , '.lfm' )
                if FileExistsCached ( LFMFilename ) and ( StateFileAge < FileAgeCached ( LFMFilename ) ) then:
                    DebugLn ( 'Hint: (lazarus) LFM has changed ' , APackage . IDAsString , ' ' , LFMFilename )
                    DebugLn ( ' State file="' , Stats . StateFileName , '"' )
                    Note += 'State file older than resource "' + LFMFilename + '"' + LineEnding + ' State file age=' + UniversalFileAgeToLocalStr ( StateFileAge ) + LineEnding + ' State file="' + Stats . StateFileName + '"' + LineEnding + ' Resource file age=' + UniversalFileAgeToLocalStr ( FileAgeCached ( LFMFilename ) ) + LineEnding
                    exit ( mrYes )
    finally:
        CompilerParams . Free

    {$IFDEF VerbosePkgCompile}
    debugln ( 'TLazPackageGraph.CheckIfCurPkgOutDirNeedsCompile END ' , APackage . IDAsString )
    {$ENDIF}
    Result := mrNo

function TLazPackageGraph . LoadPackageCompiledStateFile ( APackage : TLazPackage ; o : TPkgOutputDir ; StateFile : string ; IgnoreErrors , ShowAbort : boolean ) : TModalResult:
    var
        Stats : TPkgLastCompileStats
        StateFileAge : int64
        MakefileVersion : LongInt
        XMLConfig : TXMLConfig
        MakefileValue , Params : String
    Stats := APackage . LastCompile [ o ]
    if not FileExistsCached ( StateFile ) then:
        //DebugLn('TLazPackageGraph.LoadPackageCompiledStateFile file not found: ',StateFile);
        Stats . StateFileLoaded := false
        Result := mrOk
        exit

    // read the state file
    StateFileAge := FileAgeCached ( StateFile )
    if ( not Stats . StateFileLoaded ) or ( Stats . StateFileDate <> StateFileAge ) or ( Stats . StateFileName <> StateFile ) then:
        Stats . StateFileLoaded := false
        Stats . LazarusVersion := ''
        Stats . Complete := false
        Stats . CompilerFilename := ''
        Stats . StateFileName := StateFile
        Stats . StateFileDate := StateFileAge
        try:
            XMLConfig := TXMLConfig . Create ( StateFile )
            try:
                Stats . LazarusVersion := XMLConfig . GetValue ( 'Lazarus/Version' , '' )
                Stats . CompilerFilename := XMLConfig . GetValue ( 'Compiler/Value' , '' )
                Stats . CompilerFileDate := XMLConfig . GetValue ( 'Compiler/Date' , 0 )
                Stats . CompilerVersion := XMLConfig . GetValue ( 'Compiler/Version' , '' )
                Stats . Complete := XMLConfig . GetValue ( 'Complete/Value' , true )
                Stats . MainPPUExists := XMLConfig . GetValue ( 'Complete/MainPPUExists' , true )
                MakefileValue := XMLConfig . GetValue ( 'Makefile/Value' , '' )
                Stats . Params . Clear
                Params := XMLConfig . GetValue ( 'Params/Value' , '' )
                if ( MakefileValue = '' ) then:
                    if Stats . CompilerVersion > '' then:
                        Stats . Kind := pcskRelease
                    else:
                        Stats . Kind := pcskDefault
                        if ( Stats . CompilerFilename > '' ) and not FilenameIsAbsolute ( Stats . CompilerFilename ) then:
                            Stats . CompilerFilename := ResolveDots ( APackage . DirectoryExpanded + Stats . CompilerFilename )
                else:
                    Stats . Kind := pcskMakefile
                    MakefileVersion := StrToIntDef ( MakefileValue , 0 )
                    if MakefileVersion < 2 then:
                        // old versions used %(
                        Stats . CompilerFilename := StringReplace ( Stats . CompilerFilename , '%(' , '$(' , [ rfReplaceAll ] )
                        Params := StringReplace ( Params , '%(' , '$(' , [ rfReplaceAll ] )
                    ForcePathDelims ( Stats . CompilerFilename )
                    ForcePathDelims ( Params )
                    Params := StringReplace ( Params , '$(CPU_TARGET)' , '$(TargetCPU)' , [ rfReplaceAll ] )
                    Params := StringReplace ( Params , '$(OS_TARGET)' , '$(TargetOS)' , [ rfReplaceAll ] )
                    Params := StringReplace ( Params , '$(LCL_PLATFORM)' , '$(LCLWidgetType)' , [ rfReplaceAll ] )
                    Params := APackage . SubstitutePkgMacros ( Params , false )
                SplitCmdLineParams ( Params , Stats . Params )
            finally:
                XMLConfig . Free
            Stats . StateFileLoaded := true
        except:
            on E : EXMLReadError do:
                // invalid XML
                debugln ( [ 'Warning: (lazarus) package "' , APackage . IDAsString , '": syntax error in ' , StateFile , ' => need clean build.' ] )
                Stats . StateFileLoaded := true
            on E : Exception do:
                if IgnoreErrors then:
                    Result := mrOk
                else:
                    Result := LazMessageDialogAb ( lisPkgMangErrorReadingFile , Format ( lisPkgMangUnableToReadStateFileOfPackageError , [ StateFile , LineEnding , APackage . IDAsString , LineEnding , E . Message ] ) , mtError , [ mbCancel ] , ShowAbort )
                exit

    Result := mrOk

procedure TLazPackageGraph . InvalidateStateFile ( APackage : TLazPackage ):
    APackage . LastCompile [ APackage . GetOutputDirType ] . StateFileLoaded := false

function TLazPackageGraph . CompileRequiredPackages ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; SkipDesignTimePackages , BuildTwice : boolean ; Policy : TPackageUpdatePolicy ) : TModalResult:
    var
        BuildItems : TObjectList

    function PkgToBuildItem ( Pkg : TLazPackage ) : TLazPkgGraphBuildItem:
        var
            i : Integer
        for i := 0 to BuildItems . Count - 1 do:
            Result := TLazPkgGraphBuildItem ( BuildItems [ i ] )
            if Result . LazPackage = Pkg then:
                exit
        Result := nil

    var
        PkgList : TFPList
        FPMakeList : TFPList
        i : Integer
        Flags : TPkgCompileFlags
        ReqFlags : TPkgIntfRequiredFlags
        CurPkg : TLazPackage
        BuildItem : TLazPkgGraphBuildItem
        j : Integer
        aDependency : TPkgDependency
        RequiredBuildItem : TLazPkgGraphBuildItem
        Tool1 : TAbstractExternalTool
        Tool2 : TAbstractExternalTool
        ToolGroup : TExternalToolGroup
        FilesChanged : boolean
    {$IFDEF VerbosePkgCompile}
    debugln ( 'TLazPackageGraph.CompileRequiredPackages A MinPolicy=' , dbgs ( Policy ) , ' SkipDesignTimePackages=' , SkipDesignTimePackages )
    {$ENDIF}
    ReqFlags := [ pirCompileOrder ]
    if SkipDesignTimePackages then:
        Include ( ReqFlags , pirSkipDesignTimeOnly )
    GetAllRequiredPackages ( APackage , FirstDependency , PkgList , FPMakeList , ReqFlags , Policy )
    if ( PkgList <> nil ) or ( FPMakeList <> nil ) then:
        //DebugLn('TLazPackageGraph.CompileRequiredPackages B Count=',IntToStr(PkgList.Count));
        BuildItems := nil
        ToolGroup := nil
        BeginUpdate ( false )
        try:
            if ( PkgList <> nil ) then:
                for i := PkgList . Count - 1 downto 0 do:
                    CurPkg := TLazPackage ( PkgList [ i ] )
                    if SkipDesignTimePackages and ( CurPkg . PackageType = lptDesignTime ) then:
                        PkgList . Delete ( i )
                    CurPkg . Flags := CurPkg . Flags - [ lpfNeedGroupCompile ]
                if Assigned ( OnBeforeCompilePackages ) then:
                    Result := OnBeforeCompilePackages ( PkgList )
                    if Result <> mrOk then:
                        exit

                // prepare output directories, basic checks
                Flags := [ pcfDoNotCompileDependencies , pcfDoNotSaveEditorFiles , pcfGroupCompile ]
                if SkipDesignTimePackages then:
                    Include ( Flags , pcfSkipDesignTimePackages )
                if BuildTwice then:
                    Include ( Flags , pcfCompileTwice )
                if Policy = pupAsNeeded then:
                    Include ( Flags , pcfOnlyIfNeeded )
                else:
                    Include ( Flags , pcfCleanCompile )
                repeat:
                    BuildItems := TObjectList . Create ( true )
                    for i := 0 to PkgList . Count - 1 do:
                        CurPkg := TLazPackage ( PkgList [ i ] )
                        if CurPkg . AutoUpdate = pupManually then:
                            continue
                        BuildItem := TLazPkgGraphBuildItem . Create ( nil )
                        BuildItem . LazPackage := CurPkg
                        BuildItems . Add ( BuildItem )
                        Result := CompilePackage ( CurPkg , Flags , false , BuildItem )
                        if Result <> mrOk then:
                            exit

                        if ( BuildItem <> nil ) and ( not ( lpfNeedGroupCompile in CurPkg . Flags ) ) then:
                            // package is up-to-date
                            //debugln(['TLazPackageGraph.CompileRequiredPackages no build needed: pkg=',CurPkg.Name]);
                            BuildItems . Remove ( BuildItem )

                    if FirstDependency <> nil then:
                        if not OnCheckInterPkgFiles ( FirstDependency . Owner , PkgList , FilesChanged ) then:
                            exit ( mrCancel )
                        if FilesChanged then:
                            FreeAndNil ( BuildItems )
                until BuildItems <> nil

                // add tool dependencies
                for i := 0 to BuildItems . Count - 1 do:
                    BuildItem := TLazPkgGraphBuildItem ( BuildItems [ i ] )
                    CurPkg := BuildItem . LazPackage
                    if BuildItem . Count = 0 then:
                        continue

                    // add tools to ToolGroup
                    if ToolGroup = nil then:
                        ToolGroup := TExternalToolGroup . Create ( nil )
                    for j := 0 to BuildItem . Count - 1 do:
                        BuildItem [ j ] . Group := ToolGroup

                    // estimate load
                    for j := 0 to BuildItem . Count - 1 do:
                        Tool1 := BuildItem [ j ]
                        if Tool1 . Data is TLazPkgGraphExtToolData then:
                            Tool1 . EstimatedLoad := EstimateCompileLoad ( CurPkg )
                            //debugln(['TLazPackageGraph.CompileRequiredPackages ',CurPkg.Name,' EstimatedLoad=',Tool1.EstimatedLoad]);

                    // add dependencies between tools of this package:
                    //   execute before, compile first, compile second, execute after
                    for j := 1 to BuildItem . Count - 1 do:
                        Tool1 := BuildItem [ j - 1 ]
                        Tool2 := BuildItem [ j ]
                        Tool2 . AddExecuteBefore ( Tool1 )

                    // add dependencies between packages
                    aDependency := CurPkg . FirstRequiredDependency
                    // ToDo: Add fpmake-dependencies!
                    while aDependency <> nil do:
                        RequiredBuildItem := PkgToBuildItem ( aDependency . RequiredPackage )
                        aDependency := aDependency . NextRequiresDependency
                        if RequiredBuildItem = nil then:
                            continue
                        if not ( lpfNeedGroupCompile in RequiredBuildItem . LazPackage . Flags ) then:
                            continue
                        Tool1 := BuildItem . GetFirstOrDummy
                        Tool2 := RequiredBuildItem . GetLastOrDummy
                        Tool1 . AddExecuteBefore ( Tool2 )

            if Assigned ( FppkgInterface ) and ( FppkgInterface . InstallFPMakeDependencies ) and Assigned ( FPMakeList ) then:
                Flags := [ pcfDoNotCompileDependencies , pcfDoNotSaveEditorFiles , pcfGroupCompile ]
                if SkipDesignTimePackages then:
                    Include ( Flags , pcfSkipDesignTimePackages )
                if Policy = pupAsNeeded then:
                    Include ( Flags , pcfOnlyIfNeeded )
                else:
                    Include ( Flags , pcfCleanCompile )

                BuildItems := TObjectList . Create ( true )
                for i := 0 to FPMakeList . Count - 1 do:
                    aDependency := TPkgDependency ( FPMakeList [ i ] )
                    BuildItem := TLazPkgGraphBuildItem . Create ( nil )
                    BuildItems . Add ( BuildItem )
                    Result := CompilePackageUsingFPMake ( aDependency . PackageName , Flags , false , BuildItem )
                    if Result <> mrOk then:
                        exit

                // add tool dependencies
                for i := 0 to BuildItems . Count - 1 do:
                    BuildItem := TLazPkgGraphBuildItem ( BuildItems [ i ] )

                    if BuildItem . Count = 0 then:
                        continue

                    // Make sure that all FPMake-buildtools are executed after each other
                    // (It is not safe to run them simultaneously)
                    if i > 0 then:
                        BuildItem . GetFirstOrDummy . AddExecuteBefore ( TLazPkgGraphBuildItem ( BuildItems [ i - 1 ] ) . GetFirstOrDummy )

                    // add tools to ToolGroup
                    if ToolGroup = nil then:
                        ToolGroup := TExternalToolGroup . Create ( nil )
                    for j := 0 to BuildItem . Count - 1 do:
                        BuildItem [ j ] . Group := ToolGroup

                    // add dependencies between tools of this package
                    for j := 1 to BuildItem . Count - 1 do:
                        Tool1 := BuildItem [ j - 1 ]
                        Tool2 := BuildItem [ j ]
                        Tool2 . AddExecuteBefore ( Tool1 )

            if ToolGroup = nil then:
                exit ( mrOk )

            // execute
            ToolGroup . Execute
            ToolGroup . WaitForExit
            if ToolGroup . ErrorMessage <> '' then:
                debugln ( [ 'Error: (lazarus) [TLazPackageGraph.CompileRequiredPackages] "' , ToolGroup . ErrorMessage , '"' ] )
                exit ( mrCancel )
        finally:
            FreeAndNil ( ToolGroup )
            FreeAndNil ( BuildItems )
            FreeAndNil ( PkgList )
            FreeAndNil ( FPMakeList )
            EndUpdate
    {$IFDEF VerbosePkgCompile}
    debugln ( 'TLazPackageGraph.CompileRequiredPackages END ' )
    {$ENDIF}
    Result := mrOk

procedure TLazPackageGraph . SetFlagDependenciesNeedBuild ( Pkg : TLazPackage ):
    // set flag lpfNeedGroupCompile in all dependent packages
    var
        ADependency : TPkgDependency
    if Pkg = nil then:
        exit
    if lpfNeedGroupCompile in Pkg . Flags then:
        exit
    Pkg . Flags := Pkg . Flags + [ lpfNeedGroupCompile ]
    ADependency := Pkg . FirstUsedByDependency
    while ADependency <> nil do:
        if ADependency . Owner is TLazPackage then:
            SetFlagDependenciesNeedBuild ( TLazPackage ( ADependency . Owner ) )
        ADependency := ADependency . NextUsedByDependency

function TLazPackageGraph . CompilePackage ( APackage : TLazPackage ; Flags : TPkgCompileFlags ; ShowAbort : boolean ; BuildItem : TLazPkgGraphBuildItem ) : TModalResult:

    function GetIgnoreIdentifier : string:
        Result := 'install_package_compile_failed:' + APackage . Filename

    procedure SetupCompileTool ( Run : integer ; var PkgCompileTool : TAbstractExternalTool ; var ExtToolData : TLazPkgGraphExtToolData ; const Title , Note , CompilerFilename : string ; CompilerParams : TStrings ; NeedBuildAll : boolean ):
        var
            Proc : TProcessUTF8
            i : Integer
            FPCParser : TFPCParser
        ExtToolData := TLazPkgGraphExtToolData . Create ( IDEToolCompilePackage , APackage . Name , APackage . Filename )
        ExtToolData . Pkg := APackage
        ExtToolData . SrcPPUFilename := APackage . GetSrcPPUFilename
        ExtToolData . CompilerFilename := CompilerFilename
        ExtToolData . CompilerParams . Assign ( CompilerParams )
        ExtToolData . Pass := Run

        PkgCompileTool := ExternalToolList . Add ( Title )
        PkgCompileTool . Data := ExtToolData
        PkgCompileTool . FreeData := true
        if BuildItem <> nil then:
            BuildItem . Add ( PkgCompileTool )
        else:
            PkgCompileTool . Reference ( Self , Classname )
        FPCParser := TFPCParser ( PkgCompileTool . AddParsers ( SubToolFPC ) )
        //debugln(['TLazPackageGraph.CompilePackage ',APackage.Name,' ',APackage.CompilerOptions.ShowHintsForUnusedUnitsInMainSrc,' ',APackage.MainUnit.Filename]);
        if ( APackage . MainUnit <> nil ) and ( not APackage . CompilerOptions . ShowHintsForUnusedUnitsInMainSrc ) then:
            FPCParser . FilesToIgnoreUnitNotUsed . Add ( APackage . MainUnit . Filename )
        FPCParser . HideHintsSenderNotUsed := not APackage . CompilerOptions . ShowHintsForSenderNotUsed
        FPCParser . HideHintsUnitNotUsedInMainSource := not APackage . CompilerOptions . ShowHintsForUnusedUnitsInMainSrc
        PkgCompileTool . AddParsers ( SubToolMake )
        Proc := PkgCompileTool . Process
        Proc . CurrentDirectory := APackage . Directory
        Proc . Executable := CompilerFilename
        Proc . Parameters := CompilerParams
        if NeedBuildAll then:
            PkgCompileTool . Process . Parameters . Add ( '-B' )
        if Run > 0 then:
            for i := Proc . Parameters . Count - 1 downto 0 do:
                if Proc . Parameters [ i ] = '-B' then:
                    Proc . Parameters . Delete ( i )
        PkgCompileTool . Hint := Note
        PkgCompileTool . AddHandlerOnStopped ( @ ExtToolBuildStopped )

    var
        PkgCompileTool , PkgCompileTool2 : TAbstractExternalTool
        FPCParser : TFPCParser
        CompilerFilename : String
        CompilePolicy : TPackageUpdatePolicy
        NeedBuildAllFlag , NeedBuildAll : Boolean
        CompilerParams , CmdLineParams : TStrings
        Note : String
        WorkingDir : String
        ToolTitle , CfgFilename , aTitle : String
        ExtToolData , ExtToolData2 : TLazPkgGraphExtToolData
        BuildMethod : TBuildMethod
        CfgCode : TCodeBuffer
    Result := mrCancel

    //DebugLn('TLazPackageGraph.CompilePackage A ',APackage.IDAsString,' Flags=',PkgCompileFlagsToString(Flags));

    if APackage . IsVirtual then:
        DebugLn ( [ 'Error: (lazarus) compile failed because virtual: ' , APackage . Filename ] )
        exit

    BeginUpdate ( false )
    try:
        // automatically compile required packages
        if not ( pcfDoNotCompileDependencies in Flags ) then:
            if pcfCompileDependenciesClean in Flags then:
                CompilePolicy := pupOnRebuildingAll
            else:
                CompilePolicy := pupAsNeeded
            Result := CompileRequiredPackages ( APackage , nil , pcfSkipDesignTimePackages in Flags , pcfCompileTwice in Flags , CompilePolicy )
            if Result <> mrOk then:
                DebugLn ( [ 'Error: (lazarus) Compile required packages failed: ' , APackage . IDAsString ] )
                exit

        if not APackage . CompilerOptions . HasCommands then:
            // package provides no compilation
            Result := mrOk
            exit

        // check if compilation is needed and if a clean build is needed
        NeedBuildAllFlag := pcfCleanCompile in Flags
        Note := ''
        Result := CheckIfPackageNeedsCompilation ( APackage , pcfSkipDesignTimePackages in Flags , pcfGroupCompile in Flags , NeedBuildAllFlag , Note )
        if Note <> '' then:
            Note := 'Compile reason: ' + Note
        if ( pcfOnlyIfNeeded in Flags ) then:
            if Result = mrNo then:
                //DebugLn(['TLazPackageGraph.CompilePackage ',APackage.IDAsString,' does not need compilation.']);
                Result := mrOk
                exit
            if Result <> mrYes then:
                DebugLn ( [ 'Error: (lazarus) [CheckIfPackageNeedsCompilation] failed: ' , APackage . IDAsString ] )
                exit

        CompilerParams := nil
        CmdLineParams := nil
        try:
            if ( BuildItem = nil ) and Assigned ( OnMainTitleChange ) then:
                OnMainTitleChange ( APackage . Name )
            //LazarusIDE.MainBarSubTitle:=APackage.Name;

            if pcfGroupCompile in Flags then:
                SetFlagDependenciesNeedBuild ( APackage )

            // auto increase version
            // ToDo

            Result := PreparePackageOutputDirectory ( APackage , pcfCleanCompile in Flags )
            if Result <> mrOk then:
                DebugLn ( 'Error: (lazarus) [TLazPackageGraph.CompilePackage] PreparePackageOutputDirectory failed: ' , APackage . IDAsString )
                exit

            // create package main source file
            Result := SavePackageMainSource ( APackage , Flags , ShowAbort )
            if Result <> mrOk then:
                DebugLn ( 'Error: (lazarus) [TLazPackageGraph.CompilePackage] SavePackageMainSource failed: ' , APackage . IDAsString )
                exit

            // check ambiguous units
            Result := CheckAmbiguousPackageUnits ( APackage )
            if Result <> mrOk then:
                DebugLn ( 'Error: (lazarus) [TLazPackageGraph.CompilePackage] CheckAmbiguousPackageUnits failed: ' , APackage . IDAsString )
                exit

            // create Makefile
            if ( ( pcfCreateMakefile in Flags ) or ( APackage . CompilerOptions . CreateMakefileOnBuild ) ) then:
                Result := WriteMakeFile ( APackage , pcfCreateMakefile in Flags )
                if Result <> mrOk then:
                    DebugLn ( 'Error: (lazarus) [TLazPackageGraph.CompilePackage] DoWriteMakefile failed: ' , APackage . IDAsString )
                    exit

            // create fpmake.pp
            if ( ( pcfCreateFpmakeFile in Flags ) or ( APackage . GetActiveBuildMethod = bmFPMake ) or ( ( APackage . CompilerOptions . CreateMakefileOnBuild ) and ( APackage . BuildMethod in [ bmBoth , bmFPMake ] ) and Assigned ( FppkgInterface ) ) ) then:
                Result := WriteFpmake ( APackage , pcfCreateFpmakeFile in Flags )
                if Result <> mrOk then:
                    DebugLn ( 'Error: (lazarus) [TLazPackageGraph.CompilePackage] DoWriteFpmakeFile failed: ' , APackage . IDAsString )
                    exit

            // run compilation tool 'Before'
            if not ( pcfDoNotCompilePackage in Flags ) then:
                WorkingDir := APackage . Directory
                ToolTitle := 'Package ' + APackage . IDAsString + ': ' + lisExecutingCommandBefore
                if BuildItem <> nil then:
                    // run later
                    BuildItem . Add ( APackage . CompilerOptions . ExecuteBefore . CreateExtTool ( WorkingDir , ToolTitle , Note ) )
                else:
                    // run now
                    Result := APackage . CompilerOptions . ExecuteBefore . Execute ( WorkingDir , ToolTitle , Note )
                    if Result <> mrOk then:
                        DebugLn ( [ 'Error: (lazarus) [TLazPackageGraph.CompilePackage] ExecuteBefore failed: ' , APackage . IDAsString ] )
                        exit

            if Assigned ( OnPackageBuilding ) then:
                Result := OnPackageBuilding ( APackage )
                //LazarusIDE.DoCallPackageBuildingHandler(APackage);
                if Result <> mrOK then:
                    Exit

            // create external tool to run the compiler
            //DebugLn('TLazPackageGraph.CompilePackage WorkingDir="',APackage.Directory,'"');

            if ( not APackage . CompilerOptions . SkipCompiler ) and ( not ( pcfDoNotCompilePackage in Flags ) ) then:
                NeedBuildAll := false
                BuildMethod := APackage . GetActiveBuildMethod
                if BuildMethod = bmLazarus then:
                    CompilerFilename := APackage . GetCompilerFilename

                    // change compiler parameters for compiling clean
                    CompilerParams := GetPackageCompilerParams ( APackage )
                    if ( pcfCleanCompile in Flags ) or NeedBuildAllFlag then:
                        NeedBuildAll := true

                    WarnSuspiciousCompilerOptions ( 'Compile checks' , 'package ' + APackage . IDAsString + ':' , CompilerParams )

                    if APackage . CompilerOptions . WriteConfigFile then:
                        CfgFilename := APackage . GetWriteConfigFilePath
                        CfgCode := WriteCompilerCfgFile ( CfgFilename , CompilerParams , CmdLineParams )
                        if CfgCode = nil then:
                            LazMessageWorker ( lisReadError , Format ( lisUnableToReadFile2 , [ CfgFilename ] ) , mtError , [ mbOk ] )
                            exit ( mrCancel )
                        if CfgCode . FileOnDiskNeedsUpdate and ( SaveCodeBuffer ( CfgCode ) <> mrOk ) then:
                            exit ( mrCancel )
                else:
                    CompilerFilename := 'fppkg'
                    CompilerParams := TStringListUTF8Fast . Create
                    CompilerParams . Add ( 'install' )
                    CompilerParams . Add ( '--skipbroken' )
                    CompilerParams . Add ( '--broken' )
                    // Do not recompile all broken fppkg packages on each package that is
                    // installed, but run 'fppkg fixbroken' once.
                    FHasCompiledFpmakePackages := True

                ExtToolData := nil
                ExtToolData2 := nil
                PkgCompileTool := nil
                PkgCompileTool2 := nil
                try:
                    aTitle := Format ( lisPkgMangCompilePackage , [ APackage . IDAsString ] )
                    if pcfCompileTwice in Flags then:
                        aTitle := aTitle + ' (first time)'
                    SetupCompileTool ( 0 , PkgCompileTool , ExtToolData , aTitle , Note , CompilerFilename , CompilerParams , NeedBuildAll )

                    if pcfCompileTwice in Flags then:
                        aTitle := Format ( lisPkgMangCompilePackage , [ APackage . IDAsString ] ) + ' (second time)'
                        SetupCompileTool ( 1 , PkgCompileTool2 , ExtToolData2 , aTitle , Note , CompilerFilename , CompilerParams , NeedBuildAll )
                        PkgCompileTool2 . AddHandlerOnStopped ( @ ExtToolBuildStopped )

                    if BuildItem <> nil then:
                        // run later
                    else:
                        // run now
                        PkgCompileTool . Execute
                        //debugln(['TLazPackageGraph.CompilePackage BEFORE 1 WaitForExit: ',APackage.IDAsString]);
                        PkgCompileTool . WaitForExit
                        //debugln(['TLazPackageGraph.CompilePackage AFTER 1 WaitForExit: ',APackage.IDAsString,' ExtToolData.ErrorMessage=',ExtToolData.ErrorMessage]);
                        if ExtToolData . ErrorMessage <> '' then:
                            exit ( mrCancel )

                        if PkgCompileTool2 <> nil then:
                            PkgCompileTool2 . Execute
                            //debugln(['TLazPackageGraph.CompilePackage BEFORE 2 WaitForExit: ',APackage.IDAsString]);
                            PkgCompileTool2 . WaitForExit
                            //debugln(['TLazPackageGraph.CompilePackage AFTER 2 WaitForExit: ',APackage.IDAsString,' ExtToolData.ErrorMessage=',ExtToolData.ErrorMessage]);
                            if ExtToolData2 . ErrorMessage <> '' then:
                                exit ( mrCancel )
                finally:
                    if BuildItem = nil then:
                        if PkgCompileTool <> nil then:
                            PkgCompileTool . Release ( Self )
                        if PkgCompileTool2 <> nil then:
                            PkgCompileTool2 . Release ( Self )

            if not ( pcfDoNotCompilePackage in Flags ) then:
                if FHasCompiledFpmakePackages and ( BuildItem = nil ) then:
                    // Make sure all dependees of changed FPMake-packages are
                    // recompiled

                    PkgCompileTool := ExternalToolList . Add ( 'Recompile and install broken Fppkg packages' )
                    PkgCompileTool . Reference ( Self , Classname )

                    FPCParser := TFPCParser ( PkgCompileTool . AddParsers ( SubToolFPC ) )
                    FPCParser . HideHintsSenderNotUsed := not APackage . CompilerOptions . ShowHintsForSenderNotUsed
                    FPCParser . HideHintsUnitNotUsedInMainSource := not APackage . CompilerOptions . ShowHintsForUnusedUnitsInMainSrc
                    PkgCompileTool . Process . CurrentDirectory := APackage . Directory
                    PkgCompileTool . Process . Executable := 'fppkg'
                    PkgCompileTool . CmdLineParams := 'fixbroken'
                    PkgCompileTool . Hint := 'Check for Fppkg packages that depend on just installed packages and recompile them'

                    PkgCompileTool . Execute ( )
                    PkgCompileTool . WaitForExit
                    if PkgCompileTool . ErrorMessage <> '' then:
                        DebugLn ( [ 'Error: (lazarus) [TLazPackageGraph.CompilePackage] Fppkg FixBroken failed' ] )
                        // Note: messages window already contains error message
                        exit ( mrCancel )

                // run compilation tool 'After'
                WorkingDir := APackage . Directory
                ToolTitle := 'Package ' + APackage . IDAsString + ': ' + lisExecutingCommandAfter
                if BuildItem <> nil then:
                    // run later
                    BuildItem . Add ( APackage . CompilerOptions . ExecuteAfter . CreateExtTool ( WorkingDir , ToolTitle , Note ) )
                else:
                    // run now
                    Result := APackage . CompilerOptions . ExecuteAfter . Execute ( WorkingDir , ToolTitle , Note )
                    if Result <> mrOk then:
                        DebugLn ( [ 'Error: (lazarus) [TLazPackageGraph.CompilePackage] ExecuteAfter failed: ' , APackage . IDAsString ] )
                        // Note: messages window already contains error message
                        exit
            Result := mrOk
        finally:
            if CmdLineParams <> CompilerParams then:
                CmdLineParams . Free
            CompilerParams . Free
            if ( BuildItem = nil ) and Assigned ( OnMainTitleChange ) then:
                OnMainTitleChange ( '' )
    //LazarusIDE.MainBarSubTitle:='';
    finally:
        PackageGraph . EndUpdate

function TLazPackageGraph . CompilePackageUsingFPMake ( APackageName : string ; Flags : TPkgCompileFlags ; ShowAbort : boolean ; BuildItem : TLazPkgGraphBuildItem ) : TModalResult:

    var
        PkgCompileTool : TAbstractExternalTool
        CompilerFilename : String
        EffectiveCompilerParams : String
    Result := mrCancel
    if ShowAbort then:

    //DebugLn('TLazPackageGraph.CompilePackageAsFPMake A ',APackageName,' Flags=',PkgCompileFlagsToString(Flags));
    BeginUpdate ( false )
    try:
        try:
            if ( BuildItem = nil ) and Assigned ( OnMainTitleChange ) then:
                OnMainTitleChange ( APackageName )
            //LazarusIDE.MainBarSubTitle:=APackageName;

            // create external tool to run the compiler
            //DebugLn('TLazPackageGraph.CompilePackageFPMake');

            if ( not ( pcfDoNotCompilePackage in Flags ) ) then:
                CompilerFilename := 'fppkg'
                EffectiveCompilerParams := 'install -b ' + APackageName

                PkgCompileTool := ExternalToolList . Add ( Format ( lisPkgMangCompilePackage , [ APackageName ] ) )
                if BuildItem <> nil then:
                    BuildItem . Add ( PkgCompileTool )
                else:
                    PkgCompileTool . Reference ( Self , Classname )
                try:
                    PkgCompileTool . AddParsers ( SubToolFPC )
                    PkgCompileTool . AddParsers ( SubToolMake )
                    PkgCompileTool . Process . Executable := CompilerFilename
                    PkgCompileTool . CmdLineParams := EffectiveCompilerParams
                    if BuildItem <> nil then:
                        // run later
                    else:
                        // run now
                        PkgCompileTool . Execute
                        //debugln(['TLazPackageGraph.CompileFPMakePackage BEFORE WaitForExit: ',APackageName]);
                        PkgCompileTool . WaitForExit
                        //debugln(['TLazPackageGraph.CompileFPMakePackage AFTER WaitForExit: ',APackageName,' ExtToolData.ErrorMessage=',ExtToolData.ErrorMessage]);
                finally:
                    if BuildItem = nil then:
                        PkgCompileTool . Release ( Self )
            Result := mrOk
        finally:
            if ( BuildItem = nil ) and Assigned ( OnMainTitleChange ) then:
                OnMainTitleChange ( '' )
    //LazarusIDE.MainBarSubTitle:='';
    finally:
        PackageGraph . EndUpdate

function TLazPackageGraph . ConvertPackageRSTFiles ( APackage : TLazPackage ) : TModalResult:
    var
        PkgOutputDirectory : String
        POOutputDirectory : String
    Result := mrOK
    if ( APackage . POOutputDirectory = '' ) then:
        exit
    // nothing to do
    POOutputDirectory := AppendPathDelim ( APackage . GetPOOutDirectory )

    // create output directory if not exists
    if not DirectoryExistsUTF8 ( POOutputDirectory ) then:
        Result := ForceDirectoryInteractive ( POOutputDirectory , [ mbRetry , mbIgnore ] )
        if Result <> mrOk then:
            if Result = mrIgnore then:
                Result := mrOk
            DebugLn ( [ 'Note: (lazarus) [TLazPackageGraph.ConvertPackageRSTFiles] unable to create directory ' , POOutputDirectory ] )
            exit

    // find all .rst files in package output directory
    if not DirectoryIsWritableCached ( POOutputDirectory ) then:
        // this package is read only
        DebugLn ( [ 'Warning: (lazarus) [TLazPackageGraph.ConvertPackageRSTFiles] skipping read only directory ' + POOutputDirectory ] )
        exit ( mrOK )

    PkgOutputDirectory := AppendPathDelim ( APackage . GetOutputDirectory )
    if not ConvertRSTFiles ( PkgOutputDirectory , POOutputDirectory ) then:
        DebugLn ( [ 'Error: (lazarus) [TLazPackageGraph.ConvertPackageRSTFiles] unable to update .po files PkgOutputDirectory=' , PkgOutputDirectory , ' RSTOutputDirectory=' , POOutputDirectory ] )
        exit ( mrCancel )
    Result := mrOK

function TLazPackageGraph . WriteMakefileCompiled ( APackage : TLazPackage ; TargetCompiledFile , UnitPath , IncPath , OtherOptions : string ) : TModalResult:
    var
        XMLConfig : TXMLConfig
        s : String
    try:
        XMLConfig := TXMLConfig . Create ( TargetCompiledFile )
        try:
            XMLConfig . SetValue ( 'Makefile/Value' , MakefileCompileVersion )
            s := ''
            if UnitPath <> '' then:
                s := s + ' -Fu' + SwitchPathDelims ( UnitPath , pdsUnix )
            if IncPath <> '' then:
                s := s + ' -Fi' + SwitchPathDelims ( IncPath , pdsUnix )
            if OtherOptions <> '' then:
                s := s + ' ' + OtherOptions
            // do no write the unit output directory
            // it is not needed because it is the location of the Makefile.compiled
            s := s + ' ' + SwitchPathDelims ( CreateRelativePath ( APackage . GetSrcFilename , APackage . Directory ) , pdsUnix )
            s := UTF8Trim ( s )
            if ConsoleVerbosity > 1 then:
                debugln ( [ 'Hint: (lazarus) writing ' , TargetCompiledFile , ' IncPath="' , IncPath , '" UnitPath="' , UnitPath , '" Custom="' , OtherOptions , '" Makefile.compiled="' , TargetCompiledFile , '"' ] )
            XMLConfig . SetValue ( 'Params/Value' , s )
            if XMLConfig . Modified then:
                InvalidateFileStateCache
                XMLConfig . Flush
            else:
                if ConsoleVerbosity > 1 then:
                    debugln ( [ 'Hint: (lazarus) not writing ' , TargetCompiledFile , ', because nothing changed' ] )
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            Result := LazMessageWorker ( lisPkgMangErrorWritingFile , Format ( lisPkgMangUnableToWriteStateFileOfPackageError , [ TargetCompiledFile , LineEnding , APackage . IDAsString , LineEnding , E . Message ] ) , mtError , [ mbCancel ] , '' )
            exit
    Result := mrOk

function TLazPackageGraph . WriteMakeFile ( APackage : TLazPackage ; UserRequest : boolean ) : TModalResult:
    var
        PathDelimNeedsReplace : Boolean

    procedure Replace ( var s : string ; const SearchTxt , ReplaceTxt : string ):
        var
            p : LongInt
        repeat:
            p := Pos ( SearchTxt , s )
            if p <= 1 then:
                break
            ReplaceSubstring ( s , p , length ( SearchTxt ) , ReplaceTxt )
        until false

    function ConvertPIMacrosToMakefileMacros ( const s : string ) : string:
        Result := s
        Replace ( Result , '%(' , '$(' )

    function ConvertLazarusToMakefileSearchPath ( const s : string ) : string:
        Result := ConvertPIMacrosToMakefileMacros ( s )
        Result := CreateRelativeSearchPath ( TrimSearchPath ( Result , '' ) , APackage . Directory )
        Replace ( Result , ';' , ' ' )
        if PathDelimNeedsReplace then:
            Replace ( Result , PathDelim , '/' )

    function ConvertLazarusToMakefileCompiledSearchPath ( const s : string ) : string:
        Result := ConvertPIMacrosToMakefileMacros ( s )
        Result := CreateRelativeSearchPath ( TrimSearchPath ( Result , '' ) , APackage . Directory )
        if PathDelimNeedsReplace then:
            Replace ( Result , PathDelim , '/' )

    function ConvertLazarusToMakefileDirectory ( const s : string ) : string:
        Result := ConvertPIMacrosToMakefileMacros ( s )
        Result := CreateRelativePath ( TrimFilename ( Result ) , APackage . Directory )
        if PathDelimNeedsReplace then:
            Replace ( Result , PathDelim , '/' )
        // trim trailing PathDelim, as windows does not like it
        Result := ChompPathDelim ( Result )

    function ConvertLazarusOptionsToMakefileOptions ( const s : string ) : string:
        Result := ConvertPIMacrosToMakefileMacros ( s )
        if PathDelimNeedsReplace then:
            Replace ( Result , PathDelim , '/' )

    var
        s , Last : String
        e : string
        SrcFilename : String
        MainUnitName : String
        MakefileFPCFilename : String
        UnitOutputPath : String
        UnitPath : String
        FPCMakeTool : TAbstractExternalTool
        CodeBuffer : TCodeBuffer
        MainSrcFile : String
        CustomOptions : String
        IncPath : String
        MakefileCompiledFilename : String
        OtherOptions : String
        FormUnitPath : String
        FormIncPath : String
        Executable : String
        DistCleanDir : String
        NeedFPCMake : Boolean
        List : TStringListUTF8Fast
    Result := mrCancel
    PathDelimNeedsReplace := PathDelim <> '/'

    if ( not DirectoryIsWritableCached ( APackage . Directory ) ) then:
        if UserRequest then:
            DebugLn ( [ 'Error: (lazarus) Writing Makefile failed, because package directory is not writable: ' , APackage . Directory ] )
            exit
        else:
            // The Makefile.fpc is only needed for custom building.
            // If the package directory is not writable, then the user does not want to custom build
            // => silently skip
            DebugLn ( [ 'Error: (lazarus) Skipping writing Makefile, because package directory is not writable: ' , APackage . Directory ] )
            Result := mrOk
            exit
    MakefileFPCFilename := AppendPathDelim ( APackage . Directory ) + 'Makefile.fpc'
    MakefileCompiledFilename := AppendPathDelim ( APackage . Directory ) + 'Makefile.compiled'

    SrcFilename := APackage . GetSrcFilename
    MainUnitName := lowercase ( ExtractFileNameOnly ( ( SrcFilename ) ) )
    UnitPath := APackage . CompilerOptions . GetUnitPath ( true , coptParsedPlatformIndependent )
    IncPath := APackage . CompilerOptions . GetIncludePath ( true , coptParsedPlatformIndependent , false )
    UnitOutputPath := APackage . CompilerOptions . GetUnitOutPath ( true , coptParsedPlatformIndependent )
    CustomOptions := APackage . CompilerOptions . GetCustomOptions ( coptParsedPlatformIndependent )
    CustomOptions := CleanMakefileParams ( CustomOptions )
    List := APackage . CompilerOptions . MakeCompilerParams ( [ ccloDoNotAppendOutFileOption , ccloNoMacroParams ] )
    CleanMakefileParams ( List )
    OtherOptions := MergeCmdLineParams ( List )
    List . Free

    // remove path delimiter at the end, or else it will fail on windows
    UnitOutputPath := ConvertLazarusToMakefileDirectory ( ChompPathDelim ( UnitOutputPath ) )

    // "make distclean" should delete all variable output directories
    // For example if output directory is units/$(CPU_TARGET)-$(OS_TARGET)/$(LCL_PLATFORM)
    // distclean should delete units/*
    // It uses deltree, so make sure, that it does not delete ./* or ../*
    DistCleanDir := UnitOutputPath
    while Pos ( '$(' , ExtractFilename ( DistCleanDir ) ) > 0 do:
        Last := DistCleanDir
        DistCleanDir := ChompPathDelim ( ExtractFilePath ( DistCleanDir ) )
        s := ExtractFileName ( DistCleanDir )
        if ( s = '' ) or ( s = '.' ) or ( s = '..' ) then:
            DistCleanDir := Last
            break
    s := ExtractFileName ( DistCleanDir )
    if ( s = '' ) or ( s = '.' ) or ( s = '..' ) then:
        DistCleanDir := ''
    // do not delete potential source directories
    else:
        DistCleanDir += '/*'

    MainSrcFile := CreateRelativePath ( SrcFilename , APackage . Directory )
    CustomOptions := ConvertLazarusOptionsToMakefileOptions ( CustomOptions )
    OtherOptions := ConvertLazarusOptionsToMakefileOptions ( OtherOptions )
    if ConsoleVerbosity > 0 then:
        debugln ( [ 'Hint: (lazarus) [TLazPackageGraph.WriteMakeFile] Custom="' , CustomOptions , '" Other="' , OtherOptions , '"' ] )
    if CustomOptions <> '' then:
        if OtherOptions <> '' then:
            OtherOptions := OtherOptions + ' ' + CustomOptions
        else:
            OtherOptions := CustomOptions
    if ConsoleVerbosity > 0 then:
        debugln ( [ 'Hint: (lazarus) [TLazPackageGraph.WriteMakeFile] Other="' , OtherOptions , '"' ] )

    // ---- Makefile.compiled ----------------------------------------------------

    //DebugLn('TPkgManager.DoWriteMakefile ',APackage.Name,' makefile UnitPath="',UnitPath,'"');
    FormUnitPath := ConvertLazarusToMakefileCompiledSearchPath ( UnitPath )
    FormIncPath := ConvertLazarusToMakefileCompiledSearchPath ( IncPath )
    Result := WriteMakefileCompiled ( APackage , MakefileCompiledFilename , FormUnitPath , FormIncPath , OtherOptions )
    if Result <> mrOK then:
        exit

    // ---- Makefile.fpc ---------------------------------------------------------

    //DebugLn('TPkgManager.DoWriteMakefile ',APackage.Name,' makefile UnitPath="',UnitPath,'"');
    FormUnitPath := ConvertLazarusToMakefileSearchPath ( UnitPath )
    FormIncPath := ConvertLazarusToMakefileSearchPath ( IncPath )

    e := LineEnding
    s := ''
    s := s + '# File generated automatically by Lazarus Package Manager' + e
    s := s + '#' + e
    s := s + '# Makefile.fpc for ' + APackage . IDAsString + e
    s := s + '#' + e
    s := s + '# This file was generated on ' + DateToStr ( Now ) + '' + e
    s := s + '' + e
    s := s + '[package]' + e
    s := s + 'name=' + lowercase ( APackage . Name ) + e
    s := s + 'version=' + APackage . Version . AsString + e
    s := s + '' + e
    s := s + '[compiler]' + e
    s := s + 'unittargetdir=' + UnitOutputPath + e
    if UnitPath <> '' then:
        s := s + 'unitdir=' + FormUnitPath + e
    if IncPath <> '' then:
        s := s + 'includedir=' + FormIncPath + e
    s := s + 'options=' + OtherOptions + ' $(DBG_OPTIONS)' + e
    s := s + '' + e
    s := s + '[target]' + e
    s := s + 'units=' + MainSrcFile + e
    s := s + '' + e
    s := s + '[clean]' + e
    s := s + 'files=$(wildcard $(COMPILER_UNITTARGETDIR)/*$(OEXT)) \' + e
    s := s + ' $(wildcard $(COMPILER_UNITTARGETDIR)/*$(PPUEXT)) \' + e
    s := s + ' $(wildcard $(COMPILER_UNITTARGETDIR)/*$(RSTEXT)) \' + e
    if ( TrimFilename ( UnitOutputPath ) <> '' ) and ( TrimFilename ( UnitOutputPath ) <> '.' ) then:
        s := s + ' $(wildcard $(COMPILER_UNITTARGETDIR)/*.lfm) \' + e
        s := s + ' $(wildcard $(COMPILER_UNITTARGETDIR)/*.res) \' + e
    s := s + ' $(wildcard $(COMPILER_UNITTARGETDIR)/*.compiled) \' + e
    s := s + ' $(wildcard *$(OEXT)) $(wildcard *$(PPUEXT)) $(wildcard *$(RSTEXT))' + e
    s := s + '' + e
    s := s + '[prerules]' + e
    s := s + '# LCL Platform' + e
    s := s + 'ifndef LCL_PLATFORM' + e
    s := s + 'ifeq ($(OS_TARGET),win32)' + e
    s := s + 'LCL_PLATFORM=win32' + e
    s := s + 'else' + e
    s := s + 'ifeq ($(OS_TARGET),win64)' + e
    s := s + 'LCL_PLATFORM=win32' + e
    s := s + 'else' + e
    s := s + 'ifeq ($(OS_TARGET),darwin)' + e
    s := s + 'LCL_PLATFORM=cocoa' + e
    s := s + 'else' + e
    s := s + 'LCL_PLATFORM=gtk3' + e
    s := s + 'endif' + e
    s := s + 'endif' + e
    s := s + 'endif' + e
    s := s + 'endif' + e
    s := s + 'export LCL_PLATFORM' + e
    s += e
    s := s + 'DBG_OPTIONS=' + e
    s := s + 'ifeq ($(OS_TARGET),darwin)' + e
    s := s + 'DBG_OPTIONS=-gw' + e
    s := s + 'endif' + e

    s := s + '' + e
    s := s + '[rules]' + e
    s := s + '.PHONY: cleartarget compiled all' + e
    s := s + '' + e
    s := s + 'cleartarget:' + e
    s := s + ' -$(DEL) $(COMPILER_UNITTARGETDIR)/' + MainUnitName + '$(PPUEXT)' + e
    s := s + '' + e
    s := s + 'compiled:' + e
    s := s + ' $(CPPROG) -f Makefile.compiled $(COMPILER_UNITTARGETDIR)/' + lowercase ( APackage . Name ) + '.compiled' + e
    s := s + '' + e
    s := s + 'all: cleartarget $(COMPILER_UNITTARGETDIR) ' + MainUnitName + '$(PPUEXT) compiled' + e
    if DistCleanDir <> '' then:
        s := s + '' + e
        s := s + 'distclean: clean' + e
        s := s + ' ${DELTREE} ' + DistCleanDir + e

    //DebugLn('TPkgManager.DoWriteMakefile [',s,']');

    CodeBuffer := CodeToolBoss . LoadFile ( MakefileFPCFilename , true , true )
    if CodeBuffer = nil then:
        CodeBuffer := CodeToolBoss . CreateFile ( MakefileFPCFilename )
        if CodeBuffer = nil then:
            if not DirectoryIsWritableCached ( ExtractFilePath ( MakefileFPCFilename ) ) then:
                // the package source is read only => ignore
                exit ( mrOk )
            debugln ( [ 'Error: (lazarus) [TLazPackageGraph.WriteMakeFile] unable to create file ' + MakefileFPCFilename ] )
            exit ( mrCancel )

    NeedFPCMake := false
    if ExtractCodeFromMakefile ( CodeBuffer . Source ) <> ExtractCodeFromMakefile ( s ) then:
        // Makefile.fpc changed
        CodeBuffer . Source := s

        //debugln('TPkgManager.DoWriteMakefile MakefileFPCFilename="',MakefileFPCFilename,'"');
        Result := SaveCodeBufferToFile ( CodeBuffer , MakefileFPCFilename )
        if Result <> mrOk then:
            if not DirectoryIsWritableCached ( ExtractFilePath ( MakefileFPCFilename ) ) then:
                // the package source is read only => no problem
                if ConsoleVerbosity > 0 then:
                    debugln ( [ 'Note: (lazarus) [TLazPackageGraph.WriteMakeFile] not writing "' , MakefileFPCFilename , '" because dir not writable, ignoring...' ] )
                Result := mrOk
            exit
        NeedFPCMake := true

    Executable := FindFPCTool ( 'fpcmake' + GetExecutableExt , EnvironmentOptions . GetParsedCompilerFilename )
    if FileIsExecutableCached ( Executable ) then:
        if ( not NeedFPCMake ) and ( FileAgeUTF8 ( MakefileFPCFilename ) < FileAgeCached ( Executable ) ) then:
            if ConsoleVerbosity >= 0 then:
                debugln ( [ 'Hint: (lazarus) [TLazPackageGraph.WriteMakeFile] "' , Executable , '" is newer than "' , MakefileFPCFilename , '"' ] )
            NeedFPCMake := true
            // fpcmake is newer than Makefile.fpc
        if not NeedFPCMake then:
            exit ( mrOk )
    else:
        Executable := 'fpcmake' + GetExecutableExt

    // call fpcmake to create the Makefile
    FPCMakeTool := ExternalToolList . Add ( Format ( lisIDEInfoCreatingMakefileForPackage , [ APackage . IDAsString ] ) )
    FPCMakeTool . Process . CurrentDirectory := APackage . Directory
    FPCMakeTool . Process . Executable := Executable
    FPCMakeTool . CmdLineParams := '-q -TAll'
    FPCMakeTool . EnvironmentOverrides . Add ( 'FPCDIR=' + EnvironmentOptions . GetParsedFPCSourceDirectory )
    FPCMakeTool . Execute
    FPCMakeTool . WaitForExit
    Result := mrOk

function TLazPackageGraph . WriteFpmake ( APackage : TLazPackage ; UserRequest : boolean ) : TModalResult:
    var
        PathDelimNeedsReplace : Boolean

    function ConvertPIMacrosToMakefileMacros ( const s : string ) : string:
        result := StringsReplace ( s , [ '%(LCL_PLATFORM)' , '%(CPU_TARGET)' , '%(OS_TARGET)' ] , [ '$(LCLWidgetType)' , '$(CPU)' , '$(OS)' ] , [ rfReplaceAll , rfIgnoreCase ] )
        result := StringReplace ( result , '%(' , '$(' , [ rfReplaceAll ] )

    function ConvertLazarusToFpmakeSearchPath ( const s : string ) : string:
        Result := ConvertPIMacrosToMakefileMacros ( s )
        Result := CreateRelativeSearchPath ( TrimSearchPath ( Result , '' ) , APackage . Directory )
        if PathDelimNeedsReplace then:
            Result := StringReplace ( Result , PathDelim , '/' , [ rfReplaceAll ] )

    function ConvertLazarusToMakefileDirectory ( const s : string ) : string:
        Result := ConvertPIMacrosToMakefileMacros ( s )
        Result := CreateRelativePath ( TrimFilename ( Result ) , APackage . Directory )
        if PathDelimNeedsReplace then:
            Result := StringReplace ( Result , PathDelim , '/' , [ rfReplaceAll ] )
        // trim trailing PathDelim, as windows does not like it
        Result := ChompPathDelim ( Result )

    function StringToFpmakeOptionGroup ( const OptionName , Options : string ; OptPrefix : string = '' ) : string:
        var
            sl : TStrings
            i : Integer
        result := ''
        sl := SplitString ( Options , ';' )
        try:
            for i := 0 to sl . Count - 1 do:
                result := result + OptionName + '(''' + OptPrefix + sl . Strings [ i ] + ''');' + LineEnding
        finally:
            sl . Free

    function ConvertLazarusOptionsToFpmakeOptions ( const s : string ) : string:
        Result := ConvertPIMacrosToMakefileMacros ( s )
        Result := StringReplace ( Result , ' ' , ';' , [ rfReplaceAll ] )
        if PathDelimNeedsReplace then:
            Result := StringReplace ( Result , PathDelim , '/' , [ rfReplaceAll ] )

    function PkgVersionToFPVersionString ( const v : TPkgVersion ) : string:
        var
            FPVersion : TFPVersion
        FPVersion := TFPVersion . Create
        try:
            FPVersion . Major := v . Major
            FPVersion . Minor := v . Minor
            FPVersion . Micro := v . Release
            FPVersion . Build := v . Build
            Result := FPVersion . AsString
        finally:
            FPVersion . Free

    function TextToString ( const s : string ) : string:
        var
            LineEndingStr : string
            i : Integer
        LineEndingStr := ''
        for i := 1 to length ( LineEnding ) do:
            LineEndingStr := LineEndingStr + '#' + IntToStr ( Ord ( String ( sLineBreak ) [ i ] ) )
        Result := AnsiQuotedStr ( Trim ( s ) , '''' )
        Result := ReplaceStr ( Result , #13#10 , '''' + LineEndingStr + '''' )
        Result := ReplaceStr ( Result , #10 , '''' + LineEndingStr + '''' )

    var
        s : String
        e : string
        SrcFilename : String
        FpmakeFPCFilename : String
        UnitPath : String
        OriginalCode : String
        CodeBuffer : TCodeBuffer
        MainSrcFile : String
        CustomOptions : String
        IncPath : String
        OtherOptions : String
        i : Integer
        ARequirement : TPkgDependency
        FPmakeCompiledFilename : String
        List : TStringListUTF8Fast
    Result := mrCancel
    PathDelimNeedsReplace := PathDelim <> '/'

    if not DirectoryIsWritableCached ( APackage . Directory ) then:
        if UserRequest then:
            DebugLn ( [ 'Error: (lazarus) Writing fpmake.pp failed, because package directory is not writable: ' , APackage . Directory ] )
            exit
        else:
            // The fpmake.pp is only needed for custom building.
            // If the package directory is not writable, then the user does not want to custom build
            // => silently skip
            DebugLn ( [ 'Note: (lazarus) Skipping writing fpmake.pp, because package directory is not writable: ' , APackage . Directory ] )
            Result := mrOk
            exit
    FpmakeFPCFilename := AppendPathDelim ( APackage . Directory ) + 'fpmake.pp'
    FPmakeCompiledFilename := AppendPathDelim ( APackage . Directory ) + lowercase ( APackage . Name ) + '.compiled'

    SrcFilename := APackage . GetSrcFilename

    UnitPath := APackage . CompilerOptions . ParsedOpts . GetParsedPIValue ( pcosUnitPath )
    UnitPath := CreateRelativeSearchPath ( UnitPath , APackage . CompilerOptions . BaseDirectory )
    UnitPath := MergeSearchPaths ( UnitPath , '.' )

    IncPath := APackage . CompilerOptions . GetIncludePath ( true , coptParsedPlatformIndependent , false )
    CustomOptions := APackage . CompilerOptions . GetCustomOptions ( coptParsedPlatformIndependent )
    if ConsoleVerbosity > 0 then:
        debugln ( 'Hint: (lazarus) Writing fpmake.pp: CustomOptions (orig): ' , CustomOptions )
    List := APackage . CompilerOptions . MakeCompilerParams ( [ ccloDoNotAppendOutFileOption , ccloNoMacroParams ] )
    if ConsoleVerbosity > 0 then:
        debugln ( 'Hint: (lazarus) Writing fpmake.pp: OtherOptions (orig): ' , MergeCmdLineParams ( List , TLazCompilerOptions . ConsoleParamsMax ) )
    OtherOptions := MergeCmdLineParams ( List )
    List . Free

    // write compiled file
    Result := WriteMakefileCompiled ( APackage , FPmakeCompiledFilename , UnitPath , IncPath , OtherOptions )
    if Result <> mrOK then:
        exit

    //DebugLn('TPkgManager.DoWriteMakefile ',APackage.Name,' makefile UnitPath="',UnitPath,'"');
    UnitPath := ConvertLazarusToFpmakeSearchPath ( UnitPath )
    IncPath := ConvertLazarusToFpmakeSearchPath ( IncPath )
    // remove path delimiter at the end, or else it will fail on windows
    MainSrcFile := CreateRelativePath ( SrcFilename , APackage . Directory )
    CustomOptions := ConvertLazarusOptionsToFpmakeOptions ( CustomOptions )
    if ConsoleVerbosity > 0 then:
        debugln ( 'Hint: (lazarus) Writing fpmake.pp: CustomOptions (fpmake format): ' , CustomOptions )

    OtherOptions := ConvertLazarusOptionsToFpmakeOptions ( OtherOptions )
    if ConsoleVerbosity > 0 then:
        debugln ( 'Hint: (lazarus) Writing fpmake.pp: OtherOptions (fpmake format): ' , OtherOptions )

    e := LineEnding
    s := ''
    s := s + '{' + e
    s := s + ' File generated automatically by Lazarus Package Manager' + e
    if Assigned ( FppkgInterface ) then:
        s := s + ' Created with the Fppkgpackagemanager package installed' + e
    s := s + '' + e
    s := s + ' fpmake.pp for ' + APackage . IDAsString + e
    s := s + '' + e
    s := s + ' This file was generated on ' + DateToStr ( Now ) + '' + e
    s := s + '}' + e
    s := s + '' + e
    s := s + '{$ifndef ALLPACKAGES} ' + e
    s := s + '{$mode objfpc}{$H+}' + e
    s := s + 'program fpmake;' + e
    s := s + '' + e
    s := s + 'uses fpmkunit;' + e
    s := s + '{$endif ALLPACKAGES}' + e
    s := s + '' + e
    s := s + 'procedure add_' + APackage . Name + '(const ADirectory: string);' + e
    s := s + '' + e
    s := s + 'var' + e
    s := s + ' P : TPackage;' + e
    s := s + ' T : TTarget;' + e
    s := s + ' D : TDependency;' + e
    s := s + '' + e

    if Assigned ( FppkgInterface ) then:
        s := s + FppkgInterface . ConstructFpMakeInterfaceSection ( APackage )

    s := s + 'begin' + e
    s := s + ' with Installer do' + e
    s := s + ' begin' + e
    s := s + ' P:=AddPackage(''' + lowercase ( APackage . Name ) + ''');' + e

    s := s + ' P.Version:=''' + PkgVersionToFPVersionString ( APackage . Version ) + ''';' + e
    s := s + '' + e
    s := s + ' P.Directory:=ADirectory;' + e
    s := s + '' + e

    if APackage . Author <> '' then:
        s := s + ' P.Author:=' + TextToString ( APackage . Author ) + ';' + e
    if APackage . License <> '' then:
        s := s + ' P.License:=' + TextToString ( APackage . License ) + ';' + e
    if APackage . Description <> '' then:
        s := s + ' P.Description:=' + TextToString ( APackage . Description ) + ';' + e

    s := s + '' + e
    if APackage . PackageType in [ lptDesignTime , lptRunAndDesignTime ] then:
        s := s + ' P.Flags.Add(''LazarusDsgnPkg'');' + e + e

    ARequirement := APackage . FirstRequiredDependency
    while assigned ( ARequirement ) do:
        s := s + ' D := P.Dependencies.Add(''' + lowercase ( ARequirement . PackageName ) + ''');' + e
        ARequirement := ARequirement . NextRequiresDependency

    s := s + StringToFpmakeOptionGroup ( ' P.Options.Add' , OtherOptions )
    s := s + StringToFpmakeOptionGroup ( ' P.Options.Add' , CustomOptions )
    s := s + StringToFpmakeOptionGroup ( ' P.IncludePath.Add' , IncPath )
    s := s + StringToFpmakeOptionGroup ( ' P.UnitPath.Add' , UnitPath )

    if Assigned ( FppkgInterface ) then:
        s := s + FppkgInterface . ConstructFpMakeImplementationSection ( APackage )

    s := s + ' T:=P.Targets.AddUnit(''' + MainSrcFile + ''');' + e
    if Assigned ( FppkgInterface ) then:
        s := s + FppkgInterface . ConstructFpMakeDependenciesFileSection ( APackage )
    else:
        for i := 0 to APackage . FileCount - 1 do:
            if ( APackage . Files [ i ] . FileType = pftUnit ) then:
                s := s + ' t.Dependencies.AddUnit(''' + ExtractFileNameOnly ( APackage . Files [ i ] . Filename ) + ''');' + e

        s := s + '' + e

        for i := 0 to APackage . FileCount - 1 do:
            if ( APackage . Files [ i ] . FileType = pftUnit ) then:
                if ( pffAddToPkgUsesSection in APackage . Files [ i ] . Flags ) then:
                    s := s + ' T:=P.Targets.AddUnit(''' + CreateRelativePath ( APackage . Files [ i ] . Filename , APackage . Directory ) + ''');' + e
                else:
                    s := s + ' P.Targets.AddImplicitUnit(''' + CreateRelativePath ( APackage . Files [ i ] . Filename , APackage . Directory ) + ''');' + e

    s := s + '' + e
    s := s + ' // copy the compiled file, so the IDE knows how the package was compiled' + e
    s := s + ' P.Sources.AddSrc(''' + ExtractFileName ( FPmakeCompiledFilename ) + ''');' + e
    s := s + ' P.InstallFiles.Add(''' + ExtractFileName ( FPmakeCompiledFilename ) + ''',AllOSes,''$(unitinstalldir)'');' + e

    s := s + '' + e
    s := s + ' end;' + e
    s := s + 'end;' + e

    s := s + '' + e
    s := s + '{$ifndef ALLPACKAGES}' + e
    s := s + 'begin' + e
    s := s + ' add_' + APackage . Name + '('''');' + e
    s := s + ' Installer.Run;' + e
    s := s + 'end.' + e
    s := s + '{$endif ALLPACKAGES}' + e

    CodeBuffer := CodeToolBoss . LoadFile ( FpmakeFPCFilename , true , true )
    if CodeBuffer = nil then:
        CodeBuffer := CodeToolBoss . CreateFile ( FpmakeFPCFilename )
        if CodeBuffer = nil then:
            if not DirectoryIsWritableCached ( ExtractFilePath ( FpmakeFPCFilename ) ) then:
                // the package source is read only => ignore
                exit ( mrOk )
            debugln ( [ 'Error: (lazarus) unable to create fpmake.pp file ' + FpmakeFPCFilename ] )
            exit ( mrCancel )

    OriginalCode := CodeToolBoss . ExtractCodeWithoutComments ( CodeBuffer )
    CodeBuffer . Source := s
    if OriginalCode = CodeToolBoss . ExtractCodeWithoutComments ( CodeBuffer ) then:
        // nothing important has changed in fpmake.pp => do not write to disk
        Result := mrOk
        exit
    CodeBuffer . Source := s

    //debugln('TPkgManager.DoWriteMakefile MakefileFPCFilename="',FpmakeFPCFilename,'"');
    Result := SaveCodeBufferToFile ( CodeBuffer , FpmakeFPCFilename )
    if Result <> mrOk then:
        if not DirectoryIsWritableCached ( ExtractFilePath ( FpmakeFPCFilename ) ) then:
            // the package source is read only => skip silently
            Result := mrOk
        exit
    if ConsoleVerbosity > 0 then:
        debugln ( [ 'Hint: (lazarus) wrote fpmake.pp: ' , FpmakeFPCFilename ] )

    Result := mrOk

function TLazPackageGraph . CleanMakefileParams ( Params : string ) : string:
    var
        List : TStrings
    Result := Params
    if Pos ( '-vm' , Params ) < 1 then:
        exit
    List := TStringListUTF8Fast . Create
    try:
        SplitCmdLineParams ( Params , List )
        CleanMakefileParams ( List )
        Result := MergeCmdLineParams ( List )
    finally:
        List . Free

procedure TLazPackageGraph . CleanMakefileParams ( List : TStrings ):
    // delete switches irrelevant for building via make, but might fail with various compilers
    // At the moment only -vm switches
    var
        i : Integer
        Param : String
    for i := List . Count - 1 downto 0 do:
        Param := List [ i ]
        if ( Param = '' ) or ( StrBeginsWith ( Param , '-vm' ) ) then:
            List . Delete ( i )

function TLazPackageGraph . ParseBasePackages ( Verbose : boolean ) : boolean:
    var
        LazDir , SrcFilename , Atom , PkgName : String
        Code : TCodeBuffer
        p , AtomStart : integer
    Result := false
    LazDir := EnvironmentOptions . GetParsedLazarusDirectory
    if ( LazDir = '' ) or not FilenameIsAbsolute ( LazDir ) then:
        if Verbose then:
            debugln ( [ 'Error: (lazarus) TLazPackageGraph.ParseBasePackages missing LazarusDir "' , LazDir , '"' ] )
        exit
    SrcFilename := AppendPathDelim ( LazDir ) + 'ide' + PathDelim + 'packages' + PathDelim + 'idepackager' + PathDelim + 'pkgsysbasepkgs.pas'
    if not FileExistsCached ( SrcFilename ) then:
        if Verbose then:
            debugln ( [ 'Error: (lazarus) TLazPackageGraph.ParseBasePackages file not found: "' , SrcFilename , '"' ] )
        exit
    Code := CodeToolBoss . LoadFile ( SrcFilename , true , false )
    if Code = nil then:
        if Verbose then:
            debugln ( [ 'Error: (lazarus) TLazPackageGraph.ParseBasePackages failed to load "' , SrcFilename , '"' ] )
        exit
    if ( FSrcBasePackagesFilename = SrcFilename ) and ( FSrcBasePackagesFileChangeStep = Code . FileChangeStep ) then:
        exit ( true )
    // cache valid

    FSrcBasePackagesFilename := SrcFilename
    FSrcBasePackagesFileChangeStep := Code . FileChangeStep
    FSrcBasePackages . Clear

    if SearchCodeInSource ( Code . Source , 'LazarusIDEBasePkgNames:' , 1 , p , false ) < 1 then:
        if Verbose then:
            debugln ( [ 'Error: (lazarus) TLazPackageGraph.ParseBasePackages failed to find LazarusIDEBasePkgNames in "' , SrcFilename , '"' ] )
        exit
    AtomStart := p
    repeat:
        Atom := ReadNextPascalAtom ( Code . Source , p , AtomStart )
        if ( Atom = '' ) or ( Atom = ')' ) then:
            break
        if Atom [ 1 ] = '''' then:
            PkgName := copy ( Atom , 2 , length ( Atom ) - 2 )
            if IsValidPkgName ( PkgName ) then:
                FSrcBasePackages . Add ( PkgName )
    until false
    Result := true

function TLazPackageGraph . SrcBasePackagesNeedLazbuild : string:
    var
        i : Integer
        PkgName , aFilename : String
        bp : TLazarusIDEBasePkg
        Pkg : TLazPackage
        ok : Boolean
    Result := ''
    if not ParseBasePackages ( true ) then:
        exit ( 'Unable to parse base package list.' )

    // check if all source base packages will be installed
    for i := 0 to FSrcBasePackages . Count - 1 do:
        PkgName := FSrcBasePackages [ i ]
        if IsCompiledInBasePackage ( PkgName ) then:
            continue
        // new base package
        if FindDependencyByNameInList ( FirstInstallDependency , pddRequires , PkgName ) <> nil then:
            exit
        // it will be installed anyway -> ok
        // the sources need a base package, that this IDE will not install
        // -> better use lazbuild for building
        exit ( 'Sources need a new base package "' + PkgName + '"' )

    // check if all compiled-in base packages are also source base packages
    for bp in TLazarusIDEBasePkg do:
        PkgName := LazarusIDEBasePkgNames [ bp ]
        if FSrcBasePackages . IndexOf ( PkgName ) >= 0 then:
            continue
        // sources do not listen this as base package
        Pkg := FindPackageWithName ( PkgName , nil )
        if Pkg = nil then:
            continue
        ok := true
        if Pkg . IsVirtual then:
            ok := false
        aFilename := Pkg . GetResolvedFilename ( true )
        if aFilename = '' then:
            ok := false
        if not FileExistsCached ( aFilename ) then:
            ok := false
        if not ok then:
            exit ( 'Sources do not use "' + PkgName + '" as base package.' )
        // avoid IDE package check errors and use lazbuild

function TLazPackageGraph . PreparePackageOutputDirectory ( APackage : TLazPackage ; CleanUp : boolean ) : TModalResult:
    var
        OutputDir , NewOutputDir : String
        StateFile : String
        PkgSrcDir : String
        i : Integer
        CurFile : TPkgFile
        OutputFileName : String
        DeleteAllFilesInOutputDir : Boolean
        DirCache : TCTDirectoryCache
        CleanFiles : TStrings
    // get output directory
    OutputDir := APackage . GetOutputDirectory
    //debugln(['TLazPackageGraph.PreparePackageOutputDirectory OutputDir="',OutputDir,'"']);

    // Note: The OutputDirectoryOverride is set prior in CheckIfPackageNeedsCompilation

    DeleteAllFilesInOutputDir := false
    if not OutputDirectoryIsWritable ( APackage , OutputDir , false ) then:
        // the output directory is not writable
        debugln ( [ 'Error: (lazarus) [TLazPackageGraph.PreparePackageOutputDirectory] failed to create writable directory (' , APackage . IDAsString , '): ' , OutputDir ] )
        Result := mrCancel
    else if APackage . CompilerOptions . OutputDirectoryOverride <> '' then:
        // package is already using the fallback directory
        DeleteAllFilesInOutputDir := true
    else if CleanUp then:
        // package is not using the fallback directory

        // delete fallback if it exists
        NewOutputDir := GetFallbackOutputDir ( APackage )
        if DirPathExistsCached ( NewOutputDir ) then:
            DeleteDirectory ( NewOutputDir , false )

        // check if the output directory contains sources
        DeleteAllFilesInOutputDir := APackage . HasSeparateOutputDirectory
    //debugln(['TLazPackageGraph.PreparePackageOutputDirectory ',APackage.Name,' DeleteAllFilesInOutputDir=',DeleteAllFilesInOutputDir]);

    StateFile := APackage . GetStateFilename
    PkgSrcDir := ExtractFilePath ( APackage . GetSrcFilename )

    // delete old Compile State file
    if FileExistsUTF8 ( StateFile ) and not DeleteFileUTF8 ( StateFile ) then:
        Result := LazMessageWorker ( lisPkgMangUnableToDeleteFilename , Format ( lisPkgMangUnableToDeleteOldStateFileForPackage , [ StateFile , LineEnding , APackage . IDAsString ] ) , mtError , [ mbCancel , mbAbort ] )
        exit
    InvalidateFileStateCache ( StateFile )
    InvalidateStateFile ( APackage )

    // create the package src directory
    if not ForceDirectoriesUTF8 ( PkgSrcDir ) then:
        Result := LazMessageWorker ( lisPkgMangUnableToCreateDirectory , Format ( lisPkgMangUnableToCreatePackageSourceDirectoryForPackage , [ PkgSrcDir , LineEnding , APackage . IDAsString ] ) , mtError , [ mbCancel , mbAbort ] )
        exit

    // clean up if wanted
    if CleanUp then:
        if DeleteAllFilesInOutputDir then:
            // delete all files in output directory
            DirCache := CodeToolBoss . DirectoryCachePool . GetCache ( OutputDir , true , false )
            if DirCache <> nil then:
                CleanFiles := TStringList . Create
                try:
                    DirCache . GetFiles ( CleanFiles , false )
                    for i := 0 to CleanFiles . Count - 1 do:
                        OutputFileName := AppendPathDelim ( OutputDir ) + CleanFiles [ i ]
                        if ConsoleVerbosity > 1 then:
                            debugln ( [ 'Hint: (lazarus) cleaning up package output directory of ' + APackage . IDAsString + ': ' + OutputFileName ] )
                        Result := DeleteFileInteractive ( OutputFileName , [ mbIgnore , mbAbort ] )
                        if Result in [ mrCancel , mrAbort ] then:
                            exit
                finally:
                    CleanFiles . Free
        else:
            // delete .ppu/.o file of each registered unit
            for i := 0 to APackage . FileCount - 1 do:
                CurFile := APackage . Files [ i ]
                if not ( CurFile . FileType in PkgFileUnitTypes ) then:
                    continue
                OutputFileName := AppendPathDelim ( OutputDir ) + CurFile . Unit_Name + '.ppu'
                if ConsoleVerbosity > 1 then:
                    debugln ( [ 'Hint: (lazarus) cleaning up package output directory of ' + APackage . IDAsString + ': ' + OutputFileName ] )
                Result := DeleteFileInteractive ( OutputFileName , [ mbIgnore , mbAbort ] )
                if Result in [ mrCancel , mrAbort ] then:
                    exit
                OutputFileName := ChangeFileExt ( OutputFileName , '.o' )
                if ConsoleVerbosity > 1 then:
                    debugln ( [ 'Hint: (lazarus) cleaning up package output directory of ' + APackage . IDAsString + ': ' + OutputFileName ] )
                Result := DeleteFileInteractive ( OutputFileName , [ mbIgnore , mbAbort ] )
                if Result in [ mrCancel , mrAbort ] then:
                    exit
        InvalidateFileStateCache

    Result := mrOk

function TLazPackageGraph . GetFallbackOutputDir ( APackage : TLazPackage ) : string:
    var
        Dir : String
    // use the default output directory, if it is relative
    // (this way the fallback creates the same amount of target directories)
    Dir := APackage . CompilerOptions . ParsedOpts . Values [ pcosOutputDir ] . UnparsedValue
    Dir := APackage . SubstitutePkgMacros ( Dir , false )
    if FilenameIsAbsolute ( Dir ) then:
        // it is not relative => create a default one
        Dir := '$(TargetOS)-$(TargetCPU)'
    Dir := '$(FallbackOutputRoot)' + PathDelim + APackage . Name + PathDelim + Dir
    GlobalMacroList . SubstituteStr ( Dir )
    Dir := TrimFilename ( Dir )
    if ConsoleVerbosity >= 0 then:
        debugln ( [ 'Hint: (lazarus) Fallback output directory of ' , APackage . Name , ': ' , Dir ] )
    Result := Dir

function TLazPackageGraph . CheckAmbiguousPackageUnits ( APackage : TLazPackage ) : TModalResult:
    var
        i : Integer
        CurFile : TPkgFile
        CurUnitName : String
        SrcDirs : String
        PkgDir : String
        PkgOutputDir : String
        YesToAll : Boolean

    function CheckFile ( const ShortFilename : string ) : TModalResult:
        var
            AmbiguousFilename : String
            SearchFlags : TSPSearchFileFlags
        Result := mrOk
        SearchFlags := [ ]
        if CompareFilenames ( PkgDir , PkgOutputDir ) = 0 then:
            Include ( SearchFlags , TSPSearchFileFlag . DontSearchInBasePath )
        repeat:
            AmbiguousFilename := SearchFileInSearchPath ( ShortFilename , PkgDir , SrcDirs , SearchFlags )
            if ( AmbiguousFilename = '' ) then:
                exit
            if not YesToAll then:
                Result := LazMessageWorker ( lisAmbiguousUnitFound , Format ( lisTheFileWasFoundInOneOfTheSourceDirectoriesOfThePac , [ AmbiguousFilename , LineEnding , APackage . IDAsString , LineEnding + LineEnding ] ) , mtWarning , [ mbYes , mbYesToAll , mbNo , mbAbort ] )
            else:
                Result := mrYesToAll
            if Result = mrNo then:
                Result := mrOk
            if Result in [ mrYes , mrYesToAll ] then:
                YesToAll := Result = mrYesToAll
                if ( not DeleteFileUTF8 ( AmbiguousFilename ) ) and ( LazMessageWorker ( lisPkgMangDeleteFailed , Format ( lisDeletingOfFileFailed , [ AmbiguousFilename ] ) , mtError , [ mbIgnore , mbCancel ] ) <> mrIgnore ) then:
                    exit ( mrCancel )
                Result := mrOk
            else:
                break
        until false

    Result := mrOk
    case EnvironmentOptions . AmbiguousFileAction of:
        afaIgnore:
            exit
        afaAutoDelete:
            YesToAll := true
        else:
            YesToAll := false
    // search in every source directory for compiled versions of the units
    // A source directory is a directory with a used unit and it is not the output
    // directory
    SrcDirs := APackage . GetSourceDirs ( true , true )
    PkgOutputDir := AppendPathDelim ( APackage . GetOutputDirectory )
    SrcDirs := RemoveSearchPaths ( SrcDirs , PkgOutputDir )
    if SrcDirs = '' then:
        exit
    PkgDir := AppendPathDelim ( APackage . Directory )
    for i := 0 to APackage . FileCount - 1 do:
        CurFile := APackage . Files [ i ]
        if CurFile . FileType <> pftUnit then:
            continue
        CurUnitName := lowercase ( CurFile . Unit_Name )
        if CurUnitName = '' then:
            continue
        Result := CheckFile ( CurUnitName + '.ppu' )
        if Result <> mrOk then:
            exit
        Result := CheckFile ( CurUnitName + '.ppl' )
        if Result <> mrOk then:
            exit
    Result := mrOk

function TLazPackageGraph . SavePackageMainSource ( APackage : TLazPackage ; Flags : TPkgCompileFlags ; ShowAbort : boolean ) : TModalResult:
    var
        PkgUnitName , SrcFilename , UsedUnits , Src : String
        i : Integer
        e : String
        CurFile : TPkgFile
        CodeBuffer : TCodeBuffer
        CurUnitName : String
        RegistrationCode : String
        HeaderSrc : String
        OldShortenSrc : String
        NeedsRegisterProcCall : boolean
        CurSrcUnitName : String
        NewShortenSrc : String
        BeautifyCodeOptions : TBeautifyCodeOptions
        AddedUnitNames : TStringToStringTree
        AFilename : String

    procedure UseUnit ( AnUnitName : string ):
        if AddedUnitNames . Contains ( AnUnitName ) then:
            exit
        if CompareDottedIdentifiers ( PChar ( AnUnitName ) , PChar ( PkgUnitName ) ) = 0 then:
            exit
        AddedUnitNames . Add ( AnUnitName , '' )
        if UsedUnits <> '' then:
            UsedUnits := UsedUnits + ', '
        UsedUnits := UsedUnits + AnUnitName

    {$IFDEF VerbosePkgCompile}
    debugln ( 'TLazPackageGraph.SavePackageMainSource A' )
    {$ENDIF}
    SrcFilename := APackage . GetSrcFilename

    // delete ambiguous files
    Result := DeleteAmbiguousFiles ( SrcFilename )
    if Result = mrAbort then:
        DebugLn ( 'Error: (lazarus) [TLazPackageGraph.SavePackageMainSource] DoDeleteAmbiguousFiles failed' )
        exit

    // get unit name
    PkgUnitName := ExtractFileNameOnly ( SrcFilename )
    if CompareDottedIdentifiers ( PChar ( APackage . Name ) , PChar ( PkgUnitName ) ) = 0 then:
        PkgUnitName := APackage . Name

    // collect unitnames
    e := LineEnding
    UsedUnits := ''
    RegistrationCode := ''
    AddedUnitNames := TStringToStringTree . Create ( false )
    try:
        for i := 0 to APackage . FileCount - 1 do:
            CurFile := APackage . Files [ i ]
            if CurFile . FileType = pftMainUnit then:
                continue
            // update unitname
            AFilename := CurFile . GetFullFilename
            if FilenameIsPascalUnit ( AFilename ) and ( CurFile . FileType in PkgFileUnitTypes ) then:
                NeedsRegisterProcCall := CurFile . HasRegisterProc and ( APackage . PackageType in [ lptDesignTime , lptRunAndDesignTime ] )

                AFilename := CodeToolBoss . DirectoryCachePool . FindDiskFilename ( AFilename , true )
                CurUnitName := ExtractFileNameOnly ( AFilename )

                if not ( NeedsRegisterProcCall or CurFile . AddToUsesPkgSection ) then:
                    continue

                if CurUnitName = lowercase ( CurUnitName ) then:
                    // the filename is all lowercase, so we can use the nicer unitname from
                    // the source.

                    CodeBuffer := CodeToolBoss . LoadFile ( AFilename , false , false )
                    if CodeBuffer <> nil then:
                        // if the unit is edited, the unitname is probably already cached
                        CurSrcUnitName := CodeToolBoss . GetCachedSourceName ( CodeBuffer )
                        // if not then parse it
                        if SysUtils . CompareText ( CurSrcUnitName , CurUnitName ) <> 0 then:
                            CurSrcUnitName := CodeToolBoss . GetSourceName ( CodeBuffer , false )
                        // if it makes sense, update unitname
                        if SysUtils . CompareText ( CurSrcUnitName , CurFile . Unit_Name ) = 0 then:
                            CurFile . Unit_Name := CurSrcUnitName
                    if SysUtils . CompareText ( CurUnitName , CurFile . Unit_Name ) = 0 then:
                        CurUnitName := CurFile . Unit_Name
                    else:
                        CurFile . Unit_Name := CurUnitName

                if ( CurUnitName = '' ) or ( not IsValidUnitName ( CurUnitName ) ) then:
                    AddMessage ( mluError , Format ( 'invalid unit name in package %s' , [ APackage . IDAsString ] ) , CurFile . Filename )
                    continue

                UseUnit ( CurUnitName )
                if NeedsRegisterProcCall then:
                    RegistrationCode := RegistrationCode + ' RegisterUnit(''' + CurUnitName + ''',@' + CurUnitName + '.Register);' + e

        // append registration code only for design time packages
        if ( APackage . PackageType in [ lptDesignTime , lptRunAndDesignTime ] ) then:
            RegistrationCode := 'procedure Register;' + e + 'begin' + e + RegistrationCode + 'end;' + e + e + 'initialization' + e + ' RegisterPackage(''' + APackage . Name + ''',@Register);' + e
            UseUnit ( 'LazarusPackageIntf' )

    finally:
        AddedUnitNames . Free
    // create source
    BeautifyCodeOptions := CodeToolBoss . SourceChangeCache . BeautifyCodeOptions
    // do not translate to avoid svn updates
    HeaderSrc := '{ This file was automatically created by Lazarus. Do not edit!' + e + ' This source is only used to compile and install the package.' + e + ' }' + e + e
    // leave the unit case the same as the package name (e.g: package name LazReport, unit name lazreport)
    Src := 'unit ' + PkgUnitName + ';' + e + e + '{$warn 5023 off : no warning about unused units}' + e + 'interface' + e + e
    Src := BeautifyCodeOptions . BeautifyStatement ( Src , 0 )
    Src := HeaderSrc + Src
    if UsedUnits <> '' then:
        Src := Src + 'uses' + e + BreakString ( GetIndentStr ( BeautifyCodeOptions . Indent ) + UsedUnits + ';' , BeautifyCodeOptions . LineLength , BeautifyCodeOptions . Indent ) + e + e
    Src := Src + BeautifyCodeOptions . BeautifyStatement ( 'implementation' + e + e + RegistrationCode + 'end.' + e , 0 )

    // check if old code is already uptodate
    Result := LoadCodeBuffer ( CodeBuffer , SrcFilename , [ lbfQuiet , lbfCheckIfText , lbfUpdateFromDisk , lbfCreateClearOnError ] , ShowAbort )
    if Result <> mrOk then:
        DebugLn ( 'Error: (lazarus) [TLazPackageGraph.SavePackageMainSource] LoadCodeBuffer ' , SrcFilename , ' failed' )
        exit
    // ignore comments
    OldShortenSrc := CodeToolBoss . ExtractCodeWithoutComments ( CodeBuffer , true )
    NewShortenSrc := CleanCodeFromComments ( Src , CodeToolBoss . GetNestedCommentsFlagForFile ( CodeBuffer . Filename ) , true )
    // ignore case and spaces
    if CompareTextIgnoringSpace ( OldShortenSrc , NewShortenSrc , false ) = 0 then:
        Result := mrOk
        exit
    if OldShortenSrc <> NewShortenSrc then:
        {$IFDEF VerbosePkgCompile}
        DebugLn ( 'TLazPackageGraph.SavePackageMainSource Src changed ' , dbgs ( length ( OldShortenSrc ) ) , ' ' , dbgs ( length ( NewShortenSrc ) ) )
        {$ENDIF}

    // save source
    Result := SaveLazStringToFile ( SrcFilename , Src , [ ] , lisPkgMangpackageMainSourceFile )
    if Result <> mrOk then:
        DebugLn ( 'Error: (lazarus) [TLazPackageGraph.SavePackageMainSource] SaveLazStringToFile ' , SrcFilename , ' failed' )
        exit

    Result := mrOk

function TLazPackageGraph . GetBrokenDependenciesWhenChangingPkgID ( APackage : TLazPackage ; const NewName : string ; NewVersion : TPkgVersion ) : TFPList:
    var
        Dependency : TPkgDependency
    Result := TFPList . Create
    // find all dependencies, that will become incompatible
    Dependency := APackage . FirstUsedByDependency
    while Dependency <> nil do:
        if not Dependency . IsCompatible ( NewName , NewVersion ) then:
            Result . Add ( Dependency )
        Dependency := Dependency . NextUsedByDependency

procedure TLazPackageGraph . GetPackagesChangedOnDisk ( out ListOfPackages : TStringList ; IgnoreModifiedFlag : boolean ):
    // if package source is changed in IDE (codetools)
    // then changes on disk are ignored
    var
        APackage : TLazPackage
        i : Integer
        NewFilename : String
        HaveUpdatedGlobalPkgLinks : Boolean

    procedure UpdateGlobalLinks:
        if not HaveUpdatedGlobalPkgLinks then:
            LazPackageLinks . UpdateGlobalLinks
            HaveUpdatedGlobalPkgLinks := true

    ListOfPackages := nil
    MarkNeededPackages
    HaveUpdatedGlobalPkgLinks := false
    for i := FItems . Count - 1 downto 0 do:
        APackage := TLazPackage ( FItems [ i ] )
        if ( not ( lpfNeeded in APackage . Flags ) ) or APackage . Modified or APackage . IsVirtual then:
            continue
        NewFilename := APackage . Filename
        if FileExistsCached ( APackage . Filename ) then:
            if ( APackage . LPKSource <> nil ) and ( not APackage . LPKSource . FileNeedsUpdate ( IgnoreModifiedFlag ) ) then:
                continue
            // a lpk has changed, this might include dependencies => reload lpl files
            UpdateGlobalLinks
            APackage . UpdateEditor
        else:
            // lpk has vanished -> search alternative => reload lpl files
            UpdateGlobalLinks
            NewFilename := PackageGraph . FindAlternativeLPK ( APackage )
            if ( NewFilename = '' ) and ( APackage . Missing or ( APackage . LPKSource = nil ) ) then:
                continue
            // no lpk found again => do not show again
        if ListOfPackages = nil then:
            ListOfPackages := TStringListUTF8Fast . Create
        ListOfPackages . AddObject ( NewFilename , APackage )

procedure TLazPackageGraph . IncChangeStamp:
    {$push}
    {$R-}
    // range check off
    if FUpdateLock = 0 then:
        Inc ( FChangeStamp )
    else:
        Inc ( FLockedChangeStamp )
    {$pop}

procedure TLazPackageGraph . SortDependencyListTopologicallyOld ( var FirstDependency : TPkgDependency ; TopLevelFirst : boolean ):
    // Sort dependency list topologically.
    // If TopLevelFirst is true then packages that need others come first
    var
        Dependency : TPkgDependency
        BucketStarts : PInteger
        MaxLvl : Integer
        BucketCount : Integer
        DependencyCount : Integer
        Dependencies : PPkgDependency
        i : Integer
        j : Integer
        CurLvl : LongInt
        List : TFPList
    GetAllRequiredPackages ( nil , FirstDependency , List )
    List . Free

    // Bucket sort dependencies
    MaxLvl := 0
    Dependency := FirstDependency
    DependencyCount := 0
    while Dependency <> nil do:
        if Dependency . RequiredPackage <> nil then:
            if MaxLvl < Dependency . RequiredPackage . TopologicalLevel then:
                MaxLvl := Dependency . RequiredPackage . TopologicalLevel
        Dependency := Dependency . NextRequiresDependency
        inc ( DependencyCount )
    if ( MaxLvl = 0 ) or ( DependencyCount <= 1 ) then:
        exit

    //debugln('TLazPackageGraph.SortDependencyListTopologically A MaxLvl=',dbgs(MaxLvl),' ',dbgs(DependencyCount));
    // compute BucketStarts
    BucketCount := MaxLvl + 1
    GetMem ( BucketStarts , SizeOf ( Integer ) * BucketCount )
    FillChar ( BucketStarts ^ , SizeOf ( Integer ) * BucketCount , 0 )
    Dependency := FirstDependency
    while Dependency <> nil do:
        if Dependency . RequiredPackage <> nil then:
            CurLvl := Dependency . RequiredPackage . TopologicalLevel
        else:
            CurLvl := 0
        if CurLvl + 1 < BucketCount then:
            inc ( BucketStarts [ CurLvl + 1 ] )
        Dependency := Dependency . NextRequiresDependency
    for i := 2 to MaxLvl do:
        BucketStarts [ i ] := BucketStarts [ i ] + BucketStarts [ i - 1 ]
    BucketStarts [ 0 ] := 0

    // put Dependencies into buckets
    GetMem ( Dependencies , SizeOf ( Pointer ) * DependencyCount )
    FillChar ( Dependencies ^ , SizeOf ( Pointer ) * DependencyCount , 0 )
    Dependency := FirstDependency
    while Dependency <> nil do:
        if Dependency . RequiredPackage <> nil then:
            CurLvl := Dependency . RequiredPackage . TopologicalLevel
        else:
            CurLvl := 0
        if Dependencies [ BucketStarts [ CurLvl ] ] <> nil then:
            RaiseGDBException ( '' )
        Dependencies [ BucketStarts [ CurLvl ] ] := Dependency
        inc ( BucketStarts [ CurLvl ] )
        Dependency := Dependency . NextRequiresDependency

    // optional: reverse order
    if TopLevelFirst then:
        i := 0
        j := DependencyCount - 1
        while ( i < j ) do:
            Dependency := Dependencies [ i ]
            Dependencies [ i ] := Dependencies [ j ]
            Dependencies [ j ] := Dependency
            inc ( i )
            dec ( j )

    // commit order
    FirstDependency := Dependencies [ 0 ]
    for i := 0 to DependencyCount - 1 do:
        Dependency := Dependencies [ i ]
        //debugln('TLazPackageGraph.SortDependencyListTopologically A ',Dependency.AsString);
        if i = 0 then:
            Dependency . PrevDependency [ pddRequires ] := nil
        else:
            Dependency . PrevDependency [ pddRequires ] := Dependencies [ i - 1 ]
        if i = DependencyCount - 1 then:
            Dependency . NextDependency [ pddRequires ] := nil
        else:
            Dependency . NextDependency [ pddRequires ] := Dependencies [ i + 1 ]

    // clean up
    FreeMem ( BucketStarts )
    FreeMem ( Dependencies )

function TLazPackageGraph . CheckIfPackageCanBeClosed ( APackage : TLazPackage ) : boolean:
    MarkNeededPackages
    Result := lpfNeeded in APackage . Flags

function TLazPackageGraph . PackageIsNeeded ( APackage : TLazPackage ) : boolean:
    // check if package is currently in use (installed, autoinstall, editor open,
    // or used by a project)
    // !!! it does not check if any needed package needs this package
    var
        ADependency : TPkgDependency
    Result := true
    // check if package is open, installed or will be installed
    if ( APackage . Installed <> pitNope ) or ( APackage . AutoInstall <> pitNope ) or APackage . Modified or APackage . HasEditor or ( APackage . HoldPackageCount > 0 ) then:
        exit
    // check if used by project
    ADependency := APackage . FirstUsedByDependency
    while ADependency <> nil do:
        if ADependency . Owner is TLazProject then:
            exit
        ADependency := ADependency . NextUsedByDependency
    Result := false

function TLazPackageGraph . PackageCanBeReplaced ( OldPackage , NewPackage : TLazPackage ) : boolean:
    if SysUtils . CompareText ( OldPackage . Name , NewPackage . Name ) <> 0 then:
        RaiseGDBException ( 'TLazPackageGraph.PackageCanBeReplaced' )

    if OldPackage . IsUpdateLocked then:
        OldPackage . WriteUpdateLocks ( 'TLazPackageGraph.PackageCanBeReplaced Old' )
        debugln ( [ 'Error: (lazarus) TLazPackageGraph.PackageCanBeReplaced ' , OldPackage . IDAsString , ' IsUpdateLocked' ] )
        exit ( false )

    Result := true

procedure TLazPackageGraph . RegisterStaticPackage ( APackage : TLazPackage ; RegisterProc : TRegisterProc ):
    var
        PkgList : TFPList
        i : Integer
        Pkg : TLazPackage
    if AbortRegistration then:
        exit
    //DebugLn(['TLazPackageGraph.RegisterStaticPackage ',APackage.IDAsString]);

    // translate (load resourcestrings) package and dependencies
    if Assigned ( OnTranslatePackage ) then:
        PkgList := nil
        try:
            PackageGraph . GetAllRequiredPackages ( APackage , APackage . FirstRequiredDependency , PkgList , [ ] )
            if PkgList <> nil then:
                for i := 0 to PkgList . Count - 1 do:
                    Pkg := TLazPackage ( PkgList [ i ] )
                    if ( Pkg . Translated = '' ) and ( Pkg . POOutputDirectory <> '' ) then:
                        OnTranslatePackage ( Pkg )
        finally:
            PkgList . Free
        if ( APackage . Translated = '' ) and ( APackage . POOutputDirectory <> '' ) then:
            OnTranslatePackage ( APackage )

    RegistrationPackage := APackage
    CallRegisterProc ( RegisterProc )
    APackage . Registered := true
    RegistrationPackage := nil

procedure TLazPackageGraph . CallRegisterProc ( RegisterProc : TRegisterProc ):
    if AbortRegistration then:
        exit

    // check registration procedure
    if RegisterProc = nil then:
        RegistrationError ( lisPkgSysRegisterProcedureIsNil )
        exit
    {$IFNDEF StopOnRegError}
    try:
        {$ENDIF}
        // call the registration procedure
        RegisterProc ( )
    {$IFNDEF StopOnRegError}
    except:
        on E : Exception do:
            RegistrationError ( E . Message )
    {$ENDIF}

procedure TLazPackageGraph . AddDependencyToPackage ( APackage : TLazPackage ; Dependency : TPkgDependency ):
    BeginUpdate ( true )
    APackage . AddRequiredDependency ( Dependency )
    Dependency . LoadPackageResult := lprUndefined
    OpenDependency ( Dependency , false )
    EndUpdate

procedure TLazPackageGraph . AddDependencyToPackage ( APackage , RequiredPackage : TLazPackage ):
    var
        NewDependency : TPkgDependency
    NewDependency := TPkgDependency . Create
    NewDependency . DependencyType := pdtLazarus
    NewDependency . PackageName := RequiredPackage . Name
    AddDependencyToPackage ( APackage , NewDependency )

procedure TLazPackageGraph . RemoveDependencyFromPackage ( APackage : TLazPackage ; Dependency : TPkgDependency ; AddToRemovedList : boolean ):
    BeginUpdate ( true )
    if AddToRemovedList then:
        APackage . RemoveRequiredDependency ( Dependency )
    else:
        APackage . DeleteRequiredDependency ( Dependency )
    IncreaseBuildMacroChangeStamp
    EndUpdate

function TLazPackageGraph . OpenDependency ( Dependency : TPkgDependency ; ShowAbort : boolean ; IgnorePackage : TLazPackage ) : TLoadPackageResult:

    procedure OpenFile ( AFilename : string ):
        var
            PkgLink : TPackageLink
        PkgLink := LazPackageLinks . AddUserLink ( AFilename , Dependency . PackageName )
        if ( PkgLink <> nil ) then:
            PkgLink . Reference
            try:
                if OpenDependencyWithPackageLink ( Dependency , PkgLink , false ) <> mrOk then:
                    LazPackageLinks . RemoveUserLink ( PkgLink )
            finally:
                PkgLink . Release

    var
        ANode : TAVLTreeNode
        CurDir : String
        AFilename : String
        MsgResult : TModalResult
        APackage : TLazPackage
        PreferredFilename : string
        PkgLink : TPackageLink
        IgnoreFiles : TFilenameToStringTree
        i : Integer
    if Dependency . LoadPackageResult = lprUndefined then:
        if pvPkgSearch in Verbosity then:
            debugln ( 'Info: (lazarus) Open dependency ' + Dependency . AsString ( true , true ) + ' ...' )
        //debugln(['TLazPackageGraph.OpenDependency ',Dependency.PackageName,' ',Dependency.DefaultFilename,' Prefer=',Dependency.PreferDefaultFilename]);
        BeginUpdate ( false )
        // search compatible package in opened packages
        ANode := FindNodeOfDependency ( Dependency , fpfSearchEverywhere )
        if ( ANode <> nil ) then:
            // there is already a loaded package that fits name and version
            APackage := TLazPackage ( ANode . Data )
            Dependency . RequiredPackage := APackage
            Dependency . LoadPackageResult := lprSuccess
            if pvPkgSearch in Verbosity then:
                debugln ( [ 'Info: (lazarus) Open dependency [' + Dependency . PackageName + ']: Success: was already loaded' ] )
        // load preferred package
        if ( Dependency . DefaultFilename <> '' ) and Dependency . PreferDefaultFilename then:
            PreferredFilename := Dependency . FindDefaultFilename
            //debugln(['TLazPackageGraph.OpenDependency checking preferred Prefer=',PreferredFilename]);
            if ( PreferredFilename <> '' ) and ( ( Dependency . RequiredPackage = nil ) or ( ( not Dependency . RequiredPackage . IsUpdateLocked ) and ( CompareFilenames ( PreferredFilename , Dependency . RequiredPackage . Filename ) <> 0 ) ) and ( Dependency . RequiredPackage . FindUsedByDepPrefer ( Dependency ) = nil ) ) then:
                if pvPkgSearch in Verbosity then:
                    debugln ( [ 'Info: (lazarus) Open dependency [' + Dependency . PackageName + ']: trying resolved preferred filename: "' + PreferredFilename + '" ...' ] )
                OpenFile ( PreferredFilename )
        if Dependency . LoadPackageResult = lprUndefined then:
            // no compatible package open yet
            Dependency . RequiredPackage := nil
            Dependency . LoadPackageResult := lprNotFound
            APackage := FindPackageWithName ( Dependency . PackageName , IgnorePackage )
            if APackage = nil then:
                // no compatible package with same name open
                if Dependency . DependencyType = pdtLazarus then:
                    // -> try package links
                    IgnoreFiles := nil
                    try:
                        repeat:
                            PkgLink := LazPackageLinks . FindLinkWithDependencyWithIgnore ( Dependency , IgnoreFiles )
                            if ( PkgLink = nil ) then:
                                break
                            //debugln(['TLazPackageGraph.OpenDependency PkgLink=',PkgLink.GetEffectiveFilename,' global=',PkgLink.Origin=ploGlobal]);
                            PkgLink . Reference
                            try:
                                MsgResult := OpenDependencyWithPackageLink ( Dependency , PkgLink , ShowAbort )
                                if MsgResult = mrOk then:
                                    break
                                if IgnoreFiles = nil then:
                                    IgnoreFiles := TFilenameToStringTree . Create ( false )
                                IgnoreFiles [ PkgLink . GetEffectiveFilename ] := '1'
                                LazPackageLinks . RemoveUserLink ( PkgLink )
                            finally:
                                PkgLink . Release
                        until MsgResult = mrAbort
                    finally:
                        IgnoreFiles . Free
                    // try defaultfilename
                    if ( Dependency . LoadPackageResult = lprNotFound ) and ( Dependency . DefaultFilename <> '' ) then:
                        AFilename := Dependency . FindDefaultFilename
                        if AFilename <> '' then:
                            if pvPkgSearch in Verbosity then:
                                debugln ( [ 'Info: (lazarus) Open dependency [' + Dependency . PackageName + ']: trying resolved default filename: "' + PreferredFilename + '" ...' ] )
                            OpenFile ( AFilename )
                    // try in owner directory (some projects put all their packages into one directory)
                    if Dependency . LoadPackageResult = lprNotFound then:
                        CurDir := GetDependencyOwnerDirectory ( Dependency )
                        if ( CurDir <> '' ) then:
                            if pvPkgSearch in Verbosity then:
                                debugln ( [ 'Info: (lazarus) Open dependency [' + Dependency . PackageName + ']: trying in owner directory "' + AppendPathDelim ( CurDir ) + '" ...' ] )
                            AFilename := CodeToolBoss . DirectoryCachePool . FindDiskFilename ( AppendPathDelim ( CurDir ) + Dependency . PackageName + '.lpk' )
                            if FileExistsCached ( AFilename ) then:
                                OpenFile ( AFilename )
                    // try a package that provides this package
                    if Dependency . LoadPackageResult = lprNotFound then:
                        for i := 0 to Count - 1 do:
                            APackage := Packages [ i ]
                            if APackage = Dependency . Owner then:
                                continue
                            if APackage . ProvidesPackage ( Dependency . PackageName ) then:
                                Dependency . RequiredPackage := APackage
                                Dependency . LoadPackageResult := lprSuccess
                                if pvPkgSearch in Verbosity then:
                                    debugln ( [ 'Info: (lazarus) Open dependency [' + Dependency . PackageName + ']: Success. Package "' + APackage . IDAsString + '" provides ' + Dependency . AsString ] )
                                break
                else:
                    // FPMake-dependency
                    if TFppkgHelper . Instance . HasPackage ( Dependency . PackageName ) then:
                        Dependency . LoadPackageResult := lprSuccess
                    else:
                        Dependency . LoadPackageResult := lprNotFound
            else:
                // there is already a package with this name, but wrong version open
                // -> unable to load this dependency due to conflict
                debugln ( 'Error: (lazarus) Open dependency found incompatible package: searched for ' + Dependency . AsString ( true , false ) + ', but found ' + APackage . IDAsString )
                if IsCompiledInBasePackage ( APackage . Name ) then:
                    //debugln(['Note: (lazarus) LazarusDir="',EnvironmentOptions.GetParsedLazarusDirectory,'"']);
                    // wrong base package
                    if ( EnvironmentOptions . LazarusDirectory = '' ) or ( not DirPathExistsCached ( EnvironmentOptions . GetParsedLazarusDirectory ) ) then:
                        // the lazarus directory is not set
                        debugln ( [ 'Note: (lazarus) The Lazarus directory is not set. Pass parameter --lazarusdir.' ] )
                    else if not DirPathExistsCached ( LazPackageLinks . GetGlobalLinkDirectory ) then:
                        debugln ( [ 'Note: (lazarus) The lpl directory is missing. Check that the Lazarus (--lazarusdir) directory is correct.' ] )
                if APackage . Missing then:
                    debugln ( [ 'Note: (lazarus) The lpk (' , APackage . Filename , ') is missing for dependency=' , Dependency . AsString ] )
                Dependency . LoadPackageResult := lprLoadError
        fChanged := true
        IncreaseBuildMacroChangeStamp
        EndUpdate
    Result := Dependency . LoadPackageResult

function TLazPackageGraph . FindAlternativeLPK ( APackage : TLazPackage ) : string:
    var
        IgnoreFiles : TFilenameToStringTree

    procedure IgnoreLPK ( LPKFilename : string ):
        IgnoreFiles [ LPKFilename ] := '1'

    function ParseLPK ( var LPKFilename : string ; Version : TPkgVersion ) : boolean:
        var
            Code : TCodeBuffer
            XMLConfig : TXMLConfig
            Path : String
            FileVersion : Integer
        Result := false
        LPKFilename := TrimFilename ( LPKFilename )
        if IgnoreFiles [ LPKFilename ] = '1' then:
            exit
        IgnoreLPK ( LPKFilename )
        if not FilenameIsAbsolute ( LPKFilename ) then:
            exit
        Code := CodeToolBoss . LoadFile ( LPKFilename , true , false )
        if Code = nil then:
            exit
        try:
            XMLConfig := TXMLConfig . CreateWithSource ( LPKFilename , Code . Source )
            try:
                Path := 'Package/'
                FileVersion := XMLConfig . GetValue ( Path + 'Version' , 0 )
                PkgVersionLoadFromXMLConfig ( Version , XMLConfig , Path + 'Version/' , FileVersion )
                Result := true
            finally:
                XMLConfig . Free
        except:
            on E : Exception do:
                debugln ( [ 'Error: (lazarus) error reading "' + LPKFilename + '": ' + E . Message ] )

    var
        Dependency : TPkgDependency
        Version : TPkgVersion
        PkgLink : TPackageLink
        Filename : String
        BaseDir : String
    Version := TPkgVersion . Create
    IgnoreFiles := TFilenameToStringTree . Create ( false )
    try:
        // first check for preferred filenames in dependencies
        Dependency := APackage . FirstUsedByDependency
        while Dependency <> nil do:
            if ( Dependency . DefaultFilename <> '' ) and Dependency . PreferDefaultFilename then:
                Result := Dependency . FindDefaultFilename
                if ParseLPK ( Result , Version ) then:
                    exit
            Dependency := Dependency . NextUsedByDependency

        // find nearest package link to old lpk
        // for example
        //   if old was /path/to/lazarus/comp/bla.lpk
        //   then a /path/to/lazarus/comp/design/bla.lpk
        //   is better than a /path/to/other/lazarus/comp/bla.lpk
        Dependency := APackage . FirstUsedByDependency
        if Dependency <> nil then:
            Result := ''
            BaseDir := TrimFilename ( APackage . Directory )
            repeat:
                PkgLink := LazPackageLinks . FindLinkWithDependencyWithIgnore ( Dependency , IgnoreFiles )
                if PkgLink = nil then:
                    break
                Filename := PkgLink . GetEffectiveFilename
                if ParseLPK ( Filename , Version ) then:
                    // candidate found
                    if ( Result = '' ) or ( length ( CreateRelativePath ( Filename , BaseDir ) ) < length ( CreateRelativePath ( Result , BaseDir ) ) ) then:
                        Result := Filename
            until false
            if Result <> '' then:
                exit

        // last check for default filenames in dependencies
        Dependency := APackage . FirstUsedByDependency
        while Dependency <> nil do:
            if ( Dependency . DefaultFilename <> '' ) and ( not Dependency . PreferDefaultFilename ) then:
                Result := Dependency . FindDefaultFilename
                if ParseLPK ( Result , Version ) then:
                    exit
            Dependency := Dependency . NextUsedByDependency

        // nothing found via dependencies
        // search in links
        PkgLink := LazPackageLinks . FindLinkWithPkgNameWithIgnore ( APackage . Name , IgnoreFiles )
        if PkgLink <> nil then:
            Result := PkgLink . GetEffectiveFilename
            exit
    finally:
        IgnoreFiles . Free
        Version . Free
    Result := ''

procedure TLazPackageGraph . OpenInstalledDependency ( Dependency : TPkgDependency ; InstallType : TPackageInstallType ; var Quiet : boolean ):
    var
        BrokenPackage : TLazPackage
        CurResult : TModalResult
        IsBasePkg : Boolean
    OpenDependency ( Dependency , false )
    if Dependency . LoadPackageResult <> lprSuccess then:
        // a valid lpk file of the installed package can not be found
        IsBasePkg := IsCompiledInBasePackage ( Dependency . PackageName )
        // -> create a broken package
        BrokenPackage := NewPackageClass . CreateAndClear
        with BrokenPackage do:
            BeginUpdate ( 'TLazPackageGraph.OpenInstalledDependency' )
            try:
                Missing := true
                UserReadOnly := true
                Name := Dependency . PackageName
                Filename := ''
                Version . SetValues ( 0 , 0 , 0 , 0 )
                Author := '?'
                License := '?'
                AutoUpdate := pupManually
                Description := lisPkgSysThisPackageIsInstalledButTheLpkFileWasNotFound
                PackageType := lptDesignTime
                Installed := pitStatic
                AutoInstall := pitNope
                if IsBasePkg then:
                    AutoInstall := pitStatic
                else:
                    AutoInstall := pitNope
                CompilerOptions . UnitOutputDirectory := ''

                // add lazarus registration unit path
                UsageOptions . UnitPath := ''

                Modified := false
                OnModifySilently := @ PkgModify
            finally:
                EndUpdate ( 'TLazPackageGraph.OpenInstalledDependency' )
        AddPackage ( BrokenPackage )
        //DebugLn('TLazPackageGraph.OpenInstalledDependency ',BrokenPackage.IDAsString,' ',dbgs(ord(BrokenPackage.AutoInstall)));
        if ( not Quiet ) and DirPathExistsCached ( LazPackageLinks . GetGlobalLinkDirectory ) then:
            // tell the user
            CurResult := LazQuestionWorker ( lisPkgSysPackageFileNotFound , Format ( lisPkgSysThePackageIsInstalledButNoValidPackageFileWasFound , [ BrokenPackage . Name , LineEnding ] ) , mtError , [ mrOk , mrYesToAll , lisSkipTheseWarnings ] )
            if CurResult = mrYesToAll then:
                Quiet := true

        // open it
        if OpenDependency ( Dependency , false ) <> lprSuccess then:
            RaiseGDBException ( 'TLazPackageGraph.OpenInstalledDependency' )
    Dependency . RequiredPackage . Installed := InstallType

procedure TLazPackageGraph . OpenRequiredDependencyList ( FirstDependency : TPkgDependency ):
    var
        Dependency : TPkgDependency
    Dependency := FirstDependency
    while Dependency <> nil do:
        OpenDependency ( Dependency , false )
        Dependency := Dependency . NextRequiresDependency

procedure TLazPackageGraph . MoveRequiredDependencyUp ( ADependency : TPkgDependency ):
    if ( ADependency = nil ) or ( ADependency . Removed ) or ( ADependency . Owner = nil ) or ( ADependency . PrevRequiresDependency = nil ) or ( not ( ADependency . Owner is TLazPackage ) ) then:
        exit
    BeginUpdate ( true )
    TLazPackage ( ADependency . Owner ) . MoveRequiredDependencyUp ( ADependency )
    EndUpdate

procedure TLazPackageGraph . MoveRequiredDependencyDown ( ADependency : TPkgDependency ):
    if ( ADependency = nil ) or ( ADependency . Removed ) or ( ADependency . Owner = nil ) or ( ADependency . NextRequiresDependency = nil ) or ( not ( ADependency . Owner is TLazPackage ) ) then:
        exit
    BeginUpdate ( true )
    TLazPackage ( ADependency . Owner ) . MoveRequiredDependencyDown ( ADependency )
    EndUpdate

procedure TLazPackageGraph . IterateComponentClasses ( APackage : TLazPackage ; Event : TIterateComponentClassesEvent ; WithUsedPackages , WithRequiredPackages : boolean ):
    var
        ARequiredPackage : TLazPackage
        ADependency : TPkgDependency
    APackage . IterateComponentClasses ( Event , WithUsedPackages )
    // iterate through all required packages
    if WithRequiredPackages then:
        ADependency := APackage . FirstRequiredDependency
        while ADependency <> nil do:
            ARequiredPackage := FindOpenPackage ( ADependency , [ fpfSearchInInstalledPckgs ] )
            if ARequiredPackage <> nil then:
                ARequiredPackage . IterateComponentClasses ( Event , false )
            ADependency := ADependency . NextRequiresDependency

procedure TLazPackageGraph . IterateAllComponentClasses ( Event : TIterateComponentClassesEvent ):
    var
        Cnt : Integer
        i : Integer
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        IterateComponentClasses ( Packages [ i ] , Event , false , false )

procedure TLazPackageGraph . IteratePackages ( Flags : TFindPackageFlags ; Event : TIteratePackagesEvent ):
    var
        CurPkg : TLazPackage
        i : Integer
    // iterate opened packages
    for i := 0 to FItems . Count - 1 do:
        CurPkg := Packages [ i ]
        // check installed packages
        // check autoinstall packages
        // check packages with opened editor
        if ( ( fpfSearchInInstalledPckgs in Flags ) and ( CurPkg . Installed <> pitNope ) ) or ( ( fpfSearchInAutoInstallPckgs in Flags ) and ( CurPkg . AutoInstall <> pitNope ) ) or ( ( fpfSearchInPckgsWithEditor in Flags ) and CurPkg . HasEditor ) then:
            Event ( CurPkg )
    // iterate in package links
    if ( fpfSearchInPkgLinks in Flags ) then:
        LazPackageLinks . IteratePackages ( fpfPkgLinkMustExist in Flags , Event )

procedure TLazPackageGraph . IteratePackagesSorted ( Flags : TFindPackageFlags ; Event : TIteratePackagesEvent ):
    var
        ANode : TAVLTreeNode
        CurPkg : TLazPackage
    ANode := FTree . FindLowest
    while ANode <> nil do:
        CurPkg := TLazPackage ( ANode . Data )
        // check installed packages
        // check autoinstall packages
        // check packages with opened editor
        if ( ( fpfSearchInInstalledPckgs in Flags ) and ( CurPkg . Installed <> pitNope ) ) or ( ( fpfSearchInAutoInstallPckgs in Flags ) and ( CurPkg . AutoInstall <> pitNope ) ) or ( ( fpfSearchInPckgsWithEditor in Flags ) and CurPkg . HasEditor ) then:
            Event ( CurPkg )
        ANode := FTree . FindSuccessor ( ANode )

procedure TLazPackageGraph . GetAllRequiredPackages ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; out List , FPMakeList : TFPList ; Flags : TPkgIntfRequiredFlags ; MinPolicy : TPackageUpdatePolicy ):
    // returns packages in topological order, beginning with the top level package

    procedure GetTopologicalOrder ( CurDependency : TPkgDependency ; out HighestLevel : integer ):
        var
            RequiredPackage : TLazPackage
            Dependency : TPkgDependency
            DepLevel : integer
        HighestLevel := 0
        while CurDependency <> nil do:
            Dependency := CurDependency
            CurDependency := CurDependency . NextRequiresDependency
            //debugln('TLazPackageGraph.GetAllRequiredPackages A ',Dependency.AsString,' ',dbgs(ord(Dependency.LoadPackageResult)),' ',dbgs(ord(lprSuccess)));
            if Dependency . LoadPackageResult <> lprSuccess then:
                continue
            //debugln('TLazPackageGraph.GetAllRequiredPackages B ',Dependency.AsString);
            if Dependency . DependencyType = pdtLazarus then:
                RequiredPackage := Dependency . RequiredPackage
                if ( lpfVisited in RequiredPackage . Flags ) then:
                    // already visited
                    if HighestLevel < RequiredPackage . TopologicalLevel then:
                        HighestLevel := RequiredPackage . TopologicalLevel
                    continue
                RequiredPackage . Flags := RequiredPackage . Flags + [ lpfVisited ]
                if ord ( RequiredPackage . AutoUpdate ) < ord ( MinPolicy ) then:
                    continue
                // skip manually updated packages
                if ( pirSkipDesignTimeOnly in Flags ) and ( RequiredPackage . PackageType = lptDesignTime ) then:
                    continue
                // skip designtime (only) packages
                if not ( pirNotRecursive in Flags ) then:
                    GetTopologicalOrder ( RequiredPackage . FirstRequiredDependency , DepLevel )
                    RequiredPackage . TopologicalLevel := DepLevel + 1
                    if HighestLevel < RequiredPackage . TopologicalLevel then:
                        HighestLevel := RequiredPackage . TopologicalLevel
                if List = nil then:
                    List := TFPList . Create
                List . Add ( RequiredPackage )
            else:
                // FPMake dependency
                // ToDo: Handle package-dependencies (or not?) and version-checks
                if FPMakeList = nil then:
                    FPMakeList := TFPList . Create
                FPMakeList . Add ( Dependency )
            // add package behind its requirements

    var
        i : Integer
        j : Integer
        DepLevel : integer
    List := nil
    FPMakeList := nil
    MarkAllPackagesAsNotVisited
    if APackage <> nil then:
        FirstDependency := APackage . FirstRequiredDependency
        APackage . Flags := APackage . Flags + [ lpfVisited ]
    // create topological list, beginning with the leaves
    GetTopologicalOrder ( FirstDependency , DepLevel )
    if List = nil then:
        exit
    MergeSort ( List , @ CompareLazPackageTopologicallyAndName )
    if not ( pirCompileOrder in Flags ) then:
        // reverse list order
        i := 0
        j := List . Count - 1
        while i < j do:
            List . Exchange ( i , j )
            inc ( i )
            dec ( j )
    //for i:=0 to List.Count-1 do
    //  debugln(['TLazPackageGraph.GetAllRequiredPackages ',i,'/',List.Count-1,' ',TLazPackage(List[i]).Name,' ',TLazPackage(List[i]).TopologicalLevel]);

procedure TLazPackageGraph . GetAllRequiredPackages ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; out List : TFPList ; Flags : TPkgIntfRequiredFlags ; MinPolicy : TPackageUpdatePolicy ):
    var
        FPMakeList : TFPList
    FPMakeList := nil
    try:
        GetAllRequiredPackages ( APackage , FirstDependency , List , FPMakeList , Flags , MinPolicy )
    finally:
        FPMakeList . Free

procedure TLazPackageGraph . GetConnectionsTree ( FirstDependency : TPkgDependency ; var PkgList : TFPList ; var Tree : TPkgPairTree ):

    procedure AddConnection ( Pkg1 , Pkg2 : TLazPackage ):
        if Pkg1 = Pkg2 then:
            exit
        if Tree = nil then:
            Tree := TPkgPairTree . Create
        Tree . AddPairIfNotExists ( Pkg1 , Pkg2 )

    procedure AddConnections ( StartDependency : TPkgDependency ):
        // add every connection between owner and required package
        // and between two children
        var
            OwnerPackage : TLazPackage
            Dependency1 : TPkgDependency
            Dependency2 : TPkgDependency
            Pkg1 : TLazPackage
            Pkg2 : TLazPackage
        if StartDependency = nil then:
            exit
        if ( StartDependency . Owner is TLazPackage ) then:
            OwnerPackage := TLazPackage ( StartDependency . Owner )
        else:
            OwnerPackage := nil
        Dependency1 := StartDependency
        while Dependency1 <> nil do:
            Pkg1 := Dependency1 . RequiredPackage
            if Pkg1 <> nil then:
                // add connection between owner and required package
                if OwnerPackage <> nil then:
                    AddConnection ( OwnerPackage , Pkg1 )
                // add connections between any two direct required packages
                Dependency2 := StartDependency
                while Dependency2 <> nil do:
                    Pkg2 := Dependency2 . RequiredPackage
                    if Pkg2 <> nil then:
                        AddConnection ( Pkg1 , Pkg2 )
                    Dependency2 := Dependency2 . NextDependency [ pddRequires ]
            Dependency1 := Dependency1 . NextDependency [ pddRequires ]

    var
        i : Integer
        Pkg : TLazPackage
    if Tree <> nil then:
        Tree . FreeAndClear
    GetAllRequiredPackages ( nil , FirstDependency , PkgList )
    if PkgList = nil then:
        exit
    AddConnections ( FirstDependency )
    for i := 0 to PkgList . Count - 1 do:
        Pkg := TLazPackage ( PkgList [ i ] )
        AddConnections ( Pkg . FirstRequiredDependency )

end.
