{***************************************************************************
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

  Author: Howard Page-Clark, Juha Manninen and other contributors }

unit MenuEditor

{$mode objfpc}
{$H+}

interface

// FCL
// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , Types , TypInfo , StrUtils , ActnList , Controls , Dialogs , StdCtrls , ExtCtrls , Menus , Forms , Graphics , ImgList , Themes , LCLType , LCLIntf , LCLProc , LazLoggerBase , LazTracer , FormEditingIntf , IDEWindowIntf , IDEImagesIntf , ComponentEditors , IDEDialogs , IdeIntfStrConsts , PropEdits , LazarusIDEStrConsts , LazIDEIntf , MenuDesignerBase , MenuEditorForm , MenuShortcutDisplay , MenuTemplates , MenuResolveConflicts

type

    TShadowMenu = class
    TShadowBox = class

    { TFake }

    TFake = class ( TCustomControl ):
        private
        FShadowMenu : TShadowMenu
        FMinWidth : integer
        protected
        function GetShouldBeVisible : boolean; virtual; abstract;
        procedure SetVisibilitySizeAndPosition; virtual; abstract;
        procedure TextChanged; override;
        procedure Paint; override;
        class function GetControlClassDefaultSize : TSize; override;
        public
        constructor Create ( anOwner : TShadowMenu ); reintroduce;
        procedure Refresh
        property ShouldBeVisible : boolean read GetShouldBeVisible

    TAddSiblingFake = class ( TFake ):
        protected
        function GetShouldBeVisible : boolean; override;
        procedure SetVisibilitySizeAndPosition; override;

    TAddSubmenuFake = class ( TFake ):
        protected
        function GetShouldBeVisible : boolean; override;
        procedure SetVisibilitySizeAndPosition; override;

    TAddFirstFake = class ( TFake ):
        protected
        function GetShouldBeVisible : boolean; override;
        procedure SetVisibilitySizeAndPosition; override;

    TMenuDesigner = class

    { TShadowItem }

    TShadowItem = class ( TShadowItemBase ):
        strict private
        FBottomFake : TFake
        FParentBox : TShadowBox
        FRightFake : TFake
        FShadowMenu : TShadowMenu
        FShowingBottomFake : boolean
        FShowingRightFake : boolean
        function GetBitmapLeftTop : TPoint
        function GetBottomFake : TFake
        function GetIconTopLeft : TPoint
        function GetIsInMenuBar : boolean
        function GetIsMainMenu : boolean
        function GetLevel : integer
        function GetRightFake : TFake
        function GetShortcutWidth : integer
        function GetShowingBottomFake : boolean
        function GetShowingRightFake : boolean
        function GetSubImagesIconTopLeft : TPoint
        procedure RecursiveHideChildren ( aMI : TMenuItem )
        private
        function HasChildBox ( out aChildBox : TShadowBoxBase ) : boolean
        procedure HideChainFromRoot
        procedure HideChildren
        procedure ShowChainToRoot
        procedure ShowChildBox
        protected
        procedure DblClick; override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure Paint; override;
        public
        constructor CreateWithBoxAndItem ( aSMenu : TShadowMenu ; aParentBox : TShadowBox ; aRealItem : TMenuItem )
        function GetWidth : integer; override;
        procedure Invalidate; override;
        public
        property BottomFake : TFake read GetBottomFake write FBottomFake
        property IsInMenuBar : boolean read GetIsInMenuBar
        property IsMainMenu : boolean read GetIsMainMenu
        property Level : integer read GetLevel
        property ParentBox : TShadowBox read FParentBox
        property RightFake : TFake read GetRightFake write FRightFake
        property ShowingBottomFake : boolean read GetShowingBottomFake write FShowingBottomFake
        property ShowingRightFake : boolean read GetShowingRightFake write FShowingRightFake

    { TShadowBox }

    TShadowBox = class ( TShadowBoxBase ):
        strict private
        FShadowMenu : TShadowMenu
        FUpdating : boolean
        procedure BeginUpdate
        procedure EndUpdate
        procedure ShowAllUnSelected
        private
        procedure AddItemAndShadow ( existingSI : TShadowItem ; addBefore : boolean ; isSeparator : boolean = False )
        procedure LocateShadows
        procedure RemoveAllSeparators
        procedure SelectPrevious ( aSI : TShadowItem )
        procedure SelectSuccessor ( aSI : TShadowItem )
        property Updating : boolean read FUpdating
        protected
        function GetIsMainMenu : boolean; override;
        function GetIsMenuBar : boolean; override;
        procedure Paint; override;
        public
        constructor CreateWithParentBox ( aSMenu : TShadowMenu ; aParentBox : TShadowBox ; aParentItem : TMenuItem )
        procedure SetUnCheckedAllExcept ( aMI : TMenuItem )

    TPopEnum = {%region} ( popItemMoveBefore , popItemMoveAfter , popSeparators_ , popAddSeparatorBefore , popAddSeparatorAfter , popRemoveAllSeparators , popItemDelete , popItemAddBefore , popItemAddAfter , popItemAddSubMenu , popItemSep , popAddImgListIcon , popItemAddOnClick , popItemOISep , popShortcuts_ , popListShortcuts , popListShortcutsAccelerators , popResolveShortcutConflicts , popTemplates_ , popSaveAsTemplate , popAddFromTemplate , popDeleteTemplate )
    {%endregion}

    { TShadowMenu }

    TShadowMenu = class ( TShadowMenuBase ):
        strict private
        FActionList : TActionList
        FAddImgListIconAction : TAction
        FAddItemFake : TFake
        FAddFirstItemFake : TFake
        FAddSubmenuFake : TFake
        FInitialising : boolean
        FInitialSelectedMenuItem : TMenuItem
        FItemsPopupMenu : TPopupMenu
        FRootBox : TShadowBox
        procedure DeleteBox ( aMI : TMenuItem )
        procedure DeleteItm ( anItem : TMenuItem )
        function GetActionForEnum ( anEnum : TPopEnum ) : TAction
        function GetMaxVisibleBoxDims ( aSB : TShadowBox ) : TPoint
        function GetMaxVisibleFakeDims : TPoint
        function GetMenuBarCumWidthForItemIndex ( anIndex : integer ) : integer
        function GetParentItemHeightInBox ( aParentItem : TMenuItem ) : integer
        function GetSelectedShadowBox : TShadowBox
        function GetSelectedShadowItem : TShadowItem
        procedure AddManyItems ( aPrimaries , aDepth : integer )
        procedure AddSubMenuTo ( anExistingSI : TShadowItem )
        procedure ConnectSpeedButtonOnClickMethods
        procedure CreateShadowBoxesAndItems
        procedure DeleteChildlessShadowAndItem ( anExistingSI : TShadowItem )
        procedure DeleteShadowAndItemAndChildren ( anExistingSI : TShadowItem )
        procedure OnDesignerModified ( Sender : TObject )
        procedure OnObjectPropertyChanged ( Sender : TObject ; NewObject : TPersistent )
        procedure OnDesignerRefreshPropertyValues
        procedure RecursiveCreateShadows ( aParentBox : TShadowBox ; aMI : TMenuItem )
        procedure SetupPopupMenu
        procedure UpdateButtonGlyphs ( isInBar : boolean )
        // user actions
        procedure AddFromTemplate ( Sender : TObject )
        procedure AddImageListIcon ( Sender : TObject )
        procedure AddItemAfter ( Sender : TObject )
        procedure AddItemBefore ( Sender : TObject )
        procedure AddSeparatorAbove ( Sender : TObject )
        procedure AddSeparatorBelow ( Sender : TObject )
        procedure AddSubMenu ( Sender : TObject )
        procedure AddFirstMenu ( Sender : TObject )
        procedure DeleteTemplate ( Sender : TObject )
        procedure ListShortcuts ( Sender : TObject )
        procedure ListShortcutsAndAccelerators ( Sender : TObject )
        procedure MoveItemAfter ( Sender : TObject )
        procedure MoveItemBefore ( Sender : TObject )
        procedure RemoveAllSeparators ( Sender : TObject )
        procedure ResolveShortcutConflicts ( Sender : TObject )
        procedure SaveAsTemplate ( Sender : TObject )
        private
        FDesigner : TMenuDesigner
        function GetMenuBarIconWidth ( aMI : TMenuItem ) : integer
        function OnClickIsAssigned ( aMI : TMenuItem ) : boolean
        procedure AddOnClick ( Sender : TObject )
        procedure DeleteItem ( Sender : TObject )
        function GetBoxWithParentItem ( aParentMI : TMenuItem ) : TShadowBoxBase
        procedure HideFakes
        procedure RemoveEmptyBox ( aSB : TShadowBox )
        procedure SetSelectedShadow ( const prevSelectedItem , curSelectedItem : TMenuItem ; viaDesigner : boolean )
        procedure UpdateActionsEnabledness
        private
        property AddItemFake : TFake read FAddItemFake
        property AddSubmenuFake : TFake read FAddSubmenuFake
        property ItemsPopupMenu : TPopupMenu read FItemsPopupMenu
        property RootBox : TShadowBox read FRootBox
        protected
        procedure Paint; override;
        procedure SetParent ( NewParent : TWinControl ); override;
        public
        constructor Create ( aDesigner : TMenuDesigner ; aForm : TForm ; aMenu : TMenu ; aSelect : TMenuItem ; aWidth , aHeight : integer ); reintroduce;
        destructor Destroy; override;
        procedure HideBoxesAboveLevel ( aLevel : integer )
        procedure RefreshFakes; override;
        procedure SetSelectedMenuItem ( aMI : TMenuItem ; viaDesigner , prevWasDeleted : boolean ); override;
        procedure UpdateBoxLocationsAndSizes; override;
        procedure UpdateSelectedItemInfo
        public
        property SelectedShadowBox : TShadowBox read GetSelectedShadowBox
        property SelectedShadowItem : TShadowItem read GetSelectedShadowItem

    { TMenuDesigner }

    TMenuDesigner = class ( TMenuDesignerBase ):
        private
        FGui : TMenuDesignerForm
        public
        constructor Create
        destructor Destroy; override;
        procedure CreateShadowMenu ( aMenu : TMenu ; aSelect : TMenuItem ; aWidth , aHeight : integer ); override;

    { TMenuComponentEditor - the default component editor for TMenu }

    TMainMenuComponentEditor = class ( TComponentEditor ):
        public
        procedure Edit; override;
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;

procedure ShowMenuEditor ( aMenu : TMenu )
function MenuDesigner : TMenuDesigner

implementation

const
    Shortcut_Offset = 23
    Popup_Origin : TPoint = ( x : 15 ; y : 15 )

var
    ShadowItemID : integer = 0
    ShadowBoxID : integer = 0

    MenuDesignerSingleton : TMenuDesigner = nil

procedure ShowMenuEditor ( aMenu : TMenu ):
    Assert ( Assigned ( aMenu ) , 'ShowMenuEditor: aMenu parameter is nil' )
    MenuDesigner . FGui . SetMenu ( aMenu , nil )
    SetPopupModeParentForPropertyEditor ( MenuDesigner . FGui )
    MenuDesigner . FGui . ShowOnTop

function MenuDesigner : TMenuDesigner:
    // refer always to a single instance
    if ( MenuDesignerSingleton = nil ) then:
        MenuDesignerSingleton := TMenuDesigner . Create
    Result := MenuDesignerSingleton

// utility functions
{
function ItemStateToStr(aState: TShadowItemDisplayState): string;
begin
  Result:=GetEnumName(TypeInfo(TShadowItemDisplayState), Ord(aState));
end;
}
function GetPreviousNonSepItem ( aMI : TMenuItem ) : TMenuItem:
    var
        idx : integer
    Result := nil
    idx := aMI . MenuIndex
    if ( idx = 0 ) then:
        Exit
    else:
        repeat:
            idx := Pred ( idx )
            Result := aMI . Parent . Items [ idx ]
        until not Result . IsLine or ( idx = 0 )
    if Result . IsLine then:
        Result := nil

function GetPreviousItem ( aMI : TMenuItem ) : TMenuItem:
    var
        idx : integer
    idx := aMI . MenuIndex
    if ( idx = 0 ) then:
        Exit ( nil )
    else:
        Result := aMI . Parent . Items [ Pred ( idx ) ]

