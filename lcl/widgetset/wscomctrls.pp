{
 *****************************************************************************
 *                               WSComCtrls.pp                               * 
 *                               -------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSComCtrls

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

interface
////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// 1) Only class methods allowed
// 2) Class methods have to be published and virtual
// 3) To get as little as posible circles, the uses
//    clause should contain only those LCL units
//    needed for registration. WSxxx units are OK
// 4) To improve speed, register only classes in the
//    initialization section which actually
//    implement something
// 5) To enable your XXX widgetset units, look at
//    the uses clause of the XXXintf.pp
////////////////////////////////////////////////////
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
uses Classes , Graphics , ImgList , Controls , StdCtrls , ComCtrls , IntegerList , WSLCLClasses , WSControls , WSExtCtrls , WSToolwin , WSFactory

type
    { TWSCustomPage }

    TWSCustomPageClass = class of TWSCustomPage
    TWSCustomPage = class ( TWSWinControl ):
        published
        class procedure UpdateProperties ( const ACustomPage : TCustomPage ); virtual;

    { TWSCustomTabControl }

    TWSCustomTabControl = class ( TWSWinControl ):
        published
        class procedure AddPage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AIndex : integer ); virtual;
        class procedure MovePage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const NewIndex : integer ); virtual;
        class procedure RemovePage ( const ATabControl : TCustomTabControl ; const AIndex : integer ); virtual;
        class function GetNotebookMinTabHeight ( const AWinControl : TWinControl ) : integer; virtual;
        class function GetNotebookMinTabWidth ( const AWinControl : TWinControl ) : integer; virtual;
        class function GetTabIndexAtPos ( const ATabControl : TCustomTabControl ; const AClientPos : TPoint ) : integer; virtual;
        class function GetTabRect ( const ATabControl : TCustomTabControl ; const AIndex : Integer ) : TRect; virtual;
        class function GetCapabilities : TCTabControlCapabilities; virtual;
        class procedure SetTabSize ( const ATabControl : TCustomTabControl ; const ATabWidth , ATabHeight : integer ); virtual;
        class procedure SetImageList ( const ATabControl : TCustomTabControl ; const AImageList : TCustomImageListResolution ); virtual;
        class procedure SetPageIndex ( const ATabControl : TCustomTabControl ; const AIndex : integer ); virtual;
        class procedure SetTabCaption ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AText : string ); virtual;
        class procedure SetTabPosition ( const ATabControl : TCustomTabControl ; const ATabPosition : TTabPosition ); virtual;
        class procedure ShowTabs ( const ATabControl : TCustomTabControl ; AShowTabs : boolean ); virtual;
        class procedure UpdateProperties ( const ATabControl : TCustomTabControl ); virtual;
    TWSCustomTabControlClass = class of TWSCustomTabControl

    { TWSStatusBar }

    TWSStatusBarClass = class of TWSStatusBar
    TWSStatusBar = class ( TWSWinControl ):
        published
        class procedure PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ); virtual;
        class procedure SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ); virtual;
        class procedure SetSizeGrip ( const AStatusBar : TStatusBar ; SizeGrip : Boolean ); virtual;
        class procedure Update ( const AStatusBar : TStatusBar ); virtual;
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSTabSheet }

    TWSTabSheet = class ( TWSCustomPage ):
        published
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSPageControl }

    TWSPageControl = class ( TWSCustomTabControl ):
        published

    { TWSCustomListView }
    TWSListViewItemChange = ( lvicText , lvicImage )
    TWSListViewItemChanges = set of TWSListViewItemChange

    TWSCustomListView = class ( TWSWinControl ):
        published
        // Column
        class procedure ColumnDelete ( const ALV : TCustomListView ; const AIndex : Integer ); virtual;
        class function ColumnGetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ) : Integer; virtual;
        class procedure ColumnInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ); virtual;
        class procedure ColumnMove ( const ALV : TCustomListView ; const AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ); virtual;
        class procedure ColumnSetAlignment ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAlignment : TAlignment ); virtual;
        class procedure ColumnSetAutoSize ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAutoSize : Boolean ); virtual;
        class procedure ColumnSetCaption ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ACaption : String ); virtual;
        class procedure ColumnSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AImageIndex : Integer ); virtual;
        class procedure ColumnSetMaxWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMaxWidth : Integer ); virtual;
        class procedure ColumnSetMinWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMinWidth : integer ); virtual;
        class procedure ColumnSetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AWidth : Integer ); virtual;
        class procedure ColumnSetVisible ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AVisible : Boolean ); virtual;
        // Item
        class procedure ColumnSetSortIndicator ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ); virtual;
        class procedure ItemDelete ( const ALV : TCustomListView ; const AIndex : Integer ); virtual;
        class function ItemDisplayRect ( const ALV : TCustomListView ; const AIndex , ASubItem : Integer ; ACode : TDisplayCode ) : TRect; virtual;
        class procedure ItemExchange ( const ALV : TCustomListView ; AItem : TListItem ; const AIndex1 , AIndex2 : Integer ); virtual;
        class procedure ItemMove ( const ALV : TCustomListView ; AItem : TListItem ; const AFromIndex , AToIndex : Integer ); virtual;
        class function ItemGetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ) : Boolean; virtual;
        class function ItemGetPosition ( const ALV : TCustomListView ; const AIndex : Integer ) : TPoint; virtual;
        // returns True if supported
        class function ItemGetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean; virtual;
        // returns True if supported
        class function ItemGetStates ( const ALV : TCustomListView ; const AIndex : Integer ; out AStates : TListItemStates ) : Boolean; virtual;
        class procedure ItemInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ); virtual;
        class procedure ItemSetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AChecked : Boolean ); virtual;
        class procedure ItemSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AImageIndex : Integer ); virtual;
        class function ItemSetPosition ( const ALV : TCustomListView ; const AIndex : Integer ; const ANewPosition : TPoint ) : Boolean; virtual;
        class procedure ItemSetStateImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AStateImageIndex : Integer ); virtual;
        class procedure ItemSetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ); virtual;
        class procedure ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex : Integer ; const AText : String ); virtual;
        class procedure ItemShow ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const PartialOK : Boolean ); virtual;
        // LV
        class procedure ItemUpdate ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ); virtual;
        class procedure BeginUpdate ( const ALV : TCustomListView ); virtual;
        class procedure EndUpdate ( const ALV : TCustomListView ); virtual;
        class function Clear ( const ALV : TCustomListView ) : Boolean; virtual;
        class function GetBoundingRect ( const ALV : TCustomListView ) : TRect; virtual;
        class function GetDropTarget ( const ALV : TCustomListView ) : Integer; virtual;
        class function GetFocused ( const ALV : TCustomListView ) : Integer; virtual;
        class function GetHitTestInfoAt ( const ALV : TCustomListView ; X , Y : Integer ) : THitTests; virtual;
        class function GetHoverTime ( const ALV : TCustomListView ) : Integer; virtual;
        class function GetItemAt ( const ALV : TCustomListView ; x , y : integer ) : Integer; virtual;
        class function GetSelCount ( const ALV : TCustomListView ) : Integer; virtual;
        class function GetSelection ( const ALV : TCustomListView ) : Integer; virtual;
        class function GetTopItem ( const ALV : TCustomListView ) : Integer; virtual;
        class function GetViewOrigin ( const ALV : TCustomListView ) : TPoint; virtual;
        class function GetVisibleRowCount ( const ALV : TCustomListView ) : Integer; virtual;
        class function GetNextItem ( const ALV : TCustomListView ; const StartItem : TListItem ; const Direction : TSearchDirection ; const States : TListItemStates ) : TListItem; virtual;
        class procedure SelectAll ( const ALV : TCustomListView ; const AIsSet : Boolean ); virtual;
        class procedure SetAllocBy ( const ALV : TCustomListView ; const AValue : Integer ); virtual;
        class procedure SetDefaultItemHeight ( const ALV : TCustomListView ; const AValue : Integer ); virtual;
        class procedure SetHotTrackStyles ( const ALV : TCustomListView ; const AValue : TListHotTrackStyles ); virtual;
        class procedure SetHoverTime ( const ALV : TCustomListView ; const AValue : Integer ); virtual;
        class procedure SetIconArrangement ( const ALV : TCustomListView ; const AValue : TIconArrangement ); virtual;
        class procedure SetImageList ( const ALV : TCustomListView ; const AList : TListViewImageList ; const AValue : TCustomImageListResolution ); virtual;
        class procedure SetItemsCount ( const ALV : TCustomListView ; const Avalue : Integer ); virtual;
        class procedure SetOwnerData ( const ALV : TCustomListView ; const AValue : Boolean ); virtual;
        class procedure SetProperty ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean ); virtual;
        class procedure SetProperties ( const ALV : TCustomListView ; const AProps : TListViewProperties ); virtual;
        class procedure SetScrollBars ( const ALV : TCustomListView ; const AValue : TScrollStyle ); virtual;
        class procedure SetSort ( const ALV : TCustomListView ; const AType : TSortType ; const AColumn : Integer ; const ASortDirection : TSortDirection ); virtual;
        class procedure SetViewOrigin ( const ALV : TCustomListView ; const AValue : TPoint ); virtual;
        // if returns true, then LCL will call SetItemChecked after calling SetSort
        // for every item previously checked. Only widgetsets that don't support native sort
        // AND/OR that don't support native checkboxes should have this method return true
        class procedure SetViewStyle ( const ALV : TCustomListView ; const Avalue : TViewStyle ); virtual;
        // Multi-selection
        class function RestoreItemCheckedAfterSort ( const ALV : TCustomListView ) : Boolean; virtual;
        class function GetFirstSelected ( const ALV : TCustomListView ) : TListItem; virtual;
        class procedure InitMultiSelList ( const ALV : TCustomListView ; AEnable : Boolean ); virtual;
        class procedure UpdateMultiSelList ( const ALV : TCustomListView ; AItem : TListItem ; Add : Boolean ); virtual;
        class function MustHideEditor ( const ALV : TCustomListView ; ASelectedIdx : Integer ) : Boolean; virtual;

    TWSCustomListViewClass = class of TWSCustomListView

    { TWSListView }

    TWSListView = class ( TWSCustomListView ):
        published

    { TWSProgressBar }

    TWSProgressBarClass = class of TWSProgressBar
    TWSProgressBar = class ( TWSWinControl ):
        published
        class procedure ApplyChanges ( const AProgressBar : TCustomProgressBar ); virtual;
        class procedure SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ); virtual;
        class procedure SetStyle ( const AProgressBar : TCustomProgressBar ; const NewStyle : TProgressBarStyle ); virtual;

    { TWSCustomUpDown }

    TWSCustomUpDown = class ( TWSCustomControl ):
        published
        class procedure SetIncrement ( const AUpDown : TCustomUpDown ; AValue : Double ); virtual;
        class procedure SetMaxPosition ( const AUpDown : TCustomUpDown ; AValue : Double ); virtual;
        class procedure SetMinPosition ( const AUpDown : TCustomUpDown ; AValue : Double ); virtual;
        class procedure SetOrientation ( const AUpDown : TCustomUpDown ; AOrientation : TUDOrientation ); virtual;
        // class procedure SetRepeatInterval(const AUpDown: TWSCustomUpDown; ms: Integer); virtual;
        class procedure SetPosition ( const AUpDown : TCustomUpDown ; AValue : Double ); virtual;
        class procedure SetUseArrowKeys ( const AUpDown : TCustomUpDown ; AUseArrow : Boolean ); virtual;
        class procedure SetWrap ( const AUpDown : TCustomUpDown ; ADoWrap : Boolean ); virtual;
    TWSCustomUpDownClass = class of TWSCustomUpDown

    { TWSUpDown }

    TWSUpDown = class ( TWSCustomUpDown ):
        published

    { TWSToolButton }

    TWSToolButton = class ( TWSCustomControl ):
        published

    { TWSToolBar }

    TWSToolbarClass = class of TWSToolbar
    TWSToolBar = class ( TWSToolWindow ):
        published
        {$ifdef OldToolbar}
        class function GetButtonCount ( const AToolBar : TToolBar ) : integer; virtual;
        class procedure InsertToolButton ( const AToolBar : TToolbar ; const AControl : TControl ); virtual;
        class procedure DeleteToolButton ( const AToolBar : TToolbar ; const AControl : TControl ); virtual; {$endif}

    { TWSTrackBar }

    TWSTrackBar = class ( TWSWinControl ):
        published
        class procedure ApplyChanges ( const ATrackBar : TCustomTrackBar ); virtual;
        class function GetPosition ( const ATrackBar : TCustomTrackBar ) : integer; virtual;
        class procedure SetOrientation ( const ATrackBar : TCustomTrackBar ; const AOrientation : TTrackBarOrientation ); virtual;
        class procedure SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ); virtual;
        class procedure SetTick ( const ATrackBar : TCustomTrackBar ; const ATick : integer ); virtual;
        class procedure SetTickStyle ( const ATrackBar : TCustomTrackBar ; const ATickStyle : TTickStyle ); virtual;
    TWSTrackBarClass = class of TWSTrackBar

    { TWSCustomTreeView }

    TWSCustomTreeView = class ( TWSCustomControl ):
        published

    { TWSTreeView }

    TWSTreeView = class ( TWSCustomTreeView ):
        published

    { WidgetSetRegistration }

