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
    Browser for packages, classes, methods, functions.
    Scope:
      Browse units of IDE, or a project or a package.
      Browse with required packages or without.
    Sort:
      Owner, unit, class, visibility, type (procedure, var, const, ...), identifier

  Notes:
    The codetools provides TCodeTree of every unit.

  ToDo:
    - pause
    - scan recently used packages
    - scan packages in global links
}
unit CodeBrowser

{$mode objfpc}
{$H+}
{$modeswitch typehelpers}

{off $DEFINE VerboseCodeBrowser}

interface

// RTL + FCL
// LCL
// CodeTools
// LazUtils
// IDEIntf
// IdeConfig
// IdeProject
// IdePackager
// IDE
uses Classes , SysUtils , Types , AVL_Tree , Forms , Controls , Graphics , Dialogs , Clipbrd , StdCtrls , ExtCtrls , ComCtrls , Buttons , Menus , HelpIntfs , BasicCodeTools , DefineTemplates , CodeTree , CodeCache , CodeToolManager , PascalParserTool , LinkScanner , FileProcs , CodeIndex , StdCodeTools , SourceLog , LazFileUtils , LazStringUtils , LazUTF8 , AvgLvlTree , IDEWindowIntf , SrcEditorIntf , IDEMsgIntf , IDEDialogs , LazConfigStorage , IDEHelpIntf , PackageIntf , IDECommands , LazIDEIntf , IDEExternToolIntf , ProjectIntf , IDEImagesIntf , DialogProcs , IDEOptionDefs , EnvironmentOpts , SearchPathProcs , Project , PackageSystem , PackageDefs , BasePkgManager , LazarusIDEStrConsts , etFPCMsgParser

type
    TCodeBrowserLevel = ( cblPackages , cblUnits , cblIdentifiers )

    TCodeBrowserTextFilter = ( cbtfBegins , cbtfContains )

const
    CodeBrowserLevelNames : array [ TCodeBrowserLevel ] of string = ( 'Packages' , 'Units' , 'Identifiers' )

    CodeBrowserTextFilterNames : array [ TCodeBrowserTextFilter ] of string = ( 'Begins' , 'Contains' )

    CodeBrowserIDEName = ' ' + 'Lazarus IDE'
    // Note: space is needed to avoid name clashing
    CodeBrowserProjectName = ' ' + 'Project'
    CodeBrowserHidden = ' '
    CodeBrowserMaxTVIdentifiers = 5000
    // the maximum amount of identifiers shown in the treeview

type

    { TCodeBrowserViewOptions }

    TCodeBrowserViewOptions = class:
        private
        FChangeStamp : integer
        FModified : boolean
        FScope : string
        FLevels : TStrings
        FShowEmptyNodes : boolean
        FShowPrivate : boolean
        FShowProtected : boolean
        FStoreWithRequiredPackages : boolean
        FWithRequiredPackages : boolean
        FLevelFilterText : array [ TCodeBrowserLevel ] of string
        FLevelFilterType : array [ TCodeBrowserLevel ] of TCodeBrowserTextFilter
        function GetLevelFilterText ( Level : TCodeBrowserLevel ) : string
        function GetLevelFilterType ( Level : TCodeBrowserLevel ) : TCodeBrowserTextFilter
        procedure SetLevelFilterText ( Level : TCodeBrowserLevel ; const AValue : string )
        procedure SetLevelFilterType ( Level : TCodeBrowserLevel ; const AValue : TCodeBrowserTextFilter )
        procedure SetModified ( const AValue : boolean )
        procedure SetScope ( const AValue : string )
        procedure SetLevels ( const AValue : TStrings )
        procedure SetShowEmptyNodes ( const AValue : boolean )
        procedure SetShowPrivate ( const AValue : boolean )
        procedure SetShowProtected ( const AValue : boolean )
        procedure SetStoreWithRequiredPackages ( const AValue : boolean )
        procedure SetWithRequiredPackages ( const AValue : boolean )
        procedure IncreaseChangeStamp
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure LoadFromConfig ( ConfigStore : TConfigStorage ; const Path : string )
        procedure SaveToConfig ( ConfigStore : TConfigStorage ; const Path : string )
        function HasLevel ( Level : TCodeBrowserLevel ) : boolean
        public
        property Scope : string read FScope write SetScope
        property WithRequiredPackages : boolean read FWithRequiredPackages write SetWithRequiredPackages
        property StoreWithRequiredPackages : boolean read FStoreWithRequiredPackages write SetStoreWithRequiredPackages
        property Levels : TStrings read FLevels write SetLevels
        property ShowPrivate : boolean read FShowPrivate write SetShowPrivate
        property ShowProtected : boolean read FShowProtected write SetShowProtected
        property ShowEmptyNodes : boolean read FShowEmptyNodes write SetShowEmptyNodes
        property LevelFilterText [ Level : TCodeBrowserLevel ] : string read GetLevelFilterText write SetLevelFilterText
        property LevelFilterType [ Level : TCodeBrowserLevel ] : TCodeBrowserTextFilter read GetLevelFilterType write SetLevelFilterType
        property Modified : boolean read FModified write SetModified
        property ChangeStamp : integer read FChangeStamp

    TCodeBrowserWorkStage = ( cbwsGetScopeOptions , cbwsGatherPackages , cbwsFreeUnusedPackages , cbwsAddNewPackages , cbwsGatherFiles , cbwsGatherOutdatedFiles , cbwsUpdateUnits , cbwsGetViewOptions , cbwsUpdateTreeView , cbwsFinished )

const
    SCodeBrowserWorkStage : array [ TCodeBrowserWorkStage ] of String = ( 'GetScopeOptions' , 'GatherPackages' , 'FreeUnusedPackages' , 'AddNewPackages' , 'GatherFiles' , 'GatherOutdatedFiles' , 'UpdateUnits' , 'GetViewOptions' , 'UpdateTreeView' , 'Finished' )

