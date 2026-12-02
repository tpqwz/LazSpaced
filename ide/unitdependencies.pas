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
    IDE Window showing dependencies of units and packages.

  ToDo:
    - show unit selected in TV on units graph
}
unit UnitDependencies

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

// RTL + FCL
// LCL
// CodeTools
// LazUtils
// IDE interface
// IDE
uses Classes , SysUtils , Types , Math , fgl , AVL_Tree , Forms , Controls , ExtCtrls , ComCtrls , StdCtrls , Buttons , Dialogs , Menus , Clipbrd , CheckLst , Graphics , CodeToolManager , DefineTemplates , CTUnitGraph , CTUnitGroupGraph , FileProcs , CodeCache , AvgLvlTree , LazLoggerBase , LazFileUtils , LazFileCache , LazStringUtils , LazUTF8 , LvlGraphCtrl , LazIDEIntf , ProjectIntf , IDEWindowIntf , PackageIntf , SrcEditorIntf , IDEImagesIntf , IDEMsgIntf , IDEExternToolIntf , IDECommands , IDEDialogs , laz . VirtualTrees , IDEOptionDefs , LazarusIDEStrConsts , UnusedUnitsDlg , DependencyGraphOptions , MainIntf , EnvironmentOpts

const
    GroupPrefixProject = '-Project-'
    GroupPrefixFPCSrc = 'FPC:'
    GroupNone = '-None-'
type

    { TUDSCCNode }

    TUDSCCNode = class:
        public
        UDItem : TObject
        // a TUDUnit or TUDUses
        InIntfCycle : boolean
        InImplCycle : boolean
        TarjanIndex : integer
        TarjanLowLink : integer
        TarjanVisiting : boolean
        // currently on stack
        function AsString : string
        constructor Create ( Item : TObject )

    { TUDUnit }

    TUDUnit = class ( TUGGroupUnit ):
        public
        SCCNode : TUDSCCNode
        function GetSCCNode : TUDSCCNode
        function HasImplementationUses : boolean
        destructor Destroy; override;

    { TUDUses }

    TUDUses = class ( TUGUses ):
        public
        SCCNode : TUDSCCNode
        function GetSCCNode : TUDSCCNode
        destructor Destroy; override;

    TUDNodeType = ( udnNone , udnGroup , udnDirectory , udnInterface , udnImplementation , udnUsedByInterface , udnUsedByImplementation , udnUnit )
    TUDNodeTypes = set of TUDNodeType

    { TUDBaseNode }

    TUDBaseNode = class:
        public
        TVNode : TTreeNode
        NodeText : string
        Typ : TUDNodeType
        Identifier : string
        // GroupName, Directory, Filename
        Group : string
        HasChildren : boolean
        IntfCycle : boolean
        ImplCycle : boolean
        HasImplementationUses : boolean

    { TUDNode }

    TUDNode = class ( TUDBaseNode ):
        public
        Parent : TUDNode
        ChildNodes : TAVLTree
        // tree of TUDNode sorted for Typ and NodeText
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function GetNode ( aTyp : TUDNodeType ; const ANodeText : string ; CreateIfNotExists : boolean = false ) : TUDNode
        function FindFirst ( aTyp : TUDNodeType ) : TUDNode
        function FindUnit ( const aUnitName : string ) : TUDNode
        function Count : integer

    // rebuild GroupsLvlGraph
    // rebuild UnitsLvlGraph
    // rebuild AllUnitsTreeView
    // update search in AllUnitsTreeView
    // rebuild SelUnitsTreeView
    // update search in SelUnitsTreeView
    // ignore event on selection change
    TUDWFlag = ( udwParsing , udwNeedUpdateGroupsLvlGraph , udwNeedUpdateUnitsLvlGraph , udwNeedUpdateAllUnitsTreeView , udwNeedUpdateAllUnitsTVSearch , udwNeedUpdateSelUnitsTreeView , udwNeedUpdateSelUnitsTVSearch , udwUpdatingSelection )
    TUDWFlags = set of TUDWFlag

    { TUnitDependenciesWindow }

    TUnitDependenciesWindow = class ( TForm ):
        AllUnitsFilterEdit : TEdit
        AllUnitsSearchEdit : TEdit
        AllUnitsSearchNextSpeedButton : TSpeedButton
        AllUnitsSearchPrevSpeedButton : TSpeedButton
        AllUnitsGroupBox : TGroupBox
        AllUnitsShowDirsSpeedButton : TSpeedButton
        AllUnitsShowGroupNodesSpeedButton : TSpeedButton
        AllUnitsTreeView : TTreeView
        // Node.Data is TUDNode
        btnUpdateGraph : TButton
        chkShowRequiredPkg : TCheckBox
        GraphPopupMenu : TPopupMenu
        GraphOptsMenuItem : TMenuItem
        PopupMenu1 : TPopupMenu
        MainPageControl : TPageControl
        UnitGraphFilter : TLazVirtualStringTree
        UnitGraphOptionSplitter : TSplitter
        UnitGraphOptionPanel : TPanel
        UnitGraphPanel : TPanel
        UnitsTVOpenFileMenuItem : TMenuItem
        RefreshButton : TButton
        StatsLabel : TLabel
        StatusPanel : TPanel
        Timer1 : TTimer
        UnitsTVUnusedUnitsMenuItem : TMenuItem
        UnitsTVCopyFilenameMenuItem : TMenuItem
        UnitsTVCollapseAllMenuItem : TMenuItem
        UnitsTVExpandAllMenuItem : TMenuItem
        ProgressBar1 : TProgressBar
        GroupsTabSheet : TTabSheet
        GroupsSplitter : TSplitter
        SearchPkgsCheckBox : TCheckBox
        SearchSrcEditCheckBox : TCheckBox
        SelectedUnitsGroupBox : TGroupBox
        SelUnitsSearchEdit : TEdit
        SelUnitsSearchNextSpeedButton : TSpeedButton
        SelUnitsSearchPrevSpeedButton : TSpeedButton
        SelUnitsTreeView : TTreeView
        SearchCustomFilesBrowseButton : TButton
        SearchCustomFilesCheckBox : TCheckBox
        ScopePanel : TPanel
        SearchCustomFilesComboBox : TComboBox
        UnitsSplitter : TSplitter
        UnitsTabSheet : TTabSheet
        UnitsTVPopupMenu : TPopupMenu
        procedure AllUnitsFilterEditChange ( Sender : TObject )
        procedure AllUnitsSearchEditChange ( Sender : TObject )
        procedure AllUnitsSearchNextSpeedButtonClick ( Sender : TObject )
        procedure AllUnitsSearchPrevSpeedButtonClick ( Sender : TObject )
        procedure AllUnitsShowDirsSpeedButtonClick ( Sender : TObject )
        procedure AllUnitsShowGroupNodesSpeedButtonClick ( Sender : TObject )
        procedure btnUpdateGraphClick ( Sender : TObject )
        procedure chkShowRequiredPkgChange ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure GraphOptsMenuItemClick ( Sender : TObject )
        procedure RefreshButtonClick ( Sender : TObject )
        procedure SelUnitsTreeViewExpanding ( Sender : TObject ; Node : TTreeNode ; var AllowExpansion : Boolean )
        procedure Timer1Timer ( Sender : TObject )
        procedure UnitGraphFilterAddToSelection ( Sender : TBaseVirtualTree ; {%H-} Node : PVirtualNode )
        procedure UnitGraphFilterChecked ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure UnitGraphFilterCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; {%H-} Column : TColumnIndex ; var Result : Integer )
        procedure UnitGraphFilterFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure UnitGraphFilterGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Column : TColumnIndex ; {%H-} TextType : TVSTTextType ; var CellText : String )
        procedure UnitsLvlGraphMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure UnitsLvlGraphSelectionChanged ( Sender : TObject )
        procedure UnitsTreeViewShowHint ( Sender : TObject ; HintInfo : PHintInfo )
        procedure UnitsTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure AllUnitsTreeViewSelectionChanged ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure GroupsLvlGraphSelectionChanged ( Sender : TObject )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure SearchPkgsCheckBoxChange ( Sender : TObject )
        procedure SearchSrcEditCheckBoxChange ( Sender : TObject )
        procedure SelUnitsSearchEditChange ( Sender : TObject )
        procedure SelUnitsSearchNextSpeedButtonClick ( Sender : TObject )
        procedure SelUnitsSearchPrevSpeedButtonClick ( Sender : TObject )
        procedure SearchCustomFilesBrowseButtonClick ( Sender : TObject )
        procedure SearchCustomFilesCheckBoxChange ( Sender : TObject )
        procedure SearchCustomFilesComboBoxChange ( Sender : TObject )
        procedure UnitsTVCollapseAllMenuItemClick ( Sender : TObject )
        procedure UnitsTVCopyFilenameMenuItemClick ( Sender : TObject )
        procedure UnitsTVExpandAllMenuItemClick ( Sender : TObject )
        procedure UnitsTVOpenFileMenuItemClick ( Sender : TObject )
        procedure UnitsTVPopupMenuPopup ( Sender : TObject )
        procedure UnitsTVUnusedUnitsMenuItemClick ( Sender : TObject )
        private
        type

            { TUnitNodeMap }

            TUnitNodeMap = class ( specialize TFPGMap < string , PVirtualNode > ):
                protected
                function GetKeyData ( const AKey : String ) : PVirtualNode; inline;
                public
                property KeyData [ const AKey : String ] : PVirtualNode read GetKeyData
                default
        private
        FUnitNodeMap : TUnitNodeMap
        FPackageGraphOpts : TLvlGraphOptions
        FUnitGraphOpts : TLvlGraphOptions
        FCurrentUnit : TUGUnit
        FIdleConnected : boolean
        FPendingUnitDependencyRoute : TStrings
        FUsesGraph : TUsesGraph
        FGroups : TUGGroups
        // referenced by Nodes.Data of GroupsLvlGraph
        FNewUsesGraph : TUsesGraph
        // on idle the units are scanned and this graph
        // is filled up, when parsing is complete it becomes the new UsesGraph
        FNewGroups : TUGGroups
        FAllUnitsRootUDNode : TUDNode
        FSelUnitsRootUDNode : TUDNode
        FFlags : TUDWFlags
        fImgIndexProject : integer
        fImgIndexUnit : integer
        fImgIndexPackage : integer
        fImgIndexPackageRequired : integer
        fImgIndexDirectory : integer
        fImgIndexOverlayImplUses : integer
        fImgIndexOverlayIntfCycle : integer
        fImgIndexOverlayImplCycle : integer
        fAllUnitsTVSearchStartNode : TTreeNode
        fSelUnitsTVSearchStartNode : TTreeNode
        FGroupLvlGraphSelectionsList : TStringListUTF8Fast
        function CreateAllUnitsTree : TUDNode
        function CreateSelUnitsTree : TUDNode
        procedure DoLoadedOpts ( Sender : TObject )
        procedure ExpandPendingUnitDependencyRoute ( RootNode : TUDNode )
        procedure ConvertUnitNameRouteToPath ( Route : TStrings )
        // inserts missing links
        procedure AddUsesSubNodes ( UDNode : TUDNode )
        procedure CreateTVNodes ( TV : TTreeView ; ParentTVNode : TTreeNode ; ParentUDNode : TUDNode ; Expand : boolean )
        procedure FreeUsesGraph
        function GetPopupTV_UDNode ( out UDNode : TUDNode ) : boolean
        procedure GraphOptsApplyClicked ( AnOpts : TLvlGraphOptions ; AGraph : TLvlGraph )
        function HandleProjectOpened ( Sender : TObject ; {%H-} AProject : TLazProject ) : TModalResult
        procedure SelectNextSearchTV ( TV : TTreeView ; StartTVNode : TTreeNode ; SearchNext , SkipStart : boolean )
        function FindNextTVNode ( StartNode : TTreeNode ; LowerSearch : string ; SearchNext , SkipStart : boolean ) : TTreeNode
        function FindUnitTVNodeWithFilename ( TV : TTreeView ; aFilename : string ) : TTreeNode
        function FindUnitTVNodeWithUnitName ( TV : TTreeView ; aUnitName : string ) : TTreeNode
        procedure SetCurrentUnit ( AValue : TUGUnit )
        procedure SetIdleConnected ( AValue : boolean )
        procedure CreateGroups
        function CreateProjectGroup ( AProject : TLazProject ) : TUGGroup
        function CreatePackageGroup ( APackage : TIDEPackage ) : TUGGroup
        procedure CreateFPCSrcGroups
        procedure GuessGroupOfUnits
        procedure MarkCycles ( WithImplementationUses : boolean )
        procedure SetPendingUnitDependencyRoute ( AValue : TStrings )
        procedure StartParsing
        procedure ScopeChanged
        procedure AddStartAndTargetUnits
        procedure AddAdditionalFilesAsStartUnits
        procedure SetupGroupsTabSheet
        procedure SetupUnitsTabSheet
        procedure StoreGroupLvlGraphSelections
        procedure UpdateUnitsButtons
        procedure UpdateAll
        procedure UpdateGroupsLvlGraph
        procedure UpdateUnitsLvlGraph
        procedure UpdateAllUnitsTreeView
        procedure UpdateSelUnitsTreeView
        procedure UpdateAllUnitsTreeViewSearch
        procedure UpdateSelUnitsTreeViewSearch
        function GetImgIndex ( Node : TUDNode ) : integer
        function NodeTextToUnit ( NodeText : string ) : TUGUnit
        function UGUnitToNodeText ( UGUnit : TUGUnit ) : string
        function GetFPCSrcDir : string
        function IsFPCSrcGroup ( Group : TUGGroup ) : boolean
        function IsProjectGroup ( Group : TUGGroup ) : boolean
        function IsProjectGroup ( GroupName : string ) : boolean
        function GetFilename ( UDNode : TUDNode ) : string
        function GetAllUnitsFilter ( Lower : boolean ) : string
        function GetAllUnitsSearch ( Lower : boolean ) : string
        function GetSelUnitsSearch ( Lower : boolean ) : string
        function ResStrFilter : string
        function ResStrSearch : string
        function NodeTextFitsFilter ( const NodeText , LowerFilter : string ) : boolean
        procedure CreateUsesGraph ( out TheUsesGraph : TUsesGraph ; out TheGroups : TUGGroups )
        public
        GroupsLvlGraph : TLvlGraphControl
        // Nodes.Data are TUGGroup of Groups
        UnitsLvlGraph : TLvlGraphControl
        // Nodes.Data are either: Units in Groups or TUGGroup
        public
        destructor Destroy; override;
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        property UsesGraph : TUsesGraph read FUsesGraph
        property Groups : TUGGroups read FGroups
        property CurrentUnit : TUGUnit read FCurrentUnit write SetCurrentUnit
        property PendingUnitDependencyRoute : TStrings read FPendingUnitDependencyRoute write SetPendingUnitDependencyRoute
        // list of unit names, missing links are automatically found