procedure RegisterStatusBar
procedure RegisterTabSheet
procedure RegisterPageControl
procedure RegisterCustomListView
procedure RegisterCustomProgressBar
procedure RegisterCustomUpDown
procedure RegisterCustomToolButton
procedure RegisterToolBar
procedure RegisterCustomTrackBar
procedure RegisterCustomTreeView

implementation

uses LResources

{ TWSCustomUpDown }

class procedure TWSCustomUpDown . SetUseArrowKeys ( const AUpDown : TCustomUpDown ; AUseArrow : Boolean ):

class procedure TWSCustomUpDown . SetMinPosition ( const AUpDown : TCustomUpDown ; AValue : Double ):

class procedure TWSCustomUpDown . SetMaxPosition ( const AUpDown : TCustomUpDown ; AValue : Double ):

class procedure TWSCustomUpDown . SetPosition ( const AUpDown : TCustomUpDown ; AValue : Double ):

class procedure TWSCustomUpDown . SetIncrement ( const AUpDown : TCustomUpDown ; AValue : Double ):

class procedure TWSCustomUpDown . SetOrientation ( const AUpDown : TCustomUpDown ; AOrientation : TUDOrientation ):

class procedure TWSCustomUpDown . SetWrap ( const AUpDown : TCustomUpDown ; ADoWrap : Boolean ):

