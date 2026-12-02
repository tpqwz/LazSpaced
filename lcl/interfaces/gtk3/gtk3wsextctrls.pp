{
 *****************************************************************************
 *                             Gtk3WSExtCtrls.pp                             *
 *                             -----------------                             * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk3WSExtCtrls

{$mode objfpc}
{$H+}
{$I gtk3defines.inc}

interface

// LCL
// widgetset
uses LCLProc , ExtCtrls , Classes , Controls , SysUtils , types , Graphics , LCLType , WSExtCtrls , WSLCLClasses , Gtk3WSControls

type

    { TGtk3WSPage }

    TGtk3WSPage = class ( TWSPage ):
        published

    { TGtk3WSNotebook }

    TGtk3WSNotebook = class ( TWSNotebook ):
        published

    { TGtk3WSCustomShape }

    TGtk3WSCustomShape = class ( TWSCustomShape ):
        published

    { TGtk3WSCustomSplitter }

    TGtk3WSCustomSplitter = class ( TWSCustomSplitter ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TGtk3WSSplitter }

    TGtk3WSSplitter = class ( TWSSplitter ):
        published

    { TGtk3WSPaintBox }

    TGtk3WSPaintBox = class ( TWSPaintBox ):
        published

    { TGtk3WSCustomImage }

    TGtk3WSCustomImage = class ( TWSCustomImage ):
        published

    { TGtk3WSImage }

    TGtk3WSImage = class ( TWSImage ):
        published

    { TGtk3WSBevel }

    TGtk3WSBevel = class ( TWSBevel ):
        published

    { TGtk3WSCustomRadioGroup }

    TGtk3WSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TGtk3WSRadioGroup }

    TGtk3WSRadioGroup = class ( TWSRadioGroup ):
        published

    { TGtk3WSCustomCheckGroup }

    TGtk3WSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TGtk3WSCheckGroup }

    TGtk3WSCheckGroup = class ( TWSCheckGroup ):
        published

    { TGtk3WSCustomLabeledEdit }

    TGtk3WSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        published

    { TGtk3WSLabeledEdit }

    TGtk3WSLabeledEdit = class ( TWSLabeledEdit ):
        published

    { TGtk3WSCustomPanel }

    TGtk3WSCustomPanel = class ( TWSCustomPanel ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); override;

    { TGtk3WSPanel }

    TGtk3WSPanel = class ( TWSPanel ):
        published

    { TGtk3WSCustomTrayIcon }

    TGtk3WSCustomTrayIcon = class ( TWSCustomTrayIcon ):
        published
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); override;
        class function GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint; override;

implementation

uses gtk3widgets , Gtk3WSStdCtrls

{ TGtk3WSCustomSplitter }

class function TGtk3WSCustomSplitter . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        ASplitter : TGtk3Splitter
    ASplitter := TGtk3Splitter . Create ( AWinControl , AParams )
    Result := TLCLHandle ( ASplitter )

class function TGtk3WSCustomRadioGroup . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TGtk3WSCustomGroupBox . CreateHandle ( AWinControl , AParams )
    TGtk3GroupBox ( Result ) . GroupBoxType := gbtRadioGroup

class function TGtk3WSCustomCheckGroup . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TGtk3WSCustomGroupBox . CreateHandle ( AWinControl , AParams )
    TGtk3GroupBox ( Result ) . GroupBoxType := gbtCheckGroup

{ TGtk3WSCustomPanel }

class function TGtk3WSCustomPanel . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        APanel : TGtk3Panel
    APanel := TGtk3Panel . Create ( AWinControl , AParams )

    APanel . BorderStyle := TCustomControl ( AWinControl ) . BorderStyle
    APanel . Text := AWinControl . Caption

    Result := TLCLHandle ( APanel )

class procedure TGtk3WSCustomPanel . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):
    var
        APanel : TGtk3Panel
    APanel := TGtk3Panel ( AWinControl . Handle )
    APanel . BorderStyle := ABorderStyle

{ TGtk3WSCustomTrayIcon }

class function TGtk3WSCustomTrayIcon . Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := inherited Hide ( ATrayIcon )

class function TGtk3WSCustomTrayIcon . Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := inherited Show ( ATrayIcon )

class procedure TGtk3WSCustomTrayIcon . InternalUpdate ( const ATrayIcon : TCustomTrayIcon ):
    inherited InternalUpdate ( ATrayIcon )

class function TGtk3WSCustomTrayIcon . GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint:
    Result := inherited GetPosition ( ATrayIcon )

end.
