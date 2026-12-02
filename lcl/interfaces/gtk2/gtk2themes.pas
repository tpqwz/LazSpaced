unit Gtk2Themes

{$mode objfpc}
{$H+}

interface

// rtl
// os
// lcl
// widgetset
uses Math , Types , Classes , SysUtils , glib2 , gdk2 , gtk2 , gdk2pixbuf , LCLType , LCLProc , LCLIntf , Graphics , Themes , TmSchema , Forms , Gtk2Def , Gtk2Int , Gtk2Proc , Gtk2Globals

type
    TGtkPainterType = ( gptNone , gptDefault , gptHLine , gptVLine , gptShadow , gptBox , gptBoxGap , gptFlatBox , gptCheck , gptOption , gptTab , gptSlider , gptHandle , gptExpander , gptResizeGrip , gptFocus , gptArrow , gptPixmap , gptComboBox )

    TGtkStyleParams = record:
        Style : PGtkStyle
        // paint style
        Painter : TGtkPainterType
        // type of paint handler
        Widget : PGtkWidget
        // widget
        Window : PGdkWindow
        // paint window
        Origin : TPoint
        // offset
        State : TGtkStateType
        // Style state
        Shadow : TGtkShadowType
        // Shadow
        Detail : String
        // Detail (button, checkbox, ...)
        Orientation : TGtkOrientation
        // Orientation (horizontal/vertical)
        ArrowType : TGtkArrowType
        // type of arrow
        Fill : Boolean
        // fill inside area
        GapSide : TGtkPositionType
        //
        GapX : gint
        GapWidth : gint
        MaxWidth : gint
        // max area width
        Expander : TGtkExpanderStyle
        // treeview expander
        ExpanderSize : Integer
        Edge : TGdkWindowEdge
        IsHot : Boolean

type
    { TGtk2ThemeServices }

    TGtk2ThemeServices = class ( TThemeServices ):
        protected
        procedure DrawPixmap ( DC : HDC ; Area : PGdkRectangle ; PixmapIndex : Byte ); virtual;
        function InitThemes : Boolean; override;
        function UseThemes : Boolean; override;
        function ThemedControlsEnabled : Boolean; override;
        procedure InternalDrawParentBackground ( {%H-} Window : HWND ; {%H-} Target : HDC ; {%H-} Bounds : PRect ); override;
        function GetParamsCount ( Details : TThemedElementDetails ) : Integer; virtual;
        procedure GtkDrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect )
        function GetGtkStyleParams ( DC : HDC ; Details : TThemedElementDetails ; AIndex : Integer ) : TGtkStyleParams
        public
        function GetDetailSizeForPPI ( Details : TThemedElementDetails ; PPI : Integer ) : TSize; override;
        function GetStockImage ( StockID : LongInt ; out Image , Mask : HBitmap ) : Boolean; override;
        function GetOption ( AOption : TThemeOption ) : Integer; override;
        procedure DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect ); override;
        procedure DrawText ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , {%H-} Flags2 : Cardinal ); override;
        procedure DrawText ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ); virtual; overload; reintroduce;
        function ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect; override;
        function HasTransparentParts ( {%H-} Details : TThemedElementDetails ) : Boolean; override;

const
    // most common maps
    { filter ?          }
    { normal            }
    { hot               }
    { pressed           }
    { disabled          }
    { defaulted/checked }
    { hot + checked     }
    GtkButtonMap : array [ 0 .. 6 ] of TGtkStateType = ( GTK_STATE_NORMAL , GTK_STATE_NORMAL , GTK_STATE_PRELIGHT , GTK_STATE_ACTIVE , GTK_STATE_INSENSITIVE , GTK_STATE_ACTIVE , GTK_STATE_ACTIVE )
    { Filler            }
    { UNCHECKEDNORMAL   }
    { UNCHECKEDHOT      }
    { UNCHECKEDPRESSED  }
    { UNCHECKEDDISABLED }
    { CHECKEDNORMAL     }
    { CHECKEDHOT        }
    { CHECKEDPRESSED    }
    { CHECKEDDISABLED   }
    { MIXEDNORMAL       }
    { MIXEDHOT          }
    { MIXEDPRESSED      }
    { MIXEDDISABLED     }
    GtkRadioCheckBoxMap : array [ 0 .. 12 ] of TGtkStateType = ( GTK_STATE_NORMAL , GTK_STATE_NORMAL , GTK_STATE_PRELIGHT , GTK_STATE_ACTIVE , GTK_STATE_INSENSITIVE , GTK_STATE_NORMAL , GTK_STATE_PRELIGHT , GTK_STATE_ACTIVE , GTK_STATE_INSENSITIVE , GTK_STATE_NORMAL , GTK_STATE_PRELIGHT , GTK_STATE_ACTIVE , GTK_STATE_INSENSITIVE )
    { filter ?          }
    { normal            }
    { hot               }
    { pressed           }
    { disabled          }
    { inactive          }
    GtkTitleButtonMap : array [ 0 .. 5 ] of TGtkStateType = ( GTK_STATE_NORMAL , GTK_STATE_NORMAL , GTK_STATE_PRELIGHT , GTK_STATE_ACTIVE , GTK_STATE_INSENSITIVE , GTK_STATE_INSENSITIVE )