type

    { TCodeBrowserWorkStageHelper }

    TCodeBrowserWorkStageHelper = type helper for TCodeBrowserWorkStage:
        function ToString : String

    TExpandableNodeType = ( entPackage , entUnit , entClass )

    TCopyNodeType = ( cntIdentifier , cntDescription )

    { TCodeBrowserView }

    TCodeBrowserView = class ( TForm ):
        AllClassesSeparatorMenuItem : TMenuItem
        AllPackagesSeparatorMenuItem : TMenuItem
        AllUnitsSeparatorMenuItem : TMenuItem
        BrowseTreeView : TTreeView
        UseIdentifierInCurUnitMenuItem : TMenuItem
        UseUnitInCurUnitMenuItem : TMenuItem
        RescanButton : TButton
        IdleTimer1 : TIdleTimer
        UsePkgInProjectMenuItem : TMenuItem
        UsePkgInCurUnitMenuItem : TMenuItem
        UseSeparatorMenuItem : TMenuItem
        ShowEmptyNodesCheckBox : TCheckBox
        CollapseAllClassesMenuItem : TMenuItem
        CollapseAllPackagesMenuItem : TMenuItem
        CollapseAllUnitsMenuItem : TMenuItem
        CopyDescriptionMenuItem : TMenuItem
        CopyIdentifierMenuItem : TMenuItem
        CopySeparatorMenuItem : TMenuItem
        ExpandAllClassesMenuItem : TMenuItem
        ExpandAllPackagesMenuItem : TMenuItem
        ExpandAllUnitsMenuItem : TMenuItem
        ExportMenuItem : TMenuItem
        IdentifierFilterBeginsSpeedButton : TSpeedButton
        IdentifierFilterContainsSpeedButton : TSpeedButton
        IdentifierFilterEdit : TEdit
        LevelsGroupBox : TGroupBox
        OpenMenuItem : TMenuItem
        OptionsGroupBox : TGroupBox
        PackageFilterBeginsSpeedButton : TSpeedButton
        PackageFilterContainsSpeedButton : TSpeedButton
        PackageFilterEdit : TEdit
        PopupMenu1 : TPopupMenu
        ProgressBar1 : TProgressBar
        ScopeComboBox : TComboBox
        ScopeGroupBox : TGroupBox
        ScopeWithRequiredPackagesCheckBox : TCheckBox
        ShowIdentifiersCheckBox : TCheckBox
        ShowPackagesCheckBox : TCheckBox
        ShowPrivateCheckBox : TCheckBox
        ShowProtectedCheckBox : TCheckBox
        ShowUnitsCheckBox : TCheckBox
        StatusBar1 : TStatusBar
        UnitFilterBeginsSpeedButton : TSpeedButton
        UnitFilterContainsSpeedButton : TSpeedButton
        UnitFilterEdit : TEdit
        procedure BrowseTreeViewMouseMove ( Sender : TObject ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure FormActivate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormDeactivate ( Sender : TObject )
        procedure UseIdentifierInCurUnitMenuItemClick ( Sender : TObject )
        procedure UsePkgInCurUnitMenuItemClick ( Sender : TObject )
        procedure UsePkgInProjectMenuItemClick ( Sender : TObject )
        procedure UseUnitInCurUnitMenuItemClick ( Sender : TObject )
        procedure BrowseTreeViewMouseDown ( Sender : TOBject ; {%H-} Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure BrowseTreeViewShowHint ( Sender : TObject ; HintInfo : PHintInfo )
        procedure CollapseAllPackagesMenuItemClick ( Sender : TObject )
        procedure CollapseAllUnitsMenuItemClick ( Sender : TObject )
        procedure CollapseAllClassesMenuItemClick ( Sender : TObject )
        procedure CopyDescriptionMenuItemClick ( Sender : TObject )
        procedure CopyIdentifierMenuItemClick ( Sender : TObject )
        procedure ExpandAllClassesMenuItemClick ( Sender : TObject )
        procedure ExpandAllPackagesMenuItemClick ( Sender : TObject )
        procedure ExpandAllUnitsMenuItemClick ( Sender : TObject )
        procedure ExportMenuItemClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure IdleTimer1Timer ( Sender : TObject )
        procedure PackageFilterEditChange ( Sender : TObject )
        procedure PackageFilterEditEditingDone ( Sender : TObject )
        procedure PopupMenu1Popup ( Sender : TObject )
        procedure RescanButtonClick ( Sender : TObject )
        procedure ScopeComboBoxChange ( Sender : TObject )
        procedure ScopeWithRequiredPackagesCheckBoxChange ( Sender : TObject )
        procedure OnIdle ( Sender : TObject ; var Done : Boolean )
        procedure OpenMenuItemClick ( Sender : TObject )
        procedure ShowIdentifiersCheckBoxChange ( Sender : TObject )
        procedure ShowPackagesCheckBoxChange ( Sender : TObject )
        procedure ShowPrivateCheckBoxChange ( Sender : TObject )
        procedure ShowUnitsCheckBoxChange ( Sender : TObject )
        private
        FHintManager : THintWindowManager
        FIDEDescription : string
        FIdleConnected : boolean
        FOptions : TCodeBrowserViewOptions
        FOptionsChangeStamp : integer
        FProjectDescription : string
        FParserRoot : TCodeBrowserUnitList
        FScannedBytes : PtrInt
        FScannedIdentifiers : PtrInt
        FScannedLines : PtrInt
        FScannedPackages : integer
        FScannedUnits : integer
        FUpdateNeeded : boolean
        FViewRoot : TCodeBrowserUnitList
        FVisibleIdentifiers : PtrInt
        FVisiblePackages : integer
        FVisibleUnits : integer
        FWorkingParserRoot : TCodeBrowserUnitList
        fUpdateCount : integer
        fStage : TCodeBrowserWorkStage
        fOutdatedFiles : TAVLTree
        // tree of TCodeBrowserUnit
        fLastStatusBarUpdate : TDateTime
        ImgIDDefault : integer
        ImgIDProgramCode : Integer
        ImgIDUnitCode : Integer
        ImgIDInterfaceSection : Integer
        ImgIDImplementation : Integer
        ImgIDInitialization : Integer
        ImgIDFinalization : Integer
        ImgIDTypeSection : Integer
        ImgIDType : Integer
        ImgIDVarSection : Integer
        ImgIDVariable : Integer
        ImgIDConstSection : Integer
        ImgIDConst : Integer
        ImgIDClass : Integer
        ImgIDProc : Integer
        ImgIDProperty : Integer
        ImgIDPackage : Integer
        ImgIDProject : Integer
        procedure LoadOptions
        procedure LoadLevelsGroupBox
        procedure LoadFilterGroupbox
        procedure FillScopeComboBox
        procedure SetIdleConnected ( AValue : boolean )
        procedure SetScannedBytes ( const AValue : PtrInt )
        procedure SetScannedIdentifiers ( const AValue : PtrInt )
        procedure SetScannedLines ( const AValue : PtrInt )
        procedure SetScannedPackages ( const AValue : integer )
        procedure SetScannedUnits ( const AValue : integer )
        procedure SetUpdateNeeded ( const AValue : boolean )
        procedure SetVisibleIdentifiers ( const AValue : PtrInt )
        procedure SetVisiblePackages ( const AValue : integer )
        procedure SetVisibleUnits ( const AValue : integer )
        procedure Work ( var Done : Boolean )
        procedure WorkGetScopeOptions
        procedure WorkGatherPackages
        procedure WorkFreeUnusedPackages
        procedure WorkAddNewUnitLists
        procedure WorkGatherFileLists
        procedure WorkUpdateFileList ( List : TCodeBrowserUnitList )
        procedure WorkGatherOutdatedFiles
        procedure WorkUpdateUnits
        procedure WorkUpdateUnit ( AnUnit : TCodeBrowserUnit )
        procedure WorkGetViewOptions
        procedure WorkUpdateTreeView
        procedure FreeUnitList ( List : TCodeBrowserUnitList )
        procedure UpdateStatusBar ( Lazy : boolean )
        procedure RemoveUnit ( AnUnit : TCodeBrowserUnit )
        function CountIdentifiers ( Tool : TCodeTool ) : integer
        procedure UpdateTreeView
        procedure ClearTreeView
        procedure InitTreeView
        function ListOwnerToText ( const ListOwner : string ) : string
        procedure InitImageList
        function GetNodeImage ( CodeNode : TObject ) : integer
        function GetTVNodeHint ( TVNode : TTreeNode ) : string
        function GetCodeHelp ( TVNode : TTreeNode ; out BaseURL , HTMLHint : string ) : boolean
        procedure ExpandCollapseAllNodesInTreeView ( NodeType : TExpandableNodeType ; Expand : boolean )
        procedure CopyNode ( TVNode : TTreeNode ; NodeType : TCopyNodeType )
        function GetCodeTool ( AnUnit : TCodeBrowserUnit ) : TStandardCodeTool
        procedure GetNodeIdentifier ( Tool : TStandardCodeTool ; CTNode : TCodeTreeNode ; out Identifier : string )
        procedure GetNodeDescription ( Tool : TStandardCodeTool ; CTNode : TCodeTreeNode ; Identifier : string ; out Description : string )
        function GetSelectedUnit : TCodeBrowserUnit
        function GetSelectedPackage : TLazPackage
        function GetCurUnitInSrcEditor ( out FileOwner : TObject ; out UnitCode : TCodeBuffer ) : boolean
        function GetCurPackageInSrcEditor : TLazPackage
        procedure OpenTVNode ( TVNode : TTreeNode )
        procedure UseUnitInSrcEditor ( InsertIdentifier : boolean )
        procedure CloseHintWindow
        public
        procedure BeginUpdate
        procedure EndUpdate
        function ExportTree : TModalResult
        function ExportTreeAsText ( Filename : string ) : TModalResult
        function GetScopeToCurUnitOwner ( UseFCLAsDefault : boolean ) : string
        function SetScopeToCurUnitOwner ( UseFCLAsDefault , WithRequiredPackages : boolean ) : boolean
        procedure SetFilterToSimpleIdentifier ( Identifier : string )
        procedure InvalidateStage ( AStage : TCodeBrowserWorkStage )
        public
        property ParserRoot : TCodeBrowserUnitList read FParserRoot
        property WorkingParserRoot : TCodeBrowserUnitList read FWorkingParserRoot
        property ViewRoot : TCodeBrowserUnitList read FViewRoot
        property Options : TCodeBrowserViewOptions read FOptions
        property IDEDescription : string read FIDEDescription
        property ProjectDescription : string read FProjectDescription
        property ScannedPackages : integer read FScannedPackages write SetScannedPackages
        property ScannedUnits : integer read FScannedUnits write SetScannedUnits
        property ScannedLines : PtrInt read FScannedLines write SetScannedLines
        property ScannedBytes : PtrInt read FScannedBytes write SetScannedBytes
        property ScannedIdentifiers : PtrInt read FScannedIdentifiers write SetScannedIdentifiers
        property VisiblePackages : integer read FVisiblePackages write SetVisiblePackages
        property VisibleUnits : integer read FVisibleUnits write SetVisibleUnits
        property VisibleIdentifiers : PtrInt read FVisibleIdentifiers write SetVisibleIdentifiers
        property UpdateNeeded : boolean read FUpdateNeeded write SetUpdateNeeded
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected

type

    { TQuickFixIdentifierNotFound_Search }

    TQuickFixIdentifierNotFound_Search = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;
var
    CodeBrowserView : TCodeBrowserView = nil

function StringToCodeBrowserTextFilter ( const s : string ) : TCodeBrowserTextFilter

procedure InitCodeBrowserQuickFixItems
procedure CreateCodeBrowser ( DisableAutoSizing : boolean )
procedure ShowCodeBrowser ( const Identifier : string )

implementation

{$R *.lfm}

const
    ProgressGetScopeStart = 0
    ProgressGetScopeSize = 10
    ProgressGatherPackagesStart = ProgressGetScopeStart + ProgressGetScopeSize
    ProgressGatherPackagesSize = 30
    ProgressFreeUnusedPkgStart = ProgressGatherPackagesStart + ProgressGatherPackagesSize
    ProgressFreeUnusedPkgSize = 100
    ProgressAddNewUnitListsStart = ProgressFreeUnusedPkgStart + ProgressFreeUnusedPkgSize
    ProgressAddNewUnitListsSize = 300
    ProgressGatherFileListsStart = ProgressAddNewUnitListsStart + ProgressAddNewUnitListsSize
    ProgressGatherFileListsSize = 300
    ProgressGatherOutdatedFilesStart = ProgressGatherFileListsStart + ProgressGatherFileListsSize
    ProgressGatherOutdatedFilesSize = 300
    ProgressUpdateUnitsStart = ProgressGatherOutdatedFilesStart + ProgressGatherOutdatedFilesSize
    ProgressUpdateUnitsSize = 3000
    ProgressGetViewOptionsStart = ProgressUpdateUnitsStart + ProgressUpdateUnitsSize
    ProgressGetViewOptionsSize = 10
    ProgressUpdateTreeViewStart = ProgressGetViewOptionsStart + ProgressGetViewOptionsSize
    ProgressUpdateTreeViewSize = 1000
    ProgressTotal = ProgressUpdateTreeViewStart + ProgressUpdateTreeViewSize
const
    ProcDescFlags = [ phpWithStart , phpWithParameterNames , phpWithVarModifiers , phpWithResultType , phpWithoutSemicolon ]
    ProcIdentifierFlags = [ phpWithoutClassKeyword , phpWithParameterNames , phpWithoutSemicolon ]
    PropDescFlags = [ phpWithoutClassKeyword , phpWithParameterNames , phpWithVarModifiers , phpWithResultType ]

function StringToCodeBrowserTextFilter ( const s : string ) : TCodeBrowserTextFilter:
    for Result := Low ( TCodeBrowserTextFilter ) to High ( TCodeBrowserTextFilter ) do:
        if SysUtils . CompareText ( CodeBrowserTextFilterNames [ Result ] , s ) = 0 then:
            exit
    Result := cbtfBegins

procedure InitCodeBrowserQuickFixItems:
    RegisterIDEMsgQuickFix ( TQuickFixIdentifierNotFound_Search . Create )

procedure CreateCodeBrowser ( DisableAutoSizing : boolean ):
    if CodeBrowserView = nil then:
        IDEWindowCreators . CreateForm ( CodeBrowserView , TCodeBrowserView , DisableAutoSizing , LazarusIDE . OwningComponent )
    else if DisableAutoSizing then:
        CodeBrowserView . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'CreateCodeBrowser' ) {$ENDIF}

procedure ShowCodeBrowser ( const Identifier : string ):
    IDEWindowCreators . ShowForm ( NonModalIDEWindowNames [ nmiwCodeBrowser ] , true )
    CodeBrowserView . SetScopeToCurUnitOwner ( true , true )
    CodeBrowserView . SetFilterToSimpleIdentifier ( Identifier )

{ TCodeBrowserWorkStageHelper }

function TCodeBrowserWorkStageHelper . ToString : String:
    Result := SCodeBrowserWorkStage [ Self ]

{ TCodeBrowserView }

procedure TCodeBrowserView . FormCreate ( Sender : TObject ):
    FHintManager := THintWindowManager . Create
    FOptions := TCodeBrowserViewOptions . Create

    FIDEDescription := lisLazarusIDE
    FProjectDescription := dlgProject

    Name := NonModalIDEWindowNames [ nmiwCodeBrowser ]
    Caption := lisCodeBrowser

    ScopeGroupBox . Caption := dlgSearchScope
    ScopeWithRequiredPackagesCheckBox . Caption := lisWithRequiredPackages
    RescanButton . Caption := lisRescan
    LevelsGroupBox . Caption := lisLevels
    ShowPackagesCheckBox . Caption := lisShowPackages
    ShowUnitsCheckBox . Caption := lisShowUnits
    ShowIdentifiersCheckBox . Caption := lisShowIdentifiers

    OptionsGroupBox . Caption := lisFilter
    ShowPrivateCheckBox . Caption := lisPrivate
    ShowProtectedCheckBox . Caption := lisProtected
    ShowEmptyNodesCheckBox . Caption := lisShowEmptyUnitsPackages

    ExpandAllPackagesMenuItem . Caption := lisExpandAllPackages
    CollapseAllPackagesMenuItem . Caption := lisCollapseAllPackages
    ExpandAllUnitsMenuItem . Caption := lisExpandAllUnits
    CollapseAllUnitsMenuItem . Caption := lisCollapseAllUnits
    ExpandAllClassesMenuItem . Caption := lisExpandAllClasses
    CollapseAllClassesMenuItem . Caption := lisCollapseAllClasses
    ExportMenuItem . Caption := lisDlgExport
    OpenMenuItem . Caption := lisOpen
    // UsePkgInProjectMenuItem.Caption: see PopupMenu1Popup
    // UsePkgInCurUnitMenuItem.Caption: see PopupMenu1Popup
    // UseUnitInCurUnitMenuItem.Caption: see PopupMenu1Popup

    PackageFilterBeginsSpeedButton . Caption := lisBegins
    PackageFilterBeginsSpeedButton . Hint := lisPackageNameBeginsWith
    PackageFilterContainsSpeedButton . Caption := lisContains
    PackageFilterContainsSpeedButton . Hint := lisPackageNameContains
    UnitFilterBeginsSpeedButton . Caption := lisBegins
    UnitFilterBeginsSpeedButton . Hint := lisUnitNameBeginsWith
    UnitFilterContainsSpeedButton . Caption := lisContains
    UnitFilterContainsSpeedButton . Hint := lisUnitNameContains
    IdentifierFilterBeginsSpeedButton . Caption := lisBegins
    IdentifierFilterBeginsSpeedButton . Hint := lisIdentifierBeginsWith
    IdentifierFilterContainsSpeedButton . Caption := lisContains
    IdentifierFilterContainsSpeedButton . Hint := lisIdentifierContains

    ProgressBar1 . Max := ProgressTotal
    InitImageList
    LoadOptions
    FillScopeComboBox
    ScopeComboBox . ItemIndex := 0
    IdleConnected := true

procedure TCodeBrowserView . FormDestroy ( Sender : TObject ):
    IdleConnected := false
    ClearTreeView
    FreeAndNil ( fOutdatedFiles )
    FreeAndNil ( FViewRoot )
    FreeAndNil ( FParserRoot )
    FreeAndNil ( FWorkingParserRoot )
    FreeAndNil ( FOptions )
    FreeAndNil ( FHintManager )
    IdleConnected := false

procedure TCodeBrowserView . FormDeactivate ( Sender : TObject ):
    CloseHintWindow

procedure TCodeBrowserView . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    // CloseAction=caHide by default
    IdleConnected := false

procedure TCodeBrowserView . BrowseTreeViewMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    CloseHintWindow

procedure TCodeBrowserView . IdleTimer1Timer ( Sender : TObject ):
    InvalidateStage ( cbwsGetViewOptions )
    IdleTimer1 . Enabled := false

procedure TCodeBrowserView . PackageFilterEditChange ( Sender : TObject ):
    IdleTimer1 . Enabled := true

procedure TCodeBrowserView . PackageFilterEditEditingDone ( Sender : TObject ):
    InvalidateStage ( cbwsGetViewOptions )

procedure TCodeBrowserView . PopupMenu1Popup ( Sender : TObject ):
    var
        TVNode : TTreeNode
        Node : TObject
        Identifier : String
        UnitList : TCodeBrowserUnitList
        EnableUsePkgInProject : Boolean
        APackage : TLazPackage
        EnableUsePkgInCurUnit : Boolean
        TargetPackage : TLazPackage
        EnableUseUnitInCurUnit : Boolean
        CurUnit : TCodeBrowserUnit
        SrcEditUnitOwner : TObject
        SrcEditUnitCode : TCodeBuffer
        CurUnitName : String
        SrcEditUnitName : String
        CBNode : TCodeBrowserNode
        EnableUseIdentifierInCurUnit : Boolean
        SrcEdit : TSourceEditorInterface
    ExpandAllPackagesMenuItem . Visible := Options . HasLevel ( cblPackages )
    CollapseAllPackagesMenuItem . Visible := ExpandAllPackagesMenuItem . Visible
    AllPackagesSeparatorMenuItem . Visible := ExpandAllPackagesMenuItem . Visible

    ExpandAllUnitsMenuItem . Visible := Options . HasLevel ( cblUnits )
    CollapseAllUnitsMenuItem . Visible := ExpandAllUnitsMenuItem . Visible
    AllUnitsSeparatorMenuItem . Visible := ExpandAllUnitsMenuItem . Visible

    ExpandAllClassesMenuItem . Visible := Options . HasLevel ( cblIdentifiers )
    CollapseAllClassesMenuItem . Visible := ExpandAllClassesMenuItem . Visible
    AllClassesSeparatorMenuItem . Visible := ExpandAllClassesMenuItem . Visible

    TVNode := BrowseTreeView . Selected
    Node := nil
    if TVNode <> nil then:
        Node := TObject ( TVNode . Data )
    EnableUsePkgInProject := false
    EnableUsePkgInCurUnit := false
    EnableUseUnitInCurUnit := false
    EnableUseIdentifierInCurUnit := false
    if Node <> nil then:
        Identifier := ''
        APackage := nil
        UnitList := nil
        CurUnit := nil
        TargetPackage := nil
        if Node is TCodeBrowserNode then:
            Identifier := TCodeBrowserNode ( Node ) . Identifier
            CBNode := TCodeBrowserNode ( Node )
            CurUnit := CBNode . CBUnit
            if CurUnit <> nil then:
                UnitList := CurUnit . UnitList
        else if Node is TCodeBrowserUnit then:
            CurUnit := TCodeBrowserUnit ( Node )
            UnitList := CurUnit . UnitList
        else if Node is TCodeBrowserUnitList then:
            UnitList := TCodeBrowserUnitList ( Node )
        if UnitList <> nil then:
            if UnitList . Owner = CodeBrowserProjectName then:
                // project
            else if UnitList . Owner = CodeBrowserIDEName then:
                // IDE
            else if UnitList . Owner = CodeBrowserHidden then:
                // nothing
            else:
                // package
                APackage := PackageGraph . FindPackageWithName ( UnitList . Owner , nil )
                if APackage <> nil then:
                    // check if package can be added to project
                    if Project1 . FindDependencyByName ( APackage . Name ) = nil then:
                        EnableUsePkgInProject := true
                        UsePkgInProjectMenuItem . Caption := Format ( lisUsePackageInProject , [ APackage . Name ] )
                    // check if package can be added to package of src editor unit
                    TargetPackage := GetCurPackageInSrcEditor
                    if ( TargetPackage <> nil ) and ( SysUtils . CompareText ( TargetPackage . Name , APackage . Name ) <> 0 ) and ( TargetPackage . FindDependencyByName ( APackage . Name ) = nil ) then:
                        EnableUsePkgInCurUnit := true
                        UsePkgInCurUnitMenuItem . Caption := Format ( lisUsePackageInPackage , [ APackage . Name , TargetPackage . Name ] )
                    // check if unit can be added to project/package
                    GetCurUnitInSrcEditor ( SrcEditUnitOwner , SrcEditUnitCode )
                    if ( CurUnit <> nil ) and ( SrcEditUnitOwner <> nil ) then:
                        CurUnitName := ExtractFileNameOnly ( CurUnit . Filename )
                        SrcEditUnitName := ExtractFileNameOnly ( SrcEditUnitCode . Filename )
                        if SysUtils . CompareText ( CurUnitName , SrcEditUnitName ) <> 0 then:
                            EnableUseUnitInCurUnit := true
                            UseUnitInCurUnitMenuItem . Caption := Format ( lisUseUnitInUnit , [ CurUnitName , SrcEditUnitName ] )
                            if ( Node is TCodeBrowserNode ) and ( Identifier <> '' ) then:
                                EnableUseIdentifierInCurUnit := true
                                SrcEdit := SourceEditorManagerIntf . ActiveEditor
                                UseIdentifierInCurUnitMenuItem . Caption := Format ( lisUseIdentifierInAt , [ Identifier , ExtractFilename ( SrcEdit . FileName ) , dbgs ( SrcEdit . CursorScreenXY ) ] )
        OpenMenuItem . Visible := true
        CopyDescriptionMenuItem . Caption := lisCopyDescription
        CopyIdentifierMenuItem . Caption := Format ( lisCopyIdentifier , [ Identifier ] )
        CopyDescriptionMenuItem . Visible := true
        CopyIdentifierMenuItem . Visible := Identifier <> ''
        CopySeparatorMenuItem . Visible := true

        UseUnitInCurUnitMenuItem . Enabled := EnableUseUnitInCurUnit
        UseUnitInCurUnitMenuItem . Visible := true
        if not EnableUseUnitInCurUnit then:
            UseUnitInCurUnitMenuItem . Caption := lisPkgMangUseUnit

        UseIdentifierInCurUnitMenuItem . Enabled := EnableUseIdentifierInCurUnit
        UseIdentifierInCurUnitMenuItem . Visible := true
        if not EnableUseIdentifierInCurUnit then:
            UseIdentifierInCurUnitMenuItem . Caption := lisUseIdentifier

        UsePkgInProjectMenuItem . Enabled := EnableUsePkgInProject
        UsePkgInProjectMenuItem . Visible := true
        if not EnableUsePkgInProject then:
            UsePkgInProjectMenuItem . Caption := lisUsePackageInProject2

        UsePkgInCurUnitMenuItem . Enabled := EnableUsePkgInCurUnit
        UsePkgInCurUnitMenuItem . Visible := true
        if not EnableUsePkgInCurUnit then:
            UsePkgInCurUnitMenuItem . Caption := lisUsePackageInPackage2
    else:
        OpenMenuItem . Visible := false
        CopyDescriptionMenuItem . Visible := false
        CopyIdentifierMenuItem . Visible := false
        CopySeparatorMenuItem . Visible := false
        UseUnitInCurUnitMenuItem . Visible := false
        UseIdentifierInCurUnitMenuItem . Visible := false
        UsePkgInProjectMenuItem . Visible := false
        UsePkgInCurUnitMenuItem . Visible := false
        UseSeparatorMenuItem . Visible := false

procedure TCodeBrowserView . RescanButtonClick ( Sender : TObject ):
    UpdateNeeded := true
    InvalidateStage ( cbwsGetScopeOptions )

procedure TCodeBrowserView . ScopeComboBoxChange ( Sender : TObject ):
    InvalidateStage ( cbwsGetScopeOptions )

procedure TCodeBrowserView . ScopeWithRequiredPackagesCheckBoxChange ( Sender : TObject ):
    InvalidateStage ( cbwsGetScopeOptions )

procedure TCodeBrowserView . OnIdle ( Sender : TObject ; var Done : Boolean ):
    if ( Screen . GetCurrentModalForm <> nil ) then:
        exit
    Work ( Done )

procedure TCodeBrowserView . OpenMenuItemClick ( Sender : TObject ):
    OpenTVNode ( BrowseTreeView . Selected )

procedure TCodeBrowserView . ShowIdentifiersCheckBoxChange ( Sender : TObject ):
    InvalidateStage ( cbwsGetViewOptions )

procedure TCodeBrowserView . ShowPackagesCheckBoxChange ( Sender : TObject ):
    //DebugLn(['TCodeBrowserView.ShowPackagesCheckBoxChange ']);
    InvalidateStage ( cbwsGetViewOptions )

procedure TCodeBrowserView . ShowPrivateCheckBoxChange ( Sender : TObject ):
    InvalidateStage ( cbwsGetViewOptions )

procedure TCodeBrowserView . ShowUnitsCheckBoxChange ( Sender : TObject ):
    InvalidateStage ( cbwsGetViewOptions )

procedure TCodeBrowserView . LoadOptions:
    BeginUpdate
    ScopeWithRequiredPackagesCheckBox . Checked := Options . WithRequiredPackages
    ScopeComboBox . Text := Options . Scope
    LoadLevelsGroupBox
    LoadFilterGroupbox
    EndUpdate

procedure TCodeBrowserView . LoadLevelsGroupBox:
    ShowPackagesCheckBox . Checked := Options . HasLevel ( cblPackages )
    ShowUnitsCheckBox . Checked := Options . HasLevel ( cblUnits )
    ShowIdentifiersCheckBox . Checked := Options . HasLevel ( cblIdentifiers )

procedure TCodeBrowserView . LoadFilterGroupbox:
    ShowPrivateCheckBox . Checked := Options . ShowPrivate
    ShowProtectedCheckBox . Checked := Options . ShowProtected
    ShowEmptyNodesCheckBox . Checked := Options . ShowEmptyNodes

    PackageFilterEdit . Text := Options . LevelFilterText [ cblPackages ]
    case Options . LevelFilterType [ cblPackages ] of:
        cbtfBegins:
            PackageFilterBeginsSpeedButton . Down := true
        cbtfContains:
            PackageFilterContainsSpeedButton . Down := true

    UnitFilterEdit . Text := Options . LevelFilterText [ cblUnits ]
    case Options . LevelFilterType [ cblUnits ] of:
        cbtfBegins:
            UnitFilterBeginsSpeedButton . Down := true
        cbtfContains:
            UnitFilterContainsSpeedButton . Down := true

    IdentifierFilterEdit . Text := Options . LevelFilterText [ cblIdentifiers ]
    case Options . LevelFilterType [ cblIdentifiers ] of:
        cbtfBegins:
            IdentifierFilterBeginsSpeedButton . Down := true
        cbtfContains:
            IdentifierFilterContainsSpeedButton . Down := true

procedure TCodeBrowserView . FillScopeComboBox:
    var
        sl : TStringListUTF8Fast
        i : Integer
    if ScopeComboBox . Items . Count = 0 then:
        sl := TStringListUTF8Fast . Create
        try:
            if PackageGraph <> nil then:
                for i := 0 to PackageGraph . Count - 1 do:
                    sl . Add ( PackageGraph . Packages [ i ] . Name )
            sl . Sort
            sl . Insert ( 0 , IDEDescription )
            sl . Insert ( 1 , ProjectDescription )
            ScopeComboBox . Items . Assign ( sl )
        finally:
            sl . Free

procedure TCodeBrowserView . FormActivate ( Sender : TObject ):
    ScopeComboBox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TCodeBrowserView . SetIdleConnected ( AValue : boolean ):
    if csDestroying in ComponentState then:
        AValue := false
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TCodeBrowserView . InitImageList:
    BrowseTreeView . Images := IDEImages . Images_16
    ImgIDDefault := IDEImages . GetImageIndex ( 'ce_default' )
    ImgIDProgramCode := IDEImages . GetImageIndex ( 'ce_program' )
    ImgIDUnitCode := IDEImages . GetImageIndex ( 'cc_unit' )
    ImgIDInterfaceSection := IDEImages . GetImageIndex ( 'ce_interface' )
    ImgIDImplementation := IDEImages . GetImageIndex ( 'ce_implementation' )
    ImgIDInitialization := IDEImages . GetImageIndex ( 'ce_initialization' )
    ImgIDFinalization := IDEImages . GetImageIndex ( 'ce_finalization' )
    ImgIDTypeSection := IDEImages . GetImageIndex ( 'cc_type' )
    ImgIDType := IDEImages . GetImageIndex ( 'cc_type' )
    ImgIDVarSection := IDEImages . GetImageIndex ( 'cc_variable' )
    ImgIDVariable := IDEImages . GetImageIndex ( 'cc_variable' )
    ImgIDConstSection := IDEImages . GetImageIndex ( 'cc_constant' )
    ImgIDConst := IDEImages . GetImageIndex ( 'cc_constant' )
    ImgIDClass := IDEImages . GetImageIndex ( 'cc_class' )
    ImgIDProc := IDEImages . GetImageIndex ( 'cc_procedure' )
    ImgIDProperty := IDEImages . GetImageIndex ( 'cc_property' )
    ImgIDPackage := IDEImages . GetImageIndex ( 'item_package' )
    ImgIDProject := IDEImages . GetImageIndex ( 'item_project' )

procedure TCodeBrowserView . SetScannedBytes ( const AValue : PtrInt ):
    if FScannedBytes = AValue then:
        exit
    FScannedBytes := AValue

procedure TCodeBrowserView . SetScannedIdentifiers ( const AValue : PtrInt ):
    if FScannedIdentifiers = AValue then:
        exit
    FScannedIdentifiers := AValue

procedure TCodeBrowserView . SetScannedLines ( const AValue : PtrInt ):
    if FScannedLines = AValue then:
        exit
    FScannedLines := AValue

procedure TCodeBrowserView . SetScannedPackages ( const AValue : integer ):
    if FScannedPackages = AValue then:
        exit
    FScannedPackages := AValue

procedure TCodeBrowserView . SetScannedUnits ( const AValue : integer ):
    if FScannedUnits = AValue then:
        exit
    FScannedUnits := AValue

procedure TCodeBrowserView . SetUpdateNeeded ( const AValue : boolean ):

    procedure InvalidateFileList ( StartList : TCodeBrowserUnitList ):
        var
            APackage : TCodeBrowserUnitList
            Node : TAVLTreeNode
        if StartList = nil then:
            exit
        StartList . UnitsValid := false
        if ( StartList . UnitLists = nil ) then:
            exit
        Node := StartList . UnitLists . FindLowest
        while Node <> nil do:
            APackage := TCodeBrowserUnitList ( Node . Data )
            InvalidateFileList ( APackage )
            Node := StartList . UnitLists . FindSuccessor ( Node )

    if FUpdateNeeded = AValue then:
        exit
    FUpdateNeeded := AValue
    if FUpdateNeeded then:
        InvalidateFileList ( FParserRoot )
        InvalidateFileList ( FWorkingParserRoot )
        InvalidateStage ( cbwsGetScopeOptions )

procedure TCodeBrowserView . SetVisibleIdentifiers ( const AValue : PtrInt ):
    if FVisibleIdentifiers = AValue then:
        exit
    FVisibleIdentifiers := AValue

procedure TCodeBrowserView . SetVisiblePackages ( const AValue : integer ):
    if FVisiblePackages = AValue then:
        exit
    FVisiblePackages := AValue

procedure TCodeBrowserView . SetVisibleUnits ( const AValue : integer ):
    if FVisibleUnits = AValue then:
        exit
    FVisibleUnits := AValue

procedure TCodeBrowserView . UseUnitInSrcEditor ( InsertIdentifier : boolean ):
    var
        // temporary data, that can be freed on next idle
        SelectedUnit : TCodeBrowserUnit
        TVNode : TTreeNode
        Node : TObject
        IdentifierNode : TCodeBrowserNode
        // normal vars
        SelectedUnitName : String
        SelectedCode : TCodeBuffer
        List : TFPList
        SelectedOwner : TObject
        APackage : TLazPackage
        TargetCode : TCodeBuffer
        TargetOwner : TObject
        SrcEdit : TSourceEditorInterface
        Code : TCodeBuffer
        CodeMarker : TSourceLogMarker
        Identifier : String
        SelectedUnitFilename : String
        IdentStart : integer
        IdentEnd : integer
        InsertStartPos : TPoint
        InsertEndPos : TPoint
    TVNode := BrowseTreeView . Selected
    if TVNode = nil then:
        exit
    Node := TObject ( TVNode . Data )
    IdentifierNode := nil
    SelectedUnit := nil
    if Node is TCodeBrowserNode then:
        IdentifierNode := TCodeBrowserNode ( Node )
        Identifier := IdentifierNode . Identifier
        SelectedUnit := IdentifierNode . CBUnit
    else if Node is TCodeBrowserUnit then:
        SelectedUnit := TCodeBrowserUnit ( Node )
    else:
        exit
    if ( SelectedUnit = nil ) then:
        exit
    SelectedUnitFilename := SelectedUnit . Filename

    if InsertIdentifier then:
        if ( IdentifierNode = nil ) or ( Identifier = '' ) then:
            exit
    if SelectedUnit . UnitList = nil then:
        DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor not implemented: ' + 'SelectedUnit.UnitList=nil' ] )
        IDEMessageDialog ( 'Implement me' , 'TCodeBrowserView.UseUnitInSrcEditor not implemented: ' + 'SelectedUnit.UnitList=nil' , mtInformation , [ mbOk ] )
        exit
    SelectedOwner := nil
    if SelectedUnit . UnitList . Owner = CodeBrowserProjectName then:
        // project
        SelectedOwner := Project1
    else if SelectedUnit . UnitList . Owner = CodeBrowserIDEName then:
        // IDE can not be added as dependency
        DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor IDE can not be ' + 'added as dependency' ] )
        exit
    else if SelectedUnit . UnitList . Owner = CodeBrowserHidden then:
        // nothing
        DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor hidden unitlist' ] )
        exit
    else:
        // package
        APackage := PackageGraph . FindPackageWithName ( SelectedUnit . UnitList . Owner , nil )
        if APackage = nil then:
            DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor package not ' + 'found: ' , SelectedUnit . UnitList . Owner ] )
            exit
        SelectedOwner := APackage

    // get target unit
    if not GetCurUnitInSrcEditor ( TargetOwner , TargetCode ) then:
        exit
    if ( not ( TargetOwner is TProject ) ) and ( not ( TargetOwner is TLazPackage ) ) then:
        DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor not implemented: ' + 'TargetOwner=' , DbgSName ( TargetOwner ) ] )
        IDEMessageDialog ( 'Implement me' , 'TCodeBrowserView.UseUnitInSrcEditor not implemented: ' + 'TargetOwner=' + DbgSName ( TargetOwner ) , mtInformation , [ mbOk ] )
        exit

    if ( SelectedOwner is TProject ) and ( TargetOwner <> SelectedOwner ) then:
        // unit of project can not be used by other packages/projects
        IDEMessageDialog ( lisImpossible , lisAProjectUnitCanNotBeUsedByOtherPackagesProjects , mtError , [ mbCancel ] )
        exit

    // safety first: clear the references, they will become invalid on next idle
    SelectedUnit := nil
    IdentifierNode := nil
    Node := nil
    TVNode := nil

    List := TFPList . Create
    CodeMarker := nil
    try:
        SrcEdit := SourceEditorManagerIntf . ActiveEditor
        if SrcEdit = nil then:
            exit
        InsertStartPos := SrcEdit . CursorTextXY
        Code := TCodeBuffer ( SrcEdit . CodeToolsBuffer )
        CodeMarker := Code . AddMarkerXY ( InsertStartPos . Y , InsertStartPos . X , Self )

        List . Add ( TargetOwner )
        if ( SelectedOwner is TLazPackage ) then:
            // add package to TargetOwner
            APackage := TLazPackage ( SelectedOwner )
            if PkgBoss . AddDependencyToOwners ( List , APackage ) <> mrOk then:
                DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor PkgBoss.' + 'AddDependencyToOwners failed' ] )
                exit

        // get nice unit name
        LazarusIDE . SaveSourceEditorChangesToCodeCache ( nil )
        SelectedCode := CodeToolBoss . LoadFile ( SelectedUnitFilename , true , false )
        if SelectedCode = nil then:
            debugln ( [ 'TCodeBrowserView.UseUnitInSrcEditor failed to load SelectedUnitFilename=' , SelectedUnitFilename ] )
            exit
        SelectedUnitName := CodeToolBoss . GetSourceName ( SelectedCode , false )

        // add unit to uses section
        if not CodeToolBoss . AddUnitToMainUsesSection ( TargetCode , SelectedUnitName , '' ) then:
            DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor CodeToolBoss.' + 'AddUnitToMainUsesSection failed: TargetCode=' , TargetCode . Filename , ' SelectedUnitName=' , SelectedUnitName ] )
            LazarusIDE . DoJumpToCodeToolBossError

        // insert identifier
        if InsertIdentifier then:
            if CodeMarker . Deleted then:
                DebugLn ( [ 'TCodeBrowserView.UseUnitInSrcEditor insert place was deleted' ] )
                exit
            GetIdentStartEndAtPosition ( Code . Source , CodeMarker . NewPosition , IdentStart , IdentEnd )
            Code . AbsoluteToLineCol ( IdentStart , InsertStartPos . Y , InsertStartPos . X )
            InsertEndPos := InsertStartPos
            inc ( InsertEndPos . X , IdentEnd - IdentStart )
            SrcEdit . ReplaceText ( InsertStartPos , InsertEndPos , Identifier )
    finally:
        List . Free
        CodeMarker . Free

procedure TCodeBrowserView . Work ( var Done : Boolean ):
    // do some work
    // This is called during OnIdle, so progress in small steps
    var
        OldStage : TCodeBrowserWorkStage
    OldStage := fStage
    {$IFDEF VerboseCodeBrowser}
    debugln ( 'TCodeBrowserView.Work ' , fStage . ToString )
    {$ENDIF}
    case fStage of:
        cbwsGetScopeOptions:
            WorkGetScopeOptions
        cbwsGatherPackages:
            WorkGatherPackages
        cbwsFreeUnusedPackages:
            WorkFreeUnusedPackages
        cbwsAddNewPackages:
            WorkAddNewUnitLists
        cbwsGatherFiles:
            WorkGatherFileLists
        cbwsGatherOutdatedFiles:
            WorkGatherOutdatedFiles
        cbwsUpdateUnits:
            WorkUpdateUnits
        cbwsGetViewOptions:
            WorkGetViewOptions
        cbwsUpdateTreeView:
            WorkUpdateTreeView
        else:
            FOptionsChangeStamp := Options . ChangeStamp
            UpdateNeeded := false
            Done := true
            ProgressBar1 . Position := ProgressTotal
            ProgressBar1 . Visible := false
            IdleConnected := false
            exit
    if ord ( OldStage ) < ord ( cbwsFinished ) then:
        Done := false
        ProgressBar1 . Visible := true
        UpdateStatusBar ( fStage < cbwsFinished )
    //if fStage=cbwsFinished then CodeToolBoss.WriteMemoryStats;

procedure TCodeBrowserView . WorkGetScopeOptions:
    var
        CurChangStamp : LongInt
    DebugLn ( [ 'TCodeBrowserView.WorkGetScopeOptions START' ] )
    IdleTimer1 . Enabled := false

    ProgressBar1 . Position := ProgressGetScopeStart
    CurChangStamp := Options . ChangeStamp
    Options . WithRequiredPackages := ScopeWithRequiredPackagesCheckBox . Checked
    Options . Scope := ScopeComboBox . Text

    // this stage finished -> next stage
    if UpdateNeeded or ( Options . ChangeStamp <> CurChangStamp ) then:
        fStage := cbwsGatherPackages
    else:
        fStage := cbwsGetViewOptions
    ProgressBar1 . Position := ProgressGetScopeStart + ProgressGetScopeSize

procedure TCodeBrowserView . WorkGatherPackages:

    procedure AddPackage ( APackage : TLazPackage ):
        TCodeBrowserUnitList . Create ( APackage . Name , FWorkingParserRoot )

    procedure AddPackages ( FirstDependency : TPkgDependency ):
        var
            List : TFPList
            i : Integer
        List := nil
        try:
            PackageGraph . GetAllRequiredPackages ( nil , FirstDependency , List )
            if ( List = nil ) then:
                exit
            for i := 0 to List . Count - 1 do:
                if TObject ( List [ i ] ) is TLazPackage then:
                    AddPackage ( TLazPackage ( List [ i ] ) )
        finally:
            List . Free

    var
        APackage : TLazPackage
        RootOwner : string
        i : Integer
    // clean up
    if fOutdatedFiles <> nil then:
        fOutdatedFiles . Clear

    // find ParserRoot
    RootOwner := ''
    if Options . Scope = IDEDescription then:
        RootOwner := CodeBrowserIDEName
    else if Options . Scope = ProjectDescription then:
        RootOwner := CodeBrowserProjectName
    else:
        APackage := PackageGraph . FindPackageWithName ( Options . Scope , nil )
        if APackage <> nil then:
            RootOwner := APackage . Name
    DebugLn ( [ 'TCodeBrowserView.WorkGatherPackages RootOwner="' , RootOwner , '"' ] )
    FreeAndNil ( FWorkingParserRoot )
    FWorkingParserRoot := TCodeBrowserUnitList . Create ( RootOwner , nil )

    // find required packages
    if Options . WithRequiredPackages then:
        if SysUtils . CompareText ( FWorkingParserRoot . Owner , CodeBrowserIDEName ) = 0 then:
            for i := 0 to PackageGraph . Count - 1 do:
                AddPackage ( PackageGraph [ i ] )
        else if SysUtils . CompareText ( FWorkingParserRoot . Owner , CodeBrowserProjectName ) = 0 then:
            AddPackages ( Project1 . FirstRequiredDependency )
        else if FWorkingParserRoot . Owner <> '' then:
            APackage := PackageGraph . FindPackageWithName ( FWorkingParserRoot . Owner , nil )
            if APackage <> nil then:
                AddPackages ( APackage . FirstRequiredDependency )

    // update ParserRoot item (children will be updated on next Idle)
    if FParserRoot = nil then:
        FParserRoot := TCodeBrowserUnitList . Create ( FWorkingParserRoot . Owner , nil )
        inc ( FScannedPackages )
    else:
        FParserRoot . Owner := FWorkingParserRoot . Owner

    // this stage finished -> next stage
    fStage := cbwsFreeUnusedPackages
    ProgressBar1 . Position := ProgressGatherPackagesStart + ProgressGatherPackagesSize

procedure TCodeBrowserView . WorkFreeUnusedPackages:

    function FindUnusedUnitList : TCodeBrowserUnitList:
        var
            Node : TAVLTreeNode
            UnusedPackage : TCodeBrowserUnitList
            PackageName : String
        // find an unused package (a package in ParserRoot but not in WorkingParserRoot)
        Result := nil
        if ( FParserRoot = nil ) or ( FParserRoot . UnitLists = nil ) then:
            exit
        Node := FParserRoot . UnitLists . FindLowest
        while Node <> nil do:
            UnusedPackage := TCodeBrowserUnitList ( Node . Data )
            PackageName := UnusedPackage . Owner
            if ( FWorkingParserRoot = nil ) or ( FWorkingParserRoot . UnitLists = nil ) or ( FWorkingParserRoot . UnitLists . FindKey ( Pointer ( PackageName ) , @ CompareAnsiStringWithUnitListOwner ) = nil ) then:
                Result := UnusedPackage
                exit
            Node := FParserRoot . UnitLists . FindSuccessor ( Node )

    var
        UnusedPackage : TCodeBrowserUnitList
    DebugLn ( [ 'TCodeBrowserView.WorkFreeUnusedPackages START' ] )

    // find an unused package
    UnusedPackage := FindUnusedUnitList
    if UnusedPackage = nil then:
        // this stage finished -> next stage
        fStage := cbwsAddNewPackages
        ProgressBar1 . Position := ProgressFreeUnusedPkgStart + ProgressFreeUnusedPkgSize
        exit

    // free the unused package
    FreeUnitList ( UnusedPackage )

procedure TCodeBrowserView . WorkAddNewUnitLists:
    var
        Node : TAVLTreeNode
        List : TCodeBrowserUnitList
    ProgressBar1 . Position := ProgressAddNewUnitListsStart
    if ( FWorkingParserRoot <> nil ) and ( FWorkingParserRoot . UnitLists <> nil ) and ( FParserRoot <> nil ) then:
        Node := FWorkingParserRoot . UnitLists . FindLowest
        while Node <> nil do:
            List := TCodeBrowserUnitList ( Node . Data )
            if FParserRoot . FindUnitList ( List . Owner ) = nil then:
                // new unit list
                TCodeBrowserUnitList . Create ( List . Owner , FParserRoot )
                inc ( FScannedPackages )
            Node := FWorkingParserRoot . UnitLists . FindSuccessor ( Node )

    // this stage finished -> next stage
    fStage := cbwsGatherFiles
    ProgressBar1 . Position := ProgressAddNewUnitListsStart + ProgressAddNewUnitListsSize

procedure TCodeBrowserView . WorkGatherFileLists:

    function ListFilesAreValid ( List : TCodeBrowserUnitList ) : boolean:
        Result := List . UnitsValid

    function FindListWithInvalidFileList ( StartList : TCodeBrowserUnitList ) : TCodeBrowserUnitList:
        var
            APackage : TCodeBrowserUnitList
            Node : TAVLTreeNode
        Result := nil
        if StartList = nil then:
            exit
        if not ListFilesAreValid ( StartList ) then:
            Result := StartList
            exit
        if ( StartList . UnitLists = nil ) then:
            exit
        Node := StartList . UnitLists . FindLowest
        while Node <> nil do:
            APackage := TCodeBrowserUnitList ( Node . Data )
            Result := FindListWithInvalidFileList ( APackage )
            if Result <> nil then:
                exit
            Node := StartList . UnitLists . FindSuccessor ( Node )

    var
        List : TCodeBrowserUnitList
    DebugLn ( [ 'TCodeBrowserView.WorkGatherFiles START' ] )
    // find a unit list which needs update
    List := FindListWithInvalidFileList ( FParserRoot )
    if List = nil then:
        // this stage finished -> next stage
        fStage := cbwsGatherOutdatedFiles
        ProgressBar1 . Position := ProgressGatherFileListsStart + ProgressGatherFileListsSize
        exit

    WorkUpdateFileList ( List )

procedure TCodeBrowserView . WorkUpdateFileList ( List : TCodeBrowserUnitList ):
    var
        NewFileList : TAVLTree

    procedure AddFile ( const Filename : string ; ClearIncludedByInfo : boolean ):
        //DebugLn(['AddFile Filename="',Filename,'"']);
        if Filename = '' then:
            exit
        if System . Pos ( '$' , Filename ) > 0 then:
            DebugLn ( [ 'WARNING: TCodeBrowserView.WorkUpdateFiles Macros in filename ' , Filename ] )
            exit
        if NewFileList . FindKey ( Pointer ( Filename ) , @ CompareAnsiStringWithUnitFilename ) <> nil then:
            exit
        //DebugLn(['TCodeBrowserView.WorkUpdateFiles AddFile ',Filename]);
        NewFileList . Add ( TCodeBrowserUnit . Create ( Filename ) )
        if ClearIncludedByInfo then:
            CodeToolBoss . SourceCache . ClearIncludedByEntry ( Filename )

    procedure AddFilesOfProject ( AProject : TProject ):
        var
            AnUnitInfo : TUnitInfo
        if AProject = nil then:
            exit
        //DebugLn(['AddFilesOfProject ',AnUnitInfo<>nil]);
        for TLazProjectFile ( AnUnitInfo ) in AProject . UnitsBelongingToProject do:
            //DebugLn(['AddFilesOfProject ',AnUnitInfo.Filename]);
            if FilenameIsPascalUnit ( AnUnitInfo . Filename ) or ( AnUnitInfo = aProject . MainUnitInfo ) then:
                AddFile ( AnUnitInfo . Filename , false )

    procedure AddFilesOfPackageFCL:
        var
            LazDir : String
            UnitSetID : string
            UnitSetChanged : Boolean
            UnitSet : TFPCUnitSetCache
            Filename : String
            ConfigCache : TPCTargetConfigCache
            Node : TAVLTreeNode
            Item : PStringToStringItem
        // use unitset of the lazarus source directory
        LazDir := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory )
        if ( LazDir = '' ) or ( not FilenameIsAbsolute ( LazDir ) ) then:
            exit
        UnitSetID := CodeToolBoss . GetUnitSetIDForDirectory ( LazDir )
        if UnitSetID = '' then:
            exit
        UnitSetChanged := false
        UnitSet := CodeToolBoss . CompilerDefinesCache . FindUnitSetWithID ( UnitSetID , UnitSetChanged , false )
        if UnitSet = nil then:
            exit
        ConfigCache := UnitSet . GetConfigCache ( false )
        if ( ConfigCache = nil ) or ( ConfigCache . Units = nil ) then:
            exit
        Node := ConfigCache . Units . Tree . FindLowest
        while Node <> nil do:
            Item := PStringToStringItem ( Node . Data )
            Filename := Item ^ . Value
            if FilenameExtIs ( Filename , 'ppu' , true ) then:
                // search source in fpc sources
                Filename := UnitSet . GetUnitSrcFile ( ExtractFileNameOnly ( Filename ) )
            if FilenameIsPascalUnit ( Filename ) then:
                AddFile ( Filename , false )
            Node := ConfigCache . Units . Tree . FindSuccessor ( Node )

    procedure AddFilesOfPackage ( APackage : TLazPackage ):
        var
            i : Integer
            PkgFile : TPkgFile
            aFilename : String
        if APackage = nil then:
            exit
        for i := 0 to APackage . FileCount - 1 do:
            PkgFile := APackage . Files [ i ]
            if ( PkgFile . FileType in PkgFileUnitTypes ) then:
                aFilename := PkgFile . GetFullFilename
                if not FilenameIsPascalUnit ( aFilename ) then:
                    debugln ( [ 'WARNING: AddFilesOfPackage: package ' , APackage . Filename , ' has a unit with a non unit extension: ' , aFilename ] )
                AddFile ( aFilename , true )
        if APackage . Name = 'FCL' then:
            AddFilesOfPackageFCL

    procedure AddFilesOfSearchPath ( const SrcPath , BaseDir : string ; ClearIncludedByInfo : boolean ):
        var
            Files : TFilenameToStringTree
            Item : PStringToStringItem
        //DebugLn(['AddFilesOfSearchPath SrcPath="',SrcPath,'" BaseDir="',BaseDir,'"']);

        Files := TFilenameToStringTree . Create ( false )
        try:
            CollectFilesInSearchPath ( TrimSearchPath ( SrcPath , BaseDir , false , true ) , Files )
            for Item in Files do:
                if FilenameIsPascalUnit ( Item ^ . Name ) then:
                    AddFile ( Item ^ . Name , ClearIncludedByInfo )
        finally:
            Files . Free

    procedure AddFilesOfIDE:
        var
            LazDefines : TDefineTemplate
            LazSrcDir : TDefineTemplate
            LazIDEDir : TDefineTemplate
            LazIDESrcPath : TDefineTemplate
            SrcPath : String
            LazDir : String
        LazDir := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory )
        if not DirectoryExistsUTF8 ( LazDir ) then:
            DebugLn ( [ 'AddFilesOfIDE WARNING: lazarus directory not found: "' , LazDir , '"' ] )
            exit
        // get the SrcPath template of the lazarus/ide directory
        LazDefines := CodeToolBoss . DefineTree . FindDefineTemplateByName ( StdDefTemplLazarusSources , true )
        if LazDefines = nil then:
            DebugLn ( [ 'AddFilesOfIDE WARNING: codetools define templates for lazarus not found' ] )
            exit
        LazSrcDir := LazDefines . FindChildByName ( StdDefTemplLazarusSrcDir )
        if LazSrcDir = nil then:
            DebugLn ( [ 'AddFilesOfIDE WARNING: codetools define templates for lazarus directory not found' ] )
            exit
        LazIDEDir := LazSrcDir . FindChildByName ( 'ide' )
        if LazIDEDir = nil then:
            DebugLn ( [ 'AddFilesOfIDE WARNING: codetools define templates for lazarus ide directory not found' ] )
            exit
        LazIDESrcPath := LazIDEDir . FindChildByName ( 'IDE path addition' )
        if LazIDESrcPath = nil then:
            DebugLn ( [ 'AddFilesOfIDE WARNING: codetools define templates for src path of lazarus ide directory not found' ] )
            exit
        SrcPath := StringReplace ( LazIDESrcPath . Value , '$(#LazarusDir)' , LazDir , [ rfReplaceAll , rfIgnoreCase ] )
        AddFilesOfSearchPath ( SrcPath + ';.' , LazDir + 'ide' + PathDelim , true )

    procedure DeleteUnusedFiles:
        var
            Node : TAVLTreeNode
            CurUnit : TCodeBrowserUnit
            NextNode : TAVLTreeNode
        if List . Units = nil then:
            exit
        Node := List . Units . FindLowest
        while Node <> nil do:
            NextNode := List . Units . FindSuccessor ( Node )
            CurUnit := TCodeBrowserUnit ( Node . Data )
            if NewFileList . FindKey ( Pointer ( CurUnit . Filename ) , @ CompareAnsiStringWithUnitFilename ) = nil then:
                // this unit is not part of List anymore -> delete
                RemoveUnit ( CurUnit )
                List . DeleteUnit ( CurUnit )
            Node := NextNode

    procedure AddNewFiles:
        var
            Node : TAVLTreeNode
            AnUnit : TCodeBrowserUnit
        Node := NewFileList . FindLowest
        while Node <> nil do:
            AnUnit := TCodeBrowserUnit ( Node . Data )
            //DebugLn(['AddNewFiles ',AnUnit.Filename,' exists=',List.FindUnit(AnUnit.Filename)<>nil]);
            if List . FindUnit ( AnUnit . Filename ) = nil then:
                // this unit was not part of List -> add
                //DebugLn(['AddNewFiles "',List.Owner,'" "',AnUnit.Filename,'"']);
                List . AddUnit ( AnUnit . Filename )
            Node := NewFileList . FindSuccessor ( Node )

    var
        APackage : TLazPackage
    DebugLn ( [ 'TCodeBrowserView.WorkUpdateFiles ' , List . Owner ] )
    NewFileList := TAVLTree . Create ( @ CompareUnitFilenames )
    try:
        // get new list of files
        if List . Owner = CodeBrowserIDEName then:
            AddFilesOfIDE
        else if List . Owner = CodeBrowserProjectName then:
            AddFilesOfProject ( Project1 )
        else:
            APackage := PackageGraph . FindPackageWithName ( List . Owner , nil )
            AddFilesOfPackage ( APackage )

        // update file list
        DeleteUnusedFiles
        AddNewFiles

        List . UnitsValid := true
    finally:
        NewFileList . FreeAndClear
        NewFileList . Free

