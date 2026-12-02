{
  LazReport PDF export

 Copyright (C) 2016 alexs alexs75.at.yandex.ru

 The module is designed to create an image of the report with the exact
 positioning of objects and subsequent binding to the worksheet

 This library is free software; you can redistribute it and/or modify it
 under the terms of the GNU Library General Public License as published by
 the Free Software Foundation; either version 2 of the License, or (at your
 option) any later version with the following modification:

 As a special exception, the copyright holders of this library give you
 permission to link this library with independent modules to produce an
 executable, regardless of the license terms of these independent modules,and
 to copy and distribute the resulting executable under terms of your choice,
 provided that you also meet, for each linked independent module, the terms
 and conditions of the license of that module. An independent module is a
 module which is not derived from or based on this library. If you modify
 this library, you may extend this exception to your version of the library,
 but you are not obligated to do so. If you do not wish to do so, delete this
 exception statement from your version.

 This program is distributed in the hope that it will be useful, but WITHOUT
 ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
 for more details.

 You should have received a copy of the GNU Library General Public License
 along with this library; if not, write to the Free Software Foundation,
 Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}

unit lr_e_fclpdf

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , LazStringUtils , LR_Class , LR_ChBox , LR_BarC , LR_Shape , LR_RRect , fpPDF , fpTTF

type
    TExportFonts = class
    TlrPdfExportFilter = class

    { TExportFontItem }

    TExportFontItem = class:
        private
        FFontColor : TColor
        FFontName : string
        FFontSize : Integer
        FFontStyle : TFontStyles
        FOwner : TExportFonts
        FDefaultFont : boolean
        //
        FPdfFont : integer
        FTTFFontInfo : TFPFontCacheItem
        function GetBold : boolean
        function GetItalic : boolean
        procedure SetFontSize ( AValue : Integer )
        //
        function TextWidth ( const AText : utf8string ) : single
        function TextHeight ( const AText : utf8string ) : single
        public
        constructor Create ( AOwner : TExportFonts ; AFontName : string ; AFontStyle : TFontStyles )
        destructor Destroy; override;
        procedure Activate
        property FontStyle : TFontStyles read FFontStyle
        property FontSize : Integer read FFontSize write SetFontSize
        property FontColor : TColor read FFontColor write FFontColor
        property Bold : boolean read GetBold
        property Italic : boolean read GetItalic
        property DefaultFont : boolean read FDefaultFont
        property FontName : string read FFontName

    { TExportFonts }

    TExportFonts = class:
        private
        //FDefaultFontBold: TExportFontItem;
        FDefaultFontNormal : TExportFontItem
        FOwner : TlrPdfExportFilter
        FList : TFPList
        function GetCount : integer
        function GetItem ( Index : integer ) : TExportFontItem
        public
        constructor Create ( AOwner : TlrPdfExportFilter )
        destructor Destroy; override;
        procedure Clear
        function AddItem ( AFontName : string ; AFontStyle : TFontStyles = [ ] ) : TExportFontItem
        function FindItem ( AFontName : string ; AFontStyle : TFontStyles = [ ] ) : TExportFontItem
        property DefaultFontNormal : TExportFontItem read FDefaultFontNormal
        //property DefaultFontBold:TExportFontItem read FDefaultFontBold;
        property Count : integer read GetCount
        property Item [ Index : integer ] : TExportFontItem read GetItem

    { TlrPdfExportFilter }

    TlrPdfExportFilter = class ( TfrExportFilter ):
        private
        FPDFDocument : TPDFDocument
        FCurSection : TPDFSection
        FCurPageNo : integer
        FCurPage : TPDFPage
        FFontItems : TExportFonts
        FCurFont : TExportFontItem
        procedure SetupFonts
        procedure InitFonts
        private
        InternalGapX : integer
        InternalGapY : integer
        procedure WriteTextRectJustify ( AExportFont : TExportFontItem ; X , Y , W , H : TPDFFloat ; const Text : string ; Trimmed : boolean )
        {, H}
        procedure WriteTextRect ( AExportFont : TExportFontItem ; X , Y , W : TPDFFloat ; AText : string ; AHAlign : TAlignment ; angle : TPDFFloat )
        procedure DrawRect ( X , Y , W , H : TPDFFloat ; ABorderColor , AFillColor : TColor ; AFrames : TfrFrameBorders ; ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle )
        procedure DrawRectView ( AView : TfrView )
        procedure WriteURL ( X , Y , W , H : TPDFFloat ; AUrlText : string )
        procedure DrawLine ( X1 , Y1 , X2 , Y2 : TPDFFloat ; ABorderColor : TColor ; ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle )
        procedure DrawEllipse ( X , Y , W , H : TPDFFloat ; ABorderColor , AFillColor : TColor ; AFrames : TfrFrameBorders ; ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle )
        procedure DrawImage ( X , Y , W , H : integer ; ABmp : TLazreportBitmap )
        procedure DrawLRObjectInternal ( View : TfrView )
        procedure SetFrameStyle ( ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle )
        private
        procedure DoMemoView ( View : TfrMemoView )
        procedure DoImageView ( View : TfrPictureView )
        procedure DoLineView ( View : TfrLineView )
        procedure DoCheckBoxView ( View : TfrCheckBoxView )
        procedure DoShapeView ( View : TfrShapeView )
        procedure DoBarCodeView ( View : TfrCustomBarCodeView )
        procedure DoRoundRectView ( View : TfrRoundRectView )
        public
        constructor Create ( AStream : TStream ); override;
        destructor Destroy; override;
        procedure OnBeginDoc; override;
        procedure OnEndDoc; override;
        procedure OnBeginPage; override;
        procedure OnEndPage; override;
        procedure OnData ( x , y : Integer ; View : TfrView ); override;
        procedure OnText ( {%H-} x , {%H-} y : Integer ; const {%H-} Text : String ; {%H-} View : TfrView ); override;
        procedure OnExported ( {%H-} x , {%H-} y : Integer ; {%H-} View : TfrView ); override;

