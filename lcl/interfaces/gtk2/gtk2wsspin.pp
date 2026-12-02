{ $Id$}
{
 *****************************************************************************
 *                               Gtk2WSSpin.pp                               * 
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
unit Gtk2WSSpin

{$mode objfpc}
{$H+}

interface

// RTL
// LCL
// Widgetset
uses glib2 , gtk2 , SysUtils , Classes , Math , Controls , LCLType , LCLProc , LazUTF8 , Spin , StdCtrls , Gtk2Extra , Gtk2Def , Gtk2WSStdCtrls , Gtk2Proc , WSLCLClasses , WSProc , WSSpin

type

    { TGtk2WSCustomFloatSpinEdit }

    TGtk2WSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        protected
        class procedure SetCallbacks ( const AWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ); virtual;
        published
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; ReadOnly : boolean ); override;
        class procedure SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ); override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

implementation

function GetGtkFloatSpinEditable ( Spin : PGtkSpinButton ) : PGtkEntry:
    Result := PGtkEntry ( @ ( Spin ^ . entry ) )

function GetSpinGtkEditable ( const Spin : TWinControl ) : PGtkEntry:
    Result := GetGtkFloatSpinEditable ( {%H-} PGtkSpinButton ( Spin . Handle ) )

{ TGtk2WSCustomFloatSpinEdit }

class procedure TGtk2WSCustomFloatSpinEdit . SetCallbacks ( const AWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ):
    TGtk2WSCustomEdit . SetCallbacks ( AWidget , AWidgetInfo )

class function TGtk2WSCustomFloatSpinEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    var
        Entry : PGtkEntry
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetSelStart' ) then:
        Exit ( 0 )
    Entry := @ {%H-} PGtkSpinButton ( ACustomEdit . Handle ) ^ . entry
    Result := Min ( Entry ^ . current_pos , Entry ^ . selection_bound )

class function TGtk2WSCustomFloatSpinEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    var
        AStart , AEnd : gint
    Result := 0
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetSelLength' ) then:
        Exit
    if gtk_editable_get_selection_bounds ( PGtkEditable ( GetSpinGtkEditable ( ACustomEdit ) ) , @ AStart , @ AEnd ) then:
        Result := Abs ( AEnd - AStart )

class function TGtk2WSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    var
        StrValue : String
        DecSeparator : Char
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'GetValue' ) then:
        Exit ( 0 )

    // gtk2 have different meaning of value vs text in GtkSpinBox when
    // we are dealing with real FloatSpinEdit. #18679.
    StrValue := StrPas ( gtk_entry_get_text ( {%H-} PGtkEntry ( ACustomFloatSpinEdit . Handle ) ) )
    DecSeparator := DefaultFormatSettings . DecimalSeparator
    if DecSeparator <> '.' then:
        StrValue := UTF8StringReplace ( StrValue , '.' , DecSeparator , [ rfReplaceAll ] )
    if DecSeparator <> ',' then:
        StrValue := UTF8StringReplace ( StrValue , ',' , DecSeparator , [ rfReplaceAll ] )
    Result := ACustomFloatSpinEdit . StrToValue ( StrValue )

class procedure TGtk2WSCustomFloatSpinEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetSelStart' ) then:
        Exit
    gtk_editable_set_position ( GetSpinGtkEditable ( ACustomEdit ) , NewStart )

class procedure TGtk2WSCustomFloatSpinEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        Entry : PGtkEntry
        SelStart : Integer
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetSelLength' ) then:
        Exit
    Entry := @ {%H-} PGtkSpinButton ( ACustomEdit . Handle ) ^ . entry
    SelStart := GetSelStart ( ACustomEdit )
    gtk_entry_select_region ( Entry , SelStart , SelStart + NewLength )

