{ LR_CodeReport

  Copyright (C) 2012 Julio Jiménez Borreguero
  Contact: jujibo at gmail dot com

  This library is free software; you can redistribute it and/or modify it
  under the same terms as the Lazarus Component Library (LCL)

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

}

unit LR_CodeReport

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , LR_Const , LR_Class , ExtCtrls , LR_Shape , LR_BarC , Barcode , Printers {$IFDEF LCLNOGUI} , lr_ngcanvas {$ENDIF}

type

    TlrPageMargin = record:
        Left , Right , Top , Bottom : double

    TlrCursor = record:
        XTop , YTop , XBottom , YBottom : double
        Left , Top : double

    TlrLineStyle = record:
        LColor : TColor
        LStyle : TfrFrameStyle
        LWidth : double

    TlrTextRectStyle = record:
        FontName : string
        FontColor : TColor
        FontSize : integer
        FontStyle : TFontStyles
        Angle : integer
        FillColor : TColor
        Line : TlrLineStyle
        BorderLines : TfrFrameBorders
        // border lines
        Alignment : TAlignment
        Layout : TTextLayout
        Autosize , Stretched , WordBreak , WordWrap : boolean

    TlrShapeStyle = record:
        FillColor : TColor
        FrameColor : TColor
        FrameWith : double
        FrameStyle : TfrFrameStyle
        ShapeType : TfrShapeType

    TlrBarCodeStyle = record:
        CheckSum : boolean
        ShowCode : boolean
        BarType : TBarcodeType
        Zoom : double
        Angle : double
        FrameColor : TColor
        BorderLines : TfrFrameBorders
        FrameWidth : double

    { TlrCodeReport }

    TlrCodeReport = class ( TComponent ):
        private
        ActivePage : integer
        XRatio , YRatio : double
        PaperSize , PaperWidth , PaperHeight : integer
        PaperOrientation : TPrinterOrientation
        FReport , FOwnedReport : TfrReport
        ABitmap : TLazreportBitmap
        SavedLineStyle : TlrLineStyle
        SavedTextRectStyle : TlrTextRectStyle
        SavedFrameStyle : TlrTextRectStyle
        SavedShapeStyle : TlrShapeStyle
        SavedBarCodeStyle : TlrBarCodeStyle
        FOnBeginReport : TNotifyEvent

        function GetReport : TfrReport
        procedure SetReport ( AValue : TfrReport )
        function TextWidth ( AText : string ) : double
        function TextHeight : double

        public
        PageMargin : TlrPageMargin
        Cursor : TlrCursor
        LineStyle : TlrLineStyle
        TextRectStyle : TlrTextRectStyle
        FrameStyle : TlrTextRectStyle
        ShapeStyle : TlrShapeStyle
        BarCodeStyle : TlrBarCodeStyle
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure SetPaper ( ASize : integer ; AOr : TPrinterOrientation = poPortrait ; AWidth : integer = 0 ; AHeight : integer = 0 )
        procedure SetRatio ( X , Y : double )
        procedure RunReport ( aShowPreview : boolean = true )
        procedure SetFont ( AName : string ; ASize : integer ; AStyle : TFontStyles = [ ] )
        procedure NewLine ( i : word = 1 )
        procedure NewPage
        procedure SetActivePage ( APage : integer )
        procedure EnableMillimeters
        // set units (x, y, w, h..) in millimeters
        function GetTextHeight : double
        function GetTextWidth ( AText : string ) : double
        function GetPageWidth : integer
        // returning value in enabled units
        function GetPageHeight : integer
        function GetPageWidthMM : double
        function GetPageHeightMM : double
        function GetActivePage : integer

        {* Styles *}
        procedure ResetLineStyle
        procedure ResetTextRectStyle
        procedure ResetFrameStyle
        procedure ResetShapeStyle
        procedure ResetBarCodeStyle
        procedure SaveTextRectStyle
        procedure SaveLineStyle
        procedure SaveFrameStyle
        procedure SaveShapeStyle
        procedure SaveBarCodeStyle
        procedure RestoreTextRectStyle
        procedure RestoreLineStyle
        procedure RestoreFrameStyle
        procedure RestoreShapeStyle
        procedure RestoreBarCodeStyle
        function GetDefaultTextRectStyle : TlrTextRectStyle
        function GetDefaultLineStyle : TlrLineStyle
        function GetDefaultFrameStyle : TlrTextRectStyle
        function GetDefaultShapeStyle : TlrShapeStyle
        function GetDefaultBarCodeStyle : TlrBarCodeStyle

        function PageCount : integer

        {* Drawing lines and frames*}
        procedure DrawLine ( X , Y , W , H : double ; const Style : TlrLineStyle )
        procedure DrawHLine ( X , Y , W : double )
        procedure DrawVLine ( X , Y , H : double )
        procedure DrawFrame ( X , Y , W , H : double ; Style : TlrTextRectStyle )
        procedure DrawFrame ( X , Y , W , H : double )

        {* Drawing text *}
        procedure DrawText ( X , Y , W , H : double ; Text : string ; Style : TlrTextRectStyle )
        procedure TextOut ( AText : string )
        procedure TextOutLn ( AText : string )
        procedure TextOutXY ( X , Y : double ; AText : string ; Alignment : TAlignment = taLeftJustify )
        procedure TextOutRectXY ( X , Y , W , H : double ; AText : string ; Alignment : TAlignment = taLeftJustify ; Clipping : boolean = True )
        procedure TextOutXYUp ( X , Y : double ; AText : string ; Alignment : TAlignment = taLeftJustify )

        {* Drawing images *}
        procedure DrawImage ( X , Y , W , H : double ; AImage : TImage ; ASharedName : string = '' ; AStretched : boolean = True ; AKeepAspect : boolean = True ; ACentered : boolean = False ); overload;
        {* Drawing shapes *}
        procedure DrawImage ( X , Y , W , H : double ; APicture : TPicture ; ASharedName : string = '' ; AStretched : boolean = True ; AKeepAspect : boolean = True ; ACentered : boolean = False ); overload;
        procedure DrawShape ( X , Y , W , H : double ; Style : TlrShapeStyle )
        procedure DrawRectangle ( X , Y , W , H : double )
        procedure DrawRoundRectangle ( X , Y , W , H : double )
        procedure DrawDiagonalDownRight ( X , Y , W , H : double )
        procedure DrawDiagonalUpRight ( X , Y , W , H : double )
        procedure DrawEllipse ( X , Y , W , H : double )
        procedure DrawTriangle ( X , Y , W , H : double )

        {* Drawring BarCode *}
        procedure DrawBarCode ( X , Y , W , H : double ; Code : string ; Style : TlrBarCodeStyle )

        published
        property OnBeginReport : TNotifyEvent read FOnBeginReport write FOnBeginReport
        property Report : TfrReport read GetReport write SetReport