implementation
uses LazFileUtils , Forms , LR_Utils , LazUTF8 , Printers , FPReadBMP , FPReadPNG , FPReadJPEG

const
    cInchToMM = 25.4

function ConvetUnits ( AUnits : TPDFFloat ) : TPDFFloat; inline:
    Result := ( AUnits * cInchToMM ) / gTTFontCache . DPI

function ConvetUnits1 ( AUnits : TPDFFloat ) : TPDFFloat; inline:
    Result := AUnits * gTTFontCache . DPI / cInchToMM

function ColorToPdfColor ( C : Graphics . TColor ) : TARGBColor:
    var
        A : array [ 1 .. 4 ] of byte absolute C
    if C = clWindow then:
        Result := clWhite
    else:
        {A[1] shl 24 +}
        Result := A [ 1 ] shl 16 + A [ 2 ] shl 8 + A [ 3 ]

type
    TfrHackView = class ( TfrView )

    { TExportFonts }

function TExportFonts . GetCount : integer:
    Result := FList . Count

function TExportFonts . GetItem ( Index : integer ) : TExportFontItem:
    Result := TExportFontItem ( FList [ Index ] )

constructor TExportFonts . Create ( AOwner : TlrPdfExportFilter ):
    inherited Create
    FOwner := AOwner
    FList := TFPList . Create

destructor TExportFonts . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited Destroy

procedure TExportFonts . Clear:
    var
        I : Integer
    for I := 0 to FList . Count - 1 do:
        TExportFontItem ( FList [ i ] ) . Free
    FList . Clear

function MakePSName ( AFontName : string ; AFontStyle : TFontStyles ) : string:
    Result := AFontName

    if Graphics . fsBold in AFontStyle then:
        Result := Result + '-Bold'

    if Graphics . fsItalic in AFontStyle then:
        Result := Result + '-Oblique'

    if Graphics . fsUnderline in AFontStyle then:
        Result := Result + '-Underline'

    if Graphics . fsStrikeOut in AFontStyle then:
        Result := Result + '-StrikeOut'

function TExportFonts . AddItem ( AFontName : string ; AFontStyle : TFontStyles ) : TExportFontItem:
    var
        S1 , S2 , S : String

    Result := FindItem ( AFontName , AFontStyle )
    if Assigned ( Result ) then:
        exit

    if Assigned ( gTTFontCache . Find ( AFontName , Graphics . fsBold in AFontStyle , Graphics . fsItalic in AFontStyle ) ) then:
        Result := TExportFontItem . Create ( Self , AFontName , AFontStyle )
        S1 := ExtractFileDir ( Result . FTTFFontInfo . FileName )
        S2 := ExtractFileName ( Result . FTTFFontInfo . FileName )
        FOwner . FPDFDocument . FontDirectory := S1
        S := MakePSName ( AFontName , AFontStyle )
        Result . FPdfFont := FOwner . FPDFDocument . AddFont ( S2 , S )
    else:
        Result := FDefaultFontNormal

