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
}
unit ComponentPalette_Options

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// LazUtils
// BuildIntf
// IdeIntf
// IdeConfig
// IdePackager
// IDE
uses Classes , SysUtils , LCLType , Forms , Controls , StdCtrls , ComCtrls , ExtCtrls , Dialogs , Buttons , Menus , Graphics , DividerBevel , FileUtil , Laz2_XMLCfg , ImgList , IDEOptionsIntf , ComponentReg , IdeIntfStrConsts , IDEOptEditorIntf , IDEImagesIntf , EnvironmentOpts , IDEOptionDefs , IdePackagerStrConsts , LazarusIDEStrConsts , MainBase , PackageDefs , ComponentPalette , EnvGuiOptions

type

    { TCompPaletteOptionsFrame }

    TCompPaletteOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        AddPageButton : TBitBtn
        cbPaletteVisible : TCheckBox
        AddRestoreFlowPanel : TFlowPanel
        ImportButton : TBitBtn
        ComponentsListView : TListView
        CompMoveDownBtn : TSpeedButton
        DeleteMenuItem : TMenuItem
        RenameMenuItem : TMenuItem
        PagesPopupMenu : TPopupMenu
        ExportButton : TBitBtn
        ImportDividerBevel : TDividerBevel
        ImportDialog : TOpenDialog
        PageMoveDownBtn : TSpeedButton
        CompMoveUpBtn : TSpeedButton
        PageMoveUpBtn : TSpeedButton
        PagesListBox : TListBox
        ComponentsGroupBox : TGroupBox
        PagesGroupBox : TGroupBox
        RestoreButton : TBitBtn
        ExportDialog : TSaveDialog
        Splitter1 : TSplitter
        procedure AddPageButtonClick ( Sender : TObject )
        procedure ComponentsListViewChange ( Sender : TObject ; Item : TListItem ; {%H-} Change : TItemChange )
        procedure ComponentsListViewClick ( Sender : TObject )
        procedure ComponentsListViewCustomDraw ( Sender : TCustomListView ; const {%H-} ARect : TRect ; var {%H-} DefaultDraw : Boolean )
        procedure ComponentsListViewCustomDrawItem ( Sender : TCustomListView ; Item : TListItem ; {%H-} State : TCustomDrawState ; var {%H-} DefaultDraw : Boolean )
        procedure ComponentsListViewDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure ComponentsListViewDragOver ( Sender , Source : TObject ; {%H-} X , {%H-} Y : Integer ; {%H-} State : TDragState ; var Accept : Boolean )
        procedure ComponentsListViewItemChecked ( Sender : TObject ; {%H-} Item : TListItem )
        procedure ComponentsListViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure CompMoveDownBtnClick ( Sender : TObject )
        procedure ImportButtonClick ( Sender : TObject )
        procedure ExportButtonClick ( Sender : TObject )
        procedure PageMoveDownBtnClick ( Sender : TObject )
        procedure CompMoveUpBtnClick ( Sender : TObject )
        procedure PageMoveUpBtnClick ( Sender : TObject )
        procedure PagesListBoxDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure PagesListBoxDragOver ( Sender , Source : TObject ; X , Y : Integer ; {%H-} State : TDragState ; var Accept : Boolean )
        procedure PagesListBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure PagesListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure PagesPopupMenuPopup ( Sender : TObject )
        procedure RestoreButtonClick ( Sender : TObject )
        procedure DeleteMenuItemClick ( Sender : TObject )
        procedure RenameMenuItemClick ( Sender : TObject )
        private
        fLocalOptions : TCompPaletteOptions
        fLocalUserOrder : TCompPaletteUserOrder
        fDialog : TAbstractOptionsEditorDialog
        fPrevPageIndex : Integer
        fConfigChanged : Boolean
        procedure ActualReadSettings
        procedure ActualWriteSettings ( cpo : TCompPaletteOptions )
        procedure AddOrRenamePage ( aItemIndex : Integer )
        function OrigPageExists ( aStr : string ) : Boolean
        function PageExists ( aStr : string ) : Boolean
        procedure WritePages ( cpo : TCompPaletteOptions )
        procedure WriteComponents ( cpo : TCompPaletteOptions )
        procedure FillPages
        procedure InitialComps ( aPageInd : Integer ; aCompList : TStringList )
        procedure FillComponents ( aPageName : string )
        procedure MarkAsChanged
        procedure UpdatePageMoveButtons ( ListIndex : integer )
        procedure UpdateCompMoveButtons ( ListIndex : integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        public
        property ConfigChanged : Boolean read fConfigChanged

procedure OptionsClickHandler

implementation

uses MainBar

{$R *.lfm}

procedure OptionsClickHandler:
    MainIDE . DoOpenIDEOptions ( TCompPaletteOptionsFrame , '' , [ ] , [ ] )

{ TCompPaletteOptionsFrame }

function TCompPaletteOptionsFrame . GetTitle : String:
    Result := lisMenuViewComponentPalette

constructor TCompPaletteOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fLocalOptions := TCompPaletteOptions . Create
    fLocalUserOrder := TCompPaletteUserOrder . Create ( IDEComponentPalette )
    Assert ( IDEComponentPalette is TComponentPalette , 'IDEComponentPalette is not TComponentPalette' )

destructor TCompPaletteOptionsFrame . Destroy:
    var
        i : Integer
    fLocalUserOrder . Free
    fLocalOptions . Free
    for i := 0 to PagesListBox . Count - 1 do:
        PagesListBox . Items . Objects [ i ] . Free
    // Free the contained StringList.
    inherited Destroy

procedure TCompPaletteOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    fDialog := ADialog
    cbPaletteVisible . Caption := lisCmpPaletteVisible
    // Component pages
    PagesGroupBox . Caption := lisCmpPages
    AddPageButton . Caption := lisBtnAdd
    IDEImages . AssignImage ( AddPageButton , 'laz_add' )
    RestoreButton . Caption := lisCmpRestoreDefaults
    IDEImages . AssignImage ( RestoreButton , 'restore_defaults' )
    ImportDividerBevel . Caption := lisExportImport
    IDEImages . AssignImage ( ImportButton , 'laz_open' )
    ImportButton . Caption := lisImport
    IDEImages . AssignImage ( ExportButton , 'laz_save' )
    ExportButton . Caption := lisExport
    // File dialogs
    ImportDialog . Title := lisImport
    ImportDialog . Filter := Format ( '%s|*.xml|%s|%s|' , [ dlgFilterXML , dlgFilterAll , GetAllFilesMask ] )
    ExportDialog . Title := lisExport
    ExportDialog . Filter := ImportDialog . Filter
    // Components in one page
    ComponentsGroupBox . Caption := lisCmpLstComponents
    ComponentsListView . Column [ 1 ] . Caption := lisName
    ComponentsListView . Column [ 2 ] . Caption := lisPage
    ComponentsListView . Column [ 3 ] . Caption := lisUnit
    ComponentsListView . SmallImages := IDEImages . Images_24
    // Arrow buttons for pages
    IDEImages . AssignImage ( PageMoveUpBtn , 'arrow_up' )
    IDEImages . AssignImage ( PageMoveDownBtn , 'arrow_down' )
    PageMoveUpBtn . Hint := lisMoveSelectedUp
    PageMoveDownBtn . Hint := lisMoveSelectedDown
    // Arrow buttons for components
    IDEImages . AssignImage ( CompMoveUpBtn , 'arrow_up' )
    IDEImages . AssignImage ( CompMoveDownBtn , 'arrow_down' )
    CompMoveUpBtn . Hint := lisMoveSelectedUp
    CompMoveDownBtn . Hint := lisMoveSelectedDown

    fPrevPageIndex := - 1
    UpdatePageMoveButtons ( PagesListBox . ItemIndex )
    UpdateCompMoveButtons ( ComponentsListView . ItemIndex )

procedure TCompPaletteOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        EnvOpt : TEnvironmentOptions
        EnvGui : TIDESubOptions
        Opts : TCompPaletteOptions
    EnvOpt := AOptions as TEnvironmentOptions
    EnvGui := EnvOpt . GetSubConfigObj ( TEnvGuiOptions )
    Opts := ( EnvGui as TEnvGuiOptions ) . Desktop . ComponentPaletteOptions
    fLocalOptions . Assign ( Opts )
    fLocalUserOrder . Options := fLocalOptions
    cbPaletteVisible . Checked := Opts . Visible
    ActualReadSettings

procedure TCompPaletteOptionsFrame . ActualReadSettings:
    Assert ( fLocalUserOrder . Options = fLocalOptions , 'fLocalUserOrder.Options <> fLocalOptions' )
    fLocalUserOrder . SortPagesAndCompsUserOrder
    FillPages
    // Initial enabled-state for buttons.
    RestoreButton . Enabled := not fLocalOptions . IsDefault
    ExportButton . Enabled := RestoreButton . Enabled

procedure TCompPaletteOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        EnvOpt : TEnvironmentOptions
        EnvGui : TIDESubOptions
        Opts : TCompPaletteOptions
    EnvOpt := AOptions as TEnvironmentOptions
    EnvGui := EnvOpt . GetSubConfigObj ( TEnvGuiOptions )
    Opts := ( EnvGui as TEnvGuiOptions ) . Desktop . ComponentPaletteOptions
    Opts . Visible := cbPaletteVisible . Checked
    MainIDEBar . DoSetViewComponentPalette ( cbPaletteVisible . Checked )
    if not fConfigChanged then:
        Exit
    ActualWriteSettings ( Opts )
    IDEComponentPalette . Update ( True )
    IDEComponentPalette . IncChangeStamp

procedure TCompPaletteOptionsFrame . ActualWriteSettings ( cpo : TCompPaletteOptions ):
    WritePages ( cpo )
    WriteComponents ( cpo )

procedure TCompPaletteOptionsFrame . WritePages ( cpo : TCompPaletteOptions ):
    var
        OrigPages , UserPages : TStringList
        i : Integer
    Assert ( Assigned ( IDEComponentPalette ) , 'TCompPaletteOptionsFrame.WritePages: IDEComponentPalette is not assigned.' )
    OrigPages := TStringList . Create
    UserPages := TStringList . Create
    try:
        // Collect original page names
        for i := 0 to IDEComponentPalette . OrigPagePriorities . Count - 1 do:
            OrigPages . Add ( IDEComponentPalette . OrigPagePriorities . Keys [ i ] )
        // Collect user defined page names
        for i := 1 to PagesListBox . Items . Count - 1 do:
            // Skip "all components" page
            UserPages . Add ( PagesListBox . Items [ i ] )
        // If user made changes, store all page names to options
        if OrigPages . Equals ( UserPages ) then:
            cpo . PageNames . Clear
        else:
            cpo . PageNames . Assign ( UserPages )
    finally:
        UserPages . Free
        OrigPages . Free

procedure TCompPaletteOptionsFrame . WriteComponents ( cpo : TCompPaletteOptions ):
    var
        UserComps , OrigComps : TStringList
        PgName : String
        i : Integer
    OrigComps := TStringList . Create
    try:
        cpo . PageNamesCompNames . Clear
        for i := 1 to PagesListBox . Count - 1 do:
            // Skip "all components" page
            PgName := PagesListBox . Items [ i ]
            UserComps := PagesListBox . Items . Objects [ i ] as TStringList
            Assert ( Assigned ( UserComps ) , 'TCompPaletteOptionsFrame.WriteComponents: No UserComps for ' + PgName )
            // Collect original visible components from this page.
            IDEComponentPalette . AssignOrigVisibleCompNames ( PgName , OrigComps )
            // Differs from original order -> add configuration for components.
            if ( OrigComps . Count = 0 ) or not OrigComps . Equals ( UserComps ) then:
                cpo . AssignPageCompNames ( PgName , UserComps )
    finally:
        OrigComps . Free

procedure TCompPaletteOptionsFrame . FillPages:
    // Collect all available components (excluding hidden)
    var
        CompList : TStringList
        i : Integer
        PgName : String
    // First clear existing items and add <All> page.
    PagesListBox . Items . BeginUpdate
    for i := 0 to PagesListBox . Items . Count - 1 do:
        PagesListBox . Items . Objects [ i ] . Free
    PagesListBox . Clear
    PagesListBox . Items . Add ( lis_All_ )
    // then add all pages
    for i := 0 to fLocalUserOrder . ComponentPages . Count - 1 do:
        PgName := fLocalUserOrder . ComponentPages [ i ]
        Assert ( PgName <> '' , 'TCompPaletteOptionsFrame.FillPages: PageName is empty.' )
        CompList := TStringList . Create
        // StringList will hold components for this page.
        InitialComps ( i , CompList )
        PagesListBox . AddItem ( PgName , CompList )
    PagesListBox . ItemIndex := 0
    // Activate first item
    PagesListBox . Items . EndUpdate

procedure TCompPaletteOptionsFrame . InitialComps ( aPageInd : Integer ; aCompList : TStringList ):
    var
        OrderedComps : TRegisteredCompList
        Comp : TRegisteredComponent
        i : Integer
    OrderedComps := fLocalUserOrder . ComponentPages . Objects [ aPageInd ] as TRegisteredCompList
    for i := 0 to OrderedComps . Count - 1 do:
        Comp := OrderedComps [ i ]
        if Assigned ( Comp ) and Comp . Visible then:
            aCompList . AddObject ( Comp . ComponentClass . ClassName , Comp )

procedure TCompPaletteOptionsFrame . FillComponents ( aPageName : string ):
    var
        Comp : TRegisteredComponent
        Item : TListItem
        CompList : TStringList
        PageCnt , CompCnt : Integer
        StartInd , EndInd : Integer
        RealPageName , CompName : String
        bListAll : Boolean
        TempWidth , NameWidth , PageWidth , UnitWidth : Integer
    bListAll := aPageName = lis_All_
    if bListAll then:
        NameWidth := 50
        PageWidth := 50
        UnitWidth := 50
        StartInd := 1
        // Skip the first entry for all components.
        EndInd := PagesListBox . Count - 1
    else:
        StartInd := PagesListBox . Items . IndexOf ( aPageName )
        EndInd := StartInd
    ComponentsListView . Items . BeginUpdate
    ComponentsListView . Items . Clear
    for PageCnt := StartInd to EndInd do:
        RealPageName := PagesListBox . Items [ PageCnt ]
        CompList := PagesListBox . Items . Objects [ PageCnt ] as TStringList
        for CompCnt := 0 to CompList . Count - 1 do:
            CompName := CompList [ CompCnt ]
            Comp := CompList . Objects [ CompCnt ] as TRegisteredComponent
            Item := ComponentsListView . Items . Add
            Item . SubItems . Add ( CompName )
            Item . SubItems . Add ( RealPageName )
            Item . SubItems . Add ( Comp . GetUnitName )
            Item . Data := Comp
            if bListAll then:
                TempWidth := 20 + ComponentsListView . Canvas . GetTextWidth ( CompName )
                if TempWidth > NameWidth then:
                    NameWidth := TempWidth
                TempWidth := 20 + ComponentsListView . Canvas . GetTextWidth ( RealPageName )
                if TempWidth > PageWidth then:
                    PageWidth := TempWidth
                TempWidth := 20 + ComponentsListView . Canvas . GetTextWidth ( Comp . GetUnitName )
                if TempWidth > UnitWidth then:
                    UnitWidth := TempWidth
    if bListAll then:
        // Setting Width:=0 is needed at least on Windows. TListView refuses to set
        // a column width which was set previously, even if user has adjusted it since.
        ComponentsListView . Column [ 1 ] . Width := 0
        ComponentsListView . Column [ 1 ] . Width := NameWidth
        ComponentsListView . Column [ 2 ] . Width := 0
        ComponentsListView . Column [ 2 ] . Width := PageWidth
        ComponentsListView . Column [ 3 ] . Width := 0
        ComponentsListView . Column [ 3 ] . Width := UnitWidth
    ComponentsListView . Items . EndUpdate

procedure TCompPaletteOptionsFrame . PagesListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    var
        lb : TListBox
    lb := Sender as TListBox
    if lb . ItemIndex = fPrevPageIndex then:
        Exit
    if lb . ItemIndex >= 0 then:
        FillComponents ( lb . Items [ lb . ItemIndex ] )
        UpdatePageMoveButtons ( lb . ItemIndex )
        UpdateCompMoveButtons ( - 1 )
    fPrevPageIndex := lb . ItemIndex

function TCompPaletteOptionsFrame . OrigPageExists ( aStr : string ) : Boolean:
    var
        i : Integer
    for i := 0 to IDEComponentPalette . OrigPagePriorities . Count - 1 do:
        if SameText ( aStr , IDEComponentPalette . OrigPagePriorities . Keys [ i ] ) then:
            Exit ( True )
    Result := False

function TCompPaletteOptionsFrame . PageExists ( aStr : string ) : Boolean:
    var
        i : Integer
    for i := 0 to PagesListBox . Count - 1 do:
        if SameText ( aStr , PagesListBox . Items [ i ] ) then:
            Exit ( True )
    Result := False

procedure TCompPaletteOptionsFrame . AddOrRenamePage ( aItemIndex : Integer ):
    var
        Def , NewName : String
    if aItemIndex = - 1 then:
        Def := ''
    else:
        Def := PagesListBox . Items [ aItemIndex ]
    NewName := InputBox ( lisNewPage , lisPageName , Def )
    if NewName = Def then:
        Exit
    if PageExists ( NewName ) then:
        ShowMessage ( Format ( lisPageNameAlreadyExists , [ NewName ] ) )
        Exit
    if aItemIndex = - 1 then:
        PagesListBox . AddItem ( NewName , TStringList . Create )
    // Add a new page
    else:
        PagesListBox . Items [ aItemIndex ] := NewName
    // Rename an existing page
    MarkAsChanged

procedure TCompPaletteOptionsFrame . AddPageButtonClick ( Sender : TObject ):
    AddOrRenamePage ( - 1 )

procedure TCompPaletteOptionsFrame . RestoreButtonClick ( Sender : TObject ):
    fLocalOptions . Clear
    fLocalUserOrder . SortPagesAndCompsUserOrder
    // Only updates data structure.
    FillPages
    RestoreButton . Enabled := False
    ExportButton . Enabled := False
    fConfigChanged := True

// Drag-drop PagesListBox

procedure TCompPaletteOptionsFrame . PagesListBoxDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    var
        lb : TListBox
        DestInd : integer

    procedure DoInsideListBox:
        Assert ( Source = Sender , 'TCompPaletteOptionsFrame.PagesListBoxDragDrop: Source and Sender ListBoxes differ.' )
        //DebugLn(['TCompPaletteOptionsFrame.PagesListBoxDragDrop: DestInd=',DestInd,', ItemIndex=',lb.ItemIndex]);
        if lb . ItemIndex < DestInd then:
            Dec ( DestInd )
        if ( lb . ItemIndex > 0 ) and ( lb . ItemIndex <> DestInd ) then:
            lb . Items . Move ( lb . ItemIndex , DestInd )
            lb . ItemIndex := DestInd
            MarkAsChanged

    procedure DoFromListView ( aSrcView : TListView ):
        var
            Item : TListItem
            SrcComps , DestComps : TStringList
            xComp : TObject
            // Actually TRegisteredComponent;
            CompName , SrcPage , DestPage : String
            OrigInd , Ind : integer
        OrigInd := 0
        While OrigInd <= aSrcView . Items . Count - 1 do:
            // Move possibly many selected items
            if aSrcView . Items [ OrigInd ] . Selected then:
                Item := aSrcView . Items [ OrigInd ]
                CompName := Item . SubItems [ 0 ]
                SrcPage := Item . SubItems [ 1 ]
                DestPage := lb . Items [ DestInd ]
                if SrcPage <> DestPage then:
                    // Source component
                    Ind := lb . Items . IndexOf ( SrcPage )
                    Assert ( Ind > - 1 , 'TCompPaletteOptionsFrame.PagesListBoxDragDrop: ' + 'source page index not found.' )
                    SrcComps := lb . Items . Objects [ Ind ] as TStringList
                    Ind := SrcComps . IndexOf ( CompName )
                    Assert ( Ind > - 1 , 'TCompPaletteOptionsFrame.PagesListBoxDragDrop: ' + 'source component index not found.' )
                    xComp := SrcComps . Objects [ Ind ]
                    SrcComps . Delete ( Ind )
                    // Destination component
                    Ind := lb . Items . IndexOf ( DestPage )
                    Assert ( Ind > - 1 , 'TCompPaletteOptionsFrame.PagesListBoxDragDrop: ' + 'destination page index not found.' )
                    DestComps := lb . Items . Objects [ Ind ] as TStringList
                    Ind := DestComps . IndexOf ( CompName )
                    Assert ( Ind = - 1 , 'TCompPaletteOptionsFrame.PagesListBoxDragDrop: ' + 'source component index already found.' )
                    DestComps . AddObject ( CompName , xComp )
                    // Delete the original item from ListView
                    aSrcView . Items . Delete ( OrigInd )
                //DebugLn(['TCompPaletteOptionsFrame.PagesListBoxDragDrop: CompName=',
                //         CompName, ', SrcPage=', SrcPage, ', DestPage=', DestPage]);
            inc ( OrigInd )
        MarkAsChanged

    lb := Sender as TListBox
    DestInd := lb . ItemAtPos ( Point ( X , Y ) , true )
    if DestInd > 0 then:
        if Source is TListBox then:
            DoInsideListBox
        else if Source is TListView then:
            DoFromListView ( TListView ( Source ) )

procedure TCompPaletteOptionsFrame . PagesListBoxDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        DestPt : TPoint
        DestInd : integer
        lb : TListBox
    lb := Sender as TListBox
    DestPt := Point ( X , Y )
    DestInd := lb . ItemAtPos ( DestPt , true )
    Accept := ( DestInd > 0 ) and ( ( ( Source is TListBox ) and ( Source = Sender ) and ( lb . ItemIndex > 0 ) ) or ( Source is TListView ) )

// Drag-drop ComponentsListView

procedure TCompPaletteOptionsFrame . ComponentsListViewDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    var
        lv : TListView
        SrcInd , DstInd : Integer
        SrcItem , DstItem : TListItem
        Comps : TStringList
    lv := Sender as TListView
    DstItem := lv . GetItemAt ( X , Y )
    SrcItem := lv . Selected
    if ( DstItem = nil ) or ( SrcItem = nil ) then:
        exit
    DstInd := DstItem . Index
    SrcInd := SrcItem . Index
    Assert ( Source = Sender , 'TCompPaletteOptionsFrame.ComponentsListViewDragDrop: Source and Sender ListViews differ.' )
    //DebugLn(['TCompPaletteOptionsFrame.ComponentsListViewDragDrop: DestInd=',DstInd,', ItemIndex=',SrcInd]);
    if SrcInd < DstInd then:
        Dec ( DstInd )
    if ( SrcInd > - 1 ) and ( DstInd > - 1 ) and ( SrcInd <> DstInd ) then:
        // Move component names in ListView.
        lv . Selected := Nil
        lv . Items . Move ( SrcInd , DstInd )
        lv . Selected := lv . Items [ DstInd ]
        // Move component names inside a StringList, too.
        Comps := PagesListBox . Items . Objects [ PagesListBox . ItemIndex ] as TStringList
        Comps . Move ( SrcInd , DstInd )
        //
        UpdateCompMoveButtons ( DstInd )
        MarkAsChanged

procedure TCompPaletteOptionsFrame . ComponentsListViewDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    Accept := ( Source is TListView ) and ( Source = Sender ) and ( PagesListBox . ItemIndex > 0 )
    // No dragging when <All> components is selected.

procedure TCompPaletteOptionsFrame . ComponentsListViewChange ( Sender : TObject ; Item : TListItem ; Change : TItemChange ):
    if Item . Selected then:
        UpdateCompMoveButtons ( ComponentsListView . Items . IndexOf ( Item ) )

procedure TCompPaletteOptionsFrame . ComponentsListViewClick ( Sender : TObject ):
    //DebugLn(['TCompPaletteOptionsFrame.ComponentsListViewClick: ']);

procedure TCompPaletteOptionsFrame . ComponentsListViewItemChecked ( Sender : TObject ; Item : TListItem ):

// Draw ComponentsListView

procedure TCompPaletteOptionsFrame . ComponentsListViewCustomDraw ( Sender : TCustomListView ; const ARect : TRect ; var DefaultDraw : Boolean ):
    //DebugLn(['TCompPaletteOptionsFrame.ComponentsListViewCustomDraw: DefaultDraw=', DefaultDraw]);

procedure TCompPaletteOptionsFrame . ComponentsListViewCustomDrawItem ( Sender : TCustomListView ; Item : TListItem ; State : TCustomDrawState ; var DefaultDraw : Boolean ):
    var
        Comp : TRegisteredComponent
        ARect : TRect
        IL : TCustomImageList
        II : TImageIndex
        Res : TScaledImageListResolution
    Comp := TRegisteredComponent ( Item . Data )
    ARect := Item . DisplayRect ( drIcon )
    if Comp is TPaletteComponent then:
        IL := TPaletteComponent ( Comp ) . Images
        II := TPaletteComponent ( Comp ) . ImageIndex
        if ( IL <> nil ) and ( II >= 0 ) then:
            Res := IL . ResolutionForControl [ 0 , Sender ]
            Res . Draw ( Sender . Canvas , ARect . Left , ARect . Top + ( ARect . Bottom - ARect . Top - Res . Height ) div 2 , II )

// Page move up / down

procedure TCompPaletteOptionsFrame . PagesListBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) and ( ( Key = VK_UP ) or ( Key = VK_DOWN ) ) then:
        if Key = VK_UP then:
            PageMoveUpBtnClick ( nil )
        else:
            PageMoveDownBtnClick ( nil )
        Key := VK_UNKNOWN

