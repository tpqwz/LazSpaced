{
 /***************************************************************************
                  project.pp  -  project utility class file
                  -----------------------------------------
          TProject is responsible for managing a complete project.


              Initial Revision  : Sun Mar 28 23:15:32 CST 1999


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

}
unit Project

{$mode objfpc}
{$H+}

{$ifdef Trace}
{$ASSERTIONS ON}
{$endif}

interface

// RTL + FCL
// CodeTools
// LazUtils
// BuildIntf
// IdeConfig
// IdePackager
// IdeProject
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , TypInfo , System . UITypes , CodeToolsConfig , ExprEval , DefineTemplates , BasicCodeTools , CodeToolsCfgScript , LinkScanner , CodeToolManager , CodeCache , CodeTree , StdCodeTools , FPCAdds , LazUtilities , FileUtil , LazFileUtils , LazFileCache , LazLoggerBase , LazTracer , FileReferenceList , LazUTF8 , Laz2_XMLCfg , AvgLvlTree , BaseIDEIntf , ProjPackIntf , ProjectIntf , PackageIntf , MacroIntf , MacroDefIntf , CompOptsIntf , IDEOptionsIntf , LazMsgWorker , UnitResourceIntf , EnvironmentOpts , LazConf , TransferMacros , SearchPathProcs , IdeXmlConfigProcs , IDECmdLine , IDEProcs , CompOptsModes , ProjectBuildMode , ModeMatrixOpts , ParsedCompilerOpts , CompilerOptions , EditDefineTree , ProjPackCommon , IdeConfStrConsts , IdePackagerStrConsts , PackageDefs , RunParamOptions , ProjectResources , ProjectIcon , ProjectDefs , IdeProjectStrConsts

type
    TUnitInfo = class
    TProject = class

    THasDesignerEvent = function ( APersistent : TPersistent ) : boolean
    TFileBackupEvent = function ( const FileToBackup : string ) : TModalResult of object
    TUnitNameChangeEvent = procedure ( AnUnitInfo : TUnitInfo ; const OldUnitName , NewUnitName : string ; CheckIfAllowed : boolean ; var Allowed : boolean ) of object
    TLoadProjectInfoEvent = procedure ( TheProject : TProject ; XMLConfig : TXMLConfig ; Merge : boolean ) of object
    TSaveProjectInfoEvent = procedure ( TheProject : TProject ; XMLConfig : TXMLConfig ; WriteFlags : TProjectWriteFlags ) of object
    TChangeProjectInfoFileEvent = procedure ( TheProject : TProject ) of object
    TSaveUnitSessionInfoEvent = procedure ( AUnitInfo : TUnitInfo ) of object

    TUnitInfoList = ( uilPartOfProject , uilWithEditorIndex , uilWithComponent , uilLoaded , uilAutoRevertLocked )

    TUnitCompDependencyList = ( ucdlRequires , ucdlUsedBy )
    // RequiresUnit is ancestor
    // a property references RequiresUnit's component or sub component
    // like ucdtProperty, but for the old state before the revert
    // RequiresUnit is class of an inline component
    TUnitCompDependencyType = ( ucdtAncestor , ucdtProperty , ucdtOldProperty , ucdtInlineClass )
    TUnitCompDependencyTypes = set of TUnitCompDependencyType

const
    AllUnitCompDependencyTypes = [ low ( TUnitCompDependencyType ) .. high ( TUnitCompDependencyType ) ]

type

    { TUCDComponentProperty }

    TUCDComponentProperty = class:
        public
        UsedByPropPath : string
        RequiresPropPath : string
        constructor Create ( const SrcPath , DestPath : string )

    { TUnitComponentDependency }

    TUnitComponentDependency = class:
        private
        FCompProps : TFPList
        // list of TUCDComponentProperty
        FRequiresUnit : TUnitInfo
        FTypes : TUnitCompDependencyTypes
        FUsedByUnit : TUnitInfo
        function GetCompPropCount : integer
        function GetCompProps ( Index : integer ) : TUCDComponentProperty
        procedure SetRequiresUnit ( const AValue : TUnitInfo )
        procedure SetTypes ( const AValue : TUnitCompDependencyTypes )
        procedure SetUsedByUnit ( const AValue : TUnitInfo )
        public
        NextDependency , PrevDependency : array [ TUnitCompDependencyList ] of TUnitComponentDependency
        constructor Create
        destructor Destroy; override;
        procedure ClearComponentProperties
        function NextUsedByDependency : TUnitComponentDependency
        function PrevUsedByDependency : TUnitComponentDependency
        function NextRequiresDependency : TUnitComponentDependency
        function PrevRequiresDependency : TUnitComponentDependency
        procedure AddToList ( var FirstDependency : TUnitComponentDependency ; ListType : TUnitCompDependencyList )
        procedure RemoveFromList ( var FirstDependency : TUnitComponentDependency ; ListType : TUnitCompDependencyList )
        property RequiresUnit : TUnitInfo read FRequiresUnit write SetRequiresUnit
        property UsedByUnit : TUnitInfo read FUsedByUnit write SetUsedByUnit
        property Types : TUnitCompDependencyTypes read FTypes write SetTypes
        property CompPropCount : integer read GetCompPropCount
        property CompProps [ Index : integer ] : TUCDComponentProperty read GetCompProps
        function FindUsedByPropPath ( const UsedByPropPath : string ) : TUCDComponentProperty
        function SetUsedByPropPath ( const UsedByPropPath , RequiresPropPath : string ) : TUCDComponentProperty
        function CreatePropPath ( AComponent : TComponent ; const PropName : string = '' ) : string

    { TUnitInfo }

    // source has resource file
    // data from an internal source (e.g. an editor macro (pascal script) from memory)
    // loaded in the source editor, needed to restore open files
    // has a visible designer, needed to restore open designers
    // Can be used as a temporary flag for anything.
    TUnitInfoFlag = ( uifAutoReferenceSourceDir , uifBuildFileIfActive , uifComponentUsedByDesigner , uifComponentIndirectlyUsedByDesigner , uifDisableI18NForLFM , uifFileReadOnly , uifHasErrorInLFM , uifHasResources , uifInternalFile , uifLoaded , uifLoadedDesigner , uifLoadingComponent , uifMarked , uifModified , uifRunFileIfActive , uifSessionModified , uifUserReadOnly )
    TUnitInfoFlags = set of TUnitInfoFlag

    TUnitInfo = class ( TLazProjectFile ):
        private
        FComponentTypesToClasses : TStringToPointerTree
        FComponentVarsToClasses : TStringToPointerTree
        fAutoRevertLockCount : integer
        // =0 means, codetools can auto update from disk
        fComponent : TComponent
        FResourceBaseClass : TPFComponentBaseClass
        fComponentName : string
        { classname is always T<ComponentName>
         this attribute contains the component name,
         even if the unit is not loaded, or the designer form is not created.
         A component can be for example a TForm or a TDataModule }
        fComponentResourceName : string
        FComponentLastBinStreamSize : TStreamSeekType
        FComponentLastLFMStreamSize : TStreamSeekType
        FComponentLastLRSStreamSize : TStreamSeekType
        FDirectives : TStrings
        fFileName : string
        // with path = saved, without path = not yet saved
        FFirstRequiredComponent : TUnitComponentDependency
        FFirstUsedByComponent : TUnitComponentDependency
        FFlags : TUnitInfoFlags
        fNext , fPrev : array [ TUnitInfoList ] of TUnitInfo
        fOnFileBackup : TFileBackupEvent
        fOnLoadSaveFilename : TOnLoadSaveFilename
        FOnUnitNameChange : TUnitNameChangeEvent
        FResourceBaseClassname : string
        FRevertLockCount : integer
        // >0 means IDE is currently reverting this unit
        fSource : TCodeBuffer
        FSourceLFM : TCodeBuffer
        fUsageCount : Extended
        fSourceChangeStep : LongInt
        FSourceDirectoryReferenced : boolean
        fLastDirectoryReferenced : string
        FUnitResourceFileformat : TUnitResourcefileFormatClass

        function ComponentLFMOnDiskHasChanged : boolean
        function GetAutoReferenceSourceDir : boolean
        function GetBuildFileIfActive : boolean
        function GetDisableI18NForLFM : boolean
        function GetFileReadOnly : Boolean
        function GetHasErrorInLFM : boolean
        function GetHasResources : boolean
        function GetInternalFile : boolean
        function GetLoaded : Boolean
        function GetLoadedDesigner : Boolean
        function GetLoadingComponent : boolean
        function GetModified : boolean
        function GetRunFileIfActive : boolean
        function GetSessionModified : boolean
        function GetUnitResourceFileformat : TUnitResourcefileFormatClass
        function GetUserReadOnly : Boolean
        procedure SetAutoReferenceSourceDir ( const AValue : boolean )
        procedure SetBuildFileIfActive ( const AValue : boolean )
        procedure SetDisableI18NForLFM ( const AValue : boolean )
        procedure SetFileReadOnly ( const AValue : Boolean )
        procedure SetComponent ( const AValue : TComponent )
        procedure SetHasErrorInLFM ( AValue : boolean )
        procedure SetHasResources ( AValue : boolean )
        procedure SetInternalFile ( AValue : boolean )
        procedure SetLoaded ( const AValue : Boolean )
        procedure SetLoadedDesigner ( const AValue : Boolean )
        procedure SetLoadingComponent ( AValue : boolean )
        procedure SetModified ( const AValue : boolean )
        procedure SetRunFileIfActive ( const AValue : boolean )
        procedure SetSessionModified ( const AValue : boolean )
        procedure SetSource ( ABuffer : TCodeBuffer )
        procedure SetSourceLFM ( const AValue : TCodeBuffer )
        procedure SetTimeStamps
        procedure SetUserReadOnly ( const NewValue : boolean )
        protected
        FProject : TProject
        function GetFileName : string; override;
        procedure SetFilename ( const AValue : string ); override;
        procedure SetIsPartOfProject ( const AValue : boolean ); override;
        procedure SetInternalFilename ( const NewFilename : string )
        procedure SetUnitName ( const AValue : string ); override;
        procedure SetProject ( const AValue : TProject ); virtual;
        procedure UpdateList ( ListType : TUnitInfoList ; Add : boolean )
        public
        constructor Create ( ACodeBuffer : TCodeBuffer ); virtual;
        destructor Destroy; override;
        function GetFileOwner : TObject; override;
        function GetFileOwnerName : string; override;
        function HasOpenEditors : boolean; virtual;
        function IsChangedOnDisk ( CheckLFM : boolean ) : boolean
        function IsAutoRevertLocked : boolean
        function IsReverting : boolean
        function IsMainUnit : boolean
        function IsVirtual : boolean
        function GetDirectory : string
        function GetFullFilename : string; override;
        function GetShortFilename ( UseUp : boolean ) : string; override;
        function NeedsSaveToDisk ( CheckLFM : boolean ) : boolean
        function ReadOnly : boolean
        function ReadUnitSource ( ReadUnitName , Revert : boolean ) : TModalResult
        function ShortFilename : string
        function WriteUnitSource : TModalResult
        function WriteUnitSourceToFile ( const AFileName : string ) : TModalResult
        procedure Clear; virtual;
        procedure ClearModifieds; override;
        procedure ClearComponentDependencies
        procedure WriteDebugReportUnitComponentDependencies ( Prefix : string )
        procedure IgnoreCurrentFileDateOnDisk
        procedure IncreaseAutoRevertLock
        // do not auto revert from disk
        procedure DecreaseAutoRevertLock
        function ReadUnitNameFromSource ( TryCache : boolean ) : string
        // fetch unit name from source and update property UnitName
        function GetUsesUnitName : string
        function CreateUnitName : string
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; FromLPI , NewFile , IsPartOfProjectDefValue : boolean ; FileVersion : integer ); virtual;
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; SaveData , SaveSession , IsPartOfProjectDefValue : boolean ; UsePathDelim : TPathDelimSwitch ); virtual;
        procedure UpdateUsageCount ( Min , IfBelowThis , IncIfBelow : extended )
        procedure UpdateUsageCount ( TheUsage : TUnitUsage ; const Factor : TDateTime )
        procedure UpdateSourceDirectoryReference

        procedure SetSourceText ( const SourceText : string ; Beautify : boolean = false ); override;
        // component dependencies
        function GetSourceText : string; override;
        function AddRequiresComponentDependency ( RequiredUnit : TUnitInfo ; Types : TUnitCompDependencyTypes ) : TUnitComponentDependency
        procedure RemoveRequiresComponentDependency ( RequiredUnit : TUnitInfo ; Types : TUnitCompDependencyTypes )
        function FindComponentDependency ( RequiredUnit : TUnitInfo ) : TUnitComponentDependency
        function FindRequiredComponentDependency ( MinTypes : TUnitCompDependencyTypes ) : TUnitComponentDependency
        function FindUsedByComponentDependency ( MinTypes : TUnitCompDependencyTypes ) : TUnitComponentDependency
        function FindAncestorUnit : TUnitInfo
        procedure ClearUnitComponentDependencies ( ClearTypes : TUnitCompDependencyTypes )
        public
        { Properties }
        property UnitResourceFileformat : TUnitResourcefileFormatClass read GetUnitResourceFileformat
        property BuildFileIfActive : boolean read GetBuildFileIfActive write SetBuildFileIfActive
        property Component : TComponent read fComponent write SetComponent
        property ComponentName : string read fComponentName write fComponentName
        property ComponentResourceName : string read fComponentResourceName write fComponentResourceName
        // can differ from ComponentName after a rename and the IDE has not yet (or failed) updated the resource file
        property ComponentTypesToClasses : TStringToPointerTree read FComponentTypesToClasses write FComponentTypesToClasses
        // classname to TComponentClass, for not registered and ambiguous classes in lfm
        property ComponentVarsToClasses : TStringToPointerTree read FComponentVarsToClasses write FComponentVarsToClasses
        // variablename to TComponentClass, for ambiguous classes in lfm
        property ResourceBaseClass : TPFComponentBaseClass read FResourceBaseClass write FResourceBaseClass
        property ResourceBaseClassname : string read FResourceBaseClassname write FResourceBaseClassname
        property ComponentLastBinStreamSize : TStreamSeekType read FComponentLastBinStreamSize write FComponentLastBinStreamSize
        property ComponentLastLRSStreamSize : TStreamSeekType read FComponentLastLRSStreamSize write FComponentLastLRSStreamSize
        property ComponentLastLFMStreamSize : TStreamSeekType read FComponentLastLFMStreamSize write FComponentLastLFMStreamSize
        property Directives : TStrings read FDirectives write FDirectives
        property DisableI18NForLFM : boolean read GetDisableI18NForLFM write SetDisableI18NForLFM
        property FileReadOnly : Boolean read GetFileReadOnly write SetFileReadOnly
        property FirstRequiredComponent : TUnitComponentDependency read FFirstRequiredComponent
        property FirstUsedByComponent : TUnitComponentDependency read FFirstUsedByComponent
        property Flags : TUnitInfoFlags read FFlags
        property HasErrorInLFM : boolean read GetHasErrorInLFM write SetHasErrorInLFM
        property HasResources : boolean read GetHasResources write SetHasResources
        property InternalFile : boolean read GetInternalFile write SetInternalFile
        property Loaded : Boolean read GetLoaded write SetLoaded
        property LoadedDesigner : Boolean read GetLoadedDesigner write SetLoadedDesigner
        property LoadingComponent : boolean read GetLoadingComponent write SetLoadingComponent
        property Modified : boolean read GetModified write SetModified
        // not Session data
        property SessionModified : boolean read GetSessionModified write SetSessionModified
        property OnFileBackup : TFileBackupEvent read fOnFileBackup write fOnFileBackup
        property OnLoadSaveFilename : TOnLoadSaveFilename read fOnLoadSaveFilename write fOnLoadSaveFilename
        property OnUnitNameChange : TUnitNameChangeEvent read FOnUnitNameChange write FOnUnitNameChange
        property Project : TProject read FProject write SetProject
        property RunFileIfActive : boolean read GetRunFileIfActive write SetRunFileIfActive
        property Source : TCodeBuffer read fSource write SetSource
        property SourceLFM : TCodeBuffer read FSourceLFM write SetSourceLFM
        property UserReadOnly : Boolean read GetUserReadOnly write SetUserReadOnly
        property AutoReferenceSourceDir : boolean read GetAutoReferenceSourceDir write SetAutoReferenceSourceDir
    TUnitInfoClass = class of TUnitInfo

    { TIdeLazProjectFileList }

    TIdeLazProjectFileList = class ( TLazProjectFileList ):
        public
        type

            { TIdeLazProjectFileListEnumerator }

            TIdeLazProjectFileListEnumerator = object ( TLazProjectFileListEnumerator ):
                protected
                function GetCurrent : TLazProjectFile; virtual;
                public
                constructor Create ( AList : TLazProjectFileList ; AData : TUnitInfoList )
                function MoveNext : Boolean; virtual;
                property Current : TLazProjectFile read GetCurrent

            { TIdeLazProjectFileListEnumeration }

            TIdeLazProjectFileListEnumeration = object ( TLazProjectFileListEnumeration ):
                public
                constructor Create ( AList : TLazProjectFileList ; AData : TUnitInfoList )
                function GetEnumerator : TLazProjectFileListEnumerator; virtual;
        protected
        function GetFilesBelongingToProject : TLazProjectFileListEnumeration; override;
        function GetFilesLoaded : TLazProjectFileListEnumeration; override;
        function GetFilesWithComponent : TLazProjectFileListEnumeration; override;
        function GetFilesWithEditorIndex : TLazProjectFileListEnumeration; override;
        function GetFilesWithRevertLock : TLazProjectFileListEnumeration; override;
        public
        constructor Create ( AnOwner : TLazProject )

    //---------------------------------------------------------------------------

    { TProjectCompilationToolOptions }

    TProjectCompilationToolOptions = class ( TCompilationToolOptions ):
        private
        FDefaultCompileReasons : TCompileReasons
        procedure SetDefaultCompileReasons ( const AValue : TCompileReasons )
        protected
        procedure SetCompileReasons ( const AValue : TCompileReasons ); override;
        procedure SubstituteMacros ( var s : string ); override;
        public
        constructor Create ( TheOwner : TLazCompilerOptions ); override;
        function CreateDiff ( CompOpts : TCompilationToolOptions ; Tool : TCompilerDiffTool ) : boolean; override;
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; DoSwitchPathDelims : boolean ); override;
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch ); override;
        function GetProject : TProject
        public
        property DefaultCompileReasons : TCompileReasons read FDefaultCompileReasons write SetDefaultCompileReasons

    { TProjectCompilerOptions }

    TProjectCompilerOptions = class ( TBaseCompilerOptions ):
        private
        FBuildMode : TProjectBuildMode
        FProject : TProject
        FCompileReasons : TCompileReasons
        procedure BeforeReadExec ( Sender : TObject )
        procedure AfterWriteExec ( Sender : TObject ; Restore : boolean )
        protected
        procedure SetTargetCPU ( const AValue : string ); override;
        procedure SetTargetOS ( const AValue : string ); override;
        procedure SetCustomOptions ( const AValue : string ); override;
        procedure SetIncludePaths ( const AValue : string ); override;
        procedure SetLibraryPaths ( const AValue : string ); override;
        procedure SetLinkerOptions ( const AValue : string ); override;
        procedure SetNamespaces ( const AValue : string ); override;
        procedure SetObjectPath ( const AValue : string ); override;
        procedure SetSrcPath ( const AValue : string ); override;
        procedure SetUnitPaths ( const AValue : string ); override;
        procedure SetUnitOutputDir ( const AValue : string ); override;
        procedure SetConditionals ( AValue : string ); override;
        function SubstituteProjectMacros ( s : string ; PlatformIndependent : boolean ) : string
        public
        constructor Create ( AOwner : TObject ); override;
        constructor Create ( AOwner : TObject ; AToolClass : TLazCompilationToolClass ); override;
        destructor Destroy; override;
        function IsActive : boolean; override;
        class function GetInstance : TAbstractIDEOptions; override;
        class function GetGroupCaption : string; override;
        procedure Clear; override;
        procedure LoadFromXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ); override;
        procedure SaveToXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ); override;
        function CanBeDefaultForProject : boolean; override;
        function GetOwnerName : string; override;
        function GetDefaultMainSourceFileName : string; override;
        function GetDefaultWriteConfigFilePath : string; override;
        procedure GetInheritedCompilerOptions ( var OptionsList : TFPList ); override;
        procedure Assign ( Source : TPersistent ); override;
        // true if differ
        function CreateDiff ( CompOpts : TBaseCompilerOptions ; Tool : TCompilerDiffTool = nil ) : boolean; override;
        procedure SetAlternativeCompile ( const Command : string ; ScanFPCMsgs : boolean ); override;
        public
        property LazProject : TProject read FProject
        property BuildMode : TProjectBuildMode read FBuildMode
        published
        property CompileReasons : TCompileReasons read FCompileReasons write FCompileReasons

    { TProjectDefineTemplates }

    TProjectDefineTemplates = class ( TProjPackDefineTemplates ):
        private
        procedure FixTemplateOrder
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
        procedure UpdateGlobalValues

    { TProjectIDEOptions }

    TProjectIDEOptions = class ( TAbstractIDEProjectOptions ):
        private
        FProject : TProject
        FLclApp : Boolean
        public
        constructor Create ( AProject : TProject )
        destructor Destroy; override;
        function GetProject : TLazProject; override;
        function CheckLclApp : Boolean
        class function GetInstance : TAbstractIDEOptions; override;
        class function GetGroupCaption : string; override;
        property Project : TProject read FProject
        property LclApp : Boolean read FLclApp

    TProjectDebugLinkBase = class:
        private
        protected
        procedure Clear; virtual; abstract;
        procedure SetProject ( AValue : TProject ); virtual; abstract;
        procedure BeforeReadProject; virtual; abstract;
        procedure AfterReadProject; virtual; abstract;
        procedure LoadFromLPI ( aXMLConfig : TRttiXMLConfig ; Path : string ); virtual; abstract;
        procedure SaveToLPI ( aXMLConfig : TRttiXMLConfig ; Path : string ); virtual; abstract;
        public
        procedure LoadFromSession ( aXMLConfig : TRttiXMLConfig ; Path : string ); virtual; abstract;
        procedure SaveToSession ( aXMLConfig : TRttiXMLConfig ; Path : string ); virtual; abstract;
        public
        property Project : TProject write SetProject

    { TProject }

    TEndUpdateProjectEvent = procedure ( Sender : TObject ; ProjectChanged : boolean ) of object

    TLazProjectStateFlag = ( lpsfStateFileLoaded , lpsfPropertyDependenciesChanged , lpsfDesignerChanged )
    TLazProjectStateFlags = set of TLazProjectStateFlag

    TOldProjectType = ( ptApplication , ptProgram , ptCustomProgram )

    TProject = class ( TLazProject , IProjPack ):
        private
        FActiveBuildMode : TProjectBuildMode
        FActiveBuildModeBackup : integer
        FBuildModes : TProjectBuildModes
        FBuildModesBackup : TProjectBuildModes
        FAutoCreateForms : boolean
        FBuildRelease : boolean
        FChangeStampSaved : integer
        FEnableI18NForLFM : boolean
        FLastCompileComplete : boolean
        FMacroEngine : TTransferMacroList
        FOnLoadSafeCustomData : TLazLoadSaveCustomDataEvent
        FTmpAutoCreatedForms : TStrings
        // temporary, used to apply auto create forms changes
        FAutoOpenDesignerFormsDisabled : boolean
        fChanged : boolean
        FDefineTemplates : TProjectDefineTemplates
        fDestroying : boolean
        FEnableI18N : boolean
        FI18NExcludedIdentifiers : TStrings
        FI18NExcludedOriginals : TStrings
        FForceUpdatePoFiles : Boolean
        FFirstRemovedDependency : TPkgDependency
        FFirstRequiredDependency : TPkgDependency
        FLastCompilerFileDate : int64
        FLastCompilerFilename : string
        FLastCompilerParams : TStrings
        fLastReadLPIFileDate : TDateTime
        fLastReadLPIFilename : string
        FLockUnitComponentDependencies : integer
        FMainProject : boolean
        fMainUnitID : Integer
        FOnBeginUpdate : TNotifyEvent
        FOnChangeProjectInfoFile : TChangeProjectInfoFileEvent
        FOnEndUpdate : TEndUpdateProjectEvent
        fOnFileBackup : TFileBackupEvent
        FOnLoadProjectInfo : TLoadProjectInfoEvent
        FOnSaveProjectInfo : TSaveProjectInfoEvent
        FOnSaveUnitSessionInfo : TSaveUnitSessionInfoEvent
        FPOOutputDirectory : string
        fProjectDirectory : string
        fProjectDirectoryReferenced : string
        fProjectInfoFile : String
        // the lpi filename
        fProjectInfoFileBuffer : TCodeBuffer
        fProjectInfoFileBufChangeStamp : integer
        fProjectInfoFileDate : int64
        FPublishOptions : TPublishProjectOptions
        FRevertLockCount : integer
        FSessionModifiedBackup : boolean
        FSessionStorePathDelim : TPathDelimSwitch
        FSourceDirectories : TFileReferenceList
        FStateFileDate : int64
        FStateFlags : TLazProjectStateFlags
        FStorePathDelim : TPathDelimSwitch
        FUnitList : TIdeLazProjectFileList
        // list of _all_ units (TUnitInfo)
        FOtherDefines : TStrings
        // list of user selectable defines for custom options
        FUpdateLock : integer
        FUseAsDefault : Boolean
        // Variables used by ReadProject / WriteProject
        FSaveSessionInLPI : Boolean
        procedure ClearBuildModes
        function GetCompilerOptions : TProjectCompilerOptions
        function GetBaseCompilerOptions : TBaseCompilerOptions
        function GetFilesBelongingToProject : TIdeLazProjectFileList . TLazProjectFileListEnumeration
        function GetFilesLoaded : TIdeLazProjectFileList . TLazProjectFileListEnumeration
        function GetFilesWithComponent : TIdeLazProjectFileList . TLazProjectFileListEnumeration
        function GetFilesWithEditorIndex : TIdeLazProjectFileList . TLazProjectFileListEnumeration
        function GetFilesWithRevertLock : TIdeLazProjectFileList . TLazProjectFileListEnumeration
        function GetIDEOptions : TProjectIDEOptions
        function GetMainFilename : String
        function GetMainUnitInfo : TUnitInfo
        function GetProjResources : TProjectResources
        function GetRunParameterOptions : TRunParamsOptions
        function GetSourceDirectories : TFileReferenceList
        function GetTargetFilename : string
        function GetUnits ( Index : integer ) : TUnitInfo
        procedure ClearSourceDirectories
        procedure EmbeddedObjectModified ( Sender : TObject )
        function FileBackupHandler ( const Filename : string ) : TModalResult
        procedure UnitNameChangeHandler ( AnUnitInfo : TUnitInfo ; const OldUnitName , NewUnitName : string ; CheckIfAllowed : boolean ; var Allowed : boolean )
        procedure SetActiveBuildMode ( const AValue : TProjectBuildMode )
        procedure SetAutoOpenDesignerFormsDisabled ( const AValue : boolean )
        procedure SetEnableI18N ( const AValue : boolean )
        procedure SetEnableI18NForLFM ( const AValue : boolean )
        procedure SetLastCompilerParams ( AValue : TStrings )
        procedure SetMainProject ( const AValue : boolean )
        procedure SetMainUnitID ( const AValue : Integer )
        procedure SetPOOutputDirectory ( const AValue : string )
        procedure SetSkipCheckLCLInterfaces ( const AValue : boolean )
        procedure SetStorePathDelim ( const AValue : TPathDelimSwitch )
        procedure SetTargetFilename ( const NewTargetFilename : string )
        procedure SourceDirectoriesChanged ( Sender : TObject )
        function UnitNameExists ( const AnUnitName : string ) : boolean
        procedure UpdateFileBuffer
        procedure UpdateProjectDirectory
        procedure UpdateSessionFilename
        procedure UpdateSourceDirectories
        procedure UpdateUsageCounts ( const ConfigFilename : string )
        function UnitMustBeSaved ( UnitInfo : TUnitInfo ; WriteFlags : TProjectWriteFlags ; SaveSession : boolean ) : boolean
        procedure MacroEngineSubstitution ( {%H-} TheMacro : TTransferMacro ; const MacroName : string ; var s : string ; const Data : PtrInt ; var Handled , Abort : boolean ; Depth : integer )
        // Methods for ReadProject
        function LoadOldProjectType ( const Path : string ) : TOldProjectType
        procedure LoadFlags ( const Path : string )
        procedure LoadCustomData ( Sender : TObject ; Data : TStringToStringTree ; XMLConfig : TXMLConfig ; const Path : string )
        procedure LoadFromLPI
        function DoLoadLPI ( Filename : String ) : TModalResult
        function DoLoadLPR ( Revert : boolean ) : TModalResult
        // Methods for WriteProject
        procedure SaveFlags ( const Path : string )
        procedure SaveCustomData ( Sender : TObject ; Data : TStringToStringTree ; XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToLPI
        function DoWrite ( Filename : String ; IsLpi : Boolean ) : TModalResult
        protected
        function GetDirectory : string; override;
        function GetActiveBuildModeID : string; override;
        function GetDefineTemplates : TProjPackDefineTemplates
        function GetFiles ( Index : integer ) : TLazProjectFile; override;
        function GetLazBuildModes : TLazProjectBuildModes; override;
        function GetMainFile : TLazProjectFile; override;
        function GetMainFileID : Integer; override;
        function GetModified : boolean; override;
        function GetProjectInfoFile : string; override;
        function GetUseManifest : boolean; override;
        procedure SetActiveBuildModeID ( aIdent : string ); override;
        procedure SetExecutableType ( const AValue : TProjectExecutableType ); override;
        procedure SetFlags ( const AValue : TProjectFlags ); override;
        procedure SetMainFileID ( const AValue : Integer ); override;
        procedure SetModified ( const AValue : boolean ); override;
        procedure SetProjectInfoFile ( const NewFilename : string ); override;
        procedure SetSessionModified ( const AValue : boolean ); override;
        procedure SetSessionStorage ( const AValue : TProjectSessionStorage ); override;
        procedure SetUseManifest ( AValue : boolean ); override;
        protected
        fFirst , fLast : array [ TUnitInfoList ] of TUnitInfo
        FDebuggerLink : TProjectDebugLinkBase
        FSkipCheckLCLInterfaces : boolean
        // Variables used by ReadProject / WriteProject
        FXMLConfig : TRttiXMLConfig
        FLoadAllOptions : Boolean
        // All options / just options used as default for new projects
        FNewMainUnitID : LongInt
        // PathDelim in system and current config differ (see StorePathDelim and SessionStorePathDelim)
        FPathDelimChanged : boolean
        FCurStorePathDelim : TPathDelimSwitch
        // used by OnLoadSaveFilename
        FProjectWriteFlags : TProjectWriteFlags
        // special unit lists
        procedure AddToList ( AnUnitInfo : TUnitInfo ; ListType : TUnitInfoList )
        procedure RemoveFromList ( AnUnitInfo : TUnitInfo ; ListType : TUnitInfoList )
        procedure AddToOrRemoveFromAutoRevertLockedList ( AnUnitInfo : TUnitInfo )
        procedure AddToOrRemoveFromComponentList ( AnUnitInfo : TUnitInfo )
        procedure AddToOrRemoveFromLoadedList ( AnUnitInfo : TUnitInfo )
        procedure AddToOrRemoveFromPartOfProjectList ( AnUnitInfo : TUnitInfo )
        procedure LoadSaveFilenameHandler ( var AFilename : string ; Load : boolean )
        procedure LoadUnits ( const Path : string ; Merge : boolean )
        // Session
        procedure SortEditors; virtual;
        procedure LoadSessionInfo ( const {%H-} Path : string ); virtual;
        procedure LoadFromSession; virtual;
        procedure LoadDefaultSession; virtual;
        function DoLoadSession ( {%H-} Filename : String ) : TModalResult; virtual;
        procedure LoadOtherDefines ( const Path : string )
        procedure SaveSessionInfo ( const Path : string ); virtual;
        procedure SaveOtherDefines ( const Path : string )
        procedure SaveToSession; virtual;
        procedure SaveUnits ( const Path : string ; SaveData , SaveSession , IsPartOfProjectDefValue : boolean )
        public
        constructor Create ( ProjectDescription : TProjectDescriptor ); override;
        destructor Destroy; override;
        procedure Clear; override;
        procedure BeginUpdate ( Change : boolean )
        procedure EndUpdate
        procedure UnitModified ( AnUnitInfo : TUnitInfo )
        function NeedsDefineTemplates : boolean
        procedure BeginRevertUnit ( AnUnitInfo : TUnitInfo )
        procedure EndRevertUnit ( AnUnitInfo : TUnitInfo )
        function IsLclApplication : Boolean
        function IsReverting ( AnUnitInfo : TUnitInfo ) : boolean
        // load/save
        function IsVirtual : boolean; override;
        function SomethingModified ( CheckData , CheckSession : boolean ; Verbose : boolean = false ) : boolean
        function SomeDataModified ( Verbose : boolean = false ) : boolean
        function SomeSessionModified ( Verbose : boolean = false ) : boolean
        procedure MainSourceFilenameChanged
        procedure GetSourcesChangedOnDisk ( var ACodeBufferList : TFPList )
        function HasProjectInfoFileChangedOnDisk : boolean
        procedure IgnoreProjectInfoFileOnDisk
        function ReadProject ( const NewProjectInfoFile : string ; GlobalMatrixOptions : TBuildMatrixOptions ; LoadAllOptions : Boolean = True ) : TModalResult; virtual;
        function WriteProject ( ProjectWriteFlags : TProjectWriteFlags ; const OverrideProjectInfoFile : string ; GlobalMatrixOptions : TBuildMatrixOptions ) : TModalResult; virtual;
        procedure UpdateExecutableType; override;
        procedure BackupSession
        procedure RestoreSession
        procedure BackupBuildModes
        procedure RestoreBuildModes

        // title
        function GetTitle : string; override;
        function TitleIsDefault ( Fuzzy : boolean = false ) : boolean
        function GetIDAsString : string
        function GetIDAsWord : string

        // units
        function UnitCount : integer
        function GetFileCount : integer; override;
        function NewUniqueUnitName ( const AnUnitName : string ) : string
        function NewUniqueFilename ( const Filename : string ) : string
        procedure AddFile ( ProjectFile : TLazProjectFile ; AddToProjectUsesClause : boolean ); override;
        // true if something changed
        procedure RemoveUnit ( Index : integer ; RemoveFromUsesSection : boolean = true ); override;
        function RemoveNonExistingFiles ( RemoveFromUsesSection : boolean = true ) : boolean
        // search
        function CreateProjectFile ( const Filename : string ) : TLazProjectFile; override;
        function IndexOf ( AUnitInfo : TUnitInfo ) : integer
        function IndexOfUnitWithName ( const AnUnitName : string ; OnlyProjectUnits : boolean ; IgnoreUnit : TUnitInfo ) : integer
        function IndexOfFilename ( const AFilename : string ) : integer
        function IndexOfFilename ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : integer
        function IndexOfLFMFilename ( const AFilename : string ) : integer
        // only currently open lfm (SourceLFM<>nil)
        function ProjectUnitWithFilename ( const AFilename : string ) : TUnitInfo
        function ProjectUnitWithShortFilename ( const ShortFilename : string ) : TUnitInfo
        function ProjectUnitWithUnitname ( const AnUnitName : string ) : TUnitInfo
        function UnitComponentInheritingFrom ( AClass : TComponentClass ; Ignore : TUnitInfo ) : TUnitInfo
        function UnitUsingComponentUnit ( ComponentUnit : TUnitInfo ; Types : TUnitCompDependencyTypes ) : TUnitInfo
        function UnitComponentIsUsed ( ComponentUnit : TUnitInfo ; CheckHasDesigner : boolean ) : boolean

        function UnitWithComponent ( AComponent : TComponent ) : TUnitInfo
        function UnitWithComponentClass ( AClass : TComponentClass ) : TUnitInfo
        function UnitWithComponentClassName ( const AClassName : string ) : TUnitInfo
        function UnitWithComponentName ( AComponentName : String ; OnlyPartOfProject : boolean ) : TUnitInfo
        function UnitWithFilename ( const AFilename : string ) : TUnitInfo
        //TUnitInfo;
        function UnitWithFilename ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile; override;
        function UnitWithLFMFilename ( const AFilename : string ) : TUnitInfo
        // only currently open lfm (SourceLFM<>nil)
        function UnitWithUnitname ( const AnUnitname : string ) : TUnitInfo
        // Deprecated in Lazarus 4.99 in September 2026
        function UnitInfoWithFilename ( const AFilename : string ) : TUnitInfo; deprecated 'Use UnitWithFilename instead';
        function UnitInfoWithFilename ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile; deprecated 'Use UnitWithFilename instead';
        function UnitInfoWithLFMFilename ( const AFilename : string ) : TUnitInfo; deprecated 'Use UnitWithLFMFilename instead';
        function SearchFile ( const ShortFilename : string ; SearchFlags : TSearchIDEFileFlags ) : TUnitInfo
        // used units with 'in' modifier
        function FindFile ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile; override;
        function UpdateIsPartOfProjectFromMainUnit : TModalResult

        // Application.CreateForm statements
        function AddCreateFormToProjectFile ( const AClassName , AName : string ) : boolean
        function RemoveCreateFormFromProjectFile ( const AName : string ) : boolean
        function FormIsCreatedInProjectFile ( const AClassname , AName : string ) : boolean
        function GetAutoCreatedFormsList : TStrings
        property TmpAutoCreatedForms : TStrings read FTmpAutoCreatedForms write FTmpAutoCreatedForms

        // resources
        function GetMainResourceFilename ( AnUnitInfo : TUnitInfo ) : string
        function GetResourceFile ( AnUnitInfo : TUnitInfo ; Index : integer ) : TCodeBuffer
        // filenames and fileinfo
        procedure LoadDefaultIcon; override;
        function RemoveProjectPathFromFilename ( const AFilename : string ) : string
        function FileIsInProjectDir ( const AFilename : string ) : boolean
        procedure GetVirtualDefines ( DefTree : TDefineTree ; DirDef : TDirectoryDefines )
        function GetShortFilename ( const Filename : string ; UseUp : boolean ) : string; override;
        {TCodeBuffer}
        function GetMainUnitSource : Pointer; override;
        procedure ConvertToLPIFilename ( var AFilename : string ); override;
        // package dependencies
        procedure ConvertFromLPIFilename ( var AFilename : string ); override;
        function FindDependencyByName ( const PackageName : string ) : TPkgDependency
        function FindRemovedDependencyByName ( const PkgName : string ) : TPkgDependency
        function RequiredDepByIndex ( Index : integer ) : TPkgDependency
        function RemovedDepByIndex ( Index : integer ) : TPkgDependency
        procedure AddRequiredDependency ( Dependency : TPkgDependency )
        procedure RemoveRequiredDependency ( Dependency : TPkgDependency )
        procedure DeleteRequiredDependency ( Dependency : TPkgDependency )
        procedure DeleteRemovedDependency ( Dependency : TPkgDependency )
        procedure RemoveRemovedDependency ( Dependency : TPkgDependency )
        procedure ReaddRemovedDependency ( Dependency : TPkgDependency )
        procedure MoveRequiredDependencyUp ( Dependency : TPkgDependency )
        procedure MoveRequiredDependencyDown ( Dependency : TPkgDependency )
        //function Requires(APackage: TLazPackage; SearchRecursively: boolean): boolean;
        procedure GetAllRequiredPackages ( var List : TFPList ; ReqFlags : TPkgIntfRequiredFlags = [ ] ; MinPolicy : TPackageUpdatePolicy = low ( TPackageUpdatePolicy ) )
        procedure AddPackageDependency ( const PackageName : string ); override;
        // unit dependencies
        function RemovePackageDependency ( const PackageName : string ) : boolean; override;
        procedure LockUnitComponentDependencies
        procedure UnlockUnitComponentDependencies
        procedure UpdateUnitComponentDependencies
        procedure InvalidateUnitComponentDesignerDependencies
        procedure ClearUnitComponentDependencies ( ClearTypes : TUnitCompDependencyTypes )
        procedure FindUnitsUsingSubComponent ( SubComponent : TComponent ; List : TFPList ; IgnoreOwner : boolean )
        procedure WriteDebugReportUnitComponentDependencies ( Prefix : string )

        // paths
        procedure AddSrcPath ( const SrcPathAddition : string ); override;
        function GetSourceDirs ( WithProjectDir , WithoutOutputDir : boolean ) : string
        function GetOutputDirectory : string
        function GetCompilerFilename : string
        function GetStateFilename : string
        function GetCompileSourceFilename : string
        function GetWriteConfigFilePath : string
        procedure AutoAddOutputDirToIncPath
        function ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean
        function ExtendIncSearchPath ( NewIncPaths : string ) : boolean

        // compile state file
        function LoadStateFile ( IgnoreErrors : boolean ) : TModalResult
        function SaveStateFile ( const CompilerFilename : string ; CompilerParams : TStrings ; Complete : boolean ) : TModalResult
        // i18n
        function GetPOOutDirectory : string
        public
        property ActiveBuildMode : TProjectBuildMode read FActiveBuildMode write SetActiveBuildMode
        property AutoCreateForms : boolean read FAutoCreateForms write FAutoCreateForms
        // add CreateForm for new forms
        property AutoOpenDesignerFormsDisabled : boolean read FAutoOpenDesignerFormsDisabled write SetAutoOpenDesignerFormsDisabled
        property BuildModes : TProjectBuildModes read FBuildModes
        property BuildRelease : boolean read FBuildRelease write FBuildRelease
        // used by lazbuild, true=skip loading session
        property CompilerOptions : TProjectCompilerOptions read GetCompilerOptions
        property DebuggerLink : TProjectDebugLinkBase read FDebuggerLink write FDebuggerLink
        property DefineTemplates : TProjectDefineTemplates read FDefineTemplates
        property Destroying : boolean read fDestroying
        property EnableI18N : boolean read FEnableI18N write SetEnableI18N
        property EnableI18NForLFM : boolean read FEnableI18NForLFM write SetEnableI18NForLFM
        property I18NExcludedIdentifiers : TStrings read FI18NExcludedIdentifiers
        property I18NExcludedOriginals : TStrings read FI18NExcludedOriginals
        property ForceUpdatePoFiles : Boolean read FForceUpdatePoFiles write FForceUpdatePoFiles
        property FirstRemovedDependency : TPkgDependency read FFirstRemovedDependency
        property FirstRequiredDependency : TPkgDependency read FFirstRequiredDependency
        property IDAsString : string read GetIDAsString
        property IDAsWord : string read GetIDAsWord
        property IDEOptions : TProjectIDEOptions read GetIDEOptions
        property LastCompilerFileDate : int64 read FLastCompilerFileDate write FLastCompilerFileDate
        property LastCompilerFilename : string read FLastCompilerFilename write FLastCompilerFilename
        property LastCompilerParams : TStrings read FLastCompilerParams write SetLastCompilerParams
        property LastCompileComplete : boolean read FLastCompileComplete write FLastCompileComplete
        property MacroEngine : TTransferMacroList read FMacroEngine
        property MainFilename : String read GetMainFilename
        property MainProject : boolean read FMainProject write SetMainProject
        property MainUnitID : Integer read FMainUnitID write SetMainUnitID
        property MainUnitInfo : TUnitInfo read GetMainUnitInfo
        property OnBeginUpdate : TNotifyEvent read FOnBeginUpdate write FOnBeginUpdate
        property OnChangeProjectInfoFile : TChangeProjectInfoFileEvent read FOnChangeProjectInfoFile write FOnChangeProjectInfoFile
        property OnEndUpdate : TEndUpdateProjectEvent read FOnEndUpdate write FOnEndUpdate
        property OnFileBackup : TFileBackupEvent read fOnFileBackup write fOnFileBackup
        property OnLoadProjectInfo : TLoadProjectInfoEvent read FOnLoadProjectInfo write FOnLoadProjectInfo
        property OnSaveProjectInfo : TSaveProjectInfoEvent read FOnSaveProjectInfo write FOnSaveProjectInfo
        property OnSaveUnitSessionInfo : TSaveUnitSessionInfoEvent read FOnSaveUnitSessionInfo write FOnSaveUnitSessionInfo
        property OnLoadSafeCustomData : TLazLoadSaveCustomDataEvent read FOnLoadSafeCustomData write FOnLoadSafeCustomData
        property POOutputDirectory : string read FPOOutputDirectory write SetPOOutputDirectory
        property PublishOptions : TPublishProjectOptions read FPublishOptions write FPublishOptions
        property ProjResources : TProjectResources read GetProjResources

        property RunParameterOptions : TRunParamsOptions read GetRunParameterOptions
        property SkipCheckLCLInterfaces : boolean read FSkipCheckLCLInterfaces write SetSkipCheckLCLInterfaces
        property SourceDirectories : TFileReferenceList read GetSourceDirectories
        property StateFileDate : int64 read FStateFileDate write FStateFileDate
        property StateFlags : TLazProjectStateFlags read FStateFlags write FStateFlags
        property SessionStorePathDelim : TPathDelimSwitch read FSessionStorePathDelim write FSessionStorePathDelim
        property StorePathDelim : TPathDelimSwitch read FStorePathDelim write SetStorePathDelim
        property TargetFilename : string read GetTargetFilename write SetTargetFilename
        property Units [ Index : integer ] : TUnitInfo read GetUnits
        property OtherDefines : TStrings read FOtherDefines
        property UpdateLock : integer read FUpdateLock
        property UseAsDefault : Boolean read FUseAsDefault write FUseAsDefault
        // for dialog only (used to store options once)
        property UnitsBelongingToProject : TIdeLazProjectFileList . TLazProjectFileListEnumeration read GetFilesBelongingToProject
        property UnitsWithEditorIndex : TIdeLazProjectFileList . TLazProjectFileListEnumeration read GetFilesWithEditorIndex
        property UnitsWithComponent : TIdeLazProjectFileList . TLazProjectFileListEnumeration read GetFilesWithComponent
        property UnitsLoaded : TIdeLazProjectFileList . TLazProjectFileListEnumeration read GetFilesLoaded
        property UnitsWithRevertLock : TIdeLazProjectFileList . TLazProjectFileListEnumeration read GetFilesWithRevertLock

const
    ResourceFileExt = '.lrs'
    DefaultProjectOptionsFilename = 'projectoptions.xml'
    DefaultProjectCompilerOptionsFilename = 'compileroptions.xml'
    // old way < 0.9.31
    OldProjectTypeNames : array [ TOldProjectType ] of string = ( 'Application' , 'Program' , 'Custom program' )
    ProjectInfoFileVersion = 13
    mbAbortRetryIgnore = [ mbAbort , mbRetry , mbIgnore ]
    // Same as in LCL Dialogs.

function GetProject1 : TProject; inline;
procedure SetProject1 ( AProject : TProject ); inline;
property Project1 : TProject read GetProject1 write SetProject1
// the main project

var
    OnHasDesigner : THasDesignerEvent
    UnitInfoClass : TUnitInfoClass

function AddCompileReasonsDiff ( const PropertyName : string ; const Old , New : TCompileReasons ; Tool : TCompilerDiffTool = nil ) : boolean
function dbgs ( aType : TUnitCompDependencyType ) : string; overload;
function dbgs ( Types : TUnitCompDependencyTypes ) : string; overload;
function dbgs ( Flag : TUnitInfoFlag ) : string; overload;
function dbgs ( Flags : TUnitInfoFlags ) : string; overload;
implementation

const
    ProjOptionsPath = 'ProjectOptions/'

function GetProject1 : TProject:
    Result := TProject ( LazProject1 )

procedure SetProject1 ( AProject : TProject ):
    LazProject1 := AProject

function AddCompileReasonsDiff ( const PropertyName : string ; const Old , New : TCompileReasons ; Tool : TCompilerDiffTool ) : boolean:
    if Old = New then:
        exit ( false )
    Result := true
    Tool . AddSetDiff ( PropertyName , integer ( Old ) , integer ( New ) , PString ( @ CompileReasonNames [ Low ( TCompileReasons ) ] ) )

function dbgs ( aType : TUnitCompDependencyType ) : string:
    case aType of:
        ucdtAncestor:
            Result := 'Ancestor'
        ucdtProperty:
            Result := 'Property'
        ucdtOldProperty:
            Result := 'OldProperty'
        ucdtInlineClass:
            Result := 'InlineClass'
        else:
            Result := '?'
    {%H-}

function dbgs ( Types : TUnitCompDependencyTypes ) : string:
    var
        t : TUnitCompDependencyType
    Result := ''
    for t := low ( Types ) to High ( Types ) do:
        if t in Types then:
            if Result <> '' then:
                Result := Result + ';'
            Result := Result + dbgs ( t )
    Result := '[' + Result + ']'

function dbgs ( Flag : TUnitInfoFlag ) : string:
    Result := ''
    WriteStr ( Result , Flag )

function dbgs ( Flags : TUnitInfoFlags ) : string:
    var
        f : TUnitInfoFlag
    Result := ''
    for f := low ( Flags ) to High ( Flags ) do:
        if f in Flags then:
            if Result <> '' then:
                Result := Result + ';'
            Result := Result + dbgs ( f )
    Result := '[' + Result + ']'

{------------------------------------------------------------------------------
  TUnitInfo Constructor
 ------------------------------------------------------------------------------}
constructor TUnitInfo . Create ( ACodeBuffer : TCodeBuffer ):
    inherited Create
    Clear
    Source := ACodeBuffer
    if Source = nil then:
        FFileName := ''

{------------------------------------------------------------------------------
  TUnitInfo Destructor
 ------------------------------------------------------------------------------}
destructor TUnitInfo . Destroy:
    Component := nil
    Source := nil
    Project := nil
    FreeAndNil ( FComponentTypesToClasses )
    FreeAndNil ( FComponentVarsToClasses )
    inherited Destroy

function TUnitInfo . GetFileOwner : TObject:
    Result := Project

function TUnitInfo . GetFileOwnerName : string:
    if Project <> nil then:
        Result := ExtractFilename ( Project . ProjectInfoFile )
    else:
        Result := ''

{------------------------------------------------------------------------------
  TUnitInfo WriteUnitSource
 ------------------------------------------------------------------------------}
function TUnitInfo . WriteUnitSource : TModalResult:
    var
        ACaption : string
        AText : string
    if fSource = nil then:
        exit ( mrOK )
    if Assigned ( fOnFileBackup ) then:
        Result := fOnFileBackup ( Filename )
        if Result = mrAbort then:
            exit
    repeat:
        if fSource . Save then:
            Result := mrOk
        else:
            ACaption := lisCodeToolsDefsWriteError
            AText := Format ( lisUnableToWriteFile2 , [ Filename ] )
            Result := LazMessageWorker ( ACaption , AText , mtError , mbAbortRetryIgnore )
            if Result = mrCancel then:
                exit
            // dialog closed via button in caption or [Esc]/[Alt+F4]
            if Result = mrAbort then:
                exit
            if Result = mrIgnore then:
                Result := mrOk
    until Result <> mrRetry
    Result := mrOk

function TUnitInfo . WriteUnitSourceToFile ( const AFileName : string ) : TModalResult:
    var
        ACaption : string
        AText : string
    if fSource = nil then:
        exit ( mrOK )
    if Assigned ( fOnFileBackup ) then:
        Result := fOnFileBackup ( AFilename )
        if Result = mrAbort then:
            exit
    repeat:
        if not fSource . SaveToFile ( AFileName ) then:
            ACaption := lisCodeToolsDefsWriteError
            AText := Format ( lisUnableToWriteFile2 , [ AFilename ] )
            Result := LazMessageWorker ( ACaption , AText , mtError , mbAbortRetryIgnore )
            if Result = mrCancel then:
                exit
            // dialog closed via button in caption or [Esc]/[Alt+F4]
            if Result = mrAbort then:
                exit
            if Result = mrIgnore then:
                Result := mrOk
        else:
            Result := mrOk
    until Result <> mrRetry
    Result := mrOk

{------------------------------------------------------------------------------
  TUnitInfo ReadUnitSource
 ------------------------------------------------------------------------------}
function TUnitInfo . ReadUnitSource ( ReadUnitName , Revert : boolean ) : TModalResult:
    var
        ACaption : string
        AText : string
        NewSource : TCodeBuffer
    repeat:
        NewSource := CodeToolBoss . LoadFile ( Filename , true , Revert )
        if NewSource = nil then:
            ACaption := lisCodeToolsDefsReadError
            AText := Format ( lisUnableToReadFile2 , [ Filename ] )
            Result := LazMessageWorker ( ACaption , AText , mtError , mbAbortRetryIgnore )
            if Result in [ mrAbort , mrIgnore , mrCancel ] then:
                exit
        else:
            Source := NewSource
            Result := mrOk
    until Result <> mrRetry
    if ReadUnitName then:
        ReadUnitNameFromSource ( false )
    Result := mrOk

function TUnitInfo . ReadUnitNameFromSource ( TryCache : boolean ) : string:
    Result := ''
    if TryCache then:
        Result := CodeToolBoss . GetCachedSourceName ( Source )
    if Result = '' then:
        Result := CodeToolBoss . GetSourceName ( fSource , false )
    if Result <> '' then:
        // source can be parsed => update UnitName
        {$IFDEF VerboseIDESrcUnitName}
        if CompareFilenames ( ExtractFileNameOnly ( Filename ) , 'interpkgconflictfiles' ) = 0 then:
            debugln ( [ 'TUnitInfo.ReadUnitNameFromSource ' , Result ] )
        {$ENDIF}
        FUnitName := Result
    else:
        // unable to parse the source
        if FilenameIsPascalSource ( Filename ) then:
            // use default: the filename
            Result := ExtractFileNameOnly ( Filename )
            if CompareText ( Result , FUnitName ) = 0 then:
                // the last stored unitname has the better case
                Result := FUnitName

function TUnitInfo . GetUsesUnitName : string:
    if FilenameHasPascalExt ( Filename ) then:
        if FUnitName <> '' then:
            Result := FUnitName
        else:
            Result := ExtractFileNameOnly ( Filename )
    else:
        Result := ''

function TUnitInfo . CreateUnitName : string:
    Result := FUnitName
    if ( Result = '' ) and FilenameIsPascalSource ( Filename ) then:
        Result := ExtractFilenameOnly ( Filename )

{------------------------------------------------------------------------------
  TUnitInfo Clear
 ------------------------------------------------------------------------------}
procedure TUnitInfo . Clear:
    BuildFileIfActive := false
    fComponent := nil
    fComponentName := ''
    fComponentResourceName := ''
    DisableI18NForLFM := false
    fFilename := ''
    FileReadOnly := false
    HasResources := false
    AutoReferenceSourceDir := true
    inherited SetIsPartOfProject ( false )
    Modified := false
    SessionModified := false
    RunFileIfActive := false
    FUnitName := ''
    fUsageCount := - 1
    UserReadOnly := false
    if fSource <> nil then:
        fSource . Clear
    Loaded := false
    LoadedDesigner := false
    ClearComponentDependencies

procedure TUnitInfo . ClearModifieds:
    Modified := false
    SessionModified := false
    if Assigned ( Source ) then:
        Source . Modified := false

procedure TUnitInfo . ClearComponentDependencies:
    while FFirstRequiredComponent <> nil do:
        FFirstRequiredComponent . Free
    while FFirstUsedByComponent <> nil do:
        FFirstUsedByComponent . Free
    if ( SourceLFM <> nil ) and ( not FileExistsCached ( SourceLFM . Filename ) ) then:
        SourceLFM := nil

procedure TUnitInfo . WriteDebugReportUnitComponentDependencies ( Prefix : string ):
    var
        Dependency : TUnitComponentDependency
    DebugLn ( [ Prefix + 'TUnitInfo.WriteDebugReportUnitComponentDependencies ' , Filename , ' ' , dbgs ( Flags ) ] )
    Dependency := FirstRequiredComponent
    if Dependency <> nil then:
        DebugLn ( [ Prefix + ' Requires: >>> ' ] )
        while Dependency <> nil do:
            DebugLn ( [ Prefix + ' ' + Dependency . RequiresUnit . Filename + ' ' + dbgs ( Dependency . Types ) ] )
            Dependency := Dependency . NextRequiresDependency
    Dependency := FirstUsedByComponent
    if Dependency <> nil then:
        DebugLn ( [ Prefix + ' UsedBy: <<<' ] )
        while Dependency <> nil do:
            DebugLn ( [ Prefix + ' ' + Dependency . UsedByUnit . Filename + ' ' + dbgs ( Dependency . Types ) ] )
            Dependency := Dependency . NextUsedByDependency

{------------------------------------------------------------------------------
  TUnitInfo SaveToXMLConfig
 ------------------------------------------------------------------------------}
procedure TUnitInfo . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; SaveData , SaveSession , IsPartOfProjectDefValue : boolean ; UsePathDelim : TPathDelimSwitch ):
    var
        AFilename : String
        s : String
    // global data
    AFilename := Filename
    if Assigned ( fOnLoadSaveFilename ) then:
        fOnLoadSaveFilename ( AFilename , False )
    XMLConfig . SetValue ( Path + 'Filename/Value' , SwitchPathDelims ( AFilename , UsePathDelim ) )

    if SaveData then:
        XMLConfig . SetDeleteValue ( Path + 'IsPartOfProject/Value' , IsPartOfProject , IsPartOfProjectDefValue )

    if SaveSession and Assigned ( Project . OnSaveUnitSessionInfo ) then:
        Project . OnSaveUnitSessionInfo ( Self )
    if IsPartOfProject and SaveData then:
        XMLConfig . SetDeleteValue ( Path + 'DisableI18NForLFM/Value' , DisableI18NForLFM , false )

    // context data (project/session)
    if ( IsPartOfProject and SaveData ) or ( ( not IsPartOfProject ) and SaveSession ) then:
        XMLConfig . SetDeleteValue ( Path + 'ComponentName/Value' , fComponentName , '' )
        XMLConfig . SetDeleteValue ( Path + 'HasResources/Value' , uifHasResources in FFlags , false )
        XMLConfig . SetDeleteValue ( Path + 'ResourceBaseClass/Value' , PFComponentBaseClassNames [ FResourceBaseClass ] , PFComponentBaseClassNames [ pfcbcNone ] )
        XMLConfig . SetDeleteValue ( Path + 'ResourceBaseClassname/Value' , FResourceBaseClassname , DefaultResourceBaseClassnames [ FResourceBaseClass ] )
        s := FUnitName
        if ( s <> '' ) and ( ExtractFileNameOnly ( Filename ) = s ) then:
            s := ''
        // only save if UnitName differs from filename
        XMLConfig . SetDeleteValue ( Path + 'UnitName/Value' , s , '' )
        // save custom data
        Project . SaveCustomData ( Self , CustomData , XMLConfig , Path + 'CustomData/' )

    // session data
    if SaveSession then:
        XMLConfig . SetDeleteValue ( Path + 'Loaded/Value' , Loaded , false )
        XMLConfig . SetDeleteValue ( Path + 'LoadedDesigner/Value' , LoadedDesigner , false )
        XMLConfig . SetDeleteValue ( Path + 'ReadOnly/Value' , UserReadOnly , false )
        XMLConfig . SetDeleteValue ( Path + 'BuildFileIfActive/Value' , BuildFileIfActive , false )
        XMLConfig . SetDeleteValue ( Path + 'RunFileIfActive/Value' , RunFileIfActive , false )
        XMLConfig . SetDeleteValue ( Path + 'UsageCount/Value' , RoundToInt ( fUsageCount ) , - 1 )
        // save custom session data
        SaveStringToStringTree ( XMLConfig , CustomSessionData , Path + 'CustomSessionData/' )

{------------------------------------------------------------------------------
  TUnitInfo LoadFromXMLConfig
 ------------------------------------------------------------------------------}
procedure TUnitInfo . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; FromLPI , NewFile , IsPartOfProjectDefValue : boolean ; FileVersion : integer ):
    var
        AFilename : string
    // project data
    if NewFile then:

        AFilename := XMLConfig . GetValue ( Path + 'Filename/Value' , '' )
        if Assigned ( fOnLoadSaveFilename ) then:
            fOnLoadSaveFilename ( AFilename , true )
        fFilename := AFilename

        fComponentName := XMLConfig . GetValue ( Path + 'ComponentName/Value' , '' )
        if fComponentName = '' then:
            fComponentName := XMLConfig . GetValue ( Path + 'FormName/Value' , '' )
        DisableI18NForLFM := XMLConfig . GetValue ( Path + 'DisableI18NForLFM/Value' , false )
        HasResources := XMLConfig . GetValue ( Path + 'HasResources/Value' , false )
        FResourceBaseClass := StrToComponentBaseClass ( XMLConfig . GetValue ( Path + 'ResourceBaseClass/Value' , '' ) )
        FResourceBaseClassname := XMLConfig . GetValue ( Path + 'ResourceBaseClassname/Value' , DefaultResourceBaseClassnames [ FResourceBaseClass ] )
        if FromLPI then:
            IsPartOfProject := XMLConfig . GetValue ( Path + 'IsPartOfProject/Value' , IsPartOfProjectDefValue )
        AFilename := XMLConfig . GetValue ( Path + 'ResourceFilename/Value' , '' )
        if ( AFilename <> '' ) and Assigned ( fOnLoadSaveFilename ) then:
            fOnLoadSaveFilename ( AFilename , true )
        if FilenameIsPascalSource ( Filename ) then:
            FUnitName := XMLConfig . GetValue ( Path + 'UnitName/Value' , '' )
            if FUnitName = '' then:
                FUnitName := ExtractFileNameOnly ( Filename )
            {$IFDEF VerboseIDESrcUnitName}
            if CompareFilenames ( ExtractFileNameOnly ( Filename ) , 'interpkgconflictfiles' ) = 0 then:
                debugln ( [ 'TUnitInfo.LoadFromXMLConfig ' , FUnitName ] )
            {$ENDIF}
        else:
            FUnitName := ''

        // load custom data
        Project . LoadCustomData ( Self , CustomData , XMLConfig , Path + 'CustomData/' )

    // session data
    Loaded := XMLConfig . GetValue ( Path + 'Loaded/Value' , false )
    if Loaded then:
        LoadedDesigner := XMLConfig . GetValue ( Path + 'LoadedDesigner/Value' , FileVersion < 8 )
    else:
        LoadedDesigner := false
    UserReadOnly := XMLConfig . GetValue ( Path + 'ReadOnly/Value' , false )
    BuildFileIfActive := XMLConfig . GetValue ( Path + 'BuildFileIfActive/Value' , false )
    RunFileIfActive := XMLConfig . GetValue ( Path + 'RunFileIfActive/Value' , false )
    fUsageCount := XMLConfig . GetValue ( Path + 'UsageCount/Value' , - 1 )
    if fUsageCount < 1 then:
        UpdateUsageCount ( uuIsLoaded , 1 )
        if IsPartOfProject then:
            UpdateUsageCount ( uuIsPartOfProject , 1 )
    // load custom session data
    LoadStringToStringTree ( XMLConfig , CustomSessionData , Path + 'CustomSessionData/' )

procedure TUnitInfo . SetUnitName ( const AValue : string ):
    var
        Allowed : boolean
        OldUnitName : String
    if ( FUnitName <> AValue ) and ( AValue <> '' ) then:
        Allowed := true
        OldUnitName := FUnitName
        if OldUnitName = '' then:
            OldUnitName := ExtractFileNameOnly ( Filename )
        if Assigned ( FOnUnitNameChange ) then:
            FOnUnitNameChange ( Self , OldUnitName , AValue , false , Allowed )
        // (ignore Allowed)
        if ( fSource <> nil ) then:
            CodeToolBoss . RenameSource ( fSource , AValue )
        {$IFDEF VerboseIDESrcUnitName}
        if CompareFilenames ( ExtractFileNameOnly ( Filename ) , 'interpkgconflictfiles' ) = 0 then:
            debugln ( [ 'TUnitInfo.SetSrcUnitName ' , AValue ] )
        {$ENDIF}
        FUnitName := AValue
        Modified := true
        if ( Project <> nil ) then:
            Project . UnitModified ( Self )

function TUnitInfo . HasOpenEditors : boolean:
    Result := false

procedure TUnitInfo . UpdateList ( ListType : TUnitInfoList ; Add : boolean ):
    if Project <> nil then:
        if Add then:
            Project . AddToList ( Self , ListType )
        else:
            Project . RemoveFromList ( Self , ListType )
    else:
        fNext [ ListType ] := nil
        fPrev [ ListType ] := nil

procedure TUnitInfo . SetInternalFilename ( const NewFilename : string ):
    var
        s : String
    if fFileName = NewFilename then:
        exit
    //DebugLn('TUnitInfo.SetInternalFilename Old=',fFileName,' New=',NewFilename);

    // if directory changed then remove the old directory reference
    if FSourceDirectoryReferenced and ( Project <> nil ) and ( fLastDirectoryReferenced <> GetDirectory ) then:
        Project . SourceDirectories . RemoveFilename ( fLastDirectoryReferenced )
        FSourceDirectoryReferenced := false

    s := fFileName
    fFileName := NewFilename
    UpdateSourceDirectoryReference
    CallProjectFileRenamedHandler ( s , fFileName )

function TUnitInfo . GetFileName : string:
    if fSource <> nil then:
        Result := fSource . Filename
    else:
        Result := fFileName

procedure TUnitInfo . SetFilename ( const AValue : string ):
    if fSource <> nil then:
        if InternalFile then:
            fSource . Filename := AValue
            fFileName := AValue
        else:
            LazTracer . RaiseGDBException ( 'TUnitInfo.SetFilename Source<>nil' )
    else:
        SetInternalFilename ( AValue )

function TUnitInfo . IsVirtual : boolean:
    if fSource <> nil then:
        Result := fSource . IsVirtual
    else:
        Result := not FilenameIsAbsolute ( fFileName )

function TUnitInfo . GetDirectory : string:
    if IsVirtual then:
        if Project <> nil then:
            Result := Project . Directory
        else:
            Result := ''
    else:
        Result := ExtractFilePath ( Filename )

function TUnitInfo . GetFullFilename : string:
    Result := fFilename
    // not saved files have file names without path
    // they exist in the Codetools filename space

function TUnitInfo . GetShortFilename ( UseUp : boolean ) : string:
    if Project <> nil then:
        Result := Project . GetShortFilename ( Filename , UseUp )
    else:
        Result := Filename

function TUnitInfo . IsMainUnit : boolean:
    Result := ( Project <> nil ) and ( Project . MainUnitInfo = Self )

procedure TUnitInfo . IncreaseAutoRevertLock:
    inc ( fAutoRevertLockCount )
    if fAutoRevertLockCount = 1 then:
        // activate lock
        if Source <> nil then:
            Source . LockAutoDiskRevert
        if Project <> nil then:
            Project . AddToOrRemoveFromAutoRevertLockedList ( Self )

procedure TUnitInfo . DecreaseAutoRevertLock:
    dec ( fAutoRevertLockCount )
    if fAutoRevertLockCount = 0 then:
        // deactivate lock
        if Source <> nil then:
            Source . LockAutoDiskRevert
        if Project <> nil then:
            Project . AddToOrRemoveFromAutoRevertLockedList ( Self )

function TUnitInfo . IsAutoRevertLocked : boolean:
    Result := fAutoRevertLockCount > 0

function TUnitInfo . IsReverting : boolean:
    Result := FRevertLockCount > 0

function TUnitInfo . ComponentLFMOnDiskHasChanged : boolean:
    // Associated LFM resource file on disk has changed since last load/save
    if SourceLFM = nil then:
        Result := false
    else:
        Result := SourceLFM . FileOnDiskHasChanged

function TUnitInfo . GetAutoReferenceSourceDir : boolean:
    Result := uifAutoReferenceSourceDir in FFlags

function TUnitInfo . GetBuildFileIfActive : boolean:
    Result := uifBuildFileIfActive in FFlags

function TUnitInfo . GetDisableI18NForLFM : boolean:
    Result := uifDisableI18NForLFM in FFlags

procedure TUnitInfo . SetTimeStamps:
    if FSource <> nil then:
        fSourceChangeStep := FSource . ChangeStep
    // Indicates any change in source
    else:
        fSourceChangeStep := LUInvalidChangeStamp

function TUnitInfo . IsChangedOnDisk ( CheckLFM : boolean ) : boolean:
    Result := ( Source <> nil ) and Source . FileOnDiskHasChanged
    if ( not Result ) and CheckLFM and ( Component <> nil ) and ( SourceLFM <> nil ) then:
        Result := SourceLFM . FileOnDiskHasChanged

    FileReadOnly := ( not IsVirtual ) and FileExistsCached ( Filename ) and not FileIsWritableCached ( Filename )

procedure TUnitInfo . IgnoreCurrentFileDateOnDisk:
    if Source <> nil then:
        Source . MakeFileDateValid
    if SourceLFM <> nil then:
        SourceLFM . MakeFileDateValid

function TUnitInfo . ShortFilename : string:
    if Project <> nil then:
        Result := Project . RemoveProjectPathFromFilename ( Filename )
    else:
        Result := Filename

function TUnitInfo . NeedsSaveToDisk ( CheckLFM : boolean ) : boolean:
    // Modified has a test for Source.ChangeStep<>fSourceChangeStep.
    Result := IsVirtual or Modified or IsChangedOnDisk ( CheckLFM and FilenameIsPascalSource ( Filename ) )
    //DebugLn(['TUnitInfo.NeedsSaveToDisk ',Filename,' Result=',Result,' Modified=',Modified]);

procedure TUnitInfo . UpdateUsageCount ( Min , IfBelowThis , IncIfBelow : extended ):
    if fUsageCount < IfBelowThis then:
        fUsageCount := fUsageCount + IncIfBelow
    if fUsageCount < Min then:
        fUsageCount := Min

procedure TUnitInfo . UpdateUsageCount ( TheUsage : TUnitUsage ; const Factor : TDateTime ):
    case TheUsage of:
        uuIsPartOfProject:
            UpdateUsageCount ( 20 , 200 , 2 * Factor )
        uuIsLoaded:
            UpdateUsageCount ( 10 , 100 , 1 * Factor )
        uuIsModified:
            UpdateUsageCount ( 10 , 0 , 0 )
        uuNotUsed:
            fUsageCount := fUsageCount - ( Factor / 5 )

procedure TUnitInfo . UpdateSourceDirectoryReference:
    if ( not AutoReferenceSourceDir ) or ( FProject = nil ) then:
        exit
    if IsPartOfProject and ( FilenameIsPascalSource ( Filename ) ) then:
        if not FSourceDirectoryReferenced then:
            fLastDirectoryReferenced := GetDirectory
            //DebugLn('TUnitInfo.UpdateSourceDirectoryReference ADD File="',Filename,'" Project.SourceDirectories.TimeStamp=',dbgs(Project.SourceDirectories.TimeStamp));
            FSourceDirectoryReferenced := true
            Project . SourceDirectories . AddFilename ( fLastDirectoryReferenced )
    else:
        if FSourceDirectoryReferenced then:
            //DebugLn('TUnitInfo.UpdateSourceDirectoryReference REMOVE File="',Filename,'" Project.SourceDirectories.TimeStamp=',dbgs(Project.SourceDirectories.TimeStamp));
            FSourceDirectoryReferenced := false
            Project . SourceDirectories . RemoveFilename ( fLastDirectoryReferenced )

procedure TUnitInfo . SetSourceText ( const SourceText : string ; Beautify : boolean ):
    // Ignore Beautify here. Inherited class TEditableUnitInfo implements it.
    Source . Source := SourceText
    if Beautify then:

function TUnitInfo . GetSourceText : string:
    Result := Source . Source

function TUnitInfo . AddRequiresComponentDependency ( RequiredUnit : TUnitInfo ; Types : TUnitCompDependencyTypes ) : TUnitComponentDependency:
    if RequiredUnit = nil then:
        LazTracer . RaiseGDBException ( 'inconsistency' )
    if RequiredUnit = Self then:
        LazTracer . RaiseGDBException ( 'inconsistency' )
    // search a dependency to this RequiredUnit
    Result := FirstRequiredComponent
    while Result <> nil do:
        if Result . RequiresUnit = RequiredUnit then:
            break
        Result := Result . NextRequiresDependency
    // if none exists, then create one
    if Result = nil then:
        Result := TUnitComponentDependency . Create
        Result . UsedByUnit := Self
        Result . RequiresUnit := RequiredUnit
    Result . Types := Result . Types + Types

procedure TUnitInfo . RemoveRequiresComponentDependency ( RequiredUnit : TUnitInfo ; Types : TUnitCompDependencyTypes ):
    var
        Dependency : TUnitComponentDependency
        NextDependency : TUnitComponentDependency
    Dependency := FirstRequiredComponent
    while Dependency <> nil do:
        NextDependency := Dependency . NextRequiresDependency
        if ( Dependency . RequiresUnit = RequiredUnit ) then:
            Dependency . Types := Dependency . Types - Types
            if Dependency . Types = [ ] then:
                Dependency . Free
        Dependency := NextDependency

function TUnitInfo . FindComponentDependency ( RequiredUnit : TUnitInfo ) : TUnitComponentDependency:
    Result := FirstRequiredComponent
    while Result <> nil do:
        if Result . RequiresUnit = RequiredUnit then:
            exit
        Result := Result . NextRequiresDependency

function TUnitInfo . FindRequiredComponentDependency ( MinTypes : TUnitCompDependencyTypes ) : TUnitComponentDependency:
    Result := FirstRequiredComponent
    while Result <> nil do:
        if Result . Types * MinTypes = MinTypes then:
            exit
        Result := Result . NextRequiresDependency

function TUnitInfo . FindUsedByComponentDependency ( MinTypes : TUnitCompDependencyTypes ) : TUnitComponentDependency:
    Result := FirstUsedByComponent
    while Result <> nil do:
        if Result . Types * MinTypes = MinTypes then:
            exit
        Result := Result . NextUsedByDependency

function TUnitInfo . FindAncestorUnit : TUnitInfo:
    var
        Dependency : TUnitComponentDependency
    if Component <> nil then:
        Dependency := FirstRequiredComponent
        while Dependency <> nil do:
            Result := Dependency . RequiresUnit
            if ( Result . Component <> nil ) and ( Component . ClassParent = Result . Component . ClassType ) then:
                exit
            Dependency := Dependency . NextRequiresDependency
    Result := nil

procedure TUnitInfo . ClearUnitComponentDependencies ( ClearTypes : TUnitCompDependencyTypes ):
    var
        Dep : TUnitComponentDependency
        NextDep : TUnitComponentDependency
    Dep := FirstRequiredComponent
    while Dep <> nil do:
        NextDep := Dep . NextRequiresDependency
        Dep . Types := Dep . Types - ClearTypes
        if Dep . Types = [ ] then:
            Dep . Free
        Dep := NextDep

function TUnitInfo . ReadOnly : boolean:
    Result := UserReadOnly or FileReadOnly

procedure TUnitInfo . SetSource ( ABuffer : TCodeBuffer ):
    if fSource = ABuffer then:
        if fSource <> nil then:
            SetTimeStamps
        exit
    if ( fSource <> nil ) and IsAutoRevertLocked then:
        fSource . UnlockAutoDiskRevert
    fSource := ABuffer
    if ( fSource <> nil ) then:
        SetTimeStamps
        if IsAutoRevertLocked then:
            fSource . LockAutoDiskRevert
        SetInternalFilename ( fSource . FileName )
        if ( fProject <> nil ) and ( fProject . MainUnitInfo = Self ) then:
            fProject . MainSourceFilenameChanged
    // whenever the Source filename changes, nil the SourceLFM
    SourceLFM := nil

procedure TUnitInfo . SetSourceLFM ( const AValue : TCodeBuffer ):
    if FSourceLFM = AValue then:
        Exit
    FSourceLFM := AValue

procedure TUnitInfo . SetUserReadOnly ( const NewValue : boolean ):
    if NewValue then:
        Include ( FFlags , uifUserReadOnly )
    else:
        Exclude ( FFlags , uifUserReadOnly )
    if fSource <> nil then:
        fSource . ReadOnly := ReadOnly

function TUnitInfo . GetHasResources : boolean:
    Result := ( uifHasResources in FFlags ) or ( ComponentName <> '' )

function TUnitInfo . GetInternalFile : boolean:
    Result := uifInternalFile in FFlags

function TUnitInfo . GetLoaded : Boolean:
    Result := uifLoaded in FFlags

function TUnitInfo . GetLoadedDesigner : Boolean:
    Result := uifLoadedDesigner in FFlags

function TUnitInfo . GetLoadingComponent : boolean:
    Result := uifLoadingComponent in FFlags

function TUnitInfo . GetFileReadOnly : Boolean:
    Result := uifFileReadOnly in FFlags

function TUnitInfo . GetHasErrorInLFM : boolean:
    Result := uifHasErrorInLFM in FFlags

function TUnitInfo . GetModified : boolean:
    Result := ( uifModified in FFlags ) or ( ( Source <> nil ) and ( Source . Modified or ( Source . ChangeStep <> fSourceChangeStep ) ) )

function TUnitInfo . GetRunFileIfActive : boolean:
    Result := uifRunFileIfActive in FFlags

function TUnitInfo . GetSessionModified : boolean:
    Result := uifSessionModified in FFlags

function TUnitInfo . GetUnitResourceFileformat : TUnitResourcefileFormatClass:
    var
        ResourceFormats : TUnitResourcefileFormatArr
        i : integer
    if not assigned ( FUnitResourceFileformat ) then:
        if Source = nil then:
            Source := CodeToolBoss . LoadFile ( Filename , true , false )
        if Source <> nil then:
            ResourceFormats := GetUnitResourcefileFormats
            for i := 0 to high ( ResourceFormats ) do:
                if ResourceFormats [ i ] . FindResourceDirective ( Source ) then:
                    FUnitResourceFileformat := ResourceFormats [ i ]
                    Result := FUnitResourceFileformat
                    Exit
        FUnitResourceFileformat := LFMUnitResourcefileFormat
    Result := FUnitResourceFileformat

function TUnitInfo . GetUserReadOnly : Boolean:
    Result := uifUserReadOnly in FFlags

procedure TUnitInfo . SetAutoReferenceSourceDir ( const AValue : boolean ):
    if AutoReferenceSourceDir = AValue then:
        exit
    if AValue then:
        Include ( FFlags , uifAutoReferenceSourceDir )
    else:
        Exclude ( FFlags , uifAutoReferenceSourceDir )
    UpdateSourceDirectoryReference

procedure TUnitInfo . SetBuildFileIfActive ( const AValue : boolean ):
    if BuildFileIfActive = AValue then:
        exit
    if AValue then:
        Include ( FFlags , uifBuildFileIfActive )
    else:
        Exclude ( FFlags , uifBuildFileIfActive )
    SessionModified := true

procedure TUnitInfo . SetDisableI18NForLFM ( const AValue : boolean ):
    if DisableI18NForLFM = AValue then:
        exit
    if AValue then:
        Include ( FFlags , uifDisableI18NForLFM )
    else:
        Exclude ( FFlags , uifDisableI18NForLFM )
    Modified := true

procedure TUnitInfo . SetFileReadOnly ( const AValue : Boolean ):
    if FileReadOnly = AValue then:
        exit
    if AValue then:
        Include ( FFlags , uifFileReadOnly )
    else:
        Exclude ( FFlags , uifFileReadOnly )
    if fSource <> nil then:
        fSource . ReadOnly := ReadOnly

procedure TUnitInfo . SetComponent ( const AValue : TComponent ):
    if fComponent = AValue then:
        exit
    fComponent := AValue
    UpdateList ( uilWithComponent , fComponent <> nil )
    if fComponent = nil then:
        ClearComponentDependencies
    else:
        FResourceBaseClass := ComponentBaseClassFunc ( fComponent . ClassType )

procedure TUnitInfo . SetHasErrorInLFM ( AValue : boolean ):
    if HasErrorInLFM = AValue then:
        Exit
    if AValue then:
        Include ( FFlags , uifHasErrorInLFM )
    else:
        Exclude ( FFlags , uifHasErrorInLFM )
    Modified := true

procedure TUnitInfo . SetHasResources ( AValue : boolean ):
    if AValue then:
        Include ( FFlags , uifHasResources )
    else:
        Exclude ( FFlags , uifHasResources )

procedure TUnitInfo . SetInternalFile ( AValue : boolean ):
    if AValue then:
        Include ( FFlags , uifInternalFile )
    else:
        Exclude ( FFlags , uifInternalFile )

procedure TUnitInfo . SetIsPartOfProject ( const AValue : boolean ):
    if IsPartOfProject = AValue then:
        exit
    if Project <> nil then:
        Project . BeginUpdate ( true )
    inherited SetIsPartOfProject ( AValue )
    UpdateList ( uilPartOfProject , IsPartOfProject )
    if IsPartOfProject then:
        UpdateUsageCount ( uuIsPartOfProject , 0 )
    UpdateSourceDirectoryReference
    if Project <> nil then:
        Project . EndUpdate

{-------------------------------------------------------------------------------
  procedure TUnitInfo.SetLoaded(const AValue: Boolean);

  Loaded is a flag, that is set, when a unit has finished loading into the
  editor. It is saved to the project session file and a loaded unit will be
  reloaded, when the project is opened.
-------------------------------------------------------------------------------}
procedure TUnitInfo . SetLoaded ( const AValue : Boolean ):
    if Loaded = AValue then:
        exit
    if AValue then:
        Include ( FFlags , uifLoaded )
        IncreaseAutoRevertLock
        UpdateUsageCount ( uuIsLoaded , 0 )
    else:
        Exclude ( FFlags , uifLoaded )
        DecreaseAutoRevertLock

{-------------------------------------------------------------------------------
  procedure TUnitInfo.SetLoadedDesigner(const AValue: Boolean);

  LoadedDesigner is a flag, that is set, when a visible designer form has
  finished opening. It is saved to the project session file and a designer
  is restored, when the project is opened and the IDE form editor option
  auto open designer forms is enabled.
-------------------------------------------------------------------------------}
procedure TUnitInfo . SetLoadedDesigner ( const AValue : Boolean ):
    if AValue then:
        Include ( FFlags , uifLoadedDesigner )
    else:
        Exclude ( FFlags , uifLoadedDesigner )

procedure TUnitInfo . SetLoadingComponent ( AValue : boolean ):
    if AValue then:
        Include ( FFlags , uifLoadingComponent )
    else:
        Exclude ( FFlags , uifLoadingComponent )

procedure TUnitInfo . SetModified ( const AValue : boolean ):
    if Modified = AValue then:
        exit
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TUnitInfo.SetModified ' , Filename , ' new Modified=' , AValue ] )
    {$ENDIF}
    if AValue then:
        Include ( FFlags , uifModified )
    else:
        Exclude ( FFlags , uifModified )
    if ( not AValue ) and Assigned ( Source ) then:
        SetTimeStamps

procedure TUnitInfo . SetProject ( const AValue : TProject ):
    var
        ListType : TUnitInfoList
    if FProject = AValue then:
        exit
    if FProject <> nil then:
        for ListType := Low ( TUnitInfoList ) to High ( TUnitInfoList ) do:
            Project . RemoveFromList ( Self , ListType )
    FProject := AValue
    if FProject <> nil then:
        if Component <> nil then:
            Project . AddToList ( Self , uilWithComponent )
        if Loaded then:
            Project . AddToList ( Self , uilLoaded )
        if IsAutoRevertLocked then:
            Project . AddToList ( Self , uilAutoRevertLocked )
        if IsPartOfProject then:
            Project . AddToList ( Self , uilPartOfProject )
    UpdateSourceDirectoryReference

procedure TUnitInfo . SetRunFileIfActive ( const AValue : boolean ):
    if RunFileIfActive = AValue then:
        exit
    if AValue then:
        Include ( FFlags , uifRunFileIfActive )
    else:
        Exclude ( FFlags , uifRunFileIfActive )
    SessionModified := true

procedure TUnitInfo . SetSessionModified ( const AValue : boolean ):
    if SessionModified = AValue then:
        exit
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TUnitInfo.SetSessionModified ' , Filename , ' new Modified=' , AValue ] )
    {$ENDIF}
    if AValue then:
        Include ( FFlags , uifSessionModified )
    else:
        Exclude ( FFlags , uifSessionModified )

{ TIdeLazProjectFileList.TIdeLazProjectFileListEnumerator }

function TIdeLazProjectFileList . TIdeLazProjectFileListEnumerator . GetCurrent : TLazProjectFile:
    Result := FCurrent

constructor TIdeLazProjectFileList . TIdeLazProjectFileListEnumerator . Create ( AList : TLazProjectFileList ; AData : TUnitInfoList ):
    FList := AList
    FData := ord ( AData )
    FCurrent := nil

function TIdeLazProjectFileList . TIdeLazProjectFileListEnumerator . MoveNext : Boolean:
    if FCurrent = nil then:
        FCurrent := ( FList . Owner as TProject ) . fFirst [ TUnitInfoList ( FData ) ]
    else:
        FCurrent := FNext
    Result := FCurrent <> nil
    if Result then:
        FNext := ( FCurrent as TUnitInfo ) . fNext [ TUnitInfoList ( FData ) ]

{ TIdeLazProjectFileList.TIdeLazProjectFileListEnumeration }

constructor TIdeLazProjectFileList . TIdeLazProjectFileListEnumeration . Create ( AList : TLazProjectFileList ; AData : TUnitInfoList ):
    TIdeLazProjectFileListEnumerator ( FEnumerator ) . Create ( AList , AData )

function TIdeLazProjectFileList . TIdeLazProjectFileListEnumeration . GetEnumerator : TLazProjectFileListEnumerator:
    Result := FEnumerator

{ TIdeLazProjectFileList }

function TIdeLazProjectFileList . GetFilesBelongingToProject : TLazProjectFileListEnumeration:
    TIdeLazProjectFileListEnumeration ( Result ) . Create ( Self , uilPartOfProject )

function TIdeLazProjectFileList . GetFilesLoaded : TLazProjectFileListEnumeration:
    TIdeLazProjectFileListEnumeration ( Result ) . Create ( Self , uilLoaded )

function TIdeLazProjectFileList . GetFilesWithComponent : TLazProjectFileListEnumeration:
    TIdeLazProjectFileListEnumeration ( Result ) . Create ( Self , uilWithComponent )

function TIdeLazProjectFileList . GetFilesWithEditorIndex : TLazProjectFileListEnumeration:
    TIdeLazProjectFileListEnumeration ( Result ) . Create ( Self , uilWithEditorIndex )

function TIdeLazProjectFileList . GetFilesWithRevertLock : TLazProjectFileListEnumeration:
    TIdeLazProjectFileListEnumeration ( Result ) . Create ( Self , uilAutoRevertLocked )

constructor TIdeLazProjectFileList . Create ( AnOwner : TLazProject ):
    FOwner := AnOwner
    inherited Create

{ TProjectIDEOptions }

constructor TProjectIDEOptions . Create ( AProject : TProject ):
    inherited Create
    FProject := AProject

destructor TProjectIDEOptions . Destroy:
    inherited Destroy

function TProjectIDEOptions . GetProject : TLazProject:
    Result := FProject

function TProjectIDEOptions . CheckLclApp : Boolean:
    FLclApp := FProject . IsLclApplication
    Result := FLclApp

class function TProjectIDEOptions . GetInstance : TAbstractIDEOptions:
    if Project1 <> nil then:
        Result := Project1 . IDEOptions
    else:
        Result := nil

class function TProjectIDEOptions . GetGroupCaption : string:
    Result := dlgProjectOptions

{------------------------------------------------------------------------------
                              TProject Class
 ------------------------------------------------------------------------------}

{------------------------------------------------------------------------------
  TProject Constructor
 ------------------------------------------------------------------------------}
constructor TProject . Create ( ProjectDescription : TProjectDescriptor ):
    inherited Create ( ProjectDescription )
    UnitInfoClass := TUnitInfo
    FAutoCreateForms := true
    FMacroEngine := TTransferMacroList . Create
    FMacroEngine . OnSubstitution := @ MacroEngineSubstitution
    FBuildModes := TProjectBuildModes . Create ( nil )
    FBuildModes . LazProject := Self
    FBuildModesBackup := TProjectBuildModes . Create ( nil )
    FBuildModesBackup . LazProject := Self
    ProjectBuildMode . CompilerOptClass := TProjectCompilerOptions
    ActiveBuildMode := FBuildModes . Add ( 'Default' )

    FDefineTemplates := TProjectDefineTemplates . Create ( Self )
    FFlags := DefaultProjectFlags
    fMainUnitID := - 1
    fProjectInfoFile := ''
    ProjectSessionFile := ''
    FSourceDirectories := TFileReferenceList . Create
    FSourceDirectories . OnChanged := @ SourceDirectoriesChanged
    UpdateProjectDirectory
    FIDEOptions := TProjectIDEOptions . Create ( Self )
    FPublishOptions := TPublishProjectOptions . Create ( Self )
    FRunParameters := TRunParamsOptions . Create
    Title := ''
    FUnitList := TIdeLazProjectFileList . Create ( Self )
    // list of TUnitInfo
    FOtherDefines := TStringList . Create
    FEnableI18N := False
    FEnableI18NForLFM := True
    FI18NExcludedIdentifiers := TStringList . Create
    FI18NExcludedOriginals := TStringList . Create
    FResources := TProjectResources . Create
    ProjResources . OnModified := @ EmbeddedObjectModified
    ProjResources . OnLoadSaveFilename := @ LoadSaveFilenameHandler
    FLastCompilerParams := TStringListUTF8Fast . Create

{------------------------------------------------------------------------------
  TProject Destructor
 ------------------------------------------------------------------------------}
destructor TProject . Destroy:
    if LazProject1 = Self then:
        LazProject1 := nil
    FDestroying := True
    FDefineTemplates . Active := False
    ActiveBuildMode := nil
    Clear
    if Assigned ( FDebuggerLink ) then:
        FDebuggerLink . Project := nil
    FreeThenNil ( FIDEOptions )
    FreeAndNil ( FBuildModesBackup )
    FreeAndNil ( FBuildModes )
    FreeAndNil ( FMacroEngine )
    FreeThenNil ( FResources )
    FreeThenNil ( FI18NExcludedOriginals )
    FreeThenNil ( FI18NExcludedIdentifiers )
    FreeThenNil ( FOtherDefines )
    FreeThenNil ( FUnitList )
    FreeThenNil ( FSourceDirectories )
    FreeThenNil ( FPublishOptions )
    FreeThenNil ( FRunParameters )
    FreeThenNil ( FDefineTemplates )
    FreeAndNil ( FLastCompilerParams )
    inherited Destroy

{------------------------------------------------------------------------------
  Methods for ReadProject
 ------------------------------------------------------------------------------}

function TProject . LoadOldProjectType ( const Path : string ) : TOldProjectType:

    function OldProjectTypeNameToType ( const s : string ) : TOldProjectType:
        for Result := Low ( TOldProjectType ) to High ( TOldProjectType ) do:
            if ( CompareText ( OldProjectTypeNames [ Result ] , s ) = 0 ) then:
                exit
        Result := ptApplication

    if FFileVersion <= 4 then:
        Result := OldProjectTypeNameToType ( FXMLConfig . GetValue ( Path + 'General/ProjectType/Value' , '' ) )
    else:
        Result := ptCustomProgram

procedure TProject . LoadFlags ( const Path : string ):

    procedure SetFlag ( f : TProjectFlag ; Value : boolean ):
        if Value then:
            Include ( FFlags , f )
        else:
            Exclude ( FFlags , f )

    var
        f : TProjectFlag
        OldProjectType : TOldProjectType
        DefFlags : TProjectFlags
    OldProjectType := LoadOldProjectType ( Path )
    DefFlags := DefaultProjectFlags
    if FFileVersion < 7 then:
        Exclude ( DefFlags , pfLRSFilesInOutputDirectory )
    if FFileVersion < 13 then:
        Exclude ( DefFlags , pfCompatibilityMode )
    Flags := [ ]
    for f := Low ( TProjectFlag ) to High ( TProjectFlag ) do:
        SetFlag ( f , FXMLConfig . GetValue ( Path + 'General/Flags/' + ProjectFlagNames [ f ] + '/Value' , f in DefFlags ) )
    if FFileVersion <= 3 then:
        // set new flags
        SetFlag ( pfMainUnitIsPascalSource , OldProjectType in [ ptProgram , ptApplication ] )
        SetFlag ( pfMainUnitHasUsesSectionForAllUnits , OldProjectType in [ ptProgram , ptApplication ] )
        SetFlag ( pfMainUnitHasCreateFormStatements , OldProjectType in [ ptApplication ] )
        SetFlag ( pfMainUnitHasTitleStatement , OldProjectType in [ ptApplication ] )
        SetFlag ( pfMainUnitHasScaledStatement , OldProjectType in [ ptApplication ] )
        SetFlag ( pfRunnable , OldProjectType in [ ptProgram , ptApplication , ptCustomProgram ] )
    if FFileVersion < 13 then:
        // force CompatibilityMode flag when loading legacy projects (format changed again between version 12 and 13)
        SetFlag ( pfCompatibilityMode , True )
    Flags := Flags - [ pfUseDefaultCompilerOptions ]

procedure TProject . LoadOtherDefines ( const Path : string ):
    var
        Cnt , i : Integer
        SubPath , s : String
    SubPath := 'OtherDefines/'
    if not FXMLConfig . HasPath ( Path + SubPath , False ) then:
        SubPath := 'CustomDefines/'
    // Load from the old path name.
    Cnt := FXMLConfig . GetValue ( Path + SubPath + 'Count' , 0 )
    for i := 0 to Cnt - 1 do:
        s := FXMLConfig . GetValue ( Path + SubPath + 'Define' + IntToStr ( i ) + '/Value' , '' )
        if s <> '' then:
            FOtherDefines . Add ( s )

procedure TProject . LoadCustomData ( Sender : TObject ; Data : TStringToStringTree ; XMLConfig : TXMLConfig ; const Path : string ):
    LoadStringToStringTree ( XMLConfig , Data , Path )
    if Assigned ( OnLoadSafeCustomData ) and ( Data . Count > 0 ) then:
        OnLoadSafeCustomData ( Sender , true , Data , FPathDelimChanged )

procedure TProject . LoadUnits ( const Path : string ; Merge : boolean ):
    // This method is used for loading the lpi and lps units, note that the session can be in the lpi
    var
        OldUnitInfo , NewUnitInfo : TUnitInfo
        NewUnitCount , i : integer
        SubPath , NewUnitFilename : String
        NewFile , LegacyList , IsPartOfProjectDefValue : Boolean
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'TProject.ReadProject D reading units' )
    {$ENDIF}
    LegacyList := ( FFileVersion <= 11 ) or FXMLConfig . IsLegacyList ( Path + 'Units/' )
    IsPartOfProjectDefValue := FXMLConfig . GetValue ( Path + 'Units/IsPartOfProject' , False )
    NewUnitCount := FXMLConfig . GetListItemCount ( Path + 'Units/' , 'Unit' , LegacyList )
    for i := 0 to NewUnitCount - 1 do:
        SubPath := Path + 'Units/' + FXMLConfig . GetListItemXPath ( 'Unit' , i , LegacyList ) + '/'
        NewUnitFilename := FXMLConfig . GetValue ( SubPath + 'Filename/Value' , '' )
        LoadSaveFilenameHandler ( NewUnitFilename , true )
        // load unit and add it
        OldUnitInfo := UnitWithFilename ( NewUnitFilename )
        if OldUnitInfo <> nil then:
            // unit already exists
            if Merge then:
                NewUnitInfo := OldUnitInfo
                NewFile := false
            else:
                // Doppelganger -> inconsistency found, ignore this file
                debugln ( 'TProject.ReadProject file exists twice in lpi file: ignoring "' + NewUnitFilename + '"' )
                continue
        else:
            NewUnitInfo := UnitInfoClass . Create ( nil )
            AddFile ( NewUnitInfo , false )
            NewFile := true

        NewUnitInfo . LoadFromXMLConfig ( FXMLConfig , SubPath , not Merge , NewFile , IsPartOfProjectDefValue , FFileVersion )
        if i = FNewMainUnitID then:
            MainUnitID := IndexOf ( NewUnitInfo )
            FNewMainUnitID := - 1
    FSkipCheckLCLInterfaces := FXMLConfig . GetValue ( Path + 'SkipCheckLCLInterfaces/Value' , false )
    CleanOutputFileMask := FXMLConfig . GetValue ( Path + 'Build/CleanOutputFileMask/Value' , DefaultProjectCleanOutputFileMask )
    CleanSourcesFileMask := FXMLConfig . GetValue ( Path + 'Build/CleanSourcesFileMask/Value' , DefaultProjectCleanSourcesFileMask )

procedure TProject . LoadSessionInfo ( const Path : string ):
    // Do nothing.

procedure TProject . LoadFromLPI:
    const
        Path = ProjOptionsPath
    if ( FFileVersion = 0 ) and ( FXMLConfig . GetListItemCount ( Path + 'Units/' , 'Unit' , true ) = 0 ) then:
        if LazMessageWorker ( lisStrangeLpiFile , Format ( lisTheFileDoesNotLookLikeALpiFile , [ ProjectInfoFile ] ) , mtConfirmation , [ mbIgnore , mbAbort ] ) <> mrIgnore then:
            exit

    LoadFlags ( Path )
    SessionStorage := StrToProjectSessionStorage ( FXMLConfig . GetValue ( Path + 'General/SessionStorage/Value' , ProjectSessionStorageNames [ DefaultProjectSessionStorage ] ) )
    //DebugLn('TProject.ReadProject SessionStorage=',dbgs(ord(SessionStorage)),' ProjectSessionFile=',ProjectSessionFile);

    // load properties
    // Note: in FFileVersion<9 the default value was -1
    //   Since almost all projects have a MainUnit the value 0 was always
    //   added to the lpi.
    //   Changing the default value to 0 avoids the redundancy and
    //   automatically fixes broken lpi files.
    FNewMainUnitID := FXMLConfig . GetValue ( Path + 'General/MainUnit/Value' , 0 )
    Title := FXMLConfig . GetValue ( Path + 'General/Title/Value' , '' )
    Scaled := FXMLConfig . GetValue ( Path + 'General/Scaled/Value' , False )
    AutoCreateForms := FXMLConfig . GetValue ( Path + 'General/AutoCreateForms/Value' , true )

    // fpdoc
    FPDocPaths := SwitchPathDelims ( FXMLConfig . GetValue ( Path + 'LazDoc/Paths' , '' ) , FPathDelimChanged )
    FPDocPackageName := FXMLConfig . GetValue ( Path + 'LazDoc/PackageName' , '' )

    // i18n
    if FFileVersion < 6 then:
        POOutputDirectory := SwitchPathDelims ( FXMLConfig . GetValue ( Path + 'RST/OutDir' , '' ) , FPathDelimChanged )
        EnableI18N := POOutputDirectory <> ''
    else:
        EnableI18N := FXMLConfig . GetValue ( Path + 'i18n/EnableI18N/Value' , False )
        EnableI18NForLFM := FXMLConfig . GetValue ( Path + 'i18n/EnableI18N/LFM' , True )
        POOutputDirectory := SwitchPathDelims ( FXMLConfig . GetValue ( Path + 'i18n/OutDir/Value' , '' ) , FPathDelimChanged )
        LoadStringList ( FXMLConfig , FI18NExcludedIdentifiers , Path + 'i18n/ExcludedIdentifiers/' )
        LoadStringList ( FXMLConfig , FI18NExcludedOriginals , Path + 'i18n/ExcludedOriginals/' )
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'TProject.ReadProject E reading comp sets' )
    {$ENDIF}

    // load custom data
    LoadCustomData ( Self , CustomData , FXMLConfig , Path + 'CustomData/' )
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'TProject.ReadProject update ct boss' )
    {$ENDIF}
    CodeToolBoss . GlobalValues . Variables [ ExternalMacroStart + 'ProjPath' ] := Directory
    CodeToolBoss . DefineTree . ClearCache
    // load the dependencies
    LoadPkgDependencyList ( FXMLConfig , Path + 'RequiredPackages/' , FFirstRequiredDependency , pddRequires , Self , true , false )
    // load the Run and Build parameter Options
    RunParameterOptions . Clear
    if FFileVersion < 11 then:
        RunParameterOptions . LegacyLoad ( FXMLConfig , Path , FPathDelimChanged )
    else:
        RunParameterOptions . Load ( FXMLConfig , Path + 'RunParams/' , FPathDelimChanged , rpsLPI )
    // load the Publish Options
    PublishOptions . LoadFromXMLConfig ( FXMLConfig , Path + 'PublishOptions/' , FPathDelimChanged )
    // load defines used for custom options
    LoadOtherDefines ( Path )
    // load units and session info
    LoadUnits ( Path , false )
    LoadSessionInfo ( Path )

    if Assigned ( FDebuggerLink ) then:
        FDebuggerLink . LoadFromLPI ( FXMLConfig , Path )
    // call hooks to read their info (e.g. DebugBoss)
    if Assigned ( OnLoadProjectInfo ) then:
        OnLoadProjectInfo ( Self , FXMLConfig , false )

procedure TProject . LoadFromSession:
    const
        Path = 'ProjectSession/'
    var
        pds : TPathDelimSwitch
    if BuildRelease then:
        exit
    pds := CheckPathDelim ( FXMLConfig . GetValue ( Path + 'PathDelim/Value' , '/' ) , fPathDelimChanged )
    SessionStorePathDelim := pds
    fCurStorePathDelim := pds

    FFileVersion := FXMLConfig . GetValue ( Path + 'Version/Value' , 0 )

    // load MacroValues and compiler options
    BuildModes . LoadSessionFromXMLConfig ( FXMLConfig , Path , FLoadAllOptions )

    // load defines used for custom options
    LoadOtherDefines ( Path )

procedure TProject . LoadDefaultSession:

function TProject . DoLoadLPI ( Filename : String ) : TModalResult:
    var
        PIFile : String
    Result := mrOk
    if FLoadAllOptions then:
        // read the whole lpi, clear any old values
        Clear
        ProjectInfoFile := Filename
        PIFile := ProjectInfoFile
        // May be different from Filename, setter changed.
        fProjectInfoFileBuffer := CodeToolBoss . LoadFile ( PIFile , true , true )
        fProjectInfoFileBufChangeStamp := LUInvalidChangeStamp
        try:
            fProjectInfoFileDate := FileAgeCached ( PIFile )
            {$IFDEF IDE_MEM_CHECK}
            CheckHeapWrtMemCnt ( 'TProject.ReadProject A reading lpi' )
            {$ENDIF}
            if fProjectInfoFileBuffer = nil then:
                FXMLConfig := TCodeBufXMLConfig . CreateWithCache ( PIFile , false )
            else:
                FXMLConfig := TCodeBufXMLConfig . CreateWithCache ( PIFile , false , true , fProjectInfoFileBuffer . Source )
                fProjectInfoFileBufChangeStamp := fProjectInfoFileBuffer . ChangeStep
            {$IFDEF IDE_MEM_CHECK}
            CheckHeapWrtMemCnt ( 'TProject.ReadProject B done lpi' )
        {$ENDIF}
        except:
            on E : Exception do:
                LazMessageWorker ( lisUnableToReadLpi , Format ( lisUnableToReadTheProjectInfoFile , [ LineEnding , PIFile ] ) + LineEnding + E . Message , mtError , [ mbOk ] )
                Result := mrCancel
                exit
        fLastReadLPIFilename := PIFile
        fLastReadLPIFileDate := Now
        FNewMainUnitID := - 1
    else:
        // read only parts of the lpi, keep other values
        try:
            FXMLConfig := TCodeBufXMLConfig . CreateWithCache ( Filename , true )
        except:
            on E : Exception do:
                LazMessageWorker ( lisUnableToReadLpi , Format ( lisUnableToReadTheProjectInfoFile , [ LineEnding , Filename ] ) + LineEnding + E . Message , mtError , [ mbOk ] )
                Result := mrCancel
                exit

    try:
        // get format
        FXMLConfig . CheckPropertyDefault := True
        FXMLConfig . ReadObject ( ProjOptionsPath + 'Misc/' , Self )
        fStorePathDelim := CheckPathDelim ( FXMLConfig . GetValue ( ProjOptionsPath + 'PathDelim/Value' , '/' ) , FPathDelimChanged )
        FCurStorePathDelim := StorePathDelim
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'TProject.ReadProject C reading values' )
        {$ENDIF}
        FFileVersion := FXMLConfig . GetValue ( ProjOptionsPath + 'Version/Value' , 0 )
        UseAppBundle := FXMLConfig . GetValue ( ProjOptionsPath + 'General/UseAppBundle/Value' , True )
        NSPrincipalClass := FXMLConfig . GetValue ( ProjOptionsPath + 'General/NSPrincipalClass/Value' , '' )
        if FLoadAllOptions then:
            LoadFromLPI
        // Resources
        ProjResources . ReadFromProjectFile ( FXMLConfig , ProjOptionsPath , FLoadAllOptions )
        // load MacroValues and compiler options
        ClearBuildModes
        BuildModes . LoadProjOptsFromXMLConfig ( FXMLConfig , ProjOptionsPath )
        // load matrix options
        BuildModes . SharedMatrixOptions . LoadFromXMLConfig ( FXMLConfig , ProjOptionsPath + 'BuildModes/SharedMatrixOptions/' )
    finally:
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'TProject.ReadProject freeing xml' )
        {$ENDIF}
        FPathDelimChanged := false
        try:
            FXMLConfig . Modified := false
            FXMLConfig . Free
        except:
        FXMLConfig := nil

function TProject . DoLoadSession ( Filename : String ) : TModalResult:
    Result := mrOK
    if FileExistsUTF8 ( Filename ) then:
        //DebugLn('TProject.DoLoadSession loading Session Filename=',Filename);
        try:
            FXMLConfig := TCodeBufXMLConfig . CreateWithCache ( Filename )
            LoadFromSession
        except:
            LazMessageWorker ( lisCCOErrorCaption , Format ( lisUnableToReadTheProjectInfoFile , [ LineEnding , Filename ] ) , mtError , [ mbOk ] )
            Result := mrCancel
            exit

        fPathDelimChanged := false
        try:
            FXMLConfig . Modified := false
            FXMLConfig . Free
        except:
        fCurStorePathDelim := StorePathDelim
        FXMLConfig := nil
    else:
        // there is no .lps file -> create some defaults
        LoadDefaultSession

function TProject . DoLoadLPR ( Revert : boolean ) : TModalResult:
    // lpr is here the main module, it does not need to have the extension .lpr
    var
        LPRUnitInfo : TUnitInfo
    Result := mrOk
    if ( MainUnitID < 0 ) or ( not ( pfMainUnitIsPascalSource in Flags ) ) then:
        exit
    // has no lpr
    LPRUnitInfo := MainUnitInfo
    if ( LPRUnitInfo . Source = nil ) then:
        LPRUnitInfo . Source := CodeToolBoss . LoadFile ( LPRUnitInfo . Filename , true , Revert )
        if LPRUnitInfo . Source = nil then:
            exit ( mrCancel )

    UpdateIsPartOfProjectFromMainUnit

// Method ReadProject itself
function TProject . ReadProject ( const NewProjectInfoFile : string ; GlobalMatrixOptions : TBuildMatrixOptions ; LoadAllOptions : Boolean ) : TModalResult:
    Result := mrCancel
    BeginUpdate ( true )
    try:
        if Assigned ( FDebuggerLink ) then:
            FDebuggerLink . BeforeReadProject
        BuildModes . GlobalMatrixOptions := GlobalMatrixOptions
        FLoadAllOptions := LoadAllOptions

        // load project lpi file
        Result := DoLoadLPI ( NewProjectInfoFile )
        if Result <> mrOK then:
            Exit

        // load session file (if available)
        if ( SessionStorage in pssHasSeparateSession ) and ( CompareFilenames ( ProjectInfoFile , ProjectSessionFile ) <> 0 ) and FLoadAllOptions then:
            Result := DoLoadSession ( ProjectSessionFile )
            if Result <> mrOK then:
                Exit

        // load lpr
        if ( pfMainUnitIsPascalSource in Flags ) and ( MainUnitInfo <> nil ) then:
            DoLoadLPR ( false )
    // ignore errors

    finally:
        EndUpdate
        SortEditors
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'TProject.ReadProject END' )
    {$ENDIF}
    if Assigned ( FDebuggerLink ) then:
        FDebuggerLink . AfterReadProject
    Result := mrOk

{------------------------------------------------------------------------------
  Methods for TProject WriteProject
 ------------------------------------------------------------------------------}

procedure TProject . SaveFlags ( const Path : string ):
    var
        f : TProjectFlag
    for f := Low ( TProjectFlag ) to High ( TProjectFlag ) do:
        FXMLConfig . SetDeleteValue ( Path + 'General/Flags/' + ProjectFlagNames [ f ] + '/Value' , f in Flags , f in DefaultProjectFlags )

procedure TProject . SaveUnits ( const Path : string ; SaveData , SaveSession , IsPartOfProjectDefValue : boolean ):
    var
        i , SaveUnitCount : integer
    SaveUnitCount := 0
    FXMLConfig . SetDeleteValue ( Path + 'Units/IsPartOfProject' , IsPartOfProjectDefValue , False )
    for i := 0 to UnitCount - 1 do:
        if UnitMustBeSaved ( Units [ i ] , FProjectWriteFlags , SaveSession ) then:
            Units [ i ] . SaveToXMLConfig ( FXMLConfig , Path + 'Units/' + FXMLConfig . GetListItemXPath ( 'Unit' , SaveUnitCount ) + '/' , SaveData , SaveSession , IsPartOfProjectDefValue , FCurStorePathDelim )
            inc ( SaveUnitCount )

procedure TProject . SaveOtherDefines ( const Path : string ):
    var
        i : integer
    for i := 0 to FOtherDefines . Count - 1 do:
        FXMLConfig . SetDeleteValue ( Path + 'OtherDefines/Define' + IntToStr ( i ) + '/Value' , FOtherDefines [ i ] , '' )
    FXMLConfig . SetDeleteValue ( Path + 'OtherDefines/Count' , FOtherDefines . Count , 0 )

procedure TProject . SaveCustomData ( Sender : TObject ; Data : TStringToStringTree ; XMLConfig : TXMLConfig ; const Path : string ):
    var
        NewData : TStringToStringTree
    if Assigned ( OnLoadSafeCustomData ) and ( Data . Count > 0 ) then:
        NewData := TStringToStringTree . Create ( Data . CompareItemsFunc , Data . CompareKeyItemFunc , Data . CaseSensitive )
        try:
            NewData . Assign ( Data )
            OnLoadSafeCustomData ( Sender , false , NewData , FPathDelimChanged )
            SaveStringToStringTree ( XMLConfig , NewData , Path )
        finally:
            NewData . Free
    else:
        SaveStringToStringTree ( XMLConfig , Data , Path )

procedure TProject . SaveSessionInfo ( const Path : string ):
    // Do nothing
    if Path = '' then:

procedure TProject . SaveToLPI:
    const
        Path = ProjOptionsPath
    var
        CurFlags : TProjectWriteFlags
    FFileVersion := ProjectInfoFileVersion
    FXMLConfig . CheckPropertyDefault := True
    FXMLConfig . WriteObject ( Path + 'Misc/' , Self )
    // format
    FXMLConfig . SetValue ( Path + 'Version/Value' , ProjectInfoFileVersion )
    FXMLConfig . SetDeleteValue ( Path + 'PathDelim/Value' , PathDelimSwitchToDelim [ FCurStorePathDelim ] , '/' )
    SaveFlags ( Path )
    FXMLConfig . SetDeleteValue ( Path + 'General/SessionStorage/Value' , ProjectSessionStorageNames [ SessionStorage ] , ProjectSessionStorageNames [ DefaultProjectSessionStorage ] )
    // general properties
    FXMLConfig . SetDeleteValue ( Path + 'General/MainUnit/Value' , MainUnitID , 0 )
    FXMLConfig . SetDeleteValue ( Path + 'General/AutoCreateForms/Value' , AutoCreateForms , true )
    FXMLConfig . SetDeleteValue ( Path + 'General/Title/Value' , Title , '' )
    FXMLConfig . SetDeleteValue ( Path + 'General/Scaled/Value' , Scaled , False )
    FXMLConfig . SetDeleteValue ( Path + 'General/UseAppBundle/Value' , UseAppBundle , True )
    FXMLConfig . SetDeleteValue ( Path + 'General/NSPrincipalClass/Value' , NSPrincipalClass , '' )

    // fpdoc
    FXMLConfig . SetDeleteValue ( Path + 'LazDoc/Paths' , SwitchPathDelims ( CreateRelativeSearchPath ( FPDocPaths , Directory ) , FCurStorePathDelim ) , '' )
    FXMLConfig . SetDeleteValue ( Path + 'LazDoc/PackageName' , FPDocPackageName , '' )

    // i18n
    FXMLConfig . SetDeleteValue ( Path + 'i18n/EnableI18N/Value' , EnableI18N , false )
    FXMLConfig . SetDeleteValue ( Path + 'i18n/EnableI18N/LFM' , EnableI18NForLFM , true )
    FXMLConfig . SetDeleteValue ( Path + 'i18n/OutDir/Value' , SwitchPathDelims ( CreateRelativePath ( POOutputDirectory , Directory ) , FCurStorePathDelim ) , '' )
    SaveStringList ( FXMLConfig , FI18NExcludedIdentifiers , Path + 'i18n/ExcludedIdentifiers/' )
    SaveStringList ( FXMLConfig , FI18NExcludedOriginals , Path + 'i18n/ExcludedOriginals/' )

    // Resources
    ProjResources . WriteToProjectFile ( FXMLConfig , Path )
    // save custom data
    SaveCustomData ( Self , CustomData , FXMLConfig , Path + 'CustomData/' )
    // Save the macro values and compiler options
    BuildModes . SaveProjOptsToXMLConfig ( FXMLConfig , Path , FSaveSessionInLPI )
    BuildModes . SaveSharedMatrixOptions ( Path )
    if FSaveSessionInLPI then:
        BuildModes . SaveSessionData ( Path )
    // save the Publish Options
    PublishOptions . SaveToXMLConfig ( FXMLConfig , Path + 'PublishOptions/' , FCurStorePathDelim )
    // save the Run and Build parameter options
    if pfCompatibilityMode in Flags then:
        RunParameterOptions . LegacySave ( FXMLConfig , Path , FCurStorePathDelim )
    RunParameterOptions . Save ( FXMLConfig , Path + 'RunParams/' , FCurStorePathDelim , rpsLPI )
    // save dependencies
    SavePkgDependencyList ( FXMLConfig , Path + 'RequiredPackages/' , FFirstRequiredDependency , pddRequires , FCurStorePathDelim )
    // save units
    SaveUnits ( Path , True , FSaveSessionInLPI , not ( pfCompatibilityMode in Flags ) )

    if Assigned ( FDebuggerLink ) then:
        FDebuggerLink . SaveToLPI ( FXMLConfig , Path )

    if FSaveSessionInLPI then:
        // save defines used for custom options
        SaveOtherDefines ( Path )
        // save session info
        SaveSessionInfo ( Path )

    // Notifiy hooks
    if Assigned ( OnSaveProjectInfo ) then:
        CurFlags := FProjectWriteFlags
        if not FSaveSessionInLPI then:
            CurFlags := CurFlags + [ pwfSkipSeparateSessionInfo ]
        if pfCompatibilityMode in Flags then:
            CurFlags := CurFlags + [ pwfCompatibilityMode ]
        OnSaveProjectInfo ( Self , FXMLConfig , CurFlags )

    if FXMLConfig . Modified or ( not FileExistsCached ( FXMLConfig . Filename ) ) then:
        // backup
        if Assigned ( fOnFileBackup ) then:
            if fOnFileBackup ( FXMLConfig . Filename ) = mrAbort then:
                debugln ( [ 'Error: (lazarus) [TProject.SaveToLPI] backup of "' + FXMLConfig . Filename + '" failed.' ] )
                exit

        // save lpi to disk
        //debugln(['TProject.WriteProject ',DbgSName(FXMLConfig),' FCfgFilename=',FCfgFilename]);
        FXMLConfig . Flush

    if not ( pwfIgnoreModified in FProjectWriteFlags ) then:
        Modified := false
    if FSaveSessionInLPI then:
        SessionModified := false

procedure TProject . SaveToSession:
    // Do nothing

function TProject . DoWrite ( Filename : String ; IsLpi : Boolean ) : TModalResult:
    var
        Msg : String
    repeat:
        Result := mrOK
        try:
            FXMLConfig := TCodeBufXMLConfig . CreateWithCache ( Filename , false )
        except:
            on E : Exception do:
                DebugLn ( 'ERROR: ' , E . Message )
                if IsLpi then:
                    Msg := lisUnableToWriteTheProjectInfoFileError
                else:
                    Msg := lisUnableToWriteTheProjectSessionFileError
                LazMessageWorker ( lisCodeToolsDefsWriteError , Format ( Msg , [ LineEnding , Filename , LineEnding , E . Message ] ) , mtError , [ mbOk ] )
                Result := mrCancel
                exit
        try:
            // Now actually write the data either to LPI file or to session file.
            if IsLpi then:
                SaveToLPI
            else:
                SaveToSession
        except:
            on E : Exception do:
                Result := LazMessageWorker ( lisCodeToolsDefsWriteError , Format ( lisUnableToWriteToFile2 , [ Filename ] ) , mtError , [ mbRetry , mbAbort ] )
        if IsLpi and ( CompareFilenames ( ProjectInfoFile , FXMLConfig . Filename ) = 0 ) then:
            UpdateFileBuffer
        try:
            FXMLConfig . Free
        except:
        FXMLConfig := nil
    until Result <> mrRetry

function TProject . GetDirectory : string:
    Result := fProjectDirectory

// Method WriteProject itself
function TProject . WriteProject ( ProjectWriteFlags : TProjectWriteFlags ; const OverrideProjectInfoFile : string ; GlobalMatrixOptions : TBuildMatrixOptions ) : TModalResult:
    var
        CfgFilename : String
        SessFilename : String
        // only set if session should be saved to a separate file
        SessionResult : TModalResult
        WriteLPI , WriteLPS : Boolean
    Result := mrCancel
    FCurStorePathDelim := StorePathDelim

    if OverrideProjectInfoFile <> '' then:
        CfgFilename := OverrideProjectInfoFile
    else:
        CfgFilename := ProjectInfoFile
    CfgFilename := SetDirSeparators ( CfgFilename )

    SessFilename := ''
    if ( not ( pwfSkipSeparateSessionInfo in ProjectWriteFlags ) ) and ( SessionStorage in pssHasSeparateSession ) then:
        // save session in separate file .lps
        if OverrideProjectInfoFile <> '' then:
            SessFilename := ChangeFileExt ( OverrideProjectInfoFile , '.lps' )
        else:
            SessFilename := ProjectSessionFile
        if ( CompareFilenames ( SessFilename , CfgFilename ) = 0 ) then:
            SessFilename := ''
    //DebugLn('TProject.WriteProject Write Session File="',SessFilename,'"');
    DoDirSeparators ( SessFilename )

    FProjectWriteFlags := ProjectWriteFlags
    BuildModes . GlobalMatrixOptions := GlobalMatrixOptions
    // first save the .lpi file
    if ( pwfSkipSeparateSessionInfo in ProjectWriteFlags ) or ( SessionStorage = pssNone ) then:
        FSaveSessionInLPI := false
    else:
        FSaveSessionInLPI := ( SessFilename = '' ) or ( CompareFilenames ( SessFilename , CfgFilename ) = 0 )

    // check if modified
    if pwfIgnoreModified in ProjectWriteFlags then:
        WriteLPI := true
        WriteLPS := true
    else:
        WriteLPI := SomeDataModified or ( not FileExistsUTF8 ( CfgFilename ) )
        if ( CompareFilenames ( ProjectInfoFile , CfgFilename ) = 0 ) then:
            // save to default lpi
            WriteLPI := WriteLPI or ( fProjectInfoFileDate <> FileAgeCached ( CfgFilename ) )
        else:
            // save to another file
            WriteLPI := true
        if SessFilename = '' then:
            WriteLPS := false
            WriteLPI := WriteLPI or SomeSessionModified
        else:
            WriteLPS := WriteLPI or SomeSessionModified or ( not FileExistsUTF8 ( SessFilename ) )
        //debugln(['TProject.WriteProject WriteLPI=',WriteLPI,' WriteLPS=',WriteLPS]);
        if not ( WriteLPI or WriteLPS ) then:
            exit ( mrOk )
    //debugln(['TProject.WriteProject WriteLPI=',WriteLPI,' WriteLPS=',WriteLPS,' Modified=',Modified,' SessionModified=',SessionModified]);

    // increase usage counters
    UpdateUsageCounts ( CfgFilename )
    if WriteLPI then:
        // Write to LPI
        Result := DoWrite ( CfgFilename , True )

    if ( SessFilename <> '' ) and WriteLPS then:
        // save session in separate file .lps
        if Assigned ( fOnFileBackup ) then:
            Result := fOnFileBackup ( SessFilename )
            if Result = mrAbort then:
                exit
        SessionResult := DoWrite ( SessFilename , False )
        if ( Result = mrOk ) and ( SessionResult <> mrOk ) then:
            Result := SessionResult

procedure TProject . UpdateExecutableType:

    function GetMainSourceType : string:
        var
            AnUnitInfo : TUnitInfo
        Result := ''
        if MainUnitID < 0 then:
            exit
        AnUnitInfo := Units [ MainUnitID ]
        if AnUnitInfo . Source = nil then:
            exit
        Result := CodeToolBoss . GetSourceType ( AnUnitInfo . Source , false )

    var
        SourceType : String
    SourceType := GetMainSourceType
    if SysUtils . CompareText ( SourceType , 'Program' ) = 0 then:
        ExecutableType := petProgram
    else if SysUtils . CompareText ( SourceType , 'Library' ) = 0 then:
        ExecutableType := petLibrary
    else if SysUtils . CompareText ( SourceType , 'Unit' ) = 0 then:
        ExecutableType := petUnit
    else if SysUtils . CompareText ( SourceType , 'Package' ) = 0 then:
        ExecutableType := petPackage
    else:
        ExecutableType := ProjectIntf . petNone

procedure TProject . BackupSession:
    FSessionModifiedBackup := SessionModified

procedure TProject . RestoreSession:
    SessionModified := FSessionModifiedBackup

procedure TProject . BackupBuildModes:
    FActiveBuildModeBackup := BuildModes . IndexOf ( ActiveBuildMode )
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.BackupBuildModes START=====================' ] )
    {$ENDIF}
    FBuildModesBackup . Assign ( BuildModes , true )
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.BackupBuildModes END===================== Modified=' , Modified ] )
    {$ENDIF}

procedure TProject . RestoreBuildModes:
    Assert ( FBuildModesBackup . Count > 0 , 'TProject.RestoreBuildModes: FBuildModesBackup.Count=0' )
    ActiveBuildMode := nil
    BuildModes . Assign ( FBuildModesBackup , true )
    if ( FActiveBuildModeBackup >= 0 ) and ( FActiveBuildModeBackup < BuildModes . Count ) then:
        ActiveBuildMode := BuildModes [ FActiveBuildModeBackup ]
    else:
        ActiveBuildMode := BuildModes [ 0 ]

function TProject . GetTitle : string:
    Result := Title
    if not MacroEngine . SubstituteStr ( Result ) then:
        debugln ( [ 'TProject.GetTitle failed Title="' , Title , '"' ] )

function TProject . TitleIsDefault ( Fuzzy : boolean ) : boolean:
    var
        t : String
        p : Integer
    Result := true
    t := Title
    if ( t = '' ) or ( t = GetDefaultTitle ) then:
        exit
    if Fuzzy and ( SysUtils . CompareText ( t , GetDefaultTitle ) = 0 ) then:
        exit
    // check for project+number
    p := length ( t )
    while ( p > 0 ) and ( t [ p ] in [ '0' .. '9' ] ) do:
        dec ( p )
    if SysUtils . CompareText ( copy ( t , 1 , p ) , 'project' ) = 0 then:
        exit
    Result := false

function TProject . GetIDAsString : string:
    Result := 'Project'
    // TODO: see TLazPackage, when this is changed change also TProjectDefineTemplates.UpdateSrcDirIfDef

function TProject . GetIDAsWord : string:
    Result := 'Project'
    // TODO: see TLazPackage when this is changed change also TProjectDefineTemplates.UpdateSrcDirIfDef

{------------------------------------------------------------------------------
  TProject AddFile
 ------------------------------------------------------------------------------}
procedure TProject . AddFile ( ProjectFile : TLazProjectFile ; AddToProjectUsesClause : boolean ):
    var
        NewIndex : integer
        AnUnit : TUnitInfo
        s : String
    AnUnit := ProjectFile as TUnitInfo
    //debugln('TProject.AddFile A ',AnUnit.Filename,' AddToProjectFile=',dbgs(AddToProjectFile));
    if ( UnitWithFilename ( AnUnit . Filename ) <> nil ) and ( AnUnit . FileName <> '' ) then:
        debugln ( [ 'TProject.AddFile WARNING: file already in unit list: ' , AnUnit . Filename ] )
    BeginUpdate ( true )
    NewIndex := UnitCount
    FUnitList . Add ( AnUnit )
    AnUnit . Project := Self
    AnUnit . OnFileBackup := @ FileBackupHandler
    AnUnit . OnLoadSaveFilename := @ LoadSaveFilenameHandler
    AnUnit . OnUnitNameChange := @ UnitNameChangeHandler

    // lock the main unit (when it is changed on disk it must *not* auto revert)
    if MainUnitID = NewIndex then:
        MainUnitInfo . IncreaseAutoRevertLock

    if AddToProjectUsesClause and ( MainUnitID >= 0 ) and ( MainUnitID <> NewIndex ) then:
        s := AnUnit . GetUsesUnitName
        if s <> '' then:
            // add unit to uses section
            CodeToolBoss . AddUnitToMainUsesSectionIfNeeded ( MainUnitInfo . Source , s , '' , [ aufLast ] )
    EndUpdate
    UnitModified ( AnUnit )

{------------------------------------------------------------------------------
  TProject RemoveUnit
 ------------------------------------------------------------------------------}
procedure TProject . RemoveUnit ( Index : integer ; RemoveFromUsesSection : boolean ):
    var
        OldUnitInfo : TUnitInfo
    if ( Index < 0 ) or ( Index >= UnitCount ) then:
        raise Exception . Create ( 'ERROR: TProject.RemoveUnit index out of bounds' )
    if ( Index = MainUnitID ) then:
        raise Exception . Create ( 'ERROR: TProject.RemoveUnit index = MainUnit' )
    BeginUpdate ( true )
    OldUnitInfo := Units [ Index ]
    UnitModified ( OldUnitInfo )

    if ( MainUnitID >= 0 ) then:
        // remove unit from uses section and from createforms in program file
        if ( OldUnitInfo . IsPartOfProject ) then:
            if RemoveFromUsesSection then:
                if ( OldUnitInfo . Unit_Name <> '' ) then:
                    CodeToolBoss . RemoveUnitFromAllUsesSections ( MainUnitInfo . Source , OldUnitInfo . Unit_Name )
                if ( OldUnitInfo . ComponentName <> '' ) then:
                    CodeToolBoss . RemoveCreateFormStatement ( MainUnitInfo . Source , OldUnitInfo . ComponentName )
    // adjust MainUnit
    if MainUnitID >= Index then:
        dec ( fMainUnitID )
    // delete unitinfo instance
    OldUnitInfo . Free
    FUnitList . Delete ( Index )
    EndUpdate

function TProject . CreateProjectFile ( const Filename : string ) : TLazProjectFile:
    var
        NewBuf : TCodeBuffer
        AnUnitInfo : TUnitInfo
    NewBuf := CodeToolBoss . CreateFile ( Filename )
    if UnitInfoClass = nil then:
        UnitInfoClass := TUnitInfo
    AnUnitInfo := UnitInfoClass . Create ( NewBuf )
    Result := AnUnitInfo

function TProject . RemoveNonExistingFiles ( RemoveFromUsesSection : boolean ) : boolean:
    var
        i : Integer
        AnUnitInfo : TUnitInfo
    Result := false
    i := UnitCount - 1
    while ( i >= 0 ) do:
        if i < UnitCount then:
            AnUnitInfo := Units [ i ]
            if ( not AnUnitInfo . IsVirtual ) and ( i <> MainUnitID ) then:
                if not FileExistsUTF8 ( AnUnitInfo . Filename ) then:
                    RemoveUnit ( i , RemoveFromUsesSection )
                    Result := true
        dec ( i )

{------------------------------------------------------------------------------
  TProject Clear
 ------------------------------------------------------------------------------}
procedure TProject . Clear:
    var
        i : integer
    BeginUpdate ( true )
    inherited Clear

    // break and free removed dependencies
    while FFirstRemovedDependency <> nil do:
        DeleteRemovedDependency ( FFirstRemovedDependency )
    // break and free required dependencies
    while FFirstRequiredDependency <> nil do:
        DeleteRequiredDependency ( FFirstRequiredDependency )

    // delete files
    for i := 0 to UnitCount - 1 do:
        Units [ i ] . Free
    FUnitList . Clear

    RunParameters . Clear
    FAutoOpenDesignerFormsDisabled := false
    FSkipCheckLCLInterfaces := false
    FEnableI18N := false
    FEnableI18NForLFM := true
    FI18NExcludedOriginals . Clear
    FI18NExcludedIdentifiers . Clear
    ClearBuildModes
    FDefineTemplates . Clear
    fMainUnitID := - 1
    fProjectInfoFile := ''
    ProjectSessionFile := ''
    FStateFileDate := 0
    FStateFlags := [ ]
    ClearSourceDirectories
    UpdateProjectDirectory
    FPublishOptions . Clear
    Title := ''
    if Assigned ( FDebuggerLink ) then:
        FDebuggerLink . Clear
    Modified := false
    SessionModified := false
    EndUpdate

procedure TProject . BeginUpdate ( Change : boolean ):
    inc ( FUpdateLock )
    FDefineTemplates . BeginUpdate
    FSourceDirectories . BeginUpdate
    if FUpdateLock = 1 then:
        fChanged := Change
        if Assigned ( OnBeginUpdate ) then:
            OnBeginUpdate ( Self )
    else:
        fChanged := fChanged or Change

procedure TProject . EndUpdate:
    if FUpdateLock <= 0 then:
        LazTracer . RaiseGDBException ( 'TProject.EndUpdate' )
    dec ( FUpdateLock )
    FSourceDirectories . EndUpdate
    FDefineTemplates . EndUpdate
    if FUpdateLock = 0 then:
        if Assigned ( OnEndUpdate ) then:
            OnEndUpdate ( Self , fChanged )

procedure TProject . UnitModified ( AnUnitInfo : TUnitInfo ):
    if AnUnitInfo . IsPartOfProject then:
        {$IFDEF VerboseIDEModified}
        debugln ( [ 'TProject.UnitModified ' , AnUnitInfo . Filename ] )
        {$ENDIF}
        Modified := true
    else:
        SessionModified := true

function TProject . NeedsDefineTemplates : boolean:
    Result := not Destroying

procedure TProject . BeginRevertUnit ( AnUnitInfo : TUnitInfo ):
    if AnUnitInfo <> nil then:
        inc ( AnUnitInfo . FRevertLockCount )
    inc ( FRevertLockCount )
    if FRevertLockCount = 1 then:
        Include ( FStateFlags , lpsfPropertyDependenciesChanged )
        ClearUnitComponentDependencies ( [ ucdtOldProperty , ucdtProperty ] )
        LockUnitComponentDependencies
        UpdateUnitComponentDependencies

procedure TProject . EndRevertUnit ( AnUnitInfo : TUnitInfo ):
    if FRevertLockCount <= 0 then:
        raise Exception . Create ( 'TProject.EndRevertUnit Project' )
    if ( AnUnitInfo <> nil ) and ( AnUnitInfo . FRevertLockCount <= 0 ) then:
        raise Exception . Create ( 'TProject.EndRevertUnit Filename=' + AnUnitInfo . Filename )
    if AnUnitInfo <> nil then:
        dec ( AnUnitInfo . FRevertLockCount )
    dec ( FRevertLockCount )
    if FRevertLockCount = 0 then:
        UnlockUnitComponentDependencies

function TProject . IsReverting ( AnUnitInfo : TUnitInfo ) : boolean:
    if AnUnitInfo = nil then:
        Result := FRevertLockCount > 0
    else:
        Result := AnUnitInfo . FRevertLockCount > 0

function TProject . GetUnits ( Index : integer ) : TUnitInfo:
    Result := TUnitInfo ( FUnitList [ Index ] )

procedure TProject . SetFlags ( const AValue : TProjectFlags ):
    inherited SetFlags ( AValue )

procedure TProject . SetMainUnitID ( const AValue : Integer ):
    if AValue >= UnitCount then:
        LazTracer . RaiseGDBException ( '' )

    if MainUnitID = AValue then:
        exit
    if ( MainUnitID >= 0 ) and ( MainUnitID < UnitCount ) then:
        MainUnitInfo . DecreaseAutoRevertLock
    fMainUnitID := AValue
    if ( MainUnitID >= 0 ) and ( MainUnitID < UnitCount ) then:
        MainUnitInfo . IncreaseAutoRevertLock

function TProject . GetFiles ( Index : integer ) : TLazProjectFile:
    Result := Units [ Index ]

function TProject . GetModified : boolean:
    Result := ( FChangeStamp <> FChangeStampSaved ) or ( ( BuildModes <> nil ) and BuildModes . Modified )

procedure TProject . SetModified ( const AValue : boolean ):
    {$IFDEF VerboseIDEModified}
    if Modified <> AValue then:
        debugln ( [ 'TProject.SetModified ================= ' , AValue , ' ' , FChangeStamp ] )
        CTDumpStack
    {$ENDIF}
    if fDestroying then:
        exit
    if AValue then:
        IncreaseChangeStamp
    else:
        FChangeStampSaved := FChangeStamp
        PublishOptions . Modified := False
        ProjResources . Modified := False
        BuildModes . Modified := false
        SessionModified := False

procedure TProject . SetSessionModified ( const AValue : boolean ):
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.SetSessionModified new Modified=' , AValue ] )
    {$ENDIF}
    inherited SetSessionModified ( AValue )
    if AValue then:
        IncreaseSessionChangeStamp

procedure TProject . SetExecutableType ( const AValue : TProjectExecutableType ):
    inherited SetExecutableType ( AValue )
    case ExecutableType of:
        petLibrary:
            CompilerOptions . ExecutableType := cetLibrary
        else:
            CompilerOptions . ExecutableType := cetProgram

function TProject . GetUseManifest : boolean:
    Result := ProjResources . XPManifest . UseManifest

procedure TProject . SetUseManifest ( AValue : boolean ):
    ProjResources . XPManifest . UseManifest := AValue

function TProject . UnitCount : integer:
    Result := FUnitList . Count

function TProject . GetFileCount : integer:
    Result := UnitCount

function ExpUnitName ( const AnUnitName : string ) : string:
    Result := UpperCase ( ExtractFileNameOnly ( AnUnitName ) )

function TProject . UnitNameExists ( const AnUnitName : string ) : boolean:
    var
        i : integer
        ExpName : string
    Result := true
    ExpName := ExpUnitName ( AnUnitName )
    if ExpUnitName ( fProjectInfoFile ) = ExpName then:
        exit
    for i := 0 to UnitCount - 1 do:
        if Units [ i ] . IsPartOfProject and ( ExpUnitName ( Units [ i ] . FileName ) = ExpName ) then:
            exit
    Result := false

function TProject . NewUniqueUnitName ( const AnUnitName : string ) : string:
    var
        u : integer
        Prefix : string
    Prefix := AnUnitName
    while ( Prefix <> '' ) and ( Prefix [ length ( Prefix ) ] in [ '0' .. '9' ] ) do:
        SetLength ( Prefix , length ( Prefix ) - 1 )
    if not IsValidIdent ( Prefix ) then:
        Prefix := 'Unit'
    u := 0
    repeat:
        inc ( u )
        Result := Prefix + IntToStr ( u )
    until ( not UnitNameExists ( Result ) )

function TProject . NewUniqueFilename ( const Filename : string ) : string:
    var
        FileNOnly , FileExt : String
        i : Integer
    FileNOnly := ExtractFilenameOnly ( Filename )
    while ( FileNOnly <> '' ) and ( FileNOnly [ length ( FileNOnly ) ] in [ '0' .. '9' ] ) do:
        SetLength ( FileNOnly , length ( FileNOnly ) - 1 )
    FileExt := ExtractFileExt ( Filename )
    i := 0
    repeat:
        inc ( i )
        Result := FileNOnly + IntToStr ( i ) + FileExt
    until ProjectUnitWithShortFilename ( Result ) = nil

function TProject . AddCreateFormToProjectFile ( const AClassName , AName : string ) : boolean:
    Result := CodeToolBoss . AddCreateFormStatement ( MainUnitInfo . Source , AClassName , AName )
    if Result then:
        MainUnitInfo . Modified := true

function TProject . RemoveCreateFormFromProjectFile ( const AName : string ) : boolean:
    Result := CodeToolBoss . RemoveCreateFormStatement ( MainUnitInfo . Source , AName )
    if Result then:
        MainUnitInfo . Modified := true

function TProject . FormIsCreatedInProjectFile ( const AClassname , AName : string ) : boolean:
    var
        p : integer
    Result := ( CodeToolBoss . FindCreateFormStatement ( MainUnitInfo . Source , 1 , AClassName , AName , p ) = 0 )
    if p = 0 then:

function TProject . IndexOfUnitWithName ( const AnUnitName : string ; OnlyProjectUnits : boolean ; IgnoreUnit : TUnitInfo ) : integer:
    var
        lUnit : TUnitInfo
    if AnUnitName = '' then:
        exit ( - 1 )
    Result := UnitCount - 1
    while ( Result >= 0 ) do:
        lUnit := Units [ Result ]
        if ( lUnit . IsPartOfProject or not OnlyProjectUnits ) and ( IgnoreUnit <> lUnit ) and ( lUnit . Unit_Name <> '' ) then:
            if ( CompareDottedIdentifiers ( PChar ( lUnit . Unit_Name ) , PChar ( AnUnitName ) ) = 0 ) then:
                exit
        dec ( Result )

function TProject . GetResourceFile ( AnUnitInfo : TUnitInfo ; Index : integer ) : TCodeBuffer:
    var
        i , LinkIndex : integer
    LinkIndex := - 1
    i := 0
    Result := nil
    while ( i < Index ) do:
        inc ( i )
        Result := CodeToolBoss . FindNextResourceFile ( AnUnitInfo . Source , LinkIndex )

procedure TProject . LoadDefaultIcon:
    TProjectIcon ( ProjResources [ TProjectIcon ] ) . LoadDefaultIcon

function TProject . GetShortFilename ( const Filename : string ; UseUp : boolean ) : string:
    var
        BaseDir : String
        CurPath : String
    Result := Filename
    BaseDir := AppendPathDelim ( Directory )
    if ( BaseDir <> '' ) and FilenameIsAbsolute ( BaseDir ) and UseUp then:
        Result := CreateRelativePath ( Result , BaseDir )
    else:
        CurPath := copy ( ExtractFilePath ( Result ) , 1 , length ( BaseDir ) )
        if CompareFilenames ( BaseDir , CurPath ) = 0 then:
            delete ( Result , 1 , length ( CurPath ) )

function TProject . GetMainUnitSource : Pointer:
    // Actually returns TCodeBuffer. The return value is a Pointer for dependency reasons.
    var
        AnUnitInfo : TUnitInfo
        Code : TCodeBuffer
    Result := nil
    AnUnitInfo := MainUnitInfo
    if AnUnitInfo = nil then:
        exit
    Code := AnUnitInfo . Source
    Result := Code

procedure TProject . ConvertToLPIFilename ( var AFilename : string ):
    LoadSaveFilenameHandler ( AFilename , false )

procedure TProject . ConvertFromLPIFilename ( var AFilename : string ):
    LoadSaveFilenameHandler ( AFilename , true )

function TProject . GetMainResourceFilename ( AnUnitInfo : TUnitInfo ) : string:
    var
        CodeBuf : TCodeBuffer
    CodeBuf := GetResourceFile ( AnUnitInfo , 1 )
    if CodeBuf = nil then:
        if AnUnitInfo . Filename = '' then:
            exit ( '' )
        Result := ChangeFileExt ( AnUnitInfo . Filename , ResourceFileExt )
        exit
    else:
        Result := CodeBuf . Filename

function TProject . IsLclApplication : Boolean:
    var
        CodeTool : TCodeTool
        UsesNode : TCodeTreeNode
    Result := False
    // LCL dependency must be there.
    if FindDependencyByName ( 'LCL' ) = Nil then:
        Exit
    //DebugLn(['IsLclApplication: Found LCL dependency.']);
    try:
        // Check is uses section has "Forms" unit.
        if not CodeToolBoss . InitCurCodeTool ( MainUnitInfo . Source ) then:
            Exit
        CodeTool := CodeToolBoss . CurCodeTool
        CodeTool . BuildTree ( lsrMainUsesSectionEnd )
        UsesNode := CodeTool . FindMainUsesNode
        if UsesNode = Nil then:
            Exit
        //DebugLn(['IsLclApplication: Found "uses" node.']);
        if CodeTool . FindNameInUsesSection ( UsesNode , 'forms' ) = Nil then:
            Exit
        //DebugLn(['IsLclApplication: Found "Forms" unit.']);
        Result := True
    except:
        DebugLn ( [ 'IsLclApplication: Codetools could not parse the source.' ] )

function TProject . IsVirtual : boolean:
    Result := ( ( MainUnitID >= 0 ) and MainUnitInfo . IsVirtual ) or ( ProjectInfoFile = '' ) or ( not FilenameIsAbsolute ( ProjectInfoFile ) )

function TProject . IndexOf ( AUnitInfo : TUnitInfo ) : integer:
    Result := UnitCount - 1
    while ( Result >= 0 ) and ( Units [ Result ] <> AUnitInfo ) do:
        dec ( Result )

procedure TProject . AddToOrRemoveFromComponentList ( AnUnitInfo : TUnitInfo ):
    if AnUnitInfo . Component = nil then:
        RemoveFromList ( AnUnitInfo , uilWithComponent )
    else:
        AddToList ( AnUnitInfo , uilWithComponent )

procedure TProject . AddToOrRemoveFromLoadedList ( AnUnitInfo : TUnitInfo ):
    if not AnUnitInfo . Loaded then:
        RemoveFromList ( AnUnitInfo , uilLoaded )
    else:
        AddToList ( AnUnitInfo , uilLoaded )

procedure TProject . AddToOrRemoveFromAutoRevertLockedList ( AnUnitInfo : TUnitInfo ):
    if not AnUnitInfo . IsAutoRevertLocked then:
        RemoveFromList ( AnUnitInfo , uilAutoRevertLocked )
    else:
        AddToList ( AnUnitInfo , uilAutoRevertLocked )

procedure TProject . AddToOrRemoveFromPartOfProjectList ( AnUnitInfo : TUnitInfo ):
    if not AnUnitInfo . IsPartOfProject then:
        RemoveFromList ( AnUnitInfo , uilPartOfProject )
    else:
        AddToList ( AnUnitInfo , uilPartOfProject )

procedure TProject . SortEditors:
    // Do nothing.

function TProject . GetTargetFilename : string:
    Result := FLazCompilerOptions . TargetFilename

procedure TProject . SetTargetFilename ( const NewTargetFilename : string ):
    FLazCompilerOptions . TargetFilename := NewTargetFilename

procedure TProject . SetEnableI18N ( const AValue : boolean ):
    if FEnableI18N = AValue then:
        exit
    FEnableI18N := AValue
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.SetEnableI18N ' , AValue ] )
    {$ENDIF}
    Modified := true

procedure TProject . SetPOOutputDirectory ( const AValue : string ):
    var
        NewValue : String
    NewValue := ChompPathDelim ( TrimFilename ( AValue ) )
    if FPOOutputDirectory = NewValue then:
        exit
    FPOOutputDirectory := NewValue
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.SetPOOutputDirectory ' , AValue ] )
    {$ENDIF}
    Modified := true

function TProject . GetMainFilename : String:
    if MainUnitID >= 0 then:
        Result := MainUnitInfo . Filename
    else:
        Result := ''

procedure TProject . EmbeddedObjectModified ( Sender : TObject ):
    if ProjResources . Modified then:
        Modified := True

function TProject . GetCompilerOptions : TProjectCompilerOptions:
    Result := TProjectCompilerOptions ( FLazCompilerOptions )

function TProject . GetBaseCompilerOptions : TBaseCompilerOptions:
    // This satisfies the IProjPack interface requirement.
    Result := TBaseCompilerOptions ( FLazCompilerOptions )

function TProject . GetFilesBelongingToProject : TIdeLazProjectFileList . TLazProjectFileListEnumeration:
    Result := FUnitList . FilesBelongingToProject

function TProject . GetFilesLoaded : TIdeLazProjectFileList . TLazProjectFileListEnumeration:
    Result := FUnitList . FilesLoaded

function TProject . GetFilesWithComponent : TIdeLazProjectFileList . TLazProjectFileListEnumeration:
    Result := FUnitList . FilesWithComponent

function TProject . GetFilesWithEditorIndex : TIdeLazProjectFileList . TLazProjectFileListEnumeration:
    Result := FUnitList . FilesWithEditorIndex

function TProject . GetFilesWithRevertLock : TIdeLazProjectFileList . TLazProjectFileListEnumeration:
    Result := FUnitList . FilesWithRevertLock

procedure TProject . ClearBuildModes:
    ActiveBuildMode := nil
    FBuildModes . Clear
    if not fDestroying then:
        ActiveBuildMode := FBuildModes . Add ( 'default' )

function TProject . GetActiveBuildModeID : string:
    Result := ActiveBuildMode . Identifier

function TProject . GetIDEOptions : TProjectIDEOptions:
    Result := TProjectIDEOptions ( FIDEOptions )

function TProject . GetMainUnitInfo : TUnitInfo:
    if ( MainUnitID >= 0 ) and ( MainUnitID < UnitCount ) then:
        Result := Units [ MainUnitID ]
    else:
        Result := nil

function TProject . GetProjResources : TProjectResources:
    Result := TProjectResources ( Resources )

function TProject . GetRunParameterOptions : TRunParamsOptions:
    Result := TRunParamsOptions ( FRunParameters )

function TProject . GetSourceDirectories : TFileReferenceList:
    Result := FSourceDirectories

function TProject . GetProjectInfoFile : string:
    Result := fProjectInfoFile

procedure TProject . SetProjectInfoFile ( const NewFilename : string ):
    var
        NewProjectInfoFile : String
        TitleWasDefault : Boolean
    NewProjectInfoFile := TrimFilename ( NewFilename )
    if NewProjectInfoFile = '' then:
        exit
    ForcePathDelims ( NewProjectInfoFile )
    if fProjectInfoFile = NewProjectInfoFile then:
        exit
    BeginUpdate ( true )
    try:
        TitleWasDefault := ( Title <> '' ) and TitleIsDefault ( true )
        fProjectInfoFile := NewProjectInfoFile
        if TitleWasDefault then:
            Title := GetDefaultTitle
        UpdateProjectDirectory
        UpdateSessionFilename
        if Assigned ( OnChangeProjectInfoFile ) then:
            OnChangeProjectInfoFile ( Self )
        FDefineTemplates . SourceDirectoriesChanged
    finally:
        {$IFDEF VerboseIDEModified}
        debugln ( [ 'TProject.SetProjectInfoFile ' , NewFilename ] )
        {$ENDIF}
        Modified := true
        EndUpdate
    //DebugLn('TProject.SetProjectInfoFile FDefineTemplates.FUpdateLock=',dbgs(FDefineTemplates.FUpdateLock));

procedure TProject . SetSessionStorage ( const AValue : TProjectSessionStorage ):
    if SessionStorage = AValue then:
        exit
    inherited SetSessionStorage ( AValue )
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.SetSessionStorage ' ] )
    {$ENDIF}
    Modified := true
    UpdateSessionFilename

function TProject . FileBackupHandler ( const Filename : string ) : TModalResult:
    if Assigned ( fOnFileBackup ) then:
        Result := fOnFileBackup ( Filename )
    else:
        Result := mrOk

procedure TProject . LoadSaveFilenameHandler ( var AFilename : string ; Load : boolean ):
    { This function is used after reading a filename from the config
  and before writing a filename to a config.
  The config can be the lpi or the session.
}
    var
        ProjectPath : string
        FileWasAbsolute : Boolean

    function FileCanBeMadeRelative : boolean:
        Result := false
        if not FileWasAbsolute then:
            exit
        {$IFdef MSWindows}
        // check that the file is on the same drive / filesystem
        if CompareText ( ExtractFileDrive ( AFilename ) , ExtractFileDrive ( ProjectPath ) ) <> 0 then:
            exit
        {$ENDIF}
        Result := true

    if AFileName = '' then:
        exit
    //debugln(['TProject.OnLoadSaveFilename A "',AFilename,'" fPathDelimChanged=',FPathDelimChanged,' Load=',Load]);
    if Load and FPathDelimChanged then:
        {$IFDEF MSWindows}
        // PathDelim changed from '/' to '\'
        FileWasAbsolute := FilenameIsUnixAbsolute ( AFileName )
        {$ELSE}
        // PathDelim changed from '\' to '/'
        FileWasAbsolute := FilenameIsWinAbsolute ( AFileName )
        {$ENDIF}
        ForcePathDelims ( AFilename )
    else:
        FileWasAbsolute := FilenameIsAbsolute ( AFileName )
    AFilename := TrimFilename ( AFilename )

    ProjectPath := AppendPathDelim ( Directory )
    if ProjectPath <> '' then:
        if Load then:
            // make filename absolute
            if not FileWasAbsolute then:
                AFilename := TrimFilename ( ProjectPath + AFilename )
        else:
            // try making filename relative to project file
            if FileCanBeMadeRelative then:
                AFilename := CreateRelativePath ( AFilename , ProjectPath )

    if ( not Load ) then:
        if ( not IsCurrentPathDelim ( FCurStorePathDelim ) ) and ( FilenameIsAbsolute ( AFileName ) ) and ( ProjectPath <> '' ) then:
            // the lpi file is saved with different pathdelims
            // this will destroy absolute paths
            // => force it relative
            AFileName := ExtractRelativepath ( ProjectPath , AFilename )
        AFilename := SwitchPathDelims ( AFileName , FCurStorePathDelim )
    //debugln('TProject.OnLoadSaveFilename END "',AFilename,'" FileWasAbsolute=',dbgs(FileWasAbsolute));

function TProject . RemoveProjectPathFromFilename ( const AFilename : string ) : string:
    var
        ProjectPath : string
    ProjectPath := Directory
    if ProjectPath = '' then:
        ProjectPath := GetCurrentDirUTF8
    Result := AFilename
    ForcePathDelims ( Result )
    // try making filename relative to project file
    if FilenameIsAbsolute ( Result ) and ( CompareFileNames ( copy ( Result , 1 , length ( ProjectPath ) ) , ProjectPath ) = 0 ) then:
        Result := copy ( Result , length ( ProjectPath ) + 1 , length ( Result ) - length ( ProjectPath ) )

function TProject . FileIsInProjectDir ( const AFilename : string ) : boolean:
    var
        ProjectDir , FilePath : string
    if FilenameIsAbsolute ( AFilename ) then:
        if IsVirtual then:
            Result := false
        else:
            ProjectDir := Directory
            FilePath := LeftStr ( AFilename , length ( ProjectDir ) )
            Result := CompareFileNames ( ProjectDir , FilePath ) = 0
    else:
        Result := true
    // Returns True also when AFilename=''

procedure TProject . GetVirtualDefines ( DefTree : TDefineTree ; DirDef : TDirectoryDefines ):

    procedure ExtendPath ( const AVariable , APath : string ):
        var
            TempValue : string
        if APath <> '' then:
            DefTree . ReadValue ( DirDef , APath + ';' , '' , TempValue )
            DirDef . Values . Prepend ( AVariable , TempValue )

    if ( not IsVirtual ) then:
        exit
    ExtendPath ( NamespacesMacroName , CompilerOptions . Namespaces )
    ExtendPath ( UnitPathMacroName , CompilerOptions . OtherUnitFiles )
    ExtendPath ( IncludePathMacroName , CompilerOptions . IncludePath )
    ExtendPath ( SrcPathMacroName , CompilerOptions . SrcPath )

procedure TProject . GetSourcesChangedOnDisk ( var ACodeBufferList : TFPList ):

    procedure Add ( aCode : TCodeBuffer ):
        if aCode = nil then:
            exit
        if not aCode . FileOnDiskHasChanged then:
            exit
        if ACodeBufferList = nil then:
            ACodeBufferList := TFPList . Create
        if ACodeBufferList . IndexOf ( aCode ) < 0 then:
            ACodeBufferList . Add ( aCode )

    var
        AnUnitInfo : TUnitInfo
    for TLazProjectFile ( AnUnitInfo ) in FUnitList . FilesWithRevertLock do:
        Add ( AnUnitInfo . Source )
        Add ( AnUnitInfo . SourceLFM )

function TProject . HasProjectInfoFileChangedOnDisk : boolean:
    var
        aFilename : String
    Result := false
    if IsVirtual or Modified then:
        exit
    aFilename := ProjectInfoFile

    if ( fProjectInfoFileBuffer <> nil ) and ( CompareFilenames ( fProjectInfoFileBuffer . Filename , aFilename ) = 0 ) then:
        if fProjectInfoFileBuffer . FileOnDiskHasChanged then:
            // lpi file on disk has changed
            if FileExistsCached ( aFilename ) and ( fProjectInfoFileDate = FileAgeCached ( aFilename ) ) then:
                // ignore this disk change
                exit

            // Ask to reopen project, even if editing the lpi in the source editor
            exit ( true )

        if fProjectInfoFileBuffer . ChangeStep <> fProjectInfoFileBufChangeStamp then:
            // e.g. lpi was edited in the source editor -> do not ask to reopen project

        exit

    if not FileExistsCached ( aFilename ) then:
        exit
    if fProjectInfoFileDate = FileAgeCached ( aFilename ) then:
        exit

    //DebugLn(['TProject.HasProjectInfoFileChangedOnDisk ',aFilename,' fProjectInfoFileDate=',fProjectInfoFileDate,' ',FileAgeUTF8(aFilename)]);
    Result := true

procedure TProject . IgnoreProjectInfoFileOnDisk:
    fProjectInfoFileDate := FileAgeCached ( ProjectInfoFile )
    if fProjectInfoFileBuffer <> nil then:
        fProjectInfoFileBufChangeStamp := fProjectInfoFileBuffer . ChangeStep

function TProject . FindDependencyByName ( const PackageName : string ) : TPkgDependency:
    Result := FindDependencyByNameInList ( FFirstRequiredDependency , pddRequires , PackageName )

function TProject . FindRemovedDependencyByName ( const PkgName : string ) : TPkgDependency:
    Result := FindDependencyByNameInList ( FFirstRemovedDependency , pddRequires , PkgName )

function TProject . RequiredDepByIndex ( Index : integer ) : TPkgDependency:
    Result := GetDependencyWithIndex ( FFirstRequiredDependency , pddRequires , Index )

function TProject . RemovedDepByIndex ( Index : integer ) : TPkgDependency:
    Result := GetDependencyWithIndex ( FFirstRemovedDependency , pddRequires , Index )

procedure TProject . AddRequiredDependency ( Dependency : TPkgDependency ):
    BeginUpdate ( true )
    Dependency . AddToList ( FFirstRequiredDependency , pddRequires )
    Dependency . Owner := Self
    Dependency . HoldPackage := true
    FDefineTemplates . CustomDefinesChanged
    {$IFDEF VerboseAddProjPkg}
    DebugLn ( [ 'TProject.AddRequiredDependency ' ] )
    {$ENDIF}
    IncreaseCompilerParseStamp
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.AddRequiredDependency ' , Dependency . PackageName ] )
    {$ENDIF}
    Modified := true
    EndUpdate

procedure TProject . RemoveRequiredDependency ( Dependency : TPkgDependency ):
    BeginUpdate ( true )
    Dependency . RemoveFromList ( FFirstRequiredDependency , pddRequires )
    Dependency . RequiredPackage := nil
    Dependency . AddToList ( FFirstRemovedDependency , pddRequires )
    Dependency . Removed := true
    FDefineTemplates . CustomDefinesChanged
    IncreaseCompilerParseStamp
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.RemoveRequiredDependency ' , Dependency . PackageName ] )
    {$ENDIF}
    Modified := true
    EndUpdate

procedure TProject . DeleteRequiredDependency ( Dependency : TPkgDependency ):
    BeginUpdate ( true )
    Dependency . RequiredPackage := nil
    Dependency . RemoveFromList ( FFirstRequiredDependency , pddRequires )
    Dependency . Free
    FDefineTemplates . CustomDefinesChanged
    IncreaseCompilerParseStamp
    EndUpdate

procedure TProject . DeleteRemovedDependency ( Dependency : TPkgDependency ):
    BeginUpdate ( true )
    Dependency . RequiredPackage := nil
    Dependency . RemoveFromList ( FFirstRemovedDependency , pddRequires )
    Dependency . Free
    EndUpdate

procedure TProject . RemoveRemovedDependency ( Dependency : TPkgDependency ):
    BeginUpdate ( true )
    Dependency . RemoveFromList ( FFirstRemovedDependency , pddRequires )
    Dependency . Removed := false
    EndUpdate

procedure TProject . ReaddRemovedDependency ( Dependency : TPkgDependency ):
    BeginUpdate ( true )
    RemoveRemovedDependency ( Dependency )
    AddRequiredDependency ( Dependency )
    EndUpdate

procedure TProject . MoveRequiredDependencyUp ( Dependency : TPkgDependency ):
    if Dependency . PrevRequiresDependency = nil then:
        exit
    BeginUpdate ( true )
    Dependency . MoveUpInList ( FFirstRequiredDependency , pddRequires )
    FDefineTemplates . CustomDefinesChanged
    IncreaseCompilerParseStamp
    EndUpdate

procedure TProject . MoveRequiredDependencyDown ( Dependency : TPkgDependency ):
    if Dependency . NextRequiresDependency = nil then:
        exit
    BeginUpdate ( true )
    Dependency . MoveDownInList ( FFirstRequiredDependency , pddRequires )
    FDefineTemplates . CustomDefinesChanged
    IncreaseCompilerParseStamp
    EndUpdate
{
function TProject.Requires(APackage: TLazPackage; SearchRecursively: boolean): boolean;
begin
  if SearchRecursively then
    Result:=PackageGraph.FindDependencyRecursively(FFirstRequiredDependency,
                                                   APackage)<>nil
  else
    Result:=FindCompatibleDependencyInList(FFirstRequiredDependency,pddRequires,
                                           APackage)<>nil;
end;
}
procedure TProject . GetAllRequiredPackages ( var List : TFPList ; ReqFlags : TPkgIntfRequiredFlags ; MinPolicy : TPackageUpdatePolicy ):
    var
        FPMakeList : TFPList
    if Assigned ( OnGetAllRequiredPackages ) then:
        OnGetAllRequiredPackages ( nil , FirstRequiredDependency , List , FPMakeList , ReqFlags , MinPolicy )
        FPMakeList . Free

procedure TProject . AddPackageDependency ( const PackageName : string ):
    var
        PkgDependency : TPkgDependency
    if FindDependencyByNameInList ( FirstRequiredDependency , pddRequires , PackageName ) <> nil then:
        exit
    PkgDependency := TPkgDependency . Create
    PkgDependency . DependencyType := pdtLazarus
    PkgDependency . PackageName := PackageName
    AddRequiredDependency ( PkgDependency )

function TProject . RemovePackageDependency ( const PackageName : string ) : boolean:
    var
        PkgDependency : TPkgDependency
    PkgDependency := FindDependencyByNameInList ( FirstRequiredDependency , pddRequires , PackageName )
    Result := Assigned ( PkgDependency )
    if Result then:
        RemoveRequiredDependency ( PkgDependency )

procedure TProject . LockUnitComponentDependencies:
    inc ( FLockUnitComponentDependencies )
    if FLockUnitComponentDependencies = 1 then:
        // update once
        Include ( FStateFlags , lpsfPropertyDependenciesChanged )
        Include ( FStateFlags , lpsfDesignerChanged )

procedure TProject . UnlockUnitComponentDependencies:
    if FLockUnitComponentDependencies = 0 then:
        raise Exception . Create ( '' )
    dec ( FLockUnitComponentDependencies )

procedure TProject . UpdateUnitComponentDependencies:

    procedure Search ( AnUnitInfo : TUnitInfo ; AComponent : TComponent ):
        // search the published properties of AComponent for references to other units
        var
            TypeInfo : PTypeInfo
            TypeData : PTypeData
            PropInfo : PPropInfo
            PropList : PPropList
            CurCount , i : integer
            ReferenceComp : TObject
            OwnerComponent : TComponent
            ReferenceUnit : TUnitInfo
            Dependency : TUnitComponentDependency
        if AComponent <> AnUnitInfo . Component then:
            ReferenceUnit := UnitWithComponentClass ( TComponentClass ( AComponent . ClassType ) )
            {$ifdef VerboseFormEditor}
            DebugLn ( [ 'Search UnitComponent=' , DbgSName ( AnUnitInfo . Component ) , ' AComponent=' , DbgSName ( AComponent ) , ' ReferenceUnit=' , ReferenceUnit <> nil ] )
            {$endif}
            if ( ReferenceUnit <> nil ) then:
                // component class references another unit
                {$IFDEF VerboseIDEMultiForm}
                DebugLn ( [ 'TProject.UpdateUnitComponentDependencies inline component found: ' , DbgSName ( AComponent ) , ' ' , AnUnitInfo . Filename , ' -> ' , ReferenceUnit . Filename ] )
                {$ENDIF}
                AnUnitInfo . AddRequiresComponentDependency ( ReferenceUnit , [ ucdtInlineClass ] )

        // read all properties and remove doubles
        TypeInfo := PTypeInfo ( AComponent . ClassInfo )
        repeat:
            // read all property infos of current class
            TypeData := GetTypeData ( TypeInfo )
            // read property count
            CurCount := GetPropList ( TypeInfo , PropList )
            try:
                // read properties
                for i := 0 to CurCount - 1 do:
                    PropInfo := PropList ^ [ i ]
                    if ( PropInfo ^ . PropType ^ . Kind = tkClass ) then:
                        // property of kind TObject
                        ReferenceComp := GetObjectProp ( AComponent , PropInfo )
                        //debugln('TProject.UpdateUnitComponentDependencies Property ',dbgsName(AComponent),' Name=',PropInfo^.Name,' Type=',PropInfo^.PropType^.Name,' Value=',dbgsName(ReferenceComp),' TypeInfo=',TypeInfo^.Name);
                        if ReferenceComp is TComponent then:
                            // reference is a TComponent
                            OwnerComponent := TComponent ( ReferenceComp )
                            while OwnerComponent . Owner <> nil do:
                                OwnerComponent := OwnerComponent . Owner
                            if OwnerComponent <> AnUnitInfo . Component then:
                                // property references a component that is not owned
                                // by the current unit
                                ReferenceUnit := UnitWithComponent ( OwnerComponent )
                                if ReferenceUnit <> nil then:
                                    // property references another unit
                                    {$IFDEF VerboseIDEMultiForm}
                                    DebugLn ( [ 'TProject.UpdateUnitComponentDependencies multi form reference found: ' , AnUnitInfo . Filename , ' -> ' , ReferenceUnit . Filename ] )
                                    {$ENDIF}
                                    AnUnitInfo . AddRequiresComponentDependency ( ReferenceUnit , [ ucdtProperty ] )
                                    if FRevertLockCount > 0 then:
                                        Dependency := AnUnitInfo . AddRequiresComponentDependency ( ReferenceUnit , [ ucdtOldProperty ] )
                                        Dependency . SetUsedByPropPath ( Dependency . CreatePropPath ( AComponent , PropInfo ^ . Name ) , Dependency . CreatePropPath ( TComponent ( ReferenceComp ) ) )
            finally:
                FreeMem ( PropList )
            TypeInfo := TypeData ^ . ParentInfo
        until TypeInfo = nil

    procedure DFSRequiredDesigner ( AnUnitInfo , IgnoreUnitInfo : TUnitInfo ):
        var
            Dependency : TUnitComponentDependency
            UsingUnitInfo : TUnitInfo
        if ( AnUnitInfo = nil ) or ( AnUnitInfo . Component = nil ) or ( uifMarked in AnUnitInfo . FFlags ) then:
            exit
        Include ( AnUnitInfo . FFlags , uifMarked )
        Dependency := AnUnitInfo . FirstRequiredComponent
        while Dependency <> nil do:
            UsingUnitInfo := Dependency . RequiresUnit
            if ( UsingUnitInfo <> IgnoreUnitInfo ) and ( not ( uifComponentIndirectlyUsedByDesigner in UsingUnitInfo . FFlags ) ) then:
                {$IFDEF VerboseIDEMultiForm}
                DebugLn ( [ 'TProject.UpdateUnitComponentDependencies.DFSRequiredDesigner designer of ' , AnUnitInfo . Filename , ' uses ' , UsingUnitInfo . Filename ] )
                {$ENDIF}
                Include ( UsingUnitInfo . FFlags , uifComponentIndirectlyUsedByDesigner )
                DFSRequiredDesigner ( UsingUnitInfo , IgnoreUnitInfo )
            Dependency := Dependency . NextRequiresDependency

    var
        AnUnitInfo : TUnitInfo
        i : Integer
    if ( FLockUnitComponentDependencies = 0 ) or ( lpsfPropertyDependenciesChanged in FStateFlags ) then:
        Exclude ( FStateFlags , lpsfPropertyDependenciesChanged )
        // clear dependencies
        ClearUnitComponentDependencies ( [ ucdtProperty , ucdtInlineClass ] )
        {$IFDEF VerboseIDEMultiForm}
        DebugLn ( [ 'TProject.UpdateUnitComponentDependencies checking properties ...' ] )
        {$ENDIF}
        // find property dependencies
        for TLazProjectFile ( AnUnitInfo ) in UnitsWithComponent do:
            Search ( AnUnitInfo , AnUnitInfo . Component )
            for i := AnUnitInfo . Component . ComponentCount - 1 downto 0 do:
                Search ( AnUnitInfo , AnUnitInfo . Component . Components [ i ] )
        //WriteDebugReportUnitComponentDependencies('P ');

    if ( FLockUnitComponentDependencies = 0 ) or ( lpsfDesignerChanged in FStateFlags ) then:
        Exclude ( FStateFlags , lpsfDesignerChanged )
        {$IFDEF VerboseIDEMultiForm}
        DebugLn ( [ 'TProject.UpdateUnitComponentDependencies checking designers ...' ] )
        {$ENDIF}
        // find designer dependencies
        for TLazProjectFile ( AnUnitInfo ) in UnitsWithComponent do:
            AnUnitInfo . FFlags := AnUnitInfo . FFlags - [ uifMarked , uifComponentIndirectlyUsedByDesigner , uifComponentUsedByDesigner ]
            if Assigned ( OnHasDesigner ) and OnHasDesigner ( AnUnitInfo . Component ) then:
                {$IFDEF VerboseIDEMultiForm}
                DebugLn ( [ 'TProject.UpdateUnitComponentDependencies used by designer: ' , AnUnitInfo . Filename ] )
                {$ENDIF}
                Include ( AnUnitInfo . FFlags , uifComponentUsedByDesigner )
        // mark all units that are used indirectly by a designer
        for TLazProjectFile ( AnUnitInfo ) in UnitsWithComponent do:
            if ( uifComponentUsedByDesigner in AnUnitInfo . FFlags ) then:
                // mark all that use indirectly this designer
                DFSRequiredDesigner ( AnUnitInfo , AnUnitInfo )
        {$IFDEF VerboseTFrame}
        WriteDebugReportUnitComponentDependencies ( 'UUCD ' )
        {$ENDIF}

procedure TProject . InvalidateUnitComponentDesignerDependencies:
    Include ( FStateFlags , lpsfDesignerChanged )

procedure TProject . ClearUnitComponentDependencies ( ClearTypes : TUnitCompDependencyTypes ):
    var
        i : Integer
    for i := UnitCount - 1 downto 0 do:
        Units [ i ] . ClearUnitComponentDependencies ( ClearTypes )

procedure TProject . FindUnitsUsingSubComponent ( SubComponent : TComponent ; List : TFPList ; IgnoreOwner : boolean ):

    procedure Search ( AnUnitInfo : TUnitInfo ; AComponent : TComponent ):
        // search the published properties of AComponent for references to other units
        var
            TypeInfo : PTypeInfo
            TypeData : PTypeData
            PropInfo : PPropInfo
            PropList : PPropList
            CurCount , i : integer
            RefObj : TObject
        if csDestroying in AComponent . ComponentState then:
            exit

        // read all properties and remove doubles
        TypeInfo := PTypeInfo ( AComponent . ClassInfo )
        repeat:
            // read all property infos of current class
            TypeData := GetTypeData ( TypeInfo )
            // read property count
            CurCount := GetPropList ( TypeInfo , PropList )
            try:
                // read properties
                for i := 0 to CurCount - 1 do:
                    PropInfo := PropList ^ [ i ]
                    if PropInfo ^ . PropType ^ . Kind = tkClass then:
                        // property of kind TObject
                        RefObj := GetObjectProp ( AComponent , PropInfo )
                        //DebugLn('TProject.FindUnitsUsingSubComponent Property ',dbgsName(AComponent),
                        //        ' Name=',PropInfo^.Name,' Type=',PropInfo^.PropType^.Name,
                        //        ' Value=',dbgsName(RefObj),' TypeInfo=',TypeInfo^.Name);
                        if RefObj = SubComponent then:
                            if List . IndexOf ( AnUnitInfo ) < 0 then:
                                List . Add ( AnUnitInfo )
            finally:
                FreeMem ( PropList )
            TypeInfo := TypeData ^ . ParentInfo
        until TypeInfo = nil

    var
        AnUnitInfo : TUnitInfo
        i : Integer
        OwnerComponent : TComponent
    if SubComponent = nil then:
        exit
    if IgnoreOwner then:
        OwnerComponent := SubComponent
        while OwnerComponent <> nil do:
            OwnerComponent := OwnerComponent . Owner
    else:
        OwnerComponent := nil
    for TLazProjectFile ( AnUnitInfo ) in UnitsWithComponent do:
        if csDestroying in AnUnitInfo . Component . ComponentState then:
            continue
        if AnUnitInfo . Component <> OwnerComponent then:
            Search ( AnUnitInfo , AnUnitInfo . Component )
            for i := AnUnitInfo . Component . ComponentCount - 1 downto 0 do:
                Search ( AnUnitInfo , AnUnitInfo . Component . Components [ i ] )

procedure TProject . WriteDebugReportUnitComponentDependencies ( Prefix : string ):
    var
        i : Integer
        AnUnitInfo : TUnitInfo
    for i := 0 to UnitCount - 1 do:
        AnUnitInfo := Units [ i ]
        if ( AnUnitInfo . FirstUsedByComponent <> nil ) or ( AnUnitInfo . FirstRequiredComponent <> nil ) then:
            AnUnitInfo . WriteDebugReportUnitComponentDependencies ( Prefix )

procedure TProject . AddSrcPath ( const SrcPathAddition : string ):
    CompilerOptions . MergeToSrcPath ( GetForcedPathDelims ( SrcPathAddition ) )

function TProject . GetSourceDirs ( WithProjectDir , WithoutOutputDir : boolean ) : string:
    Result := SourceDirectories . CreateSearchPathFromAllFiles
    if WithProjectDir then:
        Result := MergeSearchPaths ( Result , Directory )
    if WithoutOutputDir then:
        Result := RemoveSearchPaths ( Result , GetOutputDirectory )

function TProject . GetOutputDirectory : string:
    Result := CompilerOptions . ParsedOpts . GetParsedValue ( pcosOutputDir )

function TProject . GetCompilerFilename : string:
    Result := CompilerOptions . ParsedOpts . GetParsedValue ( pcosCompilerPath )

function TProject . GetStateFilename : string:
    Result := GetOutputDirectory
    if ( not FilenameIsAbsolute ( Result ) ) and ( not IsVirtual ) then:
        Result := Directory
    Result := AppendPathDelim ( Result ) + ChangeFileExt ( GetCompileSourceFilename , '.compiled' )

function TProject . GetCompileSourceFilename : string:
    if MainUnitID < 0 then:
        Result := ''
    else:
        Result := ExtractFilename ( MainUnitInfo . Filename )

function TProject . GetWriteConfigFilePath : string:
    Result := CompilerOptions . ParsedOpts . GetParsedValue ( pcosWriteConfigFilePath )

procedure TProject . AutoAddOutputDirToIncPath:
    if pfLRSFilesInOutputDirectory in Flags then:
        // the .lrs files are auto created in the output directory
        // => make sure the project output directory is in the include path
        if SearchDirectoryInSearchPath ( CompilerOptions . IncludePath , '$(ProjOutDir)' ) < 1 then:
            CompilerOptions . MergeToIncludePaths ( ';$(ProjOutDir)' )

function TProject . ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean:
    var
        CurUnitPaths : String
        r : TModalResult
    CurUnitPaths := CompilerOptions . ParsedOpts . GetParsedValue ( pcosUnitPath )
    NewUnitPaths := RemoveSearchPaths ( NewUnitPaths , CurUnitPaths )
    if NewUnitPaths <> '' then:
        NewUnitPaths := CreateRelativeSearchPath ( NewUnitPaths , Directory )
        r := LazMessageWorker ( lisExtendUnitPath , Format ( lisExtendUnitSearchPathOfProjectWith , [ #13 , NewUnitPaths ] ) , mtConfirmation , [ mbYes , mbNo , mbCancel ] )
        case r of:
            mrYes:
                CompilerOptions . MergeToUnitPaths ( NewUnitPaths )
            mrNo:;
            else:
                exit ( false )
    Result := true

function TProject . ExtendIncSearchPath ( NewIncPaths : string ) : boolean:
    var
        CurIncPaths : String
        r : TModalResult
    CurIncPaths := CompilerOptions . ParsedOpts . GetParsedValue ( pcosIncludePath )
    NewIncPaths := RemoveSearchPaths ( NewIncPaths , CurIncPaths )
    if NewIncPaths <> '' then:
        NewIncPaths := CreateRelativeSearchPath ( NewIncPaths , Directory )
        r := LazMessageWorker ( lisExtendIncludePath , Format ( lisExtendIncludeFilesSearchPathOfProjectWith , [ #13 , NewIncPaths ] ) , mtConfirmation , [ mbYes , mbNo , mbCancel ] )
        case r of:
            mrYes:
                CompilerOptions . MergeToIncludePaths ( NewIncPaths )
            mrNo:;
            else:
                exit ( false )
    Result := true

function TProject . LoadStateFile ( IgnoreErrors : boolean ) : TModalResult:
    var
        XMLConfig : TXMLConfig
        StateFile : String
        CurStateFileAge : int64
    StateFile := GetStateFilename
    if ( not FilenameIsAbsolute ( StateFile ) ) or ( not FileExistsUTF8 ( StateFile ) ) then:
        if ConsoleVerbosity > 0 then:
            DebugLn ( 'TProject.DoLoadStateFile Statefile not found: ' , StateFile )
        StateFlags := StateFlags - [ lpsfStateFileLoaded ]
        Result := mrOk
        exit

    // read the state file
    CurStateFileAge := FileAgeCached ( StateFile )
    if ( not ( lpsfStateFileLoaded in StateFlags ) ) or ( StateFileDate <> CurStateFileAge ) then:
        StateFlags := StateFlags - [ lpsfStateFileLoaded ]
        try:
            XMLConfig := TCodeBufXMLConfig . CreateWithCache ( StateFile )
            try:
                LastCompilerFilename := XMLConfig . GetValue ( 'Compiler/Value' , '' )
                LastCompilerFileDate := XMLConfig . GetValue ( 'Compiler/Date' , 0 )
                LastCompilerParams . Clear
                SplitCmdLineParams ( XMLConfig . GetValue ( 'Params/Value' , '' ) , LastCompilerParams )
                LastCompileComplete := XMLConfig . GetValue ( 'Complete/Value' , true )
            finally:
                XMLConfig . Free
            StateFileDate := CurStateFileAge
        except:
            on E : Exception do:
                if IgnoreErrors then:
                    Result := mrOk
                else:
                    Result := LazMessageWorker ( lisPkgMangErrorReadingFile , Format ( lisProjMangUnableToReadStateFileOfProjectError , [ StateFile , IDAsString , LineEnding , E . Message ] ) , mtError , [ mbAbort ] )
                exit
        StateFlags := StateFlags + [ lpsfStateFileLoaded ]

    Result := mrOk

function TProject . SaveStateFile ( const CompilerFilename : string ; CompilerParams : TStrings ; Complete : boolean ) : TModalResult:
    var
        XMLConfig : TXMLConfig
        StateFile : String
        CompilerFileDate : int64
    StateFile := GetStateFilename
    if not FilenameIsAbsolute ( StateFile ) then:
        exit ( mrOk )
    try:
        CompilerFileDate := FileAgeCached ( CompilerFilename )
        XMLConfig := TCodeBufXMLConfig . CreateWithCache ( StateFile , false )
        try:
            // always write all values for easy use by other tools and other versions of IDE
            XMLConfig . SetValue ( 'Compiler/Value' , CompilerFilename )
            XMLConfig . SetValue ( 'Compiler/Date' , CompilerFileDate )
            XMLConfig . SetValue ( 'Params/Value' , MergeCmdLineParams ( CompilerParams ) )
            XMLConfig . SetDeleteValue ( 'Complete/Value' , Complete , true )
            InvalidateFileStateCache ( StateFile )
            XMLConfig . Flush
        finally:
            XMLConfig . Free
        LastCompilerFilename := CompilerFilename
        LastCompilerFileDate := CompilerFileDate
        LastCompilerParams := CompilerParams
        LastCompileComplete := Complete
        StateFileDate := FileAgeCached ( StateFile )
        StateFlags := StateFlags + [ lpsfStateFileLoaded ]
    except:
        on E : Exception do:
            Result := LazMessageWorker ( lisPkgMangErrorWritingFile , Format ( lisProjMangUnableToWriteStateFileForProjectError , [ IDAsString , LineEnding , E . Message ] ) , mtError , [ mbCancel ] )
            exit
    Result := mrOk

function TProject . GetPOOutDirectory : string:
    Result := POOutputDirectory
    if not IDEMacros . SubstituteMacros ( Result ) then:
        debugln ( [ 'TProject.GetPOOutDirectory failed POOutputDirectory="' , POOutputDirectory , '"' ] )
    Result := TrimFilename ( Result )
    if not FilenameIsAbsolute ( Result ) then:
        Result := TrimFilename ( AppendPathDelim ( Directory ) + Result )

function TProject . GetAutoCreatedFormsList : TStrings:
    var
        i , j : integer
        S , StartS , EndS : String
    if ( MainUnitID >= 0 ) then:
        Result := CodeToolBoss . ListAllCreateFormStatements ( MainUnitInfo . Source )
        if Result <> nil then:
            for i := 0 to Result . Count - 1 do:
                S := Result [ i ]
                j := Pos ( ':' , S )
                if j > 0 then:
                    StartS := Copy ( S , 1 , j - 1 )
                    EndS := Copy ( S , j + 1 , Length ( S ) - j )
                    if CompareText ( 't' + StartS , EndS ) = 0 then:
                        Result [ i ] := StartS
        // shorten lines of type 'FormName:TFormName' to simply 'FormName'
    else:
        Result := nil

procedure TProject . UnitNameChangeHandler ( AnUnitInfo : TUnitInfo ; const OldUnitName , NewUnitName : string ; CheckIfAllowed : boolean ; var Allowed : boolean ):
    var
        i : integer
    if AnUnitInfo . IsPartOfProject then:
        if CheckIfAllowed then:
            // check if no other project unit has this name
            for i := 0 to UnitCount - 1 do:
                if ( Units [ i ] . IsPartOfProject ) and ( Units [ i ] <> AnUnitInfo ) and ( Units [ i ] . Unit_Name <> '' ) and ( CompareText ( Units [ i ] . Unit_Name , NewUnitName ) = 0 ) then:
                    Allowed := false
                    exit
        if ( OldUnitName <> '' ) then:
            if MainUnitInfo = AnUnitInfo then:
                // we are renaming a project => update resource directives
                ProjResources . RenameDirectives ( OldUnitName , NewUnitName )

procedure TProject . SetActiveBuildMode ( const AValue : TProjectBuildMode ):
    // Must be set even if FActiveBuildMode=AValue. Modes may be added and deleted,
    //  the same old address can be used by a new mode.
    FActiveBuildMode := AValue
    if FActiveBuildMode <> nil then:
        FLazCompilerOptions := FActiveBuildMode . CompilerOptions
    else:
        FLazCompilerOptions := nil
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.SetActiveBuildMode ' ] )
    {$ENDIF}
    SessionModified := true
    if Self = Project1 then:
        IncreaseBuildMacroChangeStamp

procedure TProject . SetActiveBuildModeID ( aIdent : string ):
    var
        i : Integer
    for i := 0 to BuildModes . Count - 1 do:
        if BuildModes [ i ] . Identifier = aIdent then:
            ActiveBuildMode := BuildModes [ i ]
            Break

procedure TProject . SetAutoOpenDesignerFormsDisabled ( const AValue : boolean ):
    if FAutoOpenDesignerFormsDisabled = AValue then:
        exit
    FAutoOpenDesignerFormsDisabled := AValue

procedure TProject . SetEnableI18NForLFM ( const AValue : boolean ):
    if FEnableI18NForLFM = AValue then:
        exit
    FEnableI18NForLFM := AValue
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.SetEnableI18NForLFM ' , AValue ] )
    {$ENDIF}
    Modified := true

procedure TProject . SetLastCompilerParams ( AValue : TStrings ):
    if FLastCompilerParams = AValue then:
        Exit
    //debugln(['TProject.SetLastCompilerParams Old="',FLastCompilerParams,'"']);
    //debugln(['TProject.SetLastCompilerParams New="',AValue,'"']);
    FLastCompilerParams . Assign ( AValue )

procedure TProject . SetMainProject ( const AValue : boolean ):
    if MainProject = AValue then:
        exit
    FMainProject := AValue
    if MainProject then:
        SourceDirectories . AddFilename ( VirtualDirectory )
    else:
        SourceDirectories . RemoveFilename ( VirtualDirectory )

procedure TProject . SetSkipCheckLCLInterfaces ( const AValue : boolean ):
    if FSkipCheckLCLInterfaces = AValue then:
        exit
    FSkipCheckLCLInterfaces := AValue
    SessionModified := true

procedure TProject . SetStorePathDelim ( const AValue : TPathDelimSwitch ):
    if FStorePathDelim = AValue then:
        exit
    FStorePathDelim := AValue
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProject.SetStorePathDelim ' ] )
    {$ENDIF}
    Modified := true

function TProject . SomethingModified ( CheckData , CheckSession : boolean ; Verbose : boolean ) : boolean:
    Result := True
    if CheckData and SomeDataModified ( Verbose ) then:
        exit
    if CheckSession and SomeSessionModified ( Verbose ) then:
        exit
    Result := False

function TProject . SomeDataModified ( Verbose : boolean ) : boolean:
    var
        AnUnitInfo : TUnitInfo
    Result := true
    if Modified then:
        if Verbose then:
            DebugLn ( 'TProject.SomeDataModified Modified' )
        Exit
    if BuildModes . IsModified ( false ) then:
        if Verbose then:
            DebugLn ( [ 'TProject.SomeDataModified CompilerOptions/BuildModes' ] )
        Exit
    for TLazProjectFile ( AnUnitInfo ) in UnitsBelongingToProject do:
        if AnUnitInfo . Modified then:
            if Verbose then:
                DebugLn ( 'TProject.SomeDataModified PartOfProject ' , AnUnitInfo . Filename )
            Exit
    Result := false

function TProject . SomeSessionModified ( Verbose : boolean ) : boolean:
    var
        i : Integer
    Result := true
    if SessionModified then:
        if Verbose then:
            DebugLn ( 'TProject.SomeSessionModified SessionModified' )
        Exit
    if BuildModes . IsModified ( true ) then:
        if Verbose then:
            DebugLn ( [ 'TProject.SomeSessionModified CompilerOptions/BuildModes' ] )
        Exit
    for i := 0 to UnitCount - 1 do:
        if Units [ i ] . SessionModified then:
            if Verbose then:
                DebugLn ( 'TProject.SomeSessionModified Session of ' , Units [ i ] . Filename )
            exit
        if ( not Units [ i ] . IsPartOfProject ) and Units [ i ] . Modified then:
            if Verbose then:
                DebugLn ( 'TProject.SomeSessionModified Not PartOfProject ' , Units [ i ] . Filename )
            exit
    Result := false

procedure TProject . MainSourceFilenameChanged:

function TProject . UnitWithComponent ( AComponent : TComponent ) : TUnitInfo:
    Result := fFirst [ uilWithComponent ]
    while ( Result <> nil ) and ( Result . Component <> AComponent ) do:
        Result := Result . fNext [ uilWithComponent ]

function TProject . UnitWithComponentClass ( AClass : TComponentClass ) : TUnitInfo:
    Result := fFirst [ uilWithComponent ]
    while ( Result <> nil ) and ( Result . Component . ClassType <> AClass ) do:
        Result := Result . fNext [ uilWithComponent ]

function TProject . UnitWithComponentClassName ( const AClassName : string ) : TUnitInfo:
    Result := fFirst [ uilWithComponent ]
    while ( Result <> nil ) and ( CompareText ( Result . Component . ClassName , AClassName ) <> 0 ) do:
        Result := Result . fNext [ uilWithComponent ]

function TProject . UnitWithComponentName ( AComponentName : String ; OnlyPartOfProject : boolean ) : TUnitInfo:
    var
        i : Integer
    if OnlyPartOfProject then:
        Result := fFirst [ uilPartOfProject ]
        while ( Result <> nil ) and ( SysUtils . CompareText ( Result . ComponentName , AComponentName ) <> 0 ) do:
            Result := Result . fNext [ uilPartOfProject ]
    else:
        Result := nil
        for i := 0 to UnitCount - 1 do:
            if SysUtils . CompareText ( Units [ i ] . ComponentName , AComponentName ) = 0 then:
                Result := Units [ i ]
                exit

function TProject . UnitWithFilename ( const AFilename : string ) : TUnitInfo:
    var
        i : Integer
    i := IndexOfFilename ( AFilename )
    if i >= 0 then:
        Result := Units [ i ]
    else:
        Result := nil

function TProject . UnitWithFilename ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile:
    //TUnitInfo;

    function MakeFilenameComparable ( const TheFilename : string ) : string:
        Result := TheFilename
        if ( pfsfResolveFileLinks in SearchFlags ) and FilenameIsAbsolute ( Result ) then:
            Result := GetPhysicalFilenameCached ( Result , false )

    function FindFileInList ( ListType : TUnitInfoList ) : TUnitInfo:
        var
            BaseFilename : String
            CurBaseFilename : String
        BaseFilename := MakeFilenameComparable ( AFilename )
        Result := fFirst [ ListType ]
        while Result <> nil do:
            CurBaseFilename := MakeFilenameComparable ( Result . Filename )
            if CompareFilenames ( BaseFilename , CurBaseFilename ) = 0 then:
                exit
            Result := Result . fNext [ ListType ]

    if ( SearchFlags - [ pfsfResolveFileLinks ] = [ pfsfOnlyEditorFiles ] ) then:
        // search only in list of Files with EditorIndex
        // There is a list, so we can search much faster
        Result := FindFileInList ( uilWithEditorIndex )
    else if ( SearchFlags - [ pfsfResolveFileLinks ] = [ pfsfOnlyProjectFiles ] ) then:
        // search only in list of project files
        // There is a list, so we can search much faster
        Result := FindFileInList ( uilPartOfProject )
    else:
        Result := UnitWithFilename ( AFilename )
    // slow search

function TProject . UnitWithLFMFilename ( const AFilename : string ) : TUnitInfo:
    var
        i : Integer
    i := IndexOfLFMFilename ( AFilename )
    if i >= 0 then:
        Result := Units [ i ]
    else:
        Result := nil

function TProject . UnitWithUnitname ( const AnUnitname : string ) : TUnitInfo:
    var
        i : Integer
    i := IndexOfUnitWithName ( AnUnitName , true , nil )
    if i >= 0 then:
        Result := Units [ i ]
    else:
        Result := nil

/// These 3 are deprecated and will be removed.
function TProject . UnitInfoWithFilename ( const AFilename : string ) : TUnitInfo:
    Result := UnitWithFilename ( AFilename )

function TProject . UnitInfoWithFilename ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile:
    Result := UnitWithFilename ( AFilename , SearchFlags )

function TProject . UnitInfoWithLFMFilename ( const AFilename : string ) : TUnitInfo:
    Result := UnitWithLFMFilename ( AFilename )
///

function TProject . UnitComponentInheritingFrom ( AClass : TComponentClass ; Ignore : TUnitInfo ) : TUnitInfo:
    Result := fFirst [ uilWithComponent ]
    while ( Result <> nil ) do:
        if ( Result <> Ignore ) and Result . Component . InheritsFrom ( AClass ) then:
            exit
        Result := Result . fNext [ uilWithComponent ]

function TProject . UnitUsingComponentUnit ( ComponentUnit : TUnitInfo ; Types : TUnitCompDependencyTypes ) : TUnitInfo:
    var
        Dependency : TUnitComponentDependency
    Result := nil
    Dependency := ComponentUnit . FindUsedByComponentDependency ( Types )
    if Dependency = nil then:
        exit
    Result := Dependency . UsedByUnit

function TProject . UnitComponentIsUsed ( ComponentUnit : TUnitInfo ; CheckHasDesigner : boolean ) : boolean:
    if ComponentUnit . Component = nil then:
        exit ( false )
    if CheckHasDesigner and ( uifComponentUsedByDesigner in ComponentUnit . Flags ) then:
        exit ( true )
    if ( uifComponentIndirectlyUsedByDesigner in ComponentUnit . Flags ) then:
        exit ( true )
    if ComponentUnit . FindUsedByComponentDependency ( [ ucdtAncestor ] ) <> nil then:
        exit ( true )
    if ComponentUnit . FindUsedByComponentDependency ( [ ucdtInlineClass ] ) <> nil then:
        exit ( true )
    Result := false

procedure TProject . MacroEngineSubstitution ( TheMacro : TTransferMacro ; const MacroName : string ; var s : string ; const Data : PtrInt ; var Handled , Abort : boolean ; Depth : integer ):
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
                //debugln(['TProject.OnMacroEngineSubstitution Macro=',MacroName,' Value="',s,'"']);
                Handled := true
                exit

    // check local macros

    // check global macros
    GlobalMacroList . ExecuteMacro ( MacroName , s , Data , Handled , Abort , Depth )

function TProject . SearchFile ( const ShortFilename : string ; SearchFlags : TSearchIDEFileFlags ) : TUnitInfo:
    var
        SearchedFilename : String

    function FilenameFits ( AFilename : string ) : boolean:
        if siffIgnoreExtension in SearchFlags then:
            AFileName := ExtractFilenameOnly ( AFileName )
        if FilenameIsAbsolute ( AFileName ) then:
            AFileName := ExtractFilename ( AFileName )
        if siffCaseSensitive in SearchFlags then:
            Result := SearchedFilename = AFilename
        else:
            // check Pascal case insensitivity (CompareText, do not use CompareFilenamesIgnoreCase, because of Turkish I)
            Result := CompareText ( SearchedFilename , AFilename ) = 0

    SearchedFilename := ShortFilename
    if siffIgnoreExtension in SearchFlags then:
        SearchedFilename := ExtractFilenameOnly ( SearchedFilename )

    // search in files which are part of the project
    for TLazProjectFile ( Result ) in UnitsBelongingToProject do:
        if FilenameFits ( Result . Filename ) then:
            exit
    // search in files opened in editor
    if not ( siffDoNotCheckOpenFiles in SearchFlags ) then:
        for TLazProjectFile ( Result ) in UnitsWithEditorIndex do:
            if FilenameFits ( Result . Filename ) then:
                exit
    Result := nil

function TProject . FindFile ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : TLazProjectFile:
    Result := UnitWithFilename ( AFilename , SearchFlags )

function TProject . UpdateIsPartOfProjectFromMainUnit : TModalResult:
    var
        FoundInUnits , MissingInUnits , NormalUnits : TStrings
        i : Integer
        Code : TCodeBuffer
        CurFilename : String
        AnUnitInfo , NewUnitInfo : TUnitInfo
    if ( MainUnitID < 0 ) or ( MainUnitInfo . Source = nil ) or ( [ pfMainUnitIsPascalSource , pfMainUnitHasUsesSectionForAllUnits ] * Flags <> [ pfMainUnitIsPascalSource , pfMainUnitHasUsesSectionForAllUnits ] ) then:
        exit ( mrOk )
    try:
        if CodeToolBoss . FindDelphiProjectUnits ( MainUnitInfo . Source , FoundInUnits , MissingInUnits , NormalUnits , true ) then:
            Result := mrOk
        else:
            Result := mrCancel
        if FoundInUnits <> nil then:
            for i := 0 to FoundInUnits . Count - 1 do:
                Code := FoundInUnits . Objects [ i ] as TCodeBuffer
                CurFilename := Code . Filename
                AnUnitInfo := UnitWithFilename ( CurFilename )
                if ( AnUnitInfo <> nil ) and AnUnitInfo . IsPartOfProject then:
                    continue
                if ConsoleVerbosity >= 0 then:
                    debugln ( [ 'Note: (lazarus) [TProject.UpdateIsPartOfProjectFromMainUnit] used unit ' , FoundInUnits [ i ] , ' not marked in lpi. Setting IsPartOfProject flag.' ] )
                if AnUnitInfo = nil then:
                    if UnitInfoClass = nil then:
                        UnitInfoClass := TUnitInfo
                    NewUnitInfo := UnitInfoClass . Create ( nil )
                    NewUnitInfo . Filename := CurFilename
                    NewUnitInfo . IsPartOfProject := true
                    NewUnitInfo . Source := Code
                    AddFile ( NewUnitInfo , false )
                else:
                    AnUnitInfo . IsPartOfProject := true
    finally:
        FoundInUnits . Free
        MissingInUnits . Free
        NormalUnits . Free

function TProject . IndexOfFilename ( const AFilename : string ) : integer:
    Result := UnitCount - 1
    while ( Result >= 0 ) do:
        if CompareFilenames ( AFilename , Units [ Result ] . Filename ) = 0 then:
            exit
        dec ( Result )

function TProject . IndexOfFilename ( const AFilename : string ; SearchFlags : TProjectFileSearchFlags ) : integer:

    function MakeFilenameComparable ( const TheFilename : string ) : string:
        Result := TheFilename
        if ( pfsfResolveFileLinks in SearchFlags ) and ( FilenameIsAbsolute ( Result ) ) then:
            Result := GetPhysicalFilenameCached ( Result , false )

    var
        BaseFilename : String
        CurBaseFilename : String
    BaseFilename := MakeFilenameComparable ( AFilename )
    Result := UnitCount - 1
    while ( Result >= 0 ) do:
        if ( pfsfOnlyEditorFiles in SearchFlags ) and not Units [ Result ] . HasOpenEditors then:
            dec ( Result )
            continue
        if ( pfsfOnlyVirtualFiles in SearchFlags ) and ( not Units [ Result ] . IsVirtual ) then:
            dec ( Result )
            continue
        if ( pfsfOnlyProjectFiles in SearchFlags ) and ( not Units [ Result ] . IsPartOfProject ) then:
            dec ( Result )
            continue
        CurBaseFilename := MakeFilenameComparable ( Units [ Result ] . Filename )
        if CompareFilenames ( BaseFilename , CurBaseFilename ) = 0 then:
            exit
        dec ( Result )

function TProject . IndexOfLFMFilename ( const AFilename : string ) : integer:
    var
        CurUnit : TUnitInfo
    Result := UnitCount - 1
    while ( Result >= 0 ) do:
        CurUnit := Units [ Result ]
        if ( CurUnit . SourceLFM <> nil ) and ( CompareFilenames ( AFilename , CurUnit . SourceLFM . Filename ) = 0 ) then:
            exit
        dec ( Result )

function TProject . ProjectUnitWithFilename ( const AFilename : string ) : TUnitInfo:
    Result := fFirst [ uilPartOfProject ]
    while Result <> nil do:
        if CompareFileNames ( AFilename , Result . Filename ) = 0 then:
            exit
        Result := Result . fNext [ uilPartOfProject ]

function TProject . ProjectUnitWithShortFilename ( const ShortFilename : string ) : TUnitInfo:
    Result := fFirst [ uilPartOfProject ]
    while Result <> nil do:
        if CompareFileNames ( ShortFilename , ExtractFilename ( Result . Filename ) ) = 0 then:
            exit
        Result := Result . fNext [ uilPartOfProject ]

function TProject . ProjectUnitWithUnitname ( const AnUnitName : string ) : TUnitInfo:
    Result := fFirst [ uilPartOfProject ]
    while Result <> nil do:
        if CompareText ( AnUnitName , Result . Unit_Name ) = 0 then:
            exit
        Result := Result . fNext [ uilPartOfProject ]

procedure TProject . UpdateFileBuffer:
    fProjectInfoFileBuffer := CodeToolBoss . LoadFile ( ProjectInfoFile , true , true )
    fProjectInfoFileDate := FileAgeCached ( ProjectInfoFile )
    if fProjectInfoFileBuffer <> nil then:
        fProjectInfoFileBufChangeStamp := fProjectInfoFileBuffer . ChangeStep
    else:
        fProjectInfoFileBufChangeStamp := LUInvalidChangeStamp

procedure TProject . UpdateProjectDirectory:
    var
        i : Integer
    if fDestroying then:
        exit
    fProjectDirectory := ExtractFilePath ( fProjectInfoFile )
    if BuildModes <> nil then:
        for i := 0 to BuildModes . Count - 1 do:
            BuildModes [ i ] . CompilerOptions . BaseDirectory := fProjectDirectory
    if fProjectDirectory <> fProjectDirectoryReferenced then:
        if fProjectDirectoryReferenced <> '' then:
            FSourceDirectories . RemoveFilename ( fProjectDirectoryReferenced )
        if fProjectDirectory <> '' then:
            FSourceDirectories . AddFilename ( fProjectDirectory )
        CallProjectDirChangedHandler ( fProjectDirectoryReferenced , fProjectDirectory )
        fProjectDirectoryReferenced := fProjectDirectory

procedure TProject . UpdateSessionFilename:
    case SessionStorage of:
        pssInProjectInfo:
            ProjectSessionFile := ProjectInfoFile
        pssInProjectDir:
            ProjectSessionFile := ChangeFileExt ( ProjectInfoFile , '.lps' )
        pssInIDEConfig:
            ProjectSessionFile := AppendPathDelim ( GetProjectSessionsConfigPath ) + ExtractFileNameOnly ( ProjectInfoFile ) + '.lps'
        pssNone:
            ProjectSessionFile := ''

procedure TProject . UpdateSourceDirectories:
    var
        Cnt : Integer
        i : Integer
        AnUnitInfo : TUnitInfo
    Cnt := FUnitList . Count
    for i := 0 to Cnt - 1 do:
        AnUnitInfo := Units [ i ]
        AnUnitInfo . FSourceDirectoryReferenced := false
    ClearSourceDirectories
    for i := 0 to Cnt - 1 do:
        AnUnitInfo := Units [ i ]
        AnUnitInfo . AutoReferenceSourceDir := true
        AnUnitInfo . UpdateSourceDirectoryReference
    //DebugLn('TProject.UpdateSourceDirectories B ',UnitCount,' "',fSourceDirectories.CreateSearchPathFromAllFiles,'"');

procedure TProject . UpdateUsageCounts ( const ConfigFilename : string ):
    var
        UnitUsageCount : TDateTime
        DiffTime : TDateTime
        i : Integer
    UnitUsageCount := 0
    if CompareFileNames ( ConfigFilename , fLastReadLPIFilename ) = 0 then:
        DiffTime := Now - fLastReadLPIFileDate
        if DiffTime > 0 then:
            UnitUsageCount := DiffTime * 24
        // one step every hour
        fLastReadLPIFileDate := Now
    for i := 0 to UnitCount - 1 do:
        if Units [ i ] . IsPartOfProject then:
            Units [ i ] . UpdateUsageCount ( uuIsPartOfProject , UnitUsageCount )
        else if Units [ i ] . Loaded then:
            Units [ i ] . UpdateUsageCount ( uuIsLoaded , UnitUsageCount )
        else:
            Units [ i ] . UpdateUsageCount ( uuNotUsed , UnitUsageCount )

function TProject . UnitMustBeSaved ( UnitInfo : TUnitInfo ; WriteFlags : TProjectWriteFlags ; SaveSession : boolean ) : boolean:
    Result := false
    if not UnitInfo . IsPartOfProject then:
        if not SaveSession then:
            exit
        if ( pfSaveOnlyProjectUnits in Flags ) then:
            exit
        if ( pwfSaveOnlyProjectUnits in WriteFlags ) then:
            exit
        if ( not UnitInfo . Loaded ) then:
            if ( not ( pfSaveClosedUnits in Flags ) ) then:
                exit
            if ( pwfSkipClosedUnits in WriteFlags ) then:
                exit
            if UnitInfo . fUsageCount <= 0 then:
                exit
    Result := true

procedure TProject . ClearSourceDirectories:
    FSourceDirectories . Clear
    fProjectDirectoryReferenced := ''
    if MainProject then:
        FSourceDirectories . AddFilename ( VirtualDirectory )
    if ( fProjectDirectory <> '' ) then:
        FSourceDirectories . AddFilename ( fProjectDirectory )
        fProjectDirectoryReferenced := fProjectDirectory

procedure TProject . SourceDirectoriesChanged ( Sender : TObject ):
    FDefineTemplates . SourceDirectoriesChanged

function TProject . GetDefineTemplates : TProjPackDefineTemplates:
    Result := FDefineTemplates

function TProject . GetMainFile : TLazProjectFile:
    Result := MainUnitInfo

function TProject . GetMainFileID : Integer:
    Result := MainUnitID

procedure TProject . SetMainFileID ( const AValue : Integer ):
    MainUnitID := AValue

function TProject . GetLazBuildModes : TLazProjectBuildModes:
    Result := FBuildModes

procedure TProject . AddToList ( AnUnitInfo : TUnitInfo ; ListType : TUnitInfoList ):
    // add to list if AnUnitInfo is not in list
    if ( fFirst [ ListType ] <> AnUnitInfo ) and ( AnUnitInfo . fNext [ ListType ] = nil ) and ( AnUnitInfo . fPrev [ ListType ] = nil ) then:
        AnUnitInfo . fPrev [ ListType ] := fLast [ ListType ]
        AnUnitInfo . fNext [ ListType ] := nil
        if fFirst [ ListType ] = nil then:
            fFirst [ ListType ] := AnUnitInfo
        else:
            fLast [ ListType ] . fNext [ ListType ] := AnUnitInfo
        fLast [ ListType ] := AnUnitInfo

procedure TProject . RemoveFromList ( AnUnitInfo : TUnitInfo ; ListType : TUnitInfoList ):
    // remove from list if AnUnitInfo is in list
    if fFirst [ ListType ] = AnUnitInfo then:
        fFirst [ ListType ] := AnUnitInfo . fNext [ ListType ]
    if fLast [ ListType ] = AnUnitInfo then:
        fLast [ ListType ] := AnUnitInfo . fPrev [ ListType ]
    if AnUnitInfo . fNext [ ListType ] <> nil then:
        AnUnitInfo . fNext [ ListType ] . fPrev [ ListType ] := AnUnitInfo . fPrev [ ListType ]
    if AnUnitInfo . fPrev [ ListType ] <> nil then:
        AnUnitInfo . fPrev [ ListType ] . fNext [ ListType ] := AnUnitInfo . fNext [ ListType ]
    AnUnitInfo . fNext [ ListType ] := nil
    AnUnitInfo . fPrev [ ListType ] := nil

{ TProjectCompilationToolOptions }

constructor TProjectCompilationToolOptions . Create ( TheOwner : TLazCompilerOptions ):
    inherited Create ( TheOwner )
    FDefaultCompileReasons := crAll

function TProjectCompilationToolOptions . CreateDiff ( CompOpts : TCompilationToolOptions ; Tool : TCompilerDiffTool ) : boolean:
    Assert ( Assigned ( Tool ) , 'TProjectCompilationToolOptions.CreateDiff: Tool=Nil.' )
    Result := AddCompileReasonsDiff ( 'CompileReasons' , CompileReasons , CompOpts . CompileReasons , Tool )
    if Result then:
        exit
    if inherited CreateDiff ( CompOpts , Tool ) then:
        Result := true

procedure TProjectCompilationToolOptions . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; DoSwitchPathDelims : boolean ):
    inherited LoadFromXMLConfig ( XMLConfig , Path , DoSwitchPathDelims )
    CompileReasons := LoadXMLCompileReasons ( XMLConfig , Path + 'CompileReasons/' , DefaultCompileReasons )
    //debugln(['TProjectCompilationToolOptions.LoadFromXMLConfig ',Path,' ',crCompile in CompileReasons]);

procedure TProjectCompilationToolOptions . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch ):
    inherited SaveToXMLConfig ( XMLConfig , Path , UsePathDelim )
    SaveXMLCompileReasons ( XMLConfig , Path + 'CompileReasons/' , CompileReasons , DefaultCompileReasons )
    //debugln(['TProjectCompilationToolOptions.SaveToXMLConfig ',Path,' ',crCompile in CompileReasons]);

function TProjectCompilationToolOptions . GetProject : TProject:
    if ( Owner is TProjectCompilerOptions ) then:
        Result := TProjectCompilerOptions ( Owner ) . LazProject
    else:
        Result := nil

procedure TProjectCompilationToolOptions . SetCompileReasons ( const AValue : TCompileReasons ):
    if FCompileReasons = AValue then:
        exit
    FCompileReasons := AValue
    Owner . IncreaseChangeStamp

procedure TProjectCompilationToolOptions . SetDefaultCompileReasons ( const AValue : TCompileReasons ):
    if FDefaultCompileReasons = AValue then:
        exit
    FDefaultCompileReasons := AValue
    Owner . IncreaseChangeStamp

procedure TProjectCompilationToolOptions . SubstituteMacros ( var s : string ):
    var
        CompOpts : TProjectCompilerOptions
    if Owner is TProjectCompilerOptions then:
        CompOpts := TProjectCompilerOptions ( Owner )
        //debugln(['TProjectCompilationToolOptions.SubstituteMacros ',DbgSName(Owner),' ',CompOpts.LazProject<>nil]);
        s := CompOpts . SubstituteProjectMacros ( s , false )
    else:
        inherited SubstituteMacros ( s )

{ TProjectCompilerOptions }

procedure TProjectCompilerOptions . LoadFromXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ):
    inherited LoadFromXMLConfig ( AXMLConfig , Path )
    //FileVersion:=aXMLConfig.GetValue(Path+'Version/Value', 0);
    FCompileReasons := LoadXMLCompileReasons ( AXMLConfig , Path + 'CompileReasons/' , crAll )

procedure TProjectCompilerOptions . SaveToXMLConfig ( AXMLConfig : TXMLConfig ; const Path : string ):
    inherited SaveToXMLConfig ( AXMLConfig , Path )
    SaveXMLCompileReasons ( AXMLConfig , Path + 'CompileReasons/' , FCompileReasons , crAll )

procedure TProjectCompilerOptions . SetTargetCPU ( const AValue : string ):
    inherited SetTargetCPU ( AValue )

procedure TProjectCompilerOptions . SetTargetOS ( const AValue : string ):
    inherited SetTargetOS ( AValue )

procedure TProjectCompilerOptions . SetCustomOptions ( const AValue : string ):
    if CustomOptions = AValue then:
        exit
    inherited SetCustomOptions ( AValue )
    if IsActive then:
        LazProject . DefineTemplates . CustomDefinesChanged

procedure TProjectCompilerOptions . SetIncludePaths ( const AValue : string ):
    if IncludePath = AValue then:
        exit
    inherited SetIncludePaths ( AValue )

procedure TProjectCompilerOptions . SetLibraryPaths ( const AValue : string ):
    if Libraries = AValue then:
        exit
    inherited SetLibraryPaths ( AValue )

procedure TProjectCompilerOptions . SetLinkerOptions ( const AValue : string ):
    if LinkerOptions = AValue then:
        exit
    inherited SetLinkerOptions ( AValue )

procedure TProjectCompilerOptions . SetNamespaces ( const AValue : string ):
    if Namespaces = AValue then:
        exit
    inherited SetNamespaces ( AValue )

procedure TProjectCompilerOptions . SetObjectPath ( const AValue : string ):
    if ObjectPath = AValue then:
        exit
    inherited SetObjectPath ( AValue )

procedure TProjectCompilerOptions . SetSrcPath ( const AValue : string ):
    if SrcPath = AValue then:
        exit
    inherited SetSrcPath ( AValue )

procedure TProjectCompilerOptions . SetUnitPaths ( const AValue : string ):
    if OtherUnitFiles = AValue then:
        exit
    inherited SetUnitPaths ( AValue )

procedure TProjectCompilerOptions . SetUnitOutputDir ( const AValue : string ):
    if UnitOutputDirectory = AValue then:
        exit
    inherited SetUnitOutputDir ( AValue )
    if IsActive then:
        LazProject . DefineTemplates . OutputDirectoryChanged

procedure TProjectCompilerOptions . SetConditionals ( AValue : string ):
    AValue := UTF8Trim ( AValue , [ ] )
    if Conditionals = AValue then:
        exit
    inherited SetConditionals ( AValue )

function TProjectCompilerOptions . SubstituteProjectMacros ( s : string ; PlatformIndependent : boolean ) : string:
    // Don't use "const" for s parameter.
    Result := s
    if LazProject = nil then:
        exit
    //debugln(['TProjectCompilerOptions.SubstituteProjectMacros s="',s,'"']);
    if PlatformIndependent then:
        if not LazProject . MacroEngine . SubstituteStr ( Result , CompilerOptionMacroPlatformIndependent ) then:
            debugln ( [ 'TProjectCompilerOptions.SubstituteProjectMacros failed: "' , CompilerOptionMacroPlatformIndependent , '"' ] )
    else:
        if not LazProject . MacroEngine . SubstituteStr ( Result , CompilerOptionMacroNormal ) then:
            debugln ( [ 'TProjectCompilerOptions.SubstituteProjectMacros failed: "' , CompilerOptionMacroNormal , '"' ] )

procedure TProjectCompilerOptions . Assign ( Source : TPersistent ):
    var
        ProjCompOptions : TProjectCompilerOptions
    inherited Assign ( Source )
    if Source is TProjectCompilerOptions then:
        ProjCompOptions := TProjectCompilerOptions ( Source )
        FCompileReasons := ProjCompOptions . FCompileReasons
    else:
        FCompileReasons := [ crCompile , crBuild , crRun ]
        // keep BuildModes

function TProjectCompilerOptions . CreateDiff ( CompOpts : TBaseCompilerOptions ; Tool : TCompilerDiffTool ) : boolean:
    //if Tool<>nil then debugln(['TProjectCompilerOptions.CreateDiff ',DbgSName(Self)]);
    if ( CompOpts is TProjectCompilerOptions ) then:
        Result := AddCompileReasonsDiff ( 'CompileReasons' , FCompileReasons , TProjectCompilerOptions ( CompOpts ) . FCompileReasons , Tool )
    else:
        Result := true
        if Tool <> nil then:
            Tool . Differ := true
    //if Tool<>nil then debugln(['TProjectCompilerOptions.CreateDiff Before inherited ',Result]);
    if ( Tool = nil ) and Result then:
        exit
    if ( inherited CreateDiff ( CompOpts , Tool ) ) then:
        Result := true

procedure TProjectCompilerOptions . BeforeReadExec ( Sender : TObject ):
    if LazProject <> nil then:
        LazProject . BackupBuildModes

procedure TProjectCompilerOptions . AfterWriteExec ( Sender : TObject ; Restore : boolean ):
    if Restore and ( LazProject <> nil ) then:
        LazProject . RestoreBuildModes

procedure TProjectCompilerOptions . SetAlternativeCompile ( const Command : string ; ScanFPCMsgs : boolean ):
    inherited SetAlternativeCompile ( Command , ScanFPCMsgs )
    CompileReasons := [ ]

class function TProjectCompilerOptions . GetInstance : TAbstractIDEOptions:
    Result := Project1 . CompilerOptions

class function TProjectCompilerOptions . GetGroupCaption : string:
    Result := dlgCompilerOptions

constructor TProjectCompilerOptions . Create ( AOwner : TObject ):
    Create ( AOwner , TProjectCompilationToolOptions )

constructor TProjectCompilerOptions . Create ( AOwner : TObject ; AToolClass : TLazCompilationToolClass ):
    FCompileReasons := crAll
    inherited Create ( AOwner , AToolClass )
    if AOwner <> nil then:
        FProject := AOwner as TProject
    ParsedOpts . OnLocalSubstitute := @ SubstituteProjectMacros
    OnAfterWrite := @ AfterWriteExec
    OnBeforeRead := @ BeforeReadExec

destructor TProjectCompilerOptions . Destroy:
    inherited Destroy

function TProjectCompilerOptions . IsActive : boolean:
    Result := ( LazProject <> nil ) and not LazProject . BuildModes . Assigning and ( LazProject . CompilerOptions = Self )

procedure TProjectCompilerOptions . Clear:
    inherited Clear

function TProjectCompilerOptions . CanBeDefaultForProject : boolean:
    Result := true

function TProjectCompilerOptions . GetOwnerName : string:
    Result := LazProject . GetTitleOrName
    if Result = '' then:
        Result := ExtractFilename ( LazProject . ProjectInfoFile )

function TProjectCompilerOptions . GetDefaultMainSourceFileName : string:
    var
        MainUnitInfo : TUnitInfo
    MainUnitInfo := FProject . MainUnitInfo
    if ( MainUnitInfo <> nil ) then:
        Result := ExtractFileName ( MainUnitInfo . Filename )
    else:
        Result := ''
    if Result = '' then:
        Result := inherited GetDefaultMainSourceFileName

function TProjectCompilerOptions . GetDefaultWriteConfigFilePath : string:
    Result := '$(ProjOutDir)' + PathDelim + 'fpclaz.cfg'

procedure TProjectCompilerOptions . GetInheritedCompilerOptions ( var OptionsList : TFPList ):
    var
        PkgList : TFPList
        ReqFlags : TPkgIntfRequiredFlags
    PkgList := nil
    try:
        ReqFlags := [ ]
        if not ( pfUseDesignTimePackages in LazProject . Flags ) then:
            Include ( ReqFlags , pirSkipDesignTimeOnly )
        LazProject . GetAllRequiredPackages ( PkgList , ReqFlags )
        OptionsList := GetUsageOptionsList ( PkgList )
    finally:
        PkgList . Free

{ TProjectDefineTemplates }

constructor TProjectDefineTemplates . Create ( AOwner : IProjPack ):
    inherited Create ( AOwner )

destructor TProjectDefineTemplates . Destroy:
    inherited Destroy

procedure TProjectDefineTemplates . UpdateMain:
    if ( Owner as TProject ) . Destroying then:
        exit
    // update the block define template (the container for all other
    // define templates of the project)
    if FMain = nil then:
        // create the main project template
        FMain := CreateProjectTemplateWithID ( Owner . IDAsWord )
        FMain . SetDefineOwner ( Owner as TProject , false )
        FMain . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
    else:
        FMain . Name := Owner . IDAsWord
    // ClearCache is here unnessary, because it is only a block

function TProjectDefineTemplates . UpdateSrcDirIfDef : Boolean:
    // Returns the changed state
    var
        NamespacesDefTempl : TDefineTemplate
        UnitPathDefTempl : TDefineTemplate
        IncPathDefTempl : TDefineTemplate
        SrcPathDefTempl : TDefineTemplate
        IfValue : String
    // The options are enclosed by an
    // IFDEF #ProjectSrcMark<PckId> template.
    // Each source directory defines this variable, so that the settings can be
    // activated for each source directory by a simple DEFINE.
    if ( FMain = nil ) then:
        UpdateMain
    if FSrcDirectories = nil then:
        FSrcDirectories := TDefineTemplate . Create ( 'Source Directories' , 'Source Directories' , '' , '' , da_Block )
        FMain . AddChild ( FSrcDirectories )

    Result := false
    IfValue := 'defined(#ProjectSrcMark' + Owner . IDAsWord + ')'
    if ( Owner as TProject ) = Project1 then:
        IfValue := IfValue + ' or defined(' + UseDefaultsFlagName + ')'
    if FSrcDirIf = nil then:
        FSrcDirIf := TDefineTemplate . Create ( 'Source Directory Additions' , 'Additional defines for project source directories and all directories using defaults' , '' , IfValue , da_If )
        FMain . AddChild ( FSrcDirIf )

        // create namespaces template for this directory
        NamespacesDefTempl := TDefineTemplate . Create ( 'Namespaces' , lisPkgDefsNamespaces , NamespacesMacroName , NamespacesMacro + ';$ProjectNamespaces(' + Owner . IDAsString + ')' , da_Define )
        FSrcDirIf . AddChild ( NamespacesDefTempl )

        // create unit path template for this directory
        UnitPathDefTempl := TDefineTemplate . Create ( 'UnitPath' , lisPkgDefsUnitPath , UnitPathMacroName , UnitPathMacro + ';$ProjectUnitPath(' + Owner . IDAsString + ')' , da_Define )
        FSrcDirIf . AddChild ( UnitPathDefTempl )

        // create include path template for this directory
        IncPathDefTempl := TDefineTemplate . Create ( 'IncPath' , 'Include Path' , IncludePathMacroName , IncludePathMacro + ';$ProjectIncPath(' + Owner . IDAsString + ')' , da_Define )
        FSrcDirIf . AddChild ( IncPathDefTempl )

        // create src path template for this directory
        SrcPathDefTempl := TDefineTemplate . Create ( 'SrcPath' , 'Src Path' , SrcPathMacroName , SrcPathMacro + ';$ProjectSrcPath(' + Owner . IDAsString + ')' , da_Define )
        FSrcDirIf . AddChild ( SrcPathDefTempl )

        Result := true
    else:
        if FSrcDirIf . Value <> IfValue then:
            FSrcDirIf . Value := IfValue
            Result := true

procedure TProjectDefineTemplates . UpdateOutputDirectory:
    var
        Proj : TProject
    Proj := Owner as TProject
    //DebugLn('TProjectDefineTemplates.UpdateDefinesForOutputDirectory ',Owner.IDAsString);
    if ( not Owner . NeedsDefineTemplates ) or ( not Active ) then:
        exit
    if FMain = nil then:
        UpdateMain

    if FOutputDir = nil then:
        //DebugLn('TProjectDefineTemplates.UpdateDefinesForOutputDirectory ',Owner.IDAsString,' creating FOutputDir');
        FOutputDir := TDefineTemplate . Create ( ProjectOutputDirDefTemplName , 'Output directory of proj' , '' , Proj . GetOutputDirectory , da_Directory )
        FOutputDir . SetDefineOwner ( Proj , false )
        FOutputDir . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
        DisableDefaultsInDirectories ( FOutputDir , false )
        FMain . AddChild ( FOutputDir )
        FixTemplateOrder
    else:
        FOutputDir . Value := Proj . GetOutputDirectory

    if ( FOutPutSrcPath = nil ) or ( fLastOutputDirSrcPathIDAsString <> Owner . IDAsString ) then:
        fLastOutputDirSrcPathIDAsString := Owner . IDAsString
        FOutputSrcPath := TDefineTemplate . Create ( 'CompiledSrcPath' , lisPkgDefsCompiledSrcPathAddition , CompiledSrcPathMacroName , '$ProjectSrcPath(' + fLastOutputDirSrcPathIDAsString + ');' + '$(' + CompiledSrcPathMacroName + ')' , da_Define )
        FOutputSrcPath . SetDefineOwner ( Proj , false )
        FOutputSrcPath . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
        CodeToolBoss . DefineTree . ReplaceChild ( FOutputDir , FOutputSrcPath , FOutputSrcPath . Name )

procedure TProjectDefineTemplates . UpdateSourceDirectories:
    var
        NewSourceDirs : TStringList
        i : Integer
        SrcDirDefTempl : TDefineTemplate
        IDHasChanged : Boolean
        SrcDirMarkDefTempl : TDefineTemplate
        CurUnitPath , SrcDir : String
    //DebugLn('TProjectDefineTemplates.UpdateDefinesForSourceDirectories ',Owner.IDAsString,' Active=',dbgs(Active),' TimeStamp=',dbgs(fLastSourceDirStamp),' Project.TimeStamp=',dbgs(Project.SourceDirectories.TimeStamp));
    if ( not Owner . NeedsDefineTemplates ) or ( not Active ) then:
        exit

    // quick check if something has changed
    IDHasChanged := fLastSourceDirsIDAsString <> Owner . IDAsString
    CurUnitPath := Owner . BaseCompilerOptions . ParsedOpts . GetParsedValue ( pcosUnitPath )
    CurUnitPath := CreateAbsoluteSearchPath ( CurUnitPath , Owner . BaseCompilerOptions . BaseDirectory )

    //DebugLn('TProjectDefineTemplates.UpdateDefinesForSourceDirectories A');
    if ( fLastSourceDirectories <> nil ) and ( fLastSourceDirStamp = Owner . SourceDirectories . TimeStamp ) and ( not IDHasChanged ) and ( CurUnitPath = fLastUnitPath ) then:
        exit
    fLastSourceDirStamp := Owner . SourceDirectories . TimeStamp
    fLastSourceDirsIDAsString := Owner . IDAsString
    fLastUnitPath := CurUnitPath

    NewSourceDirs := Owner . SourceDirectories . CreateFileList
    //DebugLn('TProjectDefineTemplates.UpdateDefinesForSourceDirectories B "',NewSourceDirs.Text,'"');
    try:
        MergeSearchPaths ( NewSourceDirs , CurUnitPath )

        // real check if something has changed
        if ( fLastSourceDirectories <> nil ) and ( NewSourceDirs . Count = fLastSourceDirectories . Count ) and ( not IDHasChanged ) then:
            i := NewSourceDirs . Count - 1
            while ( i >= 0 ) and ( CompareFilenames ( NewSourceDirs [ i ] , fLastSourceDirectories [ i ] ) = 0 ) do:
                dec ( i )
            if i < 0 then:
                exit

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
        fLastSourceDirectories . Assign ( NewSourceDirs )
        if ( FSrcDirIf = nil ) and ( fLastSourceDirectories . Count > 0 ) then:
            UpdateSrcDirIfDef
        for i := 0 to fLastSourceDirectories . Count - 1 do:
            // create directory template
            SrcDir := fLastSourceDirectories [ i ]
            SrcDirDefTempl := TDefineTemplate . Create ( 'Source Directory ' + IntToStr ( i + 1 ) , SrcDir , '' , fLastSourceDirectories [ i ] , da_Directory )
            fLastSourceDirectories . Objects [ i ] := SrcDirDefTempl
            // add disable defaults
            DisableDefaultsInDirectories ( SrcDirDefTempl , false )
            // add proj source directory marker
            SrcDirMarkDefTempl := TDefineTemplate . Create ( 'ProjectSrcDirMark' , lisProjProjectSourceDirectoryMark , '#ProjectSrcMark' + Owner . IDAsWord , '1' , da_Define )
            SrcDirDefTempl . AddChild ( SrcDirMarkDefTempl )

            SrcDirDefTempl . SetDefineOwner ( Owner as TProject , false )
            SrcDirDefTempl . SetFlags ( [ dtfAutoGenerated ] , [ ] , false )
            // add directory
            FSrcDirectories . AddChild ( SrcDirDefTempl )
        //DebugLn('TProjectDefineTemplates.UpdateSourceDirectories: Calling CodeToolBoss.DefineTree.ClearCache');
        CodeToolBoss . DefineTree . ClearCache
    finally:
        NewSourceDirs . Free

procedure TProjectDefineTemplates . UpdateDefinesForCustomDefines:
    var
        OptionsDefTempl : TDefineTemplate
        NewCustomOptions : String
    if ( not Owner . NeedsDefineTemplates ) or ( not Active ) then:
        exit

    // check if something has changed
    NewCustomOptions := Owner . BaseCompilerOptions . GetOptionsForCTDefines
    if ( FLastCustomOptions = NewCustomOptions ) then:
        exit

    FLastCustomOptions := NewCustomOptions
    OptionsDefTempl := CodeToolBoss . DefinePool . CreateFPCCommandLineDefines ( 'Custom Options' , FLastCustomOptions , false , Owner as TProject )
    if OptionsDefTempl = nil then:
        // no custom options -> delete old template
        if ( FSrcDirIf <> nil ) and FSrcDirIf . DeleteChild ( 'Custom Options' ) then:
            //DebugLn('TProjectDefineTemplates.UpdateDefinesForCustomDefines: Calling CodeToolBoss.DefineTree.ClearCache');
            CodeToolBoss . DefineTree . ClearCache
    else:
        UpdateSrcDirIfDef
        FSrcDirIf . ReplaceChild ( OptionsDefTempl )
        //DebugLn('TProjectDefineTemplates.UpdateDefinesForCustomDefines: Calling CodeToolBoss.DefineTree.ClearCache');
        CodeToolBoss . DefineTree . ClearCache

procedure TProjectDefineTemplates . FixTemplateOrder:
    if ( FSrcDirIf <> nil ) then:
        FSrcDirIf . Parent . MoveToLast ( FSrcDirIf )

procedure TProjectDefineTemplates . ClearFlags:
    FFlags := FFlags + [ ptfCustomDefinesChanged ]

procedure TProjectDefineTemplates . AllChanged ( AActivating : boolean ):
    if AActivating then:
    UpdateSrcDirIfDef
    SourceDirectoriesChanged
    CustomDefinesChanged
    UpdateGlobalValues

procedure TProjectDefineTemplates . UpdateGlobalValues:
    var
        NewProjectDir : String
        Changed : Boolean
    Changed := false
    // the LCLWidgetType, TargetCPU and TargetOS is set by the TBuildManager
    if ( Owner as TProject ) . IsVirtual then:
        NewProjectDir := VirtualDirectory
    else:
        NewProjectDir := ( Owner as TProject ) . Directory
    if CodeToolBoss . SetGlobalValue ( ExternalMacroStart + 'ProjPath' , NewProjectDir ) then:
        Changed := true
    if Changed then:
        IncreaseCompilerParseStamp

{ TUnitComponentDependency }

procedure TUnitComponentDependency . SetRequiresUnit ( const AValue : TUnitInfo ):
    if FRequiresUnit = AValue then:
        exit
    if ( AValue <> nil ) and ( FUsedByUnit = AValue ) then:
        raise Exception . Create ( 'TUnitComponentDependency.SetRequiresUnit inconsistency' )
    if FRequiresUnit <> nil then:
        RemoveFromList ( FRequiresUnit . FFirstUsedByComponent , ucdlUsedBy )
    FRequiresUnit := AValue
    if FRequiresUnit <> nil then:
        AddToList ( FRequiresUnit . FFirstUsedByComponent , ucdlUsedBy )

procedure TUnitComponentDependency . SetTypes ( const AValue : TUnitCompDependencyTypes ):
    if AValue = FTypes then:
        exit
    FTypes := AValue
    if ( not ( ucdtOldProperty in FTypes ) ) and ( FCompProps <> nil ) then:
        ClearComponentProperties

function TUnitComponentDependency . GetCompPropCount : integer:
    if FCompProps = nil then:
        Result := 0
    else:
        Result := FCompProps . Count

function TUnitComponentDependency . GetCompProps ( Index : integer ) : TUCDComponentProperty:
    Result := TUCDComponentProperty ( FCompProps [ Index ] )

procedure TUnitComponentDependency . SetUsedByUnit ( const AValue : TUnitInfo ):
    if FUsedByUnit = AValue then:
        exit
    if ( AValue <> nil ) and ( FRequiresUnit = AValue ) then:
        raise Exception . Create ( 'TUnitComponentDependency.SetUsedByUnit inconsistency' )
    if FUsedByUnit <> nil then:
        RemoveFromList ( FUsedByUnit . FFirstRequiredComponent , ucdlRequires )
    FUsedByUnit := AValue
    if FUsedByUnit <> nil then:
        AddToList ( FUsedByUnit . FFirstRequiredComponent , ucdlRequires )

constructor TUnitComponentDependency . Create:

destructor TUnitComponentDependency . Destroy:
    RequiresUnit := nil
    UsedByUnit := nil
    ClearComponentProperties
    inherited Destroy

procedure TUnitComponentDependency . ClearComponentProperties:
    var
        i : Integer
    if FCompProps = nil then:
        exit
    for i := 0 to FCompProps . Count - 1 do:
        TObject ( FCompProps [ i ] ) . Free
    FreeAndNil ( FCompProps )

function TUnitComponentDependency . NextUsedByDependency : TUnitComponentDependency:
    Result := NextDependency [ ucdlUsedBy ]

function TUnitComponentDependency . PrevUsedByDependency : TUnitComponentDependency:
    Result := PrevDependency [ ucdlUsedBy ]

function TUnitComponentDependency . NextRequiresDependency : TUnitComponentDependency:
    Result := NextDependency [ ucdlRequires ]

function TUnitComponentDependency . PrevRequiresDependency : TUnitComponentDependency:
    Result := PrevDependency [ ucdlRequires ]

procedure TUnitComponentDependency . AddToList ( var FirstDependency : TUnitComponentDependency ; ListType : TUnitCompDependencyList ):
    NextDependency [ ListType ] := FirstDependency
    FirstDependency := Self
    PrevDependency [ ListType ] := nil
    if NextDependency [ ListType ] <> nil then:
        NextDependency [ ListType ] . PrevDependency [ ListType ] := Self

procedure TUnitComponentDependency . RemoveFromList ( var FirstDependency : TUnitComponentDependency ; ListType : TUnitCompDependencyList ):
    if FirstDependency = Self then:
        FirstDependency := NextDependency [ ListType ]
    if NextDependency [ ListType ] <> nil then:
        NextDependency [ ListType ] . PrevDependency [ ListType ] := PrevDependency [ ListType ]
    if PrevDependency [ ListType ] <> nil then:
        PrevDependency [ ListType ] . NextDependency [ ListType ] := NextDependency [ ListType ]
    NextDependency [ ListType ] := nil
    PrevDependency [ ListType ] := nil

function TUnitComponentDependency . FindUsedByPropPath ( const UsedByPropPath : string ) : TUCDComponentProperty:
    var
        i : Integer
    if FCompProps = nil then:
        exit ( nil )
    for i := FCompProps . Count - 1 downto 0 do:
        Result := CompProps [ i ]
        if SysUtils . CompareText ( Result . UsedByPropPath , UsedByPropPath ) = 0 then:
            exit
    Result := nil

function TUnitComponentDependency . SetUsedByPropPath ( const UsedByPropPath , RequiresPropPath : string ) : TUCDComponentProperty:
    //DebugLn(['TUnitComponentDependency.SetUsedByPropPath ',UsedByPropPath,'=',RequiresPropPath]);
    if ( not ( ucdtOldProperty in FTypes ) ) then:
        raise Exception . Create ( 'TUnitComponentDependency.SetUsedByPropPath inconsistency' )
    Result := FindUsedByPropPath ( UsedByPropPath )
    if Result = nil then:
        if FCompProps = nil then:
            FCompProps := TFPList . Create
        Result := TUCDComponentProperty . Create ( UsedByPropPath , RequiresPropPath )
        FCompProps . Add ( Result )
    else:
        Result . UsedByPropPath := UsedByPropPath
        // update case
        Result . RequiresPropPath := RequiresPropPath

function TUnitComponentDependency . CreatePropPath ( AComponent : TComponent ; const PropName : string ) : string:
    Result := PropName
    while AComponent <> nil do:
        if Result <> '' then:
            Result := '.' + Result
        Result := AComponent . Name + Result
        AComponent := AComponent . Owner

{ TUCDComponentProperty }

constructor TUCDComponentProperty . Create ( const SrcPath , DestPath : string ):
    UsedByPropPath := SrcPath
    RequiresPropPath := DestPath

end.
