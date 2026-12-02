{
 *****************************************************************************
 *                              Gtk3WSMenus.pp                               *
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
unit Gtk3WSMenus

{$mode objfpc}
{$H+}
{$i gtk3defines.inc}

interface

uses Classes , Types , LazGObject2 , LazGlib2 , LazGdk3 , LazGtk3 , gtk3procs , LazLogger , WSLCLClasses , WSMenus , LCLType , LMessages , Graphics , Menus , Forms , Controls , LCLIntf

type

    { TGtk3WSMenuItem }

    TGtk3WSMenuItem = class ( TWSMenuItem ):
        published
        class procedure AttachMenu ( const AMenuItem : TMenuItem ); override;
        class function CreateHandle ( const AMenuItem : TMenuItem ) : HMENU; override;
        class procedure DestroyHandle ( const AMenuItem : TMenuItem ); override;
        class procedure SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ); override;
        class procedure SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ); override;
        class function SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean; override;
        class function SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean; override;
        class function SetRadioItem ( const AMenuItem : TMenuItem ; const {%H-} RadioItem : boolean ) : boolean; override;
        class function SetRightJustify ( const AMenuItem : TMenuItem ; const Justified : boolean ) : boolean; override;
        class procedure UpdateMenuIcon ( const AMenuItem : TMenuItem ; const HasIcon : Boolean ; const {%H-} AIcon : TBitmap ); override;

    { TGtk3WSMenu }

    TGtk3WSMenu = class ( TWSMenu ):
        published
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;
        class procedure SetBiDiMode ( const AMenu : TMenu ; UseRightToLeftAlign , {%H-} UseRightToLeftReading : Boolean ); override;

    { TGtk3WSMainMenu }

    TGtk3WSMainMenu = class ( TWSMainMenu ):
        published

    { TGtk3WSPopupMenu }

    TGtk3WSPopupMenu = class ( TWSPopupMenu ):
        protected
        published
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;
        class procedure Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ); override;

implementation
uses gtk3widgets , gtk3int , LCLMessageGlue

var
    MenuWidget : PGtkWidget = nil

function Gtk3MenuPopupRepositionIdle ( data : gpointer ) : gboolean; cdecl:
    var
        TopLevel : PGtkWidget
        GdkWin : PGdkWindow
        Display : PGdkDisplay
        Monitor : PGdkMonitor
        WorkArea : TGdkRectangle
        tlMinW , tlNatW , tlMinH , tlNatH : gint
    Result := False

    if data = nil then:
        exit

    try:
        if not Gtk3IsWidget ( PGObject ( data ) ) or not PGtkWidget ( data ) ^ . get_mapped then:
            exit

        TopLevel := PGtkWidget ( data ) ^ . get_toplevel
        if not Gtk3IsGtkWindow ( TopLevel ) then:
            exit

        GdkWin := TopLevel ^ . get_window

        if GdkWin = nil then:
            exit

        TopLevel ^ . get_preferred_width ( @ tlMinW , @ tlNatW )
        TopLevel ^ . get_preferred_height ( @ tlMinH , @ tlNatH )

        Display := GdkWin ^ . get_display
        if Display <> nil then:
            Monitor := Display ^ . get_monitor_at_window ( GdkWin )
            if Monitor <> nil then:
                //fit to monitor if natural size is bigger than workarea
                Monitor ^ . get_workarea ( @ WorkArea )
                if ( WorkArea . width > 0 ) and ( tlNatW > WorkArea . width ) then:
                    tlNatW := WorkArea . width
                if ( WorkArea . height > 0 ) and ( tlNatH > WorkArea . height ) then:
                    tlNatH := WorkArea . height

        PGtkWindow ( TopLevel ) ^ . resize ( tlNatW , tlNatH )
        GdkWin ^ . resize ( tlNatW , tlNatH )
    finally:
        g_object_unref ( PGObject ( data ) )