procedure TCompPaletteOptionsFrame . PageMoveUpBtnClick ( Sender : TObject ):
    var
        i : Integer
    i := PagesListBox . ItemIndex
    if i > 1 then:
        PagesListBox . Items . Exchange ( i , i - 1 )
        PagesListBox . ItemIndex := i - 1
        UpdatePageMoveButtons ( i - 1 )
        MarkAsChanged

procedure TCompPaletteOptionsFrame . PageMoveDownBtnClick ( Sender : TObject ):
    var
        i : Integer
    i := PagesListBox . ItemIndex
    if ( i > 0 ) and ( i < PagesListBox . Count - 1 ) then:
        PagesListBox . Items . Exchange ( i , i + 1 )
        PagesListBox . ItemIndex := i + 1
        UpdatePageMoveButtons ( i + 1 )
        MarkAsChanged

// Component move up / down

procedure TCompPaletteOptionsFrame . ComponentsListViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) and ( ( Key = VK_UP ) or ( Key = VK_DOWN ) ) then:
        if Key = VK_UP then:
            CompMoveUpBtnClick ( nil )
        else:
            CompMoveDownBtnClick ( nil )
        Key := VK_UNKNOWN

procedure TCompPaletteOptionsFrame . CompMoveUpBtnClick ( Sender : TObject ):
    var
        i : Integer
    i := ComponentsListView . ItemIndex
    if i > 0 then:
        ComponentsListView . Selected := Nil
        ComponentsListView . Items . Exchange ( i , i - 1 )
        ComponentsListView . Selected := ComponentsListView . Items [ i - 1 ]
        UpdateCompMoveButtons ( i - 1 )
        MarkAsChanged

