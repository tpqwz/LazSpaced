{
 *****************************************************************************
 *                              QtWSComCtrls.pp                              *
 *                              ---------------                              *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit QtWSComCtrls

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// LCL
// Widgetset
uses qt6 , qtwidgets , qtobjects , qtproc , SysUtils , Classes , Types , ComCtrls , Controls , LCLType , Graphics , StdCtrls , LCLIntf , Forms , ImgList , WSProc , WSComCtrls , WSLCLClasses , QtWSControls

type
    { TQtWSCustomPage }

    TQtWSCustomPage = class ( TWSCustomPage ):
        protected
        class procedure UpdateTabFontColor ( APage : TCustomPage ; AFont : TFont )
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure UpdateProperties ( const ACustomPage : TCustomPage ); override;

    { TQtWSCustomTabControl }

    TQtWSCustomTabControl = class ( TWSCustomTabControl ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDefaultClientRect ( const AWinControl : TWinControl ; const {%H-} aLeft , {%H-} aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean; override;
        class procedure AddPage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AIndex : integer ); override;
        class procedure MovePage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const NewIndex : integer ); override;
        class procedure RemovePage ( const ATabControl : TCustomTabControl ; const AIndex : integer ); override;
        class function GetNotebookMinTabHeight ( const AWinControl : TWinControl ) : integer; override;
        class function GetNotebookMinTabWidth ( const AWinControl : TWinControl ) : integer; override;
        class function GetCapabilities : TCTabControlCapabilities; override;
        class function GetDesignInteractive ( const AWinControl : TWinControl ; AClientPos : TPoint ) : Boolean; override;
        class function GetTabIndexAtPos ( const ATabControl : TCustomTabControl ; const AClientPos : TPoint ) : integer; override;
        class function GetTabRect ( const ATabControl : TCustomTabControl ; const AIndex : Integer ) : TRect; override;
        class procedure SetPageIndex ( const ATabControl : TCustomTabControl ; const AIndex : integer ); override;
        class procedure SetTabCaption ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AText : string ); override;
        class procedure SetTabPosition ( const ATabControl : TCustomTabControl ; const ATabPosition : TTabPosition ); override;
        class procedure SetTabSize ( const ATabControl : TCustomTabControl ; const ATabWidth , ATabHeight : integer ); override;
        class procedure ShowTabs ( const ATabControl : TCustomTabControl ; AShowTabs : boolean ); override;
        class procedure UpdateProperties ( const ATabControl : TCustomTabControl ); override;

    { TQtWSStatusBar }

    TQtWSStatusBar = class ( TWSStatusBar ):
        protected
        class procedure ClearPanels ( const Widget : TQtStatusBar )
        class procedure RecreatePanels ( const AStatusBar : TStatusBar ; const Widget : TQtStatusBar )
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ); override;
        class procedure SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ); override;
        class procedure SetSizeGrip ( const AStatusBar : TStatusBar ; SizeGrip : Boolean ); override;
        class procedure Update ( const AStatusBar : TStatusBar ); override;

    { TQtWSTabSheet }

    TQtWSTabSheet = class ( TWSTabSheet ):
        published

    { TQtWSPageControl }

    TQtWSPageControl = class ( TWSPageControl ):
        published

    { TQtWSCustomListView }

    TQtWSCustomListView = class ( TWSCustomListView ):
        protected
        class function IsIconView ( const AList : TCustomListView ) : boolean
        class procedure InternalUpdateItems ( const AList : TCustomListView )
        class procedure GetCurrentImages ( const ALV : TCustomListView ; out AImgListRes : TScaledImageListResolution )
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ColumnDelete ( const ALV : TCustomListView ; const AIndex : Integer ); override;
        class procedure ColumnInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ); override;
        class function ColumnGetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ) : Integer; override;
        class procedure ColumnSetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AWidth : Integer ); override;
        class procedure ColumnSetVisible ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AVisible : Boolean ); override;
        class procedure ColumnSetAlignment ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAlignment : TAlignment ); override;
        class procedure ColumnSetAutoSize ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAutoSize : Boolean ); override;
        class procedure ColumnSetCaption ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ACaption : String ); override;
        class procedure ColumnSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AImageIndex : Integer ); override;
        class procedure ColumnSetMinWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMinWidth : integer ); override;
        class procedure ColumnMove ( const ALV : TCustomListView ; const AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ); override;
        {items}
        class procedure ColumnSetSortIndicator ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ); override;
        class procedure ItemInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ); override;
        class procedure ItemDelete ( const ALV : TCustomListView ; const AIndex : Integer ); override;
        class procedure ItemExchange ( const ALV : TCustomListView ; AItem : TListItem ; const AIndex1 , AIndex2 : Integer ); override;
        class procedure ItemMove ( const ALV : TCustomListView ; AItem : TListItem ; const AFromIndex , AToIndex : Integer ); override;
        class function ItemGetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ) : Boolean; override;
        class procedure ItemSetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AChecked : Boolean ); override;
        class function ItemGetPosition ( const ALV : TCustomListView ; const AIndex : Integer ) : TPoint; override;
        // returns True if supported
        class function ItemGetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean; override;
        class procedure ItemSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AImageIndex : Integer ); override;
        class procedure ItemSetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ); override;
        class procedure ItemSetStateImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AStateImageIndex : Integer ); override;
        class procedure ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex : Integer ; const AText : String ); override;
        class procedure ItemShow ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const PartialOK : Boolean ); override;
        {parent}
        class function ItemDisplayRect ( const ALV : TCustomListView ; const AIndex , ASubItem : Integer ; ACode : TDisplayCode ) : TRect; override;
        class procedure BeginUpdate ( const ALV : TCustomListView ); override;
        class procedure EndUpdate ( const ALV : TCustomListView ); override;
        class function Clear ( const ALV : TCustomListView ) : Boolean; override;
        class function GetFocused ( const ALV : TCustomListView ) : Integer; override;
        class function GetHitTestInfoAt ( const ALV : TCustomListView ; X , Y : Integer ) : THitTests; override;
        class function GetItemAt ( const ALV : TCustomListView ; x , y : integer ) : Integer; override;
        class function GetSelCount ( const ALV : TCustomListView ) : Integer; override;
        class function GetSelection ( const ALV : TCustomListView ) : Integer; override;
        class function GetTopItem ( const ALV : TCustomListView ) : Integer; override;
        class procedure SetSort ( const ALV : TCustomListView ; const AType : TSortType ; const AColumn : Integer ; const ASortDirection : TSortDirection ); override;
        class function GetBoundingRect ( const ALV : TCustomListView ) : TRect; override;
        class function GetViewOrigin ( const ALV : TCustomListView ) : TPoint; override;
        class function GetVisibleRowCount ( const ALV : TCustomListView ) : Integer; override;
        class function RestoreItemCheckedAfterSort ( const ALV : TCustomListView ) : Boolean; override;
        class procedure SelectAll ( const ALV : TCustomListView ; const AIsSet : Boolean ); override;
        class procedure SetAllocBy ( const ALV : TCustomListView ; const AValue : Integer ); override;
        class procedure SetIconArrangement ( const ALV : TCustomListView ; const AValue : TIconArrangement ); override;
        class procedure SetImageList ( const ALV : TCustomListView ; const AList : TListViewImageList ; const AValue : TCustomImageListResolution ); override;
        class procedure SetItemsCount ( const ALV : TCustomListView ; const Avalue : Integer ); override;
        class procedure SetOwnerData ( const ALV : TCustomListView ; const AValue : Boolean ); override;
        class procedure SetProperty ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean ); override;
        class procedure SetProperties ( const ALV : TCustomListView ; const AProps : TListViewProperties ); override;
        class procedure SetScrollBars ( const ALV : TCustomListView ; const AValue : TScrollStyle ); override;
        (*
    // Column

    class procedure ColumnSetMaxWidth(const ALV: TCustomListView; const AIndex: Integer; const AColumn: TListColumn; const AMaxWidth: Integer); override;


    // Item
    class function ItemSetPosition(const ALV: TCustomListView; const AIndex: Integer; const ANewPosition: TPoint): Boolean; virtual;

    // LV

    class function GetDropTarget(const ALV: TCustomListView): Integer; virtual;

    class function GetHoverTime(const ALV: TCustomListView): Integer; virtual;
    class function GetViewOrigin(const ALV: TCustomListView): TPoint; virtual;

    class procedure SetDefaultItemHeight(const ALV: TCustomListView; const AValue: Integer); virtual;
    class procedure SetHotTrackStyles(const ALV: TCustomListView; const AValue: TListHotTrackStyles); virtual;
    class procedure SetHoverTime(const ALV: TCustomListView; const AValue: Integer); virtual;
    class procedure SetImageList(const ALV: TCustomListView; const AList: TListViewImageList; const AValue: TCustomImageList); virtual;

    class procedure SetViewOrigin(const ALV: TCustomListView; const AValue: TPoint); virtual;
    *)
        class procedure SetViewStyle ( const ALV : TCustomListView ; const Avalue : TViewStyle ); override;

    { TQtWSListView }

    TQtWSListView = class ( TWSListView ):
        published

    { TQtWSProgressBar }

    TQtWSProgressBar = class ( TWSProgressBar ):
        protected
        class procedure SetRangeStyle ( AProgressBar : TQtProgressBar ; AStyle : TProgressBarStyle ; AMin , AMax : Integer ; const AIsDesign : Boolean )
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ApplyChanges ( const AProgressBar : TCustomProgressBar ); override;
        class procedure SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ); override;
        class procedure SetStyle ( const AProgressBar : TCustomProgressBar ; const NewStyle : TProgressBarStyle ); override;

    { TQtWSCustomUpDown }

    TQtWSCustomUpDown = class ( TWSCustomUpDown ):
        published

    { TQtWSUpDown }

    TQtWSUpDown = class ( TWSUpDown ):
        published

    { TQtWSToolButton }

    TQtWSToolButton = class ( TWSToolButton ):
        published

    { TQtWSToolBar }

    TQtWSToolBar = class ( TWSToolBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TQtWSTrackBar }

    TQtWSTrackBar = class ( TWSTrackBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ApplyChanges ( const ATrackBar : TCustomTrackBar ); override;
        class function GetPosition ( const ATrackBar : TCustomTrackBar ) : integer; override;
        class procedure SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ); override;
        class procedure SetOrientation ( const ATrackBar : TCustomTrackBar ; const AOrientation : TTrackBarOrientation ); override;

    { TQtWSCustomTreeView }

    TQtWSCustomTreeView = class ( TWSCustomTreeView ):
        published

    { TQtWSTreeView }

    TQtWSTreeView = class ( TWSTreeView ):
        published