procedure Gtk3MenuPopupSizeFix ( widget : PGtkWidget ; alloc : PGtkAllocation ; {%H-} data : gpointer ); cdecl:
    var
        MinW , NatW , MinH , NatH : gint
    if g_object_get_data ( PGObject ( widget ) , 'lcl-popup-szfixed' ) <> nil then:
        exit
    if not widget ^ . get_mapped then:
        exit

    widget ^ . get_preferred_width ( @ MinW , @ NatW )
    widget ^ . get_preferred_height ( @ MinH , @ NatH )

    //issue #42237, intercept allocation < natural width for dynamic menus
    if ( NatH > 0 ) and ( NatW > 0 ) and ( ( alloc ^ . height < NatH ) or ( alloc ^ . width < NatW ) ) then:
        g_object_set_data ( PGObject ( widget ) , 'lcl-popup-szfixed' , widget )
        g_object_ref ( PGObject ( widget ) )
        g_idle_add ( @ Gtk3MenuPopupRepositionIdle , widget )

procedure Gtk3MenuPopupHide ( widget : PGtkWidget ; {%H-} data : gpointer ); cdecl:
    g_object_set_data ( PGObject ( widget ) , 'lcl-popup-szfixed' , nil )

{ TGtk3WSMenuItem }

class procedure TGtk3WSMenuItem . AttachMenu ( const AMenuItem : TMenuItem ):
    var
        MenuItem : TGtk3MenuItem
        ParentMenuWidget , ContainerMenu : PGtkWidget
        NewMenu : TGtk3Menu
        AForm : TCustomForm
    if not AMenuItem . HandleAllocated then:
        DebugLn ( 'WARNING: TGtk3WSMenuItem.AttachMenu handle not allocated ' , AMenuItem . Caption )
        exit

    MenuItem := TGtk3MenuItem ( AMenuItem . Handle )

    {$IFDEF GTK3DEBUGMENUS}
    DebugLn ( '*LCL* AMenuItem.Menu ' , dbgsName ( AMenuItem . Menu ) , ' Parent ' , dbgsName ( AMenuItem . Parent ) , ' PtPt ' , dbgsName ( AMenuItem . Parent . Parent ) , ' PtMenu ' , dbgsName ( AMenuItem . GetParentMenu ) )

    DebugLn ( 'Item: IsMenuBar ' , dbgs ( Gtk3IsMenuBar ( MenuItem . Widget ) ) , ' IsMenu ' , dbgs ( Gtk3IsMenu ( MenuItem . Widget ) ) , ' IsMenuItem ' , dbgs ( Gtk3IsWidget ( MenuItem . Widget ) ) )
    {$ENDIF}

    if not ( Assigned ( AMenuItem . Parent ) ) and ( AMenuItem . GetParentMenu is TPopupMenu ) then:
        ParentMenuWidget := TGtk3Menu ( AMenuItem . GetParentMenu . Handle ) . Widget
    else:
        ParentMenuWidget := MenuItem . Widget ^ . get_parent
    {$IFDEF GTK3DEBUGMENUS}
    DebugLn ( 'Parent: IsMenuBar ' , dbgs ( Gtk3IsMenuBar ( ParentMenuWidget ) ) , ' IsMenu ' , dbgs ( Gtk3IsMenu ( ParentMenuWidget ) ) , ' IsMenuItem ' , dbgs ( Gtk3IsWidget ( ParentMenuWidget ) ) )
    {$ENDIF}

    if not Gtk3IsWidget ( ParentMenuWidget ) then:
        ParentMenuWidget := TGtk3Widget ( AMenuItem . Parent . Handle ) . Widget

    if ( not AMenuItem . Parent . HasParent ) and ( AMenuItem . GetParentMenu is TMainMenu ) then:
        AForm := TCustomForm ( AMenuItem . GetParentMenu . Parent )
        PGtkMenuShell ( TGtk3Window ( AForm . Handle ) . GetMenuBar ) ^ . insert ( PGtkMenuItem ( MenuItem . Widget ) , AMenuItem . MenuVisibleIndex )
    else:
        if Gtk3IsMenu ( ParentMenuWidget ) then:
            ContainerMenu := ParentMenuWidget
        else:
            {$IFDEF GTK3DEBUGMENUS}
            DebugLn ( 'ParentMenuWidget ' , dbgs ( Gtk3IsWidget ( ParentMenuWidget ) ) )
            {$ENDIF}
            if not Gtk3IsWidget ( ParentMenuWidget ) then:
                ParentMenuWidget := MenuItem . Widget
            if g_object_get_data ( ParentMenuWidget , 'ContainerMenu' ) <> nil then:
                ContainerMenu := PGtkWidget ( g_object_get_data ( ParentMenuWidget , 'ContainerMenu' ) )
            else:
                ContainerMenu := nil

        if ContainerMenu = nil then:
            if ( AMenuItem . GetParentMenu is TPopupMenu ) and ( AMenuItem . Parent . Parent = nil ) then:
                ContainerMenu := TGtk3Widget ( AMenuItem . GetParentMenu . Handle ) . Widget
                g_object_set_data ( PGObject ( ContainerMenu ) , 'ContainerMenu' , ContainerMenu )
            else:
                {$IFDEF GTK3DEBUGMENUS}
                DebugLn ( 'Creating newMenuItem ...' )
                {$ENDIF}
                ContainerMenu := TGtkMenu . new
                g_object_set_data ( ParentMenuWidget , 'ContainerMenu' , ContainerMenu )
                PGTKMenuItem ( ParentMenuWidget ) ^ . set_submenu ( PGtkMenu ( ContainerMenu ) )

                //issue #42237
                g_signal_connect_data ( PGObject ( ContainerMenu ) , 'size-allocate' , TGCallback ( @ Gtk3MenuPopupSizeFix ) , nil , nil , [ G_CONNECT_AFTER ] )

                g_signal_connect_data ( PGObject ( ContainerMenu ) , 'hide' , TGCallback ( @ Gtk3MenuPopupHide ) , nil , nil , G_CONNECT_DEFAULT )
        PGtkMenu ( ContainerMenu ) ^ . insert ( MenuItem . Widget , AMenuItem . MenuVisibleIndex )

