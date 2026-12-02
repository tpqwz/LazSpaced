{
 *****************************************************************************
 *                             Gtk3WSComCtrls.pp                             *
 *                             -----------------                             * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk3WSComCtrls

{$mode objfpc}
{$H+}
{$I gtk3defines.inc}

interface

// libs
// RTL, FCL
// LCL
// LazUtils
// widgetset
uses LazGtk3 , LazGdk3 , LazGlib2 , LazGObject2 , LazGdkPixbuf2 , Types , Classes , Math , Sysutils , LCLType , Controls , Graphics , StdCtrls , ComCtrls , Forms , ImgList , InterfaceBase , LazLogger , WSComCtrls , WSLCLClasses , WSControls , WSProc , gtk3widgets , gtk3int

type
    { TGtk3WSCustomPage }

    TGtk3WSCustomPage = class ( TWSCustomPage ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean; override;
        class procedure SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class procedure UpdateProperties ( const ACustomPage : TCustomPage ); override;

    { TGtk3WSCustomTabControl }

    TGtk3WSCustomTabControl = class ( TWSCustomTabControl ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean; override;
        class procedure AddPage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AIndex : integer ); override;
        class procedure MovePage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const NewIndex : integer ); override;
        class procedure RemovePage ( const ATabControl : TCustomTabControl ; const AIndex : integer ); override;
        class function GetCapabilities : TCTabControlCapabilities; override;
        class function GetNotebookMinTabHeight ( const AWinControl : TWinControl ) : integer; override;
        class function GetNotebookMinTabWidth ( const AWinControl : TWinControl ) : integer; override;
        class function GetTabIndexAtPos ( const ATabControl : TCustomTabControl ; const AClientPos : TPoint ) : integer; override;
        class function GetTabRect ( const ATabControl : TCustomTabControl ; const AIndex : Integer ) : TRect; override;
        class function GetDesignInteractive ( const AWinControl : TWinControl ; AClientPos : TPoint ) : Boolean; override;
        class procedure SetPageIndex ( const ATabControl : TCustomTabControl ; const AIndex : integer ); override;
        class procedure SetTabCaption ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AText : string ); override;
        class procedure SetTabPosition ( const ATabControl : TCustomTabControl ; const ATabPosition : TTabPosition ); override;
        class procedure ShowTabs ( const ATabControl : TCustomTabControl ; AShowTabs : boolean ); override;
        class procedure UpdateProperties ( const ATabControl : TCustomTabControl ); override;

    { TGtk3WSStatusBar }

    TGtk3WSStatusBar = class ( TWSStatusBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class procedure PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ); override;
        class procedure SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ); override;
        class procedure Update ( const AStatusBar : TStatusBar ); override;
        class procedure SetSizeGrip ( const AStatusBar : TStatusBar ; {%H-} SizeGrip : Boolean ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;

    { TGtk3WSTabSheet }

    TGtk3WSTabSheet = class ( TWSTabSheet ):
        published

    { TGtk3WSPageControl }

    TGtk3WSPageControl = class ( TWSPageControl ):
        published

    { TGtk3WSCustomListView }

    TGtk3WSCustomListView = class ( TWSCustomListView ):
        private
        class procedure SetPropertyInternal ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean )
        class procedure AddRemoveCheckboxRenderer ( const ALV : TCustomListView ; const Add : Boolean )
        published
        // columns
        class procedure ColumnDelete ( const ALV : TCustomListView ; const AIndex : Integer ); override;
        class function ColumnGetWidth ( const ALV : TCustomListView ; const {%H-} AIndex : Integer ; const AColumn : TListColumn ) : Integer; override;
        class procedure ColumnInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ); override;
        class procedure ColumnMove ( const ALV : TCustomListView ; const AOldIndex , ANewIndex : Integer ; const {%H-} AColumn : TListColumn ); override;
        class procedure ColumnSetAlignment ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AAlignment : TAlignment ); override;
        class procedure ColumnSetAutoSize ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AAutoSize : Boolean ); override;
        class procedure ColumnSetCaption ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const ACaption : String ); override;
        class procedure ColumnSetImage ( const ALV : TCustomListView ; const {%H-} AIndex : Integer ; const {%H-} AColumn : TListColumn ; const {%H-} AImageIndex : Integer ); override;
        class procedure ColumnSetMaxWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AMaxWidth : Integer ); override;
        class procedure ColumnSetMinWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AMinWidth : integer ); override;
        class procedure ColumnSetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AWidth : Integer ); override;
        class procedure ColumnSetVisible ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AVisible : Boolean ); override;
        // items
        class procedure ColumnSetSortIndicator ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ); override;
        class procedure ItemDelete ( const ALV : TCustomListView ; const AIndex : Integer ); override;
        class function ItemDisplayRect ( const ALV : TCustomListView ; const AIndex , ASubItem : Integer ; {%H-} ACode : TDisplayCode ) : TRect; override;
        class procedure ItemExchange ( const ALV : TCustomListView ; {%H-} AItem : TListItem ; const AIndex1 , AIndex2 : Integer ); override;
        class procedure ItemMove ( const ALV : TCustomListView ; {%H-} AItem : TListItem ; const AFromIndex , AToIndex : Integer ); override;
        class function ItemGetChecked ( const {%H-} ALV : TCustomListView ; const {%H-} AIndex : Integer ; const AItem : TListItem ) : Boolean; override;
        // returns True if supported
        class function ItemGetState ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean; override;
        class procedure ItemInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ); override;
        class procedure ItemSetChecked ( const ALV : TCustomListView ; const {%H-} AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} AChecked : Boolean ); override;
        class procedure ItemSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} ASubIndex , AImageIndex : Integer ); override;
        class procedure ItemSetState ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ); override;
        class procedure ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} ASubIndex : Integer ; const {%H-} AText : String ); override;
        class procedure ItemShow ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} PartialOK : Boolean ); override;
        class function ItemGetPosition ( const ALV : TCustomListView ; const AIndex : Integer ) : TPoint; override;
        // lv
        class procedure ItemUpdate ( const ALV : TCustomListView ; const {%H-} AIndex : Integer ; const {%H-} AItem : TListItem ); override;
        // class procedure DestroyHandle(const AWinControl: TWinControl); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure BeginUpdate ( const ALV : TCustomListView ); override;
        class procedure EndUpdate ( const ALV : TCustomListView ); override;
        class function GetBoundingRect ( const ALV : TCustomListView ) : TRect; override;
        class function GetDropTarget ( const ALV : TCustomListView ) : Integer; override;
        class function GetHoverTime ( const ALV : TCustomListView ) : Integer; override;
        class function GetItemAt ( const ALV : TCustomListView ; x , y : integer ) : Integer; override;
        class function GetSelCount ( const ALV : TCustomListView ) : Integer; override;
        class function GetSelection ( const ALV : TCustomListView ) : Integer; override;
        class function GetTopItem ( const ALV : TCustomListView ) : Integer; override;
        class function GetViewOrigin ( const ALV : TCustomListView ) : TPoint; override;
        class function GetVisibleRowCount ( const ALV : TCustomListView ) : Integer; override;
        class procedure SelectAll ( const ALV : TCustomListView ; const AIsSet : Boolean ); override;
        class procedure SetAllocBy ( const ALV : TCustomListView ; const {%H-} AValue : Integer ); override;
        class procedure SetDefaultItemHeight ( const ALV : TCustomListView ; const {%H-} AValue : Integer ); override;
        class procedure SetHotTrackStyles ( const ALV : TCustomListView ; const {%H-} AValue : TListHotTrackStyles ); override;
        //    class procedure SetIconOptions(const ALV: TCustomListView; const AValue: TIconOptions); override;
        class procedure SetHoverTime ( const ALV : TCustomListView ; const {%H-} AValue : Integer ); override;
        class procedure SetImageList ( const ALV : TCustomListView ; const AList : TListViewImageList ; const AValue : TCustomImageListResolution ); override;
        class procedure SetItemsCount ( const ALV : TCustomListView ; const {%H-} Avalue : Integer ); override;
        class procedure SetProperty ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean ); override;
        class procedure SetProperties ( const ALV : TCustomListView ; const AProps : TListViewProperties ); override;
        class procedure SetScrollBars ( const ALV : TCustomListView ; const AValue : TScrollStyle ); override;
        class procedure SetSort ( const ALV : TCustomListView ; const {%H-} AType : TSortType ; const {%H-} AColumn : Integer ; const {%H-} ASortDirection : TSortDirection ); override;
        class procedure SetViewOrigin ( const ALV : TCustomListView ; const AValue : TPoint ); override;
        class procedure SetViewStyle ( const ALV : TCustomListView ; const AValue : TViewStyle ); override;

    { TGtk3WSListView }

    TGtk3WSListView = class ( TWSListView ):
        published

    { TGtk3WSProgressBar }

    TGtk3WSProgressBar = class ( TWSProgressBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ApplyChanges ( const AProgressBar : TCustomProgressBar ); override;
        class procedure SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ); override;
        class procedure SetStyle ( const AProgressBar : TCustomProgressBar ; const NewStyle : TProgressBarStyle ); override;

    { TGtk3WSCustomUpDown }

    TGtk3WSCustomUpDown = class ( TWSCustomUpDown ):
        published

    { TGtk3WSUpDown }

    TGtk3WSUpDown = class ( TWSUpDown ):
        published

    { TGtk3WSToolButton }

    TGtk3WSToolButton = class ( TWSToolButton ):
        published

    { TGtk3WSToolBar }

    TGtk3WSToolBar = class ( TWSToolBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TGtk3WSTrackBar }

    TGtk3WSTrackBar = class ( TWSTrackBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ApplyChanges ( const ATrackBar : TCustomTrackBar ); override;
        class function GetPosition ( const ATrackBar : TCustomTrackBar ) : integer; override;
        class procedure SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ); override;
        class procedure SetOrientation ( const ATrackBar : TCustomTrackBar ; const {%H-} AOrientation : TTrackBarOrientation ); override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;

    { TGtk3WSCustomTreeView }

    TGtk3WSCustomTreeView = class ( TWSCustomTreeView ):
        published

    { TGtk3WSTreeView }

    TGtk3WSTreeView = class ( TWSTreeView ):
        published

implementation
uses gtk3procs , Gtk3CellRenderer , gtk3objects

{ TGtk3WSTrackBar }

