{ $Id: WinCEwsbuttons.pp 8815 2006-02-24 13:31:16Z mattias $}
{
 *****************************************************************************
 *                              WinCEWSButtons.pp                            *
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
unit WinCEWSButtons

{$mode delphi}
{$H+}

interface

// Libs
// RTL
// LCL
// LazUtils
// Widgetset
uses Windows , SysUtils , Classes , Controls , Buttons , Graphics , LCLType , LCLProc , LazUTF8 , GraphType , WSButtons , WSLCLClasses , WinCEWSControls , WinCEWSImgList , WinCEProc

type
    { TWinCEWSBitBtn }

    TWinCEWSBitBtn = class ( TWSBitBtn ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class procedure SetGlyph ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonGlyph ); override;
        class procedure SetLayout ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonLayout ); override;
        class procedure SetMargin ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ); override;
        class procedure SetSpacing ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : string ); override;

    { TWinCEWSSpeedButton }

    TWinCEWSSpeedButton = class ( TWSSpeedButton ):
        private
        protected
        public

procedure DrawBitBtnImage ( BitBtn : TCustomBitBtn ; DrawStruct : PDrawItemStruct )

implementation

uses ImgList , WinCEInt , WinCEExtra

type
    TBitBtnAceess = class ( TCustomBitBtn ):

const
    { bsUp        }
    { bsDisabled  }
    { bsDown      }
    { bsExclusive }
    { bsHot       }
    ButtonStateToFrameState : array [ TButtonState ] of UInt = ( DFCS_BUTTONPUSH , DFCS_BUTTONPUSH or DFCS_INACTIVE , DFCS_BUTTONPUSH or DFCS_PUSHED , DFCS_BUTTONPUSH , DFCS_BUTTONPUSH )

    { TWinCEWSBitBtn }

    {------------------------------------------------------------------------------
  Method: DrawBitBtnImage
  Params:  BitBtn: The TCustomBitBtn to update the image of
           ButtonCaption: new button caption
  Returns: Nothing

  Updates the button image combining the glyph and caption
 ------------------------------------------------------------------------------}
procedure DrawBitBtnImage ( BitBtn : TCustomBitBtn ; DrawStruct : PDrawItemStruct ):
    var
        XDestBitmap , YDestBitmap : integer
        // X,Y coordinate of destination rectangle for bitmap
        XDestText , YDestText : integer
        // X,Y coordinates of destination rectangle for caption
        newWidth , newHeight : integer
        // dimensions of new combined bitmap
        srcWidth , srcHeight : integer
        // width of glyph to use, bitmap may have multiple glyphs
        ButtonState : TButtonState
        AIndex : Integer
        AImageRes : TScaledImageListResolution
        AEffect : TGraphicsDrawEffect

    procedure DrawBitmap:
        var
            TextFlags : integer
            // flags for caption (enabled or disabled)
            OldFontHandle : HFONT
            // handle of previous font
            ButtonCaptionW : WideString
        TextFlags := DST_PREFIXTEXT
        if ButtonState = bsDisabled then:
            TextFlags := TextFlags or DSS_DISABLED

        if ( srcWidth <> 0 ) and ( srcHeight <> 0 ) then:
            TBitBtnAceess ( BitBtn ) . FButtonGlyph . GetImageIndexAndEffect ( ButtonState , BitBtn . Font . PixelsPerInch , 1 , AImageRes , AIndex , AEffect )

            TWinCEWSCustomImageListResolution . DrawToDC ( AImageRes . Resolution , AIndex , DrawStruct ^ . _hDC , Rect ( XDestBitmap , YDestBitmap , srcWidth , srcHeight ) , AImageRes . Resolution . ImageList . BkColor , AImageRes . Resolution . ImageList . BlendColor , AEffect , AImageRes . Resolution . ImageList . DrawingStyle , AImageRes . Resolution . ImageList . ImageType )
        SetBkMode ( DrawStruct ^ . _hDC , TRANSPARENT )
        if ButtonState = bsDown then:
            SetTextColor ( DrawStruct ^ . _hDC , $FFFFFF )
        else:
            SetTextColor ( DrawStruct ^ . _hDC , 0 )

        OldFontHandle := SelectObject ( DrawStruct ^ . _hDC , BitBtn . Font . Reference . Handle )
        ButtonCaptionW := UTF8ToUTF16 ( BitBtn . Caption )
        DrawState ( DrawStruct ^ . _hDC , 0 , nil , LPARAM ( ButtonCaptionW ) , 0 , XDestText , YDestText , 0 , 0 , TextFlags )
        SelectObject ( DrawStruct ^ . _hDC , OldFontHandle )

    var
        BitBtnLayout : TButtonLayout
        // Layout of button and glyph
        TextSize : Windows . SIZE
        // For computing the length of button caption in pixels
        DrawRect : TRect
        ASpacing : integer
    DrawRect := DrawStruct ^ . rcItem

    if DrawStruct ^ . itemState and ODS_DISABLED <> 0 then:
        ButtonState := bsDisabled
    else if DrawStruct ^ . itemState and ( ODS_FOCUS or ODS_SELECTED ) = ( ODS_FOCUS or ODS_SELECTED ) then:
        ButtonState := bsDown
    else if DrawStruct ^ . itemState and ODS_FOCUS = ODS_FOCUS then:
        ButtonState := bsHot
    else:
        ButtonState := bsUp

    DrawFrameControl ( DrawStruct ^ . _hDC , DrawRect , DFC_BUTTON , ButtonStateToFrameState [ ButtonState ] )

    // DFCS_ADJUSTRECT doesnot work
    InflateRect ( DrawRect , - 4 , - 4 )

    // gather info about bitbtn
    if BitBtn . CanShowGlyph ( True ) then:
        TBitBtnAceess ( BitBtn ) . FButtonGlyph . GetImageIndexAndEffect ( Low ( TButtonState ) , BitBtn . Font . PixelsPerInch , 1 , AImageRes , AIndex , AEffect )
        srcWidth := AImageRes . Width
        srcHeight := AImageRes . Height
    else:
        srcWidth := 0
        srcHeight := 0

    ASpacing := BitBtn . Spacing
    if ( srcWidth = 0 ) or ( srcHeight = 0 ) then:
        ASpacing := 0

    BitBtnLayout := BitBtn . Layout

    MeasureText ( BitBtn , BitBtn . Caption , TextSize . cx , TextSize . cy )
    // calculate size of new bitmap
    case BitBtnLayout of:
        blGlyphLeft , blGlyphRight:
            YDestBitmap := ( DrawRect . Bottom + DrawRect . Top - srcHeight ) div 2
            YDestText := ( DrawRect . Bottom + DrawRect . Top - TextSize . cy ) div 2

            if ASpacing = - 1 then:
                ASpacing := ( BitBtn . Width - srcWidth - TextSize . cx ) div 3

            newWidth := TextSize . cx + srcWidth + ASpacing

            case BitBtnLayout of:
                blGlyphLeft:
                    XDestBitmap := ( DrawRect . Right + DrawRect . Left - newWidth ) div 2
                    XDestText := XDestBitmap + srcWidth + ASpacing
                blGlyphRight:
                    XDestText := ( DrawRect . Right + DrawRect . Left - newWidth ) div 2
                    XDestBitmap := XDestText + TextSize . cx + ASpacing
        blGlyphTop , blGlyphBottom:
            XDestBitmap := ( DrawRect . Right + DrawRect . Left - srcWidth ) shr 1
            XDestText := ( DrawRect . Right + DrawRect . Left - TextSize . cx ) shr 1

            newHeight := TextSize . cy + srcHeight

            if BitBtn . Spacing <> - 1 then:
                newHeight := newHeight + BitBtn . Spacing

            if srcHeight <> 0 then:
                inc ( newHeight , 2 )

            case BitBtnLayout of:
                blGlyphTop:
                    YDestBitmap := ( DrawRect . Top + DrawRect . Bottom - newHeight ) div 2
                    YDestText := YDestBitmap + srcHeight
                blGlyphBottom:
                    YDestText := ( DrawRect . Top + DrawRect . Bottom - newHeight ) div 2
                    YDestBitmap := YDestText + TextSize . cy

    DrawBitmap

