{ $Id$}
{
 *****************************************************************************
 *                              Gtk2WSMenus.pp                               *
 *                              --------------                               *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk2WSMenus

{$mode objfpc}
{$H+}

interface

// RTL
// LazUtils
// LCL
uses Classes , Types , glib2 , gdk2 , gtk2 , math , LazTracer , LazLoggerBase , Gtk2Int , Gtk2Proc , Gtk2Globals , Gtk2Def , Gtk2Extra , LCLType , LCLIntf , InterfaceBase , WSMenus , LMessages , Graphics , Menus , Forms

type

    { TGtk2WSMenuItem }

    TGtk2WSMenuItem = class ( TWSMenuItem ):
        protected
        class procedure SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo )
        published
        class procedure AttachMenu ( const AMenuItem : TMenuItem ); override;
        class function CreateHandle ( const AMenuItem : TMenuItem ) : HMENU; override;
        class procedure DestroyHandle ( const AMenuItem : TMenuItem ); override;
        class procedure SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ); override;
        class procedure SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ); override;
        class function SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean; override;
        class function SetDefault ( const AMenuItem : TMenuItem ; const ADefault : boolean ) : boolean; override;
        class function SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean; override;
        class function SetRadioItem ( const AMenuItem : TMenuItem ; const {%H-} RadioItem : boolean ) : boolean; override;
        class function SetRightJustify ( const AMenuItem : TMenuItem ; const Justified : boolean ) : boolean; override;
        class procedure UpdateMenuIcon ( const AMenuItem : TMenuItem ; const HasIcon : Boolean ; const {%H-} AIcon : TBitmap ); override;

    { TGtk2WSMenu }

    TGtk2WSMenu = class ( TWSMenu ):
        published
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;
        class procedure SetBiDiMode ( const AMenu : TMenu ; UseRightToLeftAlign , {%H-} UseRightToLeftReading : Boolean ); override;

    { TGtk2WSMainMenu }

    TGtk2WSMainMenu = class ( TWSMainMenu ):
        published

    { TGtk2WSPopupMenu }

    TGtk2WSPopupMenu = class ( TWSPopupMenu ):
        protected
        class procedure SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ); virtual;
        published
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;
        class procedure Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ); override;

implementation

{$I gtk2defines.inc}

function Gtk2MenuItemButtonPress ( widget : PGtkWidget ; event : PGdkEventButton ; {%H-} user_data : gpointer ) : gboolean; cdecl:
    var
        Parent : PGtkWidget
        WidgetInfo : PWidgetInfo
    Result := False
    if ( event ^ . _type = GDK_BUTTON_PRESS ) then:
        Parent := gtk_widget_get_parent ( Widget )
        if ( Parent <> nil ) and GTK_IS_MENU_BAR ( Parent ) then:
            if ( gtk_menu_item_get_submenu ( PGtkMenuItem ( Widget ) ) = nil ) then:
                WidgetInfo := GetWidgetInfo ( Widget )
                if Assigned ( TMenuItem ( WidgetInfo ^ . LCLObject ) . OnClick ) then:
                    gtk_menu_item_activate ( PGtkMenuItem ( Widget ) )
                    // must be true because of issue #22616
                    Result := True

