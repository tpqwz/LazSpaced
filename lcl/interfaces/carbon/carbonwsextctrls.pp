{
 *****************************************************************************
 *                              CarbonWSExtCtrls.pp                          *
 *                              -------------------                          *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonWSExtCtrls

{$mode delphi}

interface

// defines
{$I carbondefines.inc}

// libs
// Cocoa
// LCL
// widgetset
// LCL Carbon
uses MacOSAll , {$ifdef CarbonUseCocoa} appkit , foundation , lobjc , {$endif CarbonUseCocoa} Classes , Controls , ExtCtrls , LCLType , LCLProc , Graphics , SysUtils , Menus , WSExtCtrls , WSLCLClasses , carbongdiobjects

type

    { TCarbonWSPage }

    TCarbonWSPage = class ( TWSPage ):
        published

    { TCarbonWSNotebook }

    TCarbonWSNotebook = class ( TWSNotebook ):
        published

    { TCarbonWSCustomShape }

    TCarbonWSCustomShape = class ( TWSCustomShape ):
        published

    { TCarbonWSCustomSplitter }

    TCarbonWSCustomSplitter = class ( TWSCustomSplitter ):
        published

    { TCarbonWSSplitter }

    TCarbonWSSplitter = class ( TWSSplitter ):
        published

    { TCarbonWSPaintBox }

    TCarbonWSPaintBox = class ( TWSPaintBox ):
        published

    { TCarbonWSCustomImage }

    TCarbonWSCustomImage = class ( TWSCustomImage ):
        published

    { TCarbonWSImage }

    TCarbonWSImage = class ( TWSImage ):
        published

    { TCarbonWSBevel }

    TCarbonWSBevel = class ( TWSBevel ):
        published

    { TCarbonWSCustomRadioGroup }

    TCarbonWSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        published

    { TCarbonWSRadioGroup }

    TCarbonWSRadioGroup = class ( TWSRadioGroup ):
        published

    { TCarbonWSCustomCheckGroup }

    TCarbonWSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        published

    { TCarbonWSCheckGroup }

    TCarbonWSCheckGroup = class ( TWSCheckGroup ):
        published

    { TCarbonWSCustomLabeledEdit }

    TCarbonWSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        published

    { TCarbonWSLabeledEdit }

    TCarbonWSLabeledEdit = class ( TWSLabeledEdit ):
        published

    { TCarbonWSCustomPanel }

    TCarbonWSCustomPanel = class ( TWSCustomPanel ):
        published
        class procedure GetPreferredSize ( const {%H-} AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;

    { TCarbonWSPanel }

    TCarbonWSPanel = class ( TWSPanel ):
        published

    { TCarbonWSCustomTrayIcon }

    TCarbonWSCustomTrayIcon = class ( TWSCustomTrayIcon ):
        published
        {$ifdef CarbonUseCocoa}
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); override;
        class function ShowBalloonHint ( const {%H-} ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function GetPosition ( const {%H-} ATrayIcon : TCustomTrayIcon ) : TPoint; override;
        class function IsTrayIconMenuVisible ( const ATrayIcon : TCustomTrayIcon ) : Boolean
        {$endif CarbonUseCocoa}

implementation

uses CarbonProc

{ TCarbonWSCustomPanel }

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomNotebook.ShowTabs
  Params:  ANotebook - LCL custom notebook
           AShowTabs - Tabs visibility

  TCustomPanel should return preferred size (0,0)
  bugs #16337, and Mattias in comment 0036957 of #16323
 ------------------------------------------------------------------------------}
class procedure TCarbonWSCustomPanel . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredWidth := 0
    PreferredHeight := 0

{$include carbontrayicon.inc}

end.