implementation
uses qtint , math

{$include qtpagecontrol.inc}

const
    {tmBottomRight}
    {tmTopLeft    }
    {tmBoth       }
    TickMarkToQtSliderTickPositionMap : array [ TTickMark ] of QSliderTickPosition = ( QSliderTicksBelow , QSliderTicksAbove , QSliderTicksBothSides )

    {trHorizontal}
    {trVertical  }
    TrackBarOrientationToQtOrientationMap : array [ TTrackBarOrientation ] of QtOrientation = ( QtHorizontal , QtVertical )

    {taLeftJustify }
    {taRightJustify}
    {taCenter      }
    AlignmentToQtAlignmentMap : array [ TAlignment ] of QtAlignment = ( QtAlignLeft , QtAlignRight , QtAlignCenter )

    {iaTop}
    {iaLeft}
    IconArngToQListFlow : array [ TIconArrangement ] of QListViewFlow = ( QListViewLeftToRight , QListViewTopToBottom )

    { TQtWSToolBar }

class function TQtWSToolBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtToolBar : TQtCustomControl
    {$note TToolBar implementation under LCL is wrong. TToolBar isn't
  TCustomControl but TWinControl.
  To avoid theoretical crashes we use TQtCustomControl here, but indeed it
  should be TQtWidget - so no viewport.}
    QtToolBar := TQtCustomControl . Create ( AWinControl , AParams )
    QtToolBar . setFrameShape ( QFrameNoFrame )
    QtToolBar . viewportNeeded
    QtToolBar . setFocusPolicy ( QtTabFocus )
    QtToolBar . AttachEvents
    Result := TLCLHandle ( QtToolBar )

{ TQtWSTrackBar }

class function TQtWSTrackBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtTrackBar : TQtTrackBar
    QtTrackBar := TQtTrackBar . Create ( AWinControl , AParams )
    QtTrackBar . AttachEvents

    Result := TLCLHandle ( QtTrackBar )

function TrackBarReversed ( const ATrackBar : TCustomTrackBar ; const AQtTrackBar : TQtTrackBar ) : Boolean:
    Result := ( ( ATrackBar . Orientation = trHorizontal ) and ( AQtTrackbar . getInvertedAppereance <> ATrackBar . Reversed ) ) or ( ( ATrackBar . Orientation = trVertical ) and ( AQtTrackbar . getInvertedAppereance <> not ATrackBar . Reversed ) )

class procedure TQtWSTrackBar . ApplyChanges ( const ATrackBar : TCustomTrackBar ):
    var
        QtTrackBar : TQtTrackBar

    if not WSCheckHandleAllocated ( ATrackBar , 'ApplyChanges' ) then:
        Exit

    QtTrackBar := TQtTrackBar ( ATrackBar . Handle )

    QtTrackBar . BeginUpdate
    try:
        QtTrackBar . setRange ( ATrackBar . Min , ATrackBar . Max )

        if ATrackBar . TickStyle = tsNone then:
            QtTrackBar . SetTickPosition ( QSliderNoTicks )
        else:
            QtTrackBar . SetTickPosition ( TickMarkToQtSliderTickPositionMap [ ATrackBar . TickMarks ] )

        if QtTrackBar . getPageStep <> ATrackBar . PageSize then:
            QtTrackBar . setPageStep ( ATrackBar . PageSize )
        if QtTrackBar . getSingleStep <> ATrackBar . LineSize then:
            QtTrackBar . setSingleStep ( ATrackBar . LineSize )
        if QtTrackBar . getTickInterval <> ATrackBar . Frequency then:
            QtTrackBar . setTickInterval ( ATrackBar . Frequency )
        if QtTrackBar . getSliderPosition <> ATrackBar . Position then:
            QtTrackBar . setSliderPosition ( ATrackBar . Position )

        if ( QtTrackBar . getOrientation <> TrackBarOrientationToQtOrientationMap [ ATrackBar . Orientation ] ) or TrackBarReversed ( ATrackBar , QtTrackBar ) then:
            QtTrackBar . Hide
            QtTrackBar . setOrientation ( TrackBarOrientationToQtOrientationMap [ ATrackBar . Orientation ] )
            if ATrackBar . Orientation = trHorizontal then:
                QtTrackBar . setInvertedAppereance ( ATrackBar . Reversed )
            else:
                {make it delphi and msdn compatibile when vertical then 0 = top}
                QtTrackBar . setInvertedAppereance ( not ATrackBar . Reversed )
            QtTrackBar . setInvertedControls ( False )
            QtTrackBar . Show
    finally:
        QtTrackBar . EndUpdate

class function TQtWSTrackBar . GetPosition ( const ATrackBar : TCustomTrackBar ) : integer:
    var
        QtTrackBar : TQtTrackBar
    Result := 0
    if not WSCheckHandleAllocated ( ATrackBar , 'GetPosition' ) then:
        Exit
    QtTrackBar := TQtTrackBar ( ATrackBar . Handle )
    Result := QtTrackBar . getSliderPosition

class procedure TQtWSTrackBar . SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ):
    var
        QtTrackBar : TQtTrackBar
    if not WSCheckHandleAllocated ( ATrackBar , 'SetPosition' ) then:
        Exit
    QtTrackBar := TQtTrackBar ( ATrackBar . Handle )
    QtTrackBar . BeginUpdate
    try:
        QtTrackBar . setSliderPosition ( NewPosition )
    finally:
        QtTrackBar . EndUpdate

class procedure TQtWSTrackBar . SetOrientation ( const ATrackBar : TCustomTrackBar ; const AOrientation : TTrackBarOrientation ):
    var
        QtTrackBar : TQtTrackBar
    if not WSCheckHandleAllocated ( ATrackBar , 'SetOrientation' ) then:
        Exit
    QtTrackBar := TQtTrackBar ( ATrackBar . Handle )
    QtTrackBar . BeginUpdate
    try:
        if ( QtTrackBar . getOrientation <> TrackBarOrientationToQtOrientationMap [ ATrackBar . Orientation ] ) or TrackBarReversed ( ATrackBar , QtTrackBar ) then:
            QtTrackBar . Hide
            QtTrackBar . setOrientation ( TrackBarOrientationToQtOrientationMap [ ATrackBar . Orientation ] )
            if ATrackBar . Orientation = trHorizontal then:
                QtTrackBar . setInvertedAppereance ( ATrackBar . Reversed )
            else:
                {make it delphi and msdn compatibile when vertical then 0 = top}
                QtTrackBar . setInvertedAppereance ( not ATrackBar . Reversed )
            QtTrackBar . setInvertedControls ( False )
            QtTrackBar . Show
    finally:
        QtTrackBar . EndUpdate

{ TQtWSProgressBar }

class procedure TQtWSProgressBar . SetRangeStyle ( AProgressBar : TQtProgressBar ; AStyle : TProgressBarStyle ; AMin , AMax : Integer ; const AIsDesign : Boolean ):
    if AStyle = pbstNormal then:
        if ( AMin = 0 ) and ( AMax = 0 ) then:
            AProgressBar . setRange ( 0 , 1 )
        else:
            AProgressBar . setRange ( AMin , AMax )
    else:
        AProgressBar . setRange ( 0 , Integer ( AIsDesign ) )

class function TQtWSProgressBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtProgressBar : TQtProgressBar
    QtProgressBar := TQtProgressBar . Create ( AWinControl , AParams )
    QtProgressBar . AttachEvents
    Result := TLCLHandle ( QtProgressBar )

class procedure TQtWSProgressBar . ApplyChanges ( const AProgressBar : TCustomProgressBar ):
    var
        QtProgressBar : TQtProgressBar
    QtProgressBar := TQtProgressBar ( AProgressBar . Handle )

    // AProgressBar.Smooth is not supported by qt

    case AProgressBar . Orientation of:
        pbVertical:
            QtProgressBar . setOrientation ( QtVertical )
            QtProgressBar . setInvertedAppearance ( False )
        pbRightToLeft:
            QtProgressBar . setOrientation ( QtHorizontal )
            QtProgressBar . setInvertedAppearance ( True )
        pbTopDown:
            QtProgressBar . setOrientation ( QtVertical )
            QtProgressBar . setInvertedAppearance ( True )
        else:
            { pbHorizontal is default }
            QtProgressBar . setOrientation ( QtHorizontal )
            QtProgressBar . setInvertedAppearance ( False )

    QtProgressBar . setTextVisible ( AProgressBar . BarShowText )

    // The position, minumum and maximum values
    SetRangeStyle ( QtProgressBar , AProgressBar . Style , AProgressBar . Min , AProgressBar . Max , csDesigning in AProgressBar . ComponentState )
    QtProgressBar . BeginUpdate
    QtProgressBar . setValue ( AProgressBar . Position )
    QtProgressBar . EndUpdate

class procedure TQtWSProgressBar . SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ):
    TQtProgressBar ( AProgressBar . Handle ) . BeginUpdate
    TQtProgressBar ( AProgressBar . Handle ) . setValue ( NewPosition )
    TQtProgressBar ( AProgressBar . Handle ) . EndUpdate

class procedure TQtWSProgressBar . SetStyle ( const AProgressBar : TCustomProgressBar ; const NewStyle : TProgressBarStyle ):
    var
        QProgressBar : TQtProgressBar
    if not WSCheckHandleAllocated ( AProgressBar , 'SetStyle' ) then:
        Exit
    QProgressBar := TQtProgressBar ( AProgressBar . Handle )
    QProgressBar . reset
    SetRangeStyle ( QProgressBar , NewStyle , AProgressBar . Min , AProgressBar . Max , csDesigning in AProgressBar . ComponentState )
    if NewStyle = pbstNormal then:
        QProgressBar . setValue ( AProgressBar . Position )

{ TQtWSStatusBar }

