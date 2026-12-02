{ $Id: FpGuiwsextctrls.pp 5319 2004-03-17 20:11:29Z marc $}
{
 *****************************************************************************
 *                              FpGuiWSExtCtrls.pp                              * 
 *                              ---------------                              * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit FpGuiWSExtCtrls

{$mode objfpc}
{$H+}

interface

// Bindings
// LCL
// Widgetset
uses fpguiwsprivate , Classes , ExtCtrls , Controls , LCLType , WSExtCtrls , WSLCLClasses

type

    { TFpGuiWSPage }

    TFpGuiWSPage = class ( TWSPage ):
        private
        protected
        public

    { TFpGuiWSNotebook }

    TFpGuiWSNotebook = class ( TWSNotebook ):
        private
        protected
        public

    { TFpGuiWSCustomShape }

    TFpGuiWSCustomShape = class ( TWSCustomShape ):
        private
        protected
        public

    { TFpGuiWSCustomSplitter }

    TFpGuiWSCustomSplitter = class ( TWSCustomSplitter ):
        private
        protected
        public
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TFpGuiWSSplitter }

    TFpGuiWSSplitter = class ( TWSSplitter ):
        private
        protected
        public

    { TFpGuiWSPaintBox }

    TFpGuiWSPaintBox = class ( TWSPaintBox ):
        private
        protected
        public

    { TFpGuiWSCustomImage }

    TFpGuiWSCustomImage = class ( TWSCustomImage ):
        private
        protected
        public

    { TFpGuiWSImage }

    TFpGuiWSImage = class ( TWSImage ):
        private
        protected
        public

    { TFpGuiWSBevel }

    TFpGuiWSBevel = class ( TWSBevel ):
        private
        protected
        public

    { TFpGuiWSCustomRadioGroup }

    TFpGuiWSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        private
        protected
        public

    { TFpGuiWSRadioGroup }

    TFpGuiWSRadioGroup = class ( TWSRadioGroup ):
        private
        protected
        public

    { TFpGuiWSCustomCheckGroup }

    TFpGuiWSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        private
        protected
        public

    { TFpGuiWSCheckGroup }

    TFpGuiWSCheckGroup = class ( TWSCheckGroup ):
        private
        protected
        public

    { TFpGuiWSCustomLabeledEdit }

    TFpGuiWSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        private
        protected
        public

    { TFpGuiWSLabeledEdit }

    TFpGuiWSLabeledEdit = class ( TWSLabeledEdit ):
        private
        protected
        public

    { TFpGuiWSCustomPanel }

    TFpGuiWSCustomPanel = class ( TWSCustomPanel ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TFpGuiWSPanel }

    TFpGuiWSPanel = class ( TWSPanel ):
        private
        protected
        public

    { TFpGuiWSCustomTrayIcon }

    TFpGuiWSCustomTrayIcon = class ( TWSCustomTrayIcon ):
        published
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); override;
        class function ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint; override;

implementation

uses fpg_panel

{ TFpGuiWSCustomSplitter }

class function TFpGuiWSCustomSplitter . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateSplitter . Create ( AWinControl , AParams ) )

class procedure TFpGuiWSCustomSplitter . DestroyHandle ( const AWinControl : TWinControl ):
    inherited DestroyHandle ( AWinControl )

{ TFpGuiWSCustomTrayIcon }

class function TFpGuiWSCustomTrayIcon . Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := inherited Hide ( ATrayIcon )

class function TFpGuiWSCustomTrayIcon . Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := inherited Show ( ATrayIcon )

class procedure TFpGuiWSCustomTrayIcon . InternalUpdate ( const ATrayIcon : TCustomTrayIcon ):
    inherited InternalUpdate ( ATrayIcon )

class function TFpGuiWSCustomTrayIcon . ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := inherited ShowBalloonHint ( ATrayIcon )

class function TFpGuiWSCustomTrayIcon . GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint:
    Result := inherited GetPosition ( ATrayIcon )

{ TFpGuiWSCustomPanel }

class function TFpGuiWSCustomPanel . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        lPanel : TfpgPanel
    Result := TLCLHandle ( TFPGUIPrivateCustomPanel . Create ( AWinControl , AParams ) )

    lPanel := TFPGUIPrivateCustomPanel ( Result ) . Panel
    lPanel . Style := bsFlat

    (*
  case TCustomPanel(AWinControl).BevelOuter of
    bvLowered:  begin
      lPanel.Style := bsLowered;
    end;
    bvRaised:   begin
      lPanel.Style := bsRaised;
    end;
    bvNone,
    bvSpace:    lPanel.Style := bsFlat;
  end;
  *)

class procedure TFpGuiWSCustomPanel . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateCustomPanel ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

end.