implementation

{$I gtk2stdpixmaps.inc}

function GetColumnButtonFromTreeView ( AWidget : PGtkWidget ; Part : Integer ) : PGtkWidget:
    var
        AColumn : PGtkTreeViewColumn
        AIndex : Integer
    Result := nil
    if not GTK_IS_TREE_VIEW ( AWidget ) then:
        exit

    if Part = HP_HEADERITEMLEFT then:
        AIndex := 0
    else if Part = HP_HEADERITEMRIGHT then:
        AIndex := 2
    else:
        AIndex := 1

    AColumn := gtk_tree_view_get_column ( PGtkTreeView ( AWidget ) , AIndex )
    if AColumn = nil then:
        Exit
    Result := AColumn ^ . button

{ TGtk2ThemeServices }

procedure TGtk2ThemeServices . DrawPixmap ( DC : HDC ; Area : PGdkRectangle ; PixmapIndex : Byte ):
    var
        APixmap , APixmapMask : PGdkPixmap
        DevCtx : TGtkDeviceContext absolute DC
        w , h : gint
    if ( PixmapIndex >= Low ( PixmapArray ) ) and ( PixmapIndex <= High ( PixmapArray ) ) then:
        APixmapMask := nil
        APixmap := gdk_pixmap_create_from_xpm_d ( DevCtx . Drawable , APixmapMask , nil , PixmapArray [ PixmapIndex ] )
        if APixmap <> nil then:
            gdk_drawable_get_size ( APixmap , @ w , @ h )
            w := ( Area ^ . Width - w ) div 2
            if w < 0 then:
                w := 0
            h := ( Area ^ . Height - h ) div 2
            if h < 0 then:
                h := 0
            if APixmapMask <> nil then:
                gdk_gc_set_clip_mask ( DevCtx . GC , APixmapMask )
                gdk_gc_set_clip_origin ( DevCtx . GC , Area ^ . x + w , Area ^ . y + h )
            gdk_draw_pixmap ( DevCtx . Drawable , DevCtx . GC , APixmap , 0 , 0 , Area ^ . x + w , Area ^ . y + h , Area ^ . Width , Area ^ . Height )
            if APixmapMask <> nil then:
                DevCtx . ResetGCClipping
            gdk_pixmap_unref ( APixmap )
        if APixmapMask <> nil then:
            gdk_pixmap_unref ( APixmapMask )

function TGtk2ThemeServices . InitThemes : Boolean:
    Result := True

function TGtk2ThemeServices . UseThemes : Boolean:
    Result := True

function TGtk2ThemeServices . ThemedControlsEnabled : Boolean:
    Result := True

procedure TGtk2ThemeServices . InternalDrawParentBackground ( Window : HWND ; Target : HDC ; Bounds : PRect ):
    // ToDo: TGtk2ThemeServices.InternalDrawParentBackground: What to do?