class procedure TQtWSStatusBar . ClearPanels ( const Widget : TQtStatusBar ):
    var
        i : integer
    if length ( Widget . Panels ) > 0 then:
        Widget . setUpdatesEnabled ( False )
        for i := High ( Widget . Panels ) downto 0 do:
            Widget . removeWidget ( Widget . Panels [ i ] . Widget )
            Widget . Panels [ i ] . DetachEvents
            QLabel_destroy ( QLabelH ( Widget . Panels [ i ] . Widget ) )
            Widget . Panels [ i ] . Widget := nil
            Widget . Panels [ i ] . Free
        Widget . setUpdatesEnabled ( True )
        SetLength ( Widget . Panels , 0 )

class procedure TQtWSStatusBar . RecreatePanels ( const AStatusBar : TStatusBar ; const Widget : TQtStatusBar ):
    var
        Str : WideString
        i : Integer
    // issues #18683 and #28307
    QStatusBar_clearMessage ( QStatusBarH ( Widget . Widget ) )
    ClearPanels ( Widget )
    if AStatusBar . SimplePanel then:
        Str := AStatusBar {%H-} . SimpleText
        Widget . showMessage ( @ Str )
    else if AStatusBar . Panels . Count > 0 then:
        Widget . setUpdatesEnabled ( False )
        SetLength ( Widget . Panels , AStatusBar . Panels . Count )
        for i := 0 to AStatusBar . Panels . Count - 1 do:
            Str := AStatusBar {%H-} . Panels [ i ] . Text
            Widget . Panels [ i ] := TQtStatusBarPanel . CreateFrom ( AStatusBar , QLabel_create ( @ Str , Widget . Widget ) )
            Widget . Panels [ i ] . HasPaint := AStatusBar . Panels [ i ] . Style = psOwnerDraw
            Widget . Panels [ i ] . ID := AStatusBar . Panels [ i ] . ID
            QLabel_setText ( QLabelH ( Widget . Panels [ i ] . Widget ) , @ Str )
            QLabel_setAlignment ( QLabelH ( Widget . Panels [ i ] . Widget ) , AlignmentToQtAlignmentMap [ AStatusBar . Panels [ i ] . Alignment ] )
            QWidget_setMinimumWidth ( Widget . Panels [ i ] . Widget , Max ( 0 , AStatusBar . Panels [ i ] . Width ) )
            QWidget_setVisible ( Widget . Panels [ i ] . Widget , AStatusBar . Panels [ i ] . Width > 0 )
            Widget . Panels [ i ] . AttachEvents
            Widget . addWidget ( Widget . Panels [ i ] . Widget , ord ( i = AStatusBar . Panels . Count - 1 ) )
        Widget . setUpdatesEnabled ( True )

class function TQtWSStatusBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtStatusBar : TQtStatusBar
    QtStatusBar := TQtStatusBar . Create ( AWinControl , AParams )
    QtStatusBar . setSizeGripEnabled ( TStatusBar ( AWinControl ) . SizeGrip and TStatusBar ( AWinControl ) . SizeGripEnabled )

    RecreatePanels ( TStatusBar ( AWinControl ) , QtStatusBar )

    QtStatusBar . AttachEvents

    // Return handle

    Result := TLCLHandle ( QtStatusBar )

class procedure TQtWSStatusBar . DestroyHandle ( const AWinControl : TWinControl ):
    var
        QtStatusBar : TQtStatusBar
    QtStatusBar := TQtStatusBar ( AWinControl . Handle )
    ClearPanels ( QtStatusBar )
    QtStatusBar . Release

class procedure TQtWSStatusBar . PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ):
    var
        QtStatusBar : TQtStatusBar
        Str : Widestring
    QtStatusBar := TQtStatusBar ( AStatusBar . Handle )
    if AStatusBar . SimplePanel then:
        ClearPanels ( QtStatusBar )
        Str := AStatusBar {%H-} . SimpleText
        QtStatusBar . showMessage ( @ Str )
    else if AStatusBar . Panels . Count > 0 then:
        QStatusBar_clearMessage ( QStatusBarH ( QtStatusBar . Widget ) )

        if ( PanelIndex >= Low ( QtStatusBar . Panels ) ) and ( PanelIndex <= High ( QtStatusBar . Panels ) ) then:
            Str := AStatusBar {%H-} . Panels [ PanelIndex ] . Text
            QLabel_setText ( QLabelH ( QtStatusBar . Panels [ PanelIndex ] . Widget ) , @ Str )
            QLabel_setAlignment ( QLabelH ( QtStatusBar . Panels [ PanelIndex ] . Widget ) , AlignmentToQtAlignmentMap [ AStatusBar . Panels [ PanelIndex ] . Alignment ] )
            QWidget_setMinimumWidth ( QtStatusBar . Panels [ PanelIndex ] . Widget , Max ( 0 , AStatusBar . Panels [ PanelIndex ] . Width ) )
            QWidget_setVisible ( QtStatusBar . Panels [ PanelIndex ] . Widget , AStatusBar . Panels [ PanelIndex ] . Width > 0 )

class procedure TQtWSStatusBar . SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ):
    var
        QtStatusBar : TQtStatusBar
        Str : Widestring
    QtStatusBar := TQtStatusBar ( AStatusBar . Handle )
    if AStatusBar . SimplePanel then:
        Str := AStatusBar {%H-} . SimpleText
        QtStatusBar . showMessage ( @ Str )
    else:
        if ( PanelIndex >= Low ( QtStatusBar . Panels ) ) and ( PanelIndex <= High ( QtStatusBar . Panels ) ) then:
            Str := AStatusBar {%H-} . Panels [ PanelIndex ] . Text
            QLabel_setText ( QLabelH ( QtStatusBar . Panels [ PanelIndex ] . Widget ) , @ Str )

class procedure TQtWSStatusBar . SetSizeGrip ( const AStatusBar : TStatusBar ; SizeGrip : Boolean ):
    var
        QtStatusBar : TQtStatusBar
    if not WSCheckHandleAllocated ( AStatusBar , 'SetSizeGrip' ) then:
        Exit
    QtStatusBar := TQtStatusBar ( AStatusBar . Handle )
    QtStatusBar . setSizeGripEnabled ( SizeGrip and AStatusBar . SizeGripEnabled )

class procedure TQtWSStatusBar . Update ( const AStatusBar : TStatusBar ):
    var
        QtStatusBar : TQtStatusBar
    QtStatusBar := TQtStatusBar ( AStatusBar . Handle )
    RecreatePanels ( AStatusBar , QtStatusBar )

{ TQtWSCustomListView }

type
    TCustomListViewHack = class ( TCustomListView )

class function TQtWSCustomListView . IsIconView ( const AList : TCustomListView ) : boolean:
    Result := TCustomListViewHack ( AList ) . ViewStyle <> vsReport

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtTreeWidget : TQtTreeWidget
        QtListWidget : TQtListWidget
        ALV : TCustomListViewHack
    ALV := TCustomListViewHack ( AWinControl )
    if IsIconView ( TCustomListView ( AWinControl ) ) then:
        QtListWidget := TQtListWidget . Create ( AWinControl , AParams )
        QtListWidget . ViewStyle := Ord ( TCustomListViewHack ( AWinControl ) . ViewStyle )
        if TCustomListViewHack ( AWinControl ) . ViewStyle in [ vsIcon , vsSmallIcon ] then:
            // emabarcadero docs says
            // vsIcon, vsSmallIcon
            // Each item appears as a full-sized icon with a label below it.
            // The user can drag the items to any location in the list view window.
            QtListWidget . setViewMode ( QListViewIconMode )
            QtListWidget . setResizeMode ( QListViewAdjust )
            QtListWidget . setMovement ( QListViewFree )

            with TCustomListView ( AWinControl ) do:
                QtListWidget . setWrapping ( IconOptions . AutoArrange )
                QtListWidget . setViewFlow ( IconArngToQListFlow [ IconOptions . Arrangement ] )
                QtListWidget . setWordWrap ( IconOptions . WrapText )
                QtListWidget . setUniformItemSizes ( True )

            if ALV . ViewStyle = vsIcon then:
                if Assigned ( ALV . LargeImages ) then:
                    QtListWidget . IconSize := Size ( ALV . LargeImages . Width , ALV . LargeImages . Height )
            else if Assigned ( ALV . SmallImages ) then:
                QtListWidget . IconSize := Size ( ALV . SmallImages . Width , ALV . SmallImages . Height )

        else:
            QtListWidget . setViewMode ( QListViewListMode )

        QtListWidget . Checkable := TCustomListView ( AWinControl ) . Checkboxes
        QtListWidget . OwnerDrawn := ALV . IsCustomDrawn ( dtControl , cdPrePaint )
        QtListWidget . AttachEvents
        Result := TLCLHandle ( QtListWidget )
    else:
        QtTreeWidget := TQtTreeWidget . Create ( AWinControl , AParams )
        QtTreeWidget . ViewStyle := Ord ( TCustomListViewHack ( AWinControl ) . ViewStyle )
        QtTreeWidget . OwnerDrawn := ALV . IsCustomDrawn ( dtControl , cdPrePaint ) or ( ALV . OwnerDraw and ( ALV . ViewStyle = vsReport ) )
        QtTreeWidget . setStretchLastSection ( ALV . AutoWidthLastColumn )
        QTreeView_setItemsExpandable ( QTreeViewH ( QtTreeWidget . Widget ) , False )
        QtTreeWidget . setRootIsDecorated ( False )
        QtTreeWidget . AttachEvents
        Result := TLCLHandle ( QtTreeWidget )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnDelete
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnDelete ( const ALV : TCustomListView ; const AIndex : Integer ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnDelete' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    // we must recreate handle since there's no column removal support
    // in our bindings (protected methods in qt).
    RecreateWnd ( ALV )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnInsert
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ):
    var
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        TWIChild : QTreeWidgetItemH
        Str : WideString
    if not WSCheckHandleAllocated ( ALV , 'ColumnInsert' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )

    if QtTreeWidget . ColCount <> TCustomListViewHack ( ALV ) . Columns . Count then:
        QtTreeWidget . ColCount := TCustomListViewHack ( ALV ) . Columns . Count

    if ( QtTreeWidget . ColCount <= 1 ) and TCustomListViewHack ( ALV ) . ShowColumnHeaders then:
        QtTreeWidget . setHeaderVisible ( True )

    TWI := QtTreeWidget . headerItem

    if QTreeWidgetItem_childCount ( TWI ) < ( AIndex + 1 ) then:
        TWIChild := QTreeWidgetItem_create ( Ord ( QTreeWidgetItemType ) )
        QTreeWidgetItem_setFlags ( TWIChild , QtItemIsEnabled )
        QTreeWidgetItem_addChild ( TWI , TWIChild )
        Str := ALV {%H-} . Column [ AIndex ] . Caption
        QTreeWidgetItem_setText ( TWI , AIndex , @ Str )

    if ( csDesigning in ALV . ComponentState ) then:
        exit

    QtTreeWidget . Header . Clickable := TCustomListViewHack ( ALV ) . ColumnClick

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnGetWidth
  Params:  None
  Returns: Integer
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . ColumnGetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ) : Integer:
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ColumnGetWidth' ) then:
        Exit ( - 1 )

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit ( 0 )

    if ( TQtWidget ( ALV . Handle ) is TQtListWidget ) then:
        exit ( 0 )

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )

    {Issue #39353.Such scenario happens only when SetStyle() calls RecreateWnd
   while designing control.Default width for TListColumn is 50,
   unfortunatelly it''s hardcoded in listcolumn.inc.}
    if ( csDesigning in ALV . ComponentState ) and ( QtTreeWidget . ColCount <> ALV . ColumnCount ) then:
        exit ( 50 )
    Result := QtTreeWidget . ColWidth [ AIndex ]

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnMove
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnMove ( const ALV : TCustomListView ; const AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ):
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ColumnMove' ) then:
        Exit

    if ( csDesigning in ALV . ComponentState ) then:
        exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    QtTreeWidget . Header . moveSection ( AOldIndex , ANewIndex )