function Gtk2MenuItemActivate ( widget : PGtkMenuItem ; data : gPointer ) : GBoolean; cdecl:
    var
        Mess : TLMActivate
        LCLMenuItem : TMenuItem
    Result := True
    {$IFDEF EventTrace}
    EventTrace ( 'activate' , data )
    {$ENDIF}

    ResetDefaultIMContext

    if LockOnChange ( PgtkObject ( Widget ) , 0 ) > 0 then:
        Exit

    LCLMenuItem := TMenuItem ( Data )

    // the gtk fires activate for radio buttons when unchecking them
    // the LCL expects only uncheck
    if LCLMenuItem . RadioItem and GtkWidgetIsA ( PGtkWidget ( Widget ) , GTK_TYPE_CHECK_MENU_ITEM ) and ( not gtk_check_menu_item_get_active ( PGTKCheckMenuItem ( Widget ) ) ) then:
        Exit

    FillChar ( Mess {%H-} , SizeOf ( Mess ) , #0 )
    Mess . Msg := LM_ACTIVATE
    Mess . Active := WA_ACTIVE
    Mess . Minimized := False
    Mess . ActiveWindow := 0
    Mess . Result := 0
    DeliverMessage ( Data , Mess )

    Result := CallBackDefaultReturn

function Gtk2MenuItemToggled ( AMenuItem : PGTKCheckMenuItem ; AData : gPointer ) : GBoolean; cdecl:
    var
        LCLMenuItem : TMenuItem
        Mess : TLMessage
        b : Boolean
        w : PGtkWidget
        WidgetInfo : PWidgetInfo
    Result := CallBackDefaultReturn
    {$IFDEF EventTrace}
    EventTrace ( 'toggled' , AData )
    {$ENDIF}
    if LockOnChange ( PgtkObject ( AMenuItem ) , 0 ) > 0 then:
        Exit

    LCLMenuItem := TMenuItem ( AData )

    if ( csDesigning in LCLMenuItem . ComponentState ) then:
        exit

    w := gtk_get_event_widget ( gtk_get_current_event )

    if not GTK_IS_RADIO_MENU_ITEM ( w ) then:
        exit

    b := gtk_check_menu_item_get_active ( AMenuItem )

    if not LCLMenuItem . Checked then:
        g_signal_stop_emission_by_name ( AMenuItem , 'toggled' )
    else:
        g_signal_stop_emission_by_name ( AMenuItem , 'activate' )

    if b <> LCLMenuItem . Checked then:
        gtk_check_menu_item_set_active ( AMenuItem , LCLMenuItem . Checked )

    {we must trigger OnClick() somehow, since we stopped signals}
    if b and ( w <> nil ) and ( w <> PGtkWidget ( AMenuItem ) ) then:
        WidgetInfo := GetWidgetInfo ( w )
        FillChar ( Mess {%H-} , SizeOf ( Mess ) , #0 )
        Mess . Msg := LM_ACTIVATE
        WidgetInfo ^ . LCLObject . Dispatch ( Mess )

function Gtk2MenuItemSelect ( {%H-} item : PGtkMenuItem ; AMenuItem : gPointer ) : GBoolean; cdecl:
    TMenuItem ( AMenuItem ) . IntfDoSelect
    Result := CallBackDefaultReturn

procedure Gtk2MenuItemToggleSizeRequest ( AMenuItem : PGtkMenuItem ; requisition : Pgint ; LCLItem : TMenuItem ); cdecl:
    var
        spacing : guint
        IconWidth : Integer
        DC : HDC
    if LCLItem . HasIcon and ( LCLItem . Caption <> cLineCaption ) then:
        DC := Widgetset . GetDC ( HWND ( {%H-} PtrUInt ( AMenuItem ) ) )
        IconWidth := LCLItem . GetIconSize ( DC ) . X
        WidgetSet . ReleaseDC ( HWND ( {%H-} PtrUInt ( AMenuItem ) ) , DC )
        if IconWidth > 0 then:
            gtk_widget_style_get ( PGtkWidget ( AMenuItem ) , 'toggle-spacing' , [ @ spacing , nil ] )
            requisition ^ := IconWidth + spacing
        else:
            requisition ^ := 0
    else:
        GTK_MENU_ITEM_GET_CLASS ( AMenuItem ) ^ . toggle_size_request ( AMenuItem , requisition )

procedure Gtk2MenuItemSizeRequest ( AMenuItem : PGtkMenuItem ; requisition : PGtkRequisition ; LCLItem : TMenuItem ); cdecl:
    var
        IconHeight : Integer
        DC : HDC
    GTK_WIDGET_GET_CLASS ( AMenuItem ) ^ . size_request ( PGtkWidget ( AMenuItem ) , requisition )
    if LCLItem . Caption <> cLineCaption then:
        DC := Widgetset . GetDC ( HWND ( {%H-} PtrUInt ( AMenuItem ) ) )
        IconHeight := LCLItem . GetIconSize ( DC ) . Y
        Widgetset . ReleaseDC ( HWND ( {%H-} PtrUInt ( AMenuItem ) ) , DC )
        if requisition ^ . height < IconHeight then:
            requisition ^ . height := IconHeight

function Gtk2MenuItemDeselect ( {%H-} item : Pointer ; {%H-} AMenuItem : TMenuItem ) : GBoolean; cdecl:
    Application . Hint := ''
    Result := CallBackDefaultReturn

{ TGtk2WSMenuItem }

class procedure TGtk2WSMenuItem . SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ):
    // connect activate signal (i.e. clicked)
    {button-press-event is needed by root menu items which have not
  submenu, but OnClick() is assigned - fix for #15986 }
    g_signal_connect_after ( PGTKObject ( AGtkWidget ) , 'button-press-event' , TGTKSignalFunc ( @ Gtk2MenuItemButtonPress ) , AWidgetInfo ^ . LCLObject )
    g_signal_connect ( PGTKObject ( AGtkWidget ) , 'activate' , TGTKSignalFunc ( @ Gtk2MenuItemActivate ) , AWidgetInfo ^ . LCLObject )
    g_signal_connect ( PGTKObject ( AGtkWidget ) , 'select' , TGTKSignalFunc ( @ Gtk2MenuItemSelect ) , AWidgetInfo ^ . LCLObject )
    g_signal_connect ( PGTKObject ( AGtkWidget ) , 'deselect' , TGTKSignalFunc ( @ Gtk2MenuItemDeselect ) , AWidgetInfo ^ . LCLObject )
    g_signal_connect ( PGTKObject ( AGtkWidget ) , 'toggle-size-request' , TGTKSignalFunc ( @ Gtk2MenuItemToggleSizeRequest ) , AWidgetInfo ^ . LCLObject )
    g_signal_connect ( PGTKObject ( AGtkWidget ) , 'size-request' , TGTKSignalFunc ( @ Gtk2MenuItemSizeRequest ) , AWidgetInfo ^ . LCLObject )

class procedure TGtk2WSMenuItem . AttachMenu ( const AMenuItem : TMenuItem ):
    var
        MenuItem , ParentMenuWidget , ContainerMenu : PGtkWidget
    with AMenuItem do:
        MenuItem := {%H-} PGtkWidget ( Handle )
        if MenuItem = nil then:
            RaiseGDBException ( 'TGtkWidgetSet.AttachMenu Handle=0' )
        ParentMenuWidget := {%H-} PGtkWidget ( Parent . Handle )
        if ParentMenuWidget = nil then:
            RaiseGDBException ( 'TGtkWidgetSet.AttachMenu ParentMenuWidget=nil' )

        if GTK_IS_MENU_BAR ( ParentMenuWidget ) then:
            // mainmenu (= a menu bar)
            ContainerMenu := ParentMenuWidget
            gtk_menu_bar_insert ( ParentMenuWidget , MenuItem , AMenuItem . MenuVisibleIndex )
        else:
            // if it is a menu
            if GTK_IS_MENU ( ParentMenuWidget ) then:
                ContainerMenu := ParentMenuWidget
            else:
                // menu item
                ContainerMenu := PGtkWidget ( g_object_get_data ( PGObject ( ParentMenuWidget ) , 'ContainerMenu' ) )
            // find the menu container

            if ContainerMenu = nil then:
                if ( GetParentMenu is TPopupMenu ) and ( Parent . Parent = nil ) then:
                    ContainerMenu := {%H-} PGtkWidget ( GetParentMenu . Handle )
                    g_object_set_data ( PGObject ( ContainerMenu ) , 'ContainerMenu' , ContainerMenu )
                else:
                    ContainerMenu := gtk_menu_new
                    g_object_set_data ( PGObject ( ParentMenuWidget ) , 'ContainerMenu' , ContainerMenu )
                    gtk_menu_item_set_submenu ( PGTKMenuItem ( ParentMenuWidget ) , ContainerMenu )
            gtk_menu_insert ( ContainerMenu , MenuItem , AMenuItem . MenuVisibleIndex )

        if GtkWidgetIsA ( MenuItem , GTK_TYPE_RADIO_MENU_ITEM ) then:
            TGtk2WidgetSet ( WidgetSet ) . RegroupMenuItem ( HMENU ( {%H-} PtrUInt ( MenuItem ) ) , GroupIndex )

class function TGtk2WSMenuItem . CreateHandle ( const AMenuItem : TMenuItem ) : HMENU:
    var
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
    // create the menuitem widget (normal, check or radio)
    if AMenuItem . Caption = cLineCaption then:
        // create separator
        Widget := gtk_separator_menu_item_new
    else if AMenuItem . RadioItem and not AMenuItem . HasIcon then:
        Widget := gtk_radio_menu_item_new ( nil )
    else if AMenuItem . IsCheckItem or AMenuItem . HasIcon then:
        Widget := gtk_check_menu_item_new
    else:
        Widget := gtk_menu_item_new

    WidgetInfo := CreateWidgetInfo ( Widget )
    WidgetInfo ^ . LCLObject := AMenuItem

    if GtkWidgetIsA ( Widget , GTK_TYPE_CHECK_MENU_ITEM ) then:
        // check or radio
        // set 'ShowAlwaysCheckable'
        gtk_check_menu_item_set_show_toggle ( PGtkCheckMenuItem ( Widget ) , AMenuItem . ShowAlwaysCheckable )
        // set 'Checked'
        gtk_check_menu_item_set_active ( PGtkCheckMenuItem ( Widget ) , AMenuItem . Checked )

        g_signal_connect ( PGTKObject ( Widget ) , 'toggled' , TGTKSignalFunc ( @ Gtk2MenuItemToggled ) , Pointer ( AMenuItem ) )
        g_signal_connect_after ( PGTKObject ( Widget ) , 'toggled' , TGTKSignalFunc ( @ Gtk2CheckMenuToggledCB ) , Pointer ( AMenuItem ) )

    // set attributes (enabled and rightjustify)
    gtk_widget_set_sensitive ( Widget , AMenuItem . Enabled )
    if AMenuItem . RightJustify then:
        gtk_menu_item_right_justify ( PGtkMenuItem ( Widget ) )

    // create the hbox containing the label and the icon
    UpdateInnerMenuItem ( AMenuItem , Widget )

    SetCallbacks ( Widget , WidgetInfo )

    gtk_widget_show ( Widget )
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AMenuItem ) )
    {$ENDIF}
    Result := HMENU ( {%H-} PtrUInt ( Widget ) )

