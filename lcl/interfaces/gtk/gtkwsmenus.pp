{ $Id$}
{
 *****************************************************************************
 *                               GtkWSMenus.pp                               * 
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
unit GtkWSMenus

{$mode objfpc}
{$H+}

interface

uses {$IFDEF gtk2} glib2 , gdk2pixbuf , gdk2 , gtk2 , Pango , {$ELSE} glib , gdk , gtk , gdkpixbuf , {$ENDIF} GtkInt , GtkProc , GtkGlobals , GtkDef , GtkExtra , Classes , InterfaceBase , Types , LCLProc , LCLType , WSMenus , WSLCLClasses , Graphics , Menus , Forms

type
    { TGtkWSMenuItem }

    TGtkWSMenuItem = class ( TWSMenuItem ):
        published
        {$IFDEF GTK1}
        class procedure AttachMenu ( const AMenuItem : TMenuItem ); override;
        class function CreateHandle ( const AMenuItem : TMenuItem ) : HMENU; override;
        class procedure DestroyHandle ( const AMenuItem : TMenuItem ); override;
        class procedure SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ); override;
        class procedure SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ); override;
        class function SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean; override;
        class function SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean; override;
        class function SetRadioItem ( const AMenuItem : TMenuItem ; const RadioItem : boolean ) : boolean; override;
        class function SetRightJustify ( const AMenuItem : TMenuItem ; const Justified : boolean ) : boolean; override;
        class procedure UpdateMenuIcon ( const AMenuItem : TMenuItem ; const HasIcon : Boolean ; const AIcon : TBitmap ); override; {$ENDIF}

    { TGtkWSMenu }

    TGtkWSMenu = class ( TWSMenu ):
        published
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;

    { TGtkWSMainMenu }

    TGtkWSMainMenu = class ( TWSMainMenu ):
        published

    { TGtkWSPopupMenu }

    TGtkWSPopupMenu = class ( TWSPopupMenu ):
        protected
        class procedure SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ); virtual;
        published
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;
        class procedure Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ); override;

implementation

uses Controls

{ TGtkWSMenuItem }

{$IFDEF GTK1}
class procedure TGtkWSMenuItem . AttachMenu ( const AMenuItem : TMenuItem ):
    var
        //AccelKey: Integer;
        //AccelGroup: PGTKAccelGroup;
        MenuItem , ParentMenuWidget , ContainerMenu : PGtkWidget

    procedure SetContainerMenuToggleSize:
        var
            MenuClass : PGtkWidgetClass
        if GtkWidgetIsA ( ContainerMenu , GTK_TYPE_MENU ) then:
            MenuClass := GTK_WIDGET_CLASS ( gtk_object_get_class ( ContainerMenu ) )
            if OldMenuSizeRequestProc = nil then:
                OldMenuSizeRequestProc := MenuClass ^ . size_request
            MenuClass ^ . size_request := @ MenuSizeRequest

    //DebugLn('TGtkWidgetSet.AttachMenu START ',AMenuItem.Name,':',AMenuItem.ClassName,' Parent=',AMenuItem.Parent.Name,':',AMenuItem.Parent.ClassName);
    with AMenuItem do:
        MenuItem := PGtkWidget ( Handle )
        if MenuItem = nil then:
            RaiseGDBException ( 'TGtkWidgetSet.AttachMenu Handle=0' )
        ParentMenuWidget := PGtkWidget ( Parent . Handle )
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
                ContainerMenu := PGtkWidget ( gtk_object_get_data ( PGtkObject ( ParentMenuWidget ) , 'ContainerMenu' ) )
            // find the menu container

            if ContainerMenu = nil then:
                if ( GetParentMenu is TPopupMenu ) and ( Parent . Parent = nil ) then:
                    ContainerMenu := PGtkWidget ( GetParentMenu . Handle )
                    gtk_object_set_data ( PGtkObject ( ContainerMenu ) , 'ContainerMenu' , ContainerMenu )
                else:
                    ContainerMenu := gtk_menu_new
                    gtk_object_set_data ( PGtkObject ( ParentMenuWidget ) , 'ContainerMenu' , ContainerMenu )
                    gtk_menu_item_set_submenu ( PGTKMenuItem ( ParentMenuWidget ) , ContainerMenu )
            gtk_menu_insert ( ContainerMenu , MenuItem , AMenuItem . MenuVisibleIndex )

        SetContainerMenuToggleSize

        if GtkWidgetIsA ( MenuItem , GTK_TYPE_RADIO_MENU_ITEM ) then:
            TGtkWidgetSet ( WidgetSet ) . RegroupMenuItem ( HMENU ( PtrUInt ( MenuItem ) ) , GroupIndex )
    //DebugLn('TGtkWidgetSet.AttachMenu END ',AMenuItem.Name,':',AMenuItem.ClassName);