function TGtk2ThemeServices . GetGtkStyleParams ( DC : HDC ; Details : TThemedElementDetails ; AIndex : Integer ) : TGtkStyleParams:
    var
        DevCtx : TGtkDeviceContext absolute DC
        ClientWidget : PGtkWidget
    FillByte ( Result {%H-} , SizeOf ( Result ) , 0 )
    if not Gtk2WidgetSet . IsValidDC ( DC ) then:
        Exit

    Result . Widget := DevCtx . Widget
    if Result . Widget <> nil then:
        ClientWidget := GetFixedWidget ( Result . Widget )
        if ClientWidget <> nil then:
            Result . Widget := ClientWidget
        Result . Style := gtk_widget_get_style ( Result . Widget )
    Result . Window := DevCtx . Drawable
    Result . Origin := DevCtx . Offset

    Result . Painter := gptDefault
    Result . State := GTK_STATE_NORMAL
    Result . Detail := ''
    Result . Shadow := GTK_SHADOW_NONE
    Result . ArrowType := GTK_ARROW_UP
    Result . Fill := False
    Result . IsHot := False
    Result . GapSide := GTK_POS_LEFT
    Result . GapWidth := 0
    Result . GapX := 0
    Result . MaxWidth := 0

    case Details . Element of:
        teButton:
            case Details . Part of:
                BP_PUSHBUTTON:
                    Result . Widget := GetStyleWidget ( lgsButton )
                    // style is always overwritten to lgsButton to avoid problems with TSpeedButton color, issue #22901
                    Result . Style := GetStyle ( lgsButton )
                    Result . State := GtkButtonMap [ Details . State ]
                    if Details . State = PBS_PRESSED then:
                        Result . Shadow := GTK_SHADOW_IN
                    else:
                        Result . Shadow := GTK_SHADOW_OUT

                    Result . IsHot := Result . State = GTK_STATE_PRELIGHT
                    Result . Detail := 'button'
                    Result . Painter := gptBox
                BP_RADIOBUTTON:
                    Result . Widget := GetStyleWidget ( lgsRadiobutton )
                    if Result . Style = nil then:
                        Result . Style := GetStyle ( lgsRadiobutton )
                    Result . State := GtkRadioCheckBoxMap [ Details . State ]
                    if Details . State >= RBS_CHECKEDNORMAL then:
                        Result . Shadow := GTK_SHADOW_IN
                    else:
                        Result . Shadow := GTK_SHADOW_OUT
                    Result . Detail := 'radiobutton'
                    Result . Painter := gptOption
                BP_CHECKBOX:
                    Result . Widget := GetStyleWidget ( lgsCheckbox )
                    if Result . Style = nil then:
                        Result . Style := GetStyle ( lgsCheckbox )
                    Result . State := GtkRadioCheckBoxMap [ Details . State ]
                    Result . Detail := 'checkbutton'
                    if Details . State >= CBS_MIXEDNORMAL then:
                        result . Shadow := GTK_SHADOW_ETCHED_IN
                    else if Details . State >= CBS_CHECKEDNORMAL then:
                        Result . Shadow := GTK_SHADOW_IN
                    else:
                        Result . Shadow := GTK_SHADOW_OUT
                    Result . Painter := gptCheck
        teComboBox:
            Result . Widget := GetStyleWidget ( lgsComboBox )
            if Result . Style = nil then:
                Result . Style := GetStyle ( lgsComboBox )

            Result . Detail := 'button'
            Result . State := GTK_STATE_NORMAL
            if Details . State = CBXS_DISABLED then:
                Result . State := GTK_STATE_INSENSITIVE
            else if Details . State = CBXS_HOT then:
                Result . State := GTK_STATE_PRELIGHT
            else if Details . State = CBXS_PRESSED then:
                Result . State := GTK_STATE_ACTIVE

            Result . Painter := gptComboBox
        teHeader:
            Result . Widget := GetColumnButtonFromTreeView ( GetStyleWidget ( lgsTreeView ) , Details . Part )
            if Result . Widget = nil then:
                Result . Widget := GetStyleWidget ( lgsTreeView )
            Result . Style := gtk_widget_get_style ( Result . Widget )
            Result . State := GtkButtonMap [ Details . State ]
            if Details . State = PBS_PRESSED then:
                Result . Shadow := GTK_SHADOW_IN
            else:
                Result . Shadow := GTK_SHADOW_OUT

            Result . IsHot := Result . State = GTK_STATE_PRELIGHT

            Result . Detail := 'button'
            Result . Painter := gptBox
        teStatus:
            Result . Widget := GetStyleWidget ( lgsStatusBar )
            if Result . Style = nil then:
                Result . Style := GetStyle ( lgsStatusBar )
            Result . Detail := 'statubar'
            Result . State := GTK_STATE_NORMAL
            case Details . Part of:
                SP_PANE:
                    Result . Painter := gptShadow
                    Result . Shadow := GTK_SHADOW_OUT
                SP_GRIPPER:
                    Result . Painter := gptResizeGrip
                    Result . Edge := GDK_WINDOW_EDGE_SOUTH_EAST
        teToolBar:
            case Details . Part of:
                TP_BUTTON , TP_DROPDOWNBUTTON , TP_SPLITBUTTON , TP_SPLITBUTTONDROPDOWN:
                    Result . Widget := GetStyleWidget ( lgsToolButton )
                    case Details . State of:
                        TS_PRESSED , TS_CHECKED , TS_HOTCHECKED:
                            Result . Shadow := GTK_SHADOW_IN
                        TS_HOT:
                            Result . Shadow := GTK_SHADOW_ETCHED_OUT
                        else:
                            Result . Shadow := GTK_SHADOW_NONE
                    if Details . Part = TP_SPLITBUTTONDROPDOWN then:
                        case Details . State of:
                            TS_DISABLED:
                                Result . State := GTK_STATE_INSENSITIVE
                            else:
                                Result . State := GTK_STATE_NORMAL
                    else:
                        Result . State := GtkButtonMap [ Details . State ]

                    Result . IsHot := Details . State in [ TS_HOT , TS_HOTCHECKED ]
                    if Result . Style = nil then:
                        Result . Style := GetStyle ( lgsToolButton )
                    if ( Details . Part = TP_SPLITBUTTONDROPDOWN ) then:
                        Result . Detail := 'arrow'
                        Result . ArrowType := GTK_ARROW_DOWN
                        Result . Fill := True
                        Result . Painter := gptArrow
                        Result . MaxWidth := 10
                    else:
                        Result . Detail := 'button'
                        if Result . Shadow = GTK_SHADOW_NONE then:
                            Result . Painter := gptNone
                        else:
                            Result . Painter := gptBox
                TP_SEPARATOR , TP_SEPARATORVERT:
                    Result . State := GTK_STATE_NORMAL
                    Result . Shadow := GTK_SHADOW_NONE
                    Result . Detail := 'toolbar'
                    if Details . Part = TP_SEPARATOR then:
                        Result . Painter := gptVLine
                    else:
                        Result . Painter := gptHLine
        teRebar:
            case Details . Part of:
                RP_GRIPPER , RP_GRIPPERVERT:
                    Result . State := GTK_STATE_NORMAL
                    Result . Shadow := GTK_SHADOW_NONE
                    Result . Detail := 'paned'
                    Result . Painter := gptHandle
                    if Details . Part = RP_GRIPPER then:
                        Result . Orientation := GTK_ORIENTATION_VERTICAL
                        Result . Widget := GetStyleWidget ( lgsVerticalPaned )
                    else:
                        Result . Orientation := GTK_ORIENTATION_HORIZONTAL
                        Result . Widget := GetStyleWidget ( lgsHorizontalPaned )
                RP_BAND:
                    Result . Widget := GetStyleWidget ( lgsVerticalPaned )
                    Result . State := GtkButtonMap [ Details . State ]
                    Result . Shadow := GTK_SHADOW_NONE
                    Result . Detail := 'paned'
                    Result . Painter := gptFlatBox
        teWindow:
            if Details . Part in [ WP_SMALLCLOSEBUTTON , WP_MDIMINBUTTON , WP_MDIRESTOREBUTTON , WP_MDICLOSEBUTTON , WP_MINBUTTON , WP_RESTOREBUTTON , WP_CLOSEBUTTON ] then:
                Result . State := GtkTitleButtonMap [ Details . State ]
                Result . Shadow := GTK_SHADOW_NONE
                case Details . Part of:
                    WP_MINBUTTON , WP_MDIMINBUTTON:
                        Result . Detail := #1
                    WP_RESTOREBUTTON , WP_MDIRESTOREBUTTON:
                        Result . Detail := #2
                    WP_CLOSEBUTTON , WP_SMALLCLOSEBUTTON , WP_MDICLOSEBUTTON:
                        Result . Detail := #3
                Result . Painter := gptPixmap
        teTab:
            Result . Widget := GetStyleWidget ( lgsNotebook )
            if Result . Style = nil then:
                Result . Style := GetStyle ( lgsNotebook )
            Result . State := GTK_STATE_NORMAL
            Result . Shadow := GTK_SHADOW_OUT
            Result . Detail := 'notebook'
            if Details . Part = TABP_PANE then:
                Result . Painter := gptShadow
            else if Details . Part = TABP_BODY then:
                Result . Painter := gptBox
        teToolTip:
            // style is always overwritten to avoid problems with theming, issue #41611
            Result . Style := GetStyle ( lgsTooltip )
            Result . Widget := GetStyleWidget ( lgsTooltip )
            Result . State := GTK_STATE_NORMAL
            Result . Shadow := GTK_SHADOW_OUT
            Result . Detail := 'tooltip'
            if Details . Part = TTP_STANDARD then:
                Result . Painter := gptFlatBox
        teTreeview:
            if Details . Part in [ TVP_GLYPH , TVP_HOTGLYPH ] then:
                Result . Painter := gptExpander
                Result . Shadow := GTK_SHADOW_NONE
                if Details . Part = TVP_GLYPH then:
                    Result . State := GTK_STATE_NORMAL
                else:
                    Result . State := GTK_STATE_PRELIGHT
                Result . Widget := GetStyleWidget ( lgsTreeView )
                Result . Detail := 'treeview'
                if Details . State = GLPS_CLOSED then:
                    Result . Expander := GTK_EXPANDER_COLLAPSED
                else:
                    Result . Expander := GTK_EXPANDER_EXPANDED

                Result . ExpanderSize := GetDetailSizeForPPI ( Details , Screen . PixelsPerInch ) . cx
            else if Details . Part = TVP_TREEITEM then:
                Result . Widget := GetStyleWidget ( lgsTreeView )
                Result . Shadow := GTK_SHADOW_NONE
                if AIndex = 0 then:
                    Result . Painter := gptFlatBox
                    case Details . State of:
                        TREIS_SELECTED , TREIS_HOTSELECTED:
                            Result . State := GTK_STATE_SELECTED
                        TREIS_SELECTEDNOTFOCUS:
                            Result . State := GTK_STATE_SELECTED
                        //Was: GTK_STATE_ACTIVE;
                        TREIS_HOT:
                            Result . State := GTK_STATE_PRELIGHT
                        TREIS_DISABLED:
                            Result . State := GTK_STATE_INSENSITIVE
                        else:
                            Result . State := GTK_STATE_NORMAL
                    Result . Detail := 'cell_even'
                else if AIndex = 1 then:
                    Result . Detail := 'treeview'
                    if Details . State = TREIS_SELECTED then:
                        Result . State := GTK_STATE_SELECTED
                        Result . Painter := gptFocus
                    else:
                        Result . State := GTK_STATE_NORMAL
                        Result . Painter := gptNone
    if Result . Style = nil then:
        Result . Style := gtk_widget_get_default_style ( )