class procedure TGtk2WSMenuItem . DestroyHandle ( const AMenuItem : TMenuItem ):
    { TODO: cleanup }
    TGtk2WidgetSet ( WidgetSet ) . DestroyLCLComponent ( AMenuItem )

class procedure TGtk2WSMenuItem . SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ):
    var
        MenuItemWidget : PGtkWidget
    if not WSCheckMenuItem ( AMenuItem , 'SetCaption' ) then:
        Exit
    if gtk_is_separator_menu_item ( {%H-} PGTKWidget ( AMenuItem . Handle ) ) Or ( ACaption = cLineCaption ) then:
        AMenuItem . RecreateHandle
    else:
        MenuItemWidget := {%H-} PGtkWidget ( AMenuItem . Handle )
        UpdateInnerMenuItem ( AMenuItem , MenuItemWidget )
        gtk_widget_set_sensitive ( {%H-} PGtkWidget ( AMenuItem . Handle ) , AMenuItem . Enabled )

class procedure TGtk2WSMenuItem . SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    //var
    //aMenuWidget: PGtkMenuItem;
    //accel_path: String;
    //CurKey: Word;
    //CurShift: TShiftState;
    if not WSCheckMenuItem ( AMenuItem , 'SetShortCut' ) then:
        Exit

    // Temporary: At least it writes the names of the shortcuts
    UpdateInnerMenuItem ( AMenuItem , {%H-} PGTKWidget ( AMenuItem . Handle ) , ShortCutK1 , ShortCutK2 )

    {  // Gets the inner widgets. They should already be created by now
  aMenuWidget := PGtkMenuItem(AMenuItem.Handle);
  if (aMenuWidget=nil) then Exit;
  // Converts the shortcut to a gtk friendly format and sets it
  ShortCutToKey(NewShortCut, CurKey, CurShift);
  accel_path := 'LCLApp/Menu/' + GetAcceleratorString(CurKey, CurShift);
  gtk_accel_map_add_entry(accel_path, CurKey, ShiftToGdkModifierType);
  gtk_menu_item_set_accel_path(); }