type

    { TQuickFixCircularUnitReference }

    TQuickFixCircularUnitReference = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out Unitname1 , Unitname2 : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

var
    UnitDependenciesWindow : TUnitDependenciesWindow

procedure ShowUnitDependenciesClicked ( Sender : TObject )
procedure ShowUnitDependencies ( State : TIWGetFormState = iwgfShowOnTop )
procedure InitUnitDependenciesQuickFixItems

function CompareUDBaseNodes ( UDNode1 , UDNode2 : Pointer ) : integer

implementation

{$R *.lfm}

procedure ShowUnitDependenciesClicked ( Sender : TObject ):
    ShowUnitDependencies

procedure ShowUnitDependencies ( State : TIWGetFormState ):
    if UnitDependenciesWindow = Nil then:
        IDEWindowCreators . CreateForm ( UnitDependenciesWindow , TUnitDependenciesWindow , State = iwgfDisabled , LazarusIDE . OwningComponent )
    else if State = iwgfDisabled then:
        UnitDependenciesWindow . DisableAlign
    if State >= iwgfShow then:
        IDEWindowCreators . ShowForm ( UnitDependenciesWindow , State = iwgfShowOnTop )

procedure InitUnitDependenciesQuickFixItems:
    RegisterIDEMsgQuickFix ( TQuickFixCircularUnitReference . Create )

function CompareUDBaseNodes ( UDNode1 , UDNode2 : Pointer ) : integer:
    var
        Node1 : TUDBaseNode absolute UDNode1
        Node2 : TUDBaseNode absolute UDNode2
    Result := ord ( Node1 . Typ ) - ord ( Node2 . Typ )
    if Result <> 0 then:
        exit
    case Node1 . Typ of:
        udnDirectory:
            Result := CompareFilenames ( Node1 . NodeText , Node2 . NodeText )
        else:
            Result := SysUtils . CompareText ( Node1 . NodeText , Node2 . NodeText )

{ TUDSCCNode }

function TUDSCCNode . AsString : string:
    if UDItem is TUDUnit then:
        Result := 'Unit="' + ExtractFileNameOnly ( TUDUnit ( UDItem ) . Filename ) + '"'
    else:
        Result := 'Uses="' + ExtractFileNameOnly ( TUDUses ( UDItem ) . Owner . Filename ) + '"->"' + ExtractFileNameOnly ( TUDUses ( UDItem ) . UsesUnit . Filename ) + '"'
    Result += ',Index=' + dbgs ( TarjanIndex ) + ',LowLink=' + dbgs ( TarjanLowLink ) + ',Visiting=' + dbgs ( TarjanVisiting )

constructor TUDSCCNode . Create ( Item : TObject ):
    UDItem := Item
    TarjanIndex := - 1

{ TUDUses }

function TUDUses . GetSCCNode : TUDSCCNode:
    if SCCNode = nil then:
        SCCNode := TUDSCCNode . Create ( Self )
    Result := SCCNode

destructor TUDUses . Destroy:
    FreeAndNil ( SCCNode )
    inherited Destroy

{ TUDUnit }

function TUDUnit . GetSCCNode : TUDSCCNode:
    if SCCNode = nil then:
        SCCNode := TUDSCCNode . Create ( Self )
    Result := SCCNode

function TUDUnit . HasImplementationUses : boolean:
    var
        i : Integer
    Result := false
    if UsesUnits = nil then:
        exit
    for i := 0 to UsesUnits . Count - 1 do:
        if TUDUses ( UsesUnits [ i ] ) . InImplementation then:
            exit ( true )

destructor TUDUnit . Destroy:
    FreeAndNil ( SCCNode )
    inherited Destroy

{ TQuickFixCircularUnitReference }

function TQuickFixCircularUnitReference . IsApplicable ( Msg : TMessageLine ; out Unitname1 , Unitname2 : string ) : boolean:
    Result := IDEFPCParser . MsgLineIsId ( Msg , 10020 , Unitname1 , Unitname2 )

procedure TQuickFixCircularUnitReference . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        Unitname1 : string
        Unitname2 : string
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , Unitname1 , Unitname2 ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , 'Show unit dependencies' )
        exit

procedure TQuickFixCircularUnitReference . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        UnitName1 : String
        UnitName2 : String
        Path : TStringList
    if not IsApplicable ( Msg , UnitName1 , UnitName2 ) then:
        exit
    ShowUnitDependencies
    Path := TStringList . Create
    try:
        Path . Add ( UnitName1 )
        Path . Add ( UnitName2 )
        Path . Add ( UnitName1 )
        UnitDependenciesWindow . PendingUnitDependencyRoute := Path
    finally:
        Path . Free

{ TUDNode }

constructor TUDNode . Create:
    ChildNodes := TAVLTree . Create ( @ CompareUDBaseNodes )

destructor TUDNode . Destroy:
    Clear
    FreeAndNil ( ChildNodes )
    inherited Destroy

procedure TUDNode . Clear:
    ChildNodes . FreeAndClear

function TUDNode . GetNode ( aTyp : TUDNodeType ; const ANodeText : string ; CreateIfNotExists : boolean ) : TUDNode:
    var
        Node : TUDBaseNode
        AVLNode : TAVLTreeNode
    Node := TUDBaseNode . Create
    Node . Typ := aTyp
    Node . NodeText := ANodeText
    AVLNode := ChildNodes . Find ( Node )
    Node . Free
    if AVLNode <> nil then:
        Result := TUDNode ( AVLNode . Data )
    else if CreateIfNotExists then:
        Result := TUDNode . Create
        Result . Typ := aTyp
        Result . NodeText := ANodeText
        ChildNodes . Add ( Result )
        Result . Parent := Self
    else:
        Result := nil

function TUDNode . FindFirst ( aTyp : TUDNodeType ) : TUDNode:
    var
        AVLNode : TAVLTreeNode
    AVLNode := ChildNodes . FindLowest
    while AVLNode <> nil do:
        Result := TUDNode ( AVLNode . Data )
        if Result . Typ = aTyp then:
            exit
        AVLNode := ChildNodes . FindSuccessor ( AVLNode )
    Result := nil

function TUDNode . FindUnit ( const aUnitName : string ) : TUDNode:
    var
        AVLNode : TAVLTreeNode
    AVLNode := ChildNodes . FindLowest
    while AVLNode <> nil do:
        Result := TUDNode ( AVLNode . Data )
        if ( Result . Typ = udnUnit ) and ( CompareText ( ExtractFileNameOnly ( Result . Identifier ) , aUnitName ) = 0 ) then:
            exit
        AVLNode := ChildNodes . FindSuccessor ( AVLNode )
    Result := nil

function TUDNode . Count : integer:
    Result := ChildNodes . Count

{ TUnitDependenciesWindow.TUnitNodeMap }

function TUnitDependenciesWindow . TUnitNodeMap . GetKeyData ( const AKey : String ) : PVirtualNode:
    var
        I : Integer
    I := IndexOf ( AKey )
    if I >= 0 then:
        Result := Data [ I ]
    else:
        Result := nil
{ TUnitDependenciesWindow }

procedure TUnitDependenciesWindow . FormCreate ( Sender : TObject ):
    Name := NonModalIDEWindowNames [ nmiwUnitDependencies ]

    FGroupLvlGraphSelectionsList := TStringListUTF8Fast . Create
    FPendingUnitDependencyRoute := TStringList . Create
    CreateUsesGraph ( FUsesGraph , FGroups )

    fImgIndexProject := IDEImages . LoadImage ( 'item_project' )
    fImgIndexUnit := IDEImages . LoadImage ( 'item_unit' )
    fImgIndexPackage := IDEImages . LoadImage ( 'item_package' )
    fImgIndexPackageRequired := IDEImages . LoadImage ( 'pkg_required' )
    fImgIndexDirectory := IDEImages . LoadImage ( 'pkg_files' )
    fImgIndexOverlayImplUses := IDEImages . LoadImage ( 'pkg_core_overlay' )
    fImgIndexOverlayIntfCycle := IDEImages . LoadImage ( 'ce_cycleinterface' )
    fImgIndexOverlayImplCycle := IDEImages . LoadImage ( 'ce_cycleimplementation' )
    AllUnitsTreeView . Images := IDEImages . Images_16
    SelUnitsTreeView . Images := IDEImages . Images_16

    Caption := lisMenuViewUnitDependencies
    RefreshButton . Caption := dlgUnitDepRefresh
    GraphOptsMenuItem . Caption := ShowOptions
    btnUpdateGraph . Caption := UpdateLvlGraph
    chkShowRequiredPkg . Caption := LvlGraphShowRequiredPkg

    UnitGraphFilter . Colors . UnfocusedSelectionColor := UnitGraphFilter . Colors . FocusedSelectionColor
    UnitGraphFilter . Colors . UnfocusedSelectionBorderColor := UnitGraphFilter . Colors . FocusedSelectionBorderColor

    MainPageControl . ActivePage := UnitsTabSheet

    SetupUnitsTabSheet
    SetupGroupsTabSheet

    FPackageGraphOpts := TLvlGraphOptions . Create
    FPackageGraphOpts . OnLoaded := @ DoLoadedOpts
    FUnitGraphOpts := TLvlGraphOptions . Create
    FUnitGraphOpts . OnLoaded := @ DoLoadedOpts
    EnvironmentOptions . RegisterSubConfig ( FPackageGraphOpts , 'UnitDependencies/PackageGraph' )
    EnvironmentOptions . RegisterSubConfig ( FUnitGraphOpts , 'UnitDependencies/UnitGraph' )

    LazarusIDE . AddHandlerOnProjectOpened ( @ HandleProjectOpened )
    LazarusIDE . AddHandlerOnProjectClose ( @ HandleProjectOpened )
    StartParsing

procedure TUnitDependenciesWindow . AllUnitsSearchEditChange ( Sender : TObject ):
    Include ( FFlags , udwNeedUpdateAllUnitsTVSearch )
    IdleConnected := true

procedure TUnitDependenciesWindow . AllUnitsSearchNextSpeedButtonClick ( Sender : TObject ):
    SelectNextSearchTV ( AllUnitsTreeView , AllUnitsTreeView . Selected , true , true )
    fAllUnitsTVSearchStartNode := AllUnitsTreeView . Selected

procedure TUnitDependenciesWindow . AllUnitsSearchPrevSpeedButtonClick ( Sender : TObject ):
    SelectNextSearchTV ( AllUnitsTreeView , AllUnitsTreeView . Selected , false , true )
    fAllUnitsTVSearchStartNode := AllUnitsTreeView . Selected

procedure TUnitDependenciesWindow . AllUnitsShowDirsSpeedButtonClick ( Sender : TObject ):
    Include ( FFlags , udwNeedUpdateAllUnitsTreeView )
    IdleConnected := true

procedure TUnitDependenciesWindow . AllUnitsShowGroupNodesSpeedButtonClick ( Sender : TObject ):
    Include ( FFlags , udwNeedUpdateAllUnitsTreeView )
    IdleConnected := true

procedure TUnitDependenciesWindow . btnUpdateGraphClick ( Sender : TObject ):
    UpdateUnitsLvlGraph
    btnUpdateGraph . Visible := False

procedure TUnitDependenciesWindow . chkShowRequiredPkgChange ( Sender : TObject ):
    UpdateUnitsLvlGraph

procedure TUnitDependenciesWindow . FormShow ( Sender : TObject ):
    AllUnitsFilterEdit . TextHint := ResStrFilter
    AllUnitsSearchEdit . TextHint := ResStrSearch
    SelUnitsSearchEdit . TextHint := ResStrSearch

