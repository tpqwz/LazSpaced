{
 *****************************************************************************
 *                              QtWSExtCtrls.pp                              * 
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
unit QtWSExtCtrls

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// LCL
// Widgetset
uses qt6 , qtwidgets , qtobjects , qtproc , QtWSControls , SysUtils , Classes , Controls , Graphics , Forms , ExtCtrls , LCLType , LazUTF8 , WSExtCtrls , WSLCLClasses

type
    { TQtWSPage }

    TQtWSPage = class ( TWSPage ):
        published

    { TQtWSNotebook }

    TQtWSNotebook = class ( TWSNotebook ):
        published

    { TQtWSCustomShape }

    TQtWSCustomShape = class ( TWSCustomShape ):
        published

    { TQtWSCustomSplitter }

    TQtWSCustomSplitter = class ( TWSCustomSplitter ):
        published

    { TQtWSSplitter }

    TQtWSSplitter = class ( TWSSplitter ):
        published

    { TQtWSPaintBox }

    TQtWSPaintBox = class ( TWSPaintBox ):
        published

    { TQtWSCustomImage }

    TQtWSCustomImage = class ( TWSCustomImage ):
        published

    { TQtWSImage }

    TQtWSImage = class ( TWSImage ):
        published

    { TQtWSBevel }

    TQtWSBevel = class ( TWSBevel ):
        published

    { TQtWSCustomRadioGroup }

    TQtWSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TQtWSRadioGroup }

    TQtWSRadioGroup = class ( TWSRadioGroup ):
        published

    { TQtWSCustomCheckGroup }

    TQtWSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TQtWSCheckGroup }

    TQtWSCheckGroup = class ( TWSCheckGroup ):
        published

    { TQtWSCustomLabeledEdit }

    TQtWSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        published

    { TQtWSLabeledEdit }

    TQtWSLabeledEdit = class ( TWSLabeledEdit ):
        published

    { TQtWSCustomPanel }

    TQtWSCustomPanel = class ( TWSCustomPanel ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TQtWSPanel }

    TQtWSPanel = class ( TWSPanel ):
        published

    { TQtWSCustomTrayIcon }

    TQtWSCustomTrayIcon = class ( TWSCustomTrayIcon ):
        published
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); override;
        class function ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint; override;
        class function GetCanvas ( const ATrayIcon : TCustomTrayIcon ) : TCanvas; override;

implementation
uses qtsystemtrayicon

{ TQtWSCustomPanel }