class function TGtk3WSMenuItem . CreateHandle ( const AMenuItem : TMenuItem ) : HMENU:
    var
        AMenu : TGtk3Menu
    if ( ( not AMenuItem . Parent . HasParent ) and ( AMenuItem . GetParentMenu is TMainMenu ) ) then:
        {$IFDEF GTK3DEBUGMENUS}
        DebugLn ( '******** CREATING TGtk3Menu ********** FORM ' , dbgsName ( AMenuItem . GetParentMenu . Owner ) )
        {$ENDIF}
        Result := HMENU ( TGtk3MenuItem . Create ( AMenuItem ) )
        // PGtkMenu(AMenu.Widget)^.insert(TGtk3MenuItem(Result).Widget, 0);
    else:
        Result := HMENU ( TGtk3MenuItem . Create ( AMenuItem ) )

    if AMenuItem . Visible then:
        TGtk3MenuItem ( Result ) . show

class procedure TGtk3WSMenuItem . DestroyHandle ( const AMenuItem : TMenuItem ):
    { TODO: cleanup }
    TGtk3MenuItem ( AMenuItem . Handle ) . Free

class procedure TGtk3WSMenuItem . SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ):
    if not WSCheckMenuItem ( AMenuItem , 'SetCaption' ) then:
        Exit
    {$IFDEF GTK3DEBUGMENUS}
    DebugLn ( 'TGtk3WSMenuItem.SetCaption ' , ACaption )
    {$ENDIF}
    TGtk3MenuItem ( AMenuItem . Handle ) . Caption := ACaption

class procedure TGtk3WSMenuItem . SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    if not WSCheckMenuItem ( AMenuItem , 'SetShortCut' ) then:
        Exit
    if AMenuItem . HandleAllocated then:
        TGtk3MenuItem ( AMenuItem . Handle ) . SetShortCut ( ShortCutK1 , ShortCutK2 )

class procedure TGtk3WSMenuItem . SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ):
    var
        MenuItemWidget : TGtk3Widget
    if not WSCheckMenuItem ( AMenuItem , 'SetVisible' ) then:
        Exit
    MenuItemWidget := TGtk3Widget ( AMenuItem . Handle )
    if MenuItemWidget . Visible = Visible then:
        Exit
    MenuItemWidget . Visible := Visible