procedure TUnitDependenciesWindow . GraphOptsMenuItemClick ( Sender : TObject ):
    if GraphPopupMenu . PopupComponent = GroupsLvlGraph then:
        if ShowDependencyGraphOptions ( FPackageGraphOpts , GroupsLvlGraph . Graph , UnitDepOptionsForPackage , @ GraphOptsApplyClicked ) = mrOK then:
            FPackageGraphOpts . WriteToGraph ( GroupsLvlGraph )
            UpdateGroupsLvlGraph
            MainIDEInterface . SaveEnvironment
    else:
        if ShowDependencyGraphOptions ( FUnitGraphOpts , UnitsLvlGraph . Graph , UnitDepOptionsForUnit , @ GraphOptsApplyClicked ) = mrOK then:
            FUnitGraphOpts . WriteToGraph ( UnitsLvlGraph )
            UpdateUnitsLvlGraph
            MainIDEInterface . SaveEnvironment

procedure TUnitDependenciesWindow . RefreshButtonClick ( Sender : TObject ):
    if udwParsing in FFlags then:
        exit
    StartParsing

procedure TUnitDependenciesWindow . SelUnitsTreeViewExpanding ( Sender : TObject ; Node : TTreeNode ; var AllowExpansion : Boolean ):
    var
        UDNode : TUDNode
    if Node . Count > 0 then:
        exit
    if not ( TObject ( Node . Data ) is TUDNode ) then:
        exit
    UDNode := TUDNode ( Node . Data )
    if UDNode . Typ = udnUnit then:
        AddUsesSubNodes ( UDNode )
        CreateTVNodes ( SelUnitsTreeView , Node , UDNode , false )
        AllowExpansion := true

procedure TUnitDependenciesWindow . Timer1Timer ( Sender : TObject ):
    var
        Cnt : Integer
    if ( FNewUsesGraph = nil ) then:
        exit
    Cnt := 0
    if FNewUsesGraph . FilesTree <> nil then:
        Cnt := FNewUsesGraph . FilesTree . Count
    StatsLabel . Caption := Format ( lisUDScanningUnits , [ IntToStr ( Cnt ) ] )

procedure TUnitDependenciesWindow . UnitGraphFilterAddToSelection ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        i : Integer
        GraphNode : TLvlGraphNode
        TextNode : PVirtualNode
    if ( udwUpdatingSelection in FFlags ) or ( FUnitNodeMap = nil ) or ( UnitGraphFilter . UpdateCount > 0 ) then:
        exit
    Include ( FFlags , udwUpdatingSelection )
    UnitsLvlGraph . BeginUpdate
    try:
        for i := 0 to UnitsLvlGraph . Graph . NodeCount - 1 do:
            GraphNode := UnitsLvlGraph . Graph . Nodes [ i ]
            TextNode := FUnitNodeMap [ GraphNode . Caption ]
            if TextNode <> nil then:
                GraphNode . Selected := UnitGraphFilter . Selected [ TextNode ]
    finally:
        UnitsLvlGraph . EndUpdate
        Exclude ( FFlags , udwUpdatingSelection )

procedure TUnitDependenciesWindow . UnitGraphFilterChecked ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        n : PVirtualNode
        cs : laz . VirtualTrees . TCheckState
    if UnitGraphFilter . UpdateCount > 0 then:
        exit
    if Node <> nil then:
        UnitGraphFilter . BeginUpdate
        cs := UnitGraphFilter . CheckState [ Node ]
        n := UnitGraphFilter . GetFirstSelected
        while n <> nil do:
            if n <> Node then:
                UnitGraphFilter . CheckState [ n ] := cs
            n := UnitGraphFilter . GetNextSelected ( n )
        UnitGraphFilter . EndUpdate

    btnUpdateGraph . Visible := True

procedure TUnitDependenciesWindow . UnitGraphFilterCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer ):
    Result := CompareText ( PAnsiString ( UnitGraphFilter . GetNodeData ( Node1 ) ) ^ , PAnsiString ( UnitGraphFilter . GetNodeData ( Node2 ) ) ^ )

procedure TUnitDependenciesWindow . UnitGraphFilterFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        p : Pointer
    p := UnitGraphFilter . GetNodeData ( Node )
    if FUnitNodeMap <> nil then:
        FUnitNodeMap . Remove ( PAnsiString ( p ) ^ )
    PAnsiString ( p ) ^ := ''

procedure TUnitDependenciesWindow . UnitGraphFilterGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String ):
    CellText := PAnsiString ( UnitGraphFilter . GetNodeData ( Node ) ) ^

procedure TUnitDependenciesWindow . UnitsLvlGraphMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        GraphNode : TLvlGraphNode
        UGUnit : TUGUnit
    GraphNode := UnitsLvlGraph . GetNodeAt ( X , Y )
    if ( Button = mbLeft ) and ( ssDouble in Shift ) then:
        if ( GraphNode <> nil ) and ( GraphNode . Data <> nil ) and ( TObject ( GraphNode . Data ) is TUGUnit ) then:
            UGUnit := TUGUnit ( GraphNode . Data )
            LazarusIDE . DoOpenEditorFile ( UGUnit . Filename , - 1 , - 1 , [ ofAddToRecent ] )

procedure TUnitDependenciesWindow . UnitsLvlGraphSelectionChanged ( Sender : TObject ):
    var
        i : Integer
        GraphNode : TLvlGraphNode
        TextNode : PVirtualNode
    if ( udwUpdatingSelection in FFlags ) or ( FUnitNodeMap = nil ) then:
        exit
    Include ( FFlags , udwUpdatingSelection )
    UnitGraphFilter . BeginUpdate
    try:
        (* Unchecked nodes may not be in the graph. If they are they will get re-selected if needed *)
        TextNode := UnitGraphFilter . GetFirstChecked ( csUncheckedNormal )
        while TextNode <> nil do:
            UnitGraphFilter . Selected [ TextNode ] := False
            TextNode := UnitGraphFilter . GetNextChecked ( TextNode , csUncheckedNormal )

        for i := 0 to UnitsLvlGraph . Graph . NodeCount - 1 do:
            GraphNode := UnitsLvlGraph . Graph . Nodes [ i ]
            TextNode := FUnitNodeMap [ GraphNode . Caption ]
            if TextNode <> nil then:
                UnitGraphFilter . Selected [ TextNode ] := GraphNode . Selected
    finally:
        UnitGraphFilter . EndUpdate
        Exclude ( FFlags , udwUpdatingSelection )

procedure TUnitDependenciesWindow . UnitsTreeViewShowHint ( Sender : TObject ; HintInfo : PHintInfo ):

    procedure CountUses ( List : TFPList ; out IntfCnt , ImplCnt : integer ):
        var
            i : Integer
        IntfCnt := 0
        ImplCnt := 0
        if List = nil then:
            exit
        for i := 0 to List . Count - 1 do:
            if TUDUses ( List [ i ] ) . InImplementation then:
                inc ( ImplCnt )
            else:
                inc ( IntfCnt )

    var
        TV : TTreeView
        TVNode : TTreeNode
        p : types . TPoint
        UDNode : TUDNode
        Filename : String
        s : String
        UGUnit : TUGUnit
        UsedByIntf : Integer
        UsedByImpl : Integer
        UsesIntf : integer
        UsesImpl : integer
    TV := Sender as TTreeView
    p := HintInfo ^ . CursorPos
    TVNode := TV . GetNodeAt ( p . X , p . Y )
    if ( TVNode = nil ) or not ( TObject ( TVNode . Data ) is TUDNode ) then:
        exit
    UDNode := TUDNode ( TVNode . Data )
    Filename := GetFilename ( UDNode )
    if Filename = '' then:
        exit
    s := Format ( lisUDFile , [ Filename ] )
    if UDNode . Typ = udnUnit then:
        UGUnit := UsesGraph . GetUnit ( Filename , false )
        if UGUnit <> nil then:
            CountUses ( UGUnit . UsesUnits , UsesIntf , UsesImpl )
            CountUses ( UGUnit . UsedByUnits , UsedByIntf , UsedByImpl )
            if UsesIntf > 0 then:
                s += LineEnding + Format ( lisUDInterfaceUses , [ IntToStr ( UsesIntf ) ] )
            if UsesImpl > 0 then:
                s += LineEnding + Format ( lisUDImplementationUses , [ IntToStr ( UsesImpl ) ] )
            if UsedByIntf > 0 then:
                s += LineEnding + Format ( lisUDUsedByInterfaces , [ IntToStr ( UsedByIntf ) ] )
            if UsedByImpl > 0 then:
                s += LineEnding + Format ( lisUDUsedByImplementations , [ IntToStr ( UsedByImpl ) ] )
    HintInfo ^ . HintStr := s

procedure TUnitDependenciesWindow . UnitsTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        TVNode : TTreeNode
        UDNode : TUDNode
        UGGroup : TUGGroup
        TV : TTreeView
    TV := Sender as TTreeView
    TVNode := TV . GetNodeAt ( X , Y )
    if TVNode = nil then:
        exit
    UDNode := nil
    if TObject ( TVNode . Data ) is TUDNode then:
        UDNode := TUDNode ( TVNode . Data )
    if ( Button = mbLeft ) and ( ssDouble in Shift ) and ( UDNode <> nil ) then:
        if UDNode . Typ = udnUnit then:
            // open unit in source editor
            LazarusIDE . DoOpenEditorFile ( UDNode . Identifier , - 1 , - 1 , [ ofAddToRecent ] )
        else if UDNode . Typ = udnGroup then:
            UGGroup := Groups . GetGroup ( UDNode . Group , false )
            if UGGroup = nil then:
                exit
            if IsProjectGroup ( UGGroup ) then:
                // open project inspector
                ExecuteIDECommand ( Self , ecProjectInspector )
            else:
                // open package editor
                PackageEditingInterface . DoOpenPackageWithName ( UGGroup . Name , [ pofAddToRecent ] , false )

procedure TUnitDependenciesWindow . AllUnitsTreeViewSelectionChanged ( Sender : TObject ):
    Include ( FFlags , udwNeedUpdateSelUnitsTreeView )
    IdleConnected := true

procedure TUnitDependenciesWindow . AllUnitsFilterEditChange ( Sender : TObject ):
    Include ( FFlags , udwNeedUpdateAllUnitsTreeView )
    IdleConnected := true

procedure TUnitDependenciesWindow . FormDestroy ( Sender : TObject ):
    IdleConnected := false
    LazarusIDE . RemoveHandlerOnProjectClose ( @ HandleProjectOpened )
    LazarusIDE . RemoveHandlerOnProjectOpened ( @ HandleProjectOpened )
    FreeUsesGraph
    FreeAndNil ( FNewGroups )
    FreeAndNil ( FNewUsesGraph )
    FreeAndNil ( FPendingUnitDependencyRoute )
    FreeAndNil ( FGroupLvlGraphSelectionsList )
    if EnvironmentOptions <> nil then:
        EnvironmentOptions . UnRegisterSubConfig ( FPackageGraphOpts )
        EnvironmentOptions . UnRegisterSubConfig ( FUnitGraphOpts )
    FreeAndNil ( FPackageGraphOpts )
    FreeAndNil ( FUnitGraphOpts )

procedure TUnitDependenciesWindow . GroupsLvlGraphSelectionChanged ( Sender : TObject ):
    UpdateUnitsLvlGraph

procedure TUnitDependenciesWindow . OnIdle ( Sender : TObject ; var Done : Boolean ):
    var
        Completed : boolean
    if udwParsing in FFlags then:
        fNewUsesGraph . Parse ( true , Completed , 200 )
        if Completed then:
            Exclude ( FFlags , udwParsing )
            // free old uses graph
            FreeUsesGraph
            // switch to new UsesGraph
            FUsesGraph := FNewUsesGraph
            FNewUsesGraph := nil
            FGroups := FNewGroups
            FNewGroups := nil
            // create Groups
            CreateGroups
            // mark cycles
            MarkCycles ( false )
            MarkCycles ( true )
            // hide progress bar and update stats
            ProgressBar1 . Visible := false
            ProgressBar1 . Style := pbstNormal
            RefreshButton . Enabled := true
            Timer1 . Enabled := false
            StatsLabel . Caption := Format ( lisUDUnits2 , [ IntToStr ( FUsesGraph . FilesTree . Count ) ] )
            // update controls
            UpdateAll
    else if udwNeedUpdateGroupsLvlGraph in FFlags then:
        UpdateGroupsLvlGraph
    else if udwNeedUpdateUnitsLvlGraph in FFlags then:
        UpdateUnitsLvlGraph
    else if udwNeedUpdateAllUnitsTreeView in FFlags then:
        UpdateAllUnitsTreeView
    else if udwNeedUpdateAllUnitsTVSearch in FFlags then:
        UpdateAllUnitsTreeViewSearch
    else if udwNeedUpdateSelUnitsTreeView in FFlags then:
        UpdateSelUnitsTreeView
    else if udwNeedUpdateSelUnitsTVSearch in FFlags then:
        UpdateSelUnitsTreeViewSearch
    else:
        IdleConnected := false
    Done := not IdleConnected

procedure TUnitDependenciesWindow . SearchPkgsCheckBoxChange ( Sender : TObject ):
    ScopeChanged

procedure TUnitDependenciesWindow . SearchSrcEditCheckBoxChange ( Sender : TObject ):
    ScopeChanged

procedure TUnitDependenciesWindow . SelUnitsSearchEditChange ( Sender : TObject ):
    Include ( FFlags , udwNeedUpdateSelUnitsTVSearch )
    IdleConnected := true

