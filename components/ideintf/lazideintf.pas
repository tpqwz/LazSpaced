{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Interface to the general IDE functions.
}
unit LazIDEIntf

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
uses Classes , SysUtils , Forms , Controls , LazMethodList , AvgLvlTree , BaseIDEIntf , IDEOptionsIntf , CompOptsIntf , IDEExternToolIntf , ProjPackIntf , PackageIntf , ProjectIntf , IDEOptEditorIntf , SrcEditorIntf , IDEWindowIntf

type
    // Filename plus params to build the file
    //   default is '$(CompPath) $(EdFile)'
    // Working directory for building. Default is the
    //   directory of the file
    // Flags controlling what messages should be scanned for
    //   during building. See TIDEDirBuildScanFlag.
    // Filename plus params to run the file
    //   default is '$NameOnly($(EdFile))'
    // Working directory for building. Default is the
    //   directory of the file
    // Flags for run. See TIDEDirRunFlag
    TIDEDirective = ( idedNone , idedBuildCommand , idedBuildWorkingDir , idedBuildScan , idedRunCommand , idedRunWorkingDir , idedRunFlags )
    TIDEDirectives = set of TIDEDirective

    // scan for FPC messages. FPC+ means on (default) and FPC- off.
    // scan for MAKE messages. MAKE- means on (default) and MAKE- off.
    TIDEDirBuildScanFlag = ( idedbsfNone , idedbsfFPC , idedbsfMake )
    TIDEDirBuildScanFlags = set of TIDEDirBuildScanFlag

    // BUILD+ means on (default for non script), BUILD- means off
    // show output in Messages window
    TIDEDirRunFlag = ( idedrfNone , idedrfBuildBeforeRun , idedrfMessages )
    TIDEDirRunFlags = set of TIDEDirRunFlag

    TJumpToCodePosFlag = ( jfAddJumpPoint , jfFocusEditor , jfMarkLine , jfMapLineFromDebug , jfSearchVirtualFullPath )
    TJumpToCodePosFlags = set of TJumpToCodePosFlag

const
    IDEDirectiveNames : array [ TIDEDirective ] of string = ( '' , 'BuildCommand' , 'BuildWorkingDir' , 'BuildScan' , 'RunCommand' , 'RunWorkingDir' , 'RunFlags' )
    IDEDirBuildScanFlagNames : array [ TIDEDirBuildScanFlag ] of string = ( '' , 'FPC' , 'MAKE' )
    IDEDirRunFlagNames : array [ TIDEDirRunFlag ] of string = ( '' , 'BUILD' , 'MESSAGES' )

type
    // open file flags
    // Normally you don't need to pass any flags.
    // this open is part of opening a whole project
    // do not auto create non existing files
    // reload file if already open, any user changes are lost without question
    // less messages
    // add file to recent files
    // open as regular file (e.g. do not open projects/packages)
    // open the virtual file
    // replace macros in filename
    // do not update file from disk
    // set during loading multiple files
    // do not open form, datamodule, ... (overriding default)
    // do open form, datamodule, ... (overriding default)
    // load component hidden
    // add file to project (if exists)
    // opening data from an internal source (e.g. an editor macro (pascal script) from memory)
    // do not active the source editor window
    TOpenFlag = ( ofProjectLoading , ofOnlyIfExists , ofRevert , ofQuiet , ofAddToRecent , ofRegularFile , ofVirtualFile , ofConvertMacros , ofUseCache , ofMultiOpen , ofDoNotLoadResource , ofDoLoadResource , ofLoadHiddenResource , ofAddToProject , ofInternalFile , ofDoNotActivateSourceEditor )
    TOpenFlags = set of TOpenFlag

const
    OpnFlagsPlainFile = [ ofOnlyIfExists , ofQuiet , ofRegularFile , ofVirtualFile , ofDoNotLoadResource ]
