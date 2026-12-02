{ $Id$}
{
 *****************************************************************************
 *                              TestMockWSForms.pp                           *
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
unit TestMockWSForms

{$mode objfpc}
{$H+}
{$OPTIMIZATION NOREMOVEEMPTYPROCS}

interface

uses Forms , Controls , LCLType , Classes , Types , WSForms , WSProc , WSLCLClasses , InterfaceBase

type

    { TTestMockWSScrollingWinControl }

    TTestMockWSScrollingWinControl = class ( TWSScrollingWinControl ):
        published

    { TTestMockWSScrollBox }

    TTestMockWSScrollBox = class ( TWSScrollBox ):
        published

    { TTestMockWSCustomFrame }

    TTestMockWSCustomFrame = class ( TWSCustomFrame ):
        published

    { TTestMockWSFrame }

    TTestMockWSFrame = class ( TWSFrame ):
        published

    { TTestMockWSCustomForm }

    TTestMockWSCustomForm = class ( TWSCustomForm ):
        published

    { TTestMockWSForm }

    TTestMockWSForm = class ( TWSForm ):
        published

    { TTestMockWSHintWindow }

    TTestMockWSHintWindow = class ( TWSHintWindow ):

    { TTestMockWSScreen }

    TTestMockWSScreen = class ( TWSScreen ):
        published

    { TTestMockWSApplicationProperties }

    TTestMockWSApplicationProperties = class ( TWSApplicationProperties ):
        published

implementation

end.
