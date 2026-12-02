{
 *****************************************************************************
 *                          CustomDrawnWSExtCtrls.pas                        *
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
unit CustomDrawnWSExtCtrls

{$mode objfpc}
{$H+}

{$I customdrawndefines.inc}

interface

//{$I qtdefines.inc}

// RTL
//  {$ifdef CD_Windows}Windows, customdrawn_WinProc,{$endif}
//  {$ifdef CD_Android}customdrawn_androidproc, jni, bitmap, log, keycodes,{$endif}
// LCL
// Widgetset
uses Types , {$ifdef CD_Cocoa} MacOSAll , CocoaAll , customdrawn_cocoaproc , CocoaGDIObjects , {$endif} {$ifdef CD_X11} X , XLib , XUtil , BaseUnix , customdrawn_x11proc , {$endif} LCLProc , LCLIntf , SysUtils , Classes , Controls , Graphics , Forms , ExtCtrls , LCLType , ImgList , InterfaceBase , CustomDrawnInt , WSExtCtrls , WSProc , WSLCLClasses , customdrawncontrols , customdrawnwscontrols , customdrawnproc

type
    { TCDWSPage }

    TCDWSPage = class ( TWSPage ):
        published

    { TCDWSNotebook }

    TCDWSNotebook = class ( TWSNotebook ):
        published

    { TCDWSCustomShape }

    TCDWSCustomShape = class ( TWSCustomShape ):
        published

    { TCDWSCustomSplitter }

    TCDWSCustomSplitter = class ( TWSCustomSplitter ):
        published

    { TCDWSSplitter }

    TCDWSSplitter = class ( TWSSplitter ):
        published

    { TCDWSPaintBox }

    TCDWSPaintBox = class ( TWSPaintBox ):
        published

    { TCDWSCustomImage }

    TCDWSCustomImage = class ( TWSCustomImage ):
        published

    { TCDWSImage }

    TCDWSImage = class ( TWSImage ):
        published

    { TCDWSBevel }

    TCDWSBevel = class ( TWSBevel ):
        published

    { TCDWSCustomRadioGroup }

    TCDWSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        published
        {    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;}

    { TCDWSRadioGroup }

    TCDWSRadioGroup = class ( TWSRadioGroup ):
        published

    { TCDWSCustomCheckGroup }

    TCDWSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        published
        {    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;}

    { TCDWSCheckGroup }

    TCDWSCheckGroup = class ( TWSCheckGroup ):
        published

    { TCDWSCustomLabeledEdit }

    TCDWSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        published

    { TCDWSLabeledEdit }

    TCDWSLabeledEdit = class ( TWSLabeledEdit ):
        published

    { TCDWSCustomPanel }

    // TPanel draws itself, so there is no need to inject a sub-control
    TCDWSCustomPanel = class ( TWSCustomPanel ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TCDWSPanel }

    TCDWSPanel = class ( TWSPanel ):
        published

    { TCDWSCustomTrayIcon }

    TCDWSCustomTrayIcon = class ( TWSCustomTrayIcon ):
        published
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); override;
        class function ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint; override;

implementation

{ TCDWSCustomRadioGroup }

(*{------------------------------------------------------------------------------
  Method: TCDWSCustomRadioGroup.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}

class function TCDWSCustomRadioGroup.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  QtGroupBox: TQtGroupBox;
  Str: WideString;
begin
  QtGroupBox := TQtGroupBox.Create(AWinControl, AParams);
  QtGroupBox.GroupBoxType := tgbtRadioGroup;

  Str := GetUtf8String(AWinControl.Caption);
  QGroupBox_setTitle(QGroupBoxH(QtGroupBox.Widget), @Str);

  QtGroupBox.AttachEvents;

  Result := TLCLHandle(QtGroupBox);
end;

{ TCDWSCustomCheckGroup }

{------------------------------------------------------------------------------
  Method: TCDWSCustomCheckGroup.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TCDWSCustomCheckGroup.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  QtGroupBox: TQtGroupBox;
  Str: WideString;
begin
  QtGroupBox := TQtGroupBox.Create(AWinControl, AParams);
  QtGroupBox.GroupBoxType := tgbtCheckGroup;

  Str := GetUtf8String(AWinControl.Caption);
  QGroupBox_setTitle(QGroupBoxH(QtGroupBox.Widget), @Str);

  QtGroupBox.AttachEvents;

  Result := TLCLHandle(QtGroupBox);
end;          *)

{ TCDWSCustomPanel }

{------------------------------------------------------------------------------
  Method: TCDWSCustomPanel.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TCDWSCustomPanel . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        lCDWinControl : TCDWinControl
    Result := TCDWSWinControl . CreateHandle ( AWinControl , AParams )
    lCDWinControl := TCDWinControl ( Result )

{ TCDWSCustomTrayIcon }

{$ifdef CD_Windows}
{$I customdrawntrayicon_win.inc}
{$endif}
{$ifdef CD_Cocoa}
{$I customdrawntrayicon_cocoa.inc}
{$endif}
{$ifdef CD_X11}
{$I customdrawntrayicon_x11.inc}
{$endif}
{$ifdef CD_Android}
{$I customdrawntrayicon_android.inc}
{$endif}
{$ifdef CD_Wayland}
{$I customdrawntrayicon_wayland.inc}
{$endif}

end.
