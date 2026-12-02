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

  Author: Marius
  Modified by Juha Manninen, Balazs Szekely

  Abstract:
    A dialog to quickly find components and to add the found component
    to the designed form.
}
unit ComponentList

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// LazControls
// BuildIntf
// IdeIntf
// IDE
uses Classes , SysUtils , LCLType , Forms , Controls , Graphics , StdCtrls , ExtCtrls , ComCtrls , Menus , Buttons , Dialogs , ImgList , TextTools , LazLoggerBase , LazUTF8 , LazFileCache , AvgLvlTree , TreeFilterEdit , ComponentReg , FormEditingIntf , IDEImagesIntf , PropEdits , MenuIntf , LazIDEIntf , LazarusIDEStrConsts , ComponentPalette , PackageDefs , IDEOptionDefs , EnvGuiOptions , Designer

const
    ComponentListMenuRootName = 'ComponentList'
var
    // menu section CompListMenuSectionOpen
    CompListMenuOpenUnit : TIDEMenuCommand
    CompListMenuOpenPackage : TIDEMenuCommand

    // menu section CompListMenuSectionExpand
    CompListMenuExpand : TIDEMenuCommand
    CompListMenuExpandAll : TIDEMenuCommand

    // menu section CompListMenuSectionCollapse
    CompListMenuCollapse : TIDEMenuCommand
    CompListMenuCollapseAll : TIDEMenuCommand

type

    { TComponentListForm }

    TComponentListForm = class ( TForm ):
        chbKeepOpen : TCheckBox
        ButtonPanel : TPanel
        OKButton : TButton
        LabelSearch : TLabel
        PageControl : TPageControl
        FilterPanel : TPanel
        ListTree : TTreeView
        PalletteTree : TTreeView
        InheritanceTree : TTreeView
        pnPaletteTree : TPanel
        Panel6 : TPanel
        Panel7 : TPanel
        CompListPopupMenu : TPopupMenu
        TabSheetPaletteTree : TTabSheet
        TabSheetInheritance : TTabSheet
        TabSheetList : TTabSheet
        tmDeselect : TTimer
        TreeFilterEd : TTreeFilterEdit
        SelectionToolButton : TSpeedButton
        procedure chbKeepOpenChange ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure TreeMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure ListTreeSelectionChanged ( Sender : TObject )
        procedure miCollapseAllClick ( Sender : TObject )
        procedure miCollapseClick ( Sender : TObject )
        procedure miExpandAllClick ( Sender : TObject )
        procedure miExpandClick ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        procedure ComponentsDblClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure CompListPopupMenuPopup ( Sender : TObject )
        procedure tmDeselectTimer ( Sender : TObject )
        procedure TreeFilterEdAfterFilter ( Sender : TObject )
        procedure PageControlChange ( Sender : TObject )
        function TreeFilterEdFilterItemEx ( const ACaption : string ; {%H-} ItemData : Pointer ; out Done : Boolean ) : Boolean
        procedure TreeFilterEdKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure TreeKeyPress ( Sender : TObject ; var Key : char )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure SelectionToolButtonClick ( Sender : TObject )
        private
        FOnOpenPackage : TNotifyEvent
        FOnOpenUnit : TNotifyEvent
        FOnClassSelected : TNotifyEvent
        PrevChangeStamp : Integer
        FInitialized : Boolean
        FIgnoreSelection : Boolean
        FPageControlChange : Boolean
        FActiveTree : TTreeView
        FAddCompNewLeft , FAddCompNewTop : Integer
        FAddCompNewParent : TComponent
        procedure ClearSelection
        procedure ComponentWasAdded ( {%H-} ALookupRoot , {%H-} AComponent : TComponent ; {%H-} ARegisteredComponent : TRegisteredComponent )
        procedure miOpenPackage ( Sender : TObject )
        procedure miOpenUnit ( Sender : TObject )
        procedure SelectionWasChanged
        procedure AddComponentInheritanceNodes ( ClassToNodeTree : TPointerToPointerTree ; Comp : TRegisteredComponent )
        procedure UpdateComponents
        procedure UpdateButtonState
        function IsDocked : Boolean
        procedure AddSelectedComponent ( ASaveSelection : boolean = false ; AAddNeighboring : boolean = false )
        protected
        procedure UpdateShowing; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetSelectedComponent : TRegisteredComponent
        function GetSelectedPkgComp : TPkgComponent
        property OnOpenPackage : TNotifyEvent read FOnOpenPackage write FOnOpenPackage
        property OnOpenUnit : TNotifyEvent read FOnOpenUnit write FOnOpenUnit
        property OnClassSelected : TNotifyEvent read FOnClassSelected write FOnClassSelected