procedure TUnitDependenciesWindow . SelUnitsSearchNextSpeedButtonClick ( Sender : TObject ):
    SelectNextSearchTV ( SelUnitsTreeView , SelUnitsTreeView . Selected , true , true )
    fSelUnitsTVSearchStartNode := SelUnitsTreeView . Selected

procedure TUnitDependenciesWindow . SelUnitsSearchPrevSpeedButtonClick ( Sender : TObject ):
    SelectNextSearchTV ( SelUnitsTreeView , SelUnitsTreeView . Selected , false , true )
    fSelUnitsTVSearchStartNode := SelUnitsTreeView . Selected

procedure TUnitDependenciesWindow . SearchCustomFilesBrowseButtonClick ( Sender : TObject ):
    var
        Dlg : TSelectDirectoryDialog
        s : TCaption
        aFilename : String
        p : Integer
    Dlg := TSelectDirectoryDialog . Create ( nil )
    try:
        InitIDEFileDialog ( Dlg )
        Dlg . Options := Dlg . Options + [ ofPathMustExist ]
        if not Dlg . Execute then:
            exit
        aFilename := TrimFilename ( Dlg . FileName )
        s := SearchCustomFilesComboBox . Text
        p := 1
        if FindNextDelimitedItem ( s , ';' , p , aFilename ) <> '' then:
            exit
        if s <> '' then:
            s += ';'
        s += aFilename
        SearchCustomFilesComboBox . Text := s
        ScopeChanged
    finally:
        Dlg . Free

procedure TUnitDependenciesWindow . SearchCustomFilesCheckBoxChange ( Sender : TObject ):
    UpdateUnitsButtons
    ScopeChanged

procedure TUnitDependenciesWindow . SearchCustomFilesComboBoxChange ( Sender : TObject ):
    ScopeChanged

procedure TUnitDependenciesWindow . UnitsTVCollapseAllMenuItemClick ( Sender : TObject ):
    var
        TV : TTreeView
        i : Integer
    TV := TTreeView ( UnitsTVPopupMenu . PopupComponent )
    if not ( TV is TTreeView ) then:
        exit
    TV . BeginUpdate
    for i := 0 to TV . Items . TopLvlCount - 1 do:
        TV . Items . TopLvlItems [ i ] . Collapse ( true )
    TV . EndUpdate

procedure TUnitDependenciesWindow . UnitsTVCopyFilenameMenuItemClick ( Sender : TObject ):
    var
        UDNode : TUDNode
    if not GetPopupTV_UDNode ( UDNode ) then:
        exit
    Clipboard . AsText := GetFilename ( UDNode )

procedure TUnitDependenciesWindow . UnitsTVExpandAllMenuItemClick ( Sender : TObject ):
    var
        TV : TTreeView
        i : Integer
    TV := TTreeView ( UnitsTVPopupMenu . PopupComponent )
    if not ( TV is TTreeView ) then:
        exit
    TV . BeginUpdate
    for i := 0 to TV . Items . TopLvlCount - 1 do:
        TV . Items . TopLvlItems [ i ] . Expand ( true )
    TV . EndUpdate

procedure TUnitDependenciesWindow . UnitsTVOpenFileMenuItemClick ( Sender : TObject ):
    var
        UDNode : TUDNode
    if not GetPopupTV_UDNode ( UDNode ) then:
        exit
    LazarusIDE . DoOpenEditorFile ( GetFilename ( UDNode ) , - 1 , - 1 , OpnFlagsPlainFile )

procedure TUnitDependenciesWindow . UnitsTVPopupMenuPopup ( Sender : TObject ):
    var
        TV : TTreeView
        TVNode : TTreeNode
        UDNode : TUDNode
        aFilename : String
        ShortFilename : String
    TV := UnitsTVPopupMenu . PopupComponent as TTreeView
    UnitsTVExpandAllMenuItem . Visible := TV = AllUnitsTreeView
    TVNode := TV . Selected
    if ( TVNode <> nil ) and ( TObject ( TVNode . Data ) is TUDNode ) then:
        UDNode := TUDNode ( TVNode . Data )
        UnitsTVUnusedUnitsMenuItem . Enabled := UDNode . Typ = udnUnit
        aFilename := GetFilename ( UDNode )
        if aFilename <> '' then:
            ShortFilename := aFilename
            if length ( ShortFilename ) > 50 then:
                ShortFilename := '...' + ExtractFilename ( ShortFilename )
            UnitsTVCopyFilenameMenuItem . Enabled := true
            UnitsTVCopyFilenameMenuItem . Caption := Format ( lisCopyFilename , [ ShortFilename ] )
            UnitsTVOpenFileMenuItem . Visible := true
            UnitsTVOpenFileMenuItem . Caption := Format ( lisOpenLfm , [ ShortFilename ] )
        else:
            UnitsTVCopyFilenameMenuItem . Enabled := false
            UnitsTVCopyFilenameMenuItem . Caption := uemCopyFilename
            UnitsTVOpenFileMenuItem . Visible := false
    else:
        UnitsTVUnusedUnitsMenuItem . Enabled := false

procedure TUnitDependenciesWindow . UnitsTVUnusedUnitsMenuItemClick ( Sender : TObject ):
    var
        TV : TTreeView
        TVNode : TTreeNode
        UDNode : TUDNode
        Filename : String
        Code : TCodeBuffer
    TV := TTreeView ( UnitsTVPopupMenu . PopupComponent )
    if not ( TV is TTreeView ) then:
        exit
    TVNode := TV . Selected
    if ( TVNode = nil ) or not ( TObject ( TVNode . Data ) is TUDNode ) then:
        exit
    UDNode := TUDNode ( TVNode . Data )
    if UDNode . Typ <> udnUnit then:
        exit
    Filename := GetFilename ( UDNode )
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    ShowUnusedUnitsDialog ( Code )

procedure TUnitDependenciesWindow . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TUnitDependenciesWindow . CreateGroups:
    var
        i : Integer
    if FGroups = nil then:
        RaiseCatchableException ( '' )
    CreateProjectGroup ( LazarusIDE . ActiveProject )
    for i := 0 to PackageEditingInterface . GetPackageCount - 1 do:
        CreatePackageGroup ( PackageEditingInterface . GetPackages ( i ) )
    CreateFPCSrcGroups
    GuessGroupOfUnits

function TUnitDependenciesWindow . CreateProjectGroup ( AProject : TLazProject ) : TUGGroup:
    var
        i : Integer
        Filename : String
        CurUnit : TUGUnit
        ProjFile : TLazProjectFile
    if AProject = nil then:
        exit ( nil )
    Result := Groups . GetGroup ( GroupPrefixProject , true )
    Result . BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )
    if not FilenameIsAbsolute ( Result . BaseDir ) then:
        Result . BaseDir := ''
    //debugln(['TUnitDependenciesDialog.CreateProjectGroup ',Result.Name,' FileCount=',AProject.FileCount]);
    for i := 0 to AProject . FileCount - 1 do:
        ProjFile := AProject . Files [ i ]
        if not ProjFile . IsPartOfProject then:
            continue
        Filename := AProject . Files [ i ] . Filename
        CurUnit := UsesGraph . GetUnit ( Filename , false )
        if CurUnit = nil then:
            continue
        if not ( CurUnit is TUDUnit ) then:
            debugln ( [ 'TUnitDependenciesDialog.CreateProjectGroup WARNING: ' , CurUnit . Filename , ' ' , CurUnit . Classname , ' should be TUGGroupUnit' ] )
            continue
        if TUDUnit ( CurUnit ) . Group <> nil then:
            continue
        Result . AddUnit ( TUDUnit ( CurUnit ) )

function TUnitDependenciesWindow . CreatePackageGroup ( APackage : TIDEPackage ) : TUGGroup:
    var
        i : Integer
        Filename : String
        CurUnit : TUGUnit
    if APackage = nil then:
        exit ( nil )
    Result := Groups . GetGroup ( APackage . Name , true )
    Result . BaseDir := APackage . DirectoryExpanded
    if not FilenameIsAbsolute ( Result . BaseDir ) then:
        Result . BaseDir := ''
    //debugln(['TUnitDependenciesDialog.CreatePackageGroup ',Result.Name]);
    for i := 0 to APackage . FileCount - 1 do:
        Filename := APackage . Files [ i ] . GetFullFilename
        CurUnit := UsesGraph . GetUnit ( Filename , false )
        if CurUnit is TUDUnit then:
            if TUDUnit ( CurUnit ) . Group <> nil then:
                continue
            Result . AddUnit ( TUDUnit ( CurUnit ) )

procedure TUnitDependenciesWindow . CreateFPCSrcGroups:

    function ExtractFilePathStart ( Filename : string ; DirCount : integer ) : string:
        var
            p : Integer
        p := 1
        while p <= length ( Filename ) do:
            if Filename [ p ] = PathDelim then:
                DirCount -= 1
                if DirCount = 0 then:
                    Result := LeftStr ( Filename , p - 1 )
                    exit
            inc ( p )
        Result := Filename

    var
        FPCSrcDir : String
        Node : TAVLTreeNode
        CurUnit : TUDUnit
        Directory : String
        Grp : TUGGroup
        BaseDir : String
    FPCSrcDir := AppendPathDelim ( GetFPCSrcDir )

    // for each unit in the fpc source directory:
    // if in rtl/ put into group GroupPrefixFPCSrc+RTL
    // if in packages/<name>, put in group GroupPrefixFPCSrc+<name>
    Node := UsesGraph . FilesTree . FindLowest
    while Node <> nil do:
        CurUnit := TUDUnit ( Node . Data )
        Node := UsesGraph . FilesTree . FindSuccessor ( Node )
        if TUDUnit ( CurUnit ) . Group <> nil then:
            continue
        if CompareFilenames ( FPCSrcDir , LeftStr ( CurUnit . Filename , length ( FPCSrcDir ) ) ) <> 0 then:
            continue
        // a unit in the FPC sources
        BaseDir := ExtractFilePath ( CurUnit . Filename )
        Directory := copy ( BaseDir , length ( FPCSrcDir ) + 1 , length ( BaseDir ) )
        Directory := ExtractFilePathStart ( Directory , 2 )
        if LeftStr ( Directory , length ( 'rtl' ) ) = 'rtl' then:
            Directory := 'RTL'
        else if LeftStr ( Directory , length ( 'packages' ) ) = 'packages' then:
            System . Delete ( Directory , 1 , length ( 'packages' + PathDelim ) )
        Grp := Groups . GetGroup ( GroupPrefixFPCSrc + Directory , true )
        if Grp . BaseDir = '' then:
            Grp . BaseDir := BaseDir
        //debugln(['TUnitDependenciesDialog.CreateFPCSrcGroups ',Grp.Name]);
        Grp . AddUnit ( TUDUnit ( CurUnit ) )

procedure TUnitDependenciesWindow . GuessGroupOfUnits:
    var
        Node : TAVLTreeNode
        CurUnit : TUDUnit
        Filename : String
        Owners : TFPList
        i : Integer
        Group : TUGGroup
        CurDirectory : String
        LastDirectory : Char
    Owners := nil
    LastDirectory := '.'
    Node := UsesGraph . FilesTree . FindLowest
    while Node <> nil do:
        CurUnit := TUDUnit ( Node . Data )
        if CurUnit . Group = nil then:
            Filename := CurUnit . Filename
            //debugln(['TUnitDependenciesDialog.GuessGroupOfUnits no group for ',Filename]);
            CurDirectory := ExtractFilePath ( Filename )
            if CompareFilenames ( CurDirectory , LastDirectory ) <> 0 then:
                FreeAndNil ( Owners )
                Owners := PackageEditingInterface . GetPossibleOwnersOfUnit ( Filename , [ piosfIncludeSourceDirectories ] )
            Group := nil
            if ( Owners <> nil ) then:
                for i := 0 to Owners . Count - 1 do:
                    if TObject ( Owners [ i ] ) is TLazProject then:
                        Group := Groups . GetGroup ( GroupPrefixProject , true )
                        //debugln(['TUnitDependenciesDialog.GuessGroupOfUnits ',Group.Name]);
                        break
                    else if TObject ( Owners [ i ] ) is TIDEPackage then:
                        Group := Groups . GetGroup ( TIDEPackage ( Owners [ i ] ) . Name , true )
                        //debugln(['TUnitDependenciesDialog.GuessGroupOfUnits ',Group.Name]);
                        break
            if Group = nil then:
                Group := Groups . GetGroup ( GroupNone , true )
                //debugln(['TUnitDependenciesDialog.GuessGroupOfUnits ',Group.Name]);
            Group . AddUnit ( TUDUnit ( CurUnit ) )
        Node := UsesGraph . FilesTree . FindSuccessor ( Node )
    FreeAndNil ( Owners )