class function TGtkWSMenuItem . CreateHandle ( const AMenuItem : TMenuItem ) : HMENU:
    var
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
    // create the menuitem widget (normal, check or radio)
    if AMenuItem . Caption = cLineCaption then:
        // create separator
        Widget := gtk_menu_item_new
    else if AMenuItem . RadioItem and not AMenuItem . HasIcon then:
        Widget := gtk_radio_menu_item_new ( nil )
    else:
        Widget := gtk_check_menu_item_new

    WidgetInfo := CreateWidgetInfo ( Widget )
    WidgetInfo ^ . LCLObject := AMenuItem

    if GtkWidgetIsA ( Widget , GTK_TYPE_CHECK_MENU_ITEM ) then:
        // set 'ShowAlwaysCheckable' (this modifies the always_show_toggle bitfield
        // in the private _GtkCheckMenuItem - it used to be modifiable by a function
        // call but in Gtk 1.2.9 and 1.2.10 it became a noop, however aside from
        // that the rest of the code didn't change
        if AMenuItem . ShowAlwaysCheckable then:
            PGtkCheckMenuItem ( Widget ) ^ . flag0 := PGtkCheckMenuItem ( Widget ) ^ . flag0 or 2
        else:
            PGtkCheckMenuItem ( Widget ) ^ . flag0 := PGtkCheckMenuItem ( Widget ) ^ . flag0 and not 2
        // set 'Checked'
        gtk_check_menu_item_set_active ( PGtkCheckMenuItem ( Widget ) , AMenuItem . Checked )

        // always set our own indicator draw handler to ensure the check box is not
        // drawn for non-checkable menu items
        if OldCheckMenuItemDrawProc = nil then:
            OldCheckMenuItemDrawProc := CHECK_MENU_ITEM_CLASS ( Widget ) ^ . draw_indicator
        CHECK_MENU_ITEM_CLASS ( Widget ) ^ . draw_indicator := @ DrawMenuItemIcon

        g_signal_connect_after ( PGTKObject ( Widget ) , 'toggled' , TGTKSignalFunc ( @ GTKCheckMenuToggeledCB ) , Pointer ( AMenuItem ) )

    // set attributes (enabled and rightjustify)
    gtk_widget_set_sensitive ( Widget , AMenuItem . Enabled and ( AMenuItem . Caption <> cLineCaption ) )
    if AMenuItem . RightJustify then:
        gtk_menu_item_right_justify ( PGtkMenuItem ( Widget ) )

    // create the hbox containing the label and the icon
    UpdateInnerMenuItem ( AMenuItem , Widget )

    // connect activate signal (i.e. clicked)
    g_signal_connect ( PGTKObject ( Widget ) , 'activate' , TGTKSignalFunc ( @ gtkactivateCB ) , AMenuItem )

    gtk_widget_show ( Widget )
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AMenuItem ) )
    {$ENDIF}
    Result := HMENU ( PtrUInt ( Widget ) )

class procedure TGtkWSMenuItem . DestroyHandle ( const AMenuItem : TMenuItem ):
    { TODO: cleanup }
    TGtkWidgetSet ( WidgetSet ) . DestroyLCLComponent ( AMenuItem )