{ TWSTabSheet }

class function TWSTabSheet . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := DefBtnColors [ ADefaultColorType ]

{ TWSCustomPage }

class procedure TWSCustomPage . UpdateProperties ( const ACustomPage : TCustomPage ):

{ TWSCustomTabControl }

{ -----------------------------------------------------------------------------
  Method: TWSCustomTabControl.AddPage
  Params: ATabControl - A notebook control
          AChild - Page to insert
          AIndex  - The position in the notebook to insert the page
  Returns: Nothing

  Adds a new page to a notebook
 ------------------------------------------------------------------------------}
class procedure TWSCustomTabControl . AddPage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AIndex : integer ):

{------------------------------------------------------------------------------
  Method: TWSCustomTabControl.MovePage
  Params: ATabControl - The notebook control
          AChild    - The page to move
          NewIndex  - The new index of the page
  Returns: Nothing

  Moves a page in a notebook control
 ------------------------------------------------------------------------------}
class procedure TWSCustomTabControl . MovePage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const NewIndex : integer ):

{------------------------------------------------------------------------------
  Method: TWSCustomTabControl.RemovePage
  Params: ATabControl - The notebook control
          AIndex    - The index of the page to delete
  Returns: Nothing

  Removes a page from a notebook control
 ------------------------------------------------------------------------------}