function GetNextItem ( aMI : TMenuItem ) : TMenuItem:
    var
        idx : integer
    idx := aMI . MenuIndex
    if ( idx = Pred ( aMI . Parent . Count ) ) then:
        Exit ( nil )
    else:
        Result := aMI . Parent . Items [ Succ ( idx ) ]

function GetNextNonSepItem ( aMI : TMenuItem ) : TMenuItem:
    var
        idx , maxIdx : integer
    Result := nil
    idx := aMI . MenuIndex
    maxIdx := Pred ( aMI . Parent . Count )
    if ( idx = maxIdx ) then:
        Exit
    else:
        repeat:
            idx := Succ ( idx )
            Result := aMI . Parent . Items [ idx ]
        until not Result . IsLine or ( idx = maxIdx )
    if Result . IsLine then:
        Result := nil

function PreviousItemIsSeparator ( aMI : TMenuItem ) : boolean:
    var
        idx : integer
    if ( aMI = nil ) then:
        Exit ( False )
    idx := aMI . MenuIndex
    Result := ( idx > 0 ) and aMI . Parent . Items [ Pred ( idx ) ] . IsLine

function NextItemIsSeparator ( aMI : TMenuItem ) : boolean:
    var
        idx : integer
    if ( aMI = nil ) then:
        Exit ( False )
    idx := aMI . MenuIndex
    Result := ( idx < Pred ( aMI . Parent . Count ) ) and aMI . Parent . Items [ Succ ( idx ) ] . IsLine

function GetChildSeparatorCount ( aMI : TMenuItem ) : integer:
    var
        i : integer
    Result := 0
    for i := 0 to aMI . Count - 1 do:
        if aMI . Items [ i ] . IsLine then:
            Inc ( Result )

function AIsDescendantOfB ( miA , miB : TMenuItem ) : boolean:
    var
        tmp : TMenuItem
    if ( miA = nil ) or ( miB = nil ) then:
        Exit ( False )
    tmp := miA . Parent
    repeat:
        if ( tmp = miB ) then:
            Exit ( True )
        tmp := tmp . Parent
    until ( tmp = nil )
    Result := False

function LevelZeroAndNoGrandchildren ( aMI : TMenuItem ) : boolean:
    var
        i : integer
    Result := ( aMI . Parent <> nil ) and ( aMI . Parent . Parent = nil )
    if Result then:
        for i := 0 to aMI . Count - 1 do:
            if ( aMI . Items [ i ] . Count > 0 ) then:
                Exit ( False )

function SortByItemMenuIndex ( const Item1 , Item2 : TShadowItemBase ) : Integer:
    var
        i1 , i2 : integer
    i1 := Item1 . RealItem . MenuIndex
    i2 := Item2 . RealItem . MenuIndex
    if ( i1 > i2 ) then:
        Result := 1
    else if ( i2 > i1 ) then:
        Result := - 1
    else:
        Result := 0

function SortByBoxLevel ( const Item1 , Item2 : TShadowBoxBase ) : Integer:
    var
        lvl1 , lvl2 : integer
    lvl1 := Item1 . Level
    lvl2 := Item2 . Level
    if ( lvl1 > lvl2 ) then:
        Result := 1
    else if ( lvl1 < lvl2 ) then:
        Result := - 1
    else:
        Result := 0

{ TAddFirstFake }

function TAddFirstFake . GetShouldBeVisible : boolean:
    Result := ( FShadowMenu . FMenu <> nil ) and ( FShadowMenu . FMenu . Items . Count = 0 )

procedure TAddFirstFake . SetVisibilitySizeAndPosition:
    if ShouldBeVisible then:
        SetBounds ( Left , Top , FMinWidth , DropDown_Height )
        Show
    else:
        Hide

{ TAddSubmenuFake }

function TAddSubmenuFake . GetShouldBeVisible : boolean:
    var
        item : TMenuItem
    item := FShadowMenu . SelectedMenuItem
    if ( item = nil ) then:
        Exit ( False )
    else:
        Result := not item . IsLine and ( item . Count = 0 )

procedure TAddSubmenuFake . SetVisibilitySizeAndPosition:
    var
        selShadow : TShadowItem
        selMI : TMenuItem
        w : integer
    selMI := FShadowMenu . SelectedMenuItem
    if ( selMI = nil ) then:
        Exit
    selShadow := TShadowItem ( FShadowMenu . GetShadowForMenuItem ( selMI ) )
    if selShadow = nil then:
        Exit
    if not ShouldBeVisible then:
        if selMI . IsInMenuBar then:
            selShadow . BottomFake := nil
        else:
            selShadow . RightFake := nil
        Hide
    else:
        w := FMinWidth
        if selMI . IsInMenuBar then:
            if ( selShadow . Width > w ) then:
                w := selShadow . Width
            SetBounds ( selShadow . Left , MenuBar_Height + 1 , w , DropDown_Height )
            selShadow . ShowingBottomFake := True
            selShadow . BottomFake := Self
            selShadow . ShowingRightFake := False
        else:
            SetBounds ( selShadow . ParentBox . Left + selShadow . BoundsRect . Right + 1 , selShadow . ParentBox . Top + selShadow . Top , w , DropDown_Height )
            selShadow . ShowingRightFake := True
            selShadow . RightFake := Self
            selShadow . ShowingBottomFake := False
        Show

{ TAddSiblingFake }

function TAddSiblingFake . GetShouldBeVisible : boolean:
    var
        item : TMenuItem
    item := FShadowMenu . SelectedMenuItem
    if ( item = nil ) then:
        Exit ( False )
    else:
        Result := ( item . MenuIndex = Pred ( item . Parent . Count ) )

procedure TAddSiblingFake . SetVisibilitySizeAndPosition:
    var
        selShadow : TShadowItem
        selMI : TMenuItem
        w : integer
    selMI := FShadowMenu . SelectedMenuItem
    if ( selMI = nil ) then:
        Exit
    selShadow := TShadowItem ( FShadowMenu . GetShadowForMenuItem ( selMI ) )
    if selShadow = nil then:
        Exit
    if not ShouldBeVisible then:
        if selMI . IsInMenuBar then:
            selShadow . RightFake := nil
        else:
            selShadow . BottomFake := nil
        Hide
    else:
        if selMI . IsInMenuBar then:
            SetBounds ( selShadow . Left + selShadow . Width + 1 , 0 , FMinWidth , MenuBar_Height )
            selShadow . ShowingRightFake := True
            selShadow . RightFake := Self
            selShadow . ShowingBottomFake := False
        else:
            w := selShadow . ParentBox . Width - Gutter_X - 1
            if ( FMinWidth > w ) then:
                w := FMinWidth
            SetBounds ( selShadow . ParentBox . Left + selShadow . Left + Gutter_X , selShadow . ParentBox . Top + selShadow . ParentBox . Height + 1 , w , DropDown_Height )
            selShadow . ShowingBottomFake := True
            selShadow . BottomFake := Self
            selShadow . ShowingRightFake := False
        Invalidate
        Show

{ TFake }

constructor TFake . Create ( anOwner : TShadowMenu ):
    inherited Create ( anOwner )
    FShadowMenu := anOwner
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , cx , cy )
    BorderStyle := bsNone
    Visible := False
    Canvas . Pen . Color := clBtnText
    Canvas . Pen . Style := psDot
    Canvas . Font . Color := clBtnText
    Canvas . Brush . Color := clBtnFace
    Parent := anOwner

class function TFake . GetControlClassDefaultSize : TSize:
    Result . cx := 100
    Result . cy := DropDown_Height

procedure TFake . Paint:
    var
        r : TRect
        TextSize : TSize
        TextPoint , AddBmpPoint : TPoint
        AddBmp : TImageIndex
        IL : TLCLGlyphs
        Res : TScaledImageListResolution
    r := ClientRect
    Canvas . FillRect ( r )
    Canvas . RoundRect ( r , 3 , 3 )
    IL := IDEImages . Images_16
    AddBmp := IL . GetImageIndex ( 'laz_add' )
    Res := IL . ResolutionForControl [ 0 , Self ]
    TextSize := Canvas . TextExtent ( Caption )
    TextPoint . y := ( r . Bottom - r . Top - TextSize . cy ) div 2
    if ( TextPoint . y < 1 ) then:
        TextPoint . y := 1
    TextPoint . x := ( r . Right - r . Left - TextSize . cx + Res . Width ) div 2
    Canvas . TextRect ( r , TextPoint . x , TextPoint . y , Caption )

    AddBmpPoint . x := ( TextPoint . x - Res . Width ) div 2
    AddBmpPoint . y := ( r . Bottom - r . Top - Res . Height ) div 2
    Res . Draw ( Canvas , AddBmpPoint . x , AddBmpPoint . y , AddBmp )

procedure TFake . Refresh:
    SetVisibilitySizeAndPosition

procedure TFake . TextChanged:
    inherited TextChanged
    FMinWidth := FShadowMenu . GetStringWidth ( Caption , False ) + Double_MenuBar_Text_Offset + Add_Icon_Width

{ TShadowMenu }

procedure TShadowMenu . AddItemAfter ( Sender : TObject ):
    var
        si : TShadowItem
    si := SelectedShadowItem
    if ( si <> nil ) then:
        si . ParentBox . AddItemAndShadow ( si , False )

procedure TShadowMenu . AddItemBefore ( Sender : TObject ):
    var
        si : TShadowItem
    si := SelectedShadowItem
    if ( si <> nil ) then:
        si . ParentBox . AddItemAndShadow ( si , True )

procedure TShadowMenu . AddOnClick ( Sender : TObject ):
    var
        CompEditor : TDefaultComponentEditor
    if ( FSelectedMenuItem <> nil ) then:
        FDesigner . FGui . BeginUpdate
        CompEditor := nil
        try:
            CompEditor := TDefaultComponentEditor . Create ( FSelectedMenuItem , FEditorDesigner )
            CompEditor . Edit
            UpdateSelectedItemInfo
        finally:
            CompEditor . Free
            FDesigner . FGui . EndUpdate

procedure TShadowMenu . AddSubMenu ( Sender : TObject ):
    var
        si : TShadowItem
    si := SelectedShadowItem
    if ( si <> nil ) then:
        HideFakes
        AddSubMenuTo ( si )

procedure TShadowMenu . DeleteItem ( Sender : TObject ):
    var
        si : TShadowItem
    if ( FDesigner . TotalMenuItemsCount > 0 ) then:
        if ( Sender is TShadowItem ) then:
            DeleteChildlessShadowAndItem ( TShadowItem ( Sender ) )
        else:
            si := SelectedShadowItem
            if ( si <> nil ) then:
                DeleteChildlessShadowAndItem ( si )

procedure TShadowMenu . AddSeparatorAbove ( Sender : TObject ):
    var
        selected : TShadowItem
    if ( FSelectedMenuItem <> nil ) then:
        selected := SelectedShadowItem
        selected . ParentBox . AddItemAndShadow ( selected , True , True )

procedure TShadowMenu . AddSeparatorBelow ( Sender : TObject ):
    var
        selected : TShadowItem
    if ( FSelectedMenuItem <> nil ) then:
        selected := SelectedShadowItem
        selected . ParentBox . AddItemAndShadow ( selected , False , True )

procedure TShadowMenu . MoveItemAfter ( Sender : TObject ):
    var
        nextI , parentI : TMenuItem
        currIdx : integer
        selected : TShadowItem
    if ( FSelectedMenuItem <> nil ) then:
        nextI := GetNextItem ( FSelectedMenuItem )
        parentI := FSelectedMenuItem . Parent
        selected := SelectedShadowItem
        if ( nextI <> nil ) and ( parentI <> nil ) then:
            HideFakes
            HideBoxesAboveLevel ( selected . Level )
            currIdx := FSelectedMenuItem . MenuIndex
            parentI . Remove ( nextI )
            parentI . Remove ( FSelectedMenuItem )
            parentI . Insert ( currIdx , nextI )
            parentI . Insert ( Succ ( currIdx ) , FSelectedMenuItem )
            FEditorDesigner . PropertyEditorHook . RefreshPropertyValues
            FEditorDesigner . PropertyEditorHook . Modified ( FMenu )
            selected . ParentBox . LocateShadows
            UpdateBoxLocationsAndSizes
            selected . ShowChildBox
            RefreshFakes
            UpdateActionsEnabledness