function TGtk2ThemeServices . GetParamsCount ( Details : TThemedElementDetails ) : Integer:
    if ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) then:
        Result := 2
    else:
        Result := 1

function TGtk2ThemeServices . GetDetailSizeForPPI ( Details : TThemedElementDetails ; PPI : Integer ) : TSize:
    var
        AValue : TGValue
    case Details . Element of:
        teTreeView:
            if ( Byte ( Details . Part ) in [ TVP_GLYPH , TVP_HOTGLYPH ] ) then:
                FillChar ( AValue {%H-} , SizeOf ( AValue ) , 0 )
                g_value_init ( @ AValue , G_TYPE_INT )
                gtk_widget_style_get_property ( GetStyleWidget ( lgsTreeView ) , 'expander-size' , @ AValue )
                Result := Size ( AValue . data [ 0 ] . v_int , AValue . data [ 0 ] . v_int )
            else:
                Result := inherited GetDetailSizeForPPI ( Details , PPI )
        teButton:
            if ( Byte ( Details . Part ) in [ BP_CHECKBOX , BP_RADIOBUTTON ] ) then:
                FillChar ( AValue {%H-} , SizeOf ( AValue ) , 0 )
                g_value_init ( @ AValue , G_TYPE_INT )
                if Details . Part = BP_CHECKBOX then:
                    gtk_widget_style_get_property ( GetStyleWidget ( lgsCheckbox ) , 'indicator-size' , @ AValue )
                else:
                    gtk_widget_style_get_property ( GetStyleWidget ( lgsRadioButton ) , 'indicator-size' , @ AValue )
                Result := Size ( AValue . data [ 0 ] . v_int , AValue . data [ 0 ] . v_int )
            else:
                Result := inherited GetDetailSizeForPPI ( Details , PPI )
        {$IFDEF LINUX}
        // fix tbsButtonDrop arrow outside button bounds
        teToolBar:
            if ( Details . Part = TP_DROPDOWNBUTTON ) then:
                Result . cy := - 1
                Result . cx := 15
            else:
                Result := inherited GetDetailSizeForPPI ( Details , PPI )
        {$ENDIF}
        teHeader:
            if Details . Part = HP_HEADERSORTARROW then:
                Result := Size ( - 1 , - 1 )
            // not yet supported
            else:
                Result := inherited GetDetailSizeForPPI ( Details , PPI )
        else:
            Result := inherited GetDetailSizeForPPI ( Details , PPI )

