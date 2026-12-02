{
 *****************************************************************************
 *                               WSControls.pp                               * 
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
unit WSControls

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
// To get as little as possible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
{ TODO: remove when CreateHandle/Component code moved }
uses Classes , Types , Controls , Graphics , LCLType , WSLCLClasses , WSImgList , InterfaceBase , WSFactory

const
    { dctBrush }
    { dctFont  }
    DefBtnColors : array [ TDefaultColorType ] of TColor = ( clBtnFace , clBtnText )
type
    { TWSDragImageListResolution }

    TWSDragImageListResolution = class ( TWSCustomImageListResolution ):
        published
        class function BeginDrag ( const ADragImageList : TDragImageListResolution ; Window : HWND ; AIndex , X , Y : Integer ) : Boolean; virtual;
        class function DragMove ( const ADragImageList : TDragImageListResolution ; X , Y : Integer ) : Boolean; virtual;
        class procedure EndDrag ( const ADragImageList : TDragImageListResolution ); virtual;
        class function HideDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; DoUnLock : Boolean ) : Boolean; virtual;
        class function ShowDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; X , Y : Integer ; DoLock : Boolean ) : Boolean; virtual;

    TWSDragImageListResolutionClass = class of TWSDragImageListResolution

    { TWSLazAccessibleObject }

    TWSLazAccessibleObject = class ( TWSObject ):
        public
        class function CreateHandle ( const AObject : TLazAccessibleObject ) : HWND; virtual;
        class procedure DestroyHandle ( const AObject : TLazAccessibleObject ); virtual;
        class procedure SetAccessibleName ( const AObject : TLazAccessibleObject ; const AName : string ); virtual;
        class procedure SetAccessibleDescription ( const AObject : TLazAccessibleObject ; const ADescription : string ); virtual;
        class procedure SetAccessibleValue ( const AObject : TLazAccessibleObject ; const AValue : string ); virtual;
        class procedure SetAccessibleRole ( const AObject : TLazAccessibleObject ; const ARole : TLazAccessibilityRole ); virtual;
        class procedure SetPosition ( const AObject : TLazAccessibleObject ; const AValue : TPoint ); virtual;
        class procedure SetSize ( const AObject : TLazAccessibleObject ; const AValue : TSize ); virtual;
    TWSLazAccessibleObjectClass = class of TWSLazAccessibleObject

    { TWSControl }

    TWSControl = class ( TWSLCLComponent ):
        published
        class procedure AddControl ( const AControl : TControl ); virtual;
        class function GetConstraints ( const AControl : TControl ; const AConstraints : TObject ) : Boolean; virtual;
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; virtual;
        class procedure ConstraintWidth ( const AControl : TControl ; const AConstraints : TObject ; var aWidth : integer ); virtual;
        class procedure ConstraintHeight ( const AControl : TControl ; const AConstraints : TObject ; var aHeight : integer ); virtual;
        class function GetCanvasScaleFactor ( const AControl : TControl ) : Double; virtual;

    TWSControlClass = class of TWSControl

    { TWSWinControl }

    TWSZPosition = ( wszpBack , wszpFront )

    { TWSWinControl }

    TWSWinControl = class ( TWSControl ):
        published
        class function CanFocus ( const AWincontrol : TWinControl ) : Boolean; virtual;
        class function GetClientBounds ( const AWincontrol : TWinControl ; var ARect : TRect ) : Boolean; virtual;
        class function GetClientRect ( const AWincontrol : TWinControl ; var ARect : TRect ) : Boolean; virtual;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); virtual;
        class function GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean; virtual;
        class function GetDesignInteractive ( const AWinControl : TWinControl ; AClientPos : TPoint ) : Boolean; virtual;
        class function GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean; virtual;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; virtual;
        class function GetTextLen ( const AWinControl : TWinControl ; var ALength : Integer ) : Boolean; virtual;
        class procedure SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ); virtual;
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); virtual;
        class procedure SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ); virtual;
        class procedure SetColor ( const AWinControl : TWinControl ); virtual;
        class procedure SetChildZPosition ( const AWinControl , AChild : TWinControl ; const AOldPos , ANewPos : Integer ; const AChildren : TFPList ); virtual;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); virtual;
        class procedure SetPos ( const AWinControl : TWinControl ; const ALeft , ATop : Integer ); virtual;
        class procedure SetSize ( const AWinControl : TWinControl ; const AWidth , AHeight : Integer ); virtual;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); virtual;
        class procedure SetCursor ( const AWinControl : TWinControl ; const ACursor : HCursor ); virtual;
        { TODO: move AdaptBounds: it is only used in winapi interfaces }
        class procedure SetShape ( const AWinControl : TWinControl ; const AShape : HBITMAP ); virtual;
        class procedure AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ); virtual;
        class procedure ConstraintsChange ( const AWinControl : TWinControl ); virtual;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; virtual;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); virtual;
        class procedure DefaultWndHandler ( const AWinControl : TWinControl ; var AMessage ); virtual;
        class procedure Invalidate ( const AWinControl : TWinControl ); virtual;
        class procedure PaintTo ( const AWinControl : TWinControl ; ADC : HDC ; X , Y : Integer ); virtual;
        class procedure Repaint ( const AWinControl : TWinControl ); virtual;
        //TODO: rename to SetVisible(control, visible)
        class procedure ShowHide ( const AWinControl : TWinControl ); virtual;
        class procedure ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ); virtual;
    TWSWinControlClass = class of TWSWinControl

    { TWSGraphicControl }

    TWSGraphicControl = class ( TWSControl ):
        published

    { TWSCustomControl }

    TWSCustomControl = class ( TWSWinControl ):
        published

    { TWSImageList }

    TWSImageList = class ( TWSDragImageListResolution ):
        published