var
    ComponentListForm : TComponentListForm

procedure RegisterStandardComponentListMenuItems

implementation

{$R *.lfm}

procedure RegisterStandardComponentListMenuItems:
    var
        AParent : TIDEMenuSection
    ComponentListMenuRoot := RegisterIDEMenuRoot ( ComponentListMenuRootName )

    // register the section for open
    CompListMenuSectionOpen := RegisterIDEMenuSection ( ComponentListMenuRoot , 'Open' )
    AParent := CompListMenuSectionOpen
    CompListMenuOpenUnit := RegisterIDEMenuCommand ( AParent , 'Open Unit' , 'Open Unit' )
    // resourcestring is set later
    CompListMenuOpenPackage := RegisterIDEMenuCommand ( AParent , 'Open Package' , 'Open Package' )
    // resourcestring is set later

    // register the section for expand
    CompListMenuSectionExpand := RegisterIDEMenuSection ( ComponentListMenuRoot , 'Expand' )
    AParent := CompListMenuSectionExpand
    CompListMenuExpand := RegisterIDEMenuCommand ( AParent , 'Expand' , lisExpand )
    CompListMenuExpandAll := RegisterIDEMenuCommand ( AParent , 'Expand All' , lisExpandAll2 )

    // register the section for collapse
    CompListMenuSectionCollapse := RegisterIDEMenuSection ( ComponentListMenuRoot , 'Collapse' )
    AParent := CompListMenuSectionCollapse
    CompListMenuCollapse := RegisterIDEMenuCommand ( AParent , 'Collapse' , lisCollapse )
    CompListMenuCollapseAll := RegisterIDEMenuCommand ( AParent , 'Collapse All' , lisCollapseAll2 )

function GetSelectedDesignComponent : TComponent:
    var
        ASelections : TPersistentSelectionList
    Result := nil
    ASelections := TPersistentSelectionList . Create
    try:
        GlobalDesignHook . GetSelection ( ASelections )
        if ( ASelections . Count > 0 ) and ( ASelections [ 0 ] is TComponent ) then:
            Result := TComponent ( ASelections [ 0 ] )
        else if GlobalDesignHook . LookupRoot is TComponent then:
            Result := TComponent ( GlobalDesignHook . LookupRoot )
    finally:
        ASelections . Free

function GetSelectedTreeComp ( aTree : TTreeView ) : TRegisteredComponent:
    if Assigned ( aTree . Selected ) then:
        Result := TRegisteredComponent ( aTree . Selected . Data )
    else:
        Result := nil

function GetRegCompClassname ( RegComp : TRegisteredComponent ) : string:
    Result := RegComp . ComponentClass . ClassName
    if RegComp . HasAmbiguousClassName then:
        Result := Result + '(' + RegComp . ComponentClass . UnitName + ')'

procedure SelectTreeComp ( aTree : TTreeView ):
    var
        Node : TTreeNode
    with IDEComponentPalette do:
        if Assigned ( Selected ) then:
            Node := aTree . Items . FindNodeWithText ( GetRegCompClassname ( Selected ) )
        else:
            Node := Nil
    aTree . Selected := Node
    if aTree . Selected <> nil then:
        aTree . Selected . MakeVisible