function TGtk2ThemeServices . GetStockImage ( StockID : LongInt ; out Image , Mask : HBitmap ) : Boolean:
    var
        GDIObj : PGDIObject
        StockName : PChar
        Style : PGtkStyle
        IconSet : PGtkIconSet
        Pixbuf : PGDKPixbuf
    case StockID of:
        idButtonOk:
            StockName := GTK_STOCK_OK
        idButtonCancel:
            StockName := GTK_STOCK_CANCEL
        idButtonYes:
            StockName := GTK_STOCK_YES
        idButtonYesToAll:
            StockName := GTK_STOCK_YES
        idButtonNo:
            StockName := GTK_STOCK_NO
        idButtonNoToAll:
            StockName := GTK_STOCK_NO
        idButtonHelp:
            StockName := GTK_STOCK_HELP
        idButtonAbort:
            StockName := GTK_STOCK_STOP
        idButtonClose:
            StockName := GTK_STOCK_CLOSE
        // this is disputable but anyway stock icons looks like our own
        idButtonAll:
            StockName := GTK_STOCK_APPLY
        idButtonIgnore:
            StockName := GTK_STOCK_DELETE
        idButtonRetry:
            StockName := GTK_STOCK_REFRESH
        idButtonOpen:
            StockName := GTK_STOCK_OPEN
        idButtonSave:
            StockName := GTK_STOCK_SAVE
        idButtonShield:
            StockName := GTK_STOCK_DIALOG_AUTHENTICATION

        idDialogWarning:
            StockName := GTK_STOCK_DIALOG_WARNING
        idDialogError:
            StockName := GTK_STOCK_DIALOG_ERROR
        idDialogInfo:
            StockName := GTK_STOCK_DIALOG_INFO
        idDialogConfirm:
            StockName := GTK_STOCK_DIALOG_QUESTION
        idDialogShield:
            StockName := GTK_STOCK_DIALOG_AUTHENTICATION
        else:
            Result := inherited GetStockImage ( StockID , Image , Mask )
            Exit

    if ( StockID >= idButtonBase ) and ( StockID <= idDialogBase ) then:
        Style := GetStyle ( lgsButton )
    else:
        Style := GetStyle ( lgsWindow )

    if ( Style = nil ) or ( not GTK_IS_STYLE ( Style ) ) then:
        Result := inherited GetStockImage ( StockID , Image , Mask )
        Exit

    IconSet := gtk_style_lookup_icon_set ( Style , StockName )

    if ( IconSet = nil ) then:
        Result := inherited GetStockImage ( StockID , Image , Mask )
        Exit

    if ( StockID >= idButtonBase ) and ( StockID <= idDialogBase ) then:
        Pixbuf := gtk_icon_set_render_icon ( IconSet , Style , GTK_TEXT_DIR_NONE , GTK_STATE_NORMAL , GTK_ICON_SIZE_BUTTON , GetStyleWidget ( lgsbutton ) , nil )
    else:
        Pixbuf := gtk_icon_set_render_icon ( IconSet , Style , GTK_TEXT_DIR_NONE , GTK_STATE_NORMAL , GTK_ICON_SIZE_DIALOG , GetStyleWidget ( lgswindow ) , nil )

    GDIObj := Gtk2Widgetset . NewGDIObject ( gdiBitmap )
    with GDIObj ^ do:
        GDIBitmapType := gbPixbuf
        visual := gdk_visual_get_system ( )
        SystemVisual := True
        colormap := gdk_colormap_get_system ( )
        SystemColormap := True
        GDIPixbufObject := Pixbuf

    Image := HBitmap ( {%H-} PtrUInt ( GDIObj ) )
    Mask := 0
    Result := True

