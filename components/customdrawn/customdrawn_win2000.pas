unit customdrawn_win2000

{$mode objfpc}
{$H+}

interface

// RTL
// fpimage
// LCL -> Use only TForm, TWinControl, TCanvas and TLazIntfImage
//
uses Classes , SysUtils , fpcanvas , fpimgcanv , fpimage , Graphics , Controls , LCLType , LCLIntf , IntfGraphics , customdrawndrawers , customdrawn_common

type

    { TCDDrawerWin2k }

    TCDDrawerWin2k = class ( TCDDrawerCommon ):
        public

implementation

initialization
RegisterDrawer ( TCDDrawerWin2k . Create , dsWin2000 )
end.