procedure TUnitDependenciesWindow . MarkCycles ( WithImplementationUses : boolean ):
    { Using Tarjan's strongly connected components (SCC) algorithm
}
    var
        TarjanIndex : integer
        Stack : TFPList
        // stack of TUDSCCNode

    function GetNode ( UDItem : TObject ) : TUDSCCNode:
        if UDItem is TUDUnit then:
            Result := TUDUnit ( UDItem ) . GetSCCNode
        else:
            Result := TUDUses ( UDItem ) . GetSCCNode

    procedure ClearNode ( Node : TUDSCCNode ):
        Node . TarjanIndex := - 1
        Node . TarjanLowLink := - 1
        Node . TarjanVisiting := false
        if WithImplementationUses then:
            Node . InImplCycle := false
        else:
            Node . InIntfCycle := false

    procedure SearchNode ( Node : TUDSCCNode ); forward;
    procedure SearchEdge ( FromNode , ToNode : TUDSCCNode ):
        if ToNode . TarjanIndex < 0 then:
            // not yet visited
            SearchNode ( ToNode )
            FromNode . TarjanLowLink := Min ( FromNode . TarjanLowLink , ToNode . TarjanLowLink )
        else if ToNode . TarjanVisiting then:
            // currently visiting => ToNode is in current SCC
            FromNode . TarjanLowLink := Min ( FromNode . TarjanLowLink , ToNode . TarjanIndex )

    procedure SearchNode ( Node : TUDSCCNode ):
        var
            UDUnit : TUDUnit
            UDUses : TUDUses
            i : Integer
            CycleNode : TUDSCCNode
            MoreThanOneNode : Boolean
            // true = there is a cycle with more than one node
        //debugln(['SearchNode ',Node.AsString]);
        // Set the depth index for Node to the smallest unused index
        Node . TarjanIndex := TarjanIndex
        Node . TarjanLowLink := TarjanIndex
        inc ( TarjanIndex )
        Stack . Add ( Node )
        Node . TarjanVisiting := true

        // search all edges
        if Node . UDItem is TUDUnit then:
            UDUnit := TUDUnit ( Node . UDItem )
            if UDUnit . UsesUnits <> nil then:
                for i := 0 to UDUnit . UsesUnits . Count - 1 do:
                    UDUses := TUDUses ( UDUnit . UsesUnits [ i ] )
                    if ( not WithImplementationUses ) and UDUses . InImplementation then:
                        continue
                    SearchEdge ( Node , GetNode ( UDUses ) )
        else:
            UDUses := TUDUses ( Node . UDItem )
            SearchEdge ( Node , GetNode ( UDUses . UsesUnit ) )

        if Node . TarjanIndex = Node . TarjanLowLink then:
            // this is a root node of a SCC
            MoreThanOneNode := TUDSCCNode ( Stack [ Stack . Count - 1 ] ) <> Node
            repeat:
                CycleNode := TUDSCCNode ( Stack [ Stack . Count - 1 ] )
                Stack . Delete ( Stack . Count - 1 )
                CycleNode . TarjanVisiting := false
                if MoreThanOneNode then:
                    if WithImplementationUses then:
                        CycleNode . InImplCycle := true
                    else:
                        CycleNode . InIntfCycle := true
                    //debugln(['SearchNode WithImpl=',WithImplementationUses,' Cycle=',CycleNode.AsString]);
            until CycleNode = Node

    var
        AVLNode : TAVLTreeNode
        UDUnit : TUDUnit
        Node : TUDSCCNode
        i : Integer
    // init
    TarjanIndex := 0
    for AVLNode in FUsesGraph . FilesTree do:
        UDUnit := TUDUnit ( AVLNode . Data )
        Node := GetNode ( UDUnit )
        ClearNode ( Node )
        if UDUnit . UsesUnits <> nil then:
            for i := 0 to UDUnit . UsesUnits . Count - 1 do:
                ClearNode ( GetNode ( TObject ( UDUnit . UsesUnits [ i ] ) ) )
    Stack := TFPList . Create
    try:
        // depth first search through the forest
        for AVLNode in FUsesGraph . FilesTree do:
            UDUnit := TUDUnit ( AVLNode . Data )
            //debugln(['TUnitDependenciesWindow.MarkCycles ',dbgsname(UDUnit)]);
            Node := GetNode ( UDUnit )
            if Node . TarjanIndex < 0 then:
                SearchNode ( Node )
    finally:
        Stack . Free

procedure TUnitDependenciesWindow . SetPendingUnitDependencyRoute ( AValue : TStrings ):
    if FPendingUnitDependencyRoute . Equals ( AValue ) then:
        Exit
    FPendingUnitDependencyRoute . Assign ( AValue )
    FFlags := FFlags + [ udwNeedUpdateAllUnitsTreeView , udwNeedUpdateSelUnitsTreeView ]
    IdleConnected := true

procedure TUnitDependenciesWindow . StartParsing:
    if ( FNewUsesGraph <> nil ) or ( udwParsing in FFlags ) then:
        RaiseCatchableException ( '' )
    Include ( FFlags , udwParsing )

    ProgressBar1 . Visible := true
    ProgressBar1 . Style := pbstMarquee
    StatsLabel . Caption := lisUDScanning
    Timer1 . Enabled := true
    RefreshButton . Enabled := false

    CreateUsesGraph ( FNewUsesGraph , FNewGroups )

    LazarusIDE . BeginCodeTools
    AddStartAndTargetUnits

    IdleConnected := true

procedure TUnitDependenciesWindow . ScopeChanged:
    FreeAndNil ( FNewGroups )
    FreeAndNil ( FNewUsesGraph )
    Exclude ( FFlags , udwParsing )
    StartParsing

procedure TUnitDependenciesWindow . SetCurrentUnit ( AValue : TUGUnit ):
    if FCurrentUnit = AValue then:
        Exit
    FCurrentUnit := AValue

function TUnitDependenciesWindow . CreateAllUnitsTree : TUDNode:
    var
        Node : TUDNode
        ParentNode : TUDNode
        GroupName : String
        ShowDirectories : Boolean
        ShowGroups : Boolean
        NodeText : String
        RootNode : TUDNode
        Filter : String
        UGUnit : TUDUnit
        AVLNode : TAVLTreeNode
        Group : TUGGroup
        GroupNode : TUDNode
        Filename : String
        p : Integer
        Dir : String
        DirNode : TUDNode
        BaseDir : String
        CurDir : String
    Filter := GetAllUnitsFilter ( true )
    ShowGroups := AllUnitsShowGroupNodesSpeedButton . Down
    ShowDirectories := AllUnitsShowDirsSpeedButton . Down
    RootNode := TUDNode . Create
    for AVLNode in UsesGraph . FilesTree do:
        UGUnit := TUDUnit ( AVLNode . Data )
        Filename := UGUnit . Filename
        NodeText := ExtractFileName ( Filename )
        if ( Filter <> '' ) and ( Pos ( Filter , UTF8LowerCase ( NodeText ) ) < 1 ) then:
            continue
        Group := UGUnit . Group
        BaseDir := ''
        if Group = nil then:
            GroupName := GroupNone
        else:
            GroupName := Group . Name
            if FilenameIsAbsolute ( Group . BaseDir ) then:
                BaseDir := ChompPathDelim ( Group . BaseDir )
        ParentNode := RootNode
        if ShowGroups then:
            // create group nodes
            GroupNode := ParentNode . GetNode ( udnGroup , GroupName , true )
            if GroupNode . Identifier = '' then:
                GroupNode . Identifier := GroupName
                GroupNode . Group := GroupName
            ParentNode := GroupNode
            if FilenameIsAbsolute ( BaseDir ) and FilenameIsAbsolute ( Filename ) then:
                Filename := CreateRelativePath ( Filename , BaseDir )
        if ShowDirectories then:
            // create directory nodes
            CurDir := BaseDir
            p := 1
            repeat:
                Dir := FindNextDirectoryInFilename ( Filename , p )
                if p > length ( Filename ) then:
                    break
                if Dir <> '' then:
                    DirNode := ParentNode . GetNode ( udnDirectory , Dir , true )
                    CurDir += PathDelim + Dir
                    if DirNode . Identifier = '' then:
                        DirNode . Identifier := CurDir
                    ParentNode := DirNode
            until false
        Node := ParentNode . GetNode ( udnUnit , NodeText , true )
        Node . Identifier := UGUnit . Filename
        Node . Group := GroupName
        Node . IntfCycle := UGUnit . GetSCCNode . InIntfCycle
        Node . ImplCycle := UGUnit . GetSCCNode . InImplCycle
        Node . HasImplementationUses := UGUnit . HasImplementationUses
    Result := RootNode

function TUnitDependenciesWindow . CreateSelUnitsTree : TUDNode:
    var
        RootNode : TUDNode
        SelTVNode : TTreeNode
        SelUDNode : TUDNode
        UDNode : TUDNode
    RootNode := TUDNode . Create
    SelTVNode := AllUnitsTreeView . GetFirstMultiSelected
    if SelTVNode = nil then:
        SelTVNode := AllUnitsTreeView . Selected
    //debugln(['TUnitDependenciesWindow.CreateSelUnitsTree SelTVNode=',SelTVNode<>nil]);
    while SelTVNode <> nil do:
        if TObject ( SelTVNode . Data ) is TUDNode then:
            SelUDNode := TUDNode ( SelTVNode . Data )
            if SelUDNode . Typ = udnUnit then:
                UDNode := RootNode . GetNode ( udnUnit , SelUDNode . NodeText , true )
                UDNode . Identifier := SelUDNode . Identifier
                UDNode . Group := SelUDNode . Group
                AddUsesSubNodes ( UDNode )
        SelTVNode := SelTVNode . GetNextMultiSelected

    ExpandPendingUnitDependencyRoute ( RootNode )

    Result := RootNode

procedure TUnitDependenciesWindow . DoLoadedOpts ( Sender : TObject ):
    if Sender = FPackageGraphOpts then:
        FPackageGraphOpts . WriteToGraph ( GroupsLvlGraph )
    else:
        FUnitGraphOpts . WriteToGraph ( UnitsLvlGraph )

procedure TUnitDependenciesWindow . ExpandPendingUnitDependencyRoute ( RootNode : TUDNode ):
    var
        i : Integer
        CurUnitName : String
        UDNode : TUDNode
        IntfUDNode : TUDNode
        ParentUDNode : TUDNode
    if PendingUnitDependencyRoute . Count = 0 then:
        exit
    ConvertUnitNameRouteToPath ( PendingUnitDependencyRoute )
    try:
        ParentUDNode := RootNode
        for i := 0 to PendingUnitDependencyRoute . Count - 1 do:
            CurUnitName := PendingUnitDependencyRoute [ i ]
            UDNode := ParentUDNode . FindUnit ( CurUnitName )
            //debugln(['TUnitDependenciesWindow.ExpandPendingUnitDependencyPath CurUnitName="',CurUnitName,'" UDNode=',DbgSName(UDNode)]);
            if UDNode = nil then:
                exit
            if i = PendingUnitDependencyRoute . Count - 1 then:
                exit
            IntfUDNode := UDNode . FindFirst ( udnInterface )
            if IntfUDNode = nil then:
                if UDNode . Count > 0 then:
                    exit
                // already expanded -> has no interface
                // expand
                AddUsesSubNodes ( UDNode )
                IntfUDNode := UDNode . FindFirst ( udnInterface )
                if IntfUDNode = nil then:
                    exit
            ParentUDNode := IntfUDNode
    finally:
        // apply only once => clear pending
        PendingUnitDependencyRoute . Clear

procedure TUnitDependenciesWindow . ConvertUnitNameRouteToPath ( Route : TStrings ):
    var
        UGUnitList : TFPList
        UGUnit : TUGUnit
        i : Integer
    if Route . Count <= 1 then:
        exit
    UGUnitList := TFPList . Create
    try:
        // convert unit names to TUGUnit
        for i := 0 to Route . Count - 1 do:
            UGUnit := FUsesGraph . FindUnit ( Route [ i ] )
            if UGUnit = nil then:
                continue
            UGUnitList . Add ( UGUnit )
        // insert missing links
        FUsesGraph . InsertMissingLinks ( UGUnitList )
        // convert TUGUnit to unit names
        Route . Clear
        for i := 0 to UGUnitList . Count - 1 do:
            Route . Add ( ExtractFileNameOnly ( TUGUnit ( UGUnitList [ i ] ) . Filename ) )
    finally:
        UGUnitList . Free