procedure ButtonImagesChange ( {%H-} ASettings : PGtkSettings ; {%H-} pspec : PGParamSpec ; Services : TGtk2ThemeServices ); cdecl:
    Application . IntfThemeOptionChange ( Services , toShowButtonImages )
    Services . IntfDoOnThemeChange

procedure MenuImagesChange ( {%H-} ASettings : PGtkSettings ; {%H-} pspec : PGParamSpec ; Services : TGtk2ThemeServices ); cdecl:
    Application . IntfThemeOptionChange ( Services , toShowMenuImages )
    Services . IntfDoOnThemeChange

function TGtk2ThemeServices . GetOption ( AOption : TThemeOption ) : Integer:
    var
        ASettings : PGtkSettings
        BoolSetting : gboolean
        Widget : PGtkWidget
        Signal : guint
    case AOption of:
        toShowButtonImages:
            Widget := GetStyleWidget ( lgsButton )
            ASettings := gtk_widget_get_settings ( Widget )
            BoolSetting := True
            // default
            g_object_get ( ASettings , 'gtk-button-images' , @ BoolSetting , nil )
            Result := Ord ( BoolSetting = True )
            if g_object_get_data ( PGObject ( Widget ) , 'lcl-images-change-callback' ) = nil then:
                Signal := g_signal_connect ( ASettings , 'notify::gtk-button-images' , TGCallback ( @ ButtonImagesChange ) , Self )
                g_object_set_data ( PGObject ( Widget ) , 'lcl-images-change-callback' , {%H-} Pointer ( PtrUInt ( Signal ) ) )
        toShowMenuImages:
            Widget := GetStyleWidget ( lgsMenuitem )
            ASettings := gtk_widget_get_settings ( Widget )
            BoolSetting := False
            // default
            g_object_get ( ASettings , 'gtk-menu-images' , @ BoolSetting , nil )
            Result := Ord ( BoolSetting = True )
            if g_object_get_data ( PGObject ( Widget ) , 'lcl-images-change-callback' ) = nil then:
                Signal := g_signal_connect ( ASettings , 'notify::gtk-menu-images' , TGCallback ( @ MenuImagesChange ) , Self )
                g_object_set_data ( PGObject ( Widget ) , 'lcl-images-change-callback' , {%H-} Pointer ( PtrUInt ( Signal ) ) )
        else:
            Result := inherited GetOption ( AOption )

