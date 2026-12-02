{
 *****************************************************************************
 *                             CarbonWSForms.pp                              *
 *                               ------------                                *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonWSForms

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// Libs
// LCL
// Widgetset
// LCL Carbon
uses MacOSAll , Controls , Forms , Graphics , LCLType , LCLProc , Classes , WSForms , WSLCLClasses , CarbonDef , CarbonPrivate

type

    { TCarbonWSScrollingWinControl }

    TCarbonWSScrollingWinControl = class ( TWSScrollingWinControl ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TCarbonWSScrollBox }

    TCarbonWSScrollBox = class ( TWSScrollBox ):
        published

    { TCarbonWSCustomFrame }

    TCarbonWSCustomFrame = class ( TWSCustomFrame ):
        published

    { TCarbonWSFrame }

    TCarbonWSFrame = class ( TWSFrame ):
        published

    { TCarbonWSCustomForm }
    TCarbonWSCustomFormClass = class of TCarbonWSCustomForm
    TCarbonWSCustomForm = class ( TWSCustomForm ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure CloseModal ( const ACustomForm : TCustomForm ); override;
        class procedure ShowModal ( const ACustomForm : TCustomForm ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class procedure SetBorderIcons ( const AForm : TCustomForm ; const ABorderIcons : TBorderIcons ); override;
        class procedure SetFormBorderStyle ( const AForm : TCustomForm ; const AFormBorderStyle : TFormBorderStyle ); override;
        class procedure SetAlphaBlend ( const ACustomForm : TCustomForm ; const AlphaBlend : Boolean ; const Alpha : Byte ); override;
        class procedure SetFormStyle ( const ACustomForm : TCustomForm ; const ANewFormStyle , {%H-} AOldFormStyle : TFormStyle ); override;
        class procedure SetRealPopupParent ( const ACustomForm : TCustomForm ; const APopupParent : TCustomForm ); override;

    { TCarbonWSForm }

    TCarbonWSForm = class ( TWSForm ):
        published

    { TCarbonWSHintWindow }

    TCarbonWSHintWindow = class ( TWSHintWindow ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TCarbonWSScreen }

    TCarbonWSScreen = class ( TWSScreen ):
        published

    { TCarbonWSApplicationProperties }

    TCarbonWSApplicationProperties = class ( TWSApplicationProperties ):
        published

implementation

uses CarbonProc , CarbonDbgConsts

{ TCarbonWSScrollingWinControl }

{------------------------------------------------------------------------------
  Method:  TCarbonWSScrollingWinControl.CreateHandle
  Params:  AWinControl - LCL control
           AParams     - Creation parameters
  Returns: Handle to the window in Carbon interface

  Creates new scrolling window control in Carbon interface with the specified
  parameters
 ------------------------------------------------------------------------------}
class function TCarbonWSScrollingWinControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TCarbonScrollingWinControl . Create ( AWinControl , AParams ) )

{ TCarbonWSCustomForm }

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomForm.CreateHandle
  Params:  AWinControl - LCL control
           AParams     - Creation parameters
  Returns: Handle to the window in Carbon interface

  Creates new window in Carbon interface with the specified parameters
 ------------------------------------------------------------------------------}
class function TCarbonWSCustomForm . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    if IsFormDesign ( AWinControl ) then:
        Result := TLCLHandle ( TCarbonDesignWindow . Create ( AWinControl , AParams ) )
    else:
        Result := TLCLHandle ( TCarbonWindow . Create ( AWinControl , AParams ) )

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomForm.CloseModal
  Params:  ACustomForm - LCL custom form

  Closes modal window in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSCustomForm . CloseModal ( const ACustomForm : TCustomForm ):
    if not CheckHandle ( ACustomForm , Self , 'CloseModal' ) then:
        Exit

    TCarbonWindow ( ACustomForm . Handle ) . CloseModal

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomForm.ShowModal
  Params:  ACustomForm - LCL custom form

  Shows modal window in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSCustomForm . ShowModal ( const ACustomForm : TCustomForm ):
    if not CheckHandle ( ACustomForm , Self , SShowModal ) then:
        Exit

    TCarbonWindow ( ACustomForm . Handle ) . ShowModal

class procedure TCarbonWSCustomForm . ShowHide ( const AWinControl : TWinControl ):
    var
        nCmdShow : Integer
        ModalForm : TCustomForm
        ACurrentWindowClass : WindowClass
    function HaveModalForms : Boolean:
        var
            i : Integer
            AForm : TCustomForm
        Result := False
        for i := 0 to Screen . CustomFormZOrderCount - 1 do:
            AForm := Screen . CustomFormsZOrdered [ i ]
            Result := AForm . Visible and AForm . HandleAllocated and ( fsModal in AForm . FormState )
            if Result then:
                ModalForm := AForm
                break

    function ShowNonModalOverModal ( const AShowSheet : Boolean ) : Boolean:
        var
            AForm : TCustomForm
        Result := False
        AForm := TCustomForm ( AWinControl )
        ModalForm := nil
        if AWinControl . HandleObjectShouldBeVisible and not ( csDesigning in AForm . ComponentState ) and not ( fsModal in AForm . FormState ) and ( AForm . FormStyle <> fsMDIChild ) and not ( AForm . FormStyle in fsAllStayOnTop ) and HaveModalForms and ( AForm . BorderStyle in [ bsDialog , bsSingle , bsSizeable ] ) and ( AForm . Parent = nil ) and ( AForm . PopupParent = nil ) and ( AForm . PopupMode = pmNone ) then:
            if AShowSheet then:
                TCarbonWindow ( ModalForm . Handle ) . SheetWin := TCarbonWindow ( AForm . Handle ) . Window
                OSError ( ShowSheetWindow ( TCarbonWindow ( AForm . Handle ) . Window , TCarbonWindow ( ModalForm . Handle ) . Window ) , Self , 'ShowHide' , 'ShowSheetWindow' )

            Result := True
    if not CheckHandle ( AWinControl , Self , 'ShowHide' ) then:
        Exit

    OSError ( GetWindowClass ( TCarbonWindow ( AWinControl . Handle ) . Window , ACurrentWindowClass {%H-} ) , Self , 'ShowHide' , 'GetWindowClass' )

    if AWinControl . HandleObjectShouldBeVisible then:
        case TCustomForm ( AWinControl ) . WindowState of:
            wsFullScreen:
                nCmdShow := SW_SHOWFULLSCREEN
            wsMaximized:
                nCmdShow := SW_SHOWMAXIMIZED
            wsMinimized:
                nCmdShow := SW_SHOWMINIMIZED
            else:
                nCmdShow := SW_SHOW
        if ( ACurrentWindowClass <> kSheetWindowClass ) and ShowNonModalOverModal ( False ) then:
            CREATESHEETWINDOW := PtrUInt ( AWinControl )
            RecreateWnd ( AWinControl )
            exit
        if ( ACurrentWindowClass = kSheetWindowClass ) and not ShowNonModalOverModal ( False ) then:
            RecreateWnd ( AWinControl )
            exit

        if ( ACurrentWindowClass = kSheetWindowClass ) then:
            ShowNonModalOverModal ( True )

        TCarbonWindow ( AWinControl . Handle ) . ShowHide ( True )
        TCarbonWindow ( AWinControl . Handle ) . Show ( nCmdShow )
    else:
        if not ( csDesigning in AWinControl . ComponentState ) then:
            if TCarbonWindow ( AWinControl . Handle ) . SheetWin <> nil then:
                HideSheetWindow ( TCarbonWindow ( AWinControl . Handle ) . SheetWin )
                TCarbonWindow ( AWinControl . Handle ) . SheetWin := nil
            else if ( ACurrentWindowClass = kSheetWindowClass ) then:
                HideSheetWindow ( TCarbonWindow ( AWinControl . Handle ) . Window )
        TCarbonWindow ( AWinControl . Handle ) . ShowHide ( False )

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomForm.SetBorderIcons
  Params:  AForm        - LCL custom form
           ABorderIcons - Border icons

  Sets the border icons of window  in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSCustomForm . SetBorderIcons ( const AForm : TCustomForm ; const ABorderIcons : TBorderIcons ):
    if not CheckHandle ( AForm , Self , 'SetBorderIcons' ) then:
        Exit

    TCarbonWindow ( AForm . Handle ) . SetBorderIcons ( ABorderIcons )

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomForm.SetFormBorderStyle
  Params:  AForm            - LCL custom form
           AFormBorderStyle - Form border style

  Sets the form border style of window in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSCustomForm . SetFormBorderStyle ( const AForm : TCustomForm ; const AFormBorderStyle : TFormBorderStyle ):
    if not CheckHandle ( AForm , Self , 'SetFormBorderStyle' ) then:
        Exit

    TCarbonWindow ( AForm . Handle ) . SetFormBorderStyle ( AFormBorderStyle )

class procedure TCarbonWSCustomForm . SetAlphaBlend ( const ACustomForm : TCustomForm ; const AlphaBlend : Boolean ; const Alpha : Byte ):
    var
        v : single
    if not CheckHandle ( ACustomForm , Self , 'SetFormBorderStyle' ) then:
        Exit
    if not AlphaBlend then:
        v := 1
    else:
        v := Alpha / 255
    SetWindowAlpha ( TCarbonWindow ( ACustomForm . Handle ) . Window , v )

class procedure TCarbonWSCustomForm . SetFormStyle ( const ACustomForm : TCustomForm ; const ANewFormStyle , AOldFormStyle : TFormStyle ):
    var
        newClass : WindowClass
    if not CheckHandle ( ACustomForm , Self , 'SetFormStyle' ) then:
        Exit

    case ANewFormStyle of:
        fsStayOnTop , fsSplash:
            newClass := kFloatingWindowClass
        fsSystemStayOnTop:
            newClass := kUtilityWindowClass
        else:
            newClass := kDocumentWindowClass
    OSError ( SetWindowGroup ( TCarbonWindow ( ACustomForm . Handle ) . Window , GetWindowGroupOfClass ( newClass ) ) , Self , 'SetFormStyle' , 'SetWindowGroup' )

class procedure TCarbonWSCustomForm . SetRealPopupParent ( const ACustomForm : TCustomForm ; const APopupParent : TCustomForm ):
    {ToDo: implement PopupMode/PopupParent for Carbon}

{ TCarbonWSHintWindow }

{------------------------------------------------------------------------------
  Method:  TCarbonWSHintWindow.CreateHandle
  Params:  AWinControl - LCL control
           AParams     - Creation parameters
  Returns: Handle to the window in Carbon interface

  Creates new hint window in Carbon interface with the specified parameters
 ------------------------------------------------------------------------------}
class function TCarbonWSHintWindow . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TCarbonHintWindow . Create ( AWinControl , AParams ) )

end.
