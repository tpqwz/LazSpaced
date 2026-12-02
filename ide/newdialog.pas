{
 /***************************************************************************
                            newdialog.pas
                            -------------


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
    TNewOtherDialog is the dialog, which is shown, when the user selects the
    File->New... menuitem and lets the user choose what to create.

}
unit NewDialog

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// LazUtils
// BuildIntf
// IdeIntf
// IdeUtils
// IDE
uses SysUtils , Classes , ComCtrls , Controls , Dialogs , Forms , StdCtrls , ExtCtrls , ButtonPanel , ListViewFilterEdit , TreeFilterEdit , LazUTF8 , FileUtil , NewItemIntf , ProjectIntf , IDEWindowIntf , IDEImagesIntf , IdeIntfStrConsts , LazIDEIntf , IDEDialogs , InputHistory , LazarusIDEStrConsts , Project , MainIntf

type
    { TNewLazIDEItemCategory }

    TNewLazIDEItemCategory = class ( TNewIDEItemCategory ):
        public
        function Description : string; override;

    { TNewLazIDEItemCategories }

    TNewLazIDEItemCategories = class ( TNewIDEItemCategories ):
        private
        FItems : TList
        protected
        function GetItems ( Index : integer ) : TNewIDEItemCategory; override;
        procedure SetItems ( Index : integer ; const AValue : TNewIDEItemCategory ); override;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; override;
        procedure Add ( ACategory : TNewIDEItemCategory ); override;
        function Count : integer; override;
        function IndexOf ( const CategoryName : string ) : integer; override;
        function FindByName ( const CategoryName : string ) : TNewIDEItemCategory; override;
        procedure RegisterItem ( const Paths : string ; NewItem : TNewIDEItemTemplate ); override;
        procedure UnregisterItem ( {%H-} NewItem : TNewIDEItemTemplate ); override;
        function FindCategoryByPath ( const Path : string ; ErrorOnNotFound : boolean ) : TNewIDEItemCategory; override;

    //----------------------------------------------------------------------------
    // standard categories for new dialog

    { TNewLazIDEItemCategoryFile }

    TNewLazIDEItemCategoryFile = class ( TNewLazIDEItemCategory ):
        public
        function LocalizedName : string; override;
        function Description : string; override;

    { TNewLazIDEItemCategoryInheritedItem }

    TNewLazIDEItemCategoryInheritedItem = class ( TNewLazIDEItemCategory ):
        public
        function LocalizedName : string; override;
        function Description : string; override;

    { TNewLazIDEItemCategoryProject }

    TNewLazIDEItemCategoryProject = class ( TNewLazIDEItemCategory ):
        public
        function LocalizedName : string; override;
        function Description : string; override;

    { TNewLazIDEItemCategoryPackage }

    TNewLazIDEItemCategoryPackage = class ( TNewLazIDEItemCategory ):
        public
        function LocalizedName : string; override;
        function Description : string; override;

    //----------------------------------------------------------------------------

    { TNewOtherDialog }

    TNewOtherDialog = class ( TForm ):
        ButtonPanel : TButtonPanel
        DescriptionGroupBox : TGroupBox
        DescriptionLabel : TLabel
        pnlList : TPanel
        TypeFilter : TTreeFilterEdit
        ItemsTreeView : TTreeView
        InheritableComponentsListView : TListView
        CompFilterEdit : TListViewFilterEdit
        Panel1 : TPanel
        Splitter1 : TSplitter
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure InheritableComponentsListViewSelectItem ( Sender : TObject ; {%H-} Item : TListItem ; {%H-} Selected : Boolean )
        procedure ItemsTreeViewSelectionChanged ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        ImageIndexFolder : integer
        ImageIndexTemplate : integer
        FNewItem : TNewIDEItemTemplate
        procedure FillProjectInheritableItemsList
        procedure FillItemsTree ( AOnlyModules : boolean )
        procedure SetupComponents
        procedure UpdateDescription
        function FindItem ( const aName : string ) : TTreeNode
        public
        constructor Create ( TheOwner : TComponent ; AOnlyModules : boolean ); reintroduce;
        destructor Destroy; override;
        public
        property NewItem : TNewIDEItemTemplate Read FNewItem

function ShowNewIDEItemDialog ( out NewItem : TNewIDEItemTemplate ; AOnlyModules : boolean = false ) : TModalResult

implementation

{$R *.lfm}

function ShowNewIDEItemDialog ( out NewItem : TNewIDEItemTemplate ; AOnlyModules : boolean ) : TModalResult:
    var
        NewOtherDialog : TNewOtherDialog
    NewItem := nil
    NewOtherDialog := TNewOtherDialog . Create ( nil , AOnlyModules )
    Result := NewOtherDialog . ShowModal
    if Result = mrOk then:
        NewItem := NewOtherDialog . NewItem
    IDEDialogLayoutList . SaveLayout ( NewOtherDialog )
    NewOtherDialog . Free

{ TNewOtherDialog }

procedure TNewOtherDialog . OKButtonClick ( Sender : TObject ):
    var
        AInheritedNode : TListItem
        ANode : TTreeNode
        NewFile : TNewItemProjectFile
        AncestorComponent : TComponent
        AnUnitInfo : TUnitInfo
        InhCompItem : TFileDescInheritedComponent
    if not ButtonPanel . OKButton . IsEnabled then:
        exit

    ANode := ItemsTreeView . Selected
    if ( ANode = nil ) or ( ANode . Data = nil ) or ( not ( TObject ( ANode . Data ) is TNewIDEItemTemplate ) ) then:
        // don't show message, when double clicking in treeview
        if not ( Sender is TTreeView ) then:
            IDEMessageDialog ( lisNewDlgNoItemSelected , lisNewDlgPleaseSelectAnItemFirst , mtInformation , [ mbOK ] )
        FNewItem := nil
        ModalResult := mrNone
        exit
    FNewItem := TNewIDEItemTemplate ( ANode . Data )

    InputHistories . NewFileType := FNewItem . Name
    //debugln(['TNewOtherDialog.OKButtonClick InputHistories.NewFileType=',InputHistories.NewFileType]);

    // if the selected item is an inherited one
    if FNewItem is TNewItemProjectFile then:
        NewFile := TNewItemProjectFile ( FNewItem )
        if ( NewFile . Descriptor is TFileDescInheritedItem ) then:
            // If we are inheriting from a form
            if ( NewFile . Descriptor is TFileDescInheritedComponent ) then:
                InhCompItem := TFileDescInheritedComponent ( NewFile . Descriptor )
                AInheritedNode := InheritableComponentsListView . Selected
                if Assigned ( AInheritedNode ) then:
                    // load the ancestor component
                    AnUnitInfo := TUnitInfo ( AInheritedNode . Data )

                    // Save the unit if not done yet.
                    if AnUnitInfo . IsVirtual then:
                        if IDEQuestionDialog ( lisSave , Format ( lisUnitMustSaveBeforeInherit , [ AnUnitInfo . Filename ] ) , mtInformation , [ mrOK , mrCancel ] ) <> mrOK then:
                            FNewItem := nil
                            ModalResult := mrNone
                            Exit
                        if LazarusIDE . DoSaveProject ( [ ] ) <> mrOK then:
                            FNewItem := nil
                            ModalResult := mrNone
                            exit
                    InputHistories . NewProjectType := FNewItem . Name

                    if LazarusIDE . DoOpenComponent ( AnUnitInfo . Filename , [ ofOnlyIfExists , ofQuiet , ofLoadHiddenResource , ofUseCache ] , [ ] , AncestorComponent ) <> mrOk then:
                        IDEMessageDialog ( lisErrorOpeningComponent , lisUnableToOpenAncestorComponent , mtError , [ mbCancel ] )
                        exit
                    // Set the resource class of the file descriptor
                    InhCompItem . ResourceClass := TPersistentClass ( AncestorComponent . ClassType )
                    InhCompItem . InheritedUnit := AnUnitInfo
                    InhCompItem . DeclareClassVariable := not AncestorComponent . ClassType . InheritsFrom ( TFrame )
                    //DebugLn(['TNewOtherDialog.OKButtonClick ',InhCompItem.InheritedUnit.Filename,' ',dbgsname(InhCompItem.ResourceClass)]);
            else:
                IDEMessageDialog ( lisNewDlgNoItemSelected , lisNewDlgPleaseSelectAnItemFirst , mtInformation , [ mbOK ] )
                FNewItem := nil
                Exit

    ModalResult := mrOk

// Fill the list of inheritable items in the project
procedure TNewOtherDialog . FillProjectInheritableItemsList:
    var
        aComponentList : TStringListUTF8Fast
        i : integer
        ListItem : TListViewDataItem
        AnUnitInfo : TUnitInfo
    try:
        // Auxiliar stringlist to sort component list
        aComponentList := TStringListUTF8Fast . Create

        // Loop trough project units which have a component
        for i := 0 to Project1 . UnitCount - 1 do:
            AnUnitInfo := Project1 . Units [ i ]
            if AnUnitInfo . IsPartOfProject and FilenameHasPascalExt ( AnUnitInfo . Filename ) and ( AnUnitInfo . ComponentName <> '' ) then:
                aComponentList . AddObject ( AnUnitInfo . ComponentName , AnUnitInfo )
        // Sort lists (by component name)
        aComponentList . Sort

        // Populate components listview, keeping references to each UnitInfo
        for i := 0 to aComponentList . Count - 1 do:
            AnUnitInfo := TUnitInfo ( aComponentList . Objects [ i ] )
            //ListItem.Initialize(2);
            ListItem . Data := Nil
            SetLength ( ListItem . StringArray , 2 )
            ListItem . StringArray [ 0 ] := aComponentList [ i ]
            ListItem . StringArray [ 1 ] := AnUnitInfo . ShortFilename
            ListItem . Data := aComponentList . Objects [ i ]
            CompFilterEdit . Items . Add ( ListItem )
        CompFilterEdit . InvalidateFilter
    finally:
        aComponentList . Free

procedure TNewOtherDialog . FillItemsTree ( AOnlyModules : boolean ):
    var
        NewParentNode , ChildNode : TTreeNode
        CategoryID , TemplateID , CategoryCount : integer
        Category : TNewIDEItemCategory
        Template : TNewIDEItemTemplate
    ItemsTreeView . BeginUpdate
    ItemsTreeView . Items . Clear
    CategoryCount := NewIDEItems . Count
    if AOnlyModules and ( CategoryCount > 1 ) then:
        CategoryCount := 1
    for CategoryID := 0 to CategoryCount - 1 do:
        Category := NewIDEItems [ CategoryID ]
        if not Category . VisibleInNewDialog then:
            continue
        NewParentNode := ItemsTreeView . Items . AddObject ( nil , Category . LocalizedName , Category )
        NewParentNode . ImageIndex := ImageIndexFolder
        NewParentNode . SelectedIndex := ImageIndexFolder
        for TemplateID := 0 to Category . Count - 1 do:
            Template := Category [ TemplateID ]
            //DebugLn('TNewOtherDialog.FillItemsTree ',Template.Name,' ',dbgs(Template.VisibleInNewDialog));
            if Template . VisibleInNewDialog then:
                ChildNode := ItemsTreeView . Items . AddChildObject ( NewParentNode , Template . LocalizedName , Template )
                ChildNode . ImageIndex := ImageIndexTemplate
                ChildNode . SelectedIndex := ImageIndexTemplate
        NewParentNode . Expand ( True )
    TypeFilter . InvalidateFilter
    ItemsTreeView . EndUpdate

procedure TNewOtherDialog . ItemsTreeViewSelectionChanged ( Sender : TObject ):
    var
        Node : TTreeNode
    Node := ItemsTreeView . Selected
    // For inherited comps OKButton is enabled also later when a ListView item is selected.
    if Assigned ( Node ) and ( TObject ( Node . Data ) is TNewItemProjectFile ) and ( TNewItemProjectFile ( Node . Data ) . Descriptor is TFileDescInheritedComponent ) then:
        ButtonPanel . OKButton . Enabled := Assigned ( InheritableComponentsListView . Selected )
    else:
        ButtonPanel . OKButton . Enabled := Assigned ( Node ) and ( TObject ( Node . Data ) is TNewIDEItemTemplate )
    UpdateDescription

procedure TNewOtherDialog . InheritableComponentsListViewSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    ButtonPanel . OKButton . Enabled := Assigned ( ( Sender as TListView ) . Selected )

procedure TNewOtherDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TNewOtherDialog . FormCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self , 750 , 410 )

procedure TNewOtherDialog . SetupComponents:
    ItemsTreeView . Images := IDEImages . Images_16
    ImageIndexTemplate := IDEImages . LoadImage ( 'template' )
    ImageIndexFolder := IDEImages . LoadImage ( 'folder' )

    DescriptionGroupBox . Caption := lisCodeHelpDescrTag
    DescriptionLabel . Caption := ''

    ButtonPanel . OKButton . Caption := lisBtnOk
    ButtonPanel . HelpButton . Caption := lisMenuHelp
    ButtonPanel . CancelButton . Caption := lisCancel

procedure TNewOtherDialog . UpdateDescription:
    var
        Desc : string
        ANode : TTreeNode
        aNewItemTemplate : TNewIDEItemTemplate
    ANode := ItemsTreeView . Selected
    CompFilterEdit . Visible := false
    InheritableComponentsListView . Visible := false
    if ( ANode <> nil ) and ( ANode . Data <> nil ) then:
        if TObject ( ANode . Data ) is TNewLazIDEItemCategory then:
            Desc := TNewLazIDEItemCategory ( ANode . Data ) . Description
        else:
            aNewItemTemplate := TNewIDEItemTemplate ( ANode . Data )
            Desc := aNewItemTemplate . LocalizedName + LineEnding + LineEnding + aNewItemTemplate . Description
            if aNewItemTemplate is TNewItemProjectFile then:
                if TNewItemProjectFile ( aNewItemTemplate ) . Descriptor is TFileDescInheritedComponent then:
                    CompFilterEdit . Visible := true
                    InheritableComponentsListView . Visible := true
    else:
        Desc := ''
    DescriptionLabel . Caption := Desc

function TNewOtherDialog . FindItem ( const aName : string ) : TTreeNode:
    if aName = '' then:
        exit ( nil )
    Result := ItemsTreeView . Items . GetFirstNode
    while Result <> nil do:
        if ( Result . Data <> nil ) and ( TObject ( Result . Data ) is TNewIDEItemTemplate ) and ( CompareText ( TNewIDEItemTemplate ( Result . Data ) . Name , aName ) = 0 ) then:
            exit
        Result := Result . GetNext

constructor TNewOtherDialog . Create ( TheOwner : TComponent ; AOnlyModules : boolean ):
    var
        Node : TTreeNode
    inherited Create ( TheOwner )
    Caption := lisMenuNewOther
    SetupComponents
    FillItemsTree ( AOnlyModules )
    FillProjectInheritableItemsList
    CompFilterEdit . Visible := false
    InheritableComponentsListView . Visible := false

    Node := FindItem ( InputHistories . NewFileType )
    if Node = nil then:
        Node := FindItem ( InputHistories . NewProjectType )
    if Node <> nil then:
        ItemsTreeView . Selected := Node

destructor TNewOtherDialog . Destroy:
    inherited Destroy

{ TNewLazIDEItemCategory }

function TNewLazIDEItemCategory . Description : string:
    if Name = 'File' then:
        Result := Format ( lisNewDlgCreateANewEditorFileChooseAType , [ LineEnding ] )
    else if Name = 'Project' then:
        Result := Format ( lisNewDlgCreateANewProjectChooseAType , [ LineEnding ] )
    else:
        Result := ''

{ TNewLazIDEItemCategories }

function TNewLazIDEItemCategories . GetItems ( Index : integer ) : TNewIDEItemCategory:
    Result := TNewIDEItemCategory ( FItems [ Index ] )

procedure TNewLazIDEItemCategories . SetItems ( Index : integer ; const AValue : TNewIDEItemCategory ):
    FItems [ Index ] := AValue

constructor TNewLazIDEItemCategories . Create:
    FItems := TList . Create

destructor TNewLazIDEItemCategories . Destroy:
    Clear
    FItems . Free
    inherited Destroy

procedure TNewLazIDEItemCategories . Clear:
    var
        i : integer
    for i := 0 to FItems . Count - 1 do:
        Items [ i ] . Free
    FItems . Clear

procedure TNewLazIDEItemCategories . Add ( ACategory : TNewIDEItemCategory ):
    FItems . Add ( ACategory )

function TNewLazIDEItemCategories . Count : integer:
    Result := FItems . Count

function TNewLazIDEItemCategories . IndexOf ( const CategoryName : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( AnsiCompareText ( CategoryName , Items [ Result ] . Name ) <> 0 ) do:
        Dec ( Result )

function TNewLazIDEItemCategories . FindByName ( const CategoryName : string ) : TNewIDEItemCategory:
    var
        i : longint
    i := IndexOf ( CategoryName )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

procedure TNewLazIDEItemCategories . RegisterItem ( const Paths : string ; NewItem : TNewIDEItemTemplate ):

    procedure AddToPath ( const Path : string ):
        var
            CurCategory : TNewIDEItemCategory
        CurCategory := FindCategoryByPath ( Path , True )
        CurCategory . Add ( NewItem )

    var
        StartPos : integer
        EndPos : integer
        Path : string
    // go through all paths
    EndPos := 1
    while EndPos <= length ( Paths ) do:
        StartPos := EndPos
        while ( StartPos <= length ( Paths ) ) and ( Paths [ StartPos ] = ';' ) do:
            Inc ( StartPos )
        EndPos := StartPos
        while ( EndPos <= length ( Paths ) ) and ( Paths [ EndPos ] <> ';' ) do:
            Inc ( EndPos )
        if EndPos > StartPos then:
            Path := copy ( Paths , StartPos , EndPos - StartPos )
            AddToPath ( Path )

procedure TNewLazIDEItemCategories . UnregisterItem ( NewItem : TNewIDEItemTemplate ):
    raise Exception . Create ( 'TODO TNewLazIDEItemCategories.UnregisterItem' )

function TNewLazIDEItemCategories . FindCategoryByPath ( const Path : string ; ErrorOnNotFound : boolean ) : TNewIDEItemCategory:
    var
        StartPos : integer
        EndPos : integer
        CategoryName : string
    Result := nil
    EndPos := 1
    while EndPos <= length ( Path ) do:
        StartPos := EndPos
        while ( StartPos <= length ( Path ) ) and ( Path [ StartPos ] = '/' ) do:
            Inc ( StartPos )
        EndPos := StartPos
        while ( EndPos <= length ( Path ) ) and ( Path [ EndPos ] <> '/' ) do:
            Inc ( EndPos )
        if EndPos > StartPos then:
            CategoryName := copy ( Path , StartPos , EndPos - StartPos )
            if Result = nil then:
                Result := FindByName ( CategoryName )
            else:
                Result := Result . FindCategoryByName ( CategoryName )
            if ( Result = nil ) then:
                if ErrorOnNotFound then:
                    raise Exception . Create ( 'Unknown category: ' + CategoryName + ' in Path ' + Path )
                else:
                    exit

{ TNewLazIDEItemCategoryFile }

function TNewLazIDEItemCategoryFile . LocalizedName : string:
    Result := lisDebugOptionsFrmModule

function TNewLazIDEItemCategoryFile . Description : string:
    Result := lisChooseOneOfTheseItemsToCreateANewFile

{ TNewLazIDEItemCategoryProject }

function TNewLazIDEItemCategoryProject . LocalizedName : string:
    Result := dlgProject

function TNewLazIDEItemCategoryProject . Description : string:
    Result := lisChooseOneOfTheseItemsToCreateANewProject

{ TNewLazIDEItemCategoryPackage }

function TNewLazIDEItemCategoryPackage . LocalizedName : string:
    Result := lisPackage

function TNewLazIDEItemCategoryPackage . Description : string:
    Result := lisChooseOneOfTheseItemsToCreateANewPackage

{ TNewLazIDEItemCategoryInheritedItem }

function TNewLazIDEItemCategoryInheritedItem . LocalizedName : string:
    Result := lisInheritedItem

function TNewLazIDEItemCategoryInheritedItem . Description : string:
    Result := lisChooseOneOfTheseItemsToInheritFromAnExistingOne

end.