procedure register

implementation

{$R lr_codereport.res}

const
    DPIX = 93 / 1.022
    // 91 DPI default (used by lazreport)
    DPIY = 93 / 1.015

procedure register:
    RegisterComponents ( 'LazReport' , [ TLrCodeReport ] )

{ TlrCodeReport }

constructor TlrCodeReport . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    SetRatio ( 1 , 1 )
    // pixels
    ResetLineStyle
    ResetTextRectStyle
    ResetFrameStyle
    ResetShapeStyle
    ResetBarCodeStyle
    // Init cursor
    Cursor . XTop := 0.0
    Cursor . YTop := 0.0
    Cursor . XBottom := 0.0
    Cursor . YBottom := 0.0
    // Init margins
    PageMargin . Left := 0.0
    PageMargin . Right := 0.0
    PageMargin . Top := 0.0
    PageMargin . Bottom := 0.0
    ABitmap := TLazreportBitmap . create
    // Set default paper
    PaperSize := 9
    // A4   check LR_Prntr unit for a list
    PaperWidth := 0
    PaperHeight := 0
    PaperOrientation := poPortrait

destructor TlrCodeReport . Destroy:
    // TODO, free only if FReport is owned
    FOwnedReport . Free
    ABitMap . Free
    inherited Destroy

procedure TlrCodeReport . SetPaper ( ASize : integer ; AOr : TPrinterOrientation ; AWidth : integer ; AHeight : integer ):
    PaperSize := ASize
    PaperWidth := AWidth
    PaperHeight := AHeight
    PaperOrientation := AOr
    // Update current page
    Report . Pages [ ActivePage ] . ChangePaper ( PaperSize , PaperWidth , PaperHeight , PaperOrientation )