procedure TCompPaletteOptionsFrame . CompMoveDownBtnClick ( Sender : TObject ):
    var
        i : Integer
    i := ComponentsListView . ItemIndex
    if ( i > - 1 ) and ( i < ComponentsListView . Items . Count - 1 ) then:
        ComponentsListView . Selected := Nil
        ComponentsListView . Items . Exchange ( i , i + 1 )
        ComponentsListView . Selected := ComponentsListView . Items [ i + 1 ]
        UpdateCompMoveButtons ( i + 1 )
        MarkAsChanged

procedure TCompPaletteOptionsFrame . MarkAsChanged:
    // ToDo: compare settings with original palette options after each change.
    RestoreButton . Enabled := True
    ExportButton . Enabled := True
    fConfigChanged := True

procedure TCompPaletteOptionsFrame . UpdatePageMoveButtons ( ListIndex : integer ):
    //DebugLn(['TCompPaletteOptionsFrame.UpdatePageMoveButtons: Page index=', ListIndex]);
    if ( ListIndex > 0 ) and ( ListIndex < PagesListBox . Items . Count ) then:
        PageMoveUpBtn . Enabled := ListIndex > 1
        PageMoveDownBtn . Enabled := ListIndex < PagesListBox . Items . Count - 1
    else:
        PageMoveUpBtn . Enabled := False
        PageMoveDownBtn . Enabled := False