class procedure TQtWSCustomListView . ColumnSetSortIndicator ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ):
    const
        QtSortOrder : array [ TSortIndicator ] of QtSortOrder = ( QtAscendingOrder , QtAscendingOrder , QtDescendingOrder )
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetSortIndicator' ) then:
        Exit

    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    if Assigned ( QtTreeWidget ) and not ( csDesigning in ALV . ComponentState ) then:
        if ASortIndicator = siNone then:
            QtTreeWidget . Header . SetSortIndicatorVisible ( false )
        else:
            QtTreeWidget . Header . SetSortIndicatorVisible ( true )
            QtTreeWidget . Header . SetSortIndicator ( AIndex , QtSortOrder [ ASortIndicator ] )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnSetAlignment
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnSetAlignment ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAlignment : TAlignment ):
    var
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        i : Integer
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetAlignment' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    TWI := QtTreeWidget . headerItem
    QTreeWidgetItem_setTextAlignment ( TWI , AIndex , AlignmentToQtAlignmentMap [ AAlignment ] )

    if not ( csLoading in ALV . ComponentState ) then:
        for i := 0 to QtTreeWidget . ItemCount - 1 do:
            TWI := QtTreeWidget . topLevelItem ( i )
            if TWI <> nil then:
                QTreeWidgetItem_setTextAlignment ( TWI , AIndex , AlignmentToQtAlignmentMap [ AAlignment ] )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnSetAutoSize
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnSetAutoSize ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAutoSize : Boolean ):
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetAutoSize' ) then:
        Exit

    if ( csDesigning in ALV . ComponentState ) then:
        exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    if AAutoSize then:
        QtTreeWidget . Header . setResizeMode ( AIndex , QHeaderViewResizeToContents )
    else:
        QtTreeWidget . Header . setResizeMode ( AIndex , QHeaderViewInteractive )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnSetCaption
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnSetCaption ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ACaption : String ):
    var
        Str : WideString
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetCaption' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    TWI := QtTreeWidget . headerItem
    if TWI <> NiL then:
        Str := {%H-} ACaption
        QTreeWidgetItem_setText ( TWI , AIndex , @ Str )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnSetImage
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AImageIndex : Integer ):
    var
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        Bmp : TBitmap
        ImgListRes : TScaledImageListResolution
        AIcon : QIconH
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetImage' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    TWI := QtTreeWidget . headerItem
    if TWI <> NiL then:
        GetCurrentImages ( ALV , ImgListRes )
        if ImgListRes . Valid and ( ImgListRes . Count > 0 ) and ( ( AImageIndex >= 0 ) and ( AImageIndex < ImgListRes . Count ) ) then:
            Bmp := TBitmap . Create
            try:
                ImgListRes . GetBitmap ( AImageIndex , Bmp )
                AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                QTreeWidgetItem_setIcon ( TWI , AIndex , AIcon )
                QIcon_destroy ( AIcon )
            finally:
                Bmp . Free

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnSetMinWidth
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnSetMinWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMinWidth : integer ):
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetMinWidth' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    QtTreeWidget . MinColSize [ AIndex ] := AMinWidth

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnSetWidth
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnSetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AWidth : Integer ):
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetWidth' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    QtTreeWidget . ColWidth [ AIndex ] := AWidth

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ColumnSetVisible
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ColumnSetVisible ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AVisible : Boolean ):
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetVisible' ) then:
        Exit

    // TODO: columns in vsIcon mode
    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )
    QtTreeWidget . ColVisible [ AIndex ] := AVisible

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemDelete
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ItemDelete ( const ALV : TCustomListView ; const AIndex : Integer ):
    var
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'ItemDelete' ) then:
        Exit
    if IsIconView ( ALV ) then:
        TQtListWidget ( ALV . Handle ) . removeItem ( AIndex )
    else:
        TQtListWidget ( ALV . Handle ) . BeginUpdate
        try:
            QtTreeWidget := TQtTreeWidget ( ALV . Handle )
            QtTreeWidget . DeleteItem ( AIndex )
        finally:
            TQtListWidget ( ALV . Handle ) . EndUpdate

class procedure TQtWSCustomListView . ItemExchange ( const ALV : TCustomListView ; AItem : TListItem ; const AIndex1 , AIndex2 : Integer ):
    var
        QtTreeWidget : TQtTreeWidget
        QtListWidget : TQtListWidget
    if not WSCheckHandleAllocated ( ALV , 'ItemExchange' ) then:
        Exit
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        QtListWidget . BeginUpdate
        QtListWidget . ExchangeItems ( AIndex1 , AIndex2 )
        QtListWidget . EndUpdate
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        QtTreeWidget . BeginUpdate
        QtTreeWidget . ExchangeItems ( AIndex1 , AIndex2 )
        QtTreeWidget . EndUpdate

class procedure TQtWSCustomListView . ItemMove ( const ALV : TCustomListView ; AItem : TListItem ; const AFromIndex , AToIndex : Integer ):
    var
        QtTreeWidget : TQtTreeWidget
        QtListWidget : TQtListWidget
    if not WSCheckHandleAllocated ( ALV , 'ItemMove' ) then:
        Exit
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        QtListWidget . BeginUpdate
        QtListWidget . MoveItem ( AFromIndex , AToIndex )
        QtListWidget . EndUpdate
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        QtTreeWidget . BeginUpdate
        QtTreeWidget . MoveItem ( AFromIndex , AToIndex )
        QtTreeWidget . EndUpdate

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemGetChecked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . ItemGetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ) : Boolean:
    var
        QtTreeWidget : TQtTreeWidget
        LWI : QListWidgetItemH
        AState : QtCheckState
    if not WSCheckHandleAllocated ( ALV , 'ItemGetChecked' ) then:
        Exit ( False )

    Result := ALV . CheckBoxes
    if not Result then:
        exit

    if IsIconView ( ALV ) then:
        AState := QtUnChecked
        LWI := TQtListWidget ( ALV . Handle ) . getItem ( AIndex )
        if LWI <> nil then:
            AState := TQtListWidget ( ALV . Handle ) . GetItemLastCheckState ( LWI )
        Result := AState = QtChecked
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        Result := QtTreeWidget . ItemChecked [ AIndex ]

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemGetPosition
  Params:  None
  Returns: TPoint
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . ItemGetPosition ( const ALV : TCustomListView ; const AIndex : Integer ) : TPoint:
    var
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        R : TRect
    if not WSCheckHandleAllocated ( ALV , 'ItemGetPosition' ) then:
        Exit ( Point ( - 1 , - 1 ) )

    R := Rect ( 0 , 0 , 0 , 0 )
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        R := QtListWidget . getVisualItemRect ( QtListWidget . getItem ( AIndex ) )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . topLevelItem ( AIndex )
        R := QtTreeWidget . visualItemRect ( TWI )
    Result . X := R . Left
    Result . Y := R . Top

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemGetState
  Params:  None
  Returns: TPoint
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . ItemGetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean:
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        i : Integer
        Arr : TPtrIntArray
    if not WSCheckHandleAllocated ( ALV , 'ItemGetState' ) then:
        Exit ( False )

    AIsSet := False
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . getItem ( AIndex )
        if LWI <> nil then:
            case AState of:
                lisFocused:
                    AIsSet := LWI = QtListWidget . currentItem
                lisSelected:
                    AIsSet := QtListWidget . getItemSelected ( LWI )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . topLevelItem ( AIndex )
        if TWI <> nil then:
            case AState of:
                lisFocused:
                    AIsSet := TWI = QtTreeWidget . currentItem
                lisSelected:
                    Arr := QtTreeWidget . selectedItems
                    for i := 0 to High ( Arr ) do:
                        TWI := QTreeWidgetItemH ( Arr [ i ] )
                        if AIndex = QtTreeWidget . getRow ( TWI ) then:
                            AIsSet := True
                            break
    Result := True

function CreateTransparentIcon ( const AWidth , AHeight : integer ) : QIconH:
    var
        APixmap : QPixmapH
        AColor : TQColor
    APixmap := QPixmap_create ( AWidth , AHeight )
    QColor_fromRgb ( PQColor ( @ AColor ) , 0 , 0 , 0 , 0 )
    QPixmap_fill ( APixmap , PQColor ( @ AColor ) )
    Result := QIcon_Create ( APixmap )
    QPixmap_Destroy ( APixmap )

