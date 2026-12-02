{ $Id$}
{
 *****************************************************************************
 *                               CarbonWSGrids.pp                            * 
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
unit CarbonWSGrids

{$mode objfpc}
{$H+}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
//  Grids,
////////////////////////////////////////////////////
uses WSGrids , WSLCLClasses

type

    { TCarbonWSCustomGrid }

    TCarbonWSCustomGrid = class ( TWSCustomGrid ):
        published

implementation

initialization

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To improve speed, register only classes
// which actually implement something
////////////////////////////////////////////////////
//  RegisterWSComponent(TCustomGrid, TCarbonWSCustomGrid);
////////////////////////////////////////////////////
end.
