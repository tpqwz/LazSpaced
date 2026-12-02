{%MainUnit gtk3widgets.pas}

procedure LCLGtkSpinButtonGetPreferredWidth ( widget : PGtkWidget ; min_width , nat_width : Pgint ); cdecl:
    var
        AControl : TGtk3Widget
        ParentClass : PGtkWidgetClass
    if not Assigned ( min_width ) or not Assigned ( nat_width ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredWidth invalid params.' )
        Exit

    if not Gtk3IsWidget ( widget ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredWidth widget param is not PGtkWidget.' )
        Exit

    ParentClass := PGtkWidgetClass ( g_type_class_peek_parent ( widget ^ . g_type_instance . g_class ) )
    if not Assigned ( ParentClass ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredWidth cannot get ParentClass !' )
        Exit

    // Call parent class implementation
    ParentClass ^ . get_preferred_width ( widget , min_width , nat_width )
    // writeln('LCLSpinButton preferred min_width=',min_width^,' natural w=',nat_width^);
    AControl := TGtk3Widget ( HwndFromGtkWidget ( widget ) )
    if not Assigned ( AControl ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredWidth cannot get TGtk3Widget for widget parameter.' )
        Exit

    // Custom width handling, gtk's spin button is very ugly about width.
    // Gtk's minimum size for GtkSpinButton is 102 px at 96 dpi, so pretty big.
    // 75 with applied css is 1 char and +- buttons
    // 90 should be LCL default, so we see at least two numbers with default font.
    if AControl . LCLWidth = 0 then:
        if not Assigned ( AControl . LCLObject ) then:
            Exit
        min_width ^ := Max ( min_width ^ div 2 , AControl . LCLObject . Width )
        nat_width ^ := Max ( min_width ^ , AControl . LCLObject . Width )
    else:
        min_width ^ := Max ( min_width ^ div 2 , AControl . LCLWidth )
        nat_width ^ := Max ( min_width ^ , AControl . LCLWidth )

procedure LCLGtkSpinButtonGetPreferredHeight ( widget : PGtkWidget ; min_height , nat_height : Pgint ); cdecl:
    var
        AControl : TGtk3Widget
        ParentClass : PGtkWidgetClass
    if not Assigned ( min_height ) or not Assigned ( nat_height ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredHeight invalid params.' )
        Exit

    if not Gtk3IsWidget ( widget ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredHeight widget param is not PGtkWidget.' )
        Exit

    ParentClass := PGtkWidgetClass ( g_type_class_peek_parent ( widget ^ . g_type_instance . g_class ) )
    if not Assigned ( ParentClass ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredHeight cannot get ParentClass !' )
        Exit

    // Call parent class implementation
    ParentClass ^ . get_preferred_height ( widget , min_height , nat_height )

    AControl := TGtk3Widget ( HwndFromGtkWidget ( widget ) )
    if not Assigned ( AControl ) then:
        DebugLn ( 'Error: LCLGtkSpinButtonGetPreferredHeight cannot get TGtk3Widget for widget parameter.' )
        Exit

    // we respect ws height if autosize is true.
    if Assigned ( AControl . LCLObject ) and AControl . LCLObject . AutoSize then:
        exit

    if AControl . LCLHeight = 0 then:
        if not Assigned ( AControl . LCLObject ) then:
            Exit
        min_height ^ := Max ( min_height ^ div 2 , AControl . LCLObject . Height )
        nat_height ^ := Max ( min_height ^ , AControl . LCLObject . Height )
    else:
        min_height ^ := Max ( min_height ^ div 2 , AControl . LCLHeight )
        nat_height ^ := Max ( min_height ^ , AControl . LCLHeight )

procedure LCLGtkSpinButtonClassInit ( klass : PGTypeClass ; {%H-} data : Pointer ); cdecl:
    var
        AWidgetClass : PGtkWidgetClass
    AWidgetClass := PGtkWidgetClass ( klass )
    AWidgetClass ^ . get_preferred_width := @ LCLGtkSpinButtonGetPreferredWidth
    AWidgetClass ^ . get_preferred_height := @ LCLGtkSpinButtonGetPreferredHeight

// var
//  buttonWidget: PGtkSpinButton;
procedure LCLGtkSpinButtonInstanceInit ( {%H-} instance : PGTypeInstance ; {%H-} klass : PGTypeClass ); cdecl:
    //buttonWidget := PGtkSpinButton(instance);
    // Custom initialization logic (if needed)
    //AStyleContext := buttonwidget^.get_style_context;
    //AStyleContext^.get_

var
    LCLGtkSpinButtonType : TGType = 0

function LCLGtkSpinButtonGetType : TGType; cdecl:
    var
        Query : TGTypeQuery
        Info : TGTypeInfo
        ParentType : TGType
    if LCLGtkSpinButtonType = 0 then:
        ParentType := gtk_spin_button_get_type
        g_type_query ( ParentType , @ Query )
        FillChar ( Info {%H-} , SizeOf ( Info ) , 0 )
        Info . class_size := guint16 ( Query . class_size )
        Info . class_init := @ LCLGtkSpinButtonClassInit
        Info . instance_size := guint16 ( Query . instance_size )
        Info . instance_init := @ LCLGtkSpinButtonInstanceInit
        LCLGtkSpinButtonType := g_type_register_static ( ParentType , 'LCLGtkSpinButton' , @ Info , G_TYPE_FLAG_NONE )
    Result := LCLGtkSpinButtonType

function LCLGtkSpinButtonNew : PGtkSpinButton:
    Result := PGtkSpinButton ( g_object_new ( LCLGtkSpinButtonGetType ( ) , 'wrap' , [ gboolean ( False ) , nil ] ) )