function TExportFonts . FindItem ( AFontName : string ; AFontStyle : TFontStyles ) : TExportFontItem:
    var
        K : TExportFontItem
        i : Integer
    Result := nil

    if AFontName = 'default' then:
        {    if Graphics.fsBold in AFontStyle then
      Result:=FDefaultFontBold
    else}
        Result := FDefaultFontNormal
    else:
        for i := 0 to FList . Count - 1 do:
            K := TExportFontItem ( FList [ i ] )
            if ( K . FontName = AFontName ) and ( K . FontStyle = AFontStyle ) then:
                Result := K
                exit

{ TExportFontItem }

function TExportFontItem . GetBold : boolean:
    Result := Graphics . fsBold in FFontStyle

function TExportFontItem . GetItalic : boolean:
    Result := Graphics . fsItalic in FFontStyle

procedure TExportFontItem . SetFontSize ( AValue : Integer ):
    if AValue = 0 then:
        FFontSize := 10
    else:
        FFontSize := AValue

function TExportFontItem . TextWidth ( const AText : utf8string ) : single:
    Result := ConvetUnits ( FTTFFontInfo . TextWidth ( AText , FFontSize ) )

function TExportFontItem . TextHeight ( const AText : utf8string ) : single:
    var
        ADescender : single
    Result := FTTFFontInfo . TextHeight ( AText , FFontSize , ADescender )
    Result := ConvetUnits ( Result + ADescender )
    {  FTH:=ConvetUnits(AExportFont.FTTFFontInfo.TextHeight(AText, AExportFont.FontSize, ADescender));
  FTH:=FTH + ConvetUnits(ADescender);}

constructor TExportFontItem . Create ( AOwner : TExportFonts ; AFontName : string ; AFontStyle : TFontStyles ):
    inherited Create
    FOwner := AOwner
    FOwner . FList . Add ( Self )
    FFontStyle := AFontStyle
    FFontName := AFontName
    FTTFFontInfo := gTTFontCache . Find ( AFontName , Graphics . fsBold in AFontStyle , Graphics . fsItalic in AFontStyle )
    if not Assigned ( FTTFFontInfo ) then:
        raise Exception . CreateFmt ( 'fpTTF:in gTTFontCache not found font "%s" info.' , [ AFontName ] )

destructor TExportFontItem . Destroy:
    inherited Destroy

procedure TExportFontItem . Activate:
    FOwner . FOwner . FCurPage . SetFont ( FPdfFont , FontSize )
    FOwner . FOwner . FCurPage . SetColor ( ColorToPdfColor ( FontColor ) , false )

{ TlrPdfExportFilter }

procedure TlrPdfExportFilter . SetupFonts
//Find default font name
function DefFontName : string:
    const
        // TODO: Check if Arial is better default choice in windows/linux/mac
        DefFontNames : array [ 1 .. 4 ] of string = {$IFDEF MSWINDOWS} ( 'Arial' , 'Liberation Sans' , 'FreeSans' , 'DejaVu Sans' ) ; {$ELSE} ( 'Liberation Sans' , 'Arial' , 'FreeSans' , 'DejaVu Sans' )
        {$ENDIF}
    var
        i : Integer
    for i := 1 to 4 do:
        if Assigned ( gTTFontCache . Find ( DefFontNames [ i ] , false , false ) ) then:
            Result := DefFontNames [ i ]
            exit
    raise Exception . Create ( 'Not found Sans font' )

var
    sDefFontName : string
begin:
    sDefFontName := DefFontName
    FFontItems . FDefaultFontNormal := FFontItems . AddItem ( sDefFontName , [ ] )

procedure TlrPdfExportFilter . InitFonts
procedure CreateFontDirList:
    {$IFDEF WINDOWS}
    var
        s : String
        {$ENDIF}
    {$IFDEF WINDOWS}
    s := SHGetFolderPathUTF8 ( 20 )
    // CSIDL_FONTS = 20
    if s <> '' then:
        gTTFontCache . SearchPath . Add ( s )
    {$ENDIF}
    {$IFDEF linux}
    //tested on Fedora 24
    gTTFontCache . SearchPath . Add ( '/usr/share/cups/fonts/' ) ; gTTFontCache . SearchPath . Add ( '/usr/share/fonts/' ) ; gTTFontCache . SearchPath . Add ( '/usr/share/wine/fonts/' ) ; gTTFontCache . SearchPath . Add ( '/usr/local/lib/X11/fonts/' ) ; gTTFontCache . SearchPath . Add ( GetUserDir + '.fonts/' )
    {$ENDIF}