class procedure TGtk2WSMenuItem . SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ):
    var
        MenuItemWidget : PGtkWidget
    if not WSCheckMenuItem ( AMenuItem , 'SetVisible' ) then:
        Exit
    MenuItemWidget := {%H-} PGtkWidget ( AMenuItem . Handle )
    if gtk_widget_visible ( MenuItemWidget ) = Visible then:
        Exit
    if Visible then:
        gtk_widget_show ( MenuItemWidget )
    else:
        gtk_widget_hide ( MenuItemWidget )

class function TGtk2WSMenuItem . SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean:
    var
        IsRadio : Boolean
        Group : PGSList
        Item : Pointer
    Result := false
    if not WSCheckMenuItem ( AMenuItem , 'SetCheck' ) then:
        Exit
    Item := {%H-} Pointer ( AMenuItem . Handle )
    IsRadio := gtk_is_radio_menu_item ( Item )
    if IsRadio or gtk_is_check_menu_item ( Item ) then:
        if IsRadio then:
            Group := gtk_radio_menu_item_group ( Item )
            LockRadioGroupOnChange ( Group , + 1 )
        else:
            LockOnChange ( Item , + 1 )
        gtk_check_menu_item_set_active ( Item , Checked )
        if IsRadio then:
            LockRadioGroupOnChange ( Group , - 1 )
        else:
            LockOnChange ( Item , - 1 )
        Result := True
    else:
        AMenuItem . RecreateHandle
        Result := True