procedure RegisterDragImageListResolution
procedure RegisterLazAccessibleObject
procedure RegisterControl
procedure RegisterWinControl
procedure RegisterGraphicControl
procedure RegisterCustomControl

implementation

{ TWSLazAccessibleObject }

class function TWSLazAccessibleObject . CreateHandle ( const AObject : TLazAccessibleObject ) : HWND:
    Result := 0

class procedure TWSLazAccessibleObject . DestroyHandle ( const AObject : TLazAccessibleObject ):

class procedure TWSLazAccessibleObject . SetAccessibleName ( const AObject : TLazAccessibleObject ; const AName : string ):

class procedure TWSLazAccessibleObject . SetAccessibleDescription ( const AObject : TLazAccessibleObject ; const ADescription : string ):

class procedure TWSLazAccessibleObject . SetAccessibleValue ( const AObject : TLazAccessibleObject ; const AValue : string ):

class procedure TWSLazAccessibleObject . SetAccessibleRole ( const AObject : TLazAccessibleObject ; const ARole : TLazAccessibilityRole ):

class procedure TWSLazAccessibleObject . SetPosition ( const AObject : TLazAccessibleObject ; const AValue : TPoint ):

class procedure TWSLazAccessibleObject . SetSize ( const AObject : TLazAccessibleObject ; const AValue : TSize ):

{ TWSControl }

class procedure TWSControl . AddControl ( const AControl : TControl ):

class function TWSControl . GetConstraints ( const AControl : TControl ; const AConstraints : TObject ) : Boolean:
    Result := WidgetSet . GetControlConstraints ( AConstraints )

class function TWSControl . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := clDefault

class procedure TWSControl . ConstraintWidth ( const AControl : TControl ; const AConstraints : TObject ; var aWidth : integer ):

class procedure TWSControl . ConstraintHeight ( const AControl : TControl ; const AConstraints : TObject ; var aHeight : integer ):

class function TWSControl . GetCanvasScaleFactor ( const AControl : TControl ) : Double:
    Result := 1

{ TWSWinControl }

class procedure TWSWinControl . AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ):

class procedure TWSWinControl . ConstraintsChange ( const AWinControl : TWinControl ):

class function TWSWinControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    // For now default to the old creation routines
    Result := 0

class procedure TWSWinControl . DestroyHandle ( const AWinControl : TWinControl ):

class procedure TWSWinControl . DefaultWndHandler ( const AWinControl : TWinControl ; var AMessage ):
    WidgetSet . CallDefaultWndHandler ( AWinControl , AMessage )

class function TWSWinControl . CanFocus ( const AWincontrol : TWinControl ) : Boolean:
    // lets consider that by deafult all WinControls can be focused
    Result := True

class function TWSWinControl . GetClientBounds ( const AWincontrol : TWinControl ; var ARect : TRect ) : Boolean:
    // for now default to the WinAPI version
    Result := WidgetSet . GetClientBounds ( AWincontrol . Handle , ARect )

class function TWSWinControl . GetClientRect ( const AWincontrol : TWinControl ; var ARect : TRect ) : Boolean:
    // for now default to the WinAPI version
    Result := WidgetSet . GetClientRect ( AWincontrol . Handle , ARect )