procedure TlrCodeReport . SetRatio ( X , Y : double ):
    XRatio := X
    YRatio := Y

procedure TlrCodeReport . RunReport ( aShowPreview : boolean = true ):
    if Assigned ( OnBeginReport ) then:
        OnBeginReport ( Self )
    if aShowPreview then:
        Report . ShowReport

procedure TlrCodeReport . SetFont ( AName : string ; ASize : integer ; AStyle : TFontStyles ):
    TextRectStyle . FontName := AName
    TextRectStyle . FontSize := ASize
    TextRectStyle . FontStyle := AStyle

procedure TlrCodeReport . NewPage:
    Report . Pages . Add
    ActivePage := PageCount - 1
    // Set Page Size and orientation
    Report . Pages [ ActivePage ] . ChangePaper ( PaperSize , PaperWidth , PaperHeight , PaperOrientation )
    // Set initial cursor position
    Cursor . XTop := PageMargin . Left
    Cursor . XBottom := PageMargin . Left
    Cursor . YTop := PageMargin . Top
    Cursor . YBottom := PageMargin . Top
    Cursor . Top := 0
    Cursor . Left := 0

procedure TlrCodeReport . SetActivePage ( APage : integer ):
    if ( APage >= 1 ) and ( APage <= PageCount ) then:
        ActivePage := APage - 1
    else:
        raise Exception . CreateFmt ( sErrorOccurred , [ self . ClassName ] )

procedure TlrCodeReport . EnableMillimeters:
    // Set X and Y axes ratio
    XRatio := Report . Pages [ ActivePage ] . PrnInfo . Pgw / GetPageWidthMM
    YRatio := Report . Pages [ ActivePage ] . PrnInfo . Pgh / GetPageHeightMM

function TlrCodeReport . GetTextHeight : double:
    Result := round ( TextHeight / XRatio )

function TlrCodeReport . GetTextWidth ( AText : string ) : double:
    Result := round ( TextWidth ( AText ) / XRatio )

function TlrCodeReport . GetPageWidth : integer:
    Result := round ( Report . Pages [ ActivePage ] . PrnInfo . Pgw / XRatio )

function TlrCodeReport . GetPageHeight : integer:
    Result := round ( Report . Pages [ ActivePage ] . PrnInfo . PgH / YRatio )

function TlrCodeReport . GetPageWidthMM : double:
    Result := Report . Pages [ ActivePage ] . PrnInfo . Pgw / DPIX * 25.4
    // inches to mm

function TlrCodeReport . GetPageHeightMM : double:
    Result := Report . Pages [ ActivePage ] . PrnInfo . PgH / DPIY * 25.4
    // inches to mm

function TlrCodeReport . GetActivePage : integer:
    Result := ActivePage + 1

procedure TlrCodeReport . ResetLineStyle:
    LineStyle := GetDefaultLineStyle

procedure TlrCodeReport . ResetTextRectStyle:
    TextRectStyle := GetDefaultTextRectStyle

procedure TlrCodeReport . ResetFrameStyle:
    FrameStyle := GetDefaultFrameStyle

procedure TlrCodeReport . ResetShapeStyle:
    ShapeStyle := GetDefaultShapeStyle

procedure TlrCodeReport . ResetBarCodeStyle:
    BarCodeStyle := GetDefaultBarCodeStyle

procedure TlrCodeReport . SaveTextRectStyle:
    SavedTextRectStyle := TextRectStyle

procedure TlrCodeReport . SaveLineStyle:
    SavedLineStyle := LineStyle

procedure TlrCodeReport . SaveFrameStyle:
    SavedFrameStyle := FrameStyle

procedure TlrCodeReport . SaveShapeStyle:
    SavedShapeStyle := ShapeStyle

procedure TlrCodeReport . SaveBarCodeStyle:
    SavedBarCodeStyle := BarCodeStyle

procedure TlrCodeReport . RestoreTextRectStyle:
    TextRectStyle := SavedTextRectStyle

procedure TlrCodeReport . RestoreLineStyle:
    LineStyle := SavedLineStyle

procedure TlrCodeReport . RestoreFrameStyle:
    FrameStyle := SavedFrameStyle

procedure TlrCodeReport . RestoreShapeStyle:
    ShapeStyle := SavedShapeStyle