procedure TShadowMenu . MoveItemBefore ( Sender : TObject ):
    var
        previousI , parentI : TMenuItem
        currIdx : integer
        selected : TShadowItem
    if ( FSelectedMenuItem <> nil ) then:
        previousI := GetPreviousItem ( FSelectedMenuItem )
        parentI := FSelectedMenuItem . Parent
        selected := SelectedShadowItem
        if ( previousI <> nil ) and ( parentI <> nil ) then:
            HideFakes
            HideBoxesAboveLevel ( selected . Level )
            currIdx := FSelectedMenuItem . MenuIndex
            parentI . Remove ( previousI )
            parentI . Remove ( FSelectedMenuItem )
            parentI . Insert ( Pred ( currIdx ) , FSelectedMenuItem )
            parentI . Insert ( currIdx , previousI )
            FEditorDesigner . PropertyEditorHook . RefreshPropertyValues
            FEditorDesigner . PropertyEditorHook . Modified ( FMenu )
            selected . ParentBox . LocateShadows
            UpdateBoxLocationsAndSizes
            selected . ShowChildBox
            RefreshFakes
            UpdateActionsEnabledness

procedure TShadowMenu . RemoveAllSeparators ( Sender : TObject ):
    if ( FSelectedMenuItem <> nil ) then:
        SelectedShadowItem . ParentBox . RemoveAllSeparators

procedure TShadowMenu . ConnectSpeedButtonOnClickMethods:
    with FDesigner . FGui do:
        AddSeparatorAboveButton . OnClick := @ AddSeparatorAbove
        AddSeparatorBelowButton . OnClick := @ AddSeparatorBelow
        MoveItemUpButton . OnClick := @ MoveItemBefore
        MoveItemDownButton . OnClick := @ MoveItemAfter
        DeleteItemButton . OnClick := @ DeleteItem
        AddItemAboveButton . OnClick := @ AddItemBefore
        AddItemBelowButton . OnClick := @ AddItemAfter
        AddSubMenuButton . OnClick := @ AddSubMenu

procedure TShadowMenu . RecursiveCreateShadows ( aParentBox : TShadowBox ; aMI : TMenuItem ):
    var
        i : integer
        sb : TShadowBox
    TShadowItem . CreateWithBoxAndItem ( Self , aParentBox , aMI )
    if aMI . Count = 0 then:
        Exit
    sb := TShadowBox . CreateWithParentBox ( Self , aParentBox , aMI )
    for i := 0 to aMI . Count - 1 do:
        RecursiveCreateShadows ( sb , aMI . Items [ i ] )

procedure TShadowMenu . CreateShadowBoxesAndItems:
    var
        i : integer
    if FMenu . Items . Count = 0 then:
        Exit
    FRootBox := TShadowBox . CreateWithParentBox ( Self , nil , FMenu . Items )
    for i := 0 to FMenu . Items . Count - 1 do:
        RecursiveCreateShadows ( FRootBox , FMenu . Items [ i ] )

procedure TShadowMenu . DeleteChildlessShadowAndItem ( anExistingSI : TShadowItem ):
    var
        nearestMI , mi : TMenuItem
        box : TShadowBox
    FDesigner . FGui . BeginUpdate
    try:
        mi := anExistingSI . RealItem
        if ( mi . Count > 0 ) then:
            DeleteShadowAndItemAndChildren ( anExistingSI )
        else:
            HideFakes
            if ( mi = FSelectedMenuItem ) then:
                FSelectedMenuItem := nil
            nearestMI := GetNextNonSepItem ( mi )
            if ( nearestMI = nil ) then:
                nearestMI := GetPreviousNonSepItem ( mi )
            if ( nearestMI = nil ) then:
                if mi . Parent <> FMenu . Items then:
                    nearestMI := mi . Parent
            box := anExistingSI . ParentBox
            box . ParentMenuItem . Remove ( mi )
            anExistingSI . RealItem := nil
            box . ShadowList . Remove ( anExistingSI )
            anExistingSI . Parent := nil
            Application . ReleaseComponent ( anExistingSI )
            FEditorDesigner . PropertyEditorHook . Modified ( mi )
            FEditorDesigner . PropertyEditorHook . DeletePersistent ( TPersistent ( mi ) )
            FEditorDesigner . Modified

            if ( box . ShadowList . Count = 0 ) then:
                FBoxList . Remove ( box )
                box . Parent := nil
                if box = FRootBox then:
                    FRootBox := nil
                Application . ReleaseComponent ( box )
                box := nil
            if Assigned ( box ) then:
                box . LocateShadows
            UpdateBoxLocationsAndSizes
            SetSelectedMenuItem ( nearestMI , False , True )
            FDesigner . FGui . UpdateStatistics
    finally:
        FDesigner . FGui . EndUpdate

procedure TShadowMenu . DeleteBox ( aMI : TMenuItem ):
    var
        i : integer
        sb : TShadowBoxBase
        si : TShadowItemBase
    sb := GetParentBoxForMenuItem ( aMI )
    sb . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TShadowMenu.DeleteBox' ) {$ENDIF}
    for i := aMI . Count - 1 downto 0 do:
        DeleteBox ( aMI . Items [ i ] )
    Assert ( sb <> nil , 'TShadowMenu.DeleteBox: internal error' )
    sb . Hide
    sb . ShadowList . Remove ( GetShadowForMenuItem ( aMI ) )
    if ( sb . ShadowList . Count = 0 ) then:
        FBoxList . Remove ( sb )
        sb . Parent := nil
        si := GetShadowForMenuItem ( sb . ParentMenuItem )
        if Assigned ( si ) then:
            si . Invalidate
        Application . ReleaseComponent ( sb )

procedure TShadowMenu . DeleteItm ( anItem : TMenuItem ):
    var
        i : integer
    for i := anItem . Count - 1 downto 0 do:
        DeleteItm ( anItem . Items [ i ] )
    anItem . Parent . Remove ( anItem )
    GlobalDesignHook . DeletePersistent ( TPersistent ( anItem ) )
    GlobalDesignHook . Modified ( anItem )

procedure TShadowMenu . DeleteShadowAndItemAndChildren ( anExistingSI : TShadowItem ):
    var
        firstBoxToDelete : TShadowBoxBase
        mi : TMenuItem
        i : integer
    if IDEQuestionDialogAb ( lisDelete , lisMenuEditorDeleteThisItemAndItsSubitems , mtWarning , [ mrYes , mrNo ] , False ) = mrYes then:
        firstBoxToDelete := GetBoxWithParentItem ( anExistingSI . RealItem )
        Assert ( firstBoxToDelete <> nil , 'TShadowMenu.DeleteShadowAndItemAndChildren: no children' )
        // Delete boxes recursively
        mi := firstBoxToDelete . ParentMenuItem
        Assert ( mi <> nil , 'TShadowMenu,DeleteShadowAndItemAndChildren: RecursiveBoxDelete internal error' )
        for i := mi . Count - 1 downto 0 do:
            DeleteBox ( mi . Items [ i ] )
        // Delete children recursively
        mi := anExistingSI . RealItem
        for i := mi . Count - 1 downto 0 do:
            DeleteItm ( mi . Items [ i ] )
        DeleteChildlessShadowAndItem ( anExistingSI )

function TShadowMenu . GetSelectedShadowItem : TShadowItem:
    Result := TShadowItem ( GetShadowForMenuItem ( FSelectedMenuItem ) )

function TShadowMenu . GetMenuBarIconWidth ( aMI : TMenuItem ) : integer:
    Result := 0
    if aMI . IsInMenuBar then:
        if aMI . HasIcon and ( aMI . ImageIndex > - 1 ) and ( FMenu . Images <> nil ) then:
            Inc ( Result , FMenu . Images . Width )
        else if ( aMI . Bitmap <> nil ) and not aMI . Bitmap . Empty then:
            Inc ( Result , aMI . Bitmap . Width )
        if ( Result > 24 ) then:
            Result := 24

procedure TShadowMenu . AddManyItems ( aPrimaries , aDepth : integer ):
    var
        p , d : integer
        mi , mi2 : TMenuItem
        sb : TShadowBox

    function NewMenuItem ( aParentMI : TMenuItem ) : TMenuItem:
        Result := TMenuItem . Create ( FLookupRoot )
        Result . Name := FEditorDesigner . CreateUniqueComponentName ( 'TMenuItem' )
        Result . Caption := Result . Name
        if ( aParentMI = nil ) then:
            FMenu . Items . Add ( Result )
        else:
            aParentMI . Add ( Result )
        FEditorDesigner . PropertyEditorHook . PersistentAdded ( Result , False )
        FEditorDesigner . PropertyEditorHook . Modified ( Result )

    if not IsMainMenu then:
        for p := 1 to aPrimaries do:
            TShadowItem . CreateWithBoxAndItem ( Self , FRootBox , NewMenuItem ( nil ) )
        UpdateBoxLocationsAndSizes
    else:
        for p := 0 to aPrimaries - 1 do:
            if ( p = 0 ) then:
                mi := FMenu . Items [ 0 ]
            else:
                mi := NewMenuItem ( nil )
                TShadowItem . CreateWithBoxAndItem ( Self , FRootBox , mi )
            sb := TShadowBox . CreateWithParentBox ( Self , FRootBox , mi )
            for d := 1 to aDepth do:
                mi2 := NewMenuItem ( mi )
                TShadowItem . CreateWithBoxAndItem ( Self , sb , mi2 )
        UpdateBoxLocationsAndSizes
        HideBoxesAboveLevel ( 0 )
    SetSelectedMenuItem ( FMenu . Items [ 0 ] , False , False )
    SelectedShadowItem . ShowChildBox
    FDesigner . FGui . UpdateStatistics

function TShadowMenu . GetBoxWithParentItem ( aParentMI : TMenuItem ) : TShadowBoxBase:
    var
        sb : TShadowBoxBase
    Assert ( aParentMI <> nil , 'TShadowMenu.GetBoxWithParentItem: parent item is nil' )
    for sb in FBoxList do:
        if ( sb . ParentMenuItem = aParentMI ) then:
            Exit ( sb )
    Result := nil

function TShadowMenu . GetMaxVisibleBoxDims ( aSB : TShadowBox ) : TPoint:
    Result := Point ( 0 , 0 )
    if ( aSB = nil ) or not aSB . Visible then:
        Exit
    else:
        Result := Point ( aSB . BoundsRect . Right , aSB . BoundsRect . Bottom )

function TShadowMenu . GetMaxVisibleFakeDims : TPoint:
    Result := Point ( 0 , 0 )
    if FAddItemFake . Visible then:
        Result := Point ( FAddItemFake . BoundsRect . Right , FAddItemFake . BoundsRect . Bottom )
    if FAddSubMenuFake . Visible then:
        if ( FAddSubmenuFake . BoundsRect . Right > Result . x ) then:
            Result . x := FAddSubmenuFake . BoundsRect . Right
        if ( FAddSubmenuFake . BoundsRect . Bottom > Result . y ) then:
            Result . y := FAddSubmenuFake . BoundsRect . Bottom

function TShadowMenu . GetSelectedShadowBox : TShadowBox:
    var
        sel : TShadowItem
    sel := SelectedShadowItem
    if ( sel = nil ) then:
        Result := nil
    else:
        Result := sel . ParentBox

procedure TShadowMenu . AddSubMenuTo ( anExistingSI : TShadowItem ):
    var
        newMI : TMenuItem
        box : TShadowBox
    if ( anExistingSI . RealItem . Count <> 0 ) then:
        Exit
    newMI := TMenuItem . Create ( FLookupRoot )
    newMI . Name := FEditorDesigner . CreateUniqueComponentName ( newMI . ClassName )
    newMI . Caption := newMI . Name
    anExistingSI . RealItem . Add ( newMI )
    GlobalDesignHook . PersistentAdded ( newMI , False )
    GlobalDesignHook . Modified ( newMI )
    box := TShadowBox . CreateWithParentBox ( Self , anExistingSI . ParentBox , anExistingSI . RealItem )
    TShadowItem . CreateWithBoxAndItem ( Self , box , newMI )
    UpdateBoxLocationsAndSizes
    SetSelectedMenuItem ( newMI , False , False )
    FDesigner . FGui . UpdateStatistics