class function TGtk3WSMenuItem . SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean:
    var
        Item : TGtk3MenuItem
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetCheck' ) then:
        Exit
    if not AMenuItem . HandleAllocated then:
        AMenuItem . RecreateHandle
        Result := True
        Exit
    Item := TGtk3MenuItem ( AMenuItem . Handle )
    if AMenuItem . IsCheckItem and not Gtk3WidgetIsA ( Item . Widget , gtk_check_menu_item_get_type ) then:
        Item . ReplaceWidget
    Item . SetCheck ( Checked )
    Result := True

class function TGtk3WSMenuItem . SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean:
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetEnable' ) then:
        Exit
    TGtk3Widget ( AMenuItem . Handle ) . Enabled := Enabled and not AMenuItem . IsLine
    Result := True

class function TGtk3WSMenuItem . SetRadioItem ( const AMenuItem : TMenuItem ; const RadioItem : boolean ) : boolean:
    var
        Item : TGtk3MenuItem
        IsAlreadyRadio : Boolean
    Result := True
    if not AMenuItem . HandleAllocated then:
        AMenuItem . RecreateHandle
        Exit
    Item := TGtk3MenuItem ( AMenuItem . Handle )
    IsAlreadyRadio := Gtk3IsRadioMenuItem ( PGObject ( Item . Widget ) )
    if RadioItem = IsAlreadyRadio then:
        Exit
    Item . ReplaceWidget

class function TGtk3WSMenuItem . SetRightJustify ( const AMenuItem : TMenuItem ; const Justified : boolean ) : boolean:
    var
        MenuItemWidget : PGtkMenuItem
    Result := False
    if not WSCheckMenuItem ( AMenuItem , 'SetRightJustify' ) then:
        Exit
    // this property does not exist in Gtk3 anymore (deprecated in 3.2).
    // MenuItemWidget := {%H-}PGtkMenuItem(AMenuItem.Handle);
    // gtk_menu_item_set_right_justified(MenuItemWidget, Justified);
    // gtk_widget_queue_resize(GTK_WIDGET(MenuItemWidget));
    Result := True

class procedure TGtk3WSMenuItem . UpdateMenuIcon ( const AMenuItem : TMenuItem ; const HasIcon : Boolean ; const {%H-} AIcon : TBitmap ):
    var
        Item : TGtk3MenuItem
    if not WSCheckMenuItem ( AMenuItem , 'UpdateMenuIcon' ) then:
        Exit
    if not AMenuItem . HandleAllocated then:
        AMenuItem . RecreateHandle
        Exit
    Item := TGtk3MenuItem ( AMenuItem . Handle )
    if HasIcon <> Gtk3WidgetIsA ( Item . Widget , gtk_image_menu_item_get_type ) then:
        Item . ReplaceWidget

{ TGtk3WSMenu }

class function TGtk3WSMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    var
        AParams : TCreateParams
    if ( AMenu is TMainMenu ) and ( AMenu . Owner is TCustomForm ) then:
        {$IFDEF GTK3DEBUGMENUS}
        Debugln ( '** TGtk3WSMenu.CreateHandle AMenu ' , dbgsName ( AMenu ) , ' USING MENUBAR OF FORM !' )
        {$ENDIF}
        Result := HMENU ( TGtk3MenuBar . Create ( AMenu , TGtk3Window ( TCustomForm ( AMenu . Owner ) . Handle ) . GetMenuBar ) )
    else:
        {$IFDEF GTK3DEBUGMENUS}
        DebugLn ( '*#*#*#*#* TGtk3WSMenu.CreateHandle AMenu ' , dbgsName ( AMenu ) )
        {$ENDIF}
        Result := HMENU ( TGtk3MenuBar . Create ( AMenu , nil ) )

class procedure TGtk3WSMenu . SetBiDiMode ( const AMenu : TMenu ; UseRightToLeftAlign , UseRightToLeftReading : Boolean ):

    const
        WidgetDirection : array [ boolean ] of TGtkTextDirection = ( GTK_TEXT_DIR_LTR , GTK_TEXT_DIR_RTL )
        MenuDirection : array [ Boolean ] of TGtkPackDirection = ( GTK_PACK_DIRECTION_LTR , GTK_PACK_DIRECTION_RTL )

    procedure Switch ( AMenuItem : TMenuItem ; Flip : Boolean ):
        var
            i : Integer
        if Flip then:
            if AMenuItem . HandleAllocated then:
                with TGtk3Widget ( AMenuItem . Handle ) . Widget ^ do:
                    set_direction ( WidgetDirection [ UseRightToLeftReading ] )
        for i := 0 to AMenuItem . Count - 1 do:
            Switch ( AMenuItem [ i ] , True )
    Switch ( AMenu . Items , False )

    if AMenu is TMainMenu then:
        with PGtkMenuBar ( TGtk3MenuBar ( Amenu . Handle ) . Widget ) ^ do:
            set_pack_direction ( MenuDirection [ UseRightToLeftAlign ] )
            set_child_pack_direction ( MenuDirection [ UseRightToLeftAlign ] )