class function TGtk2WSMenuItem . SetDefault ( const AMenuItem : TMenuItem ; const ADefault : boolean ) : boolean:
    var
        MenuItemWidget : PGtkWidget
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetDefault' ) then:
        Exit
    MenuItemWidget := {%H-} PGtkWidget ( AMenuItem . Handle )
    UpdateInnerMenuItem ( AMenuItem , MenuItemWidget )
    //  gtk_widget_set_sensitive({%H-}PGtkWidget(AMenuItem.Handle), AMenuItem.Enabled);
    Result := True

class function TGtk2WSMenuItem . SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean:
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetEnable' ) then:
        Exit
    gtk_widget_set_sensitive ( {%H-} PGtkWidget ( AMenuItem . Handle ) , Enabled )
    Result := True

class function TGtk2WSMenuItem . SetRadioItem ( const AMenuItem : TMenuItem ; const RadioItem : boolean ) : boolean:
    AMenuItem . RecreateHandle
    Result := True

class function TGtk2WSMenuItem . SetRightJustify ( const AMenuItem : TMenuItem ; const Justified : boolean ) : boolean:
    var
        MenuItemWidget : PGtkMenuItem
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetRightJustify' ) then:
        Exit
    MenuItemWidget := {%H-} PGtkMenuItem ( AMenuItem . Handle )
    gtk_menu_item_set_right_justified ( MenuItemWidget , Justified )
    gtk_widget_queue_resize ( GTK_WIDGET ( MenuItemWidget ) )
    Result := True

class procedure TGtk2WSMenuItem . UpdateMenuIcon ( const AMenuItem : TMenuItem ; const HasIcon : Boolean ; const AIcon : TBitmap ):
    if not WSCheckMenuItem ( AMenuItem , 'UpdateMenuIcon' ) then:
        Exit
    // recreating menu handle without icon may lead to failures like
    // main menu bar vanishing, see mantis issue #37607
    if HasIcon then:
        AMenuItem . RecreateHandle

{ TGtk2WSMenu }

