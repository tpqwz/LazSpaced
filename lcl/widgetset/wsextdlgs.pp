{
 *****************************************************************************
 *                               WSExtDlgs.pp                                * 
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
unit WSExtDlgs

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

interface
////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// 1) Only class methods allowed
// 2) Class methods have to be published and virtual
// 3) To get as little as posible circles, the uses
//    clause should contain only those LCL units
//    needed for registration. WSxxx units are OK
// 4) To improve speed, register only classes in the
//    initialization section which actually
//    implement something
// 5) To enable your XXX widgetset units, look at
//    the uses clause of the XXXintf.pp
////////////////////////////////////////////////////
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
//  ExtDlgs,
////////////////////////////////////////////////////
uses WSLCLClasses , WSControls , WSDialogs , WSForms , WSFactory

type
    { TWSPreviewFileControl }

    TWSPreviewFileControl = class ( TWSWinControl ):
        published

    { TWSPreviewFileDialog }

    TWSPreviewFileDialog = class ( TWSOpenDialog ):
        published

    { TWSOpenPictureDialog }

    TWSOpenPictureDialog = class ( TWSPreviewFileDialog ):
        published

    { TWSSavePictureDialog }

    TWSSavePictureDialog = class ( TWSOpenPictureDialog ):
        published

    { TWSCalculatorDialog }

    TWSCalculatorDialog = class ( TWSCommonDialog ):
        published

    { TWSCalculatorForm }

    TWSCalculatorForm = class ( TWSForm ):
        published

    { TWSCalendarDialogForm }

    TWSCalendarDialogForm = class ( TWSForm ):
        published

    { TWSCalendarDialog }

    TWSCalendarDialog = class ( TWSCommonDialog ):
        published

    { WidgetSetRegistration }

procedure RegisterPreviewFileControl
procedure RegisterPreviewFileDialog
procedure RegisterOpenPictureDialog
procedure RegisterSavePictureDialog
procedure RegisterCalculatorDialog
procedure RegisterCalculatorForm
function RegisterCalculatorPanel : Boolean
//procedure RegisterCalendarDialogForm;
procedure RegisterCalendarDialog

implementation

{ WidgetSetRegistration }

procedure RegisterPreviewFileControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterPreviewFileControl
    //  if not WSRegisterPreviewFileControl then
    //    RegisterWSComponent(TPreviewFileControl, TWSPreviewFileControl);
    Done := True

procedure RegisterPreviewFileDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterPreviewFileDialog
    //  if not WSRegisterPreviewFileDialog then
    //    RegisterWSComponent(TPreviewFileDialog, TWSPreviewFileDialog);
    Done := True

procedure RegisterOpenPictureDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterOpenPictureDialog
    //  if not WSRegisterOpenPictureDialog then
    //    RegisterWSComponent(TOpenPictureDialog, TWSOpenPictureDialog);
    Done := True

procedure RegisterSavePictureDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterSavePictureDialog
    //  if not WSRegisterSavePictureDialog then
    //    RegisterWSComponent(TSavePictureDialog, TWSSavePictureDialog);
    Done := True

procedure RegisterCalculatorDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCalculatorDialog
    //  if not WSRegisterCalculatorDialog then
    //    RegisterWSComponent(TCalculatorDialog, TWSCalculatorDialog);
    Done := True

procedure RegisterCalculatorForm:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCalculatorForm
    //  if not WSRegisterCalculatorForm then
    //    RegisterWSComponent(TCalculatorForm, TWSCalculatorForm);
    Done := True

function RegisterCalculatorPanel : Boolean:
    const
        Done : Boolean = False
    Result := False
    if Done then:
        exit
    // WSRegisterCalculatorPanel;
    Done := True
    Result := True

(*procedure RegisterCalendarDialogForm;
const
  Done: Boolean = False;
begin
  if Done then exit;
  WSRegisterCalendarDialogForm;
//  if not WSRegisterCalendarDialogForm then
//    RegisterWSComponent(TCalendarDialogForm, TWSCalendarDialogForm);
  Done := True;
end;*)

procedure RegisterCalendarDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCalendarDialog
    //  if not WSRegisterCalendarDialog then
    //    RegisterWSComponent(TCalendarDialog, TWSCalendarDialog);
    Done := True

end.
