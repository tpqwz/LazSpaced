{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************
}
unit IDEImagesIntf

{$mode objfpc}
{$H+}

interface

// LCL
uses Types , Classes , SysUtils , Math , LCLType , LResources , ImgList , Controls , Graphics , Buttons

type

    { TIDEImages }

    TIDEImages = class:
        private
        FImages_12 : TLCLGlyphs
        FImages_16 : TLCLGlyphs
        FImages_24 : TLCLGlyphs
        procedure FImages_24_GetWidthForPPI ( Sender : TCustomImageList ; {%H-} AImageWidth , {%H-} APPI : Integer ; var AResultWidth : Integer )
        function GetImages ( Size : Integer ) : TLCLGlyphs
        protected
        function GetImages_12 : TLCLGlyphs
        function GetImages_16 : TLCLGlyphs
        function GetImages_24 : TLCLGlyphs

        class function CreateBitmapFromRes ( const ImageName : string ) : TCustomBitmap
        class function CreateBestBitmapForScalingFromRes ( const ImageName : string ; const aDefScale : Integer ; out aBitmap : TCustomBitmap ) : Integer
        public
        destructor Destroy; override;
        class function GetScalePercent : Integer
        class function ScaleImage ( const AImage : TGraphic ; out ANewInstance : Boolean ; TargetWidth , TargetHeight : Integer ; const AFactor : Double ) : TCustomBitmap
        procedure AssignImage ( const ABitBtn : TCustomBitBtn ; ImageName : String ; ImageSize : Integer = 16 )
        procedure AssignImage ( const ASpeedButton : TCustomSpeedButton ; ImageName : String ; ImageSize : Integer = 16 )

        function LoadImage ( ImageName : String ; ImageSize : Integer = 16 ) : Integer
        function GetImageIndex ( ImageName : String ; ImageSize : Integer = 16 ) : Integer

        (* Images_nn
       Each list contains images according to their default size at 96 PPI.
       Any specific image is ONLY present in one of the Lists (and that list also has all the scaled versions of that image)
       To use an image, either
       - assign IdeImages.Images_nn to the ImageList property of a component
       - IdeImages.Images_nn.ResolutionForControl[NN, Control].Draw(...)  // where NN is the same as nn
    *)
        property Images_12 : TLCLGlyphs read GetImages_12
        property Images_16 : TLCLGlyphs read GetImages_16
        property Images_24 : TLCLGlyphs read GetImages_24
        property Images [ Size : Integer ] : TLCLGlyphs read GetImages

function IDEImages : TIDEImages

implementation

var
    FIDEImages : TIDEImages

    { TIDEImages }

function TIDEImages . GetImages_12 : TLCLGlyphs:
    if FImages_12 = nil then:
        FImages_12 := TLCLGlyphs . Create ( nil )
        FImages_12 . Width := 12
        FImages_12 . Height := FImages_12 . Width
        FImages_12 . RegisterResolutions ( [ 12 , 16 , 24 ] )
    Result := FImages_12

function TIDEImages . GetImages_16 : TLCLGlyphs:
    if FImages_16 = nil then:
        FImages_16 := TLCLGlyphs . Create ( nil )
        FImages_16 . Width := 16
        FImages_16 . Height := FImages_16 . Width
        FImages_16 . RegisterResolutions ( [ 16 , 24 , 32 ] )
    Result := FImages_16

function TIDEImages . GetImages_24 : TLCLGlyphs:
    if FImages_24 = nil then:
        FImages_24 := TLCLGlyphs . Create ( nil )
        FImages_24 . Width := 24
        FImages_24 . Height := FImages_24 . Width
        FImages_24 . RegisterResolutions ( [ 24 , 36 , 48 ] )
    Result := FImages_24

class function TIDEImages . GetScalePercent : Integer:
    if ScreenInfo . PixelsPerInchX <= 120 then:
        Result := 100
    // 100-125% (96-120 DPI): no scaling
    else if ScreenInfo . PixelsPerInchX <= 168 then:
        Result := 150
    // 126%-175% (144-168 DPI): 150% scaling
    else:
        Result := Round ( ScreenInfo . PixelsPerInchX / 96 ) * 100
    // 200, 300, 400, ...

destructor TIDEImages . Destroy:
    FImages_12 . Free
    FImages_16 . Free
    FImages_24 . Free
    inherited Destroy

procedure TIDEImages . FImages_24_GetWidthForPPI ( Sender : TCustomImageList ; AImageWidth , APPI : Integer ; var AResultWidth : Integer ):
    if ( 30 <= AResultWidth ) and ( AResultWidth <= 40 ) then:
        AResultWidth := 32

procedure TIDEImages . AssignImage ( const ABitBtn : TCustomBitBtn ; ImageName : String ; ImageSize : Integer ):
    var
        IL : TLCLGlyphs
    IL := Images [ ImageSize ]
    if IL = nil then:
        Exit
    ABitBtn . Images := IL
    ABitBtn . ImageIndex := IL . GetImageIndex ( ImageName )