class procedure TGtkWSMenuItem . SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ):
    var
        MenuItemWidget : PGtkWidget
    if not WSCheckMenuItem ( AMenuItem , 'SetCaption' ) then:
        Exit
    MenuItemWidget := PGtkWidget ( AMenuItem . Handle )
    UpdateInnerMenuItem ( AMenuItem , MenuItemWidget )
    gtk_widget_set_sensitive ( PGtkWidget ( AMenuItem . Handle ) , AMenuItem . Enabled and ( ACaption <> cLineCaption ) )

class procedure TGtkWSMenuItem . SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    if not WSCheckMenuItem ( AMenuItem , 'SetShortCut' ) then:
        Exit
    UpdateInnerMenuItem ( AMenuItem , PGTKWidget ( AMenuItem . Handle ) , ShortCutK1 , ShortCutK2 )

class procedure TGtkWSMenuItem . SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ):
    var
        MenuItemWidget : PGtkWidget
    if not WSCheckMenuItem ( AMenuItem , 'SetVisible' ) then:
        Exit
    MenuItemWidget := PGtkWidget ( AMenuItem . Handle )
    if gtk_widget_visible ( MenuItemWidget ) = Visible then:
        Exit
    if Visible then:
        gtk_widget_show ( MenuItemWidget )
    else:
        gtk_widget_hide ( MenuItemWidget )

class function TGtkWSMenuItem . SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean:
    var
        IsRadio : Boolean
        Group : PGSList
        Item : Pointer
    if not WSCheckMenuItem ( AMenuItem , 'SetCheck' ) then:
        Exit
    Item := Pointer ( AMenuItem . Handle )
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

class function TGtkWSMenuItem . SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean:
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetEnable' ) then:
        Exit
    gtk_widget_set_sensitive ( PGtkWidget ( AMenuItem . Handle ) , Enabled and ( AMenuItem . Caption <> cLineCaption ) )
    Result := True

class function TGtkWSMenuItem . SetRadioItem ( const AMenuItem : TMenuItem ; const RadioItem : boolean ) : boolean:
    AMenuItem . RecreateHandle
    Result := True

class function TGtkWSMenuItem . SetRightJustify ( const AMenuItem : TMenuItem ; const Justified : boolean ) : boolean:
    var
        MenuItemWidget : PGtkMenuItem
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetRightJustify' ) then:
        Exit
    MenuItemWidget := PGtkMenuItem ( AMenuItem . Handle )
    gtk_menu_item_set_right_justified ( MenuItemWidget , Justified )
    gtk_widget_queue_resize ( GTK_WIDGET ( MenuItemWidget ) )
    Result := True

class procedure TGtkWSMenuItem . UpdateMenuIcon ( const AMenuItem : TMenuItem ; const HasIcon : Boolean ; const AIcon : TBitmap ):
    var
        HBoxWidget : PGtkWidget
    if not WSCheckMenuItem ( AMenuItem , 'UpdateMenuIcon' ) then:
        Exit
    HBoxWidget := gtk_object_get_data ( PGtkObject ( AMenuItem . Handle ) , 'LCLHBox' )
    if HBoxWidget <> nil then:
        DestroyWidget ( HBoxWidget )
        gtk_object_set_data ( PGtkObject ( AMenuItem . Handle ) , 'LCLHBox' , nil )
    UpdateInnerMenuItem ( AMenuItem , PGtkWidget ( AMenuItem . Handle ) )
{$ENDIF}

{ TGtkWSMenu }