class function TGtk3WSTrackBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        ATrack : TGtk3TrackBar
        APt : TPoint
    ATrack := TGtk3TrackBar . Create ( AWinControl , AParams )
    Result := TLCLHandle ( ATrack )

class procedure TGtk3WSTrackBar . ApplyChanges ( const ATrackBar : TCustomTrackBar ):
    var
        ATrack : TGtk3TrackBar
        APt : TPoint
    // inherited ApplyChanges(ATrackBar);
    if not WSCheckHandleAllocated ( ATrackBar , 'ApplyChanges' ) then:
        Exit
    ATrack := TGtk3TrackBar ( ATrackBar . Handle )
    APt . X := ATrackBar . Min
    APt . Y := ATrackBar . Max
    ATrack . BeginUpdate
    ATrack . Range := APt
    ATrack . Position := ATrackBar . Position
    ATrack . SetStep ( ATrackBar . Frequency , ATrackBar . PageSize )
    ATrack . SetScalePos ( ATrackBar . ScalePos )
    ATrack . SetTickMarks ( ATrackbar . TickMarks , ATrackBar . TickStyle )
    ATrack . SetShowSelRange ( ATrackBar . ShowSelRange )
    ATrack . Reversed := ATrackBar . Reversed
    ATrack . EndUpdate

class function TGtk3WSTrackBar . GetPosition ( const ATrackBar : TCustomTrackBar ) : integer:
    if not WSCheckHandleAllocated ( ATrackBar , 'GetPosition' ) then:
        Exit ( 0 )
    Result := TGtk3TrackBar ( ATrackBar . Handle ) . Position

class procedure TGtk3WSTrackBar . SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ):
    if not WSCheckHandleAllocated ( ATrackBar , 'SetPosition' ) then:
        Exit
    TGtk3TrackBar ( ATrackBar . Handle ) . BeginUpdate
    TGtk3TrackBar ( ATrackBar . Handle ) . Position := NewPosition
    TGtk3TrackBar ( ATrackBar . Handle ) . EndUpdate

class procedure TGtk3WSTrackBar . SetOrientation ( const ATrackBar : TCustomTrackBar ; const AOrientation : TTrackBarOrientation ):
    // inherited SetOrientation(ATrackBar, AOrientation);
    if not WSCheckHandleAllocated ( ATrackBar , 'SetOrientation' ) then:
        Exit
    if TGtk3TrackBar ( ATrackBar . Handle ) . GetTrackBarOrientation <> AOrientation then:
        RecreateWnd ( ATrackBar )

class procedure TGtk3WSTrackBar . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    const
        TrackBarTickLen = 6
        TrackBarBorder = 1
        TrackBarLongDef = 100
    var
        KnobSize , TickAreas : Integer
        ATrack : TCustomTrackBar
    if not WSCheckHandleAllocated ( AWinControl , 'GetPreferredSize' ) then:
        exit

    ATrack := TCustomTrackBar ( AWinControl )

    KnobSize := PtrInt ( g_object_get_data ( PGObject ( TGtk3TrackBar ( ATrack . Handle ) . Widget ) , 'lcl-scale-knob-size' ) )

    if KnobSize < GTKMINIMUMSIZE + 2 then:
        KnobSize := GTKMINIMUMSIZE + 2

    TickAreas := 0
    if ATrack . TickStyle <> tsNone then:
        if ATrack . TickMarks in [ tmTopLeft , tmBoth ] then:
            Inc ( TickAreas , TrackBarTickLen + 2 )
        if ATrack . TickMarks in [ tmBottomRight , tmBoth ] then:
            Inc ( TickAreas , TrackBarTickLen + 2 )
    if ATrack . Orientation = trHorizontal then:
        PreferredWidth := TrackBarLongDef
        PreferredHeight := KnobSize + TickAreas + 2 * TrackBarBorder
    else:
        PreferredWidth := KnobSize + TickAreas + 2 * TrackBarBorder
        PreferredHeight := TrackBarLongDef

{ TGtk3WSToolBar }

class function TGtk3WSToolBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        AToolBar : TGtk3CustomControl
        // TGtk3ToolBar;
    AToolBar := TGtk3CustomControl . Create ( AWinControl , AParams )
    // TGtk3ToolBar.Create(AWinControl, AParams);
    Result := TLCLHandle ( AToolBar )

{ TGtk3WSProgressBar }

class function TGtk3WSProgressBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        AProgress : TGtk3ProgressBar
    AProgress := TGtk3ProgressBar . Create ( AWinControl , AParams )
    Result := TLCLHandle ( AProgress )

class procedure TGtk3WSProgressBar . ApplyChanges ( const AProgressBar : TCustomProgressBar ):
    // inherited ApplyChanges(AProgressBar);
    if not WSCheckHandleAllocated ( AProgressBar , 'ApplyChanges' ) then:
        Exit
    TGtk3ProgressBar ( AProgressBar . Handle ) . BeginUpdate
    SetPosition ( AProgressBar , AProgressBar . Position )
    SetStyle ( AProgressBar , AProgressBar . Style )
    TGtk3ProgressBar ( AProgressBar . Handle ) . ShowText := AProgressBar . BarShowText
    TGtk3ProgressBar ( AProgressBar . Handle ) . Orientation := AProgressBar . Orientation
    TGtk3ProgressBar ( AProgressBar . Handle ) . EndUpdate

class procedure TGtk3WSProgressBar . SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ):
    if not WSCheckHandleAllocated ( AProgressBar , 'SetPosition' ) then:
        Exit
    TGtk3ProgressBar ( AProgressBar . Handle ) . BeginUpdate
    TGtk3ProgressBar ( AProgressBar . Handle ) . Position := NewPosition
    TGtk3ProgressBar ( AProgressBar . Handle ) . EndUpdate

class procedure TGtk3WSProgressBar . SetStyle ( const AProgressBar : TCustomProgressBar ; const NewStyle : TProgressBarStyle ):
    // inherited SetStyle(AProgressBar, NewStyle);
    if not WSCheckHandleAllocated ( AProgressBar , 'SetStyle' ) then:
        Exit
    TGtk3ProgressBar ( AProgressBar . Handle ) . BeginUpdate
    TGtk3ProgressBar ( AProgressBar . Handle ) . Style := NewStyle
    TGtk3ProgressBar ( AProgressBar . Handle ) . EndUpdate

{ TGtk3WSCustomListView }

type
    TLVHack = class ( TCustomListView ):
    TLVItemHack = class ( TListItem ):

class function TGtk3WSCustomListView . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        AListView : TGtk3ListView
    // DebugLn('TGtk3WSCustomListView.CreateHandle');
    AListView := TGtk3ListView . Create ( AWinControl , AParams )
    if TLVHack ( AWinControl ) . ViewStyle = vsSmallIcon then:
        AListView . setItemWidth ( TLVHack ( AWinControl ) . SmallImagesWidth )
    else if TLVHack ( AWinControl ) . ViewStyle = vsIcon then:
        AListView . setItemWidth ( TLVHack ( AWinControl ) . LargeImagesWidth )
    else if TLVHack ( AWinControl ) . ViewStyle = vsList then:
        if TLVHack ( AWinControl ) . ColumnCount = 0 then:
            AListView . ColumnInsert ( 0 , TListColumn ( LISTVIEW_DEFAULT_COLUMN ) )
    Result := TLCLHandle ( AListView )

procedure Gtk3_ItemCheckedChanged ( {%H-} renderer : PGtkCellRendererToggle ; PathStr : Pgchar ; aData : gPointer ); cdecl:
    var
        LV : TLVHack
        Index : Integer
        ListItem : TLVItemHack
        AEvent : PGdkEvent
        SkipToggle : Boolean
        TreeView : PGtkTreeView
        Path : PGtkTreePath
        ARect : TGdkRectangle
        Alloc : TGtkAllocation
        AX , AY : gint
    AEvent := gtk_get_current_event
    if AEvent <> nil then:
        SkipToggle := ( AEvent ^ . type_ = GDK_KEY_PRESS ) and ( ( AEvent ^ . key . keyval = GDK_KEY_Return ) or ( AEvent ^ . key . keyval = GDK_KEY_KP_Enter ) or ( AEvent ^ . key . keyval = GDK_KEY_ISO_Enter ) )
        gdk_event_free ( AEvent )
        if SkipToggle then:
            Exit
    LV := TLVHack ( TGtk3ListView ( aData ) . LCLObject )
    Index := StrToInt ( PathStr )
    ListItem := TLVItemHack ( LV . Items . Item [ Index ] )
    if ListItem <> nil then:
        ListItem . Checked := not ListItem . GetCheckedInternal
        if Assigned ( LV . OnItemChecked ) then:
            LV . OnItemChecked ( TGtk3ListView ( aData ) . LCLObject , LV . Items . Item [ Index ] )

        TreeView := PGtkTreeView ( TGtk3ListView ( aData ) . getContainerWidget )
        Path := gtk_tree_path_new_from_string ( PathStr )
        if Path <> nil then:
            TreeView ^ . get_background_area ( Path , nil , @ ARect )
            TreeView ^ . convert_bin_window_to_widget_coords ( 0 , ARect . y , @ AX , @ AY )
            PGtkWidget ( TreeView ) ^ . get_allocation ( @ Alloc )
            gtk_widget_queue_draw_area ( PGtkWidget ( TreeView ) , 0 , AY , Alloc . width , ARect . height )
            gtk_tree_path_free ( Path )
        else:
            gtk_widget_queue_draw ( PGtkWidget ( TreeView ) )

procedure Gtk3WSLV_ListViewGetCheckedDataFunc ( {%H-} tree_column : PGtkTreeViewColumn ; cell : PGtkCellRenderer ; tree_model : PGtkTreeModel ; iter : PGtkTreeIter ; aData : gPointer ); cdecl:
    var
        APath : PGtkTreePath
        ListItem : TLVItemHack
    gtk_tree_model_get ( tree_model , iter , [ 0 , @ ListItem , - 1 ] )

    if ( ListItem = nil ) and TCustomListView ( TGtk3ListView ( aData ) . LCLObject ) . OwnerData then:
        APath := gtk_tree_model_get_path ( tree_model , iter )
        ListItem := TLVItemHack ( TCustomListView ( TGtk3ListView ( aData ) . LCLObject ) . Items [ gtk_tree_path_get_indices ( APath ) ^ ] )
        gtk_tree_path_free ( APath )

    if ListItem = nil then:
        Exit
    gtk_cell_renderer_toggle_set_active ( PGtkCellRendererToggle ( cell ) , ListItem . GetCheckedInternal )