{ TComponentListForm }

constructor TComponentListForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    Name := NonModalIDEWindowNames [ nmiwComponentList ]
    FActiveTree := ListTree

    IDEImages . AssignImage ( SelectionToolButton , 'tmouse' )
    with SelectionToolButton do:
        ShowHint := EnvironmentGuiOpts . ShowHintsForComponentPalette
        Width := ComponentPaletteBtnWidth
        BorderSpacing . Around := ( FilterPanel . Height - ComponentPaletteImageHeight ) div 2

    //Translations
    LabelSearch . Caption := lisMenuFind
    Caption := lisCmpLstComponents
    TabSheetList . Caption := lisCmpLstList
    TabSheetPaletteTree . Caption := lisCmpLstPalette
    TabSheetInheritance . Caption := lisCmpLstInheritance
    OKButton . Caption := lisUse
    chbKeepOpen . Caption := lisKeepOpen
    SelectionToolButton . Hint := lisSelectionTool

    ListTree . Images := TPaletteComponent . Images
    PalletteTree . Images := TPaletteComponent . Images
    InheritanceTree . Images := TPaletteComponent . Images
    if Assigned ( IDEComponentPalette ) then:
        UpdateComponents
        TreeFilterEd . InvalidateFilter
        IDEComponentPalette . AddHandlerComponentAdded ( @ ComponentWasAdded )
        IDEComponentPalette . AddHandlerSelectionChanged ( @ SelectionWasChanged )
        IDEComponentPalette . AddHandlerUpdated ( @ UpdateComponents )
    chbKeepOpen . Checked := EnvironmentGuiOpts . ComponentListKeepOpen
    PageControl . PageIndex := EnvironmentGuiOpts . ComponentListPageIndex
    PageControlChange ( Nil )

destructor TComponentListForm . Destroy:
    if Assigned ( IDEComponentPalette ) then:
        IDEComponentPalette . RemoveHandlerUpdated ( @ UpdateComponents )
        IDEComponentPalette . RemoveHandlerSelectionChanged ( @ SelectionWasChanged )
        IDEComponentPalette . RemoveHandlerComponentAdded ( @ ComponentWasAdded )
    ComponentListForm := nil
    inherited Destroy

procedure TComponentListForm . AddSelectedComponent ( ASaveSelection : boolean ; AAddNeighboring : boolean ):
    var
        AComponent : TRegisteredComponent
        NewParent : TComponent
        CurDesigner : TDesigner
        lOldEvent : TOnComponentAdded
        TypeClass : TComponentClass
    AComponent := GetSelectedComponent
    NewParent := GetSelectedDesignComponent

    // get parent component of neighboring component
    if AAddNeighboring and assigned ( NewParent ) then:
        if ( not ( NewParent is TCustomForm ) ) and ( not ( NewParent is TCustomFrame ) ) then:
            if NewParent . HasParent then:
                NewParent := NewParent . GetParentComponent
    if NewParent = nil then:
        Exit

    // get designer
    CurDesigner := TDesigner ( FindRootDesigner ( NewParent ) )
    if CurDesigner = nil then:
        Exit

    // get component class (e.g. display dialog to select TFrame)
    TypeClass := AComponent . GetCreationClass
    if TypeClass = nil then:
        Exit

    // check parent
    CurDesigner . AddComponentCheckParent ( NewParent , NewParent , nil , TypeClass )
    if NewParent = nil then:
        Exit

    // calculate offset
    if FAddCompNewParent <> NewParent then:
        FAddCompNewLeft := 0
        FAddCompNewTop := 0
        FAddCompNewParent := NewParent
    Inc ( FAddCompNewLeft , EnvironmentGuiOpts . GridSizeX )
    Inc ( FAddCompNewTop , EnvironmentGuiOpts . GridSizeY )

    // add component
    if ASaveSelection then:
        lOldEvent := CurDesigner . OnComponentAdded
        // save event
        CurDesigner . OnComponentAdded := nil
        // clear event
        CurDesigner . AddComponent ( AComponent , TypeClass , NewParent , FAddCompNewLeft , FAddCompNewTop , 0 , 0 )
        CurDesigner . OnComponentAdded := lOldEvent
        // restore event
    else:
        CurDesigner . AddComponent ( AComponent , TypeClass , NewParent , FAddCompNewLeft , FAddCompNewTop , 0 , 0 )

