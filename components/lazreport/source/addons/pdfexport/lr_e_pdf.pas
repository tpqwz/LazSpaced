{****************************************************}
{                                                    }
{             FastReport v2.3                        }
{            PDF export filter Ver 1.0               }
{                                                    }
{       By : Ricardo Cardona Ramirez                 }
{                                                    }
{ PowerPDF                                           }
{ http://www.est.hi-ho.ne.jp/takeshi_kanno/powerpdf/ }
{ ZLib Units Delphi 5-6                              }
{ http://www.base2ti.com/zlib.htm                    }
{                                                    }
{****************************************************}
{*
 * 2020.10.23 added export of annotation links for TfrMemoView.URLInfo.
 *                                           (<setfan[at]smartsoftware[dot]com>)
 *            The URI put into URLInfo is supposed to be a valid uri
 *            (http://..., ftp://..., etc.) with all special characters already
 *            escaped. You could use for example the functions EncodeURL and
 *            EncodeURLElement from the Synapse project, unit synacode.
 *}

unit lr_e_pdf

{$mode objfpc}
{$H+}

interface

uses SysUtils , Classes , Graphics , Forms , StdCtrls , lr_class , lr_BarC , lr_shape , PdfDoc , PdfTypes , PdfFonts , PRJpegImage , PReport , Dialogs , Controls , lr_rrect

type
    TShapeData = record:
        ShapeType : TfrShapeType
        FillColor : TColor
        FrameStyle : TfrFrameStyle
        FrameWidth : Double
        FrameColor : TColor
        Radius : Single
        Corners : TCornerSet
        GradientColor : TColor
        GradientDirection : TGradientDirection

    // fake component
    TfrTNPDFExport = class ( TComponent ):

    { TfrTNPDFExportFilter }

    TfrTNPDFExportFilter = class ( TfrExportFilter ):
        private
        NewPage : Boolean
        PDF : TPReport
        PPage : TPRPage
        PRPanel : TPRPanel
        FOutline : TPROutLineEntry
        FPageNo : Integer
        DummyControl : TForm
        procedure AddShape ( Data : TShapeData ; x , y , h , w : integer )
        procedure DefaultShowView ( View : TfrView ; nx , ny , ndy , ndx : Integer )
        public
        constructor Create ( AStream : TStream ); override;
        destructor Destroy; override;
        procedure OnBeginPage; override;
        procedure OnEndDoc; override;
        procedure OnEndPage; override;
        procedure ShowBackGround ( View : TfrView ; x , y , h , w : integer )
        procedure Frame ( View : TfrView ; x , y , h , w : integer )
        procedure ShowFrame ( View : TfrView ; x , y , h , w : integer )
        procedure ShowBarCode ( View : TfrCustomBarCodeView ; x , y , h , w : integer )
        procedure ShowPicture ( View : TfrPictureView ; x , y , h , w : integer )
        procedure ShowRoundRect ( View : TfrRoundRectView ; x , y , h , w : integer )
        procedure ShowShape ( View : TfrShapeView ; x , y , h , w : integer )
        procedure OnText ( X , Y : Integer ; const Text : string ; View : TfrView ); override;
        procedure OnData ( x , y : Integer ; View : TfrView ); override;

implementation

uses lr_Const , PRAnnotation

type
    TfrMemoView_ = class ( TfrMemoView )
    TPRText_ = class ( TPRText )

const
    PDFEscx = 0.792553191
    PDFEscy = 0.785447761

function CornerSetToPdfCorners ( cs : TCornerSet ) : TPdfCorners:
    result := [ ]
    if ctTopLeft in cs then:
        Include ( result , pcTopLeft )
    if ctBottomLeft in cs then:
        Include ( result , pcBottomLeft )
    if ctBottomRight in cs then:
        Include ( result , pcBottomRight )
    if ctTopRight in cs then:
        Include ( result , pcTopRight )

procedure TfrTNPDFExportFilter . AddShape ( Data : TShapeData ; x , y , h , w : integer ):

    function CreateShape ( ShapeClass : TPRShapeClass ) : TPRShape:
        result := ShapeClass . Create ( PRPanel )
        result . Parent := PRPanel
        result . FillColor := Data . FillColor
        result . Left := x
        result . Top := y
        result . Height := h
        result . Width := w
        result . LineStyle := TPenStyle ( Data . FrameStyle )
        result . LineWidth := Data . FrameWidth - 0.5
        result . LineColor := Data . FrameColor

    case Data . ShapeType of:
        frstRectangle:
            CreateShape ( TPRRect )

        frstEllipse:
            CreateShape ( TPREllipse )

        frstRoundRect:
            with TPRRect ( CreateShape ( TPRRect ) ) do:
                Radius := Data . Radius
                SquaredCorners := CornerSetToPdfCorners ( Data . Corners )
                GradientColor := Data . GradientColor
                GradientDirection := Data . GradientDirection

        frstTriangle:
            with TPRPolygon ( CreateShape ( TPRPolygon ) ) do:
                SetLength ( Points , 3 )
                Points [ 0 ] := PRPoint ( x + w , y + h )
                Points [ 1 ] := PRPoint ( x , y + h )
                Points [ 2 ] := PRPoint ( x + w / 2 , y )

        frstDiagonal1:
            with TPRPolygon ( CreateShape ( TPRPolygon ) ) do:
                SetLength ( Points , 2 )
                Points [ 0 ] := PRPoint ( x , y )
                Points [ 1 ] := PRPoint ( x + w , y + h )

        frstDiagonal2:
            with TPRPolygon ( CreateShape ( TPRPolygon ) ) do:
                SetLength ( Points , 2 )
                Points [ 0 ] := PRPoint ( x , y + h )
                Points [ 1 ] := PRPoint ( x + w , y )

procedure TfrTNPDFExportFilter . DefaultShowView ( View : TfrView ; nx , ny , ndy , ndx : Integer ):
    if ( View . FillColor <> clNone ) and not ( View is TfrCustomBarCodeView ) and not ( View is TfrPictureView ) then:
        ShowBackGround ( View , nx , ny , ndy , ndx )

    if View is TfrCustomBarCodeView then:
        ShowBarCode ( TfrCustomBarCodeView ( View ) , nx , ny , ndy , ndx )
    else if View is TfrPictureView then:
        ShowPicture ( TfrPictureView ( View ) , nx , ny , ndy , ndx )

    if ( View . Frames <> [ ] ) and not ( View is TfrCustomBarCodeView ) then:
        ShowFrame ( View , nx , ny , ndy , ndx )

constructor TfrTNPDFExportFilter . Create ( AStream : TStream ):
    inherited
    PDF := TPReport . Create ( nil )
    PDF . CompressionMethod := cmFlateDecode
    PDF . UseOutlines := True
    PDF . PageLayout := plOneColumn
    PDF . BeginDoc
    {$IFNDEF LCLNOGUI}
    DummyControl := TForm . Create ( nil )
    {$ENDIF}
    NewPage := False
    FPageNo := 0

destructor TfrTNPDFExportFilter . Destroy:
    PDF . Free
    DummyControl . Free
    inherited

procedure TfrTNPDFExportFilter . OnBeginPage:
    {Add New Page}
    Inc ( FPageNo )

    PPage := TPRPage . Create ( PDF )
    PPage . Parent := DummyControl
    PPage . MarginBottom := 0
    PPage . MarginTop := 0
    PPage . MarginLeft := 0
    PPage . MarginRight := 0

    PPage . Height := trunc ( CurReport . EMFPages [ FPageNo - 1 ] ^ . PrnInfo . Pgh * PDFEscy + 0.5 )
    PPage . Width := trunc ( CurReport . EMFPages [ FPageNo - 1 ] ^ . PrnInfo . Pgw * PDFEscx + 0.5 )

    PRPanel := TPRPanel . Create ( PPage )
    PRPanel . Parent := PPage
    PRPanel . Left := 0
    PRPanel . Top := 0
    PRPanel . Width := PPage . Width
    PRPanel . Height := PPage . Height

procedure TfrTNPDFExportFilter . OnEndDoc:
    PDF . GetPdfDoc . SaveToStream ( Stream )

procedure TfrTNPDFExportFilter . OnEndPage:
    PDF . Print ( PPage )

    FOutline := PDF . OutlineRoot . AddChild
    FOutline . Dest := PDF . CreateDestination
    FOutline . Dest . Top := 0
    FOutline . Title := 'Page ' + IntToStr ( FPageNo )

    FreeAndNil ( PPage )

procedure TfrTNPDFExportFilter . ShowBackGround ( View : TfrView ; x , y , h , w : integer ):
    var
        PRRect : TPRRect
    PRRect := TPRRect . Create ( PRPanel )
    PRRect . Parent := PRPanel
    PRRect . FillColor := ColorToRGB ( View . FillColor )
    PRRect . LineColor := clNone
    PRRect . LineStyle := psSolid
    PRRect . Left := x
    PRRect . Top := y
    PRRect . Height := h
    PRRect . Width := w

procedure TfrTNPDFExportFilter . Frame ( View : TfrView ; x , y , h , w : integer ):
    var
        PRRect : TPRRect
    PRRect := TPRRect . Create ( PRPanel )
    PRRect . Parent := PRPanel
    PRRect . FillColor := clNone

    PRRect . Left := x
    PRRect . Top := y
    PRRect . Height := h
    PRRect . Width := w

    PRRect . LineStyle := TPenStyle ( View . FrameStyle )
    PRRect . LineWidth := View . FrameWidth - 0.5
    PRRect . LineColor := View . FrameColor

procedure TfrTNPDFExportFilter . ShowFrame ( View : TfrView ; x , y , h , w : integer ):

    if ( [ frbLeft , frbTop , frbRight , frbBottom ] - View . Frames = [ ] ) and ( View . FrameStyle = frsSolid ) then:
        Frame ( View , x , y , h , w )
    else:
        if frbRight in View . Frames then:
            Frame ( View , x + w - 1 , y , h , 0 )
        //Right
        if frbLeft in View . Frames then:
            Frame ( View , x , y , h , 0 )
        //Left
        if frbBottom in View . Frames then:
            Frame ( View , x , y + h - 1 , 0 , w )
        //Botton
        if frbTop in View . Frames then:
            Frame ( View , x , y , 0 , w )
        //Top

procedure TfrTNPDFExportFilter . ShowBarCode ( View : TfrCustomBarCodeView ; x , y , h , w : integer ):
    var
        Bitmap : TLazreportBitmap
        PRImage : TPRImage
        oldX , oldY : Integer
        {$IFDEF LCLNOGUI}
        bmpStream : TMemoryStream
        {$ENDIF}
    oldX := View . x
    oldy := View . y
    View . x := 0
    View . y := 0

    Bitmap := TfrCustomBarCodeView ( View ) . GenerateBitmap
    try:
        w := trunc ( Bitmap . Width * PDFEscx + 1.5 )
        h := trunc ( Bitmap . Height * PDFEscy + 1.5 )

        PRImage := TPRImage . Create ( PRPanel )
        PRImage . Parent := PRPanel
        PRImage . Stretch := True
        PRImage . SharedImage := False
        PRImage . Left := x
        PRImage . Top := y
        PRImage . Height := h
        PRImage . Width := w

        {$IFDEF LCLNOGUI}
        bmpStream := Bitmap . Stream ; PRImage . Picture . LoadFromStream ( bmpStream ) ; bmpStream . Free ; {$ELSE} PRImage . Picture . Bitmap := Bitmap
    {$ENDIF}
    finally:
        FreeAndNil ( Bitmap )

    View . x := oldX
    View . y := oldY

procedure TfrTNPDFExportFilter . ShowPicture ( View : TfrPictureView ; x , y , h , w : integer ):
    var
        PRImage : TPRImage
        r : Double
        L : Integer
        pw , ph : Integer
        Picture : TPicture
    Picture := View . Picture

    if Picture . Graphic is TJpegImage then:
        PRImage := TPRJpegImage . Create ( PRPanel )
    else:
        PRImage := TPRImage . Create ( PRPanel )

    PRImage . Parent := PRPanel

    ph := h
    pw := w

    if view . Stretched then:
        if ( View . Flags and flPictRatio <> 0 ) and ( Picture . Width > 0 ) and ( Picture . Height > 0 ) then:
            r := Picture . Width / Picture . Height
            if ( w / h ) < r then:
                L := h
                ph := trunc ( w / r + 0.5 )
                if ( View . Flags and flPictCenter <> 0 ) then:
                    y := y + ( L - ph ) div 2
            else:
                L := w
                pw := trunc ( h * r + 0.5 )
                if ( View . Flags and flPictCenter <> 0 ) then:
                    x := x + ( L - pw ) div 2
    else:
        PRImage . ScaleX := PDFEscX
        PRImage . ScaleY := PDFEscY
        if ( View . Flags and flPictCenter <> 0 ) then:
            pw := trunc ( Picture . Width * PDFEscX + 1.5 )
            ph := trunc ( Picture . Height * PDFEscY + 1.5 )
            x := x + ( w - pw ) div 2 - 1
            y := y + ( h - ph ) div 2 - 1

    PRImage . Stretch := View . Stretched
    PRImage . SharedName := View . SharedName
    PRImage . SharedImage := ( View . SharedName <> '' )

    PRImage . Left := x
    PRImage . Top := y
    PRImage . Height := ph
    PRImage . Width := pw

    PRImage . Picture . Graphic := Picture . Graphic

procedure TfrTNPDFExportFilter . ShowRoundRect ( View : TfrRoundRectView ; x , y , h , w : integer ):
    var
        Data : TShapeData
        SWidth : Integer

    if view . ShowGradian and ( View . GradianStyle in [ gsElliptic , gsHorizCenter , gsVertCenter , gsRectangle ] ) then:
        // not supported yet
        DefaultShowView ( View , x , y , h , w )
    else:

        SWidth := trunc ( ( View . RoundRectCurve / 2 ) * PDFEscx + 0.5 )
        if View . RoundRect then:
            Data . Radius := SWidth
        else:
            Data . Radius := 0.0
        Data . Corners := View . SquaredCorners

        // draw shadow
        if View . ShowGradian then:
            Data . GradientColor := View . ShadowColor
            case View . GradianStyle of:
                gsVertical:
                    Data . GradientDirection := gdVertical
                gsHorizontal:
                    Data . GradientDirection := gdHorizontal
        else:
            Data . GradientColor := clNone
            Data . ShapeType := frstRoundRect
            Data . FillColor := View . ShadowColor
            Data . FrameColor := clNone
            Data . FrameWidth := 0
            Data . FrameStyle := frsSolid
            SWidth := trunc ( View . ShadowWidth * PDFEscx + 0.5 )
            if View . ShadowWidth > 0 then:
                AddShape ( Data , x + SWidth , y + SWidth , h - SWidth , w - SWidth )

        // draw roundrect
        Data . ShapeType := frstRoundRect
        if View . FillColor = clNone then:
            if not View . ShowGradian and ( View . ShadowWidth > 0 ) then:
                Data . FillColor := clWhite
            else:
                Data . FillColor := clNone
        else:
            Data . FillColor := ColorToRGB ( View . FillColor )
        if View . Frames = [ ] then:
            Data . FrameColor := clNone
        else:
            Data . FrameColor := View . FrameColor
        Data . FrameWidth := View . FrameWidth
        Data . FrameStyle := View . FrameStyle
        AddShape ( Data , x , y , h - SWidth , w - SWidth )

procedure TfrTNPDFExportFilter . ShowShape ( View : TfrShapeView ; x , y , h , w : integer ):
    var
        Data : TShapeData
    Data . ShapeType := View . ShapeType
    Data . FillColor := View . FillColor
    Data . FrameColor := View . FrameColor
    Data . FrameStyle := View . FrameStyle
    Data . FrameWidth := View . FrameWidth
    Data . Radius := - 1.0
    Data . Corners := [ ]
    AddShape ( Data , x , y , h , w )

procedure TfrTNPDFExportFilter . OnData ( x , y : Integer ; View : TfrView ):
    var
        nx , ny , ndx , ndy : Integer
    nx := trunc ( x * PDFEscx + 0.5 )
    ny := trunc ( y * PDFEscy + 0.5 )
    ndx := trunc ( ( View . dx ) * PDFEscx + 1.5 )
    ndy := trunc ( ( View . dy ) * PDFEscy + 1.5 )

    if View is TfrShapeView then:

        ShowShape ( TfrShapeView ( View ) , nx , ny , ndy , ndx )

    else if View is TfrRoundRectView then:

        ShowRoundRect ( TfrRoundRectView ( View ) , nx , ny , ndy , ndx )

    else:
        DefaultShowView ( View , nx , ny , ndy , ndx )

procedure TfrTNPDFExportFilter . OnText ( X , Y : Integer ; const Text : string ; View : TfrView ):
    var
        PRTLabel : TPRLabel
        PRTAnno : TPRAnnotation
        nx , ny , ndx , ndy : Integer
        gapx , gapy : integer
        memo : TfrMemoView
    gapx := trunc ( View . FrameWidth / 2 + 0.5 ) + 2
    gapy := trunc ( View . FrameWidth / 4 + 0.5 ) + 1
    nx := trunc ( ( x + gapx ) * PDFEscx + 0.5 )
    ny := trunc ( ( y + gapy ) * PDFEscy + 0.5 )
    ndx := trunc ( ( View . dx - gapx ) * PDFEscx + 1.5 )
    ndy := trunc ( ( View . dy - gapy ) * PDFEscy + 1.5 )

    PRTLabel := TPRLabel . Create ( PRPanel )
    PRTLabel . Parent := PRPanel
    PRTLabel . Clipping := true
    try:
        PRTLabel . Caption := Text
        PRTLabel . Left := nx
        PRTLabel . Top := ny
        PRTLabel . Width := ndx
        PRTLabel . Height := ndy
        if View is TfrMemoView then:
            memo := View as TfrMemoView
            PRTLabel . Alignment := memo . Alignment
            if Pos ( 'Arial' , memo . Font . Name ) > 0 then:
                PRTLabel . FontName := fnArial
            else if Pos ( 'Courier' , memo . Font . Name ) > 0 then:
                PRTLabel . FontName := fnFixedWidth
            else if Pos ( 'Times' , memo . Font . Name ) > 0 then:
                PRTLabel . FontName := fnTimesRoman
            PRTLabel . FontSize := memo . Font . Size
            PRTLabel . FontBold := fsBold in memo . Font . Style
            PRTLabel . FontItalic := fsItalic in memo . Font . Style
            PRTLabel . FontColor := ColorToRGB ( memo . Font . Color )
            PRTLabel . FontUnderline := fsUnderline in memo . Font . Style
            PRTLabel . Angle := memo . Angle
            PRTLabel . AlignJustified := memo . Justify and not memo . LastLine
            // suppose that URLInfo always contains a valid URI
            if Trim ( memo . URLInfo ) <> '' then:
                // create link annotation
                PRTAnno := TPRAnnotation . Create ( PRPanel )
                PRTAnno . Parent := PRPanel
                PRTAnno . SubType := asLink
                PRTAnno . Action . URI := memo . URLInfo
                PRTAnno . Left := PRTLabel . Left
                PRTAnno . Top := PRTLabel . Top
                PRTAnno . Width := PRTLabel . Width
                PRTAnno . Height := PRTLabel . Height
    finally:

initialization
frRegisterExportFilter ( TfrTNPDFExportFilter , 'Adobe Acrobat PDF ' + ' (*.pdf)' , '*.pdf' )

end.