procedure Gtk3WSLV_ListViewGetPixbufDataFuncForColumn ( tree_column : PGtkTreeViewColumn ; cell : PGtkCellRenderer ; tree_model : PGtkTreeModel ; iter : PGtkTreeIter ; aData : gPointer ); cdecl:
    var
        ListItem : TListItem
        Images : TFPList
        ListColumn : TListColumn
        ImageIndex : Integer
        ColumnIndex : Integer
        APath : PGtkTreePath
        ImageList : TCustomImageList
        Bmp : TBitmap
        pixbuf : PGdkPixbuf
        PixbufValue : TGValue
    PixbufValue := Default ( TGValue )
    g_value_init ( @ PixbufValue , gdk_pixbuf_get_type ( ) )
    g_object_set_property ( PgObject ( cell ) , PChar ( 'pixbuf' ) , @ PixbufValue )

    gtk_tree_model_get ( tree_model , iter , [ 0 , @ ListItem , - 1 ] )

    ListColumn := TListColumn ( g_object_get_data ( PGObject ( tree_column ) , 'TListColumn' ) )

    if ListColumn = nil then:
        g_value_unset ( @ PixbufValue )
        Exit
    if ( TGtk3ListView ( aData ) . ViewStyle = vsList ) and ( PtrUInt ( ListColumn ) = LISTVIEW_DEFAULT_COLUMN ) then:
        ColumnIndex := 0
    else:
        ColumnIndex := ListColumn . Index
    ImageList := nil
    Images := TGtk3ListView ( aData ) . Images
    if TCustomListView ( TGtk3ListView ( aData ) . LCLObject ) . OwnerData then:
        ImageList := TLVHack ( TGtk3ListView ( aData ) . LCLObject ) . SmallImages
    if ( Images = nil ) and ( ImageList = nil ) then:
        g_value_unset ( @ PixbufValue )
        Exit
    ImageIndex := - 1

    if ( ListItem = nil ) and TCustomListView ( TGtk3ListView ( aData ) . LCLObject ) . OwnerData then:
        APath := gtk_tree_model_get_path ( tree_model , iter )
        ListItem := TCustomListView ( TGtk3ListView ( aData ) . LCLObject ) . Items [ gtk_tree_path_get_indices ( APath ) ^ ]
        gtk_tree_path_free ( APath )

    if ListItem = nil then:
        g_value_unset ( @ PixbufValue )
        Exit

    if ColumnIndex = 0 then:
        ImageIndex := ListItem . ImageIndex
    else if ColumnIndex - 1 <= ListItem . SubItems . Count - 1 then:
        ImageIndex := ListItem . SubItemImages [ ColumnIndex - 1 ]

    if ( Images <> nil ) and ( ImageIndex > Images . Count - 1 ) then:
        TGtk3ListView ( aData ) . SyncImages

    if ( ImageList <> nil ) and ( ImageIndex > - 1 ) and ( ImageIndex <= ImageList . Count - 1 ) then:
        Bmp := TBitmap . create
        try:
            pixbuf := nil
            ImageList . GetBitmap ( ImageIndex , Bmp )
            pixbuf := TGtk3Image ( Bmp . Handle ) . Handle ^ . copy
            if pixbuf <> nil then:
                g_value_unset ( @ PixbufValue )
                g_value_init ( @ PixbufValue , gdk_pixbuf_get_type ( ) )
                g_value_set_object ( @ PixbufValue , pixbuf )
                g_object_set_property ( PGObject ( cell ) , PChar ( 'pixbuf' ) , @ PixbufValue )
                pixbuf ^ . unref
        finally:
            Bmp . Free
    if ( ImageIndex > - 1 ) and ( ImageIndex <= Images . Count - 1 ) and ( Images . Items [ ImageIndex ] <> nil ) then:
        Pixbuf := PGdkPixbuf ( Images . Items [ ImageIndex ] )
        if Assigned ( pixBuf ) then:
            g_value_set_object ( @ PixbufValue , pixbuf )
            g_object_set_property ( PGObject ( cell ) , PChar ( 'pixbuf' ) , @ PixbufValue )
    g_value_unset ( @ PixbufValue )

class procedure TGtk3WSCustomListView . AddRemoveCheckboxRenderer ( const ALV : TCustomListView ; const Add : Boolean ):
    var
        togglerenderer , pixrenderer , textrenderer : PGtkCellRenderer
        column : PGtkTreeViewColumn
        aPath : PGtkTreePath
        aRect : TGdkRectangle
    column := gtk_tree_view_get_column ( PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) , 0 )

    if column = nil then:
        Exit
    PixRenderer := PGtkCellRenderer ( g_object_get_data ( PGObject ( Column ) , 'pix_renderer' ) )
    TextRenderer := PGtkCellRenderer ( g_object_get_data ( PGObject ( Column ) , 'text_renderer' ) )

    g_object_ref ( pixrenderer )
    g_object_ref ( textrenderer )

    if Add then:
        column ^ . clear
        togglerenderer := gtk_cell_renderer_toggle_new ( )

        column ^ . pack_start ( togglerenderer , gtk_false )
        column ^ . pack_start ( pixrenderer , gtk_false )
        column ^ . pack_start ( textrenderer , gtk_true )

        column ^ . set_cell_data_func ( togglerenderer , TGtkTreeCellDataFunc ( @ Gtk3WSLV_ListViewGetCheckedDataFunc ) , TGtk3ListView ( ALV . Handle ) , nil )
        column ^ . set_cell_data_func ( pixrenderer , TGtkTreeCellDataFunc ( @ Gtk3WSLV_ListViewGetPixbufDataFuncForColumn ) , TGtk3ListView ( ALV . Handle ) , nil )
        column ^ . set_cell_data_func ( textrenderer , TGtkTreeCellDataFunc ( @ LCLIntfCellRenderer_CellDataFunc ) , TGtk3ListView ( ALV . Handle ) , nil )

        g_signal_connect_data ( togglerenderer , 'toggled' , TGCallback ( @ Gtk3_ItemCheckedChanged ) , TGtk3ListView ( ALV . Handle ) , nil , G_CONNECT_DEFAULT )
    else:
        column ^ . clear
        column ^ . pack_start ( pixrenderer , gtk_false )
        column ^ . pack_start ( textrenderer , gtk_true )

        column ^ . set_cell_data_func ( pixrenderer , TGtkTreeCellDataFunc ( @ Gtk3WSLV_ListViewGetPixbufDataFuncForColumn ) , TGtk3ListView ( ALV . Handle ) , nil )
        column ^ . set_cell_data_func ( textrenderer , TGtkTreeCellDataFunc ( @ LCLIntfCellRenderer_CellDataFunc ) , TGtk3ListView ( ALV . Handle ) , nil )

    if Gtk3IsObject ( pixrenderer ) then:
        g_object_unref ( pixrenderer )
    if Gtk3IsObject ( textrenderer ) then:
        g_object_unref ( textrenderer )

class procedure TGtk3WSCustomListView . SetPropertyInternal ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean ):
    const
        {1}
        {3}
        BoolToSelectionMode : array [ Boolean ] of TGtkSelectionMode = ( GTK_SELECTION_SINGLE , GTK_SELECTION_MULTIPLE )
    var
        AW : PGtkWidget
        AAlloc : TGtkAllocation
    case AProp of:
        lvpAutoArrange:
            // TODO: implement ??
            ;
        lvpCheckboxes:
            if TListView ( ALV ) . ViewStyle in [ vsReport , vsList ] then:
                AddRemoveCheckboxRenderer ( ALV , AIsSet )
        lvpColumnClick:
            // allow only column modifications when in report mode
            if TListView ( ALV ) . ViewStyle <> vsReport then:
                Exit
            if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
                PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . set_headers_clickable ( AIsSet )
        lvpFlatScrollBars:
            // TODO: implement ??
            ;
        lvpFullDrag:
            // TODO: implement ??
            ;
        lvpGridLines:
            // TODO: better implementation
            // maybe possible with some cellwidget hacking
            // this create rows with alternating colors
            if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
                if AIsSet then:
                    PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . set_grid_lines ( GTK_TREE_VIEW_GRID_LINES_BOTH )
                else:
                    PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . set_grid_lines ( GTK_TREE_VIEW_GRID_LINES_NONE )
        lvpHideSelection:
            // TODO: implement
            // should be possible with some focus in/out events
            ;
        lvpHotTrack:
            // TODO: implement
            // should be possible with some mouse tracking
            ;
        lvpMultiSelect:
            if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
                PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . get_selection ^ . set_mode ( BoolToSelectionMode [ AIsSet ] )
            else:
                PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . set_selection_mode ( BoolToSelectionMode [ AIsSet ] )
        lvpOwnerDraw:
            // TODO: implement
            // use custom images/widgets ?
            ;
        lvpReadOnly:
            // TODO: implement inline editor ?
            ;
        lvpRowSelect:
            // TODO: implement ???
            // how to do cell select
            ;
        lvpShowColumnHeaders:
            if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
                //Delphi docs: To use columns in a list view, the ViewStyle property must be set to vsReport.
                AW := PGtkWidget ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
                PGtkTreeView ( AW ) ^ . set_headers_visible ( AIsSet and ( TLVHack ( ALV ) . ViewStyle = vsReport ) )
                if ( gtk_widget_get_allocated_height ( AW ) <= 1 ) and ( ALV . Height > 1 ) then:
                    AAlloc . x := 0
                    AAlloc . y := 0
                    AAlloc . width := ALV . Width
                    AAlloc . height := ALV . Height
                    gtk_widget_size_allocate ( AW , @ AAlloc )
                PGtkTreeView ( AW ) ^ . resize_children
        lvpShowWorkAreas:
            // TODO: implement ???
            ;
        lvpWrapText:
            // TODO: implement ???
            ;
        lvpToolTips:
            // TODO:
            ;
        else:
            DebugLn ( Format ( 'WARNING: TGtk3WSCustomListView.SetPropertyInternal property %d not handled.' , [ Ord ( AProp ) ] ) )