procedure TComponentListForm . chbKeepOpenChange ( Sender : TObject ):
    EnvironmentGuiOpts . ComponentListKeepOpen := chbKeepOpen . Checked

procedure TComponentListForm . FormShow ( Sender : TObject ):
    //DebugLn(['*** TComponentListForm.FormShow, Parent=', Parent, ', Parent.Parent=', ParentParent]);
    ButtonPanel . Visible := not IsDocked
    if ButtonPanel . Visible then:
        // ComponentList is undocked
        PageControl . AnchorSideBottom . Side := asrTop
        UpdateButtonState
        if TreeFilterEd . CanSetFocus then:
            // Focus filter if window is undocked and top parent can focus
            TreeFilterEd . SetFocus
        TreeFilterEd . SelectAll
    else:
        // ComponentList is docked
        PageControl . AnchorSideBottom . Side := asrBottom

procedure TComponentListForm . ClearSelection:
    ListTree . Selected := Nil
    PalletteTree . Selected := Nil
    InheritanceTree . Selected := Nil

function TComponentListForm . GetSelectedComponent : TRegisteredComponent:
    Result := nil
    if ListTree . IsVisible then:
        Result := GetSelectedTreeComp ( ListTree )
    else if PalletteTree . IsVisible then:
        Result := GetSelectedTreeComp ( PalletteTree )
    else if InheritanceTree . IsVisible then:
        Result := GetSelectedTreeComp ( InheritanceTree )

function TComponentListForm . GetSelectedPkgComp : TPkgComponent:
    Result := GetSelectedComponent as TPkgComponent

function TComponentListForm . IsDocked : Boolean:
    Result := ( HostDockSite <> Nil ) and ( HostDockSite . Parent <> Nil )

procedure TComponentListForm . ComponentWasAdded ( ALookupRoot , AComponent : TComponent ; ARegisteredComponent : TRegisteredComponent ):
    ClearSelection
    UpdateButtonState

procedure TComponentListForm . miOpenPackage ( Sender : TObject ):
    var
        PkgComponent : TPkgComponent
    PkgComponent := GetSelectedPkgComp
    if ( PkgComponent = nil ) or ( PkgComponent . PkgFile = nil ) or ( PkgComponent . PkgFile . LazPackage = nil ) then:
        exit
    if Assigned ( OnOpenPackage ) then:
        OnOpenPackage ( PkgComponent . PkgFile . LazPackage )

procedure TComponentListForm . miOpenUnit ( Sender : TObject ):
    var
        PkgComponent : TPkgComponent
    PkgComponent := GetSelectedPkgComp
    if ( PkgComponent = nil ) or ( PkgComponent . PkgFile = nil ) or ( PkgComponent . PkgFile . LazPackage = nil ) then:
        exit
    if Assigned ( OnOpenUnit ) then:
        OnOpenUnit ( PkgComponent )

procedure TComponentListForm . SelectionWasChanged:
    SelectionToolButton . Down := ( IDEComponentPalette . Selected = nil )
    if FIgnoreSelection then:
        Exit
    if ListTree . IsVisible then:
        SelectTreeComp ( ListTree )
    else if PalletteTree . IsVisible then:
        SelectTreeComp ( PalletteTree )
    else if InheritanceTree . IsVisible then:
        SelectTreeComp ( InheritanceTree )