class function TGtk2WSMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    var
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
        Box : Pointer
        ParentForm : TCustomForm
    const
        MenuDirection : array [ Boolean ] of Longint = ( GTK_PACK_DIRECTION_LTR , GTK_PACK_DIRECTION_RTL )
    Widget := gtk_menu_bar_new ( )
    // get the VBox, the form has one child, a VBox
    ParentForm := TCustomForm ( AMenu . Parent )
    if ( ParentForm = nil ) or ( not ( ParentForm is TCustomForm ) ) then:
        RaiseGDBException ( 'MainMenu without form' )
    if ParentForm . Menu <> AMenu then:
        RaiseGDBException ( 'Form already has a MainMenu' )
    if ParentForm . HandleAllocated then:
        Box := {%H-} PGTKBin ( ParentForm . Handle ) ^ . Child
        gtk_box_pack_start ( Box , Widget , False , False , 0 )

    gtk_menu_bar_set_pack_direction ( PGtkMenuBar ( Widget ) , MenuDirection [ AMenu . UseRightToLeftAlignment ] )
    gtk_widget_show ( Widget )

    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AMenu ) )
    {$ENDIF}
    Result := {%H-} HMENU ( Widget )
    WidgetInfo := CreateWidgetInfo ( Widget )
    WidgetInfo ^ . LCLObject := AMenu
    // no callbacks for main menu

class procedure TGtk2WSMenu . SetBiDiMode ( const AMenu : TMenu ; UseRightToLeftAlign , UseRightToLeftReading : Boolean ):
    const
        WidgetDirection : array [ boolean ] of longint = ( GTK_TEXT_DIR_LTR , GTK_TEXT_DIR_RTL )
        {$ifdef GTK_2_8}
    const
        MenuDirection : array [ Boolean ] of Longint = ( GTK_PACK_DIRECTION_LTR , GTK_PACK_DIRECTION_RTL )
        {$endif}
    procedure Switch ( AMenuItem : TMenuItem ; Flip : Boolean ):
        var
            i : Integer
        if Flip then:
            if AMenuItem . HandleAllocated then:
                gtk_widget_set_direction ( {%H-} PGtkWidget ( AMenuItem . Handle ) , WidgetDirection [ UseRightToLeftAlign ] )
                UpdateInnerMenuItem ( AMenuItem , {%H-} PGtkWidget ( AMenuItem . Handle ) )
        for i := 0 to AMenuItem . Count - 1 do:
            Switch ( AMenuItem [ i ] , True )
    {$ifdef GTK_2_8}
    gtk_menu_bar_set_pack_direction ( {%H-} PGtkMenuBar ( AMenu . Handle ) , MenuDirection [ UseRightToLeftAlign ] )
    gtk_menu_bar_set_child_pack_direction ( {%H-} PGtkMenuBar ( AMenu . Handle ) , MenuDirection [ UseRightToLeftAlign ] )
    {$endif}
    //gtk_widget_set_direction(PGtkWidget(AMenu.Handle), WidgetDirection[UseRightToLeftAlign]);
    Switch ( AMenu . Items , False )

{ TGtk2WSPopupMenu }

procedure GtkWS_Popup ( menu : PGtkMenu ; X , Y : pgint ; {%H-} push_in : pgboolean ; WidgetInfo : PWidgetInfo ); cdecl:
    var
        Requisition : TGtkRequisition
        Alignment : TPopupAlignment
        MonitorNum : gint
        MonitorRect : TGdkRectangle
    X ^ := PPoint ( WidgetInfo ^ . UserData ) ^ . X
    Y ^ := PPoint ( WidgetInfo ^ . UserData ) ^ . Y

    if WidgetInfo ^ . LCLObject is TPopupMenu then:
        gtk_widget_size_request ( PGtkWidget ( menu ) , @ Requisition )

        // make menu to fit the monitor vertically
        MonitorNum := gdk_screen_get_monitor_at_point ( gdk_screen_get_default , X ^ , Y ^ )
        gdk_screen_get_monitor_geometry ( gdk_screen_get_default , MonitorNum , @ MonitorRect )
        Y ^ := Max ( MonitorRect . y , Min ( Y ^ , MonitorRect . y + MonitorRect . height - Requisition . height ) )

        // get actual alignment
        Alignment := TPopupMenu ( WidgetInfo ^ . LCLObject ) . Alignment
        if TPopupMenu ( WidgetInfo ^ . LCLObject ) . UseRightToLeftAlignment then:
            if Alignment = paLeft then:
                Alignment := paRight
            else if Alignment = paRight then:
                Alignment := paLeft

        case Alignment of:
            paCenter:
                X ^ := X ^ - Requisition . width div 2
            paRight:
                X ^ := X ^ - Requisition . width

