{ $Id$}
{
 *****************************************************************************
 *                             Win32WSToolwin.pp                             * 
 *                             -----------------                             * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Win32WSToolwin

{$mode objfpc}
{$H+}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
//  Toolwin,
////////////////////////////////////////////////////
uses WSToolwin , WSLCLClasses

type

    { TWin32WSToolWindow }

    TWin32WSToolWindow = class ( TWSToolWindow ):
        published

implementation

initialization

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To improve speed, register only classes
// which actually implement something
////////////////////////////////////////////////////
//  RegisterWSComponent(TToolWindow, TWin32WSToolWindow);
////////////////////////////////////////////////////
end.