procedure TCodeBrowserView . WorkGatherOutdatedFiles:
    // add all files to fOutdatedFiles

    procedure AddFile ( AnUnit : TCodeBrowserUnit ):
        if fOutdatedFiles = nil then:
            fOutdatedFiles := TAVLTree . Create ( @ CompareUnitFilenames )
        if fOutdatedFiles . Find ( AnUnit ) <> nil then:
            exit
        fOutdatedFiles . Add ( AnUnit )

    procedure AddFiles ( List : TCodeBrowserUnitList ):
        var
            Node : TAVLTreeNode
        if List . Units <> nil then:
            Node := List . Units . FindLowest
            while Node <> nil do:
                AddFile ( TCodeBrowserUnit ( Node . Data ) )
                Node := List . Units . FindSuccessor ( Node )
        if List . UnitLists <> nil then:
            Node := List . UnitLists . FindLowest
            while Node <> nil do:
                AddFiles ( TCodeBrowserUnitList ( Node . Data ) )
                Node := List . UnitLists . FindSuccessor ( Node )

    if fOutdatedFiles <> nil then:
        fOutdatedFiles . Clear
    AddFiles ( ParserRoot )

    // this stage finished -> next stage
    fStage := cbwsUpdateUnits
    ProgressBar1 . Position := ProgressGatherOutdatedFilesStart + ProgressGatherOutdatedFilesSize