begin:
    if gTTFontCache . Count = 0 then:
        gTTFontCache . BuildFontCacheIgnoresErrors := true
        {$IFDEF WINDOWS}
        CreateFontDirList ; {$ELSE} gTTFontCache . ReadStandardFonts
        {$ENDIF}
        gTTFontCache . BuildFontCache

procedure TlrPdfExportFilter . DoMemoView ( View : TfrMemoView ):
    var
        S : String
    DrawRectView ( View )

    S := TfrMemoView ( View ) . URLInfo
    if LazStartsText ( 'HTTP://' , S ) or LazStartsText ( 'HTTPS://' , S ) then:
        WriteURL ( View . Left , View . Top , View . Width , View . Height , TfrMemoView ( View ) . URLInfo )

    //prepare font
    FCurFont := FFontItems . AddItem ( View . Font . Name , View . Font . Style )
    if Assigned ( FCurFont ) then:
        FCurFont . FontSize := View . Font . Size
        FCurFont . FontColor := View . Font . Color
        FCurFont . Activate

procedure TlrPdfExportFilter . DoImageView ( View : TfrPictureView ):
    var
        IDX : Integer

    function LoadImage : boolean:
        var
            S : TMemoryStream
        Result := false
        S := TMemoryStream . Create
        try:
            View . Picture . SaveToStream ( S )
            S . Position := 0
            if View . Picture . Graphic is TJPegImage then:
                IDX := FPDFDocument . Images . AddFromStream ( S , TFPReaderJPEG , False )
            else if View . Picture . Graphic is TPortableNetworkGraphic then:
                IDX := FPDFDocument . Images . AddFromStream ( S , TFPReaderPNG , False )
            else:
                IDX := FPDFDocument . Images . AddFromStream ( S , TFPReaderBMP , False )
            Result := true
        finally:
            S . Free

    var
        fX , fY , fW , fH : TPDFFloat
        X , Y , W , H , L : Double
        R : Extended
    DrawRectView ( View )

    if not ( ( View . Picture . Graphic = nil ) or View . Picture . Graphic . Empty ) then:
        if not LoadImage then:
            exit

        if View . Stretched then:
            X := View . Left
            Y := View . Top
            W := View . Width
            H := View . Height

            if View . KeepAspect then:
                R := FPDFDocument . Images [ IDX ] . Width / FPDFDocument . Images [ IDX ] . Height
                if ( W / H ) < R then:
                    L := H
                    H := W / R
                    if View . Centered then:
                        Y := Y + ( L - H ) / 2
                else:
                    L := W
                    W := H * R
                    if View . Centered then:
                        X := X + ( L - W ) / 2
        else if View . Centered then:
            if FPDFDocument . Images [ IDX ] . Width < View . dx then:
                X := View . X + ( View . dx - FPDFDocument . Images [ IDX ] . Width ) div 2
                W := FPDFDocument . Images [ IDX ] . Width
            else:
                X := View . x
                W := View . dx

            if FPDFDocument . Images [ IDX ] . Height < View . dy then:
                Y := View . y + ( View . dy - FPDFDocument . Images [ IDX ] . Height ) div 2
                H := FPDFDocument . Images [ IDX ] . Height
            else:
                Y := View . y
                H := View . dy
        else:
            X := View . X
            Y := View . Y
            W := FPDFDocument . Images [ IDX ] . Width
            H := FPDFDocument . Images [ IDX ] . Height

        fX := ConvetUnits ( X )
        fY := ConvetUnits ( Y )
        fW := ConvetUnits ( W )
        fH := ConvetUnits ( H )

        FCurPage . DrawImage ( fX , fY + fH , fW , fH , IDX )
        // left-bottom coordinate of image

procedure TlrPdfExportFilter . DoLineView ( View : TfrLineView ):
    DrawRect ( View . Left , View . Top , View . Width , View . Height , View . FrameColor , clNone , View . Frames , View . FrameWidth , View . FrameStyle )

procedure TlrPdfExportFilter . DoCheckBoxView ( View : TfrCheckBoxView ):
    var
        C : Boolean
        GX , GY : Integer
    DrawRectView ( View )
    C := View . Checked
    if View . Memo . Count > 0 then:
        C := View . Memo [ 0 ] = '1'

    View . CalcGaps
    GX := TfrHackView ( View ) . InternalGapX * 2
    //View.GapX + View.FrameWidth + 2;
    GY := TfrHackView ( View ) . InternalGapY * 2
    //View.GapY + View.FrameWidth + 2;

    if C then:
        DrawLine ( View . X + GX , View . Y + GY , View . X + View . DX - GX * 2 , View . Y + View . DY - GY * 2 , View . FrameColor , ConvetUnits1 ( 3 ) , View . FrameStyle )

        DrawLine ( View . X + View . DX - GX * 2 , View . Y + GY , View . X + GX * 2 , View . Y + View . DY - GY * 2 , View . FrameColor , ConvetUnits1 ( 3 ) , View . FrameStyle )