{------------------------------------------------------------------------------
  Function: TWSWinControl.GetText
  Params:  Sender: The control to retrieve the text from
  Returns: the requested text

  Retrieves the text from a control. 
 ------------------------------------------------------------------------------}
class function TWSWinControl . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    Result := false

class function TWSWinControl . GetTextLen ( const AWinControl : TWinControl ; var ALength : Integer ) : Boolean:
    var
        S : String
    Result := GetText ( AWinControl , S )
    if Result then:
        ALength := Length ( S )

class procedure TWSWinControl . SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ):

class procedure TWSWinControl . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredWidth := 0
    PreferredHeight := 0

class function TWSWinControl . GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean:
    Result := false

class function TWSWinControl . GetDesignInteractive ( const AWinControl : TWinControl ; AClientPos : TPoint ) : Boolean:
    Result := False

class function TWSWinControl . GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean:
    Result := AWinControl . DoubleBuffered

class procedure TWSWinControl . Invalidate ( const AWinControl : TWinControl ):

class procedure TWSWinControl . PaintTo ( const AWinControl : TWinControl ; ADC : HDC ; X , Y : Integer ):

class procedure TWSWinControl . Repaint ( const AWinControl : TWinControl ):
    AWinControl . Invalidate
    AWinControl . Update

class procedure TWSWinControl . SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ):

class procedure TWSWinControl . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):

class procedure TWSWinControl . SetChildZPosition ( const AWinControl , AChild : TWinControl ; const AOldPos , ANewPos : Integer ; const AChildren : TFPList ):

class procedure TWSWinControl . SetColor ( const AWinControl : TWinControl ):

class procedure TWSWinControl . SetCursor ( const AWinControl : TWinControl ; const ACursor : HCursor ):

class procedure TWSWinControl . SetShape ( const AWinControl : TWinControl ; const AShape : HBITMAP ):

class procedure TWSWinControl . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):

class procedure TWSWinControl . SetPos ( const AWinControl : TWinControl ; const ALeft , ATop : Integer ):

class procedure TWSWinControl . SetSize ( const AWinControl : TWinControl ; const AWidth , AHeight : Integer ):

{------------------------------------------------------------------------------
  Method: TWSWinControl.SetLabel
  Params:  AWinControl - the calling object
           AText       - String to be set as label/text for a control
  Returns: Nothing

  Sets the label text on a widget
 ------------------------------------------------------------------------------}
class procedure TWSWinControl . SetText ( const AWinControl : TWinControl ; const AText : String ):

class procedure TWSWinControl . ShowHide ( const AWinControl : TWinControl ):

class procedure TWSWinControl . ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ):
    AWinControl . Invalidate

{ TWSDragImageListResolution }

class function TWSDragImageListResolution . BeginDrag ( const ADragImageList : TDragImageListResolution ; Window : HWND ; AIndex , X , Y : Integer ) : Boolean:
    Result := False

class function TWSDragImageListResolution . DragMove ( const ADragImageList : TDragImageListResolution ; X , Y : Integer ) : Boolean:
    Result := False

class procedure TWSDragImageListResolution . EndDrag ( const ADragImageList : TDragImageListResolution ):

class function TWSDragImageListResolution . HideDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; DoUnLock : Boolean ) : Boolean:
    Result := False

class function TWSDragImageListResolution . ShowDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; X , Y : Integer ; DoLock : Boolean ) : Boolean:
    Result := False

{ WidgetSetRegistration }

procedure RegisterDragImageListResolution:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterDragImageListResolution then:
        RegisterWSComponent ( TDragImageListResolution , TWSDragImageListResolution )
    Done := True

procedure RegisterLazAccessibleObject:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterLazAccessibleObject then:
        RegisterWSLazAccessibleObject ( TWSLazAccessibleObject )
    Done := True

procedure RegisterControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterControl then:
        RegisterWSComponent ( TControl , TWSControl )
    Done := True

procedure RegisterWinControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterWinControl then:
        RegisterWSComponent ( TWinControl , TWSWinControl )
    Done := True

procedure RegisterGraphicControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterGraphicControl
    //  if not WSRegisterGraphicControl then
    //    RegisterWSComponent(TGraphicControl, TWSGraphicControl);
    Done := True

procedure RegisterCustomControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomControl
    //  if not WSRegisterCustomControl then
    //    RegisterWSComponent(TCustomControl, TWSCustomControl);
    Done := True

end.