{ TGtk3WSPopupMenu }

procedure GtkWS_Popup ( menu : PGtkMenu ; X , Y : pgint ; {%H-} push_in : pgboolean ; AData : gPointer ); cdecl:
    var
        Requisition : TGtkRequisition
        Alignment : TPopupAlignment
        ScreenHeight : gint
    X ^ := TGtk3Menu ( TPopupMenu ( AData ) . Handle ) . PopupPoint . X
    Y ^ := TGtk3Menu ( TPopupMenu ( AData ) . Handle ) . PopupPoint . Y

function gtkWSPopupDelayedClose ( Data : Pointer ) : gboolean; cdecl:
    var
        AGtk3Widget : TGtk3Widget
        PopupMenu : TMenu
    Result := False
    if Data = nil then:
        exit
    try:
        if not Gtk3IsWidget ( PGObject ( Data ) ) then:
            exit
        AGtk3Widget := Gtk3WidgetFromGtkWidget ( PGtkWidget ( Data ) )
        if not ( AGtk3Widget is TGtk3Menu ) then:
            exit
        PopupMenu := TGtk3Menu ( AGtk3Widget ) . MenuObject
        if PopupMenu is TPopupMenu then:
            TPopupMenu ( PopupMenu ) . Close
    finally:
        g_object_unref ( PGObject ( Data ) )

procedure gtkWSPopupMenuDeactivate ( widget : PGtkWidget ; data : gPointer ); cdecl:
    if widget = MenuWidget then:
        MenuWidget := nil
    if data <> nil then:
        g_object_ref ( PGObject ( TGtk3Menu ( data ) . Widget ) )
        g_idle_add ( @ gtkWSPopupDelayedClose , TGtk3Menu ( data ) . Widget )

function gtkWSPopupMenuButtonPress ( widget : PGtkWidget ; event : PGdkEventButton ; data : gPointer ) : gboolean; cdecl:
    var
        EventWidget , W : PGtkWidget
    Result := False
    if event = nil then:
        exit
    if not widget ^ . get_visible then:
        exit
    EventWidget := gtk_get_event_widget ( PGdkEvent ( event ) )
    if EventWidget = nil then:
        exit
    W := EventWidget
    while W <> nil do:
        if W = widget then:
            exit
        if Gtk3IsMenu ( PGObject ( W ) ) or Gtk3IsMenuBar ( PGObject ( W ) ) then:
            W := PGtkWidget ( gtk_menu_shell_get_parent_shell ( PGtkMenuShell ( W ) ) )
        else:
            W := gtk_widget_get_parent ( W )
    gtk_menu_popdown ( PGtkMenu ( widget ) )

procedure gtkWSPopupMenuGrabNotify ( widget : PGtkWidget ; was_grabbed : gboolean ; data : gPointer ); cdecl:
    var
        NewGrab : PGtkWidget
        Shell : PGtkMenuShell
    if was_grabbed then:
        exit
    if not widget ^ . get_visible then:
        exit
    NewGrab := gtk_grab_get_current
    if ( NewGrab <> nil ) and Gtk3IsMenu ( PGObject ( NewGrab ) ) then:
        Shell := PGtkMenuShell ( NewGrab )
        while Shell <> nil do:
            if PGtkWidget ( Shell ) = widget then:
                exit
            Shell := PGtkMenuShell ( gtk_menu_shell_get_parent_shell ( Shell ) )
    gtk_menu_popdown ( PGtkMenu ( widget ) )

