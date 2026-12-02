{
 *****************************************************************************
 *                               MUIWSForms.pp                                *
 *                               ------------                                *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
 *                                                                           *
 *  This file is part of the Lazarus Component Library (LCL)                 *
 *                                                                           *
 *  See the file COPYING.LCL, included in this distribution,                 *
 *  for details about the copyright.                                         *
 *                                                                           *
 *  This program is distributed in the hope that it will be useful,          *
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of           *
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.                     *
 *                                                                           *
 *****************************************************************************
}
unit MUIWSForms

{$mode objfpc}
{$H+}

interface

// LCL
// Widgetset
uses sysutils , Intuition , exec , utility , MUIBaseUnit , MuiFormsUnit , Mui , Classes , Forms , LCLType , Controls , Graphics , tagsparamshelper , WSForms , WSLCLClasses

type

    { TMUIWSScrollingWinControl }

    TMUIWSScrollingWinControl = class ( TWSScrollingWinControl ):
        private
        protected
        public

    { TMUIWSScrollBox }

    TMUIWSScrollBox = class ( TWSScrollBox ):
        private
        protected
        public

    { TMUIWSCustomFrame }

    TMUIWSCustomFrame = class ( TWSCustomFrame ):
        private
        protected
        public

    { TMUIWSFrame }

    TMUIWSFrame = class ( TWSFrame ):
        private
        protected
        public

    { TMUIWSCustomForm }

    TMUIWSCustomForm = class ( TWSCustomForm ):
        private
        protected
        published
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure SetFormBorderStyle ( const AForm : Forms . TCustomForm ; const AFormBorderStyle : TFormBorderStyle ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure SetPos ( const AWinControl : TWinControl ; const ALeft , ATop : Integer ); override;
        class procedure SetSize ( const AWinControl : TWinControl ; const AWidth , AHeight : Integer ); override;
        class procedure ShowHide ( const AWinControl : TWincontrol ); override;

    { TMUIWSForm }

    TMUIWSForm = class ( TWSForm ):
        private
        protected
        public

    { TMUIWSHintWindow }

    TMUIWSHintWindow = class ( TWSHintWindow ):
        private
        protected
        public

    { TMUIWSScreen }

    TMUIWSScreen = class ( TWSScreen ):
        private
        protected
        public

    { TMUIWSApplicationProperties }

    TMUIWSApplicationProperties = class ( TWSApplicationProperties ):
        private
        protected
        public

implementation

{ TMUIWSCustomForm }

{------------------------------------------------------------------------------
  Method: TMUIWSCustomForm.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TMUIWSCustomForm . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MUIForm : TMuiWindow
        TagList : TATagList
        Sizeable : Boolean
    //writeln('--> Create Form');
    Sizeable := True
    case TCustomForm ( AWincontrol ) . BorderStyle of:
        bsNone:
            Sizeable := False
            TagList . AddTags ( [ MUIA_Window_Borderless , TagTrue ] )
        bsDialog:
            TagList . AddTags ( [ MUIA_Window_CloseGadget , TagTrue , MUIA_Window_SizeRight , TagFalse , MUIA_Window_SizeGadget , TagFalse ] )
            Sizeable := False
        bsSingle:
            TagList . AddTags ( [ MUIA_Window_SizeRight , TagFalse ] )
        bsToolWindow:
            TagList . AddTags ( [ MUIA_Window_SizeRight , TagFalse ] )
            Sizeable := False
        bsSizeToolWin:
            TagList . AddTags ( [ MUIA_Window_SizeRight , TagFalse ] )
    TagList . AddTags ( [ MUIA_Window_LeftEdge , AParams . X , MUIA_Window_TopEdge , AParams . Y , MUIA_Window_Width , AParams . Width , MUIA_Window_Height , AParams . Height ] )
    MuiForm := TMuiWindow . Create ( TagList )
    MuiForm . Sizeable := Sizeable
    With Muiform do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Caption := TCustomForm ( AWinControl ) . Caption
    Result := TLCLHandle ( MuiForm )

{------------------------------------------------------------------------------
  Method: TMUIWSCustomForm.DestroyHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TMUIWSCustomForm . DestroyHandle ( const AWinControl : TWinControl ):
    //Writeln('<-- Destroy Form');
    TMuiWindow ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

{------------------------------------------------------------------------------
  Method: TMUIWSCustomForm.GetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TMUIWSCustomForm . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    var
        MUIForm : TMuiWindow
    Result := False
    MUIForm := TMuiWindow ( AWinControl . Handle )
    if Assigned ( MUIForm ) then:
        AText := MUIForm . Caption
        Result := True

{------------------------------------------------------------------------------
  Method: TMUIWSCustomForm.SetFormBorderStyle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TMUIWSCustomForm . SetFormBorderStyle ( const AForm : Forms . TCustomForm ; const AFormBorderStyle : TFormBorderStyle ):

class procedure TMUIWSCustomForm . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):

{------------------------------------------------------------------------------
  Method: TMUIWSCustomForm.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TMUIWSCustomForm . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        MUIForm : TMuiWindow
    MUIForm := TMuiWindow ( AWinControl . Handle )
    if Assigned ( MUIForm ) then:
        MUIForm . Caption := AText

class procedure TMUIWSCustomForm . SetPos ( const AWinControl : TWinControl ; const ALeft , ATop : Integer ):
    var
        AForm : PWindow
        dX : LongInt
        dY : LongInt
    //writeln('setpos ', Aleft, ATop);
    AForm := MUIRenderInfo ( TMuiObject ( AWinControl . Handle ) . obj ) ^ . mri_Window
    if Assigned ( AForm ) then:
        dX := AForm ^ . LeftEdge - ALeft
        dY := AForm ^ . TopEdge - ATop
        MoveWindow ( AForm , dX , dY )

class procedure TMUIWSCustomForm . SetSize ( const AWinControl : TWinControl ; const AWidth , AHeight : Integer ):
    var
        AForm : PWindow
        dX : LongInt
        dY : LongInt
    //writeln('setsize ', AWidth, AHeight);
    AForm := MUIRenderInfo ( TMuiObject ( AWinControl . Handle ) . obj ) ^ . mri_Window
    if Assigned ( AForm ) then:
        dX := AForm ^ . Width - AWidth
        dY := AForm ^ . Height - AHeight
        SizeWindow ( AForm , dX , dY )

class procedure TMUIWSCustomForm . ShowHide ( const AWinControl : TWincontrol ):
    inherited ShowHide ( AWinControl )
    TMuiWindow ( AWinControl . Handle ) . Visible := AWinControl . Visible

end.
