{ $Id$}
{
 *****************************************************************************
 *                              GtkWSExtDlgs.pp                              * 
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
unit GtkWSExtDlgs

{$mode objfpc}
{$H+}

interface

uses {$IFDEF gtk2} glib2 , gdk2pixbuf , gdk2 , gtk2 , Pango , {$ELSE} glib , gdk , gtk , gdkpixbuf , GtkFontCache , {$ENDIF} Classes , Controls , ExtDlgs , LCLType , WSExtDlgs , WSLCLClasses , GtkDef , GtkProc , GtkWsControls , GtkInt

type

    { TGtkWSPreviewFileControl }

    TGtkWSPreviewFileControl = class ( TWSPreviewFileControl ):
        protected
        class procedure SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ); virtual;
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TGtkWSPreviewFileDialog }

    TGtkWSPreviewFileDialog = class ( TWSPreviewFileDialog ):
        published

    { TGtkWSOpenPictureDialog }

    TGtkWSOpenPictureDialog = class ( TWSOpenPictureDialog ):
        published

    { TGtkWSSavePictureDialog }

    TGtkWSSavePictureDialog = class ( TWSSavePictureDialog ):
        published

    { TGtkWSCalculatorDialog }

    TGtkWSCalculatorDialog = class ( TWSCalculatorDialog ):
        published

    { TGtkWSCalculatorForm }

    TGtkWSCalculatorForm = class ( TWSCalculatorForm ):
        published

    { TGtkWSCalendarDialogForm }

    TGtkWSCalendarDialogForm = class ( TWSCalendarDialogForm ):
        published

    { TGtkWSCalendarDialog }

    TGtkWSCalendarDialog = class ( TWSCalendarDialog ):
        published

implementation

{ TGtkWSPreviewFileControl }

class procedure TGtkWSPreviewFileControl . SetCallbacks ( const AGtkWidget : PGtkWidget ; const AWidgetInfo : PWidgetInfo ):
    TGtkWSWinControl . SetCallbacks ( PGtkObject ( AGtkWidget ) , TComponent ( AWidgetInfo ^ . LCLObject ) )

class function TGtkWSPreviewFileControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        Widget : PGtkWidget
        WidgetInfo : PWidgetInfo
    Widget := GtkWidgetset . CreateSimpleClientAreaWidget ( AWinControl , True )
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Widget , dbgsName ( AWinControl ) )
    {$ENDIF}
    Result := TLCLHandle ( PtrUInt ( Widget ) )

    WidgetInfo := GetWidgetInfo ( Widget )
    WidgetInfo ^ . LCLObject := AWinControl
    WidgetInfo ^ . Style := AParams . Style
    WidgetInfo ^ . ExStyle := AParams . ExStyle
    WidgetInfo ^ . WndProc := PtrUInt ( AParams . WindowClass . lpfnWndProc )

    SetCallBacks ( Widget , WidgetInfo )

end.