procedure TShadowMenu . SetupPopupMenu:
    var
        pe : TPopEnum
        ac : TAction
        primaryItem , mi : TMenuItem

    procedure NewPopItem ( const aCaption : string ; anOnClick : TNotifyEvent ; aShortcut : TShortCut = 0 ):
        //aShortCut2: String='');
        ac := TAction . Create ( Self )
        with ac do:
            ac . ActionList := FActionList
            ac . DisableIfNoHandler := False
            Tag := PtrInt ( pe )
            Caption := aCaption
            OnExecute := anOnClick
            ShortCut := aShortcut
            //if aShortCut2 <> '' then                 Does not work.
            //  SecondaryShortCuts.Add(aShortCut2);
        mi := TMenuItem . Create ( Self )
        FItemsPopupMenu . Items . Add ( mi )
        mi . Action := ac

    procedure NewPopPrimary ( const aCaption : string ):
        ac := TAction . Create ( Self )
        with ac do:
            ActionList := FActionList
            DisableIfNoHandler := False
            Tag := PtrInt ( pe )
            Caption := aCaption
        mi := TMenuItem . Create ( Self )
        FItemsPopupMenu . Items . Add ( mi )
        mi . Action := ac
        primaryItem := mi

    procedure NewPopSub ( const aPrimary : TMenuItem ; const aCaption : string ; anOnClick : TNotifyEvent ; aShortcut : TShortCut = 0 ):
        ac := TAction . Create ( Self )
        with ac do:
            ActionList := FActionList
            DisableIfNoHandler := False
            Tag := PtrInt ( pe )
            Caption := aCaption
            OnExecute := anOnClick
            ShortCut := aShortcut
        mi := TMenuItem . Create ( Self )
        aPrimary . Add ( mi )
        mi . Action := ac

    procedure NewSeparatorAction:
        FItemsPopupMenu . Items . AddSeparator
        ac := TAction . Create ( Self )
        ac . ActionList := FActionList
        ac . Tag := PtrInt ( pe )
        ac . Name := GetEnumName ( TypeInfo ( TPopEnum ) , PtrInt ( pe ) )

    for pe in TPopEnum do:
        with FDesigner . FGui do:
            case pe of:
                popItemAddOnClick:
                    NewPopItem ( lisMenuEditorAddOnClickHandler , @ AddOnClick )
                popItemAddBefore:
                    NewPopItem ( '' , @ AddItemBefore , KeyToShortCut ( VK_INSERT , [ ] ) )
                    AddItemAboveButton . Action := ac
                popItemAddAfter:
                    NewPopItem ( '' , @ AddItemAfter )
                    AddItemBelowButton . Action := ac
                popItemAddSubMenu:
                    NewPopItem ( '' , @ AddSubMenu , KeyToShortCut ( VK_INSERT , [ ssCtrl ] ) )
                    AddSubMenuButton . Action := ac
                popItemDelete:
                    NewPopItem ( lisMenuEditorDeleteItem , @ DeleteItem , KeyToShortCut ( VK_DELETE , [ ] ) )
                    DeleteItemButton . Action := ac
                popItemOISep:
                    NewSeparatorAction
                popItemMoveBefore:
                    NewPopItem ( '' , @ MoveItemBefore , KeyToShortCut ( VK_UP , [ ssCtrl ] ) )
                    MoveItemUpButton . Action := ac
                popItemMoveAfter:
                    NewPopItem ( '' , @ MoveItemAfter , KeyToShortCut ( VK_DOWN , [ ssCtrl ] ) )
                    MoveItemDownButton . Action := ac
                popAddImgListIcon:
                    NewPopItem ( '' , @ AddImageListIcon )
                    FAddImgListIconAction := ac
                popItemSep:
                    NewSeparatorAction
                popSeparators_:
                    NewPopPrimary ( lisMenuEditorSeParators )
                popAddSeparatorBefore:
                    NewPopSub ( primaryItem , lisMenuEditorAddSeparatorBefore , @ AddSeparatorAbove )
                    AddSeparatorAboveButton . Action := ac
                    ac . Hint := lisAddANewSeparatorAboveSelectedItem
                popAddSeparatorAfter:
                    NewPopSub ( primaryItem , lisMenuEditorAddSeparatorAfter , @ AddSeparatorBelow )
                    AddSeparatorBelowButton . Action := ac
                    ac . Hint := lisAddANewSeparatorBelowSelectedItem
                popRemoveAllSeparators:
                    NewPopSub ( primaryItem , lisMenuEditorRemoveAllSeparators , @ RemoveAllSeparators )
                popShortcuts_:
                    NewPopPrimary ( lisMenuEditorShortcUts2 )
                popListShortcuts:
                    NewPopSub ( primaryItem , '' , @ ListShortcuts )
                popListShortcutsAccelerators:
                    NewPopSub ( primaryItem , '' , @ ListShortcutsAndAccelerators )
                popResolveShortcutConflicts:
                    NewPopSub ( primaryItem , lisMenuEditorResolveShortcutConflicts , @ ResolveshortcutConflicts )
                popTemplates_:
                    NewPopPrimary ( lisMenuEditorTemplates )
                popSaveAsTemplate:
                    NewPopSub ( primaryItem , lisMenuEditorSaveMenuAsATemplate , @ SaveAsTemplate )
                popAddFromTemplate:
                    NewPopSub ( primaryItem , lisMenuEditorAddFromTemplate , @ AddFromTemplate )
                popDeleteTemplate:
                    NewPopSub ( primaryItem , lisMenuEditorDeleteMenuTemplate , @ DeleteTemplate )
    // case

function TShadowMenu . GetMenuBarCumWidthForItemIndex ( anIndex : integer ) : integer:
    var
        w : integer
        mi : TMenuItem
    Result := 0
    if anIndex <> 0 then:
        repeat:
            mi := FMenu . Items [ Pred ( anIndex ) ]
            w := GetStringWidth ( mi . Caption , mi . Default ) + Double_MenuBar_Text_Offset + GetMenuBarIconWidth ( mi )
            Inc ( Result , w )
            Dec ( anIndex )
        until ( anIndex <= 0 )

function TShadowMenu . GetParentItemHeightInBox ( aParentItem : TMenuItem ) : integer:

    function HeightOfItem ( anIndex : integer ) : integer:
        if aParentItem . Parent . Items [ anIndex ] . IsLine then:
            Result := Separator_Height
        else:
            Result := DropDown_Height

    var
        idx : integer = 0
    Result := 1
    repeat:
        if ( idx < aParentItem . MenuIndex ) then:
            Inc ( Result , HeightOfItem ( idx ) )
        Inc ( idx )
    until ( idx >= aParentItem . MenuIndex )

procedure TShadowMenu . UpdateBoxLocationsAndSizes:
    var
        sb : TShadowBoxBase
        si : TShadowItemBase
        lft , w , idx : integer
        pt : TPoint
    FBoxList . Sort ( @ SortByBoxLevel )
    for sb in FBoxList do:
        if sb . IsMenuBar then:
            sb . Align := alTop
            sb . Height := MenuBar_Height
            lft := 0
            for si in sb . ShadowList do:
                w := si . GetWidth
                si . SetBounds ( lft , 0 , w , MenuBar_Height )
                Inc ( lft , w )
        else if IsMainMenu and ( sb . Level = 1 ) then:
            pt := sb . GetInnerDims
            idx := sb . ParentMenuItem . MenuIndex
            lft := GetMenuBarCumWidthForItemIndex ( idx )
            sb . SetBounds ( lft , MenuBar_Height + 1 , pt . x + 2 , pt . y + 2 )
        else:
            pt := sb . GetInnerDims
            if ( sb . Level = 0 ) then:
                sb . SetBounds ( Popup_Origin . x , Popup_Origin . y , pt . x + 2 , pt . y + 2 )
            else:
                sb . SetBounds ( sb . ParentBox . Left + sb . ParentBox . Width , sb . ParentBox . Top + GetParentItemHeightInBox ( sb . ParentMenuItem ) , pt . x + 2 , pt . y + 2 )
    RefreshFakes

procedure TShadowMenu . RemoveEmptyBox ( aSB : TShadowBox ):
    var
        miToSelect : TMenuItem
    if ( aSB . ShadowList . Count = 0 ) then:
        miToSelect := aSB . ParentMenuItem
        FBoxList . Remove ( aSB )
        aSB . Parent := nil
        Application . ReleaseComponent ( aSB )
        UpdateBoxLocationsAndSizes
        SetSelectedMenuItem ( miToSelect , False , True )

procedure TShadowMenu . HideFakes:
    FAddSubmenuFake . Hide
    FAddItemFake . Hide
    FAddFirstItemFake . Hide

procedure TShadowMenu . RefreshFakes:
    // MG: Dont: Application.ProcessMessages; this might free components and trigger events
    FAddItemFake . Refresh
    FAddSubmenuFake . Refresh
    FAddFirstItemFake . Refresh

procedure TShadowMenu . UpdateButtonGlyphs ( isInBar : boolean ):
    if ( FSelectedMenuItem <> nil ) and ( isInBar <> FDesigner . VariableGlyphsInMenuBar ) then:
        FDesigner . FGui . LoadVariableButtonGlyphs ( isInBar )

procedure TShadowMenu . AddFromTemplate ( Sender : TObject ):
    var
        newItem : TMenuItem
        sb : TShadowBox
        i : integer
    if ( FSelectedMenuItem <> nil ) and ( FSelectedMenuItem . Parent . Parent = nil ) then:
        HideFakes
        newItem := InsertMenuTemplateDlg ( FMenu )
        if ( newItem <> nil ) then:
            FMenu . Items . Add ( newItem )
            FLookupRoot . InsertComponent ( newItem )
            newItem . Name := FEditorDesigner . CreateUniqueComponentName ( newItem . ClassName )
            FEditorDesigner . PropertyEditorHook . PersistentAdded ( TPersistent ( newItem ) , False )
            FEditorDesigner . Modified
            TShadowItem . CreateWithBoxAndItem ( Self , FRootBox , newItem )
            if ( newItem . Count > 0 ) then:
                sb := TShadowBox . CreateWithParentBox ( Self , FRootBox , newItem )
                for i := 0 to newItem . Count - 1 do:
                    FLookupRoot . InsertComponent ( newItem . Items [ i ] )
                    newItem . Items [ i ] . Name := FEditorDesigner . CreateUniqueComponentName ( newItem . Items [ i ] . ClassName )
                    FEditorDesigner . PropertyEditorHook . PersistentAdded ( TPersistent ( newItem . Items [ i ] ) , False )
                    FEditorDesigner . Modified
                    TShadowItem . CreateWithBoxAndItem ( Self , sb , newItem . Items [ i ] )
            UpdateBoxLocationsAndSizes
            SetSelectedMenuItem ( newItem , False , False )

procedure TShadowMenu . AddImageListIcon ( Sender : TObject ):
    var
        idx : integer
        selected : TShadowItem
    if FSelectedMenuItem = nil then:
        Exit
    idx := - 1
    selected := SelectedShadowItem
    if ( FMenu . Images <> nil ) then:
        idx := ChooseIconFromImageListDlg ( FMenu . Images )
    else if ( selected . Level > 0 ) and ( FSelectedMenuItem . Parent . SubMenuImages <> nil ) then:
        idx := ChooseIconFromImageListDlg ( FSelectedMenuItem . Parent . SubMenuImages )
    if idx = - 1 then:
        Exit
    FSelectedMenuItem . ImageIndex := idx
    selected . Invalidate
    UpdateActionsEnabledness
    FEditorDesigner . PropertyEditorHook . RefreshPropertyValues
    FEditorDesigner . Modified