class procedure TGtk3WSCustomListView . ColumnDelete ( const ALV : TCustomListView ; const AIndex : Integer ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnDelete' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnDelete ');
    TGtk3ListView ( ALV . Handle ) . ColumnDelete ( AIndex )

class function TGtk3WSCustomListView . ColumnGetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ) : Integer:
    if not WSCheckHandleAllocated ( ALV , 'ColumnGetWidth' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnGetWidth ');
    Result := TGtk3ListView ( ALV . Handle ) . ColumnGetWidth ( AIndex )

class procedure TGtk3WSCustomListView . ColumnInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ):
    // DebugLn('TGtk3WSCustomListView.ColumnInsert ');
    if not WSCheckHandleAllocated ( ALV , 'ColumnInsert' ) then:
        Exit
    TGtk3ListView ( ALV . Handle ) . ColumnInsert ( AIndex , AColumn )
    // inherited ColumnInsert(ALV, AIndex, AColumn);

class procedure TGtk3WSCustomListView . ColumnMove ( const ALV : TCustomListView ; const AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ):
    DebugLn ( 'TGtk3WSCustomListView.ColumnMove ' )
    // inherited ColumnMove(ALV, AOldIndex, ANewIndex, AColumn);

class procedure TGtk3WSCustomListView . ColumnSetAlignment ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAlignment : TAlignment ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetAlignment' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnSetAlignment ');
    // inherited ColumnSetAlignment(ALV, AIndex, AColumn, AAlignment);
    TGtk3ListView ( ALV . Handle ) . SetAlignment ( AIndex , AColumn , AAlignment )

class procedure TGtk3WSCustomListView . ColumnSetAutoSize ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AAutoSize : Boolean ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetAutoSize' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnSetAutoSize ');
    TGtk3ListView ( ALV . Handle ) . SetColumnAutoSize ( AIndex , AColumn , AAutoSize )
    // inherited ColumnSetAutoSize(ALV, AIndex, AColumn, AAutoSize);

class procedure TGtk3WSCustomListView . ColumnSetCaption ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ACaption : String ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetCaption' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnSetCaption ');
    // inherited ColumnSetCaption(ALV, AIndex, AColumn, ACaption);
    TGtk3ListView ( ALV . Handle ) . SetColumnCaption ( AIndex , AColumn , ACaption )

class procedure TGtk3WSCustomListView . ColumnSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AImageIndex : Integer ):
    // DebugLn('TGtk3WSCustomListView.ColumnSetImage ');
    // inherited ColumnSetImage(ALV, AIndex, AColumn, AImageIndex);

class procedure TGtk3WSCustomListView . ColumnSetMaxWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMaxWidth : Integer ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetMaxWidth' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnSetMaxWidth ');
    TGtk3ListView ( ALV . Handle ) . SetColumnMaxWidth ( AIndex , AColumn , AMaxWidth )
    // inherited ColumnSetMaxWidth(ALV, AIndex, AColumn, AMaxWidth);

class procedure TGtk3WSCustomListView . ColumnSetMinWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AMinWidth : integer ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetMinWidth' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnSetMinWidth ');
    TGtk3ListView ( ALV . Handle ) . SetColumnMinWidth ( AIndex , AColumn , AMinWidth )
    // inherited ColumnSetMinWidth(ALV, AIndex, AColumn, AMinWidth);

class procedure TGtk3WSCustomListView . ColumnSetWidth ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AWidth : Integer ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetWidth' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnSetWidth ');
    // inherited ColumnSetWidth(ALV, AIndex, AColumn, AWidth);
    TGtk3ListView ( ALV . Handle ) . SetColumnWidth ( AIndex , AColumn , AWidth )

class procedure TGtk3WSCustomListView . ColumnSetVisible ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const AVisible : Boolean ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetVisible' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ColumnSetVisible ');
    // inherited ColumnSetVisible(ALV, AIndex, AColumn, AVisible);
    TGtk3ListView ( ALV . Handle ) . SetColumnVisible ( AIndex , AColumn , AVisible )

class procedure TGtk3WSCustomListView . ColumnSetSortIndicator ( const ALV : TCustomListView ; const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ):
    if not WSCheckHandleAllocated ( ALV , 'ColumnSetSortIndicator' ) then:
        Exit

    TGtk3ListView ( ALV . Handle ) . ColumnSetSortIndicator ( AIndex , AColumn , ASortIndicator )

type
    TListItemHack = class ( TListItem ):

class procedure TGtk3WSCustomListView . ItemDelete ( const ALV : TCustomListView ; const AIndex : Integer ):
    if not WSCheckHandleAllocated ( ALV , 'ItemDelete' ) then:
        Exit
    TGtk3ListView ( ALV . Handle ) . ItemDelete ( AIndex )
    // DebugLn('TGtk3WSCustomListView.ItemDelete ');
    // inherited ItemDelete(ALV, AIndex);

class function TGtk3WSCustomListView . ItemDisplayRect ( const ALV : TCustomListView ; const AIndex , ASubItem : Integer ; ACode : TDisplayCode ) : TRect:
    //DebugLn('TGtk3WSCustomListView.ItemDisplayRect ');
    if not WSCheckHandleAllocated ( ALV , 'ItemDisplayRect' ) then:
        Exit
    Result := TGtk3ListView ( ALV . Handle ) . ItemDisplayRect ( AIndex , ASubItem , ACode )

class procedure TGtk3WSCustomListView . ItemExchange ( const ALV : TCustomListView ; AItem : TListItem ; const AIndex1 , AIndex2 : Integer ):
    var
        GtkWidget : PGtkWidget
        AModel : PGtkTreeModel
        Iter1 , Iter2 : TGtkTreeIter
    if not WSCheckHandleAllocated ( ALV , 'ItemExchange' ) then:
        Exit
    if not TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        GtkWidget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget
        if GtkWidget ^ . get_realized then:
            GtkWidget ^ . queue_draw
        Exit
    GtkWidget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget
    AModel := PGtkTreeView ( GtkWidget ) ^ . get_model
    if AModel = nil then:
        Exit
    if not gtk_tree_model_iter_nth_child ( AModel , @ Iter1 , nil , AIndex1 ) then:
        Exit
    if not gtk_tree_model_iter_nth_child ( AModel , @ Iter2 , nil , AIndex2 ) then:
        Exit
    gtk_list_store_swap ( PGtkListStore ( AModel ) , @ Iter1 , @ Iter2 )
    if GtkWidget ^ . get_realized then:
        GtkWidget ^ . queue_draw

class procedure TGtk3WSCustomListView . ItemMove ( const ALV : TCustomListView ; AItem : TListItem ; const AFromIndex , AToIndex : Integer ):
    var
        GtkWidget : PGtkWidget
        AModel : PGtkTreeModel
        FromIter , TargetIter : TGtkTreeIter
    if not WSCheckHandleAllocated ( ALV , 'ItemMove' ) then:
        Exit
    if not TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        GtkWidget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget
        if GtkWidget ^ . get_realized then:
            GtkWidget ^ . queue_draw
        Exit
    if AFromIndex = AToIndex then:
        Exit
    GtkWidget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget
    AModel := PGtkTreeView ( GtkWidget ) ^ . get_model
    if AModel = nil then:
        Exit
    if not gtk_tree_model_iter_nth_child ( AModel , @ FromIter , nil , AFromIndex ) then:
        Exit
    if AToIndex = 0 then:
        gtk_list_store_move_after ( PGtkListStore ( AModel ) , @ FromIter , nil )
    else if AToIndex > AFromIndex then:
        if not gtk_tree_model_iter_nth_child ( AModel , @ TargetIter , nil , AToIndex ) then:
            Exit
        gtk_list_store_move_after ( PGtkListStore ( AModel ) , @ FromIter , @ TargetIter )
    else:
        if not gtk_tree_model_iter_nth_child ( AModel , @ TargetIter , nil , AToIndex ) then:
            Exit
        gtk_list_store_move_before ( PGtkListStore ( AModel ) , @ FromIter , @ TargetIter )
    if GtkWidget ^ . get_realized then:
        GtkWidget ^ . queue_draw

class function TGtk3WSCustomListView . ItemGetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ) : Boolean:
    if not WSCheckHandleAllocated ( ALV , 'ItemGetChecked' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ItemGetChecked ');
    Result := TListItemHack ( AItem ) . GetCheckedInternal

class function TGtk3WSCustomListView . ItemGetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean:
    if not WSCheckHandleAllocated ( ALV , 'ItemGetState' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ItemGetState ');
    Result := TGtk3ListView ( ALV . Handle ) . ItemGetState ( AIndex , AItem , AState , AIsSet )

class procedure TGtk3WSCustomListView . ItemInsert ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ):
    if not WSCheckHandleAllocated ( ALV , 'ItemInsert' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ItemInsert ');
    TGtk3ListView ( ALV . Handle ) . ItemInsert ( AIndex , AItem )

class procedure TGtk3WSCustomListView . ItemSetChecked ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AChecked : Boolean ):
    if not WSCheckHandleAllocated ( ALV , 'ItemSetChecked' ) then:
        Exit
    // not needed
    // DebugLn('TGtk3WSCustomListView.ItemSetChecked ');
    // inherited ItemSetChecked(ALV, AIndex, AItem, AChecked);

class procedure TGtk3WSCustomListView . ItemSetImage ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AImageIndex : Integer ):
    if not WSCheckHandleAllocated ( ALV , 'ItemSetImage' ) then:
        Exit
    TGtk3ListView ( ALV . Handle ) . BeginUpdate
    TGtk3ListView ( ALV . Handle ) . ItemSetImage ( AIndex , ASubIndex , AItem )
    TGtk3ListView ( ALV . Handle ) . EndUpdate

class procedure TGtk3WSCustomListView . ItemSetState ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ):
    if not WSCheckHandleAllocated ( ALV , 'ItemSetState' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ItemSetState ');
    // inherited ItemSetState(ALV, AIndex, AItem, AState, AIsSet);
    TGtk3ListView ( ALV . Handle ) . BeginUpdate
    TGtk3ListView ( ALV . Handle ) . ItemSetState ( AIndex , AItem , AState , AIsSet )
    TGtk3ListView ( ALV . Handle ) . EndUpdate

class procedure TGtk3WSCustomListView . ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const ASubIndex : Integer ; const AText : String ):
    if not WSCheckHandleAllocated ( ALV , 'ItemSetText' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.ItemSetText ');
    TGtk3ListView ( ALV . Handle ) . ItemSetText ( AIndex , ASubIndex , AItem , AText )

class procedure TGtk3WSCustomListView . ItemShow ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ; const PartialOK : Boolean ):
    // DebugLn('TGtk3WSCustomListView.ItemShow ');
    // inherited ItemShow(ALV, AIndex, AItem, PartialOK);
    if ALV . HandleAllocated then:
        //TODO: Hide/Show items
        if not PartialOk then:
            TGtk3ListView ( ALV . Handle ) . ScrollToRow ( AIndex )