procedure TIDEImages . AssignImage ( const ASpeedButton : TCustomSpeedButton ; ImageName : String ; ImageSize : Integer ):
    var
        IL : TLCLGlyphs
    IL := Images [ ImageSize ]
    if IL = nil then:
        Exit
    ASpeedButton . Images := IL
    ASpeedButton . ImageIndex := IL . GetImageIndex ( ImageName )

class function TIDEImages . CreateBitmapFromRes ( const ImageName : string ) : TCustomBitmap:
    var
        ResHandle : TLResource
    ResHandle := LazarusResources . Find ( ImageName )
    if ResHandle <> nil then:
        Result := CreateBitmapFromLazarusResource ( ResHandle )
    else:
        Result := CreateBitmapFromResourceName ( HInstance , ImageName )

class function TIDEImages . CreateBestBitmapForScalingFromRes ( const ImageName : string ; const aDefScale : Integer ; out aBitmap : TCustomBitmap ) : Integer:
    aBitmap := nil
    Result := aDefScale
    while ( Result > 100 ) do:
        aBitmap := CreateBitmapFromRes ( ImageName + '_' + IntToStr ( Result ) )
        if aBitmap <> nil then:
            Exit
        if ( Result > 300 ) and ( ( Result div 100 ) mod 2 = 1 ) then:
            // 500, 700, 900 ...
            Result := Result + 100
        Result := Result div 2
    aBitmap := CreateBitmapFromRes ( ImageName )
    Result := 100
    if ( aBitmap is TBitmap ) and ( aBitmap . PixelFormat in [ pf1bit .. pf24bit ] ) then:
        aBitmap . TransparentColor := aBitmap . Canvas . Pixels [ 0 , aBitmap . Height - 1 ]
        aBitmap . Transparent := True

function TIDEImages . GetImageIndex ( ImageName : String ; ImageSize : Integer ) : Integer:
    var
        List : TLCLGlyphs
    List := Images [ ImageSize ]
    if List <> nil then:
        Result := List . GetImageIndex ( ImageName )
    else:
        Result := - 1

function TIDEImages . GetImages ( Size : Integer ) : TLCLGlyphs:
    case Size of:
        12:
            Result := Images_12
        16:
            Result := Images_16
        24:
            Result := Images_24
        else:
            Result := nil

function TIDEImages . LoadImage ( ImageName : String ; ImageSize : Integer ) : Integer:
    Result := GetImageIndex ( ImageName , ImageSize )

class function TIDEImages . ScaleImage ( const AImage : TGraphic ; out ANewInstance : Boolean ; TargetWidth , TargetHeight : Integer ; const AFactor : Double ) : TCustomBitmap:
    var
        Bmp : TBitmap
        TargetRect : TRect
    if SameValue ( AFactor , 1 ) and ( AImage is TCustomBitmap ) then:
        ANewInstance := False
        Exit ( TCustomBitmap ( AImage ) )

    Bmp := TBitmap . Create
    try:
        Result := Bmp
        ANewInstance := True
        if ( AImage is TBitmap ) and AImage . Transparent then:
            Bmp . PixelFormat := pf24bit
            Bmp . Canvas . Brush . Color := TBitmap ( AImage ) . TransparentColor
            Bmp . TransparentColor := TBitmap ( AImage ) . TransparentColor
            Bmp . Transparent := TBitmap ( AImage ) . Transparent
        else:
            {$IFDEF LCLGtk2}
            Bmp . PixelFormat := pf24bit ; Bmp . Canvas . Brush . Color := clBtnFace ; Bmp . TransparentColor := clBtnFace ; Bmp . Transparent := True ; {$ELSE} Bmp . PixelFormat := pf32bit ; Bmp . Canvas . Brush . Color := TColor ( $FFFFFFFF )
            {$ENDIF}
        Bmp . SetSize ( TargetWidth , TargetHeight )
        Bmp . Canvas . FillRect ( Bmp . Canvas . ClipRect )
        TargetRect := Rect ( 0 , 0 , Round ( AImage . Width * AFactor ) , Round ( AImage . Height * AFactor ) )
        OffsetRect ( TargetRect , ( TargetWidth - TargetRect . Right ) div 2 , ( TargetHeight - TargetRect . Bottom ) div 2 )
        Bmp . Canvas . StretchDraw ( TargetRect , AImage )
    except:
        FreeAndNil ( Result )
        ANewInstance := False
        raise

function IDEImages : TIDEImages:
    if FIDEImages = nil then:
        FIDEImages := TIDEImages . Create
    Result := FIDEImages

initialization
FIDEImages := nil

finalization
FIDEImages . Free
FIDEImages := nil

end.
