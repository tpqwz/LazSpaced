{ $Id: FpGuiwsdialogs.pp 5319 2004-03-17 20:11:29Z marc $}
{
 *****************************************************************************
 *                              FpGuiWSDialogs.pp                               * 
 *                              --------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit FpGuiWSDialogs

{$mode objfpc}
{$H+}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
// Bindings
uses Dialogs , fpg_base , fpg_main , fpg_dialogs , fpguiwsprivate , LCLType , WSDialogs , WSLCLClasses

type

    { TFpGuiWSCommonDialog }

    TFpGuiWSCommonDialog = class ( TWSCommonDialog ):
        private
        protected
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; override;
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); override;
        class procedure DestroyHandle ( const ACommonDialog : TCommonDialog ); override;

    { TFpGuiWSFileDialog }

    TFpGuiWSFileDialog = class ( TWSFileDialog ):
        private
        protected
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; override;

    { TFpGuiWSOpenDialog }

    TFpGuiWSOpenDialog = class ( TWSOpenDialog ):
        private
        protected
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; override;

    { TFpGuiWSSaveDialog }

    TFpGuiWSSaveDialog = class ( TWSSaveDialog ):
        private
        protected
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; override;

    { TFpGuiWSSelectDirectoryDialog }

    TFpGuiWSSelectDirectoryDialog = class ( TWSSelectDirectoryDialog ):
        private
        protected
        public

    { TFpGuiWSColorDialog }

    TFpGuiWSColorDialog = class ( TWSColorDialog ):
        private
        protected
        public
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; override;

    { TFpGuiWSColorButton }

    TFpGuiWSColorButton = class ( TWSColorButton ):
        private
        protected
        public

    { TFpGuiWSFontDialog }

    TFpGuiWSFontDialog = class ( TWSFontDialog ):
        private
        protected
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; override;

implementation

{ TFpGuiWSColorDialog }

class function TFpGuiWSColorDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateColorDialog . Create ( ACommonDialog ) )

{ TFpGuiWSCommonDialog }

class function TFpGuiWSCommonDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateCommonDialog . Create ( ACommonDialog ) )

class procedure TFpGuiWSCommonDialog . ShowModal ( const ACommonDialog : TCommonDialog ):
    TFPGUIPrivateCommonDialog ( ACommonDialog . Handle ) . ShowDialog

class procedure TFpGuiWSCommonDialog . DestroyHandle ( const ACommonDialog : TCommonDialog ):
    var
        FPGDialog : TFPGUIPrivateCommonDialog
    FPGDialog := TFPGUIPrivateCommonDialog ( ACommonDialog . Handle )
    FPGDialog . Free

{ TFpGuiWSFileDialog }

class function TFpGuiWSFileDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateFileDialog . Create ( ACommonDialog ) )

{ TFpGuiWSOpenDialog }

class function TFpGuiWSOpenDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateOpenDialog . Create ( ACommonDialog ) )

{ TFpGuiWSSaveDialog }

class function TFpGuiWSSaveDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateSaveDialog . Create ( ACommonDialog ) )

{ TFpGuiWSFontDialog }

class function TFpGuiWSFontDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateFontDialog . Create ( ACommonDialog ) )

initialization

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To improve speed, register only classes
// which actually implement something
////////////////////////////////////////////////////
//  RegisterWSComponent(TCommonDialog, TFpGuiWSCommonDialog);
//  RegisterWSComponent(TFileDialog, TFpGuiWSFileDialog);
//  RegisterWSComponent(TOpenDialog, TFpGuiWSOpenDialog);
//  RegisterWSComponent(TSaveDialog, TFpGuiWSSaveDialog);
//  RegisterWSComponent(TSelectDirectoryDialog, TFpGuiWSSelectDirectoryDialog);
//  RegisterWSComponent(TColorDialog, TFpGuiWSColorDialog);
//  RegisterWSComponent(TColorButton, TFpGuiWSColorButton);
//  RegisterWSComponent(TFontDialog, TFpGuiWSFontDialog);
////////////////////////////////////////////////////
end.