class function TGtk3WSCustomListView . ItemGetPosition ( const ALV : TCustomListView ; const AIndex : Integer ) : TPoint:
    //DebugLn('TGtk3WSCustomListView.ItemGetPosition ');
    Result := Point ( - 1 , - 1 )
    // inherited ItemGetPosition(ALV, AIndex);
    if ALV . HandleAllocated then:
        Result := TGtk3ListView ( ALV . Handle ) . ItemPosition ( AIndex )

class procedure TGtk3WSCustomListView . ItemUpdate ( const ALV : TCustomListView ; const AIndex : Integer ; const AItem : TListItem ):
    DebugLn ( 'TGtk3WSCustomListView.ItemUpdate ' )
    // inherited ItemUpdate(ALV, AIndex, AItem);

class procedure TGtk3WSCustomListView . BeginUpdate ( const ALV : TCustomListView ):
    if not WSCheckHandleAllocated ( ALV , 'BeginUpdate' ) then:
        Exit
    //we use gtk2 trick here ...
    {$warning TODO surpress signalling in TGtk3ListView if lcl_gtkwidget_in_update is <> nil
   so it won't trigger selection changes etc.}
    g_object_set_data ( PGObject ( TGtk3Widget ( ALV . Handle ) . Widget ) , 'lcl_gtkwidget_in_update' , ALV )
    g_object_freeze_notify ( TGtk3Widget ( ALV . Handle ) . Widget )
    g_object_set_data ( PGObject ( TGtk3Widget ( ALV . Handle ) . Widget ) , 'lcl_lv_notify_frozen' , ALV )

class procedure TGtk3WSCustomListView . EndUpdate ( const ALV : TCustomListView ):
    if not WSCheckHandleAllocated ( ALV , 'EndUpdate' ) then:
        Exit
    g_object_set_data ( PGObject ( TGtk3Widget ( ALV . Handle ) . Widget ) , 'lcl_gtkwidget_in_update' , nil )
    if g_object_get_data ( PGObject ( TGtk3Widget ( ALV . Handle ) . Widget ) , 'lcl_lv_notify_frozen' ) <> nil then:
        g_object_thaw_notify ( TGtk3Widget ( ALV . Handle ) . Widget )
        g_object_set_data ( PGObject ( TGtk3Widget ( ALV . Handle ) . Widget ) , 'lcl_lv_notify_frozen' , nil )
    gtk_widget_queue_draw ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )

class function TGtk3WSCustomListView . GetBoundingRect ( const ALV : TCustomListView ) : TRect:
    DebugLn ( 'TGtk3WSCustomListView.GetBoundingRect ' )
    Result := Rect ( 0 , 0 , 0 , 0 )
    if ALV . HandleAllocated then:
        Result := TGtk3ListView ( ALV . handle ) . getClientBounds

class function TGtk3WSCustomListView . GetDropTarget ( const ALV : TCustomListView ) : Integer:
    var
        Widget : PGtkWidget
        Path : PGtkTreePath
        Indices : Pgint
    Result := - 1
    if not WSCheckHandleAllocated ( ALV , 'GetDropTarget' ) then:
        Exit

    Widget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget
    Path := nil

    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        gtk_tree_view_get_drag_dest_row ( PGtkTreeView ( Widget ) , @ Path , nil )
    else:
        gtk_icon_view_get_drag_dest_item ( PGtkIconView ( Widget ) , @ Path , nil )

    if Path <> nil then:
        Indices := gtk_tree_path_get_indices ( Path )
        if Indices <> nil then:
            Result := Indices ^
        gtk_tree_path_free ( Path )

class function TGtk3WSCustomListView . GetHoverTime ( const ALV : TCustomListView ) : Integer:
    //gtk3 does not have such property, only hover-selection which is boolean
    Result := 0

class function TGtk3WSCustomListView . GetItemAt ( const ALV : TCustomListView ; x , y : integer ) : Integer:
    var
        ItemPath : PGtkTreePath
        Column : PGtkTreeViewColumn
        cx , cy : gint
    Result := - 1
    if not WSCheckHandleAllocated ( ALV , 'GetItemAt' ) then:
        Exit
    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . convert_widget_to_bin_window_coords ( x , y , @ cx , @ cy )
        ItemPath := nil
        Column := nil
        if PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . get_path_at_pos ( cx , cy , @ ItemPath , @ Column , nil , nil ) then:
            if ItemPath <> nil then:
                Result := gtk_tree_path_get_indices ( ItemPath ) ^
                gtk_tree_path_free ( ItemPath )
    else:
        PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . convert_widget_to_bin_window_coords ( x , y , @ cx , @ cy )
        ItemPath := PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . get_path_at_pos ( cx , cy )
        if ItemPath <> nil then:
            Result := gtk_tree_path_get_indices ( ItemPath ) ^
            gtk_tree_path_free ( ItemPath )

class function TGtk3WSCustomListView . GetSelCount ( const ALV : TCustomListView ) : Integer:
    var
        ATreeView : PGtkTreeView
        AIconView : PGtkIconView
        ASelection : PGtkTreeSelection
        ASelectedList : PGList
    Result := 0
    if not WSCheckHandleAllocated ( ALV , 'GetSelCount' ) then:
        Exit
    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        ATreeView := PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        ASelection := gtk_tree_view_get_selection ( ATreeView )
        if Assigned ( ASelection ) then:
            Result := gtk_tree_selection_count_selected_rows ( ASelection )
    else:
        AIconView := PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        ASelectedList := gtk_icon_view_get_selected_items ( AIconView )
        if ASelectedList <> nil then:
            Result := g_list_length ( ASelectedList )
            g_list_free_full ( ASelectedList , TGDestroyNotify ( @ gtk_tree_path_free ) )

class function TGtk3WSCustomListView . GetSelection ( const ALV : TCustomListView ) : Integer:
    var
        ATreeView : PGtkTreeView
        AIconView : PGtkIconView
        Path : PGtkTreePath
        Indices : Pgint
    Result := - 1
    if not WSCheckHandleAllocated ( ALV , 'GetSelection' ) then:
        Exit

    Path := nil
    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        ATreeView := PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        gtk_tree_view_get_cursor ( ATreeView , @ Path , nil )
    else:
        AIconView := PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        gtk_icon_view_get_cursor ( AIconView , @ Path , nil )

    if Path <> nil then:
        Indices := gtk_tree_path_get_indices ( Path )
        if Indices <> nil then:
            Result := Indices ^
        gtk_tree_path_free ( Path )

class function TGtk3WSCustomListView . GetTopItem ( const ALV : TCustomListView ) : Integer:
    var
        ATreeView : PGtkTreeView
        AIconView : PGtkIconView
        StartPath : PGtkTreePath
        Indices : Pgint
    Result := 0
    if not WSCheckHandleAllocated ( ALV , 'GetTopItem' ) then:
        Exit

    StartPath := nil
    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        ATreeView := PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        gtk_tree_view_get_visible_range ( ATreeView , @ StartPath , nil )
    else:
        AIconView := PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        gtk_icon_view_get_visible_range ( AIconView , @ StartPath , nil )

    if StartPath <> nil then:
        Indices := gtk_tree_path_get_indices ( StartPath )
        if Indices <> nil then:
            Result := Indices ^
        gtk_tree_path_free ( StartPath )

class function TGtk3WSCustomListView . GetViewOrigin ( const ALV : TCustomListView ) : TPoint:
    Result := Point ( 0 , 0 )
    if ALV . HandleAllocated then:
        Result := Point ( Round ( TGtk3ListView ( ALV . Handle ) . getHorizontalScrollbar ^ . get_value ) , Round ( TGtk3ListView ( ALV . Handle ) . getVerticalScrollbar ^ . get_value ) )

class function TGtk3WSCustomListView . GetVisibleRowCount ( const ALV : TCustomListView ) : Integer:
    var
        ATreeView : PGtkTreeView
        AIconView : PGtkIconView
        StartPath , EndPath : PGtkTreePath
        StartIndices , EndIndices : Pgint
    Result := 0
    if not WSCheckHandleAllocated ( ALV , 'GetVisibleRowCount' ) then:
        Exit

    StartPath := nil
    EndPath := nil

    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        ATreeView := PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        if gtk_tree_view_get_visible_range ( ATreeView , @ StartPath , @ EndPath ) then:
            StartIndices := gtk_tree_path_get_indices ( StartPath )
            EndIndices := gtk_tree_path_get_indices ( EndPath )

            if ( StartIndices <> nil ) and ( EndIndices <> nil ) then:
                Result := EndIndices ^ - StartIndices ^ + 1
    else:
        AIconView := PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        if gtk_icon_view_get_visible_range ( AIconView , @ StartPath , @ EndPath ) then:
            StartIndices := gtk_tree_path_get_indices ( StartPath )
            EndIndices := gtk_tree_path_get_indices ( EndPath )

            if ( StartIndices <> nil ) and ( EndIndices <> nil ) then:
                Result := EndIndices ^ - StartIndices ^ + 1
    if StartPath <> nil then:
        gtk_tree_path_free ( StartPath )
    if EndPath <> nil then:
        gtk_tree_path_free ( EndPath )

class procedure TGtk3WSCustomListView . SelectAll ( const ALV : TCustomListView ; const AIsSet : Boolean ):
    var
        ATreeView : PGtkTreeView
        AIconView : PGtkIconView
        Selection : PGtkTreeSelection
    if not WSCheckHandleAllocated ( ALV , 'SelectAll' ) then:
        Exit
    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        ATreeView := PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        Selection := gtk_tree_view_get_selection ( ATreeView )
        if AIsSet then:
            gtk_tree_selection_select_all ( Selection )
        else:
            gtk_tree_selection_unselect_all ( Selection )
    else:
        AIconView := PGtkIconView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget )
        if AIsSet then:
            gtk_icon_view_select_all ( AIconView )
        else:
            gtk_icon_view_unselect_all ( AIconView )