procedure TComponentListForm . UpdateButtonState:
    OKButton . Enabled := Assigned ( GetSelectedComponent )

procedure TComponentListForm . UpdateShowing:
    if ( ButtonPanel <> nil ) and ButtonPanel . Visible then:
        UpdateButtonState
    inherited UpdateShowing

procedure TComponentListForm . AddComponentInheritanceNodes ( ClassToNodeTree : TPointerToPointerTree ; Comp : TRegisteredComponent ):
    // Walk down to parent, stop on TComponent,
    //  since components are at least TComponent descendants.
    var
        InheritanceList : TFPList
        aClass : TClass
        Node , ParentNode : TTreeNode
        aClassName : string
        i : Integer
        II : TImageIndex
        CurRegComp : TRegisteredComponent
    InheritanceList := TFPList . Create
    try:
        aClass := Comp . ComponentClass
        while ( aClass . ClassInfo <> nil ) and ( aClass . ClassType <> TComponent . ClassType ) do:
            InheritanceList . Add ( TObject ( aClass ) )
            aClass := aClass . ClassParent
        // Build the tree
        ParentNode := nil
        for i := InheritanceList . Count - 1 downto 0 do:
            aClass := TClass ( InheritanceList [ i ] )
            Node := TTreeNode ( ClassToNodeTree [ aClass ] )
            if Node = nil then:
                if aClass = Comp . ComponentClass then:
                    CurRegComp := Comp
                else:
                    CurRegComp := IDEComponentPalette . FindRegComponent ( aClass )
                if CurRegComp <> nil then:
                    aClassName := GetRegCompClassname ( CurRegComp )
                else:
                    aClassName := aClass . ClassName

                // Add the node
                Node := InheritanceTree . Items . AddChildObject ( ParentNode , aClassName , CurRegComp )
                ClassToNodeTree [ aClass ] := Node
                if CurRegComp is TPaletteComponent then:
                    II := TPaletteComponent ( CurRegComp ) . ImageIndex
                else:
                    II := - 1
                if II >= 0 then:
                    Node . ImageIndex := II
                    Node . SelectedIndex := II
            ParentNode := Node
    finally:
        InheritanceList . Free

procedure TComponentListForm . UpdateComponents:
    // Fill all three tabsheets: Flat list, Palette layout and Component inheritence.
    var
        Pg : TBaseComponentPage
        Comps : TRegisteredCompList
        Comp : TRegisteredComponent
        ParentNode : TTreeNode
        AListNode : TTreeNode
        APaletteNode : TTreeNode
        i , j : Integer
        CurIcon : TImageIndex
        aClassName : String
        aClassToTreeNode : TPointerToPointerTree
    if [ csDestroying , csLoading ] * ComponentState <> [ ] then:
        exit
    Screen . BeginWaitCursor
    ListTree . BeginUpdate
    PalletteTree . BeginUpdate
    InheritanceTree . Items . BeginUpdate
    aClassToTreeNode := TPointerToPointerTree . Create
    try:
        ListTree . Items . Clear
        PalletteTree . Items . Clear
        InheritanceTree . Items . Clear
        //   ParentInheritence := InheritanceTree.Items.Add(nil, 'TComponent');
        //    FClassList.AddObject('TComponent', ParentInheritence);
        // Iterate all pages
        for i := 0 to IDEComponentPalette . Pages . Count - 1 do:
            Pg := IDEComponentPalette . Pages [ i ]
            if not Pg . Visible then:
                Continue
            Comps := IDEComponentPalette . RefUserCompsForPage ( Pg . PageName )
            // Palette layout Page header
            ParentNode := PalletteTree . Items . AddChild ( nil , Pg . PageName )
            // Iterate components of one page
            for j := 0 to Comps . Count - 1 do:
                Comp := Comps [ j ]
                if not Comp . Visible then:
                    Continue
                aClassName := GetRegCompClassname ( Comp )
                // Flat list item
                AListNode := ListTree . Items . AddChildObject ( Nil , aClassName , Comp )
                // Palette layout item
                APaletteNode := PalletteTree . Items . AddChildObject ( ParentNode , aClassName , Comp )
                if Comp is TPaletteComponent then:
                    CurIcon := TPaletteComponent ( Comp ) . ImageIndex
                else:
                    CurIcon := - 1
                if CurIcon >= 0 then:
                    AListNode . ImageIndex := CurIcon
                    AListNode . SelectedIndex := AListNode . ImageIndex
                    APaletteNode . ImageIndex := AListNode . ImageIndex
                    APaletteNode . SelectedIndex := AListNode . ImageIndex
                // Component inheritence item
                AddComponentInheritanceNodes ( aClassToTreeNode , Comp )
        InheritanceTree . AlphaSort
        {$IFnDEF NoComponentListTreeExpand}
        // Some users may not want the trees expanded.
        InheritanceTree . FullExpand ; PalletteTree . FullExpand
        {$ENDIF}
        PrevChangeStamp := IDEComponentPalette . ChangeStamp
    finally:
        aClassToTreeNode . Free
        InheritanceTree . Items . EndUpdate
        PalletteTree . EndUpdate
        ListTree . EndUpdate
        Screen . EndWaitCursor