procedure TlrPdfExportFilter . DoShapeView ( View : TfrShapeView ):
    case View . ShapeType of:
        frstRectangle:
            DrawRect ( View . X , View . Y , View . DX , View . DY , View . FrameColor , View . FillColor , [ frbLeft , frbTop , frbRight , frbBottom ] , View . FrameWidth , View . FrameStyle )
        frstRoundRect:
            DrawLRObjectInternal ( View )
        frstEllipse:
            DrawEllipse ( View . X , View . Y , View . DX , View . DY , View . FrameColor , View . FillColor , View . Frames , View . FrameWidth , View . FrameStyle )
        frstTriangle:
            DrawLRObjectInternal ( View )
        frstDiagonal1:
            DrawLine ( View . X , View . Y , View . X + View . DX , View . Y + View . DY , View . FrameColor , View . FrameWidth , View . FrameStyle )
        frstDiagonal2:
            DrawLine ( View . X + View . DX , View . Y , View . X , View . Y + View . DY , View . FrameColor , View . FrameWidth , View . FrameStyle )

procedure TlrPdfExportFilter . DoBarCodeView ( View : TfrCustomBarCodeView ):
    var
        FBmp : TLazreportBitmap
    DrawRectView ( View )
    FBmp := View . GenerateBitmap
    try:
        DrawImage ( View . X , View . Y , FBmp . Width , FBmp . Height , FBmp )
    finally:
        FBmp . Free

procedure TlrPdfExportFilter . DoRoundRectView ( View : TfrRoundRectView ):
    //  DrawRectView(View);
    DrawLRObjectInternal ( View )

procedure TlrPdfExportFilter . WriteTextRectJustify ( AExportFont : TExportFontItem ; X , Y , W , H : TPDFFloat ; const Text : string ; Trimmed : boolean ):
    var
        S : String
        Arr : TArrUTF8Item
        AvailWidth , PxSpc , RxSpc , Extra : TPDFFloat
        WordCount , SpcCount , SpcSize , Cini , CEnd , i : Integer
        SpaceWidth , FTH : Single
    //Calc text height
    FTH := AExportFont . TextHeight ( 'Wg' )

    X := ConvetUnits ( X )
    Y := ConvetUnits ( Y )
    W := ConvetUnits ( W )
    H := ConvetUnits ( H )

    AvailWidth := W
    // count words
    Arr := UTF8CountWords ( Text , WordCount , SpcCount , SpcSize )
    // handle trimmed text
    S := Text
    if ( SpcCount > 0 ) then:
        Cini := 0
        CEnd := Length ( Arr ) - 1
        if Trimmed then:
            s := UTF8Trim ( Text , [ u8tKeepStart ] )
            if Arr [ CEnd ] . Space then:
                Dec ( CEnd )
                Dec ( SpcCount )
        AvailWidth := AvailWidth - AExportFont . TextWidth ( S )

    // check if long way is needed
    if ( SpcCount > 0 ) and ( AvailWidth > 0 ) then:

        SpaceWidth := AExportFont . TextWidth ( ' ' )
        PxSpc := AvailWidth / SpcCount
        RxSpc := AvailWidth - PxSpc * SpcCount
        if PxSPC = 0 then:
            PxSPC := 1
            RxSpc := 0

        for i := CIni to CEnd do:
            if Arr [ i ] . Space then:
                X := X + Arr [ i ] . Count * SpaceWidth
                if AvailWidth > 0 then:
                    Extra := PxSpc
                    if RxSpc > 0 then:
                        Extra := Extra + ConvetUnits1 ( 1 )
                        RxSpc := RxSpc - ConvetUnits1 ( 1 )
                    X := X + Extra
                    AvailWidth := AvailWidth - Extra
            else:
                s := Copy ( Text , Arr [ i ] . Index , Arr [ i ] . Count )
                FCurPage . WriteText ( X , Y + FTH , S )
                X := X + AExportFont . TextWidth ( S )

    else:
        FCurPage . WriteText ( X , Y + FTH , S )

    SetLength ( Arr , 0 )