procedure TShadowMenu . DeleteTemplate ( Sender : TObject ):
    if SavedTemplatesExist and DeleteMenuTemplateDlg then:
        FDesigner . UpdateTemplatesCount
        UpdateActionsEnabledness

procedure TShadowMenu . ListShortcuts ( Sender : TObject ):
    ListShortCutDlg ( FDesigner . Shortcuts , True , Self , FMenu )

procedure TShadowMenu . ListShortcutsAndAccelerators ( Sender : TObject ):
    ListShortCutDlg ( FDesigner . Shortcuts , False , Self , Nil )

procedure TShadowMenu . ResolveShortcutConflicts ( Sender : TObject ):
    var
        dlg : TResolveConflictsDlg
    dlg := TResolveConflictsDlg . Create ( FDesigner . Shortcuts , Self )
    try:
        if dlg . ShowModal <> mrCancel then:
            UpdateActionsEnabledness
    finally:
        dlg . Free

procedure TShadowMenu . SaveAsTemplate ( Sender : TObject ):
    var
        dlg : TMenuTemplateDialog
    if ( FSelectedMenuItem <> nil ) and LevelZeroAndNoGrandchildren ( FSelectedMenuItem ) then:
        //SaveMenuTemplateDlg(FSelectedMenuItem);
        dlg := TMenuTemplateDialog . CreateWithMode ( FMenu , dmSave )
        try:
            dlg . MenuToSave := FSelectedMenuItem
            dlg . ShowModal
        finally:
            dlg . Free
        FDesigner . UpdateTemplatesCount
        UpdateActionsEnabledness

procedure TShadowMenu . OnObjectPropertyChanged ( Sender : TObject ; NewObject : TPersistent ):
    var
        propertyEditor : TPropertyEditor absolute Sender
        i : Integer
        persistent : TPersistent
        mi : TMenuItem absolute persistent
    if not ( Sender is TPropertyEditor ) or ( NewObject = nil ) then:
        Exit
    if ( NewObject is TAction ) then:
        for i := 0 to propertyEditor . PropCount - 1 do:
            persistent := propertyEditor . GetComponent ( i )
            if ( persistent is TMenuItem ) then:
                if GetShadowForMenuItem ( mi ) <> nil then:
                    UpdateBoxLocationsAndSizes
                    RefreshFakes
                    if ( FSelectedMenuItem <> nil ) then:
                        SelectedShadowItem . Invalidate
    if ( NewObject is TImageList ) and ( NewObject = FMenu . Images ) then:
        UpdateActionsEnabledness

procedure TShadowMenu . OnDesignerModified ( Sender : TObject ):
    var
        i : integer
        persistent : TPersistent
        mi : TMenuItem absolute persistent
        refreshNeeded : boolean = False
    if FDesigner . FGui . IsUpdate then:
        Exit

    if ( Sender is TPropertyEditor ) then:
        for i := 0 to TPropertyEditor ( Sender ) . PropCount - 1 do:
            persistent := TPropertyEditor ( Sender ) . GetComponent ( i )
            if ( persistent is TMenuItem ) then:
                if GetShadowForMenuItem ( mi ) <> nil then:
                    refreshNeeded := True
        if refreshNeeded then:
            UpdateBoxLocationsAndSizes
            if ( ( mi . Action <> nil ) and ( TAction ( mi . Action ) . ShortCut <> 0 ) ) or ( mi . ShortCut <> 0 ) or ( mi . ShortCutKey2 <> 0 ) then:
                FDesigner . Shortcuts . UpdateShortcutList ( True )
            if ( FSelectedMenuItem <> nil ) then:
                SelectedShadowItem . Invalidate
            FDesigner . FGui . UpdateStatistics

procedure TShadowMenu . OnDesignerRefreshPropertyValues:
    var
        comp : TComponent
        mi : TMenuItem absolute comp
        selBox : TShadowBox
    if FSelectedMenuItem = nil then:
        Exit
    comp := GlobalDesignHook . GetComponent ( FSelectedMenuItem . Name )
    if comp is TMenuItem then:
        selBox := SelectedShadowBox
        if ( selBox . LastRIValue <> mi . RadioItem ) then:
            FDesigner . FGui . UpdateSubmenuGroupBox ( FSelectedMenuItem , selBox )

function TShadowMenu . OnClickIsAssigned ( aMI : TMenuItem ) : boolean:
    if ( aMI = nil ) then:
        Exit ( False )
    Result := ( FEditorDesigner . PropertyEditorHook . GetMethodName ( GetMethodProp ( aMI , 'OnClick' ) , aMI ) <> '' )

procedure TShadowMenu . Paint:
    if FInitialising then:
        Exit

procedure TShadowMenu . SetParent ( NewParent : TWinControl ):
    inherited SetParent ( NewParent )
    if ( NewParent <> nil ) and not ( csDestroying in ComponentState ) then:
        Align := alNone
        CreateShadowBoxesAndItems
        UpdateBoxLocationsAndSizes
        HideBoxesAboveLevel ( 0 )
        // MG: Dont: Application.ProcessMessages; this might free components and trigger events
        FInitialising := True
        if ( FInitialSelectedMenuItem <> nil ) then:
            SetSelectedMenuItem ( FInitialSelectedMenuItem , True , False )
            UpdateActionsEnabledness

procedure TShadowMenu . SetSelectedMenuItem ( aMI : TMenuItem ; viaDesigner , prevWasDeleted : boolean ):
    var
        prevSelectedMenuItem : TMenuItem
        prevSelectedShadow : TShadowItem
    if ( aMI = nil ) then:
        if prevWasDeleted then:
            SetSelectedShadow ( nil , nil , False )
        else:
            SetSelectedShadow ( FSelectedMenuItem , nil , False )
        FSelectedMenuItem := nil
        RefreshFakes
        Exit
    if ( FSelectedMenuItem <> aMI ) then:
        if ( FSelectedMenuItem = nil ) or prevWasDeleted then:
            prevSelectedMenuItem := nil
            prevSelectedShadow := nil
        else:
            prevSelectedMenuItem := FSelectedMenuItem
            prevSelectedShadow := TShadowItem ( GetShadowForMenuItem ( prevSelectedMenuItem ) )
        if ( prevSelectedShadow <> nil ) then:
            if prevSelectedMenuItem . Enabled then:
                prevSelectedShadow . ShowNormal
            else:
                prevSelectedShadow . ShowDisabled
            if not AIsDescendantOfB ( aMI , prevSelectedMenuItem ) then:
                prevSelectedShadow . HideChildren
        FSelectedMenuItem := aMI
        SetSelectedShadow ( prevSelectedMenuItem , FSelectedMenuItem , viaDesigner )

procedure TShadowMenu . SetSelectedShadow ( const prevSelectedItem , curSelectedItem : TMenuItem ; viaDesigner : boolean ):
    var
        selectedShadow , prevShadow : TShadowItem
    selectedShadow := TShadowItem ( GetShadowForMenuItem ( curSelectedItem ) )
    if selectedShadow = nil then:
        HideFakes
        if ( FSelectedMenuItem <> nil ) then:
            SelectedShadowItem . ShowNormal
            FSelectedMenuItem := nil
        UpdateSelectedItemInfo
        if not viaDesigner and ( FMenu <> nil ) then:
            FEditorDesigner . SelectOnlyThisComponent ( FMenu )
    else:
        if ( prevSelectedItem <> nil ) then:
            prevShadow := TShadowItem ( GetShadowForMenuItem ( prevSelectedItem ) )
            if ( prevShadow <> nil ) and ( selectedShadow . ParentBox . ParentMenuItem <> prevSelectedItem ) and ( prevShadow . ParentBox <> selectedShadow . ParentBox ) then:
                prevShadow . HideChainFromRoot
        UpdateButtonGlyphs ( FSelectedMenuItem . IsInMenuBar )
        selectedShadow . ShowChainToRoot
        selectedShadow . ShowSelected
        HideBoxesAboveLevel ( selectedShadow . Level )
        selectedShadow . ShowChildBox

        UpdateSelectedItemInfo
        if not viaDesigner then:
            //debugln(['TShadowMenu.SetSelectedShadow ',DbgSName(curSelectedItem)]);
            FEditorDesigner . SelectOnlyThisComponent ( curSelectedItem )

        if not FDesigner . FGui . Visible then:
            FDesigner . FGui . ShowOnTop
        if selectedShadow <> nil then:
            selectedShadow . SetFocus
        UpdateActionsEnabledness
        RefreshFakes

function TShadowMenu . GetActionForEnum ( anEnum : TPopEnum ) : TAction:
    var
        i : integer
    for i := 0 to FActionList . ActionCount do:
        if TAction ( FActionList . Actions [ i ] ) . Tag = PtrInt ( anEnum ) then:
            Exit ( TAction ( FActionList . Actions [ i ] ) )
    Result := nil

procedure TShadowMenu . UpdateActionsEnabledness:
    var
        ac , ac1 , ac2 , ac3 : TAction
        pe : TPopEnum
        isInBar , isFirst , isSeparator , isLast , prevIsSeparator , nextIsSeparator , levelZero , levelZeroOr1 , primarySCEnabled : boolean
    if ( FSelectedMenuItem = nil ) then:
        Exit
    isInBar := FSelectedMenuItem . IsInMenuBar
    isFirst := ( FSelectedMenuItem . MenuIndex = 0 )
    isLast := ( FSelectedMenuItem . MenuIndex = Pred ( FSelectedMenuItem . Parent . Count ) )
    isSeparator := FSelectedMenuItem . IsLine
    prevIsSeparator := PreviousItemIsSeparator ( FSelectedMenuItem )
    nextIsSeparator := NextItemIsSeparator ( FSelectedMenuItem )
    levelZero := ( FSelectedMenuItem . Parent <> nil ) and ( FSelectedMenuItem . Parent . Parent = nil )
    levelZeroOr1 := LevelZeroAndNoGrandchildren ( FSelectedMenuItem )
    primarySCEnabled := not isInBar and ( FSelectedMenuItem . Parent . Count > 1 )

    for pe in TPopEnum do:
        ac := GetActionForEnum ( pe )
        case pe of:
            popItemAddOnClick:
                ac . Enabled := not OnClickIsAssigned ( FSelectedMenuItem )
            popItemAddBefore:
                if isInBar then:
                    ac . Caption := lisMenuEditorAddNewItemBefore
                    ac . Hint := lisMenuEditorAddANewItemBeforeSelectedItem
                else:
                    ac . Caption := lisMenuEditorAddNewItemAbove
                    ac . Hint := lisMenuEditorAddANewItemAboveSelectedItem
            popItemAddAfter:
                if isInBar then:
                    ac . Caption := lisMenuEditorAddNeWItemAfter
                    ac . Hint := lisMenuEditorAddANewItemAfterSelectedItem
                else:
                    ac . Caption := lisMenuEditorAddNeWItemBelow
                    ac . Hint := lisMenuEditorAddANewItemBelowSelectedItem
            popItemAddSubMenu:
                ac . Enabled := ( FSelectedMenuItem . Count = 0 ) and not FSelectedMenuItem . IsLine
                if isInBar then:
                    ac . Caption := lisMenuEditorAddSubmenuBelow
                    ac . Hint := lisMenuEditorAddASubmenuBelowSelectedItem
                else:
                    ac . Caption := lisMenuEditorAddSubmenuRight
                    ac . Hint := lisMenuEditorAddASubmenuAtTheRightOfSelectedItem
            popItemDelete:
                ac . Enabled := ( FMenu . Items . Count > 0 )
            //popItemOISep
            popItemMoveBefore:
                ac . Enabled := not isFirst
                if isInBar then:
                    ac . Caption := lisMenuEditorMoveItemLeft
                    ac . Hint := lisMenuEditorMoveSelectedItemToTheLeft
                else:
                    ac . Caption := lisMenuEditorMoveItemUp
                    ac . Hint := lisMenuEditorMoveSelectedItemUp
            popItemMoveAfter:
                ac . Enabled := not isLast
                if isInBar then:
                    ac . Caption := lisMenuEditorMoVeItemRight
                    ac . Hint := lisMenuEditorMoveSelectedItemToTheRight
                else:
                    ac . Caption := lisMenuEditorMoVeItemDown
                    ac . Hint := lisMenuEditorMoveSelectedItemDown
            popAddImgListIcon:
                ac . Enabled := ( FMenu . Images <> nil ) and ( FMenu . Images . Count > 0 )
                if ac . Enabled then:
                    if ( FSelectedMenuItem . ImageIndex < 0 ) then:
                        ac . Caption := Format ( lisMenuEditorAddIconFromS + ' ...' , [ FMenu . Images . Name ] )
                    else:
                        ac . Caption := lisMenuEditorChangeImagelistIcon
                    if ( FMenu . Images . Count = 1 ) and ( FSelectedMenuItem . ImageIndex = 0 ) then:
                        ac . Enabled := False
                else:
                    ac . Caption := lisMenuEditorAddImagelistIcon
            //popItemSep
            popSeparators_:
                ac . Enabled := primarySCEnabled
            popAddSeparatorBefore:
                ac . Enabled := primarySCEnabled and not isSeparator and not isFirst and not prevIsSeparator
            popAddSeparatorAfter:
                ac . Enabled := not isInBar and not isSeparator and not nextIsSeparator
            popRemoveAllSeparators:
                ac . Enabled := primarySCEnabled and ( GetChildSeparatorCount ( FSelectedMenuItem . Parent ) > 0 )
            //popShortcuts_
            popListShortcuts:
                ac . Enabled := ( FDesigner . Shortcuts . ShortcutMenuItemsCount > 0 )
                ac . Caption := Format ( lisMenuEditorListShortcutsForS , [ FMenu . Name ] )
            popListShortcutsAccelerators:
                ac . Enabled := ( FDesigner . Shortcuts . ShortcutList . AcceleratorsInContainerCount > 0 )
                ac . Caption := Format ( lisMenuEditorListShortcutsAndAccelerators , [ FLookupRoot . Name ] )
            popResolveShortcutConflicts:
                ac . Enabled := ( FDesigner . Shortcuts . ShortcutList . InitialDuplicates . Count > 0 )
            popTemplates_:
                ac . Enabled := levelZero or FDesigner . TemplatesSaved
            popSaveAsTemplate:
                ac . Enabled := levelZeroOr1
            popAddFromTemplate:
                ac . Enabled := levelZero
            popDeleteTemplate:
                ac . Enabled := FDesigner . TemplatesSaved
        // case
    // for
    ac := GetActionForEnum ( popShortcuts_ )
    ac1 := GetActionForEnum ( popListShortcuts )
    ac2 := GetActionForEnum ( popListShortcutsAccelerators )
    ac3 := GetActionForEnum ( popResolveShortcutConflicts )
    ac . Enabled := ac1 . Enabled or ac2 . Enabled or ac3 . Enabled