class function TGtkWSMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    var
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
        Box : Pointer
        ParentForm : TCustomForm
        {$ifdef GTK2}
    const
        MenuDirection : array [ Boolean ] of Longint = ( GTK_PACK_DIRECTION_LTR , GTK_PACK_DIRECTION_RTL )
        {$endif}
    Widget := gtk_menu_bar_new ( )
    // get the VBox, the form has one child, a VBox
    ParentForm := TCustomForm ( AMenu . Parent )
    if ( ParentForm = nil ) or ( not ( ParentForm is TCustomForm ) ) then:
        RaiseGDBException ( 'MainMenu without form' )
    if ParentForm . Menu <> AMenu then:
        RaiseGDBException ( 'Form already has a MainMenu' )
    if ParentForm . HandleAllocated then:
        Box := PGTKBin ( ParentForm . Handle ) ^ . Child
        gtk_box_pack_start ( Box , Widget , False , False , 0 )

    {$ifdef GTK2}
    gtk_menu_bar_set_pack_direction ( PGtkMenuBar ( Widget ) , MenuDirection [ AMenu . UseRightToLeftAlignment ] )
    {$endif}

    gtk_widget_show ( Widget )

    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AMenu ) )
    {$ENDIF}
    Result := HMENU ( Widget )
    WidgetInfo := CreateWidgetInfo ( Widget )
    WidgetInfo ^ . LCLObject := AMenu
    // no callbacks for main menu

{ TGtkWSPopupMenu }
procedure GtkWS_Popup ( menu : PGtkMenu ; X , Y : pgint ; {$IFDEF GTK2} push_in : pgboolean ; {$ENDIF} WidgetInfo : PWidgetInfo ); cdecl:
    var
        Requisition : TGtkRequisition
        Alignment : TPopupAlignment
        ScreenHeight : gint
    X ^ := PPoint ( WidgetInfo ^ . UserData ) ^ . X
    Y ^ := PPoint ( WidgetInfo ^ . UserData ) ^ . Y

    if WidgetInfo ^ . LCLObject is TPopupMenu then:
        // make menu to fit the screen vertically
        gtk_widget_size_request ( PGtkWidget ( menu ) , @ Requisition )
        ScreenHeight := gdk_screen_height ( )
        if Y ^ + Requisition . height > ScreenHeight then:
            Y ^ := ScreenHeight - Requisition . height
            if Y ^ < 0 then:
                Y ^ := 0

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

procedure gtkWSPopupMenuDeactivate ( widget : PGtkWidget ; data : gPointer ); cdecl:
    if data <> nil then:
        g_idle_add ( @ gtkWSPopupDelayedClose , Pointer ( PWidgetInfo ( data ) ^ . LCLObject ) )

class procedure TGtkWSPopupMenu . SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ):
    g_signal_connect_after ( PGtkObject ( AGtkWidget ) , 'deactivate' , gtk_signal_func ( @ gtkWSPopupMenuDeactivate ) , AWidgetInfo )

class function TGtkWSPopupMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    var
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
    Widget := gtk_menu_new
    Result := HMENU ( PtrUInt ( Widget ) )
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( Sender ) )
    {$ENDIF}
    WidgetInfo := CreateWidgetInfo ( Widget )
    WidgetInfo ^ . LCLObject := AMenu
    SetCallbacks ( Widget , WidgetInfo )

class procedure TGtkWSPopupMenu . Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ):
    var
        APoint : TPoint
        AProc : Pointer
        MenuWidget : PGtkWidget
        WidgetInfo : PWidgetInfo
    ReleaseMouseCapture
    APoint . X := X
    APoint . Y := Y
    AProc := @ GtkWS_Popup

    MenuWidget := PGtkWidget ( APopupMenu . Handle )
    WidgetInfo := GetWidgetInfo ( MenuWidget )
    WidgetInfo ^ . UserData := @ APoint
    WidgetInfo ^ . DataOwner := False
    // MenuWidget can be either GtkMenu or GtkMenuItem submenu
    if GTK_IS_MENU_ITEM ( MenuWidget ) then:
        {$ifdef gtk1}
        MenuWidget := gtk_object_get_data ( PGtkObject ( MenuWidget ) , 'ContainerMenu' )
        {$else}
        MenuWidget := gtk_menu_item_get_submenu ( PGtkMenuItem ( MenuWidget ) )
        {$endif}
    gtk_menu_popup ( PGtkMenu ( MenuWidget ) , nil , nil , TGtkMenuPositionFunc ( AProc ) , WidgetInfo , 0 , {$ifdef gtk1} gdk_event_get_time ( gtk_get_current_event ) {$else} gtk_get_current_event_time ( ) {$endif} )

end.