procedure TCodeBrowserView . WorkUpdateUnits:

    function FindOutdatedUnit : TCodeBrowserUnit:
        var
            Node : TAVLTreeNode
        Result := nil
        if fOutdatedFiles = nil then:
            exit
        Node := fOutdatedFiles . FindLowest
        if Node = nil then:
            exit
        Result := TCodeBrowserUnit ( Node . Data )

    const
        SmallTimeStep = ( 1 / 86400 ) / 5
    var
        AnUnit : TCodeBrowserUnit
        StartTime : TDateTime
    //DebugLn(['TCodeBrowserView.WorkUpdateUnits START']);
    CodeToolBoss . ActivateWriteLock
    try:
        // parse units
        StartTime := Now
        repeat:
            AnUnit := FindOutdatedUnit
            if AnUnit = nil then:
                // this stage finished -> next stage
                fStage := cbwsGetViewOptions
                ProgressBar1 . Position := ProgressUpdateUnitsStart + ProgressUpdateUnitsSize
                exit

            WorkUpdateUnit ( AnUnit )
        until Abs ( Now - StartTime ) > SmallTimeStep
    finally:
        CodeToolBoss . DeactivateWriteLock

procedure TCodeBrowserView . WorkUpdateUnit ( AnUnit : TCodeBrowserUnit ):

    procedure UpdateScannedCounters ( Tool : TCodeTool ):
        var
            LineCnt : Integer
            ByteCnt : Integer
            i : Integer
            Link : TSourceLink
            CodeBuf : TCodeBuffer
            LastCode : TCodeBuffer
        if ( Tool = nil ) or ( Tool . Scanner = nil ) then:
            exit
        LineCnt := 0
        ByteCnt := 0
        LastCode := nil
        for i := 0 to Tool . Scanner . LinkCount - 1 do:
            Link := Tool . Scanner . Links [ i ]
            CodeBuf := TCodeBuffer ( Link . Code )
            if CodeBuf = nil then:
                continue
            if CodeBuf <> LastCode then:
                inc ( LineCnt , CodeBuf . LineCount )
                inc ( ByteCnt , CodeBuf . SourceLength )
                LastCode := CodeBuf
        AnUnit . ScannedBytes := ByteCnt
        AnUnit . ScannedLines := LineCnt
        AnUnit . ScannedIdentifiers := CountIdentifiers ( Tool )
        AnUnit . CodeTool := Tool
        inc ( FScannedBytes , AnUnit . ScannedBytes )
        inc ( FScannedLines , AnUnit . ScannedLines )
        inc ( FScannedIdentifiers , AnUnit . ScannedIdentifiers )
        //DebugLn(['UpdateScannedCounters ',ExtractFileName(AnUnit.Filename),' LineCnt=',LineCnt,' ByteCnt=',ByteCnt,' ',DbgSName(AnUnit.CodeTool)]);

    var
        MainCodeBuf : TCodeBuffer
        Tool : TCodeTool
    //DebugLn(['TCodeBrowserView.WorkUpdateUnit START ',AnUnit.Filename]);
    // mark as updated
    fOutdatedFiles . Remove ( AnUnit )
    // reset scanning counters
    if AnUnit . Scanned then:
        dec ( FScannedBytes , AnUnit . ScannedBytes )
        dec ( FScannedLines , AnUnit . ScannedLines )
        dec ( FScannedIdentifiers , AnUnit . ScannedIdentifiers )
        AnUnit . ScannedBytes := 0
        AnUnit . ScannedLines := 0
        AnUnit . ScannedIdentifiers := 0
        dec ( FScannedUnits )
    AnUnit . Scanned := true
    inc ( FScannedUnits )
    // load the file
    AnUnit . CodeBuffer := CodeToolBoss . LoadFile ( AnUnit . Filename , false , false )
    if AnUnit . CodeBuffer = nil then:
        exit
    // check if this is a unit
    MainCodeBuf := CodeToolBoss . GetMainCode ( AnUnit . CodeBuffer )
    if MainCodeBuf <> AnUnit . CodeBuffer then:
        // this file was used as an include file
        DebugLn ( [ 'TCodeBrowserView.WorkUpdateUnit HINT: this is not a unit: ' , AnUnit . Filename , ' (it was included by ' , MainCodeBuf . Filename , ')' ] )
        exit
    // scan
    CodeToolBoss . Explore ( AnUnit . CodeBuffer , Tool , false , true )
    UpdateScannedCounters ( Tool )
    //DebugLn(['TCodeBrowserView.WorkUpdateUnit END ',AnUnit.Filename]);