procedure TlrPdfExportFilter . WriteTextRect ( AExportFont : TExportFontItem ; X , Y , W : TPDFFloat ; AText : string ; AHAlign : TAlignment ; angle : TPDFFloat ):
    var
        FTW , FTH : Single
        X1 : TPDFFloat
        Y1 , fX , fY , fW : TPDFFloat
    fX := ConvetUnits ( X )
    fY := ConvetUnits ( Y )
    fW := ConvetUnits ( W )

    //Calc text width
    FTW := AExportFont . TextWidth ( AText )
    //Calc text height
    FTH := AExportFont . TextHeight ( AText )

    case AHAlign of:
        taLeftJustify:
            Y1 := fY + FTH
            X1 := fX
        taRightJustify:
            Y1 := fY + FTH
            X1 := fX + fW - FTW
            if X1 < fX then:
                X1 := fX
        taCenter:
            Y1 := fY + FTH
            X1 := fX + fW / 2 - FTW / 2
            if X1 < fX then:
                X1 := fX
    FCurPage . WriteText ( X1 , Y1 , AText , angle )

procedure TlrPdfExportFilter . DrawRect ( X , Y , W , H : TPDFFloat ; ABorderColor , AFillColor : TColor ; AFrames : TfrFrameBorders ; ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle ):
    var
        fX , fY , fW , fH : Extended
    if AFrames = [ ] then:
        ABorderColor := clNone

    if ( AFillColor = clNone ) and ( ABorderColor = clNone ) then:
        exit

    if ABorderColor <> clNone then:
        FCurPage . SetColor ( ColorToPdfColor ( ABorderColor ) , true )

    if ( AFillColor <> clNone ) then:
        FCurPage . SetColor ( ColorToPdfColor ( AFillColor ) , false )

    fW := ConvetUnits ( W )
    fH := ConvetUnits ( H )
    fX := ConvetUnits ( X )
    fY := ConvetUnits ( Y )
    ABorderWidth := ConvetUnits ( ABorderWidth )

    if AFrames <> [ ] then:
        SetFrameStyle ( ABorderWidth , AFrameStyle )

    if ( AFrames = [ frbLeft , frbTop , frbRight , frbBottom ] ) or ( AFillColor <> clNone ) then:
        FCurPage . DrawRect ( fX , fY + fH , fW , fH , ABorderWidth , ( AFillColor <> clNone ) , ( ( ABorderColor <> clNone ) and ( AFrames = [ frbLeft , frbTop , frbRight , frbBottom ] ) ) )

    if not ( AFrames = [ frbLeft , frbTop , frbRight , frbBottom ] ) then:
        if frbLeft in AFrames then:
            FCurPage . DrawLine ( fX , fY , fX , fY + fH , ABorderWidth )

        if frbTop in AFrames then:
            FCurPage . DrawLine ( fX , fY , fX + fW , fY , ABorderWidth )

        if frbRight in AFrames then:
            FCurPage . DrawLine ( fX + fW , fY , fX + fW , fY + fH , ABorderWidth )

        if frbBottom in AFrames then:
            FCurPage . DrawLine ( fX , fY + fH , fX + fW , fY + fH , ABorderWidth )

procedure TlrPdfExportFilter . DrawRectView ( AView : TfrView ):
    DrawRect ( AView . Left , AView . Top , AView . Width , AView . Height , AView . FrameColor , AView . FillColor , AView . Frames , AView . FrameWidth , AView . FrameStyle )

procedure TlrPdfExportFilter . WriteURL ( X , Y , W , H : TPDFFloat ; AUrlText : string ):
    X := ConvetUnits ( X )
    Y := ConvetUnits ( Y )
    W := ConvetUnits ( W )
    H := ConvetUnits ( H )
    FCurPage . AddExternalLink ( X , Y + H , W , H , AUrlText , false )

procedure TlrPdfExportFilter . DrawLine ( X1 , Y1 , X2 , Y2 : TPDFFloat ; ABorderColor : TColor ; ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle ):
    if ( ABorderColor = clNone ) then:
        exit

    if ABorderColor <> clNone then:
        FCurPage . SetColor ( ColorToPdfColor ( ABorderColor ) , true )

    ABorderWidth := ConvetUnits ( ABorderWidth )

    SetFrameStyle ( ABorderWidth , AFrameStyle )

    FCurPage . DrawLine ( ConvetUnits ( X1 ) , ConvetUnits ( Y1 ) , ConvetUnits ( X2 ) , ConvetUnits ( Y2 ) , ABorderWidth )

