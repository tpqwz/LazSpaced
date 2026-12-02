{
 *****************************************************************************
 *                              QtWSButtons.pp                               * 
 *                              --------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit QtWSButtons

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Libs
// RTL
// LCL
// LazUtils
// Widgetset
uses qt6 , qtwidgets , qtobjects , SysUtils , Types , Controls , LCLType , Forms , InterfaceBase , Buttons , Graphics , ImgList , GraphType , WSProc , WSButtons , WSLCLClasses

type

    { TQtWSBitBtn }

    TQtWSBitBtn = class ( TWSBitBtn ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetGlyph ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonGlyph ); override;
        class procedure SetLayout ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonLayout ); override;
        class procedure SetMargin ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ); override;
        class procedure SetSpacing ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ); override;

    { TQtWSSpeedButton }

    TQtWSSpeedButton = class ( TWSSpeedButton ):
        published

implementation

{ TQtWSBitBtn }

class function TQtWSBitBtn . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtBitBtn : TQtBitBtn
    QtBitBtn := TQtBitBtn . Create ( AWinControl , AParams )
    QtBitBtn . AttachEvents
    Result := TLCLHandle ( QtBitBtn )

{------------------------------------------------------------------------------
  Function: TQtWSBitBtn.SetGlyph
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSBitBtn . SetGlyph ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonGlyph ):
    const
        { QIconNormal   }
        { QIconDisabled }
        { QIconActive   }
        { QIconSelected }
        IconModeToButtonState : array [ QIconMode ] of TButtonState = ( bsUp , bsDisabled , bsHot , bsDown )

    var
        AIcon : QIconH
        APixmap : QPixmapH
        AGlyph : TBitmap
        AIndex : Integer
        AEffect : TGraphicsDrawEffect
        Mode : QIconMode
        ASize : TSize
        AImageRes : TScaledImageListResolution
        AScaleFactor : Double
    if not WSCheckHandleAllocated ( ABitBtn , 'SetGlyph' ) then:
        Exit

    TQtBitBtn ( ABitBtn . Handle ) . GlyphLayout := Ord ( ABitBtn . Layout )
    AIcon := QIcon_create ( )
    if ABitBtn . CanShowGlyph ( True ) then:
        AGlyph := TBitmap . Create
        APixmap := QPixmap_create ( )
        AScaleFactor := ABitBtn . GetCanvasScaleFactor

        for Mode := QIconNormal to QIconSelected do:
            AValue . GetImageIndexAndEffect ( IconModeToButtonState [ Mode ] , ABitBtn . Font . PixelsPerInch , 1 , AImageRes , AIndex , AEffect )
            AImageRes . GetBitmap ( AIndex , AGlyph , AEffect )
            QPixmap_fromImage ( APixmap , TQtImage ( AGlyph . Handle ) . Handle )
            QIcon_addPixmap ( AIcon , APixmap , Mode , QIconOn )

            if AScaleFactor <> 1 then:
                AValue . GetImageIndexAndEffect ( IconModeToButtonState [ Mode ] , ABitBtn . Font . PixelsPerInch , AScaleFactor , AImageRes , AIndex , AEffect )
                AImageRes . GetBitmap ( AIndex , AGlyph , AEffect )
                QImage_setDevicePixelRatio ( TQtImage ( AGlyph . Handle ) . Handle , AScaleFactor )
                QPixmap_fromImage ( APixmap , TQtImage ( AGlyph . Handle ) . Handle )
                QIcon_addPixmap ( AIcon , APixmap , Mode , QIconOn )
        QPixmap_destroy ( APixmap )
        AGlyph . Free

        ASize . cx := AImageRes . Width
        ASize . cy := AImageRes . Height
        TQtBitBtn ( ABitBtn . Handle ) . setIconSize ( @ ASize )

    TQtBitBtn ( ABitBtn . Handle ) . setIcon ( AIcon )
    QIcon_destroy ( AIcon )

class procedure TQtWSBitBtn . SetLayout ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonLayout ):
    if not WSCheckHandleAllocated ( ABitBtn , 'SetLayout' ) then:
        Exit
    TQtBitBtn ( ABitBtn . Handle ) . GlyphLayout := Ord ( ABitBtn . Layout )
    if TQtBitBtn ( ABitBtn . Handle ) . getVisible then:
        TQtBitBtn ( ABitBtn . Handle ) . Update ( nil )

class procedure TQtWSBitBtn . SetMargin ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ):
    if not WSCheckHandleAllocated ( ABitBtn , 'SetMargin' ) then:
        Exit
    if TQtBitBtn ( ABitBtn . Handle ) . getVisible then:
        TQtBitBtn ( ABitBtn . Handle ) . Update ( nil )

class procedure TQtWSBitBtn . SetSpacing ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ):
    if not WSCheckHandleAllocated ( ABitBtn , 'SetSpacing' ) then:
        Exit
    if TQtBitBtn ( ABitBtn . Handle ) . getVisible then:
        TQtBitBtn ( ABitBtn . Handle ) . Update ( nil )

end.