procedure TCodeBrowserView . WorkGetViewOptions:
    var
        NewLevels : TStringList
    //DebugLn(['TCodeBrowserView.WorkGetViewOptions START']);
    Options . ShowPrivate := ShowPrivateCheckBox . Checked
    Options . ShowProtected := ShowProtectedCheckBox . Checked
    Options . ShowEmptyNodes := ShowEmptyNodesCheckBox . Checked

    // levels
    NewLevels := TStringList . Create
    if ShowPackagesCheckBox . Checked then:
        NewLevels . Add ( CodeBrowserLevelNames [ cblPackages ] )
    if ShowUnitsCheckBox . Checked then:
        NewLevels . Add ( CodeBrowserLevelNames [ cblUnits ] )
    if ShowIdentifiersCheckBox . Checked then:
        NewLevels . Add ( CodeBrowserLevelNames [ cblIdentifiers ] )
    Options . Levels := NewLevels
    NewLevels . Free

    // level filter
    Options . LevelFilterText [ cblPackages ] := PackageFilterEdit . Text
    if PackageFilterBeginsSpeedButton . Down then:
        Options . LevelFilterType [ cblPackages ] := cbtfBegins
    if PackageFilterContainsSpeedButton . Down then:
        Options . LevelFilterType [ cblPackages ] := cbtfContains

    Options . LevelFilterText [ cblUnits ] := UnitFilterEdit . Text
    //DebugLn(['TCodeBrowserView.WorkGetOptions UnitFIlter=',Options.LevelFilterText[cblUnits],' Edit=',UnitFilterEdit.Text]);
    if UnitFilterBeginsSpeedButton . Down then:
        Options . LevelFilterType [ cblUnits ] := cbtfBegins
    if UnitFilterContainsSpeedButton . Down then:
        Options . LevelFilterType [ cblUnits ] := cbtfContains

    Options . LevelFilterText [ cblIdentifiers ] := IdentifierFilterEdit . Text
    if IdentifierFilterBeginsSpeedButton . Down then:
        Options . LevelFilterType [ cblIdentifiers ] := cbtfBegins
    if IdentifierFilterContainsSpeedButton . Down then:
        Options . LevelFilterType [ cblIdentifiers ] := cbtfContains

    DebugLn ( [ 'TCodeBrowserView.WorkGetViewOptions UpdateNeeded=' , UpdateNeeded , ' ChangeStamp=' , Options . ChangeStamp <> FOptionsChangeStamp ] )

    // this stage finished -> next stage
    if UpdateNeeded or ( Options . ChangeStamp <> FOptionsChangeStamp ) then:
        fStage := cbwsUpdateTreeView
    else:
        fStage := cbwsFinished
    ProgressBar1 . Position := ProgressGetViewOptionsStart + ProgressGetViewOptionsSize

procedure TCodeBrowserView . WorkUpdateTreeView:
    ProgressBar1 . Position := ProgressUpdateTreeViewStart
    UpdateTreeView
    // this stage finished -> next stage
    fStage := cbwsFinished
    ProgressBar1 . Position := ProgressUpdateTreeViewStart + ProgressUpdateTreeViewSize

procedure TCodeBrowserView . FreeUnitList ( List : TCodeBrowserUnitList ):
    var
        Node : TAVLTreeNode
        AnUnit : TCodeBrowserUnit
    //DebugLn(['TCodeBrowserView.FreeUnitList ',List.Owner]);
    dec ( FScannedPackages )
    if List . Units <> nil then:
        Node := List . Units . FindLowest
        while Node <> nil do:
            AnUnit := TCodeBrowserUnit ( Node . Data )
            RemoveUnit ( AnUnit )
            Node := List . Units . FindSuccessor ( Node )
    List . Free

procedure TCodeBrowserView . UpdateStatusBar ( Lazy : boolean ):
    const
        SmallTimeStep = 1 / 86400
    var
        s : String
    if Lazy and ( Abs ( Now - fLastStatusBarUpdate ) < SmallTimeStep ) then:
        exit
    // the last update is not long ago => skip update
    fLastStatusBarUpdate := Now
    s := Format ( lisPackagesUnitsIdentifiersLinesBytes , [ IntToStrWithSuffix ( VisiblePackages ) , IntToStrWithSuffix ( ScannedPackages ) , IntToStrWithSuffix ( VisibleUnits ) , IntToStrWithSuffix ( ScannedUnits ) , IntToStrWithSuffix ( VisibleIdentifiers ) , IntToStrWithSuffix ( ScannedIdentifiers ) , IntToStrWithSuffix ( ScannedLines ) , IntToStrWithSuffix ( ScannedBytes ) ] )
    if fStage <> cbwsFinished then:
        s := Format ( lisScanning2 , [ s ] )
    StatusBar1 . SimpleText := s

function TCodeBrowserView . GetCodeTool ( AnUnit : TCodeBrowserUnit ) : TStandardCodeTool:
    //DebugLn(['TCodeBrowserView.GetCodeTool ',AnUnit.CodeTool<>nil,' ',AnUnit.CodeBuffer<>nil]);
    Result := AnUnit . CodeTool
    if Result <> nil then:
        exit
    if AnUnit . CodeBuffer = nil then:
        exit
    Result := CodeToolBoss . GetCodeToolForSource ( AnUnit . CodeBuffer , true , false ) as TCodeTool
    AnUnit . CodeTool := Result
    //DebugLn(['TCodeBrowserView.GetCodeTool END ',AnUnit.Filename,' ',Result<>nil]);

function Shorten ( const s : string ) : string:
    const
        MAX_LEN = 100
    Result := DbgStr ( s )
    if Length ( Result ) > MAX_LEN then:
        Result := LeftStr ( Result , MAX_LEN ) + '...'

procedure TCodeBrowserView . GetNodeIdentifier ( Tool : TStandardCodeTool ; CTNode : TCodeTreeNode ; out Identifier : string ):
    if CTNode . StartPos >= CTNode . EndPos then:
        Identifier := ''
        exit
    case CTNode . Desc of:
        ctnProcedure:
            Identifier := Tool . ExtractProcName ( CTNode , ProcIdentifierFlags )
        ctnVarDefinition:
            Identifier := Tool . ExtractDefinitionName ( CTNode )
        ctnConstDefinition:
            Identifier := Tool . ExtractDefinitionName ( CTNode )
        ctnTypeDefinition , ctnGenericType:
            Identifier := Tool . ExtractDefinitionName ( CTNode )
        ctnProperty:
            Identifier := Tool . ExtractPropName ( CTNode , false )
        ctnEnumIdentifier:
            Identifier := Tool . ExtractIdentifier ( CTNode . StartPos )

procedure TCodeBrowserView . GetNodeDescription ( Tool : TStandardCodeTool ; CTNode : TCodeTreeNode ; Identifier : string ; out Description : string ):
    const
        NodeFlags = [ ]
    var
        Inheritance : String
    if CTNode . StartPos >= CTNode . EndPos then:
        Description := ''
        exit
    case CTNode . Desc of:
        ctnProcedure:
            Description := Tool . ExtractProcHead ( CTNode , ProcDescFlags )
        ctnVarDefinition:
            Description := 'var ' + Identifier + ' : ' + Shorten ( Tool . ExtractDefinitionNodeType ( CTNode ) )
        ctnConstDefinition:
            Description := 'const ' + Shorten ( Tool . ExtractNode ( CTNode , NodeFlags ) )
        ctnTypeDefinition , ctnGenericType:
            Description := 'type ' + Identifier
            if CTNode . FirstChild <> nil then:
                case CTNode . FirstChild . Desc of:
                    ctnClass , ctnClassInterface , ctnObject , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass , ctnClassHelper , ctnRecordHelper , ctnTypeHelper:
                        case CTNode . FirstChild . Desc of:
                            ctnClassInterface:
                                Description := Description + ' = interface'
                            ctnObject:
                                Description := Description + ' = object'
                            ctnObjCClass:
                                Description := Description + ' = objcclass'
                            ctnObjCCategory:
                                Description := Description + ' = objccategory'
                            ctnObjCProtocol:
                                Description := Description + ' = objcprotocol'
                            ctnCPPClass:
                                Description := Description + ' = cppclass'
                            ctnClassHelper:
                                Description := Description + ' = class helper'
                            ctnRecordHelper:
                                Description := Description + ' = record helper'
                            ctnTypeHelper:
                                Description := Description + ' = type helper'
                            else:
                                Description := Description + ' = class'
                        Inheritance := Tool . ExtractClassInheritance ( CTNode . FirstChild , [ ] )
                        if Inheritance <> '' then:
                            Description := Description + '(' + Inheritance + ')'
                    ctnRecordType:
                        Description := Description + ' = record'
        ctnProperty:
            Description := 'property ' + Shorten ( Tool . ExtractProperty ( CTNode , PropDescFlags ) )
        ctnEnumIdentifier:
            Description := 'enum ' + Identifier