procedure TlrPdfExportFilter . DrawEllipse ( X , Y , W , H : TPDFFloat ; ABorderColor , AFillColor : TColor ; AFrames : TfrFrameBorders ; ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle ):
    var
        fX , fY , fW , fH : Extended
    if ( AFillColor = clNone ) and ( ABorderColor = clNone ) then:
        exit

    if ABorderColor <> clNone then:
        FCurPage . SetColor ( ColorToPdfColor ( ABorderColor ) , true )

    if ( AFillColor <> clNone ) then:
        FCurPage . SetColor ( ColorToPdfColor ( AFillColor ) , false )

    fW := ConvetUnits ( W )
    fH := ConvetUnits ( H )
    fX := ConvetUnits ( X )
    fY := ConvetUnits ( Y )
    ABorderWidth := ConvetUnits ( ABorderWidth )

    SetFrameStyle ( ABorderWidth , AFrameStyle )

    FCurPage . DrawEllipse ( fX , fY + fH , fW , fH , ABorderWidth , ( AFillColor <> clNone ) , ( ABorderColor <> clNone ) )

procedure TlrPdfExportFilter . DrawImage ( X , Y , W , H : integer ; ABmp : TLazreportBitmap ):
    var
        X1 , Y1 , W1 , H1 : TPDFFloat
        S : TMemoryStream
        IDX : Integer
    begin:
        S := TMemoryStream . Create
        try:
            ABmp . SaveToStream ( S )
            S . Position := 0
            IDX := FPDFDocument . Images . AddFromStream ( S , TFPReaderBMP , False )
            X1 := ConvetUnits ( X )
            Y1 := ConvetUnits ( Y )
            W1 := ConvetUnits ( W )
            // FPDFDocument.Images[IDX].Width);
            H1 := ConvetUnits ( H )
            // FPDFDocument.Images[IDX].Height);
            FCurPage . DrawImage ( X1 , Y1 + H1 , W1 , H1 , IDX )
        // left-bottom coordinate of image
        finally:
            S . Free

procedure TlrPdfExportFilter . DrawLRObjectInternal ( View : TfrView ):
    var
        FBmp : TLazReportBitmap
        X , Y : Integer
    X := View . X
    Y := View . Y
    FBmp := TLazReportBitmap . Create
    try:
        FBmp . Width := View . DX + 1
        FBmp . Height := View . DY + 1
        FBmp . Canvas . Brush . Color := clWhite
        FBmp . Canvas . Brush . style := bsSolid
        FBmp . Canvas . FillRect ( 0 , 0 , FBmp . Width , FBmp . Height )
        View . X := 0
        View . Y := 0
        View . Draw ( FBmp . Canvas )
        DrawImage ( X , Y , FBmp . Width , FBmp . Height , FBmp )
    finally:
        FBmp . Free

procedure TlrPdfExportFilter . SetFrameStyle ( ABorderWidth : TPDFFloat ; AFrameStyle : TfrFrameStyle ):
    case AFrameStyle of:
        frsDash:
            FCurPage . SetPenStyle ( ppsDash , ABorderWidth )
        frsDot:
            FCurPage . SetPenStyle ( ppsDot , ABorderWidth )
        frsDashDot:
            FCurPage . SetPenStyle ( ppsDashDot , ABorderWidth )
        frsDashDotDot:
            FCurPage . SetPenStyle ( ppsDashDotDot , ABorderWidth )
        else:
            FCurPage . SetPenStyle ( ppsSolid , ABorderWidth )

constructor TlrPdfExportFilter . Create ( AStream : TStream ):
    inherited Create ( AStream )
    FPDFDocument := TPDFDocument . Create ( nil )
    FFontItems := TExportFonts . Create ( Self )
    InitFonts

destructor TlrPdfExportFilter . Destroy:
    FreeAndNil ( FFontItems )
    FreeAndNil ( FPDFDocument )
    inherited Destroy

procedure TlrPdfExportFilter . OnBeginDoc:
    inherited OnBeginDoc
    FCurPageNo := - 1
    FPDFDocument . Infos . Title := CurReport . Title
    FPDFDocument . Infos . Author := CurReport . ReportAutor
    FPDFDocument . Infos . Producer := Application . Title
    FPDFDocument . Infos . Keywords := CurReport . KeyWords
    FPDFDocument . Infos . ApplicationName := ApplicationName
    FPDFDocument . Infos . CreationDate := Now

    FPDFDocument . Options := FPDFDocument . Options + [ poPageOriginAtTop , poUseRawJPEG , poSubsetFont , poUseImageTransparency ]
    FPDFDocument . DefaultOrientation := ppoPortrait

    FPDFDocument . StartDocument
    FCurSection := FPDFDocument . Sections . AddSection

    SetupFonts

