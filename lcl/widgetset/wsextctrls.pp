{
 *****************************************************************************
 *                               WSExtCtrls.pp                               * 
 *                               -------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSExtCtrls

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

interface
////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// 1) Only class methods allowed
// 2) Class methods have to be published and virtual
// 3) To get as little as posible circles, the uses
//    clause should contain only those LCL units
//    needed for registration. WSxxx units are OK
// 4) To improve speed, register only classes in the
//    initialization section which actually
//    implement something
// 5) To enable your XXX widgetset units, look at
//    the uses clause of the XXXintf.pp
////////////////////////////////////////////////////
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
uses LCLProc , Controls , ExtCtrls , Classes , ImgList , Graphics , LResources , WSLCLClasses , WSControls , WSStdCtrls , WSFactory

type
    { TWSPage }

    TWSPage = class ( TWSCustomControl ):
        published

    { TWSNotebook }

    TWSNotebook = class ( TWSCustomControl ):
        published
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSCustomShape }

    TWSCustomShape = class ( TWSGraphicControl ):
        published

    { TWSCustomSplitter }

    TWSCustomSplitter = class ( TWSCustomControl ):
        published

    { TWSSplitter }

    TWSSplitter = class ( TWSCustomSplitter ):
        published

    { TWSPaintBox }

    TWSPaintBox = class ( TWSGraphicControl ):
        published

    { TWSCustomImage }

    TWSCustomImage = class ( TWSGraphicControl ):
        published

    { TWSImage }

    TWSImage = class ( TWSCustomImage ):
        published

    { TWSBevel }

    TWSBevel = class ( TWSGraphicControl ):
        published

    { TWSCustomRadioGroup }

    TWSCustomRadioGroup = class ( TWSCustomGroupBox ):
        published

    { TWSRadioGroup }

    TWSRadioGroup = class ( TWSCustomRadioGroup ):
        published

    { TWSCustomCheckGroup }

    TWSCustomCheckGroup = class ( TWSCustomGroupBox ):
        published

    { TWSCheckGroup }

    TWSCheckGroup = class ( TWSCustomCheckGroup ):
        published

    { TWSCustomLabeledEdit }

    TWSCustomLabeledEdit = class ( TWSCustomEdit ):
        published

    { TWSLabeledEdit }

    TWSLabeledEdit = class ( TWSCustomLabeledEdit ):
        published

    { TWSCustomPanel }

    TWSCustomPanel = class ( TWSCustomControl ):
        published
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSPanel }

    TWSPanel = class ( TWSCustomPanel ):

    { TWSCustomTrayIcon }

    TWSCustomTrayIcon = class ( TWSLCLComponent ):
        published
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; virtual;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; virtual;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); virtual;
        class function ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean; virtual;
        class function GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint; virtual;
        class function GetCanvas ( const ATrayIcon : TCustomTrayIcon ) : TCanvas; virtual;
    TWSCustomTrayIconClass = class of TWSCustomTrayIcon

    { WidgetSetRegistration }

procedure RegisterCustomShape
procedure RegisterCustomSplitter
procedure RegisterPaintBox
procedure RegisterCustomImage
procedure RegisterBevel
procedure RegisterCustomRadioGroup
procedure RegisterCustomCheckGroup
procedure RegisterCustomLabeledEdit
procedure RegisterCustomPanel
procedure RegisterCustomTrayIcon

implementation

{ TWSNotebook }

class function TWSNotebook . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := DefBtnColors [ ADefaultColorType ]

{ TWSCustomTrayIcon }

class function TWSCustomTrayIcon . Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := False

class function TWSCustomTrayIcon . Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := False

class procedure TWSCustomTrayIcon . InternalUpdate ( const ATrayIcon : TCustomTrayIcon ):

{*******************************************************************
*  TWSCustomTrayIcon.ShowBalloonHint ()
*
*  RETURNS:        False if we should use the popupnotifier to implement this method
*                  True if a platform-specific baloon is implemented
*
*******************************************************************}
class function TWSCustomTrayIcon . ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := False

class function TWSCustomTrayIcon . GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint:
    Result := Point ( 0 , 0 )

class function TWSCustomTrayIcon . GetCanvas ( const ATrayIcon : TCustomTrayIcon ) : TCanvas:
    Result := ATrayIcon . Icon . Canvas

{ WidgetSetRegistration }

procedure RegisterCustomShape:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomShape
    //  if not WSRegisterCustomShape then
    //    RegisterWSComponent(TCustomShape, TWSCustomShape);
    Done := True

procedure RegisterCustomSplitter:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomSplitter
    //  if not WSRegisterCustomSplitter then
    //    RegisterWSComponent(TCustomSplitter, TWSCustomSplitter);
    Done := True

procedure RegisterPaintBox:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterPaintBox
    //  if not WSRegisterPaintBox then
    //    RegisterWSComponent(TPaintBox, TWSPaintBox);
    Done := True

procedure RegisterCustomImage:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomImage
    //  if not WSRegisterCustomImage then
    //    RegisterWSComponent(TCustomImage, TWSCustomImage);
    Done := True

procedure RegisterBevel:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterBevel
    //  if not WSRegisterBevel then
    //    RegisterWSComponent(TBevel, TWSBevel);
    Done := True

procedure RegisterCustomRadioGroup:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomRadioGroup
    //  if not WSRegisterCustomRadioGroup then
    //    RegisterWSComponent(TCustomRadioGroup, TWSCustomRadioGroup);
    Done := True

procedure RegisterCustomCheckGroup:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomCheckGroup
    //  if not WSRegisterCustomCheckGroup then
    //    RegisterWSComponent(TCustomCheckGroup, TWSCustomCheckGroup);
    Done := True

procedure RegisterCustomLabeledEdit:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomLabeledEdit
    //  if not WSRegisterCustomLabeledEdit then
    //    RegisterWSComponent(TCustomLabeledEdit, TWSCustomLabeledEdit);
    Done := True

procedure RegisterCustomPanel:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomPanel
    RegisterPropertyToSkip ( TCustomPanel , 'VerticalAlignment' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomPanel , 'ExplicitWidth' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomPanel , 'ShowCaption' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomPanel , 'ParentBackground' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomPanel , 'BevelEdges' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomPanel , 'BevelKind' , 'VCL compatibility property' , '' )
    //  if not WSRegisterCustomPanel then
    //    RegisterWSComponent(TCustomPanel, TWSCustomPanel);
    Done := True

procedure RegisterCustomTrayIcon:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterCustomTrayIcon then:
        RegisterWSComponent ( TCustomTrayIcon , TWSCustomTrayIcon )
    Done := True

{ TWSCustomPanel }

class function TWSCustomPanel . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := DefBtnColors [ ADefaultColorType ]

end.