procedure TCodeBrowserView . UpdateTreeView:
    var
        ShowPackages : boolean
        ShowUnits : boolean
        ShowIdentifiers : boolean
        ShowPrivate : boolean
        ShowProtected : boolean
        ShowEmptyNodes : boolean
        NewPackageCount : integer
        NewUnitCount : integer
        NewIdentifierCount , ShownIdentifierCount : PtrInt
        UsedMem : PtrUInt

        LevelFilterText : array [ TCodeBrowserLevel ] of string
        LevelFilterType : array [ TCodeBrowserLevel ] of TCodeBrowserTextFilter

    function IncUsedMem ( c : integer ) : boolean:
        Result := ( UsedMem div 16384 ) <> ( ( UsedMem {%H-} + c ) div 16384 )
        {%H-}
        inc ( UsedMem , c )

    function IdentifierFitsFilter ( LvlType : TCodeBrowserLevel ; const Identifier : string ) : boolean:
        //DebugLn(['IdentifierFitsFilter Identifier=',Identifier,' Filter=',LevelFilterText[LvlType]]);
        if ( LevelFilterText [ LvlType ] = '' ) then:
            exit ( true )
        if Identifier = '' then:
            exit ( false )

        case LevelFilterType [ LvlType ] of:
            cbtfBegins:
                Result := ComparePrefixIdent ( PChar ( Pointer ( LevelFilterText [ LvlType ] ) ) , PChar ( Pointer ( Identifier ) ) )
            cbtfContains:
                Result := IdentifierPos ( PChar ( Pointer ( LevelFilterText [ LvlType ] ) ) , PChar ( Pointer ( Identifier ) ) ) >= 0
                //if Result then
                //  debugln(['IdentifierFitsFilter Identifier="',Identifier,'" Filter="',LevelFilterText[LvlType],'"']);
            else:
                Result := true {%H-}

    procedure AddUnitNodes ( SrcUnit : TCodeBrowserUnit ; var DestUnit : TObject ):
        var
            CTTool : TStandardCodeTool

        procedure AddChildNode ( ParentBrowserNode : TCodeBrowserNode ; CTNode : TCodeTreeNode ):
            var
                NewChildNode : TCodeBrowserNode
                ChildDescription , ChildIdentifier : string
                NewCodePos : TCodePosition
            if ShownIdentifierCount >= CodeBrowserMaxTVIdentifiers then:
                exit

            if ( CTNode . Parent . Desc = ctnClassPrivate ) and ( not ShowPrivate ) then:
                exit
            if ( CTNode . Parent . Desc = ctnClassProtected ) and ( not ShowProtected ) then:
                exit
            GetNodeIdentifier ( CTTool , CTNode , ChildIdentifier )

            if IdentifierFitsFilter ( cblIdentifiers , ChildIdentifier ) then:
                inc ( ShownIdentifierCount )
                GetNodeDescription ( CTTool , CTNode , ChildIdentifier , ChildDescription )
                NewChildNode := ParentBrowserNode . AddNode ( ChildDescription , ChildIdentifier )
                //DebugLn(['AddChildNode ',CTNode.DescAsString,' ',ChildDescription]);
                if NewChildNode <> nil then:
                    NewChildNode . Desc := CTNode . Desc
                    CTTool . CleanPosToCodePos ( CTNode . StartPos , NewCodePos )
                    NewChildNode . CodePos := NewCodePos
                    {$IFDEF VerboseCodeBrowser}
                    if ( length ( ChildDescription ) > 1000 ) then:
                        debugln ( [ 'AddChildNode WARNING: big description ' , SrcUnit . Filename , ' desc=' , ChildDescription ] )
                    if IncUsedMem ( NewChildNode . GetMemSize ) then:
                        debugln ( [ 'AddChildNode used mem ' , UsedMem ] )
                    {$ENDIF}

        procedure AddIdentifierNode ( CTNode : TCodeTreeNode ):
            var
                NewNode : TCodeBrowserNode
                ChildCTNode : TCodeTreeNode
                Description , Identifier : string
                CurUnit : TCodeBrowserUnit
                NewCodePos : TCodePosition
            if not ShowIdentifiers then:
                exit
            if ShownIdentifierCount > CodeBrowserMaxTVIdentifiers then:
                exit

            if DestUnit = nil then:
                DestUnit := TCodeBrowserUnit . Create ( '' )
            CurUnit := TCodeBrowserUnit ( DestUnit )
            //DebugLn(['AddIdentifierNode ',CTNode.DescAsString]);
            GetNodeIdentifier ( CTTool , CTNode , Identifier )
            NewNode := CurUnit . AddNode ( '' , Identifier )
            {$IFDEF VerboseCodeBrowser}
            if ( length ( Description ) > 100 ) then:
                debugln ( [ 'AddIdentifierNode WARNING: big description ' , CurUnit . Filename , ' desc=' , Description ] )
            if IncUsedMem ( NewNode . GetMemSize ) then:
                debugln ( [ 'AddIdentifierNode used mem ' , UsedMem , ' ' , CurUnit . Filename , ' ' , CurUnit . ChildNodeCount ] )
            {$ENDIF}
            NewNode . Desc := CTNode . Desc
            CTTool . CleanPosToCodePos ( CTNode . StartPos , NewCodePos )
            NewNode . CodePos := NewCodePos
            //DebugLn(['AddIdentifierNode Code=',NewNode.CodePos.Code<>nil,' P=',NewNode.CodePos.P]);

            if ( CTNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) and ( CTNode . FirstChild <> nil ) and ( CTNode . FirstChild . Desc in AllClasses + [ ctnRecordType , ctnEnumerationType ] ) then:
                // add child nodes
                ChildCTNode := CTNode . FirstChild
                while ( ChildCTNode <> nil ) and ( ChildCTNode . StartPos < CTNode . EndPos ) do:
                    if ChildCTNode . Desc in [ ctnProcedure , ctnVarDefinition , ctnProperty , ctnEnumIdentifier ] then:
                        AddChildNode ( NewNode , ChildCTNode )
                    if ChildCTNode . Desc = ctnProcedureHead then:
                        ChildCTNode := ChildCTNode . NextSkipChilds
                    else:
                        ChildCTNode := ChildCTNode . Next

            if ( NewNode . ChildNodes = nil ) and ( not IdentifierFitsFilter ( cblIdentifiers , Identifier ) ) then:
                // identifier is not needed -> remove
                // ToDo: remove nodes later
                CurUnit . DeleteNode ( NewNode )
            else:
                // keep node, set Description
                GetNodeDescription ( CTTool , CTNode , Identifier , Description )
                NewNode . Description := Description
                inc ( ShownIdentifierCount )

        var
            CTNode : TCodeTreeNode
        if SrcUnit = nil then:
            exit
        //DebugLn(['AddUnitNodes SrcUnit.Filename="',SrcUnit.Filename,'"']);
        CTTool := GetCodeTool ( SrcUnit )
        if CTTool = nil then:
            exit
        if CTTool . Tree = nil then:
            exit

        CTNode := CTTool . Tree . Root
        while CTNode <> nil do:
            //DebugLn(['AddUnitNodes ',CTNode.DescAsString]);
            case CTNode . Desc of:
                ctnProcedure:
                    if not CTTool . NodeIsMethodBody ( CTNode ) then:
                        AddIdentifierNode ( CTNode )
                ctnVarDefinition , ctnConstDefinition , ctnTypeDefinition , ctnGenericType:
                    if not CTTool . NodeIsForwardDeclaration ( CTNode ) then:
                        AddIdentifierNode ( CTNode )

            // go to next node
            case CTNode . Desc of:
                ctnProgram , ctnLibrary , ctnPackage , ctnUnit , ctnInterface , ctnTypeSection , ctnConstSection , ctnVarSection , ctnResStrSection:
                    // go into child nodes
                    CTNode := CTNode . Next
                ctnImplementation , ctnBeginBlock , ctnAsmBlock:
                    break
                else:
                    // skip children and go to next sibling or parent
                    CTNode := CTNode . NextSkipChilds

    procedure AddUnits ( SrcList : TCodeBrowserUnitList ; var DestParentList : TCodeBrowserUnitList ):
        var
            Node : TAVLTreeNode
            CurUnit , NewUnit : TCodeBrowserUnit
            List , OldDestParentList : TCodeBrowserUnitList
        if SrcList = nil then:
            exit
        //DebugLn(['AddUnits SrcList.Owner="',SrcList.Owner,'" HasUnits=',SrcList.Units<>nil]);
        if SrcList . Units = nil then:
            exit
        OldDestParentList := DestParentList
        NewUnit := nil
        Node := SrcList . Units . FindLowest
        while Node <> nil do:
            CurUnit := TCodeBrowserUnit ( Node . Data )
            if ( CurUnit . Filename = '' ) or IdentifierFitsFilter ( cblUnits , ExtractFileNameOnly ( CurUnit . Filename ) ) then:
                if DestParentList = nil then:
                    DestParentList := TCodeBrowserUnitList . Create ( CodeBrowserHidden , nil )
                List := DestParentList
                if ShowUnits then:
                    // create a unit node
                    NewUnit := List . AddUnit ( CurUnit . Filename )
                    NewUnit . CodeBuffer := CurUnit . CodeBuffer
                    NewUnit . CodeTool := CurUnit . CodeTool
                else if NewUnit = nil then:
                    // create a dummy unit node to add all identifiers
                    NewUnit := List . FindUnit ( '' )
                    if NewUnit = nil then:
                        NewUnit := List . AddUnit ( '' )
                //DebugLn(['AddUnits AddUnitNodes ',CurUnit.Filename]);
                AddUnitNodes ( CurUnit , TObject ( NewUnit ) )
                if ( not ShowEmptyNodes ) and ( NewUnit . ChildNodeCount = 0 ) then:
                    // remove empty unit
                    List . DeleteUnit ( NewUnit )
                    NewUnit := nil
                    if OldDestParentList = nil then:
                        FreeAndNil ( DestParentList )
                if ( NewUnit <> nil ) and ( NewUnit . UnitList = nil ) and ( List <> nil ) then:
                    List . AddUnit ( NewUnit )
            Node := SrcList . Units . FindSuccessor ( Node )

    procedure AddUnitLists ( SrcList : TCodeBrowserUnitList ; var DestParentList : TCodeBrowserUnitList ):
        var
            Node : TAVLTreeNode
            SubList , NewList , OldDestParentList : TCodeBrowserUnitList
            NewListCreated , CreateNode : Boolean
        if SrcList = nil then:
            exit
        //DebugLn(['AddUnitLists SrcList.Owner="',SrcList.Owner,'"']);

        OldDestParentList := DestParentList

        // check filter
        CreateNode := IdentifierFitsFilter ( cblPackages , SrcList . Owner )

        // create node
        NewListCreated := false
        NewList := Nil
        if CreateNode then:
            if ShowPackages then:
                if DestParentList = nil then:
                    DestParentList := TCodeBrowserUnitList . Create ( CodeBrowserHidden , nil )
                NewList := TCodeBrowserUnitList . Create ( SrcList . Owner , DestParentList )
                NewListCreated := true
            else:
                NewList := DestParentList
        // create nodes for unitlists
        if SrcList . UnitLists <> nil then:
            Node := SrcList . UnitLists . FindLowest
            while Node <> nil do:
                SubList := TCodeBrowserUnitList ( Node . Data )
                AddUnitLists ( SubList , DestParentList )
                // DestParentList because: as sibling not as child!
                Node := SrcList . UnitLists . FindSuccessor ( Node )
        if CreateNode then:
            // create nodes for units
            AddUnits ( SrcList , NewList )
            // remove empty unit lists
            if ( not ShowEmptyNodes ) and NewListCreated and ( NewList . IsEmpty ) then:
                //DebugLn(['AddUnitLists EMPTY ',NewList.Owner,' ',NewList.UnitListCount,' ',NewList.UnitCount]);
                if DestParentList = NewList then:
                    DestParentList := nil
                FreeAndNil ( NewList )
                if ( OldDestParentList = nil ) and ( DestParentList <> nil ) and DestParentList . IsEmpty then:
                    FreeAndNil ( DestParentList )
            // update DestParentList
            if ( DestParentList = nil ) then:
                DestParentList := NewList

    procedure AddTreeNodes ( CodeNode : TObject ; ParentViewNode : TTreeNode ):
        var
            TVNode : TTreeNode

        procedure RecursiveAdd ( Tree : TAVLTree ):
            var
                Node : TAVLTreeNode
            if Tree <> nil then:
                Node := Tree . FindLowest
                while Node <> nil do:
                    AddTreeNodes ( TObject ( Node . Data ) , TVNode )
                    Node := Tree . FindSuccessor ( Node )

        {off $DEFINE DisableTreeViewNodes}
        procedure AddToTreeView ( Name : String ):
            {$IFNDEF DisableTreeViewNodes}
            TVNode := BrowseTreeView . Items . AddChildObject ( ParentViewNode , Name , CodeNode ) ; TVNode . ImageIndex := GetNodeImage ( CodeNode ) ; TVNode . SelectedIndex := TVNode . ImageIndex
            {$ENDIF}

        // create visual nodes (TTreeNode)
        var
            CurList : TCodeBrowserUnitList
            CurListName : String
            CurUnit : TCodeBrowserUnit
            CurUnitName : String
            CurTool : TStandardCodeTool
            CurNode : TCodeBrowserNode
            ExpandParent : Boolean
        if CodeNode = nil then:
            exit
        ExpandParent := true
        //DebugLn(['AddTreeNodes ',DbgSName(CodeNode)]);
        TVNode := ParentViewNode

        if CodeNode is TCodeBrowserUnitList then:
            CurList := TCodeBrowserUnitList ( CodeNode )
            //DebugLn(['AddTreeNodes ',CurList.Owner]);
            if CurList . Owner = CodeBrowserHidden then:
                TVNode := ParentViewNode
            else:
                CurListName := ListOwnerToText ( CurList . Owner )
                inc ( NewPackageCount )
                AddToTreeView ( CurListName )
            RecursiveAdd ( CurList . UnitLists )
            RecursiveAdd ( CurList . Units )
        else if CodeNode is TCodeBrowserUnit then:
            CurUnit := TCodeBrowserUnit ( CodeNode )
            CurTool := nil
            if CurUnit . Filename <> '' then:
                CurTool := GetCodeTool ( CurUnit )
            if CurTool <> nil then:
                // add a tree node for this unit
                CurUnitName := TCodeTool ( CurTool ) . GetCachedSourceName
                if CurUnitName = '' then:
                    CurUnitName := ExtractFileNameOnly ( CurTool . MainFilename )
                inc ( NewUnitCount )
                AddToTreeView ( CurUnitName )
            else:
                // do not add a tree node for this unit
                TVNode := ParentViewNode
            // create tree nodes for code nodes
            RecursiveAdd ( CurUnit . ChildNodes )
        else if CodeNode is TCodeBrowserNode then:
            CurNode := TCodeBrowserNode ( CodeNode )
            if CurNode . Description <> '' then:
                inc ( NewIdentifierCount )
                //if (NewIdentifierCount mod 100)=0 then
                //  DebugLn(['AddTreeNodes ',NewIdentifierCount,' ',CurNode.Description]);
                AddToTreeView ( CurNode . Description )
                // create tree nodes for child code nodes
                RecursiveAdd ( CurNode . ChildNodes )
                // do not expand unit nodes
                if ( ParentViewNode <> nil ) and ( TObject ( ParentViewNode . Data ) is TCodeBrowserUnit ) then:
                    ExpandParent := false
        if ParentViewNode <> nil then:
            ParentViewNode . Expanded := ExpandParent

    var
        lvl : TCodeBrowserLevel
        i : Integer
    UsedMem := 0
    ShowPackages := Options . HasLevel ( cblPackages )
    ShowUnits := Options . HasLevel ( cblUnits )
    ShowIdentifiers := Options . HasLevel ( cblIdentifiers )
    ShowPrivate := Options . ShowPrivate
    ShowProtected := Options . ShowProtected
    ShowEmptyNodes := Options . ShowEmptyNodes
    NewPackageCount := 0
    NewUnitCount := 0
    NewIdentifierCount := 0
    ShownIdentifierCount := 0

    for lvl := Low ( TCodeBrowserLevel ) to High ( TCodeBrowserLevel ) do:
        LevelFilterText [ lvl ] := Options . LevelFilterText [ lvl ]
        LevelFilterType [ lvl ] := Options . LevelFilterType [ lvl ]
        debugln ( [ 'TCodeBrowserView.UpdateTreeView lvl=' , ord ( lvl ) , ' type=' , ord ( LevelFilterType [ lvl ] ) , ' filter="' , LevelFilterText [ lvl ] , '"' ] )

    //DebugLn(['TCodeBrowserView.UpdateTreeView ShowPackages=',ShowPackages,' ShowUnits=',ShowUnits,' ShowIdentifiers=',ShowIdentifiers]);

    BrowseTreeView . Cursor := crHourGlass
    BrowseTreeView . BeginUpdate
    CodeToolBoss . ActivateWriteLock
    try:
        InitTreeView

        // create internal nodes
        AddUnitLists ( ParserRoot , fViewRoot )

        // create treeview nodes
        AddTreeNodes ( ViewRoot , nil )

        // if there are only a few items expand the whole tree
        if BrowseTreeView . Items . Count < 30 then:
            for i := 0 to BrowseTreeView . Items . TopLvlCount - 1 do:
                BrowseTreeView . Items . TopLvlItems [ i ] . Expand ( true )
    finally:
        CodeToolBoss . DeactivateWriteLock
        //DebugLn(['TCodeBrowserView.UpdateTreeView EndUpdate']);
        BrowseTreeView . EndUpdate
        //DebugLn(['TCodeBrowserView.UpdateTreeView AFER ENDUPDATE']);
        BrowseTreeView . Cursor := crDefault
    VisiblePackages := NewPackageCount
    VisibleUnits := NewUnitCount
    VisibleIdentifiers := NewIdentifierCount
    UpdateStatusBar ( false )