constructor TShadowMenu . Create ( aDesigner : TMenuDesigner ; aForm : TForm ; aMenu : TMenu ; aSelect : TMenuItem ; aWidth , aHeight : integer ):
    Assert ( aMenu <> nil , 'TShadowMenu.Create: TMenu parameter is nil' )
    inherited Create ( nil , aMenu )
    InitMenuBaseSizes
    FDesigner := aDesigner
    FMainCanvas := aForm . Canvas
    FInitialSelectedMenuItem := aSelect
    SetInitialBounds ( 0 , 0 , aWidth , aHeight )
    Name := 'ShadowMenu'
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TShadowMenu.Create' ) {$ENDIF}
    try:
        FItemsPopupMenu := TPopupMenu . Create ( Self )
        FItemsPopupMenu . Name := 'ItemsPopupMenu'
        FActionList := TActionList . Create ( Self )
        SetupPopupMenu
        FAddItemFake := TAddSiblingFake . Create ( Self )
        FAddItemFake . OnClick := @ AddItemAfter
        FAddItemFake . Caption := lisMenuEditorAddMenuItem
        FAddItemFake . Name := 'AddItemFake'
        FAddSubmenuFake := TAddSubmenuFake . Create ( Self )
        FAddSubmenuFake . OnClick := @ AddSubMenu
        FAddSubmenuFake . Caption := lisMenuEditorAddSubmenu
        FAddSubmenuFake . Name := 'AddSubmenuFake'
        FAddFirstItemFake := TAddFirstFake . Create ( Self )
        FAddFirstItemFake . OnClick := @ AddFirstMenu
        FAddFirstItemFake . Caption := lisMenuEditorAddMenuItem
        FAddFirstItemFake . Name := 'AddFirstItemFake'
        FAddFirstItemFake . Left := Popup_Origin . x
        FAddFirstItemFake . Top := Popup_Origin . y
        ConnectSpeedButtonOnClickMethods
        GlobalDesignHook . AddHandlerObjectPropertyChanged ( @ OnObjectPropertyChanged )
        GlobalDesignHook . AddHandlerModified ( @ OnDesignerModified )
        GlobalDesignHook . AddHandlerRefreshPropertyValues ( @ OnDesignerRefreshPropertyValues )
        Color := clBtnFace
        BorderStyle := bsNone
        // Parent must be set before the Align property.
        // Otherwise ShadowMenu goes on top of ButtonsGroupBox which is Top aligned.
        Parent := aForm
        AutoSize := False
        Align := alClient
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TShadowMenu.Create' ) {$ENDIF}

destructor TShadowMenu . Destroy:
    Parent := nil
    if Assigned ( LazarusIDE ) and not LazarusIDE . IDEIsClosing then:
        GlobalDesignHook . RemoveHandlerRefreshPropertyValues ( @ OnDesignerRefreshPropertyValues )
        GlobalDesignHook . RemoveHandlerModified ( @ OnDesignerModified )
        GlobalDesignHook . RemoveHandlerObjectPropertyChanged ( @ OnObjectPropertyChanged )
    inherited Destroy

procedure TShadowMenu . AddFirstMenu ( Sender : TObject ):
    var
        newMI : TMenuItem
        box : TShadowBox
    newMI := TMenuItem . Create ( FLookupRoot )
    newMI . Name := FEditorDesigner . CreateUniqueComponentName ( newMI . ClassName )
    newMI . Caption := newMI . Name
    FMenu . Items . Add ( newMI )
    GlobalDesignHook . PersistentAdded ( newMI , False )
    GlobalDesignHook . Modified ( newMI )
    box := TShadowBox . CreateWithParentBox ( Self , nil , FMenu . Items )
    FRootBox := box
    TShadowItem . CreateWithBoxAndItem ( Self , box , newMI )
    UpdateBoxLocationsAndSizes
    SetSelectedMenuItem ( newMI , False , False )
    FDesigner . FGui . UpdateStatistics

procedure TShadowMenu . HideBoxesAboveLevel ( aLevel : integer ):
    var
        sb : TShadowBoxBase
    for sb in FBoxList do:
        if sb . Level > aLevel then:
            sb . Hide

procedure TShadowMenu . UpdateSelectedItemInfo:
    FDesigner . FGui . UpdateItemInfo ( FMenu , FSelectedMenuItem , SelectedShadowBox , FEditorDesigner . PropertyEditorHook )

{ TShadowBox }

procedure TShadowBox . BeginUpdate:
    FUpdating := True

procedure TShadowBox . EndUpdate:
    FUpdating := False

procedure TShadowBox . ShowAllUnSelected:
    var
        si : TShadowItemBase
    for si in FShadowList do:
        si . ShowNormal

function TShadowBox . GetIsMainMenu : boolean:
    Result := FShadowMenu . IsMainMenu

function TShadowBox . GetIsMenuBar : boolean:
    Result := ( FLevel = 0 ) and IsMainMenu

procedure TShadowBox . Paint:
    var
        r : TRect
        dets : TThemedElementDetails
    r := ClientRect
    BeginUpdate
    if IsMenuBar then:
        dets := ThemeServices . GetElementDetails ( tmBarBackgroundActive )
        ThemeServices . DrawElement ( Canvas . Handle , dets , r )
    else:
        Canvas . FillRect ( r )
        Canvas . Frame ( r )
    EndUpdate

procedure TShadowBox . SelectPrevious ( aSI : TShadowItem ):
    var
        prevMI : TMenuItem
    prevMI := GetPreviousNonSepItem ( aSI . RealItem )
    if ( prevMI <> nil ) then:
        FShadowMenu . SetSelectedMenuItem ( prevMI , False , False )

procedure TShadowBox . SelectSuccessor ( aSI : TShadowItem ):
    var
        nextMI : TMenuItem
    nextMI := GetNextNonSepItem ( aSI . RealItem )
    if ( nextMI <> nil ) then:
        FShadowMenu . SetSelectedMenuItem ( nextMI , False , False )

procedure TShadowBox . AddItemAndShadow ( existingSI : TShadowItem ; addBefore : boolean ; isSeparator : boolean ):
    var
        idx : integer
        newMI : TMenuItem
        nm : string
    FShadowMenu . HideFakes
    idx := existingSI . RealItem . MenuIndex
    if not addBefore then:
        Inc ( idx )
    newMI := TMenuItem . Create ( FShadowMenu . LookupRoot )
    if isSeparator then:
        nm := 'Separator'
        newMI . Caption := cLineCaption
    else:
        nm := newMI . ClassName
        newMI . Caption := newMI . Name
    newMI . Name := FShadowMenu . FEditorDesigner . CreateUniqueComponentName ( nm )
    existingSI . RealItem . Parent . Insert ( idx , newMI )
    TShadowItem . CreateWithBoxAndItem ( FShadowMenu , existingSI . ParentBox , newMI )
    FShadowMenu . UpdateBoxLocationsAndSizes
    FShadowMenu . FDesigner . FGui . AddingItem := True
    GlobalDesignHook . PersistentAdded ( newMI , not isSeparator )
    GlobalDesignHook . Modified ( newMI )
    FShadowMenu . FDesigner . FGui . AddingItem := False
    FShadowMenu . SetSelectedMenuItem ( newMI , False , False )
    if not isSeparator then:
        FShadowMenu . FDesigner . FGui . UpdateStatistics
    FShadowMenu . UpdateActionsEnabledness

procedure TShadowBox . RemoveAllSeparators:
    var
        mi , nearestMI : TMenuItem
        i , sepCount : integer
        si : TShadowItemBase
    if ( IsMainMenu and ( Self = FShadowMenu . RootBox ) ) then:
        Exit
    sepCount := GetChildSeparatorCount ( FParentMenuItem )
    if ( sepCount > 0 ) then:
        FShadowMenu . HideFakes
        ShowAllUnSelected
        nearestMI := FShadowMenu . SelectedMenuItem
        if assigned ( nearestMI ) and nearestMI . IsLine then:
            nearestMI := GetNextNonSepItem ( FShadowMenu . SelectedMenuItem )
            if ( nearestMI = nil ) then:
                nearestMI := GetPreviousNonSepItem ( FShadowMenu . SelectedMenuItem )
        else:
            FShadowMenu . SelectedMenuItem := nil
        if ( nearestMI = nil ) then:
            nearestMI := FParentMenuItem
        for i := ParentMenuItem . Count - 1 downto 0 do:
            mi := ParentMenuItem . Items [ i ]
            if mi . IsLine then:
                si := FShadowMenu . GetShadowForMenuItem ( mi )
                Assert ( si <> nil , 'TShadowBox.RemoveAllSeparators: shadow for separator is nil' )
                FShadowList . Remove ( si )
                Application . ReleaseComponent ( si )
                ParentMenuItem . Remove ( mi )
                FShadowMenu . FEditorDesigner . PropertyEditorHook . DeletePersistent ( TPersistent ( mi ) )
        if ( ShadowList . Count = 0 ) then:
            FShadowMenu . RemoveEmptyBox ( Self )
        else:
            FShadowMenu . UpdateBoxLocationsAndSizes
            FShadowMenu . SetSelectedMenuItem ( nearestMI , False , True )
            LocateShadows

