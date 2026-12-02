{ $Id$}
{
 *****************************************************************************
 *                              QtWSExtDlgs.pp                               * 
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
unit QtWSExtDlgs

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
uses WSExtDlgs , WSLCLClasses

type

    { TQtWSPreviewFileControl }

    TQtWSPreviewFileControl = class ( TWSPreviewFileControl ):
        published

    { TQtWSPreviewFileDialog }

    TQtWSPreviewFileDialog = class ( TWSPreviewFileDialog ):
        published

    { TQtWSOpenPictureDialog }

    TQtWSOpenPictureDialog = class ( TWSOpenPictureDialog ):
        published

    { TQtWSSavePictureDialog }

    TQtWSSavePictureDialog = class ( TWSSavePictureDialog ):
        published

    { TQtWSCalculatorDialog }

    TQtWSCalculatorDialog = class ( TWSCalculatorDialog ):
        published

    { TQtWSCalculatorForm }

    TQtWSCalculatorForm = class ( TWSCalculatorForm ):
        published

    { TQtWSCalendarDialogForm }

    TQtWSCalendarDialogForm = class ( TWSCalendarDialogForm ):
        published

    { TQtWSCalendarDialog }

    TQtWSCalendarDialog = class ( TWSCalendarDialog ):
        published

implementation

end.
