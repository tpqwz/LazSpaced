{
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
    TPackageEditorForm is the form of a package editor.
}
unit PackageEditor

{$mode objfpc}
{$H+}

{off $DEFINE VerbosePkgEditDrag}

interface

// RTL, FCL
// LCL
// LazControls
// Codetools
// LazUtils
// BuildIntf
// IDEIntf
// IDEUtils
// IdeConfig
// IdePackager
// IDE
uses Classes , SysUtils , Math , Contnrs , Forms , Controls , StdCtrls , ComCtrls , Buttons , Graphics , Menus , Dialogs , ExtCtrls , ImgList , LCLType , LCLIntf , TreeFilterEdit , CodeToolManager , CodeCache , DirectoryCacher , FileProcs , FileUtil , LazFileUtils , LazFileCache , AvgLvlTree , LazLoggerBase , LazTracer , ProjectIntf , PackageDependencyIntf , PackageIntf , PackageLinkIntf , IDEOptionsIntf , NewItemIntf , ComponentReg , IDEImagesIntf , MenuIntf , LazIDEIntf , FormEditingIntf , IdeIntfStrConsts , IDEWindowIntf , IDEDialogs , IDEOptEditorIntf , SrcEditorIntf , InputHistory , EnvironmentOpts , SearchPathProcs , ParsedCompilerOpts , CompilerOptions , DialogProcs , PackageSystem , PackageDefs , EditablePackage , MainBase , LazarusIDEStrConsts , IDEDefs , EnvGuiOptions , AddToPackageDlg , AddPkgDependencyDlg , ComponentPalette , AddFPMakeDependencyDlg , ProjPackChecks , PkgVirtualUnitEditor , CleanPkgDeps , MissingPkgFilesDlg , ProjPackFilePropGui , ProjPackEditing , BasePkgManager

const
    PackageEditorMenuRootName = 'PackageEditor'
    PackageEditorMenuFilesRootName = 'PackageEditorFiles'
    PackageEditorWindowPrefix = 'PackageEditor_'
var
    // General actions for the Files and Required packages root nodes.
    // Duplicates actions found under the "Add" button.
    PkgEditMenuAddDiskFile : TIDEMenuCommand
    PkgEditMenuAddNewDiskFiles : TIDEMenuCommand
    PkgEditMenuAddNewFile : TIDEMenuCommand
    PkgEditMenuAddNewComp : TIDEMenuCommand
    PkgEditMenuAddNewReqr : TIDEMenuCommand
    PkgEditMenuAddNewFPMakeReqr : TIDEMenuCommand

    // selected files
    PkgEditMenuOpenFile : TIDEMenuCommand
    PkgEditMenuRemoveFile : TIDEMenuCommand
    PkgEditMenuReAddFile : TIDEMenuCommand
    PkgEditMenuCopyMoveToDirectory : TIDEMenuCommand
    PkgEditMenuEditVirtualUnit : TIDEMenuCommand
    PkgEditMenuSectionFileType : TIDEMenuSection

    // directories
    PkgEditMenuExpandDirectory : TIDEMenuCommand
    PkgEditMenuCollapseDirectory : TIDEMenuCommand
    PkgEditMenuUseAllUnitsInDirectory : TIDEMenuCommand
    PkgEditMenuUseNoUnitsInDirectory : TIDEMenuCommand
    PkgEditMenuOpenFolder : TIDEMenuCommand

    // dependencies
    PkgEditMenuRemoveDependency : TIDEMenuCommand
    PkgEditMenuReAddDependency : TIDEMenuCommand
    PkgEditMenuDepStoreFileNameDefault : TIDEMenuCommand
    PkgEditMenuDepStoreFileNamePreferred : TIDEMenuCommand
    PkgEditMenuDepClearStoredFileName : TIDEMenuCommand
    PkgEditMenuCleanDependencies : TIDEMenuCommand

    // all files
    PkgEditMenuFindInFiles : TIDEMenuCommand
    PkgEditMenuSortFiles : TIDEMenuCommand
    PkgEditMenuFixFilesCase : TIDEMenuCommand
    PkgEditMenuShowMissingFiles : TIDEMenuCommand

    // package
    PkgEditMenuSave : TIDEMenuCommand
    PkgEditMenuSaveAs : TIDEMenuCommand
    PkgEditMenuRevert : TIDEMenuCommand
    PkgEditMenuPublish : TIDEMenuCommand

    // compile
    PkgEditMenuCompile : TIDEMenuCommand
    PkgEditMenuRecompileClean : TIDEMenuCommand
    PkgEditMenuRecompileAllRequired : TIDEMenuCommand
    PkgEditMenuCreateMakefile : TIDEMenuCommand
    PkgEditMenuCreateFpmakeFile : TIDEMenuCommand
    PkgEditMenuViewPackageSource : TIDEMenuCommand