class procedure TWSCustomTabControl . RemovePage ( const ATabControl : TCustomTabControl ; const AIndex : integer ):

{-------------------------------------------------------------------------------
  function TWSCustomTabControl.GetNotebookMinTabHeight(
    const AWinControl: TWinControl): integer;

  Returns the minimum height of the horizontal tabs of a notebook. That is the
  Notebook with TabPosition in [tpTop,tpBottom] without the client panel.
-------------------------------------------------------------------------------}
class function TWSCustomTabControl . GetNotebookMinTabHeight ( const AWinControl : TWinControl ) : integer:
    Result := 30

{-------------------------------------------------------------------------------
  function TWSCustomTabControl.GetNotebookMinTabWidth(
    const AWinControl: TWinControl): integer;

  Returns the minimum width of the vertical tabs of a notebook. That is the
  Notebook with TabPosition in [tpLeft,tpRight] without the client panel.
-------------------------------------------------------------------------------}
class function TWSCustomTabControl . GetNotebookMinTabWidth ( const AWinControl : TWinControl ) : integer:
    Result := 60

class function TWSCustomTabControl . GetTabIndexAtPos ( const ATabControl : TCustomTabControl ; const AClientPos : TPoint ) : integer:
    Result := - 1

class function TWSCustomTabControl . GetTabRect ( const ATabControl : TCustomTabControl ; const AIndex : Integer ) : TRect:
    Result := Rect ( - 1 , - 1 , - 1 , - 1 )

