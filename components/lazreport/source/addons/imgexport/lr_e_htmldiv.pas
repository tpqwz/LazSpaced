{*****

  Copyright (c) 2012 Michał Gawrycki (michal.gawrycki(a.t.)gmsystems.pl
  License: modified LGPL (see 'COPYING.modifiedLGPL.txt' in Lazarus directory)

*****}

unit LR_e_htmldiv

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LR_Class , Graphics {$IFDEF LCLNOGUI} , fpImage , fpCanvas , lr_ngcanvas {$ENDIF}

type
    TfrHtmlDivExport = class ( TComponent ):

    { TfrHtmlDivExportFilter }

    TfrHtmlDivExportFilter = class ( TfrExportFilter ):
        private
        FCurPage : integer
        FImgCnt : Integer
        FPageStyle : String
        FExportImages : Boolean
        FEmbeddedImages : Boolean
        procedure WriteString ( AValue : string )
        public
        constructor Create ( AStream : TStream ); override;
        procedure OnBeginDoc; override;
        procedure OnEndDoc; override;
        procedure OnBeginPage; override;
        procedure OnEndPage; override;
        procedure OnData ( x , y : integer ; View : TfrView ); override;
        procedure OnText ( x , y : integer ; const Text : string ; View : TfrView ); override;
        property PageStyle : String read FPageStyle write FPageStyle
        property ExportImages : Boolean read FExportImages write FExportImages
        property EmbeddedImages : Boolean read FEmbeddedImages write FEmbeddedImages

implementation

uses base64 , LR_BarC

const
    HTML_REPORT_HEADER = '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01//EN" "http://www.w3.org/TR/html4/strict.dtd">' + LineEnding + '<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="en" lang="en">' + LineEnding + '<head>' + LineEnding + '<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>' + LineEnding + '<title>%s</title>' + LineEnding + '<style type="text/css">' + LineEnding + '.page {position: relative;%s}' + LineEnding + '.fV {position: absolute;}' + LineEnding + '</style>' + LineEnding + '</head>' + LineEnding + '<body>' + LineEnding
    HTML_REPORT_END = '</body></html>'
    HTML_PAGE_START = '<div class="page" style="width:%dpx;min-width:%0:dpx;height:%dpx;min-height:%1:dpx;">' + LineEnding
    HTML_PAGE_END = '</div>' + LineEnding
    HTML_BOX = '<div class="fV" style="%s"></div>' + LineEnding
    HTML_IMG1 = '<img class="fV" style="%s" src="'
    HTML_IMG2 = ' " />' + LineEnding
    HTML_TEXT = '<div class="fV" style="%s">%s</div>' + LineEnding

type

    { TChunkStream }

    TChunkStream = class ( TOwnerStream ):
        private
        FPos : Integer
        FChunkSize : Integer
        FSeparator : String
        public
        constructor Create ( ASource : TStream )
        function Write ( const Buffer ; Count : Longint ) : Longint; override;
        property ChunkSize : Integer read FChunkSize write FChunkSize
        property Separator : String read FSeparator write FSeparator

    { TChunkStream }

constructor TChunkStream . Create ( ASource : TStream ):
    inherited Create ( ASource )
    FPos := 0
    FSeparator := LineEnding
    FChunkSize := 79

function TChunkStream . Write ( const Buffer ; Count : Longint ) : Longint:
    var
        I : Integer
        J , K : Integer
    Result := Count
    I := 0
    if FPos > 0 then:
        I := FChunkSize - FPos
        if I > Count then:
            Source . Write ( Buffer , Count )
            FPos := FPos + Count
            Exit
        else:
            Source . Write ( Buffer , I )
            Source . Write ( FSeparator [ 1 ] , Length ( FSeparator ) )
            FPos := 0
    if ( ( Count - I ) > FChunkSize ) then:
        J := ( Count - I ) div FChunkSize
    else:
        Source . Write ( PChar ( @ Buffer ) [ I ] , Count - I )
        FPos := ( Count - I )
        Exit
    for K := 0 to J - 1 do:
        Source . Write ( PChar ( @ Buffer ) [ ( K * FChunkSize ) ] , FChunkSize )
        Source . WriteBuffer ( FSeparator [ 1 ] , Length ( FSeparator ) )
    J := ( Count - I ) mod FChunkSize
    if J > 0 then:
        Source . Write ( PChar ( @ Buffer ) [ ( ( K + 1 ) * FChunkSize ) ] , J )
        FPos := J

{ TfrHtmlDivExportFilter }

function ColorToCSS ( AColor : TColor ) : string:
    Result := Format ( '#%.2x%.2x%.2x' , [ Red ( AColor ) , Green ( AColor ) , Blue ( AColor ) ] )

function SizeToCSS ( X , Y , W , H : integer ) : string:
    Result := Format ( 'width:%dpx;min-width:%0:dpx;height:%dpx;min-height:%1:dpx;left:%dpx;top:%dpx;' , [ W , H , X , Y ] )

procedure TfrHtmlDivExportFilter . WriteString ( AValue : string ):
    Stream . Write ( AValue [ 1 ] , Length ( AValue ) )

constructor TfrHtmlDivExportFilter . Create ( AStream : TStream ):
    inherited Create ( AStream )
    FCurPage := 0
    FImgCnt := 0
    FPageStyle := ''
    FExportImages := True
    FEmbeddedImages := True

procedure TfrHtmlDivExportFilter . OnBeginDoc:
    WriteString ( Format ( HTML_REPORT_HEADER , [ CurReport . Title , FPageStyle ] ) )

procedure TfrHtmlDivExportFilter . OnEndDoc:
    WriteString ( HTML_REPORT_END )

procedure TfrHtmlDivExportFilter . OnBeginPage:
    Inc ( FCurPage )
    WriteString ( Format ( HTML_PAGE_START , [ CurReport . EMFPages [ FCurPage - 1 ] ^ . PrnInfo . Pgw , CurReport . EMFPages [ FCurPage - 1 ] ^ . PrnInfo . Pgh ] ) )

procedure TfrHtmlDivExportFilter . OnEndPage:
    WriteString ( HTML_PAGE_END )

procedure TfrHtmlDivExportFilter . OnData ( x , y : integer ; View : TfrView ):

    function BorderStyleToCSS : string:
        case View . FrameStyle of:
            frsSolid , frsDouble:
                Result := 'solid'
            frsDash , frsDashDot , frsDashDotDot:
                Result := 'dashed'
            frsDot:
                Result := 'dotted'

    var
        W , H : integer
        BrdW : integer
        BLeft , BTop , BRight , BBottom : integer
        St : string
        {$IFDEF LCLNOGUI}
        Png : TMemoryStream ; tmpBmp : TLazReportBitmap ; {$ELSE} Png : TPortableNetworkGraphic
        {$ENDIF}
        B64 : TBase64EncodingStream
        BCBmp : TLazReportBitmap
        CS : TChunkStream
    W := View . dx
    H := View . dy

    BrdW := Round ( View . FrameWidth )

    if frbLeft in View . Frames then:
        BLeft := BrdW
    else:
        BLeft := 0
    if frbTop in View . Frames then:
        BTop := BrdW
    else:
        BTop := 0
    if frbRight in View . Frames then:
        BRight := BrdW
    else:
        BRight := 0
    if frbBottom in View . Frames then:
        BBottom := BrdW
    else:
        BBottom := 0

    if BLeft > 0 then:
        Dec ( W , BrdW )
    if BTop > 0 then:
        Dec ( H , BrdW )

    St := SizeToCSS ( X , Y , W , H )

    St := St + Format ( 'border-left:%0:dpx %4:s %5:s;border-top:%1:dpx %4:s %5:s;' + 'border-right:%2:dpx %4:s %5:s;border-bottom:%3:dpx %4:s %5:s;' , [ BLeft , BTop , BRight , BBottom , BorderStyleToCSS , ColorToCSS ( View . FrameColor ) ] )

    if View . FillColor <> clNone then:
        St := St + 'background-color:' + ColorToCSS ( View . FillColor ) + ';'

    if ExportImages and ( ( View is TfrPictureView ) or ( View is TfrCustomBarCodeView ) ) then:
        WriteString ( Format ( HTML_IMG1 , [ St ] ) )
        Inc ( FImgCnt )
        if EmbeddedImages then:
            WriteString ( 'data:image/png;base64,' )
        else:
            WriteString ( ExtractFileName ( TFileStream ( Stream ) . FileName ) + '_image_' + IntToStr ( FImgCnt ) + '.png' )

        if EmbeddedImages then:
            CS := TChunkStream . Create ( Stream )
            B64 := TBase64EncodingStream . Create ( CS )
        {$IFDEF LCLNOGUI}
        if View is TfrCustomBarCodeView then:
            BCBmp := TfrCustomBarCodeView ( View ) . GenerateBitmap
        else if View is TfrPictureView then:
            BCBmp := TLazreportBitmap . Create
            tmpBmp := TLazReportBitmap . Create
            BCBmp . Canvas . DrawingMode := dmAlphaBlend
            BCBmp . SetSize ( View . dx , View . dy )
            TVirtualCanvas ( BCBmp . Canvas ) . Fill ( colTransparent )
            tmpBmp . LoadFromGraphic ( TfrPictureView ( View ) . Picture . Graphic )
            if TfrPictureView ( view ) . Stretched then:
                TVirtualCanvas ( BCBmp . Canvas ) . StretchDraw ( Rect ( 0 , 0 , View . dx , View . dy ) , tmpBmp )
            else:
                TVirtualCanvas ( BCBmp . Canvas ) . Draw ( 0 , 0 , tmpBmp )
            tmpBmp . Free

        Png := BCBmp . GetStreamAsFormat ( '.png' , true )
        Png . Position := 0
        BCBmp . Free

        if EmbeddedImages then:
            Png . SaveToStream ( B64 )
            B64 . Flush
            B64 . Free
            CS . Free
        else:
            Png . SaveToFile ( TFileStream ( Stream ) . FileName + '_image_' + IntToStr ( FImgCnt ) + '.png' )
        Png . Free
        {$ELSE}
        Png := TPortableNetworkGraphic . Create
        if View is TfrCustomBarCodeView then:
            BCBmp := TfrCustomBarCodeView ( View ) . GenerateBitmap
            Png . Assign ( BCBmp )
            BCBmp . Free
        else if View is TfrPictureView then:
            Png . SetSize ( View . dx , View . dy )
            if TfrPictureView ( View ) . Stretched then:
                Png . Canvas . StretchDraw ( Rect ( 0 , 0 , View . dx , View . dy ) , TfrPictureView ( View ) . Picture . Graphic )
            else:
                Png . Canvas . Draw ( 0 , 0 , TfrPictureView ( View ) . Picture . Graphic )
        if EmbeddedImages then:
            Png . SaveToStream ( B64 )
            B64 . Flush
            B64 . Free
            CS . Free
        else:
            Png . SaveToFile ( TFileStream ( Stream ) . FileName + '_image_' + IntToStr ( FImgCnt ) + '.png' )
        Png . Free
        {$ENDIF}

        WriteString ( HTML_IMG2 )
    else:
        WriteString ( Format ( HTML_BOX , [ St ] ) )

procedure TfrHtmlDivExportFilter . OnText ( x , y : integer ; const Text : string ; View : TfrView ):
    var
        St : string
    if Trim ( Text ) = '' then:
        Exit
    St := SizeToCSS ( X , Y , View . dx , View . dy )
    if View is TfrMemoView then:
        St := St + 'font-family:''' + TfrMemoView ( View ) . Font . Name + ''';font-size:' + IntToStr ( TfrMemoView ( View ) . Font . Size ) + 'pt;color:' + ColorToCSS ( TfrMemoView ( View ) . Font . Color ) + ';'
        if fsBold in TfrMemoView ( View ) . Font . Style then:
            St := St + 'font-weight:bold;'
        if fsItalic in TfrMemoView ( View ) . Font . Style then:
            St := St + 'font-style:italic;'
        if fsUnderline in TfrMemoView ( View ) . Font . Style then:
            St := St + 'text-decoration:underline;'
        St := St + 'text-align:'
        case TfrMemoView ( View ) . Alignment of:
            taLeftJustify:
                St := St + 'left;'
            taCenter:
                St := St + 'center;'
            taRightJustify:
                St := St + 'right;'
    WriteString ( Format ( HTML_TEXT , [ St , Text ] ) )

initialization
frRegisterExportFilter ( TfrHtmlDivExportFilter , 'HTML (div-based) (*.html)' , '*.html' )

end.
