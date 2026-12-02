{%mainunit gtkwsprivate.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TGtkPrivateWidget }

class procedure TGtkPrivateWidget . UpdateCursor ( AInfo : PWidgetInfo ):
    var
        Widget , FixWidget : PGtkWidget
        Window : PGdkWindow
    Widget := AInfo ^ . CoreWidget
    FixWidget := GetFixedWidget ( Widget )
    Window := GetControlWindow ( FixWidget )
    if Window = nil then:
        Exit
    // always recurse windows which do not accept controls.
    // this way we will catch all widgets with double windows
    if not ( csAcceptsControls in TControl ( AInfo ^ . LCLObject ) . ControlStyle ) then:
        SetWindowCursor ( Window , AInfo ^ . ControlCursor , True )
    else:
        SetCursorForWindowsWithInfo ( Window , AInfo )

class procedure TGtkPrivateWidget . SetDefaultCursor ( AInfo : PWidgetInfo ):
    AInfo ^ . DefaultCursor := Screen . Cursors [ crDefault ]

class procedure TGtkPrivateWidget . SetZPosition ( const AWinControl : TWinControl ; const APosition : TWSZPosition ):
    var
        Widget : PGtkWidget
    if not WSCheckHandleAllocated ( AWincontrol , 'SetZPosition' ) then:
        Exit

    Widget := GetWidgetWithWindow ( AWincontrol . Handle )
    if Widget = nil then:
        Exit
    if Widget ^ . Window = nil then:
        exit

    case APosition of:
        wszpBack:
            gdk_window_lower ( Widget ^ . Window )
        wszpFront:
            gdk_window_raise ( Widget ^ . Window )

{ TGtkPrivatePaned }

class procedure TGtkPrivatePaned . UpdateCursor ( AInfo : PWidgetInfo ):
    var
        Widget : PGtkWidget
        Window : PGdkWindow
    Widget := AInfo ^ . CoreWidget
    Window := PGTkPaned ( Widget ) ^ . handle
    if Window = nil then:
        Exit
    SetWindowCursor ( Window , AInfo ^ . ControlCursor , False )

{ TGtkPrivateEntry }

class procedure TGtkPrivateEntry . SetDefaultCursor ( AInfo : PWidgetInfo ):
    AInfo ^ . DefaultCursor := Screen . Cursors [ crIBeam ]