class procedure TGtk3WSCustomListView . SetAllocBy ( const ALV : TCustomListView ; const AValue : Integer ):
    //

class procedure TGtk3WSCustomListView . SetDefaultItemHeight ( const ALV : TCustomListView ; const AValue : Integer ):
    if not WSCheckHandleAllocated ( ALV , 'SetDefaultItemHeight' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.SetDefaultItemHeight ',dbgs(AValue));
    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . set_fixed_height_mode ( AValue > 0 )

class procedure TGtk3WSCustomListView . SetHotTrackStyles ( const ALV : TCustomListView ; const AValue : TListHotTrackStyles ):
    var
        Widget : PGtkWidget
        IsHotTrack : Boolean
    if not WSCheckHandleAllocated ( ALV , 'SetHotTrackStyles' ) then:
        Exit

    Widget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget

    //gtk3 only supports htHandPoint.
    IsHotTrack := AValue <> [ ]

    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        gtk_tree_view_set_hover_selection ( PGtkTreeView ( Widget ) , IsHotTrack )

class procedure TGtk3WSCustomListView . SetHoverTime ( const ALV : TCustomListView ; const AValue : Integer ):
    // not available in gtk3

class procedure TGtk3WSCustomListView . SetImageList ( const ALV : TCustomListView ; const AList : TListViewImageList ; const AValue : TCustomImageListResolution ):
    var
        BitImage : TBitmap
        pixbuf : PGDKPixBuf
        i : Integer
        pixrenderer : PGtkCellRenderer
        AColumn : PGtkTreeViewColumn
    if not WSCheckHandleAllocated ( ALV , 'SetImageList' ) then:
        exit

    if Gtk3IsGtkWindow ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ^ . get_toplevel ) then:
        TGtk3ListView ( ALV . Handle ) . GetContainerWidget ^ . realize
    TGtk3ListView ( ALV . Handle ) . GetContainerWidget ^ . queue_draw

    if ( ( AList = lvilLarge ) and ( TLVHack ( ALV ) . ViewStyle = vsIcon ) ) or ( ( AList = lvilSmall ) and ( TLVHack ( ALV ) . ViewStyle <> vsIcon ) ) then:
        if TGtk3ListView ( ALV . Handle ) . Images <> nil then:
            TGtk3ListView ( ALV . Handle ) . ClearImages
        if AValue = nil then:
            exit

        if TGtk3ListView ( ALV . Handle ) . Images = nil then:
            TGtk3ListView ( ALV . Handle ) . Images := TFPList . Create

        if ( AValue . Count = 0 ) and TGtk3ListView ( ALV . Handle ) . IsTreeView and ( TLVHack ( ALV ) . Columns . Count > 0 ) and not TLVHack ( ALV ) . OwnerDraw then:
            AColumn := PGtkTreeView ( TGtk3ListView ( ALV . Handle ) . GetContainerWidget ) ^ . get_column ( 0 )
            PixRenderer := PGtkCellRenderer ( g_object_get_data ( PgObject ( AColumn ) , 'pix_renderer' ) )
            PixRenderer ^ . set_fixed_size ( AValue . Width + 2 , AValue . Height + 2 )
            AColumn ^ . queue_resize
        if TLVHack ( ALV ) . ViewStyle in [ vsSmallIcon , vsIcon ] then:
            TGtk3ListView ( ALV . Handle ) . setItemWidth ( AValue . Width )

        for i := 0 to AValue . Count - 1 do:
            pixbuf := nil
            BitImage := TBitmap . Create
            try:
                AValue . GetBitmap ( i , BitImage )
                pixbuf := TGtk3Image ( BitImage . Handle ) . Handle ^ . copy
                TGtk3ListView ( ALV . Handle ) . Images . Add ( pixbuf )
            finally:
                BitImage . Free

class procedure TGtk3WSCustomListView . SetItemsCount ( const ALV : TCustomListView ; const AValue : Integer ):
    var
        AModel : PGtkTreeModel
        I : Integer
        Widget : PGtkWidget
        Iter : TGtkTreeIter
    if not WSCheckHandleAllocated ( ALV , 'SetItemsCount' ) then:
        Exit

    Widget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget

    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        AModel := gtk_tree_view_get_model ( PGtkTreeView ( Widget ) )
    else:
        AModel := gtk_icon_view_get_model ( PGtkIconView ( Widget ) )

    if AModel = nil then:
        Exit

    g_object_ref ( PGObject ( AModel ) )

    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        gtk_tree_view_set_model ( PGtkTreeView ( Widget ) , nil )
    else:
        gtk_icon_view_set_model ( PGtkIconView ( Widget ) , nil )

    gtk_list_store_clear ( PGtkListStore ( AModel ) )
    for I := 0 to AValue - 1 do:
        gtk_list_store_append ( PGtkListStore ( AModel ) , @ Iter )

    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        gtk_tree_view_set_model ( PGtkTreeView ( Widget ) , AModel )
    else:
        gtk_icon_view_set_model ( PGtkIconView ( Widget ) , AModel )

    g_object_unref ( PGObject ( AModel ) )

class procedure TGtk3WSCustomListView . SetProperty ( const ALV : TCustomListView ; const AProp : TListViewProperty ; const AIsSet : Boolean ):
    if not WSCheckHandleAllocated ( ALV , 'SetProperty' ) then:
        Exit
    SetPropertyInternal ( ALV , AProp , AIsSet )

class procedure TGtk3WSCustomListView . SetProperties ( const ALV : TCustomListView ; const AProps : TListViewProperties ):
    var
        Prop : TListViewProperty
    if not WSCheckHandleAllocated ( ALV , 'SetProperties' ) then:
        Exit
    for Prop := Low ( Prop ) to High ( Prop ) do:
        SetPropertyInternal ( ALV , Prop , Prop in AProps )

class procedure TGtk3WSCustomListView . SetScrollBars ( const ALV : TCustomListView ; const AValue : TScrollStyle ):
    var
        SS : TGtkScrollStyle
    if not WSCheckHandleAllocated ( ALV , 'SetScrollBars' ) then:
        Exit
    SS := Gtk3TranslateScrollStyle ( AValue )
    TGtk3ListView ( ALV . Handle ) . GetScrolledWindow ^ . set_policy ( SS . Horizontal , SS . Vertical )

class procedure TGtk3WSCustomListView . SetSort ( const ALV : TCustomListView ; const AType : TSortType ; const AColumn : Integer ; const ASortDirection : TSortDirection ):
    var
        GtkWidget : PGtkWidget
        AModel : PGtkTreeModel
        Iter : TGtkTreeIter
        I : Integer
    if not WSCheckHandleAllocated ( ALV , 'SetSort' ) then:
        Exit
    GtkWidget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget
    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        AModel := PGtkTreeView ( GtkWidget ) ^ . get_model
        if AModel <> nil then:
            for I := 0 to ALV . Items . Count - 1 do:
                if gtk_tree_model_iter_nth_child ( AModel , @ Iter , nil , I ) then:
                    gtk_list_store_set ( PGtkListStore ( AModel ) , @ Iter , [ 0 , Pointer ( ALV . Items [ I ] ) , - 1 ] )
    if GtkWidget ^ . get_realized then:
        GtkWidget ^ . queue_draw

class procedure TGtk3WSCustomListView . SetViewOrigin ( const ALV : TCustomListView ; const AValue : TPoint ):
    var
        Widget : PGtkWidget
        HAdjustment , VAdjustment : PGtkAdjustment
    if not WSCheckHandleAllocated ( ALV , 'SetViewOrigin' ) then:
        Exit
    Widget := TGtk3ListView ( ALV . Handle ) . GetContainerWidget

    if not gtk_widget_get_realized ( Widget ) then:
        Exit

    if TGtk3ListView ( ALV . Handle ) . IsTreeView then:
        gtk_tree_view_scroll_to_point ( PGtkTreeView ( Widget ) , AValue . X , AValue . Y )
    else:
        HAdjustment := gtk_scrollable_get_hadjustment ( PGtkScrollable ( Widget ) )
        VAdjustment := gtk_scrollable_get_vadjustment ( PGtkScrollable ( Widget ) )

        if HAdjustment <> nil then:
            gtk_adjustment_set_value ( HAdjustment , AValue . X )

        if VAdjustment <> nil then:
            gtk_adjustment_set_value ( VAdjustment , AValue . Y )

class procedure TGtk3WSCustomListView . SetViewStyle ( const ALV : TCustomListView ; const AValue : TViewStyle ):
    if not WSCheckHandleAllocated ( ALV , 'SetViewStyle' ) then:
        Exit
    // DebugLn('TGtk3WSCustomListView.SetViewStyle ');
    RecreateWnd ( ALV )
    // inherited SetViewStyle(ALV, AValue);

{ TGtk3WSStatusBar }

class function TGtk3WSStatusBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        AStatusBar : TGtk3StatusBar
    AStatusBar := TGtk3StatusBar . Create ( AWinControl , AParams )
    Result := TLCLHandle ( AStatusBar )

class procedure TGtk3WSStatusBar . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        ABar : TGtk3StatusBar
        nat_h : gint
    PreferredWidth := 0
    PreferredHeight := 0
    if not WSCheckHandleAllocated ( AWinControl , 'GetPreferredSize' ) then:
        Exit
    ABar := TGtk3StatusBar ( AWinControl . Handle )
    if not Assigned ( ABar . GetBox ) then:
        Exit
    nat_h := 0
    gtk_widget_get_preferred_height ( ABar . GetBox , @ PreferredHeight , @ nat_h )
    if nat_h > PreferredHeight then:
        PreferredHeight := nat_h

class procedure TGtk3WSStatusBar . PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ):
    if not WSCheckHandleAllocated ( AStatusBar , 'PanelUpdate' ) then:
        Exit
    TGtk3StatusBar ( AStatusBar . Handle ) . PanelUpdate ( AStatusBar , PanelIndex )

class procedure TGtk3WSStatusBar . SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ):
    if not WSCheckHandleAllocated ( AStatusBar , 'SetPanelText' ) then:
        Exit
    if AStatusBar . SimplePanel or ( AStatusBar . Panels . Count = 0 ) then:
        TGtk3StatusBar ( AStatusBar . Handle ) . SetSimpleText ( AStatusBar . SimpleText )
    else:
        TGtk3StatusBar ( AStatusBar . Handle ) . SetPanelText ( AStatusBar . Panels [ PanelIndex ] . Text , PanelIndex )