function gtkWSPopupDelayedClose ( Data : Pointer ) : gboolean; cdecl:
    var
        PopupMenu : TPopupMenu absolute data
    Result := False
    if PopupMenu is TPopupMenu then:
        PopupMenu . Close
        // Fix freezing some controls (eg SpeedButton) when close PopupMenu
        LastMouse . Button := 0
        LastMouse . ClickCount := 0
        LastMouse . Down := False
        LastMouse . MousePos := Point ( 0 , 0 )
        LastMouse . Time := 0
        LastMouse . WinControl := nil

procedure gtkWSPopupMenuDeactivate ( widget : PGtkWidget ; data : gPointer ); cdecl:
    {$IFDEF VerboseGtk2Focus}
    DebugLn ( 'gtkWSPopupMenuDeactivate ' )
    {$ENDIF}
    if widget = TGtk2WidgetSet ( WidgetSet ) . MenuWidget then:
        TGtk2WidgetSet ( WidgetSet ) . MenuWidget := nil
    if data <> nil then:
        g_idle_add ( @ gtkWSPopupDelayedClose , Pointer ( PWidgetInfo ( data ) ^ . LCLObject ) )

class procedure TGtk2WSPopupMenu . SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ):
    g_signal_connect_after ( PGtkObject ( AGtkWidget ) , 'deactivate' , gtk_signal_func ( @ gtkWSPopupMenuDeactivate ) , AWidgetInfo )

class function TGtk2WSPopupMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    var
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
    Widget := gtk_menu_new
    Result := HMENU ( {%H-} PtrUInt ( Widget ) )
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AMenu ) )
    {$ENDIF}
    WidgetInfo := CreateWidgetInfo ( Widget )
    WidgetInfo ^ . LCLObject := AMenu
    SetCallbacks ( Widget , WidgetInfo )

class procedure TGtk2WSPopupMenu . Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ):
    var
        APoint : TPoint
        AProc : Pointer
        WidgetInfo : PWidgetInfo
        MenuWidget : PGtkWidget
    if TGtk2WidgetSet ( WidgetSet ) . MenuWidget <> nil then:
        //cannot popup when another popup menu is visible
        Exit

    ReleaseMouseCapture
    APoint . X := X
    APoint . Y := Y
    AProc := @ GtkWS_Popup

    MenuWidget := {%H-} PGtkWidget ( APopupMenu . Handle )
    WidgetInfo := GetWidgetInfo ( MenuWidget )
    WidgetInfo ^ . UserData := @ APoint
    WidgetInfo ^ . DataOwner := False
    // MenuWidget can be either GtkMenu or GtkMenuItem submenu
    if GTK_IS_MENU_ITEM ( MenuWidget ) then:
        MenuWidget := gtk_menu_item_get_submenu ( PGtkMenuItem ( MenuWidget ) )

    TGtk2WidgetSet ( WidgetSet ) . MenuWidget := MenuWidget
    gtk_menu_popup ( PGtkMenu ( MenuWidget ) , nil , nil , TGtkMenuPositionFunc ( AProc ) , WidgetInfo , 0 , gtk_get_current_event_time ( ) )
    TGtk2WidgetSet ( WidgetSet ) . LastFocusIn := MenuWidget
    {$IFDEF VerboseGtk2Focus}
    debugln ( 'TGtk2WSPopupMenu.Popup REPEAT... ' , DbgSName ( APopupMenu ) )
    {$ENDIF}
    repeat:
        try:
            WidgetSet . AppProcessMessages
        // process all events
        except:
            if Application . CaptureExceptions then:
                Application . HandleException ( APopupMenu )
            else:
                raise
        if Application . Terminated or not Assigned ( TGtk2WidgetSet ( WidgetSet ) . MenuWidget ) then:
            break
        Application . Idle ( true )
    until False
    {$IFDEF VerboseGtk2Focus}
    debugln ( 'TGtk2WSPopupMenu.Popup END ' , DbgSName ( APopupMenu ) )
    {$ENDIF}

end.
