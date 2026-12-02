unit customdrawn_wince

{$mode objfpc}
{$H+}

interface

// RTL
// LazUtils
// LCL -> Use only TForm, TWinControl, TCanvas and TLazIntfImage
// Others only for types
//
uses Classes , SysUtils , Types , Math , fpimage , fpcanvas , lazutf8 , Graphics , Controls , LCLType , StdCtrls , customdrawndrawers , customdrawn_common

type

    { TCDDrawerWinCE }

    TCDDrawerWinCE = class ( TCDDrawerCommon ):
        public
        procedure LoadFallbackPaletteColors; override;
        // General drawing routines
        function GetDrawStyle : TCDDrawStyle; override;
        procedure DrawRaisedFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ); override;
        // ===================================
        // Standard Tab
        // ===================================
        // TCDButton
        procedure DrawSunkenFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ); override;
        // TCDEdit
        procedure DrawButton ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDButtonStateEx ); override;
        procedure DrawEditFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ); override;
        // TCDCheckBox
        procedure DrawCaret ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ); override;
        // TCDGroupBox
        procedure DrawCheckBoxSquare ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); override;
        // ===================================
        // Common Controls Tab
        // ===================================
        // TCDCustomTabControl
        procedure DrawGroupBox ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); override;
        procedure DrawTab ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCTabControlStateEx ); override;

implementation

procedure TCDDrawerWinCE . LoadFallbackPaletteColors:
    Palette . Form := $EFDFCE
    Palette . BtnFace := $EFDFCE
    Palette . BtnShadow := clBlack

function TCDDrawerWinCE . GetDrawStyle : TCDDrawStyle:
    Result := dsWinCE

procedure TCDDrawerWinCE . DrawRaisedFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ):
    ADest . Pen . Style := psSolid
    ADest . Brush . Style := bsClear
    ADest . Pen . Color := clBlack
    ADest . Rectangle ( Bounds ( ADestPos . X , ADestPos . Y , ASize . cx , ASize . cy ) )

procedure TCDDrawerWinCE . DrawSunkenFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ):
    ADest . Pen . Style := psSolid
    ADest . Brush . Style := bsClear
    ADest . Pen . Color := clBlack
    ADest . Rectangle ( Bounds ( ADestPos . X , ADestPos . Y , ASize . cx , ASize . cy ) )

procedure TCDDrawerWinCE . DrawButton ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDButtonStateEx ):
    var
        lDest : TCanvas absolute ADest
        Str : string
    if not ( ADest is TCanvas ) then:
        Exit
    // ToDo support non-TCanvas
    // Button background
    if csfSunken in AState then:
        ADest . Brush . Style := bsSolid
        lDest . Brush . Color := Palette . BtnShadow
        lDest . Pen . Color := clBlack
        ADest . Pen . Style := psSolid
        ADest . Rectangle ( 0 , 0 , ASize . cx , ASize . cy )
    else:
        ADest . Brush . Style := bsSolid
        lDest . Brush . Color := AStateEx . RGBColor
        lDest . Pen . Color := clBlack
        ADest . Pen . Style := psSolid
        ADest . Rectangle ( 0 , 0 , ASize . cx , ASize . cy )

    // Focus
    if ( csfHasFocus in AState ) and not ( csfSunken in AState ) then:
        DrawFocusRect ( lDest , Point ( 4 , 4 ) , Size ( ASize . cx - 8 , ASize . cy - 8 ) )

    // Button text
    ADest . Font . Assign ( AStateEx . Font )
    ADest . Brush . Style := bsClear
    ADest . Pen . Style := psSolid
    if csfSunken in AState then:
        lDest . Font . Color := clWhite
    Str := AStateEx . Caption
    lDest . TextOut ( ( ASize . cx - lDest . TextWidth ( Str ) ) div 2 , ( ASize . cy - lDest . TextHeight ( Str ) ) div 2 , Str )

procedure TCDDrawerWinCE . DrawEditFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ):
    // The frame
    ADest . Brush . Style := bsClear
    ADest . Pen . Color := clBlack
    ADest . Pen . Style := psSolid
    ADest . Rectangle ( 0 , 0 , ASize . cx , ASize . cy )