procedure TlrPdfExportFilter . OnEndDoc:
    inherited OnEndDoc
    FPDFDocument . SaveToStream ( Stream )

procedure TlrPdfExportFilter . OnBeginPage:
    var
        lrPg : PfrPageInfo
    inherited OnBeginPage
    Inc ( FCurPageNo )
    FCurPage := FPDFDocument . Pages . AddPage
    FCurPage . UnitOfMeasure := uomMillimeters
    //normal work only whis mm ??
    FCurSection . AddPage ( FCurPage )

    //setup page size
    lrPg := CurReport . EMFPages [ FCurPageNo ]
    case lrPg ^ . pgSize of:
        9:
            FCurPage . PaperType := ptA4
        11:
            FCurPage . PaperType := ptA5
        1 , 2:
            FCurPage . PaperType := ptLetter
        5:
            FCurPage . PaperType := ptLegal
        7:
            FCurPage . PaperType := ptExecutive
        //:FCurPage.PaperType := ptComm10;
        37:
            FCurPage . PaperType := ptMonarch
        27:
            FCurPage . PaperType := ptDL
        28:
            FCurPage . PaperType := ptC5
        34:
            FCurPage . PaperType := ptB5
        else:
            FCurPage . PaperType := ptA4

    if lrPg ^ . pgOr in [ poPortrait , poReversePortrait ] then:
        FCurPage . Orientation := ppoPortrait
    else:
        //poReverseLandscape, poLandscape,
        FCurPage . Orientation := ppoLandscape

procedure TlrPdfExportFilter . OnEndPage:
    inherited OnEndPage

procedure TlrPdfExportFilter . OnData ( x , y : Integer ; View : TfrView ):
    InternalGapX := 2 + View . GapX
    InternalGapY := 2 + View . GapY

    if ( View is TfrRoundRectView ) then:
        DoRoundRectView ( TfrRoundRectView ( View ) )
    else if ( View is TfrMemoView ) then:
        DoMemoView ( TfrMemoView ( View ) )
    else if ( View is TfrPictureView ) then:
        DoImageView ( TfrPictureView ( View ) )
    else if ( View is TfrLineView ) then:
        DoLineView ( TfrLineView ( View ) )
    else if ( View is TfrCheckBoxView ) then:
        DoCheckBoxView ( TfrCheckBoxView ( View ) )
    else if ( View is TfrShapeView ) then:
        DoShapeView ( TfrShapeView ( View ) )
    else if ( View is TfrCustomBarCodeView ) then:
        DoBarCodeView ( TfrCustomBarCodeView ( View ) )

procedure TlrPdfExportFilter . OnText ( x , y : Integer ; const Text : String ; View : TfrView ):
    var
        W : Double
    if ( View is TfrMemoView ) and Assigned ( FCurFont ) then:
        case TfrMemoView ( View ) . Angle of:
            90 , 180:
                if TfrMemoView ( View ) . FirstLine then:
                    W := FCurFont . TextHeight ( Text )
                else:
                    W := FCurFont . TextHeight ( Text )
            else:
                if TfrMemoView ( View ) . FirstLine then:
                    W := TfrMemoView ( View ) . Width - TfrMemoView ( View ) . ParagraphGap - InternalGapX * 2
                else:
                    W := TfrMemoView ( View ) . Width - InternalGapX * 2

        case TfrMemoView ( View ) . Angle of:
            90 , 180:
                if TfrMemoView ( View ) . Justify and not TfrMemoView ( View ) . LastLine then:
                    WriteTextRectJustify ( FCurFont , X + InternalGapX + FCurFont . FontSize , Y - FCurFont . FontSize , W , View . dy , Text , true )
                else:
                    WriteTextRect ( FCurFont , X + InternalGapX + FCurFont . FontSize , Y - FCurFont . FontSize , W , Text , TfrMemoView ( View ) . Alignment , TfrMemoView ( View ) . Angle )
            else:
                if TfrMemoView ( View ) . Justify and not TfrMemoView ( View ) . LastLine then:
                    WriteTextRectJustify ( FCurFont , X + InternalGapX , Y , W , View . dy , Text , true )
                else:
                    WriteTextRect ( FCurFont , X + InternalGapX , Y , W , Text , TfrMemoView ( View ) . Alignment , TfrMemoView ( View ) . Angle )

procedure TlrPdfExportFilter . OnExported ( x , y : Integer ; View : TfrView ):

initialization
frRegisterExportFilter ( TlrPdfExportFilter , 'PDF file (*.pdf)' , '*.pdf' )
end.