class procedure TQtWSCustomListView . ItemSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AImageIndex : Integer ):
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        Bmp : TBitmap
        ImgListRes : TScaledImageListResolution
        AIcon : QIconH
    if not WSCheckHandleAllocated ( ALV , 'ItemSetImage' ) then:
        Exit

    if not Assigned ( TCustomListViewHack ( ALV ) . LargeImages ) and not Assigned ( TCustomListViewHack ( ALV ) . SmallImages ) then:
        exit
    TWI := nil
    LWI := nil
    if IsIconView ( ALV ) then:
        if ASubIndex > 0 then:
            exit
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . getItem ( AIndex )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . topLevelItem ( AIndex )
    if ( TWI <> nil ) or ( LWI <> nil ) then:
        GetCurrentImages ( ALV , ImgListRes )

        if ImgListRes . Valid and ( ( AImageIndex >= 0 ) and ( AImageIndex < ImgListRes . Count ) ) then:
            Bmp := TBitmap . Create
            try:
                ImgListRes . GetBitmap ( AImageIndex , Bmp )
                AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                if LWI <> nil then:
                    QListWidgetItem_setIcon ( LWI , AIcon )
                else:
                    QTreeWidgetItem_setIcon ( TWI , ASubIndex , AIcon )
                QIcon_destroy ( AIcon )
            finally:
                Bmp . Free
        else:
            if Assigned ( TCustomListViewHack ( ALV ) . StateImages ) and ( AItem . StateIndex >= 0 ) then:
                exit
            if LWI <> nil then:
                if ImgListRes . Valid then:
                    AIcon := CreateTransparentIcon ( ImgListRes . Width , ImgListRes . Height )
                    QListWidgetItem_setIcon ( LWI , AIcon )
                    QIcon_Destroy ( AIcon )
                else:
                    QListWidgetItem_setIcon ( LWI , nil )
            else:
                QTreeWidgetItem_setIcon ( TWI , ASubIndex , nil )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemSetChecked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ItemSetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AChecked : Boolean ):
    var
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
        B : Boolean
    if not WSCheckHandleAllocated ( ALV , 'ItemSetChecked' ) then:
        Exit

    if not ALV . CheckBoxes then:
        exit

    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        B := QtListWidget . GetItemLastCheckState ( QtListWidget . getItem ( AIndex ) ) = QtChecked
        if B <> AChecked then:
            QtListWidget . ItemChecked [ AIndex ] := AChecked
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        if QtTreeWidget . ItemChecked [ AIndex ] <> AChecked then:
            QtTreeWidget . ItemChecked [ AIndex ] := AChecked

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemSetState
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ItemSetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ):
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
    if not WSCheckHandleAllocated ( ALV , 'ItemSetState' ) then:
        Exit
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . getItem ( AIndex )
        QtListWidget . BeginUpdate
        case AState of:
            lisFocused:
                QtListWidget . setCurrentItem ( LWI , AIsSet )
            lisSelected:
                if AIsSet and not ALV . MultiSelect then:
                    QtListWidget . setCurrentItem ( LWI )
                QtListWidget . setItemSelected ( LWI , AIsSet )
        QtListWidget . EndUpdate
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        if QtTreeWidget . InUpdate then:
            exit
        // issue #40255
        TWI := QtTreeWidget . topLevelItem ( AIndex )
        QtTreeWidget . BeginUpdate
        case AState of:
            lisFocused:
                QtTreeWidget . setCurrentItem ( TWI )
            lisSelected:
                if ALV . RowSelect and AIsSet and not ALV . MultiSelect then:
                    QtTreeWidget . setCurrentItem ( TWI )
                QtTreeWidget . setItemSelected ( TWI , AIsSet )
        QtTreeWidget . EndUpdate

class procedure TQtWSCustomListView . ItemSetStateImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AStateImageIndex : Integer ):
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        Bmp : TBitmap
        ImgListRes : TScaledImageListResolution
        AImgList : TCustomImageList
        AImgListWidth : Integer
        AIcon : QIconH
    if not WSCheckHandleAllocated ( ALV , 'ItemSetStateImage' ) then:
        Exit

    if not Assigned ( TCustomListViewHack ( ALV ) . StateImages ) then:
        exit
    TWI := nil
    LWI := nil
    if IsIconView ( ALV ) then:
        if ASubIndex > 0 then:
            exit
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . getItem ( AIndex )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . topLevelItem ( AIndex )
    if ( TWI <> nil ) or ( LWI <> nil ) then:
        AImgList := TCustomListViewHack ( ALV ) . StateImages
        AImgListWidth := TCustomListViewHack ( ALV ) . StateImagesWidth
        ImgListRes := AImgList . ResolutionForControl [ AImgListWidth , ALV ]

        if ImgListRes . Valid and ( ( AStateImageIndex >= 0 ) and ( AStateImageIndex < ImgListRes . Count ) ) then:
            Bmp := TBitmap . Create
            try:
                ImgListRes . GetBitmap ( AStateImageIndex , Bmp )
                AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                if LWI <> nil then:
                    QListWidgetItem_setIcon ( LWI , AIcon )
                else:
                    QTreeWidgetItem_setIcon ( TWI , ASubIndex , AIcon )
                QIcon_destroy ( AIcon )
            finally:
                Bmp . Free
        else:
            if LWI <> nil then:
                QListWidgetItem_setIcon ( LWI , nil )
            else:
                QTreeWidgetItem_setIcon ( TWI , ASubIndex , nil )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemInsert
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ItemInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ):
    var
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        Str : WideString
        i : Integer
        AAlignment : QtAlignment
    if not WSCheckHandleAllocated ( ALV , 'ItemInsert' ) then:
        Exit

    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        QtListWidget . Checkable := ALV . Checkboxes
        QtListWidget . insertItem ( AIndex , AItem . Caption )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QTreeWidgetItem_create ( Ord ( QTreeWidgetItemType ) )
        if AItem . Caption <> '' then:
            Str := AItem {%H-} . Caption
        else:
            Str := ''

        if ALV . CheckBoxes then:
            if AItem . Checked then:
                QTreeWidgetItem_setCheckState ( TWI , 0 , QtChecked )
            else:
                QTreeWidgetItem_setCheckState ( TWI , 0 , QtUnchecked )

        AAlignment := QtAlignLeft or QtAlignVCenter
        if TCustomListViewHack ( ALV ) . Columns . Count > 0 then:
            AAlignment := AlignmentToQtAlignmentMap [ ALV . Column [ 0 ] . Alignment ] or QtAlignVCenter

        if Str <> '' then:
            QtTreeWidget . setItemText ( TWI , 0 , Str , AAlignment )

        QtTreeWidget . setItemData ( TWI , 0 , AItem )

        for i := 0 to AItem . SubItems . Count - 1 do:
            AAlignment := QtAlignLeft or QtAlignVCenter
            if ( TCustomListViewHack ( ALV ) . Columns . Count > 0 ) and ( i + 1 < TCustomListViewHack ( ALV ) . Columns . Count ) then:
                AAlignment := AlignmentToQtAlignmentMap [ ALV . Column [ i + 1 ] . Alignment ] or QtAlignVCenter
            if AItem . Subitems . Strings [ i ] <> '' then:
                Str := AItem {%H-} . Subitems . Strings [ i ]
                QtTreeWidget . setItemText ( TWI , i + 1 , Str , AAlignment )
                QtTreeWidget . setItemData ( TWI , i + 1 , AItem )

        QtTreeWidget . insertTopLevelItem ( AIndex , TWI )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemSetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex : Integer ; const AText : String ):
    var
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        Str : WideString
        AAlignment : QtAlignment
    if not WSCheckHandleAllocated ( ALV , 'ItemSetText' ) then:
        Exit

    if IsIconView ( ALV ) then:
        if ASubIndex > 0 Then:
            exit
        QtListWidget := TQtListWidget ( ALV . Handle )

        if not QtListWidget . Checkable and ( TCustomListViewHack ( ALV ) . ViewStyle in [ vsIcon , vsSmallIcon ] ) then:
            AAlignment := QtAlignHCenter or QtAlignTop
        else if ( TCustomListViewHack ( ALV ) . Columns . Count > 0 ) and ( ASubIndex < TCustomListViewHack ( ALV ) . Columns . Count ) then:
            AAlignment := AlignmentToQtAlignmentMap [ ALV . Column [ ASubIndex ] . Alignment ]
        else:
            AAlignment := QtAlignLeft

        if TCustomListViewHack ( ALV ) . ViewStyle = vsList then:
            AAlignment := AAlignment or QtAlignVCenter

        QtListWidget . setItemText ( AIndex , AText , AAlignment )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        Str := {%H-} AText
        TWI := QtTreeWidget . topLevelItem ( AIndex )
        if TWI <> NiL then:
            AAlignment := QtAlignLeft or QtAlignVCenter
            if ( TCustomListViewHack ( ALV ) . Columns . Count > 0 ) and ( ASubIndex < TCustomListViewHack ( ALV ) . Columns . Count ) then:
                AAlignment := AlignmentToQtAlignmentMap [ ALV . Column [ ASubIndex ] . Alignment ] or QtAlignVCenter
            QtTreeWidget . setItemText ( TWI , ASubIndex , Str , AAlignment )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemShow
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . ItemShow ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const PartialOK : Boolean ):
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
    if not WSCheckHandleAllocated ( ALV , 'ItemShow' ) then:
        Exit
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . getItem ( AIndex )
        QtListWidget . setItemVisible ( LWI , True )
        if not PartialOK then:
            QtListWidget . scrollToItem ( AIndex , QAbstractItemViewEnsureVisible )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . topLevelItem ( AIndex )
        QtTreeWidget . setItemVisible ( TWI , True )
        if not PartialOK then:
            QtTreeWidget . scrollToItem ( TWI , QAbstractItemViewEnsureVisible )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.ItemDisplayRect
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . ItemDisplayRect ( const ALV : TCustomListView ; const AIndex , ASubItem : Integer ; ACode : TDisplayCode ) : TRect:
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        Size : TSize
        AIcon : QIconH
        IconRect , ChkBoxRect : TRect
        i : Integer
        APixelMetric : Integer
        ImgListRes : TScaledImageListResolution
    if not WSCheckHandleAllocated ( ALV , 'ItemDisplayRect' ) then:
        Exit

    GetCurrentImages ( ALV , ImgListRes )
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . getItem ( AIndex )
        Result := QtListWidget . getVisualItemRect ( LWI )
        if TCustomListViewHack ( ALV ) . ViewStyle = vsList then:
            if ACode in [ drBounds , drSelectBounds ] then:
                exit
            APixelMetric := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_FocusFrameHMargin , nil , QtListWidget . Widget )
            IconRect := Result
            // always get icon size
            AIcon := QIcon_create ( )
            try:
                QListWidgetItem_icon ( LWI , AIcon )
                if QIcon_isNull ( AIcon ) then:
                    IconRect := Rect ( Result . Left , Result . Top , Result . Right , Result . Bottom )
                else:
                    Size . cx := 0
                    Size . cy := 0
                    QIcon_actualSize ( AIcon , @ Size , @ Size )
                    if ( Size . cx = 0 ) or ( Size . cy = 0 ) then:
                        if ImgListRes . Valid then:
                            IconRect . Right := IconRect . Left + ImgListRes . Width
                    else:
                        IconRect . Right := IconRect . Left + Size . cx
                        IconRect . Bottom := IconRect . Top + Size . cy
            finally:
                QIcon_destroy ( AIcon )

            IconRect . Left += APixelMetric
            IconRect . Right += APixelMetric

            if ACode = drLabel then:
                inc ( Result . Left , APixelMetric + ( IconRect . Right - IconRect . Left ) )
                if ( IconRect . Right - IconRect . Left > 0 ) then:
                    Result . Left += APixelMetric
            else if ACode in [ drIcon ] then:
                Result := IconRect
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . topLevelItem ( AIndex )
        if ( QTreeWidgetItem_columnCount ( TWI ) > 1 ) and ( ASubItem >= 0 ) then:
            Result := QtTreeWidget . visualItemRect ( TWI )
            Result . Left := QTreeView_columnViewportPosition ( QTreeWidgetH ( QtTreeWidget . Widget ) , ASubItem )
            Result . Right := QtTreeWidget . ColWidth [ ASubItem ] + Result . Left
        else:
            Result := QtTreeWidget . visualItemRect ( TWI )

        if ACode = drBounds then:
            QWidget_rect ( QtTreeWidget . viewportWidget , @ IconRect )
            for i := ASubItem + 1 to QtTreeWidget . ColCount - 1 do:
                Result . Right += QtTreeWidget . ColWidth [ i ]
            if Result . Right > IconRect . Right - IconRect . Left then:
                Result . Right := IconRect . Right - IconRect . Left
            exit
        else:
            IconRect := Result
            // always get icon size
            AIcon := QIcon_create ( )
            try:
                QTreeWidgetItem_icon ( TWI , AIcon , ASubItem )
                if QIcon_isNull ( AIcon ) then:
                    IconRect := Rect ( 0 , 0 , 0 , 0 )
                else:
                    Size . cx := 0
                    Size . cy := 0
                    QIcon_actualSize ( AIcon , @ Size , @ Size )
                    if ( Size . cx = 0 ) or ( Size . cy = 0 ) then:
                        if ImgListRes . Valid then:
                            IconRect . Right := IconRect . Left + ImgListRes . Width
                    else:
                        IconRect . Right := IconRect . Left + Size . cx
                        IconRect . Bottom := IconRect . Top + Size . cy
            finally:
                QIcon_destroy ( AIcon )

        ChkBoxRect := Rect ( 0 , 0 , 0 , 0 )
        if QtTreeWidget . Checkable and ( ASubItem = 0 ) then:
            APixelMetric := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_IndicatorWidth , nil , QtTreeWidget . Widget )
            APixelMetric += QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_CheckBoxLabelSpacing , nil , QtTreeWidget . Widget )
            ChkBoxRect := Rect ( 0 , 0 , APixelMetric , APixelMetric )
            if ( ChkBoxRect . Bottom > Result . Bottom - Result . Top ) then:
                ChkBoxRect . Bottom := Result . Bottom - Result . Top

        APixelMetric := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_FocusFrameHMargin , nil , QtTreeWidget . Widget )
        if ACode = drLabel then:
            inc ( Result . Left , APixelMetric + ( IconRect . Right - IconRect . Left ) + ( ChkBoxRect . Right - ChkBoxRect . Left ) )
            if ( IconRect . Right - IconRect . Left > 0 ) then:
                Result . Left += APixelMetric
        else if ACode = drSelectBounds then:
            Result . Left += APixelMetric + ( ChkBoxRect . Right - ChkBoxRect . Left )
            Result . Right := Result . Left + ( QtTreeWidget . ColWidth [ ASubItem ] - APixelMetric )
        else if ACode in [ drIcon ] then:
            if IsRectEmpty ( IconRect ) and ImgListRes . Valid and ( QtTreeWidget . OwnerData or QtTreeWidget . OwnerDrawn ) then:
                IconRect := Rect ( 0 , 0 , ImgListRes . Width , ImgListRes . Height )
                Types . OffsetRect ( IconRect , Result . Left , Result . Top + APixelMetric )
            IconRect . Left += APixelMetric + ( ChkBoxRect . Right - ChkBoxRect . Left )
            IconRect . Right += APixelMetric
            Result := IconRect

