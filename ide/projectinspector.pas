{
 /***************************************************************************
                          projectinspector.pas
                          --------------------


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
    TProjectInspectorForm is the form of the project inspector.

  ToDo:
    - project groups:
      - activate
   popup menu:
      - copy file name
      - save
      - options
      - activate
      - compile
      - build
      - view source
      - close
      - remove project
      - build sooner Ctrl+Up
      - build later Ctrl+Down
      - compile all from here
      - build all from here
}
unit ProjectInspector

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// LazUtils
// Codetools
// BuildIntf
// IDEIntf
// IdeUtils
// IdeConfig
// IdePackager
// IdeProject
// IDE
uses Classes , SysUtils , Math , LCLType , LCLIntf , LResources , Forms , Controls , Buttons , ComCtrls , Menus , Dialogs , ExtCtrls , StdCtrls , Graphics , LCLStrConsts , TreeFilterEdit , FileUtil , LazFileUtils , LazUtilities , LazLoggerBase , LazTracer , LazFileCache , CodeToolsStructs , CodeToolManager , FileProcs , CodeCache , CodeTree , FindDeclarationTool , ProjPackIntf , ProjectIntf , PackageIntf , PackageLinkIntf , PackageDependencyIntf , IDEOptionsIntf , IDEExternToolIntf , IDECommands , IDEDialogs , IDEImagesIntf , LazIDEIntf , ToolBarIntf , IDEMsgIntf , IdeIntfStrConsts , MenuIntf , FormEditingIntf , SrcEditorIntf , IDEOptEditorIntf , InputHistory , EnvironmentOpts , IDEOptionDefs , TransferMacros , IDEProcs , DialogProcs , ProjectBuildMode , PackageDefs , BasePkgManager , Project , ProjectIcon , ProjectUserResources , BuildManager , LazarusIDEStrConsts , MainBase , MainBar , AddToProjectDlg , EnvGuiOptions , BuildModesManager , ProjPackChecks , ProjPackEditing , ProjPackFilePropGui , EditableProject , BaseDebugManager , AddPkgDependencyDlg , AddFPMakeDependencyDlg

const
    ProjectInspectorMenuItemsRootName = 'ProjectInspectorItems'
    ProjectInspectorMenuAddRootName = 'ProjectInspectorAdd'
var
    // items popupmenu: files
    ProjInspMenuAddDiskFile : TIDEMenuCommand
    ProjInspMenuRemoveNonExistingFiles : TIDEMenuCommand
    ProjInspMenuOpenFolder : TIDEMenuCommand
    ProjInspMenuOpen : TIDEMenuCommand
    // open file or dependency
    ProjInspMenuRemove : TIDEMenuCommand
    ProjInspMenuCopyMoveFileToDir : TIDEMenuCommand
    ProjInspMenuEnableI18NForLFM : TIDEMenuCommand
    ProjInspMenuDisableI18NForLFM : TIDEMenuCommand

    // items popupmenu: dependencies
    ProjInspMenuAddDependency : TIDEMenuCommand
    ProjInspMenuReAddDependency : TIDEMenuCommand
    ProjInspMenuMoveDependencyUp : TIDEMenuCommand
    ProjInspMenuMoveDependencyDown : TIDEMenuCommand
    ProjInspMenuStoreFilenameAsDefaultOfDependencyDown : TIDEMenuCommand
    ProjInspMenuStoreFilenameAsPreferredOfDependencyDown : TIDEMenuCommand
    ProjInspMenuClearPreferredFilenameOfDependencyDown : TIDEMenuCommand

    // add popupmenu
    ProjInspAddMenuDiskFile : TIDEMenuCommand
    ProjInspAddMenuEditorFiles : TIDEMenuCommand
    ProjInspAddMenuDependency : TIDEMenuCommand
    ProjInspAddMenuFPMakeDependency : TIDEMenuCommand

type
    TOnAddUnitToProject = function ( Sender : TObject ; AnUnitInfo : TUnitInfo ) : TModalresult of object
    TRemoveProjInspFileEvent = function ( Sender : TObject ; AnUnitInfo : TUnitInfo ) : TModalResult of object
    TRemoveProjInspDepEvent = function ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult of object
    TAddProjInspDepEvent = function ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult of object

    { TProjectInspectorForm }

    TProjectInspectorForm = class ( TForm , IFilesEditorInterface ):
        AddPopupMenu : TPopupMenu
        FilterPanel : TPanel
        DirectoryHierarchyButton : TSpeedButton
        FilterEdit : TTreeFilterEdit
        PropsGroupBox : TGroupBox
        OpenButton : TSpeedButton
        ItemsTreeView : TTreeView
        ItemsPopupMenu : TPopupMenu
        SortAlphabeticallyButton : TSpeedButton
        ShowPropsPanelButton : TSpeedButton
        Splitter1 : TSplitter
        // toolbar
        ToolBar : TToolBar
        // toolbuttons
        AddBitBtn : TToolButton
        RemoveBitBtn : TToolButton
        OptionsBitBtn : TToolButton
        HelpBitBtn : TToolButton
        procedure AddPopupMenuPopup ( Sender : TObject )
        procedure CopyMoveToDirMenuItemClick ( Sender : TObject )
        procedure DirectoryHierarchyButtonClick ( Sender : TObject )
        procedure FilterEditAfterFilter ( Sender : TObject )
        procedure FilterEditKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure FormActivate ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDeactivate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormDropFiles ( Sender : TObject ; const FileNames : array of String )
        procedure FormResize ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure ItemsPopupMenuPopup ( Sender : TObject )
        procedure ItemsTreeViewAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; {%H-} State : TCustomDrawState ; Stage : TCustomDrawStage ; var {%H-} PaintImages , {%H-} DefaultDraw : Boolean )
        procedure ItemsTreeViewDblClick ( Sender : TObject )
        procedure ItemsTreeViewDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure ItemsTreeViewDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure ItemsTreeViewKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure ItemsTreeViewSelectionChanged ( Sender : TObject )
        procedure mnuAddDiskFileClick ( Sender : TObject )
        procedure mnuAddEditorFilesClick ( Sender : TObject )
        procedure mnuAddFPMakeReqClick ( Sender : TObject )
        procedure mnuAddReqClick ( Sender : TObject )
        procedure mnuOpenFolderClick ( Sender : TObject )
        procedure MoveDependencyUpClick ( Sender : TObject )
        procedure MoveDependencyDownClick ( Sender : TObject )
        procedure PropsGroupBoxResize ( Sender : TObject )
        procedure SetDependencyDefaultFilenameMenuItemClick ( Sender : TObject )
        procedure SetDependencyPreferredFilenameMenuItemClick ( Sender : TObject )
        procedure ClearDependencyFilenameMenuItemClick ( Sender : TObject )
        procedure OpenButtonClick ( Sender : TObject )
        procedure OptionsBitBtnClick ( Sender : TObject )
        procedure ReAddMenuItemClick ( Sender : TObject )
        procedure RemoveBitBtnClick ( Sender : TObject )
        procedure RemoveNonExistingFilesMenuItemClick ( Sender : TObject )
        procedure ShowPropsPanelButtonClick ( Sender : TObject )
        procedure SortAlphabeticallyButtonClick ( Sender : TObject )
        procedure EnableI18NForLFMMenuItemClick ( Sender : TObject )
        procedure DisableI18NForLFMMenuItemClick ( Sender : TObject )
        private
        FIdleConnected : boolean
        FOnAddDependency : TAddProjInspDepEvent
        FOnAddUnitToProject : TOnAddUnitToProject
        FOnCopyMoveFiles : TNotifyEvent
        FOnDragDropTreeView : TDragDropEvent
        FOnDragOverTreeView : TOnDragOverTreeView
        FOnReAddDependency : TAddProjInspDepEvent
        FOnRemoveDependency : TRemoveProjInspDepEvent
        FOnRemoveFile : TRemoveProjInspFileEvent
        FShowDirectoryHierarchy : boolean
        FSortAlphabetically : boolean
        FUpdateLock : integer
        FLockActiveEditChanged : integer
        FLazProject : TProject
        FFilesNode : TTreeNode
        FNextSelectedPart : TObject
        // select this file/dependency on next update
        FDependenciesNode : TTreeNode
        FRemovedDependenciesNode : TTreeNode
        ImageIndexFiles : integer
        ImageIndexProject : integer
        ImageIndexUnit : integer
        ImageIndexRegisterUnit : integer
        ImageIndexText : integer
        ImageIndexBinary : integer
        ImageIndexDirectory : integer
        FFlags : TPEFlags
        FPropGui : TProjPackFilePropGui
        procedure ActiveEditorChanged ( Sender : TObject )
        procedure AddMenuItemClick ( Sender : TObject )
        function AddOneFile ( aFilename : string ) : TModalResult
        procedure DoAddMoreDialog
        procedure DoAddDepDialog
        procedure DoAddFPMakeDepDialog
        function CreateToolButton ( AName , ACaption , AHint , AImageName : String ; AOnClick : TNotifyEvent ) : TToolButton
        function CreateDivider : TToolButton
        procedure OptionsChanged ( Sender : TObject ; {%H-} Restore : boolean )
        procedure SetDependencyDefaultFilename ( AsPreferred : boolean )
        procedure SetIdleConnected ( AValue : boolean )
        procedure SetLazProject ( const AValue : TProject )
        procedure SetShowDirectoryHierarchy ( const AValue : boolean )
        procedure SetSortAlphabetically ( const AValue : boolean )
        procedure SetupComponents
        function GetDependencyToUpdate ( Immediately : boolean ) : TPkgDependencyID
        function GetSingleSelectedDependency : TPkgDependency
        procedure ApplyDependencyButtonClick ( Sender : TObject )
        function TreeViewGetImageIndex ( {%H-} Str : String ; Data : TObject ; var {%H-} AIsEnabled : Boolean ) : Integer
        procedure ProjectBeginUpdate ( Sender : TObject )
        procedure ProjectEndUpdate ( Sender : TObject ; ProjectChanged : boolean )
        procedure EnableI18NForSelectedLFM ( TheEnable : boolean )
        procedure PackageListAvailable ( Sender : TObject )
        function CanUpdate ( Flag : TPEFlag ; Immediately : boolean ) : boolean
        procedure UpdateFiles ( Immediately : boolean = false )
        procedure UpdateProperties ( Immediately : boolean = false )
        procedure UpdateButtons ( Immediately : boolean = false )
        procedure UpdatePending
        procedure SelectFileNode ( const AFileName : string )
        protected
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure IdleHandler ( Sender : TObject ; var {%H-} Done : Boolean )
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function IsUpdateLocked : boolean; inline;
        procedure LockActiveEditorChanged
        procedure UnlockActiveEditorChanged
        procedure UpdateTitle ( Immediately : boolean = false )
        procedure UpdateRequiredPackages ( Immediately : boolean = false )
        function TreeViewToInspector ( TV : TTreeView ) : TProjectInspectorForm
        function GetSelectedItems : TFPList
        public
        // IFilesEditorInterface
        procedure BeginUpdate
        procedure EndUpdate
        procedure UpdateAll ( Immediately : boolean = false )
        function GetNodeItem ( NodeData : TPENodeData ) : TObject
        function GetNodeDataItem ( TVNode : TTreeNode ; out NodeData : TPENodeData ; out Item : TObject ) : boolean
        function ExtendIncSearchPath ( NewIncPaths : string ) : boolean
        function ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean
        function FilesBaseDirectory : string
        function FilesEditForm : TCustomForm
        function FilesEditTreeView : TTreeView
        function FilesOwner : TObject
        function FilesOwnerName : string
        function FilesOwnerReadOnly : boolean
        function FirstRequiredDependency : TPkgDependency
        function GetNodeFilename ( Node : TTreeNode ) : string
        function IsDirectoryNode ( Node : TTreeNode ) : boolean
        function TVNodeFiles : TTreeNode
        function TVNodeRequiredPackages : TTreeNode
        public
        property LazProject : TProject read FLazProject write SetLazProject
        property OnAddUnitToProject : TOnAddUnitToProject read FOnAddUnitToProject write FOnAddUnitToProject
        property OnAddDependency : TAddProjInspDepEvent read FOnAddDependency write FOnAddDependency
        property OnRemoveFile : TRemoveProjInspFileEvent read FOnRemoveFile write FOnRemoveFile
        property OnRemoveDependency : TRemoveProjInspDepEvent read FOnRemoveDependency write FOnRemoveDependency
        property OnReAddDependency : TAddProjInspDepEvent read FOnReAddDependency write FOnReAddDependency
        property OnDragDropTreeView : TDragDropEvent read FOnDragDropTreeView write FOnDragDropTreeView
        property OnDragOverTreeView : TOnDragOverTreeView read FOnDragOverTreeView write FOnDragOverTreeView
        property OnCopyMoveFiles : TNotifyEvent read FOnCopyMoveFiles write FOnCopyMoveFiles
        property SortAlphabetically : boolean read FSortAlphabetically write SetSortAlphabetically
        property ShowDirectoryHierarchy : boolean read FShowDirectoryHierarchy write SetShowDirectoryHierarchy
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected

    { TSetBuildModeToolButton }

    TSetBuildModeToolButton = class ( TIDEToolButton ):
        public
        type
            TBuildModeMenuItem = class ( TMenuItem ):
                public
                BuildModeIndex : Integer
                procedure Click; override;

            TBuildModeMenu = class ( TPopupMenu ):
                protected
                procedure DoPopup ( Sender : TObject ); override;
        public
        procedure DoOnAdded; override;

var
    ProjInspector : TProjectInspectorForm = nil

function UpdateUnitInfoResourceBaseClass ( AnUnitInfo : TUnitInfo ; Quiet : boolean ) : boolean
procedure RegisterStandardProjectInspectorMenuItems

implementation

{$R *.lfm}

function UpdateUnitInfoResourceBaseClass ( AnUnitInfo : TUnitInfo ; Quiet : boolean ) : boolean:

    procedure ClearUnitResInfo:
        AnUnitInfo . ResourceBaseClass := pfcbcNone
        AnUnitInfo . ResourceBaseClassname := ''
        AnUnitInfo . ComponentName := ''
        AnUnitInfo . ComponentResourceName := ''

    var
        LFMFilename , LFMType , Ancestor , LFMClassName , LFMComponentName : String
        LFMCode , Code : TCodeBuffer
        LoadFileFlags : TLoadBufferFlags
        ClearOldInfo : Boolean
        Tool : TCodeTool
        Node : TCodeTreeNode
        ListOfPFindContext : TFPList
        i : Integer
        Context : PFindContext
        CompClass , aDesignerBaseClass : TComponentClass
    Result := false
    if AnUnitInfo . Component <> nil then:
        exit ( true )
    // a loaded resource is always uptodate
    if AnUnitInfo . IsVirtual then:
        exit ( true )
    // a new unit is always uptodate
    ListOfPFindContext := nil
    ClearOldInfo := true
    try:
        // find lfm file
        if not FilenameIsPascalUnit ( AnUnitInfo . Filename ) then:
            exit ( true )
        // not a unit -> clear info
        LFMFilename := AnUnitInfo . UnitResourceFileformat . GetUnitResourceFilename ( AnUnitInfo . Filename , true )
        if ( LFMFilename = '' ) or not FileExistsCached ( LFMFilename ) then:
            exit ( true )
    // no lfm -> clear info
    finally:
        if ClearOldInfo then:
            ClearUnitResInfo
    try:
        if not FilenameExtIs ( LFMFilename , 'lfm' , true ) then:
            exit ( true )
        // no lfm format -> keep old info
        // clear old info
        ClearUnitResInfo
        // load lfm
        LoadFileFlags := [ lbfUpdateFromDisk , lbfCheckIfText ]
        if Quiet then:
            Include ( LoadFileFlags , lbfQuiet )
        if LoadCodeBuffer ( LFMCode , LFMFilename , LoadFileFlags , false ) <> mrOk then:
            exit
        // lfm read error
        // read lfm header
        ReadLFMHeader ( LFMCode . Source , LFMType , LFMComponentName , LFMClassName )
        if LFMClassName = '' then:
            exit
        // lfm syntax error

        // LFM component name
        AnUnitInfo . ComponentName := LFMComponentName
        AnUnitInfo . ComponentResourceName := LFMComponentName

        // check ancestors
        if LoadCodeBuffer ( Code , AnUnitInfo . Filename , LoadFileFlags , false ) <> mrOk then:
            exit
        // pas read error
        CodeToolBoss . Explore ( Code , Tool , false , true )
        if Tool = nil then:
            exit
        // pas load error
        aDesignerBaseClass := nil
        try:
            Node := Tool . FindDeclarationNodeInInterface ( LFMClassName , true )
            if Node = nil then:
                exit ( Tool . FindImplementationNode <> nil )
            // class not found, reliable if whole interface was read

            if ( Node . Desc <> ctnTypeDefinition ) or ( Node . FirstChild = nil ) or ( Node . FirstChild . Desc <> ctnClass ) then:
                exit ( true )
            // this is not a class
            Tool . FindClassAndAncestors ( Node . FirstChild , ListOfPFindContext , false )
            if ListOfPFindContext = nil then:
                exit
            // ancestor not found -> probably syntax error

            for i := 0 to ListOfPFindContext . Count - 1 do:
                Context := PFindContext ( ListOfPFindContext [ i ] )
                Ancestor := UpperCase ( Context ^ . Tool . ExtractClassName ( Context ^ . Node , false ) )
                case Ancestor of:
                    'TFORM':
                        AnUnitInfo . ResourceBaseClass := pfcbcForm
                        aDesignerBaseClass := TForm
                    'TCUSTOMFORM':
                        AnUnitInfo . ResourceBaseClass := pfcbcCustomForm
                        aDesignerBaseClass := TCustomForm
                    'TDATAMODULE':
                        AnUnitInfo . ResourceBaseClass := pfcbcDataModule
                        aDesignerBaseClass := TDataModule
                    'TFRAME':
                        AnUnitInfo . ResourceBaseClass := pfcbcFrame
                        aDesignerBaseClass := TFrame
                    'TCUSTOMFRAME':
                        AnUnitInfo . ResourceBaseClass := pfcbcFrame
                        aDesignerBaseClass := TCustomFrame
                    'TCOMPONENT':
                        CompClass := FormEditingHook . FindDesignerBaseClassByName ( Ancestor , false )
                        if CompClass <> nil then:
                            AnUnitInfo . ResourceBaseClass := pfcbcOther
                            aDesignerBaseClass := CompClass
                if aDesignerBaseClass <> nil then:
                    AnUnitInfo . ResourceBaseClassname := aDesignerBaseClass . ClassName
                    Result := true
                    break
            if aDesignerBaseClass = nil then:
                exit
        except:
            exit
        // syntax error or unit not found

        // Maybe auto-create it
        if ( LFMComponentName <> '' ) and ( pfMainUnitHasCreateFormStatements in Project1 . Flags ) and Project1 . AutoCreateForms and FormEditingHook . DesignerClassCanAppCreateForm ( aDesignerBaseClass ) and ( IDEMessageDialog ( lisAddToStartupComponents , Format ( lisShouldTheComponentBeAutoCreatedWhenTheApplicationS , [ LFMComponentName ] ) , mtInformation , [ mbYes , mbNo ] ) = mrYes ) then:
            Project1 . AddCreateFormToProjectFile ( LFMClassName , LFMComponentName )
    finally:
        FreeListOfPFindContext ( ListOfPFindContext )

procedure RegisterStandardProjectInspectorMenuItems:
    var
        AParent : TIDEMenuSection
    // items popupmenu
    ProjectInspectorItemsMenuRoot := RegisterIDEMenuRoot ( ProjectInspectorMenuItemsRootName )

    // register the section for operations on selected files
    ProjInspMenuSectionFiles := RegisterIDEMenuSection ( ProjectInspectorMenuItemsRootName , 'Files' )
    AParent := ProjInspMenuSectionFiles
    ProjInspMenuAddDiskFile := RegisterIDEMenuCommand ( AParent , 'Add disk file' , lisBtnDlgAdd )
    ProjInspMenuRemoveNonExistingFiles := RegisterIDEMenuCommand ( AParent , 'Remove non existing files' , lisRemoveNonExistingFiles )
    ProjInspMenuOpenFolder := RegisterIDEMenuCommand ( AParent , 'Open folder' , lisMenuOpenFolder )
    ProjInspMenuAddDependency := RegisterIDEMenuCommand ( AParent , 'Add dependency' , lisBtnDlgAdd )
    ProjInspMenuOpen := RegisterIDEMenuCommand ( AParent , 'Open' , lisBtnDlgAdd )
    ProjInspMenuRemove := RegisterIDEMenuCommand ( AParent , 'Remove' , lisRemove )
    ProjInspMenuCopyMoveFileToDir := RegisterIDEMenuCommand ( AParent , 'Copy/Move File to Directory' , lisCopyMoveFileToDirectory )
    ProjInspMenuEnableI18NForLFM := RegisterIDEMenuCommand ( AParent , 'Enable I18N for LFM' , lisEnableI18NForLFM )
    ProjInspMenuDisableI18NForLFM := RegisterIDEMenuCommand ( AParent , 'Disable I18N for LFM' , lisDisableI18NForLFM )

    // register the section for operations on dependencies
    ProjInspMenuSectionDependencies := RegisterIDEMenuSection ( ProjectInspectorMenuItemsRootName , 'Dependencies' )
    AParent := ProjInspMenuSectionDependencies
    ProjInspMenuReAddDependency := RegisterIDEMenuCommand ( AParent , 'ReAdd dependency' , lisPckEditReAddDependency )
    ProjInspMenuMoveDependencyUp := RegisterIDEMenuCommand ( AParent , 'Move dependency up' , lisPckEditMoveDependencyUp )
    ProjInspMenuMoveDependencyDown := RegisterIDEMenuCommand ( AParent , 'Move dependency down' , lisPckEditMoveDependencyDown )
    ProjInspMenuStoreFilenameAsDefaultOfDependencyDown := RegisterIDEMenuCommand ( AParent , 'Store filename as default of dependency' , lisPckEditStoreFileNameAsDefaultForThisDependency )
    ProjInspMenuStoreFilenameAsPreferredOfDependencyDown := RegisterIDEMenuCommand ( AParent , 'Store filename as preferred of dependency' , lisPckEditStoreFileNameAsPreferredForThisDependency )
    ProjInspMenuClearPreferredFilenameOfDependencyDown := RegisterIDEMenuCommand ( AParent , 'Clear preferred filename of dependency' , lisPckEditClearDefaultPreferredFilenameOfDependency )

    // add popupmenu
    ProjectInspectorAddMenuRoot := RegisterIDEMenuRoot ( ProjectInspectorMenuAddRootName )

    // register the section for adding files
    ProjInspAddMenuSectionFiles := RegisterIDEMenuSection ( ProjectInspectorMenuAddRootName , 'Files' )
    AParent := ProjInspAddMenuSectionFiles
    ProjInspAddMenuDiskFile := RegisterIDEMenuCommand ( AParent , 'Add disk file' , lisBtnDlgAdd )
    ProjInspAddMenuEditorFiles := RegisterIDEMenuCommand ( AParent , 'Add editor files' , lisProjAddEditorFile )

    // register the section for adding dependency
    ProjInspAddMenuSectionDependencies := RegisterIDEMenuSection ( ProjectInspectorMenuAddRootName , 'Dependencies' )
    AParent := ProjInspAddMenuSectionFiles
    ProjInspAddMenuDependency := RegisterIDEMenuCommand ( AParent , 'Add dependency' , lisProjAddNewRequirement )
    ProjInspAddMenuFPMakeDependency := RegisterIDEMenuCommand ( AParent , 'Add fpmake dependency' , lisProjAddNewFPMakeRequirement )

procedure LoadProjectMainIcon2Stream ( AStream : TMemoryStream ):
    var
        Icon : TIcon
    Icon := TIcon . Create
    try:
        Icon . LoadFromResourceName ( HInstance , 'MAINICONPROJECT' )
        Icon . SaveToStream ( AStream )
    finally:
        Icon . Free

procedure AddProjectIDEMessage ( Urgency : TMessageLineUrgency ; Msg : string ):
    AddIDEMessage ( Urgency , Msg )

function HasDesigner ( APersistent : TPersistent ) : boolean:
    Result := Assigned ( FindRootDesigner ( APersistent ) )

{ TProjectInspectorForm }

// inline
function TProjectInspectorForm . IsUpdateLocked : boolean:
    Result := FUpdateLock > 0

procedure TProjectInspectorForm . LockActiveEditorChanged:
    inc ( FLockActiveEditChanged )

procedure TProjectInspectorForm . UnlockActiveEditorChanged:
    if FLockActiveEditChanged = 0 then:
        raise Exception . Create ( '20260719224317' )
    dec ( FLockActiveEditChanged )

function TProjectInspectorForm . TVNodeFiles : TTreeNode:
    Result := FFilesNode

function TProjectInspectorForm . TVNodeRequiredPackages : TTreeNode:
    Result := FDependenciesNode

procedure TProjectInspectorForm . ItemsTreeViewDblClick ( Sender : TObject ):
    OpenButtonClick ( Self )

procedure TProjectInspectorForm . ItemsTreeViewDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    OnDragDropTreeView ( Sender , Source , X , Y )

procedure TProjectInspectorForm . ItemsTreeViewDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        TargetTVNode : TTreeNode
        TargetTVType : TTreeViewInsertMarkType
    if not OnDragOverTreeView ( Sender , Source , X , Y , TargetTVNode , TargetTVType ) then:
        ItemsTreeView . SetInsertMark ( nil , tvimNone )
        Accept := false
        exit

    if State = dsDragLeave then:
        ItemsTreeView . SetInsertMark ( nil , tvimNone )
    else:
        ItemsTreeView . SetInsertMark ( TargetTVNode , TargetTVType )
    Accept := true

procedure TProjectInspectorForm . ItemsTreeViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        Handled : Boolean
    Handled := True
    try:
        if Key = VK_ESCAPE then:
            if NOT self . Docked then:
                Close
        else if Key = VK_RETURN then:
            OpenButtonClick ( Nil )
        else if Key = VK_DELETE then:
            RemoveBitBtnClick ( Nil )
        else if Key = VK_INSERT then:
            AddMenuItemClick ( Nil )
        else:
            Handled := False
    finally:
        if Handled then:
            Key := VK_UNKNOWN

procedure TProjectInspectorForm . ItemsTreeViewSelectionChanged ( Sender : TObject ):
    UpdateProperties
    UpdateButtons

procedure TProjectInspectorForm . mnuAddDiskFileClick ( Sender : TObject ):
    var
        OpenDialog : TOpenDialog
        ADirectory , NewFilename : String
        i : Integer
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        ADirectory := LazProject . Directory
        if not FilenameIsAbsolute ( ADirectory ) then:
            ADirectory := ''
        if ADirectory <> '' then:
            OpenDialog . InitialDir := ADirectory
        OpenDialog . Title := lisOpenFile
        OpenDialog . Options := OpenDialog . Options + [ ofFileMustExist , ofPathMustExist , ofAllowMultiSelect ]
        OpenDialog . Filter := dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask + '|' + dlgFilterLazarusUnit + ' (*.pas;*.pp)|*.pas;*.pp' + '|' + dlgFilterLazarusInclude + ' (*.inc)|*.inc' + '|' + dlgFilterLazarusForm + ' (*.lfm;*.dfm;*.fmx)|*.lfm;*.dfm;*.fmx'
        if OpenDialog . Execute then:
            InputHistories . StoreFileDialogSettings ( OpenDialog )
            for i := 0 to OpenDialog . Files . Count - 1 do:
                NewFilename := OpenDialog . Files [ i ]
                case TPrjFileCheck . AddingFile ( LazProject , NewFilename ) of:
                    mrOk:
                        if not ( AddOneFile ( NewFilename ) in [ mrOk , mrIgnore ] ) then:
                            break
                    mrIgnore:
                        continue
                    mrCancel:
                        exit
    finally:
        OpenDialog . Free

procedure TProjectInspectorForm . mnuAddEditorFilesClick ( Sender : TObject ):
    DoAddMoreDialog

procedure TProjectInspectorForm . mnuAddFPMakeReqClick ( Sender : TObject ):
    DoAddFPMakeDepDialog

procedure TProjectInspectorForm . mnuAddReqClick ( Sender : TObject ):
    DoAddDepDialog

procedure TProjectInspectorForm . mnuOpenFolderClick ( Sender : TObject ):
    OpenDocument ( LazProject . Directory )

procedure TProjectInspectorForm . MoveDependencyUpClick ( Sender : TObject ):
    var
        Dependency : TPkgDependency
    if SortAlphabetically then:
        IDEMessageDialog ( rsMtWarning , lisPEOffSortForReorder , mtWarning , [ mbOK ] )
        exit

    Dependency := GetSingleSelectedDependency
    if ( Dependency = nil ) or Dependency . Removed then:
        exit

    if assigned ( Dependency . PrevRequiresDependency ) then:
        LazProject . MoveRequiredDependencyUp ( Dependency )

procedure TProjectInspectorForm . MoveDependencyDownClick ( Sender : TObject ):
    var
        Dependency : TPkgDependency
    if SortAlphabetically then:
        IDEMessageDialog ( rsMtWarning , lisPEOffSortForReorder , mtWarning , [ mbOK ] )
        exit

    Dependency := GetSingleSelectedDependency
    if ( Dependency = nil ) or Dependency . Removed then:
        exit

    if assigned ( Dependency . NextRequiresDependency ) then:
        LazProject . MoveRequiredDependencyDown ( Dependency )

procedure TProjectInspectorForm . PropsGroupBoxResize ( Sender : TObject ):
    if PropsGroupBox . Visible then:
        EnvironmentGuiOpts . Desktop . ProjectInspectorPropsPanelHeight := ScaleFormTo96 ( PropsGroupBox . Height )

procedure TProjectInspectorForm . SetDependencyDefaultFilenameMenuItemClick ( Sender : TObject ):
    SetDependencyDefaultFilename ( false )

procedure TProjectInspectorForm . SetDependencyPreferredFilenameMenuItemClick ( Sender : TObject ):
    SetDependencyDefaultFilename ( true )

procedure TProjectInspectorForm . ClearDependencyFilenameMenuItemClick ( Sender : TObject ):
    var
        CurDependency : TPkgDependency
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    BeginUpdate
    try:
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if not ( Item is TPkgDependency ) then:
                continue
            CurDependency := TPkgDependency ( Item )
            if CurDependency . DefaultFilename = '' then:
                exit
            CurDependency . DefaultFilename := ''
            CurDependency . PreferDefaultFilename := false
            LazProject . Modified := true
            UpdateRequiredPackages
    finally:
        EndUpdate

function TProjectInspectorForm . AddOneFile ( aFilename : string ) : TModalResult:
    var
        NewUnit : TUnitInfo
    Result := mrOK
    NewUnit := LazProject . UnitWithFilename ( aFilename )
    if NewUnit <> nil then:
        if NewUnit . IsPartOfProject then:
            Exit ( mrIgnore )
    else:
        NewUnit := TEditableUnitInfo . Create ( nil )
        NewUnit . Filename := aFilename
        if LazProject . AutoCreateForms and FilenameIsPascalUnit ( NewUnit . Filename ) and ( pfMainUnitHasCreateFormStatements in LazProject . Flags ) then:
            UpdateUnitInfoResourceBaseClass ( NewUnit , true )
        LazProject . AddFile ( NewUnit , false )
    if Assigned ( OnAddUnitToProject ) then:
        Result := OnAddUnitToProject ( Self , NewUnit )
        if Result <> mrOK then:
            Exit
    FNextSelectedPart := NewUnit

procedure TProjectInspectorForm . AddMenuItemClick ( Sender : TObject ):
    //check the selected item in ItemsTreeView
    // -> if it's "Required Packages", call "New Requirement" (mnuAddReqClick)
    // -> otherwise (selected = "Files") call "Add files from file system" (AddBitBtnClick)
    if NodeTreeIsIn ( ItemsTreeView . Selected , FDependenciesNode ) then:
        mnuAddReqClick ( Sender )
    else:
        mnuAddDiskFileClick ( Sender )

procedure TProjectInspectorForm . DoAddMoreDialog:
    var
        Files : TStringList
        i : Integer
    Files := TStringList . Create
    try:
        if ShowAddToProjectDlg ( LazProject , Files ) <> mrOk then:
            exit
        BeginUpdate
        for i := 0 to Files . Count - 1 do:
            if not ( AddOneFile ( Files [ i ] ) in [ mrOk , mrIgnore ] ) then:
                break
        UpdateAll
        EndUpdate
    finally:
        Files . Free

procedure TProjectInspectorForm . DoAddDepDialog:
    var
        Deps : TPkgDependencyList
        i : Integer
        Resu : TModalResult
    Resu := ShowAddPkgDependencyDlg ( LazProject , Deps )
    try:
        if ( Resu <> mrOK ) or ( Deps . Count = 0 ) or ( OnAddDependency = nil ) then:
            exit
        try:
            BeginUpdate
            for i := 0 to Deps . Count - 1 do:
                OnAddDependency ( Self , Deps [ i ] )
            FNextSelectedPart := Deps [ Deps . Count - 1 ]
            UpdateRequiredPackages
        finally:
            EndUpdate
    finally:
        Deps . Free

procedure TProjectInspectorForm . DoAddFPMakeDepDialog:
    var
        Deps : TPkgDependencyList
        i : Integer
        Resu : TModalResult
    Resu := ShowAddFPMakeDependencyDlg ( LazProject , Deps )
    try:
        if ( Resu <> mrOK ) or ( Deps . Count = 0 ) then:
            exit
        try:
            BeginUpdate
            for i := 0 to Deps . Count - 1 do:
                OnAddDependency ( Self , Deps [ i ] )
            FNextSelectedPart := Deps [ Deps . Count - 1 ]
        finally:
            EndUpdate
    finally:
        Deps . Free

procedure TProjectInspectorForm . CopyMoveToDirMenuItemClick ( Sender : TObject ):
    OnCopyMoveFiles ( Self )

procedure TProjectInspectorForm . AddPopupMenuPopup ( Sender : TObject ):

    procedure SetItem ( Item : TIDEMenuCommand ; AnOnClick : TNotifyEvent ; aShow : boolean = true ; AEnable : boolean = true ):
        Item . OnClick := AnOnClick
        Item . Visible := aShow
        Item . Enabled := AEnable

    ProjectInspectorAddMenuRoot . MenuItem := AddPopupMenu . Items
    SetItem ( ProjInspAddMenuDiskFile , @ mnuAddDiskFileClick )
    SetItem ( ProjInspAddMenuEditorFiles , @ mnuAddEditorFilesClick )
    SetItem ( ProjInspAddMenuDependency , @ mnuAddReqClick )
    SetItem ( ProjInspAddMenuFPMakeDependency , @ mnuAddFPMakeReqClick )

procedure TProjectInspectorForm . DirectoryHierarchyButtonClick ( Sender : TObject ):
    ShowDirectoryHierarchy := DirectoryHierarchyButton . Down

procedure TProjectInspectorForm . FilterEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_RETURN then:
        OpenButtonClick ( Nil )
        Key := VK_UNKNOWN

procedure TProjectInspectorForm . FormCreate ( Sender : TObject ):
    if LazarusIDE . IDEStarted and ( LazProject = nil ) then:
        // User opens this window for the very first time. Set active project.
        LazProject := Project1
        UpdateAll
    if OPMInterface <> nil then:
        OPMInterface . AddPackageListNotification ( @ PackageListAvailable )
    if SourceEditorManagerIntf <> nil then:
        SourceEditorManagerIntf . RegisterChangeEvent ( semEditorActivate , @ ActiveEditorChanged )

procedure TProjectInspectorForm . FormDestroy ( Sender : TObject ):
    if OPMInterface <> nil then:
        OPMInterface . RemovePackageListNotification ( @ PackageListAvailable )
    if SourceEditorManagerIntf <> nil then:
        SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorActivate , @ ActiveEditorChanged )

procedure TProjectInspectorForm . FormActivate ( Sender : TObject ):
    //DebugLn('* TProjectInspectorForm.FormActivate *');
    ItemsTreeView . OnSelectionChanged := @ ItemsTreeViewSelectionChanged

procedure TProjectInspectorForm . FormDeactivate ( Sender : TObject ):
    // Prevent calling handler when the tree gets updated with a project.
    ItemsTreeView . OnSelectionChanged := Nil

procedure TProjectInspectorForm . FormDropFiles ( Sender : TObject ; const FileNames : array of String ):
    var
        i : Integer
    {$IFDEF VerboseProjInspDrag}
    debugln ( [ 'TProjectInspectorForm.FormDropFiles ' , length ( FileNames ) ] )
    {$ENDIF}
    if length ( FileNames ) = 0 then:
        exit

    // the Drop event comes before the Application activate event or not at all
    // => invalidate file state
    InvalidateFileStateCache

    BeginUpdate
    try:
        for i := 0 to high ( Filenames ) do:
            if not ( AddOneFile ( FileNames [ i ] ) in [ mrOk , mrIgnore ] ) then:
                break
        UpdateAll
    finally:
        EndUpdate

procedure TProjectInspectorForm . FormResize ( Sender : TObject ):
    PropsGroupBox . Constraints . MaxHeight := max ( 1 , self . Height - FilterPanel . Height - ToolBar . Height - 20 )

procedure TProjectInspectorForm . FormShow ( Sender : TObject ):
    UpdateTitle
    // update title on dock/undock

procedure TProjectInspectorForm . ItemsPopupMenuPopup ( Sender : TObject ):

    procedure SetItem ( Item : TIDEMenuCommand ; AnOnClick : TNotifyEvent ; aShow : boolean = true ; AEnable : boolean = true ):
        Item . OnClick := AnOnClick
        Item . Visible := aShow
        Item . Enabled := AEnable

    var
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        CanRemoveCount : Integer
        CanOpenCount : Integer
        HasLFMCount : Integer
        CurUnitInfo : TUnitInfo
        DisabledI18NForLFMCount : Integer
        CanReAddCount : Integer
        SingleSelectedDep : TPkgDependency
        DepCount : Integer
        Dependency : TPkgDependency
        HasValidDep : Integer
        CanClearDep : Integer
        CanMoveFileCount : Integer
        OpenItemCapt : String
        OnlyFilesNodeSelected , OnlyDependenciesNodeSelected , CanI18NforLFM : Boolean
    ProjectInspectorItemsMenuRoot . MenuItem := ItemsPopupMenu . Items

    CanRemoveCount := 0
    CanOpenCount := 0
    CanMoveFileCount := 0
    HasLFMCount := 0
    DisabledI18NForLFMCount := 0
    CanReAddCount := 0
    SingleSelectedDep := nil
    DepCount := 0
    HasValidDep := 0
    CanClearDep := 0
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
            continue
        if Item is TUnitInfo then:
            CurUnitInfo := TUnitInfo ( Item )
            inc ( CanOpenCount )
            if ( CurUnitInfo <> LazProject . MainUnitInfo ) and ( not NodeData . Removed ) then:
                inc ( CanRemoveCount )
                inc ( CanMoveFileCount )
            if FilenameIsPascalSource ( CurUnitInfo . Filename ) and FileExistsCached ( ChangeFileExt ( CurUnitInfo . Filename , '.lfm' ) ) then:
                inc ( HasLFMCount )
                if CurUnitInfo . DisableI18NForLFM then:
                    inc ( DisabledI18NForLFMCount )
        else if Item is TPkgDependency then:
            Dependency := TPkgDependency ( Item )
            if NodeData . Removed then:
                inc ( CanReAddCount )
            else:
                inc ( DepCount )
                if DepCount = 1 then:
                    SingleSelectedDep := Dependency
                else:
                    SingleSelectedDep := nil
                inc ( CanRemoveCount )
                if Dependency . DependencyType = pdtLazarus then:
                    inc ( CanOpenCount )
                if Dependency . RequiredPackage <> nil then:
                    inc ( HasValidDep )
                if ( Dependency . DefaultFilename <> '' ) then:
                    inc ( CanClearDep )

    OnlyFilesNodeSelected := ItemsTreeView . Selected = FFilesNode
    SetItem ( ProjInspMenuAddDiskFile , @ mnuAddDiskFileClick , OnlyFilesNodeSelected )
    SetItem ( ProjInspMenuRemoveNonExistingFiles , @ RemoveNonExistingFilesMenuItemClick , OnlyFilesNodeSelected and not LazProject . IsVirtual )
    SetItem ( ProjInspMenuOpenFolder , @ mnuOpenFolderClick , OnlyFilesNodeSelected and not LazProject . IsVirtual )

    OnlyDependenciesNodeSelected := ItemsTreeView . Selected = FDependenciesNode
    SetItem ( ProjInspMenuAddDependency , @ mnuAddReqClick , OnlyDependenciesNodeSelected )

    // open, remove
    if CanOpenCount > 0 then:
        OpenItemCapt := lisOpen
        if Assigned ( SingleSelectedDep ) then:
            case SingleSelectedDep . LoadPackageResult of:
                lprAvailableOnline:
                    OpenItemCapt := lisPckEditInstall
                lprNotFound:
                    if Assigned ( OPMInterface ) and not OPMInterface . IsPackageListLoaded then:
                        OpenItemCapt := lisPckEditCheckAvailabilityOnline
        SetItem ( ProjInspMenuOpen , @ OpenButtonClick , true )
        ProjInspMenuOpen . Caption := OpenItemCapt
    else:
        SetItem ( ProjInspMenuOpen , @ OpenButtonClick , false )
    SetItem ( ProjInspMenuRemove , @ RemoveBitBtnClick , CanRemoveCount > 0 )

    // move
    SetItem ( ProjInspMenuCopyMoveFileToDir , @ CopyMoveToDirMenuItemClick , CanMoveFileCount > 0 )

    // i18n for lfm
    CanI18NforLFM := LazProject . EnableI18N and LazProject . EnableI18NForLFM and ( HasLFMCount > 0 )
    SetItem ( ProjInspMenuEnableI18NForLFM , @ EnableI18NForLFMMenuItemClick , CanI18NforLFM , DisabledI18NForLFMCount > 0 )
    SetItem ( ProjInspMenuDisableI18NForLFM , @ DisableI18NForLFMMenuItemClick , CanI18NforLFM , DisabledI18NForLFMCount < HasLFMCount )

    // Required packages section
    // undo delete
    SetItem ( ProjInspMenuReAddDependency , @ ReAddMenuItemClick , CanReAddCount > 0 )
    // move up/down
    SetItem ( ProjInspMenuMoveDependencyUp , @ MoveDependencyUpClick , ( SingleSelectedDep <> nil ) and ( SingleSelectedDep . PrevRequiresDependency <> nil ) )
    SetItem ( ProjInspMenuMoveDependencyDown , @ MoveDependencyDownClick , ( SingleSelectedDep <> nil ) and ( SingleSelectedDep . NextRequiresDependency <> nil ) )
    // default and preferred filename
    SetItem ( ProjInspMenuStoreFilenameAsDefaultOfDependencyDown , @ SetDependencyDefaultFilenameMenuItemClick , HasValidDep > 0 )
    SetItem ( ProjInspMenuStoreFilenameAsPreferredOfDependencyDown , @ SetDependencyPreferredFilenameMenuItemClick , HasValidDep > 0 )
    SetItem ( ProjInspMenuClearPreferredFilenameOfDependencyDown , @ ClearDependencyFilenameMenuItemClick , CanClearDep > 0 )
    ProjectInspectorItemsMenuRoot . NotifySubSectionOnShow ( Self )

procedure TProjectInspectorForm . ItemsTreeViewAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        NodeData : TPENodeData
        r : TRect
        y : Integer
    if Stage = cdPostPaint then:
        NodeData := GetNodeData ( Node )
        if ( NodeData <> nil ) then:
            if ( NodeData . Typ = penFile ) and ( not NodeData . Removed ) and FilenameIsAbsolute ( NodeData . Name ) and ( not FileExistsCached ( NodeData . Name ) ) then:
                r := Node . DisplayRect ( true )
                ItemsTreeView . Canvas . Pen . Color := clRed
                y := ( r . Top + r . Bottom ) div 2
                ItemsTreeView . Canvas . Line ( r . Left , y , r . Right , y )

procedure TProjectInspectorForm . OpenButtonClick ( Sender : TObject ):
    var
        i : Integer
        NodeData : TPENodeData
        Item : TObject
    // opening a file/package activates a source editor or the package editor,
    // which must not change the selection here
    LockActiveEditorChanged
    try:
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            if GetNodeDataItem ( ItemsTreeView . Selections [ i ] , NodeData , Item ) then:
                if Item is TUnitInfo then:
                    if LazarusIDE . DoOpenEditorFile ( TUnitInfo ( Item ) . Filename , - 1 , - 1 , [ ofAddToRecent ] ) <> mrOk then:
                        Exit
                else if Item is TPkgDependency then:
                    if not OpmAddOrOpenDependency ( TPkgDependency ( Item ) ) then:
                        Exit
        OpmInstallPendingDependencies
    finally:
        UnlockActiveEditorChanged

procedure TProjectInspectorForm . OptionsBitBtnClick ( Sender : TObject ):
    MainIDEBar . itmProjectOptions . DoOnClick

procedure TProjectInspectorForm . ReAddMenuItemClick ( Sender : TObject ):
    var
        Dependency : TPkgDependency
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    BeginUpdate
    try:
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if not NodeData . Removed then:
                continue
            if not ( Item is TPkgDependency ) then:
                continue
            Dependency := TPkgDependency ( Item )
            if TPrjFileCheck . AddingDependency ( LazProject , Dependency , true ) <> mrOK then:
                exit
            if Assigned ( OnReAddDependency ) then:
                OnReAddDependency ( Self , Dependency )
    finally:
        EndUpdate

procedure TProjectInspectorForm . RemoveBitBtnClick ( Sender : TObject ):
    var
        CurDependency : TPkgDependency
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        Msg , Cap : String
        DeleteCount : Integer
        CurFile : TUnitInfo
    BeginUpdate
    try:
        // check selection
        Msg := ''
        DeleteCount := 0
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if Item is TUnitInfo then:
                CurFile := TUnitInfo ( Item )
                if CurFile = LazProject . MainUnitInfo then:
                    continue
                // remove file
                inc ( DeleteCount )
                Msg := Format ( lisProjInspRemoveFileFromProject , [ CurFile . Filename ] )
            else if Item is TPkgDependency then:
                CurDependency := TPkgDependency ( item )
                if NodeData . Removed then:
                    continue
                // remove dependency
                inc ( DeleteCount )
                Msg := Format ( lisProjInspDeleteDependencyFor , [ CurDependency . AsString ] )

        // ask for confirmation
        if DeleteCount = 0 then:
            exit
        if DeleteCount > 1 then:
            Msg := Format ( lisProjInspRemoveItemsF , [ IntToStr ( DeleteCount ) ] )
        if CurFile <> nil then:
            Cap := lisProjInspConfirmRemovingFile
        else:
            Cap := lisProjInspConfirmDeletingDependency
        if IDEMessageDialog ( Cap , Msg , mtConfirmation , [ mbYes , mbNo ] ) <> mrYes then:
            exit

        // delete
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if Item is TUnitInfo then:
                CurFile := TUnitInfo ( Item )
                if CurFile = LazProject . MainUnitInfo then:
                    continue
                // remove file
                if Assigned ( OnRemoveFile ) then:
                    OnRemoveFile ( Self , CurFile )
            else if Item is TPkgDependency then:
                CurDependency := TPkgDependency ( item )
                if NodeData . Removed then:
                    continue
                // remove dependency
                if Assigned ( OnRemoveDependency ) then:
                    OnRemoveDependency ( Self , CurDependency )
    finally:
        EndUpdate

procedure TProjectInspectorForm . RemoveNonExistingFilesMenuItemClick ( Sender : TObject ):
    var
        AnUnitInfo : TUnitInfo
        HasChanged : Boolean
    if LazProject . IsVirtual then:
        exit
    BeginUpdate
    try:
        HasChanged := false
        for TLazProjectFile ( AnUnitInfo ) in LazProject . UnitsBelongingToProject do:
            if not ( AnUnitInfo . IsVirtual or FileExistsUTF8 ( AnUnitInfo . Filename ) ) then:
                AnUnitInfo . IsPartOfProject := false
                HasChanged := true
        if HasChanged then:
            LazProject . Modified := true
            UpdateFiles
    finally:
        EndUpdate

procedure TProjectInspectorForm . ShowPropsPanelButtonClick ( Sender : TObject ):
    with EnvironmentGuiOpts . Desktop do:
        ProjectInspectorShowProps := not ProjectInspectorShowProps
    OptionsChanged ( Sender , false )

procedure TProjectInspectorForm . SelectFileNode ( const AFileName : string ):
    function _FindInChildren ( _Parent : TTreeNode ) : TTreeNode:
        var
            TVNode : TTreeNode
            NodeData : TPENodeData
            Item : TObject
            UInfo : TUnitInfo
        Result := nil

        TVNode := _Parent . GetFirstChild
        while Assigned ( TVNode ) do:
            if GetNodeDataItem ( TVNode , NodeData , Item ) and ( Item is TUnitInfo ) then:
                UInfo := TUnitInfo ( Item )
                if SameFileName ( UInfo . GetFullFilename , AFileName ) then:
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

procedure TProjectInspectorForm . SortAlphabeticallyButtonClick ( Sender : TObject ):
    SortAlphabetically := SortAlphabeticallyButton . Down

procedure TProjectInspectorForm . EnableI18NForLFMMenuItemClick ( Sender : TObject ):
    EnableI18NForSelectedLFM ( true )

procedure TProjectInspectorForm . DisableI18NForLFMMenuItemClick ( Sender : TObject ):
    EnableI18NForSelectedLFM ( false )

procedure TProjectInspectorForm . SetLazProject ( const AValue : TProject ):
    if FLazProject = AValue then:
        exit
    if FLazProject <> nil then:
        // Old Project
        dec ( FUpdateLock , LazProject . UpdateLock )
        FLazProject . OnBeginUpdate := nil
        FLazProject . OnEndUpdate := nil
    FLazProject := AValue
    if FLazProject <> nil then:
        // New Project
        inc ( FUpdateLock , LazProject . UpdateLock )
        FLazProject . OnBeginUpdate := @ ProjectBeginUpdate
        FLazProject . OnEndUpdate := @ ProjectEndUpdate
    else:
        // Only update when no project. ProjectEndUpdate will update a project.
        UpdateAll

procedure TProjectInspectorForm . SetShowDirectoryHierarchy ( const AValue : boolean ):
    if FShowDirectoryHierarchy = AValue then:
        exit
    FShowDirectoryHierarchy := AValue
    DirectoryHierarchyButton . Down := FShowDirectoryHierarchy
    FilterEdit . ShowDirHierarchy := FShowDirectoryHierarchy
    EnvironmentOptions . ProjInspShowDirHierarchy := ShowDirectoryHierarchy

procedure TProjectInspectorForm . SetSortAlphabetically ( const AValue : boolean ):
    if FSortAlphabetically = AValue then:
        exit
    FSortAlphabetically := AValue
    SortAlphabeticallyButton . Down := FSortAlphabetically
    FilterEdit . SortData := FSortAlphabetically
    EnvironmentOptions . ProjInspSortAlphabetically := SortAlphabetically

procedure TProjectInspectorForm . SetDependencyDefaultFilename ( AsPreferred : boolean ):
    var
        NewFilename : String
        CurDependency : TPkgDependency
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    BeginUpdate
    try:
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if NodeData . Removed then:
                continue
            if not ( Item is TPkgDependency ) then:
                continue
            CurDependency := TPkgDependency ( Item )
            if CurDependency . RequiredPackage = nil then:
                continue
            NewFilename := CurDependency . RequiredPackage . Filename
            // do not use CompareFilenames
            if ( NewFilename = CurDependency . DefaultFilename ) and ( CurDependency . PreferDefaultFilename = AsPreferred ) then:
                continue
            CurDependency . DefaultFilename := NewFilename
            CurDependency . PreferDefaultFilename := AsPreferred
            LazProject . Modified := true
            UpdateRequiredPackages
    finally:
        EndUpdate

procedure TProjectInspectorForm . SetIdleConnected ( AValue : boolean ):
    if csDestroying in ComponentState then:
        AValue := false
    if FIdleConnected = AValue then:
        exit
    FIdleConnected := AValue
    if FIdleConnected then:
        Application . AddOnIdleHandler ( @ IdleHandler )
    else:
        Application . RemoveOnIdleHandler ( @ IdleHandler )

function TProjectInspectorForm . GetDependencyToUpdate ( Immediately : boolean ) : TPkgDependencyID:
    if CanUpdate ( pefNeedUpdateApplyDependencyButton , Immediately ) then:
        Result := GetSingleSelectedDependency
    else:
        Result := nil

procedure TProjectInspectorForm . ApplyDependencyButtonClick ( Sender : TObject ):
    var
        CurDependency : TPkgDependency
    CurDependency := GetSingleSelectedDependency
    if ( LazProject = nil ) or ( CurDependency = nil ) or not FPropGui . CheckApplyDependency ( CurDependency ) then:
        exit
    LazProject . Modified := True
    PkgBoss . ApplyDependency ( CurDependency )

function TProjectInspectorForm . CreateToolButton ( AName , ACaption , AHint , AImageName : String ; AOnClick : TNotifyEvent ) : TToolButton:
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

function TProjectInspectorForm . CreateDivider : TToolButton:
    Result := TToolButton . Create ( Self )
    Result . Style := tbsDivider
    Result . AutoSize := True
    Result . Parent := ToolBar

procedure TProjectInspectorForm . OptionsChanged ( Sender : TObject ; Restore : boolean ):
    PropsGroupBox . Visible := EnvironmentGuiOpts . Desktop . ProjectInspectorShowProps
    ShowPropsPanelButton . Down := PropsGroupBox . Visible
    PropsGroupBox . Height := Scale96ToForm ( EnvironmentGuiOpts . Desktop . ProjectInspectorPropsPanelHeight )
    Splitter1 . Visible := PropsGroupBox . Visible

procedure TProjectInspectorForm . SetupComponents:
    ImageIndexFiles := IDEImages . LoadImage ( 'pkg_files' )
    ImageIndexProject := IDEImages . LoadImage ( 'item_project_source' )
    ImageIndexUnit := IDEImages . LoadImage ( 'item_unit' )
    ImageIndexRegisterUnit := IDEImages . LoadImage ( 'pkg_registerunit' )
    ImageIndexText := IDEImages . LoadImage ( 'pkg_text' )
    ImageIndexBinary := IDEImages . LoadImage ( 'pkg_binary' )
    ImageIndexDirectory := IDEImages . LoadImage ( 'pkg_files' )

    ItemsTreeView . Images := IDEImages . Images_16
    ToolBar . Images := IDEImages . Images_16
    FilterEdit . OnGetImageIndex := @ TreeViewGetImageIndex

    AddBitBtn := CreateToolButton ( 'AddBitBtn' , lisAdd , lisClickToSeeTheChoices , 'laz_add' , nil )
    AddBitBtn . Style := tbsButtonDrop
    RemoveBitBtn := CreateToolButton ( 'RemoveBitBtn' , lisRemove , lisPckEditRemoveSelectedItem , 'laz_delete' , @ RemoveBitBtnClick )
    CreateDivider
    OptionsBitBtn := CreateToolButton ( 'OptionsBitBtn' , lisOptions , lisPckEditEditGeneralOptions , 'menu_environment_options' , @ OptionsBitBtnClick )
    OptionsBitBtn . DropdownMenu := TSetBuildModeToolButton . TBuildModeMenu . Create ( Self )
    OptionsBitBtn . Style := tbsDropDown
    HelpBitBtn := CreateToolButton ( 'HelpButton' , GetButtonCaption ( idButtonHelp ) , lisMenuOnlineHelp , 'btn_help' , nil )

    AddBitBtn . DropdownMenu := AddPopupMenu

    IDEImages . AssignImage ( OpenButton , 'laz_open' )
    OpenButton . Caption := ''
    OpenButton . Hint := lisOpenFile2
    SortAlphabeticallyButton . Hint := lisPESortFilesAlphabetically
    IDEImages . AssignImage ( SortAlphabeticallyButton , 'pkg_sortalphabetically' )
    DirectoryHierarchyButton . Hint := lisPEShowDirectoryHierarchy
    IDEImages . AssignImage ( DirectoryHierarchyButton , 'pkg_hierarchical' )
    ShowPropsPanelButton . Hint := lisPEShowPropsPanel
    IDEImages . AssignImage ( ShowPropsPanelButton , 'item_todo' )

    FPropGui . OnGetPkgDep := @ GetDependencyToUpdate
    FPropGui . ApplyDependencyButton . OnClick := @ ApplyDependencyButtonClick

    with ItemsTreeView do:
        FFilesNode := Items . Add ( nil , dlgEnvFiles )
        FFilesNode . ImageIndex := ImageIndexFiles
        FFilesNode . SelectedIndex := FFilesNode . ImageIndex
        FDependenciesNode := Items . Add ( nil , lisPckEditRequiredPackages )
        FDependenciesNode . ImageIndex := FPropGui . ImageIndexRequired
        FDependenciesNode . SelectedIndex := FDependenciesNode . ImageIndex

    EnvironmentOptions . AddHandlerAfterWrite ( @ OptionsChanged )
    OptionsChanged ( Nil , False )

function TProjectInspectorForm . TreeViewGetImageIndex ( Str : String ; Data : TObject ; var AIsEnabled : Boolean ) : Integer:
    var
        NodeData : TPENodeData
        Item : TObject
    Result := - 1
    if not ( Data is TPENodeData ) then:
        exit
    NodeData := TPENodeData ( Data )
    Item := GetNodeItem ( NodeData )
    if Item = nil then:
        exit
    if Item is TUnitInfo then:
        if FilenameHasPascalExt ( TUnitInfo ( Item ) . Filename ) then:
            Result := ImageIndexUnit
        else if ( LazProject <> nil ) and ( LazProject . MainUnitinfo = Item ) then:
            Result := ImageIndexProject
        else:
            Result := ImageIndexText
    else if Item is TPkgDependency then:
        Result := FPropGui . GetDependencyImageIndex ( TPkgDependency ( Item ) )

procedure TProjectInspectorForm . UpdateFiles ( Immediately : boolean ):
    var
        CurFile : TUnitInfo
        FilesBranch : TTreeFilterBranch
        Filename : String
        ANodeData : TPENodeData
    if not CanUpdate ( pefNeedUpdateFiles , Immediately ) then:
        exit
    FilesBranch := FilterEdit . GetCleanBranch ( FFilesNode )
    FilesBranch . ClearNodeData
    FPropGui . FreeNodeData ( penFile )
    if LazProject <> nil then:
        FilterEdit . SelectedPart := FNextSelectedPart
        FilterEdit . ShowDirHierarchy := ShowDirectoryHierarchy
        FilterEdit . SortData := SortAlphabetically
        FilterEdit . ImageIndexDirectory := ImageIndexDirectory
        // collect and sort files
        for TLazProjectFile ( CurFile ) in LazProject . UnitsBelongingToProject do:
            Filename := CurFile . GetShortFilename ( true )
            if Filename <> '' then:
                ANodeData := FPropGui . CreateNodeData ( penFile , CurFile . Filename , False )
                FilesBranch . AddNodeData ( Filename , ANodeData , CurFile . Filename )
    FilterEdit . InvalidateFilter
    // Data is shown by FilterEdit.
    UpdateProperties
    UpdateButtons

procedure TProjectInspectorForm . UpdateRequiredPackages ( Immediately : boolean ):
    var
        Dependency : TPkgDependency
        RequiredBranch , RemovedBranch : TTreeFilterBranch
        ANodeData : TPENodeData
    if not CanUpdate ( pefNeedUpdateRequiredPkgs , Immediately ) then:
        exit
    RequiredBranch := FilterEdit . GetCleanBranch ( FDependenciesNode )
    RequiredBranch . ClearNodeData
    FPropGui . FreeNodeData ( penDependency )
    Dependency := Nil
    if LazProject <> nil then:
        // required packages
        Dependency := LazProject . FirstRequiredDependency
        while Dependency <> nil do:
            // Add the required package under the branch
            ANodeData := FPropGui . CreateNodeData ( penDependency , Dependency . PackageName , False )
            RequiredBranch . AddNodeData ( Dependency . AsString ( False , True ) + OPNote ( Dependency ) , ANodeData )
            Dependency := Dependency . NextRequiresDependency

        // removed required packages
        Dependency := LazProject . FirstRemovedDependency
        if Dependency <> nil then:
            // Create root node for removed dependencies if not done yet.
            if FRemovedDependenciesNode = nil then:
                FRemovedDependenciesNode := ItemsTreeView . Items . Add ( FDependenciesNode , lisProjInspRemovedRequiredPackages )
                FRemovedDependenciesNode . ImageIndex := FPropGui . ImageIndexRemovedRequired
                FRemovedDependenciesNode . SelectedIndex := FRemovedDependenciesNode . ImageIndex
            RemovedBranch := FilterEdit . GetCleanBranch ( FRemovedDependenciesNode )
            // Add all removed dependencies under the branch
            while Dependency <> nil do:
                ANodeData := FPropGui . CreateNodeData ( penDependency , Dependency . PackageName , True )
                RemovedBranch . AddNodeData ( Dependency . AsString , ANodeData )
                Dependency := Dependency . NextRequiresDependency

    // Dependency is set to removed required packages if there is active project
    if ( Dependency = nil ) and ( FRemovedDependenciesNode <> nil ) then:
        // No removed dependencies -> delete the root node
        FilterEdit . DeleteBranch ( FRemovedDependenciesNode )
        FreeThenNil ( FRemovedDependenciesNode )
    FilterEdit . InvalidateFilter
    UpdateProperties
    UpdateButtons

procedure TProjectInspectorForm . ProjectBeginUpdate ( Sender : TObject ):
    BeginUpdate

procedure TProjectInspectorForm . ProjectEndUpdate ( Sender : TObject ; ProjectChanged : boolean ):
    if ProjectChanged then:
        UpdateAll
    EndUpdate

procedure TProjectInspectorForm . EnableI18NForSelectedLFM ( TheEnable : boolean ):
    var
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        CurUnitInfo : TUnitInfo
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
            continue
        if not ( Item is TUnitInfo ) then:
            continue
        CurUnitInfo := TUnitInfo ( Item )
        if not FilenameIsPascalSource ( CurUnitInfo . Filename ) then:
            continue
        CurUnitInfo . DisableI18NForLFM := not TheEnable

procedure TProjectInspectorForm . PackageListAvailable ( Sender : TObject ):
    //DebugLn(['TProjectInspectorForm.PackageListAvailable: ', LazProject.Title]);
    UpdateRequiredPackages

procedure TProjectInspectorForm . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    ExecuteIDEShortCut ( Self , Key , Shift , nil )

procedure TProjectInspectorForm . IdleHandler ( Sender : TObject ; var Done : Boolean ):
    if fUpdateLock > 0 then:
        exit
    IdleConnected := false
    UpdatePending

function TProjectInspectorForm . GetSingleSelectedDependency : TPkgDependency:
    var
        Item : TObject
        NodeData : TPENodeData
    Result := nil
    if not GetNodeDataItem ( ItemsTreeView . Selected , NodeData , Item ) then:
        exit
    if Item is TPkgDependency then:
        Result := TPkgDependency ( Item )

function TProjectInspectorForm . TreeViewToInspector ( TV : TTreeView ) : TProjectInspectorForm:
    if TV = ItemsTreeView then:
        Result := Self
    else:
        Result := nil

function TProjectInspectorForm . GetSelectedItems : TFPList:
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
        if ( Item is TLazProjectFile ) or ( Item is TPkgDependency ) then:
            if Result = nil then:
                Result := TFPList . Create
            Result . Add ( Item )

constructor TProjectInspectorForm . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Name := NonModalIDEWindowNames [ nmiwProjectInspector ]
    Caption := lisMenuProjectInspector
    KeyPreview := true
    FPropGui := TProjPackFilePropGui . Create ( PropsGroupBox , False )
    SetupComponents
    KeyPreview := true
    SortAlphabetically := EnvironmentOptions . ProjInspSortAlphabetically
    ShowDirectoryHierarchy := EnvironmentOptions . ProjInspShowDirHierarchy

procedure TProjectInspectorForm . ActiveEditorChanged ( Sender : TObject ):
    var
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    if FLockActiveEditChanged > 0 then:
        exit
    if SourceEditorManagerIntf . ActiveEditor = nil then:
        exit
    // only follow the source editor when a file is selected, so that a
    // selected dependency/package is not silently replaced
    TVNode := ItemsTreeView . Selected
    if ( TVNode <> nil ) and not ( GetNodeDataItem ( TVNode , NodeData , Item ) and ( Item is TUnitInfo ) ) then:
        exit
    SelectFileNode ( SourceEditorManagerIntf . ActiveEditor . FileName )

destructor TProjectInspectorForm . Destroy:
    IdleConnected := false
    LazProject := nil
    inherited Destroy
    FreeAndNil ( FPropGui )
    if ProjInspector = Self then:
        ProjInspector := nil

function TProjectInspectorForm . ExtendIncSearchPath ( NewIncPaths : string ) : boolean:
    Result := LazProject . ExtendIncSearchPath ( NewIncPaths )

function TProjectInspectorForm . ExtendUnitSearchPath ( NewUnitPaths : string ) : boolean:
    Result := LazProject . ExtendUnitSearchPath ( NewUnitPaths )

function TProjectInspectorForm . FilesBaseDirectory : string:
    if LazProject <> nil then:
        Result := LazProject . Directory
    else:
        Result := ''

function TProjectInspectorForm . FilesEditForm : TCustomForm:
    Result := Self

function TProjectInspectorForm . FilesEditTreeView : TTreeView:
    Result := ItemsTreeView

function TProjectInspectorForm . FilesOwner : TObject:
    Result := LazProject

function TProjectInspectorForm . FilesOwnerName : string:
    Result := lisProject3

function TProjectInspectorForm . FilesOwnerReadOnly : boolean:
    Result := false

procedure TProjectInspectorForm . FilterEditAfterFilter ( Sender : TObject ):
    ActiveEditorChanged ( Sender )

function TProjectInspectorForm . FirstRequiredDependency : TPkgDependency:
    if LazProject <> nil then:
        Result := LazProject . FirstRequiredDependency
    else:
        Result := nil

function TProjectInspectorForm . GetNodeFilename ( Node : TTreeNode ) : string:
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

function TProjectInspectorForm . IsDirectoryNode ( Node : TTreeNode ) : boolean:
    Result := ( Node <> nil ) and ( Node . Data = nil ) and Node . HasAsParent ( FFilesNode )

procedure TProjectInspectorForm . BeginUpdate:
    inc ( FUpdateLock )

procedure TProjectInspectorForm . EndUpdate:
    if FUpdateLock = 0 then:
        RaiseGDBException ( 'TProjectInspectorForm.EndUpdate' )
    dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        IdleConnected := true

procedure TProjectInspectorForm . UpdateAll ( Immediately : boolean ):
    if csDestroying in ComponentState then:
        exit
    fFlags := fFlags + [ pefNeedUpdateTitle , pefNeedUpdateFiles , pefNeedUpdateRequiredPkgs , pefNeedUpdateProperties , pefNeedUpdateButtons , pefNeedUpdateApplyDependencyButton , pefNeedUpdateStatusBar ]
    //UpdateTitle;
    //UpdateFiles;
    //UpdateRequiredPackages;
    //UpdateButtons;
    if Immediately then:
        UpdatePending
    else:
        IdleConnected := true

procedure TProjectInspectorForm . UpdateTitle ( Immediately : boolean ):
    var
        NewCaption : String
        IconStream : TStream
    if not CanUpdate ( pefNeedUpdateTitle , Immediately ) then:
        exit
    Icon . Clear
    // is docked
    if ( LazProject = nil ) or ( assigned ( HostDockSite ) and assigned ( HostDockSite . Parent ) ) then:
        Caption := lisMenuProjectInspector
    else:
        NewCaption := LazProject . GetTitle
        if NewCaption = '' then:
            NewCaption := ExtractFilenameOnly ( LazProject . ProjectInfoFile )
        NewCaption := Format ( lisProjInspProjectInspector , [ NewCaption ] )
        if ( LazProject . ActiveBuildMode . GetCaption <> '' ) then:
            NewCaption := NewCaption + ' [' + LazProject . ActiveBuildMode . GetCaption + ']'
        Caption := NewCaption

        if not LazProject . ProjResources . ProjectIcon . IsEmpty then:
            IconStream := LazProject . ProjResources . ProjectIcon . GetStream
            if IconStream <> nil then:
                try:
                    Icon . LoadFromStream ( IconStream )
                except:
                    Icon . Clear
                // ignore exceptions for invalid icons
                IconStream . Free

procedure TProjectInspectorForm . UpdateProperties ( Immediately : boolean ):
    var
        CurDependency , SingleSelectedDep : TPkgDependency
        TVNode , DepHeaderNode , SingleSelectedDirectory : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        i , SelFileCount , SelDepCount , SelUnitCount , SelDirCount : Integer
        SingleSelectedRemoved : Boolean
    if not CanUpdate ( pefNeedUpdateProperties , Immediately ) then:
        exit

    // check selection
    DepHeaderNode := nil
    SingleSelectedDep := nil
    SingleSelectedDirectory := nil
    SingleSelectedRemoved := false
    SelFileCount := 0
    SelDepCount := 0
    SelUnitCount := 0
    SelDirCount := 0
    for i := 0 to ItemsTreeView . SelectionCount - 1 do:
        TVNode := ItemsTreeView . Selections [ i ]
        if GetNodeDataItem ( TVNode , NodeData , Item ) then:
            if Item is TUnitInfo then:
                inc ( SelFileCount )
                SingleSelectedRemoved := NodeData . Removed
                inc ( SelUnitCount )
            else if Item is TPkgDependency then:
                inc ( SelDepCount )
                CurDependency := TPkgDependency ( Item )
                SingleSelectedDep := CurDependency
                SingleSelectedRemoved := NodeData . Removed
        else if IsDirectoryNode ( TVNode ) then:
            inc ( SelDirCount )
            SingleSelectedDirectory := TVNode
        else if TVNode = FDependenciesNode then:
            DepHeaderNode := TVNode

    if ( SelFileCount + SelDepCount + SelDirCount > 1 ) then:
        // it is a multi selection
        SingleSelectedDep := nil
        SingleSelectedDirectory := nil

    //OnlyFilesWithUnitsSelected:=
    //  (SelFileCount>0) and (SelDepCount=0) and (SelDirCount=0) and (SelUnitCount>0);
    //FPropGui.ControlVisible := OnlyFilesWithUnitsSelected;
    FPropGui . ControlEnabled := True
    //not LazProject.ReadOnly;
    DisableAlign
    try:
        // Min/Max version of dependency (only single selection)
        FPropGui . ControlVisible := SingleSelectedDep <> nil
        FPropGui . SetMinMaxVisibility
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
        else:
            PropsGroupBox . Enabled := false
            if Assigned ( DepHeaderNode ) then:
                PropsGroupBox . Caption := lisPckEditDependencyProperties
            else:
                PropsGroupBox . Caption := lisPckEditFileProperties
    finally:
        EnableAlign

procedure TProjectInspectorForm . UpdateButtons ( Immediately : boolean ):
    var
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        CanRemoveCount : Integer
        CurUnitInfo : TUnitInfo
        CanOpenCount : Integer
    if not CanUpdate ( pefNeedUpdateButtons , Immediately ) then:
        exit
    CanRemoveCount := 0
    CanOpenCount := 0
    if Assigned ( LazProject ) then:
        for i := 0 to ItemsTreeView . SelectionCount - 1 do:
            TVNode := ItemsTreeView . Selections [ i ]
            if not GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if Item is TUnitInfo then:
                CurUnitInfo := TUnitInfo ( Item )
                inc ( CanOpenCount )
                if CurUnitInfo <> LazProject . MainUnitInfo then:
                    inc ( CanRemoveCount )
            else if Item is TPkgDependency then:
                if not NodeData . Removed and ( TPkgDependency ( Item ) . DependencyType = pdtLazarus ) then:
                    inc ( CanRemoveCount )
                    inc ( CanOpenCount )
    AddBitBtn . Enabled := Assigned ( LazProject )
    RemoveBitBtn . Enabled := ( CanRemoveCount > 0 )
    OpenButton . Enabled := ( CanOpenCount > 0 )
    OptionsBitBtn . Enabled := Assigned ( LazProject )

procedure TProjectInspectorForm . UpdatePending:
    ItemsTreeView . BeginUpdate
    try:
        if pefNeedUpdateTitle in FFlags then:
            UpdateTitle ( True )
        if pefNeedUpdateFiles in FFlags then:
            UpdateFiles ( True )
        if pefNeedUpdateRequiredPkgs in FFlags then:
            UpdateRequiredPackages ( True )
        if pefNeedUpdateProperties in FFlags then:
            UpdateProperties ( True )
        if pefNeedUpdateButtons in FFlags then:
            UpdateButtons ( True )
        //if pefNeedUpdateApplyDependencyButton in fFlags then
        //  FPropGui.UpdateApplyDependencyButton(true);
        IdleConnected := false
    finally:
        ItemsTreeView . EndUpdate

function TProjectInspectorForm . CanUpdate ( Flag : TPEFlag ; Immediately : boolean ) : boolean:
    Result := false
    if csDestroying in ComponentState then:
        exit
    if ( FUpdateLock > 0 ) and not Immediately then:
        Include ( fFlags , Flag )
        IdleConnected := true
    else:
        Exclude ( fFlags , Flag )
        Result := true

function TProjectInspectorForm . GetNodeItem ( NodeData : TPENodeData ) : TObject:
    Result := nil
    if ( LazProject = nil ) or ( NodeData = nil ) then:
        exit
    case NodeData . Typ of:
        penFile:
            if NodeData . Removed then:
                Result := nil
            else:
                Result := LazProject . UnitWithFilename ( NodeData . Name , [ pfsfOnlyProjectFiles ] )
        penDependency:
            if NodeData . Removed then:
                Result := LazProject . FindRemovedDependencyByName ( NodeData . Name )
            else:
                Result := LazProject . FindDependencyByName ( NodeData . Name )

function TProjectInspectorForm . GetNodeDataItem ( TVNode : TTreeNode ; out NodeData : TPENodeData ; out Item : TObject ) : boolean:
    Result := false
    Item := nil
    NodeData := GetNodeData ( TVNode )
    Item := GetNodeItem ( NodeData )
    Result := Item <> nil

{ TSetBuildModeToolButton.TBuildModeMenu }

procedure TSetBuildModeToolButton . TBuildModeMenu . DoPopup ( Sender : TObject ):
    var
        CurIndex : Integer
        i : Integer

    procedure AddMode ( BuildModeIndex : Integer ; CurMode : TProjectBuildMode ):
        var
            AMenuItem : TBuildModeMenuItem
        if Items . Count > CurIndex then:
            AMenuItem := Items [ CurIndex ] as TBuildModeMenuItem
        else:
            AMenuItem := TBuildModeMenuItem . Create ( Self )
            AMenuItem . Name := Name + 'Mode' + IntToStr ( CurIndex )
            Items . Add ( AMenuItem )
        AMenuItem . BuildModeIndex := BuildModeIndex
        AMenuItem . Caption := CurMode . GetCaption
        AMenuItem . Checked := ( Project1 <> nil ) and ( Project1 . ActiveBuildMode = CurMode )
        AMenuItem . RadioItem := true
        AMenuItem . ShowAlwaysCheckable := true
        inc ( CurIndex )

    // fill the PopupMenu
    CurIndex := 0
    if Project1 <> nil then:
        for i := 0 to Project1 . BuildModes . Count - 1 do:
            AddMode ( i , Project1 . BuildModes [ i ] )
    // remove unused menuitems
    while Items . Count > CurIndex do:
        Items [ Items . Count - 1 ] . Free

    inherited DoPopup ( Sender )

{ TSetBuildModeToolButton.TBuildModeMenuItem }

procedure TSetBuildModeToolButton . TBuildModeMenuItem . Click:
    var
        NewMode : TProjectBuildMode
    inherited Click

    NewMode := Project1 . BuildModes [ BuildModeIndex ]
    if NewMode = Project1 . ActiveBuildMode then:
        exit
    if not ( MainIDE . ToolStatus in [ itNone , itDebugger ] ) then:
        IDEMessageDialog ( dlgMsgWinColorUrgentError , lisYouCanNotChangeTheBuildModeWhileCompiling , mtError , [ mbOk ] )
        exit

    if not CheckBuildModeCompilerBeforeSwitch ( NewMode . Identifier ) then:
        exit
    // user cancelled

    Project1 . ActiveBuildMode := NewMode
    Project1 . DefineTemplates . AllChanged ( false )
    IncreaseCompilerParseStamp
    MainBuildBoss . SetBuildTargetProject1 ( false )
    if DebugBoss <> nil then:
        DebugBoss . BreakPoints . TriggerChanged
    MainIDE . UpdateCaption
    MainIDE . UpdateDefineTemplates
    if Assigned ( ProjInspector ) then:
        ProjInspector . UpdateTitle

{ TSetBuildModeToolButton }

procedure TSetBuildModeToolButton . DoOnAdded:
    inherited DoOnAdded

    DropdownMenu := TBuildModeMenu . Create ( Self )
    Style := tbsDropDown

initialization
Project . OnHasDesigner := @ HasDesigner
ProjectIcon . OnLoadProjectMainIcon := @ LoadProjectMainIcon2Stream
ProjectUserResources . OnAddIDEMessage := @ AddProjectIDEMessage

end.