class function TWSCustomTabControl . GetCapabilities : TCTabControlCapabilities:
    Result := [ ]

class procedure TWSCustomTabControl . SetTabSize ( const ATabControl : TCustomTabControl ; const ATabWidth , ATabHeight : integer ):

class procedure TWSCustomTabControl . SetImageList ( const ATabControl : TCustomTabControl ; const AImageList : TCustomImageListResolution ):

class procedure TWSCustomTabControl . SetPageIndex ( const ATabControl : TCustomTabControl ; const AIndex : integer ):

class procedure TWSCustomTabControl . SetTabCaption ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AText : string ):

class procedure TWSCustomTabControl . SetTabPosition ( const ATabControl : TCustomTabControl ; const ATabPosition : TTabPosition ):

class procedure TWSCustomTabControl . ShowTabs ( const ATabControl : TCustomTabControl ; AShowTabs : boolean ):

class procedure TWSCustomTabControl . UpdateProperties ( const ATabControl : TCustomTabControl ):

{ TWSStatusBar }

class procedure TWSStatusBar . PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ):

class procedure TWSStatusBar . SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ):

class procedure TWSStatusBar . SetSizeGrip ( const AStatusBar : TStatusBar ; SizeGrip : Boolean ):

class procedure TWSStatusBar . Update ( const AStatusBar : TStatusBar ):

class function TWSStatusBar . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := DefBtnColors [ ADefaultColorType ]

{ TWSCustomListView }

type
    TCustomListViewAccess = class ( TCustomListView )

class procedure TWSCustomListView . ColumnDelete ( const ALV : TCustomListView ; const AIndex : Integer ):

class function TWSCustomListView . ColumnGetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ) : Integer:
    Result := - 1

class procedure TWSCustomListView . ColumnInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ):

class procedure TWSCustomListView . ColumnMove ( const ALV : TCustomListView ; const AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ):

class procedure TWSCustomListView . ColumnSetAlignment ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAlignment : TAlignment ):

class procedure TWSCustomListView . ColumnSetAutoSize ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAutoSize : Boolean ):

class procedure TWSCustomListView . ColumnSetCaption ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ACaption : String ):

class procedure TWSCustomListView . ColumnSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AImageIndex : Integer ):

class procedure TWSCustomListView . ColumnSetMaxWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMaxWidth : Integer ):

class procedure TWSCustomListView . ColumnSetMinWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMinWidth : integer ):

class procedure TWSCustomListView . ColumnSetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AWidth : Integer ):

class procedure TWSCustomListView . ColumnSetVisible ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AVisible : Boolean ):

class procedure TWSCustomListView . ColumnSetSortIndicator ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ):

class procedure TWSCustomListView . ItemDelete ( const ALV : TCustomListView ; const AIndex : Integer ):

class function TWSCustomListView . ItemDisplayRect ( const ALV : TCustomListView ; const AIndex , ASubItem : Integer ; ACode : TDisplayCode ) : TRect:
    Result := Rect ( 0 , 0 , 0 , 0 )

class procedure TWSCustomListView . ItemExchange ( const ALV : TCustomListView ; AItem : TListItem ; const AIndex1 , AIndex2 : Integer ):

class procedure TWSCustomListView . ItemMove ( const ALV : TCustomListView ; AItem : TListItem ; const AFromIndex , AToIndex : Integer ):

class function TWSCustomListView . ItemGetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ) : Boolean:
    Result := False

class function TWSCustomListView . ItemGetPosition ( const ALV : TCustomListView ; const AIndex : Integer ) : TPoint:
    Result := Point ( 0 , 0 )

class function TWSCustomListView . ItemGetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean:
    // returns True if supported
    Result := False
    AIsSet := false

class function TWSCustomListView . ItemGetStates ( const ALV : TCustomListView ; const AIndex : Integer ; out AStates : TListItemStates ) : Boolean:
    // returns True if supported
    Result := False

class procedure TWSCustomListView . ItemInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ):

class procedure TWSCustomListView . ItemSetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AChecked : Boolean ):

class procedure TWSCustomListView . ItemSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AImageIndex : Integer ):

class function TWSCustomListView . ItemSetPosition ( const ALV : TCustomListView ; const AIndex : Integer ; const ANewPosition : TPoint ) : Boolean:
    Result := False