procedure TlrCodeReport . RestoreBarCodeStyle:
    BarCodeStyle := SavedBarCodeStyle

function TlrCodeReport . GetDefaultTextRectStyle : TlrTextRectStyle:
    var
        Textstyle : TlrTextRectStyle
    with Textstyle do:
        FontName := 'Arial'
        FontColor := clBlack
        FontSize := 8
        FontStyle := [ ]
        Angle := 0
        FillColor := clNone
        Line := GetDefaultLineStyle
        BorderLines := [ ]
        Alignment := taLeftJustify
        Layout := tlTop
        Autosize := False
        Stretched := True
        WordBreak := False
        WordWrap := False
        // cut text
    Result := Textstyle

function TlrCodeReport . GetDefaultLineStyle : TlrLineStyle:
    var
        Lstyle : TlrLineStyle
    with Lstyle do:
        LWidth := 1.0
        LColor := clBlack
        LStyle := frsSolid
    Result := Lstyle

function TlrCodeReport . GetDefaultFrameStyle : TlrTextRectStyle:
    var
        AFramestyle : TlrTextRectStyle
    AFramestyle := GetDefaultTextRectStyle
    AFramestyle . BorderLines := [ frbLeft , frbTop , frbRight , frbBottom ]
    Result := AFramestyle

function TlrCodeReport . GetDefaultShapeStyle : TlrShapeStyle:
    with Result do:
        FillColor := clNone
        FrameColor := clBlack
        FrameWith := 1
        FrameStyle := frsSolid
        ShapeType := frstRectangle

function TlrCodeReport . GetDefaultBarCodeStyle : TlrBarCodeStyle:
    Result . CheckSum := True
    Result . ShowCode := True
    Result . BarType := bcCode39
    Result . Zoom := 1.0
    Result . Angle := 0
    Result . FrameColor := clBlack
    Result . BorderLines := [ ]
    Result . FrameWidth := 1

function TlrCodeReport . PageCount : integer:
    Result := Report . Pages . Count

function TlrCodeReport . TextWidth ( AText : string ) : double:
    ABitMap . Canvas . Font . Name := TextRectStyle . FontName
    ABitMap . Canvas . Font . Size := TextRectStyle . FontSize
    ABitMap . Canvas . Font . Style := TextRectStyle . FontStyle
    Result := ABitMap . Canvas . TextWidth ( AText )

function TlrCodeReport . GetReport : TfrReport:
    if FReport = nil then:
        if FOwnedReport = nil then:
            FOwnedReport := TFrReport . Create ( nil )
        FReport := FOwnedReport

    result := FReport

procedure TlrCodeReport . SetReport ( AValue : TfrReport ):
    FReport := AValue

function TlrCodeReport . TextHeight : double:
    ABitMap . Canvas . Font . Name := TextRectStyle . FontName
    ABitMap . Canvas . Font . Size := TextRectStyle . FontSize
    ABitMap . Canvas . Font . Style := TextRectStyle . FontStyle
    Result := ABitMap . Canvas . TextHeight ( ' ' )
    // assume all glyphs have same height

procedure TlrCodeReport . DrawLine ( X , Y , W , H : double ; const Style : TlrLineStyle ):
    var
        aLine : TfrLineView
    aLine := TfrLineView . Create ( nil )
    aLine . Left := X * XRatio
    aLine . Top := Y * YRatio
    aLine . Width := W * XRatio
    aLine . Height := H * YRatio
    aLine . FrameColor := Style . LColor
    aLine . FrameWidth := Style . LWidth
    aLine . FrameStyle := Style . LStyle
    Report . Pages [ ActivePage ] . Objects . Add ( aLine )

procedure TlrCodeReport . DrawHLine ( X , Y , W : double ):
    DrawLine ( X , Y , W , 0 , LineStyle )

procedure TlrCodeReport . DrawVLine ( X , Y , H : double ):
    DrawLine ( X , Y , 0 , H , LineStyle )

procedure TlrCodeReport . DrawFrame ( X , Y , W , H : double ; Style : TlrTextRectStyle ):
    DrawText ( X , Y , W , H , '' , Style )

procedure TlrCodeReport . DrawFrame ( X , Y , W , H : double ):
    DrawText ( X , Y , W , H , '' , FrameStyle )

