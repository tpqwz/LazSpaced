{
 *****************************************************************************
 *                              CarbonWSButtons.pp                           *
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
unit CarbonWSButtons

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// libs
// LCL
// widgetset
// LCL Carbon
uses MacOSAll , Classes , Controls , Buttons , LCLType , LCLProc , Graphics , WSButtons , WSLCLClasses , CarbonDef , CarbonButtons , CarbonGDIObjects

type

    { TCarbonWSBitBtn }

    TCarbonWSBitBtn = class ( TWSBitBtn ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetGlyph ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonGlyph ); override;
        class procedure SetLayout ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonLayout ); override;

    { TCarbonWSSpeedButton }

    TCarbonWSSpeedButton = class ( TWSSpeedButton ):
        published

implementation

uses CarbonProc

{ TCarbonWSBitBtn }

{------------------------------------------------------------------------------
  Method:  TCarbonWSBitBtn.CreateHandle
  Params:  AWinControl - LCL control
           AParams     - Creation parameters
  Returns: Handle to the control in Carbon interface

  Creates new bevel button with bitmap in Carbon interface with the
  specified parameters
 ------------------------------------------------------------------------------}
class function TCarbonWSBitBtn . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TCarbonBitBtn . Create ( AWinControl , AParams ) )

{------------------------------------------------------------------------------
  Method:  TCarbonWSBitBtn.SetGlyph
  Params:  ABitBtn - LCL custom bitmap button
           AValue  - Bitmap

  Sets the bitmap of bevel button in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSBitBtn . SetGlyph ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonGlyph ):
    var
        Img : CGImageRef
        R : TRect
    if not CheckHandle ( ABitBtn , Self , 'SetGlyph' ) then:
        Exit

    Img := nil
    if ABitBtn . CanShowGlyph and ( AValue . Glyph <> nil ) and ( AValue . Glyph . Width > 0 ) and ( AValue . Glyph . Height > 0 ) then:
        if TObject ( AValue . Glyph . Handle ) is TCarbonBitmap then:
            if AValue . NumGlyphs <= 1 then:
                Img := TCarbonBitmap ( AValue . Glyph . Handle ) . CreateMaskedImage ( TCarbonBitmap ( AValue . Glyph . MaskHandle ) )
            else:
                // TODO: consider button style (down, disabled)
                R := Classes . Rect ( 0 , 0 , AValue . Glyph . Width div ABitBtn . NumGlyphs , AValue . Glyph . Height )
                Img := TCarbonBitmap ( AValue . Glyph . Handle ) . CreateMaskedImage ( TCarbonBitmap ( AValue . Glyph . MaskHandle ) , R )

    {if ABitBtn.CanShowGlyph then
    TCarbonBitBtn(ABitBtn.Handle).SetGlyph(AValue.Glyph)
  else}
    TCarbonBitBtn ( ABitBtn . Handle ) . SetGlyph ( Img )

{------------------------------------------------------------------------------
  Method:  TCarbonWSBitBtn.SetLayout
  Params:  ABitBtn - LCL custom bitmap button
           AValue  - Bitmap and caption layout

  Sets the bitmap and caption layout of bevel button in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSBitBtn . SetLayout ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonLayout ):
    var
        Placement : ControlButtonTextPlacement
        TextAlign : ControlButtonTextAlignment
    if not CheckHandle ( ABitBtn , Self , 'SetLayout' ) then:
        Exit

    if ( ABitBtn . CanShowGlyph ) and ( ABitBtn . Glyph <> nil ) and ( ABitBtn . Glyph . Width > 0 ) and ( ABitBtn . Glyph . Height > 0 ) then:
        TextAlign := kControlBevelButtonAlignLeft
        case AValue of:
            blGlyphLeft:
                Placement := kControlBevelButtonPlaceToRightOfGraphic
            blGlyphRight:
                Placement := kControlBevelButtonPlaceToLeftOfGraphic
            blGlyphTop:
                Placement := kControlBevelButtonPlaceBelowGraphic
            blGlyphBottom:
                Placement := kControlBevelButtonPlaceAboveGraphic
    else:
        // if Glyph is empty, then align center
        TextAlign := kControlBevelButtonAlignTextCenter
        Placement := kControlBevelButtonPlaceNormally
    TCarbonBitBtn ( ABitBtn . Handle ) . SetLayout ( Placement , TextAlign )

end.
