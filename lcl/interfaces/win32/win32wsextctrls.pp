{
 *****************************************************************************
 *                            Win32WSExtCtrls.pp                             *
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
unit Win32WSExtCtrls

{$mode objfpc}
{$H+}
{$I win32defines.inc}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
// rtl
// lcl
// ws
uses Windows , CommCtrl , SysUtils , Classes , ExtCtrls , Controls , ImgList , LCLType , LCLIntf , LazUTF8 , Themes , ComCtrls , WSExtCtrls , WSLCLClasses , Win32Extra , Win32Int , Win32Proc

type
    { TWin32WSPage }

    TWin32WSPage = class ( TWSPage ):
        published

    { TWin32WSNotebook }

    TWin32WSNotebook = class ( TWSNotebook ):
        published

    { TWin32WSCustomShape }

    TWin32WSCustomShape = class ( TWSCustomShape ):
        published

    { TWin32WSCustomSplitter }

    TWin32WSCustomSplitter = class ( TWSCustomSplitter ):
        published

    { TWin32WSSplitter }

    TWin32WSSplitter = class ( TWSSplitter ):
        published

    { TWin32WSPaintBox }

    TWin32WSPaintBox = class ( TWSPaintBox ):
        published

    { TWin32WSCustomImage }

    TWin32WSCustomImage = class ( TWSCustomImage ):
        published

    { TWin32WSImage }

    TWin32WSImage = class ( TWSImage ):
        published

    { TWin32WSBevel }

    TWin32WSBevel = class ( TWSBevel ):
        published

    { TWin32WSCustomRadioGroup }

    TWin32WSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        published

    { TWin32WSRadioGroup }

    TWin32WSRadioGroup = class ( TWSRadioGroup ):
        published

    { TWin32WSCustomCheckGroup }

    TWin32WSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        published

    { TWin32WSCheckGroup }

    TWin32WSCheckGroup = class ( TWSCheckGroup ):
        published

    { TWin32WSCustomLabeledEdit }

    TWin32WSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        published

    { TWin32WSLabeledEdit }

    TWin32WSLabeledEdit = class ( TWSLabeledEdit ):
        published

    { TWin32WSCustomPanel }

    TWin32WSCustomPanel = class ( TWSCustomPanel ):
        published

    { TWin32WSPanel }

    TWin32WSPanel = class ( TWSPanel ):
        published

    { TWin32WSCustomTrayIcon }

    TWin32WSCustomTrayIcon = class ( TWSCustomTrayIcon ):
        protected
        class function AddIcon ( ATrayIcon : TCustomTrayIcon ) : Boolean
        published
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); override;
        class function ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint; override;

implementation

uses Forms , LMessages , ShellAPI

{$include win32trayicon.inc}

end.