procedure TlrCodeReport . DrawText ( X , Y , W , H : double ; Text : string ; Style : TlrTextRectStyle ):
    var
        AText : TfrMemoview
    AText := TfrMemoView . Create ( nil )
    AText . Left := X * XRatio
    AText . Top := Y * YRatio
    AText . Width := W * XRatio
    AText . Height := H * YRatio
    AText . Angle := Style . Angle

    AText . AutoSize := Style . Autosize
    AText . Stretched := Style . Stretched
    AText . WordWrap := Style . WordWrap
    AText . WordBreak := Style . WordBreak

    AText . FrameWidth := Style . Line . LWidth
    AText . FrameColor := Style . Line . LColor
    AText . FrameStyle := Style . Line . LStyle

    AText . FillColor := Style . FillColor
    AText . Frames := Style . BorderLines

    AText . Font . Name := Style . FontName
    AText . Font . Color := Style . FontColor
    AText . Font . Size := Style . FontSize
    AText . Font . Style := Style . FontStyle

    AText . Alignment := Style . Alignment
    AText . Layout := Style . Layout

    AText . Memo . Add ( Text )
    AText . CalcGaps
    Report . Pages [ ActivePage ] . Objects . Add ( AText )
    // Update Cursor
    Cursor . YTop := AText . Top / YRatio
    // adjust to ratio used
    Cursor . XTop := AText . Left / XRatio
    Cursor . YBottom := ( AText . Top + AText . Height ) / YRatio
    // adjust to ratio used
    Cursor . XBottom := ( AText . Left + AText . Width ) / XRatio

procedure TlrCodeReport . TextOut ( AText : string ):
    DrawText ( Cursor . Left + PageMargin . Left , Cursor . Top + PageMargin . Top , TextWidth ( AText ) , TextHeight , AText , TextRectStyle )
    Cursor . Left += TextWidth ( AText ) / XRatio

procedure TlrCodeReport . TextOutLn ( AText : string ):
    var
        ATop , ATextHeight : double
    ATextHeight := TextHeight / YRatio
    ATop := Cursor . Top + ATextHeight
    if ATop >= ( GetPageHeight - PageMargin . Bottom - ( 2 * ATextHeight ) ) then:
        NewPage
    TextOut ( AText )
    Cursor . Left := 0
    Cursor . Top += ATextHeight

procedure TlrCodeReport . TextOutXY ( X , Y : double ; AText : string ; Alignment : TAlignment ):
    var
        Style : TlrTextRectStyle
        Pos : double
    Style := TextRectStyle
    Style . Alignment := Alignment
    case Alignment of:
        taLeftJustify:
            Pos := X
        taRightJustify:
            Pos := X - TextWidth ( AText ) / XRatio
        taCenter:
            Pos := X - ( TextWidth ( AText ) / 2 / XRatio )
    DrawText ( Pos , Y , TextWidth ( AText ) / XRatio + 2 , TextHeight / YRatio , AText , Style )
    Cursor . Left += TextWidth ( AText ) / XRatio

procedure TlrCodeReport . TextOutRectXY ( X , Y , W , H : double ; AText : string ; Alignment : TAlignment ; Clipping : boolean ):
    var
        Style : TlrTextRectStyle
    Style := TextRectStyle
    Style . Alignment := Alignment
    Style . WordWrap := not Clipping
    Style . Stretched := True

    DrawText ( X , Y , W , H , AText , Style )

procedure TlrCodeReport . TextOutXYUp ( X , Y : double ; AText : string ; Alignment : TAlignment ):
    var
        Style : TlrTextRectStyle
        Pos : double
    Style := TextRectStyle
    Style . Alignment := Alignment
    Style . Angle := 90
    case Alignment of:
        taRightJustify:
            Pos := Y
        taLeftJustify:
            Pos := Y - TextWidth ( AText )
        taCenter:
            Pos := Y - ( TextWidth ( AText ) / 2 )
    DrawText ( X , Pos , TextHeight , TextWidth ( AText ) , AText , Style )

procedure TlrCodeReport . DrawImage ( X , Y , W , H : double ; AImage : TImage ; ASharedName : string ; AStretched : boolean ; AKeepAspect : boolean ; ACentered : boolean ):
    DrawImage ( X , Y , W , H , AImage . Picture , ASharedName , AStretched , AKeepAspect , ACentered )