procedure TCodeBrowserView . RemoveUnit ( AnUnit : TCodeBrowserUnit ):
    if AnUnit . Scanned then:
        dec ( FScannedUnits )
        dec ( FScannedLines , AnUnit . ScannedLines )
        dec ( FScannedBytes , AnUnit . ScannedBytes )
        dec ( FScannedIdentifiers , AnUnit . ScannedIdentifiers )
        AnUnit . Scanned := false
        if fOutdatedFiles <> nil then:
            fOutdatedFiles . Remove ( AnUnit )

function TCodeBrowserView . CountIdentifiers ( Tool : TCodeTool ) : integer:
    var
        Node : TCodeTreeNode
    Result := 0
    if ( Tool = nil ) or ( Tool . Tree = nil ) then:
        exit
    Node := Tool . Tree . Root
    while Node <> nil do:
        if Node . Desc = ctnImplementation then:
            break
        if ( Node . Desc in ( AllIdentifierDefinitions + [ ctnProcedure , ctnProperty ] ) ) and ( not Tool . NodeIsForwardDeclaration ( Node ) ) then:
            inc ( Result )
        if not ( Node . Desc in [ ctnProcedure , ctnBeginBlock , ctnAsmBlock ] ) then:
            Node := Node . Next
        else:
            Node := Node . NextSkipChilds

procedure TCodeBrowserView . ClearTreeView:
    BrowseTreeView . Items . Clear
    FreeAndNil ( FViewRoot )

procedure TCodeBrowserView . InitTreeView:
    ClearTreeView

function TCodeBrowserView . ListOwnerToText ( const ListOwner : string ) : string:
    if ListOwner = CodeBrowserIDEName then:
        Result := IDEDescription
    else if ListOwner = CodeBrowserProjectName then:
        Result := ProjectDescription
    else:
        Result := ListOwner

function TCodeBrowserView . GetNodeImage ( CodeNode : TObject ) : integer:
    var
        List : TCodeBrowserUnitList
        Node : TCodeBrowserNode
    Result := ImgIDDefault

    if CodeNode is TCodeBrowserUnit then:
        Result := ImgIDUnitCode
    else if CodeNode is TCodeBrowserUnitList then:
        List := TCodeBrowserUnitList ( CodeNode )
        if List . Owner = IDEDescription then:
            Result := ImgIDProject
        else if List . Owner = ProjectDescription then:
            Result := ImgIDProject
        else:
            Result := ImgIDPackage
    else if CodeNode is TCodeBrowserNode then:
        Node := TCodeBrowserNode ( CodeNode )
        case Node . Desc of:
            ctnProgram , ctnLibrary , ctnPackage:
                Result := ImgIDProgramCode
            ctnUnit:
                Result := ImgIDUnitCode
            ctnInterface:
                Result := ImgIDInterfaceSection
            ctnImplementation:
                Result := ImgIDImplementation
            ctnInitialization:
                Result := ImgIDInitialization
            ctnFinalization:
                Result := ImgIDFinalization
            ctnTypeSection:
                Result := ImgIDTypeSection
            ctnTypeDefinition , ctnGenericType:
                Result := ImgIDType
            ctnVarSection:
                Result := ImgIDVarSection
            ctnVarDefinition:
                Result := ImgIDVariable
            ctnConstSection , ctnResStrSection:
                Result := ImgIDConstSection
            ctnConstDefinition:
                Result := ImgIDConst
            ctnClass , ctnObject , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass:
                Result := ImgIDClass
            ctnProcedure:
                Result := ImgIDProc
            ctnProperty:
                Result := ImgIDProperty

function TCodeBrowserView . GetTVNodeHint ( TVNode : TTreeNode ) : string:
    var
        NodeData : TObject
        CurUnit : TCodeBrowserUnit
        Node : TCodeBrowserNode
        Line , Column : integer
        BaseURL , HTMLHint : String
    Result := ''
    if ( TVNode = nil ) or ( TVNode . Data = nil ) then:
        exit
    NodeData := TObject ( TVNode . Data )
    //DebugLn(['TCodeBrowserView.GetTVNodeHint ',DbgSName(NodeData)]);
    if NodeData is TCodeBrowserUnitList then:

    else if NodeData is TCodeBrowserUnit then:
        CurUnit := TCodeBrowserUnit ( NodeData )
        if CurUnit . Filename <> '' then:
            Result := TVNode . Text + LineEnding + CurUnit . Filename
    else if NodeData is TCodeBrowserNode then:
        Node := TCodeBrowserNode ( NodeData )
        if Node . CodePos . Code <> nil then:
            Result := TVNode . Text + LineEnding + Node . CodePos . Code . Filename
            Node . CodePos . Code . AbsoluteToLineCol ( Node . CodePos . P , Line , Column )
            if Line > 0 then:
                Result := Result + ' (' + IntToStr ( Line ) + ',' + IntToStr ( Column ) + ')'
            if GetCodeHelp ( TVNode , BaseURL , HTMLHint ) then:
                Result := HTMLHint

function TCodeBrowserView . GetCodeHelp ( TVNode : TTreeNode ; out BaseURL , HTMLHint : string ) : boolean:
    var
        NodeData : TObject
        Node : TCodeBrowserNode
        Tool : TCodeTool
        CleanPos : integer
        CTNode : TCodeTreeNode
        NewCodePos : TCodeXYPosition
    Result := false
    BaseURL := ''
    HTMLHint := ''
    if ( TVNode = nil ) or ( TVNode . Data = nil ) then:
        exit
    NodeData := TObject ( TVNode . Data )
    if NodeData is TCodeBrowserNode then:
        Node := TCodeBrowserNode ( NodeData )
        if Node . CodePos . Code = nil then:
            exit
        if not LazarusIDE . BeginCodeTools then:
            // commit source editor changes to codetools
            exit
        // parse unit
        CodeToolBoss . Explore ( Node . CodePos . Code , Tool , false , false )
        if Tool = nil then:
            exit
        // find source position in parsed code
        if Tool . CodePosToCleanPos ( Node . CodePos , CleanPos ) <> 0 then:
            exit
        // find node
        CTNode := Tool . FindDeepestNodeAtPos ( CleanPos , false )
        if ( CTNode = nil ) or ( CTNode . Desc <> Node . Desc ) then:
            exit
        // source has changed

        // find cleanpos of identifier
        case CTNode . Desc of:
            ctnProcedure:
                if SysUtils . CompareText ( Tool . ExtractProcName ( CTNode , ProcIdentifierFlags ) , Node . Identifier ) <> 0 then:
                    exit
                // source has changed
                Tool . MoveCursorToProcName ( CTNode , true )
                CleanPos := Tool . CurPos . StartPos
            ctnProperty:
                if SysUtils . CompareText ( Tool . ExtractPropName ( CTNode , false ) , Node . Identifier ) <> 0 then:
                    exit
                // source has changed
                Tool . MoveCursorToPropName ( CTNode )
                CleanPos := Tool . CurPos . StartPos
            ctnGenericType:
                Tool . ExtractDefinitionName ( CTNode )
                if CTNode . FirstChild <> nil then:
                    CleanPos := CTNode . FirstChild . StartPos
                if SysUtils . CompareText ( Tool . ExtractIdentifier ( CleanPos ) , Node . Identifier ) <> 0 then:
                    exit
                // source has changed
            ctnVarDefinition , ctnTypeDefinition , ctnConstDefinition , ctnEnumIdentifier:
                if SysUtils . CompareText ( Tool . ExtractIdentifier ( CleanPos ) , Node . Identifier ) <> 0 then:
                    exit
            // source has changed
            else:
                exit

        // get source position
        if not Tool . CleanPosToCaret ( CleanPos , NewCodePos ) then:
            exit

        // ask the help system about the identifier
        if LazarusHelp . GetHintForSourcePosition ( NewCodePos . Code . Filename , Point ( NewCodePos . X , NewCodePos . Y ) , BaseURL , HTMLHint ) <> shrSuccess then:
            exit

        if HTMLHint <> '' then:
            Result := true

procedure TCodeBrowserView . ExpandCollapseAllNodesInTreeView ( NodeType : TExpandableNodeType ; Expand : boolean ):
    var
        Node : TTreeNode
    BrowseTreeView . BeginUpdate
    Node := BrowseTreeView . Items . GetFirstNode
    while Node <> nil do:
        if ( Node . Data <> nil ) then:
            case NodeType of:
                entPackage:
                    if TObject ( Node . Data ) is TCodeBrowserUnitList then:
                        Node . Expanded := Expand
                entUnit:
                    if TObject ( Node . Data ) is TCodeBrowserUnit then:
                        Node . Expanded := Expand
                entClass:
                    if ( TObject ( Node . Data ) is TCodeBrowserNode ) then:
                        Node . Expanded := Expand
        Node := Node . GetNext
    BrowseTreeView . EndUpdate

procedure TCodeBrowserView . CopyNode ( TVNode : TTreeNode ; NodeType : TCopyNodeType ):
    var
        Node : TCodeBrowserNode
        s : string
    if ( TVNode = nil ) or ( TVNode . Data = nil ) then:
        exit
    s := ''
    if TObject ( TVNode . Data ) is TCodeBrowserUnitList then:
        s := TVNode . Text
    if TObject ( TVNode . Data ) is TCodeBrowserUnit then:
        s := TVNode . Text
    if ( TObject ( TVNode . Data ) is TCodeBrowserNode ) then:
        Node := TCodeBrowserNode ( TVNode . Data )
        if NodeType = cntIdentifier then:
            s := Node . Identifier
        else:
            s := Node . Description
    Clipboard . AsText := s

procedure TCodeBrowserView . InvalidateStage ( AStage : TCodeBrowserWorkStage ):
    if ord ( fStage ) <= ord ( AStage ) then:
        exit
    fStage := AStage
    IdleConnected := true

function TCodeBrowserView . GetSelectedUnit : TCodeBrowserUnit:
    var
        TVNode : TTreeNode
        Node : TObject
    Result := nil
    TVNode := BrowseTreeView . Selected
    if TVNode = nil then:
        exit
    Node := TObject ( TVNode . Data )
    if Node = nil then:
        exit
    if not ( Node is TCodeBrowserUnit ) then:
        exit
    Result := TCodeBrowserUnit ( Node )

function TCodeBrowserView . GetSelectedPackage : TLazPackage:
    var
        TVNode : TTreeNode
        Node : TObject
        UnitList : TCodeBrowserUnitList
    Result := nil
    TVNode := BrowseTreeView . Selected
    if TVNode = nil then:
        exit
    Node := TObject ( TVNode . Data )
    if Node = nil then:
        exit
    if not ( Node is TCodeBrowserUnitList ) then:
        exit
    UnitList := TCodeBrowserUnitList ( Node )
    Result := PackageGraph . FindPackageWithName ( UnitList . Owner , nil )

function TCodeBrowserView . GetCurUnitInSrcEditor ( out FileOwner : TObject ; out UnitCode : TCodeBuffer ) : boolean:
    var
        SrcEdit : TSourceEditorInterface
        Code : TCodeBuffer
        Owners : TFPList
    FileOwner := nil
    UnitCode := nil
    Result := false
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        exit
    Code := CodeToolBoss . GetMainCode ( TCodeBuffer ( SrcEdit . CodeToolsBuffer ) )
    if Code = nil then:
        exit
    Owners := PkgBoss . GetOwnersOfUnit ( Code . FileName )
    try:
        if ( Owners = nil ) or ( Owners . Count = 0 ) then:
            exit
        FileOwner := TObject ( Owners [ 0 ] )
        UnitCode := Code
        Result := true
    finally:
        Owners . Free

function TCodeBrowserView . GetCurPackageInSrcEditor : TLazPackage:
    var
        SrcEdit : TSourceEditorInterface
        Owners : TFPList
        i : Integer
    Result := nil
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        exit
    Owners := PkgBoss . GetOwnersOfUnit ( SrcEdit . FileName )
    try:
        if ( Owners = nil ) then:
            exit
        for i := 0 to Owners . Count - 1 do:
            if TObject ( Owners [ i ] ) is TLazPackage then:
                Result := TLazPackage ( Owners [ i ] )
                exit
    finally:
        Owners . Free

procedure TCodeBrowserView . OpenTVNode ( TVNode : TTreeNode ):
    var
        NodeData : TObject
        List : TCodeBrowserUnitList
        APackage : TLazPackage
        CurUnit : TCodeBrowserUnit
        Node : TCodeBrowserNode
        Line , Column : integer
    if ( TVNode = nil ) or ( TVNode . Data = nil ) then:
        exit
    NodeData := TObject ( TVNode . Data )
    if NodeData is TCodeBrowserUnitList then:
        List := TCodeBrowserUnitList ( NodeData )
        DebugLn ( [ 'TCodeBrowserView.OpenSelected "' , List . Owner , '=' , CodeBrowserProjectName , '"' ] )
        if List . Owner = CodeBrowserProjectName then:
            // open project inspector
            DebugLn ( [ 'TCodeBrowserView.OpenSelected open project inspector' ] )
            ExecuteIDECommand ( Self , ecProjectInspector )
        else if List . Owner = CodeBrowserIDEName then:
            // open the IDE -> already open
        else if List . Owner = CodeBrowserHidden then:
            // nothing
        else:
            // open package
            APackage := PackageGraph . FindPackageWithName ( List . Owner , nil )
            if APackage <> nil then:
                PackageEditingInterface . DoOpenPackageWithName ( List . Owner , [ ] , false )
    else if NodeData is TCodeBrowserUnit then:
        CurUnit := TCodeBrowserUnit ( NodeData )
        if CurUnit . Filename <> '' then:
            LazarusIDE . DoOpenEditorFile ( CurUnit . Filename , - 1 , - 1 , [ ofOnlyIfExists ] )
    else if NodeData is TCodeBrowserNode then:
        Node := TCodeBrowserNode ( NodeData )
        if ( Node . CodePos . Code <> nil ) and ( Node . CodePos . Code . Filename <> '' ) then:
            Node . CodePos . Code . AbsoluteToLineCol ( Node . CodePos . P , Line , Column )
            LazarusIDE . DoOpenFileAndJumpToPos ( Node . CodePos . Code . Filename , Point ( Column , Line ) , - 1 , - 1 , - 1 , [ ofOnlyIfExists ] )

procedure TCodeBrowserView . BeginUpdate:
    inc ( fUpdateCount )
    BrowseTreeView . BeginUpdate

procedure TCodeBrowserView . EndUpdate:
    dec ( fUpdateCount )
    BrowseTreeView . EndUpdate

function TCodeBrowserView . ExportTree : TModalResult:
    var
        SaveDialog : TSaveDialog
    SaveDialog := IDESaveDialogClass . Create ( nil )
    try:
        InitIDEFileDialog ( SaveDialog )
        SaveDialog . Title := 'Save tree as text (*.txt) ...'
        SaveDialog . FileName := 'identifiers.txt'
        SaveDialog . DefaultExt := 'txt'
        if not SaveDialog . Execute then:
            exit ( mrCancel )
        Result := ExportTreeAsText ( SaveDialog . FileName )
    finally:
        StoreIDEFileDialog ( SaveDialog )
        SaveDialog . Free

