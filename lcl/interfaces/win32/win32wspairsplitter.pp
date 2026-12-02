{ $Id$}
{
 *****************************************************************************
 *                          Win32WSPairSplitter.pp                           * 
 *                          ----------------------                           * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Win32WSPairSplitter

{$mode objfpc}
{$H+}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
uses WSPairSplitter , WSLCLClasses

type

    { TWin32WSPairSplitterSide }

    TWin32WSPairSplitterSide = class ( TWSPairSplitterSide ):
        published

    { TWin32WSCustomPairSplitter }

    TWin32WSCustomPairSplitter = class ( TWSCustomPairSplitter ):
        published

implementation

end.