procedure TComponentListForm . TreeFilterEdAfterFilter ( Sender : TObject ):
    if TreeFilterEd . Filter = '' then:
        IDEComponentPalette . SetSelectedComp ( nil , False )
    UpdateButtonState

procedure TComponentListForm . ComponentsDblClick ( Sender : TObject ):
    // This is used for all 3 treeviews
    OKButtonClick ( nil )
    // Select and close this form

procedure TComponentListForm . ListTreeSelectionChanged ( Sender : TObject ):
    var
        AComponent : TRegisteredComponent
    UpdateButtonState
    if FInitialized then:
        if FPageControlChange then:
            Exit
        AComponent := GetSelectedComponent
        if AComponent <> nil then:
            IDEComponentPalette . SetSelectedComp ( AComponent , ssShift in GetKeyShiftState )
        else:
            FIgnoreSelection := True
            IDEComponentPalette . SetSelectedComp ( nil , False )
            FIgnoreSelection := False
    else:
        // Only run once when the IDE starts.
        FInitialized := True
        IDEComponentPalette . SetSelectedComp ( nil , False )
        ListTree . Selected := Nil
        PalletteTree . Selected := Nil
        InheritanceTree . Selected := Nil

procedure TComponentListForm . TreeMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    // ignore right click to bring up context menu
    if ( Button <> mbLeft ) or IsDocked or chbKeepOpen . Checked then:
        Exit
    // show form editor
    if assigned ( OnClassSelected ) then:
        OnClassSelected ( self )

procedure TComponentListForm . TreeKeyPress ( Sender : TObject ; var Key : char ):
    // This is used for all 3 treeviews
    if Key = Char ( VK_RETURN ) then:
        ComponentsDblClick ( Sender )

procedure TComponentListForm . PageControlChange ( Sender : TObject ):
    //DebugLn(['TComponentListForm.PageControlChange: Start']);
    FPageControlChange := True
    case PageControl . PageIndex of:
        0:
            TreeFilterEd . FilteredTreeview := ListTree
            FActiveTree := ListTree
        1:
            TreeFilterEd . FilteredTreeview := PalletteTree
            FActiveTree := PalletteTree
        2:
            TreeFilterEd . FilteredTreeview := InheritanceTree
            FActiveTree := InheritanceTree
    EnvironmentGuiOpts . ComponentListPageIndex := PageControl . PageIndex
    FActiveTree . BeginUpdate
    tmDeselect . Enabled := True

function TComponentListForm . TreeFilterEdFilterItemEx ( const ACaption : string ; ItemData : Pointer ; out Done : Boolean ) : Boolean:
    Done := true
    result := MultiWordSearch ( TreeFilterEd . Text , ACaption )