type
    TOnPkgEvent = function ( Sender : TObject ; APackage : TLazPackage ) : TModalResult of object
    TOnAddPkgToProject = function ( Sender : TObject ; APackage : TLazPackage ; OnlyTestIfPossible : boolean ) : TModalResult of object
    TOnCompilePackage = function ( Sender : TObject ; APackage : TLazPackage ; CompileClean , CompileRequired : boolean ) : TModalResult of object
    TOnCreateNewPkgFile = function ( Sender : TObject ; Params : TAddToPkgResult ) : TModalResult of object
    TOnDeleteAmbiguousFiles = function ( Sender : TObject ; APackage : TLazPackage ; const Filename : string ) : TModalResult of object
    TOnFreePkgEditor = procedure ( APackage : TEditablePackage ) of object
    TOnOpenFile = function ( Sender : TObject ; const Filename : string ) : TModalResult of object
    TOnOpenPkgFile = function ( Sender : TObject ; PkgFile : TPkgFile ) : TModalResult of object
    TOnOpenPackage = function ( Sender : TObject ; APackage : TEditablePackage ) : TModalResult of object
    TOnSavePackage = function ( Sender : TObject ; APackage : TEditablePackage ; SaveAs : boolean ) : TModalResult of object

    TIDEPackageOptsDlgAction = ( iodaRead , iodaWrite , iodaRestore )

    { TPETVSelectedView }

    TPETVSelectedView = record:
        NeedEndUpdate : boolean
        OldScrollLeft : integer
        OldScrollTop : integer
        OldNodePath : string

        RestoreFilter : boolean
        OldFilter : string

    { TPackageEditorForm }

    TPackageEditorForm = class ( TBasePackageEditor , IFilesEditorInterface ):
        MenuItem1 : TMenuItem
        mnuAddNewDiskFiles : TMenuItem
        mnuAddFPMakeReq : TMenuItem
        mnuAddDiskFile : TMenuItem
        mnuAddNewFile : TMenuItem
        mnuAddNewComp : TMenuItem
        mnuAddNewReqr : TMenuItem
        MoveDownBtn : TSpeedButton
        MoveUpBtn : TSpeedButton
        DirectoryHierarchyButton : TSpeedButton
        OpenButton : TSpeedButton
        FilterEdit : TTreeFilterEdit
        FilterPanel : TPanel
        AddPopupMenu : TPopupMenu
        SortAlphabeticallyButton : TSpeedButton
        ShowPropsPanelButton : TSpeedButton
        Splitter1 : TSplitter
        // toolbar
        ToolBar : TToolBar
        // toolbuttons
        SaveBitBtn : TToolButton
        CompileBitBtn : TToolButton
        UseBitBtn : TToolButton
        AddBitBtn : TToolButton
        RemoveBitBtn : TToolButton
        OptionsBitBtn : TToolButton
        MoreBitBtn : TToolButton
        HelpBitBtn : TToolButton
        // items
        ItemsTreeView : TTreeView
        // properties
        PropsGroupBox : TGroupBox
        PropsPageControl : TPageControl
        CommonOptionsTabSheet : TTabSheet
        // statusbar
        StatusBar : TStatusBar
        // hidden components
        UsePopupMenu : TPopupMenu
        ItemsPopupMenu : TPopupMenu
        MorePopupMenu : TPopupMenu
        procedure ChangeFileTypeMenuItemClick ( Sender : TObject )
        procedure CleanDependenciesMenuItemClick ( Sender : TObject )
        procedure ClearDependencyFilenameMenuItemClick ( Sender : TObject )
        procedure CollapseDirectoryMenuItemClick ( Sender : TObject )
        procedure CompileAllCleanClick ( Sender : TObject )
        procedure CompileBitBtnClick ( Sender : TObject )
        procedure CompileCleanClick ( Sender : TObject )
        procedure CopyMoveToDirMenuItemClick ( Sender : TObject )
        procedure CreateMakefileClick ( Sender : TObject )
        procedure CreateFpmakeFileClick ( Sender : TObject )
        procedure DirectoryHierarchyButtonClick ( Sender : TObject )
        procedure EditVirtualUnitMenuItemClick ( Sender : TObject )
        procedure ExpandDirectoryMenuItemClick ( Sender : TObject )
        procedure FilterEditAfterFilter ( Sender : TObject )
        procedure FilterEditKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure FindInFilesMenuItemClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormDropFiles ( Sender : TObject ; const FileNames : array of String )
        procedure FormResize ( Sender : TObject )
        procedure ItemsPopupMenuPopup ( Sender : TObject )
        procedure ItemsTreeViewAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; {%H-} State : TCustomDrawState ; Stage : TCustomDrawStage ; var {%H-} PaintImages , {%H-} DefaultDraw : Boolean )
        procedure ItemsTreeViewDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure ItemsTreeViewDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure ItemsTreeViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure mnuAddDiskFileClick ( Sender : TObject )
        procedure mnuAddFPMakeReqClick ( Sender : TObject )
        procedure mnuAddNewDiskFilesClick ( Sender : TObject )
        procedure mnuAddNewCompClick ( Sender : TObject )
        procedure mnuAddNewReqrClick ( Sender : TObject )
        procedure mnuAddNewFileClick ( Sender : TObject )
        procedure MorePopupMenuPopup ( Sender : TObject )
        procedure ItemsTreeViewDblClick ( Sender : TObject )
        procedure ItemsTreeViewSelectionChanged ( Sender : TObject )
        procedure FixFilesCaseMenuItemClick ( Sender : TObject )
        procedure InstallClick ( Sender : TObject )
        procedure MoveDownBtnClick ( Sender : TObject )
        procedure MoveUpBtnClick ( Sender : TObject )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure OpenButtonClick ( Sender : TObject )
        procedure OpenFolderMenuItemClick ( Sender : TObject )
        procedure OptionsBitBtnClick ( Sender : TObject )
        procedure PackageEditorFormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure PackageEditorFormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure PublishClick ( Sender : TObject )
        procedure ReAddMenuItemClick ( Sender : TObject )
        procedure RemoveBitBtnClick ( Sender : TObject )
        procedure RevertClick ( Sender : TObject )
        procedure SaveAsClick ( Sender : TObject )
        procedure SaveBitBtnClick ( Sender : TObject )
        procedure SetDepDefaultFilenameMenuItemClick ( Sender : TObject )
        procedure SetDepPreferredFilenameMenuItemClick ( Sender : TObject )
        procedure ShowMissingFilesMenuItemClick ( Sender : TObject )
        procedure ShowPropsPanelButtonClick ( Sender : TObject )
        procedure SortAlphabeticallyButtonClick ( Sender : TObject )
        procedure SortFilesMenuItemClick ( Sender : TObject )
        procedure UninstallClick ( Sender : TObject )
        procedure UseAllUnitsInDirectoryMenuItemClick ( Sender : TObject )
        procedure UseNoUnitsInDirectoryMenuItemClick ( Sender : TObject )
        procedure UsePopupMenuPopup ( Sender : TObject )
        procedure ViewPkgSourceClick ( Sender : TObject )
        procedure ViewPkgTodosClick ( Sender : TObject )
        private
        FIdleConnected : boolean
        FCompiling : boolean
        FCompileDesignTimePkg : boolean
        FLazPackage : TEditablePackage
        FNextSelectedPart : TPENodeData
        // select this file/dependency on next update
        FFilesNode : TTreeNode
        FRequiredPackagesNode : TTreeNode
        FRemovedFilesNode : TTreeNode
        FRemovedRequiredNode : TTreeNode
        FPlugins : TStringList
        // ComponentClassName, Objects=TPkgComponent
        FPropGui : TProjPackFilePropGui
        FShowDirectoryHierarchy : boolean
        FShowPropertiesPanel : boolean
        FSortAlphabetically : boolean
        FDirSummaryLabel : TLabel
        FOptionsShownOfFile : TPkgFile
        fUpdateLock : integer
        fForcedFlags : TPEFlags
        procedure AddToProjectClick ( Sender : TObject )
        procedure DoAddNewFile ( NewItem : TNewIDEItemTemplate )
        function CreateToolButton ( AName , ACaption , AHint , AImageName : String ; AOnClick : TNotifyEvent ) : TToolButton
        function CreateDivider : TToolButton
        procedure SetDependencyDefaultFilename ( AsPreferred : boolean )
        procedure SetIdleConnected ( AValue : boolean )
        procedure SetShowDirectoryHierarchy ( const AValue : boolean )
        procedure SetShowPropertiesPanel ( AValue : boolean )
        procedure SetSortAlphabetically ( const AValue : boolean )
        procedure SetupComponents
        procedure CreatePackageFileEditors
        function TreeViewGetImageIndex ( {%H-} Str : String ; Data : TObject ; var {%H-} AIsEnabled : Boolean ) : Integer
        procedure StoreItemsTVSelectedNode ( out OldView : TPETVSelectedView ; StoreFilter : boolean )
        procedure RestoreItemsTVSelectedNode ( const OldView : TPETVSelectedView )
        function CanUpdate ( Flag : TPEFlag ; Immediately : boolean ) : boolean
        procedure UpdatePending
        procedure UpdateTitle ( Immediately : boolean = false )
        procedure UpdateFiles ( Immediately : boolean = false )
        procedure UpdateRemovedFiles ( Immediately : boolean = false )
        procedure UpdateRequiredPackages ( Immediately : boolean = false )
        procedure UpdatePEProperties ( Immediately : boolean = false )
        procedure UpdateButtons ( Immediately : boolean = false )
        procedure UpdateStatusBar ( Immediately : boolean = false )
        function GetDependencyToUpdate ( Immediately : boolean ) : TPkgDependencyID
        procedure GetDirectorySummary ( DirNode : TTreeNode ; out FileCount , HasRegisterProcCount , AddToUsesPkgSectionCount : integer )
        procedure ExtendUnitIncPathForNewUnit ( const AnUnitFilename , AnIncludeFile : string ; var IgnoreUnitPaths : TFilenameToStringTree )
        procedure ExtendIncPathForNewIncludeFile ( const AnIncludeFile : string ; var IgnoreIncPaths : TFilenameToStringTree )
        function CanBeAddedToProject : boolean
        procedure PackageListAvailable ( Sender : TObject )
        function PassesFilter ( rec : PIDEOptionsGroupRec ) : Boolean
        procedure TraverseSettings ( AOptions : TAbstractPackageFileIDEOptions ; anAction : TIDEPackageOptsDlgAction )
        procedure FileOptionsToGui
        procedure GuiToFileOptions ( Restore : boolean )
        procedure FileOptionsChange ( Sender : TObject )
        procedure CallRegisterProcCheckBoxChange ( Sender : TObject )
        procedure AddToUsesPkgSectionCheckBoxChange ( Sender : TObject )
        procedure ApplyDependencyButtonClick ( Sender : TObject )
        procedure RegisteredListBoxDrawItem ( {%H-} Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure DisableI18NForLFMCheckBoxChange ( Sender : TObject )
        procedure SelectFileNode ( const AFileName : string )
        procedure AddUserFiles ( Filenames : TStrings )
        protected
        fFlags : TPEFlags
        function GetLazPackage : TEditablePackage; override;
        procedure SetLazPackage ( const AValue : TEditablePackage ); override;
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function CanCloseEditor : TModalResult; override;
        procedure DoCompile ( CompileClean , CompileRequired , WarnIDEPkg : boolean )
        procedure DoFindInFiles
        procedure DoFixFilesCase
        procedure DoShowMissingFiles
        procedure DoMoveCurrentFile ( Offset : integer )
        procedure DoMoveDependency ( Offset : integer )
        procedure DoPublishPackage
        procedure DoEditVirtualUnit
        procedure DoExpandCollapseDirectory ( ExpandIt : Boolean )
        procedure DoUseUnitsInDirectory ( Use : boolean )
        procedure DoRevert
        procedure DoSave ( SaveAs : boolean )
        procedure DoSortFiles
        function ShowNewCompDialog : TModalResult
        function ShowAddDepDialog : TModalResult
        function ShowAddFPMakeDepDialog : TModalResult
        function PkgNameToFormName ( const PkgName : string ) : string
        function GetSingleSelectedDependency : TPkgDependency
        function GetSingleSelectedFile : TPkgFile
        public
        // IFilesEditorInterface
        function FilesEditTreeView : TTreeView
        function FilesEditForm : TCustomForm
        function FilesOwner : TObject
        // = Lazpackage
        function FilesOwnerName : string
        function TVNodeFiles : TTreeNode
        function TVNodeRequiredPackages : TTreeNode
        function FilesBaseDirectory : string
        function FilesOwnerReadOnly : boolean
        function FirstRequiredDependency : TPkgDependency
        function ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean
        function ExtendIncSearchPath ( NewIncPaths : string ) : boolean
        function GetNodeItem ( NodeData : TPENodeData ) : TObject
        function GetNodeDataItem ( TVNode : TTreeNode ; out NodeData : TPENodeData ; out Item : TObject ) : boolean
        function GetNodeFilename ( Node : TTreeNode ) : string
        function IsDirectoryNode ( Node : TTreeNode ) : boolean
        procedure BeginUpdate
        procedure EndUpdate
        procedure UpdateAll ( Immediately : boolean = false ); override;
        public
        //property LazPackage: TLazPackage read FLazPackage write SetLazPackage;
        property SortAlphabetically : boolean read FSortAlphabetically write SetSortAlphabetically
        property ShowDirectoryHierarchy : boolean read FShowDirectoryHierarchy write SetShowDirectoryHierarchy
        property ShowPropertiesPanel : boolean read FShowPropertiesPanel write SetShowPropertiesPanel
        property FilesNode : TTreeNode read FFilesNode
        property RequiredPackagesNode : TTreeNode read FRequiredPackagesNode

    { TPackageEditors }

    TPackageEditors = class:
        private
        FItems : TFPList
        // list of TPackageEditorForm
        FOnAddToProject : TOnAddPkgToProject
        FOnAfterWritePackage : TIDEOptionsWriteEvent
        FOnBeforeReadPackage : TNotifyEvent
        FOnCompilePackage : TOnCompilePackage
        FOnCopyMoveFiles : TNotifyEvent
        FOnCreateNewFile : TOnCreateNewPkgFile
        FOnCreateMakefile : TOnPkgEvent
        FOnCreateFpmakeFile : TOnPkgEvent
        FOnDeleteAmbiguousFiles : TOnDeleteAmbiguousFiles
        FOnDragDropTreeView : TDragDropEvent
        FOnDragOverTreeView : TOnDragOverTreeView
        FOnShowFindInFiles : TOnPkgEvent
        FOnFreeEditor : TOnFreePkgEditor
        FOnGetIDEFileInfo : TGetIDEFileStateEvent
        FOnInstallPackage : TOnPkgEvent
        FOnOpenFile : TOnOpenFile
        FOnOpenPackage : TOnOpenPackage
        FOnOpenPkgFile : TOnOpenPkgFile
        FOnPublishPackage : TOnPkgEvent
        FOnRevertPackage : TOnPkgEvent
        FOnSavePackage : TOnSavePackage
        FOnUninstallPackage : TOnPkgEvent
        FOnViewPackageSource : TOnPkgEvent
        FOnViewPackageToDos : TOnPkgEvent
        function GetEditors ( Index : integer ) : TPackageEditorForm
        public
        constructor Create
        destructor Destroy; override;
        function Count : integer
        procedure Clear
        procedure Remove ( Editor : TPackageEditorForm )
        function IndexOfPackage ( Pkg : TLazPackage ) : integer
        function IndexOfPackage ( const PkgName : string ) : integer
        function FindEditor ( Pkg : TLazPackage ) : TPackageEditorForm; overload;
        function FindEditor ( const PkgName : string ) : TPackageEditorForm; overload;
        function CreateEditor ( Pkg : TLazPackage ; DoDisableAutoSizing : boolean ) : TPackageEditorForm
        function OpenEditor ( Pkg : TLazPackage ; BringToFront : boolean ) : TPackageEditorForm
        function OpenFile ( Sender : TObject ; const Filename : string ) : TModalResult
        function OpenPkgFile ( Sender : TObject ; PkgFile : TPkgFile ) : TModalResult
        function OpenDependency ( Sender : TObject ; Dependency : TPkgDependency ) : TModalResult
        procedure DoFreeEditor ( Pkg : TEditablePackage )
        function CreateNewFile ( Sender : TObject ; Params : TAddToPkgResult ) : TModalResult
        function SavePackage ( APackage : TLazPackage ; SaveAs : boolean ) : TModalResult
        function RevertPackage ( APackage : TLazPackage ) : TModalResult
        function PublishPackage ( APackage : TLazPackage ) : TModalResult
        function CompilePackage ( APackage : TLazPackage ; CompileClean , CompileRequired : boolean ) : TModalResult
        procedure UpdateAllEditors ( Immediately : boolean )
        function ShouldNotBeInstalled ( APackage : TLazPackage ) : boolean
        // possible, but probably a bad idea
        function InstallPackage ( APackage : TLazPackage ) : TModalResult
        function UninstallPackage ( APackage : TLazPackage ) : TModalResult
        function ViewPkgSource ( APackage : TLazPackage ) : TModalResult
        function ViewPkgToDos ( APackage : TLazPackage ) : TModalResult
        function FindInFiles ( APackage : TLazPackage ) : TModalResult
        function DeleteAmbiguousFiles ( APackage : TLazPackage ; const Filename : string ) : TModalResult
        function AddToProject ( APackage : TLazPackage ; OnlyTestIfPossible : boolean ) : TModalResult
        function CreateMakefile ( APackage : TLazPackage ) : TModalResult
        function CreateFpmakeFile ( APackage : TLazPackage ) : TModalResult
        function TreeViewToPkgEditor ( TV : TTreeView ) : TPackageEditorForm
        procedure ActiveEditorChanged ( Sender : TObject )
        public
        property Editors [ Index : integer ] : TPackageEditorForm read GetEditors
        property OnAddToProject : TOnAddPkgToProject read FOnAddToProject write FOnAddToProject
        property OnAfterWritePackage : TIDEOptionsWriteEvent read FOnAfterWritePackage write FOnAfterWritePackage
        property OnBeforeReadPackage : TNotifyEvent read FOnBeforeReadPackage write FOnBeforeReadPackage
        property OnCompilePackage : TOnCompilePackage read FOnCompilePackage write FOnCompilePackage
        property OnCopyMoveFiles : TNotifyEvent read FOnCopyMoveFiles write FOnCopyMoveFiles
        property OnCreateFpmakeFile : TOnPkgEvent read FOnCreateFpmakeFile write FOnCreateFpmakeFile
        property OnCreateMakeFile : TOnPkgEvent read FOnCreateMakefile write FOnCreateMakefile
        property OnCreateNewFile : TOnCreateNewPkgFile read FOnCreateNewFile write FOnCreateNewFile
        property OnDeleteAmbiguousFiles : TOnDeleteAmbiguousFiles read FOnDeleteAmbiguousFiles write FOnDeleteAmbiguousFiles
        property OnDragDropTreeView : TDragDropEvent read FOnDragDropTreeView write FOnDragDropTreeView
        property OnDragOverTreeView : TOnDragOverTreeView read FOnDragOverTreeView write FOnDragOverTreeView
        property OnShowFindInFiles : TOnPkgEvent read FOnShowFindInFiles write FOnShowFindInFiles
        property OnFreeEditor : TOnFreePkgEditor read FOnFreeEditor write FOnFreeEditor
        property OnGetIDEFileInfo : TGetIDEFileStateEvent read FOnGetIDEFileInfo write FOnGetIDEFileInfo
        property OnInstallPackage : TOnPkgEvent read FOnInstallPackage write FOnInstallPackage
        property OnOpenFile : TOnOpenFile read FOnOpenFile write FOnOpenFile
        property OnOpenPackage : TOnOpenPackage read FOnOpenPackage write FOnOpenPackage
        property OnOpenPkgFile : TOnOpenPkgFile read FOnOpenPkgFile write FOnOpenPkgFile
        property OnPublishPackage : TOnPkgEvent read FOnPublishPackage write FOnPublishPackage
        property OnRevertPackage : TOnPkgEvent read FOnRevertPackage write FOnRevertPackage
        property OnSavePackage : TOnSavePackage read FOnSavePackage write FOnSavePackage
        property OnUninstallPackage : TOnPkgEvent read FOnUninstallPackage write FOnUninstallPackage
        property OnViewPackageSource : TOnPkgEvent read FOnViewPackageSource write FOnViewPackageSource
        property OnViewPackageToDos : TOnPkgEvent read FOnViewPackageToDos write FOnViewPackageToDos

var
    PackageEditors : TPackageEditors

procedure RegisterStandardPackageEditorMenuItems

implementation

uses NewDialog

{$R *.lfm}

var
    ImageIndexFiles : integer
    ImageIndexRemovedFiles : integer
    ImageIndexUnit : integer
    ImageIndexRegisterUnit : integer
    ImageIndexLFM : integer
    ImageIndexLRS : integer
    ImageIndexInclude : integer
    ImageIndexIssues : integer
    ImageIndexText : integer
    ImageIndexBinary : integer
    ImageIndexDirectory : integer

procedure RegisterStandardPackageEditorMenuItems:
    var
        AParent : TIDEMenuSection
    PackageEditorMenuRoot := RegisterIDEMenuRoot ( PackageEditorMenuRootName )
    PackageEditorMenuFilesRoot := RegisterIDEMenuRoot ( PackageEditorMenuFilesRootName )

    // register the section for operations on selected files
    PkgEditMenuSectionFile := RegisterIDEMenuSection ( PackageEditorMenuFilesRoot , 'File' )
    AParent := PkgEditMenuSectionFile
    PkgEditMenuAddDiskFile := RegisterIDEMenuCommand ( AParent , 'Add disk file' , lisPckEditAddFilesFromFileSystem )
    PkgEditMenuAddNewDiskFiles := RegisterIDEMenuCommand ( AParent , 'Add new disk files' , lisAddNewFilesFromFileSystem )
    PkgEditMenuAddNewFile := RegisterIDEMenuCommand ( AParent , 'New file' , lisA2PNewFile )
    PkgEditMenuAddNewComp := RegisterIDEMenuCommand ( AParent , 'New component' , lisMenuNewComponent )
    PkgEditMenuAddNewReqr := RegisterIDEMenuCommand ( AParent , 'New requirement' , lisProjAddNewRequirement )
    PkgEditMenuAddNewFPMakeReqr := RegisterIDEMenuCommand ( AParent , 'New FPMake requirement' , lisProjAddNewFPMakeRequirement )
    //
    PkgEditMenuOpenFile := RegisterIDEMenuCommand ( AParent , 'Open File' , lisOpen )
    PkgEditMenuRemoveFile := RegisterIDEMenuCommand ( AParent , 'Remove File' , lisPckEditRemoveFile )
    PkgEditMenuReAddFile := RegisterIDEMenuCommand ( AParent , 'ReAdd File' , lisPckEditReAddFile )
    PkgEditMenuCopyMoveToDirectory := RegisterIDEMenuCommand ( AParent , 'Copy/Move File to Directory' , lisCopyMoveFileToDirectory )
    PkgEditMenuEditVirtualUnit := RegisterIDEMenuCommand ( AParent , 'Edit Virtual File' , lisPEEditVirtualUnit )
    PkgEditMenuSectionFileType := RegisterIDESubMenu ( AParent , 'File Type' , lisAF2PFileType )

    // register the section for operations on directories
    PkgEditMenuSectionDirectory := RegisterIDEMenuSection ( PackageEditorMenuFilesRoot , 'Directory' )
    AParent := PkgEditMenuSectionDirectory
    PkgEditMenuExpandDirectory := RegisterIDEMenuCommand ( AParent , 'Expand directory' , lisPEExpandDirectory )
    PkgEditMenuCollapseDirectory := RegisterIDEMenuCommand ( AParent , 'Collapse directory' , lisPECollapseDirectory )
    PkgEditMenuUseAllUnitsInDirectory := RegisterIDEMenuCommand ( AParent , 'Use all units in directory' , lisPEUseAllUnitsInDirectory )
    PkgEditMenuUseNoUnitsInDirectory := RegisterIDEMenuCommand ( AParent , 'Use no units in directory' , lisPEUseNoUnitsInDirectory )
    PkgEditMenuOpenFolder := RegisterIDEMenuCommand ( AParent , 'Open folder' , lisMenuOpenFolder )

    // register the section for operations on dependencies
    PkgEditMenuSectionDependency := RegisterIDEMenuSection ( PackageEditorMenuFilesRoot , 'Dependency' )
    AParent := PkgEditMenuSectionDependency
    PkgEditMenuRemoveDependency := RegisterIDEMenuCommand ( AParent , 'Remove Dependency' , lisPckEditRemoveDependency )
    PkgEditMenuReAddDependency := RegisterIDEMenuCommand ( AParent , 'ReAdd Dependency' , lisPckEditReAddDependency )
    PkgEditMenuDepStoreFileNameDefault := RegisterIDEMenuCommand ( AParent , 'Dependency Store Filename As Default' , lisPckEditStoreFileNameAsDefaultForThisDependency )
    PkgEditMenuDepStoreFileNamePreferred := RegisterIDEMenuCommand ( AParent , 'Dependency Store Filename As Preferred' , lisPckEditStoreFileNameAsPreferredForThisDependency )
    PkgEditMenuDepClearStoredFileName := RegisterIDEMenuCommand ( AParent , 'Dependency Clear Stored Filename' , lisPckEditClearDefaultPreferredFilenameOfDependency )
    PkgEditMenuCleanDependencies := RegisterIDEMenuCommand ( AParent , 'Clean up dependencies' , lisPckEditCleanUpDependencies )

    // register the section for operations on all files
    PkgEditMenuSectionFiles := RegisterIDEMenuSection ( PackageEditorMenuRoot , 'Files' )
    AParent := PkgEditMenuSectionFiles
    PkgEditMenuFindInFiles := RegisterIDEMenuCommand ( AParent , 'Find in files' , srkmecFindInFiles + ' ...' )
    PkgEditMenuSortFiles := RegisterIDEMenuCommand ( AParent , 'Sort Files Permanently' , lisPESortFiles )
    PkgEditMenuFixFilesCase := RegisterIDEMenuCommand ( AParent , 'Fix Files Case' , lisPEFixFilesCase )
    PkgEditMenuShowMissingFiles := RegisterIDEMenuCommand ( AParent , 'Show Missing Files' , lisPEShowMissingFiles )

    // register the section for using the package
    PkgEditMenuSectionUse := RegisterIDEMenuSection ( PackageEditorMenuRoot , 'Use' )

    // register the section for saving the package
    PkgEditMenuSectionSave := RegisterIDEMenuSection ( PackageEditorMenuRoot , 'Save' )
    AParent := PkgEditMenuSectionSave
    PkgEditMenuSave := RegisterIDEMenuCommand ( AParent , 'Save' , lisPckEditSavePackage )
    PkgEditMenuSaveAs := RegisterIDEMenuCommand ( AParent , 'Save As' , lisPESavePackageAs )
    PkgEditMenuRevert := RegisterIDEMenuCommand ( AParent , 'Revert' , lisPERevertPackage )
    PkgEditMenuPublish := RegisterIDEMenuCommand ( AParent , 'Publish' , lisPkgEditPublishPackage )

    // register the section for compiling the package
    PkgEditMenuSectionCompile := RegisterIDEMenuSection ( PackageEditorMenuRoot , 'Compile' )
    AParent := PkgEditMenuSectionCompile
    PkgEditMenuCompile := RegisterIDEMenuCommand ( AParent , 'Compile' , lisCompile )
    PkgEditMenuRecompileClean := RegisterIDEMenuCommand ( AParent , 'Recompile Clean' , lisPckEditRecompileClean )
    PkgEditMenuRecompileAllRequired := RegisterIDEMenuCommand ( AParent , 'Recompile All Required' , lisPckEditRecompileAllRequired )
    PkgEditMenuCreateFpmakeFile := RegisterIDEMenuCommand ( AParent , 'Create fpmake.pp' , lisPckEditCreateFpmakeFile )
    PkgEditMenuCreateMakefile := RegisterIDEMenuCommand ( AParent , 'Create Makefile' , lisPckEditCreateMakefile )

    // register the section for adding to or removing from package
    PkgEditMenuSectionAddRemove := RegisterIDEMenuSection ( PackageEditorMenuRoot , 'AddRemove' )

    // register the section for other things
    PkgEditMenuSectionMisc := RegisterIDEMenuSection ( PackageEditorMenuRoot , 'Misc' )
    AParent := PkgEditMenuSectionMisc
    PkgEditMenuViewPackageSource := RegisterIDEMenuCommand ( AParent , 'View Package Source' , lisPckEditViewPackageSource )

{ TPackageEditorForm }

procedure TPackageEditorForm . PublishClick ( Sender : TObject ):
    DoPublishPackage

procedure TPackageEditorForm . ReAddMenuItemClick ( Sender : TObject ):
    var
        PkgFile : TPkgFile
        AFilename : String
        Dependency : TPkgDependency
        i : Integer
        NodeData : TPENodeData
        Item : TObject
        YesToAll : TYesToAllList
        r : TModalResult
    BeginUpdate
    YesToAll := TYesToAllList . Create
    try:
        for i := ItemsTreeView . SelectionCount - 1 downto 0 do:
            if not GetNodeDataItem ( ItemsTreeView . Selections [ i ] , NodeData , Item ) then:
                continue
            if not NodeData . Removed then:
                continue
            if Item is TPkgFile then:
                // re-add file
                PkgFile := TPkgFile ( Item )
                AFilename := PkgFile . GetFullFilename
                r := TPkgFileCheck . ReAddingFile ( LazPackage , PkgFile . FileType , AFilename , PackageEditors . OnGetIDEFileInfo , YesToAll )
                if r = mrIgnore then:
                    continue
                if r <> mrOk then:
                    exit
                //PkgFile.Filename:=AFilename;
                Assert ( PkgFile . Filename = AFilename , 'TPackageEditorForm.ReAddMenuItemClick: Unexpected Filename.' )
                LazPackage . UnremovePkgFile ( PkgFile )
            else if Item is TPkgDependency then:
                Dependency := TPkgDependency ( Item )
                // Re-add dependency
                fForcedFlags := [ pefNeedUpdateRemovedFiles , pefNeedUpdateRequiredPkgs ]
                r := TPkgFileCheck . AddingDependency ( LazPackage , Dependency , true )
                if r = mrIgnore then:
                    continue
                if r <> mrOk then:
                    exit
                LazPackage . RemoveRemovedDependency ( Dependency )
                PackageGraph . AddDependencyToPackage ( LazPackage , Dependency )
        LazPackage . Modified := True
    finally:
        YesToAll . Free
        EndUpdate

type
    PackageSelType = ( pstFile , pstDir , pstDep , pstFPMake , pstFilesNode , pstReqPackNode , pstRemFile , pstRemDep )
    PackageSelTypes = set of PackageSelType

procedure TPackageEditorForm . ItemsPopupMenuPopup ( Sender : TObject ):
    var
        UserSelection : PackageSelTypes
        SingleSelectedFile : TPkgFile
        SingleSelectedDep : TPkgDependency

    procedure CollectSelected:
        var
            TVNode : TTreeNode
            NodeData : TPENodeData
            Item : TObject
            CurDependency : TPkgDependency
            CurFile : TPkgFile
            i : Integer
        UserSelection := [ ]
        SingleSelectedFile := Nil
        SingleSelectedDep := Nil
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if GetNodeDataItem ( TVNode , NodeData , Item ) then:
                if Item is TPkgFile then:
                    CurFile := TPkgFile ( Item )
                    if ItemsTreeView . SelectionCount = 1 then:
                        SingleSelectedFile := CurFile
                    if NodeData . Removed then:
                        Include ( UserSelection , pstRemFile )
                    else:
                        Include ( UserSelection , pstFile )
                else if Item is TPkgDependency then:
                    CurDependency := TPkgDependency ( Item )
                    {and Assigned(CurDependency.RequiredPackage)}
                    if ( ItemsTreeView . SelectionCount = 1 ) then:
                        SingleSelectedDep := CurDependency
                    if CurDependency . DependencyType = pdtFPMake then:
                        Include ( UserSelection , pstFPMake )
                    if NodeData . Removed then:
                        Include ( UserSelection , pstRemDep )
                    else:
                        Include ( UserSelection , pstDep )
            else if IsDirectoryNode ( TVNode ) then:
                Include ( UserSelection , pstDir )
            else if TVNode = FFilesNode then:
                Include ( UserSelection , pstFilesNode )
            else if TVNode = FRequiredPackagesNode then:
                Include ( UserSelection , pstReqPackNode )

    procedure SetItem ( Item : TIDEMenuCommand ; AnOnClick : TNotifyEvent ; aShow : boolean = true ; AEnable : boolean = true ):
        Item . OnClick := AnOnClick
        Item . Visible := aShow
        Item . Enabled := AEnable

    procedure AddFileTypeMenuItem:
        var
            CurPFT : TPkgFileType
            VirtualFileExists : Boolean
            NewMenuItem : TIDEMenuCommand
        PkgEditMenuSectionFileType . Visible := Assigned ( SingleSelectedFile )
        if not PkgEditMenuSectionFileType . Visible then:
            Exit
        PkgEditMenuSectionFileType . Clear
        VirtualFileExists := ( SingleSelectedFile . FileType = pftVirtualUnit ) and FileExistsCached ( SingleSelectedFile . GetFullFilename )
        for CurPFT := Low ( TPkgFileType ) to High ( TPkgFileType ) do:
            NewMenuItem := RegisterIDEMenuCommand ( PkgEditMenuSectionFileType , 'SetFileType' + IntToStr ( ord ( CurPFT ) ) , GetPkgFileTypeLocalizedName ( CurPFT ) , @ ChangeFileTypeMenuItemClick )
            if CurPFT = SingleSelectedFile . FileType then:
                // menuitem to keep the current type
                NewMenuItem . Enabled := true
                NewMenuItem . Checked := true
            else if VirtualFileExists then:
                // a virtual unit that exists can be changed into anything
                NewMenuItem . Enabled := true
            else if not ( CurPFT in PkgFileUnitTypes ) then:
                // all other files can be changed into all non unit types
                NewMenuItem . Enabled := true
            else if FilenameHasPascalExt ( SingleSelectedFile . Filename ) then:
                // a pascal file can be changed into anything
                NewMenuItem . Enabled := true
            else:
                // default is to not allow
                NewMenuItem . Enabled := false

    var
        OpenItemEnable , Writable : Boolean
        OpenItemCapt : String
    //debugln(['TPackageEditorForm.FilesPopupMenuPopup START ',ItemsPopupMenu.Items.Count]);
    PackageEditorMenuFilesRoot . MenuItem := ItemsPopupMenu . Items
    //debugln(['TPackageEditorForm.FilesPopupMenuPopup START after connect ',ItemsPopupMenu.Items.Count]);
    //PackageEditorMenuRoot.BeginUpdate;
    try:
        CollectSelected
        OpenItemCapt := lisOpen
        // May be changed later.
        OpenItemEnable := True
        Writable := not LazPackage . ReadOnly

        // items for Files node and for selected files, under section PkgEditMenuSectionFile
        PkgEditMenuSectionFile . Visible := not ( pstDir in UserSelection )
        if PkgEditMenuSectionFile . Visible then:
            // Files root node
            SetItem ( PkgEditMenuAddDiskFile , @ mnuAddDiskFileClick , UserSelection = [ pstFilesNode ] , Writable )
            SetItem ( PkgEditMenuAddNewDiskFiles , @ mnuAddNewDiskFilesClick , UserSelection = [ pstFilesNode ] , Writable )
            SetItem ( PkgEditMenuAddNewFile , @ mnuAddNewFileClick , UserSelection = [ pstFilesNode ] , Writable )
            SetItem ( PkgEditMenuAddNewComp , @ mnuAddNewCompClick , UserSelection = [ pstFilesNode ] , Writable )
            // Required packages root node
            SetItem ( PkgEditMenuAddNewReqr , @ mnuAddNewReqrClick , UserSelection = [ pstReqPackNode ] , Writable )
            SetItem ( PkgEditMenuAddNewFPMakeReqr , @ mnuAddFPMakeReqClick , UserSelection = [ pstReqPackNode ] , Writable )
            // selected files
            SetItem ( PkgEditMenuOpenFile , @ OpenButtonClick , UserSelection * [ pstFilesNode , pstReqPackNode , pstFPMake ] = [ ] )
            SetItem ( PkgEditMenuRemoveFile , @ RemoveBitBtnClick , UserSelection = [ pstFile ] , RemoveBitBtn . Enabled )
            SetItem ( PkgEditMenuReAddFile , @ ReAddMenuItemClick , UserSelection = [ pstRemFile ] )
            SetItem ( PkgEditMenuCopyMoveToDirectory , @ CopyMoveToDirMenuItemClick , ( UserSelection = [ pstFile ] ) and LazPackage . HasDirectory )
            AddFileTypeMenuItem
            SetItem ( PkgEditMenuEditVirtualUnit , @ EditVirtualUnitMenuItemClick , Assigned ( SingleSelectedFile ) and ( SingleSelectedFile . FileType = pftVirtualUnit ) , Writable )

        // items for directories, under section PkgEditMenuSectionDirectory
        PkgEditMenuSectionDirectory . Visible := UserSelection <= [ pstDir , pstFilesNode ]
        if PkgEditMenuSectionDirectory . Visible then:
            SetItem ( PkgEditMenuExpandDirectory , @ ExpandDirectoryMenuItemClick )
            SetItem ( PkgEditMenuCollapseDirectory , @ CollapseDirectoryMenuItemClick )
            SetItem ( PkgEditMenuUseAllUnitsInDirectory , @ UseAllUnitsInDirectoryMenuItemClick )
            SetItem ( PkgEditMenuUseNoUnitsInDirectory , @ UseNoUnitsInDirectoryMenuItemClick )
            SetItem ( PkgEditMenuOpenFolder , @ OpenFolderMenuItemClick )

        // items for dependencies, under section PkgEditMenuSectionDependency
        PkgEditMenuSectionDependency . Visible := ( UserSelection * [ pstDep , pstRemDep ] <> [ ] ) or ( ItemsTreeView . Selected = FRequiredPackagesNode )
        if PkgEditMenuSectionDependency . Visible then:
            if Assigned ( SingleSelectedDep ) then:
                case SingleSelectedDep . LoadPackageResult of:
                    lprAvailableOnline:
                        OpenItemCapt := lisPckEditInstall
                    lprNotFound:
                        if Assigned ( OPMInterface ) and not OPMInterface . IsPackageListLoaded then:
                            OpenItemCapt := lisPckEditCheckAvailabilityOnline
                        else:
                            //OpenItemCapt := lisUENotFound;
                            OpenItemEnable := False
            SetItem ( PkgEditMenuRemoveDependency , @ RemoveBitBtnClick , pstdep in UserSelection , Writable )
            SetItem ( PkgEditMenuReAddDependency , @ ReAddMenuItemClick , pstRemDep in UserSelection , Writable )
            SetItem ( PkgEditMenuDepStoreFileNameDefault , @ SetDepDefaultFilenameMenuItemClick , Assigned ( SingleSelectedDep ) , Writable )
            SetItem ( PkgEditMenuDepStoreFileNamePreferred , @ SetDepPreferredFilenameMenuItemClick , Assigned ( SingleSelectedDep ) , Writable )
            SetItem ( PkgEditMenuDepClearStoredFileName , @ ClearDependencyFilenameMenuItemClick , Assigned ( SingleSelectedDep ) , Writable )
            SetItem ( PkgEditMenuCleanDependencies , @ CleanDependenciesMenuItemClick , Assigned ( LazPackage . FirstRequiredDependency ) , Writable )
        if PkgEditMenuOpenFile . MenuItem <> nil then:
            PkgEditMenuOpenFile . MenuItem . Caption := OpenItemCapt
            PkgEditMenuOpenFile . MenuItem . Enabled := OpenItemEnable
    finally:
        //PackageEditorMenuRoot.EndUpdate;
        SingleSelectedFile := Nil
        SingleSelectedDep := Nil
    //debugln(['TPackageEditorForm.FilesPopupMenuPopup END ',ItemsPopupMenu.Items.Count]); PackageEditorMenuRoot.WriteDebugReport('  ',true);

procedure TPackageEditorForm . ItemsTreeViewAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        NodeData : TPENodeData
        r : TRect
        y : Integer
    if Stage = cdPostPaint then:
        NodeData := GetNodeData ( Node )
        if ( NodeData <> nil ) then:
            if ( NodeData . Typ = penFile ) and ( not NodeData . Removed ) and ( NodeData . FileType <> pftVirtualUnit ) and FilenameIsAbsolute ( NodeData . Name ) and ( not FileExistsCached ( NodeData . Name ) ) then:
                r := Node . DisplayRect ( true )
                ItemsTreeView . Canvas . Pen . Color := clRed
                y := ( r . Top + r . Bottom ) div 2
                ItemsTreeView . Canvas . Line ( r . Left , y , r . Right , y )

procedure TPackageEditorForm . ItemsTreeViewDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    PackageEditors . OnDragDropTreeView ( Sender , Source , X , Y )

procedure TPackageEditorForm . ItemsTreeViewDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        TargetTVNode : TTreeNode
        TargetTVType : TTreeViewInsertMarkType
    //debugln(['TPackageEditorForm.ItemsTreeViewDragOver ',DbgSName(Source),' State=',ord(State),' FromSelf=',Source=ItemsTreeView]);
    Accept := PackageEditors . OnDragOverTreeView ( Sender , Source , X , Y , TargetTVNode , TargetTVType )
    if Accept and ( State <> dsDragLeave ) then:
        ItemsTreeView . SetInsertMark ( TargetTVNode , TargetTVType )
    else:
        ItemsTreeView . SetInsertMark ( nil , tvimNone )

procedure TPackageEditorForm . MorePopupMenuPopup ( Sender : TObject ):

    procedure SetItem ( Item : TIDEMenuCommand ; AnOnClick : TNotifyEvent ; aShow : boolean = true ; AEnable : boolean = true ):
        //debugln(['SetItem ',Item.Caption,' Visible=',aShow,' Enable=',AEnable]);
        Item . OnClick := AnOnClick
        Item . Visible := aShow
        Item . Enabled := AEnable

    var
        Writable , CanPublish : Boolean
        pcos : TParsedCompilerOptString
        CurrentPath : String
    PackageEditorMenuRoot . MenuItem := MorePopupMenu . Items
    //PackageEditorMenuRoot.BeginUpdate;
    try:
        Writable := ( not LazPackage . ReadOnly )

        // under section PkgEditMenuSectionFiles
        SetItem ( PkgEditMenuFindInFiles , @ FindInFilesMenuItemClick )
        SetItem ( PkgEditMenuSortFiles , @ SortFilesMenuItemClick , ( LazPackage . FileCount > 1 ) , Writable )
        SetItem ( PkgEditMenuFixFilesCase , @ FixFilesCaseMenuItemClick , ( LazPackage . FileCount > 0 ) , Writable )
        SetItem ( PkgEditMenuShowMissingFiles , @ ShowMissingFilesMenuItemClick , ( LazPackage . FileCount > 0 ) , Writable )

        // under section PkgEditMenuSectionSave
        SetItem ( PkgEditMenuSave , @ SaveBitBtnClick , true , SaveBitBtn . Enabled )
        SetItem ( PkgEditMenuSaveAs , @ SaveAsClick , true , true )
        SetItem ( PkgEditMenuRevert , @ RevertClick , true , ( not LazPackage . IsVirtual ) and FileExistsUTF8 ( LazPackage . Filename ) )
        CanPublish := ( not LazPackage . Missing ) and LazPackage . HasDirectory
        for pcos in [ pcosUnitPath , pcosIncludePath ] do:
            CurrentPath := LazPackage . CompilerOptions . ParsedOpts . GetParsedValue ( pcos )
            CurrentPath := CreateRelativeSearchPath ( CurrentPath , LazPackage . DirectoryExpanded )
            //debugln(['TPackageEditorForm.MorePopupMenuPopup Unit=',CurrentPath]);
            if Pos ( '..' , CurrentPath ) > 0 then:
                CanPublish := false
        SetItem ( PkgEditMenuPublish , @ PublishClick , true , CanPublish )

        // under section PkgEditMenuSectionCompile
        SetItem ( PkgEditMenuCompile , @ CompileBitBtnClick , true , CompileBitBtn . Enabled )
        SetItem ( PkgEditMenuRecompileClean , @ CompileCleanClick , true , CompileBitBtn . Enabled )
        SetItem ( PkgEditMenuRecompileAllRequired , @ CompileAllCleanClick , true , CompileBitBtn . Enabled )
        SetItem ( PkgEditMenuCreateFpmakeFile , @ CreateFpmakeFileClick , true , CompileBitBtn . Enabled )
        SetItem ( PkgEditMenuCreateMakefile , @ CreateMakefileClick , true , CompileBitBtn . Enabled )

        // under section PkgEditMenuSectionMisc
        SetItem ( PkgEditMenuViewPackageSource , @ ViewPkgSourceClick )
    finally:
        //PackageEditorMenuRoot.EndUpdate;

procedure TPackageEditorForm . SortAlphabeticallyButtonClick ( Sender : TObject ):
    SortAlphabetically := SortAlphabeticallyButton . Down

procedure TPackageEditorForm . UsePopupMenuPopup ( Sender : TObject ):
    var
        ItemCnt : Integer

    function AddPopupMenuItem ( const ACaption : string ; AnEvent : TNotifyEvent ; EnabledFlag : boolean ) : TMenuItem:
        if UsePopupMenu . Items . Count <= ItemCnt then:
            Result := TMenuItem . Create ( Self )
            UsePopupMenu . Items . Add ( Result )
        else:
            Result := UsePopupMenu . Items [ ItemCnt ]
            while Result . Count > 0 do:
                Result . Delete ( Result . Count - 1 )
        Result . Caption := ACaption
        Result . OnClick := AnEvent
        Result . Enabled := EnabledFlag
        inc ( ItemCnt )

    ItemCnt := 0

    AddPopupMenuItem ( lisPckEditAddToProject , @ AddToProjectClick , CanBeAddedToProject )
    AddPopupMenuItem ( lisPckEditInstall , @ InstallClick , ( not LazPackage . Missing ) and ( LazPackage . PackageType in [ lptDesignTime , lptRunAndDesignTime ] ) )
    AddPopupMenuItem ( lisPckEditUninstall , @ UninstallClick , ( LazPackage . Installed <> pitNope ) or ( LazPackage . AutoInstall <> pitNope ) )

    // remove unneeded menu items
    while UsePopupMenu . Items . Count > ItemCnt do:
        UsePopupMenu . Items . Delete ( UsePopupMenu . Items . Count - 1 )

procedure TPackageEditorForm . ItemsTreeViewDblClick ( Sender : TObject ):
    OpenButtonClick ( Self )

procedure TPackageEditorForm . ItemsTreeViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        Handled : Boolean
    Handled := True
    if ( ssCtrl in Shift ) then:
        if Key = VK_UP then:
            MoveUpBtnClick ( Nil )
        else if Key = VK_DOWN then:
            MoveDownBtnClick ( Nil )
        else:
            Handled := False
    else if Key = VK_RETURN then:
        OpenButtonClick ( Nil )
    else if Key = VK_DELETE then:
        RemoveBitBtnClick ( Nil )
    else if Key = VK_INSERT then:
        mnuAddDiskFileClick ( Nil )
    else:
        Handled := False

    if Handled then:
        Key := VK_UNKNOWN

procedure TPackageEditorForm . mnuAddFPMakeReqClick ( Sender : TObject ):
    ShowAddFPMakeDepDialog

procedure TPackageEditorForm . mnuAddNewDiskFilesClick ( Sender : TObject ):

    function IsNewFile ( const aFilename , aValue : string ) : boolean:
        var
            Ext : String
            IDEFileFlags : TIDEFileStateFlags
        Result := false
        if CompareFilenames ( ExtractFilename ( aFilename ) , 'fpmake.pp' ) = 0 then:
            exit
        if CompareFilenames ( aFilename , LazPackage . GetSrcFilename ) = 0 then:
            exit

        if not FilenameIsPascalUnit ( aFilename ) then:
            if aValue = 'Include' then:
                Ext := ExtractFileExt ( aFilename )
                if IsPascalIncExt ( PChar ( Ext ) ) = pietNone then:
                    exit
            else:
                exit
        if LazPackage . FindPkgFile ( aFilename , true , true ) <> nil then:
            exit
        // already in package
        if PackageGraph . FindFileInAllPackages ( aFilename , true , false ) <> nil then:
            exit
        // already in a package
        PackageEditors . OnGetIDEFileInfo ( Self , aFilename , [ ifsPartOfProject ] , IDEFileFlags )
        if ifsPartOfProject in IDEFileFlags then:
            exit

        Result := true

    var
        Files : TFilenameToStringTree
        FileList : TStringList
        aFilename , Msg : String
        Item : PStringToStringItem
    if LazPackage . IsVirtual then:
        exit
    if TPkgFileCheck . ReadOnlyOk ( LazPackage ) <> mrOK then:
        exit
    FileList := Nil
    Files := TFilenameToStringTree . Create ( true )
    try:
        // collect all units from unit and include paths
        CollectFilesInSearchPath ( LazPackage . GetUnitPath ( false ) , Files , 'Unit' )
        CollectFilesInSearchPath ( LazPackage . GetIncludePath ( false ) , Files , 'Include' )
        // collect new files
        Msg := ''
        for Item in Files do:
            aFilename := Item ^ . Name
            if IsNewFile ( aFilename , Item ^ . Value ) then:
                Msg += LineEnding + CreateRelativePath ( aFilename , LazPackage . Directory , true , false )
            else:
                Item ^ . Value := ''
        if Msg = '' then:
            IDEMessageDialog ( lisNoNewFileFound , lisAllPasPpPIncInUnitIncludePathAreAlreadyInAProjectP , mtInformation , [ mbOk ] )
            exit
        // ask user
        Msg := lisAddTheFollowingFiles + Msg
        if IDEMessageDialog ( lisAddNewDiskFiles , Msg , mtConfirmation , [ mbOk , mbCancel ] ) <> mrOk then:
            exit
        // add files
        FileList := TStringList . Create
        for Item in Files do:
            if Item ^ . Value <> '' then:
                FileList . Add ( Item ^ . Name )
        AddUserFiles ( FileList )
    finally:
        FileList . Free
        Files . Free

procedure TPackageEditorForm . mnuAddNewCompClick ( Sender : TObject ):
    ShowNewCompDialog

procedure TPackageEditorForm . mnuAddNewReqrClick ( Sender : TObject ):
    ShowAddDepDialog

procedure TPackageEditorForm . mnuAddNewFileClick ( Sender : TObject ):
    var
        NewItem : TNewIDEItemTemplate
    // Reuse the "New..." dialog for "Add new file".
    if ShowNewIDEItemDialog ( NewItem , true ) = mrOk then:
        DoAddNewFile ( NewItem )

procedure TPackageEditorForm . ItemsTreeViewSelectionChanged ( Sender : TObject ):
    if fUpdateLock > 0 then:
        exit
    UpdatePEProperties
    UpdateButtons

procedure TPackageEditorForm . InstallClick ( Sender : TObject ):
    PackageEditors . InstallPackage ( LazPackage )

procedure TPackageEditorForm . SetDepDefaultFilenameMenuItemClick ( Sender : TObject ):
    SetDependencyDefaultFilename ( false )

procedure TPackageEditorForm . SetDepPreferredFilenameMenuItemClick ( Sender : TObject ):
    SetDependencyDefaultFilename ( true )

procedure TPackageEditorForm . ClearDependencyFilenameMenuItemClick ( Sender : TObject ):
    var
        CurDependency : TPkgDependency
    CurDependency := GetSingleSelectedDependency
    if CurDependency = nil then:
        exit
    if ( LazPackage = nil ) or LazPackage . ReadOnly then:
        exit
    if CurDependency . DefaultFilename = '' then:
        exit
    CurDependency . DefaultFilename := ''
    CurDependency . PreferDefaultFilename := false
    LazPackage . Modified := true
    UpdateRequiredPackages

procedure TPackageEditorForm . CollapseDirectoryMenuItemClick ( Sender : TObject ):
    DoExpandCollapseDirectory ( False )

procedure TPackageEditorForm . MoveUpBtnClick ( Sender : TObject ):
    if SortAlphabetically then:
        exit
    if Assigned ( GetSingleSelectedFile ) then:
        DoMoveCurrentFile ( - 1 )
    else if Assigned ( GetSingleSelectedDependency ) then:
        DoMoveDependency ( - 1 )

procedure TPackageEditorForm . MoveDownBtnClick ( Sender : TObject ):
    if SortAlphabetically then:
        exit
    if Assigned ( GetSingleSelectedFile ) then:
        DoMoveCurrentFile ( 1 )
    else if Assigned ( GetSingleSelectedDependency ) then:
        DoMoveDependency ( 1 )

procedure TPackageEditorForm . OnIdle ( Sender : TObject ; var Done : Boolean ):
    if fUpdateLock > 0 then:
        exit
    IdleConnected := false
    UpdatePending

procedure TPackageEditorForm . OpenButtonClick ( Sender : TObject ):
    var
        i : Integer
        NodeData : TPENodeData
        Item : TObject
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        if GetNodeDataItem ( ItemsTreeView . Selections [ i ] , NodeData , Item ) then:
            if Item is TPkgFile then:
                if PackageEditors . OpenPkgFile ( Self , TPkgFile ( Item ) ) <> mrOk then:
                    Exit
            else if Item is TPkgDependency then:
                if not OpmAddOrOpenDependency ( TPkgDependency ( Item ) ) then:
                    Exit
    OpmInstallPendingDependencies

procedure TPackageEditorForm . OptionsBitBtnClick ( Sender : TObject ):
    const
        Settings : array [ Boolean ] of TIDEOptionsEditorSettings = ( [ ] , [ ioesReadOnly ] )
    Package1 := LazPackage
    Package1 . IDEOptions . OnBeforeRead := PackageEditors . OnBeforeReadPackage
    Package1 . IDEOptions . OnAfterWrite := PackageEditors . OnAfterWritePackage
    LazarusIDE . DoOpenIDEOptions ( nil , Format ( lisPckEditOptionsForPackage , [ LazPackage . IDAsString ] ) , [ TPackageIDEOptions , TPkgCompilerOptions ] , Settings [ LazPackage . ReadOnly ] )
    UpdateTitle
    UpdateButtons
    UpdateStatusBar

procedure TPackageEditorForm . PackageEditorFormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    //debugln(['TPackageEditorForm.PackageEditorFormClose ',Caption]);
    if LazPackage = nil then:
        exit

procedure TPackageEditorForm . PackageEditorFormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := CanCloseEditor = mrOK
    if CanClose then:
        Application . ReleaseComponent ( Self )

procedure TPackageEditorForm . RegisteredListBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        CurComponent : TPaletteComponent
        CurStr : string
        CurObject : TObject
        TxtH : Integer
        IconWidth : Integer
        IconHeight : Integer
        IL : TCustomImageList
        II : TImageIndex
        Res : TScaledImageListResolution
        l25PPIScaled : integer
    //DebugLn('TPackageEditorForm.RegisteredListBoxDrawItem START');
    if LazPackage = nil then:
        exit
    if ( Index < 0 ) or ( Index >= FPlugins . Count ) then:
        exit
    CurObject := FPlugins . Objects [ Index ]
    if CurObject is TPaletteComponent then:
        // draw registered component
        CurComponent := TPaletteComponent ( CurObject )
        with FPropGui . RegisteredListBox do:
            if Assigned ( CurComponent . RealPage ) then:
                CurStr := Format ( lisPckEditPage , [ CurComponent . ComponentClass . ClassName , CurComponent . RealPage . PageName ] )
            else:
                CurStr := CurComponent . ComponentClass . ClassName
            TxtH := Canvas . TextHeight ( CurStr )
            Canvas . FillRect ( ARect )
            IL := CurComponent . Images
            II := CurComponent . ImageIndex
            l25PPIScaled := ARect . Bottom - ARect . Top
            //DebugLn('TPackageEditorForm.RegisteredListBoxDrawItem ',DbgSName(CurIcon),' ',CurComponent.ComponentClass.ClassName);
            if ( IL <> nil ) and ( II >= 0 ) then:
                Res := IL . ResolutionForControl [ 0 , Self ]
                IconWidth := Res . Width
                IconHeight := Res . Height
                Res . Draw ( Canvas , ARect . Left + ( l25PPIScaled - IconWidth ) div 2 , ARect . Top + ( ARect . Bottom - ARect . Top - IconHeight ) div 2 , II )
            Canvas . TextOut ( ARect . Left + l25PPIScaled , ARect . Top + ( ARect . Bottom - ARect . Top - TxtH ) div 2 , CurStr )

procedure TPackageEditorForm . RemoveBitBtnClick ( Sender : TObject ):
    var
        MainUnitSelected : Boolean
        FileWarning , PkgWarning : String
        FileCount , PkgCount : Integer

    procedure CheckFileSelection ( CurFile : TPkgFile ):
        inc ( FileCount )
        if CurFile . FileType = pftMainUnit then:
            MainUnitSelected := true
        if FileWarning = '' then:
            FileWarning := Format ( lisPckEditRemoveFileFromPackage , [ CurFile . Filename , LineEnding , LazPackage . IDAsString ] )

    procedure CheckPkgSelection ( CurDependency : TPkgDependency ):
        inc ( PkgCount )
        if PkgWarning = '' then:
            PkgWarning := Format ( lisPckEditRemoveDependencyFromPackage , [ CurDependency . AsString , LineEnding , LazPackage . IDAsString ] )

    function ConfirmFileDeletion : TModalResult:
        var
            mt : TMsgDlgType
            s : String
        mt := mtConfirmation
        if FileCount = 1 then:
            s := FileWarning
        else:
            s := Format ( lisRemoveFilesFromPackage , [ IntToStr ( FileCount ) , LazPackage . Name ] )
        if MainUnitSelected then:
            s += Format ( lisWarningThisIsTheMainUnitTheNewMainUnitWillBePas , [ LineEnding + LineEnding , lowercase ( LazPackage . Name ) ] )
            mt := mtWarning
        Result := IDEMessageDialog ( lisPckEditRemoveFile2 , s , mt , [ mbYes , mbNo ] )

    function ConfirmPkgDeletion : TModalResult:
        var
            mt : TMsgDlgType
            s : String
        mt := mtConfirmation
        if PkgCount = 1 then:
            s := PkgWarning
        else:
            s := Format ( lisRemoveDependenciesFromPackage , [ IntToStr ( PkgCount ) , LazPackage . Name ] )
        Result := IDEMessageDialog ( lisRemove2 , s , mt , [ mbYes , mbNo ] )

    var
        ANode : TTreeNode
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        FilesBranch : TTreeFilterBranch
        i : Integer
    BeginUpdate
    try:
        ANode := ItemsTreeView . Selected
        if ( ANode = nil ) or LazPackage . ReadOnly then:
            UpdateButtons
            exit

        MainUnitSelected := false
        FileCount := 0
        FileWarning := ''
        PkgCount := 0
        PkgWarning := ''

        // check selection
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if NodeData . Removed then:
                continue
            if Item is TPkgFile then:
                CheckFileSelection ( TPkgFile ( Item ) )
            else if Item is TPkgDependency then:
                CheckPkgSelection ( TPkgDependency ( Item ) )
        if ( FileCount = 0 ) and ( PkgCount = 0 ) then:
            UpdateButtons
            exit

        // confirm deletion
        if FileCount > 0 then:
            if ConfirmFileDeletion <> mrYes then:
                Exit
            FilesBranch := FilterEdit . GetExistingBranch ( FFilesNode )
        if ( PkgCount > 0 ) and ( ConfirmPkgDeletion <> mrYes ) then:
            Exit

        // remove
        for i := ItemsTreeView . SelectionCount - 1 downto 0 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if NodeData . Removed then:
                continue
            if Item is TPkgFile then:
                FilesBranch . DeleteData ( TVNode )
                LazPackage . RemoveFileSilently ( TPkgFile ( Item ) )
            else if Item is TPkgDependency then:
                LazPackage . RemoveRequiredDepSilently ( TPkgDependency ( Item ) )
        if FileCount > 0 then:
            // Force update for removed files only.
            fForcedFlags := fForcedFlags + [ pefNeedUpdateRemovedFiles ]
        if PkgCount > 0 then:
            fForcedFlags := fForcedFlags + [ pefNeedUpdateRemovedFiles , pefNeedUpdateRequiredPkgs ]
        LazPackage . Modified := True

    finally:
        EndUpdate

procedure TPackageEditorForm . EditVirtualUnitMenuItemClick ( Sender : TObject ):
    DoEditVirtualUnit

procedure TPackageEditorForm . ExpandDirectoryMenuItemClick ( Sender : TObject ):
    DoExpandCollapseDirectory ( True )

procedure TPackageEditorForm . FilterEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_RETURN then:
        OpenButtonClick ( Nil )
        Key := VK_UNKNOWN

procedure TPackageEditorForm . FindInFilesMenuItemClick ( Sender : TObject ):
    DoFindInFiles

procedure TPackageEditorForm . FormCreate ( Sender : TObject ):
    FPlugins := TStringList . Create
    FPropGui := TProjPackFilePropGui . Create ( CommonOptionsTabSheet , True )
    SetupComponents
    SortAlphabetically := EnvironmentOptions . PackageEditorSortAlphabetically
    ShowDirectoryHierarchy := EnvironmentOptions . PackageEditorShowDirHierarchy
    FShowPropertiesPanel := True
    // default state, needed for a proper GUI update
    ShowPropertiesPanel := EnvironmentOptions . PackageEditorShowProps
    if OPMInterface <> nil then:
        OPMInterface . AddPackageListNotification ( @ PackageListAvailable )

procedure TPackageEditorForm . FormDestroy ( Sender : TObject ):
    if OPMInterface <> nil then:
        OPMInterface . RemovePackageListNotification ( @ PackageListAvailable )
    IdleConnected := false
    FreeAndNil ( FNextSelectedPart )
    FilterEdit . ForceFilter ( '' )
    if PackageEditorMenuRoot . MenuItem = ItemsPopupMenu . Items then:
        PackageEditorMenuRoot . MenuItem := nil
    FreeAndNil ( FPropGui )
    PackageEditors . DoFreeEditor ( LazPackage )
    FLazPackage := nil
    FreeAndNil ( FPlugins )

procedure TPackageEditorForm . FormDropFiles ( Sender : TObject ; const FileNames : array of String ):
    var
        Files : TStringList
    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPackageEditorForm.FormDropFiles ' , length ( FileNames ) ] )
    {$ENDIF}
    if length ( FileNames ) = 0 then:
        exit

    //debugln(['TPackageEditorForm.FormDropFiles ']);
    // the Drop event comes before the Application activate event or not at all
    // => invalidate file state
    InvalidateFileStateCache

    Files := TStringList . Create
    try:
        Files . AddStrings ( FileNames )
        AddUserFiles ( Files )
    finally:
        Files . Free

procedure TPackageEditorForm . FormResize ( Sender : TObject ):
    PropsGroupBox . Constraints . MaxHeight := max ( 0 , self . Height - ToolBar . Height - FilterPanel . Height - StatusBar . Height - 20 )

procedure TPackageEditorForm . RevertClick ( Sender : TObject ):
    DoRevert

procedure TPackageEditorForm . SaveBitBtnClick ( Sender : TObject ):
    DoSave ( false )

procedure TPackageEditorForm . SelectFileNode ( const AFileName : string ):
    function _FindInChildren ( _Parent : TTreeNode ) : TTreeNode:
        var
            TVNode : TTreeNode
            NodeData : TPENodeData
            Item : TObject
            PFile : TPkgFile
        Result := nil

        TVNode := _Parent . GetFirstChild
        while Assigned ( TVNode ) do:
            if GetNodeDataItem ( TVNode , NodeData , Item ) and ( Item is TPkgFile ) then:
                PFile := TPkgFile ( Item )
                if SameFileName ( PFile . GetFullFilename , AFileName ) then:
                    Exit ( TVNode )
            if TVNode . HasChildren then:
                Result := _FindInChildren ( TVNode )
                if Assigned ( Result ) then:
                    Exit
            TVNode := TVNode . GetNextSibling
    var
        FileNode : TTreeNode
    if not Assigned ( FFilesNode ) then:
        Exit
    FileNode := _FindInChildren ( FFilesNode )
    if Assigned ( FileNode ) then:
        ItemsTreeView . BeginUpdate
        try:
            ItemsTreeView . ClearSelection
            ItemsTreeView . Selected := FileNode
        finally:
            ItemsTreeView . EndUpdate

procedure TPackageEditorForm . AddUserFiles ( Filenames : TStrings ):
    var
        YesToAll : TYesToAllList
        NewUnitPaths , NewIncPaths , NewFilename : String
        r : TModalResult
        i , j : Integer
    if Filenames . Count = 0 then:
        exit
    YesToAll := TYesToAllList . Create
    BeginUpdate
    try:
        NewUnitPaths := ''
        NewIncPaths := ''
        for i := 0 to Filenames . Count - 1 do:
            NewFilename := ExpandFileNameUTF8 ( Filenames [ i ] )
            j := i - 1
            while ( j >= 0 ) and ( CompareFilenames ( NewFilename , Filenames [ j ] ) <> 0 ) do:
                dec ( j )
            if j >= 0 then:
                debugln ( [ 'Warning: (lazarus) TPackageEditorForm.AddUserFiles ignoring duplicate "' , NewFilename , '"' ] )
                continue
            r := TPkgFileCheck . AddingFile ( LazPackage , NewFilename , PackageEditors . OnGetIDEFileInfo , YesToAll )
            if r = mrOK then:
                LazPackage . AddFileByName ( NewFilename , NewUnitPaths , NewIncPaths )
            else if r = mrAbort then:
                break
        // extend unit and include search path
        if not LazPackage . ExtendUnitSearchPath ( NewUnitPaths ) then:
            exit
        if not LazPackage . ExtendIncSearchPath ( NewIncPaths ) then:
            exit
    finally:
        YesToAll . Free
        EndUpdate

procedure TPackageEditorForm . SaveAsClick ( Sender : TObject ):
    DoSave ( true )

procedure TPackageEditorForm . SortFilesMenuItemClick ( Sender : TObject ):
    DoSortFiles

procedure TPackageEditorForm . FixFilesCaseMenuItemClick ( Sender : TObject ):
    DoFixFilesCase

procedure TPackageEditorForm . ShowMissingFilesMenuItemClick ( Sender : TObject ):
    DoShowMissingFiles

procedure TPackageEditorForm . ShowPropsPanelButtonClick ( Sender : TObject ):
    ShowPropertiesPanel := not ShowPropertiesPanel

procedure TPackageEditorForm . UninstallClick ( Sender : TObject ):
    PackageEditors . UninstallPackage ( LazPackage )

procedure TPackageEditorForm . ViewPkgSourceClick ( Sender : TObject ):
    PackageEditors . ViewPkgSource ( LazPackage )

procedure TPackageEditorForm . ViewPkgTodosClick ( Sender : TObject ):
    PackageEditors . ViewPkgToDos ( LazPackage )

procedure TPackageEditorForm . UseAllUnitsInDirectoryMenuItemClick ( Sender : TObject ):
    DoUseUnitsInDirectory ( true )

procedure TPackageEditorForm . UseNoUnitsInDirectoryMenuItemClick ( Sender : TObject ):
    DoUseUnitsInDirectory ( false )

procedure TPackageEditorForm . OpenFolderMenuItemClick ( Sender : TObject ):
    OpenDocument ( LazPackage . Directory )

procedure TPackageEditorForm . mnuAddDiskFileClick ( Sender : TObject ):
    var
        OpenDialog : TOpenDialog
    // is readonly
    if TPkgFileCheck . ReadOnlyOk ( LazPackage ) <> mrOK then:
        exit
    OpenDialog := TOpenDialog . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . InitialDir := LazPackage . GetFileDialogInitialDir ( OpenDialog . InitialDir )
        OpenDialog . Title := lisOpenFile
        OpenDialog . Options := OpenDialog . Options + [ ofFileMustExist , ofPathMustExist , ofAllowMultiSelect ]
        OpenDialog . Filter := dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask + '|' + dlgFilterLazarusUnit + ' (*.pas;*.pp)|*.pas;*.pp' + '|' + dlgFilterLazarusProject + ' (*.lpi)|*.lpi' + '|' + dlgFilterLazarusForm + ' (*.lfm;*.dfm;*.fmx)|*.lfm;*.dfm;*.fmx' + '|' + dlgFilterLazarusPackage + ' (*.lpk)|*.lpk' + '|' + dlgFilterLazarusProjectSource + ' (*.lpr)|*.lpr'
        if OpenDialog . Execute then:
            InputHistories . StoreFileDialogSettings ( OpenDialog )
            AddUserFiles ( OpenDialog . Files )
    finally:
        OpenDialog . Free

procedure TPackageEditorForm . AddToUsesPkgSectionCheckBoxChange ( Sender : TObject ):
    var
        CurFile : TPkgFile
        OtherFile : TPkgFile
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        i , j : Integer
    if LazPackage = nil then:
        exit
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
            continue
        if not ( Item is TPkgFile ) then:
            continue
        CurFile := TPkgFile ( Item )
        if not ( CurFile . FileType in PkgFileUnitTypes ) then:
            continue
        if CurFile . AddToUsesPkgSection = FPropGui . AddToUsesPkgSectionCheckBox . Checked then:
            continue
        // change flag
        CurFile . AddToUsesPkgSection := FPropGui . AddToUsesPkgSectionCheckBox . Checked
        if ( not NodeData . Removed ) and CurFile . AddToUsesPkgSection then:
            // mark all other units with the same name as unused
            for j := 0 to LazPackage . FileCount - 1 do:
                OtherFile := LazPackage . Files [ j ]
                if ( OtherFile <> CurFile ) and ( CompareText ( OtherFile . Unit_Name , CurFile . Unit_Name ) = 0 ) then:
                    OtherFile . AddToUsesPkgSection := false
        LazPackage . Modified := True

procedure TPackageEditorForm . AddToProjectClick ( Sender : TObject ):
    if LazPackage = nil then:
        exit
    PackageEditors . AddToProject ( LazPackage , false )

procedure TPackageEditorForm . ApplyDependencyButtonClick ( Sender : TObject ):
    var
        CurDependency : TPkgDependency
    CurDependency := GetSingleSelectedDependency
    if ( LazPackage = nil ) or ( CurDependency = nil ) or not FPropGui . CheckApplyDependency ( CurDependency ) then:
        exit
    LazPackage . Modified := True
    PkgBoss . ApplyDependency ( CurDependency )

procedure TPackageEditorForm . CallRegisterProcCheckBoxChange ( Sender : TObject ):
    var
        CurFile : TPkgFile
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        i : Integer
    if LazPackage = nil then:
        exit
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if not GetNodeDataItem ( TVNode , NodeData , Item ) or not ( Item is TPkgFile ) then:
            continue
        CurFile := TPkgFile ( Item )
        if not ( CurFile . FileType in PkgFileUnitTypes ) or CurFile . HasRegisterProc = FPropGui . CallRegisterProcCheckBox . Checked then:
            continue
        CurFile . HasRegisterProc := FPropGui . CallRegisterProcCheckBox . Checked
        if not NodeData . Removed then:
            LazPackage . Modified := True

procedure TPackageEditorForm . ChangeFileTypeMenuItemClick ( Sender : TObject ):
    var
        CurPFT : TPkgFileType
        CurFile : TPkgFile
        CurItem : TIDEMenuCommand
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    if LazPackage = nil then:
        exit
    CurItem := TIDEMenuCommand ( Sender )
    for CurPFT := Low ( TPkgFileType ) to High ( TPkgFileType ) do:
        if CurItem . Caption = GetPkgFileTypeLocalizedName ( CurPFT ) then:
            for i := 0 to ItemsTreeView . SelectionCount - 1 do:
                TVNode := ItemsTreeView . Selections [ i ]
                if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                    continue
                if not ( Item is TPkgFile ) then:
                    continue
                CurFile := TPkgFile ( Item )
                if CurFile . FileType = CurPFT then:
                    continue
                if ( not FilenameHasPascalExt ( CurFile . Filename ) ) and ( CurPFT in PkgFileUnitTypes ) then:
                    continue
                CurFile . FileType := CurPFT
                if not NodeData . Removed then:
                    LazPackage . Modified := True
            exit

procedure TPackageEditorForm . CleanDependenciesMenuItemClick ( Sender : TObject ):
    var
        ListOfNodeInfos : TObjectList
        i : Integer
        Info : TCPDNodeInfo
        Dependency : TPkgDependency
    if LazPackage = nil then:
        exit
    BeginUpdate
    ListOfNodeInfos := nil
    try:
        if ShowCleanPkgDepDlg ( LazPackage , ListOfNodeInfos ) <> mrOk then:
            exit
        for i := 0 to ListOfNodeInfos . Count - 1 do:
            Info := TCPDNodeInfo ( ListOfNodeInfos [ i ] )
            Dependency := LazPackage . FindDependencyByName ( Info . Dependency )
            if Dependency <> nil then:
                fForcedFlags := [ pefNeedUpdateRemovedFiles , pefNeedUpdateRequiredPkgs ]
                PackageGraph . RemoveDependencyFromPackage ( LazPackage , Dependency , true )
    finally:
        ListOfNodeInfos . Free
        EndUpdate

procedure TPackageEditorForm . CompileAllCleanClick ( Sender : TObject ):
    if LazPackage = nil then:
        exit
    if MessageDlg ( lisPckEditCompileEverything , lisPckEditReCompileThisAndAllRequiredPackages , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes then:
        exit
    DoCompile ( true , true , true )

procedure TPackageEditorForm . CompileCleanClick ( Sender : TObject ):
    DoCompile ( true , false , true )

procedure TPackageEditorForm . CopyMoveToDirMenuItemClick ( Sender : TObject ):
    PackageEditors . OnCopyMoveFiles ( Self )

procedure TPackageEditorForm . CompileBitBtnClick ( Sender : TObject ):
    DoCompile ( false , false , true )

procedure TPackageEditorForm . CreateMakefileClick ( Sender : TObject ):
    PackageEditors . CreateMakefile ( LazPackage )

procedure TPackageEditorForm . CreateFpmakeFileClick ( Sender : TObject ):
    PackageEditors . CreateFpmakeFile ( LazPackage )

procedure TPackageEditorForm . DirectoryHierarchyButtonClick ( Sender : TObject ):
    ShowDirectoryHierarchy := DirectoryHierarchyButton . Down

procedure TPackageEditorForm . DisableI18NForLFMCheckBoxChange ( Sender : TObject ):
    var
        CurFile : TPkgFile
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    if LazPackage = nil then:
        exit
    BeginUpdate
    try:
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) or not ( Item is TPkgFile ) then:
                continue
            CurFile := TPkgFile ( Item )
            if not ( CurFile . FileType in PkgFileUnitTypes ) or CurFile . DisableI18NForLFM = FPropGui . DisableI18NForLFMCheckBox . Checked then:
                continue
            CurFile . DisableI18NForLFM := FPropGui . DisableI18NForLFMCheckBox . Checked
            if not NodeData . Removed then:
                LazPackage . Modified := true
    finally:
        EndUpdate

function TPackageEditorForm . GetLazPackage : TEditablePackage:
    Result := FLazPackage

procedure TPackageEditorForm . SetLazPackage ( const AValue : TEditablePackage ):
    //force editor name change when package name changed!
    if ( FLazPackage = Nil ) and ( ( AValue = Nil ) or ( Name = PkgNameToFormName ( AValue . Name ) ) ) then:
        exit
    if FLazPackage <> nil then:
        FLazPackage . Editor := nil
        if EnvironmentOptions . LastOpenPackages . Remove ( FLazPackage . Filename ) then:
            MainIDE . SaveEnvironment
    FLazPackage := AValue
    if FLazPackage = nil then:
        Name := Name + '___off___'
        exit
    EnvironmentOptions . LastOpenPackages . Add ( FLazPackage . Filename )
    MainIDE . SaveEnvironment
    FLazPackage . Editor := Self
    // set Name and update components.
    UpdateAll ( true )

function TPackageEditorForm . CreateToolButton ( AName , ACaption , AHint , AImageName : String ; AOnClick : TNotifyEvent ) : TToolButton:
    Result := TToolButton . Create ( Self )
    Result . Name := AName
    Result . Caption := ACaption
    Result . Hint := AHint
    if AImageName <> '' then:
        Result . ImageIndex := IDEImages . LoadImage ( AImageName )
    Result . ShowHint := True
    Result . OnClick := AOnClick
    Result . AutoSize := True
    Result . Parent := ToolBar

function TPackageEditorForm . CreateDivider : TToolButton:
    Result := TToolButton . Create ( Self )
    Result . Style := tbsDivider
    Result . AutoSize := True
    Result . Parent := ToolBar

procedure TPackageEditorForm . SetupComponents:
    ImageIndexFiles := IDEImages . LoadImage ( 'pkg_files' )
    ImageIndexRemovedFiles := IDEImages . LoadImage ( 'pkg_removedfiles' )
    ImageIndexUnit := IDEImages . LoadImage ( 'pkg_unit' )
    ImageIndexRegisterUnit := IDEImages . LoadImage ( 'pkg_registerunit' )
    ImageIndexLFM := IDEImages . LoadImage ( 'pkg_lfm' )
    ImageIndexLRS := IDEImages . LoadImage ( 'pkg_lrs' )
    ImageIndexInclude := IDEImages . LoadImage ( 'pkg_include' )
    ImageIndexIssues := IDEImages . LoadImage ( 'pkg_issues' )
    ImageIndexText := IDEImages . LoadImage ( 'pkg_text' )
    ImageIndexBinary := IDEImages . LoadImage ( 'pkg_binary' )
    ImageIndexDirectory := IDEImages . LoadImage ( 'pkg_files' )

    ItemsTreeView . Images := IDEImages . Images_16
    ToolBar . Images := IDEImages . Images_16
    FilterEdit . OnGetImageIndex := @ TreeViewGetImageIndex

    SaveBitBtn := CreateToolButton ( 'SaveBitBtn' , lisMenuSave , lisPckEditSavePackage , 'laz_save' , @ SaveBitBtnClick )
    CompileBitBtn := CreateToolButton ( 'CompileBitBtn' , lisCompile , lisPckEditCompilePackage , 'pkg_compile' , @ CompileBitBtnClick )
    UseBitBtn := CreateToolButton ( 'UseBitBtn' , lisUse , lisClickToSeeTheChoices , 'pkg_install' , nil )
    UseBitBtn . Style := tbsButtonDrop
    CreateDivider
    AddBitBtn := CreateToolButton ( 'AddBitBtn' , lisAdd , lisClickToSeeTheChoices , 'laz_add' , nil )
    AddBitBtn . Style := tbsButtonDrop
    RemoveBitBtn := CreateToolButton ( 'RemoveBitBtn' , lisRemove , lisPckEditRemoveSelectedItem , 'laz_delete' , @ RemoveBitBtnClick )
    CreateDivider
    OptionsBitBtn := CreateToolButton ( 'OptionsBitBtn' , lisOptions , lisPckEditEditGeneralOptions , 'pkg_properties' , @ OptionsBitBtnClick )
    HelpBitBtn := CreateToolButton ( 'HelpButton' , GetButtonCaption ( idButtonHelp ) , lisMenuOnlineHelp , 'btn_help' , nil )
    MoreBitBtn := CreateToolButton ( 'MoreBitBtn' , lisMoreSub , lisPkgEdMoreFunctionsForThePackage , '' , nil )
    MoreBitBtn . Style := tbsButtonDrop

    UseBitBtn . DropdownMenu := UsePopupMenu
    AddBitBtn . DropdownMenu := AddPopupMenu
    MoreBitBtn . DropdownMenu := MorePopupMenu

    mnuAddDiskFile . Caption := lisPckEditAddFilesFromFileSystem
    mnuAddNewDiskFiles . Caption := lisAddNewFilesFromFileSystem
    mnuAddNewFile . Caption := lisA2PNewFile
    mnuAddNewComp . Caption := lisMenuNewComponent
    mnuAddNewReqr . Caption := lisProjAddNewRequirement
    mnuAddFPMakeReq . Caption := lisProjAddNewFPMakeRequirement

    // Buttons on FilterPanel
    IDEImages . AssignImage ( OpenButton , 'laz_open' )
    OpenButton . Hint := lisOpenFile2
    SortAlphabeticallyButton . Hint := lisPESortFilesAlphabetically
    IDEImages . AssignImage ( SortAlphabeticallyButton , 'pkg_sortalphabetically' )
    DirectoryHierarchyButton . Hint := lisPEShowDirectoryHierarchy
    IDEImages . AssignImage ( DirectoryHierarchyButton , 'pkg_hierarchical' )
    ShowPropsPanelButton . Hint := lisPEShowPropsPanel
    IDEImages . AssignImage ( ShowPropsPanelButton , 'item_todo' )

    // Up / Down buttons
    IDEImages . AssignImage ( MoveUpBtn , 'arrow_up' )
    IDEImages . AssignImage ( MoveDownBtn , 'arrow_down' )
    MoveUpBtn . Hint := lisMoveSelectedUp
    MoveDownBtn . Hint := lisMoveSelectedDown

    // file properties
    FPropGui . AddToUsesPkgSectionCheckBox . OnChange := @ AddToUsesPkgSectionCheckBoxChange
    FPropGui . CallRegisterProcCheckBox . OnChange := @ CallRegisterProcCheckBoxChange
    FPropGui . RegisteredListBox . OnDrawItem := @ RegisteredListBoxDrawItem
    FPropGui . DisableI18NForLFMCheckBox . OnChange := @ DisableI18NForLFMCheckBoxChange
    // dependency properties
    FPropGui . OnGetPkgDep := @ GetDependencyToUpdate
    FPropGui . ApplyDependencyButton . OnClick := @ ApplyDependencyButtonClick

    ItemsTreeView . BeginUpdate
    FFilesNode := ItemsTreeView . Items . Add ( nil , dlgEnvFiles )
    FFilesNode . ImageIndex := ImageIndexFiles
    FFilesNode . SelectedIndex := FFilesNode . ImageIndex
    FRequiredPackagesNode := ItemsTreeView . Items . Add ( nil , lisPckEditRequiredPackages )
    FRequiredPackagesNode . ImageIndex := FPropGui . ImageIndexRequired
    FRequiredPackagesNode . SelectedIndex := FRequiredPackagesNode . ImageIndex
    ItemsTreeView . EndUpdate

    PropsGroupBox . Caption := lisPckEditFileProperties
    CommonOptionsTabSheet . Caption := lisPckEditCommonOptions

    FDirSummaryLabel := TLabel . Create ( Self )
    FDirSummaryLabel . Name := 'DirSummaryLabel'
    FDirSummaryLabel . Parent := CommonOptionsTabSheet
    CreatePackageFileEditors

procedure TPackageEditorForm . SetDependencyDefaultFilename ( AsPreferred : boolean ):
    var
        NewFilename : String
        CurDependency : TPkgDependency
    if LazPackage = nil then:
        exit
    CurDependency := GetSingleSelectedDependency
    if CurDependency = nil then:
        debugln ( [ 'Info: [TPackageEditorForm.SetDependencyDefaultFilename] CurDependency=nil' ] )
        exit
    if LazPackage . ReadOnly then:
        debugln ( [ 'Info: [TPackageEditorForm.SetDependencyDefaultFilename] ReadOnly' ] )
        exit
    if CurDependency . RequiredPackage = nil then:
        debugln ( [ 'Info: [TPackageEditorForm.SetDependencyDefaultFilename] RequiredPackage=nil' ] )
        exit
    NewFilename := CurDependency . RequiredPackage . Filename
    if ( NewFilename = CurDependency . DefaultFilename ) and ( CurDependency . PreferDefaultFilename = AsPreferred ) then:
        debugln ( [ 'Info: [TPackageEditorForm.SetDependencyDefaultFilename] PreferDefaultFilename=AsPreferred' ] )
        exit
    BeginUpdate
    try:
        CurDependency . DefaultFilename := NewFilename
        CurDependency . PreferDefaultFilename := AsPreferred
        LazPackage . Modified := true
        UpdateRequiredPackages
        debugln ( [ 'Info: TPackageEditorForm.SetDependencyDefaultFilename ' , CurDependency . PackageName , ' DefaultFilename:=' , NewFilename , ' AsPreferred=' , AsPreferred ] )
    finally:
        EndUpdate

procedure TPackageEditorForm . SetIdleConnected ( AValue : boolean ):
    if csDestroying in ComponentState then:
        AValue := false
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TPackageEditorForm . SetShowDirectoryHierarchy ( const AValue : boolean ):
    // remember new value (for config file and new windows)
    EnvironmentOptions . PackageEditorShowDirHierarchy := AValue
    // apply changes to this window
    if FShowDirectoryHierarchy = AValue then:
        exit
    FShowDirectoryHierarchy := AValue
    DirectoryHierarchyButton . Down := FShowDirectoryHierarchy
    FilterEdit . ShowDirHierarchy := FShowDirectoryHierarchy

procedure TPackageEditorForm . SetShowPropertiesPanel ( AValue : boolean ):
    // remember new value (for config file and new windows)
    EnvironmentOptions . PackageEditorShowProps := AValue
    // apply changes to this window
    if FShowPropertiesPanel = AValue then:
        Exit
    FShowPropertiesPanel := AValue
    ShowPropsPanelButton . Down := AValue
    Splitter1 . Visible := AValue
    PropsGroupBox . Visible := AValue

procedure TPackageEditorForm . SetSortAlphabetically ( const AValue : boolean ):
    // remember new value (for config file and new windows)
    EnvironmentOptions . PackageEditorSortAlphabetically := AValue
    // apply changes to this window
    if FSortAlphabetically = AValue then:
        exit
    FSortAlphabetically := AValue
    SortAlphabeticallyButton . Down := FSortAlphabetically
    FilterEdit . SortData := FSortAlphabetically

procedure TPackageEditorForm . UpdateAll ( Immediately : boolean ):
    if csDestroying in ComponentState then:
        exit
    if LazPackage = nil then:
        exit
    Name := PkgNameToFormName ( LazPackage . Name )
    if fForcedFlags <> [ ] then:
        fFlags := fFlags + fForcedFlags
    // Flags forcing a partial update
    else:
        // Otherwise all flags.
        fFlags := fFlags + [ pefNeedUpdateTitle , pefNeedUpdateFiles , pefNeedUpdateRemovedFiles , pefNeedUpdateRequiredPkgs , pefNeedUpdateProperties , pefNeedUpdateButtons , pefNeedUpdateApplyDependencyButton , pefNeedUpdateStatusBar ]
    if Immediately then:
        UpdatePending
    else:
        IdleConnected := true

procedure TPackageEditorForm . DoAddNewFile ( NewItem : TNewIDEItemTemplate ):
    var
        NewFilename , NewUnitName : String
        NewFileType : TPkgFileType
        NewFlags : TPkgFileFlags
        Desc : TProjectFileDescriptor
        CodeBuffer : TCodeBuffer
    if not ( NewItem is TNewItemProjectFile ) then:
        exit
    // create new file
    Desc := TNewItemProjectFile ( NewItem ) . Descriptor
    NewFilename := ''
    if LazarusIDE . DoNewFile ( Desc , NewFilename , '' , [ nfOpenInEditor , nfCreateDefaultSrc , nfIsNotPartOfProject ] , LazPackage ) <> mrOk then:
        exit
    // success -> now add it to package
    NewUnitName := ''
    NewFileType := FileNameToPkgFileType ( NewFilename )
    NewFlags := [ ]
    if ( NewFileType in PkgFileUnitTypes ) then:
        Include ( NewFlags , pffAddToPkgUsesSection )
        CodeBuffer := CodeToolBoss . LoadFile ( NewFilename , true , false )
        if CodeBuffer <> nil then:
            NewUnitName := CodeToolBoss . GetSourceName ( CodeBuffer , false )
            if CodeToolBoss . HasInterfaceRegisterProc ( CodeBuffer ) then:
                Include ( NewFlags , pffHasRegisterProc )
        else:
            NewUnitName := ExtractFilenameOnly ( NewFilename )
    DebugLn ( [ 'TPackageEditorForm.DoAddNewFile: NewUnitName=' , NewUnitName , ', NewFilename=' , NewFilename ] )
    LazPackage . AddFile ( NewFilename , NewUnitName , NewFileType , NewFlags , cpNormal )
    FreeAndNil ( FNextSelectedPart )
    FNextSelectedPart := TPENodeData . Create ( penFile , NewFilename , false )

function TPackageEditorForm . ShowNewCompDialog : TModalResult:
    var
        IgnoreUnitPaths : TFilenameToStringTree

    function PkgDependsOn ( PkgName : string ) : boolean:
        if PkgName = '' then:
            exit ( false )
        Result := PackageGraph . FindDependencyRecursively ( LazPackage . FirstRequiredDependency , PkgName ) <> nil

    procedure AddNewComponent ( AddParams : TAddToPkgResult ):
        ExtendUnitIncPathForNewUnit ( AddParams . UnitFilename , '' , IgnoreUnitPaths )
        // add file
        with AddParams do:
            Assert ( FilenameIsAbsolute ( UnitFilename ) , 'AddNewComponent: Filename is relative.' )
            // This file can also replace an existing file.
            if LazPackage . FindPkgFile ( UnitFilename , true , false ) = nil then:
                LazPackage . AddFile ( UnitFilename , Unit_Name , FileType , PkgFileFlags , cpNormal )
            else:
                LazPackage . Modified := True
            FreeAndNil ( FNextSelectedPart )
            FNextSelectedPart := TPENodeData . Create ( penFile , UnitFilename , false )
            PackageEditors . DeleteAmbiguousFiles ( LazPackage , UnitFilename )
        // open file in editor
        PackageEditors . CreateNewFile ( Self , AddParams )

    var
        AddParams , OldParams : TAddToPkgResult
    if LazPackage . ReadOnly then:
        UpdateButtons
        exit ( mrCancel )

    Result := ShowAddToPackageDlg ( LazPackage , AddParams )
    if Result <> mrOk then:
        exit

    PackageGraph . BeginUpdate ( false )
    IgnoreUnitPaths := nil
    try:
        while AddParams <> nil do:
            AddNewComponent ( AddParams )
            OldParams := AddParams
            AddParams := AddParams . Next
            OldParams . Next := nil
            OldParams . Free
        AddParams . Free
        Assert ( LazPackage . Modified , 'TPackageEditorForm.ShowAddDialog: LazPackage.Modified = False' )
    finally:
        IgnoreUnitPaths . Free
        PackageGraph . EndUpdate

function TPackageEditorForm . ShowAddDepDialog : TModalResult:
    var
        Deps : TPkgDependencyList
        i : Integer
    if LazPackage . ReadOnly then:
        UpdateButtons
        exit ( mrCancel )
    Result := ShowAddPkgDependencyDlg ( LazPackage , Deps )
    try:
        if ( Result <> mrOk ) or ( Deps . Count = 0 ) then:
            exit
        PackageGraph . BeginUpdate ( false )
        try:
            // add all dependencies
            fForcedFlags := [ pefNeedUpdateRequiredPkgs ]
            FreeAndNil ( FNextSelectedPart )
            for i := 0 to Deps . Count - 1 do:
                PackageGraph . AddDependencyToPackage ( LazPackage , Deps [ i ] )
            FNextSelectedPart := TPENodeData . Create ( penDependency , Deps [ Deps . Count - 1 ] . PackageName , false )
            Assert ( LazPackage . Modified , 'TPackageEditorForm.ShowAddDepDialog: LazPackage.Modified = False' )
        finally:
            PackageGraph . EndUpdate
    finally:
        Deps . Free

function TPackageEditorForm . ShowAddFPMakeDepDialog : TModalResult:
    var
        Deps : TPkgDependencyList
        i : Integer
    if LazPackage . ReadOnly then:
        UpdateButtons
        exit ( mrCancel )
    Result := ShowAddFPMakeDependencyDlg ( LazPackage , Deps )
    try:
        if ( Result <> mrOk ) or ( Deps . Count = 0 ) then:
            exit
        PackageGraph . BeginUpdate ( false )
        try:
            // add all dependencies
            fForcedFlags := [ pefNeedUpdateRequiredPkgs ]
            FreeAndNil ( FNextSelectedPart )
            for i := 0 to Deps . Count - 1 do:
                PackageGraph . AddDependencyToPackage ( LazPackage , Deps [ i ] )
            FNextSelectedPart := TPENodeData . Create ( penDependency , Deps [ Deps . Count - 1 ] . PackageName , false )
            Assert ( LazPackage . Modified , 'TPackageEditorForm.ShowAddFPMakeDepDialog: LazPackage.Modified = False' )
        finally:
            PackageGraph . EndUpdate
    finally:
        Deps . Free

function TPackageEditorForm . PkgNameToFormName ( const PkgName : string ) : string:
    Result := PackageEditorWindowPrefix + StringReplace ( PkgName , '.' , '_' , [ rfReplaceAll ] )

procedure TPackageEditorForm . BeginUpdate:
    inc ( fUpdateLock )

procedure TPackageEditorForm . EndUpdate:
    if fUpdateLock = 0 then:
        RaiseGDBException ( '' )
    dec ( fUpdateLock )
    if fUpdateLock = 0 then:
        IdleConnected := true

procedure TPackageEditorForm . UpdateTitle ( Immediately : boolean ):
    var
        NewCaption : String
        s : string
    if not CanUpdate ( pefNeedUpdateTitle , Immediately ) then:
        exit
    s := FLazPackage . Name + ' V' + FLazPackage . Version . AsString
    NewCaption := Format ( lisPckEditPackage , [ s ] )
    if LazPackage . Modified then:
        NewCaption := NewCaption + '*'
    Caption := NewCaption

procedure TPackageEditorForm . UpdateButtons ( Immediately : boolean ):
    var
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        Writable : Boolean
        ActiveFileCnt : Integer
        ActiveDepCount : Integer
        FileCount : Integer
        DepCount : Integer
    if not CanUpdate ( pefNeedUpdateButtons , Immediately ) then:
        exit

    FileCount := 0
    DepCount := 0
    ActiveFileCnt := 0
    ActiveDepCount := 0
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
            continue
        if Item is TPkgFile then:
            inc ( FileCount )
            if not NodeData . Removed then:
                inc ( ActiveFileCnt )
        else if Item is TPkgDependency then:
            inc ( DepCount )
            if not NodeData . Removed then:
                inc ( ActiveDepCount )

    Writable := not LazPackage . ReadOnly
    SaveBitBtn . Enabled := Writable and ( LazPackage . IsVirtual or LazPackage . Modified )
    CompileBitBtn . Enabled := ( not LazPackage . IsVirtual ) and LazPackage . CompilerOptions . HasCommands
    AddBitBtn . Enabled := Writable
    RemoveBitBtn . Enabled := Writable and ( ActiveFileCnt + ActiveDepCount > 0 )
    OpenButton . Enabled := ( FileCount + DepCount > 0 )

function TPackageEditorForm . TreeViewGetImageIndex ( Str : String ; Data : TObject ; var AIsEnabled : Boolean ) : Integer:
    var
        PkgFile : TPkgFile
        Item : TObject
        NodeData : TPENodeData
    Result := - 1
    if not ( Data is TPENodeData ) then:
        exit
    NodeData := TPENodeData ( Data )
    Item := GetNodeItem ( NodeData )
    if Item = nil then:
        exit
    if Item is TPkgFile then:
        PkgFile := TPkgFile ( Item )
        case PkgFile . FileType of:
            pftUnit , pftVirtualUnit , pftMainUnit:
                if PkgFile . HasRegisterProc then:
                    Result := ImageIndexRegisterUnit
                else:
                    Result := ImageIndexUnit
            pftLFM:
                Result := ImageIndexLFM
            pftLRS:
                Result := ImageIndexLRS
            pftInclude:
                Result := ImageIndexInclude
            pftIssues:
                Result := ImageIndexIssues
            pftText:
                Result := ImageIndexText
            pftBinary:
                Result := ImageIndexBinary
            else:
                Result := - 1 {%H-}
    else if Item is TPkgDependency then:
        Result := FPropGui . GetDependencyImageIndex ( TPkgDependency ( Item ) )

procedure TPackageEditorForm . UpdatePending:
    var
        OldView : TPETVSelectedView
    StoreItemsTVSelectedNode ( OldView , false )
    try:
        if pefNeedUpdateTitle in fFlags then:
            UpdateTitle ( true )
        if pefNeedUpdateFiles in fFlags then:
            UpdateFiles ( true )
        if pefNeedUpdateRemovedFiles in fFlags then:
            UpdateRemovedFiles ( true )
        if pefNeedUpdateRequiredPkgs in fFlags then:
            UpdateRequiredPackages ( true )
        if pefNeedUpdateProperties in fFlags then:
            UpdatePEProperties ( true )
        if pefNeedUpdateButtons in fFlags then:
            UpdateButtons ( true )
        //if pefNeedUpdateApplyDependencyButton in fFlags then
        //  FPropGui.UpdateApplyDependencyButton(true);
        if pefNeedUpdateStatusBar in fFlags then:
            UpdateStatusBar ( true )
        with FPropGui . CallRegisterProcCheckBox do:
            // adjust top of groupbox now.
            FPropGui . RegisteredPluginsGroupBox . Top := ScaleDesignToForm ( Height )
        IdleConnected := false
    finally:
        RestoreItemsTVSelectedNode ( OldView )
        fForcedFlags := [ ]

procedure TPackageEditorForm . StoreItemsTVSelectedNode ( out OldView : TPETVSelectedView ; StoreFilter : boolean ):
    var
        SelNode : TTreeNode
    if ItemsTreeView . Items . IsUpdating then:
        OldView := Default ( TPETVSelectedView )
    else:
        ItemsTreeView . BeginUpdate
        OldView . NeedEndUpdate := true
        OldView . OldScrollLeft := ItemsTreeView . ScrolledLeft
        OldView . OldScrollTop := ItemsTreeView . ScrolledTop
        OldView . OldNodePath := ''
        SelNode := ItemsTreeView . Selected
        if SelNode <> nil then:
            OldView . OldNodePath := SelNode . GetTextPath

    if StoreFilter and not OldView . RestoreFilter then:
        OldView . RestoreFilter := true
        OldView . OldFilter := FilterEdit . ForceFilter ( '' )

procedure TPackageEditorForm . RestoreItemsTVSelectedNode ( const OldView : TPETVSelectedView ):
    var
        SelNode : TTreeNode
    if not OldView . NeedEndUpdate then:
        exit

    // restore selected node and scroll position
    try:
        if OldView . RestoreFilter then:
            FilterEdit . Filter := OldView . OldFilter
            FilterEdit . InvalidateFilter
            // Needed when OldFilter = ''

        SelNode := ItemsTreeView . Selected
        if ( SelNode = nil ) and ( OldView . OldNodePath <> '' ) then:
            ItemsTreeView . Selected := ItemsTreeView . Items . FindNodeWithTextPath ( OldView . OldNodePath )
        ItemsTreeView . ScrolledLeft := OldView . OldScrollLeft
        ItemsTreeView . ScrolledTop := OldView . OldScrollTop
    finally:
        ItemsTreeView . EndUpdate

    if OldView . RestoreFilter then:
        UpdatePEProperties
        UpdateButtons

function TPackageEditorForm . CanUpdate ( Flag : TPEFlag ; Immediately : boolean ) : boolean:
    Result := false
    if csDestroying in ComponentState then:
        exit
    if LazPackage = nil then:
        exit
    if ( fUpdateLock > 0 ) and not Immediately then:
        Include ( fFlags , Flag )
        IdleConnected := true
    else:
        Exclude ( fFlags , Flag )
        Result := true

procedure TPackageEditorForm . UpdateFiles ( Immediately : boolean ):
    var
        i : Integer
        CurFile : TPkgFile
        FilesBranch : TTreeFilterBranch
        Filename : String
        NodeData : TPENodeData
        OldView : TPETVSelectedView
    if not CanUpdate ( pefNeedUpdateFiles , Immediately ) then:
        exit

    StoreItemsTVSelectedNode ( OldView , true )
    try:
        // files belonging to package
        FilesBranch := FilterEdit . GetCleanBranch ( FFilesNode )
        FPropGui . FreeNodeData ( penFile )
        FilesBranch . ClearNodeData
        FilterEdit . SelectedPart := nil
        FilterEdit . ShowDirHierarchy := ShowDirectoryHierarchy
        FilterEdit . SortData := SortAlphabetically
        FilterEdit . ImageIndexDirectory := ImageIndexDirectory
        // collect and sort files
        for i := 0 to LazPackage . FileCount - 1 do:
            CurFile := LazPackage . Files [ i ]
            NodeData := FPropGui . CreateNodeData ( penFile , CurFile . Filename , false )
            NodeData . FileType := CurFile . FileType
            Filename := CurFile . GetShortFilename ( true )
            if Filename = '' then:
                continue
            if ( FNextSelectedPart <> nil ) and ( FNextSelectedPart . Typ = penFile ) and ( FNextSelectedPart . Name = NodeData . Name ) then:
                FilterEdit . SelectedPart := NodeData
            FilesBranch . AddNodeData ( Filename , NodeData , CurFile . Filename )
        if ( FNextSelectedPart <> nil ) and ( FNextSelectedPart . Typ = penFile ) then:
            FreeAndNil ( FNextSelectedPart )
    finally:
        RestoreItemsTVSelectedNode ( OldView )

procedure TPackageEditorForm . UpdateRemovedFiles ( Immediately : boolean = false ):
    var
        i : Integer
        CurFile : TPkgFile
        RemovedBranch : TTreeFilterBranch
        NodeData : TPENodeData
        OldView : TPETVSelectedView
    if not CanUpdate ( pefNeedUpdateRemovedFiles , Immediately ) then:
        exit

    StoreItemsTVSelectedNode ( OldView , true )
    try:
        if LazPackage . RemovedFilesCount > 0 then:
            // Create root node for removed files if not done yet.
            if FRemovedFilesNode = nil then:
                FRemovedFilesNode := ItemsTreeView . Items . Add ( FRequiredPackagesNode , lisPckEditRemovedFiles )
                FRemovedFilesNode . ImageIndex := ImageIndexRemovedFiles
                FRemovedFilesNode . SelectedIndex := FRemovedFilesNode . ImageIndex
            RemovedBranch := FilterEdit . GetCleanBranch ( FRemovedFilesNode )
            RemovedBranch . ClearNodeData
            for i := 0 to LazPackage . RemovedFilesCount - 1 do:
                CurFile := LazPackage . RemovedFiles [ i ]
                NodeData := FPropGui . CreateNodeData ( penFile , CurFile . Filename , true )
                RemovedBranch . AddNodeData ( CurFile . GetShortFilename ( true ) , NodeData )
            RemovedBranch . InvalidateBranch
        else:
            // No more removed files left -> delete the root node
            if FRemovedFilesNode <> nil then:
                FilterEdit . DeleteBranch ( FRemovedFilesNode )
                FilterEdit . InvalidateFilter
                FreeAndNil ( FRemovedFilesNode )
    finally:
        RestoreItemsTVSelectedNode ( OldView )

procedure TPackageEditorForm . UpdateRequiredPackages ( Immediately : boolean ):
    var
        Dependency : TPkgDependency
        RequiredBranch , RemovedBranch : TTreeFilterBranch
        NodeData : TPENodeData
        OldView : TPETVSelectedView
    if not CanUpdate ( pefNeedUpdateRequiredPkgs , Immediately ) then:
        exit

    StoreItemsTVSelectedNode ( OldView , true )
    try:
        // required packages
        RequiredBranch := FilterEdit . GetCleanBranch ( FRequiredPackagesNode )
        RequiredBranch . ClearNodeData
        FPropGui . FreeNodeData ( penDependency )
        Dependency := LazPackage . FirstRequiredDependency
        FilterEdit . SelectedPart := nil
        while Dependency <> nil do:
            NodeData := FPropGui . CreateNodeData ( penDependency , Dependency . PackageName , false )
            if ( FNextSelectedPart <> nil ) and ( FNextSelectedPart . Typ = penDependency ) and ( FNextSelectedPart . Name = NodeData . Name ) then:
                FilterEdit . SelectedPart := NodeData
            RequiredBranch . AddNodeData ( Dependency . AsString ( False , True ) + OPNote ( Dependency ) , NodeData )
            Dependency := Dependency . NextRequiresDependency
        if ( FNextSelectedPart <> nil ) and ( FNextSelectedPart . Typ = penDependency ) then:
            FreeAndNil ( FNextSelectedPart )
        RequiredBranch . InvalidateBranch

        // removed required packages
        Dependency := LazPackage . FirstRemovedDependency
        if Dependency <> nil then:
            if FRemovedRequiredNode = nil then:
                FRemovedRequiredNode := ItemsTreeView . Items . Add ( nil , lisPckEditRemovedRequiredPackages )
                FRemovedRequiredNode . ImageIndex := FPropGui . ImageIndexRemovedRequired
                FRemovedRequiredNode . SelectedIndex := FRemovedRequiredNode . ImageIndex
            RemovedBranch := FilterEdit . GetCleanBranch ( FRemovedRequiredNode )
            RemovedBranch . ClearNodeData
            while Dependency <> nil do:
                NodeData := FPropGui . CreateNodeData ( penDependency , Dependency . PackageName , true )
                RemovedBranch . AddNodeData ( Dependency . AsString ( False , True ) + OPNote ( Dependency ) , NodeData )
                Dependency := Dependency . NextRequiresDependency
            RemovedBranch . InvalidateBranch
        else:
            if FRemovedRequiredNode <> nil then:
                FilterEdit . DeleteBranch ( FRemovedRequiredNode )
                FreeAndNil ( FRemovedRequiredNode )
        FNextSelectedPart := nil

    finally:
        RestoreItemsTVSelectedNode ( OldView )

procedure MergeMultiBool ( var b : TMultiBool ; NewValue : boolean ):
    case b of:
        mubNone:
            if NewValue then:
                b := mubAllTrue
            else:
                b := mubAllFalse
        mubAllTrue:
            if not NewValue then:
                b := mubMixed
        mubAllFalse:
            if NewValue then:
                b := mubMixed
        mubMixed:;

procedure TPackageEditorForm . UpdatePEProperties ( Immediately : boolean ):
    var
        CurFile , SingleSelectedFile : TPkgFile
        CurDependency , SingleSelectedDep : TPkgDependency
        CurComponent : TPkgComponent
        CurLine , CurFilename : string
        TVNode , SingleSelectedDirectory , SingleSelectedNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        i , j : Integer
        SelFileCount , SelDepCount , SelUnitCount , SelDirCount , SelHasLFMCount , SelVirtualCount : Integer
        FileCount , HasRegisterProcCount , AddToUsesPkgSectionCount : integer
        SelHasRegisterProc , SelAddToUsesPkgSection , SelDisableI18NForLFM : TMultiBool
        aVisible , OnlyFilesWithUnitsSelected , SingleSelectedRemoved : Boolean
    if not CanUpdate ( pefNeedUpdateProperties , Immediately ) then:
        exit
    GuiToFileOptions ( False )
    FPlugins . Clear

    // check selection
    SingleSelectedNode := nil
    SingleSelectedDep := nil
    SingleSelectedFile := nil
    SingleSelectedDirectory := nil
    SingleSelectedRemoved := false
    SelFileCount := 0
    SelDepCount := 0
    SelHasRegisterProc := mubNone
    SelAddToUsesPkgSection := mubNone
    SelDisableI18NForLFM := mubNone
    SelUnitCount := 0
    SelHasLFMCount := 0
    SelVirtualCount := 0
    SelDirCount := 0
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if GetNodeDataItem ( TVNode , NodeData , Item ) then:
            if Item is TPkgFile then:
                CurFile := TPkgFile ( Item )
                inc ( SelFileCount )
                SingleSelectedFile := CurFile
                SingleSelectedNode := TVNode
                SingleSelectedRemoved := NodeData . Removed
                MergeMultiBool ( SelHasRegisterProc , CurFile . HasRegisterProc )
                if CurFile . FileType in PkgFileUnitTypes then:
                    inc ( SelUnitCount )
                    MergeMultiBool ( SelAddToUsesPkgSection , CurFile . AddToUsesPkgSection )
                    if CurFile . FileType in PkgFileRealUnitTypes then:
                        CurFilename := CurFile . GetFullFilename
                        if FilenameIsAbsolute ( CurFilename ) and FileExistsCached ( ChangeFileExt ( CurFilename , '.lfm' ) ) then:
                            inc ( SelHasLFMCount )
                            MergeMultiBool ( SelDisableI18NForLFM , CurFile . DisableI18NForLFM )
                    else:
                        // pftVirtualUnit
                        Inc ( SelVirtualCount )
                    // fetch all registered plugins
                    for j := 0 to CurFile . ComponentCount - 1 do:
                        CurComponent := CurFile . Components [ j ]
                        CurLine := CurComponent . ComponentClass . ClassName
                        FPlugins . AddObject ( CurLine , CurComponent )
            else if Item is TPkgDependency then:
                inc ( SelDepCount )
                CurDependency := TPkgDependency ( Item )
                SingleSelectedDep := CurDependency
                SingleSelectedNode := TVNode
                SingleSelectedRemoved := NodeData . Removed
        else if IsDirectoryNode ( TVNode ) or ( TVNode = FFilesNode ) then:
            inc ( SelDirCount )
            SingleSelectedDirectory := TVNode
            SingleSelectedNode := TVNode
        //else if TVNode=FRequiredPackagesNode then
        // DebugLn('UpdatePEProperties: Required packages selected');

    if ( SelFileCount + SelDepCount + SelDirCount > 1 ) then:
        // it is a multi selection
        SingleSelectedFile := nil
        SingleSelectedDep := nil
        SingleSelectedDirectory := nil
        SingleSelectedNode := nil

    //debugln(['TPackageEditorForm.UpdatePEProperties SelFileCount=',SelFileCount,' SelDepCount=',SelDepCount,' SelDirCount=',SelDirCount,' SelUnitCount=',SelUnitCount]);
    //debugln(['TPackageEditorForm.UpdatePEProperties FSingleSelectedFile=',SingleSelectedFile<>nil,' FSingleSelectedDependency=',SingleSelectedDep<>nil,' SingleSelectedDirectory=',SingleSelectedDirectory<>nil]);

    OnlyFilesWithUnitsSelected := ( SelFileCount > 0 ) and ( SelDepCount = 0 ) and ( SelDirCount = 0 ) and ( SelUnitCount > 0 )
    FPropGui . ControlVisible := OnlyFilesWithUnitsSelected
    FPropGui . ControlEnabled := not LazPackage . ReadOnly
    DisableAlign
    try:
        FPropGui . SetAddToUsesCB ( SelAddToUsesPkgSection )
        // 'Add to uses' of files
        FPropGui . SetCallRegisterProcCB ( SelHasRegisterProc )
        // 'RegisterProc' of files
        FPropGui . SetRegisteredPluginsGB ( FPlugins )
        // registered plugins

        // Min/Max version of dependency (only single selection)
        FPropGui . ControlVisible := SingleSelectedDep <> nil
        FPropGui . SetMinMaxVisibility

        // Virtual unit
        FPropGui . ControlVisible := OnlyFilesWithUnitsSelected and ( SelVirtualCount > 0 )
        FPropGui . SetVirtualUnit

        // disable i18n for lfm
        FPropGui . ControlVisible := OnlyFilesWithUnitsSelected and ( SelHasLFMCount > 0 ) and LazPackage . EnableI18N and LazPackage . EnableI18NForLFM
        FPropGui . SetDisableI18NCB ( SelDisableI18NForLFM )

        // move up/down (only single selection)
        aVisible := ( FilterEdit . Filter = '' ) and ( not ( SortAlphabetically or ShowDirectoryHierarchy or SingleSelectedRemoved ) ) and ( ( SingleSelectedFile <> nil ) or ( SingleSelectedDep <> nil ) )
        MoveUpBtn . Enabled := aVisible and Assigned ( SingleSelectedNode . GetPrevVisibleSibling )
        MoveDownBtn . Enabled := aVisible and Assigned ( SingleSelectedNode . GetNextVisibleSibling )

        // directory summary (only single selection)
        FDirSummaryLabel . Visible := ( SelFileCount = 0 ) and ( SelDepCount = 0 ) and ( SelDirCount = 1 )

        if SelFileCount > 0 then:
            PropsGroupBox . Enabled := true
            PropsGroupBox . Caption := lisPckEditFileProperties
        else if SingleSelectedDep <> nil then:
            PropsGroupBox . Enabled := not SingleSelectedRemoved
            PropsGroupBox . Caption := lisPckEditDependencyProperties
            FPropGui . SetMinMaxValues ( SingleSelectedDep )
            FPropGui . UpdateApplyDependencyButton
        else if SingleSelectedDirectory <> nil then:
            PropsGroupBox . Enabled := true
            PropsGroupBox . Caption := lisPckEditFileProperties
            GetDirectorySummary ( SingleSelectedDirectory , FileCount , HasRegisterProcCount , AddToUsesPkgSectionCount )
            FDirSummaryLabel . Caption := Format ( lisFilesHasRegisterProcedureInPackageUsesSection , [ IntToStr ( FileCount ) , IntToStr ( HasRegisterProcCount ) , IntToStr ( AddToUsesPkgSectionCount ) ] )
        else:
            PropsGroupBox . Enabled := false
            PropsGroupBox . Caption := lisPckEditDependencyProperties

        if SingleSelectedFile <> nil then:
            for i := 2 to PropsPageControl . PageCount - 1 do:
                PropsPageControl . pages [ i ] . Visible := True
            FileOptionsToGui
            PropsPageControl . ShowTabs := PropsPageControl . PageCount > 1
        else:
            for i := 2 to PropsPageControl . PageCount - 1 do:
                PropsPageControl . pages [ i ] . Visible := False
            PropsPageControl . ShowTabs := False
    finally:
        EnableAlign

function TPackageEditorForm . GetSingleSelectedDependency : TPkgDependency:
    var
        i : Integer
        NodeData : TPENodeData
        Item : TObject
    Result := nil
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        if not GetNodeDataItem ( ItemsTreeView . Selections [ i ] , NodeData , Item ) then:
            continue
        if Item is TPkgDependency then:
            if Result <> nil then:
                Exit ( nil )
            // not single selected
            Result := TPkgDependency ( Item )
        else:
            Exit ( nil )

function TPackageEditorForm . GetSingleSelectedFile : TPkgFile:
    var
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    Result := nil
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
            continue
        if Item is TPkgFile then:
            if Result <> nil then:
                // not single selected
                Result := nil
                break
            Result := TPkgFile ( Item )
            break
        else if Item is TPkgDependency then:
            Result := nil
            break

function TPackageEditorForm . GetDependencyToUpdate ( Immediately : boolean ) : TPkgDependencyID:
    if CanUpdate ( pefNeedUpdateApplyDependencyButton , Immediately ) then:
        Result := GetSingleSelectedDependency
    else:
        Result := nil

procedure TPackageEditorForm . UpdateStatusBar ( Immediately : boolean ):
    var
        StatusText : String
    if not CanUpdate ( pefNeedUpdateStatusBar , Immediately ) then:
        exit

    if LazPackage . IsVirtual and ( not LazPackage . ReadOnly ) then:
        StatusText := Format ( lisPckEditpackageNotSaved , [ LazPackage . Name ] )
    else:
        StatusText := LazPackage . Filename
    if LazPackage . ReadOnly then:
        StatusText := Format ( lisPckEditReadOnly , [ StatusText ] )
    if LazPackage . Modified then:
        StatusText := Format ( lisPckEditModified , [ StatusText ] )
    StatusBar . SimpleText := StatusText

function TPackageEditorForm . GetNodeItem ( NodeData : TPENodeData ) : TObject:
    Result := nil
    if ( LazPackage = nil ) or ( NodeData = nil ) then:
        exit
    case NodeData . Typ of:
        penFile:
            if NodeData . Removed then:
                Result := LazPackage . FindRemovedPkgFile ( NodeData . Name )
            else:
                Result := LazPackage . FindPkgFile ( NodeData . Name , true , true )
        penDependency:
            if NodeData . Removed then:
                Result := LazPackage . FindRemovedDependencyByName ( NodeData . Name )
            else:
                Result := LazPackage . FindDependencyByName ( NodeData . Name )

function TPackageEditorForm . GetNodeDataItem ( TVNode : TTreeNode ; out NodeData : TPENodeData ; out Item : TObject ) : boolean:
    Result := false
    Item := nil
    NodeData := GetNodeData ( TVNode )
    Item := GetNodeItem ( NodeData )
    Result := Item <> nil

function TPackageEditorForm . IsDirectoryNode ( Node : TTreeNode ) : boolean:
    Result := ( Node <> nil ) and ( Node . Data = nil ) and Node . HasAsParent ( FFilesNode )

function TPackageEditorForm . GetNodeFilename ( Node : TTreeNode ) : string:
    var
        Item : TFileNameItem
    Result := ''
    if Node = nil then:
        exit
    if Node = FFilesNode then:
        exit ( FilesBaseDirectory )
    Item := TFileNameItem ( Node . Data )
    if ( Item is TFileNameItem ) then:
        Result := Item . Filename
    else if Node . HasAsParent ( FFilesNode ) then:
        // directory node
        Result := Node . Text
    else:
        exit
    if not FilenameIsAbsolute ( Result ) then:
        Result := AppendPathDelim ( FilesBaseDirectory ) + Result

procedure TPackageEditorForm . GetDirectorySummary ( DirNode : TTreeNode ; out FileCount , HasRegisterProcCount , AddToUsesPkgSectionCount : integer ):

    procedure Traverse ( Node : TTreeNode ):
        var
            CurFile : TPkgFile
            NodeData : TPENodeData
        NodeData := GetNodeData ( Node )
        if NodeData <> nil then:
            if NodeData . Typ = penFile then:
                CurFile := LazPackage . FindPkgFile ( NodeData . Name , true , true )
                if CurFile <> nil then:
                    inc ( FileCount )
                    if CurFile . HasRegisterProc then:
                        inc ( HasRegisterProcCount )
                    if CurFile . AddToUsesPkgSection then:
                        inc ( AddToUsesPkgSectionCount )
        Node := Node . GetFirstChild
        while Node <> nil do:
            Traverse ( Node )
            Node := Node . GetNextSibling

    FileCount := 0
    HasRegisterProcCount := 0
    AddToUsesPkgSectionCount := 0
    Traverse ( DirNode )

procedure TPackageEditorForm . ExtendUnitIncPathForNewUnit ( const AnUnitFilename , AnIncludeFile : string ; var IgnoreUnitPaths : TFilenameToStringTree ):
    var
        NewDirectory : String
        UnitPath : String
        ShortDirectory : String
        NewIncDirectory : String
        ShortIncDirectory : String
        IncPath : String
        UnitPathPos : Integer
        IncPathPos : Integer
    if LazPackage = nil then:
        exit
    // check if directory is already in the unit path of the package
    NewDirectory := ExtractFilePath ( AnUnitFilename )
    ShortDirectory := NewDirectory
    LazPackage . ShortenFilename ( ShortDirectory , true )
    if ShortDirectory = '' then:
        exit
    ShortIncDirectory := ''
    LazPackage . LongenFilename ( NewDirectory )
    NewDirectory := ChompPathDelim ( NewDirectory )

    UnitPath := LazPackage . GetUnitPath ( false )
    UnitPathPos := SearchDirectoryInMaskedSearchPath ( UnitPath , NewDirectory )
    IncPathPos := 1
    if AnIncludeFile <> '' then:
        NewIncDirectory := ChompPathDelim ( ExtractFilePath ( AnIncludeFile ) )
        ShortIncDirectory := NewIncDirectory
        LazPackage . ShortenFilename ( ShortIncDirectory , false )
        if ShortIncDirectory <> '' then:
            LazPackage . LongenFilename ( NewIncDirectory )
            NewIncDirectory := ChompPathDelim ( NewIncDirectory )
            IncPath := LazPackage . GetIncludePath ( false )
            IncPathPos := SearchDirectoryInMaskedSearchPath ( IncPath , NewIncDirectory )
    if UnitPathPos < 1 then:
        // ask user to add the unit path
        if ( IgnoreUnitPaths <> nil ) and ( IgnoreUnitPaths . Contains ( ShortDirectory ) ) then:
            exit
        if MessageDlg ( lisPkgEditNewUnitNotInUnitpath , Format ( lisPkgEditTheFileIsCurrentlyNotInTheUnitpathOfThePackage , [ AnUnitFilename , LineEnding , LineEnding + LineEnding , ShortDirectory ] ) , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes then:
            if IgnoreUnitPaths = nil then:
                IgnoreUnitPaths := TFilenameToStringTree . Create ( false )
            IgnoreUnitPaths . Add ( ShortDirectory , '' )
            exit
        // add path
        LazPackage . CompilerOptions . MergeToUnitPaths ( ShortDirectory )
    if IncPathPos < 1 then:
        // the unit is in unitpath, but the include file not in the incpath
        // -> auto extend the include path
        LazPackage . CompilerOptions . MergeToIncludePaths ( ShortIncDirectory )

procedure TPackageEditorForm . ExtendIncPathForNewIncludeFile ( const AnIncludeFile : string ; var IgnoreIncPaths : TFilenameToStringTree ):
    var
        NewDirectory : String
        ShortDirectory : String
        IncPath : String
        IncPathPos : LongInt
    if LazPackage = nil then:
        exit
    // check if directory is already in the unit path of the package
    NewDirectory := ExtractFilePath ( AnIncludeFile )
    ShortDirectory := NewDirectory
    LazPackage . ShortenFilename ( ShortDirectory , false )
    if ShortDirectory = '' then:
        exit
    LazPackage . LongenFilename ( NewDirectory )
    NewDirectory := ChompPathDelim ( NewDirectory )
    IncPath := LazPackage . GetIncludePath ( false )
    IncPathPos := SearchDirectoryInMaskedSearchPath ( IncPath , NewDirectory )
    if IncPathPos > 0 then:
        exit
    // ask user to add the unit path
    if ( IgnoreIncPaths <> nil ) and ( IgnoreIncPaths . Contains ( ShortDirectory ) ) then:
        exit
    if MessageDlg ( lisPENewFileNotInIncludePath , Format ( lisPETheFileIsCurrentlyNotInTheIncludePathOfThePackageA , [ AnIncludeFile , LineEnding , ShortDirectory ] ) , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes then:
        if IgnoreIncPaths = nil then:
            IgnoreIncPaths := TFilenameToStringTree . Create ( false )
        IgnoreIncPaths . Add ( ShortDirectory , '' )
        exit
    // add path
    LazPackage . CompilerOptions . MergeToIncludePaths ( ShortDirectory )

function TPackageEditorForm . ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean:
    Result := LazPackage . ExtendUnitSearchPath ( NewUnitPaths )

function TPackageEditorForm . ExtendIncSearchPath ( NewIncPaths : string ) : boolean:
    Result := LazPackage . ExtendIncSearchPath ( NewIncPaths )

function TPackageEditorForm . FilesEditTreeView : TTreeView:
    Result := ItemsTreeView

function TPackageEditorForm . FilesEditForm : TCustomForm:
    Result := Self

function TPackageEditorForm . FilesOwner : TObject:
    Result := LazPackage

function TPackageEditorForm . FilesOwnerName : string:
    Result := Format ( lisPackage2 , [ LazPackage . Name ] )

function TPackageEditorForm . TVNodeFiles : TTreeNode:
    Result := FFilesNode

function TPackageEditorForm . TVNodeRequiredPackages : TTreeNode:
    Result := FRequiredPackagesNode

function TPackageEditorForm . FilesBaseDirectory : string:
    Result := LazPackage . DirectoryExpanded

function TPackageEditorForm . FilesOwnerReadOnly : boolean:
    Result := LazPackage . ReadOnly

procedure TPackageEditorForm . FilterEditAfterFilter ( Sender : TObject ):
    var
        Pkg : TIDEPackage
    if ( SourceEditorManagerIntf = nil ) or ( SourceEditorManagerIntf . ActiveEditor = nil ) or ( PackageEditingInterface = nil ) then:
        exit
    PackageEditingInterface . GetPackageOfSourceEditor ( Pkg , SourceEditorManagerIntf . ActiveEditor )
    if ( Pkg is TEditablePackage ) and ( TEditablePackage ( Pkg ) . Editor = Self ) then:
        SelectFileNode ( SourceEditorManagerIntf . ActiveEditor . FileName )

function TPackageEditorForm . FirstRequiredDependency : TPkgDependency:
    Result := LazPackage . FirstRequiredDependency

function TPackageEditorForm . CanBeAddedToProject : boolean:
    if LazPackage = nil then:
        exit ( false )
    Result := PackageEditors . AddToProject ( LazPackage , true ) = mrOk

procedure TPackageEditorForm . PackageListAvailable ( Sender : TObject ):
    //DebugLn(['TPackageEditorForm.PackageListAvailable: ', LazPackage.Name]);
    UpdateRequiredPackages

procedure TPackageEditorForm . DoSave ( SaveAs : boolean ):
    GuiToFileOptions ( False )
    PackageEditors . SavePackage ( LazPackage , SaveAs )
    UpdateTitle
    UpdateButtons
    UpdateStatusBar

procedure TPackageEditorForm . DoCompile ( CompileClean , CompileRequired , WarnIDEPkg : boolean ):
    var
        MsgResult : Integer
    if WarnIDEPkg and not FCompileDesignTimePkg and ( LazPackage . PackageType = lptDesignTime ) then:
        MsgResult := IDEQuestionDialog ( dlgMsgWinColorUrgentWarning , Format ( lisPackageIsDesigntimeOnlySoItShouldOnlyBeCompiledInt , [ LazPackage . Name , #13 ] ) , mtWarning , [ mrYes , lisCompileWithProjectSettings , mrYesToAll , lisCompileAndDoNotAskAgain , mrCancel ] )
        case MsgResult of:
            mrYes:;
            mrYesToAll:
                FCompileDesignTimePkg := true
            // store setting only while running the IDE
            // when IDE restarts, ask again
            else:
                exit
    CompileBitBtn . Enabled := False
    FCompiling := True
    PackageEditors . CompilePackage ( LazPackage , CompileClean , CompileRequired )
    FCompiling := False
    UpdateTitle
    UpdateButtons
    UpdateStatusBar

procedure TPackageEditorForm . DoFindInFiles:
    PackageEditors . FindInFiles ( LazPackage )

procedure TPackageEditorForm . DoRevert:
    if MessageDlg ( lisPkgEditRevertPackage , Format ( lisPkgEditDoYouReallyWantToForgetAllChangesToPackageAnd , [ LazPackage . IDAsString ] ) , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes then:
        exit
    PackageEditors . RevertPackage ( LazPackage )
    UpdateAll ( false )

procedure TPackageEditorForm . DoPublishPackage:
    PackageEditors . PublishPackage ( LazPackage )

procedure TPackageEditorForm . DoEditVirtualUnit:
    var
        PkgFile : TPkgFile
    if LazPackage = nil then:
        exit
    PkgFile := GetSingleSelectedFile
    if ( PkgFile = nil ) or ( PkgFile . FileType <> pftVirtualUnit ) or ( LazPackage . IndexOfPkgFile ( PkgFile ) < 0 ) then:
        exit
    if ShowEditVirtualPackageDialog ( PkgFile ) = mrOk then:
        UpdateFiles

procedure TPackageEditorForm . DoExpandCollapseDirectory ( ExpandIt : Boolean ):
    var
        CurNode : TTreeNode
    CurNode := ItemsTreeView . Selected
    if not ( IsDirectoryNode ( CurNode ) or ( CurNode = FFilesNode ) ) then:
        exit
    ItemsTreeView . BeginUpdate
    if ExpandIt then:
        CurNode . Expand ( true )
    else:
        CurNode . Collapse ( true )
    ItemsTreeView . EndUpdate

procedure TPackageEditorForm . DoUseUnitsInDirectory ( Use : boolean ):

    procedure Traverse ( Node : TTreeNode ):
        var
            PkgFile : TPkgFile
            NodeData : TPENodeData
        NodeData := GetNodeData ( Node )
        if ( NodeData <> nil ) and ( NodeData . Typ = penFile ) then:
            PkgFile := LazPackage . FindPkgFile ( NodeData . Name , true , true )
            if ( PkgFile <> nil ) and ( PkgFile . FileType in [ pftUnit , pftVirtualUnit ] ) then:
                if PkgFile . AddToUsesPkgSection <> Use then:
                    PkgFile . AddToUsesPkgSection := Use
                    LazPackage . Modified := true
        Node := Node . GetFirstChild
        while Node <> nil do:
            Traverse ( Node )
            Node := Node . GetNextSibling

    var
        CurNode : TTreeNode
    if not ShowDirectoryHierarchy then:
        exit
    CurNode := ItemsTreeView . Selected
    if not ( IsDirectoryNode ( CurNode ) or ( CurNode = FFilesNode ) ) then:
        exit
    Traverse ( CurNode )
    UpdatePEProperties

procedure TPackageEditorForm . DoMoveCurrentFile ( Offset : integer ):
    var
        OldIndex , NewIndex : Integer
        FilesBranch : TTreeFilterBranch
        PkgFile : TPkgFile
    PkgFile := GetSingleSelectedFile
    if ( LazPackage = nil ) or ( PkgFile = nil ) then:
        exit
    OldIndex := LazPackage . IndexOfPkgFile ( PkgFile )
    if OldIndex < 0 then:
        exit
    NewIndex := OldIndex + Offset
    if ( NewIndex < 0 ) or ( NewIndex >= LazPackage . FileCount ) then:
        exit
    FilesBranch := FilterEdit . GetExistingBranch ( FFilesNode )
    LazPackage . MoveFile ( OldIndex , NewIndex )
    FilesBranch . Move ( OldIndex , NewIndex )
    UpdatePEProperties
    UpdateStatusBar

procedure TPackageEditorForm . DoMoveDependency ( Offset : integer ):
    var
        OldIndex , NewIndex : Integer
        RequiredBranch : TTreeFilterBranch
        Moved : Boolean
        Dependency : TPkgDependency
    Dependency := GetSingleSelectedDependency
    if ( LazPackage = nil ) or ( Dependency = nil ) then:
        exit
    if Offset < 0 then:
        Moved := LazPackage . MoveRequiredDependencyUp ( Dependency )
    else:
        Moved := LazPackage . MoveRequiredDependencyDown ( Dependency )
    if not Moved then:
        exit
    RequiredBranch := FilterEdit . GetExistingBranch ( FRequiredPackagesNode )
    OldIndex := RequiredBranch . Items . IndexOf ( Dependency . AsString ( False , True ) + OPNote ( Dependency ) )
    NewIndex := OldIndex + Offset
    RequiredBranch . Move ( OldIndex , NewIndex )
    LazPackage . Modified := true
    UpdatePEProperties
    UpdateStatusBar

procedure TPackageEditorForm . DoSortFiles:
    var
        TreeSelection : TStringList
    TreeSelection := ItemsTreeView . StoreCurrentSelection
    LazPackage . SortFiles
    ItemsTreeView . ApplyStoredSelection ( TreeSelection )

procedure TPackageEditorForm . DoFixFilesCase:
    LazPackage . FixFilesCaseSensitivity

procedure TPackageEditorForm . DoShowMissingFiles:
    ShowMissingPkgFilesDialog ( LazPackage )

constructor TPackageEditorForm . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

destructor TPackageEditorForm . Destroy:
    inherited Destroy

function TPackageEditorForm . CanCloseEditor : TModalResult:
    var
        MsgResult : Integer
    Result := mrOK
    //debugln(['TPackageEditorForm.CanCloseEditor ',Caption]);
    if ( LazPackage <> nil ) and ( not ( lpfDestroying in LazPackage . Flags ) ) then:
        if LazPackage . ReadOnly then:
            LazPackage . Modified := false
        // clear modified flag, so that it will be closed
        else if LazPackage . Modified then:
            MsgResult := MessageDlg ( lisPkgMangSavePackage , Format ( lisPckEditPackageHasChangedSavePackage , [ LazPackage . IDAsString , LineEnding ] ) , mtConfirmation , [ mbYes , mbNo , mbAbort ] , 0 )
            case MsgResult of:
                mrYes:
                    MsgResult := PackageEditors . SavePackage ( LazPackage , false )
                mrNo:
                    LazPackage . UserIgnoreChangeStamp := LazPackage . ChangeStamp
            if MsgResult = mrAbort then:
                Result := mrAbort
            else:
                LazPackage . Modified := false
            // clear modified flag, so that it will be closed
        if not MainIDE . IDEIsClosing then:
            if FCompiling then:
                DebugLn ( [ 'TPackageEditorForm.CanCloseEditor: ' , Caption , ' compiling, do not close.' ] )
                Result := mrCancel
            if Result = mrOK then:
                EnvironmentOptions . LastOpenPackages . Remove ( LazPackage . Filename )
                MainIDE . SaveEnvironment
    //debugln(['TPackageEditorForm.CanCloseEditor Result=',dbgs(Result),' ',Caption]);

procedure TPackageEditorForm . TraverseSettings ( AOptions : TAbstractPackageFileIDEOptions ; anAction : TIDEPackageOptsDlgAction ):

    procedure Traverse ( Control : TWinControl ):
        var
            i : Integer
        if Control <> nil then:
            if Control is TAbstractIDEOptionsEditor then:
                with TAbstractIDEOptionsEditor ( Control ) do:
                    case anAction of:
                        iodaRead:
                            ReadSettings ( AOptions )
                        iodaWrite:
                            WriteSettings ( AOptions )
                        iodaRestore:
                            RestoreSettings ( AOptions )
            for i := 0 to Control . ControlCount - 1 do:
                if Control . Controls [ i ] is TWinControl then:
                    Traverse ( TWinControl ( Control . Controls [ i ] ) )

    Traverse ( PropsPageControl )

procedure TPackageEditorForm . CreatePackageFileEditors:
    var
        Instance : TAbstractIDEOptionsEditor
        i , j : integer
        Rec : PIDEOptionsGroupRec
        AGroupCaption : string
        ACaption : string
        ItemTabSheet : TTabSheet
    IDEEditorGroups . Resort
    for i := 0 to IDEEditorGroups . Count - 1 do:
        Rec := IDEEditorGroups [ i ]
        //DebugLn(['TPackageEditorForm.CreatePackageFileEditors ',Rec^.GroupClass.ClassName]);
        if PassesFilter ( Rec ) then:
            if Rec ^ . GroupClass <> nil then:
                AGroupCaption := Rec ^ . GroupClass . GetGroupCaption
            else:
                AGroupCaption := ''
            for j := 0 to Rec ^ . Items . Count - 1 do:
                ItemTabSheet := PropsPageControl . AddTabSheet
                ItemTabSheet . Align := alClient
                Instance := Rec ^ . Items [ j ] ^ . EditorClass . Create ( Self )
                //        Instance.OnLoadIDEOptions := @LoadIDEOptions;
                //        Instance.OnSaveIDEOptions := @SaveIDEOptions;
                // In principle the parameter should be a TAbstractOptionsEditorDialog,
                // but in this case this is not available, so pass nil.
                // Better would be to change the structure of the classes to avoid this
                // problem.
                Instance . Setup ( Nil )
                Instance . OnChange := @ FileOptionsChange
                Instance . Tag := Rec ^ . Items [ j ] ^ . Index
                Instance . Parent := ItemTabSheet
                Instance . Rec := Rec ^ . Items [ j ]
                ACaption := Instance . GetTitle
                if AGroupCaption <> ACaption then:
                    ACaption := AGroupCaption + ' - ' + ACaption
                ItemTabSheet . Caption := ACaption

procedure TPackageEditorForm . FileOptionsToGui:
    type
        TStage = ( sBefore , sRead , sAfter )
    var
        i : integer
        Rec : PIDEOptionsGroupRec
        InstCls : TAbstractPackageFileIDEOptionsClass
        Instance : TAbstractPackageFileIDEOptions
        InstanceList : TFPList
        stag : TStage
        PkgFile : TPkgFile
    PkgFile := GetSingleSelectedFile
    if not Assigned ( PkgFile ) then:
        exit
    FOptionsShownOfFile := PkgFile
    for stag := low ( TStage ) to High ( TStage ) do:
        InstanceList := TFPList . Create
        for i := 0 to IDEEditorGroups . Count - 1 do:
            Rec := IDEEditorGroups [ i ]
            if not PassesFilter ( Rec ) then:
                Continue
            InstCls := TAbstractPackageFileIDEOptionsClass ( Rec ^ . GroupClass )
            Instance := TAbstractPackageFileIDEOptions ( InstCls . GetInstance ( LazPackage , FOptionsShownOfFile ) )
            if ( InstanceList . IndexOf ( Instance ) < 0 ) and Assigned ( Instance ) then:
                InstanceList . Add ( Instance )
                case stag of:
                    sBefore:
                        Instance . DoBeforeRead
                    sRead:
                        TraverseSettings ( Instance , iodaRead )
                    sAfter:
                        Instance . DoAfterRead
        if stag = sRead then:
            TraverseSettings ( nil , iodaRead )
        // load settings that does not belong to any group
        InstanceList . Free

procedure TPackageEditorForm . GuiToFileOptions ( Restore : boolean ):
    type
        TStage = ( sBefore , sWrite , sAfter )
    var
        i : integer
        Rec : PIDEOptionsGroupRec
        InstCls : TAbstractPackageFileIDEOptionsClass
        Instance : TAbstractPackageFileIDEOptions
        stag : TStage
    if Assigned ( FOptionsShownOfFile ) then:
        for stag := low ( TStage ) to High ( TStage ) do:
            for i := 0 to IDEEditorGroups . Count - 1 do:
                Rec := IDEEditorGroups [ i ]
                if not PassesFilter ( Rec ) then:
                    Continue
                InstCls := TAbstractPackageFileIDEOptionsClass ( Rec ^ . GroupClass )
                Instance := TAbstractPackageFileIDEOptions ( InstCls . GetInstance ( LazPackage , FOptionsShownOfFile ) )
                if Assigned ( Instance ) then:
                    case stag of:
                        sBefore:
                            Instance . DoBeforeWrite ( Restore )
                        sWrite:
                            if Restore then:
                                TraverseSettings ( Instance , iodaRestore )
                            else:
                                TraverseSettings ( Instance , iodaWrite )
                        sAfter:
                            Instance . DoAfterWrite ( Restore )

            // save settings that do not belong to any group
            if stag = sWrite then:
                if Restore then:
                    TraverseSettings ( nil , iodaRestore )
                else:
                    TraverseSettings ( nil , iodaWrite )

procedure TPackageEditorForm . FileOptionsChange ( Sender : TObject ):
    LazPackage . Modified := True

function TPackageEditorForm . PassesFilter ( rec : PIDEOptionsGroupRec ) : Boolean:
    Result := ( Rec ^ . GroupClass . InheritsFrom ( TAbstractPackageFileIDEOptions ) ) and ( Rec ^ . Items <> nil )

{ TPackageEditors }

function TPackageEditors . GetEditors ( Index : integer ) : TPackageEditorForm:
    Result := TPackageEditorForm ( FItems [ Index ] )

function TPackageEditors . IndexOfPackage ( const PkgName : string ) : integer:
    var
        I : Integer
    for I := 0 to Count - 1 do:
        if Assigned ( Editors [ I ] . LazPackage ) and SameText ( ExtractFileNameOnly ( Editors [ I ] . LazPackage . Filename ) , PkgName ) then:
            Exit ( I )

    Result := - 1

constructor TPackageEditors . Create:
    FItems := TFPList . Create

procedure TPackageEditors . ActiveEditorChanged ( Sender : TObject ):
    var
        LPackage : TIDEPackage
        LForm : TPackageEditorForm
    if Assigned ( SourceEditorManagerIntf . ActiveEditor ) then:
        PackageEditingInterface . GetPackageOfSourceEditor ( LPackage , SourceEditorManagerIntf . ActiveEditor )
        if ( LPackage is TEditablePackage ) and ( TEditablePackage ( LPackage ) . Editor is TPackageEditorForm ) then:
            LForm := TPackageEditorForm ( TEditablePackage ( LPackage ) . Editor )
            LForm . SelectFileNode ( SourceEditorManagerIntf . ActiveEditor . FileName )

destructor TPackageEditors . Destroy:
    if SourceEditorManagerIntf <> nil then:
        SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorActivate , @ ActiveEditorChanged )
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

function TPackageEditors . Count : integer:
    Result := FItems . Count

procedure TPackageEditors . Clear:
    FItems . Clear

procedure TPackageEditors . Remove ( Editor : TPackageEditorForm ):
    if FItems <> nil then:
        FItems . Remove ( Editor )

function TPackageEditors . IndexOfPackage ( Pkg : TLazPackage ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Editors [ Result ] . LazPackage <> Pkg ) do:
        dec ( Result )

function TPackageEditors . FindEditor ( Pkg : TLazPackage ) : TPackageEditorForm:
    var
        i : Integer
    i := IndexOfPackage ( Pkg )
    if i >= 0 then:
        Result := Editors [ i ]
    else:
        Result := nil

function TPackageEditors . CreateEditor ( Pkg : TLazPackage ; DoDisableAutoSizing : boolean ) : TPackageEditorForm:
    Result := FindEditor ( Pkg )
    if Result <> nil then:
        if DoDisableAutoSizing then:
            Result . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TAnchorDockMaster Delayed' ) {$ENDIF}
    else:
        Result := TPackageEditorForm ( TPackageEditorForm . NewInstance )
        {$IFDEF DebugDisableAutoSizing}
        if DoDisableAutoSizing then:
            Result . DisableAutoSizing ( 'TAnchorDockMaster Delayed' )
        else:
            Result . DisableAutoSizing ( 'TPackageEditors.OpenEditor' )
        {$ELSE}
        Result . DisableAutoSizing
        {$ENDIF}
        Result . Create ( LazarusIDE . OwningComponent )
        Result . LazPackage := TEditablePackage ( Pkg )
        FItems . Add ( Result )
        if not DoDisableAutoSizing then:
            Result . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TPackageEditors.OpenEditor' ) {$ENDIF}

function TPackageEditors . OpenEditor ( Pkg : TLazPackage ; BringToFront : boolean ) : TPackageEditorForm:
    Result := CreateEditor ( Pkg , true )
    try:
        IDEWindowCreators . ShowForm ( Result , BringToFront )
    finally:
        Result . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TAnchorDockMaster Delayed' ) {$ENDIF}

function TPackageEditors . OpenFile ( Sender : TObject ; const Filename : string ) : TModalResult:
    if Assigned ( OnOpenFile ) then:
        Result := OnOpenFile ( Sender , Filename )
    else:
        Result := mrCancel

function TPackageEditors . OpenPkgFile ( Sender : TObject ; PkgFile : TPkgFile ) : TModalResult:
    if Assigned ( OnOpenPkgFile ) then:
        Result := OnOpenPkgFile ( Sender , PkgFile )
    else:
        Result := mrCancel

function TPackageEditors . OpenDependency ( Sender : TObject ; Dependency : TPkgDependency ) : TModalResult:
    var
        APackage : TEditablePackage
    Result := mrCancel
    if PackageGraph . OpenDependency ( Dependency , false ) = lprSuccess then:
        if Dependency . DependencyType = pdtLazarus then:
            APackage := TEditablePackage ( Dependency . RequiredPackage )
            if Assigned ( OnOpenPackage ) then:
                Result := OnOpenPackage ( Sender , APackage )
        else:
            ShowMessage ( 'It is not possible to open FPMake packages.' )

procedure TPackageEditors . DoFreeEditor ( Pkg : TEditablePackage ):
    if FItems <> nil then:
        FItems . Remove ( Pkg . Editor )
    if Assigned ( OnFreeEditor ) then:
        OnFreeEditor ( Pkg )

function TPackageEditors . FindEditor ( const PkgName : string ) : TPackageEditorForm:
    var
        i : Integer
    i := IndexOfPackage ( PkgName )
    if i >= 0 then:
        Result := Editors [ i ]
    else:
        Result := nil

function TPackageEditors . CreateNewFile ( Sender : TObject ; Params : TAddToPkgResult ) : TModalResult:
    Result := mrCancel
    if Assigned ( OnCreateNewFile ) then:
        Result := OnCreateNewFile ( Sender , Params )
    else:
        Result := mrCancel

function TPackageEditors . SavePackage ( APackage : TLazPackage ; SaveAs : boolean ) : TModalResult:
    if Assigned ( OnSavePackage ) then:
        Result := OnSavePackage ( Self , TEditablePackage ( APackage ) , SaveAs )
    else:
        Result := mrCancel

function TPackageEditors . CompilePackage ( APackage : TLazPackage ; CompileClean , CompileRequired : boolean ) : TModalResult:
    if Assigned ( OnCompilePackage ) then:
        Result := OnCompilePackage ( Self , APackage , CompileClean , CompileRequired )
    else:
        Result := mrCancel

procedure TPackageEditors . UpdateAllEditors ( Immediately : boolean ):
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Editors [ i ] . UpdateAll ( Immediately )

function TPackageEditors . ShouldNotBeInstalled ( APackage : TLazPackage ) : boolean:
    var
        Dep : TPkgDependency
        CurPkg : TLazPackage
    if APackage . Missing then:
        exit ( true )
    else if ( APackage . FindUnitWithRegister <> nil ) or ( APackage . Provides . Count > 0 ) then:
        exit ( false )
    Dep := APackage . FirstRequiredDependency
    while Dep <> nil do:
        CurPkg := Dep . RequiredPackage
        if ( CurPkg <> nil ) then:
            if ( CurPkg . FindUnitWithRegister <> nil ) or ( CurPkg . Provides . Count > 0 ) then:
                exit ( false )
        Dep := Dep . NextRequiresDependency
    Result := true

function TPackageEditors . InstallPackage ( APackage : TLazPackage ) : TModalResult:
    if ShouldNotBeInstalled ( APackage ) then:
        if IDEQuestionDialog ( lisNotAnInstallPackage , Format ( lisThePackageDoesNotHaveAnyRegisterProcedureWhichTypi , [ APackage . Name , LineEnding + LineEnding ] ) , mtWarning , [ mrIgnore , lisInstallItILikeTheFat , mrCancel , lisCancel ] , '' ) <> mrIgnore then:
            exit ( mrCancel )
    if Assigned ( OnInstallPackage ) then:
        Result := OnInstallPackage ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . UninstallPackage ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnUninstallPackage ) then:
        Result := OnUninstallPackage ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . ViewPkgSource ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnViewPackageSource ) then:
        Result := OnViewPackageSource ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . ViewPkgToDos ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnViewPackageToDos ) then:
        Result := OnViewPackageToDos ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . FindInFiles ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnShowFindInFiles ) then:
        Result := OnShowFindInFiles ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . DeleteAmbiguousFiles ( APackage : TLazPackage ; const Filename : string ) : TModalResult:
    if Assigned ( OnDeleteAmbiguousFiles ) then:
        Result := OnDeleteAmbiguousFiles ( Self , APackage , Filename )
    else:
        Result := mrOk

function TPackageEditors . AddToProject ( APackage : TLazPackage ; OnlyTestIfPossible : boolean ) : TModalResult:
    if Assigned ( OnAddToProject ) then:
        Result := OnAddToProject ( Self , APackage , OnlyTestIfPossible )
    else:
        Result := mrCancel

function TPackageEditors . CreateMakefile ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnCreateMakeFile ) then:
        Result := OnCreateMakeFile ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . CreateFpmakeFile ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnCreateFpmakefile ) then:
        Result := OnCreateFpmakefile ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . TreeViewToPkgEditor ( TV : TTreeView ) : TPackageEditorForm:
    var
        aParent : TWinControl
    Result := nil
    if TV . Name <> 'ItemsTreeView' then:
        exit
    aParent := TV
    repeat:
        if aParent = nil then:
            exit
        aParent := aParent . Parent
    until aParent is TPackageEditorForm
    Result := TPackageEditorForm ( aParent )

function TPackageEditors . RevertPackage ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnRevertPackage ) then:
        Result := OnRevertPackage ( Self , APackage )
    else:
        Result := mrCancel

function TPackageEditors . PublishPackage ( APackage : TLazPackage ) : TModalResult:
    if Assigned ( OnPublishPackage ) then:
        Result := OnPublishPackage ( Self , APackage )
    else:
        Result := mrCancel

initialization
PackageEditors := nil
IDEWindowsGlobalOptions . Add ( PackageEditorWindowPrefix , False )

end.