class procedure TWSCustomListView . ItemSetStateImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AStateImageIndex : Integer ):

class procedure TWSCustomListView . ItemSetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ):

class procedure TWSCustomListView . ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex : Integer ; const AText : String ):

class procedure TWSCustomListView . ItemShow ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const PartialOK : Boolean ):

class procedure TWSCustomListView . ItemUpdate ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ):

class procedure TWSCustomListView . BeginUpdate ( const ALV : TCustomListView ):

class procedure TWSCustomListView . EndUpdate ( const ALV : TCustomListView ):

// Returns true when the widget had been able to clear all list items.
// Otherwise the LCL method must clear the list by itself (by calling FastClear).
class function TWSCustomListView . Clear ( const ALV : TCustomlistView ) : Boolean:
    Result := false

class function TWSCustomListView . GetBoundingRect ( const ALV : TCustomListView ) : TRect:
    Result := Rect ( 0 , 0 , 0 , 0 )

class function TWSCustomListView . GetDropTarget ( const ALV : TCustomListView ) : Integer:
    Result := - 1

class function TWSCustomListView . GetFocused ( const ALV : TCustomListView ) : Integer:
    Result := - 1

class function TWSCustomListView . GetHitTestInfoAt ( const ALV : TCustomListView ; X , Y : Integer ) : THitTests:
    Result := [ ]

class function TWSCustomListView . GetHoverTime ( const ALV : TCustomListView ) : Integer:
    Result := - 1

class function TWSCustomListView . GetItemAt ( const ALV : TCustomListView ; x , y : integer ) : Integer:
    result := - 1

class function TWSCustomListView . GetSelCount ( const ALV : TCustomListView ) : Integer:
    Result := 0

class function TWSCustomListView . GetSelection ( const ALV : TCustomListView ) : Integer:
    Result := - 1

class function TWSCustomListView . GetTopItem ( const ALV : TCustomListView ) : Integer:
    Result := - 1

class function TWSCustomListView . GetViewOrigin ( const ALV : TCustomListView ) : TPoint:
    Result := Point ( 0 , 0 )

class function TWSCustomListView . GetVisibleRowCount ( const ALV : TCustomListView ) : Integer:
    Result := 0

class procedure TWSCustomListView . SetAllocBy ( const ALV : TCustomListView ; const AValue : Integer ):

class procedure TWSCustomListView . SetDefaultItemHeight ( const ALV : TCustomListView ; const AValue : Integer ):

class procedure TWSCustomListView . SetHotTrackStyles ( const ALV : TCustomListView ; const AValue : TListHotTrackStyles ):

class procedure TWSCustomListView . SetHoverTime ( const ALV : TCustomListView ; const AValue : Integer ):

class procedure TWSCustomListView . SetIconArrangement ( const ALV : TCustomListView ; const AValue : TIconArrangement ):

class procedure TWSCustomListView . SetImageList ( const ALV : TCustomListView ; const AList : TListViewImageList ; const AValue : TCustomImageListResolution ):

class procedure TWSCustomListView . SetOwnerData ( const ALV : TCustomListView ; const AValue : Boolean ):

class procedure TWSCustomListView . SetProperty ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean ):

// Default implementation based on SetProperty
class procedure TWSCustomListView . SetProperties ( const ALV : TCustomListView ; const AProps : TListViewProperties ):
    SetProperty ( ALV , lvpAutoArrange , lvpAutoArrange in AProps )
    SetProperty ( ALV , lvpCheckboxes , lvpCheckboxes in AProps )
    SetProperty ( ALV , lvpColumnClick , lvpColumnClick in AProps )
    SetProperty ( ALV , lvpFlatScrollBars , lvpFlatScrollBars in AProps )
    SetProperty ( ALV , lvpFullDrag , lvpFullDrag in AProps )
    SetProperty ( ALV , lvpGridLines , lvpGridLines in AProps )
    SetProperty ( ALV , lvpHideSelection , lvpHideSelection in AProps )
    SetProperty ( ALV , lvpHotTrack , lvpHotTrack in AProps )
    SetProperty ( ALV , lvpMultiSelect , lvpMultiSelect in AProps )
    SetProperty ( ALV , lvpOwnerDraw , lvpOwnerDraw in AProps )
    SetProperty ( ALV , lvpReadOnly , lvpReadOnly in AProps )
    SetProperty ( ALV , lvpRowSelect , lvpRowSelect in AProps )
    SetProperty ( ALV , lvpShowColumnHeaders , lvpShowColumnHeaders in AProps )
    SetProperty ( ALV , lvpShowWorkAreas , lvpShowWorkAreas in AProps )
    SetProperty ( ALV , lvpWrapText , lvpWrapText in AProps )
    SetProperty ( ALV , lvpToolTips , lvpToolTips in AProps )