class procedure TQtWSCustomListView . BeginUpdate ( const ALV : TCustomListView ):
    var
        QtWidget : TQtWidget
    if not WSCheckHandleAllocated ( ALV , 'BeginUpdate' ) then:
        Exit
    QtWidget := TQtWidget ( ALV . Handle )
    if not QtWidget . InUpdate then:
        QtWidget . setUpdatesEnabled ( False )
    QtWidget . BeginUpdate

class procedure TQtWSCustomListView . EndUpdate ( const ALV : TCustomListView ):
    var
        QtWidget : TQtWidget
    if not WSCheckHandleAllocated ( ALV , 'EndUpdate' ) then:
        Exit
    QtWidget := TQtWidget ( ALV . Handle )
    QtWidget . EndUpdate
    if not QtWidget . InUpdate then:
        QtWidget . setUpdatesEnabled ( True )

class function TQtWSCustomListView . Clear ( const ALV : TCustomListView ) : Boolean:
    var
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'Clear' ) then:
        exit ( false )
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        QtListWidget . ClearItems
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        QtTreeWidget . ClearItems
    ALV . Items . Clear
    Result := true

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.GetFocused
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . GetFocused ( const ALV : TCustomListView ) : Integer:
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
        i : Integer
    if not WSCheckHandleAllocated ( ALV , 'GetFocused' ) then:
        Exit ( - 1 )

    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . currentItem
        if QtListWidget . getItemSelected ( LWI ) then:
            Result := QtListWidget . getRow ( LWI )
        else:
            Result := - 1
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . currentItem
        i := QtTreeWidget . getRow ( TWI )
        if QTreeWidgetItem_isSelected ( TWI ) then:
            Result := i
        else:
            Result := - 1

class function TQtWSCustomListView . GetHitTestInfoAt ( const ALV : TCustomListView ; X , Y : Integer ) : THitTests:
    var
        I , AImgListWidth , Ax : Integer
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
        LWI : QListWidgetItemH
        TWI : QTreeWidgetItemH
        AImgList : TCustomImageList
        AImgListRes : TScaledImageListResolution
        AListSpacing , AFocusFrame : integer
    Result := [ ]
    if not WSCheckHandleAllocated ( ALV , 'GetHitTestInfoAt' ) then:
        Exit
    I := GetItemAt ( ALV , x , y )
    AFocusFrame := 2
    AListSpacing := 4
    {default, we are using pixelMetric() for real spacing}
    AX := 0
    if I >= 0 then:
        Include ( Result , htOnItem )
        if Assigned ( TCustomListViewHack ( ALV ) . LargeImages ) or Assigned ( TCustomListViewHack ( ALV ) . SmallImages ) or Assigned ( TCustomListViewHack ( ALV ) . StateImages ) then:

            if IsIconView ( ALV ) then:
                QtListWidget := TQtListWidget ( ALV . Handle )
                LWI := QtListWidget . getItem ( I )
                AFocusFrame := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_FocusFrameHMargin , nil , QtListWidget . Widget )
                AListSpacing := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_CheckBoxLabelSpacing , nil , QtListWidget . Widget )
                // AItemRect := QtListWidget.getVisualItemRect(LWI);
            else:
                QtTreeWidget := TQtTreeWidget ( ALV . Handle )
                TWI := QtTreeWidget . topLevelItem ( I )
                AFocusFrame := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_FocusFrameHMargin , nil , QtTreeWidget . Widget )
                AListSpacing := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_CheckBoxLabelSpacing , nil , QtTreeWidget . Widget )
                // AItemRect := QtTreeWidget.visualItemRect(TWI);

            if Assigned ( TCustomListViewHack ( ALV ) . StateImages ) and ( ALV . Items [ I ] . StateIndex >= 0 ) then:
                if Assigned ( TWI ) or Assigned ( LWI ) then:
                    AImgList := TCustomListViewHack ( ALV ) . StateImages
                    AImgListWidth := TCustomListViewHack ( ALV ) . StateImagesWidth
                    AImgListRes := AImgList . ResolutionForControl [ AImgListWidth , ALV ]
                    if AImgListRes . Valid then:
                        if ( x >= AListSpacing ) and ( x <= AImgListRes . Width + AFocusFrame ) then:
                            include ( Result , htOnStateIcon )
                        Ax += AImgListRes . Width + AListSpacing

            if Assigned ( TCustomListViewHack ( ALV ) . SmallImages ) and ( ALV . Items [ I ] . ImageIndex >= 0 ) then:
                if Assigned ( TWI ) or Assigned ( LWI ) then:
                    AImgList := TCustomListViewHack ( ALV ) . SmallImages
                    AImgListWidth := TCustomListViewHack ( ALV ) . SmallImagesWidth
                    AImgListRes := AImgList . ResolutionForControl [ AImgListWidth , ALV ]

                    if AImgListRes . Valid and ( x >= AListSpacing ) and ( x <= AImgListRes . Width + AFocusFrame ) then:
                        include ( Result , htOnIcon )
                        Ax += AImgListRes . Width + AListSpacing

            else if Assigned ( TCustomListViewHack ( ALV ) . LargeImages ) and ( ALV . Items [ I ] . ImageIndex >= 0 ) then:
                if Assigned ( TWI ) or Assigned ( LWI ) then:
                    AImgList := TCustomListViewHack ( ALV ) . LargeImages
                    AImgListWidth := TCustomListViewHack ( ALV ) . LargeImagesWidth
                    AImgListRes := AImgList . ResolutionForControl [ AImgListWidth , ALV ]

                    if AImgListRes . Valid and ( x >= AListSpacing ) and ( x <= AImgListRes . Width + AFocusFrame ) then:
                        include ( Result , htOnIcon )
                        Ax += AImgListRes . Width + AListSpacing

            if [ htOnIcon , htOnStateIcon ] * Result = [ ] then:
                if x >= ( AX + AFocusFrame ) then:
                    include ( Result , htOnLabel )
    else:
        if PtInRect ( ALV . ClientRect , Point ( x , y ) ) then:
            Result := [ THitTest . htNowhere ]

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.GetItemAt
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . GetItemAt ( const ALV : TCustomListView ; x , y : integer ) : Integer:
    var
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        TWI : QTreeWidgetItemH
    if not WSCheckHandleAllocated ( ALV , 'GetItemAt' ) then:
        Exit ( - 1 )
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        LWI := QtListWidget . itemAt ( x , y )
        Result := QtListWidget . getRow ( LWI )
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        TWI := QtTreeWidget . itemAt ( x , y )
        Result := QtTreeWidget . getRow ( TWI )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.GetSelCount
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . GetSelCount ( const ALV : TCustomListView ) : Integer:
    if not WSCheckHandleAllocated ( ALV , 'GetSelCount' ) then:
        Exit ( - 1 )
    if IsIconView ( ALV ) then:
        Result := TQtListWidget ( ALV . Handle ) . getSelCount
    else:
        Result := TQtTreeWidget ( ALV . Handle ) . selCount

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.GetSelection
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . GetSelection ( const ALV : TCustomListView ) : Integer:
    var
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
        FPInts : TPtrIntArray
    if not WSCheckHandleAllocated ( ALV , 'GetSelection' ) then:
        Exit ( - 1 )
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        FPInts := QtListWidget . selectedItems
    else:
        {implement selection event so we can return Alv.Selected.Index}
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        FPInts := QtTreeWidget . selectedItems
    if Length ( FPInts ) > 0 then:
        Result := FPInts [ 0 ]
    else:
        Result := - 1