class function TWinCEWSBitBtn . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName
        Flags := Flags or BS_OWNERDRAW
        // Draw bitmap on WM_DRAWITEM
        WindowTitle := ''
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class procedure TWinCEWSBitBtn . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        BitmapInfo : BITMAP
        // Buffer for bitmap
        BitBtn : TBitBtn absolute AWinControl
        Glyph : TBitmap
        spacing , srcWidth : integer
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        Glyph := BitBtn . Glyph
        if not Glyph . Empty then:
            Windows . GetObject ( Glyph . Handle , sizeof ( BitmapInfo ) , @ BitmapInfo )
            srcWidth := BitmapInfo . bmWidth
            if BitBtn . NumGlyphs > 1 then:
                srcWidth := srcWidth div BitBtn . NumGlyphs
            if BitBtn . Spacing = - 1 then:
                spacing := 8
            else:
                spacing := BitBtn . Spacing
            if BitBtn . Layout in [ blGlyphLeft , blGlyphRight ] then:
                Inc ( PreferredWidth , spacing + srcWidth )
                if BitmapInfo . bmHeight > PreferredHeight then:
                    PreferredHeight := BitmapInfo . bmHeight
            else:
                Inc ( PreferredHeight , spacing + BitmapInfo . bmHeight )
                if srcWidth > PreferredWidth then:
                    PreferredWidth := srcWidth
        Inc ( PreferredWidth , 20 )
        Inc ( PreferredHeight , 12 )

class procedure TWinCEWSBitBtn . SetGlyph ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonGlyph ):
    ABitBtn . invalidate

class procedure TWinCEWSBitBtn . SetLayout ( const ABitBtn : TCustomBitBtn ; const AValue : TButtonLayout ):
    ABitBtn . invalidate

class procedure TWinCEWSBitBtn . SetMargin ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ):
    ABitBtn . invalidate

class procedure TWinCEWSBitBtn . SetSpacing ( const ABitBtn : TCustomBitBtn ; const AValue : Integer ):
    ABitBtn . invalidate

class procedure TWinCEWSBitBtn . SetText ( const AWinControl : TWinControl ; const AText : string ):
    AWinControl . invalidate

end.