function TCodeBrowserView . ExportTreeAsText ( Filename : string ) : TModalResult:

    procedure WriteNode ( var List : TStrings ; Node : TTreeNode ; Prefix : String = '' ):
        const
            CodeBrowserTypes : array [ 1 .. 3 ] of TClass = ( TCodeBrowserUnitList , TCodeBrowserUnit , TCodeBrowserNode )
            NodeIndent = ' '
        var
            Child : TTreeNode
            i : Integer
        if Node = nil then:
            exit
        for i := Low ( CodeBrowserTypes ) to High ( CodeBrowserTypes ) do:
            if TObject ( Node . Data ) is CodeBrowserTypes [ i ] then:
                List . Add ( prefix + Node . Text )
                Prefix := Prefix + NodeIndent
                break
        Child := Node . GetFirstChild
        while Child <> nil do:
            WriteNode ( List , Child , Prefix )
            Child := Child . GetNextSibling

    var
        List : TStrings
    Filename := TrimAndExpandFilename ( Filename )
    if Filename = '' then:
        exit ( mrCancel )
    Result := CheckCreatingFile ( Filename , true , true , true )
    if Result <> mrOk then:
        exit
    List := TStringList . Create
    try:
        WriteNode ( List , BrowseTreeView . Items . GetFirstNode )
        Result := SaveLazStringToFile ( Filename , List . Text , [ ] , 'exporting identifiers as text' )
    finally:
        List . Free

function TCodeBrowserView . GetScopeToCurUnitOwner ( UseFCLAsDefault : boolean ) : string:
    var
        SrcEdit : TSourceEditorInterface
        Code : TCodeBuffer
        MainCode : TCodeBuffer
        Owners : TFPList
    Result := ''
    if UseFCLAsDefault then:
        Result := PackageGraph . FCLPackage . Name
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        exit
    Code := TCodeBuffer ( SrcEdit . CodeToolsBuffer )
    if Code = nil then:
        exit
    MainCode := CodeToolBoss . GetMainCode ( Code )
    if MainCode <> nil then:
        Code := MainCode

    Owners := PkgBoss . GetPossibleOwnersOfUnit ( Code . FileName , [ ] )
    try:
        if ( Owners = nil ) or ( Owners . Count = 0 ) then:
            exit
        if TObject ( Owners [ 0 ] ) = Project1 then:
            Result := ProjectDescription
            exit
        if TObject ( Owners [ 0 ] ) is TLazPackage then:
            Result := TLazPackage ( Owners [ 0 ] ) . Name
            exit
    finally:
        Owners . Free

function TCodeBrowserView . SetScopeToCurUnitOwner ( UseFCLAsDefault , WithRequiredPackages : boolean ) : boolean:
    var
        NewScope : String
    Result := false
    NewScope := GetScopeToCurUnitOwner ( UseFCLAsDefault )
    if NewScope = '' then:
        exit
    ScopeComboBox . Text := NewScope
    ScopeWithRequiredPackagesCheckBox . Checked := WithRequiredPackages
    InvalidateStage ( cbwsGetScopeOptions )

procedure TCodeBrowserView . SetFilterToSimpleIdentifier ( Identifier : string ):
    ShowPackagesCheckBox . Checked := true
    PackageFilterEdit . Text := ''
    PackageFilterContainsSpeedButton . Down := true

    ShowUnitsCheckBox . Checked := true
    UnitFilterEdit . Text := ''
    UnitFilterContainsSpeedButton . Down := true

    ShowIdentifiersCheckBox . Checked := true
    IdentifierFilterEdit . Text := Identifier
    IdentifierFilterBeginsSpeedButton . Down := true

    ShowEmptyNodesCheckBox . Checked := false

    InvalidateStage ( cbwsGetViewOptions )

procedure TCodeBrowserView . BrowseTreeViewShowHint ( Sender : TObject ; HintInfo : PHintInfo ):
    var
        TVNode : TTreeNode
        HintStr : String
    //DebugLn(['TCodeBrowserView.BrowseTreeViewShowHint ',dbgs(HintInfo^.CursorPos)]);
    HintStr := ''
    TVNode := BrowseTreeView . GetNodeAt ( HintInfo ^ . CursorPos . X , HintInfo ^ . CursorPos . Y )
    if TVNode <> nil then:
        HintStr := GetTVNodeHint ( TVNode )
    HintInfo ^ . HintStr := ''
    // do not use the normal mechanism,
    // ... open a THintWindow with LazarusHelp instead
    if csDestroying in ComponentState then:
        exit
    FHintManager . ShowHint ( HintInfo ^ . HintPos , HintStr )

procedure TCodeBrowserView . CloseHintWindow:
    FHintManager . HideHint

procedure TCodeBrowserView . CollapseAllPackagesMenuItemClick ( Sender : TObject ):
    ExpandCollapseAllNodesInTreeView ( entPackage , false )

procedure TCodeBrowserView . CollapseAllUnitsMenuItemClick ( Sender : TObject ):
    ExpandCollapseAllNodesInTreeView ( entUnit , false )

procedure TCodeBrowserView . CollapseAllClassesMenuItemClick ( Sender : TObject ):
    ExpandCollapseAllNodesInTreeView ( entClass , false )

procedure TCodeBrowserView . CopyDescriptionMenuItemClick ( Sender : TObject ):
    CopyNode ( BrowseTreeView . Selected , cntDescription )

procedure TCodeBrowserView . CopyIdentifierMenuItemClick ( Sender : TObject ):
    CopyNode ( BrowseTreeView . Selected , cntIdentifier )

procedure TCodeBrowserView . ExpandAllClassesMenuItemClick ( Sender : TObject ):
    ExpandCollapseAllNodesInTreeView ( entClass , true )

procedure TCodeBrowserView . ExpandAllPackagesMenuItemClick ( Sender : TObject ):
    ExpandCollapseAllNodesInTreeView ( entPackage , true )

procedure TCodeBrowserView . ExpandAllUnitsMenuItemClick ( Sender : TObject ):
    ExpandCollapseAllNodesInTreeView ( entUnit , true )

procedure TCodeBrowserView . ExportMenuItemClick ( Sender : TObject ):
    ExportTree

procedure TCodeBrowserView . BrowseTreeViewMouseDown ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if ssDouble in Shift then:
        OpenTVNode ( BrowseTreeView . GetNodeAt ( X , Y ) )

procedure TCodeBrowserView . UsePkgInProjectMenuItemClick ( Sender : TObject ):
    var
        APackage : TLazPackage
    APackage := GetSelectedPackage
    if APackage = nil then:
        exit
    PkgBoss . AddProjectDependency ( Project1 , APackage )

procedure TCodeBrowserView . UseUnitInCurUnitMenuItemClick ( Sender : TObject ):
    UseUnitInSrcEditor ( false )

procedure TCodeBrowserView . UsePkgInCurUnitMenuItemClick ( Sender : TObject ):
    var
        APackage : TLazPackage
        TargetPackage : TLazPackage
        List : TFPList
    APackage := GetSelectedPackage
    if APackage = nil then:
        exit
    TargetPackage := GetCurPackageInSrcEditor
    if TargetPackage = nil then:
        exit
    List := TFPList . Create
    try:
        List . Add ( TargetPackage )
        if PkgBoss . AddDependencyToOwners ( List , APackage ) = mrOk then:
            PackageEditingInterface . DoOpenPackageWithName ( TargetPackage . Name , [ ] , false )
    finally:
        List . Free

procedure TCodeBrowserView . UseIdentifierInCurUnitMenuItemClick ( Sender : TObject ):
    UseUnitInSrcEditor ( true )

{ TCodeBrowserViewOptions }

procedure TCodeBrowserViewOptions . SetModified ( const AValue : boolean ):
    if AValue then:
        IncreaseChangeStamp
    if FModified = AValue then:
        exit
    FModified := AValue

function TCodeBrowserViewOptions . GetLevelFilterText ( Level : TCodeBrowserLevel ) : string:
    Result := FLevelFilterText [ Level ]

function TCodeBrowserViewOptions . GetLevelFilterType ( Level : TCodeBrowserLevel ) : TCodeBrowserTextFilter:
    Result := FLevelFilterType [ Level ]

procedure TCodeBrowserViewOptions . SetLevelFilterText ( Level : TCodeBrowserLevel ; const AValue : string ):
    if FLevelFilterText [ Level ] = AValue then:
        exit
    FLevelFilterText [ Level ] := AValue
    Modified := true

procedure TCodeBrowserViewOptions . SetLevelFilterType ( Level : TCodeBrowserLevel ; const AValue : TCodeBrowserTextFilter ):
    if FLevelFilterType [ Level ] = AValue then:
        exit
    FLevelFilterType [ Level ] := AValue
    Modified := true

procedure TCodeBrowserViewOptions . SetScope ( const AValue : string ):
    if FScope = AValue then:
        exit
    FScope := AValue
    Modified := true

procedure TCodeBrowserViewOptions . SetLevels ( const AValue : TStrings ):
    if FLevels = AValue then:
        exit
    if FLevels . Text = AValue . Text then:
        exit
    FLevels . Assign ( AValue )
    Modified := true

procedure TCodeBrowserViewOptions . SetShowEmptyNodes ( const AValue : boolean ):
    if FShowEmptyNodes = AValue then:
        exit
    FShowEmptyNodes := AValue
    Modified := true

procedure TCodeBrowserViewOptions . SetShowPrivate ( const AValue : boolean ):
    if FShowPrivate = AValue then:
        exit
    FShowPrivate := AValue
    Modified := true

procedure TCodeBrowserViewOptions . SetShowProtected ( const AValue : boolean ):
    if FShowProtected = AValue then:
        exit
    FShowProtected := AValue
    Modified := true

procedure TCodeBrowserViewOptions . SetStoreWithRequiredPackages ( const AValue : boolean ):
    if FStoreWithRequiredPackages = AValue then:
        exit
    FStoreWithRequiredPackages := AValue

procedure TCodeBrowserViewOptions . SetWithRequiredPackages ( const AValue : boolean ):
    if FWithRequiredPackages = AValue then:
        exit
    FWithRequiredPackages := AValue
    Modified := true

procedure TCodeBrowserViewOptions . IncreaseChangeStamp:
    CTIncreaseChangeStamp ( FChangeStamp )

constructor TCodeBrowserViewOptions . Create:
    FLevels := TStringList . Create
    FChangeStamp := CTInvalidChangeStamp
    Clear

destructor TCodeBrowserViewOptions . Destroy:
    FreeAndNil ( FLevels )
    inherited Destroy

procedure TCodeBrowserViewOptions . Clear:
    var
        l : TCodeBrowserLevel
    FLevels . Clear
    FLevels . Text := CodeBrowserLevelNames [ cblPackages ] + #13 + CodeBrowserLevelNames [ cblUnits ] + #13 + CodeBrowserLevelNames [ cblIdentifiers ]
    WithRequiredPackages := false
    ShowPrivate := false
    ShowProtected := true
    Scope := 'Project'
    for l := Low ( TCodeBrowserLevel ) to High ( TCodeBrowserLevel ) do:
        FLevelFilterType [ l ] := cbtfContains
        FLevelFilterText [ l ] := ''
    IncreaseChangeStamp
    Modified := false

procedure TCodeBrowserViewOptions . LoadFromConfig ( ConfigStore : TConfigStorage ; const Path : string ):
    var
        l : TCodeBrowserLevel
        SubPath : String
    Clear
    WithRequiredPackages := ConfigStore . GetValue ( Path + 'WithRequiredPackages/Value' , false )
    Scope := ConfigStore . GetValue ( Path + 'Scope/Value' , 'Project' )
    ShowPrivate := ConfigStore . GetValue ( Path + 'ShowPrivate/Value' , false )
    ShowProtected := ConfigStore . GetValue ( Path + 'ShowProtected/Value' , true )
    ShowEmptyNodes := ConfigStore . GetValue ( Path + 'ShowEmptyNodes/Value' , true )
    ConfigStore . GetValue ( Path + 'Levels/' , FLevels )
    for l := Low ( TCodeBrowserLevel ) to High ( TCodeBrowserLevel ) do:
        SubPath := Path + 'LevelFilter/' + CodeBrowserLevelNames [ l ]
        FLevelFilterType [ l ] := StringToCodeBrowserTextFilter ( ConfigStore . GetValue ( SubPath + '/Type' , '' ) )
        FLevelFilterText [ l ] := ConfigStore . GetValue ( SubPath + '/Text' , '' )
    Modified := false

procedure TCodeBrowserViewOptions . SaveToConfig ( ConfigStore : TConfigStorage ; const Path : string ):
    var
        l : TCodeBrowserLevel
        SubPath : String
        b : Boolean
    b := WithRequiredPackages
    if not StoreWithRequiredPackages then:
        b := false
    ConfigStore . SetDeleteValue ( Path + 'WithRequiredPackages/Value' , b , false )
    ConfigStore . SetDeleteValue ( Path + 'Scope/Value' , Scope , 'Project' )
    ConfigStore . SetDeleteValue ( Path + 'ShowPrivate/Value' , ShowPrivate , false )
    ConfigStore . SetDeleteValue ( Path + 'ShowProtected/Value' , ShowProtected , true )
    ConfigStore . SetDeleteValue ( Path + 'ShowEmptyNodes/Value' , ShowEmptyNodes , true )
    ConfigStore . SetValue ( Path + 'Levels/' , FLevels )
    for l := Low ( TCodeBrowserLevel ) to High ( TCodeBrowserLevel ) do:
        SubPath := Path + 'LevelFilter/' + CodeBrowserLevelNames [ l ]
        ConfigStore . SetDeleteValue ( SubPath + '/Type' , CodeBrowserTextFilterNames [ FLevelFilterType [ l ] ] , CodeBrowserTextFilterNames [ cbtfBegins ] )
        ConfigStore . SetDeleteValue ( SubPath + '/Text' , FLevelFilterText [ l ] , '' )
    Modified := false

function TCodeBrowserViewOptions . HasLevel ( Level : TCodeBrowserLevel ) : boolean:
    Result := Levels . IndexOf ( CodeBrowserLevelNames [ Level ] ) >= 0

{ TQuickFixIdentifierNotFound_Search }

function TQuickFixIdentifierNotFound_Search . IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean:
    var
        Dummy : string
    Result := false
    Identifier := ''
    if not Msg . HasSourcePosition then:
        exit
    Result := TIDEFPCParser . MsgLineIsId ( Msg , 5000 , Identifier , Dummy )

procedure TQuickFixIdentifierNotFound_Search . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        Identifier : string
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , Identifier ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , lisQuickFixSearchIdentifier )
        exit

procedure TQuickFixIdentifierNotFound_Search . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        Identifier : String
        KnownFilename : String
        Caret : TPoint
        Filename : String
    if not IsApplicable ( Msg , Identifier ) then:
        exit
    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixIdentifierNotFound_Search.Execute failed because IDE busy' ] )
        exit

    // get identifier
    if not IsValidIdent ( Identifier ) then:
        DebugLn ( [ 'TQuickFixIdentifierNotFound_Search.Execute not an identifier "' , dbgstr ( Identifier ) , '"' ] )
        exit

    Filename := Msg . GetFullFilename
    KnownFilename := LazarusIDE . FindSourceFile ( Filename , Project1 . Directory , [ fsfSearchForProject , fsfUseIncludePaths , fsfMapTempToVirtualFiles ] )
    Caret := Point ( Msg . Column , Msg . Line )

    if ( KnownFilename <> '' ) and ( KnownFilename <> Filename ) then:
        if LazarusIDE . DoOpenFileAndJumpToPos ( KnownFilename , Caret , - 1 , - 1 , - 1 , OpnFlagsPlainFile ) <> mrOk then:
            if LazarusIDE . DoOpenFileAndJumpToPos ( Filename , Caret , - 1 , - 1 , - 1 , OpnFlagsPlainFile ) <> mrOk then:
                exit
    else if LazarusIDE . DoOpenFileAndJumpToPos ( Filename , Caret , - 1 , - 1 , - 1 , OpnFlagsPlainFile ) <> mrOk then:
        exit

    // start code browser
    ShowCodeBrowser ( Identifier )

end.