type
    // new file flags
    // Normally you don't need to pass any flags.
    // force IsPartOfProject,
    //   default is to use a heuristic
    // forbid IsPartOfProject
    // open in editor
    // save file instantly
    // add file to recent files
    // less messages
    // replace macros in filename
    // beautify custom source
    // create initial source based on the type
    // ask for filename
    TNewFlag = ( nfIsPartOfProject , nfIsNotPartOfProject , nfOpenInEditor , nfSave , nfAddToRecent , nfQuiet , nfConvertMacros , nfBeautifySrc , nfCreateDefaultSrc , nfAskForFilename )
    TNewFlags = set of TNewFlag

    // save file flags
    // Normally you don't need to pass any flags.
    // show 'Cancel all' button in error messages
    // don't ask questions when adding unit dependency.
    // don't update references in this file (in related *.lfm)
    TSaveFlag = ( sfSaveAs , sfSaveToTestDir , sfProjectSaving , sfCheckAmbiguousFiles , sfSaveNonProjectFiles , sfDoNotSaveVirtualFiles , sfCanAbort , sfQuietUnitCheck , sfSkipReferences )
    TSaveFlags = set of TSaveFlag

    // close file flags
    // Normally you don't need to pass any flags.
    // check if modified and save
    // set cfSaveFirst to close the dependencies
    TCloseFlag = ( cfSaveFirst , cfQuiet , cfProjectClosing , cfCloseDependencies , cfSaveDependencies )
    TCloseFlags = set of TCloseFlag

    // build project flags
    // Normally you don't need to pass any flags.
    TProjectBuildFlag = ( pbfDoNotCompileDependencies , pbfDoNotCompileProject , pbfCompileDependenciesClean , pbfDoNotSaveEditorFiles , pbfSkipLinking , pbfSkipAssembler , pbfSkipTools , pbfCreateMakefile )
    TProjectBuildFlags = set of TProjectBuildFlag

    // selected part of IDE
    // focussing sourcenotebook or source tab
    // focussing designer form/design tab
    // focussing other (user defined) tab assigned to module (like History Tab)
    TTabDisplayState = ( tdsNone , tdsCode , tdsDesign , tdsOther )

    // find source flags
    // Normally you don't need to pass any flags.
    // the absolute path might be wrong, e.g. debug info from another system, search the longest right side match
    TFindSourceFlag = ( fsfSearchForProject , fsfUseIncludePaths , fsfUseDebugPath , fsfMapTempToVirtualFiles , fsfSkipPackages , fsfWrongLeftPath , fsReturnFullPath )
    TFindSourceFlags = set of TFindSourceFlag

    // add units listed in lpi/lpk aka project inspector/package editor
    // add units used by main source file (depends on current build mode and environment)
    // extends fuooListed and fuooUsed by units from used packages
    // add units in source editor
    TFindUnitsOfOwnerFlag = ( fuooListed , fuooUsed , fuooPackages , fuooSourceEditor )
    TFindUnitsOfOwnerFlags = set of TFindUnitsOfOwnerFlag

    TModalResultFunction = function ( Sender : TObject ) : TModalResult of object
    TLazProjectChangedFunction = function ( Sender : TObject ; AProject : TLazProject ) : TModalResult of object
    TModalHandledFunction = function ( Sender : TObject ; var Handled : boolean ) : TModalResult of object
    TLazPackageBuildingEvent = function ( Package : TIDEPackage ) : TModalResult of object
    // these parameters are passed to fpc.
    // Global options should be prependended, project options should be appended.
    TGetFPCFrontEndParams = function ( Sender : TObject ; var Params : string ) : boolean of object

    // called after user selected a new filename and IDE did some sanity checks
    // called before writing to disk, aFile.Filename=TargetFilename
    // called after writing to disk, aFile.Filename=TargetFilename
    // see sefsSaveAs, called after writing and cleaning up, TargetFilename is old filename
    TSaveEditorFileStep = ( sefsSaveAs , sefsBeforeWrite , sefsAfterWrite , sefsSavedAs )
    TSaveEditorFileEvent = function ( Sender : TObject ; aFile : TLazProjectFile ; SaveStep : TSaveEditorFileStep ; TargetFilename : string ) : TModalResult of object

    TShowDesignerFormOfSourceFunction = procedure ( Sender : TObject ; AEditor : TSourceEditorInterface ; AComponentPaletteClassSelected : Boolean ) of object
    // this path is prepended to fpc.
    TGetFPCFrontEndPath = function ( Sender : TObject ; var Path : string ) : boolean of object

    // called before IDE saves everything
    // called after IDE saved everything
    // called when IDE saves an editor file to disk
    // called after user selected a new filename for an editor file
    // called when IDE is restoring the windows (before opening the first project)
    // called when IDE is shutting down (after closequery, so no more interactivity)
    // called before IDE opens a project
    // called after IDE opened a project
    // called before IDE closes a project
    // called before IDE builds the project
    // called before IDE compiles dependencies of project
    // called after IDE compiled dependencies of project
    // called before IDE builds a package
    // called after IDE builds the project
    // called before IDE builds Lazarus IDE
    // called after IDE builds Lazarus IDE
    // called before saving and after loading CustomData
    // called when quick syntax check is clicked (menu item or shortcut)
    // called when the IDE gets the parameters of the 'fpc' front end tool
    // called when the IDE gets the path of the 'fpc' front end tool
    // called after IDE scanned the FPC source directory
    // called after showing a designer form for code editor (AEditor can be nil!)
    // called after showing a code of designer form
    //called when IDEToolStatus has changed (e.g. itNone->itBuilder etc.)
    // called when Run was clicked, after building, before debugger class is initialized
    // called when Run was clicked, after building, after debugger class was initialized, before starting the debugger
    // called when Run a project without debugger was clicked, before building
    // called when Run a project without debugger was clicked, after building
    //called when ran program finishes
    TLazarusIDEHandlerType = ( lihtSavingAll , lihtSavedAll , lihtSaveEditorFile , lihtSaveAsEditorFile , lihtIDERestoreWindows , lihtIDEClose , lihtProjectOpening , lihtProjectOpened , lihtProjectClose , lihtProjectBuilding , lihtProjectDependenciesCompiling , lihtProjectDependenciesCompiled , lihtPackageBuilding , lihtProjectBuildingFinished , lihtLazarusBuilding , lihtLazarusBuildingFinished , lihtLoadSafeCustomData , lihtQuickSyntaxCheck , lihtGetFPCFrontEndParams , lihtGetFPCFrontEndPath , lihtFPCSrcDirScanned , lihtShowDesignerFormOfSource , lihtShowSourceOfActiveDesignerForm , lihtChangeToolStatus , lihtRunDebugInit , lihtRunDebug , lihtRunWithoutDebugBuilding , lihtRunWithoutDebugInit , lihtRunFinished )

    // The default mode. All editing allowed.
    // the ide is shutting down
    // compiling (the project, a package, IDE itself, an external tool)
    //    Loading/Saving/Debugging is not allowed.
    // debugging the project.
    //    Loading/Saving/Compiling is not allowed.
    // the CodeToolBoss is working and has called the progress event.
    // the CodeToolBoss is working and is about to abort
    // this state is not used yet.
    TLazToolStatus = ( itNone , itExiting , itBuilder , itDebugger , itCodeTools , itCodeToolAborting , itCustom )
    TLazToolStatusChangeEvent = procedure ( Sender : TObject ; OldStatus , NewStatus : TLazToolStatus ) of object
    {
  TLazBuildingFinishedEvent = procedure(Sender: TObject; BuildSuccessful: Boolean) of object;
  TLazLoadSaveCustomDataEvent = procedure(Sender: TObject; Load: boolean;
    CustomData: TStringToStringTree; // on save this is a temporary clone free for altering
    PathDelimChanged: boolean
    ) of object;
}
    { TLazIDEInterface }

    TLazIDEInterface = class ( TComponent ):
        private
        FToolStatus : TLazToolStatus
        FMainBarSubTitle : string
        FOpenEditorsOnCodeToolChange : boolean
        FOpenMainSourceOnCodeToolChange : boolean
        FSaveClosedSourcesOnCodeToolChange : boolean
        FCheckFilesOnDiskEnabled : boolean
        procedure AddHandler ( HandlerType : TLazarusIDEHandlerType ; const AMethod : TMethod ; AsLast : boolean = false )
        procedure RemoveHandler ( HandlerType : TLazarusIDEHandlerType ; const AMethod : TMethod )
        protected
        FLazarusIDEHandlers : array [ TLazarusIDEHandlerType ] of TMethodList
        FOwningComponent : TComponent
        FIDEStarted : boolean
        FIDEIsClosing : Boolean
        FLastActivatedWindows : TFPList
        // used to find the last form so you can display the correct tab
        FLastFormActivated : TCustomForm

        procedure SetToolStatus ( const AToolStatus : TLazToolStatus ); virtual;
        function GetActiveProject : TLazProject; virtual; abstract;
        function DoCallModalFunctionHandler ( HandlerType : TLazarusIDEHandlerType ) : TModalResult
        function DoCallModalHandledHandler ( HandlerType : TLazarusIDEHandlerType ; var Handled : boolean ) : TModalResult
        procedure DoCallNotifyHandler ( HandlerType : TLazarusIDEHandlerType ); overload;
        procedure DoCallNotifyHandler ( HandlerType : TLazarusIDEHandlerType ; Sender : TObject ); overload;
        procedure DoCallShowDesignerFormOfSourceHandler ( Sender : TObject ; AEditor : TSourceEditorInterface ; AComponentPaletteClassSelected : Boolean )
        procedure DoCallBuildingFinishedHandler ( HandlerType : TLazarusIDEHandlerType ; Sender : TObject ; BuildSuccessful : Boolean )

        procedure SetMainBarSubTitle ( const AValue : string ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        property OwningComponent : TComponent read FOwningComponent

        property ToolStatus : TLazToolStatus read FToolStatus write SetToolStatus

        // the main window with the IDE menu
        function GetMainBar : TForm; virtual; abstract;
        property MainBarSubTitle : string read FMainBarSubTitle write SetMainBarSubTitle

        // find file
        function FindUnitFile ( const AFilename : string ; TheOwner : TIDEProjPackBase = nil ; IgnoreUninstallPkgs : boolean = false ) : string; virtual; abstract;
        // file
        function FindSourceFile ( const AFilename , BaseDirectory : string ; Flags : TFindSourceFlags ) : string; virtual; abstract;
        function DoNewEditorFile ( NewFileDescriptor : TProjectFileDescriptor ; NewFilename : string ; const NewSource : string ; NewFlags : TNewFlags ) : TModalResult
        function DoNewFile ( NewFileDescriptor : TProjectFileDescriptor ; var NewFilename : string ; NewSource : string ; NewFlags : TNewFlags ; NewOwner : TIDEProjPackBase ) : TModalResult; virtual; abstract;
        function DoSaveEditorFile ( AEditor : TSourceEditorInterface ; Flags : TSaveFlags ) : TModalResult; virtual; abstract;
        function DoSaveEditorFile ( const Filename : string ; Flags : TSaveFlags ) : TModalResult; virtual; abstract;
        // must be an absolute filename
        function DoSaveEditorFileAs ( AEditor : TSourceEditorInterface ; NewFilename : string ; Flags : TSaveFlags ) : TModalResult; virtual; abstract;
        // must be absolute filenames
        function RenameIDEFile ( OldFilename , NewFilename : string ; Flags : TSaveFlags ) : TModalResult; virtual; abstract;
        function DoSaveAll ( Flags : TSaveFlags ) : TModalResult; virtual; abstract;
        function DoCloseEditorFile ( AEditor : TSourceEditorInterface ; Flags : TCloseFlags ) : TModalResult; virtual; abstract;
        function DoCloseEditorFile ( const Filename : string ; Flags : TCloseFlags ) : TModalResult; virtual; abstract;
        function DoOpenEditorFile ( AFileName : string ; PageIndex , WindowIndex : integer ; Flags : TOpenFlags ) : TModalResult; virtual; abstract;
        function DoOpenFileAndJumpToIdentifier ( const AFilename , AnIdentifier : string ; PageIndex , WindowIndex : integer ; Flags : TOpenFlags ) : TModalResult; virtual; abstract;
        function DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine : integer ; Flags : TJumpToCodePosFlags = [ jfFocusEditor ] ) : TModalResult; virtual; abstract;
        function DoOpenFileAndJumpToPos ( const AFilename : string ; const CursorPosition : TPoint ; TopLine : integer ; PageIndex , WindowIndex : integer ; Flags : TOpenFlags ) : TModalResult; overload;
        function DoOpenFileAndJumpToPos ( const AFilename : string ; const CursorPosition : TPoint ; TopLine , BlockTopLine , BlockBottomLine : integer ; PageIndex , WindowIndex : integer ; Flags : TOpenFlags ) : TModalResult; virtual; abstract; overload;
        function DoRevertEditorFile ( const Filename : string ) : TModalResult; virtual; abstract;
        function DoOpenComponent ( const UnitFilename : string ; OpenFlags : TOpenFlags ; CloseFlags : TCloseFlags ; out Component : TComponent ) : TModalResult; virtual; abstract;
        procedure DoDropFiles ( Sender : TObject ; const FileNames : array of String ; WindowIndex : integer = - 1 ); virtual; abstract;
        function DoConfigureBuildFile : TModalResult; virtual; abstract;
        // if empty use active source editor file
        function DoBuildFile ( {%H-} ShowAbort : Boolean ; Filename : string = '' ) : TModalResult; virtual; abstract;
        // if empty use active source editor file
        // project
        function DoRunFile ( Filename : string = '' ) : TModalResult; virtual; abstract;
        property ActiveProject : TLazProject read GetActiveProject
        function DoNewProject ( ProjectDesc : TProjectDescriptor ) : TModalResult; virtual; abstract;
        function DoSaveProject ( Flags : TSaveFlags ) : TModalResult; virtual; abstract;
        // must be an absolute filename, either .lpr, .pas, .pp, or .p
        function DoSaveProjectAs ( NewFilename : string ; Flags : TSaveFlags ) : TModalResult; virtual; abstract;
        function DoCloseProject : TModalResult; virtual; abstract;
        function DoOpenProjectFile ( AFileName : string ; Flags : TOpenFlags ) : TModalResult; virtual; abstract;
        function DoPublishProject ( Flags : TSaveFlags ; ShowDialog : boolean ) : TModalResult; virtual; abstract;
        function DoBuildProject ( const AReason : TCompileReason ; Flags : TProjectBuildFlags ; FinalizeResources : boolean = True ) : TModalResult; virtual; abstract;
        function DoRunProject : TModalResult; virtual; abstract;
        function DoRunProjectWithoutDebug : TModalResult; virtual; abstract;
        function DoRunProjectWithDebug : TModalResult; virtual; abstract;
        function GetProjectFileForProjectEditor ( AEditor : TSourceEditorInterface ) : TLazProjectFile; virtual; abstract;
        function DoCallProjectChangedHandler ( HandlerType : TLazarusIDEHandlerType ; AProject : TLazProject ) : TModalResult
        function DoCallPackageBuildingHandler ( APackage : TIDEPackage ) : TModalResult
        function DoCallRunDebugInit ( var Handled : boolean ) : TModalResult
        function DoCallRunDebug ( var Handled : boolean ) : TModalResult
        function DoCallRunWithoutDebugBuilding ( var Handled : boolean ) : TModalResult
        function DoCallRunWithoutDebugInit ( var Handled : boolean ) : TModalResult
        procedure DoCallRunFinishedHandler
        // project inspector
        function DoAddUnitToProject ( AEditor : TSourceEditorInterface ) : TModalResult; virtual; abstract;
        // configs
        function GetProjectInspectorSelection : TFPList; virtual; abstract;
        class function GetPrimaryConfigPath : String; virtual; abstract;
        class function GetSecondaryConfigPath : String; virtual; abstract;
        procedure CopySecondaryConfigFile ( const AFilename : String ); virtual; abstract;
        function DoOpenIDEOptions ( AEditor : TAbstractIDEOptionsEditorClass = nil ; ACaption : String = '' ) : Boolean; overload;
        // filenames, paths
        function DoOpenIDEOptions ( AEditor : TAbstractIDEOptionsEditorClass ; ACaption : String ; AOptionsFilter : array of TAbstractIDEOptionsClass ; ASettings : TIDEOptionsEditorSettings ) : Boolean; overload; virtual; abstract;
        function CreateNewUniqueFilename ( const Prefix , Ext : string ; NewOwner : TIDEProjPackBase ; Flags : TSearchIDEFileFlags ; TryWithoutNumber : boolean ) : string; virtual; abstract;
        function GetTestBuildDirectory : string; virtual; abstract;
        function GetCompilerFilename : string; virtual; abstract;
        function GetFPCompilerFilename : string; virtual; abstract;
        // codetools
        function GetFPCFrontEndOptions : string; virtual; abstract;
        function BeginCodeTools : boolean; virtual; abstract;
        function DoShowCodeToolBossError : TMessageLine; virtual; abstract;
        procedure DoJumpToCodeToolBossError; virtual; abstract;
        function NeedSaveSourceEditorChangesToCodeCache ( AEditor : TSourceEditorInterface ) : boolean; virtual; abstract;
        // true if something was saved
        function SaveSourceEditorChangesToCodeCache ( AEditor : TSourceEditorInterface ) : boolean; virtual; abstract;
        function FindUnitsOfOwner ( TheOwner : TIDEProjPackBase ; Flags : TFindUnitsOfOwnerFlags ) : TStrings; virtual; abstract;
        property OpenEditorsOnCodeToolChange : boolean read FOpenEditorsOnCodeToolChange write FOpenEditorsOnCodeToolChange
        property SaveClosedSourcesOnCodeToolChange : boolean read FSaveClosedSourcesOnCodeToolChange write FSaveClosedSourcesOnCodeToolChange
        property OpenMainSourceOnCodeToolChange : boolean read FOpenMainSourceOnCodeToolChange write FOpenMainSourceOnCodeToolChange

        // progress and error messages
        // False if canceled by user
        function ShowProgress ( const SomeText : string ; Step , MaxStep : integer ) : boolean; virtual; abstract;
        function GetSelectedCompilerMessage : TMessageLine; virtual; abstract;
        // if nil then it jumps to first message
        function DoJumpToCompilerMessage ( FocusEditor : boolean ; Msg : TMessageLine = nil ) : boolean; virtual; abstract;
        procedure DoJumpToNextCompilerMessage ( aMinUrgency : TMessageLineUrgency ; DirectionDown : boolean ); virtual; abstract;
        procedure DoJumpToNextError ( DirectionDown : boolean )
        procedure DoShowMessagesView; virtual; abstract;
        // Deprecated in Lazarus 4.99, August 2026.
        procedure DoShowMessagesView ( BringToFront : boolean ); deprecated 'Use without parameters. BringToFront is taken from environment options.';
        // call this after changing TargetOS/TargetCPU of the ActiveProject
        function DoCheckFilesOnDisk ( Instantaneous : boolean = false ) : TModalResult; virtual; abstract;
        procedure PrepareBuildTarget ( Quiet : boolean ; ScanFPCSrc : TScanModeFPCSources = smsfsBackground ); virtual; abstract;
        // search results
        procedure AbortBuild; virtual; abstract;
        procedure DoShowSearchResultsView ( State : TIWGetFormState = iwgfShowOnTop ); virtual; abstract;
        // designer
        procedure DoJumpToNextSearchResult ( DirectionDown : boolean ); virtual; abstract;
        function GetDesignerForProjectEditor ( AEditor : TSourceEditorInterface ; LoadForm : boolean ) : TIDesigner; virtual; abstract;
        function GetDesignerWithProjectFile ( AFile : TLazProjectFile ; LoadForm : boolean ) : TIDesigner; virtual; abstract;
        function GetProjectFileWithRootComponent ( AComponent : TComponent ) : TLazProjectFile; virtual; abstract;
        function GetProjectFileWithDesigner ( ADesigner : TIDesigner ) : TLazProjectFile; virtual; abstract;
        procedure DoShowDesignerFormOfSrc ( AEditor : TSourceEditorInterface ); virtual; abstract; overload;
        procedure DoShowMethod ( AEditor : TSourceEditorInterface ; const AMethodName : String ); virtual; abstract;
        // events
        procedure DoShowDesignerFormOfSrc ( AEditor : TSourceEditorInterface ; out AForm : TCustomForm ); virtual; abstract; overload;
        procedure RemoveAllHandlersOfObject ( AnObject : TObject )
        procedure AddHandlerOnSavingAll ( const OnSaveAllEvent : TModalResultFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnSavingAll ( const OnSaveAllEvent : TModalResultFunction )
        procedure AddHandlerOnSavedAll ( const OnSaveAllEvent : TModalResultFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnSavedAll ( const OnSaveAllEvent : TModalResultFunction )
        procedure AddHandlerOnSaveEditorFile ( const OnSaveEditorFile : TSaveEditorFileEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnSaveEditorFile ( const OnSaveEditorFile : TSaveEditorFileEvent )
        procedure AddHandlerOnIDERestoreWindows ( const OnIDERestoreWindowsEvent : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnIDERestoreWindows ( const OnIDERestoreWindowsEvent : TNotifyEvent )
        procedure AddHandlerOnIDEClose ( const OnIDECloseEvent : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnIDEClose ( const OnIDECloseEvent : TNotifyEvent )
        procedure AddHandlerOnProjectOpening ( const OnProjectOpeningEvent : TLazProjectChangedFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnProjectOpening ( const OnProjectOpeningEvent : TLazProjectChangedFunction )
        procedure AddHandlerOnProjectOpened ( const OnProjectOpenedEvent : TLazProjectChangedFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnProjectOpened ( const OnProjectOpenedEvent : TLazProjectChangedFunction )
        procedure AddHandlerOnProjectClose ( const OnProjectCloseEvent : TLazProjectChangedFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnProjectClose ( const OnProjectCloseEvent : TLazProjectChangedFunction )
        procedure AddHandlerOnProjectBuilding ( const OnProjBuildingEvent : TModalResultFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnProjectBuilding ( const OnProjBuildingEvent : TModalResultFunction )
        procedure AddHandlerOnProjectBuildingFinished ( const OnProjBuildingFinishedEvent : TLazBuildingFinishedEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnProjectBuildingFinished ( const OnProjBuildingFinishedEvent : TLazBuildingFinishedEvent )
        procedure AddHandlerOnProjectDependenciesCompiling ( const OnProjDependenciesCompilingEvent : TModalResultFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnProjectDependenciesCompiling ( const OnProjDependenciesCompilingEvent : TModalResultFunction )
        procedure AddHandlerOnProjectDependenciesCompiled ( const OnProjDependenciesCompiledEvent : TModalResultFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnProjectDependenciesCompiled ( const OnProjDependenciesCompiledEvent : TModalResultFunction )
        procedure AddHandlerOnPackageBuilding ( const OnPkgBuildingEvent : TLazPackageBuildingEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnPackageBuilding ( const OnPkgBuildingEvent : TLazPackageBuildingEvent )
        procedure AddHandlerOnLazarusBuilding ( const OnLazBuildingEvent : TModalResultFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnLazarusBuilding ( const OnLazBuildingEvent : TModalResultFunction )
        procedure AddHandlerOnLazarusBuildingFinished ( const OnLazBuildingFinishedEvent : TLazBuildingFinishedEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnLazarusBuildingFinished ( const OnLazBuildingFinishedEvent : TLazBuildingFinishedEvent )
        procedure AddHandlerOnLoadSaveCustomData ( const OnLoadSaveEvent : TLazLoadSaveCustomDataEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnLoadSaveCustomData ( const OnLoadSaveEvent : TLazLoadSaveCustomDataEvent ; AsLast : boolean = false )
        procedure AddHandlerOnQuickSyntaxCheck ( const OnQuickSyntaxCheckEvent : TModalHandledFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnQuickSyntaxCheck ( const OnQuickSyntaxCheckEvent : TModalHandledFunction )
        procedure AddHandlerGetFPCFrontEndParams ( const Handler : TGetFPCFrontEndParams ; AsLast : boolean = false )
        procedure RemoveHandlerGetFPCFrontEndParams ( const Handler : TGetFPCFrontEndParams )
        function CallHandlerGetFPCFrontEndParams ( Sender : TObject ; var Params : string ) : boolean
        procedure AddHandlerGetFPCFrontEndPath ( const Handler : TGetFPCFrontEndPath ; AsLast : boolean = false )
        procedure RemoveHandlerGetFPCFrontEndPath ( const Handler : TGetFPCFrontEndPath )
        function CallHandlerGetFPCFrontEndPath ( Sender : TObject ; var Path : string ) : boolean
        procedure AddHandlerFPCSrcDirScanned ( const Handler : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerGetFPCSrcDirScanned ( const Handler : TNotifyEvent )
        procedure CallHandlerFPCSrcDirScanned ( Sender : TObject )
        procedure AddHandlerOnShowDesignerFormOfSource ( const OnShowDesignerFormOfSourceEvent : TShowDesignerFormOfSourceFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnShowDesignerFormOfSource ( const OnShowDesignerFormOfSourceEvent : TShowDesignerFormOfSourceFunction )
        procedure AddHandlerOnShowSourceOfActiveDesignerForm ( const OnShowSourceOfActiveDesignerForm : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnShowSourceOfActiveDesignerForm ( const OnShowSourceOfActiveDesignerForm : TNotifyEvent )
        procedure AddHandlerOnChangeToolStatus ( const OnChangeToolStatus : TLazToolStatusChangeEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnChangeToolStatus ( const OnChangeToolStatus : TLazToolStatusChangeEvent )
        procedure AddHandlerOnRunDebugInit ( const Event : TModalHandledFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnRunDebugInit ( const Event : TModalHandledFunction )
        procedure AddHandlerOnRunDebug ( const Event : TModalHandledFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnRunDebug ( const Event : TModalHandledFunction )
        procedure AddHandlerOnRunWithoutDebugBuilding ( const Event : TModalHandledFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnRunWithoutDebugBuilding ( const Event : TModalHandledFunction )
        procedure AddHandlerOnRunWithoutDebugInit ( const Event : TModalHandledFunction ; AsLast : boolean = false )
        procedure RemoveHandlerOnRunWithoutDebugInit ( const Event : TModalHandledFunction )
        procedure AddHandlerOnRunFinished ( const OnRunFinishedEvent : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnRunFinished ( const OnRunFinishedEvent : TNotifyEvent )

        property IDEStarted : boolean read FIDEStarted
        property IDEIsClosing : boolean read FIDEIsClosing
        property LastActivatedWindows : TFPList read FLastActivatedWindows
        property LastFormActivated : TCustomForm read FLastFormActivated write FLastFormActivated
        property CheckFilesOnDiskEnabled : boolean read FCheckFilesOnDiskEnabled write FCheckFilesOnDiskEnabled

    { TIDETabMaster }

    TIDETabMaster = class:
        protected
        function GetTabDisplayState : TTabDisplayState; virtual; abstract;
        function GetTabDisplayStateEditor ( Index : TSourceEditorInterface ) : TTabDisplayState; virtual; abstract;
        public
        procedure BeginUpdate; virtual; abstract;
        procedure EndUpdate; virtual; abstract;
        function AutoSizeInShowDesigner ( AControl : TControl ) : Boolean; virtual; abstract;
        function GetDesigner ( ASourceEditor : TSourceEditorInterface ; ATabDisplayState : TTabDisplayState ) : TIDesigner; virtual;
        procedure ToggleFormUnit; virtual; abstract;
        procedure JumpToCompilerMessage ( ASourceEditor : TSourceEditorInterface ); virtual; abstract;
        procedure ShowCode ( ASourceEditor : TSourceEditorInterface ); virtual; abstract;
        procedure ShowDesigner ( ASourceEditor : TSourceEditorInterface ; AIndex : Integer = 0 ); virtual; abstract;
        procedure ShowForm ( AForm : TCustomForm ); virtual; abstract;
        public
        property TabDisplayState : TTabDisplayState read GetTabDisplayState
        property TabDisplayStateEditor [ Index : TSourceEditorInterface ] : TTabDisplayState read GetTabDisplayStateEditor

var
    LazarusIDE : TLazIDEInterface = nil
    // will be set by the IDE
    IDETabMaster : TIDETabMaster = nil

type
    // called after IDEMacros were created
    // called after IDE loaded environment options
    TLazarusIDEBootHandlerType = ( libhTransferMacrosCreated , libhEnvironmentOptionsLoaded )

procedure AddBootHandler ( ht : TLazarusIDEBootHandlerType ; const OnBoot : TProcedure )

implementation

type
    TArrayOfProc = array of TProcedure
var
    BootHandlers : array [ TLazarusIDEBootHandlerType ] of TArrayOfProc

procedure AddBootHandler ( ht : TLazarusIDEBootHandlerType ; const OnBoot : TProcedure ):
    var
        l : Integer
    l := length ( BootHandlers [ ht ] )
    SetLength ( BootHandlers [ ht ] , l + 1 )
    BootHandlers [ ht ] [ l ] := OnBoot

procedure RunBootHandlers ( ht : TLazarusIDEBootHandlerType )
public name 'ideintf_LazIDEIntf_RunBootHandlers'
var
    i : Integer
begin:
    for i := 0 to length ( BootHandlers [ ht ] ) - 1 do:
        BootHandlers [ ht ] [ i ] ( )

{ TIDETabMaster }

function TIDETabMaster . GetDesigner ( ASourceEditor : TSourceEditorInterface ; ATabDisplayState : TTabDisplayState ) : TIDesigner:
    case ATabDisplayState of:
        tdsDesign:
            Result := ASourceEditor . GetDesigner ( True )
        else:
            Result := nil

{ TLazIDEInterface }

procedure TLazIDEInterface . AddHandler ( HandlerType : TLazarusIDEHandlerType ; const AMethod : TMethod ; AsLast : boolean ):
    if FLazarusIDEHandlers [ HandlerType ] = nil then:
        FLazarusIDEHandlers [ HandlerType ] := TMethodList . Create
    FLazarusIDEHandlers [ HandlerType ] . Add ( AMethod , AsLast )

procedure TLazIDEInterface . RemoveHandler ( HandlerType : TLazarusIDEHandlerType ; const AMethod : TMethod ):
    FLazarusIDEHandlers [ HandlerType ] . Remove ( AMethod )

procedure TLazIDEInterface . SetMainBarSubTitle ( const AValue : string ):
    if FMainBarSubTitle = AValue then:
        exit
    FMainBarSubTitle := AValue

procedure TLazIDEInterface . SetToolStatus ( const AToolStatus : TLazToolStatus ):
    var
        xMethod : TLazToolStatusChangeEvent
        I : Integer
        OldToolStatus : TLazToolStatus
    if FToolStatus = aToolStatus then:
        Exit

    OldToolStatus := FToolStatus
    FToolStatus := AToolStatus

    for I := 0 to FLazarusIDEHandlers [ lihtChangeToolStatus ] . Count - 1 do:
        xMethod := TLazToolStatusChangeEvent ( FLazarusIDEHandlers [ lihtChangeToolStatus ] [ I ] )
        xMethod ( Self , OldToolStatus , AToolStatus )

function TLazIDEInterface . DoCallModalFunctionHandler ( HandlerType : TLazarusIDEHandlerType ) : TModalResult:
    var
        i : Integer
        CurResult : TModalResult
        Handler : TMethodList
    Result := mrOk
    Handler := FLazarusIDEHandlers [ HandlerType ]
    i := Handler . Count
    while Handler . NextDownIndex ( i ) do:
        CurResult := TModalResultFunction ( Handler [ i ] ) ( Self )
        if CurResult = mrAbort then:
            exit ( mrAbort )
        if CurResult <> mrOk then:
            Result := mrCancel

function TLazIDEInterface . DoCallProjectChangedHandler ( HandlerType : TLazarusIDEHandlerType ; AProject : TLazProject ) : TModalResult:
    var
        i : Integer
        CurResult : TModalResult
        Handler : TMethodList
    Result := mrOk
    LastActivatedWindows . Clear
    // IDE windows may change.
    Handler := FLazarusIDEHandlers [ HandlerType ]
    i := Handler . Count
    while Handler . NextDownIndex ( i ) do:
        CurResult := TLazProjectChangedFunction ( Handler [ i ] ) ( Self , AProject )
        if CurResult = mrAbort then:
            exit ( mrAbort )
        if CurResult <> mrOk then:
            Result := mrCancel

function TLazIDEInterface . DoCallModalHandledHandler ( HandlerType : TLazarusIDEHandlerType ; var Handled : boolean ) : TModalResult:
    var
        i : longint
        Handler : TMethodList
    Handler := FLazarusIDEHandlers [ HandlerType ]
    i := Handler . Count
    while Handler . NextDownIndex ( i ) do:
        Handled := false
        Result := TModalHandledFunction ( Handler [ i ] ) ( Self , Handled )
        if Handled then:
            exit
    Result := mrOk

procedure TLazIDEInterface . DoCallNotifyHandler ( HandlerType : TLazarusIDEHandlerType ):
    FLazarusIDEHandlers [ HandlerType ] . CallNotifyEvents ( Self )

procedure TLazIDEInterface . DoCallNotifyHandler ( HandlerType : TLazarusIDEHandlerType ; Sender : TObject ):
    FLazarusIDEHandlers [ HandlerType ] . CallNotifyEvents ( Sender )

function TLazIDEInterface . DoCallPackageBuildingHandler ( APackage : TIDEPackage ) : TModalResult:
    var
        I : Integer
        Handler : TLazPackageBuildingEvent
        CurResult : TModalResult
    Result := mrOK
    if not Assigned ( FLazarusIDEHandlers [ lihtPackageBuilding ] ) then:
        Exit
    for I := 0 to FLazarusIDEHandlers [ lihtPackageBuilding ] . Count - 1 do:
        Handler := TLazPackageBuildingEvent ( FLazarusIDEHandlers [ lihtPackageBuilding ] [ I ] )
        CurResult := Handler ( APackage )
        if CurResult = mrAbort then:
            Exit ( mrAbort )
        if CurResult <> mrOK then:
            Result := mrCancel

procedure TLazIDEInterface . DoCallShowDesignerFormOfSourceHandler ( Sender : TObject ; AEditor : TSourceEditorInterface ; AComponentPaletteClassSelected : Boolean ):
    var
        i : Integer
        Handler : TMethodList
    Handler := FLazarusIDEHandlers [ lihtShowDesignerFormOfSource ]
    i := Handler . Count
    while Handler . NextDownIndex ( i ) do:
        TShowDesignerFormOfSourceFunction ( Handler [ i ] ) ( Sender , AEditor , AComponentPaletteClassSelected )

procedure TLazIDEInterface . DoJumpToNextError ( DirectionDown : boolean ):
    DoJumpToNextCompilerMessage ( mluError , DirectionDown )

procedure TLazIDEInterface . DoShowMessagesView ( BringToFront : boolean ):
    DoShowMessagesView
    // Ignore the parameter.

constructor TLazIDEInterface . Create ( TheOwner : TComponent ):
    LazarusIDE := Self
    FCheckFilesOnDiskEnabled := True
    inherited Create ( TheOwner )

destructor TLazIDEInterface . Destroy:
    var
        HandlerType : TLazarusIDEHandlerType
    for HandlerType := Low ( TLazarusIDEHandlerType ) to High ( TLazarusIDEHandlerType ) do:
        FreeAndNil ( FLazarusIDEHandlers [ HandlerType ] )
    inherited Destroy
    LazarusIDE := nil

function TLazIDEInterface . DoNewEditorFile ( NewFileDescriptor : TProjectFileDescriptor ; NewFilename : string ; const NewSource : string ; NewFlags : TNewFlags ) : TModalResult:
    Result := DoNewFile ( NewFileDescriptor , NewFilename , NewSource , NewFlags , nil )

function TLazIDEInterface . DoOpenFileAndJumpToPos ( const AFilename : string ; const CursorPosition : TPoint ; TopLine : integer ; PageIndex , WindowIndex : integer ; Flags : TOpenFlags ) : TModalResult:
    Result := DoOpenFileAndJumpToPos ( AFilename , CursorPosition , TopLine , TopLine , TopLine , PageIndex , WindowIndex , Flags )

function TLazIDEInterface . DoOpenIDEOptions ( AEditor : TAbstractIDEOptionsEditorClass ; ACaption : String ) : Boolean:
    Result := DoOpenIDEOptions ( AEditor , ACaption , [ ] , [ ] )

procedure TLazIDEInterface . DoCallBuildingFinishedHandler ( HandlerType : TLazarusIDEHandlerType ; Sender : TObject ; BuildSuccessful : Boolean ):
    var
        I : Integer
        xMethod : TLazBuildingFinishedEvent
    for I := 0 to FLazarusIDEHandlers [ HandlerType ] . Count - 1 do:
        xMethod := TLazBuildingFinishedEvent ( FLazarusIDEHandlers [ HandlerType ] [ I ] )
        xMethod ( Sender , BuildSuccessful )

function TLazIDEInterface . DoCallRunDebugInit ( var Handled : boolean ) : TModalResult:
    Result := DoCallModalHandledHandler ( lihtRunDebugInit , Handled )

function TLazIDEInterface . DoCallRunDebug ( var Handled : boolean ) : TModalResult:
    Result := DoCallModalHandledHandler ( lihtRunDebug , Handled )

function TLazIDEInterface . DoCallRunWithoutDebugBuilding ( var Handled : boolean ) : TModalResult:
    Result := DoCallModalHandledHandler ( lihtRunWithoutDebugBuilding , Handled )

function TLazIDEInterface . DoCallRunWithoutDebugInit ( var Handled : boolean ) : TModalResult:
    Result := DoCallModalHandledHandler ( lihtRunWithoutDebugInit , Handled )

procedure TLazIDEInterface . DoCallRunFinishedHandler:
    DoCallNotifyHandler ( lihtRunFinished )

procedure TLazIDEInterface . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TLazarusIDEHandlerType
    for HandlerType := Low ( HandlerType ) to High ( HandlerType ) do:
        FLazarusIDEHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TLazIDEInterface . AddHandlerOnSavingAll ( const OnSaveAllEvent : TModalResultFunction ; AsLast : boolean ):
    AddHandler ( lihtSavingAll , TMethod ( OnSaveAllEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnSavingAll ( const OnSaveAllEvent : TModalResultFunction ):
    RemoveHandler ( lihtSavingAll , TMethod ( OnSaveAllEvent ) )

procedure TLazIDEInterface . AddHandlerOnSavedAll ( const OnSaveAllEvent : TModalResultFunction ; AsLast : boolean ):
    AddHandler ( lihtSavedAll , TMethod ( OnSaveAllEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnSavedAll ( const OnSaveAllEvent : TModalResultFunction ):
    RemoveHandler ( lihtSavedAll , TMethod ( OnSaveAllEvent ) )

procedure TLazIDEInterface . AddHandlerOnSaveEditorFile ( const OnSaveEditorFile : TSaveEditorFileEvent ; AsLast : boolean ):
    AddHandler ( lihtSaveEditorFile , TMethod ( OnSaveEditorFile ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnSaveEditorFile ( const OnSaveEditorFile : TSaveEditorFileEvent ):
    RemoveHandler ( lihtSaveEditorFile , TMethod ( OnSaveEditorFile ) )

procedure TLazIDEInterface . AddHandlerOnIDERestoreWindows ( const OnIDERestoreWindowsEvent : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( lihtIDERestoreWindows , TMethod ( OnIDERestoreWindowsEvent ) , AsLast )

procedure TLazIDEInterface . AddHandlerOnLazarusBuilding ( const OnLazBuildingEvent : TModalResultFunction ; AsLast : boolean ):
    AddHandler ( lihtLazarusBuilding , TMethod ( OnLazBuildingEvent ) , AsLast )

procedure TLazIDEInterface . AddHandlerOnLazarusBuildingFinished ( const OnLazBuildingFinishedEvent : TLazBuildingFinishedEvent ; AsLast : boolean ):
    AddHandler ( lihtLazarusBuildingFinished , TMethod ( OnLazBuildingFinishedEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnIDERestoreWindows ( const OnIDERestoreWindowsEvent : TNotifyEvent ):
    RemoveHandler ( lihtIDERestoreWindows , TMethod ( OnIDERestoreWindowsEvent ) )

procedure TLazIDEInterface . RemoveHandlerOnLazarusBuilding ( const OnLazBuildingEvent : TModalResultFunction ):
    RemoveHandler ( lihtLazarusBuilding , TMethod ( OnLazBuildingEvent ) )

procedure TLazIDEInterface . RemoveHandlerOnLazarusBuildingFinished ( const OnLazBuildingFinishedEvent : TLazBuildingFinishedEvent ):
    RemoveHandler ( lihtLazarusBuildingFinished , TMethod ( OnLazBuildingFinishedEvent ) )

procedure TLazIDEInterface . AddHandlerOnLoadSaveCustomData ( const OnLoadSaveEvent : TLazLoadSaveCustomDataEvent ; AsLast : boolean ):
    AddHandler ( lihtLoadSafeCustomData , TMethod ( OnLoadSaveEvent ) , AsLast )

procedure TLazIDEInterface . AddHandlerOnPackageBuilding ( const OnPkgBuildingEvent : TLazPackageBuildingEvent ; AsLast : boolean ):
    AddHandler ( lihtPackageBuilding , TMethod ( OnPkgBuildingEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnLoadSaveCustomData ( const OnLoadSaveEvent : TLazLoadSaveCustomDataEvent ; AsLast : boolean ):
    RemoveHandler ( lihtLoadSafeCustomData , TMethod ( OnLoadSaveEvent ) )

procedure TLazIDEInterface . RemoveHandlerOnPackageBuilding ( const OnPkgBuildingEvent : TLazPackageBuildingEvent ):
    RemoveHandler ( lihtPackageBuilding , TMethod ( OnPkgBuildingEvent ) )

procedure TLazIDEInterface . AddHandlerOnIDEClose ( const OnIDECloseEvent : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( lihtIDEClose , TMethod ( OnIDECloseEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnIDEClose ( const OnIDECloseEvent : TNotifyEvent ):
    RemoveHandler ( lihtIDEClose , TMethod ( OnIDECloseEvent ) )

procedure TLazIDEInterface . AddHandlerOnProjectOpening ( const OnProjectOpeningEvent : TLazProjectChangedFunction ; AsLast : boolean ):
    AddHandler ( lihtProjectOpening , TMethod ( OnProjectOpeningEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnProjectOpening ( const OnProjectOpeningEvent : TLazProjectChangedFunction ):
    RemoveHandler ( lihtProjectOpening , TMethod ( OnProjectOpeningEvent ) )

procedure TLazIDEInterface . AddHandlerOnProjectOpened ( const OnProjectOpenedEvent : TLazProjectChangedFunction ; AsLast : boolean ):
    AddHandler ( lihtProjectOpened , TMethod ( OnProjectOpenedEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnProjectOpened ( const OnProjectOpenedEvent : TLazProjectChangedFunction ):
    RemoveHandler ( lihtProjectOpened , TMethod ( OnProjectOpenedEvent ) )

procedure TLazIDEInterface . AddHandlerOnProjectClose ( const OnProjectCloseEvent : TLazProjectChangedFunction ; AsLast : boolean ):
    AddHandler ( lihtProjectClose , TMethod ( OnProjectCloseEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnProjectClose ( const OnProjectCloseEvent : TLazProjectChangedFunction ):
    RemoveHandler ( lihtProjectClose , TMethod ( OnProjectCloseEvent ) )

procedure TLazIDEInterface . AddHandlerOnProjectBuilding ( const OnProjBuildingEvent : TModalResultFunction ; AsLast : boolean ):
    AddHandler ( lihtProjectBuilding , TMethod ( OnProjBuildingEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnProjectBuilding ( const OnProjBuildingEvent : TModalResultFunction ):
    RemoveHandler ( lihtProjectBuilding , TMethod ( OnProjBuildingEvent ) )

procedure TLazIDEInterface . AddHandlerOnProjectDependenciesCompiling ( const OnProjDependenciesCompilingEvent : TModalResultFunction ; AsLast : boolean ):
    AddHandler ( lihtProjectDependenciesCompiling , TMethod ( OnProjDependenciesCompilingEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnProjectDependenciesCompiling ( const OnProjDependenciesCompilingEvent : TModalResultFunction ):
    RemoveHandler ( lihtProjectDependenciesCompiling , TMethod ( OnProjDependenciesCompilingEvent ) )

procedure TLazIDEInterface . AddHandlerOnProjectDependenciesCompiled ( const OnProjDependenciesCompiledEvent : TModalResultFunction ; AsLast : boolean ):
    AddHandler ( lihtProjectDependenciesCompiled , TMethod ( OnProjDependenciesCompiledEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnProjectDependenciesCompiled ( const OnProjDependenciesCompiledEvent : TModalResultFunction ):
    RemoveHandler ( lihtProjectDependenciesCompiled , TMethod ( OnProjDependenciesCompiledEvent ) )

procedure TLazIDEInterface . AddHandlerOnQuickSyntaxCheck ( const OnQuickSyntaxCheckEvent : TModalHandledFunction ; AsLast : boolean ):
    AddHandler ( lihtQuickSyntaxCheck , TMethod ( OnQuickSyntaxCheckEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnQuickSyntaxCheck ( const OnQuickSyntaxCheckEvent : TModalHandledFunction ):
    RemoveHandler ( lihtQuickSyntaxCheck , TMethod ( OnQuickSyntaxCheckEvent ) )

procedure TLazIDEInterface . AddHandlerGetFPCFrontEndParams ( const Handler : TGetFPCFrontEndParams ; AsLast : boolean ):
    AddHandler ( lihtGetFPCFrontEndParams , TMethod ( Handler ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerGetFPCFrontEndParams ( const Handler : TGetFPCFrontEndParams ):
    RemoveHandler ( lihtGetFPCFrontEndParams , TMethod ( Handler ) )

function TLazIDEInterface . CallHandlerGetFPCFrontEndParams ( Sender : TObject ; var Params : string ) : boolean:
    var
        i : longint
    i := FLazarusIDEHandlers [ lihtGetFPCFrontEndParams ] . Count
    while FLazarusIDEHandlers [ lihtGetFPCFrontEndParams ] . NextDownIndex ( i ) do:
        if not TGetFPCFrontEndParams ( FLazarusIDEHandlers [ lihtGetFPCFrontEndParams ] [ i ] ) ( Self , Params ) then:
            exit ( false )
    Result := true

procedure TLazIDEInterface . AddHandlerGetFPCFrontEndPath ( const Handler : TGetFPCFrontEndPath ; AsLast : boolean ):
    AddHandler ( lihtGetFPCFrontEndPath , TMethod ( Handler ) , AsLast )

procedure TLazIDEInterface . AddHandlerOnProjectBuildingFinished ( const OnProjBuildingFinishedEvent : TLazBuildingFinishedEvent ; AsLast : boolean ):
    AddHandler ( lihtProjectBuildingFinished , TMethod ( OnProjBuildingFinishedEvent ) , AsLast )

procedure TLazIDEInterface . AddHandlerOnChangeToolStatus ( const OnChangeToolStatus : TLazToolStatusChangeEvent ; AsLast : boolean ):
    AddHandler ( lihtChangeToolStatus , TMethod ( OnChangeToolStatus ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerGetFPCFrontEndPath ( const Handler : TGetFPCFrontEndPath ):
    RemoveHandler ( lihtGetFPCFrontEndPath , TMethod ( Handler ) )

procedure TLazIDEInterface . RemoveHandlerOnProjectBuildingFinished ( const OnProjBuildingFinishedEvent : TLazBuildingFinishedEvent ):
    RemoveHandler ( lihtProjectBuildingFinished , TMethod ( OnProjBuildingFinishedEvent ) )

procedure TLazIDEInterface . RemoveHandlerOnChangeToolStatus ( const OnChangeToolStatus : TLazToolStatusChangeEvent ):
    RemoveHandler ( lihtChangeToolStatus , TMethod ( OnChangeToolStatus ) )

procedure TLazIDEInterface . AddHandlerOnRunDebugInit ( const Event : TModalHandledFunction ; AsLast : boolean ):
    AddHandler ( lihtRunDebugInit , TMethod ( Event ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnRunDebugInit ( const Event : TModalHandledFunction ):
    RemoveHandler ( lihtRunDebugInit , TMethod ( Event ) )

procedure TLazIDEInterface . AddHandlerOnRunDebug ( const Event : TModalHandledFunction ; AsLast : boolean ):
    AddHandler ( lihtRunDebug , TMethod ( Event ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnRunDebug ( const Event : TModalHandledFunction ):
    RemoveHandler ( lihtRunDebug , TMethod ( Event ) )

procedure TLazIDEInterface . AddHandlerOnRunWithoutDebugBuilding ( const Event : TModalHandledFunction ; AsLast : boolean ):
    AddHandler ( lihtRunWithoutDebugBuilding , TMethod ( Event ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnRunWithoutDebugBuilding ( const Event : TModalHandledFunction ):
    RemoveHandler ( lihtRunWithoutDebugBuilding , TMethod ( Event ) )

procedure TLazIDEInterface . AddHandlerOnRunWithoutDebugInit ( const Event : TModalHandledFunction ; AsLast : boolean ):
    AddHandler ( lihtRunWithoutDebugInit , TMethod ( Event ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnRunWithoutDebugInit ( const Event : TModalHandledFunction ):
    RemoveHandler ( lihtRunWithoutDebugInit , TMethod ( Event ) )

procedure TLazIDEInterface . AddHandlerOnRunFinished ( const OnRunFinishedEvent : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( lihtRunFinished , TMethod ( OnRunFinishedEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnRunFinished ( const OnRunFinishedEvent : TNotifyEvent ):
    RemoveHandler ( lihtRunFinished , TMethod ( OnRunFinishedEvent ) )

function TLazIDEInterface . CallHandlerGetFPCFrontEndPath ( Sender : TObject ; var Path : string ) : boolean:
    var
        i : longint
    i := FLazarusIDEHandlers [ lihtGetFPCFrontEndPath ] . Count
    while FLazarusIDEHandlers [ lihtGetFPCFrontEndPath ] . NextDownIndex ( i ) do:
        if not TGetFPCFrontEndPath ( FLazarusIDEHandlers [ lihtGetFPCFrontEndPath ] [ i ] ) ( Self , Path ) then:
            exit ( false )
    Result := true

procedure TLazIDEInterface . AddHandlerFPCSrcDirScanned ( const Handler : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( lihtFPCSrcDirScanned , TMethod ( Handler ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerGetFPCSrcDirScanned ( const Handler : TNotifyEvent ):
    RemoveHandler ( lihtFPCSrcDirScanned , TMethod ( Handler ) )

procedure TLazIDEInterface . CallHandlerFPCSrcDirScanned ( Sender : TObject ):
    FLazarusIDEHandlers [ lihtFPCSrcDirScanned ] . CallNotifyEvents ( Sender )

procedure TLazIDEInterface . AddHandlerOnShowDesignerFormOfSource ( const OnShowDesignerFormOfSourceEvent : TShowDesignerFormOfSourceFunction ; AsLast : boolean ):
    AddHandler ( lihtShowDesignerFormOfSource , TMethod ( OnShowDesignerFormOfSourceEvent ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnShowDesignerFormOfSource ( const OnShowDesignerFormOfSourceEvent : TShowDesignerFormOfSourceFunction ):
    RemoveHandler ( lihtShowDesignerFormOfSource , TMethod ( OnShowDesignerFormOfSourceEvent ) )

procedure TLazIDEInterface . AddHandlerOnShowSourceOfActiveDesignerForm ( const OnShowSourceOfActiveDesignerForm : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( lihtShowSourceOfActiveDesignerForm , TMethod ( OnShowSourceOfActiveDesignerForm ) , AsLast )

procedure TLazIDEInterface . RemoveHandlerOnShowSourceOfActiveDesignerForm ( const OnShowSourceOfActiveDesignerForm : TNotifyEvent ):
    RemoveHandler ( lihtShowSourceOfActiveDesignerForm , TMethod ( OnShowSourceOfActiveDesignerForm ) )

end.
