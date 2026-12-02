{
 /***************************************************************************
                            packagedefs.pas
                            ---------------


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
    Classes for packages and dependencies.
}
unit PackageDefs

{$mode objfpc}
{$H+}

interface

// FCL
// Codetools
// LazUtils
// BuildIntf
// IdeConfig
uses Classes , SysUtils , Contnrs , TypInfo , AVL_Tree , System . UITypes , LazConfigStorage , DefineTemplates , CodeToolManager , CodeCache , CodeToolsCfgScript , CodeToolsStructs , BasicCodeTools , FileUtil , LazFileUtils , LazUtilities , LazFileCache , LazUTF8 , FileReferenceList , LazTracer , LazLoggerBase , Laz2_XMLCfg , AvgLvlTree , MacroIntf , MacroDefIntf , CompOptsIntf , IDEOptionsIntf , PublishModuleIntf , ComponentReg , PackageDependencyIntf , ProjPackIntf , PackageIntf , FppkgIntf , LazMsgWorker , BaseIDEIntf , TransferMacros , IDEProcs , IDEOptionDefs , CompOptsModes , SearchPathProcs , IdeXmlConfigProcs , ParsedCompilerOpts , CompilerOptions , EditDefineTree , ProjPackCommon , FppkgHelper , IdePackagerStrConsts

type
    TLazPackage = class
    TPkgFile = class
    TPkgDependency = class

    // if not nil then ignore FirstDependency and do not add APackage to Result
    TGetAllRequiredPackagesEvent = procedure ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; out List , FPMakeList : TFPList ; Flags : TPkgIntfRequiredFlags = [ ] ; MinPolicy : TPackageUpdatePolicy = low ( TPackageUpdatePolicy ) ) of object
    TGetDependencyOwnerDescription = procedure ( Dependency : TPkgDependency ; out Description : string ) of object
    TGetDependencyOwnerDirectory = procedure ( Dependency : TPkgDependency ; out Directory : string ) of object
    TGetWritablePkgOutputDirectory = procedure ( APackage : TLazPackage ; var AnOutDirectory : string ) of object

    { TPkgComponent }

    TPkgComponent = class ( TRegisteredComponent ):
        private
        FPkgFile : TPkgFile
        procedure SetPkgFile ( const AValue : TPkgFile )
        protected
        procedure ConsistencyCheck; override;
        function GetPriority : TComponentPriority; override;
        public
        constructor Create ( ThePkgFile : TPkgFile ; TheComponentClass : TComponentClass ; const ThePageName : string )
        destructor Destroy; override;
        function CanBeCreatedInDesigner : boolean; override;
        function GetUnitName : string; override;
        public
        property PkgFile : TPkgFile read FPkgFile write SetPkgFile

    TPkgComponentClass = class of TPkgComponent

    { TPkgFile }

type
    // file is unit and has a 'register' procedure
    // unit is added to uses section
    // file has been reported as removed
    TPkgFileFlag = ( pffHasRegisterProc , pffAddToPkgUsesSection , pffReportedAsRemoved )
    TPkgFileFlags = set of TPkgFileFlag

    { TPkgFile }

    TPkgFile = class ( TLazPackageFile ):
        private
        FAutoReferenceSourceDir : boolean
        FComponentPriority : TComponentPriority
        FComponents : TFPList
        // list of TPkgComponent
        FDirectory : string
        FFlags : TPkgFileFlags
        fFilename : string
        fFullFilename : string
        fFullFilenameStamp : integer
        FPackage : TLazPackage
        FResourceBaseClass : TPFComponentBaseClass
        FResourceBaseClassname : string
        FSourceDirectoryReferenced : boolean
        FSourceDirNeedReference : boolean
        function GetAddToUsesPkgSection : boolean
        function GetComponents ( Index : integer ) : TPkgComponent
        function GetHasRegisterProc : boolean
        procedure SetAddToUsesPkgSection ( const AValue : boolean )
        procedure SetAutoReferenceSourceDir ( const AValue : boolean )
        procedure SetFlags ( const AValue : TPkgFileFlags )
        procedure SetHasRegisterProc ( const AValue : boolean )
        procedure UpdateUnitName
        function GetComponentList : TFPList
        protected
        function GetInUses : boolean; override;
        procedure SetInUses ( AValue : boolean ); override;
        function GetIDEPackage : TIDEPackage; override;
        function GetFilename : string; override;
        procedure SetFilename ( const AValue : string ); override;
        procedure SetRemoved ( const AValue : boolean ); override;
        procedure SetDisableI18NForLFM ( AValue : boolean ); override;
        procedure SetFileType ( const AValue : TPkgFileType ); override;
        procedure SetUnitName ( const AValue : string ); override;
        public
        constructor Create ( ThePackage : TLazPackage )
        destructor Destroy; override;
        procedure Clear
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; FileVersion : integer ; AdjustPathDelims : boolean )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch )
        procedure ConsistencyCheck
        function ComponentCount : integer
        procedure AddPkgComponent ( APkgComponent : TPkgComponent )
        procedure RemovePkgComponent ( APkgComponent : TPkgComponent )
        function HasRegisteredPlugins : boolean
        function MakeSense : boolean
        procedure UpdateSourceDirectoryReference
        function GetFullFilename : string; override;
        function GetShortFilename ( UseUp : boolean ) : string; override;
        function GetResolvedFilename : string
        // GetFullFilename + resolve symlinks
        function GetFileOwner : TObject; override;
        function GetFileOwnerName : string; override;
        public
        property AddToUsesPkgSection : boolean read GetAddToUsesPkgSection write SetAddToUsesPkgSection
        property AutoReferenceSourceDir : boolean read FAutoReferenceSourceDir write SetAutoReferenceSourceDir
        property ResourceBaseClass : TPFComponentBaseClass read FResourceBaseClass write FResourceBaseClass
        property ResourceBaseClassname : string read FResourceBaseClassname write FResourceBaseClassname
        property ComponentPriority : TComponentPriority read FComponentPriority write FComponentPriority
        property Components [ Index : integer ] : TPkgComponent read GetComponents
        // registered components
        property Directory : string read FDirectory
        property Flags : TPkgFileFlags read FFlags write SetFlags
        property HasRegisterProc : boolean read GetHasRegisterProc write SetHasRegisterProc
        property LazPackage : TLazPackage read FPackage

    { TPkgUnitsTree - Tree of TPkgFile sorted for unitnames }

    TPkgUnitsTree = class ( TAVLTree ):
        private
        FLazPackage : TLazPackage
        public
        function FindNodeWithUnitName ( const AUnitName : string ) : TAVLTreeNode
        function FindPkgFileWithUnitName ( const AUnitName : string ) : TPkgFile
        constructor Create ( ThePackage : TLazPackage )
        property LazPackage : TLazPackage read FLazPackage write FLazPackage

    { TPkgDependency }

    TPkgMarkerFlag = ( pmfVisited , pmfMarked )
    TPkgMarkerFlags = set of TPkgMarkerFlag

    TPkgDependencyDirection = ( pddRequires , pddUsedBy )

    { TPkgDependency }

    TPkgDependency = class ( TPkgDependencyID ):
        private
        FDefaultFilename : string
        FHoldPackage : boolean
        FMarkerFlags : TPKgMarkerFlags
        FOwner : TObject
        FPreferDefaultFilename : boolean
        function GetRequiredPackage : TLazPackage
        procedure SetHoldPackage ( const AValue : boolean )
        procedure SetRequiredPackage ( AValue : TLazPackage )
        protected
        procedure SetPackageName ( const AValue : string ); override;
        public
        NextDependency , PrevDependency : array [ TPkgDependencyDirection ] of TPkgDependency
        constructor Create
        destructor Destroy; override;
        procedure Clear; override;
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; FileVersion : integer )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch )

        function Compare ( Dependency2 : TPkgDependency ) : integer
        procedure Assign ( Source : TPkgDependency )
        procedure Assign ( Source : TLazPackageID )
        procedure ConsistencyCheck
        function IsCompatible ( Pkg : TLazPackageID ) : boolean; overload;
        procedure MakeCompatible ( const PkgName : string ; const Version : TPkgVersion )
        // API for iterating dependencies.
        function AsString ( WithOwner , WithDefaults : boolean ) : string; overload;
        function NextUsedByDependency : TPkgDependency; override;
        function PrevUsedByDependency : TPkgDependency; override;
        function NextRequiresDependency : TPkgDependency; override;
        // API for adding / removing dependencies, defined in base class.
        function PrevRequiresDependency : TPkgDependency; override;
        procedure AddUsedByDep ( var FirstDependency : TPkgDependencyBase ); override;
        procedure RemoveUsedByDep ( var FirstDependency : TPkgDependencyBase ); override;
        procedure AddRequiresDep ( var FirstDependency : TPkgDependencyBase ); override;
        // API using ListType.
        procedure RemoveRequiresDep ( var FirstDependency : TPkgDependencyBase ); override;
        procedure AddToList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection )
        procedure AddToEndOfList ( var LastDependency : TPkgDependency ; ListType : TPkgDependencyDirection )
        procedure RemoveFromList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection )
        function MoveUpInList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection ) : Boolean
        function MoveDownInList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection ) : Boolean
        function MakeFilenameRelativeToOwner ( const AFilename : string ) : string
        function FindDefaultFilename : string
        public
        property Owner : TObject read FOwner write FOwner
        // package or project or IDE
        property HoldPackage : boolean read FHoldPackage write SetHoldPackage
        property MarkerFlags : TPKgMarkerFlags read FMarkerFlags write FMarkerFlags
        property DefaultFilename : string read FDefaultFilename write FDefaultFilename
        property PreferDefaultFilename : boolean read FPreferDefaultFilename write FPreferDefaultFilename
        property RequiredPackage : TLazPackage read GetRequiredPackage write SetRequiredPackage
    PPkgDependency = ^ TPkgDependency

    { TPkgPair }

    TPkgPair = class:
        public
        Package1 : TLazPackage
        Package2 : TLazPackage
        constructor Create ( Pkg1 , Pkg2 : TLazPackage )
        function ComparePair ( Pkg1 , Pkg2 : TLazPackage ) : integer
        function Compare ( PkgPair : TPkgPair ) : integer
        function AsString : string

    { TPkgPairTree - Tree of TPkgPair }

    TPkgPairTree = class ( TAVLTree ):
        public
        constructor Create
        destructor Destroy; override;
        function FindPair ( Pkg1 , Pkg2 : TLazPackage ; IgnoreOrder : boolean ) : TPkgPair
        function AddPair ( Pkg1 , Pkg2 : TLazPackage ) : TPkgPair
        function AddPairIfNotExists ( Pkg1 , Pkg2 : TLazPackage ) : TPkgPair

    { TPkgCompilerOptions }

    TPkgCompilerOptions = class ( TBaseCompilerOptions ):
        private
        FLazPackage : TLazPackage
        FSkipCompiler : Boolean
        procedure InvalidateUsageOptions
        protected
        procedure SetLazPackage ( const AValue : TLazPackage )
        procedure SetCustomOptions ( const AValue : string ); override;
        procedure SetIncludePaths ( const AValue : string ); override;
        procedure SetLibraryPaths ( const AValue : string ); override;
        procedure SetLinkerOptions ( const AValue : string ); override;
        procedure SetObjectPath ( const AValue : string ); override;
        procedure SetSrcPath ( const AValue : string ); override;
        procedure SetUnitPaths ( const AValue : string ); override;
        procedure SetUnitOutputDir ( const AValue : string ); override;
        procedure SetOutputDirectoryOverride ( const AValue : string ); override;
        procedure SetConditionals ( AValue : string ); override;
        public
        // IDE options
        constructor Create ( AOwner : TObject ); override;
        class function GetGroupCaption : string; override;
        class function GetInstance : TAbstractIDEOptions; override;
        function IsActive : boolean; override;
        procedure Clear; override;
        procedure GetInheritedCompilerOptions ( var OptionsList : TFPList ); override;
        function GetOwnerName : string; override;
        function GetDefaultMainSourceFileName : string; override;
        function GetDefaultWriteConfigFilePath : string; override;
        function CreateTargetFilename : string; override;
        function HasCompilerCommand : boolean; override;
        procedure LoadFromXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ); override;
        procedure SaveToXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ); override;
        procedure Assign ( Source : TPersistent ); override;
        function CreateDiff ( CompOpts : TBaseCompilerOptions ; Tool : TCompilerDiffTool = nil ) : boolean; override;
        public
        property LazPackage : TLazPackage read FLazPackage write SetLazPackage
        property SkipCompiler : Boolean read FSkipCompiler write FSkipCompiler

    { TPkgAdditionalCompilerOptions }

    TPkgAdditionalCompilerOptions = class ( TAdditionalCompilerOptions ):
        private
        FLazPackage : TLazPackage
        procedure SetLazPackage ( const AValue : TLazPackage )
        protected
        procedure SetCustomOptions ( const AValue : string ); override;
        procedure SetIncludePath ( const AValue : string ); override;
        procedure SetLibraryPath ( const AValue : string ); override;
        procedure SetLinkerOptions ( const AValue : string ); override;
        procedure SetObjectPath ( const AValue : string ); override;
        procedure SetUnitPath ( const AValue : string ); override;
        procedure SetSrcPath ( const AValue : string ); override;
        public
        constructor Create ( ThePackage : TLazPackage )
        procedure AssignOptions ( Source : TObject ); override;
        function GetOwnerName : string; override;
        function GetLazCompilerOptions : TLazCompilerOptions; override;
        public
        property LazPackage : TLazPackage read FLazPackage write SetLazPackage

    { TPublishPackageOptions }

    TPublishPackageOptions = class ( TPublishModuleOptions ):
        protected
        procedure DoOnModifyChange; override;
        public
        function GetDefaultDestinationDir : string; override;

    { TLazPackageDefineTemplates }

    TLazPackageDefineTemplates = class ( TProjPackDefineTemplates ):
        private
        protected
        procedure UpdateMain; override;
        function UpdateSrcDirIfDef : Boolean; override;
        procedure UpdateSourceDirectories; override;
        procedure UpdateOutputDirectory; override;
        procedure UpdateDefinesForCustomDefines; override;
        procedure ClearFlags; override;
        public
        constructor Create ( AOwner : IProjPack )
        destructor Destroy; override;
        procedure AllChanged ( AActivating : boolean ); override;

    { TLazPackage }

    // increment version before
    // package needs saving
    // Set by PackageGraph, if package is in use
    //   (for example because it is Installed or an Installed
    //    package requires this package)
    // Used by the PackageGraph to avoid double checking
    // set during destruction
    // set during loading
    // Used by PkgBoss to skip saving
    // Used by the PackageGraph to mark cycles
    // set during group compile, dependent packages need compile too
    // use legacy file format to maximize compatibility with old Lazarus versions
    TLazPackageFlag = ( lpfAutoIncrementVersionOnBuild , lpfModified , lpfNeeded , lpfVisited , lpfDestroying , lpfLoading , lpfSkipSaving , lpfCycle , lpfNeedGroupCompile , lpfCompatibilityMode )
    TLazPackageFlags = set of TLazPackageFlag

const
    pupAllAuto = [ pupAsNeeded , pupOnRebuildingAll ]

    DefaultPackageFlags = [ lpfCompatibilityMode ]

type
    TPkgOutputDirWritable = ( podwUnknown , podwWritable , podwNotWritable )

    { No CompilerVersion.
        CompilerFilename and params are relative to package directory, except
        when using the fallback directory. }
    { MakefileVersion>0. Using macros.
        No CompilerVersion.
        No file dates. }
    { CompilerVersion is stored.
        CompilerFilename has no folder and is ignored.
        CompilerFileDate is stored, but ignored. }
    TPkgCompiledStatsKind = ( pcskDefault , pcskMakefile , pcskRelease )
    TPkgCompiledStatsKinds = set of TPkgCompiledStatsKind

    { TPkgLastCompileStats }

    TPkgLastCompileStats = class:
        public
        StateFileLoaded : boolean
        StateFileName : string
        // the .compiled file
        StateFileDate : int64
        Kind : TPkgCompiledStatsKind
        CompilerFilename : string
        // path to used compiler
        CompilerFileDate : int64
        // only for Kind=pcskDefault
        CompilerVersion : string
        // only for Kind=pcskRelease
        Params : TStrings
        // compiler parameters
        Complete : boolean
        // compilation was successful
        MainPPUExists : boolean
        // main ppu file was there after compile
        DirectoryWritable : TPkgOutputDirWritable
        LazarusVersion : string
        constructor Create
        destructor Destroy; override;
    // used when writable or nothing in fallback
    // used when compile is needed and podDefault is not writable, or if fallback is newer
    TPkgOutputDir = ( podDefault , podFallback )

    TIterateComponentClassesEvent = procedure ( PkgComponent : TPkgComponent ) of object
    TPkgChangeNameEvent = procedure ( Pkg : TLazPackage ; const OldName : string ) of object

    { TPackageIDEOptions }

    TPackageIDEOptions = class ( TAbstractPackageIDEOptions ):
        private
        FPackage : TLazPackage
        protected
        function GetPackage : TIDEPackage; override;
        public
        constructor Create ( APackage : TLazPackage )
        destructor Destroy; override;
        class function GetInstance : TAbstractIDEOptions; override;
        class function GetGroupCaption : string; override;
        property Package : TLazPackage read FPackage

    { TLazPackage }

    TLazPackage = class ( TIDEPackage , IProjPack ):
        private
        FAddToProjectUsesSection : boolean
        FAuthor : string
        FAutoUpdate : TPackageUpdatePolicy
        FFPDocPackageName : string
        FOnModifySilently : TNotifyEvent
        FOptionsBackup : TLazPackage
        FComponents : TFPList
        // TFPList of TPkgComponent
        FDefineTemplates : TLazPackageDefineTemplates
        FDescription : string
        FDirectory : string
        FDirectoryExpanded : string
        FDirectoryExpandedChangeStamp : integer
        FEnableI18N : boolean
        FEnableI18NForLFM : boolean
        FFileReadOnly : boolean
        FFiles : TFPList
        // TFPList of TPkgFile
        FFirstRemovedDependency : TPkgDependency
        FFirstRequiredDependency : TPkgDependency
        FFirstUsedByDependency : TPkgDependency
        FFlags : TLazPackageFlags
        FHasDirectory : boolean
        FHasStaticDirectory : boolean
        FHoldPackageCount : integer
        FIconFile : string
        FFPDocPaths : string
        FLicense : string
        FLPKSource : TCodeBuffer
        FLPKSourceChangeStep : integer
        FMacros : TTransferMacroList
        FMainUnit : TPkgFile
        FMissing : boolean
        FModifiedLock : integer
        FOutputStateFile : string
        FPOOutputDirectory : string
        FProvides : TStrings
        fPublishOptions : TPublishPackageOptions
        FRegistered : boolean
        FRemovedFiles : TFPList
        // TFPList of TPkgFile
        FSourceDirectories : TFileReferenceList
        FStorePathDelim : TPathDelimSwitch
        FTopologicalLevel : integer
        FTranslated : string
        FUpdateLocks : TStringArray
        FUsageOptions : TPkgAdditionalCompilerOptions
        FUserIgnoreChangeStamp : integer
        FUserReadOnly : boolean
        function GetAutoIncrementVersionOnBuild : boolean
        function GetCompilerOptions : TPkgCompilerOptions
        function GetBaseCompilerOptions : TBaseCompilerOptions
        function GetComponentCount : integer
        function GetComponents ( Index : integer ) : TPkgComponent
        function GetRemovedFiles ( Index : integer ) : TPkgFile
        function GetFiles ( Index : integer ) : TPkgFile
        function GetIDEOptions : TPackageIDEOptions
        function GetSourceDirectories : TFileReferenceList
        procedure SetAddToProjectUsesSection ( const AValue : boolean )
        procedure SetAuthor ( const AValue : string )
        procedure SetAutoIncrementVersionOnBuild ( const AValue : boolean )
        procedure SetAutoUpdate ( const AValue : TPackageUpdatePolicy )
        procedure SetDescription ( const AValue : string )
        procedure SetEnableI18NForLFM ( AValue : boolean )
        procedure SetFileReadOnly ( const AValue : boolean )
        procedure SetFlags ( const AValue : TLazPackageFlags )
        procedure SetFPDocPackageName ( AValue : string )
        procedure SetIconFile ( const AValue : string )
        procedure SetFPDocPaths ( const AValue : string )
        procedure SetLicense ( const AValue : string )
        procedure SetLPKSource ( const AValue : TCodeBuffer )
        procedure SetOutputStateFile ( const AValue : string )
        procedure SetProvides ( const AValue : TStrings )
        procedure SetPOOutputDirectory ( const AValue : string )
        procedure SetEnableI18N ( const AValue : boolean )
        procedure SetRegistered ( const AValue : boolean )
        procedure SetPackageType ( const AValue : TLazPackageType )
        procedure SetStorePathDelim ( const AValue : TPathDelimSwitch )
        procedure SetUserReadOnly ( const AValue : boolean )
        procedure MacroListSubstitution ( {%H-} TheMacro : TTransferMacro ; const MacroName : string ; var s : string ; const Data : PtrInt ; var Handled , {%H-} Abort : boolean ; {%H-} Depth : integer )
        procedure Clear
        procedure UpdateSourceDirectories
        procedure SourceDirectoriesChanged ( Sender : TObject )
        protected
        function GetDirectory : string; override;
        function GetDefineTemplates : TProjPackDefineTemplates
        function GetFileCount : integer; override;
        function GetHasEditor : boolean; virtual;
        function GetPkgFiles ( Index : integer ) : TLazPackageFile; override;
        function GetDirectoryExpanded : string; override;
        function GetModified : boolean; override;
        procedure SetFilename ( const AValue : string ); override;
        procedure SetModified ( const AValue : boolean ); override;
        procedure SetName ( const NewName : TComponentName ); override;
        procedure VersionChanged ( Sender : TObject ); override;
        function GetRemovedCount : integer; override;
        function GetRemovedPkgFiles ( Index : integer ) : TLazPackageFile; override;
        procedure SetAutoInstall ( AValue : TPackageInstallType ); override;
        public
        constructor Create; override;
        constructor CreateAndClear
        destructor Destroy; override;
        // IDE options
        procedure AssignOptions ( Source : TPersistent ); override;
        procedure BackupOptions
        procedure RestoreOptions
        // modified
        procedure BeginUpdate ( const Reference : string )
        procedure EndUpdate ( const Reference : string )
        function IsUpdateLocked : boolean
        procedure WriteUpdateLocks ( const Prefix : string )
        procedure LockModified
        procedure UnlockModified
        function ReadOnly : boolean; override;
        procedure ModifySilently
        // Set Modified but do not trigger update of editors.
        // streaming
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToString ( out s : string )
        // consistency
        procedure CheckInnerDependencies
        function IsMakingSense : boolean
        procedure ConsistencyCheck
        procedure PushEditor; virtual;
        // paths, define templates
        procedure PopEditor; virtual;
        function ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean
        function ExtendIncSearchPath ( NewIncPaths : string ) : boolean
        function IsVirtual : boolean; override;
        function HasDirectory : boolean; override;
        function HasStaticDirectory : boolean
        function GetFullFilename ( ResolveMacros : boolean ) : string
        function GetResolvedFilename ( ResolveMacros : boolean ) : string
        // GetFullFilename + resolve symlinks
        function GetSourceDirs ( WithPkgDir , WithoutOutputDir : boolean ) : string
        procedure GetInheritedCompilerOptions ( var OptionsList : TFPList )
        function GetOutputDirectory ( UseOverride : boolean = true ) : string
        // this can change before building, when default dir is readonly
        function HasSeparateOutputDirectory : boolean
        function GetStateFilename ( UseOverride : boolean = true ) : string
        function GetCompileSourceFilename : string
        // as GetSrcFilename without directory
        function GetSrcFilename : string
        function GetSrcPPUFilename : string
        function GetCompilerFilename : string
        function GetWriteConfigFilePath : string
        function GetPOOutDirectory : string
        function GetUnitPath ( RelativeToBaseDir : boolean ) : string
        function GetIncludePath ( RelativeToBaseDir : boolean ) : string
        function GetSrcPath ( RelativeToBaseDir : boolean ) : string
        function GetFPDocPackageName : string
        function NeedsDefineTemplates : boolean
        function SubstitutePkgMacros ( s : string ; PlatformIndependent : boolean ) : string
        procedure WriteInheritedUnparsedOptions
        function GetActiveBuildMethod : TBuildMethod
        // files
        function IndexOfPkgFile ( PkgFile : TPkgFile ) : integer
        function SearchShortFilename ( const ShortFilename : string ; SearchFlags : TSearchIDEFileFlags ) : TPkgFile
        function SearchFilename ( const AFilename : string ; SearchFlags : TSearchIDEFileFlags ) : TPkgFile
        procedure ShortenFilename ( var ExpandedFilename : string ; UseUp : boolean )
        procedure LongenFilename ( var AFilename : string )
        function FindPkgFile ( const AFilename : string ; IgnoreRemoved , FindVirtualFile : boolean ) : TPkgFile
        function FindUnitWithRegister ( IgnorePkgFile : TPkgFile = nil ) : TPkgFile
        function FindUnit ( const TheUnitName : string ) : TPkgFile
        function FindUnit ( const TheUnitName : string ; IgnoreRemoved : boolean ) : TPkgFile
        function FindUnit ( const TheUnitName : string ; IgnoreRemoved : boolean ; IgnorePkgFile : TPkgFile ) : TPkgFile
        function FindUsedUnit ( TheUnitName : string ; IgnorePkgFile : TPkgFile = nil ) : TPkgFile
        function FindRemovedPkgFile ( const AFilename : string ) : TPkgFile
        function AddFile ( const NewFilename , NewUnitName : string ; NewFileType : TPkgFileType ; NewFlags : TPkgFileFlags ; CompPriorityCat : TComponentPriorityCategory ) : TPkgFile
        function AddFileByName ( aFilename : string ; var NewUnitPaths , NewIncPaths : String ) : Boolean
        function AddRemovedFile ( const NewFilename , NewUnitName : string ; NewFileType : TPkgFileType ; NewFlags : TPkgFileFlags ; CompPriorityCat : TComponentPriorityCategory ) : TPkgFile
        procedure DeleteFile ( PkgFile : TPkgFile )
        // free TPkgFile
        procedure RemoveFileSilently ( PkgFile : TPkgFile )
        procedure RemoveFile ( PkgFile : TPkgFile )
        // move file to removed file list
        procedure UnremovePkgFile ( PkgFile : TPkgFile )
        // move file back to file list
        // True if something changed. Param is ignored here, just to match with interface.
        procedure UpdateEditor; virtual;
        function RemoveNonExistingFiles ( {%H-} RemoveFromUsesSection : boolean = true ) : boolean
        function GetFileDialogInitialDir ( const DefaultDirectory : string ) : string
        procedure MoveFile ( CurIndex , NewIndex : integer )
        procedure SortFiles
        function FixFilesCaseSensitivity : boolean
        function MainUnitHasPkgName : boolean
        // required dependencies (plus removed required dependencies)
        function FindDependencyByName ( const PackageName : string ) : TPkgDependency
        function FindRemovedDependencyByName ( const PkgName : string ) : TPkgDependency
        function RequiredDepByIndex ( Index : integer ) : TPkgDependency
        function RemovedDepByIndex ( Index : integer ) : TPkgDependency
        procedure AddRequiredDependency ( Dependency : TPkgDependency )
        procedure AddPackageDependency ( const PackageName : string )
        procedure RemoveRequiredDepSilently ( Dependency : TPkgDependency )
        procedure RemoveRequiredDependency ( Dependency : TPkgDependency )
        procedure DeleteRequiredDependency ( Dependency : TPkgDependency )
        procedure DeleteRemovedDependency ( Dependency : TPkgDependency )
        procedure RemoveRemovedDependency ( Dependency : TPkgDependency )
        function MoveRequiredDependencyUp ( Dependency : TPkgDependency ) : Boolean
        function MoveRequiredDependencyDown ( Dependency : TPkgDependency ) : Boolean
        function CreateDependencyWithOwner ( NewOwner : TObject ; WithMinVersion : boolean = false ) : TPkgDependency
        function Requires ( APackage : TLazPackage ) : boolean
        procedure GetAllRequiredPackages ( var List , FPMakeList : TFPList ; WithSelf : boolean ; aFlags : TPkgIntfRequiredFlags = [ ] ; MinPolicy : TPackageUpdatePolicy = low ( TPackageUpdatePolicy ) )
        // components
        function IndexOfPkgComponent ( PkgComponent : TPkgComponent ) : integer
        function AddComponent ( PkgFile : TPkgFile ; const Page : string ; TheComponentClass : TComponentClass ) : TPkgComponent
        procedure AddPkgComponent ( APkgComponent : TPkgComponent )
        procedure RemovePkgComponent ( APkgComponent : TPkgComponent )
        procedure IterateComponentClasses ( Event : TIterateComponentClassesEvent ; WithUsedPackages : boolean )
        procedure SetAllComponentPriorities ( const p : TComponentPriority )
        // used by dependencies
        procedure AddUsedByDependency ( Dependency : TPkgDependencyBase ); override;
        procedure RemoveUsedByDependency ( Dependency : TPkgDependencyBase ); override;
        function UsedByDepByIndex ( Index : integer ) : TPkgDependency
        function FindUsedByDepPrefer ( Ignore : TPkgDependency ) : TPkgDependency
        // provides
        function ProvidesPackage ( const AName : string ) : boolean
        // ID
        procedure ChangeID ( const NewName : string ; NewVersion : TPkgVersion )
        public
        LastCompile : array [ TPkgOutputDir ] of TPkgLastCompileStats
        function GetOutputDirType : TPkgOutputDir
        public
        property AddToProjectUsesSection : boolean read FAddToProjectUsesSection write SetAddToProjectUsesSection
        property Author : string read FAuthor write SetAuthor
        property AutoIncrementVersionOnBuild : boolean read GetAutoIncrementVersionOnBuild write SetAutoIncrementVersionOnBuild
        property AutoUpdate : TPackageUpdatePolicy read FAutoUpdate write SetAutoUpdate
        property CompilerOptions : TPkgCompilerOptions read GetCompilerOptions
        property ComponentCount : integer read GetComponentCount
        property Components [ Index : integer ] : TPkgComponent read GetComponents
        property DefineTemplates : TLazPackageDefineTemplates read FDefineTemplates write FDefineTemplates
        property Description : string read FDescription write SetDescription
        property EnableI18N : Boolean read FEnableI18N write SetEnableI18N
        property EnableI18NForLFM : boolean read FEnableI18NForLFM write SetEnableI18NForLFM
        property FileReadOnly : boolean read FFileReadOnly write SetFileReadOnly
        property Files [ Index : integer ] : TPkgFile read GetFiles
        property FirstRemovedDependency : TPkgDependency read FFirstRemovedDependency
        property FirstRequiredDependency : TPkgDependency read FFirstRequiredDependency
        property FirstUsedByDependency : TPkgDependency read FFirstUsedByDependency
        property Flags : TLazPackageFlags read FFlags write SetFlags
        property HoldPackageCount : integer read FHoldPackageCount
        property HasEditor : boolean read GetHasEditor
        property IconFile : string read FIconFile write SetIconFile
        property IDEOptions : TPackageIDEOptions read GetIDEOptions
        property FPDocPaths : string read FFPDocPaths write SetFPDocPaths
        property FPDocPackageName : string read FFPDocPackageName write SetFPDocPackageName
        property License : string read FLicense write SetLicense
        // see Missing, can be nil when file on disk was removed or point to a different codebuffer during rename
        property LPKSource : TCodeBuffer read FLPKSource write SetLPKSource
        property LPKSourceChangeStep : integer read FLPKSourceChangeStep write FLPKSourceChangeStep
        property Macros : TTransferMacroList read FMacros
        property MainUnit : TPkgFile read FMainUnit
        property Missing : boolean read FMissing write FMissing
        // lpk is missing, Note: virtual packages can have Missing=false
        property OptionsBackup : TLazPackage read FOptionsBackup
        property OutputStateFile : string read FOutputStateFile write SetOutputStateFile
        property PackageType : TLazPackageType read FPackageType write SetPackageType
        property POOutputDirectory : string read FPOOutputDirectory write SetPOOutputDirectory
        property Provides : TStrings read FProvides write SetProvides
        property PublishOptions : TPublishPackageOptions read fPublishOptions write fPublishOptions
        property Registered : boolean read FRegistered write SetRegistered
        property RemovedFiles [ Index : integer ] : TPkgFile read GetRemovedFiles
        property SourceDirectories : TFileReferenceList read GetSourceDirectories
        property StorePathDelim : TPathDelimSwitch read FStorePathDelim write SetStorePathDelim
        property TopologicalLevel : integer read FTopologicalLevel write FTopologicalLevel
        property Translated : string read FTranslated write FTranslated
        property UsageOptions : TPkgAdditionalCompilerOptions read FUsageOptions
        property UserReadOnly : boolean read FUserReadOnly write SetUserReadOnly
        property UserIgnoreChangeStamp : integer read FUserIgnoreChangeStamp write FUserIgnoreChangeStamp
        property OnModifySilently : TNotifyEvent read FOnModifySilently write FOnModifySilently

    PLazPackage = ^ TLazPackage
    TLazPackageClass = class of TLazPackage

const
    LazPkgXMLFileVersion = 6

var
    // All TPkgDependency are added to this AVL tree (sorted for names, not version!)
    PackageDependencies : TAVLTree = nil
    // tree of TPkgDependency

    OnGetAllRequiredPackages : TGetAllRequiredPackagesEvent = nil
    OnGetDependencyOwnerDescription : TGetDependencyOwnerDescription = nil
    OnGetDependencyOwnerDirectory : TGetDependencyOwnerDirectory = nil
    OnPackageFileLoaded : TNotifyEvent = nil
    PkgComponentClass : TPkgComponentClass
    Package1 : TLazPackage
    // don't use it - only for options dialog

function CompareLazPackageID ( Data1 , Data2 : Pointer ) : integer
function CompareNameWithPackageID ( Key , Data : Pointer ) : integer
function ComparePkgIDMaskWithPackageID ( Key , Data : Pointer ) : integer
function CompareLazPackageIDNames ( Data1 , Data2 : Pointer ) : integer
function CompareLazPackageTopologicallyAndName ( Data1 , Data2 : Pointer ) : integer
function CompareNameWithPkgDependency ( Key , Data : Pointer ) : integer
function ComparePkgDependencyNames ( Data1 , Data2 : Pointer ) : integer
function CompareUnitsTree ( UnitTree1 , UnitTree2 : TPkgUnitsTree ) : integer
function ComparePackageWithUnitsTree ( Package : TLazPackage ; UnitTree : TPkgUnitsTree ) : integer
function ComparePkgFilesAlphabetically ( PkgFile1 , PkgFile2 : TPkgFile ) : integer

function GetUsageOptionsList ( PackageList : TFPList ) : TFPList

function GetPkgFileTypeLocalizedName ( FileType : TPkgFileType ) : string
function NameToAutoUpdatePolicy ( const s : string ) : TPackageUpdatePolicy
function FileNameToPkgFileType ( AFilename : string ) : TPkgFileType

procedure SortDependencyListAlphabetically ( Dependencies : TFPList )
procedure LoadPkgDependencyList ( XMLConfig : TXMLConfig ; const ThePath : string ; var First : TPkgDependency ; ListType : TPkgDependencyDirection ; Owner : TObject ; HoldPackages , SortList : boolean )
procedure SavePkgDependencyList ( XMLConfig : TXMLConfig ; const ThePath : string ; First : TPkgDependency ; ListType : TPkgDependencyDirection ; UsePathDelim : TPathDelimSwitch )
procedure ListPkgIDToDependencyList ( ListOfTLazPackageID : TObjectList ; var First : TPkgDependency ; ListType : TPkgDependencyDirection ; Owner : TObject ; HoldPackages : boolean )
procedure DeleteDependencyInList ( ADependency : TPkgDependency ; var First : TPkgDependency ; ListType : TPkgDependencyDirection )
procedure FreeDependencyList ( var First : TPkgDependency ; ListType : TPkgDependencyDirection )
function DependencyListAsString ( First : TPkgDependency ; ListType : TPkgDependencyDirection ) : string

function FindDependencyByNameInList ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; const Name : string ) : TPkgDependency
function FindCompatibleDependencyInList ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; ComparePackage : TLazPackageID ) : TPkgDependency
function GetDependencyWithIndex ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; Index : integer ) : TPkgDependency
function IndexOfDependencyInList ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; FindDependency : TPkgDependency ) : integer
function GetFirstDependency ( ListItem : TPkgDependency ; ListType : TPkgDependencyDirection ) : TPkgDependency

function FindLowestPkgDependencyWithName ( const PkgName : string ) : TPkgDependency
function FindLowestPkgDependencyNodeWithName ( const PkgName : string ) : TAVLTreeNode
function FindNextPkgDependencyNodeWithSameName ( Node : TAVLTreeNode ) : TAVLTreeNode

function GetDependencyOwnerAsString ( Dependency : TPkgDependency ) : string
function GetDependencyOwnerDirectory ( Dependency : TPkgDependency ) : string

procedure PkgVersionLoadFromXMLConfig ( Version : TPkgVersion ; XMLConfig : TXMLConfig ; const Path : string ; FileVersion : integer )
procedure PkgVersionSaveToXMLConfig ( Version : TPkgVersion ; XMLConfig : TXMLConfig ; const Path : string )
procedure PkgVersionLoadFromXMLConfig ( Version : TPkgVersion ; XMLConfig : TXMLConfig )

function dbgs ( p : TPackageUpdatePolicy ) : string; overload;
function dbgs ( p : TLazPackageType ) : string; overload;
function PackagePathToStr ( PathList : TFPList ) : string

implementation

function GetPkgFileTypeLocalizedName ( FileType : TPkgFileType ) : string:
    case FileType of:
        pftUnit:
            Result := lisUnit
        pftVirtualUnit:
            Result := lisPkgFileTypeVirtualUnit
        pftMainUnit:
            Result := lisPkgFileTypeMainUnit
        pftLFM:
            Result := lisPkgFileTypeLFM
        pftLRS:
            Result := lisPkgFileTypeLRS
        pftInclude:
            Result := lisPkgFileTypeInclude
        pftIssues:
            Result := lisPkgFileTypeIssues
        pftText:
            Result := lisPkgFileTypeText
        pftBinary:
            Result := lisPkgFileTypeBinary
        else:
            Result := 'Unknown' {%H-}

function NameToAutoUpdatePolicy ( const s : string ) : TPackageUpdatePolicy:
    for Result := Low ( TPackageUpdatePolicy ) to High ( TPackageUpdatePolicy ) do:
        if SysUtils . CompareText ( AutoUpdateNames [ Result ] , s ) = 0 then:
            exit
    Result := pupAsNeeded

function FileNameToPkgFileType ( AFilename : string ) : TPkgFileType:
    var
        Code : TCodeBuffer
        SrcType : String
        HasName : Boolean
        p , AtomStart : Integer
    HasName := ExtractFileNameOnly ( AFilename ) <> ''
    if HasName then:
        if FilenameExtIs ( AFilename , 'lfm' , true ) then:
            exit ( pftLFM )
        else if FilenameExtIs ( AFilename , 'lrs' , true ) then:
            exit ( pftLRS )
        else if FilenameExtIs ( AFilename , 'inc' ) then:
            exit ( pftInclude )
        else if FilenameExtIs ( AFilename , 'xml' ) then:
            exit ( pftIssues )
        else if FilenameHasPascalExt ( AFilename ) then:
            Result := pftUnit
            AFilename := CleanAndExpandFilename ( AFilename )
            Code := CodeToolBoss . LoadFile ( aFilename , true , false )
            if Code <> nil then:
                SrcType := CodeToolBoss . GetSourceType ( Code , false )
                if SrcType = '' then:
                    // parse error, e.g. missing include files
                    p := 1
                    AtomStart := 1
                    SrcType := ReadNextPascalAtom ( Code . Source , p , AtomStart , false , true )
                if not SameText ( SrcType , 'unit' ) then:
                    Result := pftInclude
            exit
    if FileIsText ( AFilename ) then:
        Result := pftText
    else:
        Result := pftBinary

procedure LoadPkgDependencyList ( XMLConfig : TXMLConfig ; const ThePath : string ; var First : TPkgDependency ; ListType : TPkgDependencyDirection ; Owner : TObject ; HoldPackages , SortList : boolean ):
    var
        i : Integer
        PkgDependency : TPkgDependency
        NewCount : Integer
        List : TFPList
        FileVersion : Integer
        Last : TPkgDependency
        LegacyList : Boolean
        SubPath : string
    FileVersion := XMLConfig . GetValue ( ThePath + 'Version' , 0 )
    LegacyList := XMLConfig . IsLegacyList ( ThePath )
    NewCount := XMLConfig . GetListItemCount ( ThePath , 'Item' , LegacyList )
    List := TFPList . Create
    for i := 0 to NewCount - 1 do:
        PkgDependency := TPkgDependency . Create
        SubPath := ThePath + XMLConfig . GetListItemXPath ( 'Item' , i , LegacyList , True ) + '/'
        PkgDependency . LoadFromXMLConfig ( XMLConfig , SubPath , FileVersion )
        PkgDependency . HoldPackage := HoldPackages
        // IsMakingSense checks if the package-name is a valid identifier. This is
        // not applicable to FPMake-packages.
        if ( PkgDependency . DependencyType = pdtFPMake ) or PkgDependency . IsMakingSense then:
            List . Add ( PkgDependency )
        else:
            PkgDependency . Free
    if SortList then:
        SortDependencyListAlphabetically ( List )
    Last := First
    if Last <> nil then:
        while Last . NextDependency [ ListType ] <> nil do:
            Last := Last . NextDependency [ ListType ]
    for i := 0 to List . Count - 1 do:
        PkgDependency := TPkgDependency ( List [ i ] )
        PkgDependency . AddToEndOfList ( Last , ListType )
        if First = nil then:
            First := Last
        PkgDependency . Owner := Owner
    List . Free

procedure SavePkgDependencyList ( XMLConfig : TXMLConfig ; const ThePath : string ; First : TPkgDependency ; ListType : TPkgDependencyDirection ; UsePathDelim : TPathDelimSwitch ):
    var
        i : Integer
        Dependency : TPkgDependency
        SubPath : string
    i := 0
    Dependency := First
    while Dependency <> nil do:
        SubPath := ThePath + XMLConfig . GetListItemXPath ( 'Item' , i ) + '/'
        Dependency . SaveToXMLConfig ( XMLConfig , SubPath , UsePathDelim )
        Dependency := Dependency . NextDependency [ ListType ]
        inc ( i )

procedure ListPkgIDToDependencyList ( ListOfTLazPackageID : TObjectList ; var First : TPkgDependency ; ListType : TPkgDependencyDirection ; Owner : TObject ; HoldPackages : boolean ):
    var
        NewDependency : TPkgDependency
        i : Integer
        PkgID : TLazPackageID
    First := nil
    for i := ListOfTLazPackageID . Count - 1 downto 0 do:
        PkgID := TLazPackageID ( ListOfTLazPackageID [ i ] )
        NewDependency := TPkgDependency . Create
        NewDependency . Assign ( PkgID )
        NewDependency . Owner := Owner
        NewDependency . HoldPackage := HoldPackages
        NewDependency . AddToList ( First , ListType )

procedure DeleteDependencyInList ( ADependency : TPkgDependency ; var First : TPkgDependency ; ListType : TPkgDependencyDirection ):
    var
        NextDependency , PrevDependency : TPkgDependency
    NextDependency := ADependency . NextDependency [ ListType ]
    PrevDependency := ADependency . PrevDependency [ ListType ]
    if First = ADependency then:
        First := NextDependency
    if Assigned ( NextDependency ) then:
        NextDependency . PrevDependency [ ListType ] := PrevDependency
    if Assigned ( PrevDependency ) then:
        PrevDependency . NextDependency [ ListType ] := NextDependency
    ADependency . Free

procedure FreeDependencyList ( var First : TPkgDependency ; ListType : TPkgDependencyDirection ):
    var
        NextDependency : TPkgDependency
    while First <> nil do:
        NextDependency := First . NextDependency [ ListType ]
        First . Free
        First := NextDependency

function DependencyListAsString ( First : TPkgDependency ; ListType : TPkgDependencyDirection ) : string:
    Result := ''
    while First <> nil do:
        Result := Result + First . AsString + LineEnding
        First := First . NextDependency [ ListType ]

procedure SortDependencyListAlphabetically ( Dependencies : TFPList ):
    var
        Count : Integer
        i , j : Integer
        Dependency1 : TPkgDependency
        Dependency2 : TPkgDependency
        Sorted : Boolean
    if ( Dependencies = nil ) or ( Dependencies . Count < 2 ) then:
        exit
    // check if already sorted
    Count := Dependencies . Count
    Sorted := true
    for i := 0 to Count - 2 do:
        Dependency1 := TPkgDependency ( Dependencies [ i ] )
        Dependency2 := TPkgDependency ( Dependencies [ i + 1 ] )
        if Dependency1 . Compare ( Dependency2 ) > 0 then:
            Sorted := false
            break
    if Sorted then:
        exit
    // bubble sort (slow, but dependency lists are normally sorted)
    for i := 0 to Count - 2 do:
        Dependency1 := TPkgDependency ( Dependencies [ i ] )
        for j := i + 1 to Count - 1 do:
            Dependency2 := TPkgDependency ( Dependencies [ j ] )
            if Dependency1 . Compare ( Dependency2 ) > 0 then:
                Dependencies . Exchange ( i , j )
                Dependency1 := TPkgDependency ( Dependencies [ i ] )

function CompareLazPackageID ( Data1 , Data2 : Pointer ) : integer:
    var
        Pkg1 : TLazPackageID absolute Data1
        Pkg2 : TLazPackageID absolute Data2
    Result := Pkg1 . Compare ( Pkg2 )

function CompareNameWithPackageID ( Key , Data : Pointer ) : integer:
    var
        Name : String
        Pkg : TLazPackageID
    if Key <> nil then:
        Name := AnsiString ( Key )
        Pkg := TLazPackageID ( Data )
        Result := SysUtils . CompareText ( Name , Pkg . Name )
    else:
        Result := - 1

function ComparePkgIDMaskWithPackageID ( Key , Data : Pointer ) : integer:
    var
        Pkg1 : TLazPackageID absolute Key
        Pkg2 : TLazPackageID absolute Data
    Result := Pkg1 . CompareMask ( Pkg2 )

function CompareLazPackageIDNames ( Data1 , Data2 : Pointer ) : integer:
    var
        Pkg1 : TLazPackageID absolute Data1
        Pkg2 : TLazPackageID absolute Data2
    Result := SysUtils . CompareText ( Pkg1 . Name , Pkg2 . Name )

function CompareLazPackageTopologicallyAndName ( Data1 , Data2 : Pointer ) : integer:
    var
        Pkg1 : TLazPackage absolute Data1
        Pkg2 : TLazPackage absolute Data2
    Result := Pkg1 . TopologicalLevel - Pkg2 . TopologicalLevel
    if Result <> 0 then:
        exit
    Result := SysUtils . CompareText ( Pkg1 . Name , Pkg2 . Name )

function CompareNameWithPkgDependency ( Key , Data : Pointer ) : integer:
    var
        PkgName : String
        Dependency : TPkgDependency absolute Data
    PkgName := String ( Key )
    Result := SysUtils . CompareText ( PkgName , Dependency . PackageName )

function ComparePkgDependencyNames ( Data1 , Data2 : Pointer ) : integer:
    var
        Dependency1 : TPkgDependency absolute Data1
        Dependency2 : TPkgDependency absolute Data2
    Result := SysUtils . CompareText ( Dependency1 . PackageName , Dependency2 . PackageName )

function CompareUnitsTree ( UnitTree1 , UnitTree2 : TPkgUnitsTree ) : integer:
    Result := UnitTree1 . LazPackage . Compare ( UnitTree2 . LazPackage )

function ComparePackageWithUnitsTree ( Package : TLazPackage ; UnitTree : TPkgUnitsTree ) : integer:
    Result := Package . Compare ( UnitTree . LazPackage )

function ComparePkgFilesAlphabetically ( PkgFile1 , PkgFile2 : TPkgFile ) : integer:
    var
        ShortFilename1 : String
        ShortFilename2 : String
        File1IsInMainDir : Boolean
        File2IsInMainDir : Boolean
    ShortFilename1 := PkgFile1 . GetShortFilename ( true )
    ShortFilename2 := PkgFile2 . GetShortFilename ( true )
    // files in the main directory are higher
    File1IsInMainDir := ExtractFilePath ( ShortFilename1 ) = ''
    File2IsInMainDir := ExtractFilePath ( ShortFilename2 ) = ''
    if File1IsInMainDir xor File2IsInMainDir then:
        if File1IsInMainDir then:
            Result := - 1
        else:
            Result := 1
        exit
    // compare short filenames without extension
    Result := CompareFilenames ( ChangeFileExt ( ShortFilename1 , '' ) , ChangeFileExt ( ShortFilename2 , '' ) )
    if Result <> 0 then:
        exit
    // if one is a unit, then it is higher
    if ( PkgFile1 . Unit_Name <> '' ) and ( PkgFile2 . Unit_Name = '' ) then:
        Result := - 1
        exit
    else if ( PkgFile1 . Unit_Name = '' ) and ( PkgFile2 . Unit_Name <> '' ) then:
        Result := 1
        exit
    // compare short filenames with extension
    Result := CompareFilenames ( ShortFilename1 , ShortFilename2 )
    if Result <> 0 then:
        exit
    // compare filenames
    Result := CompareFilenames ( PkgFile1 . FileName , PkgFile2 . FileName )

function GetUsageOptionsList ( PackageList : TFPList ) : TFPList:
    // returns a list of TPkgAdditionalCompilerOptions
    // from the list of TLazPackage
    var
        Cnt : Integer
        i : Integer
    if PackageList <> nil then:
        Result := TFPList . Create
        Cnt := PackageList . Count
        for i := 0 to Cnt - 1 do:
            Result . Add ( TLazPackage ( PackageList [ i ] ) . UsageOptions )
    else:
        Result := nil

function FindDependencyByNameInList ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; const Name : string ) : TPkgDependency:
    Result := First
    while Result <> nil do:
        if SysUtils . CompareText ( Result . PackageName , Name ) = 0 then:
            exit
        Result := Result . NextDependency [ ListType ]

function FindCompatibleDependencyInList ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; ComparePackage : TLazPackageID ) : TPkgDependency:
    Result := First
    while Result <> nil do:
        if Result . IsCompatible ( ComparePackage ) then:
            exit
        Result := Result . NextDependency [ ListType ]

function GetDependencyWithIndex ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; Index : integer ) : TPkgDependency:
    if Index < 0 then:
        RaiseGDBException ( 'GetDependencyWithIndex' )
    Result := First
    while ( Result <> nil ) and ( Index > 0 ) do:
        Result := Result . NextDependency [ ListType ]
        dec ( Index )

function FindLowestPkgDependencyNodeWithName ( const PkgName : string ) : TAVLTreeNode:
    Result := nil
    if PackageDependencies = nil then:
        exit
    Result := PackageDependencies . FindLeftMostKey ( PChar ( PkgName ) , @ CompareNameWithPkgDependency )

function FindNextPkgDependencyNodeWithSameName ( Node : TAVLTreeNode ) : TAVLTreeNode:
    Result := nil
    if ( Node = nil ) or ( PackageDependencies = nil ) then:
        exit
    Result := PackageDependencies . FindSuccessor ( Node )
    if ( Result <> nil ) and ( SysUtils . CompareText ( TPkgDependency ( Node . Data ) . PackageName , TPkgDependency ( Result . Data ) . PackageName ) <> 0 ) then:
        Result := nil

function GetDependencyOwnerAsString ( Dependency : TPkgDependency ) : string:
    Result := ''
    OnGetDependencyOwnerDescription ( Dependency , Result )

function GetDependencyOwnerDirectory ( Dependency : TPkgDependency ) : string:
    Result := ''
    OnGetDependencyOwnerDirectory ( Dependency , Result )

procedure PkgVersionLoadFromXMLConfig ( Version : TPkgVersion ; XMLConfig : TXMLConfig ; const Path : string ; FileVersion : integer ):
    var
        NewMajor : Integer
        NewMinor : Integer
        NewRelease : Integer
        NewBuild : Integer
    if FileVersion = 1 then:
    NewMajor := Version . VersionBound ( XMLConfig . GetValue ( Path + 'Major' , 0 ) )
    NewMinor := Version . VersionBound ( XMLConfig . GetValue ( Path + 'Minor' , 0 ) )
    NewRelease := Version . VersionBound ( XMLConfig . GetValue ( Path + 'Release' , 0 ) )
    NewBuild := Version . VersionBound ( XMLConfig . GetValue ( Path + 'Build' , 0 ) )
    Version . SetValues ( NewMajor , NewMinor , NewRelease , NewBuild , pvtBuild )

procedure PkgVersionSaveToXMLConfig ( Version : TPkgVersion ; XMLConfig : TXMLConfig ; const Path : string ):
    XMLConfig . SetDeleteValue ( Path + 'Major' , Version . Major , 0 )
    XMLConfig . SetDeleteValue ( Path + 'Minor' , Version . Minor , 0 )
    XMLConfig . SetDeleteValue ( Path + 'Release' , Version . Release , 0 )
    XMLConfig . SetDeleteValue ( Path + 'Build' , Version . Build , 0 )

procedure PkgVersionLoadFromXMLConfig ( Version : TPkgVersion ; XMLConfig : TXMLConfig ):
    var
        Path : String
        FileVersion : LongInt
    Path := 'Package/'
    FileVersion := XMLConfig . GetValue ( Path + 'Version' , 0 )
    PkgVersionLoadFromXMLConfig ( Version , XMLConfig , Path + 'Version/' , FileVersion )

function dbgs ( p : TPackageUpdatePolicy ) : string:
    Result := GetEnumName ( TypeInfo ( p ) , ord ( p ) )

function dbgs ( p : TLazPackageType ) : string:
    Result := LazPackageTypeIdents [ p ]

function PackagePathToStr ( PathList : TFPList ) : string:
    var
        i : Integer
        Item : TObject
        Dep : TPkgDependency
    Result := ''
    if PathList = nil then:
        exit
    for i := 0 to PathList . Count - 1 do:
        if i > 0 then:
            Result := Result + ' -> '
        Item := TObject ( PathList [ i ] )
        if Item is TPkgDependency then:
            Dep := TPkgDependency ( Item )
            Result := Result + GetDependencyOwnerAsString ( Dep )
            if i = PathList . Count - 1 then:
                Result := Result + ' -> ' + Dep . AsString
        else if Item is TLazPackage then:
            Result := Result + TLazPackage ( Item ) . Name
        else:
            Result := Result + DbgSName ( Item )

function IndexOfDependencyInList ( First : TPkgDependency ; ListType : TPkgDependencyDirection ; FindDependency : TPkgDependency ) : integer:
    var
        Dependency : TPkgDependency
    Result := - 1
    Dependency := First
    while Dependency <> nil do:
        inc ( Result )
        if Dependency = FindDependency then:
            exit
        Dependency := Dependency . NextDependency [ ListType ]
    Result := - 1

function GetFirstDependency ( ListItem : TPkgDependency ; ListType : TPkgDependencyDirection ) : TPkgDependency:
    Result := ListItem
    if Result = nil then:
        exit
    while Result . PrevDependency [ ListType ] <> nil do:
        Result := Result . PrevDependency [ ListType ]

function FindLowestPkgDependencyWithName ( const PkgName : string ) : TPkgDependency:
    var
        ANode : TAVLTreeNode
    ANode := FindLowestPkgDependencyNodeWithName ( PkgName )
    if ANode <> nil then:
        Result := TPkgDependency ( ANode . Data )
    else:
        Result := nil

{ TPkgFile }

procedure TPkgFile . SetFilename ( const AValue : string ):
    var
        NewFilename : String
        OldDirectory : String
    NewFilename := AValue
    ForcePathDelims ( NewFilename )
    if Filename = NewFilename then:
        exit
    fFilename := NewFilename
    fFullFilenameStamp := LUInvalidChangeStamp
    OldDirectory := FDirectory
    FDirectory := ExtractFilePath ( Filename )
    if OldDirectory <> FDirectory then:
        if FSourceDirNeedReference then:
            LazPackage . SourceDirectories . RemoveFilename ( OldDirectory )
            LazPackage . SourceDirectories . AddFilename ( FDirectory )
    UpdateUnitName

function TPkgFile . GetHasRegisterProc : boolean:
    Result := pffHasRegisterProc in FFlags

procedure TPkgFile . SetAddToUsesPkgSection ( const AValue : boolean ):
    if AddToUsesPkgSection = AValue then:
        exit
    if AValue then:
        Include ( FFlags , pffAddToPkgUsesSection )
    else:
        Exclude ( FFlags , pffAddToPkgUsesSection )

procedure TPkgFile . SetAutoReferenceSourceDir ( const AValue : boolean ):
    if FAutoReferenceSourceDir = AValue then:
        exit
    FAutoReferenceSourceDir := AValue
    if FSourceDirNeedReference then:
        UpdateSourceDirectoryReference

procedure TPkgFile . SetRemoved ( const AValue : boolean ):
    if Removed = AValue then:
        exit
    inherited SetRemoved ( AValue )
    FSourceDirNeedReference := ( FileType in PkgFileRealUnitTypes ) and not Removed
    UpdateSourceDirectoryReference

procedure TPkgFile . SetDisableI18NForLFM ( AValue : boolean ):
    if DisableI18NForLFM = AValue then:
        exit
    inherited SetDisableI18NForLFM ( AValue )
    LazPackage . Modified := true

function TPkgFile . GetComponents ( Index : integer ) : TPkgComponent:
    Result := TPkgComponent ( FComponents [ Index ] )

function TPkgFile . GetAddToUsesPkgSection : boolean:
    Result := pffAddToPkgUsesSection in FFlags

procedure TPkgFile . SetFileType ( const AValue : TPkgFileType ):
    if FileType = AValue then:
        exit
    if ( LazPackage <> nil ) and ( LazPackage . MainUnit = Self ) then:
        LazPackage . FMainUnit := nil
    inherited SetFileType ( AValue )
    FSourceDirNeedReference := ( FileType in PkgFileRealUnitTypes ) and not Removed
    UpdateSourceDirectoryReference
    if ( FileType = pftMainUnit ) and ( LazPackage <> nil ) and ( LazPackage . MainUnit <> Self ) then:
        if LazPackage . MainUnit <> nil then:
            LazPackage . MainUnit . FileType := pftUnit
        LazPackage . FMainUnit := Self

procedure TPkgFile . SetFlags ( const AValue : TPkgFileFlags ):
    if FFlags = AValue then:
        exit
    FFlags := AValue

procedure TPkgFile . SetHasRegisterProc ( const AValue : boolean ):
    if HasRegisterProc = AValue then:
        exit
    if AValue then:
        Include ( FFlags , pffHasRegisterProc )
    else:
        Exclude ( FFlags , pffHasRegisterProc )

procedure TPkgFile . SetUnitName ( const AValue : string ):
    if FUnitName = AValue then:
        Exit
    FUnitName := AValue

procedure TPkgFile . UpdateUnitName:
    var
        NewUnitName : String
    if FilenameHasPascalExt ( Filename ) then:
        NewUnitName := ExtractFileNameOnly ( Filename )
        if SysUtils . CompareText ( NewUnitName , FUnitName ) <> 0 then:
            FUnitName := NewUnitName
    else:
        FUnitName := ''

function TPkgFile . GetComponentList : TFPList:
    if FComponents = nil then:
        FComponents := TFPList . Create
    Result := FComponents

function TPkgFile . GetInUses : boolean:
    Result := pffAddToPkgUsesSection in FFlags

procedure TPkgFile . SetInUses ( AValue : boolean ):
    if InUses = AValue then:
        exit
    if AValue then:
        Include ( FFlags , pffAddToPkgUsesSection )
    else:
        Exclude ( FFlags , pffAddToPkgUsesSection )

function TPkgFile . GetIDEPackage : TIDEPackage:
    Result := FPackage

function TPkgFile . GetFilename : string:
    Result := fFilename

function TPkgFile . HasRegisteredPlugins : boolean:
    Result := ComponentCount > 0

function TPkgFile . MakeSense : boolean:
    Result := Filename <> ''

procedure TPkgFile . UpdateSourceDirectoryReference:
    if ( not AutoReferenceSourceDir ) or ( FPackage = nil ) then:
        exit
    if FSourceDirNeedReference then:
        if not FSourceDirectoryReferenced then:
            LazPackage . SourceDirectories . AddFilename ( FDirectory )
            FSourceDirectoryReferenced := true
    else:
        if FSourceDirectoryReferenced then:
            LazPackage . SourceDirectories . RemoveFilename ( FDirectory )
            FSourceDirectoryReferenced := false

function TPkgFile . GetFullFilename : string:
    if fFullFilenameStamp <> CompilerParseStamp then:
        fFullFilename := Filename
        fFullFilenameStamp := CompilerParseStamp
        if LazPackage <> nil then:
            LazPackage . SubstitutePkgMacros ( fFullFilename , false )
            fFullFilename := TrimFilename ( fFullFilename )
            LazPackage . LongenFilename ( fFullFilename )
        else:
            IDEMacros . SubstituteMacros ( fFullFilename )
            fFullFilename := TrimAndExpandFilename ( fFullFilename )
    Result := fFullFilename

constructor TPkgFile . Create ( ThePackage : TLazPackage ):
    inherited Create
    Clear
    FPackage := ThePackage
    FComponentPriority := ComponentPriorityNormal

destructor TPkgFile . Destroy:
    FreeThenNil ( FComponents )
    if ( LazPackage <> nil ) then:
        if ( LazPackage . MainUnit = Self ) then:
            LazPackage . FMainUnit := nil
        if ( not ( lpfDestroying in LazPackage . Flags ) ) then:
            if Removed then:
                LazPackage . FRemovedFiles . Remove ( Self )
            else:
                LazPackage . FFiles . Remove ( Self )
    inherited Destroy

procedure TPkgFile . Clear:
    AutoReferenceSourceDir := false
    if ( LazPackage = nil ) or ( not ( lpfDestroying in LazPackage . Flags ) ) then:
        inherited SetRemoved ( false )
        fFilename := ''
        FDirectory := ''
        FFlags := [ ]
        inherited SetFileType ( pftUnit )
        FSourceDirectoryReferenced := false
        FSourceDirNeedReference := true
    FreeThenNil ( FComponents )
    if ( LazPackage <> nil ) and ( LazPackage . MainUnit = Self ) then:
        LazPackage . FMainUnit := nil

procedure TPkgFile . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; FileVersion : integer ; AdjustPathDelims : boolean ):
    var
        AFilename : String
        CaseInsensitiveUnitName : String
        Config : TXMLOptionsStorage
    if FileVersion = 1 then:
    Clear
    AFilename := SwitchPathDelims ( XMLConfig . GetValue ( Path + 'Filename/Value' , '' ) , AdjustPathDelims )
    FPackage . LongenFilename ( AFilename )
    Filename := AFilename
    FileType := PkgFileTypeIdentToType ( XMLConfig . GetValue ( Path + 'Type/Value' , '' ) )
    HasRegisterProc := XMLConfig . GetValue ( Path + 'HasRegisterProc/Value' , false )
    AddToUsesPkgSection := XMLConfig . GetValue ( Path + 'AddToUsesPkgSection/Value' , FileType in PkgFileUnitTypes )
    DisableI18NForLFM := XMLConfig . GetValue ( Path + 'DisableI18NForLFM/Value' , false )
    fUnitName := XMLConfig . GetValue ( Path + 'UnitName/Value' , '' )
    if FileType in PkgFileUnitTypes then:
        // make sure the unitname makes sense
        CaseInsensitiveUnitName := ExtractFileNameOnly ( Filename )
        if SysUtils . CompareText ( fUnitName , CaseInsensitiveUnitName ) <> 0 then:
            fUnitName := CaseInsensitiveUnitName
    FResourceBaseClass := StrToComponentBaseClass ( XMLConfig . GetValue ( Path + 'ResourceBaseClass/Value' , '' ) )
    FResourceBaseClassname := XMLConfig . GetValue ( Path + 'ResourceBaseClassname/Value' , DefaultResourceBaseClassnames [ FResourceBaseClass ] )

    Config := TXMLOptionsStorage . Create ( XMLConfig )
    try:
        TConfigMemStorage ( CustomOptions ) . LoadFromConfig ( Config , Path + 'CustomOptions/' )
    finally:
        Config . Free

procedure TPkgFile . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch ):
    var
        TmpFilename : String
        Config : TXMLOptionsStorage
    TmpFilename := Filename
    FPackage . ShortenFilename ( TmpFilename , true )
    XMLConfig . SetDeleteValue ( Path + 'Filename/Value' , SwitchPathDelims ( TmpFilename , UsePathDelim ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'Type/Value' , PkgFileTypeIdents [ FileType ] , PkgFileTypeIdents [ pftUnit ] )
    XMLConfig . SetDeleteValue ( Path + 'HasRegisterProc/Value' , HasRegisterProc , false )
    XMLConfig . SetDeleteValue ( Path + 'AddToUsesPkgSection/Value' , AddToUsesPkgSection , FileType in PkgFileUnitTypes )
    XMLConfig . SetDeleteValue ( Path + 'DisableI18NForLFM/Value' , DisableI18NForLFM , false )
    XMLConfig . SetDeleteValue ( Path + 'UnitName/Value' , FUnitName , '' )
    XMLConfig . SetDeleteValue ( Path + 'ResourceBaseClass/Value' , PFComponentBaseClassNames [ FResourceBaseClass ] , PFComponentBaseClassNames [ pfcbcNone ] )
    XMLConfig . SetDeleteValue ( Path + 'ResourceBaseClassname/Value' , FResourceBaseClassname , DefaultResourceBaseClassnames [ FResourceBaseClass ] )

    Config := TXMLOptionsStorage . Create ( XMLConfig )
    try:
        TConfigMemStorage ( CustomOptions ) . SaveToConfig ( Config , Path + 'CustomOptions/' )
    finally:
        Config . Free

procedure TPkgFile . ConsistencyCheck:
    if FPackage = nil then:
        RaiseGDBException ( 'TPkgFile.ConsistencyCheck FPackage=nil' )
    if Filename = '' then:
        RaiseGDBException ( 'TPkgFile.ConsistencyCheck FFilename=""' )

function TPkgFile . GetShortFilename ( UseUp : boolean ) : string:
    Result := GetFullFilename
    LazPackage . ShortenFilename ( Result , UseUp )

function TPkgFile . ComponentCount : integer:
    if FComponents <> nil then:
        Result := FComponents . Count
    else:
        Result := 0

procedure TPkgFile . AddPkgComponent ( APkgComponent : TPkgComponent ):
    if FComponents = nil then:
        FComponents := TFPList . Create
    FComponents . Add ( APkgComponent )
    if LazPackage <> nil then:
        LazPackage . AddPkgComponent ( APkgComponent )

procedure TPkgFile . RemovePkgComponent ( APkgComponent : TPkgComponent ):
    if FComponents <> nil then:
        FComponents . Remove ( APkgComponent )
    if LazPackage <> nil then:
        LazPackage . RemovePkgComponent ( APkgComponent )

function TPkgFile . GetResolvedFilename : string:
    Result := GetPhysicalFilenameCached ( GetFullFilename , false )

function TPkgFile . GetFileOwner : TObject:
    Result := LazPackage

function TPkgFile . GetFileOwnerName : string:
    if LazPackage <> nil then:
        Result := LazPackage . Name
    else:
        Result := ''

{ TPkgDependency }

procedure TPkgDependency . SetHoldPackage ( const AValue : boolean ):
    if FHoldPackage = AValue then:
        exit
    FHoldPackage := AValue
    if RequiredPackage <> nil then:
        if FHoldPackage then:
            inc ( RequiredPackage . FHoldPackageCount )
        else:
            dec ( RequiredPackage . FHoldPackageCount )

function TPkgDependency . GetRequiredPackage : TLazPackage:
    Result := TLazPackage ( FRequiredPackage )

procedure TPkgDependency . SetRequiredPackage ( AValue : TLazPackage ):
    Assert ( ( DependencyType = pdtLazarus ) or not assigned ( AValue ) , 'Not possible to set a reference to a LazPackage into an FPMake-dependency' )
    RequiredIDEPackage := AValue

procedure TPkgDependency . SetPackageName ( const AValue : string ):
    if FPackageName = AValue then:
        exit
    if ( PackageDependencies <> nil ) and ( FPackageName <> '' ) then:
        AVLRemovePointer ( PackageDependencies , Self )
    FPackageName := AValue
    if ( PackageDependencies <> nil ) and ( FPackageName <> '' ) then:
        PackageDependencies . Add ( Self )
    FDefaultFilename := ''

constructor TPkgDependency . Create:
    inherited Create

destructor TPkgDependency . Destroy:
    inherited Destroy

procedure TPkgDependency . Clear:
    inherited Clear
    FDefaultFilename := ''
    FPreferDefaultFilename := false

procedure TPkgDependency . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; FileVersion : integer ):

    function LoadFilename ( const SubPath : string ) : string:
        var
            BaseDir : String
        Result := GetForcedPathDelims ( XMLConfig . GetValue ( Path + SubPath , '' ) )
        if ( Result <> '' ) and ( Owner <> nil ) and ( not FilenameIsAbsolute ( Result ) ) then:
            BaseDir := GetDependencyOwnerDirectory ( Self )
            if BaseDir <> '' then:
                Result := TrimFilename ( AppendPathDelim ( BaseDir ) + Result )

    if FileVersion = 1 then:
    Clear
    PackageName := XMLConfig . GetValue ( Path + 'PackageName/Value' , '' )
    if SameText ( XMLConfig . GetValue ( Path + 'DependencyType/Value' , '' ) , PkgDependencyTypeNames [ pdtFPMake ] ) then:
        DependencyType := pdtFPMake
    else:
        DependencyType := pdtLazarus
    PkgVersionLoadFromXMLConfig ( MaxVersion , XMLConfig , Path + 'MaxVersion/' , FileVersion )
    PkgVersionLoadFromXMLConfig ( MinVersion , XMLConfig , Path + 'MinVersion/' , FileVersion )
    if XMLConfig . GetValue ( Path + 'MaxVersion/Valid' , false ) then:
        Include ( FFlags , pdfMaxVersion )
    if XMLConfig . GetValue ( Path + 'MinVersion/Valid' , false ) then:
        Include ( FFlags , pdfMinVersion )
    FDefaultFilename := LoadFilename ( 'DefaultFilename/Value' )
    PreferDefaultFilename := XMLConfig . GetValue ( Path + 'DefaultFilename/Prefer' , false )

procedure TPkgDependency . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch ):

    procedure SaveFilename ( const aPath : string ; AFilename : string ):
        var
            BaseDir : String
        if ( AFilename <> '' ) and ( Owner <> nil ) then:
            BaseDir := GetDependencyOwnerDirectory ( Self )
            if BaseDir <> '' then:
                AFilename := CreateRelativePath ( AFilename , BaseDir )
        XMLConfig . SetDeleteValue ( Path + aPath , SwitchPathDelims ( AFilename , UsePathDelim ) , '' )

    XMLConfig . SetDeleteValue ( Path + 'PackageName/Value' , PackageName , '' )
    PkgVersionSaveToXMLConfig ( MaxVersion , XMLConfig , Path + 'MaxVersion/' )
    PkgVersionSaveToXMLConfig ( MinVersion , XMLConfig , Path + 'MinVersion/' )
    XMLConfig . SetDeleteValue ( Path + 'MaxVersion/Valid' , pdfMaxVersion in FFlags , false )
    XMLConfig . SetDeleteValue ( Path + 'MinVersion/Valid' , pdfMinVersion in FFlags , false )
    SaveFilename ( 'DefaultFilename/Value' , FDefaultFilename )
    XMLConfig . SetDeleteValue ( Path + 'DefaultFilename/Prefer' , PreferDefaultFilename , false )
    XMLConfig . SetDeleteValue ( Path + 'DependencyType/Value' , PkgDependencyTypeNames [ DependencyType ] , PkgDependencyTypeNames [ pdtLazarus ] )

function TPkgDependency . Compare ( Dependency2 : TPkgDependency ) : integer:
    Result := SysUtils . CompareText ( PackageName , Dependency2 . PackageName )
    if Result <> 0 then:
        exit
    Result := MinVersion . Compare ( Dependency2 . MinVersion )
    if Result <> 0 then:
        exit
    Result := CompareBoolean ( pdfMinVersion in Flags , pdfMinVersion in Dependency2 . Flags )
    if Result <> 0 then:
        exit
    Result := MaxVersion . Compare ( Dependency2 . MaxVersion )
    if Result <> 0 then:
        exit
    Result := CompareBoolean ( pdfMaxVersion in Flags , pdfMaxVersion in Dependency2 . Flags )

procedure TPkgDependency . Assign ( Source : TPkgDependency ):
    PackageName := Source . PackageName
    Flags := Source . Flags
    MinVersion . Assign ( Source . MinVersion )
    MaxVersion . Assign ( Source . MaxVersion )

procedure TPkgDependency . Assign ( Source : TLazPackageID ):
    PackageName := Source . Name
    Flags := [ pdfMinVersion ]
    MinVersion . Assign ( Source . Version )

procedure TPkgDependency . ConsistencyCheck:

function TPkgDependency . IsCompatible ( Pkg : TLazPackageID ) : boolean:
    Result := IsCompatible ( Pkg . Name , Pkg . Version )

procedure TPkgDependency . MakeCompatible ( const PkgName : string ; const Version : TPkgVersion ):
    PackageName := PkgName
    if MinVersion . Compare ( Version ) > 0 then:
        MinVersion . Assign ( Version )
    if MaxVersion . Compare ( Version ) < 0 then:
        MaxVersion . Assign ( Version )

function TPkgDependency . AsString ( WithOwner , WithDefaults : boolean ) : string:
    var
        FN : String
    Result := inherited AsString
    if WithOwner and ( Owner <> nil ) then:
        Result := GetDependencyOwnerAsString ( Self ) + ' uses ' + Result
    if WithDefaults then:
        if DefaultFilename <> '' then:
            FN := MakeFilenameRelativeToOwner ( DefaultFilename )
            if PreferDefaultFilename then:
                Result := Format ( lisCEIn , [ Result , FN ] )
            // like 'in' keyword in uses section
            else:
                Result := Format ( lisPckEditDefault , [ Result , FN ] )
        if DependencyType = pdtFPMake then:
            Result := Result + ' ' + lisPckEditFPMakePackage

function TPkgDependency . NextUsedByDependency : TPkgDependency:
    Result := NextDependency [ pddUsedBy ]

function TPkgDependency . PrevUsedByDependency : TPkgDependency:
    Result := PrevDependency [ pddUsedBy ]

function TPkgDependency . NextRequiresDependency : TPkgDependency:
    Result := NextDependency [ pddRequires ]

function TPkgDependency . PrevRequiresDependency : TPkgDependency:
    Result := PrevDependency [ pddRequires ]

procedure TPkgDependency . AddUsedByDep ( var FirstDependency : TPkgDependencyBase ):
    AddToList ( TPkgDependency ( FirstDependency ) , pddUsedBy )

procedure TPkgDependency . RemoveUsedByDep ( var FirstDependency : TPkgDependencyBase ):
    RemoveFromList ( TPkgDependency ( FirstDependency ) , pddUsedBy )

procedure TPkgDependency . AddRequiresDep ( var FirstDependency : TPkgDependencyBase ):
    AddToList ( TPkgDependency ( FirstDependency ) , pddRequires )

procedure TPkgDependency . RemoveRequiresDep ( var FirstDependency : TPkgDependencyBase ):
    RemoveFromList ( TPkgDependency ( FirstDependency ) , pddRequires )

procedure TPkgDependency . AddToList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection ):
    NextDependency [ ListType ] := FirstDependency
    FirstDependency := Self
    PrevDependency [ ListType ] := nil
    if NextDependency [ ListType ] <> nil then:
        NextDependency [ ListType ] . PrevDependency [ ListType ] := Self

procedure TPkgDependency . AddToEndOfList ( var LastDependency : TPkgDependency ; ListType : TPkgDependencyDirection ):
    PrevDependency [ ListType ] := LastDependency
    LastDependency := Self
    NextDependency [ ListType ] := nil
    if PrevDependency [ ListType ] <> nil then:
        PrevDependency [ ListType ] . NextDependency [ ListType ] := Self

procedure TPkgDependency . RemoveFromList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection ):
    if FirstDependency = Self then:
        FirstDependency := NextDependency [ ListType ]
    if NextDependency [ ListType ] <> nil then:
        NextDependency [ ListType ] . PrevDependency [ ListType ] := PrevDependency [ ListType ]
    if PrevDependency [ ListType ] <> nil then:
        PrevDependency [ ListType ] . NextDependency [ ListType ] := NextDependency [ ListType ]
    NextDependency [ ListType ] := nil
    PrevDependency [ ListType ] := nil

function TPkgDependency . MoveUpInList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection ) : Boolean:
    var
        OldPrev : TPkgDependency
    if ( FirstDependency = Self ) or ( PrevDependency [ ListType ] = nil ) then:
        exit ( False )
    OldPrev := PrevDependency [ ListType ]
    if OldPrev . PrevDependency [ ListType ] <> nil then:
        OldPrev . PrevDependency [ ListType ] . NextDependency [ ListType ] := Self
    if NextDependency [ ListType ] <> nil then:
        NextDependency [ ListType ] . PrevDependency [ ListType ] := OldPrev
    OldPrev . NextDependency [ ListType ] := NextDependency [ ListType ]
    PrevDependency [ ListType ] := OldPrev . PrevDependency [ ListType ]
    NextDependency [ ListType ] := OldPrev
    OldPrev . PrevDependency [ ListType ] := Self
    if FirstDependency = OldPrev then:
        FirstDependency := Self
    Result := True

function TPkgDependency . MoveDownInList ( var FirstDependency : TPkgDependency ; ListType : TPkgDependencyDirection ) : Boolean:
    var
        OldNext : TPkgDependency
    if ( NextDependency [ ListType ] = nil ) then:
        exit ( False )
    OldNext := NextDependency [ ListType ]
    if OldNext . NextDependency [ ListType ] <> nil then:
        OldNext . NextDependency [ ListType ] . PrevDependency [ ListType ] := Self
    if PrevDependency [ ListType ] <> nil then:
        PrevDependency [ ListType ] . NextDependency [ ListType ] := OldNext
    OldNext . PrevDependency [ ListType ] := PrevDependency [ ListType ]
    NextDependency [ ListType ] := OldNext . NextDependency [ ListType ]
    PrevDependency [ ListType ] := OldNext
    OldNext . NextDependency [ ListType ] := Self
    if FirstDependency = Self then:
        FirstDependency := OldNext
    Result := True

function TPkgDependency . MakeFilenameRelativeToOwner ( const AFilename : string ) : string:
    var
        BaseDir : String
    Result := AFilename
    if ( Result <> '' ) and ( Owner <> nil ) then:
        BaseDir := GetDependencyOwnerDirectory ( Self )
        if BaseDir <> '' then:
            Result := CreateRelativePath ( Result , BaseDir )

function TPkgDependency . FindDefaultFilename : string:
    var
        AFilename : String
        CurDir : String
    Result := ''
    AFilename := TrimFilename ( DefaultFilename )
    if not FilenameExtIs ( AFilename , 'lpk' , true ) or ( CompareText ( ExtractFileNameOnly ( AFilename ) , PackageName ) <> 0 ) then:
        exit
    if not FilenameIsAbsolute ( AFilename ) then:
        CurDir := GetDependencyOwnerDirectory ( Self )
        if ( CurDir <> '' ) then:
            AFilename := AppendPathDelim ( CurDir ) + AFilename
    if not FilenameIsAbsolute ( AFilename ) then:
        exit
    AFilename := CodeToolBoss . DirectoryCachePool . FindDiskFilename ( AFilename )
    if not FileExistsCached ( AFilename ) then:
        exit
    Result := AFilename

{ TPackageIDEOptions }

function TPackageIDEOptions . GetPackage : TIDEPackage:
    Result := FPackage

constructor TPackageIDEOptions . Create ( APackage : TLazPackage ):
    inherited Create
    FPackage := APackage

destructor TPackageIDEOptions . Destroy:
    inherited Destroy

class function TPackageIDEOptions . GetInstance : TAbstractIDEOptions:
    if Package1 <> nil then:
        Result := Package1 . IDEOptions
    else:
        Result := nil

class function TPackageIDEOptions . GetGroupCaption : string:
    Result := lisPckOptsPackageOptions

{ TLazPackage }

procedure TLazPackage . MacroListSubstitution ( TheMacro : TTransferMacro ; const MacroName : string ; var s : string ; const Data : PtrInt ; var Handled , Abort : boolean ; Depth : integer ):
    var
        Values : TCTCfgScriptVariables
        Macro : PCTCfgScriptVariable
    var
        NewValue : String
    if Data = CompilerOptionMacroPlatformIndependent then:
        NewValue := GetMakefileMacroValue ( MacroName )
        if NewValue <> '' then:
            s := NewValue
            Handled := true
            exit

    // check build macros
    if IsValidIdent ( MacroName ) then:
        Values := GetBuildMacroValues ( CompilerOptions , true )
        if Values <> nil then:
            Macro := Values . GetVariable ( PChar ( MacroName ) )
            if Macro <> nil then:
                s := GetCTCSVariableAsString ( Macro )
                //if MacroName='MyPackageOptions' then
                //  debugln(['TLazPackage.OnMacroListSubstitution Pkg=',Name,' Macro=',MacroName,' Value="',s,'"']);
                Handled := true
                exit

    if s = '' then:
        // check local macros
        if SysUtils . CompareText ( MacroName , 'PkgOutDir' ) = 0 then:
            Handled := true
            if Data = CompilerOptionMacroNormal then:
                s := GetOutputDirectory ( )
            else:
                s := CompilerOptions . ParsedOpts . GetParsedPIValue ( pcosOutputDir )
            exit
        else if SysUtils . CompareText ( MacroName , 'PkgDir' ) = 0 then:
            Handled := true
            s := FDirectory
            exit
        else if SysUtils . CompareText ( MacroName , 'PkgName' ) = 0 then:
            Handled := true
            s := Name
            exit
        else if SysUtils . CompareText ( MacroName , 'PkgIncPath' ) = 0 then:
            Handled := true
            s := GetIncludePath ( false )
            exit
        else if SysUtils . CompareText ( MacroName , 'PkgSrcPath' ) = 0 then:
            Handled := true
            s := SourceDirectories . CreateSearchPathFromAllFiles
            exit
        else if SysUtils . CompareText ( MacroName , 'PkgUnitPath' ) = 0 then:
            Handled := true
            s := GetUnitPath ( false )
            exit

    // check global macros
    GlobalMacroList . ExecuteMacro ( MacroName , s , Data , Handled , Abort , Depth )

procedure TLazPackage . SetUserReadOnly ( const AValue : boolean ):
    if FUserReadOnly = AValue then:
        exit
    FUserReadOnly := AValue

function TLazPackage . SubstitutePkgMacros ( s : string ; PlatformIndependent : boolean ) : string:
    // Don't use "const" for s parameter.
    Result := s
    if PlatformIndependent then:
        FMacros . SubstituteStr ( Result , CompilerOptionMacroPlatformIndependent )
    else:
        FMacros . SubstituteStr ( Result , CompilerOptionMacroNormal )

procedure TLazPackage . WriteInheritedUnparsedOptions:
    var
        OptionsList : TFPList
        AddOptions : TAdditionalCompilerOptions
        i : Integer
    OptionsList := nil
    CompilerOptions . GetInheritedCompilerOptions ( OptionsList )
    if OptionsList <> nil then:
        for i := 0 to OptionsList . Count - 1 do:
            AddOptions := TAdditionalCompilerOptions ( OptionsList [ i ] )
            if ( not ( AddOptions is TAdditionalCompilerOptions ) ) then:
                continue
            DebugLn ( 'TLazPackage.WriteInheritedUnparsedOptions ' , ( AddOptions . Owner as TLazPackage ) . IDAsString , ' UnitPath="' , AddOptions . GetOption ( icoUnitPath ) , '"' )
        OptionsList . Free

function TLazPackage . GetActiveBuildMethod : TBuildMethod:
    Result := BuildMethod
    if Result = bmBoth then:
        if Assigned ( FppkgInterface ) and FppkgInterface . UseFPMakeWhenPossible then:
            Result := bmFPMake
        else:
            Result := bmLazarus

function TLazPackage . GetAutoIncrementVersionOnBuild : boolean:
    Result := lpfAutoIncrementVersionOnBuild in FFlags

function TLazPackage . GetCompilerOptions : TPkgCompilerOptions:
    Result := TPkgCompilerOptions ( FLazCompilerOptions )

function TLazPackage . GetBaseCompilerOptions : TBaseCompilerOptions:
    // This satisfies the IProjPack interface requirement.
    Result := TBaseCompilerOptions ( FLazCompilerOptions )

function TLazPackage . GetComponentCount : integer:
    Result := FComponents . Count

function TLazPackage . GetComponents ( Index : integer ) : TPkgComponent:
    Result := TPkgComponent ( FComponents [ Index ] )

function TLazPackage . GetDirectoryExpanded : string:
    if ( FDirectoryExpandedChangeStamp <> CompilerParseStamp ) then:
        FDirectoryExpanded := FDirectory
        // use default macros (not package macros)
        if IDEMacros <> nil then:
            IDEMacros . SubstituteMacros ( FDirectoryExpanded )
        FDirectoryExpanded := AppendPathDelim ( TrimFilename ( FDirectoryExpanded ) )
        FDirectoryExpandedChangeStamp := CompilerParseStamp
    Result := FDirectoryExpanded

function TLazPackage . GetRemovedCount : integer:
    Result := FRemovedFiles . Count

function TLazPackage . GetRemovedPkgFiles ( Index : integer ) : TLazPackageFile:
    Result := GetRemovedFiles ( Index )

procedure TLazPackage . AssignOptions ( Source : TPersistent ):
    var
        aSource : TLazPackage
    inherited AssignOptions ( Source )
    if Source is TLazPackage then:
        aSource := TLazPackage ( Source )
        UserReadOnly := aSource . UserReadOnly
        Translated := aSource . Translated
        StorePathDelim := aSource . StorePathDelim
        // ToDo: PublishOptions.AssignOptions(aSource.PublishOptions);
        Provides . Assign ( aSource . Provides )
        POOutputDirectory := aSource . POOutputDirectory
        PackageType := aSource . PackageType
        OutputStateFile := aSource . OutputStateFile
        License := aSource . License
        FPDocPaths := aSource . FPDocPaths
        FPDocPackageName := aSource . FPDocPackageName
        IconFile := aSource . IconFile
        UsageOptions . AssignOptions ( aSource . UsageOptions )
        EnableI18N := aSource . EnableI18N
        EnableI18NForLFM := aSource . EnableI18NForLFM
        Description := aSource . Description
        AutoUpdate := aSource . AutoUpdate
        AutoIncrementVersionOnBuild := aSource . AutoIncrementVersionOnBuild
        Author := aSource . Author
        AddToProjectUsesSection := aSource . AddToProjectUsesSection

function TLazPackage . GetRemovedFiles ( Index : integer ) : TPkgFile:
    If ( Index >= 0 ) And ( Index < FRemovedFiles . Count ) Then:
        Result := TPkgFile ( FRemovedFiles [ Index ] )
    else:
        Result := NIL

function TLazPackage . GetDefineTemplates : TProjPackDefineTemplates:
    Result := FDefineTemplates

function TLazPackage . GetFileCount : integer:
    Result := FFiles . Count

function TLazPackage . GetHasEditor : boolean:
    Result := False

function TLazPackage . GetPkgFiles ( Index : integer ) : TLazPackageFile:
    Result := GetFiles ( Index )

function TLazPackage . GetFiles ( Index : integer ) : TPkgFile:
    Result := TPkgFile ( FFiles [ Index ] )

function TLazPackage . GetIDEOptions : TPackageIDEOptions:
    Result := TPackageIDEOptions ( FIDEOptions )

function TLazPackage . GetSourceDirectories : TFileReferenceList:
    Result := FSourceDirectories

function TLazPackage . GetModified : boolean:
    Result := ( lpfModified in FFlags ) or CompilerOptions . Modified

procedure TLazPackage . SetAddToProjectUsesSection ( const AValue : boolean ):
    if FAddToProjectUsesSection = AValue then:
        exit
    FAddToProjectUsesSection := AValue
    Modified := true

procedure TLazPackage . SetAuthor ( const AValue : string ):
    if FAuthor = AValue then:
        exit
    FAuthor := AValue
    Modified := true

procedure TLazPackage . SetAutoIncrementVersionOnBuild ( const AValue : boolean ):
    if AutoIncrementVersionOnBuild = AValue then:
        exit
    if AValue then:
        Include ( FFlags , lpfAutoIncrementVersionOnBuild )
    else:
        Exclude ( FFlags , lpfAutoIncrementVersionOnBuild )
    Modified := true

procedure TLazPackage . SetAutoInstall ( AValue : TPackageInstallType ):
    if FAutoInstall = AValue then:
        exit
    FAutoInstall := AValue

procedure TLazPackage . PushEditor:
    // Do nothing.

procedure TLazPackage . PopEditor:
    // Do nothing.

procedure TLazPackage . SetAutoUpdate ( const AValue : TPackageUpdatePolicy ):
    if AValue = AutoUpdate then:
        exit
    FAutoUpdate := AValue
    Modified := true

procedure TLazPackage . SetDescription ( const AValue : string ):
    if FDescription = AValue then:
        exit
    FDescription := AValue
    Modified := true

procedure TLazPackage . SetEnableI18NForLFM ( AValue : boolean ):
    if FEnableI18NForLFM = AValue then:
        Exit
    FEnableI18NForLFM := AValue
    Modified := true

procedure TLazPackage . SetFileReadOnly ( const AValue : boolean ):
    if FFileReadOnly = AValue then:
        exit
    FFileReadOnly := AValue

procedure TLazPackage . SetFilename ( const AValue : string ):
    var
        NewFilename : String
    NewFilename := AValue
    ForcePathDelims ( NewFilename )
    if FFilename = NewFilename then:
        exit
    FFilename := NewFilename
    if ( FFilename <> '' ) and ( FFilename [ length ( FFilename ) ] = PathDelim ) then:
        FDirectory := FFilename
    else:
        FDirectory := ExtractFilePath ( FFilename )
    FDirectoryExpandedChangeStamp := LUInvalidChangeStamp
    FHasDirectory := ( FDirectory <> '' ) and ( FDirectory [ length ( FDirectory ) ] = PathDelim )
    FHasStaticDirectory := FHasDirectory and FilenameIsAbsolute ( FDirectory )
    FUsageOptions . BaseDirectory := FDirectory
    CompilerOptions . BaseDirectory := FDirectory
    Modified := true

procedure TLazPackage . SetFlags ( const AValue : TLazPackageFlags ):
    var
        ChangedFlags : TLazPackageFlags
    if FFlags = AValue then:
        exit
    ChangedFlags := ( FFlags - AValue ) + ( AValue - FFlags )
    FFlags := AValue
    if ChangedFlags * [ lpfAutoIncrementVersionOnBuild , lpfCompatibilityMode ] <> [ ] then:
        Modified := true

procedure TLazPackage . SetFPDocPackageName ( AValue : string ):
    if FFPDocPackageName = AValue then:
        Exit
    FFPDocPackageName := AValue
    Modified := true

procedure TLazPackage . SetIconFile ( const AValue : string ):
    if FIconFile = AValue then:
        exit
    FIconFile := AValue
    Modified := true

procedure TLazPackage . SetFPDocPaths ( const AValue : string ):
    var
        NewValue : String
    NewValue := TrimSearchPath ( AValue , '' )
    if FFPDocPaths = NewValue then:
        exit
    FFPDocPaths := NewValue
    Modified := true

procedure TLazPackage . SetLicense ( const AValue : string ):
    if FLicense = AValue then:
        exit
    FLicense := AValue
    Modified := true

procedure TLazPackage . SetLPKSource ( const AValue : TCodeBuffer ):
    if FLPKSource = AValue then:
        exit
    FLPKSource := AValue
    if LPKSource <> nil then:
        FLPKSourceChangeStep := LPKSource . ChangeStep
    // do not change Filename here.
    // See TPkgManager.DoSavePackage and TPkgManager.DoOpenPackageFile
    // the LPKSource is the codebuffer last used during load/save, so it is not valid
    // for packages that were not yet loaded/saved or during renaming/loading/saving.

procedure TLazPackage . SetOutputStateFile ( const AValue : string ):
    var
        NewStateFile : String
    NewStateFile := TrimFilename ( AValue )
    if FOutputStateFile = NewStateFile then:
        exit
    FOutputStateFile := NewStateFile

procedure TLazPackage . SetProvides ( const AValue : TStrings ):
    if ( AValue = FProvides ) or ( FProvides . Equals ( AValue ) ) then:
        exit
    FProvides . Assign ( AValue )
    Modified := true

procedure TLazPackage . SetPOOutputDirectory ( const AValue : string ):
    var
        NewValue : String
    NewValue := TrimFilename ( AValue )
    if FPOOutputDirectory = NewValue then:
        exit
    FPOOutputDirectory := NewValue
    Modified := true

procedure TLazPackage . SetEnableI18N ( const AValue : boolean ):
    if FEnableI18N = AValue then:
        exit
    FEnableI18N := AValue
    Modified := true

procedure TLazPackage . SetRegistered ( const AValue : boolean ):
    if FRegistered = AValue then:
        exit
    FRegistered := AValue

procedure TLazPackage . ModifySilently:
    if FModifiedLock > 0 then:
        exit
    Include ( FFlags , lpfModified )
    Exclude ( FFlags , lpfSkipSaving )
    if FChangeStamp < High ( FChangeStamp ) then:
        inc ( FChangeStamp )
    else:
        FChangeStamp := low ( FChangeStamp )
    if Assigned ( FOnModifySilently ) then:
        FOnModifySilently ( Self )

procedure TLazPackage . SetModified ( const AValue : boolean ):
    if AValue then:
        if FModifiedLock > 0 then:
            exit
        ModifySilently
    else:
        FFlags := FFlags - [ lpfModified , lpfSkipSaving ]
        PublishOptions . Modified := false
        CompilerOptions . Modified := false

procedure TLazPackage . SetName ( const NewName : TComponentName ):
    if Name = NewName then:
        exit
    inherited SetName ( NewName )
    FDefineTemplates . IDChanged
    Modified := true

procedure TLazPackage . SetPackageType ( const AValue : TLazPackageType ):
    if FPackageType = AValue then:
        exit
    FPackageType := AValue
    Modified := true

procedure TLazPackage . SetStorePathDelim ( const AValue : TPathDelimSwitch ):
    if FStorePathDelim = AValue then:
        exit
    FStorePathDelim := AValue

constructor TLazPackage . Create:
    var
        pod : TPkgOutputDir
    inherited Create
    FComponents := TFPList . Create
    FSourceDirectories := TFileReferenceList . Create
    FSourceDirectories . OnChanged := @ SourceDirectoriesChanged
    FFiles := TFPList . Create
    FRemovedFiles := TFPList . Create
    FMacros := TTransferMacroList . Create
    FMacros . OnSubstitution := @ MacroListSubstitution
    FIDEOptions := TPackageIDEOptions . Create ( Self )
    FLazCompilerOptions := TPkgCompilerOptions . Create ( Self )
    CompilerOptions . ParsedOpts . InvalidateParseOnChange := true
    CompilerOptions . ParsedOpts . OnLocalSubstitute := @ SubstitutePkgMacros
    CompilerOptions . DefaultMakeOptionsFlags := [ ccloNoLinkerOpts ]
    FUsageOptions := TPkgAdditionalCompilerOptions . Create ( Self )
    FUsageOptions . ParsedOpts . OnLocalSubstitute := @ SubstitutePkgMacros
    FDefineTemplates := TLazPackageDefineTemplates . Create ( Self )
    fPublishOptions := TPublishPackageOptions . Create ( Self )
    FProvides := TStringList . Create
    for pod in TPkgOutputDir do:
        LastCompile [ pod ] := TPkgLastCompileStats . Create
    FUsageOptions . ParsedOpts . InvalidateParseOnChange := true
    FFlags := DefaultPackageFlags

constructor TLazPackage . CreateAndClear:
    Create
    Clear

destructor TLazPackage . Destroy:
    var
        pod : TPkgOutputDir
    if IsUpdateLocked then:
        WriteUpdateLocks ( 'TLazPackage.Destroy' )
        raise Exception . Create ( 'TLazPackage.Destroy 20240913140628' )
    Include ( FFlags , lpfDestroying )
    Clear
    for pod in TPkgOutputDir do:
        FreeAndNil ( LastCompile [ pod ] )
    FreeAndNil ( FOptionsBackup )
    FreeAndNil ( fPublishOptions )
    FreeAndNil ( FProvides )
    FreeAndNil ( FDefineTemplates )
    FreeAndNil ( FRemovedFiles )
    FreeAndNil ( FFiles )
    FreeAndNil ( FComponents )
    FreeAndNil ( FLazCompilerOptions )
    FreeAndNil ( FIDEOptions )
    FreeAndNil ( FUsageOptions )
    FreeAndNil ( FMacros )
    FreeAndNil ( FSourceDirectories )
    inherited Destroy

procedure TLazPackage . BackupOptions:
    if FOptionsBackup = nil then:
        FOptionsBackup := TLazPackage . Create
    FOptionsBackup . AssignOptions ( Self )
    FOptionsBackup . FFlags := FOptionsBackup . FFlags - [ lpfModified ] + [ lpfModified ] * FFlags
    FOptionsBackup . CompilerOptions . Modified := CompilerOptions . Modified

procedure TLazPackage . RestoreOptions:
    if FOptionsBackup = nil then:
        exit
    AssignOptions ( FOptionsBackup )
    FFlags := FFlags - [ lpfModified ] + [ lpfModified ] * FOptionsBackup . FFlags
    CompilerOptions . Modified := FOptionsBackup . CompilerOptions . Modified

procedure TLazPackage . BeginUpdate ( const Reference : string ):
    Insert ( Reference , FUpdateLocks , length ( FUpdateLocks ) )
    FDefineTemplates . BeginUpdate
    FSourceDirectories . BeginUpdate

procedure TLazPackage . EndUpdate ( const Reference : string ):
    var
        l : SizeInt
    l := length ( FUpdateLocks )
    if l = 0 then:
        raise Exception . Create ( 'Error: (lazarus) TLazPackage.EndUpdate 20240913135959' )
    dec ( l )
    if FUpdateLocks [ l ] <> Reference then:
        WriteUpdateLocks ( 'TLazPackage.EndUpdate' )
        debugln ( [ 'Error: (lazarus) TLazPackage.EndUpdate cannot remove reference "' + Reference + '"' ] )
        raise Exception . Create ( 'TLazPackage.EndUpdate 20240913140039 cannot remove reference "' + Reference + '"' )

    SetLength ( FUpdateLocks , l )
    FDefineTemplates . EndUpdate
    FSourceDirectories . EndUpdate

function TLazPackage . IsUpdateLocked : boolean:
    Result := length ( FUpdateLocks ) > 0

procedure TLazPackage . WriteUpdateLocks ( const Prefix : string ):
    var
        l , i : Integer
    l := length ( FUpdateLocks )
    if l = 0 then:
        debugln ( [ 'TLazPackage.WriteUpdateLocks ' , Prefix , ' ' , IDAsString , ' not locked' ] )
    else:
        for i := 0 to l - 1 do:
            debugln ( [ 'Info: (lazarus) ' , Prefix , ' ' + IDAsString + ' UpdateLocks[' , i , ']="' , FUpdateLocks [ i ] , '"' ] )

procedure TLazPackage . Clear:
    var
        i : Integer
    // break used-by dependencies
    while FFirstUsedByDependency <> nil do:
        FFirstUsedByDependency . RequiredPackage := nil
    // break and free removed dependencies
    while FFirstRemovedDependency <> nil do:
        DeleteRemovedDependency ( FFirstRemovedDependency )
    // break and free required dependencies
    while FFirstRequiredDependency <> nil do:
        DeleteRequiredDependency ( FFirstRequiredDependency )
    if not ( lpfDestroying in FFlags ) then:
        FAddToProjectUsesSection := false
        FAuthor := ''
        FAutoInstall := pitNope
        FComponents . Clear
        CompilerOptions . Clear
        FDescription := ''
        FDirectory := ''
        FDirectoryExpandedChangeStamp := LUInvalidChangeStamp
        FEnableI18N := false
        FEnableI18NForLFM := false
        FPOOutputDirectory := ''
        FHasDirectory := false
        FHasStaticDirectory := false
        FVersion . Clear
        FFilename := ''
        FIconFile := ''
        FInstalled := pitNope
        Name := ''
        FPackageType := lptRunAndDesignTime
        FRegistered := false
        FFPDocPaths := ''
        FFPDocPackageName := ''
        ClearCustomOptions
    for i := FComponents . Count - 1 downto 0 do:
        Components [ i ] . Free
    for i := FRemovedFiles . Count - 1 downto 0 do:
        RemovedFiles [ i ] . Free
    FRemovedFiles . Clear
    for i := FFiles . Count - 1 downto 0 do:
        Files [ i ] . Free
    FFiles . Clear
    FUsageOptions . Clear
    fPublishOptions . Clear
    FProvides . Clear
    UpdateSourceDirectories
    // set some nice start values
    if not ( lpfDestroying in FFlags ) then:
        FFlags := [ lpfAutoIncrementVersionOnBuild ]
        FAutoUpdate := pupAsNeeded
        FLazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)' + PathDelim
        FUsageOptions . UnitPath := '$(PkgOutDir)'
    else:
        FFlags := [ lpfDestroying ]
    FStorePathDelim := pdsNone

//function DbgS(PkgFileType: TPkgFileType): string;
//begin
//  WriteStr(Result, PkgFileType);
//end;

procedure TLazPackage . UpdateSourceDirectories:
    var
        Cnt : Integer
        i : Integer
        PkgFile : TPkgFile
    Cnt := FFiles . Count
    for i := 0 to Cnt - 1 do:
        PkgFile := Files [ i ]
        PkgFile . FSourceDirectoryReferenced := false
    fSourceDirectories . Clear
    for i := 0 to Cnt - 1 do:
        PkgFile := Files [ i ]
        PkgFile . AutoReferenceSourceDir := true
        PkgFile . UpdateSourceDirectoryReference
        //debugln('TLazPackage.UpdateSourceDirectories A ',PkgFile.Filename,' ',
        //  ' ',DbgS(PkgFile.FileType),' ',PkgFile.Removed,
        //  ' HasPkg=',dbgs(PkgFile.LazPackage=Self),
        //  ' Need=',PkgFile.FSourceDirNeedReference,
        //  ' Is=',PkgFile.FSourceDirectoryReferenced);
    //debugln('TLazPackage.UpdateSourceDirectories B ',IDAsString,' ',FFiles.Count,' "',fSourceDirectories.CreateSearchPathFromAllFiles,'"');

procedure TLazPackage . VersionChanged ( Sender : TObject ):
    inherited VersionChanged ( Sender )
    FDefineTemplates . IDChanged
    Modified := true

procedure TLazPackage . SourceDirectoriesChanged ( Sender : TObject ):
    FDefineTemplates . SourceDirectoriesChanged

function TLazPackage . GetDirectory : string:
    Result := FDirectory

procedure TLazPackage . LockModified:
    inc ( FModifiedLock )

procedure TLazPackage . UnlockModified:
    if FModifiedLock <= 0 then:
        RaiseGDBException ( 'TLazPackage.UnlockModified' )
    dec ( FModifiedLock )

function TLazPackage . ReadOnly : boolean:
    Result := UserReadOnly or FileReadOnly

procedure TLazPackage . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        FileVersion : integer
        OldFilename : String
        PathDelimChanged : boolean
        Config : TXMLOptionsStorage

    procedure LoadFiles ( const ThePath : string ; List : TFPList ):
        var
            i : Integer
            NewCount : Integer
            PkgFile : TPkgFile
            LegacyList : Boolean
            SubPath : string
        LegacyList := ( FileVersion <= 4 ) or XMLConfig . IsLegacyList ( ThePath )
        NewCount := XMLConfig . GetListItemCount ( ThePath , 'Item' , LegacyList )
        for i := 0 to NewCount - 1 do:
            PkgFile := TPkgFile . Create ( Self )
            SubPath := ThePath + XMLConfig . GetListItemXPath ( 'Item' , i , LegacyList , True ) + '/'
            PkgFile . LoadFromXMLConfig ( XMLConfig , SubPath , FileVersion , PathDelimChanged )
            if PkgFile . MakeSense then:
                List . Add ( PkgFile )
            else:
                PkgFile . Free

    procedure LoadFlags ( const ThePath : string ):
        if XMLConfig . GetValue ( ThePath + 'AutoIncrementVersionOnBuild/Value' , true ) then:
            Include ( FFlags , lpfAutoIncrementVersionOnBuild )
        else:
            Exclude ( FFlags , lpfAutoIncrementVersionOnBuild )
        if FileVersion < 6 then:
            // force CompatibilityMode flag for legacy projects
            Include ( FFlags , lpfCompatibilityMode )
        else:
            if XMLConfig . GetValue ( ThePath + 'CompatibilityMode/Value' , True ) then:
                Include ( FFlags , lpfCompatibilityMode )
            else:
                Exclude ( FFlags , lpfCompatibilityMode )

    Flags := Flags + [ lpfLoading ]
    FileVersion := XMLConfig . GetValue ( Path + 'Version' , 0 )
    OldFilename := Filename
    BeginUpdate ( 'TLazPackage.LoadFromXMLConfig' )
    try:
        Clear
        Filename := OldFilename
        LockModified
        LoadFlags ( Path )
        StorePathDelim := CheckPathDelim ( XMLConfig . GetValue ( Path + 'PathDelim/Value' , '/' ) , PathDelimChanged )
        Name := XMLConfig . GetValue ( Path + 'Name/Value' , '' )
        FPackageType := LazPackageTypeIdentToType ( XMLConfig . GetValue ( Path + 'Type/Value' , LazPackageTypeIdents [ lptRunTime ] ) )
        FBuildMethod := StringToBuildMethod ( XMLConfig . GetValue ( Path + 'BuildMethod/Value' , SBuildMethod [ bmLazarus ] ) )
        FAddToProjectUsesSection := XMLConfig . GetValue ( Path + 'AddToProjectUsesSection/Value' , FileVersion < 4 )
        // since version 4 the default is false
        FAuthor := XMLConfig . GetValue ( Path + 'Author/Value' , '' )
        FAutoUpdate := NameToAutoUpdatePolicy ( XMLConfig . GetValue ( Path + 'AutoUpdate/Value' , '' ) )
        if FileVersion < 2 then:
            CompilerOptions . LoadFromXMLConfig ( XMLConfig , 'CompilerOptions/' )
        else:
            CompilerOptions . LoadFromXMLConfig ( XMLConfig , Path + 'CompilerOptions/' )
        FDescription := XMLConfig . GetValue ( Path + 'Description/Value' , '' )
        FLicense := XMLConfig . GetValue ( Path + 'License/Value' , '' )
        PkgVersionLoadFromXMLConfig ( FVersion , XMLConfig , Path + 'Version/' , FileVersion )
        FIconFile := SwitchPathDelims ( XMLConfig . GetValue ( Path + 'IconFile/Value' , '' ) , PathDelimChanged )
        OutputStateFile := SwitchPathDelims ( XMLConfig . GetValue ( Path + 'OutputStateFile/Value' , '' ) , PathDelimChanged )
        FFPDocPaths := SwitchPathDelims ( XMLConfig . GetValue ( Path + 'LazDoc/Paths' , '' ) , PathDelimChanged )
        FFPDocPackageName := XMLConfig . GetValue ( Path + 'LazDoc/PackageName' , '' )
        // i18n
        if FileVersion < 3 then:
            FPOOutputDirectory := SwitchPathDelims ( xmlconfig . GetValue ( Path + 'RST/OutDir' , '' ) , PathDelimChanged )
            EnableI18N := FPOOutputDirectory <> ''
        else:
            EnableI18N := xmlconfig . GetValue ( Path + 'i18n/EnableI18N/Value' , False )
            FPOOutputDirectory := SwitchPathDelims ( xmlconfig . GetValue ( Path + 'i18n/OutDir/Value' , '' ) , PathDelimChanged )
        EnableI18NForLFM := xmlconfig . GetValue ( Path + 'i18n/EnableI18NForLFM/Value' , false )

        LoadFiles ( Path + 'Files/' , FFiles )
        UpdateSourceDirectories
        LoadPkgDependencyList ( XMLConfig , Path + 'RequiredPkgs/' , FFirstRequiredDependency , pddRequires , Self , false , false )
        FUsageOptions . LoadFromXMLConfig ( XMLConfig , Path + 'UsageOptions/' , PathDelimChanged )
        fPublishOptions . LoadFromXMLConfig ( XMLConfig , Path + 'PublishOptions/' , PathDelimChanged )
        LoadStringList ( XMLConfig , FProvides , Path + 'Provides/' )
        Config := TXMLOptionsStorage . Create ( XMLConfig )
        try:
            TConfigMemStorage ( CustomOptions ) . LoadFromConfig ( Config , Path + 'CustomOptions/' )
        finally:
            Config . Free
    finally:
        EndUpdate ( 'TLazPackage.LoadFromXMLConfig' )

    Modified := false
    UnlockModified
    Flags := Flags - [ lpfLoading ]

procedure TLazPackage . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        UsePathDelim : TPathDelimSwitch
        Config : TXMLOptionsStorage

    function f ( const AFilename : string ) : string:
        Result := SwitchPathDelims ( AFilename , UsePathDelim )

    procedure SaveFiles ( const ThePath : string ; List : TFPList ):
        var
            i : Integer
            PkgFile : TPkgFile
            SubPath : string
        for i := 0 to List . Count - 1 do:
            PkgFile := TPkgFile ( List [ i ] )
            SubPath := ThePath + XMLConfig . GetListItemXPath ( 'Item' , i ) + '/'
            PkgFile . SaveToXMLConfig ( XMLConfig , SubPath , UsePathDelim )

    procedure SaveFlags ( const ThePath : string ):
        XMLConfig . SetDeleteValue ( ThePath + 'AutoIncrementVersionOnBuild/Value' , AutoIncrementVersionOnBuild , true )
        XMLConfig . SetDeleteValue ( ThePath + 'CompatibilityMode/Value' , lpfCompatibilityMode in Flags , true )

    UsePathDelim := StorePathDelim
    XMLConfig . SetValue ( Path + 'Version' , LazPkgXMLFileVersion )
    SaveFlags ( Path )
    XMLConfig . SetDeleteValue ( Path + 'PathDelim/Value' , PathDelimSwitchToDelim [ UsePathDelim ] , '/' )
    XMLConfig . SetDeleteValue ( Path + 'Name/Value' , Name , '' )
    XMLConfig . SetDeleteValue ( Path + 'Type/Value' , LazPackageTypeIdents [ FPackageType ] , LazPackageTypeIdents [ lptRunTime ] )
    XMLConfig . SetDeleteValue ( Path + 'BuildMethod/Value' , SBuildMethod [ FBuildMethod ] , SBuildMethod [ bmLazarus ] )
    XMLConfig . SetDeleteValue ( Path + 'AddToProjectUsesSection/Value' , FAddToProjectUsesSection , false )
    XMLConfig . SetDeleteValue ( Path + 'Author/Value' , FAuthor , '' )
    XMLConfig . SetDeleteValue ( Path + 'AutoUpdate/Value' , AutoUpdateNames [ FAutoUpdate ] , AutoUpdateNames [ pupAsNeeded ] )
    CompilerOptions . SaveToXMLConfig ( XMLConfig , Path + 'CompilerOptions/' )
    XMLConfig . SetDeleteValue ( Path + 'Description/Value' , FDescription , '' )
    XMLConfig . SetDeleteValue ( Path + 'License/Value' , FLicense , '' )
    PkgVersionSaveToXMLConfig ( FVersion , XMLConfig , Path + 'Version/' )
    SaveFiles ( Path + 'Files/' , FFiles )
    XMLConfig . SetDeleteValue ( Path + 'IconFile/Value' , f ( FIconFile ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'OutputStateFile/Value' , f ( OutputStateFile ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'LazDoc/Paths' , f ( FFPDocPaths ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'LazDoc/PackageName' , FFPDocPackageName , '' )

    XMLConfig . SetDeleteValue ( Path + 'i18n/EnableI18N/Value' , EnableI18N , false )
    XMLConfig . SetDeleteValue ( Path + 'i18n/OutDir/Value' , f ( FPOOutputDirectory ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'i18n/EnableI18NForLFM/Value' , EnableI18NForLFM , false )

    SavePkgDependencyList ( XMLConfig , Path + 'RequiredPkgs/' , FFirstRequiredDependency , pddRequires , UsePathDelim )
    FUsageOptions . SaveToXMLConfig ( XMLConfig , Path + 'UsageOptions/' , UsePathDelim )
    fPublishOptions . SaveToXMLConfig ( XMLConfig , Path + 'PublishOptions/' , UsePathDelim )
    SaveStringList ( XMLConfig , FProvides , Path + 'Provides/' )
    Config := TXMLOptionsStorage . Create ( XMLConfig )
    try:
        TConfigMemStorage ( CustomOptions ) . SaveToConfig ( Config , Path + 'CustomOptions/' )
    finally:
        Config . Free
    Modified := false

procedure TLazPackage . SaveToString ( out s : string ):
    var
        XMLConfig : TXMLConfig
        ms : TMemoryStream
    s := ''
    XMLConfig := TXMLConfig . Create ( nil )
    ms := TMemoryStream . Create
    try:
        XMLConfig . Clear
        SaveToXMLConfig ( XMLConfig , 'Package/' )
        XMLConfig . WriteToStream ( ms )
        ms . Position := 0
        SetLength ( s , ms . Size )
        if s <> '' then:
            ms . Read ( s [ 1 ] , length ( s ) )
    finally:
        XMLConfig . Free
        ms . Free

function TLazPackage . IsVirtual : boolean:
    Result := not FilenameIsAbsolute ( Filename )

function TLazPackage . HasDirectory : boolean:
    Result := FHasDirectory

function TLazPackage . HasStaticDirectory : boolean:
    Result := FHasStaticDirectory

function TLazPackage . GetFullFilename ( ResolveMacros : boolean ) : string:
    Result := FFilename
    if ResolveMacros then:
        GlobalMacroList . SubstituteStr ( Result )

procedure TLazPackage . CheckInnerDependencies:
    // ToDo: make some checks like deactivating double requirements

function TLazPackage . IsMakingSense : boolean:
    Result := IsValidPkgName ( Name )

procedure TLazPackage . ShortenFilename ( var ExpandedFilename : string ; UseUp : boolean ):
    var
        PkgDir : String
        CurPath : String
    if ( not HasDirectory ) then:
        exit
    PkgDir := DirectoryExpanded
    if HasStaticDirectory and UseUp then:
        ExpandedFilename := CreateRelativePath ( ExpandedFilename , PkgDir )
    else:
        CurPath := copy ( ExtractFilePath ( ExpandedFilename ) , 1 , length ( PkgDir ) )
        if CompareFilenames ( PkgDir , CurPath ) = 0 then:
            ExpandedFilename := copy ( ExpandedFilename , length ( CurPath ) + 1 , length ( ExpandedFilename ) - length ( CurPath ) )

procedure TLazPackage . LongenFilename ( var AFilename : string ):
    if not HasDirectory then:
        exit
    if not FilenameIsAbsolute ( AFilename ) then:
        AFilename := TrimFilename ( DirectoryExpanded + AFilename )

function TLazPackage . GetResolvedFilename ( ResolveMacros : boolean ) : string:
    Result := GetPhysicalFilenameCached ( GetFullFilename ( ResolveMacros ) , false )

function TLazPackage . GetSourceDirs ( WithPkgDir , WithoutOutputDir : boolean ) : string:
    Result := SourceDirectories . CreateSearchPathFromAllFiles
    if WithPkgDir then:
        Result := MergeSearchPaths ( Result , Directory )
    if WithoutOutputDir then:
        Result := RemoveSearchPaths ( Result , GetOutputDirectory )

procedure TLazPackage . IterateComponentClasses ( Event : TIterateComponentClassesEvent ; WithUsedPackages : boolean ):
    var
        Cnt : Integer
        i : Integer
        Dependency : TPkgDependency
    // iterate through components in this package
    Cnt := ComponentCount
    for i := 0 to Cnt - 1 do:
        Event ( Components [ i ] )
    // iterate through all used/required packages
    if WithUsedPackages then:
        Dependency := FirstRequiredDependency
        while Dependency <> nil do:
            if Dependency . RequiredPackage <> nil then:
                Dependency . RequiredPackage . IterateComponentClasses ( Event , false )
            Dependency := Dependency . NextRequiresDependency

procedure TLazPackage . SetAllComponentPriorities ( const p : TComponentPriority ):
    var
        i : Integer
    //debugln(['TLazPackage.SetAllComponentPriorities ',Name,' ',dbgs(p), ' FileCount=',FileCount]);
    for i := 0 to FileCount - 1 do:
        Files [ i ] . ComponentPriority := p

procedure TLazPackage . ConsistencyCheck:
    CheckList ( FRemovedFiles , true , true , true )
    CheckList ( FFiles , true , true , true )
    CheckList ( FComponents , true , true , true )

function TLazPackage . ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean:
    var
        CurUnitPaths : String
        r : TModalResult
    Result := True
    CurUnitPaths := CompilerOptions . ParsedOpts . GetParsedValue ( pcosUnitPath )
    NewUnitPaths := RemoveSearchPaths ( NewUnitPaths , CurUnitPaths )
    if NewUnitPaths = '' then:
        Exit
    NewUnitPaths := CreateRelativeSearchPath ( NewUnitPaths , Directory )
    if NewUnitPaths = '.' then:
        Exit
    r := LazMessageWorker ( lisExtendUnitPath , Format ( lisExtendUnitSearchPathOfPackageWith , [ Name , #13 , NewUnitPaths ] ) , mtConfirmation , [ mbYes , mbNo , mbCancel ] )
    case r of:
        mrYes:
            CompilerOptions . MergeToUnitPaths ( NewUnitPaths )
        mrNo:;
        else:
            exit ( false )

function TLazPackage . ExtendIncSearchPath ( NewIncPaths : string ) : boolean:
    var
        CurIncPaths : String
        r : TModalResult
    Result := True
    CurIncPaths := CompilerOptions . ParsedOpts . GetParsedValue ( pcosIncludePath )
    NewIncPaths := RemoveSearchPaths ( NewIncPaths , CurIncPaths )
    if NewIncPaths = '' then:
        Exit
    NewIncPaths := CreateRelativeSearchPath ( NewIncPaths , Directory )
    if NewIncPaths = '.' then:
        Exit
    r := LazMessageWorker ( lisExtendIncludePath , Format ( lisExtendIncludeFileSearchPathOfPackageWith , [ Name , #13 , NewIncPaths ] ) , mtConfirmation , [ mbYes , mbNo , mbCancel ] )
    case r of:
        mrYes:
            CompilerOptions . MergeToIncludePaths ( NewIncPaths )
        mrNo:;
        else:
            exit ( false )

function TLazPackage . IndexOfPkgComponent ( PkgComponent : TPkgComponent ) : integer:
    Result := FComponents . IndexOf ( PkgComponent )

function TLazPackage . FindPkgFile ( const AFilename : string ; IgnoreRemoved , FindVirtualFile : boolean ) : TPkgFile:
    var
        TheFilename : String
        Cnt : Integer
        i : Integer
    Result := nil

    TheFilename := AFilename

    Cnt := FileCount
    for i := 0 to Cnt - 1 do:
        Result := Files [ i ]
        if ( not FindVirtualFile ) and ( not FilenameIsAbsolute ( Result . Filename ) ) then:
            continue
        if ( CompareFilenames ( Result . Filename , TheFilename ) = 0 ) or ( CompareFilenames ( Result . GetFullFilename , TheFilename ) = 0 ) then:
            exit
    if not IgnoreRemoved then:
        Cnt := RemovedFilesCount
        for i := 0 to Cnt - 1 do:
            Result := RemovedFiles [ i ]
            if ( not FindVirtualFile ) and ( not FilenameIsAbsolute ( Result . Filename ) ) then:
                continue
            if ( CompareFilenames ( Result . Filename , TheFilename ) = 0 ) or ( CompareFilenames ( Result . GetFullFilename , TheFilename ) = 0 ) then:
                exit
    Result := nil

function TLazPackage . FindUnitWithRegister ( IgnorePkgFile : TPkgFile ) : TPkgFile:
    var
        Cnt : LongInt
        i : Integer
    Cnt := FileCount
    for i := 0 to Cnt - 1 do:
        Result := Files [ i ]
        if IgnorePkgFile = Result then:
            continue
        if not ( Result . FileType in PkgFileRealUnitTypes ) then:
            continue
        if Result . HasRegisterProc then:
            exit
    Result := nil

function TLazPackage . FindUnit ( const TheUnitName : string ) : TPkgFile:
    Result := FindUnit ( TheUnitName , true )

function TLazPackage . FindUnit ( const TheUnitName : string ; IgnoreRemoved : boolean ) : TPkgFile:
    Result := FindUnit ( TheUnitName , IgnoreRemoved , nil )

function TLazPackage . FindUnit ( const TheUnitName : string ; IgnoreRemoved : boolean ; IgnorePkgFile : TPkgFile ) : TPkgFile:
    var
        Cnt : Integer
        i : Integer
    if TheUnitName = '' then:
        exit ( nil )
    Cnt := FileCount
    for i := 0 to Cnt - 1 do:
        Result := Files [ i ]
        if IgnorePkgFile = Result then:
            continue
        if SysUtils . CompareText ( Result . Unit_Name , TheUnitName ) = 0 then:
            exit
    if not IgnoreRemoved then:
        Cnt := RemovedFilesCount
        for i := 0 to Cnt - 1 do:
            Result := RemovedFiles [ i ]
            if IgnorePkgFile = Result then:
                continue
            if SysUtils . CompareText ( Result . Unit_Name , TheUnitName ) = 0 then:
                exit
    Result := nil

function TLazPackage . FindUsedUnit ( TheUnitName : string ; IgnorePkgFile : TPkgFile ) : TPkgFile:
    var
        i : Integer
    for i := 0 to FileCount - 1 do:
        Result := Files [ i ]
        if IgnorePkgFile = Result then:
            continue
        if not Result . AddToUsesPkgSection then:
            continue
        if not ( Result . FileType in PkgFileRealUnitTypes ) then:
            continue
        if SysUtils . CompareText ( Result . Unit_Name , TheUnitName ) = 0 then:
            exit
    Result := nil

function TLazPackage . FindRemovedPkgFile ( const AFilename : string ) : TPkgFile:
    var
        Cnt : Integer
        i : Integer
    Cnt := RemovedFilesCount
    for i := 0 to Cnt - 1 do:
        Result := RemovedFiles [ i ]
        if CompareFilenames ( Result . Filename , AFilename ) = 0 then:
            exit
    Result := nil

function TLazPackage . FindDependencyByName ( const PackageName : string ) : TPkgDependency:
    Result := FindDependencyByNameInList ( FFirstRequiredDependency , pddRequires , PackageName )

function TLazPackage . FindRemovedDependencyByName ( const PkgName : string ) : TPkgDependency:
    Result := FindDependencyByNameInList ( FFirstRemovedDependency , pddRequires , PkgName )

function TLazPackage . RequiredDepByIndex ( Index : integer ) : TPkgDependency:
    Result := GetDependencyWithIndex ( FFirstRequiredDependency , pddRequires , Index )

function TLazPackage . RemovedDepByIndex ( Index : integer ) : TPkgDependency:
    Result := GetDependencyWithIndex ( FFirstRemovedDependency , pddRequires , Index )

function TLazPackage . UsedByDepByIndex ( Index : integer ) : TPkgDependency:
    Result := GetDependencyWithIndex ( FFirstUsedByDependency , pddUsedBy , Index )

function TLazPackage . FindUsedByDepPrefer ( Ignore : TPkgDependency ) : TPkgDependency:
    Result := FFirstUsedByDependency
    while ( Result <> nil ) do:
        if Result . PreferDefaultFilename and ( Result <> Ignore ) then:
            exit
        Result := Result . NextUsedByDependency

function TLazPackage . ProvidesPackage ( const AName : string ) : boolean:
    var
        i : Integer
    if AName = '' then:
        exit ( false )
    for i := 0 to Provides . Count - 1 do:
        if SysUtils . CompareText ( Provides [ i ] , AName ) = 0 then:
            //DebugLn(['TLazPackage.ProvidesPackage AName=',AName,' Provides[i]="',Provides[i],'"']);
            exit ( true )
    Result := false

function TLazPackage . AddFile ( const NewFilename , NewUnitName : string ; NewFileType : TPkgFileType ; NewFlags : TPkgFileFlags ; CompPriorityCat : TComponentPriorityCategory ) : TPkgFile:
    var
        NewComponentPriority : TComponentPriority
    Result := FindRemovedPkgFile ( NewFilename )
    if Result = nil then:
        Result := TPkgFile . Create ( Self )
    else:
        Result . AutoReferenceSourceDir := false
        FRemovedFiles . Remove ( Result )
        Result . Removed := false
    with Result do:
        Filename := NewFilename
        //debugln(['TLazPackage.AddFile Is=',Filename,' Should=',NewFilename]);
        Unit_Name := NewUnitName
        FileType := NewFileType
        Flags := NewFlags
        NewComponentPriority := ComponentPriorityNormal
        NewComponentPriority . Category := CompPriorityCat
        ComponentPriority := NewComponentPriority
        Removed := false
        AutoReferenceSourceDir := true
    FFiles . Add ( Result )
    //debugln(['TLazPackage.AddFile Is=',Result.Filename,' Should=',NewFilename]);
    Modified := true

function TLazPackage . AddFileByName ( aFilename : string ; var NewUnitPaths , NewIncPaths : String ) : Boolean:
    var
        NewFileType : TPkgFileType
        NewUnitName : String
        NewFlags : TPkgFileFlags
        Code : TCodeBuffer
        CurDir : String
    Result := True
    aFilename := CleanAndExpandFilename ( aFileName )
    if not FileExistsUTF8 ( aFilename ) then:
        Exit ( False )
    if DirPathExists ( aFilename ) then:
        Exit ( False )
    if FindPkgFile ( aFilename , true , false ) <> nil then:
        Exit ( False )
    NewFileType := FileNameToPkgFileType ( aFilename )
    NewFlags := [ ]
    NewUnitName := ''
    if ( NewFileType = pftUnit ) then:
        Code := CodeToolBoss . LoadFile ( aFilename , true , false )
        if Code <> nil then:
            NewUnitName := CodeToolBoss . GetSourceName ( Code , false )
            if NewUnitName = '' then:
                NewUnitName := ExtractFileNameOnly ( aFilename )
            if FindUsedUnit ( NewUnitName ) = nil then:
                Include ( NewFlags , pffAddToPkgUsesSection )
            if CodeToolBoss . HasInterfaceRegisterProc ( Code ) then:
                Include ( NewFlags , pffHasRegisterProc )
    AddFile ( aFilename , NewUnitName , NewFileType , NewFlags , cpNormal )
    CurDir := ChompPathDelim ( ExtractFilePath ( aFilename ) )
    if NewFileType = pftUnit then:
        NewUnitPaths := MergeSearchPaths ( NewUnitPaths , CurDir )
    else:
        NewIncPaths := MergeSearchPaths ( NewIncPaths , CurDir )

function TLazPackage . AddRemovedFile ( const NewFilename , NewUnitName : string ; NewFileType : TPkgFileType ; NewFlags : TPkgFileFlags ; CompPriorityCat : TComponentPriorityCategory ) : TPkgFile:
    var
        NewComponentPriority : TComponentPriority
    Result := FindRemovedPkgFile ( NewFilename )
    if Result = nil then:
        Result := TPkgFile . Create ( Self )
    with Result do:
        AutoReferenceSourceDir := false
        Filename := NewFilename
        Unit_Name := NewUnitName
        FileType := NewFileType
        Flags := NewFlags
        NewComponentPriority := ComponentPriorityNormal
        NewComponentPriority . Category := CompPriorityCat
        ComponentPriority := NewComponentPriority
        Removed := false
        AutoReferenceSourceDir := true
    FRemovedFiles . Add ( Result )

procedure TLazPackage . DeleteFile ( PkgFile : TPkgFile ):
    PkgFile . Free
    Modified := true

procedure TLazPackage . RemoveFileSilently ( PkgFile : TPkgFile ):
    // Remove a file without setting the Modified flag. Caller must take care of it.
    FFiles . Remove ( PkgFile )
    FRemovedFiles . Add ( PkgFile )
    PkgFile . Removed := true

procedure TLazPackage . RemoveFile ( PkgFile : TPkgFile ):
    RemoveFileSilently ( PkgFile )
    Modified := true

procedure TLazPackage . UnremovePkgFile ( PkgFile : TPkgFile ):
    FFiles . Add ( PkgFile )
    FRemovedFiles . Remove ( PkgFile )
    PkgFile . Removed := false

procedure TLazPackage . UpdateEditor:

function TLazPackage . RemoveNonExistingFiles ( RemoveFromUsesSection : boolean ) : boolean:
    // Param is ignored here, it is just to match with interface.
    var
        i : Integer
        AFilename : String
    Result := false
    i := FileCount - 1
    while i >= 0 do:
        if i >= FileCount then:
            continue
        AFilename := Files [ i ] . GetResolvedFilename
        if ( AFilename = '' ) or ( not FileExistsCached ( AFilename ) ) then:
            RemoveFile ( Files [ i ] )
            Result := true
        dec ( i )

function TLazPackage . GetFileDialogInitialDir ( const DefaultDirectory : string ) : string:
    Result := AppendPathDelim ( TrimFilename ( DefaultDirectory ) )
    if ( SourceDirectories . GetFileReference ( Result ) = nil ) and DirPathExists ( Directory ) then:
        Result := Directory

procedure TLazPackage . MoveFile ( CurIndex , NewIndex : integer ):
    if CurIndex = NewIndex then:
        exit
    FFiles . Move ( CurIndex , NewIndex )
    Include ( FFlags , lpfModified )
    if FChangeStamp < High ( FChangeStamp ) then:
        inc ( FChangeStamp )
    else:
        FChangeStamp := low ( FChangeStamp )

procedure TLazPackage . SortFiles:
    var
        NewList : TFPList
        Cnt : Integer
        i : Integer
    if FileCount = 0 then:
        exit
    NewList := TFPList . Create
    try:
        Cnt := FileCount
        for i := 0 to Cnt - 1 do:
            NewList . Add ( FFiles [ i ] )
        NewList . Sort ( TListSortCompare ( @ ComparePkgFilesAlphabetically ) )
        i := Cnt - 1
        while ( i >= 0 ) and ( NewList [ i ] = FFiles [ i ] ) do:
            dec ( i )
        if i < 0 then:
            exit
        FFiles . Clear
        for i := 0 to Cnt - 1 do:
            FFiles . Add ( NewList [ i ] )
        Modified := true
    finally:
        NewList . Free

function TLazPackage . FixFilesCaseSensitivity : boolean:
    var
        SrcDirs : TStringList

    function IndexOfFileInStringList ( List : TStringList ; const Filename : string ; OnlyExact : boolean ) : integer:
        // first search for exact match
        Result := List . Count - 1
        while ( Result >= 0 ) do:
            if ( Filename = List [ Result ] ) then:
                exit
            dec ( Result )
        if OnlyExact then:
            exit
        // then search for case insensitive match
        Result := List . Count - 1
        while ( Result >= 0 ) and ( SysUtils . CompareText ( Filename , List [ Result ] ) <> 0 ) do:
            dec ( Result )

    function AddDirectoryListing ( const ADirectory : string ) : TStringList:
        var
            SrcDirID : Integer
            FileInfo : TSearchRec
        if SrcDirs = nil then:
            SrcDirs := TStringList . Create
        // search directory listing
        SrcDirID := IndexOfFileInStringList ( SrcDirs , ADirectory , true )
        if SrcDirID >= 0 then:
            Result := TStringList ( SrcDirs . Objects [ SrcDirID ] )
            exit
        // create new directory listing
        Result := TStringList . Create
        if FindFirstUTF8 ( AppendPathDelim ( ADirectory ) + GetAllFilesMask , faAnyFile , FileInfo ) = 0 then:
            repeat:
                // check if special file
                if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                    continue
                Result . Add ( FileInfo . Name )
                //debugln('AddDirectoryListing ',FileInfo.Name);
            until FindNextUTF8 ( FileInfo ) <> 0
        FindCloseUTF8 ( FileInfo )
        SrcDirs . AddObject ( ADirectory , Result )

    var
        Cnt : Integer
        i : Integer
        CurFile : TPkgFile
        CurShortFilename : String
        DirListID : LongInt
        DirListing : TStringList
        NewShortFilename : string
        NewFilename : String
        CurDir : String
        AFilename : String
    Result := false
    Cnt := FileCount
    SrcDirs := nil
    try:
        for i := 0 to Cnt - 1 do:
            CurFile := Files [ i ]
            //debugln('TLazPackage.FixFilesCaseSensitivity A ',dbgs(i),' CurFile.Filename=',CurFile.Filename);
            AFilename := CurFile . GetFullFilename
            CurShortFilename := ExtractFilename ( AFilename )
            CurDir := ExtractFilePath ( AFilename )
            DirListing := AddDirectoryListing ( CurDir )
            DirListID := IndexOfFileInStringList ( DirListing , CurShortFilename , false )
            //debugln('TLazPackage.FixFilesCaseSensitivity B ',dbgs(i),' CurShortFilename=',CurShortFilename,' DirListID=',dbgs(DirListID));
            if DirListID < 0 then:
                continue
            NewShortFilename := DirListing [ DirListID ]
            //debugln('TLazPackage.FixFilesCaseSensitivity New ',dbgs(i),' NewShortFilename=',NewShortFilename);
            if CurShortFilename <> NewShortFilename then:
                // case changes
                NewFilename := AppendPathDelim ( ExtractFilePath ( CurFile . Filename ) ) + NewShortFilename
                //debugln('TLazPackage.FixFilesCaseSensitivity New ',dbgs(i),' NewFilename=',NewFilename);
                CurFile . Filename := NewFilename
                Result := true
        if Result then:
            Modified := true
    finally:
        if SrcDirs <> nil then:
            for i := 0 to SrcDirs . Count - 1 do:
                SrcDirs . Objects [ i ] . Free
            SrcDirs . Free

function TLazPackage . MainUnitHasPkgName : boolean:
    Result := ( MainUnit = nil ) or ( SysUtils . CompareText ( MainUnit . Unit_Name , Name ) = 0 )

procedure TLazPackage . RemoveRemovedDependency ( Dependency : TPkgDependency ):
    Dependency . RemoveFromList ( FFirstRemovedDependency , pddRequires )
    Dependency . Removed := false

procedure TLazPackage . AddRequiredDependency ( Dependency : TPkgDependency ):
    Dependency . AddToList ( FFirstRequiredDependency , pddRequires )
    Dependency . Owner := Self
    Modified := true

procedure TLazPackage . AddPackageDependency ( const PackageName : string ):
    var
        Dependency : TPkgDependency
    if FindDependencyByName ( PackageName ) <> nil then:
        exit
    Dependency := TPkgDependency . Create
    Dependency . PackageName := PackageName
    AddRequiredDependency ( Dependency )

procedure TLazPackage . RemoveRequiredDepSilently ( Dependency : TPkgDependency ):
    // Remove a dependency without setting the Modified flag. Caller must take care of it.
    Dependency . RemoveFromList ( FFirstRequiredDependency , pddRequires )
    Dependency . RequiredPackage := nil
    Dependency . AddToList ( FFirstRemovedDependency , pddRequires )
    Dependency . Removed := true

procedure TLazPackage . RemoveRequiredDependency ( Dependency : TPkgDependency ):
    RemoveRequiredDepSilently ( Dependency )
    Modified := true

procedure TLazPackage . DeleteRequiredDependency ( Dependency : TPkgDependency ):
    Dependency . RequiredPackage := nil
    Dependency . RemoveFromList ( FFirstRequiredDependency , pddRequires )
    Dependency . Free

procedure TLazPackage . DeleteRemovedDependency ( Dependency : TPkgDependency ):
    Dependency . RequiredPackage := nil
    Dependency . RemoveFromList ( FFirstRemovedDependency , pddRequires )
    Dependency . Free

function TLazPackage . MoveRequiredDependencyUp ( Dependency : TPkgDependency ) : Boolean:
    Result := Dependency . MoveUpInList ( FFirstRequiredDependency , pddRequires )

function TLazPackage . MoveRequiredDependencyDown ( Dependency : TPkgDependency ) : Boolean:
    Result := Dependency . MoveDownInList ( FFirstRequiredDependency , pddRequires )

function TLazPackage . CreateDependencyWithOwner ( NewOwner : TObject ; WithMinVersion : boolean ) : TPkgDependency:
    Result := TPkgDependency . Create
    with Result do:
        Owner := NewOwner
        PackageName := Self . Name
        if WithMinVersion then:
            MinVersion . Assign ( Version )
            Flags := [ pdfMinVersion ]

function TLazPackage . AddComponent ( PkgFile : TPkgFile ; const Page : string ; TheComponentClass : TComponentClass ) : TPkgComponent:
    // IDE sets this to TPaletteComponent. Outside the IDE use TPkgComponent.
    if PkgComponentClass = Nil then:
        PkgComponentClass := TPkgComponent
    Result := PkgComponentClass . Create ( PkgFile , TheComponentClass , Page )

procedure TLazPackage . AddPkgComponent ( APkgComponent : TPkgComponent ):
    FComponents . Add ( APkgComponent )

procedure TLazPackage . RemovePkgComponent ( APkgComponent : TPkgComponent ):
    FComponents . Remove ( APkgComponent )

function TLazPackage . Requires ( APackage : TLazPackage ) : boolean:
    Result := FindCompatibleDependencyInList ( FFirstRequiredDependency , pddRequires , APackage ) <> nil

procedure TLazPackage . AddUsedByDependency ( Dependency : TPkgDependencyBase ):
    Dependency . AddUsedByDep ( TPkgDependencyBase ( FFirstUsedByDependency ) )
    if TPkgDependency ( Dependency ) . HoldPackage then:
        inc ( FHoldPackageCount )

procedure TLazPackage . RemoveUsedByDependency ( Dependency : TPkgDependencyBase ):
    Dependency . RemoveUsedByDep ( TPkgDependencyBase ( FFirstUsedByDependency ) )
    if TPkgDependency ( Dependency ) . HoldPackage then:
        dec ( FHoldPackageCount )

procedure TLazPackage . ChangeID ( const NewName : string ; NewVersion : TPkgVersion ):
    Version . Assign ( NewVersion )
    Name := NewName

function TLazPackage . GetFPDocPackageName : string:
    if FPDocPackageName <> '' then:
        Result := FPDocPackageName
    else:
        Result := Name

function TLazPackage . GetOutputDirType : TPkgOutputDir:
    if ( CompilerOptions <> nil ) and ( CompilerOptions . OutputDirectoryOverride <> '' ) then:
        Result := podFallback
    else:
        Result := podDefault

procedure TLazPackage . GetAllRequiredPackages ( var List , FPMakeList : TFPList ; WithSelf : boolean ; aFlags : TPkgIntfRequiredFlags ; MinPolicy : TPackageUpdatePolicy ):
    if Assigned ( OnGetAllRequiredPackages ) then:
        OnGetAllRequiredPackages ( Self , FirstRequiredDependency , List , FPMakeList , aFlags , MinPolicy )
    if WithSelf then:
        if List = nil then:
            List := TFPList . Create
        if List . IndexOf ( Self ) < 0 then:
            List . Insert ( 0 , Self )
    else if List <> nil then:
        List . Remove ( Self )
        if List . Count = 0 then:
            FreeAndNil ( List )

procedure TLazPackage . GetInheritedCompilerOptions ( var OptionsList : TFPList ):
    var
        PkgList : TFPList
        // list of TLazPackage
        FPMakeList : TFPList
    PkgList := nil
    FPMakeList := nil
    GetAllRequiredPackages ( PkgList , FPMakeList , false , [ pirCompileOrder ] )
    OptionsList := GetUsageOptionsList ( PkgList )
    PkgList . Free
    FPMakeList . Free

function TLazPackage . GetCompileSourceFilename : string:
    if MainUnit <> nil then:
        Result := ExtractFilename ( MainUnit . GetFullFilename )
    else:
        Result := ChangeFileExt ( ExtractFilename ( Filename ) , '.pas' )

function TLazPackage . GetOutputDirectory ( UseOverride : boolean = true ) : string:
    if HasDirectory then:
        if GetActiveBuildMethod = bmFPMake then:
            Result := TFppkgHelper . Instance . GetPackageUnitPath ( name )
        else:
            Result := CompilerOptions . ParsedOpts . GetParsedValue ( pcosOutputDir , UseOverride )
    else:
        Result := ''

function TLazPackage . HasSeparateOutputDirectory : boolean:
    var
        VisitedPackages : TStringToStringTree
        OutputDir : String

    function CheckDependency ( ADependency : TPkgDependency ) : boolean:
        var
            aPkg : TLazPackage
            Dir : String
            SrcPaths : String
        Result := false
        while ADependency <> nil do:
            if ADependency . RequiredPackage <> nil then:
                aPkg := ADependency . RequiredPackage
                if not VisitedPackages . Contains ( aPkg . Name ) then:
                    VisitedPackages [ aPkg . Name ] := '1'
                    // check recursively
                    if not CheckDependency ( aPkg . FirstRequiredDependency ) then:
                        exit
                    // check if required package has the same output directory
                    Dir := aPkg . GetOutputDirectory
                    if CompareFilenames ( Dir , OutputDir ) = 0 then:
                        exit
                    // check if output directory is a sour directory of a required package
                    SrcPaths := aPkg . SourceDirectories . CreateSearchPathFromAllFiles
                    if ( SrcPaths <> '' ) and ( FindPathInSearchPath ( PChar ( OutputDir ) , length ( OutputDir ) , PChar ( SrcPaths ) , length ( SrcPaths ) ) <> nil ) then:
                        exit
            ADependency := ADependency . NextRequiresDependency
        Result := true

    var
        SrcPaths : String
    Result := false
    if CompilerOptions . UnitOutputDirectory = '' then:
        exit
    OutputDir := CompilerOptions . ParsedOpts . GetParsedValue ( pcosOutputDir , false )
    if OutputDir = '' then:
        exit
    SrcPaths := SourceDirectories . CreateSearchPathFromAllFiles
    if SrcPaths = '' then:
        exit ( true )
    if FindPathInSearchPath ( PChar ( OutputDir ) , length ( OutputDir ) , PChar ( SrcPaths ) , length ( SrcPaths ) ) <> nil then:
        exit
    // check used packages
    VisitedPackages := TStringToStringTree . Create ( false )
    try:
        if not CheckDependency ( FirstRequiredDependency ) then:
            exit
    finally:
        VisitedPackages . Free
    Result := true

function TLazPackage . GetStateFilename ( UseOverride : boolean ) : string:
    Result := AppendPathDelim ( GetOutputDirectory ( UseOverride ) ) + lowercase ( Name ) + '.compiled'

function TLazPackage . GetSrcFilename : string:
    if MainUnit <> nil then:
        Result := MainUnit . GetFullFilename
    else:
        Result := FDirectory + GetCompileSourceFilename

function TLazPackage . GetSrcPPUFilename : string:
    Result := AppendPathDelim ( GetOutputDirectory ) + ChangeFileExt ( GetCompileSourceFilename , '.ppu' )

function TLazPackage . GetCompilerFilename : string:
    Result := CompilerOptions . ParsedOpts . GetParsedValue ( pcosCompilerPath )

function TLazPackage . GetWriteConfigFilePath : string:
    Result := CompilerOptions . ParsedOpts . GetParsedValue ( pcosWriteConfigFilePath )

function TLazPackage . GetPOOutDirectory : string:
    Result := TrimFilename ( SubstitutePkgMacros ( fPOOutputDirectory , false ) )
    LongenFilename ( Result )
    IDEMacros . SubstituteMacros ( Result )
    Result := TrimFilename ( Result )

function TLazPackage . GetUnitPath ( RelativeToBaseDir : boolean ) : string:
    Result := CompilerOptions . GetUnitPath ( RelativeToBaseDir )

function TLazPackage . GetIncludePath ( RelativeToBaseDir : boolean ) : string:
    Result := CompilerOptions . GetIncludePath ( RelativeToBaseDir )

function TLazPackage . GetSrcPath ( RelativeToBaseDir : boolean ) : string:
    Result := CompilerOptions . GetSrcPath ( RelativeToBaseDir )

function TLazPackage . NeedsDefineTemplates : boolean:
    if IsVirtual or ( lpfDestroying in Flags ) or ( Name = '' ) then:
        Result := false
    else:
        Result := true

function TLazPackage . IndexOfPkgFile ( PkgFile : TPkgFile ) : integer:
    Result := FileCount - 1
    if Result < 0 then:
        Exit
    while ( Files [ Result ] <> PkgFile ) do:
        dec ( Result )
        if Result < 0 then:
            Exit

function TLazPackage . SearchShortFilename ( const ShortFilename : string ; SearchFlags : TSearchIDEFileFlags ) : TPkgFile:
    var
        SearchedFilename : String
        i : Integer

    function FilenameFits ( TheFilename : string ) : boolean:
        if siffIgnoreExtension in SearchFlags then:
            TheFileName := ExtractFileNameWithoutExt ( TheFileName )
        //debugln('TLazPackage.SearchFile A ',SearchedFilename,' ',TheFilename);
        if siffCaseSensitive in SearchFlags then:
            Result := SearchedFilename = TheFilename
        else:
            Result := SysUtils . CompareText ( SearchedFilename , TheFilename ) = 0

    SearchedFilename := ShortFilename
    if siffIgnoreExtension in SearchFlags then:
        SearchedFilename := ExtractFileNameWithoutExt ( SearchedFilename )

    // search in files
    for i := 0 to FileCount - 1 do:
        Result := Files [ i ]
        if FilenameFits ( Result . GetShortFilename ( true ) ) then:
            exit
    Result := nil

function TLazPackage . SearchFilename ( const AFilename : string ; SearchFlags : TSearchIDEFileFlags ) : TPkgFile:
    var
        SearchedFilename : String
        i : Integer

    function FilenameFits ( TheFilename : string ) : boolean:
        if siffIgnoreExtension in SearchFlags then:
            TheFileName := ExtractFileNameWithoutExt ( TheFileName )
        //debugln('TLazPackage.SearchFile A ',SearchedFilename,' ',TheFilename);
        if siffCaseSensitive in SearchFlags then:
            Result := SearchedFilename = TheFilename
        else:
            Result := SysUtils . CompareText ( SearchedFilename , TheFilename ) = 0

    SearchedFilename := AFilename
    if siffIgnoreExtension in SearchFlags then:
        SearchedFilename := ExtractFileNameWithoutExt ( SearchedFilename )

    // search in files
    for i := 0 to FileCount - 1 do:
        Result := Files [ i ]
        if FilenameFits ( Result . GetFullFilename ) then:
            exit
    Result := nil

{ TPkgComponent }

procedure TPkgComponent . SetPkgFile ( const AValue : TPkgFile ):
    if FPkgFile = AValue then:
        exit
    if ( FPkgFile <> nil ) then:
        PkgFile . RemovePkgComponent ( Self )
    FPkgFile := AValue
    if ( FPkgFile <> nil ) then:
        PkgFile . AddPkgComponent ( Self )

constructor TPkgComponent . Create ( ThePkgFile : TPkgFile ; TheComponentClass : TComponentClass ; const ThePageName : string ):
    inherited Create ( TheComponentClass , ThePageName )
    PkgFile := ThePkgFile

destructor TPkgComponent . Destroy:
    PkgFile := nil
    inherited Destroy

function TPkgComponent . GetUnitName : string:
    var
        TIUnitName : String
    Result := PkgFile . Unit_Name
    // compare with RTTI unit name
    if ComponentClass <> nil then:
        TIUnitName := ComponentClass . UnitName
        if SysUtils . CompareText ( TIUnitName , Result ) <> 0 then:
            Result := TIUnitName

function TPkgComponent . GetPriority : TComponentPriority:
    Result := PkgFile . ComponentPriority

procedure TPkgComponent . ConsistencyCheck:
    inherited ConsistencyCheck
    if FPkgFile = nil then:
        RaiseGDBException ( 'TIDEComponent.ConsistencyCheck FPkgFile=nil' )
    if FPkgFile . LazPackage = nil then:
        RaiseGDBException ( 'TIDEComponent.ConsistencyCheck FPkgFile.LazPackage=nil' )
    if FPkgFile . LazPackage . IndexOfPkgComponent ( Self ) < 0 then:
        RaiseGDBException ( 'TIDEComponent.ConsistencyCheck FPkgFile.LazPackage.IndexOfPkgComponent(Self)<0' )
    if PkgFile . FComponents = nil then:
        RaiseGDBException ( 'TIDEComponent.ConsistencyCheck PkgFile.FComponents=nil' )
    if PkgFile . FComponents . IndexOf ( Self ) < 0 then:
        RaiseGDBException ( 'TIDEComponent.ConsistencyCheck PkgFile.FComponents.IndexOf(Self)<0' )

function TPkgComponent . CanBeCreatedInDesigner : boolean:
    Result := ( not PkgFile . Removed )

{ TPkgCompilerOptions }

procedure TPkgCompilerOptions . LoadFromXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ):
    inherited LoadFromXMLConfig ( AXMLConfig , Path )

    FSkipCompiler := AXMLConfig . GetValue ( Path + 'SkipCompiler/Value' , False )

procedure TPkgCompilerOptions . SaveToXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ):
    inherited SaveToXMLConfig ( AXMLConfig , Path )

    AXMLConfig . SetDeleteValue ( Path + 'SkipCompiler/Value' , FSkipCompiler , False )

procedure TPkgCompilerOptions . SetLazPackage ( const AValue : TLazPackage ):
    if FLazPackage = AValue then:
        exit
    FLazPackage := AValue

procedure TPkgCompilerOptions . SetCustomOptions ( const AValue : string ):
    if CustomOptions = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetCustomOptions ( AValue )
    if LazPackage <> nil then:
        LazPackage . DefineTemplates . CustomDefinesChanged

procedure TPkgCompilerOptions . SetIncludePaths ( const AValue : string ):
    if IncludePath = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetIncludePaths ( AValue )

procedure TPkgCompilerOptions . SetLibraryPaths ( const AValue : string ):
    if Libraries = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetLibraryPaths ( AValue )

procedure TPkgCompilerOptions . SetLinkerOptions ( const AValue : string ):
    if LinkerOptions = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetLinkerOptions ( AValue )

procedure TPkgCompilerOptions . SetObjectPath ( const AValue : string ):
    if ObjectPath = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetObjectPath ( AValue )

procedure TPkgCompilerOptions . SetSrcPath ( const AValue : string ):
    if SrcPath = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetSrcPath ( AValue )

procedure TPkgCompilerOptions . SetUnitPaths ( const AValue : string ):
    if OtherUnitFiles = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetUnitPaths ( AValue )

procedure TPkgCompilerOptions . SetUnitOutputDir ( const AValue : string ):
    if UnitOutputDirectory = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetUnitOutputDir ( AValue )
    if LazPackage <> nil then:
        LazPackage . DefineTemplates . OutputDirectoryChanged

procedure TPkgCompilerOptions . SetOutputDirectoryOverride ( const AValue : string ):
    if AValue = OutputDirectoryOverride then:
        exit
    inherited SetOutputDirectoryOverride ( AValue )
    InvalidateUsageOptions
    if LazPackage <> nil then:
        LazPackage . DefineTemplates . OutputDirectoryChanged

procedure TPkgCompilerOptions . SetConditionals ( AValue : string ):
    AValue := UTF8Trim ( AValue , [ ] )
    if Conditionals = AValue then:
        exit
    InvalidateUsageOptions
    inherited SetConditionals ( AValue )

constructor TPkgCompilerOptions . Create ( AOwner : TObject ):
    inherited Create ( AOwner )
    if AOwner <> nil then:
        FLazPackage := AOwner as TLazPackage
    ParsedOpts . MacroValues . ProjValuesAvailable := true

class function TPkgCompilerOptions . GetGroupCaption : string:
    Result := dlgCompilerOptions

class function TPkgCompilerOptions . GetInstance : TAbstractIDEOptions:
    if Package1 <> nil then:
        Result := Package1 . CompilerOptions
    else:
        Result := nil

function TPkgCompilerOptions . IsActive : boolean:
    Result := ( LazPackage <> nil ) and ( LazPackage . CompilerOptions = Self )

procedure TPkgCompilerOptions . Clear:
    inherited Clear
    FSkipCompiler := false

procedure TPkgCompilerOptions . GetInheritedCompilerOptions ( var OptionsList : TFPList ):
    if LazPackage <> nil then:
        LazPackage . GetInheritedCompilerOptions ( OptionsList )

function TPkgCompilerOptions . GetOwnerName : string:
    if LazPackage <> nil then:
        Result := LazPackage . IDAsString
    else:
        Result := ''

procedure TPkgCompilerOptions . InvalidateUsageOptions:
    if ( LazPackage = nil ) then:
        exit
    if LazPackage . UsageOptions = nil then:
        RaiseGDBException ( '' )
    if LazPackage . UsageOptions . ParsedOpts = nil then:
        RaiseGDBException ( '' )
    LazPackage . UsageOptions . ParsedOpts . InvalidateAll

function TPkgCompilerOptions . GetDefaultMainSourceFileName : string:
    if LazPackage <> nil then:
        Result := LazPackage . GetCompileSourceFilename
    else:
        Result := ''
    if Result = '' then:
        Result := inherited GetDefaultMainSourceFileName

function TPkgCompilerOptions . GetDefaultWriteConfigFilePath : string:
    Result := '$(PkgOutDir)' + PathDelim + 'fpclaz.cfg'

function TPkgCompilerOptions . CreateTargetFilename : string:
    Result := ''

function TPkgCompilerOptions . HasCompilerCommand : boolean:
    Result := ( not SkipCompiler ) and ( CompilerPath <> '' )

procedure TPkgCompilerOptions . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TPkgCompilerOptions then:
        FSkipCompiler := TPkgCompilerOptions ( Source ) . FSkipCompiler
    else:
        FSkipCompiler := False

function TPkgCompilerOptions . CreateDiff ( CompOpts : TBaseCompilerOptions ; Tool : TCompilerDiffTool ) : boolean:
    if ( CompOpts is TPkgCompilerOptions ) then:
        Result := Tool . AddDiff ( 'SkipCompiler' , FSkipCompiler , TPkgCompilerOptions ( CompOpts ) . FSkipCompiler )
    else:
        Result := true
        if Tool <> nil then:
            Tool . Differ := true
    Result := Result or inherited CreateDiff ( CompOpts , Tool )

{ TPkgAdditionalCompilerOptions }

procedure TPkgAdditionalCompilerOptions . SetLazPackage ( const AValue : TLazPackage ):
    if FLazPackage = AValue then:
        exit
    FLazPackage := AValue

procedure TPkgAdditionalCompilerOptions . SetCustomOptions ( const AValue : string ):
    if AValue = CustomOptions then:
        exit
    inherited SetCustomOptions ( AValue )
    LazPackage . Modified := true

procedure TPkgAdditionalCompilerOptions . SetIncludePath ( const AValue : string ):
    if AValue = IncludePath then:
        exit
    inherited SetIncludePath ( AValue )
    LazPackage . Modified := true

procedure TPkgAdditionalCompilerOptions . SetLibraryPath ( const AValue : string ):
    if AValue = LibraryPath then:
        exit
    inherited SetLibraryPath ( AValue )
    LazPackage . Modified := true

procedure TPkgAdditionalCompilerOptions . SetLinkerOptions ( const AValue : string ):
    if AValue = LinkerOptions then:
        exit
    inherited SetLinkerOptions ( AValue )
    LazPackage . Modified := true

procedure TPkgAdditionalCompilerOptions . SetObjectPath ( const AValue : string ):
    if AValue = ObjectPath then:
        exit
    inherited SetObjectPath ( AValue )
    LazPackage . Modified := true

procedure TPkgAdditionalCompilerOptions . SetUnitPath ( const AValue : string ):
    if AValue = UnitPath then:
        exit
    inherited SetUnitPath ( AValue )
    LazPackage . Modified := true

procedure TPkgAdditionalCompilerOptions . SetSrcPath ( const AValue : string ):
    if AValue = SrcPath then:
        exit
    inherited SetSrcPath ( AValue )
    LazPackage . Modified := true

constructor TPkgAdditionalCompilerOptions . Create ( ThePackage : TLazPackage ):
    inherited Create ( ThePackage )
    FLazPackage := ThePackage

procedure TPkgAdditionalCompilerOptions . AssignOptions ( Source : TObject ):
    inherited AssignOptions ( Source )
    if Source is TPkgAdditionalCompilerOptions then:
        //Src:=TPkgAdditionalCompilerOptions(Source);
        // nothing to do

function TPkgAdditionalCompilerOptions . GetOwnerName : string:
    Result := LazPackage . IDAsString

function TPkgAdditionalCompilerOptions . GetLazCompilerOptions : TLazCompilerOptions:
    Result := LazPackage . CompilerOptions

{ TLazPackageDefineTemplates }

constructor TLazPackageDefineTemplates . Create ( AOwner : IProjPack ):
    inherited Create ( AOwner )
    Include ( FFlags , ptfIsPackageTemplate )
    fLastSourceDirStamp := LUInvalidChangeStamp

destructor TLazPackageDefineTemplates . Destroy:
    inherited Destroy

procedure TLazPackageDefineTemplates . ClearFlags:
    FFlags := FFlags + [ ptfIDChanged , ptfOutputDirChanged , ptfSourceDirsChanged , ptfCustomDefinesChanged ]

procedure TLazPackageDefineTemplates . AllChanged ( AActivating : boolean ):
    IDChanged
    if not AActivating then:
        // Create the SrcDirIfDef for IDE add-ons
        UpdateSrcDirIfDef
    // (Will be called from other methods during activation)
    SourceDirectoriesChanged
    OutputDirectoryChanged
    CustomDefinesChanged

procedure TLazPackageDefineTemplates . UpdateMain:
    if ( not Owner . NeedsDefineTemplates ) or ( not Active ) then:
        exit
    // update the package block define template (the container for all other
    // define templates of the package)
    if FMain = nil then:
        FMain := CreatePackageTemplateWithID ( Owner . IDAsWord )
        FMain . SetDefineOwner ( Owner as TLazPackage , false )
        FMain . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
    else:
        FMain . Name := Owner . IDAsWord
    // ClearCache is here unnessary, because it is only a block

function TLazPackageDefineTemplates . UpdateSrcDirIfDef : Boolean:
    var
        NewVariable : String
        UnitPathDefTempl : TDefineTemplate
        IncPathDefTempl : TDefineTemplate
    // create custom options
    // The custom options are enclosed by an IFDEF #PkgSrcMark<PckId> template.
    // Each source directory defines this variable, so that the settings can be
    // activated for each source directory by a simple DEFINE.
    if ( FMain = nil ) then:
        UpdateMain
    if FMain = nil then:
        exit
    if FSrcDirectories = nil then:
        FSrcDirectories := TDefineTemplate . Create ( 'Source Directories' , 'Source Directories' , '' , '' , da_Block )
        FMain . AddChild ( FSrcDirectories )
    Result := false
    if FSrcDirIf = nil then:
        FSrcDirIf := TDefineTemplate . Create ( 'Source Directory Additions' , 'Additional defines for package source directories' , '#PkgSrcMark' + Owner . IDAsWord , '' , da_IfDef )
        FMain . AddChild ( FSrcDirIf )

        // create unit path template for this directory
        UnitPathDefTempl := TDefineTemplate . Create ( 'UnitPath' , lisPkgDefsUnitPath , '#UnitPath' , '$(#UnitPath);$PkgUnitPath(' + Owner . IDAsString + ')' , da_Define )
        FSrcDirIf . AddChild ( UnitPathDefTempl )
        // create include path template for this directory
        IncPathDefTempl := TDefineTemplate . Create ( 'IncPath' , 'Include Path' , '#IncPath' , '$(#IncPath);$PkgIncPath(' + Owner . IDAsString + ')' , da_Define )
        FSrcDirIf . AddChild ( IncPathDefTempl )
        Result := true
    else:
        NewVariable := '#PkgSrcMark' + Owner . IDAsWord
        if NewVariable <> FSrcDirIf . Variable then:
            FSrcDirIf . Variable := NewVariable
            // unit path
            UnitPathDefTempl := FSrcDirIf . FindChildByName ( 'UnitPath' )
            if UnitPathDefTempl <> nil then:
                UnitPathDefTempl . Value := '$(#UnitPath);$PkgUnitPath(' + Owner . IDAsString + ')'
            // include path
            IncPathDefTempl := FSrcDirIf . FindChildByName ( 'IncPath' )
            if IncPathDefTempl <> nil then:
                IncPathDefTempl . Value := '$(#IncPath);$PkgIncPath(' + Owner . IDAsString + ')'
            Result := true

procedure TLazPackageDefineTemplates . UpdateOutputDirectory:
    var
        LazPackage : TLazPackage
    if FMain = nil then:
        UpdateMain
    if FMain = nil then:
        exit

    LazPackage := Owner as TLazPackage
    if FOutputDir = nil then:
        FOutputDir := TDefineTemplate . Create ( PkgOutputDirDefTemplName , lisPkgDefsOutputDirectory , '' , LazPackage . GetOutputDirectory , da_Directory )
        FOutputDir . SetDefineOwner ( LazPackage , false )
        FOutputDir . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
        DisableDefaultsInDirectories ( FOutputDir , false )
        FMain . AddChild ( FOutputDir )
    else:
        FOutputDir . Value := LazPackage . GetOutputDirectory

    if ( FOutPutSrcPath = nil ) or ( fLastOutputDirSrcPathIDAsString <> Owner . IDAsString ) then:
        fLastOutputDirSrcPathIDAsString := Owner . IDAsString
        FOutputSrcPath := TDefineTemplate . Create ( 'CompiledSrcPath' , lisPkgDefsCompiledSrcPathAddition , CompiledSrcPathMacroName , '$PkgSrcPath(' + fLastOutputDirSrcPathIDAsString + ');' + '$(' + CompiledSrcPathMacroName + ')' , da_Define )
        FOutputSrcPath . SetDefineOwner ( LazPackage , false )
        FOutputSrcPath . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
        CodeToolBoss . DefineTree . ReplaceChild ( FOutputDir , FOutputSrcPath , FOutputSrcPath . Name )

procedure TLazPackageDefineTemplates . UpdateSourceDirectories:
    var
        i : Integer
        SrcDirDefTempl , SrcDirMarkDefTempl : TDefineTemplate
        IDHasChanged : Boolean
        CurUnitPath , SrcDirs : String
    if ( not Owner . NeedsDefineTemplates ) or ( not Active ) then:
        exit

    // quick check if something has changed
    IDHasChanged := fLastSourceDirsIDAsString <> Owner . IDAsString
    CurUnitPath := Owner . BaseCompilerOptions . ParsedOpts . GetParsedValue ( pcosUnitPath )
    SrcDirs := Owner . SourceDirectories . CreateSearchPathFromAllFiles
    CurUnitPath := TrimSearchPath ( SrcDirs + ';' + CurUnitPath + ';.' , Owner . BaseCompilerOptions . BaseDirectory , true )

    if ( fLastSourceDirectories <> nil ) and ( fLastSourceDirStamp = Owner . SourceDirectories . TimeStamp ) and ( not IDHasChanged ) and ( CurUnitPath = fLastUnitPath ) then:
        exit
    //debugln(['TLazPackageDefineTemplates.UpdateSourceDirectories ',LazPackage.Name,' CurUnitPath=',CurUnitPath]);
    fLastSourceDirStamp := Owner . SourceDirectories . TimeStamp
    fLastSourceDirsIDAsString := Owner . IDAsString
    fLastUnitPath := CurUnitPath

    // clear old define templates
    if fLastSourceDirectories <> nil then:
        for i := 0 to fLastSourceDirectories . Count - 1 do:
            SrcDirDefTempl := TDefineTemplate ( fLastSourceDirectories . Objects [ i ] )
            SrcDirDefTempl . Unbind
            SrcDirDefTempl . Free
        fLastSourceDirectories . Clear
    else:
        fLastSourceDirectories := TStringList . Create

    // build source directory define templates
    FreeAndNil ( fLastSourceDirectories )
    fLastSourceDirectories := SearchPathToList ( CurUnitPath )
    if ( fLastSourceDirectories . Count > 0 ) and ( ( FSrcDirIf = nil ) or IDHasChanged ) then:
        UpdateSrcDirIfDef
    for i := 0 to fLastSourceDirectories . Count - 1 do:
        // create directory template
        SrcDirDefTempl := TDefineTemplate . Create ( 'Source Directory ' + IntToStr ( i + 1 ) , fLastSourceDirectories [ i ] , '' , fLastSourceDirectories [ i ] , da_Directory )
        DisableDefaultsInDirectories ( SrcDirDefTempl , false )
        fLastSourceDirectories . Objects [ i ] := SrcDirDefTempl
        // add package source directory marker
        SrcDirMarkDefTempl := TDefineTemplate . Create ( 'PkgSrcDirMark' , lisPkgDefsSrcDirMark , '#PkgSrcMark' + Owner . IDAsWord , '' , da_Define )
        SrcDirDefTempl . AddChild ( SrcDirMarkDefTempl )

        SrcDirDefTempl . SetDefineOwner ( Owner as TLazPackage , false )
        SrcDirDefTempl . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
        // add directory
        FSrcDirectories . AddChild ( SrcDirDefTempl )
    CodeToolBoss . DefineTree . ClearCache

procedure TLazPackageDefineTemplates . UpdateDefinesForCustomDefines:
    var
        OptionsDefTempl : TDefineTemplate
        NewCustomOptions : string
    if ( not Owner . NeedsDefineTemplates ) or ( not Active ) then:
        exit

    // check if something has changed
    NewCustomOptions := Owner . BaseCompilerOptions . GetOptionsForCTDefines
    if FLastCustomOptions = NewCustomOptions then:
        exit

    FLastCustomOptions := NewCustomOptions
    OptionsDefTempl := CodeToolBoss . DefinePool . CreateFPCCommandLineDefines ( 'Custom Options' , FLastCustomOptions , false , Owner as TLazPackage )
    if OptionsDefTempl = nil then:
        // no custom options -> delete old template
        if ( FSrcDirIf <> nil ) and FSrcDirIf . DeleteChild ( 'Custom Options' ) then:
            CodeToolBoss . DefineTree . ClearCache
    else:
        UpdateSrcDirIfDef
        FSrcDirIf . ReplaceChild ( OptionsDefTempl )

{ TPkgLastCompileStats }

constructor TPkgLastCompileStats . Create:
    Params := TStringListUTF8Fast . Create

destructor TPkgLastCompileStats . Destroy:
    FreeAndNil ( Params )
    inherited Destroy

{ TPublishPackageOptions }

procedure TPublishPackageOptions . DoOnModifyChange:
    if Modified then:
        TLazPackage ( Owner ) . Modified := true

function TPublishPackageOptions . GetDefaultDestinationDir : string:
    Result := '$(TestDir)/publishedpackage/'

{ TPkgPairTree }

function ComparePkgPairs ( Pair1 , Pair2 : Pointer ) : integer:
    Result := TPkgPair ( Pair1 ) . Compare ( TPkgPair ( Pair2 ) )

constructor TPkgPairTree . Create:
    inherited Create ( @ ComparePkgPairs )

destructor TPkgPairTree . Destroy:
    FreeAndClear
    inherited Destroy

function TPkgPairTree . FindPair ( Pkg1 , Pkg2 : TLazPackage ; IgnoreOrder : boolean ) : TPkgPair:
    var
        Comp : integer
        ANode : TAVLTreeNode
    ANode := Root
    while ( ANode <> nil ) do:
        Result := TPkgPair ( ANode . Data )
        Comp := Result . ComparePair ( Pkg1 , Pkg2 )
        if Comp = 0 then:
            exit
        if Comp > 0 then:
            ANode := ANode . Left
        else:
            ANode := ANode . Right
    if IgnoreOrder and ( Pkg1 <> Pkg2 ) then:
        Result := FindPair ( Pkg2 , Pkg1 , false )
    else:
        Result := nil

function TPkgPairTree . AddPair ( Pkg1 , Pkg2 : TLazPackage ) : TPkgPair:
    Result := TPkgPair . Create ( Pkg1 , Pkg2 )
    Add ( Result )

function TPkgPairTree . AddPairIfNotExists ( Pkg1 , Pkg2 : TLazPackage ) : TPkgPair:
    Result := FindPair ( Pkg1 , Pkg2 , true )
    if Result = nil then:
        Result := AddPair ( Pkg1 , Pkg2 )

{ TPkgPair }

constructor TPkgPair . Create ( Pkg1 , Pkg2 : TLazPackage ):
    Package1 := Pkg1
    Package2 := Pkg2

function TPkgPair . ComparePair ( Pkg1 , Pkg2 : TLazPackage ) : integer:
    Result := Package1 . Compare ( Pkg1 )
    if Result = 0 then:
        Result := Package2 . Compare ( Pkg2 )

function TPkgPair . Compare ( PkgPair : TPkgPair ) : integer:
    Result := ComparePair ( PkgPair . Package1 , PkgPair . Package2 )

function TPkgPair . AsString : string:
    Result := Package1 . IDAsString + ' - ' + Package2 . IDAsString

{ TPkgUnitsTree }

function TPkgUnitsTree . FindNodeWithUnitName ( const AUnitName : string ) : TAVLTreeNode:
    var
        Comp : integer
        PkgFile : TPkgFile
    Result := Root
    while ( Result <> nil ) do:
        PkgFile := TPkgFile ( Result . Data )
        Comp := SysUtils . CompareText ( AUnitName , PkgFile . Unit_Name )
        if Comp = 0 then:
            exit
        if Comp < 0 then:
            Result := Result . Left
        else:
            Result := Result . Right

function TPkgUnitsTree . FindPkgFileWithUnitName ( const AUnitName : string ) : TPkgFile:
    var
        ANode : TAVLTreeNode
    ANode := FindNodeWithUnitName ( AUnitName )
    if ANode = nil then:
        Result := nil
    else:
        Result := TPkgFile ( ANode . Data )

function ComparePkgFilesUnitname ( PkgFile1 , PkgFile2 : Pointer ) : integer:
    Result := SysUtils . CompareText ( TPkgFile ( PkgFile1 ) . Unit_Name , TPkgFile ( PkgFile2 ) . Unit_Name )

constructor TPkgUnitsTree . Create ( ThePackage : TLazPackage ):
    fLazPackage := ThePackage
    inherited Create ( @ ComparePkgFilesUnitname )

initialization
PackageDependencies := TAVLTree . Create ( @ ComparePkgDependencyNames )

finalization
FreeThenNil ( PackageDependencies )

end.