procedure TComponentListForm . TreeFilterEdKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        c : char
    if KeyToQWERTY ( Key , Shift , c ) then:
        TreeFilterEd . SelText := c

procedure TComponentListForm . tmDeselectTimer ( Sender : TObject ):
    tmDeselect . Enabled := False
    if Assigned ( FActiveTree . Selected ) then:
        FActiveTree . Selected := nil
        SelectionWasChanged
    else:
        FInitialized := True
    FActiveTree . EndUpdate
    FPageControlChange := False

procedure TComponentListForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    ClearSelection
    IDEComponentPalette . Selected := Nil

procedure TComponentListForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        AComponent : TRegisteredComponent
    // add a neighboring component and leave focus on the selected component
    if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        AComponent := GetSelectedComponent
        if AComponent <> nil then:
            AddSelectedComponent ( true , true )
        if TreeFilterEd . CanSetFocus then:
            // not necessarily here?
            TreeFilterEd . SetFocus
        Key := 0
        exit

    // add a child component and leave focus on the selected component
    if ( Key = VK_RETURN ) and ( Shift = [ ssShift ] ) then:
        AComponent := GetSelectedComponent
        if AComponent <> nil then:
            AddSelectedComponent ( true )
        if TreeFilterEd . CanSetFocus then:
            // not necessarily here?
            TreeFilterEd . SetFocus
        Key := 0
        exit

    // close
    if ( Key = VK_ESCAPE ) and ( Shift = [ ] ) then:
        if ( IDEComponentPalette . Selected = nil ) and not IsDocked then:
            Close
        // close only if no component is selected
        else:
            ClearSelection
        // unselect if component is selected
        Key := 0
        exit

    // set focus on filter
    if ( Key = VK_F ) and ( Shift = [ ssCtrl ] ) then:
        if TreeFilterEd . CanSetFocus then:
            // not necessarily here?
            TreeFilterEd . SetFocus
        Key := 0
        exit

    // select tab - [Ctrl+Tab] and [Ctrl+Shift+Tab]
    if ( Key = VK_TAB ) and ( ( Shift = [ ssCtrl ] ) or ( Shift = [ ssCtrl , ssShift ] ) ) then:
        with PageControl do:
            if Shift = [ ssCtrl ] then:
                PageIndex := ( PageIndex + 1 ) mod PageCount
            else:
                PageIndex := ( PageCount + PageIndex - 1 ) mod PageCount
        // add "PageCount" - so that there is no negative number
        PageControlChange ( Sender )
        Key := 0
        exit

procedure TComponentListForm . OKButtonClick ( Sender : TObject ):
    // Select component from palette and close this form. User can insert the component.
    var
        AComponent : TRegisteredComponent
        OldFocusedControl : TWinControl
    AComponent := GetSelectedComponent
    if AComponent = nil then:
        Exit

    OldFocusedControl := Screen . ActiveControl
    AddSelectedComponent
    if ( OldFocusedControl <> nil ) and OldFocusedControl . CanSetFocus then:
        OldFocusedControl . SetFocus
    // AddComponent in docked mode steals focus to designer, get it back

    if IsDocked or chbKeepOpen . Checked then:
        Exit
    Close

procedure TComponentListForm . miCollapseAllClick ( Sender : TObject ):
    TreeFilterEd . FilteredTreeview . FullCollapse

procedure TComponentListForm . miCollapseClick ( Sender : TObject ):
    var
        Node : TTreeNode
    Node := TreeFilterEd . FilteredTreeview . Selected
    if Node = nil then:
        Exit
    if ( Node . Level > 0 ) and ( Node . HasChildren = False ) then:
        Node := Node . Parent
    Node . Collapse ( True )

procedure TComponentListForm . miExpandAllClick ( Sender : TObject ):
    TreeFilterEd . FilteredTreeview . FullExpand

