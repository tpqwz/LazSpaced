{ $Id: FpGuiwsforms.pp 5319 2004-03-17 20:11:29Z marc $}
{
 *****************************************************************************
 *                               FpGuiWSForms.pp                                * 
 *                               ------------                                * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit FpGuiWSForms

{$mode objfpc}
{$H+}

interface

// Bindings
// LCL
// Widgetset
uses fpg_base , fpg_main , fpg_form , fpguiwsprivate , fpguiproc , Classes , Forms , LCLType , Controls , Graphics , WSForms , WSLCLClasses

type

    { TFpGuiWSScrollingWinControl }

    TFpGuiWSScrollingWinControl = class ( TWSScrollingWinControl ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetColor ( const AWinControl : TWinControl ); override;

    { TFpGuiWSScrollBox }

    TFpGuiWSScrollBox = class ( TWSScrollBox ):
        private
        protected
        public

    { TFpGuiWSCustomFrame }

    TFpGuiWSCustomFrame = class ( TWSCustomFrame ):
        private
        protected
        public

    { TFpGuiWSFrame }

    TFpGuiWSFrame = class ( TWSFrame ):
        private
        protected
        public

    { TFpGuiWSCustomForm }

    TFpGuiWSCustomForm = class ( TWSCustomForm ):
        private
        protected
        published
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure SetFormBorderStyle ( const AForm : Forms . TCustomForm ; const AFormBorderStyle : TFormBorderStyle ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class procedure SetColor ( const AWinControl : TWinControl ); override;
        class procedure Repaint ( const AWinControl : TWinControl ); override;
        class procedure ShowModal ( const ACustomForm : TCustomForm ); override;
        class procedure SetModalResult ( const ACustomForm : TCustomForm ; ANewValue : TModalResult ); override;

    { TFpGuiWSForm }

    TFpGuiWSForm = class ( TWSForm ):
        private
        protected
        public

    { TFpGuiWSHintWindow }

    TFpGuiWSHintWindow = class ( TWSHintWindow ):
        private
        protected
        public

    { TFpGuiWSScreen }

    TFpGuiWSScreen = class ( TWSScreen ):
        private
        protected
        public

    { TFpGuiWSApplicationProperties }

    TFpGuiWSApplicationProperties = class ( TWSApplicationProperties ):
        private
        protected
        public

implementation

{ TFpGuiWSScrollingWinControl }

class function TFpGuiWSScrollingWinControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        FPForm : TFPGUIPrivateScrollingWinControl
    {$ifdef VerboseFPGUIIntf}
    WriteLn ( Self . ClassName , '.CreateHandle ' , AWinControl . Name )
    {$endif}

    FPForm := TFPGUIPrivateScrollingWinControl . Create ( AWinControl , AParams )
    Result := TLCLHandle ( FPForm )

class procedure TFpGuiWSScrollingWinControl . SetColor ( const AWinControl : TWinControl ):
    var
        FPForm : TFPGUIPrivateScrollingWinControl
    FPForm := TFPGUIPrivateScrollingWinControl ( AWinControl . Handle )
    FPForm . ScrollFrame . ContentFrame . BackgroundColor := TColorToTfpgColor ( AWinControl . Color )
    Inherited

{ TFpGuiWSCustomForm }

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomForm.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TFpGuiWSCustomForm . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        FPForm : TFPGUIPrivateWindow
    {$ifdef VerboseFPGUIIntf}
    WriteLn ( Self . ClassName , '.CreateHandle ' , AWinControl . Name )
    {$endif}

    FPForm := TFPGUIPrivateWindow . Create ( AWinControl , AParams )
    FPForm . SetFormBorderStyle ( TForm ( AWinControl ) . BorderStyle )

    { This fixes the AV error when trying to use TLabel components }
    TfpgForm ( FPForm . Widget ) . Show

    Result := TLCLHandle ( FPForm )

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomForm.DestroyHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TFpGuiWSCustomForm . DestroyHandle ( const AWinControl : TWinControl ):
    {$ifdef VerboseFPGUIIntf}
    WriteLn ( Self . ClassName , '.DestroyHandle ' , AWinControl . Name )
    {$endif}

    TFPGUIPrivateWindow ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomForm.GetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TFpGuiWSCustomForm . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    var
        FPForm : TFPGUIPrivateWindow
    Result := True
    FPForm := TFPGUIPrivateWindow ( AWinControl . Handle )
    AText := FPForm . GetText

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomForm.SetFormBorderStyle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TFpGuiWSCustomForm . SetFormBorderStyle ( const AForm : Forms . TCustomForm ; const AFormBorderStyle : TFormBorderStyle ):
    var
        FPForm : TFPGUIPrivateWindow
    FPForm := TFPGUIPrivateWindow ( AForm . Handle )
    FPForm . SetFormBorderStyle ( AFormBorderStyle )

class procedure TFpGuiWSCustomForm . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    var
        FPForm : TFPGUIPrivateWindow
    FPForm := TFPGUIPrivateWindow ( AWinControl . Handle )
    FPForm . Font := AFont

class procedure TFpGuiWSCustomForm . ShowHide ( const AWinControl : TWinControl ):
    var
        FPForm : TfpgForm
        AForm : TCustomForm
    FPForm := TFPGUIPrivateWindow ( AWincontrol . Handle ) . Form
    AForm := TCustomForm ( AWinControl )
    if AWinControl . Visible then:
        if not FPForm . Visible then:
            if ( fsModal in AForm . FormState ) and AForm . HandleObjectShouldBeVisible then:
                FPForm . ShowModal
            else:
                FPForm . Show
    else:
        if FPForm . Visible then:
            FPForm . Hide
    if AWinControl . Visible then:
        Invalidate ( AWinControl )

class procedure TFpGuiWSCustomForm . SetColor ( const AWinControl : TWinControl ):
    var
        FPForm : TFPGUIPrivateWindow
    FPForm := TFPGUIPrivateWindow ( AWinControl . Handle )
    FPForm . Widget . BackgroundColor := TColorToTfpgColor ( AWinControl . Color )

class procedure TFpGuiWSCustomForm . Repaint ( const AWinControl : TWinControl ):
    var
        FPForm : TFPGUIPrivateWindow
    FPForm := TFPGUIPrivateWindow ( AWinControl . Handle )
    FPForm . Paint

class procedure TFpGuiWSCustomForm . ShowModal ( const ACustomForm : TCustomForm ):
    // Modal is handled in ShowHide to avoid double show (flicker).
    (*
  FPForm := TFPGUIPrivateWindow(ACustomForm.Handle);
  TfpgForm(FPForm.Widget).ShowModal;
  *)

class procedure TFpGuiWSCustomForm . SetModalResult ( const ACustomForm : TCustomForm ; ANewValue : TModalResult ):
    var
        FPForm : TFPGUIPrivateWindow
    FPForm := TFPGUIPrivateWindow ( ACustomForm . Handle )
    case ANewValue of:
        Controls . mrOK:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrOK
        Controls . mrCancel:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrCancel
        Controls . mrAbort:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrAbort
        Controls . mrRetry:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrRetry
        Controls . mrIgnore:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrIgnore
        Controls . mrYes:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrYes
        Controls . mrNo:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrNo
        Controls . mrAll:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrAll
        Controls . mrNoToAll:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrNoToAll
        Controls . mrYesToAll:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrYesToAll
        Controls . mrClose:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrCancel
        Controls . mrNone:
            TfpgForm ( FPForm . Widget ) . ModalResult := TfpgModalResult . mrNone

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomForm.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TFpGuiWSCustomForm . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        FPForm : TFPGUIPrivateWindow
    FPForm := TFPGUIPrivateWindow ( AWincontrol . Handle )
    FPForm . SetText ( AText )

end.