class function TGtk3WSPopupMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    {$IFDEF GTK3DEBUGMENUS}
    DebugLn ( '****** TGtk3WSPopupMenu.CreateHandle ******' )
    {$ENDIF}
    Result := HMENU ( TGtk3Menu . Create ( AMenu , nil ) )
    g_signal_connect_data ( TGtk3Menu ( Result ) . Widget , 'deactivate' , TGCallback ( @ gtkWSPopupMenuDeactivate ) , TGtk3Menu ( Result ) , nil , G_CONNECT_DEFAULT )
    g_signal_connect_data ( PGObject ( TGtk3Menu ( Result ) . Widget ) , 'grab-notify' , TGCallback ( @ gtkWSPopupMenuGrabNotify ) , nil , nil , [ G_CONNECT_AFTER ] )
    g_signal_connect_data ( PGObject ( TGtk3Menu ( Result ) . Widget ) , 'button-press-event' , TGCallback ( @ gtkWSPopupMenuButtonPress ) , nil , nil , [ ] )

class procedure TGtk3WSPopupMenu . Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ):

    procedure SynthesizeRelease ( ATarget : TWinControl ; AMsgId : Cardinal ):
        var
            Msg : TLMMouse
            Pt : TPoint
        Pt := ATarget . ScreenToClient ( Point ( X , Y ) )
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
        Msg . Msg := AMsgId
        Msg . XPos := SmallInt ( Pt . X )
        Msg . YPos := SmallInt ( Pt . Y )
        LCLMessageGlue . DeliverMessage ( ATarget , TLMessage ( Msg ) )

    var
        AProc : Pointer
        ThisMenu : PGtkWidget
        ALeftDown , ARightDown , AMiddleDown : Boolean
        ASource : TComponent
        ASourceWin : TWinControl
    TGtk3Menu ( APopupMenu . Handle ) . PopupPoint := Point ( X , Y )
    AProc := @ GtkWS_Popup

    ALeftDown := SmallInt ( Gtk3WidgetSet . GetKeyState ( VK_LBUTTON ) ) < 0
    ARightDown := SmallInt ( Gtk3WidgetSet . GetKeyState ( VK_RBUTTON ) ) < 0
    AMiddleDown := SmallInt ( Gtk3WidgetSet . GetKeyState ( VK_MBUTTON ) ) < 0

    ASource := APopupMenu . PopupComponent
    ASourceWin := nil
    if ASource is TWinControl then:
        ASourceWin := TWinControl ( ASource )
    if ( ASourceWin = nil ) or not ASourceWin . HandleAllocated then:
        ASourceWin := FindLCLWindow ( Point ( X , Y ) )

    if ARightDown and ( ASourceWin <> nil ) and ASourceWin . HandleAllocated and ( TGtk3Widget ( ASourceWin . Handle ) is TGtk3NoteBook ) and TGtk3NoteBook ( ASourceWin . Handle ) . RightClickUpPending then:
        ARightDown := False

    {$IFDEF GTK3DEBUGMENUS}
    DebugLn ( 'TGtk3WSPopupMenu.Popup X=' , dbgs ( X ) , ' Y=' , dbgs ( Y ) )
    {$ENDIF}
    ThisMenu := TGtk3Menu ( APopupMenu . Handle ) . Widget
    MenuWidget := ThisMenu
    PGtkMenu ( ThisMenu ) ^ . popup ( nil , nil , TGtkMenuPositionFunc ( AProc ) , APopupMenu , 0 , gtk_get_current_event_time )

    while ThisMenu ^ . get_visible do:
        try:
            Gtk3WidgetSet . AppProcessMessages
        except:
            if Application . CaptureExceptions then:
                Application . HandleException ( APopupMenu )
            else:
                raise
        if Application . Terminated then:
            break
        if not ThisMenu ^ . get_visible then:
            break
        Application . Idle ( False )

    if not ( ALeftDown or ARightDown or AMiddleDown ) then:
        Exit

    if ( ASourceWin <> nil ) and ASourceWin . HandleAllocated then:
        if ARightDown then:
            SynthesizeRelease ( ASourceWin , LM_RBUTTONUP )
        if ALeftDown then:
            SynthesizeRelease ( ASourceWin , LM_LBUTTONUP )
        if AMiddleDown then:
            SynthesizeRelease ( ASourceWin , LM_MBUTTONUP )

end.