procedure TCDDrawerWinCE . DrawCaret ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ):
    var
        lTextTopSpacing , lCaptionHeight , lLineHeight , lLineTop : Integer
        lControlText , lTmpText : string
        lTextBottomSpacing , lCaretPixelPos : Integer
    if not AStateEx . CaretIsVisible then:
        Exit

    lControlText := AStateEx . Lines . Strings [ AStateEx . CaretPos . Y ]
    lCaptionHeight := GetMeasuresEx ( ADest , TCDCONTROL_CAPTION_HEIGHT , AState , AStateEx )
    lTextBottomSpacing := GetMeasures ( TCDEDIT_BOTTOM_TEXT_SPACING )
    lTextTopSpacing := GetMeasures ( TCDEDIT_TOP_TEXT_SPACING )
    lLineHeight := ADest . TextHeight ( cddTestStr ) + 2
    lLineHeight := Min ( ASize . cy - lTextBottomSpacing , lLineHeight )
    lLineTop := lTextTopSpacing + AStateEx . CaretPos . Y * lLineHeight

    lTmpText := UTF8Copy ( lControlText , AStateEx . VisibleTextStart . X , AStateEx . CaretPos . X - AStateEx . VisibleTextStart . X + 1 )
    lCaretPixelPos := ADest . TextWidth ( lTmpText ) + GetMeasures ( TCDEDIT_LEFT_TEXT_SPACING ) + AStateEx . LeftTextMargin
    ADest . Pen . Color := clBlack
    ADest . Pen . Style := psSolid
    ADest . Line ( lCaretPixelPos , lLineTop , lCaretPixelPos , lLineTop + lCaptionHeight )
    ADest . Line ( lCaretPixelPos + 1 , lLineTop , lCaretPixelPos + 1 , lLineTop + lCaptionHeight )

procedure TCDDrawerWinCE . DrawCheckBoxSquare ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ):
    var
        lHalf , lSquareHalf , lSquareHeight : Integer
    lHalf := ASize . cy div 2
    lSquareHalf := GetMeasures ( TCDCHECKBOX_SQUARE_HALF_HEIGHT )
    lSquareHeight := GetMeasures ( TCDCHECKBOX_SQUARE_HEIGHT )

    // the square itself
    ADest . Brush . Color := clWhite
    ADest . Pen . Style := psSolid
    if csfSunken in AState then:
        ADest . Pen . Color := clGray
    else:
        ADest . Pen . Color := clBlack
    ADest . Rectangle ( 1 , lHalf - lSquareHalf , lSquareHeight + 1 , lHalf + lSquareHalf )

    // The selection inside the square
    ADest . Brush . Style := bsClear
    ADest . Pen . Color := RGBToColor ( $31 , $C6 , $D6 )
    ADest . Pen . Style := psSolid
    if csfHasFocus in AState then:
        ADest . Rectangle ( 2 , lHalf - lSquareHalf + 1 , lSquareHeight , lHalf + lSquareHalf - 1 )

procedure TCDDrawerWinCE . DrawGroupBox ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ):
    var
        FCaptionMiddle : integer
        lTextSize : TSize
        lCaption : String
    FCaptionMiddle := ( ADest as TCanvas ) . TextHeight ( cddTestStr ) div 2
    if FCaptionMiddle = 0 then:
        FCaptionMiddle := AStateEx . Font . Size div 2
    if FCaptionMiddle = 0 then:
        FCaptionMiddle := 5

    // Background
    ADest . Brush . FPColor := TColorToFPColor ( AStateEx . ParentRGBColor )
    ADest . Brush . Style := bsSolid
    ADest . Pen . Style := psSolid
    ADest . Pen . FPColor := TColorToFPColor ( AStateEx . ParentRGBColor )
    ADest . Rectangle ( 0 , 0 , ASize . cx , ASize . cy )

    // frame
    ADest . Pen . FPColor := colBlack
    ADest . Pen . Style := psSolid
    ADest . Brush . Style := bsClear
    ADest . Rectangle ( 0 , FCaptionMiddle , ASize . cx , ASize . cy )

    // ToDo: Make the caption smaller if it is too big
    lCaption := AStateEx . Caption
    lTextSize := ( ADest as TCanvas ) . TextExtent ( lCaption )

    // fill the text background
    ADest . Brush . Style := bsSolid
    ADest . Brush . FPColor := TColorToFPColor ( AStateEx . ParentRGBColor )
    ADest . Pen . Style := psClear
    ADest . Rectangle ( Bounds ( FCaptionMiddle , 0 , lTextSize . cx + 5 , lTextSize . cy ) )

    // paint text
    ADest . Pen . Style := psClear
    ADest . Brush . Style := bsClear
    ( ADest as TCanvas ) . TextOut ( FCaptionMiddle + 3 , 0 , lCaption )