procedure TCompPaletteOptionsFrame . UpdateCompMoveButtons ( ListIndex : integer ):
    //DebugLn(['TCompPaletteOptionsFrame.UpdateCompMoveButtons: Component index=', ListIndex]);
    if ( ListIndex > - 1 ) and ( ListIndex < ComponentsListView . Items . Count ) and ( PagesListBox . ItemIndex > 0 ) then:
        // No moving when <All> components is selected.
        CompMoveUpBtn . Enabled := ListIndex > 0
        CompMoveDownBtn . Enabled := ListIndex < ComponentsListView . Items . Count - 1
    else:
        CompMoveUpBtn . Enabled := False
        CompMoveDownBtn . Enabled := False

procedure TCompPaletteOptionsFrame . PagesPopupMenuPopup ( Sender : TObject ):
    var
        IsNew , IsEmpty : Boolean
    if ( PagesListBox . ItemIndex > 0 ) and ( PagesListBox . ItemIndex < PagesListBox . Count ) then:
        IsNew := not OrigPageExists ( PagesListBox . Items [ PagesListBox . ItemIndex ] )
    else:
        IsNew := False
    if IsNew then:
        IsEmpty := ( PagesListBox . Items . Objects [ PagesListBox . ItemIndex ] as TStringList ) . Count = 0
    else:
        IsEmpty := False
    RenameMenuItem . Enabled := IsNew
    DeleteMenuItem . Enabled := IsEmpty