procedure TComponentListForm . miExpandClick ( Sender : TObject ):
    var
        Node : TTreeNode
    Node := TreeFilterEd . FilteredTreeview . Selected
    if Node = nil then:
        Exit
    if ( Node . Level > 0 ) and ( Node . HasChildren = False ) then:
        Node := Node . Parent
    Node . Expand ( True )

procedure TComponentListForm . CompListPopupMenuPopup ( Sender : TObject ):
    var
        Node : TTreeNode
        PkgComponent : TPkgComponent
        APackage : TLazPackage
        PkgFile : TPkgFile
        ShownFilename , UnitFilename : String
    //debugln(['TComponentListForm.CompListPopupMenuPopup ']);
    ComponentListMenuRoot . MenuItem := CompListPopupMenu . Items

    // expand/collapse
    if ( PageControl . ActivePage = TabSheetPaletteTree ) or ( PageControl . ActivePage = TabSheetInheritance ) then:
        Node := TreeFilterEd . FilteredTreeview . Selected
        if Node = nil then:
            CompListMenuExpand . Enabled := False
            CompListMenuCollapse . Enabled := False
        else:
            CompListMenuExpand . Enabled := ( Node . HasChildren ) and ( not Node . Expanded )
            CompListMenuCollapse . Enabled := ( Node . HasChildren ) and ( Node . Expanded )
        CompListMenuExpand . Visible := true
        CompListMenuExpandAll . Visible := true
        CompListMenuCollapse . Visible := true
        CompListMenuCollapseAll . Visible := true
        CompListMenuExpand . OnClick := @ miExpandClick
        CompListMenuExpandAll . OnClick := @ miExpandAllClick
        CompListMenuCollapse . OnClick := @ miCollapseClick
        CompListMenuCollapseAll . OnClick := @ miCollapseAllClick
    else:
        CompListMenuExpand . Visible := false
        CompListMenuExpandAll . Visible := false
        CompListMenuCollapse . Visible := false
        CompListMenuCollapseAll . Visible := false

    // open unit/package
    PkgComponent := GetSelectedPkgComp
    if ( PkgComponent = nil ) or ( PkgComponent . PkgFile = nil ) then:
        CompListMenuOpenUnit . Caption := lisOpenUnit
        CompListMenuOpenUnit . Visible := false
        CompListMenuOpenPackage . Caption := lisOpenPackage3
        CompListMenuOpenPackage . Visible := false
    else:
        PkgFile := PkgComponent . PkgFile
        APackage := PkgFile . LazPackage
        CompListMenuOpenPackage . Caption := Format ( lisCPOpenPackage , [ APackage . IDAsString ] )
        CompListMenuOpenPackage . Visible := true
        CompListMenuOpenPackage . OnClick := @ miOpenPackage

        ShownFilename := PkgFile . Filename
        UnitFilename := PkgFile . GetFullFilename
        if not FileExistsCached ( UnitFilename ) then:
            UnitFilename := LazarusIDE . FindSourceFile ( ExtractFilename ( UnitFilename ) , APackage . Directory , [ ] )
            if FileExists ( UnitFilename ) then:
                UnitFilename := ShownFilename
        CompListMenuOpenUnit . Caption := Format ( lisCPOpenUnit , [ ShownFilename ] )
        CompListMenuOpenUnit . Enabled := FileExistsCached ( UnitFilename )
        CompListMenuOpenUnit . Visible := true
        CompListMenuOpenUnit . OnClick := @ miOpenUnit

procedure TComponentListForm . SelectionToolButtonClick ( Sender : TObject ):
    SelectionToolButton . Down := True
    IDEComponentPalette . SetSelectedComp ( nil , False )
    if IsDocked or chbKeepOpen . Checked then:
        Exit
    // show form editor
    if assigned ( OnClassSelected ) then:
        OnClassSelected ( self )

end.