class procedure TGtk3WSStatusBar . Update ( const AStatusBar : TStatusBar ):
    if not WSCheckHandleAllocated ( AStatusBar , 'Update' ) then:
        Exit
    TGtk3StatusBar ( AStatusBar . Handle ) . UpdateStatusBar ( AStatusBar )

class procedure TGtk3WSStatusBar . SetSizeGrip ( const AStatusBar : TStatusBar ; SizeGrip : Boolean ):
    if not WSCheckHandleAllocated ( AStatusBar , 'SetSizeGrip' ) then:
        Exit
    TGtk3StatusBar ( AStatusBar . Handle ) . SetSizeGrip ( SizeGrip )

class procedure TGtk3WSStatusBar . SetText ( const AWinControl : TWinControl ; const AText : String ):
    if not WSCheckHandleAllocated ( AWinControl , 'SetText' ) then:
        Exit
    if TStatusBar ( AWinControl ) . SimplePanel then:
        TGtk3StatusBar ( AWinControl . Handle ) . SetSimpleText ( TStatusBar ( AWinControl ) . SimpleText )

{ TGtk3WSCustomTabControl }

class function TGtk3WSCustomTabControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    if AWinControl is TTabControl then:
        Result := TLCLHandle ( TGtk3CustomControl . Create ( AWinControl , AParams ) )
    else:
        Result := TLCLHandle ( TGtk3NoteBook . Create ( AWinControl , AParams ) )

{used when handle of TCustomTabControl isn't allocated or TGt3Widget(Handle).WidgetMapped = false}
function MeasureClientRect ( const AWinControl : TWinControl ; const {%H-} ALeft , {%H-} ATop , AWidth , AHeight : integer ) : TRect:
    var
        ANoteBook : PGtkNoteBook
        APage : PGtkBox
        AFixed : PGtkFixed
        Alloc : TGtkAllocation
        abox : PGtkBox
        AWindow : PGtkWindow
        Context : PGtkStyleContext
        State : TGtkStateFlags
        Border , Padding : TGtkBorder
    Result := Rect ( 0 , 0 , 0 , 0 )
    AWindow := TGtkWindow . new ( GTK_WINDOW_TOPLEVEL )

    gtk_window_set_decorated ( awindow , False )
    gtk_widget_set_app_paintable ( awindow , gtk_true )
    gtk_widget_set_size_request ( awindow , 1 , 1 )
    gtk_window_set_default_size ( aWindow , AWidth , AHeight )
    gtk_window_set_focus_on_map ( aWindow , false )
    gtk_window_set_position ( AWindow , GTK_WIN_POS_NONE )
    gtk_window_set_keep_below ( AWindow , True )

    abox := gtk_box_new ( GTK_ORIENTATION_VERTICAL , 0 )
    gtk_container_add ( aWindow , abox )

    ANoteBook := TGtkNoteBook . new
    APage := TGtkHBox . new ( GTK_ORIENTATION_HORIZONTAL , 0 )
    AFixed := TGtkFixed . new

    APage ^ . pack_start ( AFixed , True , True , 0 )
    APage ^ . set_child_packing ( AFixed , True , True , 0 , GTK_PACK_START )
    Alloc . x := 1
    Alloc . y := 1

    if AWidth > 10 then:
        Alloc . width := AWidth
    else:
        Alloc . width := 300
    if AHeight > 10 then:
        Alloc . Height := AHeight
    else:
        Alloc . Height := 200
    ANoteBook ^ . append_page ( APage , gtk_label_new ( 'Tab1' ) )
    ANoteBook ^ . set_current_page ( 0 )

    if AWinControl is TCustomTabControl then:
        case TCustomTabControl ( AWinControl ) . TabPosition of:
            tpTop:
                ANoteBook ^ . set_tab_pos ( GTK_POS_TOP )
            tpBottom:
                ANoteBook ^ . set_tab_pos ( GTK_POS_BOTTOM )
            tpLeft:
                ANoteBook ^ . set_tab_pos ( GTK_POS_LEFT )
            tpRight:
                ANoteBook ^ . set_tab_pos ( GTK_POS_RIGHT )

    gtk_box_pack_start ( abox , ANoteBook , True , True , 0 )
    aBox ^ . set_child_packing ( aNoteBook , True , True , 0 , GTK_PACK_START )

    ANoteBook ^ . show_all
    ANoteBook ^ . set_allocation ( @ Alloc )
    if ( AWinControl is TCustomTabControl ) and not TCustomTabControl ( AWinControl ) . ShowTabs then:
        ANoteBook ^ . set_show_tabs ( False )
    else:
        ANoteBook ^ . set_show_tabs ( True )
    AWindow ^ . realize
    AWindow ^ . show_all
    APage ^ . get_allocation ( @ Alloc )

    Context := gtk_widget_get_style_context ( PGtkWidget ( ANoteBook ) )
    State := gtk_style_context_get_state ( Context )

    gtk_style_context_get_border ( Context , State , @ Border )
    gtk_style_context_get_padding ( Context , State , @ Padding )

    Result := Bounds ( 0 , 0 , Alloc . Width , Alloc . Height )
    Result . Width := Alloc . Width - ( Border . left + Border . right + Padding . left + Padding . right )
    Result . Height := Alloc . Height - ( Border . top + Border . bottom + Padding . top + Padding . bottom )
    {$IFDEF GTK3DEBUGLAYOUT}
    writeln ( '===MeasureClientRect: ' , dbgsName ( AWinControl ) , ' Result=' , dbgs ( Result ) , ' B.top=' , Border . Top , ' B.B=' , Border . bottom , ' Pad T=' , Padding . top , ' Pad B=' , Padding . bottom )
    {$ENDIF}
    AWindow ^ . set_visible ( false )
    AWindow ^ . destroy_

{used when handle of TCustomTabControl isn't allocated or TGt3Widget(Handle).WidgetMapped = false}
function GetTabSize ( AWinControl : TCustomTabControl ) : integer:
    var
        ABounds : TRect
    ABounds := AWinControl . BoundsRect
    if AWinControl . TabPosition in [ tpTop , tpBottom ] then:
        with ABounds do:
            Result := Bottom - Top - MeasureClientRect ( AWinControl , Left , Top , Right - Left , Bottom - Top ) . Height
    else:
        with ABounds do:
            Result := Right - Left - MeasureClientRect ( AWinControl , Left , Top , Right - Left , Bottom - Top ) . Width

class function TGtk3WSCustomTabControl . GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean:
    var
        dx : Integer
    Result := False
    if AWinControl . HandleAllocated then:
        if not ( AWinControl is TTabControl ) then:
            if not TGtk3NoteBook ( AWinControl . Handle ) . WidgetMapped then:
                aClientRect := MeasureClientRect ( AWinControl , ALeft , ATop , AWidth , AHeight )
                if IsRectEmpty ( aClientRect ) then:
                    TGtk3NoteBook ( AWinControl . Handle ) . DefaultClientRect := Rect ( 0 , 0 , 0 , 0 )
                    exit ( False )
                TGtk3NoteBook ( AWinControl . Handle ) . DefaultClientRect := aClientRect
                Result := True
    else:
        if AWinControl is TTabControl then:
            dx := GetTabSize ( TTabControl ( AWinControl ) )
            aClientRect := Rect ( 0 , 0 , Max ( 0 , aWidth - ( dx * 2 ) ) , Max ( 0 , aHeight - ( dx * 2 ) ) )
        else:
            aClientRect := MeasureClientRect ( AWinControl , ALeft , ATop , AWidth , AHeight )
        Result := True

class procedure TGtk3WSCustomTabControl . AddPage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AIndex : integer ):
    if not WSCheckHandleAllocated ( ATabControl , 'AddPage' ) then:
        Exit
    // set LCL size
    AChild . SetBounds ( AChild . Left , AChild . Top , ATabControl . ClientWidth , ATabControl . ClientHeight )

    if AChild . TabVisible then:
        TGtk3Widget ( AChild . Handle ) . Show

    if ATabControl is TTabControl then:
        exit

    TGtk3Notebook ( ATabControl . Handle ) . InsertPage ( AChild , AIndex )

class procedure TGtk3WSCustomTabControl . MovePage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const NewIndex : integer ):
    if not WSCheckHandleAllocated ( ATabControl , 'MovePage' ) then:
        Exit
    if ( ATabControl is TTabControl ) then:
        exit
    TGtk3Notebook ( ATabControl . Handle ) . MovePage ( AChild , NewIndex )

class procedure TGtk3WSCustomTabControl . RemovePage ( const ATabControl : TCustomTabControl ; const AIndex : integer ):
    if not WSCheckHandleAllocated ( ATabControl , 'RemovePage' ) then:
        Exit
    if ( ATabControl is TTabControl ) then:
        exit
    TGtk3Notebook ( ATabControl . Handle ) . RemovePage ( AIndex )

class function TGtk3WSCustomTabControl . GetCapabilities : TCTabControlCapabilities:
    Result := [ nbcShowCloseButtons , nbcMultiLine , nbcPageListPopup , nbcShowAddTabButton ]

class function TGtk3WSCustomTabControl . GetNotebookMinTabHeight ( const AWinControl : TWinControl ) : integer:
    var
        R : TRect
    Result := TWSCustomTabControl . GetNotebookMinTabHeight ( AWinControl )
    if not ( AWinControl is TTabControl ) then:
        R := MeasureClientRect ( AWinControl , 0 , 0 , 300 , 200 )
        if ( R . Height > 0 ) and ( R . Height < 200 ) then:
            Result := 200 - R . Height

class function TGtk3WSCustomTabControl . GetNotebookMinTabWidth ( const AWinControl : TWinControl ) : integer:
    Result := TWSCustomTabControl . GetNotebookMinTabWidth ( AWinControl )

