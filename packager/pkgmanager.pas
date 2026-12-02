{
 /***************************************************************************
                            pkgmanager.pas
                            --------------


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
    TPkgManager is the class for the global PkgBoss variable, which controls
    the whole package system in the IDE.
}
unit PkgManager

{$mode objfpc}
{$H+}

interface

{$I ide.inc}

{$DEFINE UseLRS}
{off $DEFINE VerbosePkgEditDrag}

// RTL, FCL
// LCL
// LazUtils
// Codetools
// BuildIntf
// IdeIntf
// IdeUtils
// IdeConfig
// IdePackager
// IdeProject
// FCL registration
// IDE
// This adds a GUI for InterPkgConflictFiles.
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} TypInfo , Math , Classes , SysUtils , Contnrs , AVL_Tree , Forms , Controls , Dialogs , Menus , ComCtrls , LazUTF8 , Laz2_XMLCfg , LazTracer , LazUtilities , LazStringUtils , LazFileUtils , LazFileCache , StringHashList , AvgLvlTree , ObjectLists , Translations , ProjResProc , CodeToolsConfig , CodeToolManager , CodeCache , BasicCodeTools , FileProcs , CodeTree , CTUnitGraph , ProjPackIntf , ProjectIntf , PackageIntf , PackageDependencyIntf , PackageLinkIntf , NewItemIntf , CompOptsIntf , IDEExternToolIntf , MacroIntf , ComponentReg , BaseIDEIntf , UnitResourceIntf , IDECommands , MenuIntf , IDEWindowIntf , LazIDEIntf , IDEMsgIntf , SrcEditorIntf , IdeIntfStrConsts , ComponentEditors , PropEdits , IDEDialogs , InputHistory , EnvironmentOpts , IDEOptionDefs , ModeMatrixOpts , RecentListProcs , SearchPathProcs , TransferMacros , IDECmdLine , IDEProcs , DialogProcs , BaseBuildManager , ParsedCompilerOpts , CompilerOptions , IdeConfStrConsts , IDETranslations , MiscOptions , IdeBuilder , IdePackagerStrConsts , BasePkgManager , PackageDefs , EditablePackage , PackageLinks , PackageSystem , InterPkgConflictFiles , Project , LazarusPackageIntf , MainBar , MainIntf , MainBase , LazarusIDEStrConsts , AddToPackageDlg , ProjPackEditing , OpenInstalledPkgDlg , PkgGraphExplorer , BrokenDependenciesDlg , BuildLazDialog , NewDialog , FindInFilesDlg , ProjectInspector , EditableProject , PackageEditor , SourceEditor , ProjPackChecks , AddFileToAPackageDlg , PublishModuleDlg , PkgLinksDlg , InstallPkgSetDlg , ConfirmPkgListDlg , etMessagesWnd , EnvGuiOptions , {$IFDEF EnableCheckInterPkgFiles} InterPkgConflictFileDlg , {$ENDIF} NewPkgComponentDlg

type

    TPackagePackageArray = specialize TObjectArray < TLazPackageID , TLazPackageID >
    TOwnerPackageArray = specialize TObjectArray < TObject , TLazPackageID >

    { TPkgManager }

    TPkgManager = class ( TBasePkgManager ):
        private
        // event handlers - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
        // package editor
        function PackageEditorAddToProject ( Sender : TObject ; APackage : TLazPackage ; OnlyTestIfPossible : boolean ) : TModalResult
        function PackageEditorCompilePackage ( Sender : TObject ; APackage : TLazPackage ; CompileClean , CompileRequired : boolean ) : TModalResult
        procedure PackageEditorCopyMoveFiles ( Sender : TObject )
        function PackageEditorCreateFile ( Sender : TObject ; Params : TAddToPkgResult ) : TModalResult
        function PackageEditorCreateMakefile ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        function PackageEditorCreateFpmakeFile ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        function PackageEditorDeleteAmbiguousFiles ( Sender : TObject ; {%H-} APackage : TLazPackage ; const Filename : string ) : TModalResult
        procedure PackageEditorDragDropTreeView ( Sender , Source : TObject ; X , Y : Integer )
        function PackageEditorDragOverTreeView ( Sender , Source : TObject ; X , Y : Integer ; out TargetTVNode : TTreeNode ; out TargetTVType : TTreeViewInsertMarkType ) : boolean
        function PackageEditorFindInFiles ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        function PackageEditorInstallPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        function PackageEditorOpenPackage ( Sender : TObject ; APackage : TEditablePackage ) : TModalResult
        function PackageEditorOpenPkgFile ( Sender : TObject ; PkgFile : TPkgFile ) : TModalResult
        function PackageEditorPublishPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        function PackageEditorRevertPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        function PackageEditorSavePackage ( Sender : TObject ; APackage : TEditablePackage ; SaveAs : boolean ) : TModalResult
        function PackageEditorUninstallPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        function PackageEditorViewPkgSource ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        procedure AfterWritePackage ( Sender : TObject ; Restore : boolean )
        procedure BeforeReadPackage ( Sender : TObject )
        procedure PackageEditorFreeEditor ( APackage : TEditablePackage )
        function PackageGraphCheckInterPkgFiles ( IDEObject : TObject ; PkgList : TFPList ; out FilesChanged : boolean ) : boolean
        // package graph
        function PackageGraphExplorerOpenPackage ( Sender : TObject ; APackage : TEditablePackage ) : TModalResult
        function PackageGraphExplorerOpenProject ( Sender : TObject ; AProject : TProject ) : TModalResult
        function PackageGraphExplorerUninstallPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult
        procedure PackageGraphAddPackage ( Pkg : TLazPackage )
        procedure PackageGraphBeginUpdate ( Sender : TObject )
        procedure PackageGraphChangePackageName ( APackage : TLazPackage ; const OldName : string )
        procedure PackageGraphDeletePackage ( APackage : TLazPackage )
        procedure PackageGraphDependencyModified ( ADependency : TPkgDependency )
        procedure PackageGraphEndUpdate ( Sender : TObject ; GraphChanged : boolean )
        procedure PackageGraphFindFPCUnit ( const AUnitName , Directory : string ; var Filename : string )
        // menu
        procedure MainIDEitmPkgOpenPackageFileClick ( Sender : TObject )
        procedure MainIDEitmPkgPkgGraphClick ( Sender : TObject )
        procedure MainIDEitmPkgEditInstallPkgsClick ( Sender : TObject )
        procedure MainIDEitmPkgAddCurFileToPkgClick ( Sender : TObject )
        procedure MainIDEitmPkgNewComponentClick ( Sender : TObject )
        procedure MainIDEitmPkgOpenPackageOfCurUnitClicked ( Sender : TObject )
        procedure MainIDEitmOpenRecentPackageClicked ( Sender : TObject )
        procedure MainIDEitmPkgOpenLoadedPackageClicked ( Sender : TObject )
        procedure MainIDEitmPkgNewPackageClick ( Sender : TObject )
        procedure MainIDEitmPackageLinksClicked ( Sender : TObject )

        // source editor
        procedure OpenPackageForCurrentSrcEditFile ( Sender : TObject )

        // LCL
        procedure ApplicationIdleHandler ( Sender : TObject ; var {%H-} Done : Boolean )

        // misc
        procedure GetDependencyOwnerDescription ( Dependency : TPkgDependency ; out Description : string )
        procedure GetDependencyOwnerDirectory ( Dependency : TPkgDependency ; out Directory : string )
        procedure PackageFileLoaded ( Sender : TObject )
        function DoBeforeCompilePackages ( aPkgList : TFPList ) : TModalResult
        function LoadDependencyList ( FirstDependency : TPkgDependency ; Quiet : boolean ) : TModalResult
        procedure CreateIDEWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean )
        function PackageGraphSrcEditFileIsModified ( const SrcFilename : string ) : boolean
        public
        // component palette
        procedure IDEComponentPaletteOpenPackage ( Sender : TObject ); override;
        // end event handlers - - - - - - - - - - - - - - - - - - - - - - - - - - -
        procedure IDEComponentPaletteOpenUnit ( Sender : TObject ); override;
        private
        // helper functions
        FLastLazarusSrcDir : string
        {$IFDEF UseLRS}
        FIconLRSSource : string
        {$ENDIF}
        function DoShowSavePackageAsDialog ( APackage : TEditablePackage ) : TModalResult
        function CheckPackageGraphForCompilation ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; const Directory : string ; ShowAbort : boolean ) : TModalResult
        procedure SaveAutoInstallDependencies
        procedure LoadStaticCustomPackages
        function LoadInstalledPackage ( const PackageName : string ; AddToAutoInstall : boolean ; var Quiet : boolean ) : TLazPackage
        procedure LoadAutoInstallPackages
        procedure AddUnitToProjectMainUsesSection ( AProject : TProject ; const AnUnitName , AnUnitInFilename : string )
        procedure AddToIconResource ( const aIconFile , aResName : string )
        // move files
        function CheckDrag ( Sender , Source : TObject ; X , Y : Integer ; out SrcFilesEdit , TargetFilesEdit : IFilesEditorInterface ; out aFileCount , aDependencyCount , aDirectoryCount : integer ; out TargetTVNode : TTreeNode ; out TargetTVType : TTreeViewInsertMarkType ) : boolean
        procedure FilesEditDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        function MoveFiles ( TargetFilesEdit , SrcFilesEdit : IFilesEditorInterface ; TargetDirectory : string ) : boolean
        function MoveFiles ( TargetFilesEdit , SrcFilesEdit : IFilesEditorInterface ; IDEFiles : TFPList ; TargetDirectory : string ) : boolean
        function CopyMoveFiles ( Sender : TObject ) : boolean
        function ResolveBrokenDependenciesOnline ( ABrokenDependencies : TFPList ) : TModalResult
        function ShowBrokenDependenciesReport ( Dependencies : TFPList ) : TModalResult
        // Components
        function FilterMissingDepsForUnit ( const UnitFilename : string ; InputPackageList : TPackagePackageArray ; out OutputPackageList : TOwnerPackageArray ) : TModalResult
        function GetUnitsAndDepsForComps ( ComponentClasses : TClassList ; out PackageList : TPackagePackageArray ; out UnitList : TStringList ) : TModalResult
        public
        constructor Create ( TheOwner : TComponent ); override;
        // initialization and menu
        destructor Destroy; override;
        procedure ConnectMainBarEvents; override;
        procedure ConnectSourceNotebookEvents; override;
        procedure SetupMainBarShortCuts; override;
        procedure SetRecentPackagesMenu; override;
        procedure AddToMenuRecentPackages ( const Filename : string )
        procedure SaveSettings; override;
        procedure ProcessCommand ( Command : word ; var Handled : boolean ); override;
        procedure SourceEditorPopupMenu ( const AddMenuItemProc : TAddMenuItemProc )
        // files
        procedure TranslateResourceStrings; override;
        function GetDefaultSaveDirectoryForFile ( const Filename : string ) : string; override;
        function OnRenameFile ( const OldFilename , NewFilename : string ; IsPartOfProject : boolean ) : TModalResult; override;
        function FindIncludeFileInProjectDependencies ( AProject : TLazProject ; const Filename : string ) : string; override;
        function GetOwnersOfUnit ( const UnitFilename : string ) : TFPList; override;
        procedure ExtendOwnerListWithUsedByOwners ( OwnerList : TFPList ); override;
        function GetSourceFilesOfOwners ( OwnerList : TFPList ) : TStrings; override;
        function GetUnitsOfOwners ( OwnerList : TFPList ; Flags : TPkgIntfGatherUnitTypes ) : TStrings; override;
        function GetPossibleOwnersOfUnit ( const UnitFilename : string ; Flags : TPkgIntfOwnerSearchFlags ) : TFPList; override;
        function GetPackageOfCurrentSourceEditor ( out APackage : TIDEPackage ) : TPkgFile
        function GetPackageOfSourceEditor ( out APackage : TIDEPackage ; ASrcEdit : TObject ) : TLazPackageFile; override;
        function FindVirtualUnitSource ( PkgFile : TPkgFile ) : string
        function SearchFile ( const AFilename : string ; SearchFlags : TSearchIDEFileFlags ; InObject : TObject ) : TPkgFile; override;
        function SearchUnitInDesigntimePackages ( const AnUnitName : string ; InObject : TObject ) : TPkgFile; override;
        function ShowFindInPackageFilesDlg ( APackage : TLazPackage ) : TModalResult

        // package graph
        function AddPackageToGraph ( APackage : TLazPackage ) : TModalResult
        procedure DoShowPackageGraph ( Show : boolean )
        procedure DoShowPackageGraphPathList ( PathList : TFPList ); override;
        function CheckUserSearchPaths ( aCompilerOptions : TBaseCompilerOptions ) : TModalResult; override;
        procedure LazarusSrcDirChanged; override;
        function GetPackageCount : integer; override;
        function GetPackages ( Index : integer ) : TIDEPackage; override;
        function FindPackageWithName ( const PkgName : string ; IgnorePackage : TIDEPackage = nil ) : TIDEPackage; override;
        function FindInstalledPackageWithUnit ( const AnUnitName : string ) : TIDEPackage; override;
        function IsPackageInstalled ( const PkgName : string ) : TIDEPackage; override;
        function IsOwnerDependingOnPkg ( AnOwner : TObject ; const PkgName : string ; out DependencyOwner : TObject ) : boolean; override;
        procedure GetRequiredPackages ( AnOwner : TObject ; out PkgList : TFPList ; Flags : TPkgIntfRequiredFlags = [ ] ); override;
        function AddDependencyToOwners ( OwnerList : TFPList ; APackage : TIDEPackage ; OnlyTestIfPossible : boolean = false ) : TModalResult; override;
        function AddDependencyToUnitOwners ( const OwnedFilename , RequiredUnitname : string ) : TModalResult; override;
        function RedirectPackageDependency ( APackage : TIDEPackage ) : TIDEPackage; override;
        procedure GetPackagesChangedOnDisk ( out ListOfPackages : TStringList ; IgnoreModifiedFlag : boolean = False ); override;
        // project
        function RevertPackages ( APackageList : TStringList ) : TModalResult; override;
        function OpenProjectDependencies ( AProject : TLazProject ; ReportMissing : boolean ) : TModalResult; override;
        function CheckProjectHasInstalledPackages ( AProject : TLazProject ; Interactive : boolean ) : TModalResult; override;
        function CanOpenDesignerForm ( AnUnitInfo : TLazProjectFile ; Interactive : boolean ) : TModalResult; override;
        function AddProjectDependency ( AProject : TLazProject ; APackage : TLazPackage ; OnlyTestIfPossible : boolean = false ) : TModalResult; override;
        function AddProjectDependency ( AProject : TLazProject ; ADependency : TPkgDependency ) : TModalResult; override;
        function AddProjectDependencies ( AProject : TLazProject ; const Packages : string ; OnlyTestIfPossible : boolean = false ) : TModalResult; override;
        function ProjectInspectorAddDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult; override;
        function ProjectInspectorRemoveDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult; override;
        function ProjectInspectorReAddDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult; override;
        procedure ProjectInspectorDragDropTreeView ( Sender , Source : TObject ; X , Y : Integer ); override;
        function ProjectInspectorDragOverTreeView ( Sender , Source : TObject ; X , Y : Integer ; out TargetTVNode : TTreeNode ; out TargetTVType : TTreeViewInsertMarkType ) : boolean
        // package editors
        procedure ProjectInspectorCopyMoveFiles ( Sender : TObject ); override;
        function CanCloseAllPackageEditors : TModalResult; override;
        function DoOpenPkgFile ( PkgFile : TPkgFile ) : TModalResult
        function DoNewPackage : TModalResult; override;
        function DoShowLoadedPkgDlg : TModalResult; override;
        function DoOpenPackage ( APackage : TLazPackage ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult; override;
        function DoOpenPackageWithName ( const APackageName : string ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult; override;
        function DoOpenPackageFile ( AFilename : string ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult; override;
        procedure OpenHiddenModifiedPackages; override;
        function DoSavePackage ( APackage : TLazPackage ; Flags : TPkgSaveFlags ) : TModalResult; override;
        function DoSaveAllPackages ( Flags : TPkgSaveFlags ) : TModalResult; override;
        function DoClosePackageEditor ( APackage : TLazPackage ) : TModalResult; override;
        function DoCloseAllPackageEditors : TModalResult; override;
        function DoAddActiveUnitToAPackage : TModalResult
        function DoNewPackageComponent : TModalResult
        function SavePackageFiles ( APackage : TLazPackage ) : TModalResult
        function WarnAboutMissingPackageFiles ( APackage : TLazPackage ) : TModalResult
        function AddPackageDependency ( APackage : TLazPackage ; const ReqPackage : string ; OnlyTestIfPossible : boolean = false ) : TModalResult; override;
        function ApplyDependency ( CurDependency : TPkgDependency ) : TModalResult; override;
        // package compilation
        function GetPackageOfEditorItem ( Sender : TObject ) : TIDEPackage; override;
        function DoCompileProjectDependencies ( AProject : TLazProject ; Flags : TPkgCompileFlags ) : TModalResult; override;
        function DoCompilePackage ( APackage : TIDEPackage ; Flags : TPkgCompileFlags ; ShowAbort : boolean ) : TModalResult; override;
        function CheckCompileTrust ( AProject : TLazProject ; APackage : TIDEPackage ) : TModalResult; override;
        function DoCreatePackageMakefile ( APackage : TLazPackage ; ShowAbort : boolean ) : TModalResult
        function DoCreatePackageFpmakefile ( APackage : TLazPackage ; ShowAbort : boolean ) : TModalResult

        // package installation
        procedure LoadInstalledPackages; override;
        procedure UnloadInstalledPackages
        function DoInstallPackage ( APackage : TLazPackage ) : TModalResult
        function DoUninstallPackage ( APackage : TLazPackage ; Flags : TPkgUninstallFlags ; ShowAbort : boolean ) : TModalResult
        function CheckInstallPackageList ( InstallPkgIDList : TObjectList ; UninstallPkgIDList : TObjectList = nil ; Flags : TPkgInstallInIDEFlags = [ ] ) : boolean; override;
        function InstallPackages ( PkgIdList : TObjectList ; Flags : TPkgInstallInIDEFlags = [ ] ) : TModalResult; override;
        function UninstallPackage ( APackage : TIDEPackage ; ShowAbort : boolean ) : TModalResult; override;
        procedure DoTranslatePackage ( APackage : TLazPackage )
        function DoOpenPackageSource ( APackage : TLazPackage ) : TModalResult
        function DoCompileAutoInstallPackages ( Flags : TPkgCompileFlags ; OnlyBase : boolean ) : TModalResult; override;
        function DoSaveAutoInstallConfig : TModalResult; override;
        function DoPublishPackage ( APackage : TLazPackage ; Flags : TPkgSaveFlags ; ShowDialog : boolean ) : TModalResult

        // components
        function AddUnitDepsForCompClasses ( const UnitFilename : string ; ComponentClasses : TClassList ; Quiet : boolean ) : TModalResult; override;
        // list of TUnitInfo
        function GetUsableComponentUnits ( CurRoot : TPersistent ) : TFPList; override;
        procedure IterateComponentNames ( CurRoot : TPersistent ; TypeData : PTypeData ; Proc : TGetStrProc ); override;
        function FindUsableComponent ( CurRoot : TPersistent ; const ComponentPath : string ) : TComponent; override;
        function FindReferencedRootComponent ( CurRoot : TPersistent ; const ComponentName : string ) : TComponent; override;

    { TLazPackageDescriptors }

    TLazPackageDescriptors = class ( TPackageDescriptors ):
        private
        fDestroying : boolean
        fItems : TFPList
        // list of TProjectDescriptor
        protected
        function GetItems ( Index : integer ) : TPackageDescriptor; override;
        public
        constructor Create
        destructor Destroy; override;
        function Count : integer; override;
        function GetUniqueName ( const Name : string ) : string; override;
        function IndexOf ( const Name : string ) : integer; override;
        function FindByName ( const Name : string ) : TPackageDescriptor; override;
        procedure RegisterDescriptor ( Descriptor : TPackageDescriptor ); override;
        procedure UnregisterDescriptor ( Descriptor : TPackageDescriptor ); override;
        procedure AddDefaultPackageDescriptors
        public
        property Items [ Index : integer ] : TPackageDescriptor read GetItems
        default

    { TPackageDescriptorStd }

    TPackageDescriptorStd = class ( TPackageDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;

var
    LazPackageDescriptors : TLazPackageDescriptors

    //procedure GetDescriptionOfDependencyOwner(Dependency: TPkgDependency; out Description: string);
    //procedure GetDirectoryOfDependencyOwner(Dependency: TPkgDependency; out Directory: string);

implementation

const
    constNewPackageName = 'NewPackage'
    //must be valid Pascal identifier, thus should not be allowed to be translated

procedure GetDescriptionOfDependencyOwner ( Dependency : TPkgDependency ; out Description : string ):
    var
        DepOwner : TObject
    DepOwner := Dependency . Owner
    if ( DepOwner <> nil ) then:
        if DepOwner is TLazPackage then:
            Description := Format ( lisPkgMangPackage , [ TLazPackage ( DepOwner ) . IDAsString ] )
        else if DepOwner is TProject then:
            Description := Format ( lisPkgMangProject , [ ExtractFileNameOnly ( TProject ( DepOwner ) . ProjectInfoFile ) ] )
        else if ( DepOwner = PkgBoss ) or ( DepOwner = PackageGraph ) then:
            Description := lisLazarus
        else:
            Description := dbgsName ( DepOwner )
    else:
        Description := Format ( lisPkgMangDependencyWithoutOwner , [ Dependency . AsString ] )

procedure GetDirectoryOfDependencyOwner ( Dependency : TPkgDependency ; out Directory : string ):
    var
        DepOwner : TObject
    DepOwner := Dependency . Owner
    if ( DepOwner <> nil ) then:
        if DepOwner is TLazPackage then:
            Directory := TLazPackage ( DepOwner ) . Directory
        else if DepOwner is TProject then:
            Directory := TProject ( DepOwner ) . Directory
        else if DepOwner = PkgBoss then:
            Directory := EnvironmentOptions . GetParsedLazarusDirectory
        else:
            Directory := ''
    else:
        Directory := ''

{ TPkgManager }

procedure TPkgManager . MainIDEitmPkgOpenPackageFileClick ( Sender : TObject ):
    var
        OpenDialog : TOpenDialog
        AFilename : string
        I : Integer
        OpenFlags : TPkgOpenFlags
    OpenDialog := TOpenDialog . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . Title := lisOpenPackageFile
        OpenDialog . Options := OpenDialog . Options + [ ofAllowMultiSelect ]
        OpenDialog . Filter := dlgFilterLazarusPackage + ' (*.lpk)|*.lpk' + '|' + dlgFilterAll + ' (' + FileMask + ')|' + FileMask
        if OpenDialog . Execute and ( OpenDialog . Files . Count > 0 ) then:
            OpenFlags := [ pofAddToRecent ]
            For I := 0 to OpenDialog . Files . Count - 1 do:
                AFilename := CleanAndExpandFilename ( OpenDialog . Files . Strings [ i ] )
                if i < OpenDialog . Files . Count - 1 then:
                    Include ( OpenFlags , pofMultiOpen )
                else:
                    Exclude ( OpenFlags , pofMultiOpen )
                if DoOpenPackageFile ( AFilename , OpenFlags , true ) = mrAbort then:
                    break
        InputHistories . StoreFileDialogSettings ( OpenDialog )
    finally:
        OpenDialog . Free

procedure TPkgManager . MainIDEitmPkgPkgGraphClick ( Sender : TObject ):
    DoShowPackageGraph ( true )

procedure TPkgManager . MainIDEitmPkgEditInstallPkgsClick ( Sender : TObject ):
    var
        RebuildIDE : Boolean
        PkgIDList : TObjectList
    if ShowEditInstallPkgsDialog ( PackageGraph . FirstInstallDependency , PkgIDList , RebuildIDE ) then:
        if RebuildIDE then:
            InstallPackages ( PkgIDList , [ piiifSkipChecks , piiifClear , piiifRebuildIDE ] )
        else:
            InstallPackages ( PkgIDList , [ piiifSkipChecks , piiifClear ] )
    FreeThenNil ( PkgIDList )

procedure TPkgManager . IDEComponentPaletteOpenPackage ( Sender : TObject ):
    if Sender is TEditablePackage then:
        DoOpenPackage ( TEditablePackage ( Sender ) , [ ] , false )

procedure TPkgManager . IDEComponentPaletteOpenUnit ( Sender : TObject ):
    var
        PkgComponent : TPkgComponent
        PkgFile : TPkgFile
        Filename : String
    if ( Sender = nil ) then:
        exit
    if ( Sender is TPkgFile ) then:
        DoOpenPkgFile ( TPkgFile ( Sender ) )
    else if ( Sender is TPkgComponent ) then:
        PkgComponent := TPkgComponent ( Sender )
        PkgFile := PkgComponent . PkgFile
        if PkgFile = nil then:
            exit
        Filename := ''
        if PkgFile . FileType = pftVirtualUnit then:
            Filename := FindVirtualUnitSource ( PkgFile )
        if Filename = '' then:
            Filename := PkgFile . GetFullFilename
        // open page somewhere
        MainIDE . DoOpenFileAndJumpToIdentifier ( Filename , PkgComponent . ComponentClass . ClassName , - 1 , - 1 , [ ofOnlyIfExists , ofAddToRecent , ofRegularFile , ofConvertMacros ] )

procedure TPkgManager . GetDependencyOwnerDescription ( Dependency : TPkgDependency ; out Description : string ):
    GetDescriptionOfDependencyOwner ( Dependency , Description )

procedure TPkgManager . GetDependencyOwnerDirectory ( Dependency : TPkgDependency ; out Directory : string ):
    GetDirectoryOfDependencyOwner ( Dependency , Directory )

procedure TPkgManager . PackageFileLoaded ( Sender : TObject ):
    DoCallNotifyHandler ( pihtPackageFileLoaded , Sender )

function TPkgManager . DoBeforeCompilePackages ( aPkgList : TFPList ) : TModalResult:
    // called before a bunch of packages are compiled

    function GetIgnorePkgOutDirID ( CurPkg : TLazPackage ) : string:
        Result := 'PkgOutDir#' + CurPkg . Filename + ':' + CurPkg . GetOutputDirectory

    var
        PkgWithProjOverriddenOutDirs : TFPList
        i : Integer
        CurPkg : TLazPackage
        OutDir : String
        IgnoreItem : TIgnoreIDEQuestionItem
        s : String
    Result := mrOk
    if MainIDEBar = nil then:
        exit
    // not interactive
    if InputHistories = nil then:
        exit

    if not Assigned ( OnGetMatrixOutputDirectoryOverride ) then:
        exit
    PkgWithProjOverriddenOutDirs := TFPList . Create
    try:
        for i := 0 to aPkgList . Count - 1 do:
            CurPkg := TLazPackage ( aPkgList [ i ] )
            OutDir := ''
            OnGetMatrixOutputDirectoryOverride ( CurPkg , OutDir , [ bmgtProject , bmgtSession ] )
            if OutDir <> '' then:
                IgnoreItem := InputHistories . Ignores . Find ( GetIgnorePkgOutDirID ( CurPkg ) )
                if ( IgnoreItem = nil ) then:
                    PkgWithProjOverriddenOutDirs . Add ( CurPkg )
        if PkgWithProjOverriddenOutDirs . Count > 0 then:
            s := ''
            for i := 0 to PkgWithProjOverriddenOutDirs . Count - 1 do:
                CurPkg := TLazPackage ( PkgWithProjOverriddenOutDirs [ i ] )
                OutDir := CreateRelativePath ( CurPkg . GetOutputDirectory , CurPkg . Directory )
                s += CurPkg . Name + ': ' + OutDir + LineEnding
            if IDEMessageDialog ( lisConfirmation , Format ( lisPkgTheProjectOverridesTheOutputDirectoryOfTheFollowin , [ LineEnding , LineEnding + LineEnding , s ] ) , mtWarning , [ mbOk , mbCancel ] ) <> mrOk then:
                exit ( mrCancel )
            // remember the answer
            for i := 0 to PkgWithProjOverriddenOutDirs . Count - 1 do:
                CurPkg := TLazPackage ( PkgWithProjOverriddenOutDirs [ i ] )
                InputHistories . Ignores . Add ( GetIgnorePkgOutDirID ( CurPkg ) , iiidForever )
    finally:
        PkgWithProjOverriddenOutDirs . Free

function TPkgManager . LoadDependencyList ( FirstDependency : TPkgDependency ; Quiet : boolean ) : TModalResult:
    var
        CurDependency : TPkgDependency
        OpenResult : TLoadPackageResult
    Result := mrCancel
    // load all packages
    CurDependency := FirstDependency
    while CurDependency <> nil do:
        OpenResult := PackageGraph . OpenDependency ( CurDependency , false )
        if OpenResult <> lprSuccess then:
            if not Quiet then:
                IDEMessageDialog ( lisCCOErrorCaption , Format ( lisUnableToLoadPackage , [ CurDependency . AsString ] ) , mtError , [ mbCancel ] )
            exit
        CurDependency := CurDependency . NextRequiresDependency
    Result := mrOk

procedure TPkgManager . OpenPackageForCurrentSrcEditFile ( Sender : TObject ):
    var
        APackage : TIDEPackage
    GetPackageOfCurrentSourceEditor ( APackage )
    if APackage is TEditablePackage then:
        DoOpenPackage ( TEditablePackage ( APackage ) , [ ] , false )

procedure TPkgManager . CreateIDEWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    var
        APackageName : String
        NewDependency : TPkgDependency
        APackage : TEditablePackage
        LoadResult : TLoadPackageResult
    //debugln(['TPkgManager.CreateIDEWindow ',aFormName]);
    if SysUtils . CompareText ( aFormName , NonModalIDEWindowNames [ nmiwPkgGraphExplorer ] ) = 0 then:
        DoShowPackageGraph ( false )
        AForm := PackageGraphExplorer
        if DoDisableAutoSizing then:
            AForm . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TPkgManager.CreateIDEWindow' ) {$ENDIF}
    else if SysUtils . CompareText ( PackageEditorWindowPrefix , copy ( aFormName , 1 , length ( PackageEditorWindowPrefix ) ) ) = 0 then:
        APackageName := copy ( aFormName , length ( PackageEditorWindowPrefix ) + 1 , length ( aFormName ) )
        if not IsValidPkgName ( APackageName ) then:
            exit
        NewDependency := TPkgDependency . Create
        try:
            NewDependency . PackageName := APackageName
            NewDependency . DependencyType := pdtLazarus
            LoadResult := PackageGraph . OpenDependency ( NewDependency , false )
            if LoadResult <> lprSuccess then:
                exit
        finally:
            NewDependency . Free
        APackage := TEditablePackage ( PackageGraph . FindPackageWithName ( APackageName , nil ) )
        if APackage = nil then:
            exit
        AForm := PackageEditors . CreateEditor ( APackage , DoDisableAutoSizing )

function TPkgManager . PackageGraphSrcEditFileIsModified ( const SrcFilename : string ) : boolean:
    var
        SrcEdit : TSourceEditor
    SrcEdit := SourceEditorManager . SourceEditorIntfWithFilename ( SrcFilename )
    Result := ( SrcEdit <> nil ) and SrcEdit . Modified

procedure TPkgManager . MainIDEitmPkgAddCurFileToPkgClick ( Sender : TObject ):
    DoAddActiveUnitToAPackage

procedure TPkgManager . MainIDEitmPkgNewComponentClick ( Sender : TObject ):
    DoNewPackageComponent

procedure TPkgManager . MainIDEitmPkgOpenPackageOfCurUnitClicked ( Sender : TObject ):
    var
        ActiveSourceEditor : TSourceEditorInterface
        ActiveUnitInfo : TEditableUnitInfo
        PkgFile : TPkgFile
    MainIDE . GetCurrentUnitInfo ( ActiveSourceEditor , ActiveUnitInfo )
    if ActiveSourceEditor = nil then:
        exit
    PkgFile := PackageGraph . FindFileInAllPackages ( ActiveUnitInfo . Filename , true , not ActiveUnitInfo . IsPartOfProject )
    if PkgFile = nil then:
        IDEMessageDialog ( lisProjAddPackageNotFound , lisPkgThisFileIsNotInAnyLoadedPackage , mtInformation , [ mbCancel ] )
    else:
        DoOpenPackageFile ( PkgFile . LazPackage . Filename , [ pofAddToRecent ] , false )

procedure TPkgManager . AfterWritePackage ( Sender : TObject ; Restore : boolean ):
    var
        Pkg : TLazPackage
    Pkg := ( Sender as TPackageIDEOptions ) . Package
    //debugln(['TPkgManager.AfterWritePackage ',Pkg, ' Restore=',Restore]);
    Pkg . DefineTemplates . AllChanged ( false )
    if Restore then:
        Pkg . RestoreOptions

procedure TPkgManager . BeforeReadPackage ( Sender : TObject ):
    ( Sender as TPackageIDEOptions ) . Package . BackupOptions

function TPkgManager . PackageEditorCompilePackage ( Sender : TObject ; APackage : TLazPackage ; CompileClean , CompileRequired : boolean ) : TModalResult:
    var
        Flags : TPkgCompileFlags
    Flags := [ ]
    if CompileClean then:
        Include ( Flags , pcfCleanCompile )
    if CompileRequired then:
        Include ( Flags , pcfCompileDependenciesClean )
    //debugln('TPkgManager.OnPackageEditorCompilePackage OS=',Globals.TargetOS);
    Result := DoCompilePackage ( APackage , Flags , false )

procedure TPkgManager . PackageEditorCopyMoveFiles ( Sender : TObject ):
    CopyMoveFiles ( Sender )

function TPkgManager . PackageEditorCreateMakefile ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := DoCreatePackageMakefile ( APackage , false )

function TPkgManager . PackageEditorCreateFpmakeFile ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := DoCreatePackageFpmakefile ( APackage , false )

{$IFDEF UseLRS}
procedure TPkgManager . AddToIconResource ( const aIconFile , aResName : string ):
    var
        BinFileStream : TFileStream
        ResMemStream : TMemoryStream
        ResType : String
        OldLen , NewLen : integer
    try:
        BinFileStream := TFileStream . Create ( aIconFile , fmOpenRead )
        try:
            ResMemStream := TMemoryStream . Create
            try:
                Assert ( BinFileStream . Position = 0 , 'TPkgManager.AddToIconResource: Stream.Position > 0' )
                ResType := UpperCase ( ExtractFileExt ( aIconFile ) )
                if ResType <> '' then:
                    Delete ( ResType , 1 , 1 )
                BinaryToLazarusResourceCode ( BinFileStream , ResMemStream , aResName , ResType )
                ResMemStream . Position := 0
                OldLen := Length ( FIconLRSSource )
                NewLen := ResMemStream . Size
                if NewLen > 0 then:
                    SetLength ( FIconLRSSource , OldLen + NewLen )
                    ResMemStream . Read ( FIconLRSSource [ OldLen + 1 ] , NewLen )
            finally:
                ResMemStream . Free
        finally:
            BinFileStream . Free
    except:
        on E : Exception do:
            MessageDlg ( lisCCOErrorCaption , Format ( lisErrorLoadingFile2 , [ aIconFile ] ) + LineEnding + E . Message , mtError , [ mbCancel ] , 0 )
{$ELSE}
// ToDo: Use FPC's resource type (.res)
{$ENDIF}

function TPkgManager . PackageEditorCreateFile ( Sender : TObject ; Params : TAddToPkgResult ) : TModalResult:
    var
        LE : String
        UsesLine : String
        NewSource : String
        UnitDirectives : String
        IconLRSFilename : String
        ResName : String
        CodeBuf : TCodeBuffer
    Result := mrCancel
    // create icon resource
    if Params . IconNormFile <> '' then:
        IconLRSFilename := ChangeFileExt ( Params . UnitFilename , '' ) + '_icon.lrs'
        CodeBuf := CodeToolBoss . CreateFile ( IconLRSFilename )
        if CodeBuf = nil then:
            debugln ( [ 'Error: (lazarus) [TPkgManager.PackageEditorCreateFile] file create failed: ' , IconLRSFilename ] )
            exit
        FIconLRSSource := ''
        ResName := ExtractFileNameOnly ( Params . NewClassName )
        AddToIconResource ( Params . IconNormFile , ResName )
        if Params . Icon150File <> '' then:
            AddToIconResource ( Params . Icon150File , ResName + '_150' )
        if Params . Icon200File <> '' then:
            AddToIconResource ( Params . Icon200File , ResName + '_200' )
        CodeBuf . Source := FIconLRSSource
        Result := SaveCodeBuffer ( CodeBuf )
        if Result <> mrOk then:
            exit
    else:
        IconLRSFilename := ''
    // create sourcecode
    UsesLine := 'Classes, SysUtils'
    if PackageGraph . FindDependencyRecursively ( Params . Pkg . FirstRequiredDependency , 'LCL' ) <> nil then:
        UsesLine := UsesLine + ', LResources, Forms, Controls, Graphics, Dialogs'
    if ( System . Pos ( Params . UsedUnitname , UsesLine ) < 1 ) and ( Params . UsedUnitname <> '' ) then:
        UsesLine := UsesLine + ', ' + Params . UsedUnitname
    UnitDirectives := '{$mode objfpc}{$H+}'
    if Params . Pkg <> nil then:
        UnitDirectives := TFileDescPascalUnit . CompilerOptionsToUnitDirectives ( Params . Pkg . CompilerOptions )
    LE := LineEnding
    NewSource := 'unit ' + Params . Unit_Name + ';' + LE + LE + UnitDirectives + LE + LE + 'interface' + LE + LE + 'uses' + LE + ' ' + UsesLine + ';' + LE + LE + 'type' + LE + ' ' + Params . NewClassName + ' = class(' + Params . AncestorType + ')' + LE + ' private' + LE + LE + ' protected' + LE + LE + ' public' + LE + LE + ' published' + LE + LE + ' end;' + LE + LE + 'procedure Register;' + LE + LE + 'implementation' + LE + LE + 'procedure Register;' + LE + 'begin' + LE
    if IconLRSFilename <> '' then:
        NewSource := NewSource + ' {$I ' + ExtractFileName ( IconLRSFilename ) + '}' + LE
    NewSource := NewSource + ' RegisterComponents(''' + Params . PageName + ''',[' + Params . NewClassName + ']);' + LE + 'end;' + LE + LE + 'end.' + LE

    FileDescriptorUnit . Owner := Params . Pkg
    try:
        Result := MainIDE . DoNewEditorFile ( FileDescriptorUnit , Params . UnitFilename , NewSource , [ nfOpenInEditor , nfIsNotPartOfProject , nfSave , nfAddToRecent ] )
    finally:
        FileDescriptorUnit . Owner := nil

function TPkgManager . PackageEditorDeleteAmbiguousFiles ( Sender : TObject ; APackage : TLazPackage ; const Filename : string ) : TModalResult:
    Result := BuildBoss . DeleteAmbiguousFiles ( Filename )

procedure TPkgManager . PackageEditorDragDropTreeView ( Sender , Source : TObject ; X , Y : Integer ):
    FilesEditDragDrop ( Sender , Source , X , Y )

function TPkgManager . PackageEditorDragOverTreeView ( Sender , Source : TObject ; X , Y : Integer ; out TargetTVNode : TTreeNode ; out TargetTVType : TTreeViewInsertMarkType ) : boolean:
    var
        aFileCount : integer
        aDependencyCount : integer
        aDirectoryCount : integer
        TargetFilesEdit : IFilesEditorInterface
        SrcFilesEdit : IFilesEditorInterface
    Result := CheckDrag ( Sender , Source , X , Y , TargetFilesEdit , SrcFilesEdit , aFileCount , aDependencyCount , aDirectoryCount , TargetTVNode , TargetTVType )

function TPkgManager . PackageEditorFindInFiles ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := ShowFindInPackageFilesDlg ( APackage )

function TPkgManager . PackageEditorAddToProject ( Sender : TObject ; APackage : TLazPackage ; OnlyTestIfPossible : boolean ) : TModalResult:
    Result := AddProjectDependency ( Project1 , APackage , OnlyTestIfPossible )

function TPkgManager . PackageEditorInstallPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := DoInstallPackage ( APackage )

function TPkgManager . PackageEditorPublishPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := DoPublishPackage ( APackage , [ ] , true )

function TPkgManager . PackageEditorRevertPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    if ( not FilenameIsAbsolute ( APackage . Filename ) ) or ( not FileExistsUTF8 ( APackage . Filename ) ) then:
        exit ( mrCancel )
    Result := DoOpenPackageFile ( APackage . Filename , [ pofRevert ] , false )

function TPkgManager . PackageEditorUninstallPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := DoUninstallPackage ( APackage , [ ] , false )

function TPkgManager . PackageEditorOpenPkgFile ( Sender : TObject ; PkgFile : TPkgFile ) : TModalResult:
    Result := DoOpenPkgFile ( PkgFile )

procedure TPkgManager . PackageEditorFreeEditor ( APackage : TEditablePackage ):
    APackage . Editor := nil
    PackageGraph . ClosePackage ( APackage )

function TPkgManager . PackageGraphCheckInterPkgFiles ( IDEObject : TObject ; PkgList : TFPList ; out FilesChanged : boolean ) : boolean:
    Result := CheckInterPkgFiles ( IDEObject , PkgList , FilesChanged )

function TPkgManager . PackageEditorOpenPackage ( Sender : TObject ; APackage : TEditablePackage ) : TModalResult:
    Result := DoOpenPackage ( APackage , [ ] , false )

function TPkgManager . PackageEditorSavePackage ( Sender : TObject ; APackage : TEditablePackage ; SaveAs : boolean ) : TModalResult:
    if SaveAs then:
        Result := DoSavePackage ( APackage , [ psfSaveAs ] )
    else:
        Result := DoSavePackage ( APackage , [ ] )

function TPkgManager . PackageEditorViewPkgSource ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := DoOpenPackageSource ( APackage )

procedure TPkgManager . PackageGraphBeginUpdate ( Sender : TObject ):
    if PackageGraphExplorer <> nil then:
        PackageGraphExplorer . BeginUpdate

procedure TPkgManager . PackageGraphChangePackageName ( APackage : TLazPackage ; const OldName : string ):
    if PackageGraphExplorer <> nil then:
        PackageGraphExplorer . UpdatePackageName ( APackage , OldName )

procedure TPkgManager . PackageGraphDeletePackage ( APackage : TLazPackage ):
    var
        Pkg : TEditablePackage
    Assert ( APackage is TEditablePackage , 'TPkgManager.PackageGraphDeletePackage: APackage is not TEditablePackage' )
    Pkg := TEditablePackage ( APackage )
    if Pkg . Editor <> nil then:
        Pkg . Editor . Hide
        Pkg . Editor . Free

procedure TPkgManager . PackageGraphDependencyModified ( ADependency : TPkgDependency ):
    var
        DepOwner : TObject
    DepOwner := ADependency . Owner
    if DepOwner is TLazPackage then:
        TLazPackage ( DepOwner ) . Modified := true
    else if DepOwner is TProject then:
        TProject ( DepOwner ) . Modified := true

function TPkgManager . PackageGraphExplorerOpenPackage ( Sender : TObject ; APackage : TEditablePackage ) : TModalResult:
    Result := DoOpenPackage ( APackage , [ pofAddToRecent ] , false )

function TPkgManager . PackageGraphExplorerOpenProject ( Sender : TObject ; AProject : TProject ) : TModalResult:
    if AProject <> Project1 then:
        exit ( mrCancel )
    MainIDE . DoShowProjectInspector
    Result := mrOk

procedure TPkgManager . PackageGraphAddPackage ( Pkg : TLazPackage ):
    if FileExistsUTF8 ( Pkg . FileName ) then:
        LazPackageLinks . AddUserLink ( Pkg )
    if PackageGraphExplorer <> nil then:
        PackageGraphExplorer . UpdatePackageAdded ( Pkg )

procedure TPkgManager . PackageGraphEndUpdate ( Sender : TObject ; GraphChanged : boolean ):
    if GraphChanged then:
        IncreaseCompilerParseStamp
    if PackageGraphExplorer <> nil then:
        if GraphChanged then:
            PackageGraphExplorer . UpdateAll
        PackageGraphExplorer . EndUpdate
    if GraphChanged then:
        if PackageEditors <> nil then:
            PackageEditors . UpdateAllEditors ( false )
        if ProjInspector <> nil then:
            ProjInspector . UpdateRequiredPackages
        DoCallNotifyHandler ( pihtGraphChanged , Self )

procedure TPkgManager . PackageGraphFindFPCUnit ( const AUnitName , Directory : string ; var Filename : string ):
    if ( Directory <> '' ) and not FilenameIsAbsolute ( Directory ) then:
        RaiseGDBException ( Directory )
    //DebugLn('TPkgManager.PackageGraphFindFPCUnit "',Directory,'"');
    Filename := CodeToolBoss . DirectoryCachePool . FindUnitInUnitLinks ( Directory , AUnitName )

function TPkgManager . PackageGraphExplorerUninstallPackage ( Sender : TObject ; APackage : TLazPackage ) : TModalResult:
    Result := DoUninstallPackage ( APackage , [ ] , false )

procedure TPkgManager . MainIDEitmPkgNewPackageClick ( Sender : TObject ):
    DoNewPackage

procedure TPkgManager . MainIDEitmPkgOpenLoadedPackageClicked ( Sender : TObject ):
    DoShowLoadedPkgDlg

procedure TPkgManager . MainIDEitmPackageLinksClicked ( Sender : TObject ):
    ShowPackageLinks

procedure TPkgManager . MainIDEitmOpenRecentPackageClicked ( Sender : TObject ):

    procedure UpdateEnvironment:
        SetRecentPackagesMenu
        MainIDE . SaveEnvironment

    var
        AFilename : string
    // Hint holds the full filename, Caption may have a shortened form.
    AFileName := ( Sender as TIDEMenuItem ) . Hint
    if DoOpenPackageFile ( AFilename , [ pofAddToRecent ] , false ) = mrOk then:
        UpdateEnvironment
    else:
        // open failed
        if not FileExistsUTF8 ( AFilename ) then:
            // file does not exist -> delete it from recent file list
            EnvironmentOptions . RemoveFromRecentPackageFiles ( AFilename )
            UpdateEnvironment

procedure TPkgManager . ApplicationIdleHandler ( Sender : TObject ; var Done : Boolean ):
    if PackageGraph = nil then:
        Exit
    if MainIDE . ToolStatus <> itNone then:
        exit
    if ( Screen . ActiveCustomForm <> nil ) and ( fsModal in Screen . ActiveCustomForm . FormState ) then:
        exit
    PackageGraph . CloseUnneededPackages

function TPkgManager . DoShowSavePackageAsDialog ( APackage : TEditablePackage ) : TModalResult:
    var
        OldPkgFilename : String
        SaveDialog : TSaveDialog
        NewFileName : String
        NewPkgName : String
        ConflictPkg : TLazPackage
        PkgFile : TPkgFile
        LowerFilename : String
        BrokenDependencies : TFPList
        RenameDependencies : Boolean
        OldPkgName : String
        NewMainUnitFileName : String

    procedure RenamePackageInProject:
        var
            AProject : TProject
            OldUnitName : String
            NewUnitName : String
        AProject := Project1
        if ( pfMainUnitIsPascalSource in AProject . Flags ) and ( AProject . MainUnitInfo <> nil ) then:
            OldUnitName := OldPkgName
            NewUnitName := APackage . Name
            if ( OldUnitName <> NewUnitName ) then:
                MainIDE . SaveSourceEditorChangesToCodeCache ( nil )
                if CodeToolBoss . RenameUsedUnit ( AProject . MainUnitInfo . Source , OldUnitName , NewUnitName , '' ) then:
                    AProject . MainUnitInfo . Modified := true

    OldPkgFilename := APackage . Filename
    OldPkgName := APackage . Name

    SaveDialog := TSaveDialog . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( SaveDialog )
        SaveDialog . Title := Format ( lisPkgMangSavePackageLpk , [ APackage . IDAsString ] )
        SaveDialog . Filter := dlgFilterLazarusPackage + ' (*.lpk)|*.lpk' + '|' + dlgFilterAll + ' (' + FileMask + ')|' + FileMask
        if APackage . HasDirectory then:
            SaveDialog . InitialDir := APackage . Directory

        // build a nice package filename suggestion
        NewFileName := APackage . Name + '.lpk'
        SaveDialog . FileName := NewFileName

        repeat:
            Result := mrCancel

            if not SaveDialog . Execute then:
                // user cancels
                Result := mrCancel
                exit
            NewFileName := CleanAndExpandFilename ( SaveDialog . Filename )
            NewPkgName := ExtractFileNameOnly ( NewFilename )
            if APackage . MainUnitHasPkgName then:
                NewMainUnitFileName := ChangeFileExt ( NewFileName , '.pas' )
            else:
                NewMainUnitFileName := ''

            if PackageEditors . FindEditor ( NewPkgName ) <> nil then:
                Result := IDEMessageDialog ( lisPkgMangInvalidPackageName , Format ( lisPkgMangSaveAsAlreadyOpenedPackage , [ NewPkgName ] ) , mtInformation , [ mbRetry , mbAbort ] )
                if Result = mrAbort then:
                    exit
                continue
                // try again

            // check file extension
            if ExtractFileExt ( NewFilename ) = '' then:
                // append extension
                NewFileName := NewFileName + '.lpk'
            else if not FilenameExtIs ( NewFilename , '.lpk' , true ) then:
                Result := IDEMessageDialog ( lisPkgMangInvalidPackageFileExtension , lisPkgMangPackagesMustHaveTheExtensionLpk , mtInformation , [ mbRetry , mbAbort ] )
                if Result = mrAbort then:
                    exit
                continue
                // try again

            // check filename
            if not IsValidPkgName ( NewPkgName ) then:
                Result := IDEMessageDialog ( lisPkgMangInvalidPackageName , Format ( lisPkgMangThePackageNameIsNotAValidPackageNamePleaseChooseAn , [ NewPkgName , LineEnding ] ) , mtInformation , [ mbRetry , mbAbort ] )
                if Result = mrAbort then:
                    exit
                continue
                // try again

            // apply naming conventions

            if lowercase ( NewPkgName ) <> NewPkgName then:
                LowerFilename := ExtractFilePath ( NewFilename ) + lowercase ( ExtractFileName ( NewFilename ) )
                case EnvironmentOptions . CharcaseFileAction of:
                    ccfaAsk:
                        if IDEMessageDialog ( lisPkgMangRenameFileLowercase , Format ( lisPkgMangShouldTheFileRenamedLowercaseTo , [ LineEnding , LowerFilename ] ) , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
                            NewFileName := LowerFilename
                    ccfaAutoRename:
                        NewFileName := LowerFilename
                    ccfaIgnore:;

            // check unit name conflict
            if NewMainUnitFileName <> '' then:
                PkgFile := APackage . FindUnit ( NewPkgName )
                if PkgFile <> nil then:
                    Result := IDEMessageDialog ( lisNameConflict , lisThePackageAlreadyContainsAUnitWithThisName , mtWarning , [ mbRetry , mbAbort ] )
                    if Result = mrAbort then:
                        exit
                    continue
                    // try again

            // check package name conflict
            ConflictPkg := PackageGraph . FindPackageWithName ( NewPkgName , APackage )
            if ConflictPkg <> nil then:
                Result := IDEMessageDialog ( lisPkgMangPackageNameAlreadyExists , Format ( lisPkgMangThereIsAlreadyAnotherPackageWithTheName , [ NewPkgName , LineEnding , ConflictPkg . IDAsString , LineEnding , ConflictPkg . Filename ] ) , mtInformation , [ mbRetry , mbAbort , mbIgnore ] )
                if Result = mrAbort then:
                    exit
                if Result <> mrIgnore then:
                    continue
                // try again

            // check file name conflict with project
            if ( NewMainUnitFileName <> '' ) and ( Project1 . ProjectUnitWithFilename ( NewMainUnitFileName ) <> nil ) then:
                Result := IDEMessageDialog ( lisPkgMangFilenameIsUsedByProject , Format ( lisPkgMangTheFileNameIsPartOfTheCurrentProject , [ NewFilename , LineEnding ] ) , mtInformation , [ mbRetry , mbAbort ] )
                if Result = mrAbort then:
                    exit
                continue
                // try again

            // check file name conflicts with files in other packages
            if ( NewMainUnitFileName <> '' ) then:
                PkgFile := PackageGraph . FindFileInAllPackages ( NewMainUnitFileName , true , false )
                if PkgFile <> nil then:
                    Result := IDEMessageDialog ( lisPkgMangFilenameIsUsedByOtherPackage , Format ( lisPkgMangTheFileNameIsUsedByThePackageInFile , [ NewFilename , LineEnding , PkgFile . LazPackage . IDAsString , LineEnding , PkgFile . LazPackage . Filename ] ) , mtWarning , [ mbRetry , mbAbort ] )
                    if Result = mrAbort then:
                        exit
                    continue
                    // try again

            // check for broken dependencies
            BrokenDependencies := PackageGraph . GetBrokenDependenciesWhenChangingPkgID ( APackage , NewPkgName , APackage . Version )
            RenameDependencies := false
            try:
                if BrokenDependencies . Count > 0 then:
                    Result := ShowBrokenDependencies ( BrokenDependencies )
                    if Result = mrOK then:
                        // = Yes
                        RenameDependencies := true
                    else if Result <> mrClose then:
                        // <> Ignore
                        exit
            finally:
                BrokenDependencies . Free

            // check existing file
            if ( CompareFilenames ( NewFileName , OldPkgFilename ) <> 0 ) then:
                if FileExistsUTF8 ( NewFileName ) then:
                    Result := IDEMessageDialog ( lisPkgMangReplaceFile , Format ( lisPkgMangReplaceExistingFile , [ NewFilename ] ) , mtConfirmation , [ mbOk , mbCancel ] )
                    if Result <> mrOk then:
                        exit
                if FileExistsUTF8 ( NewMainUnitFileName ) then:
                    Result := IDEMessageDialog ( lisPkgMangReplaceFile , Format ( lisPkgMangReplaceExistingFile , [ NewFilename ] ) , mtConfirmation , [ mbOk , mbCancel ] )
                    if Result <> mrOk then:
                        exit

            // check if new file is read/writable
            Result := CheckCreatingFile ( NewFileName , true )
            if Result = mrAbort then:
                exit

        until Result <> mrRetry
    finally:
        InputHistories . StoreFileDialogSettings ( SaveDialog )
        SaveDialog . Free

    // set filename
    APackage . Filename := NewFilename
    if Assigned ( APackage . Editor ) then:
        APackage . Editor . LazPackage := APackage
    //force package editor name change!

    // rename package
    PackageGraph . ChangePackageID ( APackage , NewPkgName , APackage . Version , RenameDependencies , true )
    SaveAutoInstallDependencies
    RenamePackageInProject

    //update LastOpenPackages list
    EnvironmentOptions . LastOpenPackages . Remove ( OldPkgFilename )
    EnvironmentOptions . LastOpenPackages . Add ( NewFileName )
    MainIDE . SaveEnvironment

    // clean up old package file to reduce ambiguousities
    if FileExistsUTF8 ( OldPkgFilename ) and ( CompareFilenames ( OldPkgFilename , NewFilename ) <> 0 ) then:
        if IDEMessageDialog ( lisPkgMangDeleteOldPackageFile , Format ( lisPkgMangDeleteOldPackageFile2 , [ OldPkgFilename ] ) , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
            if DeleteFileUTF8 ( OldPkgFilename ) then:
                RemoveFromRecentList ( OldPkgFilename , EnvironmentOptions . RecentPackageFiles , rltFile )
            else:
                IDEMessageDialog ( lisPkgMangDeleteFailed , Format ( lisPkgMangUnableToDeleteFile , [ OldPkgFilename ] ) , mtError , [ mbOk ] )

    // success
    Result := mrOk

function TPkgManager . CheckPackageGraphForCompilation ( APackage : TLazPackage ; FirstDependency : TPkgDependency ; const Directory : string ; ShowAbort : boolean ) : TModalResult:
    var
        PathList : TFPList
        Dependency : TPkgDependency
        PkgFile1 , PkgFile2 : TPkgFile
        ConflictPkg : TLazPackage
        s : String
        Btns : TMsgDlgButtons
        PkgList : TFPList
        i : Integer
    {$IFDEF VerbosePkgCompile}
    debugln ( 'TPkgManager.CheckPackageGraphForCompilation A' )
    {$ENDIF}
    if ShowAbort then:
        Btns := [ mbCancel ]
    // will be replaced to Ignore
    else:
        Btns := [ mbOK ]
    PathList := nil
    PkgList := nil
    try:
        // check for unsaved packages
        PathList := PackageGraph . FindUnsavedDependencyPath ( APackage , FirstDependency )
        if PathList <> nil then:
            DoShowPackageGraphPathList ( PathList )
            Result := IDEMessageDialogAb ( lisPkgMangUnsavedPackage , lisPkgMangThereIsAnUnsavedPackageInTheRequiredPackages , mtError , [ mbCancel ] , ShowAbort )
            exit

        // check for broken dependencies
        PathList := PackageGraph . FindBrokenDependencyPath ( APackage , FirstDependency )
        if PathList <> nil then:
            if ( PathList . Count = 1 ) then:
                Dependency := TPkgDependency ( PathList [ 0 ] )
                if Dependency is TPkgDependency then:
                    // check if project
                    if Dependency . Owner is TProject then:
                        MainIDE . DoShowProjectInspector
                        Result := IDEMessageDialogAb ( lisPkgMangBrokenDependency , Format ( lisPkgMangTheProjectRequiresThePackageButItWasNotFound , [ Dependency . AsString , LineEnding ] ) , mtError , Btns , ShowAbort )
                        if not ShowAbort then:
                            Result := mrCancel
                        // User confirmed error, implicitly cancel the action
                        exit
            DoShowPackageGraphPathList ( PathList )
            Result := IDEMessageDialogAb ( lisPkgMangBrokenDependency , lisPkgMangRequiredPackagesWereNotFound , mtError , Btns , ShowAbort )
            if not ShowAbort then:
                Result := mrCancel
            // User confirmed error, implicitly cancel the action
            exit

        // check for cycle dependencies
        PathList := PackageGraph . FindCycleDependencyPath ( APackage , FirstDependency )
        if PathList <> nil then:
            DoShowPackageGraphPathList ( PathList )
            Result := IDEMessageDialogAb ( lisPkgMangCircularDependencies , lisPkgMangThereIsACircularDependency , mtError , Btns , ShowAbort )
            if not ShowAbort then:
                Result := mrCancel
            // User confirmed error, implicitly cancel the action
            exit

        // check for all used package with wrong
        PackageGraph . GetAllRequiredPackages ( APackage , FirstDependency , PkgList )
        if ( PkgList <> nil ) then:
            for i := 0 to PkgList . Count - 1 do:
                Result := CheckUserSearchPaths ( TLazPackage ( PkgList [ i ] ) . CompilerOptions )
                if Result <> mrOk then:
                    exit ( mrCancel )

        // check for a package that compiles to the default FPC search path
        PathList := PackageGraph . FindPkgOutputInFPCSearchPath ( APackage , FirstDependency )
        if PathList <> nil then:
            ConflictPkg := TObject ( PathList [ PathList . Count - 1 ] ) as TLazPackage
            DoShowPackageGraphPathList ( PathList )
            Result := IDEMessageDialogAb ( lisPkgMangCircularDependencies , Format ( lisPkgMangThePackageIsCompiledAutomaticallyAndItsOutputDirec , [ ConflictPkg . Name , ConflictPkg . GetOutputDirectory , LineEnding + LineEnding , LineEnding ] ) , mtError , Btns , ShowAbort )
            if not ShowAbort then:
                Result := mrCancel
            // User confirmed error, implicitly cancel the action
            exit

        // check for ambiguous units between packages
        if PackageGraph . FindAmbiguousUnits ( APackage , FirstDependency , PkgFile1 , PkgFile2 , ConflictPkg ) then:
            if ( PkgFile1 <> nil ) and ( PkgFile2 <> nil ) then:
                s := Format ( lisPkgMangThereAreTwoUnitsWithTheSameName1From2From , [ LineEnding + LineEnding , PkgFile1 . Filename , PkgFile1 . LazPackage . IDAsString , LineEnding , PkgFile2 . Filename , PkgFile2 . LazPackage . IDAsString ] ) + LineEnding
            else if ( PkgFile1 <> nil ) and ( ConflictPkg <> nil ) then:
                s := Format ( lisPkgMangThereIsAUnitWithTheSameNameAsAPackage1From2 , [ LineEnding + LineEnding , PkgFile1 . Filename , PkgFile1 . LazPackage . IDAsString , LineEnding , ConflictPkg . IDAsString ] ) + LineEnding
            else:
                s := 'Internal inconsistency FindAmbiguousUnits: ' + 'Please report this bug and how you got here.' + LineEnding
            Result := IDEMessageDialogAb ( lisPkgMangAmbiguousUnitsFound , Format ( lisPkgMangBothPackagesAreConnectedThisMeansEitherOnePackageU , [ s ] ) , mtError , Btns , ShowAbort )
            if not ShowAbort then:
                Result := mrCancel
            // User confirmed error, implicitly cancel the action
            exit

        // check for ambiguous units between packages and FPC units
        if PackageGraph . FindFPCConflictUnit ( APackage , FirstDependency , Directory , @ PackageGraphFindFPCUnit , PkgFile1 , ConflictPkg ) then:
            if ( ConflictPkg <> nil ) then:
                s := Format ( lisPkgMangThereIsAFPCUnitWithTheSameNameAsAPackage , [ LineEnding + LineEnding , ConflictPkg . IDAsString ] ) + LineEnding
            else if ( PkgFile1 <> nil ) then:
                s := Format ( lisPkgMangThereIsAFPCUnitWithTheSameNameFrom , [ LineEnding + LineEnding , PkgFile1 . Filename , PkgFile1 . LazPackage . IDAsString ] ) + LineEnding
            else:
                s := 'Internal inconsistency FindFPCConflictUnits: ' + 'Please report this bug and how you got here.' + LineEnding
            Result := IDEMessageDialogAb ( lisPkgMangAmbiguousUnitsFound , s , mtError , Btns , ShowAbort )
            if not ShowAbort then:
                Result := mrCancel
            // User confirmed error, implicitly cancel the action
            exit

    finally:
        PkgList . Free
        PathList . Free

    {$IFDEF VerbosePkgCompile}
    debugln ( 'TPkgManager.CheckPackageGraphForCompilation END' )
    {$ENDIF}
    Result := mrOk

procedure TPkgManager . SaveAutoInstallDependencies:
    var
        Dependency : TPkgDependency
        sl : TStringListUTF8Fast
    sl := TStringListUTF8Fast . Create
    Dependency := PackageGraph . FirstInstallDependency
    while Dependency <> nil do:
        if ( Dependency . LoadPackageResult = lprSuccess ) and ( not Dependency . RequiredPackage . Missing ) and ( not PackageGraph . IsCompiledInBasePackage ( Dependency . PackageName ) ) and ( not ( Dependency . RequiredPackage . PackageType in [ lptRunTime , lptRunTimeOnly ] ) ) then:
            if sl . IndexOf ( Dependency . PackageName ) < 0 then:
                sl . Add ( Dependency . PackageName )
                //DebugLn('TPkgManager.SaveAutoInstallDependencies A ',Dependency.PackageName);
        Dependency := Dependency . NextRequiresDependency
    MiscellaneousOptions . BuildLazProfiles . StaticAutoInstallPackages . Assign ( sl )
    MiscellaneousOptions . Save
    sl . Free

procedure TPkgManager . LoadStaticCustomPackages:
    var
        StaticPackages : TFPList
        StaticPackage : PRegisteredPackage
        i : Integer
        APackage : TLazPackage
        Quiet : Boolean
    StaticPackages := LazarusPackageIntf . RegisteredPackages
    if StaticPackages = nil then:
        exit
    Quiet := GetSkipCheck ( skcMissingPackageFile )
    PackageGraph . AbortRegistration := false
    // register components in Lazarus packages
    for i := 0 to StaticPackages . Count - 1 do:
        StaticPackage := PRegisteredPackage ( StaticPackages [ i ] )
        //debugln(['TPkgManager.LoadStaticCustomPackages ',StaticPackage^.Name]);
        // check package name
        if not IsValidPkgName ( StaticPackage ^ . Name ) then:
            DebugLn ( 'Warning: (lazarus) [TPkgManager.LoadStaticCustomPackages] Invalid Package Name: "' , BinaryStrToText ( StaticPackage ^ . Name ) , '"' )
            continue
        // check Register procedure
        if ( StaticPackage ^ . RegisterProc = nil ) then:
            DebugLn ( 'Warning: (lazarus) [TPkgManager.LoadStaticCustomPackages]' , ' Package "' , StaticPackage ^ . Name , '" has no register procedure.' )
            continue
        // load package
        APackage := LoadInstalledPackage ( StaticPackage ^ . Name , KeepInstalledPackages , Quiet )
        PackageGraph . RegisterStaticPackage ( APackage , StaticPackage ^ . RegisterProc )
    PackageGraph . SortAutoInstallDependencies
    ClearRegisteredPackages

function TPkgManager . LoadInstalledPackage ( const PackageName : string ; AddToAutoInstall : boolean ; var Quiet : boolean ) : TLazPackage:
    var
        NewDependency : TPkgDependency
        PackageList : TStringList
    //DebugLn('TPkgManager.LoadInstalledPackage PackageName="',PackageName,'" Quiet=',Quiet);
    NewDependency := TPkgDependency . Create
    NewDependency . Owner := Self
    NewDependency . DependencyType := pdtLazarus
    NewDependency . PackageName := PackageName
    PackageGraph . OpenInstalledDependency ( NewDependency , pitStatic , Quiet )
    Result := NewDependency . RequiredPackage
    if AddToAutoInstall and ( Result <> nil ) then:
        if FindDependencyByNameInList ( PackageGraph . FirstInstallDependency , pddRequires , PackageName ) = nil then:
            NewDependency . RequiredPackage . AutoInstall := pitStatic
            NewDependency . AddToList ( PackageGraph . FirstInstallDependency , pddRequires )
        else:
            NewDependency . Free
        PackageList := MiscellaneousOptions . BuildLazProfiles . StaticAutoInstallPackages
        if PackageList . IndexOf ( PackageName ) < 0 then:
            PackageList . Add ( PackageName )
    else:
        NewDependency . Free

procedure TPkgManager . LoadAutoInstallPackages:
    FLastLazarusSrcDir := EnvironmentOptions . GetParsedLazarusDirectory
    PackageGraph . LoadAutoInstallPackages ( MiscellaneousOptions . BuildLazProfiles . StaticAutoInstallPackages )

procedure TPkgManager . AddUnitToProjectMainUsesSection ( AProject : TProject ; const AnUnitName , AnUnitInFilename : string ):
    // add unit to project main source file
    if ( pfMainUnitIsPascalSource in AProject . Flags ) and ( pfMainUnitHasUsesSectionForAllUnits in AProject . Flags ) and ( AProject . MainUnitInfo <> nil ) then:
        //debugln('TPkgManager.AddUnitToProjectMainUsesSection B ',AnUnitName);
        if ( AnUnitName <> '' ) then:
            MainIDE . SaveSourceEditorChangesToCodeCache ( nil )
            if CodeToolBoss . AddUnitToMainUsesSectionIfNeeded ( AProject . MainUnitInfo . Source , AnUnitName , AnUnitInFilename ) then:
                AProject . MainUnitInfo . Modified := true

function TPkgManager . CheckDrag ( Sender , Source : TObject ; X , Y : Integer ; out SrcFilesEdit , TargetFilesEdit : IFilesEditorInterface ; out aFileCount , aDependencyCount , aDirectoryCount : integer ; out TargetTVNode : TTreeNode ; out TargetTVType : TTreeViewInsertMarkType ) : boolean:

    function GetFilesEditIntf ( o : TObject ) : IFilesEditorInterface:
        var
            PkgEdit : TPackageEditorForm
            aProjInsp : TProjectInspectorForm
        Result := nil
        if o is TTreeView then:
            PkgEdit := PackageEditors . TreeViewToPkgEditor ( TTreeView ( o ) )
            if PkgEdit <> nil then:
                Result := PkgEdit
            else:
                aProjInsp := ProjInspector . TreeViewToInspector ( TTreeView ( o ) )
                if aProjInsp <> nil then:
                    Result := aProjInsp

    var
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
        Directory : String
        TV : TTreeView
    Result := false
    SrcFilesEdit := nil
    TargetFilesEdit := nil
    aFileCount := 0
    aDependencyCount := 0
    aDirectoryCount := 0
    TargetTVNode := nil
    TargetTVType := tvimNone

    // get source
    SrcFilesEdit := GetFilesEditIntf ( Source )
    if ( SrcFilesEdit = nil ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: unknown src=' , DbgSName ( Source ) ] )
        {$ENDIF}
        exit
    if SrcFilesEdit . FilesOwnerReadOnly or ( not FilenameIsAbsolute ( SrcFilesEdit . FilesBaseDirectory ) ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: src=' , DbgSName ( SrcFilesEdit . FilesOwner ) , ' readonly=' , SrcFilesEdit . FilesOwnerReadOnly , ' basedir=' , SrcFilesEdit . FilesBaseDirectory ] )
        {$ENDIF}
        exit

    // get target
    TargetFilesEdit := GetFilesEditIntf ( Sender )
    if ( TargetFilesEdit = nil ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: unknown target=' , DbgSName ( Sender ) ] )
        {$ENDIF}
        exit
    if TargetFilesEdit . FilesOwnerReadOnly or ( not FilenameIsAbsolute ( TargetFilesEdit . FilesBaseDirectory ) ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: target=' , DbgSName ( TargetFilesEdit . FilesOwner ) , ' readonly=' , SrcFilesEdit . FilesOwnerReadOnly , ' basedir=' , SrcFilesEdit . FilesBaseDirectory ] )
        {$ENDIF}
        exit

    //debugln(['TPkgManager.CheckDrag Src=',SrcFilesEdit.FilesOwnerName,' Target=',TargetFilesEdit.FilesOwnerName]);

    // check items
    aFileCount := 0
    aDependencyCount := 0
    aDirectoryCount := 0
    for i := 0 to SrcFilesEdit . FilesEditTreeView . SelectionCount - 1 do:
        TVNode := SrcFilesEdit . FilesEditTreeView . Selections [ i ]
        if SrcFilesEdit . GetNodeDataItem ( TVNode , NodeData , Item ) then:
            if NodeData . Removed then:
                exit
            // removed things cannot be moved
            if Item is TIDEOwnedFile then:
                if ( Item is TUnitInfo ) and ( TUnitInfo ( Item ) = TUnitInfo ( Item ) . Project . MainUnitInfo ) then:
                    continue
                inc ( aFileCount )
            else if Item is TPkgDependency then:
                inc ( aDependencyCount )
        else if SrcFilesEdit . IsDirectoryNode ( TVNode ) then:
            inc ( aDirectoryCount )
    if aFileCount + aDependencyCount + aDirectoryCount = 0 then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: nothing useful dragged' ] )
        {$ENDIF}
        exit
    if aDirectoryCount > 0 then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: move directory is not implemented' ] )
        {$ENDIF}
        exit
    if aDependencyCount > 0 then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: move dependency is not implemented' ] )
        {$ENDIF}
        exit
    if Sign ( aFileCount ) + Sign ( aDependencyCount ) + Sign ( aDirectoryCount ) > 1 then:
        // more than one type, but only one type can be dragged
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: more than one type Files=' , aFileCount , ' Deps=' , aDependencyCount , ' Dirs=' , aDirectoryCount ] )
        {$ENDIF}
        exit

    TV := TargetFilesEdit . FilesEditTreeView
    TargetTVNode := TV . GetNodeAt ( X , Y )
    if TargetTVNode = nil then:
        if aDependencyCount > 0 then:
            TargetTVNode := TargetFilesEdit . TVNodeRequiredPackages
        else:
            TargetTVNode := TargetFilesEdit . TVNodeFiles
        TargetTVType := tvimAsFirstChild
    if TargetFilesEdit . GetNodeDataItem ( TargetTVNode , NodeData , Item ) then:
        // move to specific position is not yet supported
        // => redirect to parent nodes
        repeat:
            TargetTVNode := TargetTVNode . Parent
            if TargetTVNode = nil then:
                exit
        until ( TargetTVNode = TargetFilesEdit . TVNodeFiles ) or ( TargetTVNode = TargetFilesEdit . TVNodeRequiredPackages ) or TargetFilesEdit . IsDirectoryNode ( TargetTVNode )
        TargetTVType := tvimAsFirstChild
    if TargetFilesEdit . IsDirectoryNode ( TargetTVNode ) or ( TargetTVNode = TargetFilesEdit . TVNodeFiles ) then:
        Directory := TargetFilesEdit . GetNodeFilename ( TargetTVNode )
        if not FilenameIsAbsolute ( Directory ) then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.CheckDrag: invalid target directory="' , Directory , '"' ] )
            {$ENDIF}
            exit
        TargetTVType := tvimAsFirstChild
        if aFileCount > 0 then:
            // drag files
        else if aDirectoryCount > 0 then:
            // drag directory
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.CheckDrag drag directory not implemented yet' ] )
            {$ENDIF}
            exit
        else:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.CheckDrag failed: expected files or directory' ] )
            {$ENDIF}
            exit
    else if TargetTVNode = TargetFilesEdit . TVNodeRequiredPackages then:
        if aDependencyCount = 0 then:
            exit
        // drag dependencies
        TargetTVType := tvimAsFirstChild
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag drag dependencies not implemented yet' ] )
        {$ENDIF}
        exit
    else:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: invalid target node: ' , TargetTVNode . Text ] )
        {$ENDIF}
        exit

    if ( SrcFilesEdit = TargetFilesEdit ) and ( TargetTVNode . Selected or TargetTVNode . MultiSelected ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.CheckDrag failed: target is selected' ] )
        {$ENDIF}
        exit

    Result := true

procedure TPkgManager . FilesEditDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    var
        aFileCount : integer
        aDependencyCount : integer
        aDirectoryCount : integer
        TargetTVNode : TTreeNode
        TargetTVType : TTreeViewInsertMarkType
        NodeData : TPENodeData
        Item : TObject
        aFile : TIDEOwnedFile
        Directory : String
        SrcFilesEdit : IFilesEditorInterface
        TargetFilesEdit : IFilesEditorInterface
    if not CheckDrag ( Sender , Source , X , Y , SrcFilesEdit , TargetFilesEdit , aFileCount , aDependencyCount , aDirectoryCount , TargetTVNode , TargetTVType ) then:
        ShowMessage ( 'drop failed, dragover was wrong' )
        exit

    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPkgManager.FilesEditDragDrop START Src=' , SrcFilesEdit . FilesOwnerName , ' Target=' , TargetFilesEdit . FilesOwnerName , ' FileCount=' , aFileCount , ' DepCount=' , aDependencyCount , ' DirCount=' , aDirectoryCount ] )
    {$ENDIF}
    if TargetFilesEdit . GetNodeDataItem ( TargetTVNode , NodeData , Item ) then:
        if Item is TIDEOwnedFile then:
            aFile := TIDEOwnedFile ( Item )
            if aFileCount = 0 then:
                exit
            // drag files
            Directory := ExtractFilePath ( aFile . GetFullFilename )
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.FilesEditDragDrop drag files to directory of ' , aFile . Filename ] )
            {$ENDIF}
            MoveFiles ( TargetFilesEdit , SrcFilesEdit , Directory )
        else if Item is TPkgDependency then:
            if aDependencyCount = 0 then:
                exit
            // ToDo: drag dependencies
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.FilesEditDragDrop: drag dependencies' ] )
            {$ENDIF}
            ShowMessage ( 'Not implemented yet: drag dependencies' )
    else if TargetFilesEdit . IsDirectoryNode ( TargetTVNode ) or ( TargetTVNode = TargetFilesEdit . TVNodeFiles ) then:
        Directory := TargetFilesEdit . GetNodeFilename ( TargetTVNode )
        if aFileCount > 0 then:
            // drag files
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.FilesEditDragDrop drag files to ' , TargetFilesEdit . FilesBaseDirectory ] )
            {$ENDIF}
            MoveFiles ( TargetFilesEdit , SrcFilesEdit , Directory )
        else if aDirectoryCount > 0 then:
            // drag directory
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.FilesEditDragDrop: drag directory' ] )
            {$ENDIF}
            ShowMessage ( 'Not implemented yet: drag directory' )
        else:
            ShowMessage ( 'I cannot drag that to a directory' )
    else if TargetTVNode = TargetFilesEdit . TVNodeRequiredPackages then:
        if aDependencyCount = 0 then:
            exit
        // ToDo: drag dependencies
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.FilesEditDragDrop: drag dependencies' ] )
        {$ENDIF}
        ShowMessage ( 'Not implemented yet: drag dependencies' )
    else:
        {$IFDEF VerbosePkgEditDrag}
        if TargetTVNode = nil then:
            debugln ( [ 'TPkgManager.FilesEditDragDrop TargetTVNode=nil' ] )
        else:
            debugln ( [ 'TPkgManager.FilesEditDragDrop TargetTVNode="' , TargetTVNode . Text , '"' ] )
        {$ENDIF}
    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPkgManager.FilesEditDragDrop END' ] )
    {$ENDIF}

function TPkgManager . MoveFiles ( TargetFilesEdit , SrcFilesEdit : IFilesEditorInterface ; TargetDirectory : string ) : boolean:
    var
        Files : TFPList
        // list of TPkgFile
        i : Integer
        TVNode : TTreeNode
        NodeData : TPENodeData
        Item : TObject
    Result := false
    if not FilenameIsAbsolute ( TargetDirectory ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.MoveFiles invalid TargetDirectory=' , TargetDirectory ] )
        {$ENDIF}
        exit
    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPkgManager.MoveFiles Target=' , TargetFilesEdit . FilesOwnerName , ' Src=' , SrcFilesEdit . FilesOwnerName , ' Dir="' , TargetDirectory , '"' ] )
    {$ENDIF}
    Files := TFPList . Create
    try:
        for i := 0 to SrcFilesEdit . FilesEditTreeView . SelectionCount - 1 do:
            TVNode := SrcFilesEdit . FilesEditTreeView . Selections [ i ]
            if not SrcFilesEdit . GetNodeDataItem ( TVNode , NodeData , Item ) then:
                continue
            if NodeData . Removed then:
                continue
            if not ( Item is TIDEOwnedFile ) then:
                continue
            if ( Item is TUnitInfo ) and ( TUnitInfo ( Item ) = TUnitInfo ( Item ) . Project . MainUnitInfo ) then:
                continue
            Files . Add ( Item )
        if Files . Count = 0 then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.MoveFiles no file feasable for moving' ] )
            {$ENDIF}
            exit ( true )

        Result := MoveFiles ( TargetFilesEdit , SrcFilesEdit , Files , TargetDirectory )
    finally:
        Files . Free

function TPkgManager . MoveFiles ( TargetFilesEdit , SrcFilesEdit : IFilesEditorInterface ; IDEFiles : TFPList ; TargetDirectory : string ) : boolean:
    var
        ChangedFilenames : TFilenameToStringTree
        // old to new file name
        AllChangedFilenames : TFilenameToStringTree
        // including resouce files
        NewFileToOldOwnedFile : TFilenameToPointerTree
        // filename to TIDEOwnedFile
        DeleteOld : Boolean
        UnitFilenameToResFileList : TFilenameToPointerTree
        // filename to TStringList
        SrcDirToPkg : TFilenameToPointerTree
        SrcPackage , TargetPackage : TLazPackage
        SrcProject , TargetProject : TProject
        SrcIsTarget : Boolean

    procedure DeleteNonExistingPkgFiles:
        var
            i : Integer
            CurFile : TIDEOwnedFile
            aFilename : String
        // ignore non existing files
        for i := IDEFiles . Count - 1 downto 0 do:
            CurFile := TIDEOwnedFile ( IDEFiles [ i ] )
            aFilename := CurFile . GetFullFilename
            if not FileExistsCached ( aFilename ) then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'TPkgManager.MoveFiles WARNING: file not found: ' , aFilename ] )
                {$ENDIF}
                IDEFiles . Delete ( i )

            if ( CurFile is TUnitInfo ) and ( TUnitInfo ( CurFile ) = TUnitInfo ( CurFile ) . Project . MainUnitInfo ) then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'TPkgManager.MoveFiles WARNING: main unit of project cannot be moved: ' , aFilename ] )
                {$ENDIF}
                IDEFiles . Delete ( i )

    function GetPkgProj ( FilesEdit : IFilesEditorInterface ; out aPkg : TLazPackage ; out aProject : TProject ) : boolean:
        var
            MainUnit : TUnitInfo
            Code : TCodeBuffer
            Tool : TCodeTool
        Result := false
        aPkg := nil
        aProject := nil
        if not FilenameIsAbsolute ( FilesEdit . FilesBaseDirectory ) then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.MoveFiles base dir not absolute: ' , FilesEdit . FilesBaseDirectory ] )
            {$ENDIF}
            exit

        if FilesEdit . FilesOwner is TLazPackage then:
            aPkg := TLazPackage ( FilesEdit . FilesOwner )
            Result := true
        else if FilesEdit . FilesOwner is TProject then:
            aProject := TProject ( FilesEdit . FilesOwner )
            MainUnit := aProject . MainUnitInfo
            if ( MainUnit <> nil ) and ( pfMainUnitIsPascalSource in aProject . Flags ) then:
                // check project main source for syntax errors
                if LoadCodeBuffer ( Code , MainUnit . Filename , [ lbfUpdateFromDisk , lbfCheckIfText ] , false ) <> mrOk then:
                    exit
                if not CodeToolBoss . Explore ( Code , Tool , true ) then:
                    {$IFDEF VerbosePkgEditDrag}
                    debugln ( [ 'TPkgManager.MoveFiles project main source has errors: ' , Code . Filename ] )
                    {$ENDIF}
                    LazarusIDE . DoJumpToCodeToolBossError
                    exit
            Result := true

    function FileIsUnit ( aFile : TIDEOwnedFile ) : boolean:
        if aFile is TPkgFile then:
            Result := TPkgFile ( aFile ) . FileType in PkgFileRealUnitTypes
        else:
            Result := FilenameIsPascalSource ( aFile . Filename )

    procedure AddResFile ( ResFiles : TStringList ; ResFile : string ):
        var
            NewResFile : String
        if not FilenameIsAbsolute ( ResFile ) then:
            exit
        if AllChangedFilenames . Contains ( ResFile ) then:
            exit
        if IndexInRecentList ( ResFiles , rltFile , ResFile ) >= 0 then:
            exit
        if not FileExistsCached ( ResFile ) then:
            exit
        ResFiles . Add ( ResFile )
        NewResFile := TargetDirectory + ExtractFilename ( ResFile )
        AllChangedFilenames [ ResFile ] := NewResFile

    function CollectFiles ( out MoveFileCount : integer ) : boolean:
        var
            i : Integer
            aFile : TIDEOwnedFile
            OldFilename : String
            NewFilename : String
            ResFileList : TStringList
            UnitResArr : TUnitResourcefileFormatArr
            j : Integer
            aFilename : String
            S2PItem : PStringToPointerTreeItem
        Result := false
        MoveFileCount := 0
        for i := 0 to IDEFiles . Count - 1 do:
            aFile := TIDEOwnedFile ( IDEFiles [ i ] )
            OldFilename := aFile . GetFullFilename
            NewFilename := TargetDirectory + ExtractFilename ( OldFilename )

            // check if two copied/moved files will get the same new file name
            if NewFileToOldOwnedFile . Contains ( NewFilename ) then:
                IDEMessageDialog ( lisConflictDetected , Format ( lisTwoMovedFilesWillHaveTheSameFileNameIn , [ #13 , aFile . Filename , #13 , TIDEOwnedFile ( NewFileToOldOwnedFile [ NewFilename ] ) . Filename , #13 , TargetFilesEdit . FilesOwnerName ] ) , mtError , [ mbCancel ] )
                exit
            NewFileToOldOwnedFile [ NewFilename ] := aFile

            if CompareFilenames ( NewFilename , OldFilename ) <> 0 then:
                // file be copied/moved to another directory
                debugln ( [ 'Hint: (lazarus) CollectFiles Old="' , OldFilename , '"' ] )
                debugln ( [ 'Hint: (lazarus) New="' , NewFilename , '"' ] )
                inc ( MoveFileCount )
                ChangedFilenames [ OldFilename ] := NewFilename
                AllChangedFilenames [ OldFilename ] := NewFilename

                // check resource file
                if FileIsUnit ( aFile ) then:
                    ResFileList := TStringList . Create
                    UnitFilenameToResFileList [ OldFilename ] := ResFileList
                    AddResFile ( ResFileList , ChangeFileExt ( OldFilename , '.lfm' ) )
                    AddResFile ( ResFileList , ChangeFileExt ( OldFilename , '.dfm' ) )
                    AddResFile ( ResFileList , ChangeFileExt ( OldFilename , '.fmx' ) )
                    AddResFile ( ResFileList , ChangeFileExt ( OldFilename , '.lrs' ) )
                    UnitResArr := GetUnitResourcefileFormats
                    for j := 0 to length ( UnitResArr ) - 1 do:
                        aFilename := UnitResArr [ j ] . GetUnitResourceFilename ( OldFilename , true )
                        AddResFile ( ResFileList , aFilename )

        // remove res files, that are in IDEFiles
        for S2PItem in UnitFilenameToResFileList do:
            OldFilename := S2PItem ^ . Name
            ResFileList := TStringList ( S2PItem ^ . Value )
            for i := ResFileList . Count - 1 downto 0 do:
                if ChangedFilenames . Contains ( ResFileList [ i ] ) then:
                    ResFileList . Delete ( i )

        Result := true

    function CheckNewFilesDoNotExist : boolean:
        var
            S2SItem : PStringToStringItem
            OldFilename : String
            NewFilename : String
            ConflictFile : TIDEOwnedFile
            CurName : String
            ShortFilename : String
            r : TModalResult
            i : Integer
            WarnUnitClash : Boolean
            WarnNameClash : Boolean
            Cnt : Integer
            SrcEdit : TSourceEditor
        Result := false
        WarnUnitClash := true
        WarnNameClash := true
        for S2SItem in AllChangedFilenames do:
            OldFilename := S2SItem ^ . Name
            NewFilename := S2SItem ^ . Value
            if CompareFilenames ( OldFilename , NewFilename ) = 0 then:
                continue

            // check file does not exist
            if FileExistsCached ( NewFilename ) then:
                IDEMessageDialog ( lisConflictDetected , Format ( lisThereIsAlreadyAFileIn , [ #13 , NewFilename , #13 , TargetFilesEdit . FilesOwnerName ] ) , mtError , [ mbCancel ] )
                exit

            // close source editor
            repeat:
                SrcEdit := SourceEditorManager . SourceEditorIntfWithFilename ( NewFilename )
                if SrcEdit = nil then:
                    break
                if LazarusIDE . DoCloseEditorFile ( SrcEdit , [ cfSaveFirst , cfCloseDependencies , cfSaveDependencies ] ) <> mrOk then:
                    exit
            until false

            if ( not SrcIsTarget ) then:
                // warn duplicate names
                if FilenameIsPascalUnit ( NewFilename ) then:
                    // warn duplicate unit name
                    CurName := ExtractFileNameOnly ( NewFilename )
                    if TargetPackage <> nil then:
                        ConflictFile := TargetPackage . FindUnit ( CurName , true )
                    else if TargetProject <> nil then:
                        ConflictFile := TargetProject . UnitWithUnitname ( CurName )
                    else:
                        ConflictFile := nil
                    if ( ConflictFile <> nil ) and WarnUnitClash then:
                        ShortFilename := NewFilename
                        ShortFilename := CreateRelativePath ( ShortFilename , TargetFilesEdit . FilesBaseDirectory )
                        r := IDEMessageDialog ( lisDuplicateUnit , Format ( lisThereIsAlreadyAUnitInOldNewYouHaveToMakeSur , [ CurName , TargetFilesEdit . FilesOwnerName , #13 , ConflictFile . GetShortFilename ( true ) , #13 , ShortFilename , #13 , #13 , #13 ] ) , mtWarning , [ mbYes , mbYesToAll , mbCancel ] )
                        case r of:
                            mrYes:;
                            mrYesToAll:
                                WarnUnitClash := false
                            else:
                                exit
                else:
                    // warn duplicate file
                    if TargetPackage <> nil then:
                        Cnt := TargetPackage . FileCount
                    else if TargetProject <> nil then:
                        Cnt := TargetProject . FileCount
                    else:
                        Cnt := 0
                    for i := 0 to Cnt - 1 do:
                        if not WarnNameClash then:
                            continue
                        if TargetPackage <> nil then:
                            ConflictFile := TargetPackage . Files [ i ]
                        else if TargetProject <> nil then:
                            ConflictFile := TargetProject . Files [ i ]
                        else:
                            continue
                        ShortFilename := ExtractFilename ( NewFilename )
                        CurName := ExtractFileName ( ConflictFile . Filename )
                        if ( AnsiCompareText ( CurName , ShortFilename ) <> 0 ) and ( CompareFilenames ( CurName , ShortFilename ) <> 0 ) then:
                            continue
                        // name clash on this or other platforms => warn
                        ShortFilename := NewFilename
                        ShortFilename := CreateRelativePath ( ShortFilename , TargetFilesEdit . FilesBaseDirectory )
                        r := IDEMessageDialog ( lisDuplicateFileName , Format ( lisThereIsAlreadyAFileInOldNewContinue , [ CurName , TargetFilesEdit . FilesOwnerName , #13 , ConflictFile . GetShortFilename ( true ) , #13 , ShortFilename , #13 , #13 ] ) , mtWarning , [ mbYes , mbYesToAll , mbCancel ] )
                        case r of:
                            mrYes:;
                            mrYesToAll:
                                WarnNameClash := false
                            else:
                                exit
        Result := true

    function CloseSrcEditors : boolean:
        var
            i : Integer
            SrcEdit : TSourceEditorInterface
        for i := SourceEditorManagerIntf . SourceEditorCount - 1 downto 0 do:
            SrcEdit := SourceEditorManagerIntf . SourceEditors [ i ]
            if not AllChangedFilenames . Contains ( SrcEdit . FileName ) then:
                continue
            if LazarusIDE . DoCloseEditorFile ( SrcEdit , [ cfSaveFirst , cfCloseDependencies ] ) <> mrOk then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'CloseSrcEditors failed' ] )
                {$ENDIF}
                exit ( false )
        Result := true

    function ClearOldCompiledFiles : boolean:
        var
            OutDir : String
            CurFiles : TStrings
            OutFilename : String
            CurUnitName : String
            S2SItem : PStringToStringItem
            OldFilename : String
            SeparateOutDir : Boolean
            r : TModalResult
        Result := false
        // => clear output directory of Src
        if SrcPackage <> nil then:
            if PackageGraph . PreparePackageOutputDirectory ( SrcPackage , true ) <> mrOk then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'TPkgManager.MoveFiles PreparePackageOutputDirectory failed' ] )
                {$ENDIF}
                exit
        else if SrcProject <> nil then:
            OutDir := ChompPathDelim ( SrcProject . GetOutputDirectory )
            if not FilenameIsAbsolute ( OutDir ) then:
                exit ( true )
            CurFiles := nil
            try:
                CodeToolBoss . DirectoryCachePool . GetListing ( OutDir , CurFiles , false )
                for OutFilename in CurFiles do:
                    CurUnitName := ExtractFilenameOnly ( OutFilename )
                    for S2SItem in ChangedFilenames do:
                        OldFilename := S2SItem ^ . Name
                        if not FilenameIsPascalSource ( OldFilename ) then:
                            continue
                        if CompareTextCT ( CurUnitName , ExtractFileNameOnly ( OldFilename ) ) <> 0 then:
                            continue
                        // output filename and source have same unitname
                        SeparateOutDir := CompareFilenames ( ChompPathDelim ( ExtractFilePath ( OldFilename ) ) , OutDir ) <> 0
                        if FilenameExtIn ( OutFilename , [ 'ppu' , 'o' , 'ppl' , 'rst' , 'lrt' ] ) or ( SeparateOutDir and FilenameExtIn ( OutFilename , [ 'lrs' , 'lfm' ] ) ) then:
                            // automatically created file found => delete
                            r := DeleteFileInteractive ( OutFilename , [ mbCancel , mbIgnore ] )
                            if not ( r in [ mrOk , mrIgnore ] ) then:
                                exit
                        break
            finally:
                CurFiles . Free
        Result := true

    function CheckUsesSection ( Tool : TCodeTool ; UsesNode : TCodeTreeNode ; NewUnitFilename : string ) : boolean:
        // true if no warnings
        var
            AnUnitName , AnUnitInFilename : string
            OldUsedUnitCode : TCodeBuffer
            OldUsedUnitFilename : string
            Node : TCodeTreeNode
            NamePos : Integer
            OldCompiledUnitname : String
            CodePos : TCodeXYPosition
            Msg : String
            PkgName : String
            UsedPkg : TLazPackage
            NewUsedUnitFilename : String
        Result := true
        if UsesNode = nil then:
            exit
        // check that all used units are available in the target package
        Node := UsesNode . FirstChild
        while Node <> nil do:
            // read unit name
            AnUnitInFilename := ''
            AnUnitName := Tool . ExtractUsedUnitName ( Node , @ AnUnitInFilename )
            NamePos := Node . StartPos
            Node := Node . NextBrother
            if AnUnitName = '' then:
                continue
            // find unit file
            OldUsedUnitCode := Tool . FindUnitSource ( AnUnitName , AnUnitInFilename , false , NamePos )
            if ( OldUsedUnitCode = nil ) then:
                // no source found
                // => search for ppu
                OldCompiledUnitname := AnUnitName + '.ppu'
                OldUsedUnitFilename := Tool . DirectoryCache . FindCompiledUnitInCompletePath ( OldCompiledUnitname , false )
                if OldUsedUnitFilename = '' then:
                    // unit not found
                    // (that is ok, e.g. if the unit is used on another platform)
                    // => only warn
                    Msg := Format ( lisUnitNotFound , [ AnUnitName ] )
                    if not Tool . CleanPosToCaret ( NamePos , CodePos ) then:
                        continue
                    Result := false
                    IDEMessagesWindow . AddCustomMessage ( mluWarning , Msg , CodePos . Code . Filename , CodePos . Y , CodePos . X , lisMoveFiles )
                    continue
            else:
                // unit found
                OldUsedUnitFilename := OldUsedUnitCode . Filename
                if AllChangedFilenames . Contains ( OldUsedUnitFilename ) then:
                    // this unit will be moved too => ok
                    continue
            // OldUsedUnitFilename is now either a .pas/pp/p or .ppu file

            // search unit in new position
            NewUsedUnitFilename := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( ExtractFilePath ( NewUnitFilename ) , AnUnitName , AnUnitInFilename )
            if ( NewUsedUnitFilename = '' ) and ( AnUnitInFilename = '' ) then:
                NewUsedUnitFilename := CodeToolBoss . DirectoryCachePool . FindCompiledUnitInCompletePath ( ExtractFilePath ( NewUnitFilename ) , AnUnitName )
            if CompareFilenames ( OldUsedUnitFilename , NewUsedUnitFilename ) = 0 then:
                continue
            // not found or a different unit found

            if not Tool . CleanPosToCaret ( NamePos , CodePos ) then:
                continue

            // find package of used unit
            PkgName := ''
            UsedPkg := TLazPackage ( SrcDirToPkg [ ExtractFilePath ( OldUsedUnitFilename ) ] )
            if UsedPkg <> nil then:
                PkgName := UsedPkg . Name

            if NewUsedUnitFilename = '' then:
                // at the new position the unit cannot be found
                if PkgName = '' then:
                    Msg := Format ( lisUnitNotFoundAtNewPosition , [ AnUnitName , NewUnitFilename ] )
                else:
                    Msg := Format ( lisUnitRequiresPackage , [ AnUnitName , PkgName ] )
            else:
                // a different unit will be used
                Msg := Format ( lisDifferentUnitFoundAtNewPosition , [ AnUnitName , NewUnitFilename ] )

            Result := false
            IDEMessagesWindow . AddCustomMessage ( mluWarning , Msg , CodePos . Code . Filename , CodePos . Y , CodePos . X , lisMoveFiles )

    function CheckUsesSections : boolean:
        // check that all used units are available in the target package
        var
            i : Integer
            aFile : TIDEOwnedFile
            OldFilename : String
            Code : TCodeBuffer
            Tool : TCodeTool
            NewFilename : String
        if SrcIsTarget then:
            exit ( true )
        // moving files to another package/project
        if ( SrcPackage <> nil ) and ( PackageGraph . FindDependencyRecursively ( TargetFilesEdit . FirstRequiredDependency , SrcPackage ) <> nil ) then:
            // units are moved to higher level package/project
            // => no check needed
            exit ( true )

        // check that all used units are available in the target
        Result := true
        for i := 0 to IDEFiles . Count - 1 do:
            aFile := TIDEOwnedFile ( IDEFiles [ i ] )
            if not FileIsUnit ( aFile ) then:
                continue
            OldFilename := aFile . GetFullFilename
            NewFilename := ChangedFilenames [ OldFilename ]
            if CompareFilenames ( ExtractFilePath ( OldFilename ) , ExtractFilePath ( NewFilename ) ) = 0 then:
                continue
            if LoadCodeBuffer ( Code , OldFilename , [ lbfUpdateFromDisk , lbfCheckIfText ] , false ) <> mrOk then:
                exit
            CodeToolBoss . Explore ( Code , Tool , false )
            if not CheckUsesSection ( Tool , Tool . FindMainUsesNode , NewFilename ) then:
                Result := false
            if not CheckUsesSection ( Tool , Tool . FindImplementationUsesNode , NewFilename ) then:
                Result := false
        if not Result then:
            if IDEMessageDialog ( lisCCOWarningCaption , lisMovingTheseUnitsWillBreakTheirUsesSectionsSeeMessa , mtWarning , [ mbIgnore , mbCancel ] ) <> mrIgnore then:
                exit
            Result := true

    function ExtendSearchPaths : boolean:
        var
            i : Integer
            aFile : TIDEOwnedFile
            NewDir : String
            NewUnitPaths : String
            NewIncPaths : String
            OldFilename : String
            FileType : TPkgFileType
        NewUnitPaths := ''
        NewIncPaths := ''
        for i := 0 to IDEFiles . Count - 1 do:
            aFile := TIDEOwnedFile ( IDEFiles [ i ] )
            OldFilename := aFile . GetFullFilename
            NewDir := ChompPathDelim ( ExtractFilePath ( ChangedFilenames [ OldFilename ] ) )
            if aFile is TPkgFile then:
                FileType := TPkgFile ( aFile ) . FileType
            else:
                FileType := FileNameToPkgFileType ( OldFilename )
            case FileType of:
                pftUnit , pftMainUnit:
                    MergeSearchPaths ( NewUnitPaths , NewDir )
                pftInclude:
                    MergeSearchPaths ( NewIncPaths , NewDir )
        // unit paths
        if ( NewUnitPaths <> '' ) and not TargetFilesEdit . ExtendUnitSearchPath ( NewUnitPaths ) then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'ExtendSearchPaths ExtendUnitSearchPath failed: NewUnitPaths="' , NewUnitPaths , '"' ] )
            {$ENDIF}
            exit ( false )
        // include paths
        if ( NewIncPaths <> '' ) and not TargetFilesEdit . ExtendIncSearchPath ( NewIncPaths ) then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'ExtendSearchPaths ExtendIncSearchPath failed: NewIncPaths="' , NewIncPaths , '"' ] )
            {$ENDIF}
            exit ( false )
        Result := true

    function MoveOrCopyFile ( OldFilename : string ; MovedFiles : TFilenameToPointerTree ) : boolean:
        var
            NewFilename : String
            r : TModalResult
            OldPkgFile : TPkgFile
            NewPkgFile : TPkgFile
            NewFileType : TPkgFileType
            NewUnitName : String
            NewCompPrio : TComponentPriority
            NewResourceBaseClass : TPFComponentBaseClass
            NewHasRegisterProc : Boolean
            NewAddToUses : Boolean
            OldProjFile : TUnitInfo
            Code : TCodeBuffer
            NewProjFile : TUnitInfo
        Result := false
        // check if needed
        NewFilename := TargetDirectory + ExtractFilename ( OldFilename )
        if CompareFilenames ( NewFilename , OldFilename ) = 0 then:
            exit ( true )
        // check if already moved
        if MovedFiles . Contains ( OldFilename ) then:
            exit ( true )
        MovedFiles [ OldFilename ] := Self
        // copy or move file
        if FileExistsUTF8 ( OldFilename ) then:
            if DeleteOld then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'MoveOrCopyFile rename "' , OldFilename , '" to "' , NewFilename , '"' ] )
                {$ENDIF}
                r := RenameFileWithErrorDialogs ( OldFilename , NewFilename , [ mbAbort , mbIgnore ] )
            else:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'MoveOrCopyFile copy "' , OldFilename , '" to "' , NewFilename , '"' ] )
                {$ENDIF}
                r := CopyFileWithErrorDialogs ( OldFilename , NewFilename , [ mbAbort , mbIgnore ] )
            if not ( r in [ mrIgnore , mrOK ] ) then:
                debugln ( [ 'Error: (lazarus) MoveOrCopyFile: rename/copy failed: "' , OldFilename , '" to "' , NewFilename , '"' ] )
                exit
        else:
            if IDEMessageDialog ( lisCCOWarningCaption , Format ( lisFileNotFound5 , [ #13 , OldFilename ] ) , mtWarning , [ mbIgnore , mbCancel ] ) <> mrIgnore then:
                exit

        OldPkgFile := nil
        OldProjFile := nil
        if SrcPackage <> nil then:
            OldPkgFile := SrcPackage . FindPkgFile ( OldFilename , true , false )
            if OldPkgFile = nil then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'MoveOrCopyFile old file not in lpk: "' , OldFilename , '" pkg=' , SrcPackage . Name ] )
                {$ENDIF}
                // this is a resource file
                // => do not create an entry in the target
                exit ( true )
        else if SrcProject <> nil then:
            OldProjFile := TUnitInfo ( SrcProject . UnitWithFilename ( OldFilename , [ pfsfOnlyProjectFiles ] ) )
            if OldProjFile = nil then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'MoveOrCopyFile old file not in lpi: "' , OldFilename , '"' ] )
                {$ENDIF}
                // this is a resource file
                // => do not create an entry in the target
                exit ( true )
        else:
            raise Exception . Create ( 'implement me' )

        if OldPkgFile <> nil then:
            NewUnitName := OldPkgFile . Unit_Name
            NewFileType := OldPkgFile . FileType
            if NewFileType = pftMainUnit then:
                NewFileType := pftUnit
            NewCompPrio := OldPkgFile . ComponentPriority
            NewResourceBaseClass := OldPkgFile . ResourceBaseClass
            NewHasRegisterProc := OldPkgFile . HasRegisterProc
            NewAddToUses := OldPkgFile . AddToUsesPkgSection
        else:
            NewUnitName := OldProjFile . Unit_Name
            NewFileType := FileNameToPkgFileType ( OldFilename )
            NewCompPrio := ComponentPriorityNormal
            NewResourceBaseClass := OldProjFile . ResourceBaseClass
            NewHasRegisterProc := false
            NewAddToUses := true
            if NewFileType = pftUnit then:
                Code := CodeToolBoss . LoadFile ( OldFilename , true , false )
                if ( Code <> nil ) and ( TargetPackage <> nil ) then:
                    NewHasRegisterProc := CodeToolBoss . HasInterfaceRegisterProc ( Code )

        NewPkgFile := nil
        NewProjFile := nil
        if TargetPackage <> nil then:
            // create new TPkgFile
            NewPkgFile := TargetPackage . FindPkgFile ( NewFilename , true , false )
            if NewPkgFile = nil then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'MoveOrCopyFile create new "' , NewFilename , '" pkg=' , TargetPackage . Name ] )
                {$ENDIF}
                NewPkgFile := TargetPackage . AddFile ( NewFilename , NewUnitName , NewFileType , [ ] , NewCompPrio . Category )
            else:
                NewPkgFile . Unit_Name := NewUnitName
                NewFileType := NewFileType
                NewPkgFile . FileType := NewFileType
            NewPkgFile . ComponentPriority := NewCompPrio
            NewPkgFile . ResourceBaseClass := NewResourceBaseClass
            NewPkgFile . HasRegisterProc := NewHasRegisterProc
            if NewAddToUses and ( TargetPackage . FindUsedUnit ( ExtractFileNameOnly ( NewFilename ) , NewPkgFile ) <> nil ) then:
                // another unit with this name is already used
                NewPkgFile . AddToUsesPkgSection := false
            else:
                NewPkgFile . AddToUsesPkgSection := NewAddToUses
        else if TargetProject <> nil then:
            // create new TUnitInfo

            NewProjFile := TargetProject . UnitWithFilename ( NewFilename )
            if NewProjFile = nil then:
                NewProjFile := TEditableUnitInfo . Create ( nil )
                NewProjFile . Filename := NewFilename
                TargetProject . AddFile ( NewProjFile , false )
            NewProjFile . IsPartOfProject := true
            NewProjFile . ResourceBaseClass := NewResourceBaseClass
            if OldProjFile <> nil then:
                NewProjFile . HasResources := OldProjFile . HasResources
                NewProjFile . ComponentName := OldProjFile . ComponentName
                NewProjFile . ComponentResourceName := OldProjFile . ComponentResourceName
                NewProjFile . BuildFileIfActive := OldProjFile . BuildFileIfActive
                NewProjFile . RunFileIfActive := OldProjFile . RunFileIfActive
                NewProjFile . DisableI18NForLFM := OldProjFile . DisableI18NForLFM
            if ( not SrcIsTarget ) and ( pfMainUnitHasUsesSectionForAllUnits in TargetProject . Flags ) then:
                CodeToolBoss . AddUnitToMainUsesSection ( TargetProject . MainUnitInfo . Source , NewUnitName , '' )
                CodeToolBoss . SourceChangeCache . Apply
                TargetProject . MainUnitInfo . Modified := true
        else:
            raise Exception . Create ( 'implement me' )

        // delete old
        if DeleteOld then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'MoveOrCopyFile delete "' , OldFilename , '" from=' , SrcFilesEdit . FilesOwnerName ] )
            {$ENDIF}
            if OldPkgFile <> nil then:
                SrcPackage . DeleteFile ( OldPkgFile )
            else if OldProjFile <> nil then:
                OldProjFile . IsPartOfProject := false
                if ( not SrcIsTarget ) and ( pfMainUnitHasUsesSectionForAllUnits in SrcProject . Flags ) then:
                    CodeToolBoss . RemoveUnitFromAllUsesSections ( SrcProject . MainUnitInfo . Source , NewUnitName )
                    CodeToolBoss . SourceChangeCache . Apply
                    SrcProject . MainUnitInfo . Modified := true
            else:
                raise Exception . Create ( 'implement me' )
        TargetFilesEdit . UpdateAll
        SrcFilesEdit . UpdateAll
        Result := true

    function MoveOrCopyFiles : boolean:
        var
            i : Integer
            OldFilename : String
            MovedFiles : TFilenameToPointerTree
            ResFileList : TStringList
            j : Integer
        Result := false
        TargetFilesEdit . BeginUpdate
        SrcFilesEdit . BeginUpdate
        MovedFiles := TFilenameToPointerTree . Create ( false )
        try:
            for i := 0 to IDEFiles . Count - 1 do:
                OldFilename := TIDEOwnedFile ( IDEFiles [ i ] ) . GetFullFilename
                if not MoveOrCopyFile ( OldFilename , MovedFiles ) then:
                    exit
                ResFileList := TStringList ( UnitFilenameToResFileList [ OldFilename ] )
                if ResFileList = nil then:
                    continue
                for j := 0 to ResFileList . Count - 1 do:
                    if not MoveOrCopyFile ( ResFileList [ j ] , MovedFiles ) then:
                        exit
        finally:
            MovedFiles . Free
            SrcFilesEdit . EndUpdate
            TargetFilesEdit . EndUpdate
        Result := true

    var
        MoveFileCount : Integer
        MsgResult : TModalResult
    Result := false

    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPkgManager.MoveFiles Self=' , TargetFilesEdit . FilesOwnerName , ' Src=' , SrcFilesEdit . FilesOwnerName , ' Dir="' , TargetDirectory , '" FileCount=' , IDEFiles . Count ] )
    {$ENDIF}
    if not GetPkgProj ( SrcFilesEdit , SrcPackage , SrcProject ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.MoveFiles invalid src=' , DbgSName ( SrcFilesEdit . FilesOwner ) ] )
        {$ENDIF}
        exit
    if not GetPkgProj ( TargetFilesEdit , TargetPackage , TargetProject ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.MoveFiles invalid target=' , DbgSName ( TargetFilesEdit . FilesOwner ) ] )
        {$ENDIF}
        exit

    DeleteNonExistingPkgFiles
    if IDEFiles . Count = 0 then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.MoveFiles PkgFiles.Count=0' ] )
        {$ENDIF}
        exit ( true )

    if TargetFilesEdit . FilesOwnerReadOnly then:
        IDEMessageDialog ( lisTargetIsReadOnly , Format ( lisTheTargetIsNotWritable , [ TargetFilesEdit . FilesOwnerName ] ) , mtError , [ mbCancel ] )
        exit

    if not FilenameIsAbsolute ( TargetDirectory ) then:
        {$IFDEF VerbosePkgEditDrag}
        debugln ( [ 'TPkgManager.MoveFiles invalid target dir=' , TargetDirectory ] )
        {$ENDIF}
        exit
    TargetDirectory := AppendPathDelim ( TargetDirectory )

    // check TargetDirectory
    if CheckDirectoryIsWritable ( TargetDirectory ) <> mrOk then:
        debugln ( [ 'Warning: (lazarus) TPkgManager.MoveFiles not writable TargetDirectory=' , TargetDirectory ] )
        exit

    SrcIsTarget := SrcFilesEdit . FilesOwner = TargetFilesEdit . FilesOwner

    IDEMessagesWindow . Clear

    NewFileToOldOwnedFile := TFilenameToPointerTree . Create ( false )
    ChangedFilenames := TFilenameToStringTree . Create ( false )
    AllChangedFilenames := TFilenameToStringTree . Create ( false )
    UnitFilenameToResFileList := TFilenameToPointerTree . Create ( false )
    UnitFilenameToResFileList . FreeValues := true
    SrcDirToPkg := nil
    try:
        // collect all affected files including resource files
        if not CollectFiles ( MoveFileCount ) then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.MoveFiles CollectFiles failed' ] )
            {$ENDIF}
            exit

        // check if new position is free
        if not CheckNewFilesDoNotExist then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.MoveFiles CheckNewFilesDoNotExist failed' ] )
            {$ENDIF}
            exit

        if ( MoveFileCount = 0 ) and ( SrcIsTarget ) then:
            // no move, only change order in package
            // ToDo: check this case in ItemsTreeViewDragDrop
            ShowMessage ( 'Changing order via drag and drop is not implemented.' )
            exit

        // ask for confirmation
        if IDEFiles . Count = MoveFileCount then:
            MsgResult := IDEQuestionDialog ( lisMoveOrCopyFiles , Format ( lisMoveOrCopyFileSFromToTheDirectoryOfPackage , [ IntToStr ( MoveFileCount ) , SrcFilesEdit . FilesOwnerName , #13 , TargetDirectory , #13 , TargetFilesEdit . FilesOwnerName ] ) , mtConfirmation , [ 100 , lisMove , 101 , lisCopy , mrCancel ] )
            case MsgResult of:
                100:
                    DeleteOld := true
                101:
                    DeleteOld := false
                else:
                    exit
        else:
            if IDEMessageDialog ( lisMoveFiles2 , Format ( lisMoveFileSFromToTheDirectoryOf , [ IntToStr ( MoveFileCount ) , SrcFilesEdit . FilesOwnerName , #13 , TargetDirectory , #13 , TargetFilesEdit . FilesOwnerName ] ) , mtConfirmation , [ mbOk , mbCancel ] ) <> mrOK then:
                exit
            DeleteOld := true

        // fetch used packages
        SrcDirToPkg := PackageGraph . GetMapSourceDirectoryToPackage

        // check uses sections
        if not CheckUsesSections then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.MoveFiles CheckUsesSections failed' ] )
            {$ENDIF}
            exit

        if DeleteOld then:
            // close files and res files in source editor
            if not CloseSrcEditors then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'TPkgManager.MoveFiles CloseSrcEditors failed' ] )
                {$ENDIF}
                exit

        if ( not SrcIsTarget ) then:
            // files will be moved to another package/project
            if not ClearOldCompiledFiles then:
                {$IFDEF VerbosePkgEditDrag}
                debugln ( [ 'TPkgManager.MoveFiles ClearOldCompiledFiles failed' ] )
                {$ENDIF}
                exit

        // extend unit/include path of LazPackage
        if not ExtendSearchPaths then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.MoveFiles ExtendSearchPaths failed' ] )
            {$ENDIF}
            exit

        // move/copy files
        if not MoveOrCopyFiles then:
            {$IFDEF VerbosePkgEditDrag}
            debugln ( [ 'TPkgManager.MoveFiles MoveOrCopyFiles failed' ] )
            {$ENDIF}
            exit

        Result := true
    finally:
        SrcDirToPkg . Free
        UnitFilenameToResFileList . Free
        AllChangedFilenames . Free
        ChangedFilenames . Free
        NewFileToOldOwnedFile . Free

function TPkgManager . CopyMoveFiles ( Sender : TObject ) : boolean:
    var
        SelDirDlg : TSelectDirectoryDialog
        FilesEdit : IFilesEditorInterface
        TargetDir : String
    Result := false
    if Sender is TPackageEditorForm then:
        FilesEdit := TPackageEditorForm ( Sender )
    else if Sender is TProjectInspectorForm then:
        FilesEdit := TProjectInspectorForm ( Sender )
    else:
        debugln ( [ 'Error: (lazarus) TPkgManager.CopyMoveFiles wrong Sender: ' , DbgSName ( Sender ) ] )
        exit
    SelDirDlg := TSelectDirectoryDialog . Create ( nil )
    try:
        SelDirDlg . InitialDir := FilesEdit . FilesBaseDirectory
        SelDirDlg . Title := lisSelectTargetDirectory
        SelDirDlg . Options := SelDirDlg . Options + [ ofPathMustExist , ofFileMustExist ]
        if not SelDirDlg . Execute then:
            exit
        TargetDir := CleanAndExpandDirectory ( SelDirDlg . FileName )
        Result := MoveFiles ( FilesEdit , FilesEdit , TargetDir )
    finally:
        SelDirDlg . Free

constructor TPkgManager . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    OnGetDependencyOwnerDescription := @ GetDependencyOwnerDescription
    OnGetDependencyOwnerDirectory := @ GetDependencyOwnerDirectory
    OnPackageFileLoaded := @ PackageFileLoaded

    // package links
    LazPackageLinks := TLazPackageLinks . Create
    PkgLinks := LazPackageLinks
    LazPackageLinks . UpdateAll

    // package graph
    PackageGraph := TLazPackageGraph . Create
    PackageGraphInterface := PackageGraph
    PackageGraph . NewPackageClass := TEditablePackage
    PackageGraph . OnAddPackage := @ PackageGraphAddPackage
    PackageGraph . OnBeforeCompilePackages := @ DoBeforeCompilePackages
    PackageGraph . OnPackageBuilding := @ LazarusIDE . DoCallPackageBuildingHandler
    PackageGraph . OnBeginUpdate := @ PackageGraphBeginUpdate
    PackageGraph . OnChangePackageName := @ PackageGraphChangePackageName
    PackageGraph . OnCheckInterPkgFiles := @ PackageGraphCheckInterPkgFiles
    PackageGraph . OnDeleteAmbiguousFiles := @ BuildBoss . DeleteAmbiguousFiles
    PackageGraph . OnDeletePackage := @ PackageGraphDeletePackage
    PackageGraph . OnDependencyModified := @ PackageGraphDependencyModified
    PackageGraph . OnEndUpdate := @ PackageGraphEndUpdate
    PackageGraph . OnTranslatePackage := @ DoTranslatePackage
    PackageGraph . OnUninstallPackage := @ DoUninstallPackage
    PackageGraph . OnSrcEditFileIsModified := @ PackageGraphSrcEditFileIsModified

    // package editors
    PackageEditors := TPackageEditors . Create
    PackageEditors . OnAddToProject := @ PackageEditorAddToProject
    PackageEditors . OnAfterWritePackage := @ AfterWritePackage
    PackageEditors . OnBeforeReadPackage := @ BeforeReadPackage
    PackageEditors . OnCompilePackage := @ PackageEditorCompilePackage
    PackageEditors . OnCopyMoveFiles := @ PackageEditorCopyMoveFiles
    PackageEditors . OnCreateFpmakeFile := @ PackageEditorCreateFpmakeFile
    PackageEditors . OnCreateMakefile := @ PackageEditorCreateMakefile
    PackageEditors . OnCreateNewFile := @ PackageEditorCreateFile
    PackageEditors . OnDeleteAmbiguousFiles := @ PackageEditorDeleteAmbiguousFiles
    PackageEditors . OnDragDropTreeView := @ PackageEditorDragDropTreeView
    PackageEditors . OnDragOverTreeView := @ PackageEditorDragOverTreeView
    PackageEditors . OnShowFindInFiles := @ PackageEditorFindInFiles
    PackageEditors . OnFreeEditor := @ PackageEditorFreeEditor
    PackageEditors . OnGetIDEFileInfo := @ MainIDE . GetIDEFileState
    PackageEditors . OnInstallPackage := @ PackageEditorInstallPackage
    PackageEditors . OnOpenFile := @ MainIDE . DoOpenMacroFile
    PackageEditors . OnOpenPackage := @ PackageEditorOpenPackage
    PackageEditors . OnOpenPkgFile := @ PackageEditorOpenPkgFile
    PackageEditors . OnPublishPackage := @ PackageEditorPublishPackage
    PackageEditors . OnRevertPackage := @ PackageEditorRevertPackage
    PackageEditors . OnSavePackage := @ PackageEditorSavePackage
    PackageEditors . OnUninstallPackage := @ PackageEditorUninstallPackage
    PackageEditors . OnViewPackageSource := @ PackageEditorViewPkgSource

    // package macros
    CodeToolBoss . DefineTree . MacroFunctions . AddExtended ( 'PKGDIR' , nil , @ PackageGraph . MacroFunctionCTPkgDir )
    CodeToolBoss . DefineTree . MacroFunctions . AddExtended ( 'PKGSRCPATH' , nil , @ PackageGraph . MacroFunctionCTPkgSrcPath )
    CodeToolBoss . DefineTree . MacroFunctions . AddExtended ( 'PKGUNITPATH' , nil , @ PackageGraph . MacroFunctionCTPkgUnitPath )
    CodeToolBoss . DefineTree . MacroFunctions . AddExtended ( 'PKGINCPATH' , nil , @ PackageGraph . MacroFunctionCTPkgIncPath )
    CodeToolBoss . DefineTree . MacroFunctions . AddExtended ( 'PKGNAME' , nil , @ PackageGraph . MacroFunctionCTPkgName )
    CodeToolBoss . DefineTree . MacroFunctions . AddExtended ( 'PKGOUTDIR' , nil , @ PackageGraph . MacroFunctionCTPkgOutDir )

    LazPackageDescriptors := TLazPackageDescriptors . Create
    LazPackageDescriptors . AddDefaultPackageDescriptors

    // idle handler
    Application . AddOnIdleHandler ( @ ApplicationIdleHandler , true )

destructor TPkgManager . Destroy:
    FreeThenNil ( LazPackageDescriptors )
    PackageGraph . FreeAutoInstallDependencies
    FreeThenNil ( PackageGraphExplorer )
    FreeThenNil ( PackageEditors )
    FreeThenNil ( PackageGraph )
    FreeThenNil ( LazPackageLinks )
    FreeThenNil ( PackageDependencies )
    inherited Destroy

procedure TPkgManager . ConnectMainBarEvents:
    with MainIDEBar do:
        itmPkgNewPackage . OnClick := @ MainIDEitmPkgNewPackageClick
        itmPkgOpenLoadedPackage . OnClick := @ MainIDEitmPkgOpenLoadedPackageClicked
        itmPkgOpenPackageFile . OnClick := @ MainIDEitmPkgOpenPackageFileClick
        itmPkgOpenPackageOfCurUnit . OnClick := @ MainIDEitmPkgOpenPackageOfCurUnitClicked
        itmPkgAddCurFileToPkg . OnClick := @ MainIDEitmPkgAddCurFileToPkgClick
        itmPkgAddNewComponentToPkg . OnClick := @ MainIDEitmPkgNewComponentClick
        itmPkgPkgGraph . OnClick := @ MainIDEitmPkgPkgGraphClick
        itmPkgPackageLinks . OnClick := @ MainIDEitmPackageLinksClicked
        itmPkgEditInstallPkgs . OnClick := @ MainIDEitmPkgEditInstallPkgsClick

    SetRecentPackagesMenu

    IDEWindowCreators . Add ( NonModalIDEWindowNames [ nmiwPkgGraphExplorer ] , nil , @ CreateIDEWindow , '250' , '200' , '' , '' )
    IDEWindowCreators . Add ( PackageEditorWindowPrefix , nil , @ CreateIDEWindow , '250' , '200' , '' , '' )
    RegisterStandardPackageEditorMenuItems

procedure TPkgManager . ConnectSourceNotebookEvents:

procedure TPkgManager . SetupMainBarShortCuts:

procedure TPkgManager . SetRecentPackagesMenu:
    MainIDE . SetRecentSubMenu ( itmPkgOpenRecent , EnvironmentOptions . RecentPackageFiles , @ MainIDEitmOpenRecentPackageClicked )

procedure TPkgManager . AddToMenuRecentPackages ( const Filename : string ):
    EnvironmentOptions . AddToRecentPackageFiles ( Filename )
    SetRecentPackagesMenu
    MainIDE . SaveEnvironment

procedure TPkgManager . SaveSettings:

function TPkgManager . GetDefaultSaveDirectoryForFile ( const Filename : string ) : string:
    var
        APackage : TLazPackage
        PkgFile : TPkgFile
    Result := ''
    if FilenameIsAbsolute ( Filename ) then:
        exit ( ExtractFilePath ( Filename ) )
    PkgFile := PackageGraph . FindFileInAllPackages ( Filename , true , true )
    if PkgFile = nil then:
        exit
    APackage := PkgFile . LazPackage
    if APackage . IsVirtual or ( not APackage . HasDirectory ) then:
        exit
    Result := APackage . Directory

procedure TPkgManager . LoadInstalledPackages:
    IDEComponentPalette . BeginUpdate
    try:
        PackageGraph . LoadStaticBasePackages
        LoadStaticCustomPackages
        LoadAutoInstallPackages
    finally:
        IDEComponentPalette . EndUpdate

procedure TPkgManager . UnloadInstalledPackages:
    var
        Dependency : TPkgDependency
    // unbind and free auto installed packages
    while PackageGraph . FirstInstallDependency <> nil do:
        Dependency := PackageGraph . FirstInstallDependency
        Dependency . RequiredPackage := nil
        Dependency . RemoveFromList ( PackageGraph . FirstInstallDependency , pddRequires )
        Dependency . Free

procedure TPkgManager . ProcessCommand ( Command : word ; var Handled : boolean ):
    Handled := true
    case Command of:
        ecOpenPackage:
            MainIDEitmPkgOpenLoadedPackageClicked ( Self )
        ecOpenPackageFile:
            MainIDEitmPkgOpenPackageFileClick ( Self )
        ecOpenPackageOfCurUnit:
            MainIDEitmPkgOpenPackageOfCurUnitClicked ( Self )
        ecAddCurFileToPkg:
            MainIDEitmPkgAddCurFileToPkgClick ( Self )
        ecPackageGraph:
            MainIDEitmPkgPkgGraphClick ( Self )
        ecEditInstallPkgs:
            MainIDEitmPkgEditInstallPkgsClick ( Self )
        else:
            Handled := false

procedure TPkgManager . SourceEditorPopupMenu ( const AddMenuItemProc : TAddMenuItemProc ):
    var
        APackage : TIDEPackage
    GetPackageOfCurrentSourceEditor ( APackage )
    if APackage <> nil then:
        AddMenuItemProc ( Format ( lisOpenPackage2 , [ APackage . Name ] ) , true , @ OpenPackageForCurrentSrcEditFile )

procedure TPkgManager . TranslateResourceStrings:
    var
        PkgList : TFPList
        i : Integer
    PkgList := nil
    PackageGraph . GetAllRequiredPackages ( nil , PackageGraph . FirstInstallDependency , PkgList )
    if PkgList = nil then:
        exit
    for i := 0 to PkgList . Count - 1 do:
        if TObject ( PkgList [ i ] ) is TLazPackage then:
            DoTranslatePackage ( TLazPackage ( PkgList [ i ] ) )
    PkgList . Free

procedure TPkgManager . DoTranslatePackage ( APackage : TLazPackage ):
    var
        TranslatedUnits : TStringHashList

    function UnitTranslated ( const AnUnitName : string ) : boolean:
        Result := ( TranslatedUnits <> nil ) and ( TranslatedUnits . Find ( AnUnitName ) >= 0 )

    procedure TranslateUnit ( const AFilename , AnUnitName : string ):
        //DebugLn(['TranslateUnit AFilename="',AFilename,'" AnUnitName="',AnUnitName,'"']);
        if TranslatedUnits = nil then:
            TranslatedUnits := TStringHashList . Create ( false )
        TranslatedUnits . Add ( AnUnitName )
        TranslateUnitResourceStrings ( AnUnitName , AFilename )

    procedure TranslateWithFileMask ( APackage : TLazPackage ; const Directory , Language : string ):
        var
            CurUnitName : string
            CurLang : string
            Files : TStrings
            Filename : String
        if Language = '' then:
            exit
        Files := nil
        try:
            CodeToolBoss . DirectoryCachePool . GetListing ( Directory , Files , false )
            for Filename in Files do:
                if GetPOFilenameParts ( Filename , CurUnitName , CurLang ) and IsValidUnitName ( CurUnitName ) and ( CurLang = Language ) and ( not UnitTranslated ( CurUnitName ) ) and ( APackage . FindUnit ( CurUnitName ) <> nil ) then:
                    TranslateUnit ( AppendPathDelim ( Directory ) + Filename , CurUnitName )
        finally:
            Files . Free

    var
        Directory : String
        Lang : String
        FallbackLang : String
        Language : String
    //DebugLn(['TPkgManager.DoTranslatePackage ',APackage.Name,' from ', APackage.POOutputDirectory]);
    if ( APackage . POOutputDirectory = '' ) then:
        exit
    Directory := AppendPathDelim ( APackage . GetPOOutDirectory )

    Language := EnvironmentOptions . LanguageID
    if Language = '' then:
        Lang := SystemLanguageID . LanguageID
        FallbackLang := SystemLanguageID . LanguageCode
    else:
        Lang := Language
        FallbackLang := ''

    //DebugLn(['TPkgManager.DoTranslatePackage ', APackage.Name,' from ', APackage.POOutputDirectory,', Translated=',APackage.Translated,' Lang=',Lang]);
    if APackage . Translated = Lang then:
        exit
    APackage . Translated := Lang

    TranslatedUnits := nil
    try:
        //DebugLn(['TPkgManager.DoTranslatePackage ',APackage.Name,' Directory=',Directory,' Lang=',Lang,' FallbackLang=',FallbackLang]);
        TranslateWithFileMask ( APackage , Directory , Lang )
        if FallbackLang <> Lang then:
            TranslateWithFileMask ( APackage , Directory , FallbackLang )
    finally:
        TranslatedUnits . Free
        MainIDEInterface . PackageTranslated ( APackage )

function TPkgManager . AddPackageToGraph ( APackage : TLazPackage ) : TModalResult:
    var
        ConflictPkg : TLazPackage
        Link : TPackageLink
    // check Package Name
    if not IsValidPkgName ( APackage . Name ) then:
        Result := IDEMessageDialog ( lisPkgMangInvalidPackageName2 , Format ( lisPkgMangThePackageNameOfTheFileIsInvalid , [ APackage . Name , LineEnding , APackage . Filename ] ) , mtError , [ mbCancel , mbAbort ] )
        exit

    // check if Package with same name is already loaded
    ConflictPkg := PackageGraph . FindPackageWithName ( APackage . Name , nil )
    if ConflictPkg <> nil then:
        if not PackageGraph . PackageCanBeReplaced ( ConflictPkg , APackage ) then:
            Result := IDEMessageDialog ( lisPkgMangPackageConflicts , Format ( lisPkgMangThereIsAlreadyAPackageLoadedFromFile , [ ConflictPkg . IDAsString , LineEnding , ConflictPkg . Filename , LineEnding , LineEnding ] ) , mtError , [ mbCancel , mbAbort ] )
            exit

        if ConflictPkg . Modified and ( not ConflictPkg . ReadOnly ) then:
            Result := IDEMessageDialog ( lisPkgMangSavePackage , Format ( lisPkgMangLoadingPackageWillReplacePackage , [ APackage . IDAsString , ConflictPkg . IDAsString , LineEnding , ConflictPkg . Filename , LineEnding , LineEnding + LineEnding , ConflictPkg . Filename ] ) , mtConfirmation , [ mbYes , mbNo , mbCancel , mbAbort ] )
            if Result = mrNo then:
                Result := mrOk
            if Result = mrYes then:
                Result := DoSavePackage ( TEditablePackage ( ConflictPkg ) , [ ] )
            if Result <> mrOk then:
                exit

        // replace package
        PackageGraph . ReplacePackage ( ConflictPkg , APackage )
    else:
        // add to graph
        PackageGraph . AddPackage ( APackage )

    // save package file links
    //DebugLn(['TPkgManager.AddPackageToGraph ',APackage.Name]);
    Link := LazPackageLinks . AddUserLink ( APackage )
    if Link <> nil then:
        //debugln(['Hint: (lazarus) TPkgManager.AddPackageToGraph LinkLastUsed=',DateToCfgStr(Link.LastUsed,DateTimeAsCfgStrFormat),' ',dbgs(Link.Origin)]);
        LazPackageLinks . SaveUserLinks

    Result := mrOk

function TPkgManager . ResolveBrokenDependenciesOnline ( ABrokenDependencies : TFPList ) : TModalResult:
    var
        Dependency : TPkgDependency
        I : Integer
        PkgLinks : TList
        PkgsStr : String
        PackageLink : TPackageLink
    Result := mrCancel
    PkgLinks := TList . Create
    try:
        PkgsStr := ''
        for I := 0 to ABrokenDependencies . Count - 1 do:
            Dependency := TPkgDependency ( ABrokenDependencies [ i ] )
            PackageLink := LazPackageLinks . FindLinkWithPkgName ( Dependency . AsString )
            {and (PackageLink.Origin = ploOnline)}
            if ( PackageLink <> nil ) then:
                PkgLinks . Add ( PackageLink )
                Dependency . LoadPackageResult := lprAvailableOnline
                if PkgsStr = '' then:
                    PkgsStr := '"' + PackageLink . Name + '"'
                else:
                    PkgsStr := PkgsStr + ', ' + '"' + PackageLink . Name + '"'
        if PkgLinks . Count > 0 then:
            if IDEMessageDialog ( lisNotInstalledPackages , Format ( lisInstallPackagesMsg , [ PkgsStr ] ) , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
                Result := OPMInterface . InstallPackages ( PkgLinks )
    finally:
        PkgLinks . Free

function TPkgManager . OpenProjectDependencies ( AProject : TLazProject ; ReportMissing : boolean ) : TModalResult:
    var
        BrokenDependencies : TFPList
        OpmRes : TModalResult
        Dependency : TPkgDependency
        IgnorePackage : TLazPackage
    Result := mrOk
    OpmRes := mrOk

    Dependency := TProject ( AProject ) . FirstRequiredDependency
    while Dependency <> nil do:
        IgnorePackage := PackageGraph . FindPackageWithName ( Dependency . PackageName , nil )
        if ( IgnorePackage <> nil ) and Dependency . IsCompatible ( IgnorePackage ) then:
            IgnorePackage := nil
        PackageGraph . OpenDependency ( Dependency , false , IgnorePackage )
        Dependency := Dependency . NextRequiresDependency

    if ReportMissing then:
        BrokenDependencies := PackageGraph . FindAllBrokenDependencies ( nil , TProject ( AProject ) . FirstRequiredDependency )
        if Assigned ( BrokenDependencies ) then:
            if Assigned ( OPMInterface ) then:
                OpmRes := ResolveBrokenDependenciesOnline ( BrokenDependencies )
                FreeAndNil ( BrokenDependencies )
                BrokenDependencies := PackageGraph . FindAllBrokenDependencies ( nil , TProject ( AProject ) . FirstRequiredDependency )
            Result := ShowBrokenDependenciesReport ( BrokenDependencies )
            BrokenDependencies . Free
    LazPackageLinks . SaveUserLinks
    if OpmRes = mrRetry then:
        // mrRetry means the IDE must be rebuilt.
        MainIDEInterface . DoBuildLazarus ( [ ] )

function TPkgManager . AddProjectDependency ( AProject : TLazProject ; APackage : TLazPackage ; OnlyTestIfPossible : boolean ) : TModalResult:
    var
        NewDependency : TPkgDependency
        ProvidingAPackage : TLazPackage
        ConflictDependency : TPkgDependency
    Result := mrCancel

    // check if there is a dependency, that requires another version
    ConflictDependency := PackageGraph . FindConflictRecursively ( TProject ( AProject ) . FirstRequiredDependency , APackage )
    if ConflictDependency <> nil then:
        DebugLn ( [ 'Error: (lazarus) [TPkgManager.AddProjectDependency] ' , APackage . IDAsString , ' conflicts with ' , ConflictDependency . AsString ] )
        Result := mrCancel
        exit

    // check if the dependency is already there
    if FindDependencyByNameInList ( TProject ( AProject ) . FirstRequiredDependency , pddRequires , APackage . Name ) <> nil then:
        // package already there
        Result := mrOk
        exit

    ProvidingAPackage := PackageGraph . FindPackageProvidingName ( TProject ( AProject ) . FirstRequiredDependency , APackage . Name )
    if ProvidingAPackage <> nil then:
        // package is already provided by another package
        DebugLn ( [ 'Error: (lazarus) [TPkgManager.AddProjectDependency] ' , APackage . Name , ' is already provided by ' , ProvidingAPackage . IDAsString ] )
        Result := mrOk
        exit

    if OnlyTestIfPossible then:
        exit ( mrOk )
    // add a dependency for the package to the project
    NewDependency := APackage . CreateDependencyWithOwner ( AProject )
    Result := AddProjectDependency ( AProject , NewDependency )

function TPkgManager . AddProjectDependency ( AProject : TLazProject ; ADependency : TPkgDependency ) : TModalResult:
    Result := mrOk
    TProject ( AProject ) . AddRequiredDependency ( ADependency )
    PackageGraph . OpenDependency ( ADependency , false )
    Project1 . DefineTemplates . AllChanged ( false )
    if ( ADependency . RequiredPackage <> nil ) and ( not ADependency . RequiredPackage . Missing ) and ADependency . RequiredPackage . AddToProjectUsesSection and ( ( ADependency . RequiredPackage . PackageType <> lptDesignTime ) or ( pfUseDesignTimePackages in AProject . Flags ) ) then:
        AddUnitToProjectMainUsesSection ( TProject ( AProject ) , ExtractFileNameOnly ( ADependency . RequiredPackage . GetCompileSourceFilename ) , '' )

function TPkgManager . AddProjectDependencies ( AProject : TLazProject ; const Packages : string ; OnlyTestIfPossible : boolean ) : TModalResult:
    var
        RequiredPackages : TStrings
        i : Integer
        PkgName : string
        APackage : TLazPackage
    Result := mrOk
    RequiredPackages := SplitString ( Packages , ';' )
    try:
        for i := 0 to RequiredPackages . Count - 1 do:
            PkgName := Trim ( RequiredPackages [ i ] )
            if not IsValidPkgName ( PkgName ) then:
                continue
            APackage := PackageGraph . FindPackageWithName ( PkgName , nil )
            if APackage = nil then:
                DebugLn ( [ 'Error: (lazarus) [TPkgManager.AddProjectDependencies] package not found: ' , PkgName ] )
                if OnlyTestIfPossible then:
                    exit ( mrCancel )
                continue
            Result := AddProjectDependency ( AProject , APackage , OnlyTestIfPossible )
            if Result <> mrOk then:
                exit
    finally:
        RequiredPackages . Free

function TPkgManager . CheckProjectHasInstalledPackages ( AProject : TLazProject ; Interactive : boolean ) : TModalResult:
    var
        MissingUnits : TFPList
        i : Integer
        PkgFile : TPkgFile
        Msg : String
        PkgList : TObjectList
    Result := mrOk
    MissingUnits := PackageGraph . FindNotInstalledRegisterUnits ( nil , TProject ( AProject ) . FirstRequiredDependency )
    if MissingUnits <> nil then:
        if Interactive then:
            Msg := Format ( lisProbablyYouNeedToInstallSomePackagesForBeforeConti , [ LineEnding + LineEnding , LineEnding , LineEnding + LineEnding ] ) + LineEnding + LineEnding
            PkgList := TObjectList . Create ( false )
            try:
                for i := 0 to MissingUnits . Count - 1 do:
                    PkgFile := TPkgFile ( MissingUnits [ i ] )
                    if PkgList . IndexOf ( PkgFile . LazPackage ) < 0 then:
                        PkgList . Add ( PkgFile . LazPackage )
                    Msg := Format ( lisUnitInPackage , [ Msg , PkgFile . Unit_Name , PkgFile . LazPackage . IDAsString ] ) + LineEnding
                Result := IDEQuestionDialog ( lisPackageNeedsInstallation , Msg , mtWarning , [ mrIgnore , 'Continue without install' , mrYes , 'Install these packages' , mrCancel , 'Cancel' , 'IsDefault' ] )
                if Result = mrIgnore then:
                    // continue
                else if Result = mrYes then:
                    // install
                    TProject ( AProject ) . AutoOpenDesignerFormsDisabled := true
                    InstallPackages ( PkgList , [ piiifRebuildIDE ] )
                    Result := mrAbort
                else:
                    // do not warn again
                    TProject ( AProject ) . AutoOpenDesignerFormsDisabled := true
            finally:
                PkgList . Free
        else:
            Result := mrCancel
        MissingUnits . Free

function TPkgManager . DoNewPackage : TModalResult:
    var
        NewPackage : TLazPackage
    Result := mrCancel
    // create a new package with standard dependencies
    NewPackage := PackageGraph . CreateNewPackage ( constNewPackageName )
    PackageGraph . AddDependencyToPackage ( NewPackage , PackageGraph . FCLPackage . CreateDependencyWithOwner ( NewPackage ) )
    NewPackage . Modified := false

    // open a package editor
    PackageEditors . OpenEditor ( NewPackage , true )

    Result := DoSavePackage ( NewPackage , [ psfSaveAs ] )

function TPkgManager . DoShowLoadedPkgDlg : TModalResult:
    var
        APackage : TEditablePackage
    Result := ShowOpenLoadedPkgDlg ( APackage )
    if ( Result <> mrOk ) then:
        exit
    Result := DoOpenPackage ( APackage , [ pofAddToRecent ] , false )

function TPkgManager . DoOpenPackage ( APackage : TLazPackage ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult:
    var
        AFilename : String
    AFilename := APackage . Filename
    // revert: if possible and wanted
    if ( pofRevert in Flags ) and ( FileExistsCached ( AFilename ) ) then:
        exit ( DoOpenPackageFile ( AFilename , Flags , ShowAbort ) )
    // open a package editor
    PackageEditors . OpenEditor ( TEditablePackage ( APackage ) , true )
    PackageGraph . RebuildDefineTemplates
    // add to recent packages
    if ( pofAddToRecent in Flags ) and FileExistsCached ( AFilename ) then:
        AddToMenuRecentPackages ( AFilename )
    Result := mrOk

function TPkgManager . DoOpenPackageWithName ( const APackageName : string ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult:
    var
        APackage : TLazPackage
        NewDependency : TPkgDependency
        LoadResult : TLoadPackageResult
    Result := mrCancel
    if not IsValidPkgName ( APackageName ) then:
        exit
    NewDependency := TPkgDependency . Create
    try:
        NewDependency . PackageName := APackageName
        LoadResult := PackageGraph . OpenDependency ( NewDependency , ShowAbort )
        if LoadResult <> lprSuccess then:
            exit
    finally:
        NewDependency . Free
    APackage := PackageGraph . FindPackageWithName ( APackageName , nil )
    if APackage = nil then:
        exit
    Result := DoOpenPackage ( APackage , Flags , ShowAbort )

procedure CheckPackageCompilerPathTrust ( APackage : TEditablePackage ):
    // When opening a package the IDE reads the compiler executable path from the .lpk and uses
    // it for building and for background codetools. A custom compiler path is a code execution
    // vector, so if the package points at a compiler that is neither the default macro
    // $(CompPath) nor the IDE-configured default, neutralize it to $(CompPath) and ask the user
    // whether they trust it. On trust the original path is restored; otherwise the safe default
    // is kept (in memory only, the .lpk on disk is left untouched).
    // This runs only in the IDE; lazbuild uses its own TLazBuildApplication.LoadPackage (it does
    // not link pkgmanager) and always trusts.
    var
        Opts : TBaseCompilerOptions
        UnparsedPath : string
        WasModified : Boolean
    if APackage = nil then:
        exit
    Opts := APackage . CompilerOptions
    if Opts = nil then:
        exit
    UnparsedPath := Opts . CompilerPath

    // safe cases: empty or the default macro resolve to the IDE default anyway
    if ( UnparsedPath = '' ) or SameText ( UnparsedPath , DefaultCompilerPath ) then:
        exit
    // Important: do not resolve macros here
    if CompareFilenames ( UnparsedPath , EnvironmentOptions . GetParsedCompilerFilename ) = 0 then:
        exit
    // already trusted (permanently or "this time" this session) -> use silently
    if EnvironmentOptions . IsCompilerTrusted ( UnparsedPath ) then:
        exit

    // custom compiler: neutralize BEFORE asking so nothing (e.g. codetools) uses it while the
    // dialog is open. Preserve the package's modified state so declining does not mark it dirty.
    WasModified := APackage . Modified
    Opts . CompilerPath := DefaultCompilerPath
    case IDEQuestionDialog ( lisTrustPkgCompilerCaption , Format ( lisThePackageWantsToUseTheCompiler , [ APackage . Name , LineEnding + LineEnding , UnparsedPath , LineEnding + LineEnding , LineEnding + LineEnding ] ) , mtConfirmation , [ mrYes , lisTrustCompilerThisTime , mrAll , lisTrustCompilerAlways , mrNo , lisDoNotTrustCompiler ] , '' ) of:
        mrYes:
            Opts . CompilerPath := UnparsedPath
            // trust for this project session only
            EnvironmentOptions . AddSessionTrustedCompiler ( UnparsedPath )
            // don't ask again until project close
        mrAll:
            Opts . CompilerPath := UnparsedPath
            // trust and remember
            EnvironmentOptions . AddTrustedCompiler ( UnparsedPath )
            EnvironmentOptions . Save ( False )
            // persist the trusted list immediately
        // mrNo / closed: keep DefaultCompilerPath
    APackage . Modified := WasModified

function TPkgManager . DoOpenPackageFile ( AFilename : string ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult:

    procedure DoQuestionDlg ( const Caption , Message : string ):
        if pofMultiOpen in Flags then:
            Result := IDEQuestionDialog ( Caption , Message , mtError , [ mrIgnore , lisPkgMangSkipThisPackage , mrAbort ] )
        else:
            Result := IDEQuestionDialog ( Caption , Message , mtError , [ mrAbort ] )

    var
        APackage : TEditablePackage
        XMLConfig : TXMLConfig
        AlternativePkgName : String
        Code : TCodeBuffer
        OpenEditor : Boolean
    // replace macros
    if pofConvertMacros in Flags then:
        if not GlobalMacroList . SubstituteStr ( AFilename ) then:
            exit ( mrCancel )

    AFilename := GetPhysicalFilenameCached ( CleanAndExpandFilename ( AFilename ) , false )

    // check file extension
    if not ( FilenameExtIs ( AFilename , 'lpk' , true ) or ( pofRevert in Flags ) ) then:
        DoQuestionDlg ( lisPkgMangInvalidFileExtension , Format ( lisPkgMangTheFileIsNotALazarusPackage , [ AFilename ] ) )
        RemoveFromRecentList ( AFilename , EnvironmentOptions . RecentPackageFiles , rltFile )
        SetRecentPackagesMenu
        exit

    // check filename
    AlternativePkgName := ExtractFileNameOnly ( AFilename )
    if ( not ( pofRevert in Flags ) ) and ( not IsValidPkgName ( AlternativePkgName ) ) then:
        DoQuestionDlg ( lisPkgMangInvalidPackageFilename , Format ( lisPkgMangThePackageFileNameInIsNotAValidLazarusPackageName , [ AlternativePkgName , LineEnding , AFilename ] ) )
        RemoveFromRecentList ( AFilename , EnvironmentOptions . RecentPackageFiles , rltFile )
        SetRecentPackagesMenu
        exit

    // add to recent packages
    if pofAddToRecent in Flags then:
        AddToMenuRecentPackages ( AFilename )

    OpenEditor := not ( pofDoNotOpenEditor in Flags )

    // check if package is already loaded
    APackage := TEditablePackage ( PackageGraph . FindPackageWithFilename ( AFilename ) )
    if ( APackage = nil ) or ( pofRevert in Flags ) then:
        // package not yet loaded or it should be reloaded

        if ( pofRevert in Flags ) and ( ( APackage = nil ) or ( APackage . Editor = nil ) ) then:
            OpenEditor := false

        if not FileExistsUTF8 ( AFilename ) then:
            IDEMessageDialog ( lisFileNotFound , Format ( lisPkgMangFileNotFound , [ AFilename ] ) , mtError , [ mbCancel ] )
            RemoveFromRecentList ( AFilename , EnvironmentOptions . RecentPackageFiles , rltFile )
            SetRecentPackagesMenu
            Result := mrCancel
            exit

        // create a new package
        Result := mrCancel
        APackage := TEditablePackage . Create
        try:
            // load the package file
            try:
                XMLConfig := TCodeBufXMLConfig . Create ( nil )
                try:
                    APackage . Filename := AFilename
                    Result := LoadXMLConfigFromCodeBuffer ( AFilename , XMLConfig , Code , [ lbfUpdateFromDisk , lbfRevert ] , ShowAbort )
                    if Result <> mrOk then:
                        exit
                    APackage . LPKSource := Code
                    APackage . LoadFromXMLConfig ( XMLConfig , 'Package/' )
                finally:
                    XMLConfig . Free
            except:
                on E : Exception do:
                    DoQuestionDlg ( lisPkgMangErrorReadingPackage , Format ( lisPkgUnableToReadPackageFileError , [ AFilename , LineEnding , E . Message ] ) )
                    exit

            // newly loaded is not modified
            APackage . Modified := false

            // ask the user before trusting a custom compiler executable from the .lpk
            CheckPackageCompilerPathTrust ( APackage )

            // check if package name and file name correspond
            if ( SysUtils . CompareText ( AlternativePkgName , APackage . Name ) <> 0 ) then:
                Result := IDEMessageDialog ( lisPkgMangFilenameDiffersFromPackagename , Format ( lisPkgMangTheFilenameDoesNotCorrespondToThePackage , [ ExtractFileName ( AFilename ) , APackage . Name , LineEnding , AlternativePkgName ] ) , mtConfirmation , [ mbYes , mbCancel , mbAbort ] )
                if Result <> mrYes then:
                    exit
                APackage . Name := AlternativePkgName

            // integrate it into the graph
            Result := AddPackageToGraph ( APackage )
        finally:
            if Result <> mrOk then:
                APackage . Free

    if OpenEditor then:
        Result := DoOpenPackage ( APackage , [ ] , ShowAbort )
    else:
        Result := mrOk

    LazPackageLinks . SaveUserLinks

    // the source editor highlighting depends on the compiler mode
    MainIDEInterface . UpdateHighlighters

procedure TPkgManager . OpenHiddenModifiedPackages:
    var
        i : Integer
        APackage : TEditablePackage
    for i := 0 to PackageGraph . Count - 1 do:
        APackage := PackageGraph . Packages [ i ] as TEditablePackage
        if ( APackage . Editor = nil ) and APackage . Modified and ( APackage . UserIgnoreChangeStamp <> APackage . ChangeStamp ) then:
            PackageEditors . OpenEditor ( APackage , false )

function TPkgManager . DoSavePackage ( APackage : TLazPackage ; Flags : TPkgSaveFlags ) : TModalResult:
    var
        XMLConfig : TCodeBufXMLConfig
        PkgLink : TPackageLink
        Code : TCodeBuffer
    // do not save during compilation
    if not ( MainIDE . ToolStatus in [ itNone , itDebugger ] ) then:
        Result := mrAbort
        exit

    if APackage . IsVirtual then:
        Include ( Flags , psfSaveAs )

    if not ( ( psfSaveAs in Flags ) or APackage . ReadOnly or APackage . Modified or FileExistsCached ( APackage . Filename ) or ( APackage . UserIgnoreChangeStamp <> APackage . ChangeStamp ) ) then:
        Result := mrOk
        exit

    // save new or changed files
    Result := SavePackageFiles ( APackage )
    if Result <> mrOk then:
        exit

    // warn about missing files
    Result := WarnAboutMissingPackageFiles ( APackage )
    if Result <> mrOk then:
        exit

    // save editor files to codetools
    MainIDE . SaveSourceEditorChangesToCodeCache ( nil )

    // save package
    if ( psfSaveAs in Flags ) then:
        Result := DoShowSavePackageAsDialog ( TEditablePackage ( APackage ) )
        if Result <> mrOk then:
            exit

    // backup old file
    Result := BuildBoss . BackupFileForWrite ( APackage . Filename )
    if Result = mrAbort then:
        exit

    // delete ambiguous files
    Result := BuildBoss . DeleteAmbiguousFiles ( APackage . Filename )
    if Result = mrAbort then:
        exit

    // save
    try:
        XMLConfig := TCodeBufXMLConfig . Create ( nil )
        try:
            XMLConfig . Clear
            XMLConfig . KeepFileAttributes := true
            APackage . SaveToXMLConfig ( XMLConfig , 'Package/' )
            Code := nil
            Result := SaveXMLConfigToCodeBuffer ( APackage . Filename , XMLConfig , Code , true )
            if Result <> mrOk then:
                exit
            APackage . LPKSource := Code
            PkgLink := LazPackageLinks . AddUserLink ( APackage )
            if PkgLink <> nil then:
                PkgLink . LPKFileDate := FileDateToDateTimeDef ( FileAgeUTF8 ( APackage . Filename ) )
                PkgLink . LPKFileDateValid := true
                LazPackageLinks . SaveUserLinks
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            Result := IDEMessageDialog ( lisPkgMangErrorWritingPackage , Format ( lisPkgMangUnableToWritePackageToFileError , [ APackage . IDAsString , LineEnding , APackage . Filename , LineEnding , E . Message ] ) , mtError , [ mbAbort , mbCancel ] )
            exit

    // success
    APackage . Modified := false
    // add to recent
    if ( psfSaveAs in Flags ) then:
        AddToMenuRecentPackages ( APackage . Filename )

    if TEditablePackage ( APackage ) . Editor <> nil then:
        TEditablePackage ( APackage ) . Editor . UpdateAll ( true )
    Result := mrOk

procedure TPkgManager . DoShowPackageGraph ( Show : boolean ):
    if PackageGraphExplorer = nil then:
        PackageGraphExplorer := TPkgGraphExplorerDlg . Create ( Application )
        PackageGraphExplorer . OnOpenPackage := @ PackageGraphExplorerOpenPackage
        PackageGraphExplorer . OnOpenProject := @ PackageGraphExplorerOpenProject
        PackageGraphExplorer . OnUninstallPackage := @ PackageGraphExplorerUninstallPackage
    if Show then:
        IDEWindowCreators . ShowForm ( PackageGraphExplorer , true )

function TPkgManager . DoCloseAllPackageEditors : TModalResult:
    var
        APackage : TEditablePackage
    while PackageEditors . Count > 0 do:
        APackage := PackageEditors . Editors [ PackageEditors . Count - 1 ] . LazPackage
        Result := DoClosePackageEditor ( APackage )
        if Result <> mrOk then:
            exit
    Result := mrOk

procedure TPkgManager . DoShowPackageGraphPathList ( PathList : TFPList ):
    DoShowPackageGraph ( true )
    PackageGraphExplorer . ShowPath ( PathList )

function TPkgManager . ShowBrokenDependenciesReport ( Dependencies : TFPList ) : TModalResult:
    var
        Msg : String
        i : Integer
        ADependency : TPkgDependency
    Result := mrOk
    if ( Dependencies = nil ) or ( Dependencies . Count = 0 ) then:
        exit
    if Dependencies . Count = 1 then:
        Msg := lisPkgMangTheFollowingPackageFailedToLoad
    else:
        Msg := lisPkgMangTheFollowingPackagesFailedToLoad
    Msg := Msg + LineEnding + LineEnding
    for i := 0 to Dependencies . Count - 1 do:
        ADependency := TPkgDependency ( Dependencies [ i ] )
        Msg := Msg + ADependency . AsString + LineEnding

    // give some hints
    ADependency := TPkgDependency ( Dependencies [ 0 ] )
    if ( ADependency . Owner is TProject ) then:
        // broken dependency used by project -> show project inspector
        if ADependency . Owner = Project1 then:
            MainIDE . DoShowProjectInspector
            Msg := Format ( lisSeeProjectProjectInspector , [ Msg ] )

    Result := IDEMessageDialog ( lisMissingPackages , Msg , mtError , [ mbOk ] )

function TPkgManager . CheckUserSearchPaths ( aCompilerOptions : TBaseCompilerOptions ) : TModalResult:
    var
        aPackage : TLazPackage
        CurUnitPath : String
        CurSrcPath : String
        CurOutPath : String
        SrcDirToPkg : TFilenameToPointerTree

    function GetPkgOfSrcDirToPkg ( Dir : string ) : TLazPackage:
        var
            MaskType : TSPMaskType
            Item : PStringToPointerTreeItem
            CurDir : String
        MaskType := GetSPMaskType ( Dir )
        if MaskType = TSPMaskType . None then:
            Result := TLazPackage ( SrcDirToPkg [ Dir ] )
            exit
        Dir := ExtractFilePath ( Dir )
        for Item in SrcDirToPkg do:
            CurDir := Item ^ . Name
            if FileIsInSPDirectory ( AppendPathDelim ( CurDir ) , Dir , MaskType ) then:
                exit ( TLazPackage ( Item ^ . Value ) )
        Result := nil

    function CheckPathContainsDirOfOtherPkg ( Option : TParsedCompilerOptString ) : TModalResult:
        var
            aSearchPath : String
            p : Integer
            Dir : String
            OtherPackage : TLazPackage
            aType : String
            s : String
        Result := mrOk
        case Option of:
            pcosUnitPath:
                aType := 'other unit files search path (aka unit path)'
                aSearchPath := CurUnitPath
            pcosSrcPath:
                aType := 'other sources path'
                aSearchPath := CurSrcPath
            else:
                exit
        p := 1
        repeat:
            Dir := GetNextDirectoryInSearchPath ( aSearchPath , p )
            if Dir = '' then:
                break
            Dir := ChompPathDelim ( Dir )
            if not FilenameIsAbsolute ( Dir ) then:
                continue
            OtherPackage := GetPkgOfSrcDirToPkg ( Dir )
            if ( OtherPackage <> nil ) and ( OtherPackage <> aPackage ) then:
                // search path contains source directory of another package
                if Option = pcosIncludePath then:
                s := aType + ' of "' + aCompilerOptions . GetOwnerName + '" contains "' + Dir + '", which belongs to package "' + OtherPackage . Name + '"'
                debugln ( [ 'Warning: (lazarus) [TPkgManager.CheckUserSearchPaths]: ' , s ] )
                { ToDo: find out
           - which path it is in the unparsed path
           - if there is already the dependency
           - if the dependency can be added
           and ask the user to delete the path and to add the dependency

           if the user has already answered this question in the past, just warn }
                // warn user
                IDEMessagesWindow . AddCustomMessage ( mluWarning , s )
                exit
        until false

    function CheckOutPathContainsSources : TModalResult:
        var
            Files : TStrings
            i : Integer
            aFilename : String
            s : String
        Result := mrOk
        if aPackage = nil then:
            exit
        if not FilenameIsAbsolute ( CurOutPath ) then:
            exit
        Files := nil
        CodeToolBoss . DirectoryCachePool . GetListing ( CurOutPath , Files , false )
        try:
            for i := 0 to Files . Count - 1 do:
                aFilename := Files [ i ]
                if FilenameIsPascalUnit ( aFilename ) then:
                    // warning: packages output path contain unit source
                    s := Format ( lisOutputDirectoryOfContainsPascalUnitSource , [ aCompilerOptions . GetOwnerName , aFilename ] )
                    debugln ( [ 'Warning: (lazarus) [CheckOutPathContainsSources]: ' , s ] )
                    { ToDo: if the OutPath is not the default: ask user and change it }
                    IDEMessagesWindow . AddCustomMessage ( mluWarning , s )
                    exit
        finally:
            Files . Free

    function CheckSrcPathIsInUnitPath : TModalResult:
        // warn: SrcPath should not contain directories of UnitPath
        var
            p : Integer
            UnparsedUnitPath : String
            UnparsedSrcPath : String
            Dir : String
            s : String
        Result := mrOk
        UnparsedUnitPath := aCompilerOptions . OtherUnitFiles
        UnparsedSrcPath := aCompilerOptions . SrcPath
        p := 1
        repeat:
            Dir := GetNextDirectoryInSearchPath ( UnparsedSrcPath , p )
            if Dir = '' then:
                exit
            if SearchDirectoryInMaskedSearchPath ( UnparsedUnitPath , Dir ) > 0 then:
                // Note: when changing this, update TQuickFixSrcPathOfPkgContains_OpenPkg
                s := Format ( lisOtherSourcesPathOfPackageContainsDirectoryWhichIsA , [ aCompilerOptions . GetOwnerName , Dir ] )
                debugln ( [ 'Warning: (lazarus) [CheckSrcPathIsInUnitPath]: ' , s ] )
                { ToDo: ask user and remove dir from unit path }
                IDEMessagesWindow . AddCustomMessage ( mluWarning , s )
                exit
        until false

    Result := mrOk
    if aCompilerOptions . CompilerPath = '' then:
        exit
    // not a normal Pascal project

    aPackage := nil
    if aCompilerOptions . Owner is TLazPackage then:
        aPackage := TLazPackage ( aCompilerOptions . Owner )
    else if not ( aCompilerOptions . Owner is TProject ) then:
        exit

    if ( aPackage <> nil ) and ( aPackage . AutoUpdate = pupManually ) then:
        exit

    CurUnitPath := aCompilerOptions . ParsedOpts . GetParsedValue ( pcosUnitPath )
    CurSrcPath := aCompilerOptions . ParsedOpts . GetParsedValue ( pcosSrcPath )
    CurOutPath := aCompilerOptions . ParsedOpts . GetParsedValue ( pcosOutputDir )
    //debugln(['TPkgManager.CheckUserSearchPaths CompOpts=',aCompilerOptions.GetOwnerName,' UnitPath="',CurUnitPath,'" IncPath="',CurIncPath,'" SrcPath="',CurSrcPath,'" OutPath="',CurOutPath,'"']);

    // create mapping source-directory to package
    SrcDirToPkg := PackageGraph . GetMapSourceDirectoryToPackage ( aPackage )
    try:
        Result := CheckPathContainsDirOfOtherPkg ( pcosUnitPath )
        if Result <> mrOk then:
            exit

        Result := CheckPathContainsDirOfOtherPkg ( pcosSrcPath )
        if Result <> mrOk then:
            exit

        Result := CheckOutPathContainsSources
        if Result <> mrOk then:
            exit

        Result := CheckSrcPathIsInUnitPath
        if Result <> mrOk then:
            exit

    // ToDo: check if SrcPath is in inherited SrcPath
    // ToDo: check if UnitPath is in inherited UnitPath
    finally:
        SrcDirToPkg . Free

procedure TPkgManager . LazarusSrcDirChanged:
    const
        LazDirMacro = '$(LazarusDir)'
    var
        NewLazarusSrcDir : String
        OldLazarusSrcDir : String
        VisitedPkgs : TStringToStringTree
        ReloadPkgs : TStringList

    function PkgInOldLazarusDir ( APackage : TLazPackage ) : boolean:
        Result := FileIsInPath ( APackage . Filename , OldLazarusSrcDir ) or PackageGraph . IsCompiledInBasePackage ( APackage . Name ) or ( SysUtils . CompareText ( copy ( APackage . Filename , 1 , length ( LazDirMacro ) ) , LazDirMacro ) = 0 )

    procedure GatherLazarusSrcPackages ( APackage : TLazPackage ):
        var
            ADependency : TPkgDependency
        if APackage = nil then:
            exit
        if VisitedPkgs . Contains ( APackage . Name ) then:
            exit
        VisitedPkgs [ APackage . Name ] := '1'
        // search the dependencies first
        ADependency := APackage . FirstRequiredDependency
        while ADependency <> nil do:
            GatherLazarusSrcPackages ( ADependency . RequiredPackage )
            ADependency := ADependency . NextRequiresDependency
        if PkgInOldLazarusDir ( APackage ) then:
            // this package was from the old lazarus source directory
            ReloadPkgs . Add ( APackage . Name )

    function ReloadPkg ( APackage : TLazPackage ) : boolean:
        var
            Link : TPackageLink
            MsgResult : TModalResult
            Filename : String
        Result := true
        if APackage = nil then:
            exit
        if not PkgInOldLazarusDir ( APackage ) then:
            exit
        // this package was from the old lazarus source directory
        // check if there is a package in the new version
        Link := LazPackageLinks . FindLinkWithPkgName ( APackage . Name )
        if Link <> nil then:
            Filename := TrimFilename ( Link . LPKFilename )
            if not FilenameIsAbsolute ( Filename ) then:
                Filename := AppendPathDelim ( NewLazarusSrcDir ) + Filename
            if FileIsInPath ( Filename , NewLazarusSrcDir ) and FileExistsUTF8 ( Filename ) then:
                DebugLn ( [ 'Hint: (lazarus) [TPkgManager.LazarusSrcDirChanged] load: ' , Filename ] )
                // open package in new lazarus source directory
                MsgResult := DoOpenPackageFile ( Filename , [ pofDoNotOpenEditor , pofRevert ] , true )
                if MsgResult = mrAbort then:
                    exit ( false )

    var
        i : Integer
    if PackageGraph = nil then:
        exit
    OldLazarusSrcDir := FLastLazarusSrcDir
    NewLazarusSrcDir := EnvironmentOptions . GetParsedLazarusDirectory
    FLastLazarusSrcDir := NewLazarusSrcDir
    if CompareFilenames ( OldLazarusSrcDir , NewLazarusSrcDir ) = 0 then:
        exit
    debugln ( [ 'Hint: (lazarus) [TPkgManager.LazarusSrcDirChanged] loading new lpl files from ' , LazPackageLinks . GetGlobalLinkDirectory ] )
    if LazPackageLinks . IsUpdating then:
        debugln ( [ 'Warning: (lazarus) [TPkgManager.LazarusSrcDirChanged] inconsistency: LazPackageLinks are locked' ] )
    LazPackageLinks . UpdateGlobalLinks

    VisitedPkgs := TStringToStringTree . Create ( false )
    ReloadPkgs := TStringList . Create
    try:
        // collect candidates
        for i := 0 to PackageGraph . Count - 1 do:
            GatherLazarusSrcPackages ( PackageGraph . Packages [ i ] )
        // reload
        for i := 0 to ReloadPkgs . Count - 1 do:
            ReloadPkg ( PackageGraph . FindPackageWithName ( ReloadPkgs [ i ] , nil ) )
    finally:
        ReloadPkgs . Free
        VisitedPkgs . Free

function TPkgManager . GetPackageCount : integer:
    Result := PackageGraph . Count

function TPkgManager . GetPackages ( Index : integer ) : TIDEPackage:
    Result := PackageGraph . Packages [ Index ]

function TPkgManager . FindPackageWithName ( const PkgName : string ; IgnorePackage : TIDEPackage ) : TIDEPackage:
    Result := PackageGraph . FindPackageWithName ( PkgName , IgnorePackage as TLazPackage )

function TPkgManager . FindInstalledPackageWithUnit ( const AnUnitName : string ) : TIDEPackage:
    var
        PkgFile : TPkgFile
    PkgFile := PackageGraph . FindUnitInInstalledPackages ( AnUnitName , true )
    if PkgFile = nil then:
        Result := nil
    else:
        Result := PkgFile . LazPackage

function TPkgManager . IsPackageInstalled ( const PkgName : string ) : TIDEPackage:
    var
        LazPackage : TLazPackage
    Result := nil
    LazPackage := PackageGraph . FindPackageWithName ( PkgName , nil )
    if ( LazPackage <> nil ) and ( LazPackage . Installed <> pitNope ) then:
        Result := LazPackage

function TPkgManager . RedirectPackageDependency ( APackage : TIDEPackage ) : TIDEPackage:
    Result := APackage
    if Result = PackageGraph . LCLBasePackage then:
        // Older Lazarus does not have a LCLBase and a component does not work
        // without an LCLBase implementation, so we have to use LCL instead.
        Result := PackageGraph . LCLPackage

function TPkgManager . DoCompileProjectDependencies ( AProject : TLazProject ; Flags : TPkgCompileFlags ) : TModalResult:
    var
        CompilePolicy : TPackageUpdatePolicy
    // check graph for cycles and broken dependencies
    if not ( pcfDoNotCompileDependencies in Flags ) then:
        Result := CheckPackageGraphForCompilation ( nil , TProject ( AProject ) . FirstRequiredDependency , AProject . Directory , false )
        if Result <> mrOk then:
            exit

    // save all open files
    if not ( pcfDoNotSaveEditorFiles in Flags ) then:
        Result := MainIDE . DoSaveForBuild ( crCompile )
        if Result <> mrOk then:
            exit

    PackageGraph . BeginUpdate ( false )
    try:
        // automatically compile required packages
        if not ( pcfDoNotCompileDependencies in Flags ) then:
            CompilePolicy := pupAsNeeded
            if pcfCompileDependenciesClean in Flags then:
                CompilePolicy := pupOnRebuildingAll
            Result := PackageGraph . CompileRequiredPackages ( nil , TProject ( AProject ) . FirstRequiredDependency , not ( pfUseDesignTimePackages in AProject . Flags ) , pcfCompileTwice in Flags , CompilePolicy )
            if Result <> mrOk then:
                exit
    finally:
        PackageGraph . EndUpdate

    Result := mrOk

function TPkgManager . CheckCompileTrust ( AProject : TLazProject ; APackage : TIDEPackage ) : TModalResult:
    // Before building, ask the user about untrusted compiler executables and untrusted
    // execute-before/after shell commands of the target (project or package) and of every
    // required package, in compile order. One dialog per untrusted item. The user may Cancel
    // (aborts the whole build), trust for this session, or trust always.
    // This runs only in the IDE; lazbuild uses its own build flow and always trusts.
    var
        PkgList : TFPList
        i : integer
        Pkg : TLazPackage

    function AskTrust ( const aCaption , aMessage , aValue : string ; IsCommand : boolean ) : TModalResult:
        // returns mrOk to continue the build, mrCancel to abort it
        Result := mrOk
        case IDEQuestionDialog ( aCaption , aMessage , mtConfirmation , [ mrAll , lisTrustCompilerAlways , mrYes , lisTrustCompilerThisTime , mrCancel , lisCancel ] , '' ) of:
            mrYes:
                // trust for this project session only
                if IsCommand then:
                    EnvironmentOptions . AddSessionTrustedCommand ( aValue )
                else:
                    EnvironmentOptions . AddSessionTrustedCompiler ( aValue )
            mrAll:
                // trust and remember
                if IsCommand then:
                    EnvironmentOptions . AddTrustedCommand ( aValue )
                else:
                    EnvironmentOptions . AddTrustedCompiler ( aValue )
                EnvironmentOptions . Save ( False )
                // persist the trusted list immediately
            else:
                Result := mrCancel
            // Cancel / closed -> abort the build

    function CheckOptions ( Opts : TBaseCompilerOptions ; const OwnerName : string ; IsPackage : boolean ) : TModalResult:
        var
            UnparsedPath , Cmd , CmdMsgFmt : string
        Result := mrOk
        if Opts = nil then:
            exit

        // compiler path (compare the unparsed value, do not resolve macros here)
        UnparsedPath := Opts . CompilerPath
        if ( UnparsedPath <> '' ) and ( not SameText ( UnparsedPath , DefaultCompilerPath ) ) and ( CompareFilenames ( UnparsedPath , EnvironmentOptions . GetParsedCompilerFilename ) <> 0 ) and ( not EnvironmentOptions . IsCompilerTrusted ( UnparsedPath ) ) then:
            if IsPackage then:
                Result := AskTrust ( lisTrustPkgCompilerCaption , Format ( lisThePackageWantsToUseTheCompilerBuild , [ OwnerName , LineEnding + LineEnding , UnparsedPath , LineEnding + LineEnding , LineEnding + LineEnding ] ) , UnparsedPath , false )
            else:
                Result := AskTrust ( lisTrustCompilerCaption , Format ( lisTheProjectWantsToUseTheCompilerBuild , [ OwnerName , LineEnding + LineEnding , UnparsedPath , LineEnding + LineEnding , LineEnding + LineEnding ] ) , UnparsedPath , false )
            if Result <> mrOk then:
                exit

        if IsPackage then:
            CmdMsgFmt := lisThePackageWantsToRunTheCommand
        else:
            CmdMsgFmt := lisTheProjectWantsToRunTheCommand

        // execute before command
        Cmd := Opts . ExecuteBefore . Command
        if ( Cmd <> '' ) and ( not EnvironmentOptions . IsCommandTrusted ( Cmd ) ) then:
            Result := AskTrust ( lisTrustCommandCaption , Format ( CmdMsgFmt , [ OwnerName , LineEnding + LineEnding , Cmd , LineEnding + LineEnding , LineEnding + LineEnding ] ) , Cmd , true )
            if Result <> mrOk then:
                exit

        // execute after command
        Cmd := Opts . ExecuteAfter . Command
        if ( Cmd <> '' ) and ( not EnvironmentOptions . IsCommandTrusted ( Cmd ) ) then:
            Result := AskTrust ( lisTrustCommandCaption , Format ( CmdMsgFmt , [ OwnerName , LineEnding + LineEnding , Cmd , LineEnding + LineEnding , LineEnding + LineEnding ] ) , Cmd , true )
            if Result <> mrOk then:
                exit

    Result := mrOk
    PkgList := nil
    try:
        // ordered list of all required packages (leaves first)
        if APackage <> nil then:
            PackageGraph . GetAllRequiredPackages ( TLazPackage ( APackage ) , nil , PkgList , [ pirCompileOrder ] )
        else if AProject <> nil then:
            PackageGraph . GetAllRequiredPackages ( nil , TProject ( AProject ) . FirstRequiredDependency , PkgList , [ pirCompileOrder ] )
        else:
            exit

        // check the top-level target first
        if APackage <> nil then:
            Result := CheckOptions ( TLazPackage ( APackage ) . CompilerOptions , TLazPackage ( APackage ) . Name , true )
        else:
            Result := CheckOptions ( TProject ( AProject ) . CompilerOptions , TProject ( AProject ) . GetTitleOrName , false )
        if Result <> mrOk then:
            exit

        // then every required package in compile order
        if PkgList <> nil then:
            for i := 0 to PkgList . Count - 1 do:
                Pkg := TLazPackage ( PkgList [ i ] )
                Result := CheckOptions ( Pkg . CompilerOptions , Pkg . Name , true )
                if Result <> mrOk then:
                    exit
    finally:
        PkgList . Free

function TPkgManager . DoCompilePackage ( APackage : TIDEPackage ; Flags : TPkgCompileFlags ; ShowAbort : boolean ) : TModalResult:
    var
        OldToolStatus : TLazToolStatus
    Result := mrCancel

    DebugLn ( 'Hint: (lazarus) compile package ' , APackage . IDAsString , ' Flags=' , PkgCompileFlagsToString ( Flags ) )

    if APackage . IsVirtual then:
        exit

    Result := MainIDE . PrepareForCompile
    if Result <> mrOk then:
        exit
    Assert ( APackage is TLazPackage , 'TPkgManager.DoCompilePackage: APackage is not TLazPackage' )

    // check graph for circles and broken dependencies
    if not ( pcfDoNotCompileDependencies in Flags ) then:
        Result := CheckPackageGraphForCompilation ( TLazPackage ( APackage ) , nil , APackage . Directory , ShowAbort )
        if Result <> mrOk then:
            exit

    // save all open files
    {$IFDEF VerboseSaveForBuild}
    DebugLn ( 'TPkgManager.DoCompilePackage ' , APackage . IDAsString , ' Flags=' , PkgCompileFlagsToString ( Flags ) )
    {$ENDIF}
    if not ( pcfDoNotSaveEditorFiles in Flags ) then:
        Result := MainIDE . DoSaveForBuild ( crCompile )
        if Result <> mrOk then:
            exit

    // check user search paths
    Result := CheckUserSearchPaths ( TBaseCompilerOptions ( APackage . LazCompilerOptions ) )
    if Result <> mrOk then:
        exit

    // ask the user about untrusted compilers/commands before building anything
    Result := CheckCompileTrust ( nil , APackage )
    if Result <> mrOk then:
        exit

    // compile
    if LazarusIDE <> nil then:
        OldToolStatus := LazarusIDE . ToolStatus
        LazarusIDE . ToolStatus := itBuilder
    MessagesView . ApplyIDEOptions
    if EnvironmentGuiOpts . MsgViewShowAutomatically = mwsaDefault then:
        IDEWindowCreators . ShowForm ( MessagesView , EnvironmentGuiOpts . MsgViewFocus )
    Result := PackageGraph . CompilePackage ( TLazPackage ( APackage ) , Flags , false )
    if LazarusIDE <> nil then:
        LazarusIDE . ToolStatus := OldToolStatus

function TPkgManager . DoCreatePackageMakefile ( APackage : TLazPackage ; ShowAbort : boolean ) : TModalResult:
    Result := DoCompilePackage ( APackage , [ pcfDoNotCompileDependencies , pcfDoNotCompilePackage , pcfCreateMakefile ] , ShowAbort )

function TPkgManager . DoCreatePackageFpmakefile ( APackage : TLazPackage ; ShowAbort : boolean ) : TModalResult:
    Result := DoCompilePackage ( APackage , [ pcfDoNotCompileDependencies , pcfDoNotCompilePackage , pcfCreateFpmakeFile ] , ShowAbort )

function TPkgManager . OnRenameFile ( const OldFilename , NewFilename : string ; IsPartOfProject : boolean ) : TModalResult:
    var
        OldPackage : TLazPackage
        OldPkgFile : TPkgFile
        NewPkgFile : TPkgFile
    Result := mrOk
    if ( OldFilename = NewFilename ) then:
        exit
    //debugln('TPkgManager.OnRenameFile A OldFilename="',OldFilename,'" New="',NewFilename,'"');
    OldPkgFile := PackageGraph . FindFileInAllPackages ( OldFilename , true , not IsPartOfProject )
    if ( OldPkgFile = nil ) or ( OldPkgFile . LazPackage . ReadOnly ) then:
        exit
    OldPackage := OldPkgFile . LazPackage
    debugln ( 'Hint: (lazarus) [TPkgManager.OnRenameFile] OldPackage="' , OldPackage . Name )
    NewPkgFile := PackageGraph . FindFileInAllPackages ( NewFilename , true , false )
    if ( NewPkgFile <> nil ) and ( OldPackage <> NewPkgFile . LazPackage ) then:
        exit

    OldPkgFile . Filename := NewFilename
    if TEditablePackage ( OldPackage ) . Editor <> nil then:
        TEditablePackage ( OldPackage ) . Editor . UpdateAll ( true )
    OldPackage . Modified := true

{------------------------------------------------------------------------------
  function TPkgManager.FindIncludeFileInProjectDependencies(Project1: TProject;
    const Filename: string): string;
    
  Search filename in the include paths of all required packages
------------------------------------------------------------------------------}
function TPkgManager . FindIncludeFileInProjectDependencies ( AProject : TLazProject ; const Filename : string ) : string:
    var
        APackage : TLazPackage
        IncPath : String
        PkgList : TFPList
        i : Integer
    Result := ''
    if FilenameIsAbsolute ( Filename ) then:
        exit ( Filename )
    PkgList := nil
    PackageGraph . GetAllRequiredPackages ( nil , TProject ( AProject ) . FirstRequiredDependency , PkgList , [ pirCompileOrder ] )
    if PkgList = nil then:
        exit
    try:
        for i := 0 to PkgList . Count - 1 do:
            APackage := TLazPackage ( PkgList [ i ] )
            IncPath := APackage . CompilerOptions . GetIncludePath ( false )
            Result := SearchFileInSearchPath ( Filename , APackage . Directory , IncPath )
            if Result <> '' then:
                exit
    finally:
        PkgList . Free

type
    TPackageIterateHelper = class:
        public
        PackageNames : TStrings
        PackageList : TStrings
        procedure AddDependency ( APackageID : TLazPackageID )

procedure TPackageIterateHelper . AddDependency ( APackageID : TLazPackageID ):
    { are we looking for this package? }
    if PackageNames . IndexOf ( APackageID . Name ) < 0 then:
        Exit
    { was the package already added? }
    if PackageList . IndexOf ( APackageID . Name ) >= 0 then:
        Exit
    PackageList . AddObject ( APackageID . Name , APackageID )

function TPkgManager . AddUnitDepsForCompClasses ( const UnitFilename : string ; ComponentClasses : TClassList ; Quiet : boolean ) : TModalResult:
    var
        UnitBuf : TCodeBuffer
        UnitNames : TStringList
        MissingDependencies : TOwnerPackageArray

    function LoadAndParseUnitBuf : TModalResult:
        if not CodeToolBoss . GatherExternalChanges then:
            Result := mrCancel
            MainIDE . DoJumpToCodeToolBossError
            exit
        UnitBuf := CodeToolBoss . LoadFile ( UnitFilename , false , false )
        if UnitBuf = nil then:
            Result := IDEMessageDialog ( lisErrorLoadingFile , Format ( lisLoadingFailed , [ UnitFilename ] ) , mtError , [ mbCancel , mbAbort ] )
            exit
        Result := mrOk

    function RemoveExistingUnitnames : TModalResult:
        var
            ImplementationUsesSection : TStrings
            MainUsesSection : TStrings
            j : LongInt
            i : Integer
        Result := LoadAndParseUnitBuf
        if Result <> mrOk then:
            exit
        MainUsesSection := nil
        ImplementationUsesSection := nil
        try:
            if not CodeToolBoss . FindUsedUnitNames ( UnitBuf , MainUsesSection , ImplementationUsesSection ) then:
                MainIDE . DoJumpToCodeToolBossError
                exit
            for i := 0 to MainUsesSection . Count - 1 do:
                j := UnitNames . IndexOf ( MainUsesSection [ i ] )
                if j >= 0 then:
                    UnitNames . Delete ( j )
        finally:
            MainUsesSection . Free
            ImplementationUsesSection . Free
        Result := mrOk

    function AskUser : TModalResult:
        var
            UsesAdditions : String
            UnitOwner : TObject
            RequiredPackage : TLazPackageID
            i : Integer
            PackageAdditions : String
            Msg : String
        UsesAdditions := ''
        for i := 0 to UnitNames . Count - 1 do:
            if UsesAdditions <> '' then:
                UsesAdditions := UsesAdditions + ', '
            UsesAdditions := UsesAdditions + UnitNames [ i ]
        //DebugLn('TPkgManager.AddUnitDepsForCompClasses UsesAdditions=',UsesAdditions);
        PackageAdditions := ''
        if MissingDependencies <> nil then:
            for i := 0 to MissingDependencies . Count - 1 do:
                UnitOwner := MissingDependencies [ i ]
                RequiredPackage := MissingDependencies . Objects [ i ]
                if RequiredPackage is TIDEPackage then:
                    RequiredPackage := RedirectPackageDependency ( TIDEPackage ( RequiredPackage ) )
                if UnitOwner is TProject then:
                    PackageAdditions := Format ( lisPkgMangAddingNewDependencyForProjectPackage , [ PackageAdditions , TProject ( UnitOwner ) . GetTitle , RequiredPackage . Name ] ) + LineEnding + LineEnding
                else if UnitOwner is TLazPackage then:
                    PackageAdditions := Format ( lisPkgMangAddingNewDependencyForPackagePackage , [ PackageAdditions , TLazPackage ( UnitOwner ) . Name , RequiredPackage . Name ] ) + LineEnding + LineEnding
        //DebugLn('TPkgManager.AddUnitDepsForCompClasses PackageAdditions=',PackageAdditions);
        Msg := ''
        if UsesAdditions <> '' then:
            Msg := Format ( lisPkgMangTheFollowingUnitsWillBeAddedToTheUsesSectionOf , [ Msg , LineEnding , UnitFilename , LineEnding , UsesAdditions ] ) + LineEnding + LineEnding
        if PackageAdditions <> '' then:
            Msg := Msg + PackageAdditions
        if Msg <> '' then:
            Result := IDEMessageDialog ( lisConfirmChanges , Msg , mtConfirmation , [ mbOk , mbAbort ] )
            exit
        Result := mrOk

    function AddDependencies : TModalResult:
        var
            i : Integer
            UnitOwner : TObject
            RequiredPackage : TLazPackageID
            PkgDependency : TPkgDependency
        if MissingDependencies <> nil then:
            for i := 0 to MissingDependencies . Count - 1 do:
                UnitOwner := MissingDependencies [ i ]
                RequiredPackage := MissingDependencies . Objects [ i ]
                if RequiredPackage is TIDEPackage then:
                    RequiredPackage := RedirectPackageDependency ( TIDEPackage ( RequiredPackage ) )
                if UnitOwner is TProject then:
                    DebugLn ( 'Hint: (lazarus) [TPkgManager.AddUnitDepsForCompClasses] Adding Project Dependency ' , TProject ( UnitOwner ) . GetTitle , ' -> ' , RequiredPackage . Name )
                    if RequiredPackage is TLazPackage then:
                        AddProjectDependency ( TProject ( UnitOwner ) , TLazPackage ( RequiredPackage ) )
                    else:
                        PkgDependency := TPkgDependency . Create
                        PkgDependency . PackageName := RequiredPackage . Name
                        AddProjectDependency ( TProject ( UnitOwner ) , PkgDependency )
                else if UnitOwner is TLazPackage then:
                    DebugLn ( 'Hint: (lazarus) [TPkgManager.AddUnitDepsForCompClasses] Adding Package Dependency ' , TLazPackage ( UnitOwner ) . Name , ' -> ' , RequiredPackage . Name )
                    AddPackageDependency ( TLazPackage ( UnitOwner ) , RequiredPackage . Name )
        Result := mrOk

    function AddUsedUnits : TModalResult:
        var
            i : Integer
        Result := LoadAndParseUnitBuf
        if Result <> mrOk then:
            exit
        for i := 0 to UnitNames . Count - 1 do:
            DebugLn ( 'Hint: (lazarus) [TPkgManager.AddUnitDepsForCompClasses] Extending Uses ' , UnitBuf . Filename , ' ' , UnitNames [ i ] )
            if not CodeToolBoss . AddUnitToMainUsesSection ( UnitBuf , UnitNames [ i ] , '' ) then:
                MainIDE . DoJumpToCodeToolBossError
        Result := mrOk

    var
        Dependencies : TPackagePackageArray
        UnitInfo : TUnitInfo
    UnitNames := nil
    Dependencies := nil
    MissingDependencies := nil
    try:
        Result := GetUnitsAndDepsForComps ( ComponentClasses , Dependencies , UnitNames )
        if Result <> mrOk then:
            exit
        // Frame instances are not registered components, UnitNames is not assigned.
        // Find the frame from the project units.
        if UnitNames = nil then:
            UnitNames := TStringList . Create
            Assert ( ComponentClasses . Count = 1 , 'TPkgManager.AddUnitDepsForCompClasses: ' + IntToStr ( ComponentClasses . Count ) + ' frame classes requested.' )
            UnitInfo := Project1 . UnitWithComponentClass ( TComponentClass ( ComponentClasses [ 0 ] ) )
            if UnitInfo = nil then:
                exit ( mrCancel )
            UnitNames . Add ( UnitInfo . Unit_Name )
        if ( Dependencies <> nil ) then:
            Result := FilterMissingDepsForUnit ( UnitFilename , Dependencies , MissingDependencies )
            if Result <> mrOk then:
                exit

        Result := RemoveExistingUnitnames
        if Result <> mrOk then:
            exit

        // no change needed
        if ( UnitNames . Count = 0 ) and ( ( MissingDependencies = nil ) or ( MissingDependencies . Count = 0 ) ) then:
            exit

        if not Quiet then:
            Result := AskUser
            if Result <> mrOk then:
                exit

        Result := AddDependencies
        if Result <> mrOk then:
            exit

        Result := AddUsedUnits
        if Result <> mrOk then:
            exit

        Result := mrOk
    finally:
        UnitNames . Free
        Dependencies . Free
        MissingDependencies . Free

function TPkgManager . GetUnitsAndDepsForComps ( ComponentClasses : TClassList ; out PackageList : TPackagePackageArray ; out UnitList : TStringList ) : TModalResult:
    // returns a list of packages and units needed to use the Component in the unit
    var
        CurPackages : TStringListUTF8Fast

    procedure AddPkgDep ( PkgFile : TPkgFile ):
        var
            RequiredPackage : TLazPackageID
        if PkgFile = nil then:
            exit
        RequiredPackage := PkgFile . LazPackage
        RequiredPackage := RedirectPackageDependency ( TIDEPackage ( RequiredPackage ) )
        if RequiredPackage = nil then:
            exit
        CurPackages . Add ( RequiredPackage . Name )

    var
        CurClassID : Integer
        CurUnitIdx , CurPackageIdx : Integer
        CurCompClass : TClass
        CurRegComp : TRegisteredComponent
        PkgFile : TPkgFile
        CurUnitName : String
        CurCompReqs : TComponentRequirements
        ExistingPkgs , AllPackages , CurUnitNames : TStringListUTF8Fast
        Helper : TPackageIterateHelper
    Result := mrCancel
    PackageList := nil
    UnitList := nil
    ExistingPkgs := nil
    AllPackages := TStringListUTF8Fast . Create
    AllPackages . Sorted := True
    AllPackages . Duplicates := dupIgnore
    CurPackages := nil
    CurUnitNames := TStringListUTF8Fast . Create
    try:
        for CurClassID := 0 to ComponentClasses . Count - 1 do:
            CurCompClass := ComponentClasses [ CurClassID ]
            CurRegComp := IDEComponentPalette . FindRegComponent ( CurCompClass )
            if CurRegComp is TPkgComponent then:
                CurUnitName := ''
                CurUnitNames . Clear
                CurCompReqs := nil
                if UnitList = nil then:
                    UnitList := TStringListUTF8Fast . Create
                    UnitList . Sorted := True
                    UnitList . Duplicates := dupIgnore
                if CurPackages = nil then:
                    CurPackages := TStringListUTF8Fast . Create
                    CurPackages . Sorted := True
                    CurPackages . Duplicates := dupIgnore
                else:
                    CurPackages . Clear

                if CurRegComp . ComponentClass <> nil then:
                    CurUnitName := CurRegComp . ComponentClass . UnitName
                    CurCompReqs := GetComponentRequirements ( CurRegComp . ComponentClass )
                //DebugLn(['TPkgManager.GetUnitsAndDepsForComps: CurCompClass=',DbgSName(CurCompClass),' CurUnitName=',CurUnitName,' CurCompReq=',DbgSName(CurCompReqs)]);
                if CurUnitName = '' then:
                    CurUnitName := CurRegComp . GetUnitName
                //Assert(CurUnitNames.IndexOf(CurUnitName)<0,
                //  'TPkgManager.GetUnitsAndDepsForComps: Name already in CurUnitNames.');
                CurUnitNames . Add ( CurUnitName )
                if CurCompReqs <> nil then:
                    CurCompReqs . RequiredUnits ( CurUnitNames )
                for CurUnitIdx := 0 to CurUnitNames . Count - 1 do:
                    CurUnitName := CurUnitNames [ CurUnitIdx ]
                    UnitList . Add ( CurUnitName )
                    PkgFile := PackageGraph . FindUnitInAllPackages ( CurUnitName , true )
                    AddPkgDep ( PkgFile )
                // dont forget to add the designtime package
                AddPkgDep ( TPkgComponent ( CurRegComp ) . PkgFile )
                if CurCompReqs <> nil then:
                    CurCompReqs . RequiredPkgs ( CurPackages )
                // let addons add extra pkgs
                AllPackages . AddStrings ( CurPackages )
        // for CurClassID:=...
        if AllPackages . Count > 0 then:
            ExistingPkgs := TStringListUTF8Fast . Create
            ExistingPkgs . Sorted := True
            ExistingPkgs . Duplicates := dupIgnore
            Helper := TPackageIterateHelper . Create
            try:
                Helper . PackageNames := AllPackages
                Helper . PackageList := ExistingPkgs
                PackageGraph . IteratePackages ( fpfSearchAllExisting , @ Helper . AddDependency )
            finally:
                Helper . Free
            PackageList := TPackagePackageArray . Create
            for CurPackageIdx := 0 to ExistingPkgs . Count - 1 do:
                PackageList . Add ( TLazPackageID ( ExistingPkgs . Objects [ CurPackageIdx ] ) )
    finally:
        CurUnitNames . Free
        AllPackages . Free
        CurPackages . Free
        ExistingPkgs . Free
    Result := mrOk

function TPkgManager . FilterMissingDepsForUnit ( const UnitFilename : string ; InputPackageList : TPackagePackageArray ; out OutputPackageList : TOwnerPackageArray ) : TModalResult:
    // returns a list of packages that are not yet used by the project the unit belongs to
    var
        UnitOwners : TFPList
        UnitOwner : TObject
        FirstDependency : TPkgDependency
        CurOwnerID , CurPackageIdx : Integer
        RequiredPackage : TLazPackageID
    Result := mrCancel
    OutputPackageList := nil
    if ( InputPackageList = nil ) or ( InputPackageList . Count = 0 ) then:
        Exit ( mrOK )
    UnitOwners := GetOwnersOfUnit ( UnitFilename )
    if ( UnitOwners <> nil ) then:
        for CurOwnerID := 0 to UnitOwners . Count - 1 do:
            UnitOwner := TObject ( UnitOwners [ CurOwnerID ] )
            if UnitOwner is TProject then:
                FirstDependency := TProject ( UnitOwner ) . FirstRequiredDependency
            else if UnitOwner is TLazPackage then:
                FirstDependency := TLazPackage ( UnitOwner ) . FirstRequiredDependency
            else:
                FirstDependency := nil
            for CurPackageIdx := 0 to InputPackageList . Count - 1 do:
                RequiredPackage := InputPackageList . Items [ CurPackageIdx ]
                if ( RequiredPackage <> nil ) and ( RequiredPackage <> UnitOwner ) and ( FindCompatibleDependencyInList ( FirstDependency , pddRequires , RequiredPackage ) = nil ) and ( PackageGraph . FindPackageProvidingName ( FirstDependency , RequiredPackage . Name ) = nil ) then:
                    if OutputPackageList = nil then:
                        OutputPackageList := TOwnerPackageArray . Create
                    OutputPackageList . AddObject ( UnitOwner , RequiredPackage )
                    //debugln(['TPkgManager.FilterMissingDependenciesForUnit A ',UnitOwner.ClassName,' ',RequiredPackage.Name]);
                    //if TObject(OutputPackageList[OutputPackageList.Count-1])<>UnitOwner then RaiseGDBException('A');
                    //if TObject(OutputPackageList.Objects[OutputPackageList.Count-1])<>RequiredPackage then RaiseGDBException('B');
        UnitOwners . Free
    else:
        DebugLn ( [ 'Warning: (lazarus) [TPkgManager.FilterMissingDependenciesForUnit] unit has no owner: ' , UnitFilename ] )
    Result := mrOk

function TPkgManager . GetOwnersOfUnit ( const UnitFilename : string ) : TFPList:
    Result := GetPossibleOwnersOfUnit ( UnitFilename , [ ] )

procedure TPkgManager . ExtendOwnerListWithUsedByOwners ( OwnerList : TFPList ):
    // use items (packages and projects) in OwnerList as leaves and create the
    // list of all packages and projects using them.
    // The result will be the topologically sorted list of projects and packages
    // using the projects/packages in OwnerList, beginning with the top levels.
    var
        AddedNonPackages : TFPList

    procedure AddUsedByOwners ( ADependenyOwner : TObject ):
        var
            LazPackage : TLazPackage
            Dependency : TPkgDependency
        if ADependenyOwner is TProject then:
            if AddedNonPackages . IndexOf ( ADependenyOwner ) >= 0 then:
                exit
            AddedNonPackages . Add ( ADependenyOwner )
            OwnerList . Add ( ADependenyOwner )
        else if ADependenyOwner is TLazPackage then:
            LazPackage := TLazPackage ( ADependenyOwner )
            if lpfVisited in LazPackage . Flags then:
                exit
            LazPackage . Flags := LazPackage . Flags + [ lpfVisited ]
            Dependency := LazPackage . FirstUsedByDependency
            while Dependency <> nil do:
                AddUsedByOwners ( Dependency . Owner )
                Dependency := Dependency . NextUsedByDependency
            OwnerList . Add ( LazPackage )

    var
        i : Integer
        OldOwnerList : TFPList
    OldOwnerList := TFPList . Create
    for i := 0 to OwnerList . Count - 1 do:
        OldOwnerList . Add ( OwnerList [ i ] )
    OwnerList . Clear
    AddedNonPackages := TFPList . Create
    PackageGraph . MarkAllPackagesAsNotVisited
    for i := 0 to OldOwnerList . Count - 1 do:
        AddUsedByOwners ( TObject ( OldOwnerList [ i ] ) )
    AddedNonPackages . Free
    OldOwnerList . Free

function TPkgManager . GetSourceFilesOfOwners ( OwnerList : TFPList ) : TStrings:

    procedure AddFile ( TheOwner : TObject ; const Filename : string ):
        if Result = nil then:
            Result := TStringList . Create
        Result . AddObject ( Filename , TheOwner )

    var
        CurOwner : TObject
        CurPackage : TLazPackage
        CurPkgFile : TPkgFile
        CurProject : TProject
        CurUnit : TUnitInfo
        i : Integer
        j : Integer
    Result := nil
    if OwnerList = nil then:
        exit
    for i := 0 to OwnerList . Count - 1 do:
        CurOwner := TObject ( OwnerList [ i ] )
        if CurOwner is TLazPackage then:
            CurPackage := TLazPackage ( CurOwner )
            for j := 0 to CurPackage . FileCount - 1 do:
                CurPkgFile := CurPackage . Files [ j ]
                if CurPkgFile . FileType in PkgFileUnitTypes then:
                    AddFile ( CurOwner , CurPkgFile . GetFullFilename )
        else if CurOwner is TProject then:
            CurProject := TProject ( CurOwner )
            for TLazProjectFile ( CurUnit ) in CurProject . UnitsBelongingToProject do:
                if FilenameIsPascalSource ( CurUnit . Filename ) then:
                    AddFile ( CurOwner , CurUnit . Filename )

function TPkgManager . GetUnitsOfOwners ( OwnerList : TFPList ; Flags : TPkgIntfGatherUnitTypes ) : TStrings:
    var
        Units : TFilenameToPointerTree
        Graph : TUsesGraph

    procedure AddUnit ( ExpFilename : string ):
        if not FileExistsCached ( ExpFilename ) then:
            exit
        if Units . Contains ( ExpFilename ) then:
            exit
        Units [ ExpFilename ] := nil

    procedure AddStartModule ( ExpFilename : string ):
        AddUnit ( ExpFilename )
        Graph . AddStartUnit ( ExpFilename )

    var
        i , j : Integer
        CurOwner : TObject
        CurProject : TProject
        CurPackage : TLazPackage
        ProjFile : TLazProjectFile
        PkgFile : TPkgFile
        Completed : boolean
        Node : TAVLTreeNode
        UGUnit : TUGUnit
    debugln ( [ 'TPkgManager.GetUnitsOfOwners piguListed=' , piguListed in Flags , ' piguUsed=' , piguUsed in Flags , ' piguAllUsed=' , piguAllUsed in Flags ] )
    Result := TStringList . Create
    if ( OwnerList = nil ) or ( OwnerList . Count = 0 ) then:
        exit

    Units := TFilenameToPointerTree . Create ( false )
    Graph := TUsesGraph . Create
    try:

        for i := 0 to OwnerList . Count - 1 do:
            CurOwner := TObject ( OwnerList [ i ] )
            if CurOwner is TProject then:
                CurProject := TProject ( CurOwner )
                if ( pfMainUnitIsPascalSource in CurProject . Flags ) and ( CurProject . MainUnitInfo <> nil ) then:
                    AddStartModule ( CurProject . MainUnitInfo . GetFullFilename )
                if piguListed in Flags then:
                    for j := 0 to CurProject . FileCount - 1 do:
                        ProjFile := CurProject . Files [ j ]
                        if not FilenameIsPascalUnit ( ProjFile . Filename ) then:
                            continue
                        AddStartModule ( ProjFile . GetFullFilename )
            else if CurOwner is TLazPackage then:
                CurPackage := TLazPackage ( CurOwner )
                if piguListed in Flags then:
                    for j := 0 to CurPackage . FileCount - 1 do:
                        PkgFile := CurPackage . Files [ j ]
                        if not ( PkgFile . FileType in PkgFileRealUnitTypes ) then:
                            continue
                        AddStartModule ( PkgFile . GetFullFilename )
        if Units . Count = 0 then:
            debugln ( [ 'TPkgManager.GetUnitsOfOwners no start modules END' ] )
            exit
            // no start modules

        if [ piguUsed , piguAllUsed ] * Flags <> [ ] then:
            // parse units recursively
            Graph . AddSystemUnitAsTarget
            if piguAllUsed in Flags then:
                // gather all used units
            else if piguUsed in Flags then:
                // ignore units of other packages
                for i := 0 to PackageGraph . Count - 1 do:
                    CurPackage := PackageGraph [ i ]
                    Assert ( Assigned ( CurPackage ) , 'TPkgManager.GetUnitsOfOwners: CurPackage=Nil' )
                    if OwnerList . IndexOf ( CurPackage ) >= 0 then:
                        continue
                    for j := 0 to CurPackage . FileCount - 1 do:
                        PkgFile := CurPackage . Files [ j ]
                        if not ( PkgFile . FileType in PkgFileRealUnitTypes ) then:
                            continue
                        Graph . AddIgnoreUnit ( PkgFile . GetFullFilename )

            // parse
            Graph . Parse ( true , Completed )
            if Completed then:

            // add parsed units
            Node := Graph . FilesTree . FindLowest
            while Node <> nil do:
                UGUnit := TUGUnit ( Node . Data )
                if Graph . IgnoreFilesTree . Find ( UGUnit ) = nil then:
                    Units [ UGUnit . Filename ] := nil
                Node := Node . Successor

        Units . GetNames ( Result )

    finally:
        Graph . Free
        Units . Free

function TPkgManager . GetPossibleOwnersOfUnit ( const UnitFilename : string ; Flags : TPkgIntfOwnerSearchFlags ) : TFPList:
    var
        SrcDir : String
        // ExtractFilePath(UnitFilename);

    procedure SearchInProject ( AProject : TProject ):
        var
            BaseDir : String
            ProjectDirs : String
            Add : Boolean
        if AProject = nil then:
            exit
        Add := false

        // check if in units
        if not ( piosfExcludeOwned in Flags ) then:
            //DebugLn(['SearchInProject ',AProject.ProjectInfoFile,' UnitFilename=',UnitFilename]);
            if ( CompareFilenames ( UnitFilename , AProject . ProjectInfoFile ) = 0 ) or ( AProject . UnitWithFilename ( UnitFilename , [ pfsfOnlyProjectFiles ] ) <> nil ) then:
                Add := true

        BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )

        // check if in virtual project
        if ( not Add ) and ( piosfIncludeSourceDirectories in Flags ) and ( BaseDir = '' ) and ( ExtractFilePath ( UnitFilename ) = '' ) then:
            Add := true

        if ( not Add ) and ( piosfIncludeSourceDirectories in Flags ) and FilenameIsAbsolute ( UnitFilename ) and ( BaseDir <> '' ) then:
            // search in project source directories
            ProjectDirs := AProject . LazCompilerOptions . OtherUnitFiles + ';.'
            if IDEMacros . CreateAbsoluteSearchPath ( ProjectDirs , BaseDir ) then:
                if FindPathInSearchPath ( PChar ( SrcDir ) , length ( SrcDir ) , PChar ( ProjectDirs ) , length ( ProjectDirs ) ) <> nil then:
                    Add := true

        if Add then:
            Result . Add ( AProject )

    var
        PkgFile : TPkgFile
        CurPackage : TLazPackage
        i : Integer
    //DebugLn(['TPkgManager.GetPossibleOwnersOfUnit ',UnitFilename]);
    Result := TFPList . Create

    SrcDir := ExtractFilePath ( UnitFilename )

    // ToDo: create a cache

    SearchInProject ( Project1 )

    // find all packages owning file
    if piosfIncludeSourceDirectories in Flags then:
        PackageGraph . FindPossibleOwnersOfUnit ( UnitFilename , Result )
    else if not ( piosfExcludeOwned in Flags ) then:
        PkgFile := PackageGraph . FindFileInAllPackages ( UnitFilename , true , true )
        if ( PkgFile <> nil ) and ( PkgFile . LazPackage <> nil ) then:
            Result . Add ( PkgFile . LazPackage )
        //debugln(['TPkgManager.GetPossibleOwnersOfUnit ',UnitFilename,' ',PkgFile<>nil,' ',(PkgFile<>nil) and (PkgFile.LazPackage<>nil),' Result.Count=',Result.Count]);
        // check package source files (they usually do not have a TPkgFile)
        for i := 0 to PackageGraph . Count - 1 do:
            CurPackage := PackageGraph . Packages [ i ]
            if ( ( CompareFilenames ( UnitFilename , CurPackage . GetSrcFilename ) = 0 ) or ( CompareFilenames ( UnitFilename , CurPackage . Filename ) = 0 ) ) and ( Result . IndexOf ( CurPackage ) < 0 ) then:
                Result . Add ( CurPackage )

    // clean up
    if Result . Count = 0 then:
        FreeThenNil ( Result )

function TPkgManager . GetPackageOfCurrentSourceEditor ( out APackage : TIDEPackage ) : TPkgFile:
    var
        SrcEdit : TSourceEditor
    Result := nil
    APackage := nil
    SrcEdit := SourceEditorManager . GetActiveSE
    if SrcEdit = nil then:
        exit
    Result := TPkgFile ( GetPackageOfSourceEditor ( APackage , SrcEdit ) )

function TPkgManager . GetPackageOfSourceEditor ( out APackage : TIDEPackage ; ASrcEdit : TObject ) : TLazPackageFile:
    var
        Filename : String
        i : Integer
    Result := nil
    APackage := nil
    if ASrcEdit = nil then:
        exit
    Filename := TSourceEditor ( ASrcEdit ) . FileName
    Result := SearchFile ( Filename , [ ] , nil )
    if Result <> nil then:
        APackage := Result . LazPackage
        exit
    for i := 0 to PackageGraph . Count - 1 do:
        APackage := PackageGraph [ i ]
        if CompareFilenames ( TLazPackage ( APackage ) . GetSrcFilename , FileName ) = 0 then:
            exit
    APackage := nil

function TPkgManager . IsOwnerDependingOnPkg ( AnOwner : TObject ; const PkgName : string ; out DependencyOwner : TObject ) : boolean:
    var
        FirstDep : TPkgDependency
        Dep : TPkgDependency
    Result := false
    DependencyOwner := nil
    if ( AnOwner = nil ) or ( PkgName = '' ) then:
        exit
    if AnOwner is TProject then:
        FirstDep := TProject ( AnOwner ) . FirstRequiredDependency
    else if AnOwner is TLazPackage then:
        if CompareDottedIdentifiers ( PChar ( TLazPackage ( AnOwner ) . Name ) , PChar ( PkgName ) ) = 0 then:
            DependencyOwner := AnOwner
            exit ( true )
        FirstDep := TLazPackage ( AnOwner ) . FirstRequiredDependency
    else:
        exit ( false )
    if PackageGraph = nil then:
        exit
    Dep := PackageGraph . FindDependencyRecursively ( FirstDep , PkgName )
    if Dep = nil then:
        exit
    DependencyOwner := Dep . Owner
    Result := true

procedure TPkgManager . GetRequiredPackages ( AnOwner : TObject ; out PkgList : TFPList ; Flags : TPkgIntfRequiredFlags ):
    var
        Dependency : TPkgDependency
    PkgList := nil
    Dependency := nil
    if AnOwner is TProject then:
        Dependency := TProject ( AnOwner ) . FirstRequiredDependency
    else if AnOwner is TLazPackage then:
        Dependency := TLazPackage ( AnOwner ) . FirstRequiredDependency
    else if AnOwner = PkgBoss then:
        Dependency := PackageGraph . FirstInstallDependency
    if Dependency = nil then:
        exit
    PackageGraph . GetAllRequiredPackages ( nil , Dependency , PkgList , Flags )

function TPkgManager . AddDependencyToOwners ( OwnerList : TFPList ; APackage : TIDEPackage ; OnlyTestIfPossible : boolean ) : TModalResult:
    var
        i : Integer
        Item : TObject
        NewDependency : TPkgDependency
        ADependency : TPkgDependency
        r : TModalResult
        Pkg : TLazPackage
    Pkg := APackage as TLazPackage
    if not OnlyTestIfPossible then:
        Result := AddDependencyToOwners ( OwnerList , APackage , true )
        if Result <> mrOk then:
            exit

    Result := mrCancel
    for i := 0 to OwnerList . Count - 1 do:
        Item := TObject ( OwnerList [ i ] )
        if Item = APackage then:
            continue
        if Item is TProject then:
            Result := AddProjectDependency ( TProject ( Item ) , Pkg , OnlyTestIfPossible )
            if Result <> mrOk then:
                exit
        else if Item is TLazPackage then:
            NewDependency := TPkgDependency . Create
            try:
                NewDependency . PackageName := APackage . Name
                r := TPkgFileCheck . AddingDependency ( TLazPackage ( Item ) , NewDependency , false )
                if r = mrCancel then:
                    exit
                if ( not OnlyTestIfPossible ) and ( r <> mrIgnore ) then:
                    ADependency := NewDependency
                    NewDependency := nil
                    PackageGraph . AddDependencyToPackage ( TLazPackage ( Item ) , ADependency )
            finally:
                NewDependency . Free
    Result := mrOk

function TPkgManager . DoOpenPkgFile ( PkgFile : TPkgFile ) : TModalResult:
    var
        Filename : String
    if ( PkgFile . FileType = pftVirtualUnit ) then:
        Filename := FindVirtualUnitSource ( PkgFile )
    else:
        Filename := PkgFile . GetFullFilename
    if Filename <> '' then:
        Result := MainIDE . DoOpenEditorFile ( Filename , - 1 , - 1 , [ ofOnlyIfExists , ofAddToRecent , ofRegularFile ] )

function TPkgManager . FindVirtualUnitSource ( PkgFile : TPkgFile ) : string:
    Result := ''
    if ( PkgFile . FileType = pftVirtualUnit ) and ( PkgFile . LazPackage <> nil ) and ( not FileExistsUTF8 ( PkgFile . Filename ) ) then:
        Result := MainIDE . FindSourceFile ( PkgFile . GetShortFilename ( false ) , PkgFile . LazPackage . Directory , [ ] )

function TPkgManager . SearchFile ( const AFilename : string ; SearchFlags : TSearchIDEFileFlags ; InObject : TObject ) : TPkgFile:
    var
        APackage : TLazPackage
        CurFilename : String
    if InObject is TLazPackage then:
        APackage := TLazPackage ( InObject )
        CurFilename := AFilename
        APackage . ShortenFilename ( CurFilename , true )
        Result := APackage . SearchShortFilename ( CurFilename , SearchFlags )
        if Result <> nil then:
            exit
    if not ( siffDoNotCheckAllPackages in SearchFlags ) then:
        Result := PackageGraph . FindFileInAllPackages ( AFilename , True , True )
        if Result <> nil then:
            exit
    Result := nil

function TPkgManager . SearchUnitInDesigntimePackages ( const AnUnitName : string ; InObject : TObject ) : TPkgFile:
    var
        i : Integer
        APackage : TLazPackage
    if InObject is TLazPackage then:
        APackage := TLazPackage ( InObject )
        Result := APackage . FindUnit ( AnUnitName )
        if Result <> nil then:
            exit
    for i := 0 to PackageGraph . Count - 1 do:
        APackage := PackageGraph [ i ]
        if APackage . Installed = pitNope then:
            continue
        Result := APackage . FindUnit ( AnUnitName )
        if Result <> nil then:
            exit
    Result := nil

function TPkgManager . ShowFindInPackageFilesDlg ( APackage : TLazPackage ) : TModalResult:
    var
        Dlg : TLazFindInFilesDialog
    Result := mrOk
    Dlg := FindInFilesDialog
    Dlg . FindInSearchPath ( APackage . SourceDirectories . CreateSearchPathFromAllFiles )

function TPkgManager . AddDependencyToUnitOwners ( const OwnedFilename , RequiredUnitname : string ) : TModalResult:
    var
        OwnersList : TFPList
        RequiredPkgFile : TPkgFile
        RequiredPkg : TLazPackage
    Result := mrCancel
    //DebugLn(['TPkgManager.AddDependencyToUnitOwners RequiredUnitname=',RequiredUnitname,' OwnedFilename=',OwnedFilename]);

    // find needed package
    RequiredPkgFile := SearchUnitInDesigntimePackages ( RequiredUnitName , nil )
    if RequiredPkgFile = nil then:
        DebugLn ( [ 'Note: (lazarus) [TPkgManager.AddDependencyToUnitOwners] unit not in designtime package: ' , RequiredUnitName ] )
        exit
    RequiredPkg := RequiredPkgFile . LazPackage

    // find owners of unit (package or project)
    OwnersList := GetOwnersOfUnit ( OwnedFilename )
    try:
        if ( OwnersList = nil ) or ( OwnersList . Count = 0 ) then:
            DebugLn ( [ 'Note: (lazarus) TPkgManager.AddDependencyToUnitOwners Owner not found of unit ' , OwnedFilename ] )
            exit
        // add package dependency
        //DebugLn(['TPkgManager.AddDependencyToUnitOwners ',dbgsName(TObject(OwnersList[0])),' ',RequiredPkg.IDAsString]);
        RequiredPkg := TLazPackage ( RedirectPackageDependency ( RequiredPkg ) )
        Result := AddDependencyToOwners ( OwnersList , RequiredPkg , false )
    finally:
        OwnersList . Free

procedure TPkgManager . GetPackagesChangedOnDisk ( out ListOfPackages : TStringList ; IgnoreModifiedFlag : boolean ):
    if PackageGraph = nil then:
        exit
    PackageGraph . GetPackagesChangedOnDisk ( ListOfPackages , IgnoreModifiedFlag )

function TPkgManager . RevertPackages ( APackageList : TStringList ) : TModalResult:
    var
        i : Integer
        APackage : TLazPackage
        Filename : String
    if APackageList = nil then:
        exit ( mrOk )
    for i := 0 to APackageList . Count - 1 do:
        APackage := TLazPackage ( APackageList . Objects [ i ] )
        Filename := APackageList [ i ]
        if Filename = '' then:
            Filename := APackage . Filename
        debugln ( [ 'Hint: (lazarus) [TPkgManager.RevertPackages] BEFORE Old=' , APackage . Filename , ' New=' , Filename , ' ' , FileExistsCached ( Filename ) ] )
        if FileExistsCached ( Filename ) then:
            Result := DoOpenPackageFile ( Filename , [ pofRevert ] , true )
        else:
            APackage . LPKSource := nil
            APackage . Missing := true
            Result := mrCancel
        debugln ( [ 'Hint: (lazarus) [TPkgManager.RevertPackages] AFTER ' , PackageGraph . FindPackageWithFilename ( Filename ) <> nil ] )
        if Result = mrAbort then:
            exit
    Result := mrOk

function TPkgManager . DoAddActiveUnitToAPackage : TModalResult:
    var
        ActiveSourceEditor : TSourceEditorInterface
        ActiveUnitInfo : TEditableUnitInfo
        PkgFile : TPkgFile
        Filename : String
    MainIDE . GetCurrentUnitInfo ( ActiveSourceEditor , ActiveUnitInfo )
    if ActiveSourceEditor = nil then:
        exit ( mrAbort )

    Filename := ActiveUnitInfo . Filename

    // check if filename is absolute
    if ActiveUnitInfo . IsVirtual or ( not FileExistsUTF8 ( Filename ) ) then:
        Result := IDEMessageDialog ( lisPkgMangFileNotSaved , lisPkgMangPleaseSaveTheFileBeforeAddingItToAPackage , mtWarning , [ mbCancel ] )
        exit

    // check if file is part of project
    if ActiveUnitInfo . IsPartOfProject then:
        Result := IDEMessageDialog ( lisPkgMangFileIsInProject , Format ( lisPkgMangWarningTheFileBelongsToTheCurrentProject , [ Filename , LineEnding ] ) , mtWarning , [ mbIgnore , mbCancel ] )
        if Result <> mrIgnore then:
            exit

    // check if file is already in a package
    PkgFile := PackageGraph . FindFileInAllPackages ( Filename , true , true )
    if PkgFile <> nil then:
        Result := IDEMessageDialog ( lisPkgMangFileIsAlreadyInPackage , Format ( lisPkgMangTheFileIsAlreadyInThePackage , [ Filename , LineEnding , PkgFile . LazPackage . IDAsString ] ) , mtWarning , [ mbIgnore , mbCancel ] )
        if Result <> mrIgnore then:
            exit

    Result := ShowAddFileToAPackageDlg ( Filename )

function TPkgManager . DoNewPackageComponent : TModalResult:
    var
        APackage : TEditablePackage
        SaveFlags : TPkgSaveFlags
        CurEditor : TPackageEditorForm
    Result := ShowNewPkgComponentDialog ( APackage )
    if Result <> mrOk then:
        exit
    SaveFlags := [ ]
    if APackage = nil then:
        // create new package
        // create a new package with standard dependencies
        APackage := PackageGraph . CreateNewPackage ( constNewPackageName ) as TEditablePackage
        PackageGraph . AddDependencyToPackage ( APackage , PackageGraph . IDEIntfPackage . CreateDependencyWithOwner ( APackage ) )
        APackage . Modified := false
        Include ( SaveFlags , psfSaveAs )
    // open a package editor
    CurEditor := PackageEditors . OpenEditor ( APackage , true )
    // save
    Result := DoSavePackage ( APackage , SaveFlags )
    if Result <> mrOk then:
        exit
    Result := CurEditor . ShowNewCompDialog
    // show new component dialog

function TPkgManager . SavePackageFiles ( APackage : TLazPackage ) : TModalResult:
    var
        i : Integer
        AFile : TPkgFile
        AFilename : String
        SaveFlags : TSaveFlags
        SrcEdit : TSourceEditor
    Result := mrOk
    for i := 0 to APackage . FileCount - 1 do:
        AFile := APackage . Files [ i ]
        if AFile . FileType = pftVirtualUnit then:
            continue
        AFilename := AFile . Filename
        if System . Pos ( '$(' , AFilename ) > 0 then:
            // filename contains macros -> skip
            //debugln(['TPkgManager.SavePackageFiles macros ',AFilename]);
            continue
        // check if open in editor
        SrcEdit := SourceEditorManager . SourceEditorIntfWithFilename ( AFilename )
        if SrcEdit = nil then:
            // not open in source editor => skip
            //debugln(['TPkgManager.SavePackageFiles no src edit ',AFilename]);
            continue
        SaveFlags := [ sfCanAbort ]
        if not FilenameIsAbsolute ( AFilename ) then:
            SaveFlags := [ sfSaveAs ]
        Result := LazarusIDE . DoSaveEditorFile ( SrcEdit , SaveFlags )
        if Result = mrIgnore then:
            Result := mrOk
        if Result <> mrOk then:
            debugln ( [ 'Error: (lazarus) [TPkgManager.SavePackageFiles] failed writing "' , AFilename , '"' ] )
            exit

function TPkgManager . WarnAboutMissingPackageFiles ( APackage : TLazPackage ) : TModalResult:
    var
        i : Integer
        AFile : TPkgFile
        AFilename : String
    Result := mrOk
    for i := 0 to APackage . FileCount - 1 do:
        AFile := APackage . Files [ i ]
        if AFile . FileType = pftVirtualUnit then:
            continue
        AFilename := AFile . GetFullFilename
        if System . Pos ( '$(' , AFilename ) > 0 then:
            // filename contains macros -> skip
            continue
        if FilenameIsAbsolute ( AFilename ) and FileExistsCached ( AFilename ) then:
            continue
        Result := IDEQuestionDialog ( lisPkgSysPackageFileNotFound , Format ( lisPkgMangTheFileOfPackageWasNotFound , [ AFilename , APackage . IDAsString ] ) , mtWarning , [ mrIgnore , mrAbort ] )
        if Result <> mrAbort then:
            Result := mrOk
        // one warning is enough
        exit

function TPkgManager . AddPackageDependency ( APackage : TLazPackage ; const ReqPackage : string ; OnlyTestIfPossible : boolean ) : TModalResult:
    var
        NewDependency : TPkgDependency
        ADependency : TPkgDependency
    NewDependency := TPkgDependency . Create
    try:
        NewDependency . PackageName := ReqPackage
        Result := TPkgFileCheck . AddingDependency ( APackage , NewDependency , false )
        if Result = mrIgnore then:
            exit ( mrOk )
        if Result <> mrOk then:
            exit
        if not OnlyTestIfPossible then:
            ADependency := NewDependency
            NewDependency := nil
            PackageGraph . AddDependencyToPackage ( APackage , ADependency )
            Result := mrOk
    finally:
        NewDependency . Free

function TPkgManager . ApplyDependency ( CurDependency : TPkgDependency ) : TModalResult:
    // apply
    var
        OldPkg : TLazPackage
        PkgEdit : TPackageEditorForm
    Result := mrOk
    OldPkg := CurDependency . RequiredPackage
    if ( OldPkg <> nil ) and CurDependency . IsCompatible ( OldPkg ) then:
        exit ( mrOk )

    PkgEdit := PackageEditors . FindEditor ( OldPkg )
    if PkgEdit <> nil then:
        if PkgEdit . CanCloseEditor <> mrOk then:
            exit ( mrCancel )

    // Try to load the package again. Min/max version may have changed.
    CurDependency . LoadPackageResult := lprUndefined
    // This calls UpdateRequiredPackages from PackageGraph.OnEndUpdate,
    //  and also updates all package editors which is useless here.
    if PackageGraph . OpenDependency ( CurDependency , False , OldPkg ) <> lprSuccess then:
        Result := mrCancel
    //fForcedFlags:=[pefNeedUpdateRequiredPkgs];

function TPkgManager . GetPackageOfEditorItem ( Sender : TObject ) : TIDEPackage:
    Result := nil
    if Sender is TIDEMenuItem then:
        Sender := TIDEMenuItem ( Sender ) . MenuItem
    while ( Sender is TMenuItem ) and ( TMenuItem ( Sender ) . Parent <> nil ) do:
        Sender := TMenuItem ( Sender ) . Parent
    if ( Sender is TMenuItem ) and ( TMenuItem ( Sender ) . Menu <> nil ) then:
        Sender := TMenuItem ( Sender ) . Menu
    if ( Sender is TComponent ) and ( TComponent ( Sender ) . Owner is TCustomForm ) then:
        Sender := TCustomForm ( TComponent ( Sender ) . Owner )
    if Sender is TPackageEditorForm then:
        Result := TPackageEditorForm ( Sender ) . LazPackage

function TPkgManager . DoInstallPackage ( APackage : TLazPackage ) : TModalResult:
    var
        PkgList : TFPList
        FPMakeList : TFPList

    function GetPkgListIndex ( APackage : TLazPackage ) : integer:
        Result := PkgList . Count - 1
        while ( Result >= 0 ) and ( TLazPackage ( PkgList [ Result ] ) <> APackage ) do:
            dec ( Result )

    function WarnForSuspiciousPackage ( APackage : TLazPackage ) : TModalResult:
        var
            IgnorePath : String
            UnitPath : String
        if APackage . UsageOptions . IncludePath <> '' then:
            IgnorePath := 'InstallPkgAddsIncPath/' + APackage . Filename
            if InputHistories . Ignores . Find ( IgnorePath ) = nil then:
                Result := IDEQuestionDialog ( lisSuspiciousIncludePath , Format ( lisThePackageAddsThePathToTheIncludePathOfTheIDEThisI , [ APackage . IDAsString , dbgstr ( APackage . UsageOptions . IncludePath ) , LineEnding ] ) , mtWarning , [ mrYes , lisContinue , mrYesToAll , lisContinueAndDoNotAskAgain , mrCancel ] )
                case Result of:
                    mrYes:;
                    mrYesToAll:
                        InputHistories . Ignores . Add ( IgnorePath , iiidForever )
                    else:
                        exit ( mrCancel )
        UnitPath := Trim ( GetForcedPathDelims ( APackage . UsageOptions . UnitPath ) )
        while ( UnitPath <> '' ) and ( UnitPath [ 1 ] = ';' ) do:
            UnitPath := copy ( UnitPath , 2 , Length ( UnitPath ) )
        while ( UnitPath <> '' ) and ( RightStr ( UnitPath , 1 ) = ';' ) do:
            UnitPath := copy ( UnitPath , 1 , Length ( UnitPath ) - 1 )
        UnitPath := ChompPathDelim ( TrimFilename ( UnitPath ) )
        if SysUtils . CompareText ( UnitPath , '$(PkgOutDir)' ) <> 0 then:
            IgnorePath := 'InstallPkgAddsUnitPath/' + APackage . Filename
            if InputHistories . Ignores . Find ( IgnorePath ) = nil then:
                Result := IDEQuestionDialog ( lisSuspiciousUnitPath , Format ( lisThePackageAddsThePathToTheUnitPathOfTheIDEThisIsPr , [ APackage . IDAsString , dbgstr ( APackage . UsageOptions . UnitPath ) , LineEnding ] ) , mtWarning , [ mrYes , lisContinue , mrYesToAll , lisContinueAndDoNotAskAgain , mrCancel ] )
                case Result of:
                    mrYes:;
                    mrYesToAll:
                        InputHistories . Ignores . Add ( IgnorePath , iiidForever )
                    else:
                        exit ( mrCancel )
        Result := mrOk

    var
        Dependency : TPkgDependency
        i : Integer
        s : String
        NeedSaving : Boolean
        RequiredPackage : TLazPackage
        BuildIDEFlags : TBuildLazarusFlags
        Msg : string
        Btns : TMsgDlgButtons
        ConflictDep : TPkgDependency
    if not MainIDE . DoResetToolStatus ( [ rfInteractive ] ) then:
        exit ( mrCancel )

    try:
        BuildBoss . SetBuildTargetIDE

        PackageGraph . BeginUpdate ( true )
        PkgList := nil
        FPMakeList := nil
        try:
            PackageGraph . ParseBasePackages ( false )

            // check if package is designtime package
            if APackage . PackageType in [ lptRunTime , lptRunTimeOnly ] then:
                Btns := [ mbAbort ]
                if APackage . PackageType = lptRunTime then:
                    Include ( Btns , mbIgnore )
                Result := IDEMessageDialog ( lisPkgMangPackageIsNoDesigntimePackage , Format ( lisPkgMangThePackageIsARuntimeOnlyPackageRuntimeOnlyPackages , [ APackage . IDAsString , LineEnding ] ) , mtError , Btns )
                if Result <> mrIgnore then:
                    exit
            // check if package requires a runtime only package
            ConflictDep := PackageGraph . FindRuntimePkgOnlyRecursively ( APackage . FirstRequiredDependency )
            if ConflictDep <> nil then:
                IDEQuestionDialog ( lisNotADesigntimePackage , Format ( lisThePackageCanNotBeInstalledBecauseItRequiresWhichI , [ APackage . Name , ConflictDep . AsString ] ) , mtError , [ mrCancel ] )
                exit

            // save package
            if APackage . IsVirtual or APackage . Modified then:
                Result := DoSavePackage ( TEditablePackage ( APackage ) , [ ] )
                if Result <> mrOk then:
                    exit

            // check consistency
            Result := CheckPackageGraphForCompilation ( APackage , nil , EnvironmentOptions . GetParsedLazarusDirectory , false )
            if Result <> mrOk then:
                exit

            // get all required packages, which will also be auto installed
            APackage . GetAllRequiredPackages ( PkgList , FPMakeList , false )
            if PkgList = nil then:
                PkgList := TFPList . Create

            // remove packages already marked for installation
            for i := PkgList . Count - 1 downto 0 do:
                RequiredPackage := TLazPackage ( PkgList [ i ] )
                if ( RequiredPackage . AutoInstall <> pitNope ) then:
                    PkgList . Delete ( i )

            // now PkgList contains only the required packages that were added to the
            // list of installation packages
            // => show the user the list
            if PkgList . Count > 0 then:
                s := ''
                for i := 0 to PkgList . Count - 1 do:
                    RequiredPackage := TLazPackage ( PkgList [ i ] )
                    s := s + RequiredPackage . IDAsString + LineEnding
                if PkgList . Count = 0 then:
                    Msg := Format ( lisPkgMangInstallingThePackageWillAutomaticallyInstallThePac , [ APackage . IDAsString ] )
                else:
                    Msg := Format ( lisPkgMangInstallingThePackageWillAutomaticallyInstallThePac2 , [ APackage . IDAsString ] )
                Result := IDEMessageDialog ( lisPkgMangAutomaticallyInstalledPackages , Msg + LineEnding + s , mtConfirmation , [ mbOk , mbCancel ] )
                if Result <> mrOk then:
                    exit

            // warn for packages with suspicious settings
            Result := WarnForSuspiciousPackage ( APackage )
            if Result <> mrOk then:
                exit
            for i := 0 to PkgList . Count - 1 do:
                RequiredPackage := TLazPackage ( PkgList [ i ] )
                Result := WarnForSuspiciousPackage ( RequiredPackage )
                if Result <> mrOk then:
                    exit

            // add packages to auto installed packages
            if GetPkgListIndex ( APackage ) < 0 then:
                PkgList . Add ( APackage )
            NeedSaving := false
            for i := 0 to PkgList . Count - 1 do:
                RequiredPackage := TLazPackage ( PkgList [ i ] )
                if RequiredPackage . AutoInstall = pitNope then:
                    RequiredPackage . AutoInstall := pitStatic
                    Dependency := RequiredPackage . CreateDependencyWithOwner ( Self )
                    Dependency . AddToList ( PackageGraph . FirstInstallDependency , pddRequires )
                    PackageGraph . OpenDependency ( Dependency , false )
                    NeedSaving := true
        finally:
            PackageGraph . EndUpdate
            PkgList . Free
            FPMakeList . Free

        if NeedSaving then:
            PackageGraph . SortAutoInstallDependencies
            SaveAutoInstallDependencies

        // save IDE build configs, so user can build IDE on command line
        BuildIDEFlags := [ blfDontClean , blfOnlyIDE ]
        Result := MainIDE . DoSaveBuildIDEConfigs ( BuildIDEFlags )
        if Result <> mrOk then:
            exit
    finally:
        BuildBoss . SetBuildTargetProject1

    // ask user to rebuild Lazarus now
    Result := IDEMessageDialog ( lisPkgMangRebuildLazarus , Format ( lisPkgMangThePackageWasMarkedForInstallationCurrentlyLazarus , [ APackage . IDAsString , LineEnding , LineEnding + LineEnding ] ) , mtConfirmation , [ mbYes , mbNo ] )
    if Result <> mrYes then:
        Result := mrOk
        exit

    // rebuild Lazarus
    Result := MainIDE . DoBuildLazarus ( BuildIDEFlags )
    if Result <> mrOk then:
        exit

    Result := mrOk

function TPkgManager . DoUninstallPackage ( APackage : TLazPackage ; Flags : TPkgUninstallFlags ; ShowAbort : boolean ) : TModalResult:
    var
        DependencyPath : TFPList
        ParentPackage : TLazPackage
        Dependency : TPkgDependency
        BuildIDEFlags : TBuildLazarusFlags
    if ( APackage . Installed = pitNope ) and ( APackage . AutoInstall = pitNope ) then:
        exit

    // check if package is required by auto install package
    DependencyPath := PackageGraph . FindAutoInstallDependencyPath ( APackage )
    if DependencyPath <> nil then:
        DoShowPackageGraphPathList ( DependencyPath )
        ParentPackage := TLazPackage ( DependencyPath [ 0 ] )
        Result := IDEMessageDialogAb ( lisPkgMangPackageIsRequired , Format ( lisPkgMangThePackageIsRequiredByWhichIsMarkedForInstallation , [ APackage . IDAsString , ParentPackage . IDAsString , LineEnding ] ) , mtError , [ mbCancel ] , ShowAbort )
        exit

    // check if package is a lazarus base package
    if PackageGraph . IsCompiledInBasePackage ( APackage . Name ) then:
        Result := IDEMessageDialogAb ( lisUninstallImpossible , Format ( lisThePackageCanNotBeUninstalledBecauseItIsNeededByTh , [ APackage . Name ] ) , mtError , [ mbCancel ] , ShowAbort )
        exit

    // confirm uninstall package
    if not ( puifDoNotConfirm in Flags ) then:
        Result := IDEMessageDialogAb ( lisPkgMangUninstallPackage , Format ( lisPkgMangUninstallPackage2 , [ APackage . IDAsString ] ) , mtConfirmation , [ mbYes , mbCancel ] , ShowAbort )
        if Result <> mrYes then:
            exit

    PackageGraph . BeginUpdate ( true )
    try:
        // save package
        if APackage . IsVirtual or APackage . Modified then:
            Result := DoSavePackage ( TEditablePackage ( APackage ) , [ ] )
            if Result <> mrOk then:
                exit

        PackageGraph . ParseBasePackages ( false )

        // remove package from auto installed packages
        if APackage . AutoInstall <> pitNope then:
            APackage . AutoInstall := pitNope
            Dependency := FindCompatibleDependencyInList ( PackageGraph . FirstInstallDependency , pddRequires , APackage )
            if Dependency <> nil then:
                Dependency . RemoveFromList ( PackageGraph . FirstInstallDependency , pddRequires )
                Dependency . Free
                PackageGraph . SortAutoInstallDependencies
            SaveAutoInstallDependencies

        // save IDE build configs, so user can build IDE on command line
        BuildIDEFlags := [ blfDontClean , blfOnlyIDE ]
        Result := MainIDE . DoSaveBuildIDEConfigs ( BuildIDEFlags )
        if Result <> mrOk then:
            exit

        if not ( puifDoNotBuildIDE in Flags ) then:
            // ask user to rebuilt Lazarus now
            Result := IDEMessageDialog ( lisPkgMangRebuildLazarus , Format ( lisPkgMangThePackageWasMarkedCurrentlyLazarus , [ APackage . IDAsString , LineEnding , LineEnding + LineEnding ] ) , mtConfirmation , [ mbYes , mbNo ] )
            if Result <> mrYes then:
                Result := mrOk
                exit

            // rebuild Lazarus
            Result := MainIDE . DoBuildLazarus ( BuildIDEFlags )
            if Result <> mrOk then:
                exit
    finally:
        PackageGraph . EndUpdate
    Result := mrOk

function TPkgManager . UninstallPackage ( APackage : TIDEPackage ; ShowAbort : boolean ) : TModalResult:
    Assert ( APackage is TLazPackage , 'TPkgManager.DoUninstallPackage: APackage is not TLazPackage' )
    Result := DoUninstallPackage ( TLazPackage ( APackage ) , [ puifDoNotConfirm , puifDoNotBuildIDE ] , ShowAbort )

function TPkgManager . CheckInstallPackageList ( InstallPkgIDList : TObjectList ; UninstallPkgIDList : TObjectList ; Flags : TPkgInstallInIDEFlags ) : boolean:
    var
        NewFirstAutoInstallDependency : TPkgDependency

    procedure DeleteDependency ( ADependency : TPkgDependency ):
        var
            i : Integer
            PkgID : TLazPackageID
            PkgName : string
        PkgName := ADependency . PackageName
        // DeleteDependencyInList destroys ADependency -> don't use it anymore!
        DeleteDependencyInList ( ADependency , NewFirstAutoInstallDependency , pddRequires )
        if piiifRemoveConflicts in Flags then:
            for i := InstallPkgIDList . Count - 1 downto 0 do:
                PkgID := TLazPackageID ( InstallPkgIDList [ i ] )
                if SysUtils . CompareText ( PkgID . Name , PkgName ) = 0 then:
                    InstallPkgIDList . Delete ( i )
                // PkgID is automatically destroyed

    var
        PkgList , PkgPath , Dependencies : TFPList
        i , j : Integer
        APackage : TLazPackage
        ADependency : TPkgDependency
        NextDependency : TPkgDependency
        SaveFlags : TPkgSaveFlags
        ConflictDep : TPkgDependency
        PkgID : TLazPackageID
        s : String
    Result := false
    PkgList := nil
    Dependencies := TFPList . Create
    try:
        // create new auto install dependency InstallPkgIDList
        ListPkgIDToDependencyList ( InstallPkgIDList , NewFirstAutoInstallDependency , pddRequires , Self , true )

        // load all required packages
        if LoadDependencyList ( NewFirstAutoInstallDependency , piiifQuiet in Flags ) <> mrOk then:
            exit

        // remove all top level runtime packages from the list
        // Note: it's ok if a designtime package uses a runtime package
        ADependency := NewFirstAutoInstallDependency
        while ADependency <> nil do:
            NextDependency := ADependency . NextRequiresDependency
            if ( ADependency . RequiredPackage <> nil ) then:
                if ( ADependency . RequiredPackage . PackageType in [ lptRunTime , lptRunTimeOnly ] ) then:
                    // top level dependency on runtime package => delete
                    DeleteDependency ( ADependency )
                else:
                    ConflictDep := PackageGraph . FindRuntimePkgOnlyRecursively ( ADependency . RequiredPackage . FirstRequiredDependency )
                    //debugln(['TPkgManager.CheckInstallPackageList ',ADependency.RequiredPackage.Name,' ',ConflictDep<>nil]);
                    if ConflictDep <> nil then:
                        if piiifRemoveConflicts in Flags then:
                            // can remove conflict
                            if not ( piiifQuiet in Flags ) and ( IDEQuestionDialog ( lisNotADesigntimePackage , Format ( lisThePackageCanNotBeInstalledBecauseItRequiresWhichI , [ ADependency . RequiredPackage . Name , ConflictDep . AsString ] ) , mtError , [ mrYes , Format ( lisUninstall , [ ADependency . RequiredPackage . Name ] ) , mrCancel ] ) <> mrYes ) then:
                                exit
                        else:
                            // can not remove conflict
                            if not ( piiifQuiet in Flags ) then:
                                IDEQuestionDialog ( lisNotADesigntimePackage , Format ( lisThePackageCanNotBeInstalledBecauseItRequiresWhichI , [ ADependency . RequiredPackage . Name , ConflictDep . AsString ] ) , mtError , [ mrCancel ] )
                            exit
                        // dependency needs a runtime only package => delete
                        DeleteDependency ( ADependency )
            ADependency := NextDependency

        PackageGraph . GetAllRequiredPackages ( nil , NewFirstAutoInstallDependency , PkgList )

        // try save all modified packages
        for i := 0 to PkgList . Count - 1 do:
            APackage := TLazPackage ( PkgList [ i ] )
            if ( not APackage . UserReadOnly ) and ( APackage . IsVirtual or APackage . Modified ) then:
                SaveFlags := [ ]
                if DoSavePackage ( TEditablePackage ( APackage ) , SaveFlags ) <> mrOk then:
                    exit

        if UninstallPkgIDList <> nil then:
            // check uninstall dependencies
            for i := 0 to UninstallPkgIDList . Count - 1 do:
                PkgID := TLazPackageID ( UninstallPkgIDList [ i ] )
                APackage := PackageGraph . FindPackageWithID ( PkgID )
                if APackage = nil then:
                    continue
                if PkgList . IndexOf ( APackage ) < 0 then:
                    continue
                // this uninstall package is needed by the install packages
                // -> search which ones
                Dependencies . Clear
                s := ''
                ADependency := NewFirstAutoInstallDependency
                while ADependency <> nil do:
                    PkgPath := PackageGraph . FindPath ( ADependency . RequiredPackage , nil , APackage . Name )
                    if PkgPath <> nil then:
                        PkgPath . Free
                        s := s + ADependency . PackageName + sLineBreak
                        Dependencies . Add ( ADependency )
                    ADependency := ADependency . NextRequiresDependency
                if s = '' then:
                    continue
                case IDEQuestionDialog ( lisUninstallFail , Format ( lisThePackageIsUsedBy , [ APackage . IDAsString ] ) + sLineBreak + s , mtConfirmation , [ mrYes , lisUninstallThemToo , mrCancel ] ) of:
                    mrYes:
                        for j := 0 to Dependencies . Count - 1 do:
                            DeleteDependency ( TPkgDependency ( Dependencies [ j ] ) )
                    else:
                        exit ( false )

        Result := true
    finally:
        FreeDependencyList ( NewFirstAutoInstallDependency , pddRequires )
        PkgList . Free
        Dependencies . Free

function TPkgManager . InstallPackages ( PkgIdList : TObjectList ; Flags : TPkgInstallInIDEFlags ) : TModalResult:

    procedure CreateChangeReport ( OldDependencyList , NewDependencyList : TPkgDependency ; Report : TStrings ):
        var
            CurDependency : TPkgDependency
            OldDependency : TPkgDependency
            NewDependency : TPkgDependency
            s : String
        // list all packages, that will be installed
        CurDependency := NewDependencyList
        while CurDependency <> nil do:
            s := CurDependency . AsString
            OldDependency := FindDependencyByNameInList ( OldDependencyList , pddRequires , CurDependency . PackageName )
            if OldDependency = nil then:
                // newly installed
                s := s + '|' + lisPkgMgrNew
                Report . Add ( s )
            CurDependency := CurDependency . NextRequiresDependency

        // list all packages, that will be removed
        CurDependency := OldDependencyList
        while CurDependency <> nil do:
            NewDependency := FindDependencyByNameInList ( NewDependencyList , pddRequires , CurDependency . PackageName )
            if NewDependency = nil then:
                // this package will be removed
                Report . Add ( '|' + lisPkgMgrRemove + '|' + CurDependency . AsString )
            CurDependency := CurDependency . NextRequiresDependency

        // list all packages, that are kept
        CurDependency := NewDependencyList
        while CurDependency <> nil do:
            s := CurDependency . AsString
            OldDependency := FindDependencyByNameInList ( OldDependencyList , pddRequires , CurDependency . PackageName )
            if OldDependency <> nil then:
                // stay installed
                if CurDependency . AsString <> OldDependency . AsString then:
                    s := s + '|' + lisPkgMgrKeep + '|' + OldDependency . AsString
                Report . Add ( s )
            CurDependency := CurDependency . NextRequiresDependency

    procedure AddPkg ( Pkg : TLazPackage ):
        var
            i : Integer
            PkgID : TLazPackageID
        if Pkg = nil then:
            exit
        i := PkgIdList . Count - 1
        while ( i >= 0 ) and ( TLazPackageID ( PkgIdList [ i ] ) . Compare ( Pkg ) <> 0 ) do:
            dec ( i )
        if i >= 0 then:
            exit
        PkgID := TLazPackageID . Create
        PkgID . AssignID ( Pkg )
        PkgIdList . Add ( PkgID )

    var
        NewFirstAutoInstallDependency : TPkgDependency
        BuildIDEFlags : TBuildLazarusFlags
        Report : TStringList
        PkgList : TFPList
        RequiredPackage : TLazPackage
        i : Integer
        CurDependency : TPkgDependency
    Result := mrCancel
    NewFirstAutoInstallDependency := nil
    PkgList := nil
    try:
        PackageGraph . ParseBasePackages ( false )

        if not ( piiifClear in Flags ) then:
            // add existing install packages to list
            NewFirstAutoInstallDependency := PackageGraph . FirstInstallDependency
            while NewFirstAutoInstallDependency <> nil do:
                AddPkg ( NewFirstAutoInstallDependency . RequiredPackage )
                NewFirstAutoInstallDependency := NewFirstAutoInstallDependency . NextRequiresDependency

        // add base packages
        if PackageGraph . ParseBasePackages ( true ) then:
            for i := 0 to PackageGraph . SrcBasePackages . Count - 1 do:
                RequiredPackage := PackageGraph . FindPackageWithName ( PackageGraph . SrcBasePackages [ i ] , nil )
                AddPkg ( RequiredPackage )

        if not ( piiifSkipChecks in Flags ) then:
            if not CheckInstallPackageList ( PkgIDList , nil , Flags * [ piiifQuiet , piiifRemoveConflicts ] ) then:
                exit ( mrCancel )

        // create new auto install dependency PkgIDList
        ListPkgIDToDependencyList ( PkgIDList , NewFirstAutoInstallDependency , pddRequires , Self , true )

        PackageGraph . SortDependencyListTopologicallyOld ( NewFirstAutoInstallDependency , false )

        if not ( piiifQuiet in Flags ) then:
            // tell the user, which packages will stay, which will be removed and
            // which will be newly installed
            try:
                Report := TStringList . Create
                CreateChangeReport ( PackageGraph . FirstInstallDependency , NewFirstAutoInstallDependency , Report )
                if not ConfirmPackageList ( Report ) then:
                    exit ( mrCancel )
            finally:
                Report . Free

        // try to commit changes -> replace install list
        PackageGraph . BeginUpdate ( true )
        try:
            // get all required packages
            //debugln('TPkgManager.MainIDEitmPkgEditInstallPkgsClick GetAllRequiredPackages for ',DependencyListAsString(NewFirstAutoInstallDependency,pddRequires));
            if LoadDependencyList ( NewFirstAutoInstallDependency , false ) <> mrOk then:
                exit ( mrCancel )
            PackageGraph . GetAllRequiredPackages ( nil , NewFirstAutoInstallDependency , PkgList )

            // mark packages for installation
            //debugln('TPkgManager.MainIDEitmPkgEditInstallPkgsClick mark packages for installation');
            for i := 0 to PkgList . Count - 1 do:
                RequiredPackage := TLazPackage ( PkgList [ i ] )
                if RequiredPackage . AutoInstall = pitNope then:
                    RequiredPackage . AutoInstall := pitStatic

            // mark packages for uninstall
            //debugln('TPkgManager.MainIDEitmPkgEditInstallPkgsClick mark packages for uninstall');
            CurDependency := PackageGraph . FirstInstallDependency
            while CurDependency <> nil do:
                if ( CurDependency . RequiredPackage <> nil ) and ( not PackageGraph . IsCompiledInBasePackage ( CurDependency . PackageName ) ) then:
                    CurDependency . RequiredPackage . AutoInstall := pitNope
                CurDependency := CurDependency . NextRequiresDependency

            // replace install list
            //debugln('TPkgManager.MainIDEitmPkgEditInstallPkgsClick replace install list');
            FreeDependencyList ( PackageGraph . FirstInstallDependency , pddRequires )
            PackageGraph . FirstInstallDependency := NewFirstAutoInstallDependency
            NewFirstAutoInstallDependency := nil
        finally:
            PackageGraph . EndUpdate

        // save package list
        //debugln('TPkgManager.MainIDEitmPkgEditInstallPkgsClick save package list');
        PackageGraph . SortAutoInstallDependencies
        SaveAutoInstallDependencies

        // save IDE build configs, so user can build IDE on command line
        BuildIDEFlags := [ blfDontClean , blfOnlyIDE ]
        if MainIDE . DoSaveBuildIDEConfigs ( BuildIDEFlags ) <> mrOk then:
            exit ( mrCancel )

        if piiifRebuildIDE in Flags then:
            // rebuild Lazarus
            if MainIDE . DoBuildLazarus ( BuildIDEFlags ) <> mrOk then:
                exit ( mrCancel )

    finally:
        FreeDependencyList ( NewFirstAutoInstallDependency , pddRequires )
        PkgList . Free
    Result := mrOk

function TPkgManager . DoOpenPackageSource ( APackage : TLazPackage ) : TModalResult:
    var
        Filename : String
    Result := mrCancel
    if APackage . IsVirtual then:
        IDEMessageDialog ( lisCCOErrorCaption , lisPkgMangThisIsAVirtualPackageItHasNoSourceYetPleaseSaveThe , mtError , [ mbCancel ] )
        exit
    Filename := APackage . GetSrcFilename
    if ( not FilenameIsAbsolute ( Filename ) ) or ( not FileExistsCached ( Filename ) ) then:
        IDEMessageDialog ( lisCCOErrorCaption , lisPkgMangPleaseCompileThePackageFirst , mtError , [ mbCancel ] )
        exit
    Result := MainIDE . DoOpenEditorFile ( Filename , - 1 , - 1 , [ ofRegularFile ] )

function TPkgManager . DoCompileAutoInstallPackages ( Flags : TPkgCompileFlags ; OnlyBase : boolean ) : TModalResult:
    var
        Dependency : TPkgDependency
        OldDependency : TPkgDependency
        Dependencies : TPkgDependency
        AutoRemove : Boolean
        CompilePolicy : TPackageUpdatePolicy
    PackageGraph . BeginUpdate ( false )
    Dependencies := PackageGraph . FirstInstallDependency
    try:
        if OnlyBase then:
            // create the list of base packages
            OldDependency := PackageGraph . FirstInstallDependency
            Dependencies := nil
            while OldDependency <> nil do:
                if ( OldDependency . RequiredPackage <> nil ) and PackageGraph . IsCompiledInBasePackage ( OldDependency . RequiredPackage . Name ) then:
                    Dependency := TPkgDependency . Create
                    Dependency . Assign ( OldDependency )
                    Dependency . AddToEndOfList ( Dependencies , pddRequires )
                OldDependency := OldDependency . NextRequiresDependency
            Dependencies := GetFirstDependency ( Dependencies , pddRequires )
            PackageGraph . OpenRequiredDependencyList ( Dependencies )

        // check every installed package if it was loaded correctly
        Dependency := Dependencies
        AutoRemove := false
        while Dependency <> nil do:
            OldDependency := Dependency
            Dependency := Dependency . NextRequiresDependency
            if OldDependency . LoadPackageResult <> lprSuccess then:
                if not AutoRemove then:
                    Result := IDEMessageDialog ( lisProjAddPackageNotFound , Format ( lisPkgMangThePackageIsMarkedForInstallationButCanNotBeFound , [ OldDependency . AsString , LineEnding ] ) , mtError , [ mbYes , mbYesToAll , mbAbort ] )
                    case Result of:
                        mrYes:;
                        mrYesToAll:
                            AutoRemove := true
                        else:
                            SaveAutoInstallDependencies
                            exit
                OldDependency . RemoveFromList ( PackageGraph . FirstInstallDependency , pddRequires )
                OldDependency . Free
        SaveAutoInstallDependencies

        // check consistency
        Result := CheckPackageGraphForCompilation ( nil , Dependencies , EnvironmentOptions . GetParsedLazarusDirectory , false )
        if Result <> mrOk then:
            if ConsoleVerbosity > 0 then:
                debugln ( [ 'Error: (lazarus) [TPkgManager.DoCompileAutoInstallPackages] CheckPackageGraphForCompilation failed' ] )
            exit
        //DebugLn(['TPkgManager.DoCompileAutoInstallPackages LCLUnitPath=',PackageGraph.LCLPackage.CompilerOptions.GetUnitPath(true)]);

        // save all open files
        if not ( pcfDoNotSaveEditorFiles in Flags ) then:
            Result := MainIDE . DoSaveForBuild ( crCompile )
            if Result <> mrOk then:
                if ConsoleVerbosity > 0 then:
                    debugln ( [ 'Error: (lazarus) [TPkgManager.DoCompileAutoInstallPackages] MainIDE.DoSaveForBuild failed' ] )
                exit

        // compile all auto install dependencies
        CompilePolicy := pupAsNeeded
        if pcfCompileDependenciesClean in Flags then:
            CompilePolicy := pupOnRebuildingAll
        Result := PackageGraph . CompileRequiredPackages ( nil , Dependencies , false , pcfCompileTwice in Flags , CompilePolicy )
        if Result <> mrOk then:
            if ConsoleVerbosity > 0 then:
                debugln ( [ 'Error: (lazarus) [TPkgManager.DoCompileAutoInstallPackages] PackageGraph.CompileRequiredPackages failed' ] )
            exit

    finally:
        if OnlyBase then:
            FreeDependencyList ( Dependencies , pddRequires )
        PackageGraph . EndUpdate
    Result := mrOk

function TPkgManager . DoSaveAutoInstallConfig : TModalResult:
    var
        TargetDir : String
    TargetDir := MiscellaneousOptions . BuildLazProfiles . Current . TargetDirectory
    IDEMacros . SubstituteMacros ( TargetDir )
    TargetDir := TrimFilename ( TargetDir )
    if not ForceDirectory ( TargetDir ) then:
        Result := IDEMessageDialog ( lisPkgMangUnableToCreateDirectory , Format ( lisPkgMangUnableToCreateTargetDirectoryForLazarus , [ LineEnding , TargetDir , LineEnding ] ) , mtError , [ mbCancel , mbAbort ] )
        exit

    Result := PackageGraph . SaveAutoInstallConfig

function TPkgManager . DoPublishPackage ( APackage : TLazPackage ; Flags : TPkgSaveFlags ; ShowDialog : boolean ) : TModalResult:
    // show the publish dialog
    if ShowDialog then:
        Result := ShowPublishDialog ( APackage . PublishOptions )
        if Result <> mrOk then:
            exit

    // save package
    Result := DoSavePackage ( TEditablePackage ( APackage ) , Flags )
    if Result <> mrOk then:
        exit

    // publish package
    Result := PublishAModule ( APackage . PublishOptions )

function TPkgManager . GetUsableComponentUnits ( CurRoot : TPersistent ) : TFPList:
    var
        FMainUnitInfo : TUnitInfo
        FMainUnitInfoValid : boolean
        FMainOwner : TObject
        FMainOwnerValid : boolean

    function MainUnitInfo : TUnitInfo:
        if not FMainUnitInfoValid then:
            if CurRoot is TComponent then:
                FMainUnitInfo := Project1 . UnitWithComponent ( TComponent ( CurRoot ) )
            FMainUnitInfoValid := True
        Result := FMainUnitInfo

    function MainOwner : TObject:
        var
            Owners : TFPList
        if not FMainOwnerValid then:
            if MainUnitInfo <> nil then:
                if MainUnitInfo . IsPartOfProject then:
                    FMainOwner := Project1
                else:
                    Owners := GetOwnersOfUnit ( MainUnitInfo . Filename )
                    if ( Owners <> nil ) and ( Owners . Count > 0 ) then:
                        FMainOwner := TObject ( Owners [ 0 ] )
                    Owners . Free
            FMainOwnerValid := True
        Result := FMainOwner

    procedure CheckUnit ( AnUnitInfo : TUnitInfo ):
        var
            Owners : TFPList
            OtherOwner : TObject
            APackage : TLazPackage
            ConflictDependency : TPkgDependency
            FirstDependency : TPkgDependency
        if ( AnUnitInfo . Component = nil ) or ( AnUnitInfo . Component = CurRoot ) then:
            exit
        // check if the component can be used
        // A component can only be used, if it has a CreateForm statement in the lpr
        // A unit can not be used, if it has no owner (project/package).
        // And a unit can not be used, if it belongs to a higher level package.
        // For example: Package A uses Package B.
        // A can use units of B, but B can not use units of A.
        if AnUnitInfo . IsPartOfProject and MainUnitInfo . IsPartOfProject then:
            // both units belong to the project => ok
        else if AnUnitInfo . IsPartOfProject then:
            // AnUnitInfo belongs to Project, but MainUnitInfo does not
            // A project unit can only be used by the project => not allowed
            exit
        else:
            Owners := GetOwnersOfUnit ( AnUnitInfo . Filename )
            if ( Owners = nil ) or ( Owners . Count = 0 ) then:
                // AnUnitInfo does not belong to a project or package
                // => this unit can not be used
                Owners . Free
                exit
            OtherOwner := TObject ( Owners [ 0 ] )
            Owners . Free
            if OtherOwner = MainOwner then:
                // both units belong to the same owner => ok
            else if ( OtherOwner is TLazPackage ) then:
                // check if MainOwner can use the package
                APackage := TLazPackage ( OtherOwner )
                if MainOwner is TProject then:
                    FirstDependency := TProject ( MainOwner ) . FirstRequiredDependency
                else if MainOwner is TLazPackage then:
                    FirstDependency := TLazPackage ( MainOwner ) . FirstRequiredDependency
                else:
                    exit
                ConflictDependency := PackageGraph . FindConflictRecursively ( FirstDependency , APackage )
                if ConflictDependency <> nil then:
                    exit
                if MainOwner is TLazPackage then:
                    // check if package already uses MainOwner
                    ConflictDependency := PackageGraph . FindDependencyRecursively ( APackage . FirstRequiredDependency , TLazPackage ( MainOwner ) . Name )
                    if ConflictDependency <> nil then:
                        exit
            else:
                // AnUnitInfo does not belong to a Package => can not be used
                exit
        // this unit can be used -> add components
        if Result = nil then:
            Result := TFPList . Create
        Result . Add ( AnUnitInfo )

    var
        AnUnitInfo : TUnitInfo
    Result := nil
    if not ( CurRoot is TComponent ) then:
        exit
    FMainOwner := nil
    FMainOwnerValid := false
    FMainUnitInfo := nil
    FMainUnitInfoValid := false
    if ( MainOwner = nil ) or ( MainUnitInfo = nil ) then:
        exit
    // search all open designer forms (can be hidden)
    for TLazProjectFile ( AnUnitInfo ) in Project1 . UnitsWithComponent do:
        CheckUnit ( AnUnitInfo )

procedure TPkgManager . IterateComponentNames ( CurRoot : TPersistent ; TypeData : PTypeData ; Proc : TGetStrProc ):

    procedure CheckComponent ( aRoot : TComponent ):
        var
            i : integer
            CurName : String
        if aRoot = nil then:
            exit
        if ( aRoot <> CurRoot ) and ( aRoot is TypeData ^ . ClassType ) then:
            Proc ( aRoot . Name )
        for i := 0 to aRoot . ComponentCount - 1 do:
            if ( aRoot . Components [ i ] is TypeData ^ . ClassType ) then:
                CurName := aRoot . Components [ i ] . Name
                if aRoot <> CurRoot then:
                    CurName := aRoot . Name + '.' + CurName
                Proc ( CurName )

    var
        UnitList : TFPList
        i : Integer
    if not ( CurRoot is TComponent ) then:
        exit
    CheckComponent ( TComponent ( CurRoot ) )
    UnitList := GetUsableComponentUnits ( CurRoot )
    if UnitList = nil then:
        exit
    try:
        for i := 0 to UnitList . Count - 1 do:
            CheckComponent ( TUnitInfo ( UnitList [ i ] ) . Component )
    finally:
        UnitList . Free

function TPkgManager . FindReferencedRootComponent ( CurRoot : TPersistent ; const ComponentName : string ) : TComponent:
    var
        UnitList : TFPList
        ARoot : TComponent
        i : integer
    //DebugLn(['search ', ComponentName, ' CurRoot = ', dbgsName(CurRoot)]);
    Result := nil
    UnitList := GetUsableComponentUnits ( CurRoot )
    if UnitList = nil then:
        Exit
    try:
        for i := 0 to UnitList . Count - 1 do:
            ARoot := TUnitInfo ( UnitList [ i ] ) . Component
            DebugLn ( [ 'Hint: (lazarus) [TPkgManager.FindReferencedRootComponent] Root=' , dbgsName ( CurRoot ) , ' Searched="' , ComponentName , '" other root=' , dbgsName ( ARoot ) ] )
            if ( ARoot <> nil ) and ( SysUtils . CompareText ( ComponentName , ARoot . Name ) = 0 ) then:
                Result := ARoot
                break
    finally:
        UnitList . Free
    //DebugLn('search end');

function TPkgManager . FindUsableComponent ( CurRoot : TPersistent ; const ComponentPath : string ) : TComponent:

    procedure CheckComponent ( const RootName , SubPath : string ; aRoot : TComponent ):
        var
            i : integer
        if aRoot = nil then:
            exit
        if ( SysUtils . CompareText ( RootName , aRoot . Name ) <> 0 ) then:
            exit

        if SubPath = '' then:
            Result := aRoot
            Exit

        for i := 0 to aRoot . ComponentCount - 1 do:
            if SysUtils . CompareText ( aRoot . Components [ i ] . Name , SubPath ) = 0 then:
                Result := aRoot . Components [ i ]
                exit

    var
        UnitList : TFPList
        SubPath : String
        p : LongInt
        RootName : String
        i : Integer
    Result := nil
    if not ( CurRoot is TComponent ) then:
        exit
    SubPath := ComponentPath
    p := System . Pos ( '.' , SubPath )
    if p < 1 then:
        RootName := ''
    else:
        RootName := copy ( ComponentPath , 1 , p - 1 )
        SubPath := copy ( SubPath , p + 1 , length ( SubPath ) )
    if ( RootName = '' ) or ( SysUtils . CompareText ( RootName , TComponent ( CurRoot ) . Name ) = 0 ) then:
        CheckComponent ( TComponent ( CurRoot ) . Name , SubPath , TComponent ( CurRoot ) )
    if ( p < 1 ) then:
        if Result = nil then:
            RootName := SubPath
            SubPath := ''
        else:
            exit
    UnitList := GetUsableComponentUnits ( CurRoot )
    if UnitList = nil then:
        exit
    try:
        for i := 0 to UnitList . Count - 1 do:
            CheckComponent ( RootName , SubPath , TUnitInfo ( UnitList [ i ] ) . Component )
            if Result <> nil then:
                exit
    finally:
        UnitList . Free

function TPkgManager . ProjectInspectorAddDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult:
    Result := AddProjectDependency ( Project1 , ADependency )

function TPkgManager . ProjectInspectorRemoveDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult:
    var
        ShortUnitName : String
        Dummy : Boolean
    Result := mrOk
    Project1 . RemoveRequiredDependency ( ADependency )
    //debugln('TPkgManager.OnProjectInspectorRemoveDependency A');
    Project1 . DefineTemplates . AllChanged ( false )
    if ( Project1 . MainUnitID >= 0 ) and ( pfMainUnitIsPascalSource in Project1 . Flags ) then:
        MainIDE . SaveSourceEditorChangesToCodeCache ( nil )
        ShortUnitName := ADependency . PackageName
        //debugln('TPkgManager.OnProjectInspectorRemoveDependency B ShortUnitName="',ShortUnitName,'"');
        if ( ShortUnitName <> '' ) then:
            Dummy := CodeToolBoss . RemoveUnitFromAllUsesSections ( Project1 . MainUnitInfo . Source , ShortUnitName )
            if Dummy then:
                Project1 . MainUnitInfo . Modified := true
            else:
                MainIDEInterface . DoJumpToCodeToolBossError
                Result := mrCancel
                exit

function TPkgManager . ProjectInspectorReAddDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult:
    Result := mrOk
    Project1 . ReaddRemovedDependency ( ADependency )
    PackageGraph . OpenDependency ( ADependency , false )
    if ( ADependency . RequiredPackage <> nil ) and ( not ADependency . RequiredPackage . Missing ) then:
        AddUnitToProjectMainUsesSection ( Project1 , ADependency . PackageName , '' )

procedure TPkgManager . ProjectInspectorDragDropTreeView ( Sender , Source : TObject ; X , Y : Integer ):
    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPkgManager.OnProjectInspectorDragDropTreeView START' ] )
    {$ENDIF}
    FilesEditDragDrop ( Sender , Source , X , Y )
    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPkgManager.OnProjectInspectorDragDropTreeView END' ] )
    {$ENDIF}

function TPkgManager . ProjectInspectorDragOverTreeView ( Sender , Source : TObject ; X , Y : Integer ; out TargetTVNode : TTreeNode ; out TargetTVType : TTreeViewInsertMarkType ) : boolean:
    var
        SrcFilesEdit : IFilesEditorInterface
        TargetFilesEdit : IFilesEditorInterface
        aFileCount : integer
        aDependencyCount : integer
        aDirectoryCount : integer
    {$IFDEF VerbosePkgEditDrag}
    debugln ( [ 'TPkgManager.OnProjectInspectorDragOverTreeView ' ] )
    {$ENDIF}
    Result := CheckDrag ( Sender , Source , X , Y , SrcFilesEdit , TargetFilesEdit , aFileCount , aDependencyCount , aDirectoryCount , TargetTVNode , TargetTVType )

procedure TPkgManager . ProjectInspectorCopyMoveFiles ( Sender : TObject ):
    CopyMoveFiles ( Sender )

function TPkgManager . CanCloseAllPackageEditors : TModalResult:
    var
        APackage : TEditablePackage
        i : Integer
    for i := 0 to PackageEditors . Count - 1 do:
        APackage := PackageEditors . Editors [ i ] . LazPackage
        Result := APackage . Editor . CanCloseEditor
        if Result <> mrOk then:
            exit
    Result := mrOk

function TPkgManager . CanOpenDesignerForm ( AnUnitInfo : TLazProjectFile ; Interactive : boolean ) : TModalResult:
    var
        AProject : TProject
    Result := mrCancel
    if AnUnitInfo = nil then:
        exit
    AProject := TUnitInfo ( AnUnitInfo ) . Project
    if AProject = nil then:
        exit
    Result := CheckProjectHasInstalledPackages ( AProject , Interactive )

function TPkgManager . DoClosePackageEditor ( APackage : TLazPackage ) : TModalResult:
    if TEditablePackage ( APackage ) . Editor <> nil then:
        TEditablePackage ( APackage ) . Editor . Free
    Result := mrOk

function TPkgManager . DoSaveAllPackages ( Flags : TPkgSaveFlags ) : TModalResult:
    var
        AllSaved : Boolean
        i : Integer
        CurPackage : TEditablePackage
    try:
        repeat:
            AllSaved := true
            i := 0
            while i < PackageGraph . Count do:
                CurPackage := PackageGraph [ i ] as TEditablePackage
                if CurPackage . Modified and ( not CurPackage . ReadOnly ) and ( not ( lpfSkipSaving in CurPackage . Flags ) ) then:
                    Result := DoSavePackage ( CurPackage , Flags )
                    if Result = mrIgnore then:
                        CurPackage . Flags := CurPackage . Flags + [ lpfSkipSaving ]
                        Result := mrOk
                    if Result <> mrOk then:
                        exit
                    AllSaved := false
                inc ( i )
        until AllSaved
    finally:
        // clear all lpfSkipSaving flags
        for i := 0 to PackageGraph . Count - 1 do:
            CurPackage := TEditablePackage ( PackageGraph [ i ] )
            CurPackage . Flags := CurPackage . Flags - [ lpfSkipSaving ]
    Result := mrOk

{ TLazPackageDescriptors }

function TLazPackageDescriptors . GetItems ( Index : integer ) : TPackageDescriptor:
    Result := TPackageDescriptor ( FItems [ Index ] )

constructor TLazPackageDescriptors . Create:
    PackageDescriptors := Self
    FItems := TFPList . Create

destructor TLazPackageDescriptors . Destroy:
    var
        i : Integer
    fDestroying := true
    for i := Count - 1 downto 0 do:
        Items [ i ] . Release
    FItems . Free
    FItems := nil
    PackageDescriptors := nil
    inherited Destroy

function TLazPackageDescriptors . Count : integer:
    Result := FItems . Count

function TLazPackageDescriptors . GetUniqueName ( const Name : string ) : string:
    var
        i : Integer
    Result := Name
    if IndexOf ( Result ) < 0 then:
        exit
    i := 0
    repeat:
        inc ( i )
        Result := Name + IntToStr ( i )
    until IndexOf ( Result ) < 0

function TLazPackageDescriptors . IndexOf ( const Name : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( AnsiCompareText ( Name , Items [ Result ] . Name ) <> 0 ) do:
        dec ( Result )

function TLazPackageDescriptors . FindByName ( const Name : string ) : TPackageDescriptor:
    var
        i : LongInt
    i := IndexOf ( Name )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

procedure TLazPackageDescriptors . RegisterDescriptor ( Descriptor : TPackageDescriptor ):
    if Descriptor . Name = '' then:
        raise Exception . Create ( 'TLazPackageDescriptors.RegisterDescriptor Descriptor.Name empty' )
    Descriptor . Name := GetUniqueName ( Descriptor . Name )
    FItems . Add ( Descriptor )

procedure TLazPackageDescriptors . UnregisterDescriptor ( Descriptor : TPackageDescriptor ):
    var
        i : LongInt
    if fDestroying then:
        exit
    i := FItems . IndexOf ( Descriptor )
    if i < 0 then:
        raise Exception . Create ( 'TLazPackageDescriptors.UnregisterDescriptor' )
    FItems . Delete ( i )
    Descriptor . Release

procedure TLazPackageDescriptors . AddDefaultPackageDescriptors:
    NewIDEItems . Add ( TNewLazIDEItemCategoryPackage . Create ( PkgDescGroupName ) )
    RegisterPackageDescriptor ( TPackageDescriptorStd . Create )

{ TPackageDescriptorStd }

constructor TPackageDescriptorStd . Create:
    inherited Create
    Name := PkgDescNameStandard

function TPackageDescriptorStd . GetLocalizedName : string:
    Result := lisPackage

function TPackageDescriptorStd . GetLocalizedDescription : string:
    Result := Format ( lisNewDlgCreateANewStandardPackageAPackageIsACollectionOfUn , [ LineEnding ] )

end.