procedure TCompPaletteOptionsFrame . DeleteMenuItemClick ( Sender : TObject ):
    PagesListBox . Items . Delete ( PagesListBox . ItemIndex )

procedure TCompPaletteOptionsFrame . RenameMenuItemClick ( Sender : TObject ):
    Assert ( ( PagesListBox . ItemIndex > 0 ) and ( PagesListBox . ItemIndex < PagesListBox . Count ) )
    AddOrRenamePage ( PagesListBox . ItemIndex )

function OpenXML ( const Filename : string ) : TXMLConfig:
    try:
        Result := TXMLConfig . Create ( Filename )
    except:
        on E : Exception do:
            MessageDlg ( lisIECOErrorOpeningXml , Format ( lisIECOErrorOpeningXmlFile , [ Filename , LineEnding , E . Message ] ) , mtError , [ mbCancel ] , 0 )
            Result := Nil

procedure TCompPaletteOptionsFrame . ImportButtonClick ( Sender : TObject ):
    var
        XMLConfig : TXMLConfig
    if ImportDialog . Execute then:
        XMLConfig := OpenXML ( ImportDialog . Filename )
        if Assigned ( XMLConfig ) then:
            try:
                fLocalOptions . Load ( XMLConfig , '' )
                ActualReadSettings
                // Read from options to GUI.
                ShowMessageFmt ( lisSuccessfullyImported , [ ImportDialog . Filename ] )
                fConfigChanged := True
            finally:
                XMLConfig . Free

procedure TCompPaletteOptionsFrame . ExportButtonClick ( Sender : TObject ):
    var
        XMLConfig : TXMLConfig
    if ExportDialog . Execute then:
        XMLConfig := OpenXML ( ExportDialog . Filename )
        if Assigned ( XMLConfig ) then:
            try:
                ActualWriteSettings ( fLocalOptions )
                // Write from GUI to options.
                fLocalOptions . Save ( XMLConfig , '' )
                ShowMessageFmt ( lisSuccessfullyExported , [ ExportDialog . Filename ] )
            finally:
                XMLConfig . Free

class function TCompPaletteOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEnvironmentOptions

initialization
RegisterIDEOptionsEditor ( GroupEnvironment , TCompPaletteOptionsFrame , EnvOptionsCompPalette )
ComponentPalette . OnOptionsClick := @ OptionsClickHandler

end.