procedure TUnitDependenciesWindow . AddUsesSubNodes ( UDNode : TUDNode ):

    procedure AddUses ( ParentUDNode : TUDNode ; UsesList : TFPList ; NodeTyp : TUDNodeType ):
        var
            i : Integer
            UGUses : TUDUses
            NodeText : String
            SectionUDNode : TUDNode
            InImplementation : Boolean
            UsedBy : Boolean
            OtherUnit : TUDUnit
            Filename : String
            UDNode : TUDNode
            GroupName : String
            Cnt : Integer
            HasIntfCycle : Boolean
            HasImplCycle : Boolean
        if ParentUDNode = nil then:
            exit
        if UsesList = nil then:
            exit
        if not ( NodeTyp in [ udnInterface , udnImplementation , udnUsedByInterface , udnUsedByImplementation ] ) then:
            exit
        InImplementation := ( NodeTyp in [ udnImplementation , udnUsedByImplementation ] )
        UsedBy := ( NodeTyp in [ udnUsedByInterface , udnUsedByImplementation ] )

        // count the number of uses
        Cnt := 0
        HasIntfCycle := false
        HasImplCycle := false
        for i := 0 to UsesList . Count - 1 do:
            UGUses := TUDUses ( UsesList [ i ] )
            if UGUses . InImplementation <> InImplementation then:
                continue
            HasIntfCycle := HasIntfCycle or UGUses . GetSCCNode . InIntfCycle
            HasImplCycle := HasImplCycle or UGUses . GetSCCNode . InImplCycle
            inc ( Cnt )
        if Cnt = 0 then:
            exit

        // create a section node
        NodeText := IntToStr ( Cnt )
        case NodeTyp of:
            udnInterface:
                NodeText := Format ( lisUDInterfaceUses2 , [ NodeText ] )
            udnImplementation:
                NodeText := Format ( lisUDImplementationUses2 , [ NodeText ] )
            udnUsedByInterface:
                NodeText := Format ( lisUDUsedByInterfaces2 , [ NodeText ] )
            udnUsedByImplementation:
                NodeText := Format ( lisUDUsedByImplementations2 , [ NodeText ] )
            else:
                exit
        SectionUDNode := ParentUDNode . GetNode ( NodeTyp , NodeText , true )
        SectionUDNode . IntfCycle := HasIntfCycle
        SectionUDNode . ImplCycle := HasImplCycle

        // create unit nodes
        for i := 0 to UsesList . Count - 1 do:
            UGUses := TUDUses ( UsesList [ i ] )
            if UGUses . InImplementation <> InImplementation then:
                continue
            if UsedBy then:
                OtherUnit := TUDUnit ( UGUses . Owner )
            else:
                OtherUnit := TUDUnit ( UGUses . UsesUnit )
            Filename := OtherUnit . Filename
            NodeText := ExtractFileName ( Filename )
            UDNode := SectionUDNode . GetNode ( udnUnit , NodeText , true )
            UDNode . Identifier := Filename
            if OtherUnit . Group <> nil then:
                GroupName := OtherUnit . Group . Name
            else:
                GroupName := GroupNone
            UDNode . Group := GroupName
            UDNode . HasChildren := ( ( OtherUnit . UsedByUnits <> nil ) and ( OtherUnit . UsedByUnits . Count > 0 ) ) or ( ( OtherUnit . UsesUnits <> nil ) and ( OtherUnit . UsesUnits . Count > 0 ) )
            UDNode . IntfCycle := UGUses . GetSCCNode . InIntfCycle
            UDNode . ImplCycle := UGUses . GetSCCNode . InImplCycle

    var
        Filename : String
        UGUnit : TUDUnit
    // add connected units
    Filename := UDNode . Identifier
    UGUnit := TUDUnit ( UsesGraph . GetUnit ( Filename , false ) )
    if UGUnit <> nil then:
        AddUses ( UDNode , UGUnit . UsesUnits , udnInterface )
        AddUses ( UDNode , UGUnit . UsesUnits , udnImplementation )
        AddUses ( UDNode , UGUnit . UsedByUnits , udnUsedByInterface )
        AddUses ( UDNode , UGUnit . UsedByUnits , udnUsedByImplementation )

procedure TUnitDependenciesWindow . SelectNextSearchTV ( TV : TTreeView ; StartTVNode : TTreeNode ; SearchNext , SkipStart : boolean ):
    var
        TVNode : TTreeNode
        NextTVNode : TTreeNode
        PrevTVNode : TTreeNode
        LowerSearch : String
    //debugln(['TUnitDependenciesWindow.SelectNextSearchTV START ',DbgSName(TV),' ',StartTVNode<>nil,' SearchNext=',SearchNext,' SkipStart=',SkipStart]);
    TV . BeginUpdate
    try:
        TVNode := StartTVNode
        if TVNode = nil then:
            if SearchNext then:
                TVNode := TV . Items . GetFirstNode
            else:
                TVNode := TV . Items . GetLastNode
            SkipStart := false
        if TV = AllUnitsTreeView then:
            LowerSearch := GetAllUnitsSearch ( true )
        else:
            LowerSearch := GetSelUnitsSearch ( true )
        //if TVNode<>nil then debugln(['TUnitDependenciesWindow.SelectNextSearchTV searching "',LowerSearch,'" TVNode=',TVNode.Text,' SearchNext=',SearchNext,' SkipStart=',SkipStart]);
        TVNode := FindNextTVNode ( TVNode , LowerSearch , SearchNext , SkipStart )
        //if TVNode<>nil then debugln(['TUnitDependenciesWindow.SelectNextSearchTV found TVNode=',TVNode.Text]);
        NextTVNode := nil
        PrevTVNode := nil
        if TVNode <> nil then:
            TV . Items . ClearMultiSelection ( True )
            TV . Selected := TVNode
            TV . MakeSelectionVisible
            NextTVNode := FindNextTVNode ( TVNode , LowerSearch , true , true )
            PrevTVNode := FindNextTVNode ( TVNode , LowerSearch , false , true )
        if TV = AllUnitsTreeView then:
            AllUnitsSearchNextSpeedButton . Enabled := NextTVNode <> nil
            AllUnitsSearchPrevSpeedButton . Enabled := PrevTVNode <> nil
        else:
            SelUnitsSearchNextSpeedButton . Enabled := NextTVNode <> nil
            SelUnitsSearchPrevSpeedButton . Enabled := PrevTVNode <> nil
    finally:
        TV . EndUpdate
    //debugln(['TUnitDependenciesWindow.SelectNextSearchTV END']);

procedure TUnitDependenciesWindow . AddStartAndTargetUnits:
    var
        aProject : TLazProject
        i : Integer
        SrcEdit : TSourceEditorInterface
        AFilename : String
        Pkg : TIDEPackage
        j : Integer
        PkgFile : TLazPackageFile
        GraphGroup : TLvlGraphNode
        UnitGroup : TUGGroup
    FNewUsesGraph . TargetAll := true

    // project lpr
    aProject := LazarusIDE . ActiveProject
    if ( aProject <> nil ) and ( aProject . MainFile <> nil ) then:
        FNewUsesGraph . AddStartUnit ( aProject . MainFile . Filename )

    // add all open packages
    if SearchPkgsCheckBox . Checked then:
        for i := 0 to PackageEditingInterface . GetPackageCount - 1 do:
            Pkg := PackageEditingInterface . GetPackages ( i )
            if not FilenameIsAbsolute ( Pkg . Filename ) then:
                continue
            for j := 0 to Pkg . FileCount - 1 do:
                PkgFile := Pkg . Files [ j ]
                if PkgFile . Removed then:
                    continue
                if not ( PkgFile . FileType in PkgFileRealUnitTypes ) then:
                    continue
                if not PkgFile . InUses then:
                    continue
                aFilename := PkgFile . GetFullFilename
                if FilenameIsAbsolute ( AFilename ) and FilenameIsPascalUnit ( AFilename ) then:
                    FNewUsesGraph . AddStartUnit ( AFilename )

    // add all source editor files
    if SearchSrcEditCheckBox . Checked then:
        for i := 0 to SourceEditorManagerIntf . SourceEditorCount - 1 do:
            SrcEdit := SourceEditorManagerIntf . SourceEditors [ i ]
            AFilename := SrcEdit . FileName
            if FilenameIsPascalUnit ( AFilename ) then:
                FNewUsesGraph . AddStartUnit ( AFilename )

    if udwNeedUpdateUnitsLvlGraph in FFlags then:
        GraphGroup := GroupsLvlGraph . Graph . FirstSelected
        while GraphGroup <> nil do:
            UnitGroup := TUGGroup ( GraphGroup . Data )
            if UnitGroup <> nil then:
                if UnitGroup . Units . FindLowest = nil then:
                    Pkg := PackageEditingInterface . FindPackageWithName ( UnitGroup . Name )
                    if ( Pkg <> nil ) and ( Pkg . FileCount > 0 ) and ( FilenameIsAbsolute ( Pkg . Filename ) ) then:
                        for j := 0 to Pkg . FileCount - 1 do:
                            PkgFile := Pkg . Files [ j ]
                            if PkgFile . Removed then:
                                continue
                            if not ( PkgFile . FileType in PkgFileRealUnitTypes ) then:
                                continue
                            if not PkgFile . InUses then:
                                continue
                            aFilename := PkgFile . GetFullFilename
                            if FilenameIsAbsolute ( AFilename ) and FilenameIsPascalUnit ( AFilename ) then:
                                FNewUsesGraph . AddStartUnit ( AFilename )
            GraphGroup := GraphGroup . NextSelected

    // additional units and directories
    if SearchCustomFilesCheckBox . Checked then:
        AddAdditionalFilesAsStartUnits

procedure TUnitDependenciesWindow . AddAdditionalFilesAsStartUnits:
    var
        List : TCaption
        aFilename : String
        Files : TStrings
        i : Integer
        p : Integer
    List := SearchCustomFilesComboBox . Text
    p := 1
    while p <= length ( List ) do:
        aFilename := TrimAndExpandFilename ( GetNextDelimitedItem ( List , ';' , p ) )
        if ( AFilename = '' ) then:
            continue
        if not FileExistsCached ( aFilename ) then:
            continue
        if DirPathExistsCached ( aFilename ) then:
            aFilename := AppendPathDelim ( aFilename )
            // add all units in directory
            Files := nil
            try:
                CodeToolBoss . DirectoryCachePool . GetListing ( aFilename , Files , false )
                if Files <> nil then:
                    for i := 0 to Files . Count - 1 do:
                        if FilenameIsPascalUnit ( Files [ i ] ) then:
                            fNewUsesGraph . AddStartUnit ( aFilename + Files [ i ] )
            finally:
                Files . Free
        else:
            // add a single file
            fNewUsesGraph . AddStartUnit ( aFilename )

procedure TUnitDependenciesWindow . SetupGroupsTabSheet:
    GroupsTabSheet . Caption := lisUDProjectsAndPackages

    GroupsLvlGraph := TLvlGraphControl . Create ( Self )
    with GroupsLvlGraph do:
        Name := 'GroupsLvlGraph'
        Caption := ''
        Align := alTop
        Height := 200
        NodeStyle . GapBottom := 5
        Parent := GroupsTabSheet
        Options := Options + [ lgoMinimizeEdgeLens ]
        OnSelectionChanged := @ GroupsLvlGraphSelectionChanged
        Images := IDEImages . Images_16
        PopupMenu := GraphPopupMenu
        EdgeStyle . BackColor := $5870FF
        EdgeStyle . BackHighlightColor := clRed
        EdgeStyle . BackNodeSelectedColor := clFuchsia
        EdgeStyle . NodeSelectedColor := clBlue

    GroupsSplitter . Top := GroupsLvlGraph . Height

    UnitsLvlGraph := TLvlGraphControl . Create ( Self )
    with UnitsLvlGraph do:
        Name := 'UnitsLvlGraph'
        Caption := ''
        Align := alClient
        NodeStyle . GapBottom := 5
        Parent := UnitGraphPanel
        Options := Options + [ lgoMinimizeEdgeLens ]
        OnSelectionChanged := @ UnitsLvlGraphSelectionChanged
        OnMouseDown := @ UnitsLvlGraphMouseDown
        Images := IDEImages . Images_16
        PopupMenu := GraphPopupMenu
        EdgeStyle . BackColor := $5870FF
        EdgeStyle . BackHighlightColor := clRed
        EdgeStyle . BackNodeSelectedColor := clFuchsia
        EdgeStyle . NodeSelectedColor := clBlue

procedure TUnitDependenciesWindow . SetupUnitsTabSheet:
    UnitsTabSheet . Caption := lisUDUnits

    // start searching
    SearchCustomFilesCheckBox . Caption := lisUDAdditionalDirectories
    SearchCustomFilesCheckBox . Hint := lisUDByDefaultOnlyTheProjectUnitsAndTheSourceEditorUnit
    SearchCustomFilesComboBox . Text := ''
    SearchCustomFilesBrowseButton . Caption := lisPathEditBrowse

    SearchPkgsCheckBox . Caption := lisUDAllPackageUnits
    SearchSrcEditCheckBox . Caption := lisUDAllSourceEditorUnits

    // view all units
    AllUnitsGroupBox . Caption := lisUDAllUnits

    AllUnitsShowDirsSpeedButton . Hint := lisUDShowNodesForDirectories
    IDEImages . AssignImage ( AllUnitsShowDirsSpeedButton , 'pkg_hierarchical' )
    AllUnitsShowDirsSpeedButton . Down := true
    AllUnitsShowGroupNodesSpeedButton . Hint := lisUDShowNodesForProjectAndPackages
    IDEImages . AssignImage ( AllUnitsShowGroupNodesSpeedButton , 'pkg_hierarchical' )
    AllUnitsShowGroupNodesSpeedButton . Down := true

    AllUnitsSearchNextSpeedButton . Hint := lisUDSearchNextOccurrenceOfThisPhrase
    IDEImages . AssignImage ( AllUnitsSearchNextSpeedButton , 'arrow_down' )
    AllUnitsSearchPrevSpeedButton . Hint := lisUDSearchPreviousOccurrenceOfThisPhrase
    IDEImages . AssignImage ( AllUnitsSearchPrevSpeedButton , 'arrow_up' )

    // selected units
    SelectedUnitsGroupBox . Caption := lisUDSelectedUnits
    SelUnitsSearchNextSpeedButton . Hint := lisUDSearchNextUnitOfThisPhrase
    IDEImages . AssignImage ( SelUnitsSearchNextSpeedButton , 'arrow_down' )
    SelUnitsSearchPrevSpeedButton . Hint := lisUDSearchPreviousUnitOfThisPhrase
    IDEImages . AssignImage ( SelUnitsSearchPrevSpeedButton , 'arrow_up' )

    // popup menu
    UnitsTVCopyFilenameMenuItem . Caption := uemCopyFilename
    UnitsTVUnusedUnitsMenuItem . Caption := lisShowUnusedUnits
    UnitsTVExpandAllMenuItem . Caption := lisUDExpandAllNodes
    UnitsTVCollapseAllMenuItem . Caption := lisUDCollapseAllNodes

    UpdateUnitsButtons