class procedure TWSCustomListView . SetScrollBars ( const ALV : TCustomListView ; const AValue : TScrollStyle ):

class procedure TWSCustomListView . SetSort ( const ALV : TCustomListView ; const AType : TSortType ; const AColumn : Integer ; const ASortDirection : TSortDirection ):

class procedure TWSCustomListView . SetViewOrigin ( const ALV : TCustomListView ; const AValue : TPoint ):

class procedure TWSCustomListView . SetViewStyle ( const ALV : TCustomListView ; const Avalue : TViewStyle ):

class function TWSCustomListView . RestoreItemCheckedAfterSort ( const ALV : TCustomListView ) : Boolean:
    Result := false

class procedure TWSCustomListView . SetItemsCount ( const ALV : TCustomListView ; const Avalue : Integer ):

class procedure TWSCustomListView . SelectAll ( const ALV : TCustomListView ; const AIsSet : Boolean ):

//Default implementation
class function TWSCustomListView . GetNextItem ( const ALV : TCustomListView ; const StartItem : TListItem ; const Direction : TSearchDirection ; const States : TListItemStates ) : TListItem:
    var
        ACount : Integer
        StartIndex , AIndex : Integer
    Result := nil
    if StartItem = nil then:
        Exit
    StartIndex := StartItem . Index
    AIndex := StartIndex
    ACount := ALV . Items . Count
    case Direction of:
        sdAbove:
            while AIndex > 0 do:
                dec ( AIndex )
                if States <= ALV . Items [ AIndex ] . GetStates then:
                    Exit ( ALV . Items [ AIndex ] )
        sdBelow:
            if ( States <> [ lisSelected ] ) or ( not ALV . GetNextSelected ( AIndex , Result ) ) then:
                // GetNextSelected() can only help in (OwnerData and Multiselect) mode but is much faster
                while AIndex < ACount - 1 do:
                    inc ( AIndex )
                    if States <= ALV . Items [ AIndex ] . GetStates then:
                        Exit ( ALV . Items [ AIndex ] )
        sdAll:
            while True do:
                inc ( AIndex )
                Assert ( AIndex <> StartIndex , 'TWSCustomListView.GetNextItem: AIndex=StartIndex' )
                if AIndex >= ACount then:
                    Exit
                {       begin           Do not wrap around. Will never return Nil. Issue #38565.
          AIndex := -1;  continue;
        end;  }
                if States <= ALV . Items [ AIndex ] . GetStates then:
                    Exit ( ALV . Items [ AIndex ] )

class function TWSCustomListView . GetFirstSelected ( const ALV : TCustomListView ) : TListItem:
    var
        idx : Integer
    Result := nil
    with TCustomListViewAccess ( ALV ) do:
        if ( FMultiSelList <> nil ) and ( FMultiSelList . Count > 0 ) then:
            idx := FMultiSelList [ 0 ]
            Result := Items [ idx ]

class procedure TWSCustomListView . InitMultiSelList ( const ALV : TCustomListView ; AEnable : Boolean ):
    with TCustomListViewAccess ( ALV ) do:
        FMultiSelList . Free
        FMultiSelList := nil
        if AEnable then:
            FMultiSelList := TIntegerList . Create

class procedure TWSCustomListView . UpdateMultiSelList ( const ALV : TCustomListView ; AItem : TListItem ; Add : Boolean ):
    var
        idx : Integer
    with TCustomListViewAccess ( ALV ) do:
        if FMultiSelList = nil then:
            FMultiSelList := TIntegerList . Create
        idx := FMultiSelList . IndexOf ( AItem . Index )
        if Add then:
            if idx = - 1 then:
                FMultiSelList . Add ( AItem . Index )
                FMultiSelList . Sort
        else:
            if idx > - 1 then:
                FMultiSelList . Delete ( idx )

class function TWSCustomListView . MustHideEditor ( const ALV : TCustomListView ; ASelectedIdx : Integer ) : Boolean:
    Result := false

