{ $Id$}
{
 *****************************************************************************
 *                                WSForms.pp                                 * 
 *                                ----------                                 * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSForms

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
uses Graphics , Controls , Forms , LCLType , WSLCLClasses , WSControls , WSFactory

type
    { TWSScrollingWinControl }

    TWSScrollingWinControlClass = class of TWSScrollingWinControl
    TWSScrollingWinControl = class ( TWSWinControl ):
        published
        // procedure ScrollBy is moved to TWSWinControl.
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSScrollBox }

    TWSScrollBox = class ( TWSScrollingWinControl ):
        published

    { TWSCustomFrame }

    TWSCustomFrame = class ( TWSScrollingWinControl ):
        published

    { TWSFrame }

    TWSFrame = class ( TWSCustomFrame ):
        published

    { TWSCustomForm }

    TWSCustomForm = class ( TWSScrollingWinControl ):
        published
        class procedure CloseModal ( const ACustomForm : TCustomForm ); virtual;
        class procedure SetAllowDropFiles ( const AForm : TCustomForm ; AValue : Boolean ); virtual;
        class procedure SetAlphaBlend ( const ACustomForm : TCustomForm ; const AlphaBlend : Boolean ; const Alpha : Byte ); virtual;
        class procedure SetBorderIcons ( const AForm : TCustomForm ; const ABorderIcons : TBorderIcons ); virtual;
        class procedure SetFormBorderStyle ( const AForm : TCustomForm ; const AFormBorderStyle : TFormBorderStyle ); virtual;
        class procedure SetFormStyle ( const AForm : TCustomform ; const AFormStyle , AOldFormStyle : TFormStyle ); virtual;
        class procedure SetIcon ( const AForm : TCustomForm ; const Small , Big : HICON ); virtual;
        class procedure ShowModal ( const ACustomForm : TCustomForm ); virtual;
        class procedure SetModalResult ( const ACustomForm : TCustomForm ; ANewValue : TModalResult ); virtual;
        class procedure SetRealPopupParent ( const ACustomForm : TCustomForm ; const APopupParent : TCustomForm ); virtual;
        class procedure SetShowInTaskbar ( const AForm : TCustomForm ; const AValue : TShowInTaskbar ); virtual;
        class procedure SetZPosition ( const AWinControl : TWinControl ; const APosition : TWSZPosition ); virtual;
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;
        {mdi support}
        class function GetDefaultDoubleBuffered : Boolean; virtual;
        class function ActiveMDIChild ( const AForm : TCustomForm ) : TCustomForm; virtual;
        class function Cascade ( const AForm : TCustomForm ) : Boolean; virtual;
        class function GetClientHandle ( const AForm : TCustomForm ) : HWND; virtual;
        class function GetMDIChildren ( const AForm : TCustomForm ; AIndex : Integer ) : TCustomForm; virtual;
        class function Next ( const AForm : TCustomForm ) : Boolean; virtual;
        class function Previous ( const AForm : TCustomForm ) : Boolean; virtual;
        class function Tile ( const AForm : TCustomForm ) : Boolean; virtual;
        class function ArrangeIcons ( const AForm : TCustomForm ) : Boolean; virtual;
        class function MDIChildCount ( const AForm : TCustomForm ) : Integer; virtual;
    TWSCustomFormClass = class of TWSCustomForm

    { TWSForm }

    TWSForm = class ( TWSCustomForm ):
        published

    { TWSHintWindow }

    TWSHintWindow = class ( TWSCustomForm ):
        published

    { TWSScreen }

    TWSScreen = class ( TWSLCLComponent ):
        published

    { TWSApplicationProperties }

    TWSApplicationProperties = class ( TWSLCLComponent ):
        published

    { WidgetSetRegistration }

procedure RegisterScrollingWinControl
procedure RegisterScrollBox
procedure RegisterCustomFrame
procedure RegisterCustomForm
procedure RegisterHintWindow

implementation

{ TWSScrollingWinControl }

class function TWSScrollingWinControl . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    const
        { dctBrush }
        { dctFont  }
        DefColors : array [ TDefaultColorType ] of TColor = ( clForm , clBtnText )
    Result := DefColors [ ADefaultColorType ]