class function TQtWSCustomListView . GetTopItem ( const ALV : TCustomListView ) : Integer:
    var
        QtItemView : TQtAbstractItemView
    Result := - 1
    if not WSCheckHandleAllocated ( ALV , 'GetTopItem' ) then:
        Exit
    // according to embarcadero docs this should return
    // only for vsList and vsReport
    if not ( TCustomListViewHack ( ALV ) . ViewStyle in [ vsList , vsReport ] ) then:
        exit
    QtItemView := TQtAbstractItemView ( ALV . Handle )
    Result := QtItemView . getTopItem

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.InternalUpdateItems
  Params:  TCustomListView
  Returns: Nothing
  Sync TCustomListView with QTreeWidget items.
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . InternalUpdateItems ( const AList : TCustomListView ):
    var
        QtTreeWidget : TQtTreeWidget
        i , j : Integer
        AItem : TListItem
        WStr : WideString
        Item : QTreeWidgetItemH
        AAlignment : QtAlignment
        Bmp : TBitmap
        ImgListRes : TScaledImageListResolution
        AIcon : QIconH
    QtTreeWidget := TQtTreeWidget ( AList . Handle )

    GetCurrentImages ( AList , ImgListRes )

    BeginUpdate ( AList )
    try:
        for i := 0 to AList . Items . Count - 1 do:
            AItem := AList . Items [ i ]
            WStr := AItem {%H-} . Caption
            Item := QtTreeWidget . topLevelItem ( i )
            QtTreeWidget . setItemText ( Item , 0 , WStr , AlignmentToQtAlignmentMap [ AList . Column [ 0 ] . Alignment ] or QtAlignVCenter )
            QtTreeWidget . setItemData ( Item , 0 , AItem )
            if AList . Checkboxes then:
                if RestoreItemCheckedAfterSort ( AList ) then:
                    // when true checkboxes are fixed by LCL, so we uncheck each item first
                    // look at TCustomListView.SortWithParams. issue #38137
                    QtTreeWidget . ItemChecked [ i ] := False
                else:
                    if AItem . Checked then:
                        QTreeWidgetItem_setCheckState ( Item , 0 , QtChecked )
                    else:
                        QTreeWidgetItem_setCheckState ( Item , 0 , QtUnChecked )

            if ImgListRes . Valid and ( ImgListRes . Count > 0 ) and ( ( AItem . ImageIndex >= 0 ) and ( AItem . ImageIndex < ImgListRes . Count ) ) then:
                Bmp := TBitmap . Create
                try:
                    ImgListRes . GetBitmap ( AItem . ImageIndex , Bmp )
                    AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                    QTreeWidgetItem_setIcon ( Item , 0 , AIcon )
                    QIcon_Destroy ( AIcon )
                finally:
                    Bmp . Free
            else:
                QTreeWidgetItem_setIcon ( Item , 0 , nil )

            // subitems
            for j := 0 to AItem . SubItems . Count - 1 do:
                AAlignment := QtAlignLeft
                if ( TCustomListViewHack ( AList ) . Columns . Count > 0 ) and ( j + 1 < TCustomListViewHack ( AList ) . Columns . Count ) then:
                    AAlignment := AlignmentToQtAlignmentMap [ TCustomListViewHack ( AList ) . Column [ j + 1 ] . Alignment ]
                WStr := AItem {%H-} . Subitems . Strings [ j ]
                QtTreeWidget . setItemText ( Item , j + 1 , WStr , AAlignment or QtAlignVCenter )
                QtTreeWidget . setItemData ( Item , j + 1 , AItem )
                if ImgListRes . Valid and ( ImgListRes . Count > 0 ) and ( AItem . SubItemImages [ j ] >= 0 ) then:
                    Bmp := TBitmap . Create
                    try:
                        ImgListRes . GetBitmap ( AItem . SubItemImages [ j ] , Bmp )
                        AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                        QTreeWidgetItem_setIcon ( Item , j + 1 , AIcon )
                        QIcon_destroy ( AIcon )
                    finally:
                        Bmp . Free
                else:
                    QTreeWidgetItem_setIcon ( Item , j + 1 , nil )

    finally:
        EndUpdate ( AList )

class procedure TQtWSCustomListView . GetCurrentImages ( const ALV : TCustomListView ; out AImgListRes : TScaledImageListResolution ):
    var
        LV : TCustomListViewHack
        AImgList : TCustomImageList
        AImgListWidth : Integer
    LV := TCustomListViewHack ( ALV )
    case LV . ViewStyle of:
        vsIcon:
            AImgList := LV . LargeImages
            AImgListWidth := LV . LargeImagesWidth
        vsSmallIcon , vsReport , vsList:
            AImgList := LV . SmallImages
            AImgListWidth := LV . SmallImagesWidth
        else:
            AImgList := nil
            AImgListWidth := 0
    if AImgList = nil then:
        AImgList := LV . StateImages
        AImgListWidth := LV . StateImagesWidth
    if AImgList <> nil then:
        AImgListRes := AImgList . ResolutionForControl [ AImgListWidth , ALV ]
    else:
        AImgListRes := TScaledImageListResolution . Create ( nil , 0 )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.SetSort
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListView . SetSort ( const ALV : TCustomListView ; const AType : TSortType ; const AColumn : Integer ; const ASortDirection : TSortDirection ):
    var
        QtTreeWidget : TQtTreeWidget
        {$IFDEF TEST_QT_SORTING}
        StdModel : QStandardItemModelH
        {$ENDIF}
    if not WSCheckHandleAllocated ( ALV , 'SetSort' ) then:
        Exit

    if ( csDesigning in ALV . ComponentState ) then:
        exit

    if IsIconView ( ALV ) then:
        exit

    QtTreeWidget := TQtTreeWidget ( ALV . Handle )

    if AType = stNone then:
        QtTreeWidget . Header . SetSortIndicatorVisible ( False )
    else:
        {$IFDEF TEST_QT_SORTING}
        // QTreeWidget crashes sometimes on changing sort role (possible qt bug).
        // need deeper investigation.
        if QtTreeWidget . ItemCount > 0 then:
            StdModel := QStandardItemModelH ( QtTreeWidget . getModel )
            if QStandardItemModel_sortRole ( StdModel ) <> Ord ( QtUserRole ) then:
                QStandardItemModel_setSortRole ( StdModel , Ord ( QtUserRole ) )
        {$ELSE}
        with QtTreeWidget do:
            Header . SetSortIndicatorVisible ( True )
            if ( AColumn >= 0 ) and ( AColumn < ColCount ) then:
                Header . SetSortIndicator ( AColumn , QtSortOrder ( Ord ( ASortDirection ) ) )
                if ItemCount > 0 then:
                    InternalUpdateItems ( ALV )
        {$ENDIF}