procedure TUnitDependenciesWindow . StoreGroupLvlGraphSelections:
    var
        SelNode : TLvlGraphNode
    SelNode := GroupsLvlGraph . Graph . FirstSelected
    if SelNode = nil then:
        exit
    FGroupLvlGraphSelectionsList . Clear
    while SelNode <> nil do:
        FGroupLvlGraphSelectionsList . Add ( SelNode . Caption )
        SelNode := SelNode . NextSelected

procedure TUnitDependenciesWindow . UpdateUnitsButtons:
    SearchCustomFilesComboBox . Enabled := SearchCustomFilesCheckBox . Checked
    SearchCustomFilesBrowseButton . Enabled := SearchCustomFilesCheckBox . Checked

procedure TUnitDependenciesWindow . UpdateAll:
    UpdateGroupsLvlGraph
    UpdateUnitsLvlGraph
    UpdateAllUnitsTreeView

procedure TUnitDependenciesWindow . UpdateGroupsLvlGraph:
    var
        AVLNode : TAVLTreeNode
        Group : TUGGroup
        Graph : TLvlGraph
        PkgList : TFPList
        i : Integer
        RequiredPkg : TIDEPackage
        GroupObj : TObject
        GraphGroup , ReqNode : TLvlGraphNode
        UnitNode : TAVLTreeNode
        GrpUnit : TUDUnit
        UsedUnit : TUDUnit
    Exclude ( FFlags , udwNeedUpdateGroupsLvlGraph )
    GroupsLvlGraph . BeginUpdate
    GroupsLvlGraph . OnSelectionChanged := nil
    Graph := GroupsLvlGraph . Graph

    StoreGroupLvlGraphSelections
    Graph . Clear
    AVLNode := Groups . Groups . FindLowest
    while AVLNode <> nil do:
        Group := TUGGroup ( AVLNode . Data )
        AVLNode := Groups . Groups . FindSuccessor ( AVLNode )
        GraphGroup := Graph . GetNode ( Group . Name , true )
        if FGroupLvlGraphSelectionsList . IndexOf ( Group . Name ) >= 0 then:
            GraphGroup . Selected := True
        GraphGroup . Data := Group
        GroupObj := nil
        if IsProjectGroup ( Group ) then:
            // project
            GroupObj := LazarusIDE . ActiveProject
            GraphGroup . Selected := ( FGroupLvlGraphSelectionsList . Count = 0 ) or ( FGroupLvlGraphSelectionsList . IndexOf ( Group . Name ) >= 0 )
            GraphGroup . ImageIndex := fImgIndexProject
        else:
            // package
            GroupObj := PackageEditingInterface . FindPackageWithName ( Group . Name )
            GraphGroup . ImageIndex := fImgIndexPackage
        if GroupObj <> nil then:
            // add lpk dependencies
            PkgList := nil
            try:
                PackageEditingInterface . GetRequiredPackages ( GroupObj , PkgList , [ pirNotRecursive ] )
                if ( PkgList <> nil ) then:
                    // add for each dependency an edge in the Graph
                    for i := 0 to PkgList . Count - 1 do:
                        RequiredPkg := TIDEPackage ( PkgList [ i ] )
                        ReqNode := Graph . GetNode ( RequiredPkg . Name , true )
                        if FGroupLvlGraphSelectionsList . IndexOf ( RequiredPkg . Name ) >= 0 then:
                            ReqNode . Selected := True
                        ReqNode . ImageIndex := fImgIndexPackage
                        Graph . GetEdge ( GraphGroup , ReqNode , true )
            finally:
                PkgList . Free
        else if IsFPCSrcGroup ( Group ) then:
            // add FPC source dependencies
            UnitNode := Group . Units . FindLowest
            while UnitNode <> nil do:
                GrpUnit := TUDUnit ( UnitNode . Data )
                UnitNode := Group . Units . FindSuccessor ( UnitNode )
                if GrpUnit . UsesUnits = nil then:
                    continue
                for i := 0 to GrpUnit . UsesUnits . Count - 1 do:
                    UsedUnit := TUDUnit ( TUDUses ( GrpUnit . UsesUnits [ i ] ) . UsesUnit )
                    if ( UsedUnit . Group = nil ) or ( UsedUnit . Group = Group ) then:
                        continue
                    ReqNode := Graph . GetNode ( UsedUnit . Group . Name , true )
                    if FGroupLvlGraphSelectionsList . IndexOf ( UsedUnit . Group . Name ) >= 0 then:
                        ReqNode . Selected := True
                    Graph . GetEdge ( GraphGroup , ReqNode , true )
    GroupsLvlGraph . EndUpdate
    GroupsLvlGraph . OnSelectionChanged := @ GroupsLvlGraphSelectionChanged
    FGroupLvlGraphSelectionsList . Clear

procedure TUnitDependenciesWindow . UpdateUnitsLvlGraph:

    function UnitToCaption ( AnUnit : TUGUnit ) : string:
        Result := ExtractFileNameOnly ( AnUnit . Filename )

    var
        NewUnitNodeMap : TUnitNodeMap

    function FindOrCreateTextNode ( AName : string ; out ANode : PVirtualNode ; AnWithCheckbox : Boolean = True ) : boolean:
        var
            i : Integer
            c : String
        Result := True
        ANode := nil
        if FUnitNodeMap <> nil then:
            i := FUnitNodeMap . IndexOf ( AName )
            if i >= 0 then:
                ANode := FUnitNodeMap . Data [ i ]
                FUnitNodeMap . Delete ( i )

        if ( ANode = nil ) then:
            ANode := NewUnitNodeMap [ AName ]
            if ( ANode <> nil ) then:
                if AnWithCheckbox then:
                    Result := UnitGraphFilter . CheckState [ ANode ] = csCheckedNormal
                exit

            c := AName
            ANode := UnitGraphFilter . AddChild ( nil , pointer ( c ) )
            Pointer ( c ) := nil
            if AnWithCheckbox then:
                UnitGraphFilter . CheckType [ ANode ] := ctCheckBox
                UnitGraphFilter . CheckState [ ANode ] := csCheckedNormal
        else:
            Result := UnitGraphFilter . CheckState [ ANode ] = csCheckedNormal

        NewUnitNodeMap . Add ( AName , ANode )

    const
        ZWSPACE = #$E2#$80#$8B
    var
        GraphGroup : TLvlGraphNode
        NewUnits : TFilenameToPointerTree
        UnitGroup , RequiredGroup : TUGGroup
        AVLNode : TAVLTreeNode
        GroupUnit : TUDUnit
        i : Integer
        HasChanged , ShowRequiredPkg : Boolean
        Graph : TLvlGraph
        CurUses : TUDUses
        SourceGraphNode : TLvlGraphNode
        TargetGraphNode : TLvlGraphNode
        NewGroups : TStringToPointerTree
        UsedUnit : TUDUnit
        Pkg : TIDEPackage
        c : String
        nd : PVirtualNode
        m : TUnitNodeMap

    Exclude ( FFlags , udwNeedUpdateUnitsLvlGraph )
    NewGroups := TStringToPointerTree . Create ( false )
    NewUnits := TFilenameToPointerTree . Create ( false )

    UnitsLvlGraph . BeginUpdate
    UnitGraphFilter . BeginUpdate
    try:
        // fetch new list of units
        GraphGroup := GroupsLvlGraph . Graph . FirstSelected
        while GraphGroup <> nil do:
            UnitGroup := TUGGroup ( GraphGroup . Data )
            if UnitGroup <> nil then:
                NewGroups [ UnitGroup . Name ] := UnitGroup
                AVLNode := UnitGroup . Units . FindLowest
                if AVLNode = nil then:
                    if IsProjectGroup ( UnitGroup . Name ) and ( LazarusIDE . ActiveProject . FileCount <> 0 ) then:
                        Include ( FFlags , udwNeedUpdateUnitsLvlGraph )
                    else:
                        Pkg := PackageEditingInterface . FindPackageWithName ( UnitGroup . Name )
                        if ( Pkg <> nil ) and ( Pkg . FileCount > 0 ) and ( FilenameIsAbsolute ( Pkg . Filename ) ) then:
                            Include ( FFlags , udwNeedUpdateUnitsLvlGraph )
                while AVLNode <> nil do:
                    GroupUnit := TUDUnit ( AVLNode . Data )
                    NewUnits [ GroupUnit . Filename ] := GroupUnit
                    AVLNode := UnitGroup . Units . FindSuccessor ( AVLNode )
            GraphGroup := GraphGroup . NextSelected
        if udwNeedUpdateUnitsLvlGraph in FFlags then:
            StartParsing

        // check if something changed
        ShowRequiredPkg := chkShowRequiredPkg . Checked
        Graph := UnitsLvlGraph . Graph
        HasChanged := false
        i := 0
        AVLNode := NewUnits . Tree . FindLowest
        while AVLNode <> nil do:
            GroupUnit := TUDUnit ( NewUnits . GetNodeData ( AVLNode ) ^ . Value )
            if ( Graph . NodeCount <= i ) or ( Graph . Nodes [ i ] . Data <> Pointer ( GroupUnit ) ) then:
                HasChanged := true
                break
            i += 1
            AVLNode := NewUnits . Tree . FindSuccessor ( AVLNode )
        if i < Graph . NodeCount then:
            HasChanged := true
        if not HasChanged then:
            exit

        // units changed -> update level graph of units
        NewUnitNodeMap := TUnitNodeMap . Create
        Graph . Clear
        AVLNode := NewUnits . Tree . FindLowest
        while AVLNode <> nil do:
            GroupUnit := TUDUnit ( NewUnits . GetNodeData ( AVLNode ) ^ . Value )
            c := UnitToCaption ( GroupUnit )
            if not FindOrCreateTextNode ( c , nd ) then:
                AVLNode := NewUnits . Tree . FindSuccessor ( AVLNode )
                Continue
            SourceGraphNode := Graph . GetNode ( c , true )
            SourceGraphNode . Data := GroupUnit
            SourceGraphNode . ImageIndex := fImgIndexUnit
            if GroupUnit . GetSCCNode . InIntfCycle then:
                SourceGraphNode . OverlayIndex := fImgIndexOverlayIntfCycle
            else if GroupUnit . GetSCCNode . InImplCycle then:
                SourceGraphNode . OverlayIndex := fImgIndexOverlayImplCycle
            else if GroupUnit . HasImplementationUses then:
                SourceGraphNode . OverlayIndex := fImgIndexOverlayImplUses
            if GroupUnit . UsesUnits <> nil then:
                for i := 0 to GroupUnit . UsesUnits . Count - 1 do:
                    CurUses := TUDUses ( GroupUnit . UsesUnits [ i ] )
                    UsedUnit := TUDUnit ( CurUses . UsesUnit )
                    RequiredGroup := UsedUnit . Group
                    if RequiredGroup = nil then:
                        continue
                    if not NewGroups . Contains ( RequiredGroup . Name ) then:
                        if ShowRequiredPkg then:
                            FindOrCreateTextNode ( ZWSPACE + RequiredGroup . Name , nd , False )
                            TargetGraphNode := Graph . GetNode ( ZWSPACE + RequiredGroup . Name , true )
                            TargetGraphNode . Data := RequiredGroup
                            TargetGraphNode . ImageIndex := fImgIndexPackage
                            Graph . GetEdge ( SourceGraphNode , TargetGraphNode , true )
                        continue
                    c := UnitToCaption ( UsedUnit )
                    if not FindOrCreateTextNode ( c , nd ) then:
                        Continue
                    TargetGraphNode := Graph . GetNode ( c , true )
                    TargetGraphNode . Data := UsedUnit
                    TargetGraphNode . ImageIndex := fImgIndexUnit
                    if UsedUnit . GetSCCNode . InIntfCycle then:
                        TargetGraphNode . OverlayIndex := fImgIndexOverlayIntfCycle
                    else if UsedUnit . GetSCCNode . InImplCycle then:
                        TargetGraphNode . OverlayIndex := fImgIndexOverlayImplCycle
                    else if UsedUnit . HasImplementationUses then:
                        TargetGraphNode . OverlayIndex := fImgIndexOverlayImplUses
                    Graph . GetEdge ( SourceGraphNode , TargetGraphNode , true )
            AVLNode := NewUnits . Tree . FindSuccessor ( AVLNode )

        if FUnitNodeMap <> nil then:
            m := FUnitNodeMap
            FUnitNodeMap := nil
            for i := 0 to m . Count - 1 do:
                UnitGraphFilter . DeleteNode ( m . Data [ i ] )
            m . Destroy

        FUnitNodeMap := NewUnitNodeMap
        UnitGraphFilter . SortTree ( 0 , sdAscending )
    finally:
        UnitsLvlGraph . EndUpdate
        UnitGraphFilter . EndUpdate
        NewGroups . Free
        NewUnits . Free

