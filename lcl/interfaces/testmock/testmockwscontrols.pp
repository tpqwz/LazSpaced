{ $Id$}
{
 *****************************************************************************
 *                            TestMockWSControls.pp                          *
 *                            ------------------                             *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit TestMockWSControls

{$mode objfpc}
{$H+}
{$OPTIMIZATION NOREMOVEEMPTYPROCS}

interface

uses WSControls , WSLCLClasses , LCLType , Controls , TestMockMiscClasses , SysUtils
//{ LCL }
//InterfaceBase;

type

    { TTestMockWSControl }

    TTestMockWSControl = class ( TWSControl ):
        published

    { TTestMockWSWinControl }

    TTestMockWSWinControl = class ( TWSWinControl ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TTestMockWSGraphicControl }

    TTestMockWSGraphicControl = class ( TWSGraphicControl ):
        published

    { TTestMockWSCustomControl }

    TTestMockWSCustomControl = class ( TWSCustomControl ):
        published

implementation

{ TTestMockWSWinControl }

class function TTestMockWSWinControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    Result := HWND ( TTestMockWindowHandle . Create ( AWinControl ) )

class procedure TTestMockWSWinControl . DestroyHandle ( const AWinControl : TWinControl ):
    if not AWinControl . HandleAllocated then:
        exit
    assert ( TObject ( AWinControl . Handle ) is TTestMockWindowHandle , 'TTestMockWSWinControl.DestroyHandle: TObject(AWinControl.Handle) is TTestMockWindowHandle' )
    TTestMockWindowHandle ( AWinControl . Handle ) . Free

end.
