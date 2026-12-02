{
 *****************************************************************************
 *                              Gtk3WSExtDlgs.pp                             *
 *                              ----------------                             *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk3WSExtDlgs

{$mode objfpc}
{$H+}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
//  ExtDlgs,
////////////////////////////////////////////////////
uses Controls , LCLType , gtk3widgets , WSExtDlgs , WSLCLClasses

type

    { TGtk3WSPreviewFileControl }

    TGtk3WSPreviewFileControl = class ( TWSPreviewFileControl ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TGtk3WSPreviewFileDialog }

    TGtk3WSPreviewFileDialog = class ( TWSPreviewFileDialog ):
        published

    { TGtk3WSOpenPictureDialog }

    TGtk3WSOpenPictureDialog = class ( TWSOpenPictureDialog ):
        published

    { TGtk3WSSavePictureDialog }

    TGtk3WSSavePictureDialog = class ( TWSSavePictureDialog ):
        published

    { TGtk3WSCalculatorDialog }

    TGtk3WSCalculatorDialog = class ( TWSCalculatorDialog ):
        published

    { TGtk3WSCalculatorForm }

    TGtk3WSCalculatorForm = class ( TWSCalculatorForm ):
        published

    { TGtk3WSCalendarDialogForm }

    TGtk3WSCalendarDialogForm = class ( TWSCalendarDialogForm ):
        published

    { TGtk3WSCalendarDialog }

    TGtk3WSCalendarDialog = class ( TWSCalendarDialog ):
        published

implementation

{ TGtk3WSPreviewFileControl }

class function TGtk3WSPreviewFileControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        Gtk3CustomControl : TGtk3CustomControl
    Gtk3CustomControl := TGtk3CustomControl . Create ( AWinControl , AParams )
    Result := TLCLHandle ( Gtk3CustomControl )

end.