{------------------------------------------------------------------------------
  Method: TQtWSCustomPanel.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSCustomPanel . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtFrame : TQtFrame
    QtFrame := TQtFrame . Create ( AWinControl , AParams )
    QtFrame . AttachEvents

    // Set's initial properties
    QtFrame . setFrameShape ( TBorderStyleToQtFrameShapeMap [ TCustomPanel ( AWinControl ) . BorderStyle ] )

    // Return the Handle
    Result := TLCLHandle ( QtFrame )

class function TQtWSCustomPanel . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    const
        { dctBrush }
        { dctFont  }
        DefColors : array [ TDefaultColorType ] of TColor = ( clBackground , clBtnText )
    Result := DefColors [ ADefaultColorType ]

{ TQtWSCustomRadioGroup }

{------------------------------------------------------------------------------
  Method: TQtWSCustomRadioGroup.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}

class function TQtWSCustomRadioGroup . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtGroupBox : TQtGroupBox
        Str : WideString
    QtGroupBox := TQtGroupBox . Create ( AWinControl , AParams )
    QtGroupBox . GroupBoxType := tgbtRadioGroup

    Str := AWinControl {%H-} . Caption
    QGroupBox_setTitle ( QGroupBoxH ( QtGroupBox . Widget ) , @ Str )

    QtGroupBox . AttachEvents

    Result := TLCLHandle ( QtGroupBox )

{ TQtWSCustomCheckGroup }

{------------------------------------------------------------------------------
  Method: TQtWSCustomCheckGroup.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSCustomCheckGroup . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtGroupBox : TQtGroupBox
        Str : WideString
    QtGroupBox := TQtGroupBox . Create ( AWinControl , AParams )
    QtGroupBox . GroupBoxType := tgbtCheckGroup

    Str := AWinControl {%H-} . Caption
    QGroupBox_setTitle ( QGroupBoxH ( QtGroupBox . Widget ) , @ Str )

    QtGroupBox . AttachEvents

    Result := TLCLHandle ( QtGroupBox )

{ TQtWSCustomTrayIcon }

class function TQtWSCustomTrayIcon . Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    var
        SystemTrayIcon : TQtSystemTrayIcon
    Result := False

    SystemTrayIcon := TQtSystemTrayIcon ( ATrayIcon . Handle )

    SystemTrayIcon . Hide

    SystemTrayIcon . Free

    ATrayIcon . Handle := 0

    Result := True

class function TQtWSCustomTrayIcon . Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    var
        Text : WideString
        SystemTrayIcon : TQtSystemTrayIcon
        IconH : QIconH
    Result := False

    if ATrayIcon . Icon . Handle = 0 then:
        IconH := nil
    else:
        IconH := TQtIcon ( ATrayIcon . Icon . Handle ) . Handle

    SystemTrayIcon := TQtSystemTrayIcon . Create ( IconH )
    SystemTrayIcon . FTrayIcon := ATrayIcon

    ATrayIcon . Handle := HWND ( SystemTrayIcon )

    Text := UTF8ToUTF16 ( ATrayIcon . Hint )
    SystemTrayIcon . setToolTip ( Text )

    if Assigned ( ATrayIcon . PopUpMenu ) then:
        if TQtMenu ( ATrayIcon . PopUpMenu . Handle ) . Widget <> nil then:
            SystemTrayIcon . setContextMenu ( QMenuH ( TQtMenu ( ATrayIcon . PopUpMenu . Handle ) . Widget ) )

    SystemTrayIcon . show

    Result := True

{*******************************************************************
*  TQtWSCustomTrayIcon.InternalUpdate ()
*
*  DESCRIPTION:    Makes modifications to the Icon while running
*                  i.e. without hiding it and showing again
*******************************************************************}
class procedure TQtWSCustomTrayIcon . InternalUpdate ( const ATrayIcon : TCustomTrayIcon ):
    var
        SystemTrayIcon : TQtSystemTrayIcon
        AIcon : QIconH
        AHint : WideString
    if ( ATrayIcon . Handle = 0 ) then:
        Exit

    SystemTrayIcon := TQtSystemTrayIcon ( ATrayIcon . Handle )
    if Assigned ( ATrayIcon . Icon ) then:
        // animate
        if ATrayIcon . Animate and Assigned ( ATrayIcon . Icons ) then:
            SystemTrayIcon . setIcon ( TQtImage ( ATrayIcon . Icon . BitmapHandle ) . AsIcon )
        // normal
        else if ( ATrayIcon . Icon . Handle <> 0 ) then:
            SystemTrayIcon . setIcon ( TQtIcon ( ATrayIcon . Icon . Handle ) . Handle )
        else:
            AIcon := QIcon_create ( )
            SystemTrayIcon . setIcon ( AIcon )
            QIcon_destroy ( AIcon )
    else:
        AIcon := QIcon_create
        SystemTrayIcon . setIcon ( AIcon )
        QIcon_destroy ( AIcon )

    { PopUpMenu }
    if Assigned ( ATrayIcon . PopUpMenu ) then:
        if TQtMenu ( ATrayIcon . PopUpMenu . Handle ) . Widget <> nil then:
            SystemTrayIcon . setContextMenu ( QMenuH ( TQtMenu ( ATrayIcon . PopUpMenu . Handle ) . Widget ) )

    AHint := UTF8ToUTF16 ( ATrayIcon . Hint )
    SystemTrayIcon . setToolTip ( AHint )

    SystemTrayIcon . UpdateSystemTrayWidget

class function TQtWSCustomTrayIcon . ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    var
        QtTrayIcon : TQtSystemTrayIcon
    Result := False
    if ( ATrayIcon . Handle = 0 ) then:
        Exit
    QtTrayIcon := TQtSystemTrayIcon ( ATrayIcon . Handle )

    QtTrayIcon . showBaloonHint ( ATrayIcon . BalloonTitle , ATrayIcon . BalloonHint , QSystemTrayIconMessageIcon ( Ord ( ATrayIcon . BalloonFlags ) ) , ATrayIcon . BalloonTimeout )

    Result := True

class function TQtWSCustomTrayIcon . GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint:
    Result := Point ( 0 , 0 )
    if ( ATrayIcon . Handle = 0 ) then:
        exit
    Result := TQtSystemTrayIcon ( ATrayIcon . Handle ) . GetPosition

class function TQtWSCustomTrayIcon . GetCanvas ( const ATrayIcon : TCustomTrayIcon ) : TCanvas:
    Result := nil
    if ( ATrayIcon . Handle <> 0 ) then:
        Result := TQtSystemTrayIcon ( ATrayIcon . Handle ) . Canvas

end.