{ TWSCustomForm }

class procedure TWSCustomForm . CloseModal ( const ACustomForm : TCustomForm ):

class procedure TWSCustomForm . SetAllowDropFiles ( const AForm : TCustomForm ; AValue : Boolean ):

class procedure TWSCustomForm . SetBorderIcons ( const AForm : TCustomForm ; const ABorderIcons : TBorderIcons ):

class procedure TWSCustomForm . SetFormBorderStyle ( const AForm : TCustomForm ; const AFormBorderStyle : TFormBorderStyle ):
    // will be done in interface override

class procedure TWSCustomForm . SetFormStyle ( const AForm : TCustomform ; const AFormStyle , AOldFormStyle : TFormStyle ):

class procedure TWSCustomForm . SetIcon ( const AForm : TCustomForm ; const Small , Big : HICON ):

class procedure TWSCustomForm . SetShowInTaskbar ( const AForm : TCustomForm ; const AValue : TShowInTaskbar ):

class procedure TWSCustomForm . SetZPosition ( const AWinControl : TWinControl ; const APosition : TWSZPosition ):

class function TWSCustomForm . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    const
        { dctBrush }
        { dctFont  }
        DefColors : array [ TDefaultColorType ] of TColor = ( clForm , clBtnText )
    Result := DefColors [ ADefaultColorType ]

class function TWSCustomForm . GetDefaultDoubleBuffered : Boolean:
    Result := False

class procedure TWSCustomForm . ShowModal ( const ACustomForm : TCustomForm ):

// This needs implementing only if the TWSCustomForm.ShowModal implementation
// is fully blocking (which it shouldn't be ideally)
class procedure TWSCustomForm . SetModalResult ( const ACustomForm : TCustomForm ; ANewValue : TModalResult ):

class procedure TWSCustomForm . SetRealPopupParent ( const ACustomForm : TCustomForm ; const APopupParent : TCustomForm ):

class procedure TWSCustomForm . SetAlphaBlend ( const ACustomForm : TCustomForm ; const AlphaBlend : Boolean ; const Alpha : Byte ):

{ mdi support }

class function TWSCustomForm . ActiveMDIChild ( const AForm : TCustomForm ) : TCustomForm:
    Result := nil

class function TWSCustomForm . Cascade ( const AForm : TCustomForm ) : Boolean:
    Result := False

class function TWSCustomForm . GetClientHandle ( const AForm : TCustomForm ) : HWND:
    Result := 0

class function TWSCustomForm . GetMDIChildren ( const AForm : TCustomForm ; AIndex : Integer ) : TCustomForm:
    Result := nil

class function TWSCustomForm . MDIChildCount ( const AForm : TCustomForm ) : Integer:
    Result := 0

class function TWSCustomForm . Next ( const AForm : TCustomForm ) : Boolean:
    Result := False

class function TWSCustomForm . Previous ( const AForm : TCustomForm ) : Boolean:
    Result := False

class function TWSCustomForm . ArrangeIcons ( const AForm : TCustomForm ) : Boolean:
    Result := False

class function TWSCustomForm . Tile ( const AForm : TCustomForm ) : Boolean:
    Result := False

{ WidgetSetRegistration }

procedure RegisterScrollingWinControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterScrollingWinControl
    //  if not WSRegisterScrollingWinControl then
    //    RegisterWSComponent(TScrollingWinControl, TWSScrollingWinControl);
    Done := True

procedure RegisterScrollBox:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterScrollBox
    //  if not WSRegisterScrollBox then
    //    RegisterWSComponent(TScrollBox, TWSScrollBox);
    Done := True

procedure RegisterCustomFrame:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomFrame
    //  if not WSRegisterCustomFrame then
    //    RegisterWSComponent(TCustomFrame, TWSCustomFrame);
    Done := True

procedure RegisterCustomForm:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomForm
    //  if not WSRegisterCustomForm then
    //    RegisterWSComponent(TCustomForm, TWSCustomForm);
    Done := True

procedure RegisterHintWindow:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterHintWindow
    //  if not WSRegisterHintWindow then
    //    RegisterWSComponent(THintWindow, TWSHintWindow);
    Done := True

end.