procedure TCDDrawerWinCE . DrawTab ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCTabControlStateEx ):
    var
        IsSelected , IsAddButton : Boolean
        lTabWidth , lTabHeight , lTabTopPos : Integer
        Points : array of TPoint = nil
        lCaption : String
        lTabHeightCorrection : Integer = 0
    IsSelected := AStateEx . TabIndex = AStateEx . CurTabIndex
    IsAddButton := AStateEx . CurTabIndex = AStateEx . Tabs . Count

    if not IsSelected then:
        lTabHeightCorrection := 3

    lTabTopPos := lTabHeightCorrection
    lTabHeight := GetMeasuresEx ( ADest , TCDCTABCONTROL_TAB_HEIGHT , AState , AStateEx ) - lTabHeightCorrection
    lTabWidth := GetMeasuresEx ( ADest , TCDCTABCONTROL_TAB_WIDTH , AState , AStateEx )

    // Fill the area inside the outer border
    ADest . Pen . Style := psClear
    ADest . Brush . Style := bsSolid
    ADest . Brush . Color := clWhite
    SetLength ( Points , 5 )
    Points [ 0 ] := Point ( AStateEx . CurStartLeftPos , lTabTopPos )
    Points [ 1 ] := Point ( AStateEx . CurStartLeftPos + lTabWidth - 5 , lTabTopPos )
    Points [ 2 ] := Point ( AStateEx . CurStartLeftPos + lTabWidth , lTabTopPos + 5 )
    Points [ 3 ] := Point ( AStateEx . CurStartLeftPos + lTabWidth , lTabTopPos + lTabHeight )
    Points [ 4 ] := Point ( AStateEx . CurStartLeftPos , lTabTopPos + lTabHeight )
    ADest . Polygon ( Points )

    // Draw the outer border only in the top and right sides,
    // and bottom if unselected
    ADest . Pen . Style := psSolid
    ADest . Brush . Style := bsClear
    ADest . Pen . Color := ColorToRGB ( $009C9B91 )
    ADest . MoveTo ( AStateEx . CurStartLeftPos + 1 , lTabTopPos )
    ADest . LineTo ( AStateEx . CurStartLeftPos + lTabWidth - 5 , lTabTopPos )
    ADest . LineTo ( AStateEx . CurStartLeftPos + lTabWidth , lTabTopPos + 5 )
    ADest . LineTo ( AStateEx . CurStartLeftPos + lTabWidth , lTabTopPos + lTabHeight )

    // If it is selected, add a selection frame
    if IsSelected then:
        ADest . Pen . Color := ColorToRGB ( $00D6C731 )
        ADest . Pen . Style := psSolid
        ADest . Brush . Style := bsClear
        ADest . Rectangle ( AStateEx . CurStartLeftPos + 3 , lTabTopPos + 3 , AStateEx . CurStartLeftPos + lTabWidth - 5 , lTabTopPos + lTabHeight - 3 )

    // Now the text
    if IsAddButton then:
        lCaption := '+'
    else:
        lCaption := AStateEx . Tabs . Strings [ AStateEx . CurTabIndex ]
    ADest . TextOut ( AStateEx . CurStartLeftPos + 5 , lTabTopPos + 5 , lCaption )

initialization
RegisterDrawer ( TCDDrawerWinCE . Create , dsWinCE )
end.