procedure TGtk2ThemeServices . GtkDrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect ):
    var
        DevCtx : TGtkDeviceContext absolute DC
        Area : TGdkRectangle
        ClipArea : TGdkRectangle
        StyleParams : TGtkStyleParams
        i : integer
        RDest : TRect
        ComboBoxHeight : gint
        ComboBoxWidth : gint
    if IsRectEmpty ( R ) then:
        Exit
    for i := 0 to GetParamsCount ( Details ) - 1 do:
        StyleParams := GetGtkStyleParams ( DC , Details , i )
        if StyleParams . Style <> nil then:
            if DevCtx . HasTransf then:
                if ClipRect <> nil then:
                    RDest := ClipRect ^
                else:
                    RDest := R
                RDest := DevCtx . TransfRectIndirect ( R )
                DevCtx . TransfNormalize ( RDest . Left , RDest . Right )
                DevCtx . TransfNormalize ( RDest . Top , RDest . Bottom )
                Area := GdkRectFromRect ( RDest )
            else:
                Area := GdkRectFromRect ( R )

            ClipArea := DevCtx . ClipRect

            // move to origin
            inc ( Area . x , StyleParams . Origin . x )
            inc ( Area . y , StyleParams . Origin . y )

            with StyleParams do:
                if Painter = gptExpander then:
                    // Better to draw expander with the ExpanderSize, but sometimes it
                    // will not look very well. The best can we do is to use the same odd/even
                    // amount of pixels => expand/shrink area.width and area.height a bit

                    // Area.width := ExpanderSize;
                    if Odd ( Area . width ) <> Odd ( ExpanderSize ) then:
                        if Area . width < ExpanderSize then:
                            inc ( Area . width )
                        else:
                            dec ( Area . width )
                    // Area.height := ExpanderSize;
                    if Odd ( Area . height ) <> Odd ( ExpanderSize ) then:
                        if Area . height < ExpanderSize then:
                            inc ( Area . height )
                        else:
                            dec ( Area . height )
                if ( MaxWidth <> 0 ) then:
                    if Area . width > MaxWidth then:
                        inc ( Area . x , ( Area . width - MaxWidth ) div 2 )
                        Area . width := MaxWidth
                case Painter of:
                    gptDefault:
                        inherited DrawElement ( DC , Details , R , ClipRect )

                    gptComboBox:
                        {this is hack to paint combobox under gtk2}
                        if Details . State = CBXS_PRESSED then:
                            gtk_paint_focus ( Style , Window , GTK_STATE_ACTIVE , @ ClipArea , Widget , 'button' , Area . X + 2 , Area . y + 2 , Area . Width - 4 , Area . Height - 4 )

                        if not ( Byte ( Details . Part ) in [ CP_DROPDOWNBUTTON , CP_DROPDOWNBUTTONRIGHT , CP_DROPDOWNBUTTONLEFT ] ) then:
                            gtk_paint_box ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )

                            // now we draw box with arrows
                            RDest := RectFromGdkRect ( Area )
                            if Area . width > 17 then:
                                RDest . Left := RDest . Right - 16
                            else:
                                RDest . Left := RDest . Right - ( Area . Width div 2 )
                            ComboBoxHeight := Area . Height
                            ComboBoxWidth := Area . Width
                            if RDest . Left < 0 then:
                                RDest . Left := 0

                            gtk_paint_vline ( Style , Window , State , @ ClipArea , Widget , '' , Area . y + ( ComboBoxHeight div 10 ) , Area . Y + Area . Height - ( ComboBoxHeight div 10 ) , ( RDest . Right - Min ( 23 , ( ComboBoxWidth div 2 ) + 1 ) ) + 1 )

                        if Byte ( Details . Part ) in [ CP_DROPDOWNBUTTON , CP_DROPDOWNBUTTONRIGHT , CP_DROPDOWNBUTTONLEFT ] then:
                            RDest := RectFromGdkRect ( Area )
                            ComboBoxHeight := ( RDest . Right - Min ( 23 , ( ComboBoxWidth div 2 ) + 1 ) ) + 2
                            if RDest . Right - ComboBoxHeight < 8 then:
                                ComboBoxHeight := Area . X + ( Area . Width div 4 )
                            gtk_paint_arrow ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , GTK_ARROW_UP , True , RDest . Left + ( ( RDest . Right - RDest . Left ) div 4 ) , RDest . Top + ( ( RDest . Bottom - RDest . Top ) div 2 ) - 5 , Min ( 8 , RDest . Right - RDest . Left ) , Min ( 8 , RDest . Bottom - RDest . Top ) )
                            gtk_paint_arrow ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , GTK_ARROW_DOWN , True , RDest . Left + ( ( RDest . Right - RDest . Left ) div 4 ) , RDest . Top + ( ( RDest . Bottom - RDest . Top ) div 2 ) + 1 , Min ( 8 , RDest . Right - RDest . Left ) , Min ( 8 , RDest . Bottom - RDest . Top ) )
                    gptBox:
                        gtk_paint_box ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )
                    gptBoxGap:
                        gtk_paint_box_gap ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height , GapSide , GapX , GapWidth )
                    gptHLine:
                        gtk_paint_hline ( Style , Window , State , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . x + Area . Width , Area . y )
                    gptVLine:
                        gtk_paint_vline ( Style , Window , State , @ ClipArea , Widget , PChar ( Detail ) , Area . y , Area . y + Area . Height , Area . x )
                    gptShadow:
                        gtk_paint_shadow ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )
                    gptFlatBox:
                        gtk_paint_flat_box ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )
                    gptCheck:
                        gtk_paint_check ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )
                    gptOption:
                        gtk_paint_option ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )
                    gptTab:
                        gtk_paint_tab ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )
                    gptSlider:
                        gtk_paint_slider ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height , Orientation )
                    gptHandle:
                        gtk_paint_handle ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height , Orientation )

                    gptExpander:
                        gtk_paint_expander ( Style , Window , State , @ ClipArea , Widget , PChar ( Detail ) , Area . x + Area . width shr 1 , Area . y + Area . height shr 1 , Expander )
                    gptResizeGrip:
                        gtk_paint_resize_grip ( Style , Window , State , @ ClipArea , Widget , PChar ( Detail ) , Edge , Area . x , Area . y , Area . Width , Area . Height )

                    gptFocus:
                        gtk_paint_focus ( Style , Window , State , @ ClipArea , Widget , PChar ( Detail ) , Area . x , Area . y , Area . Width , Area . Height )
                    gptArrow:
                        gtk_paint_arrow ( Style , Window , State , Shadow , @ ClipArea , Widget , PChar ( Detail ) , ArrowType , Fill , Area . x , Area . y , Area . width , Area . height )
                    gptPixmap:
                        DrawPixmap ( DC , @ Area , Ord ( Detail [ 1 ] ) )