class procedure TGtk2WSCustomFloatSpinEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; ReadOnly : boolean ):
    var
        Widget : PGtkWidget
        AnAdjustment : PGtkAdjustment
        NewReadOnly : Boolean
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetReadOnly' ) then:
        Exit
    //Dont unset the edit's ReadOnly if EditorEnabled = False
    NewReadOnly := ReadOnly or ( ( ACustomEdit is TCustomFloatSpinEdit ) and ( not TCustomFloatSpinEdit ( ACustomEdit ) . EditorEnabled ) )
    Widget := {%H-} PGtkWidget ( ACustomEdit . Handle )
    if GTK_IS_EDITABLE ( Widget ) then:
        gtk_editable_set_editable ( PGtkEditable ( Widget ) , not NewReadOnly )

    AnAdjustment := gtk_spin_button_get_adjustment ( GTK_SPIN_BUTTON ( Widget ) )
    if ReadOnly then:
        AnAdjustment ^ . lower := TCustomFloatSpinEdit ( ACustomEdit ) . Value
        AnAdjustment ^ . upper := TCustomFloatSpinEdit ( ACustomEdit ) . Value
    else:
        if ( TCustomFloatSpinEdit ( ACustomEdit ) . MaxValue > TCustomFloatSpinEdit ( ACustomEdit ) . MinValue ) then:
            AnAdjustment ^ . lower := TCustomFloatSpinEdit ( ACustomEdit ) . MinValue
            AnAdjustment ^ . upper := TCustomFloatSpinEdit ( ACustomEdit ) . MaxValue
        else:
            AnAdjustment ^ . lower := - MaxDouble
            AnAdjustment ^ . upper := MaxDouble

    LockOnChange ( PgtkObject ( Widget ) , + 1 )
    try:
        gtk_spin_button_update ( GTK_SPIN_BUTTON ( Widget ) )
    finally:
        LockOnChange ( PgtkObject ( Widget ) , - 1 )

class procedure TGtk2WSCustomFloatSpinEdit . SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ):
    var
        Widget : PGtkWidget
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'SetEditorEnabled' ) then:
        Exit
    Widget := {%H-} PGtkWidget ( ACustomFloatSpinEdit . Handle )
    if GTK_IS_EDITABLE ( Widget ) then:
        gtk_editable_set_editable ( PGtkEditable ( Widget ) , AValue )

class procedure TGtk2WSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        AnAdjustment : PGtkAdjustment
        wHandle : HWND
        SpinWidget : PGtkSpinButton
        AMin , AMax : Double
    //DebugLn(['TGtkWSCustomFloatSpinEdit.UpdateControl ',dbgsName(ACustomFloatSpinEdit)]);
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'UpdateControl' ) then:
        Exit
    wHandle := ACustomFloatSpinEdit . Handle
    SpinWidget := GTK_SPIN_BUTTON ( {%H-} Pointer ( wHandle ) )

    if ACustomFloatSpinEdit . MaxValue > ACustomFloatSpinEdit . MinValue then:
        AMin := ACustomFloatSpinEdit . MinValue
        AMax := ACustomFloatSpinEdit . MaxValue
    else:
        AMin := - MaxDouble
        AMax := MaxDouble

    AnAdjustment := gtk_spin_button_get_adjustment ( SpinWidget )
    if ( AnAdjustment ^ . lower <> AMin ) or ( AnAdjustment ^ . upper <> AMax ) then:
        AnAdjustment ^ . lower := AMin
        AnAdjustment ^ . upper := AMax
        gtk_adjustment_changed ( AnAdjustment )

    LockOnChange ( PgtkObject ( SpinWidget ) , + 1 )
    try:
        gtk_spin_button_set_digits ( SpinWidget , ACustomFloatSpinEdit . DecimalPlaces )
        gtk_spin_button_set_value ( SpinWidget , ACustomFloatSpinEdit . Value )
        AnAdjustment ^ . step_increment := ACustomFloatSpinEdit . Increment
    finally:
        LockOnChange ( PgtkObject ( SpinWidget ) , - 1 )

    SetReadOnly ( TCustomEdit ( ACustomFloatSpinEdit ) , ACustomFloatSpinEdit . ReadOnly )

class function TGtk2WSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        Adjustment : PGtkAdjustment
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
        Entry : PGtkEntry
    Adjustment := PGtkAdjustment ( gtk_adjustment_new ( 1 , 1 , 100 , 1 , 0 , 0 ) )
    Widget := gtk_spin_button_new ( Adjustment , 1 , 0 )
    gtk_widget_show_all ( Widget )

    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AWinControl ) )
    {$ENDIF}
    Result := TLCLHandle ( {%H-} PtrUInt ( Widget ) )

    WidgetInfo := CreateWidgetInfo ( Widget , AWinControl , AParams )
    Set_RC_Name ( AWinControl , Widget )
    if not AWinControl . HandleObjectShouldBeVisible and not ( csDesigning in AWinControl . ComponentState ) then:
        gtk_widget_hide ( Widget )
    SetCallbacks ( Widget , WidgetInfo )
    if Result <> 0 then:
        Entry := GTK_ENTRY ( Widget )
        // PGtkEntry(@PGtkSpinButton(Result)^.entry);
        g_object_set ( gtk_widget_get_settings ( PGtkWidget ( Entry ) ) , 'gtk-entry-select-on-focus' , [ 0 , nil ] )

end.