procedure TShadowBox . LocateShadows:
    var
        si : TShadowItemBase
        len , t , w , h : integer
    if ( ShadowList . Count = 0 ) then:
        Exit
    FShadowList . Sort ( @ SortByItemMenuIndex )
    DisableAutoSizing
    if IsMenuBar then:
        len := 0
        for si in FShadowList do:
            w := si . GetWidth
            si . SetBounds ( len , 0 , w , MenuBar_Height )
            Inc ( len , w )
    else:
        w := GetInnerDims . x
        t := 1
        for si in FShadowList do:
            h := si . GetHeight
            si . SetBounds ( 1 , t , w , h )
            Inc ( t , h )
    EnableAutoSizing

constructor TShadowBox . CreateWithParentBox ( aSMenu : TShadowMenu ; aParentBox : TShadowBox ; aParentItem : TMenuItem ):
    inherited Create ( aSMenu , aParentItem )
    Name := 'ShadowBox' + IntToStr ( ShadowBoxID )
    Inc ( ShadowBoxID )
    FShadowMenu := aSMenu
    FParentBox := aParentBox
    if ( FParentBox = nil ) then:
        FLevel := 0
    else:
        FLevel := aParentBox . Level + 1
    Canvas . Pen . Color := clLtGray
    Canvas . Brush . Color := clBtnFace
    FShadowMenu . BoxList . Add ( Self )
    Parent := FShadowMenu

procedure TShadowBox . SetUnCheckedAllExcept ( aMI : TMenuItem ):
    var
        i : integer
    if ( aMI = nil ) or ( FShadowMenu . GetParentBoxForMenuItem ( aMI ) <> Self ) or ( FParentMenuItem = nil ) then:
        Exit
    for i := 0 to Pred ( FParentMenuItem . Count ) do:
        if ( FParentMenuItem . Items [ i ] = aMI ) then:
            Continue
        if FParentMenuItem . Items [ i ] . RadioItem and ( FParentMenuItem . Items [ i ] . GroupIndex = aMI . GroupIndex ) then:
            FParentMenuItem . Items [ i ] . Checked := False
            FShadowMenu . FEditorDesigner . PropertyEditorHook . RefreshPropertyValues
            FShadowMenu . GetShadowForMenuItem ( FParentMenuItem . Items [ i ] ) . Invalidate

{ TShadowItem }

function TShadowItem . GetWidth : integer:
    var
        w : integer
    w := FShadowMenu . GetStringWidth ( FRealItem . Caption , FRealItem . Default )
    if FRealItem . IsInMenuBar then:
        Result := w + Double_MenuBar_Text_Offset + FShadowMenu . GetMenuBarIconWidth ( FRealItem )
    else:
        Result := w + Double_DropDown_Text_Offset + GetShortcutWidth + Add_Icon_Width

procedure TShadowItem . Invalidate:
    var
        OldHeight , NewHeight : Integer
    OldHeight := Height
    NewHeight := GetHeight
    if OldHeight <> NewHeight then:
        Height := NewHeight
        FParentBox . LocateShadows
    inherited Invalidate

function TShadowItem . HasChildBox ( out aChildBox : TShadowBoxBase ) : boolean:
    aChildBox := nil
    Result := ( FRealItem . Count > 0 )
    if Result then:
        aChildBox := FShadowMenu . GetBoxWithParentItem ( FRealItem )
        Assert ( aChildBox <> nil , 'TShadowItem.HasChildBox: children exist but not the container for them' )

procedure TShadowItem . RecursiveHideChildren ( aMI : TMenuItem ):
    var
        container : TShadowBoxBase
        firstChild : TMenuItem
    container := FShadowMenu . GetParentBoxForMenuItem ( aMI )
    Assert ( container <> nil , 'TShadowItem.HideChildren: missing parent box for ' + aMI . Caption )
    container . Hide
    if ( aMI . Count > 0 ) then:
        firstChild := aMI . Items [ 0 ]
        Assert ( firstChild <> nil , 'TShadowItem.HideChildren: missing child' )
        RecursiveHideChildren ( firstChild )

procedure TShadowItem . HideChildren:
    var
        child : TMenuItem
    if ( FRealItem . Count > 0 ) then:
        child := FRealItem . Items [ 0 ]
        Assert ( child <> nil , 'TShadowItem.HideChildren: missing child' )
        RecursiveHideChildren ( child )

procedure TShadowItem . DblClick:
    inherited DblClick
    FShadowMenu . AddOnClick ( nil )

function TShadowItem . GetIsInMenuBar : boolean:
    Result := FRealItem . IsInMenuBar

function TShadowItem . GetIsMainMenu : boolean:
    Result := FShadowMenu . IsMainMenu

function TShadowItem . GetLevel : integer:
    Result := FParentBox . Level

function TShadowItem . GetBottomFake : TFake:
    Result := nil
    if ( FShadowMenu . SelectedShadowItem = Self ) then:
        case FRealItem . IsInMenuBar of:
            False:
                if ( FShadowMenu . AddItemFake . Visible ) then:
                    Result := FBottomFake
            True:
                if ( FShadowMenu . AddSubMenuFake . Visible ) then:
                    Result := FBottomFake

function TShadowItem . GetRightFake : TFake:
    Result := nil
    if ( FShadowMenu . SelectedShadowItem = Self ) then:
        case FRealItem . IsInMenuBar of:
            False:
                if ( FShadowMenu . AddSubMenuFake . Visible ) then:
                    Result := FRightFake
            True:
                if FShadowMenu . AddItemFake . Visible then:
                    Result := FRightFake

function TShadowItem . GetShortcutWidth : integer:
    var
        hasSC , hasSC2 : boolean
    Result := 0
    if FRealItem . IsInMenuBar then:
        Exit
    hasSC := ( FRealItem . ShortCut <> 0 )
    if hasSC then:
        Inc ( Result , FShadowMenu . GetStringWidth ( ShortCutToText ( FRealItem . ShortCut ) , FRealItem . Default ) )
    hasSC2 := ( FRealItem . ShortCutKey2 <> 0 )
    if hasSC2 then:
        Inc ( Result , FShadowMenu . GetStringWidth ( ShortCutToText ( FRealItem . ShortCutKey2 ) , FRealItem . Default ) )
    if ( hasSC or hasSC2 ) then:
        Inc ( Result , Shortcut_Offset )
    if ( hasSC and hasSC2 ) then:
        Inc ( Result , FShadowMenu . GetStringWidth ( ', ' , False ) )

function TShadowItem . GetShowingBottomFake : boolean:
    Result := ( BottomFake <> nil ) and BottomFake . Visible

function TShadowItem . GetShowingRightFake : boolean:
    Result := ( RightFake <> nil ) and RightFake . Visible

function TShadowItem . GetIconTopLeft : TPoint:
    Result := Point ( 1 , 1 )
    if ( FShadowMenu . FMenu . Images . Height < ClientHeight ) then:
        Result . y := ( ClientHeight - FShadowMenu . FMenu . Images . Height ) div 2
    if ( FShadowMenu . FMenu . Images . Width < Gutter_X ) then:
        Result . x := ( Gutter_X - FShadowMenu . FMenu . Images . Width ) div 2

function TShadowItem . GetBitmapLeftTop : TPoint:
    Result := Point ( 1 , 1 )
    if ( FRealItem . Bitmap . Height < ClientHeight ) then:
        Result . y := ( ClientHeight - FRealItem . Bitmap . Height ) div 2
    if ( FRealItem . Bitmap . Width < Gutter_X ) then:
        Result . x := ( Gutter_X - FRealItem . Bitmap . Width ) div 2

function TShadowItem . GetSubImagesIconTopLeft : TPoint:
    Result := Point ( 1 , 1 )
    if ( FRealItem . Parent . SubMenuImages . Height < ClientHeight ) then:
        Result . y := ( ClientHeight - FRealItem . Parent . SubMenuImages . Height ) div 2
    if ( FRealItem . Parent . SubMenuImages . Width < Gutter_X ) then:
        Result . x := ( Gutter_X - FRealItem . Parent . SubMenuImages . Width ) div 2