{------------------------------------------------------------------------------
  Method: TQtWSCustomListView.GetBoundingRect
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListView . GetBoundingRect ( const ALV : TCustomListView ) : TRect:
    if not WSCheckHandleAllocated ( ALV , 'GetBoundingRect' ) then:
        Exit ( Rect ( 0 , 0 , 0 , 0 ) )
    Result := TQtWidget ( ALV . Handle ) . getFrameGeometry

class function TQtWSCustomListView . GetViewOrigin ( const ALV : TCustomListView ) : TPoint:
    var
        QtItemView : TQtAbstractItemView
    Result := Point ( 0 , 0 )
    if not WSCheckHandleAllocated ( ALV , 'GetViewOrigin' ) then:
        Exit
    QtItemView := TQtAbstractItemView ( ALV . Handle )
    Result := QtItemView . getViewOrigin

class function TQtWSCustomListView . GetVisibleRowCount ( const ALV : TCustomListView ) : Integer:
    Result := 0
    if not WSCheckHandleAllocated ( ALV , 'GetVisibleRowCount' ) then:
        Exit
    Result := TQtAbstractItemView ( ALV . Handle ) . getVisibleRowCount

class function TQtWSCustomListView . RestoreItemCheckedAfterSort ( const ALV : TCustomListView ) : Boolean:
    Result := True

class procedure TQtWSCustomListView . SelectAll ( const ALV : TCustomListView ; const AIsSet : Boolean ):
    if not WSCheckHandleAllocated ( ALV , 'SelectAll' ) then:
        Exit
    if AIsSet then:
        QAbstractItemView_selectAll ( QAbstractItemViewH ( TQtWidget ( ALV . Handle ) . Widget ) )
    else:
        QAbstractItemView_clearSelection ( QAbstractItemViewH ( TQtWidget ( ALV . Handle ) . Widget ) )

class procedure TQtWSCustomListView . SetAllocBy ( const ALV : TCustomListView ; const AValue : Integer ):
    var
        QtList : TQtListWidget
        NewValue : integer
    if not WSCheckHandleAllocated ( ALV , 'SetAllocBy' ) then:
        Exit
    if TCustomListViewHack ( ALV ) . ViewStyle <> vsReport then:
        NewValue := AValue
        if NewValue < 0 then:
            NewValue := 0
        QtList := TQtListWidget ( ALV . Handle )
        if NewValue > 0 then:
            QtList . setLayoutMode ( QListViewBatched )
            QtList . BatchSize := NewValue
        else:
            QtList . setLayoutMode ( QListViewSinglePass )

class procedure TQtWSCustomListView . SetIconArrangement ( const ALV : TCustomListView ; const AValue : TIconArrangement ):
    var
        QtList : TQtListWidget
    if not WSCheckHandleAllocated ( ALV , 'SetIconArrangement' ) then:
        Exit
    if IsIconView ( ALV ) then:
        QtList := TQtListWidget ( ALV . Handle )
        if QtList . ViewStyle <> Ord ( vsList ) then:
            QtList . setViewFlow ( IconArngToQListFlow [ AValue ] )

class procedure TQtWSCustomListView . SetImageList ( const ALV : TCustomListView ; const AList : TListViewImageList ; const AValue : TCustomImageListResolution ):
    if not WSCheckHandleAllocated ( ALV , 'SetImageList' ) then:
        Exit
    if not ALV . OwnerData then:
        RecreateWnd ( ALV )

class procedure TQtWSCustomListView . SetItemsCount ( const ALV : TCustomListView ; const Avalue : Integer ):
    var
        QtListWidget : TQtListWidget
        QtTreeWidget : TQtTreeWidget
    if not WSCheckHandleAllocated ( ALV , 'SetItemsCount' ) then:
        Exit
    if IsIconView ( ALV ) then:
        QtListWidget := TQtListWidget ( ALV . Handle )
        QtListWidget . ItemCount := AValue
    else:
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        QtTreeWidget . ItemCount := AValue

class procedure TQtWSCustomListView . SetOwnerData ( const ALV : TCustomListView ; const AValue : Boolean ):
    var
        QtItemView : TQtAbstractItemView
    if not WSCheckHandleAllocated ( ALV , 'SetOwnerData' ) then:
        Exit
    QtItemView := TQtAbstractItemView ( ALV . Handle )
    QtItemView . OwnerData := AValue

class procedure TQtWSCustomListView . SetProperty ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean ):
    const
        BoolToSelectionMode : array [ Boolean ] of QAbstractItemViewSelectionMode = ( QAbstractItemViewSingleSelection , QAbstractItemViewExtendedSelection )
        BoolToSelectionBehavior : array [ Boolean ] of QAbstractItemViewSelectionBehavior = ( QAbstractItemViewSelectItems , QAbstractItemViewSelectRows )
        // QAbstractItemViewSelectedClicked,
        BoolToEditTriggers : array [ Boolean ] of QAbstractItemViewEditTriggers = ( QAbstractItemViewNoEditTriggers , QAbstractItemViewNoEditTriggers )
    var
        SavedCheckable : Boolean
        QtItemView : TQtAbstractItemView
    if not WSCheckHandleAllocated ( ALV , 'SetProperty' ) then:
        Exit
    QtItemView := TQtAbstractItemView ( ALV . Handle )
    case AProp of:
        lvpAutoArrange:
            if IsIconView ( ALV ) and ( TQtListWidget ( ALV . Handle ) . ViewStyle <> Ord ( vsList ) ) then:
                TQtListWidget ( ALV . Handle ) . setWrapping ( AIsSet )
        lvpCheckboxes:
            SavedCheckable := QtItemView . Checkable
            QtItemView . Checkable := AIsSet
            if SavedCheckable <> AIsSet then:
                RecreateWnd ( ALV )
        lvpMultiSelect:
            if ( QtItemView . getSelectionMode <> QAbstractItemViewNoSelection ) then:
                QtItemView . setSelectionMode ( BoolToSelectionMode [ AIsSet ] )
        lvpShowColumnHeaders:
            if not IsIconView ( ALV ) then:
                with TQtTreeWidget ( ALV . Handle ) do:
                    setHeaderVisible ( AIsSet and ( TCustomListViewHack ( ALV ) . ViewStyle = vsReport ) and ( TCustomListViewHack ( ALV ) . Columns . Count > 0 ) )
        lvpOwnerDraw:;
        // utilized automatically.
        lvpReadOnly:
            QtItemView . setEditTriggers ( BoolToEditTriggers [ AIsSet ] )
        lvpRowSelect:
            if not IsIconView ( ALV ) then:
                TQtTreeWidget ( ALV . Handle ) . setAllColumnsShowFocus ( AIsSet )
            QtItemView . setSelectionBehavior ( BoolToSelectionBehavior [ AIsSet ] )
        lvpWrapText:
            QtItemView . setWordWrap ( AIsSet )
        lvpHideSelection:
            QtItemView . HideSelection := AIsSet

class procedure TQtWSCustomListView . SetProperties ( const ALV : TCustomListView ; const AProps : TListViewProperties ):
    var
        i : TListViewProperty
    if not WSCheckHandleAllocated ( ALV , 'SetProperties' ) then:
        Exit
    for i := Low ( TListViewProperty ) to High ( TListViewProperty ) do:
        SetProperty ( ALV , i , i in AProps )

class procedure TQtWSCustomListView . SetScrollBars ( const ALV : TCustomListView ; const AValue : TScrollStyle ):
    var
        QtItemView : TQtAbstractItemView
    if not WSCheckHandleAllocated ( ALV , 'SetScrollBars' ) then:
        Exit
    QtItemView := TQtAbstractItemView ( ALV . Handle )
    {always reset before applying new TScrollStyle}
    QtItemView . setScrollStyle ( ssNone )
    if AValue <> ssNone then:
        QtItemView . setScrollStyle ( AValue )

class procedure TQtWSCustomListView . SetViewStyle ( const ALV : TCustomListView ; const Avalue : TViewStyle ):
    var
        QtItemView : TQtAbstractItemView
        QtListWidget : TQtListWidget
        LWI : QListWidgetItemH
        QtTreeWidget : TQtTreeWidget
        ItemViewWidget : QAbstractItemViewH
        Item : QTreeWidgetItemH
        Size : TSize
        x : Integer
        j : Integer
        ImgListRes : TScaledImageListResolution
    if not WSCheckHandleAllocated ( ALV , 'SetViewStyle' ) then:
        Exit
    QtItemView := TQtAbstractItemView ( ALV . Handle )

    if ( QtItemView . ViewStyle <> Ord ( AValue ) ) then:
        RecreateWnd ( ALV )
        exit

    if IsIconView ( ALV ) then:
        QtTreeWidget := Nil
        // Suppress compiler warning.
        QtListWidget := TQtListWidget ( ALV . Handle )
        ItemViewWidget := QListWidgetH ( QtListWidget . Widget )
        QtListWidget . OwnerDrawn := False
    else:
        QtListWidget := Nil
        // Suppress compiler warning.
        QtTreeWidget := TQtTreeWidget ( ALV . Handle )
        ItemViewWidget := QTreeWidgetH ( QtTreeWidget . Widget )
        with QtTreeWidget do:
            setHeaderVisible ( TCustomListViewHack ( ALV ) . ShowColumnHeaders and ( AValue = vsReport ) and ( TCustomListViewHack ( ALV ) . Columns . Count > 0 ) )
    GetCurrentImages ( ALV , ImgListRes )
    if ImgListRes . Valid then:
        Size . cy := ImgListRes . Height
        Size . cx := ImgListRes . Width
    else:
        case AValue of:
            vsIcon:
                Size . cx := GetPixelMetric ( QStylePM_IconViewIconSize , nil , ItemViewWidget )
            vsSmallIcon:
                Size . cx := GetPixelMetric ( QStylePM_ListViewIconSize , nil , ItemViewWidget )
            else:
                Size . cx := 0
        Size . cy := Size . cx
    if AValue in [ vsList , vsReport ] then:
        TQtAbstractItemView ( ALV . Handle ) . OwnerDrawn := TCustomListViewHack ( ALV ) . IsCustomDrawn ( dtControl , cdPrePaint ) or ( TCustomListViewHack ( ALV ) . OwnerDraw and ( TCustomListViewHack ( ALV ) . ViewStyle = vsReport ) )
    TQtAbstractItemView ( ALV . Handle ) . IconSize := Size

    if IsIconView ( ALV ) then:
        LWI := QtListWidget . getItem ( 0 )
        if LWI <> nil then:
            X := Size . CY
            QListWidgetItem_sizeHint ( LWI , @ Size )
            Size . Cy := X
            QListWidgetItem_setSizeHint ( LWI , @ Size )
    else:
        Item := QtTreeWidget . topLevelItem ( 0 )
        if Item <> nil then:
            X := Size . CY
            QTreeWidgetItem_sizeHint ( Item , @ Size , 0 )
            Size . Cy := X
            QTreeWidgetItem_setSizeHint ( Item , 0 , @ Size )

            for j := 0 to QtTreeWidget . ColCount - 1 do:
                Item := QtTreeWidget . itemAt ( j , 0 )
                QTreeWidgetItem_setSizeHint ( Item , j , @ Size )
        QtTreeWidget . UniformRowHeights := True

end.