{ TWSProgressBar }

class procedure TWSProgressBar . ApplyChanges ( const AProgressBar : TCustomProgressBar ):

class procedure TWSProgressBar . SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ):

class procedure TWSProgressBar . SetStyle ( const AProgressBar : TCustomProgressBar ; const NewStyle : TProgressBarStyle ):

{ TWSToolbar }

{$ifdef OldToolbar}

class function TWSToolbar . GetButtonCount ( const AToolBar : TToolBar ) : integer:
    Result := 0

class procedure TWSToolbar . InsertToolButton ( const AToolBar : TToolbar ; const AControl : TControl ):

class procedure TWSToolbar . DeleteToolButton ( const AToolBar : TToolbar ; const AControl : TControl ):

{$endif}

{ TWSTrackBar }

class procedure TWSTrackBar . ApplyChanges ( const ATrackBar : TCustomTrackBar ):

class function TWSTrackBar . GetPosition ( const ATrackBar : TCustomTrackBar ) : integer:
    Result := 0

class procedure TWSTrackBar . SetOrientation ( const ATrackBar : TCustomTrackBar ; const AOrientation : TTrackBarOrientation ):
    RecreateWnd ( ATrackBar )

class procedure TWSTrackBar . SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ):

class procedure TWSTrackBar . SetTick ( const ATrackBar : TCustomTrackBar ; const ATick : integer ):

class procedure TWSTrackBar . SetTickStyle ( const ATrackBar : TCustomTrackBar ; const ATickStyle : TTickStyle ):
    RecreateWnd ( ATrackBar )

{ WidgetSetRegistration }

procedure RegisterStatusBar:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterStatusBar
    RegisterPropertyToSkip ( TStatusBar , 'Font' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TStatusBar , 'TabOrder' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TStatusBar , 'TabStop' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TStatusBar , 'UseSystemFont' , 'VCL compatibility property' , '' )
    //  if not WSRegisterStatusBar then
    //    RegisterWSComponent(TStatusBar, TWSStatusBar);
    Done := True

procedure RegisterTabSheet:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterTabSheet
    //  if not WSRegisterTabSheet then
    //    RegisterWSComponent(TTabSheet, TWSTabSheet)
    Done := True

procedure RegisterPageControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterPageControl
    RegisterPropertyToSkip ( TPageControl , 'OnPageChanged' , 'Was removed in Laz 0.9.31 due to incompatibilities with OnChange, which does the same thing.' , '' )
    //  if not WSRegisterPageControl then
    //    RegisterWSComponent(TPageControl, TWSPageControl);
    Done := True

procedure RegisterCustomListView:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomListView
    RegisterPropertyToSkip ( TListColumn , 'WidthType' , 'VCL compatibility property' , '' )
    //  if not WSRegisterCustomListView then
    //    RegisterWSComponent(TCustomListView, TWSCustomListView);
    Done := True

procedure RegisterCustomProgressBar:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomProgressBar
    //  if not WSRegisterCustomProgressBar then
    //    RegisterWSComponent(TCustomProgressBar, TWSCustomProgressBar);
    Done := True

procedure RegisterCustomUpDown:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomUpDown
    //  if not WSRegisterCustomUpDown then
    //    RegisterWSComponent(TCustomUpDown, TWSCustomUpDown);
    Done := True

procedure RegisterCustomToolButton:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomToolButton
    //  if not WSRegisterCustomToolButton then
    //    RegisterWSComponent(TCustomToolButton, TWSToolButton);
    Done := True

procedure RegisterToolBar:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterToolBar
    //  if not WSRegisterToolBar then
    //    RegisterWSComponent(TToolBar, TWSToolBar);
    Done := True

procedure RegisterCustomTrackBar:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomTrackBar
    RegisterPropertyToSkip ( TCustomTrackBar , 'ThumbLength' , 'VCL compatibility property' , '' )
    //  if not WSRegisterCustomTrackBar then
    //    RegisterWSComponent(TCustomTrackBar, TWSCustomTrackBar);
    Done := True

procedure RegisterCustomTreeView:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomTreeView
    RegisterPropertyToSkip ( TCustomTreeView , 'BevelInner' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomTreeView , 'MultiSelect' , 'VCL compatibility property' , '' )
    //  if not WSRegisterStatusBar then
    //    RegisterWSComponent(TCustomTreeView, TWSCustomTreeView);
    Done := True

end.