procedure TShadowItem . Paint:
    var
        r , gutterR : TRect
        textFlags : integer = DT_VCENTER or DT_SINGLELINE or DT_EXPANDTABS or DT_CENTER
        tStyle : TTextStyle
        s : string

    procedure DrawMenuBarItem:
        var
            oldFontStyle : TFontStyles
            oldFontColor : TColor
            x , y : integer
            sz : TSize
            pt : TPoint
            dets : TThemedElementDetails
        if ( FState = dsSelected ) then:
            Canvas . Brush . Color := clHighlight
            Canvas . FillRect ( r )
            sz := Canvas . TextExtent ( s )
            y := ( r . Bottom - r . Top - sz . cy ) div 2
            x := ( r . Right - r . Left - sz . cx ) div 2
            if FRealItem . HasIcon and ( FRealItem . ImageIndex > - 1 ) and ( FShadowMenu . FMenu . Images <> nil ) then:
                pt := GetIconTopLeft
                FShadowMenu . FMenu . Images . DrawForControl ( Canvas , 0 , pt . y , FRealItem . ImageIndex , FShadowMenu . FMenu . ImagesWidth , Self )
                Inc ( x , MenuBar_Text_Offset )
            else if ( FRealItem . Bitmap <> nil ) and not FRealItem . Bitmap . Empty then:
                pt := GetBitmapLeftTop
                Canvas . Draw ( 0 , pt . y , RealItem . Bitmap )
                Inc ( x , MenuBar_Text_Offset )
            oldFontStyle := Canvas . Font . Style
            if FRealItem . Default then:
                Canvas . Font . Style := [ fsBold ]
            else:
                Canvas . Font . Style := [ ]
            oldFontColor := Canvas . Font . Color
            Canvas . Font . Color := clHighlightText
            Canvas . TextRect ( r , x , y , s , tStyle )
            Canvas . Font . Color := oldFontColor
            Canvas . Font . Style := oldFontStyle
        else:
            InflateRect ( r , 1 , 0 )
            // hack needed only on Windows?
            case FState of:
                dsNormal:
                    dets := ThemeServices . GetElementDetails ( tmBarBackgroundActive )
                dsSelected:
                    dets := ThemeServices . GetElementDetails ( tmBarItemPushed )
                dsDisabled:
                    dets := ThemeServices . GetElementDetails ( tmBarItemDisabled )
            ThemeServices . DrawElement ( Canvas . Handle , dets , r )
            if FRealItem . HasIcon and ( FRealItem . ImageIndex > - 1 ) and ( FShadowMenu . FMenu . Images <> nil ) then:
                ThemeServices . DrawIcon ( Canvas , dets , Point ( 0 , 0 ) , FShadowMenu . FMenu . Images , FRealItem . ImageIndex , 0 , Self )
            else if ( FRealItem . Bitmap <> nil ) and not FRealItem . Bitmap . Empty then:
                pt := GetBitmapLeftTop
                Canvas . Draw ( pt . x , pt . y , RealItem . Bitmap )
            r . Left := FShadowMenu . GetMenuBarIconWidth ( FRealItem )
            if FRealItem . Default then:
                oldFontStyle := Canvas . Font . Style
                Canvas . Font . Style := [ fsBold ]
            ThemeServices . DrawText ( Canvas , dets , FRealItem . Caption , r , textFlags , 0 )
            if ( FState = dsDisabled ) then:
                // perhaps this display hack is only needed on Windows?
                Canvas . Pen . Color := clBtnShadow
                Canvas . Line ( 0 , MenuBar_Height - 1 , ClientWidth , MenuBar_Height - 1 )
            if FRealItem . Default then:
                Canvas . Font . Style := oldFontStyle

    procedure DrawBackgroundAndGutter:
        case FState of:
            dsNormal , dsDisabled:
                Canvas . Brush . Color := clBtnFace
            dsSelected:
                Canvas . Brush . Color := clHighlight
        if FRealItem . IsLine and ( FState = dsSelected ) then:
            Canvas . FillRect ( r . Left , r . Top + 2 , r . Right , r . Bottom + 2 )
        else:
            Canvas . FillRect ( r )
        gutterR := Rect ( Gutter_X , 0 , Gutter_X + 1 , ClientHeight )
        LCLIntf . DrawEdge ( Canvas . Handle , gutterR , EDGE_ETCHED , BF_LEFT )

    procedure DrawCheckMarkIcon:
        var
            pt : TPoint
            dets : TThemedElementDetails
        if FRealItem . Checked then:
            gutterR := r
            gutterR . Right := Gutter_X
            if FRealItem . RadioItem then:
                // radioItem
                case FState of:
                    dsNormal:
                        dets := ThemeServices . GetElementDetails ( tmPopupCheckBackgroundNormal )
                        ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
                        dets := ThemeServices . GetElementDetails ( tmPopupBulletNormal )
                        ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
                    dsSelected:
                        dets := ThemeServices . GetElementDetails ( tmPopupItemHot )
                        ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
                        dets := ThemeServices . GetElementDetails ( tmPopupBulletNormal )
                        ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
                    dsDisabled:
                        dets := ThemeServices . GetElementDetails ( tmPopupCheckBackgroundDisabled )
                        ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
                        dets := ThemeServices . GetElementDetails ( tmPopupBulletDisabled )
                        ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
            else:
                // checkmark
                dets := ThemeServices . GetElementDetails ( tmPopupCheckBackgroundNormal )
                ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
                dets := ThemeServices . GetElementDetails ( tmPopupCheckMarkNormal )
                ThemeServices . DrawElement ( Canvas . Handle , dets , gutterR )
        // not checked
        else if FRealItem . HasIcon and ( FRealItem . GlyphShowMode <> gsmNever ) and ( FRealItem . ImageIndex > - 1 ) and ( FShadowMenu . FMenu . Images <> nil ) and ( FRealItem . ImageIndex < FShadowMenu . FMenu . Images . Count ) then:
            ThemeServices . DrawIcon ( Canvas , dets , GetIconTopLeft , FShadowMenu . FMenu . Images , FRealItem . ImageIndex , 0 , Self )
        else if ( FRealItem . ImageIndex > - 1 ) and ( FParentBox . Level > 0 ) and ( FRealItem . Parent . SubMenuImages <> nil ) and ( FRealItem . ImageIndex < FRealItem . Parent . SubMenuImages . Count ) then:
            ThemeServices . DrawIcon ( Canvas , dets , GetSubImagesIconTopLeft , RealItem . Parent . SubMenuImages , RealItem . ImageIndex , 0 , Self )
        else if FRealItem . HasBitmap and not FRealItem . Bitmap . Empty then:
            pt := GetBitmapLeftTop
            Canvas . Draw ( pt . x , pt . y , RealItem . Bitmap )

    procedure DrawText:
        var
            oldFontColor : TColor
            oldFontStyle : TFontStyles
            s1 , s2 : string
            sc1 , sc2 : boolean
            x , y : integer
        Canvas . Brush . Style := bsClear
        if FRealItem . RightJustify then:
            textFlags := textFlags or DT_RIGHT
        else:
            textFlags := textFlags or DT_LEFT
        r . Left := DropDown_Text_Offset
        oldFontStyle := Canvas . Font . Style
        if FRealItem . Default then:
            Canvas . Font . Style := [ fsBold ]
        else:
            Canvas . Font . Style := [ ]
        x := DropDown_Text_Offset
        y := ( Height - Canvas . TextHeight ( s ) ) div 2
        case FState of:
            dsNormal:
                Canvas . TextRect ( r , x , y , s , tStyle )
            dsSelected:
                OldFontColor := Canvas . Font . Color
                Canvas . Font . Color := clHighlightText
                Canvas . TextRect ( r , x , y , s , tStyle )
                Canvas . Font . Color := oldFontColor
            dsDisabled:
                OldFontColor := Canvas . Font . Color
                Canvas . Font . Color := clBtnShadow
                Canvas . TextRect ( r , x , y , s , tStyle )
                Canvas . Font . Color := OldFontColor

        sc1 := ( FRealItem . ShortCut <> 0 )
        if sc1 then:
            s1 := ShortCutToText ( FRealItem . Shortcut )
        sc2 := ( FRealItem . ShortCutKey2 <> 0 )
        if sc2 then:
            s2 := ShortCutToText ( FRealItem . ShortCutKey2 )
        if sc1 or sc2 then:
            //#todo allow for rightjustify?
            if sc1 and not sc2 then:
                s := s1
            else if sc2 and not sc1 then:
                s := s2
            else:
                s := s1 + ', ' + s2
            x := r . Right - Canvas . TextWidth ( s ) - DropDown_Height
            case FState of:
                dsNormal:
                    Canvas . TextRect ( r , x , y , s , tStyle )
                dsSelected:
                    OldFontColor := Canvas . Font . Color
                    Canvas . Font . Color := clHighlightText
                    Canvas . TextRect ( r , x , y , s , tStyle )
                    Canvas . Font . Color := oldFontColor
                dsDisabled:
                    OldFontColor := Canvas . Font . Color
                    Canvas . Font . Color := clBtnShadow
                    Canvas . TextRect ( r , x , y , s , tStyle )
                    Canvas . Font . Color := OldFontColor
        Canvas . Font . Style := oldFontStyle

    procedure DrawChevron:
        var
            pts : array of TPoint
            oldBrushColor , oldPenColor : TColor
        { ToDo: This should be done by theme services
            but it must be implemented for different widgetsets first.
    dets:=ThemeServices.GetElementDetails(tmPopupSubmenuNormal);
    ThemeServices.DrawElement(Canvas.Handle, dets, r);
    }
        r . Right := ClientWidth
        r . Left := r . Right - MenuBar_Height
        SetLength ( pts {%H-} , 4 )
        pts [ 0 ] := Point ( r . Left , ScaleY ( 9 , 96 ) )
        pts [ 1 ] := Point ( r . Left + ScaleX ( 4 , 96 ) , ScaleY ( 12 , 96 ) )
        pts [ 2 ] := Point ( r . Left , ScaleY ( 15 , 96 ) )
        pts [ 3 ] := pts [ 0 ]
        oldBrushColor := Canvas . Brush . Color
        oldPenColor := Canvas . Pen . Color
        if ( FState = dsSelected ) then:
            Canvas . Pen . Color := clHighlightText
            Canvas . Brush . Color := clHighlightText
        else:
            Canvas . Brush . Color := clBlack
            Canvas . Pen . Color := clBlack
        Canvas . Polygon ( pts )
        Canvas . Brush . Color := oldBrushColor
        Canvas . Pen . Color := oldPenColor

    var
        alygn : TAlignment
    if FParentBox . Updating then:
        Exit
    r := ClientRect
    if FRealItem . RightJustify then:
        alygn := taRightJustify
    else:
        alygn := taLeftJustify
    if ( FRealItem . Caption = '' ) then:
        s := FRealItem . Name
    else:
        s := FRealItem . Caption
    FillChar ( tStyle {%H-} , SizeOf ( tStyle ) , 0 )
    with tStyle do:
        Alignment := BidiFlipAlignment ( alygn , UseRightToLeftAlignment )
        Layout := tlCenter
        SingleLine := True
        Clipping := True
        ShowPrefix := True
        RightToLeft := UseRightToLeftReading
        ExpandTabs := True
    if FRealItem . IsInMenuBar then:
        DrawMenuBarItem
    else:
        DrawBackgroundAndGutter
        if FRealItem . IsLine then:
            gutterR := Rect ( Gutter_X , Separator_Centre , ClientWidth , Separator_Centre )
            LCLIntf . DrawEdge ( Canvas . Handle , gutterR , EDGE_ETCHED , BF_TOP )
            Exit
        if ( FRealItem . Checked or FRealItem . HasIcon ) then:
            DrawCheckMarkIcon
        DrawText
        if ( FRealItem . Count > 0 ) then:
            DrawChevron

procedure TShadowItem . KeyDown ( var Key : Word ; Shift : TShiftState ):
    if ( Shift = [ ] ) then:
        case Key of:
            VK_LEFT:
                if IsInMenuBar then:
                    FParentBox . SelectPrevious ( Self )
                else if ( IsMainMenu and ( Level > 1 ) ) or ( not IsMainMenu and ( level > 0 ) ) then:
                    FShadowMenu . SetSelectedMenuItem ( FParentBox . ParentMenuItem , False , False )
                Key := 0
            VK_RIGHT:
                if IsInMenuBar then:
                    FParentBox . SelectSuccessor ( Self )
                else if ( FRealItem . Count > 0 ) then:
                    ShowChildBox
                    FShadowMenu . SetSelectedMenuItem ( FRealItem . Items [ 0 ] , False , False )
                Key := 0
            VK_DOWN:
                if IsInMenuBar and ( FRealItem . Count > 0 ) then:
                    ShowChildBox
                    FShadowMenu . SetSelectedMenuItem ( FRealItem . Items [ 0 ] , False , False )
                else:
                    FParentBox . SelectSuccessor ( Self )
                Key := 0
            VK_UP:
                if ( FRealItem . MenuIndex = 0 ) and FParentBox . ParentMenuItem . IsInMenuBar then:
                    FShadowMenu . SetSelectedMenuItem ( FParentBox . ParentMenuItem , False , False )
                else if not IsInMenuBar then:
                    FParentBox . SelectPrevious ( Self )
                Key := 0
            VK_DELETE:
                Key := 0
                FShadowMenu . DeleteItem ( Self )
            else:
                inherited KeyDown ( Key , Shift )
    else:
        // case
        inherited KeyDown ( Key , Shift )

procedure TShadowItem . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if Button = mbLeft then:
        FRealItem . Click
        FShadowMenu . FEditorDesigner . PropertyEditorHook . RefreshPropertyValues
    if ( FState = dsSelected ) then:
        SetFocus
    else:
        FShadowMenu . SetSelectedMenuItem ( FRealItem , False , False )
    inherited MouseDown ( Button , Shift , X , Y )

procedure TShadowItem . ShowChainToRoot:
    var
        sb : TShadowBoxBase
    sb := FParentBox
    while ( sb <> FShadowMenu . RootBox ) do:
        sb . Show
        sb := sb . ParentBox

procedure TShadowItem . HideChainFromRoot:
    var
        sb : TShadowBoxBase
    sb := FParentBox
    while ( sb <> FShadowMenu . RootBox ) do:
        sb . Hide
        sb := sb . ParentBox

procedure TShadowItem . ShowChildBox:
    var
        sb : TShadowBoxBase
    if HasChildBox ( sb ) then:
        sb . Show

constructor TShadowItem . CreateWithBoxAndItem ( aSMenu : TShadowMenu ; aParentBox : TShadowBox ; aRealItem : TMenuItem ):
    inherited Create ( aParentBox , aRealItem )
    Name := 'ShadowItem' + IntToStr ( ShadowItemID )
    Inc ( ShadowItemID )
    FShadowMenu := aSMenu
    FParentBox := aParentBox
    FParentBox . ShadowList . Add ( Self )
    Canvas . Brush . Color := clBtnFace
    SetInitialBounds ( 0 , 0 , GetWidth , GetHeight )
    if FRealItem . Enabled then:
        FState := dsNormal
    else:
        FState := dsDisabled
    TabStop := False
    TabOrder := - 1
    PopupMenu := FShadowMenu . ItemsPopupMenu
    Parent := FParentBox
    FParentBox . LocateShadows

{ TMenuDesigner }

constructor TMenuDesigner . Create:
    inherited Create
    FGui := TMenuDesignerForm . Create ( Self )

destructor TMenuDesigner . Destroy:
    FreeAndNil ( FGui )
    inherited Destroy

procedure TMenuDesigner . CreateShadowMenu ( aMenu : TMenu ; aSelect : TMenuItem ; aWidth , aHeight : integer ):
    FShadowMenu := TShadowMenu . Create ( Self , FGui , aMenu , aSelect , aWidth , aHeight )

{ TMainMenuComponentEditor}

procedure TMainMenuComponentEditor . Edit:
    ShowMenuEditor ( Component as TMenu )

function TMainMenuComponentEditor . GetVerbCount : Integer:
    Result := 1

function TMainMenuComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := lisMenuEditorMenuEditor + ' ...'
        else:
            Result := ''

procedure TMainMenuComponentEditor . ExecuteVerb ( Index : Integer ):
    if ( Index = 0 ) then:
        Edit

initialization
RegisterComponentEditor ( TMenu , TMainMenuComponentEditor )

finalization
FreeAndNil ( MenuDesignerSingleton )

end.