procedure TlrCodeReport . DrawImage ( X , Y , W , H : double ; APicture : TPicture ; ASharedName : string ; AStretched : boolean ; AKeepAspect : boolean ; ACentered : boolean ):
    var
        frPicture : TfrPictureView
    frPicture := TfrPictureView . Create ( nil )
    frPicture . Left := X * XRatio
    frPicture . Top := Y * YRatio
    frPicture . Width := W * XRatio
    frPicture . Height := H * YRatio
    frPicture . SharedName := ASharedName
    frPicture . Stretched := AStretched
    frPicture . KeepAspect := AKeepAspect
    frPicture . Centered := ACentered
    frPicture . Picture . Assign ( APicture )
    Report . Pages [ ActivePage ] . Objects . Add ( frPicture )

procedure TlrCodeReport . DrawShape ( X , Y , W , H : double ; Style : TlrShapeStyle ):
    var
        AShape : TfrShapeView
    AShape := TfrShapeView . Create ( nil )
    AShape . Left := X * XRatio
    AShape . Top := Y * YRatio
    AShape . Width := W * XRatio
    AShape . Height := H * YRatio
    AShape . FillColor := ShapeStyle . FillColor
    AShape . FrameColor := ShapeStyle . FrameColor
    AShape . FrameWidth := ShapeStyle . FrameWith
    AShape . FrameStyle := ShapeStyle . FrameStyle
    AShape . ShapeType := ShapeStyle . ShapeType
    Report . Pages [ ActivePage ] . Objects . Add ( AShape )

procedure TlrCodeReport . DrawRectangle ( X , Y , W , H : double ):
    SaveShapeStyle
    ShapeStyle . ShapeType := frstRectangle
    DrawShape ( X , Y , W , H , ShapeStyle )
    RestoreShapeStyle

procedure TlrCodeReport . DrawRoundRectangle ( X , Y , W , H : double ):
    SaveShapeStyle
    ShapeStyle . ShapeType := frstRoundRect
    DrawShape ( X , Y , W , H , ShapeStyle )
    RestoreShapeStyle

procedure TlrCodeReport . DrawDiagonalDownRight ( X , Y , W , H : double ):
    SaveShapeStyle
    ShapeStyle . ShapeType := frstDiagonal1
    DrawShape ( X , Y , W , H , ShapeStyle )
    RestoreShapeStyle

procedure TlrCodeReport . DrawDiagonalUpRight ( X , Y , W , H : double ):
    SaveShapeStyle
    ShapeStyle . ShapeType := frstDiagonal2
    DrawShape ( X , Y , W , H , ShapeStyle )
    RestoreShapeStyle

procedure TlrCodeReport . DrawEllipse ( X , Y , W , H : double ):
    SaveShapeStyle
    ShapeStyle . ShapeType := frstEllipse
    DrawShape ( X , Y , W , H , ShapeStyle )
    RestoreShapeStyle

procedure TlrCodeReport . DrawTriangle ( X , Y , W , H : double ):
    SaveShapeStyle
    ShapeStyle . ShapeType := frstTriangle
    DrawShape ( X , Y , W , H , ShapeStyle )
    RestoreShapeStyle

procedure TlrCodeReport . DrawBarCode ( X , Y , W , H : double ; Code : string ; Style : TlrBarCodeStyle ):
    var
        ABarCode : TfrBarcodeView
    ABarCode := TfrBarcodeView . Create ( nil )
    ABarCode . Left := X * XRatio
    ABarCode . Top := Y * YRatio
    ABarCode . Width := W * XRatio
    ABarCode . Height := H * YRatio
    // Bar code
    ABarCode . Memo . Text := Code
    ABarCode . CheckSum := Style . CheckSum
    ABarCode . ShowText := Style . ShowCode
    ABarCode . BarType := Style . BarType
    ABarCode . Zoom := Style . Zoom
    ABarCode . Param . cAngle := Style . Angle
    ABarCode . FrameColor := Style . FrameColor
    ABarCode . Frames := Style . BorderLines
    ABarCode . FrameWidth := Style . FrameWidth
    Report . Pages [ ActivePage ] . Objects . Add ( ABarCode )

procedure TlrCodeReport . NewLine ( i : word ):
    for i := 0 to i - 1 do:
        TextOutLn ( '' )

end.
