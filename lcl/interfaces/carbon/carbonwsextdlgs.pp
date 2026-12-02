{ $Id$}
{
 *****************************************************************************
 *                              CarbonWSExtDlgs.pp                           *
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
unit CarbonWSExtDlgs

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

    { TCarbonWSPreviewFileControl }

    TCarbonWSPreviewFileControl = class ( TWSPreviewFileControl ):
        published

    { TCarbonWSPreviewFileDialog }

    TCarbonWSPreviewFileDialog = class ( TWSPreviewFileDialog ):
        published

    { TCarbonWSOpenPictureDialog }

    TCarbonWSOpenPictureDialog = class ( TWSOpenPictureDialog ):
        published

    { TCarbonWSSavePictureDialog }

    TCarbonWSSavePictureDialog = class ( TWSSavePictureDialog ):
        published

    { TCarbonWSCalculatorDialog }

    TCarbonWSCalculatorDialog = class ( TWSCalculatorDialog ):
        published

    { TCarbonWSCalculatorForm }

    TCarbonWSCalculatorForm = class ( TWSCalculatorForm ):
        published

    { TCarbonWSCalendarDialogForm }

    TCarbonWSCalendarDialogForm = class ( TWSCalendarDialogForm ):
        published

    { TCarbonWSCalendarDialog }

    TCarbonWSCalendarDialog = class ( TWSCalendarDialog ):
        published

implementation

initialization

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To improve speed, register only classes
// which actually implement something
////////////////////////////////////////////////////
//  RegisterWSComponent(TPreviewFileControl, TCarbonWSPreviewFileControl);
//  RegisterWSComponent(TPreviewFileDialog, TCarbonWSPreviewFileDialog);
//  RegisterWSComponent(TOpenPictureDialog, TCarbonWSOpenPictureDialog);
//  RegisterWSComponent(TSavePictureDialog, TCarbonWSSavePictureDialog);
//  RegisterWSComponent(TCalculatorDialog, TCarbonWSCalculatorDialog);
//  RegisterWSComponent(TCalculatorForm, TCarbonWSCalculatorForm);
//  RegisterWSComponent(TCalendarDialogForm, TCarbonWSCalendarDialogForm);
//  RegisterWSComponent(TCalendarDialog, TCarbonWSCalendarDialog);
////////////////////////////////////////////////////
end.