procedure TUnitDependenciesWindow . CreateTVNodes ( TV : TTreeView ; ParentTVNode : TTreeNode ; ParentUDNode : TUDNode ; Expand : boolean ):
    var
        AVLNode : TAVLTreeNode
        UDNode : TUDNode
        TVNode : TTreeNode
    if ParentUDNode = nil then:
        exit
    AVLNode := ParentUDNode . ChildNodes . FindLowest
    while AVLNode <> nil do:
        UDNode := TUDNode ( AVLNode . Data )
        TVNode := TV . Items . AddChild ( ParentTVNode , UDNode . NodeText )
        UDNode . TVNode := TVNode
        TVNode . Data := UDNode
        TVNode . ImageIndex := GetImgIndex ( UDNode )
        TVNode . SelectedIndex := TVNode . ImageIndex
        TVNode . HasChildren := UDNode . HasChildren
        if UDNode . IntfCycle then:
            TVNode . OverlayIndex := fImgIndexOverlayIntfCycle
        else if UDNode . ImplCycle then:
            TVNode . OverlayIndex := fImgIndexOverlayImplCycle
        else if UDNode . HasImplementationUses then:
            TVNode . OverlayIndex := fImgIndexOverlayImplUses
        //if TVNode.OverlayIndex>=0 then
        //  debugln(['TUnitDependenciesWindow.CreateTVNodes ',TVNode.Text,' Overlay=',TVNode.OverlayIndex,' ',TV.Images.Count]);
        CreateTVNodes ( TV , TVNode , UDNode , Expand )
        TVNode . Expanded := Expand and ( TVNode . Count > 0 )
        AVLNode := ParentUDNode . ChildNodes . FindSuccessor ( AVLNode )

procedure TUnitDependenciesWindow . FreeUsesGraph:
    FreeAndNil ( FAllUnitsRootUDNode )
    FreeAndNil ( FSelUnitsRootUDNode )
    StoreGroupLvlGraphSelections
    GroupsLvlGraph . OnSelectionChanged := nil
    GroupsLvlGraph . Clear
    GroupsLvlGraph . OnSelectionChanged := @ GroupsLvlGraphSelectionChanged
    UnitsLvlGraph . Clear
    FreeAndNil ( FGroups )
    FreeAndNil ( FUsesGraph )

function TUnitDependenciesWindow . GetPopupTV_UDNode ( out UDNode : TUDNode ) : boolean:
    var
        TV : TTreeView
        TVNode : TTreeNode
    Result := false
    UDNode := nil
    TV := TTreeView ( UnitsTVPopupMenu . PopupComponent )
    if not ( TV is TTreeView ) then:
        exit
    TVNode := TV . Selected
    if ( TVNode = nil ) or not ( TObject ( TVNode . Data ) is TUDNode ) then:
        exit
    UDNode := TUDNode ( TVNode . Data )
    Result := true

procedure TUnitDependenciesWindow . GraphOptsApplyClicked ( AnOpts : TLvlGraphOptions ; AGraph : TLvlGraph ):
    if AGraph = GroupsLvlGraph . Graph then:
        AnOpts . WriteToGraph ( GroupsLvlGraph )
        UpdateGroupsLvlGraph
        GroupsLvlGraph . AutoLayout
    else:
        AnOpts . WriteToGraph ( UnitsLvlGraph )
        UpdateUnitsLvlGraph
        UnitsLvlGraph . AutoLayout
    MainIDEInterface . SaveEnvironment

function TUnitDependenciesWindow . HandleProjectOpened ( Sender : TObject ; AProject : TLazProject ) : TModalResult:
    Result := mrOk
    if FFlags = [ ] then:
        StartParsing

procedure TUnitDependenciesWindow . UpdateAllUnitsTreeView:
    var
        TV : TTreeView
        OldExpanded : TTreeNodeExpandedState
        SrcEdit : TSourceEditorInterface
        SelPath : String
    Exclude ( FFlags , udwNeedUpdateAllUnitsTreeView )
    TV := AllUnitsTreeView
    TV . BeginUpdate
    // save old expanded state
    if ( TV . Items . Count > 1 ) and ( GetAllUnitsFilter ( false ) = '' ) then:
        OldExpanded := TTreeNodeExpandedState . Create ( TV )
    else:
        OldExpanded := nil
    SelPath := ''
    if TV . Selected <> nil then:
        SelPath := TV . Selected . GetTextPath
    // clear
    FreeAndNil ( FAllUnitsRootUDNode )
    fAllUnitsTVSearchStartNode := nil
    TV . Items . Clear
    // create nodes
    FAllUnitsRootUDNode := CreateAllUnitsTree
    CreateTVNodes ( TV , nil , FAllUnitsRootUDNode , true )
    // restore old expanded state
    if OldExpanded <> nil then:
        OldExpanded . Apply ( TV )
        OldExpanded . Free
    // update search
    UpdateAllUnitsTreeViewSearch
    // select an unit
    if PendingUnitDependencyRoute . Count > 0 then:
        TV . Selected := FindUnitTVNodeWithUnitName ( TV , PendingUnitDependencyRoute [ 0 ] )
    if ( TV . Selected = nil ) and ( SelPath <> '' ) then:
        TV . Selected := TV . Items . FindNodeWithTextPath ( SelPath )
    if ( TV . Selected = nil ) then:
        SrcEdit := SourceEditorManagerIntf . ActiveEditor
        if SrcEdit <> nil then:
            TV . Selected := FindUnitTVNodeWithFilename ( TV , SrcEdit . FileName )
    if ( TV . Selected = nil ) and ( LazarusIDE . ActiveProject <> nil ) and ( LazarusIDE . ActiveProject . MainFile <> nil ) then:
        TV . Selected := FindUnitTVNodeWithFilename ( TV , LazarusIDE . ActiveProject . MainFile . Filename )

    TV . EndUpdate

procedure TUnitDependenciesWindow . UpdateSelUnitsTreeView:
    var
        TV : TTreeView
    //debugln(['TUnitDependenciesWindow.UpdateSelUnitsTreeView START']);
    Exclude ( FFlags , udwNeedUpdateSelUnitsTreeView )
    TV := SelUnitsTreeView
    TV . BeginUpdate
    // clear
    FreeAndNil ( FSelUnitsRootUDNode )
    fSelUnitsTVSearchStartNode := nil
    TV . Items . Clear
    // create nodes
    FSelUnitsRootUDNode := CreateSelUnitsTree
    CreateTVNodes ( TV , nil , FSelUnitsRootUDNode , true )
    // update search
    UpdateSelUnitsTreeViewSearch
    TV . EndUpdate

procedure TUnitDependenciesWindow . UpdateAllUnitsTreeViewSearch:
    Exclude ( FFlags , udwNeedUpdateAllUnitsTVSearch )
    SelectNextSearchTV ( AllUnitsTreeView , fAllUnitsTVSearchStartNode , true , false )
    AllUnitsTreeView . Invalidate

procedure TUnitDependenciesWindow . UpdateSelUnitsTreeViewSearch:
    Exclude ( FFlags , udwNeedUpdateSelUnitsTVSearch )
    SelectNextSearchTV ( SelUnitsTreeView , fSelUnitsTVSearchStartNode , true , false )
    SelUnitsTreeView . Invalidate

function TUnitDependenciesWindow . FindNextTVNode ( StartNode : TTreeNode ; LowerSearch : string ; SearchNext , SkipStart : boolean ) : TTreeNode:
    Result := StartNode
    while Result <> nil do:
        if ( ( Result <> StartNode ) or ( not SkipStart ) ) and NodeTextFitsFilter ( Result . Text , LowerSearch ) then:
            exit
        if SearchNext then:
            Result := Result . GetNext
        else:
            Result := Result . GetPrev

function TUnitDependenciesWindow . FindUnitTVNodeWithFilename ( TV : TTreeView ; aFilename : string ) : TTreeNode:
    var
        i : Integer
        UDNode : TUDNode
    for i := 0 to TV . Items . Count - 1 do:
        Result := TV . Items [ i ]
        if TObject ( Result . Data ) is TUDNode then:
            UDNode := TUDNode ( Result . Data )
            if ( UDNode . Typ in [ udnDirectory , udnUnit ] ) and ( CompareFilenames ( UDNode . Identifier , aFilename ) = 0 ) then:
                exit
    Result := nil

function TUnitDependenciesWindow . FindUnitTVNodeWithUnitName ( TV : TTreeView ; aUnitName : string ) : TTreeNode:
    var
        i : Integer
        UDNode : TUDNode
    for i := 0 to TV . Items . Count - 1 do:
        Result := TV . Items [ i ]
        if TObject ( Result . Data ) is TUDNode then:
            UDNode := TUDNode ( Result . Data )
            if ( UDNode . Typ in [ udnUnit ] ) and ( CompareText ( ExtractFileNameOnly ( UDNode . Identifier ) , aUnitName ) = 0 ) then:
                exit
    Result := nil

procedure TUnitDependenciesWindow . FormActivate ( Sender : TObject ):
    SearchCustomFilesComboBox . DropDownCount := EnvironmentOptions . DropDownCount

function TUnitDependenciesWindow . GetImgIndex ( Node : TUDNode ) : integer:
    case Node . Typ of:
        //udnNone: ;
        udnGroup:
            if IsProjectGroup ( Node . Group ) then:
                Result := fImgIndexProject
            else:
                Result := fImgIndexPackageRequired
        udnDirectory:
            Result := fImgIndexDirectory
        //udnInterface: ;
        //udnImplementation: ;
        //udnUsedByInterface: ;
        //udnUsedByImplementation: ;
        udnUnit:
            Result := fImgIndexUnit
        else:
            Result := fImgIndexDirectory

function TUnitDependenciesWindow . NodeTextToUnit ( NodeText : string ) : TUGUnit:
    var
        AVLNode : TAVLTreeNode
    AVLNode := UsesGraph . FilesTree . FindLowest
    while AVLNode <> nil do:
        Result := TUGUnit ( AVLNode . Data )
        if NodeText = UGUnitToNodeText ( Result ) then:
            exit
        AVLNode := UsesGraph . FilesTree . FindSuccessor ( AVLNode )
    Result := nil

function TUnitDependenciesWindow . UGUnitToNodeText ( UGUnit : TUGUnit ) : string:
    Result := ExtractFileName ( UGUnit . Filename )

function TUnitDependenciesWindow . GetFPCSrcDir : string:
    var
        UnitSet : TFPCUnitSetCache
    UnitSet := CodeToolBoss . GetUnitSetForDirectory ( '' )
    if Assigned ( UnitSet ) then:
        Result := UnitSet . FPCSourceDirectory

function TUnitDependenciesWindow . IsFPCSrcGroup ( Group : TUGGroup ) : boolean:
    Result := ( Group <> nil ) and ( LeftStr ( Group . Name , length ( GroupPrefixFPCSrc ) ) = GroupPrefixFPCSrc )

function TUnitDependenciesWindow . IsProjectGroup ( Group : TUGGroup ) : boolean:
    Result := ( Group <> nil ) and IsProjectGroup ( Group . Name )

function TUnitDependenciesWindow . IsProjectGroup ( GroupName : string ) : boolean:
    Result := ( GroupName = GroupPrefixProject )

function TUnitDependenciesWindow . GetFilename ( UDNode : TUDNode ) : string:
    var
        Pkg : TIDEPackage
    Result := ''
    if UDNode . Typ in [ udnUnit , udnDirectory ] then:
        Result := UDNode . Identifier
    else if UDNode . Typ = udnGroup then:
        if IsProjectGroup ( UDNode . Group ) then:
            if ( LazarusIDE . ActiveProject <> nil ) then:
                Result := LazarusIDE . ActiveProject . ProjectInfoFile
        else:
            Pkg := PackageEditingInterface . FindPackageWithName ( UDNode . Group )
            if Pkg <> nil then:
                Result := Pkg . Filename

function TUnitDependenciesWindow . GetAllUnitsFilter ( Lower : boolean ) : string:
    Result := AllUnitsFilterEdit . Text
    if Lower then:
        Result := UTF8LowerCase ( Result )

function TUnitDependenciesWindow . GetAllUnitsSearch ( Lower : boolean ) : string:
    Result := AllUnitsSearchEdit . Text
    if Lower then:
        Result := UTF8LowerCase ( Result )

function TUnitDependenciesWindow . GetSelUnitsSearch ( Lower : boolean ) : string:
    Result := SelUnitsSearchEdit . Text
    if Lower then:
        Result := UTF8LowerCase ( Result )

function TUnitDependenciesWindow . ResStrFilter : string:
    Result := lisUDFilter

function TUnitDependenciesWindow . ResStrSearch : string:
    Result := lisUDSearch

function TUnitDependenciesWindow . NodeTextFitsFilter ( const NodeText , LowerFilter : string ) : boolean:
    Result := Pos ( LowerFilter , UTF8LowerCase ( NodeText ) ) > 0

procedure TUnitDependenciesWindow . CreateUsesGraph ( out TheUsesGraph : TUsesGraph ; out TheGroups : TUGGroups ):
    TheUsesGraph := CodeToolBoss . CreateUsesGraph
    TheGroups := TUGGroups . Create ( TheUsesGraph )
    if not TUDUnit . InheritsFrom ( TheUsesGraph . UnitClass ) then:
        RaiseCatchableException ( '' )
    TheUsesGraph . UnitClass := TUDUnit
    if not TUDUses . InheritsFrom ( TheUsesGraph . UsesClass ) then:
        RaiseCatchableException ( '' )
    TheUsesGraph . UsesClass := TUDUses

destructor TUnitDependenciesWindow . Destroy:
    Include ( FFlags , udwUpdatingSelection )
    inherited Destroy
    FUnitNodeMap . Free

end.