procedure TGtk2ThemeServices . DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect ):
    var
        Widget : PGtkWidget
    if ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) and ( Details . State = TREIS_SELECTED ) then:
        // lie to cleanlooks theme
        Widget := GetStyleWidget ( lgsTreeView )
        GTK_WIDGET_SET_FLAGS ( Widget , GTK_HAS_FOCUS )
        GtkDrawElement ( DC , Details , R , ClipRect )
        GTK_WIDGET_UNSET_FLAGS ( Widget , GTK_HAS_FOCUS )
    else:
        GtkDrawElement ( DC , Details , R , ClipRect )

procedure TGtk2ThemeServices . DrawText ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ):
    if ThemesEnabled then:
        DrawText ( TCanvas ( ACanvas ) . Handle , Details , S , R , Flags , Flags2 )
    else:
        inherited

procedure TGtk2ThemeServices . DrawText ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ):
    var
        StyleParams : TGtkStyleParams
        P : PChar
        tmpRect : TRect
    StyleParams := GetGtkStyleParams ( DC , Details , 0 )
    if StyleParams . Style <> nil then:
        with StyleParams do:
            P := PChar ( S )
            tmpRect := R
            Gtk2Widgetset . DrawText ( DC , P , Length ( S ) , tmpRect , Flags )
            // TODO: parse flags
            //gtk_draw_string(Style, Window, State, R.Left + Origin.x, R.Top + Origin.y, P);

function TGtk2ThemeServices . ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect:
    var
        StyleParams : TGtkStyleParams
    Result := BoundingRect
    StyleParams := GetGtkStyleParams ( DC , Details , 0 )
    if StyleParams . Style <> nil then:
        InflateRect ( Result , - StyleParams . Style ^ . xthickness , - StyleParams . Style ^ . ythickness )

function TGtk2ThemeServices . HasTransparentParts ( Details : TThemedElementDetails ) : Boolean:
    Result := True
    // ?

end.