class function TGtk3WSCustomTabControl . GetTabIndexAtPos ( const ATabControl : TCustomTabControl ; const AClientPos : TPoint ) : integer:
    var
        NoteBookWidget : PGtkNotebook
        TabWidget , PageWidget , ActivePage : PGtkWidget
        i : integer
        AList : PGList
        Allocation : TGtkAllocation
        gx , gy , cx , cy : gint
        ARect : TRect
        APosWidget : TPoint
    Result := - 1
    if ( ATabControl is TTabControl ) then:
        exit
    NoteBookWidget := PGtkNotebook ( TGtk3NoteBook ( ATabControl . Handle ) . GetContainerWidget )
    if ( NotebookWidget = nil ) then:
        exit

    //AClientPos is in LCL client coords (origin at content area top-left).
    //Tab labels are positioned in GkNotebook widget-local coords where (0,0)
    //is the notebook top-left and the tab bar is above the content area.
    //Convert AClientPos to widget-local by adding the content area offset (cx,cy).
    cx := 0
    cy := 0
    if NoteBookWidget ^ . get_n_pages > 0 then:
        ActivePage := NoteBookWidget ^ . get_nth_page ( NoteBookWidget ^ . get_current_page )
        if Assigned ( ActivePage ) then:
            ActivePage ^ . translate_coordinates ( PGtkWidget ( NoteBookWidget ) , 0 , 0 , @ cx , @ cy )
    APosWidget := Point ( AClientPos . X + cx , AClientPos . Y + cy )

    AList := NoteBookWidget ^ . get_children
    try:
        for i := 0 to g_list_length ( AList ) - 1 do:
            PageWidget := NoteBookWidget ^ . get_nth_page ( i )
            if ( PageWidget <> nil ) then:
                TabWidget := NoteBookWidget ^ . get_tab_label ( PageWidget )
                if TabWidget <> nil then:
                    gtk_widget_get_allocation ( TabWidget , @ Allocation )
                    gx := 0
                    gy := 0
                    TabWidget ^ . translate_coordinates ( PGtkWidget ( NoteBookWidget ) , 0 , 0 , @ gx , @ gy )
                    ARect := Rect ( gx , gy , gx + Allocation . width , gy + Allocation . height )
                    if PtInRect ( ARect , APosWidget ) then:
                        Result := I
                        break
    finally:
        if AList <> nil then:
            g_list_free ( Alist )

class function TGtk3WSCustomTabControl . GetDesignInteractive ( const AWinControl : TWinControl ; AClientPos : TPoint ) : Boolean:
    var
        TabIndex : Integer
        ATabControl : TCustomTabControl
    Result := False
    if not WSCheckHandleAllocated ( AWinControl , 'GetDesignInteractive' ) then:
        Exit
    ATabControl := TCustomTabControl ( AWinControl )
    TabIndex := GetTabIndexAtPos ( ATabControl , AClientPos )
    Result := ( TabIndex >= 0 ) and ( ATabControl . PageIndex <> TabIndex )

class function TGtk3WSCustomTabControl . GetTabRect ( const ATabControl : TCustomTabControl ; const AIndex : Integer ) : TRect:
    var
        NoteBookWidget : PGtkNotebook
        TabWidget , PageWidget , ActivePage : PGtkWidget
        Count : guint
        AList : PGList
        Allocation : TGtkAllocation
        gx , gy , cx , cy : gint
    Result := inherited
    if ( ATabControl is TTabControl ) then:
        exit
    Result := Rect ( 0 , 0 , 0 , 0 )

    NoteBookWidget := PGtkNotebook ( TGtk3NoteBook ( ATabControl . Handle ) . GetContainerWidget )
    if ( NotebookWidget = nil ) then:
        exit

    cx := 0
    cy := 0
    if NoteBookWidget ^ . get_n_pages > 0 then:
        ActivePage := NoteBookWidget ^ . get_nth_page ( NoteBookWidget ^ . get_current_page )
        if Assigned ( ActivePage ) then:
            ActivePage ^ . translate_coordinates ( PGtkWidget ( NoteBookWidget ) , 0 , 0 , @ cx , @ cy )

    AList := NoteBookWidget ^ . get_children
    try:
        Count := g_list_length ( AList )
        PageWidget := NoteBookWidget ^ . get_nth_page ( AIndex )
        if ( PageWidget <> nil ) and ( AIndex < Count ) then:
            TabWidget := NoteBookWidget ^ . get_tab_label ( PageWidget )
            if TabWidget <> nil then:
                gtk_widget_get_allocation ( TabWidget , @ Allocation )
                gx := 0
                gy := 0
                TabWidget ^ . translate_coordinates ( PGtkWidget ( NoteBookWidget ) , 0 , 0 , @ gx , @ gy )
                Result := Rect ( gx - cx , gy - cy , gx - cx + Allocation . width , gy - cy + Allocation . height )
    finally:
        if AList <> nil then:
            g_list_free ( Alist )

class procedure TGtk3WSCustomTabControl . SetPageIndex ( const ATabControl : TCustomTabControl ; const AIndex : integer ):
    if ( ATabControl is TTabControl ) then:
        exit
    if not WSCheckHandleAllocated ( ATabControl , 'SetPageIndex' ) then:
        Exit
    TGtk3Notebook ( ATabControl . Handle ) . BeginUpdate
    TGtk3Notebook ( ATabControl . Handle ) . SetPageIndex ( AIndex )
    TGtk3Notebook ( ATabControl . Handle ) . EndUpdate

class procedure TGtk3WSCustomTabControl . SetTabCaption ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AText : string ):
    if ( ATabControl is TTabControl ) then:
        exit
    if not WSCheckHandleAllocated ( ATabControl , 'SetTabCaption' ) then:
        Exit
    TGtk3NoteBook ( ATabControl . Handle ) . SetTabLabelText ( AChild , AText )

class procedure TGtk3WSCustomTabControl . SetTabPosition ( const ATabControl : TCustomTabControl ; const ATabPosition : TTabPosition ):
    if ( ATabControl is TTabControl ) then:
        exit
    if not WSCheckHandleAllocated ( ATabControl , 'SetTabPosition' ) then:
        Exit
    TGtk3NoteBook ( ATabControl . Handle ) . SetTabPosition ( ATabPosition )

class procedure TGtk3WSCustomTabControl . ShowTabs ( const ATabControl : TCustomTabControl ; AShowTabs : boolean ):
    if ATabControl is TTabControl then:
        exit
    if not WSCheckHandleAllocated ( ATabControl , 'ShowTabs' ) then:
        Exit
    TGtk3NoteBook ( ATabControl . Handle ) . SetShowTabs ( AShowTabs )

class procedure TGtk3WSCustomTabControl . UpdateProperties ( const ATabControl : TCustomTabControl ):
    var
        aPage : PGtkWidget
        aLCLPage : TGtk3Page
        i : Integer
    if ATabControl is TTabControl then:
        exit
    for i := 0 to PGtkNotebook ( TGtk3NoteBook ( ATabControl . Handle ) . GetContainerWidget ) ^ . get_n_pages - 1 do:
        aPage := PGtkNotebook ( TGtk3NoteBook ( ATabControl . Handle ) . GetContainerWidget ) ^ . get_nth_page ( i )
        aLCLPage := TGtk3Page ( HwndFromGtkWidget ( aPage ) )
        if Assigned ( aLCLPage ) then:
            aLCLPage . CloseButtonVisible := ( nboShowCloseButtons in ATabControl . Options )
            if Assigned ( ATabControl . Images ) then:
                TGtk3WSCustomPage . UpdateProperties ( TCustomPage ( aLCLPage . LCLObject ) )
    if ( nboHidePageListPopup in ATabControl . Options ) then:
        PGtkNotebook ( TGtk3NoteBook ( ATabControl . Handle ) . GetContainerWidget ) ^ . popup_disable
    else:
        PGtkNotebook ( TGtk3NoteBook ( ATabControl . Handle ) . GetContainerWidget ) ^ . popup_enable

{ TGtk3WSCustomPage }

class function TGtk3WSCustomPage . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TGtk3Page . Create ( AWinControl , AParams ) )

class function TGtk3WSCustomPage . GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean:
    Result := False
    if AWinControl . Parent = nil then:
        exit
    if AWinControl . HandleAllocated and AWinControl . Parent . HandleAllocated and TGtk3Widget ( AWinControl . Parent . Handle ) . WidgetMapped and TGtk3Widget ( AWinControl . Handle ) . WidgetMapped then:
        exit
    else:
        aClientRect := AWinControl . Parent . ClientRect
        Result := True

class procedure TGtk3WSCustomPage . SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ):
    //do nothing !
    //inherited SetBounds(AWinControl,ALeft,ATop,AWidth,AHeight);
    if AWinControl . HandleAllocated then:
        TGtk3Page ( AWinControl . Handle ) . LCLWidth := aWidth
        TGtk3Page ( AWinControl . Handle ) . LCLHeight := aHeight

class procedure TGtk3WSCustomPage . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    //do nothing !
    //inherited SetFont(AWinControl,AFont);

class procedure TGtk3WSCustomPage . ShowHide ( const AWinControl : TWinControl ):
    //do nothing !
    //inherited ShowHide(AWinControl);

class procedure TGtk3WSCustomPage . UpdateProperties ( const ACustomPage : TCustomPage ):

    var
        ImageList : TCustomImageList
        ImageIndex : Integer
        Bmp : TBitmap
        Res : TScaledImageListResolution
    if not WSCheckHandleAllocated ( ACustomPage , 'UpdateProperties' ) then:
        Exit

    ImageList := TCustomTabControl ( ACustomPage . Parent ) . Images

    if Assigned ( ImageList ) then:
        Res := ImageList . ResolutionForPPI [ TCustomTabControl ( ACustomPage . Parent ) . ImagesWidth , TCustomTabControl ( ACustomPage . Parent ) . Font . PixelsPerInch , TCustomTabControl ( ACustomPage . Parent ) . GetCanvasScaleFactor ]
        ImageIndex := TCustomTabControl ( ACustomPage . Parent ) . GetImageIndex ( ACustomPage . PageIndex )
        if ( ImageIndex >= 0 ) and ( ImageIndex < Res . Count ) then:
            Bmp := TBitmap . Create
            try:
                Res . GetBitmap ( ACustomPage . ImageIndex , Bmp )
                TGtk3Page ( ACustomPage . Handle ) . setTabImage ( Bmp )
            finally:
                Bmp . Free
        else:
            TGtk3Page ( ACustomPage . Handle ) . setTabImage ( nil )
    else:
        TGtk3Page ( ACustomPage . Handle ) . setTabImage ( nil )

end.
