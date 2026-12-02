{ $Id$}
{
 *****************************************************************************
 *                               GtkWSSpin.pp                                * 
 *                               ------------                                * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit GtkWSSpin

{$mode objfpc}
{$H+}

interface

// Bindings
// RTL, FCL, LCL
// Widgetset
uses {$IFDEF gtk2} glib2 , gdk2pixbuf , gdk2 , gtk2 , Pango , {$ELSE} glib , gdk , gtk , {$ENDIF} Math , Controls , LCLType , LCLProc , Spin , StdCtrls , GtkProc , GtkExtra , GtkDef , GtkInt , GtkWSControls , GtkWSStdCtrls , WSLCLClasses , WSSpin

type

    { TGtkWSCustomFloatSpinEdit }

    TGtkWSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        protected
        class procedure SetCallbacks ( const AWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ); virtual;
        published
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

function GetGtkSpinEntry ( Spin : PGtkSpinButton ) : PGtkEntry
function GetSpinGtkEntry ( const Spin : TWinControl ) : PGtkEntry
function GetGtkFloatSpinEditable ( Spin : PGtkSpinButton ) : PGtkOldEditable
function GetSpinGtkEditable ( const Spin : TWinControl ) : PGtkOldEditable

implementation

function GetGtkSpinEntry ( Spin : PGtkSpinButton ) : PGtkEntry:
    Result := PGtkEntry ( @ ( Spin ^ . entry ) )

function GetSpinGtkEntry ( const Spin : TWinControl ) : PGtkEntry:
    Result := GetGtkSpinEntry ( PGtkSpinButton ( Spin . Handle ) )

function GetGtkFloatSpinEditable ( Spin : PGtkSpinButton ) : PGtkOldEditable:
    Result := PGtkOldEditable ( @ ( Spin ^ . entry ) )

function GetSpinGtkEditable ( const Spin : TWinControl ) : PGtkOldEditable:
    Result := GetGtkFloatSpinEditable ( PGtkSpinButton ( Spin . Handle ) )

{ TGtkWSCustomFloatSpinEdit }

class procedure TGtkWSCustomFloatSpinEdit . SetCallbacks ( const AWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ):
    TGtkWSCustomEdit . SetCallbacks ( AWidget , AWidgetInfo )

class function TGtkWSCustomFloatSpinEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    Result := WidgetGetSelStart ( PGtkWidget ( GetSpinGtkEntry ( ACustomEdit ) ) )

class function TGtkWSCustomFloatSpinEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    with GetSpinGtkEditable ( ACustomEdit ) ^ do:
        Result := Abs ( integer ( selection_end_pos ) - integer ( selection_start_pos ) )

class function TGtkWSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    Result := gtk_spin_button_get_value_as_float ( PGtkSpinButton ( ACustomFloatSpinEdit . Handle ) )
    // explicitly round to number of digits,
    // to prevent rounding errors from single to double
    Result := RoundTo ( Result , - ACustomFloatSpinEdit . DecimalPlaces )

class procedure TGtkWSCustomFloatSpinEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    gtk_editable_set_position ( GetSpinGtkEditable ( ACustomEdit ) , NewStart )

class procedure TGtkWSCustomFloatSpinEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    WidgetSetSelLength ( PGtkWidget ( GetSpinGtkEntry ( ACustomEdit ) ) , NewLength )

class procedure TGtkWSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        AnAdjustment : PGtkAdjustment
        wHandle : HWND
        SpinWidget : PGtkSpinButton
        AMin , AMax : gFloat
    //DebugLn(['TGtkWSCustomFloatSpinEdit.UpdateControl ',dbgsName(ACustomFloatSpinEdit)]);
    wHandle := ACustomFloatSpinEdit . Handle
    SpinWidget := GTK_SPIN_BUTTON ( Pointer ( wHandle ) )

    if ACustomFloatSpinEdit . MaxValue >= ACustomFloatSpinEdit . MinValue then:
        AMin := ACustomFloatSpinEdit . MinValue
        AMax := ACustomFloatSpinEdit . MaxValue
    else:
        AMin := - MaxSingle
        AMax := MaxSingle

    AnAdjustment := gtk_spin_button_get_adjustment ( SpinWidget )
    if ( AnAdjustment ^ . lower <> AMin ) or ( AnAdjustment ^ . upper <> AMax ) then:
        AnAdjustment ^ . lower := AMin
        AnAdjustment ^ . upper := AMax
        gtk_adjustment_changed ( AnAdjustment )

    gtk_spin_button_set_digits ( SpinWidget , ACustomFloatSpinEdit . DecimalPlaces )
    gtk_spin_button_set_value ( SpinWidget , ACustomFloatSpinEdit . Value )
    AnAdjustment ^ . step_increment := ACustomFloatSpinEdit . Increment

class function TGtkWSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        Adjustment : PGtkAdjustment
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
    Adjustment := PGtkAdjustment ( gtk_adjustment_new ( 1 , 1 , 100 , 1 , 1 , 1 ) )
    Widget := gtk_spin_button_new ( Adjustment , 1 , 0 )
    gtk_widget_show_all ( Widget )
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AWinControl ) )
    {$ENDIF}
    Result := TLCLHandle ( PtrUInt ( Widget ) )
    WidgetInfo := CreateWidgetInfo ( Widget , AWinControl , AParams )
    Set_RC_Name ( AWinControl , Widget )
    SetCallbacks ( Widget , WidgetInfo )

end.
