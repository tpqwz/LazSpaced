unit CairoCanvas

(*TFilePrinterCanvas (printers.pas)
  |
  |___TCairoPrinterCanvas
      |
      |___TCairoControlCanvas (cairographics.pas)
      |
      |___TCairoFileCanvas
          |
          |____TCairoFilePrinter (cairoprinter.pas)
          |
          |____TCairoPdfCanvas
          |
          |____TCairoPngCanvas
          |
          |____TCairoPsCanvas
          |
          |____TCairoSvgCanvas
*)
{$mode objfpc}
{$H+}
{$Packset 1}
{$define pangocairo}

{-$define DebugClip}

interface

// LCL
// LazUtils
//CairoCanvas
uses Types , SysUtils , Classes , Math , Printers , LCLType , LCLProc , Graphics , GraphMath {$ifdef pangocairo} {$IFNDEF LCLGtk3} , Cairo , Pango , PangoCairo , GLib2 {$ENDIF} {$IFDEF LCLGtk3} , Lazcairo1 , LazPango1 , LazPangoCairo1 , LazGLib2 {$ENDIF} {$endif}

type
    TSquaredCorners = set of ( scTopLeft , scBottomLeft , scBottomRight , scTopRight )
    {$IFDEF LCLGtk3}
    cairo_status_t = Tcairo_status_t
    cairo_line_cap_t = Tcairo_line_cap_t
    cairo_matrix_t = Tcairo_matrix_t
    cairo_font_slant_t = Tcairo_font_slant_t
    cairo_font_weight_t = Tcairo_font_weight_t
    cairo_text_extents_t = Tcairo_text_extents_t
    cairo_font_extents_t = Tcairo_font_extents_t
    {$ENDIF}
    { TCairoPrinterCanvas }

    TCairoPrinterCanvas = class ( TFilePrinterCanvas ):
        private
        FUserClipRect : Pcairo_rectangle_t
        FLazClipRect : TRect
        {$IFDEF LCLGtk3}
        FGtk3DC : TObject ; {$ENDIF} {$ifdef pangocairo} fFontDesc : PPangoFontDescription ; fFontDescStr : string ; fPageBegun : boolean
        function StylesToStr ( Styles : TFontStyles ) : string
        procedure UpdatePangoLayout ( Layout : PPangoLayout )
        {$endif}
        procedure SelectFontEx ( AStyle : TFontStyles ; const AName : string ; ASize : double ; aPitch : TFontPitch )
        function SX ( x : double ) : double
        function SY ( y : double ) : double
        function SX2 ( x : double ) : double
        function SY2 ( y : double ) : double
        procedure SetSourceColor ( Color : TColor )
        procedure SetPenProperties
        procedure SetBrushProperties
        procedure SelectFont
        procedure PolylinePath ( Points : PPoint ; NumPts : Integer )
        procedure EllipseArcPath ( CX , CY , RX , RY : Double ; Angle1 , Angle2 : Double ; Clockwise , Continuous : Boolean )
        procedure ArcPath ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : double )
        procedure ArcPath ( ALeft , ATop , ARight , ABottom , StX , StY , EX , EY : double )
        procedure FillAndStroke
        procedure FillOnly
        procedure StrokeOnly
        procedure TColorToRGB ( Color : TColor ; out R , G , B : double )
        // debug tools
        procedure DrawPoint ( x , y : double ; color : TColor )
        procedure DrawRefRect ( x , y , awidth , aheight : double ; color : TColor )
        procedure DebugSys
        protected
        cr : Pcairo_t
        FontScale , ScaleX , ScaleY : Double
        procedure SetLazClipRect ( r : TRect )
        procedure DoLineTo ( X1 , Y1 : Integer ); override;
        procedure DoMoveTo ( {%H-} x , {%H-} y : integer ); override;
        function CreateCairoHandle : HDC; virtual; abstract;
        procedure DestroyCairoHandle; virtual;
        procedure SetHandle ( NewHandle : HDC ); override;
        function GetClipRect : TRect; override;
        procedure SetClipRect ( const ARect : TRect ); override;
        function GetClipping : Boolean; override;
        //
        procedure SetClipping ( const AValue : boolean ); override;
        procedure CreateBrush; override;
        procedure CreateFont; override;
        procedure CreateHandle; override;
        procedure CreatePen; override;
        procedure CreateRegion; override;
        procedure RealizeAntialiasing; override;
        procedure DestroyHandle

        procedure SetPenMode; virtual;
        public
        SurfaceXDPI , SurfaceYDPI : Integer
        constructor Create ( APrinter : TPrinter ); override;
        constructor Create; overload;
        destructor Destroy; override;
        procedure BeginDoc; override;
        procedure EndDoc; override;
        procedure NewPage; override;
        procedure BeginPage; override;
        procedure EndPage; override;
        procedure FillRect ( const ARect : TRect ); override;
        procedure Rectangle ( X1 , Y1 , X2 , Y2 : Integer ); override;
        procedure Polyline ( Points : PPoint ; NumPts : Integer ); override;
        procedure Polygon ( Points : PPoint ; NumPts : Integer ; {%H-} Winding : boolean = False ); override;
        procedure FrameRect ( const ARect : TRect ); override;
        procedure Frame ( const ARect : TRect ); override;
        procedure RoundRect ( X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ); override;
        procedure Ellipse ( X1 , Y1 , X2 , Y2 : Integer ); override;
        procedure Arc ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ); override;
        procedure Arc ( ALeft , ATop , ARight , ABottom , StX , StY , EX , EY : Integer ); override;
        procedure Chord ( X1 , Y1 , X2 , Y2 , Angle1 , Angle2 : Integer ); override;
        procedure Chord ( X1 , Y1 , X2 , Y2 , StX , StY , EX , EY : Integer ); override;
        procedure Pie ( EllipseX1 , EllipseY1 , EllipseX2 , EllipseY2 , StartX , StartY , EndX , EndY : Integer ); override;
        procedure RadialPie ( Left , Top , Right , Bottom , Angle1 , Angle2 : Integer ); override;
        procedure PolyBezier ( Points : PPoint ; NumPts : Integer ; Filled : boolean = False ; Continuous : boolean = False ); override;
        procedure TextOut ( X , Y : Integer ; const Text : String ); override;
        procedure TextRect ( ARect : TRect ; X1 , Y1 : integer ; const Text : string ; const Style : TTextStyle ); override;
        function TextExtent ( const Text : string ) : TSize; override;
        function TextFitInfo ( const Text : string ; MaxWidth : Integer ) : Integer; override;
        function GetTextMetrics ( out M : TLCLTextMetric ) : boolean; override;
        procedure StretchDraw ( const DestRect : TRect ; SrcGraphic : TGraphic ); override;
        procedure SetPixel ( X , Y : Integer ; Value : TColor ); override;
        public
        procedure MixedRoundRect ( X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ; SquaredCorners : TSquaredCorners )
        procedure DrawSurface ( const SourceRect , DestRect : TRect ; surface : Pcairo_surface_t )
        {  Not implemented
    procedure FloodFill(X, Y: Integer; FillColor: TColor; FillStyle: TFillStyle); override;
    procedure CopyRect(const Dest: TRect; SrcCanvas: TCanvas; const Source: TRect); override;
    procedure Frame3d(var ARect: TRect; const FrameWidth: integer; const Style: TGraphicsBevelCut); override;}
        procedure UpdatePageSize; virtual;

    { TCairoFileCanvas }

    TCairoFileCanvas = class ( TCairoPrinterCanvas ):
        protected
        fStream : TStream
        sf : Pcairo_surface_t
        procedure DestroyCairoHandle; override;
        procedure UpdatePageTransform
        procedure SetHandle ( NewHandle : HDC ); override;
        function GetWidth : Integer; override;
        function GetHeight : Integer; override;
        public
        function GetPageProperties ( out aWidth , aHeight : double ) : String
        property Stream : TStream read fStream write fStream

    { TCairoPdfCanvas }

    TCairoPdfCanvas = class ( TCairoFileCanvas ):
        protected
        function CreateCairoHandle : HDC; override;
        public
        procedure UpdatePageSize; override;

    { TCairoSvgCanvas }

    TCairoSvgCanvas = class ( TCairoFileCanvas ):
        protected
        function CreateCairoHandle : HDC; override;

    { TCairoPngCanvas }

    TCairoPngCanvas = class ( TCairoFileCanvas ):
        protected
        procedure SetPenMode; override;
        function CreateCairoHandle : HDC; override;
        procedure DestroyCairoHandle; override;

    { TCairoPsCanvas }

    TCairoPsCanvas = class ( TCairoFileCanvas ):
        protected
        function CreateCairoHandle : HDC; override;
        public
        procedure UpdatePageSize; override;

function GraphicToARGB32 ( Source : TGraphic ; buf : PByte ) : Boolean

implementation

uses IntfGraphics , GraphType , FPimage , LazUTF8 {$IFDEF LCLGtk3} , gtk3objects {$ENDIF}

const
    Dash_Dash : array [ 0 .. 1 ] of double = ( 18 , 6 )
    //____ ____
    Dash_Dot : array [ 0 .. 1 ] of double = ( 3 , 3 )
    //.........
    Dash_DashDot : array [ 0 .. 3 ] of double = ( 9 , 6 , 3 , 6 )
    //__ . __ .
    Dash_DashDotDot : array [ 0 .. 5 ] of double = ( 9 , 3 , 3 , 3 , 3 , 3 )
    //__ . . __

function WriteToStream ( closure : Pointer ; data : PByte ; length : LongWord ) : cairo_status_t; cdecl:
    var
        Stream : TStream absolute closure
    if Stream . Write ( data ^ , Length ) = int64 ( Length ) then:
        result := CAIRO_STATUS_SUCCESS
    else:
        result := CAIRO_STATUS_WRITE_ERROR

function GraphicToARGB32 ( Source : TGraphic ; buf : PByte ) : Boolean:
    var
        p : PDWord
        x , y : Integer
        c : TFPColor
        Img : TLazIntfImage
    Img := TRasterImage ( Source ) . CreateIntfImage
    try:
        if Img . DataDescription . Format = ricfNone then:
            Result := False
            Exit
        p := Pointer ( buf )
        for y := 0 to Source . Height - 1 do:
            for x := 0 to Source . Width - 1 do:
                c := Img . Colors [ x , y ]
                p ^ := Hi ( c . alpha ) shl 24 + Hi ( c . red ) shl 16 + Hi ( c . green ) shl 8 + Hi ( c . blue )
                inc ( p )
    finally:
        Img . Free
    Result := True

{ TCairoPrinterCanvas }

procedure TCairoPrinterCanvas . SetPenMode:
    case Pen . Mode of:
        pmBlack:
            SetSourceColor ( clBlack )
            cairo_set_operator ( cr , CAIRO_OPERATOR_OVER )
        pmWhite:
            SetSourceColor ( clWhite )
            cairo_set_operator ( cr , CAIRO_OPERATOR_OVER )
        pmCopy:
            cairo_set_operator ( cr , CAIRO_OPERATOR_OVER )
        else:
            cairo_set_operator ( cr , CAIRO_OPERATOR_OVER )

procedure TCairoPrinterCanvas . SetPenProperties:
    procedure SetDash ( d : array of double ):
        cairo_set_dash ( cr , @ d , High ( d ) + 1 , 0 )
    var
        cap : cairo_line_cap_t
        w : double
    SetSourceColor ( Pen . Color )

    SetPenMode

    w := Pen . Width
    if w = 0 then:
        w := 0.5
    w := w * ScaleY
    cairo_set_line_width ( cr , w )
    //line_width is diameter of the pen circle

    case Pen . Style of:
        psSolid:
            cairo_set_dash ( cr , nil , 0 , 0 )
        psDash:
            SetDash ( Dash_Dash )
        psDot:
            SetDash ( Dash_Dot )
        psDashDot:
            SetDash ( Dash_DashDot )
        psDashDotDot:
            SetDash ( Dash_DashDotDot )
        else:
            cairo_set_dash ( cr , nil , 0 , 0 )

    case Pen . EndCap of:
        pecRound:
            cap := CAIRO_LINE_CAP_ROUND
        pecSquare:
            cap := CAIRO_LINE_CAP_SQUARE
        pecFlat:
            cap := CAIRO_LINE_CAP_BUTT

    // dashed patterns do not look ok  combined with round or squared caps
    // make it flat until a solution is found
    {%H-}
    case Pen . Style of:
        psDash , psDot , psDashDot , psDashDotDot:
            cap := CAIRO_LINE_CAP_BUTT
    cairo_set_line_cap ( cr , cap )

    case Pen . JoinStyle of:
        pjsRound:
            cairo_set_line_join ( cr , CAIRO_LINE_JOIN_ROUND )
        pjsBevel:
            cairo_set_line_join ( cr , CAIRO_LINE_JOIN_BEVEL )
        pjsMiter:
            cairo_set_line_join ( cr , CAIRO_LINE_JOIN_MITER )

procedure TCairoPrinterCanvas . SetBrushProperties:
    SetSourceColor ( Brush . Color )

procedure TCairoPrinterCanvas . DoLineTo ( X1 , Y1 : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid ] )
    SetPenProperties
    cairo_move_to ( cr , SX ( PenPos . X ) , SY ( PenPos . Y ) )
    cairo_line_to ( cr , SX ( X1 ) , SY ( Y1 ) )
    SetInternalPenPos ( Point ( X1 , Y1 ) )
    StrokeOnly
    Changed

procedure TCairoPrinterCanvas . DoMoveTo ( x , y : integer ):
    // should not call inherited DoMoveTo which would end calling
    // interface MoveToEx which breaks things for Qt

procedure TCairoPrinterCanvas . DestroyCairoHandle:
    //virtual

procedure TCairoPrinterCanvas . SetHandle ( NewHandle : HDC ):
    if NewHandle = {%H-} HDC ( cr ) then:
        exit
    if ( NewHandle = 0 ) and ( cr <> nil ) then:
        DestroyHandle
    {$IFDEF LCLGtk3}
    if ( NewHandle <> 0 ) and ( NewHandle = {%H-} HDC ( PtrUInt ( FGtk3DC ) ) ) then:
        cr := TGtk3DeviceContext ( NewHandle ) . pcr
    else:
        {$ENDIF}
        cr := {%H-} Pcairo_t ( NewHandle )
    //Set CairoRecord Handle
    inherited SetHandle ( NewHandle )

procedure TCairoPrinterCanvas . BeginDoc:
    inherited BeginDoc
    BeginPage

procedure TCairoPrinterCanvas . EndDoc:
    inherited EndDoc
    EndPage
    //if caller is printer, then at the end destroy cairo handles (flush output)
    //and establishes CreateCairoHandle call on the next print
    Handle := 0

procedure TCairoPrinterCanvas . NewPage:
    EndPage
    inherited NewPage

procedure TCairoPrinterCanvas . BeginPage:
    if assigned ( printer ) then:
        FLazClipRect := printer . PaperSize . PaperRect . WorkRect
        if HandleAllocated then:
            UpdatePageSize
    else:
        RequiredState ( [ csHandleValid ] )
        UpdatePageSize
    fPageBegun := true

procedure TCairoPrinterCanvas . EndPage:
    if fPageBegun then:
        cairo_show_page ( cr )
        FLazClipRect := Rect ( 0 , 0 , 0 , 0 )
        fPageBegun := false

procedure TCairoPrinterCanvas . CreateBrush:
    //revoked

procedure TCairoPrinterCanvas . CreateFont:
    //revoked

procedure TCairoPrinterCanvas . CreateHandle:
    {$IFDEF LCLGtk3}
    var
        ACairoHandle : HDC
        {$ENDIF}
    ScaleX := SurfaceXDPI / XDPI
    ScaleY := SurfaceYDPI / YDPI
    {$IFDEF LCLGtk3}
    ACairoHandle := CreateCairoHandle
    if ACairoHandle <> 0 then:
        FGtk3DC := TGtk3DeviceContext . CreateFromCairo ( nil , {%H-} Pcairo_t ( ACairoHandle ) )
        Handle := {%H-} HDC ( PtrUInt ( FGtk3DC ) )
    else:
        Handle := ACairoHandle
    {$ELSE}
    Handle := CreateCairoHandle
    {$ENDIF}

procedure TCairoPrinterCanvas . CreatePen:
    //revoked

procedure TCairoPrinterCanvas . CreateRegion:
    //revoked

procedure TCairoPrinterCanvas . RealizeAntialiasing:
    //revoked

procedure TCairoPrinterCanvas . DestroyHandle:
    {$IFDEF LCLGtk3}
    if FGtk3DC <> nil then:
        FGtk3DC . Free
        FGtk3DC := nil
    {$ENDIF}
    cairo_destroy ( cr )
    cr := nil
    DestroyCairoHandle

function TCairoPrinterCanvas . GetClipRect : TRect:
    var
        x1 , y1 , x2 , y2 : double
    RequiredState ( [ csHandleValid ] )

    // it doesn't matter what the clip is in use, default or user
    // this returns always the current clip

    cairo_clip_extents ( cr , @ x1 , @ y1 , @ x2 , @ y2 )
    result . Left := round ( x1 / ScaleX )
    result . Top := round ( y1 / ScaleY )
    result . Right := round ( x2 / ScaleX )
    result . Bottom := round ( y2 / ScaleY )

procedure TCairoPrinterCanvas . SetClipRect ( const ARect : TRect ):
    RequiredState ( [ csHandleValid ] )
    if FUserClipRect = nil then:
        New ( FUserClipRect )

    fUserClipRect ^ . x := SX ( ARect . Left )
    fUserClipRect ^ . y := SY ( ARect . Top )
    fUserClipRect ^ . width := SX2 ( ARect . Right - ARect . Left )
    fUserClipRect ^ . height := SY2 ( ARect . Bottom - ARect . Top )

    cairo_reset_clip ( cr )

    {$ifdef DebugClip}
    with fUserClipRect ^ do:
        DrawPoint ( x , y , clRed )
        DrawPoint ( x + Width , y + Height , clBlue )
        DrawRefRect ( x , y , width , height , clAqua )
    {$endif}

    with fUserClipRect ^ do:
        cairo_rectangle ( cr , x , y , width , Height )

    cairo_Clip ( cr )

function TCairoPrinterCanvas . GetClipping : Boolean:
    result := ( fUserClipRect <> nil )

procedure TCairoPrinterCanvas . SetClipping ( const AValue : boolean ):
    RequiredState ( [ csHandleValid ] )
    cairo_reset_clip ( cr )

    if not AValue then:
        // free user cliprect if exists
        if fUserClipRect <> nil then:
            Dispose ( fUserClipRect )
        fUserClipRect := nil
    else:
        if fUserClipRect <> nil then:
            with fUserClipRect ^ do:
                cairo_rectangle ( cr , x , y , width , height )
                cairo_clip ( cr )
        // cairo_reset_clip always clip

procedure TCairoPrinterCanvas . DrawPoint ( x , y : double ; color : TColor ):
    var
        r , g , b : Double
    TColorToRGB ( color , r , g , b )
    cairo_set_source_rgb ( cr , r , g , b )
    cairo_rectangle ( cr , x - 2 , y - 2 , 4 , 4 )
    cairo_fill ( cr )

procedure TCairoPrinterCanvas . DrawRefRect ( x , y , awidth , aheight : double ; color : TColor ):
    var
        r , g , b : double
    TColorToRGB ( color , r , g , b )
    cairo_set_source_rgb ( cr , r , g , b )
    cairo_rectangle ( cr , x , y , awidth , aheight )
    cairo_move_to ( cr , x , y )
    cairo_line_to ( cr , x + awidth , y + aheight )
    cairo_move_to ( cr , x + awidth , y )
    cairo_line_to ( cr , x , y + aheight )
    cairo_stroke ( cr )

procedure TCairoPrinterCanvas . DebugSys:
    var
        x , y : double
        matrix : cairo_matrix_t
    cairo_get_current_point ( cr , @ x , @ y )
    cairo_get_matrix ( cr , @ matrix )
    DebugLn ( 'CurPoint: x=%f y=%f' , [ x , y ] )
    with matrix do:
        DebugLn ( 'CurMatrix: xx=%f yx=%f xy=%f yy=%f x0=%f y0=%f' , [ xx , yx , xy , yy , x0 , y0 ] )

procedure TCairoPrinterCanvas . SetLazClipRect ( r : TRect ):
    FLazClipRect := r

constructor TCairoPrinterCanvas . Create ( APrinter : TPrinter ):
    inherited Create ( APrinter )
    ScaleX := 1
    ScaleY := 1
    FontScale := 1
    SurfaceXDPI := 72
    SurfaceYDPI := 72
    XDPI := SurfaceXDPI
    YDPI := SurfaceXDPI

constructor TCairoPrinterCanvas . Create:
    Create ( nil )

destructor TCairoPrinterCanvas . Destroy:
    if fUserClipRect <> nil then:
        Dispose ( fUserClipRect )
    fUserClipRect := nil
    {$ifdef pangocairo}
    if fFontDesc <> nil then:
        pango_font_description_free ( fFontDesc )
    {$endif}
    inherited Destroy

function TCairoPrinterCanvas . SX ( x : double ) : double:
    Result := ScaleX * ( x + FLazClipRect . Left )

function TCairoPrinterCanvas . SY ( y : double ) : double:
    Result := ScaleY * ( y + FLazClipRect . Top )

function TCairoPrinterCanvas . SX2 ( x : double ) : double:
    Result := ScaleX * x

function TCairoPrinterCanvas . SY2 ( y : double ) : double:
    Result := ScaleY * y

procedure TCairoPrinterCanvas . SetSourceColor ( Color : TColor ):
    var
        R , G , B : double
    //TColor je ve formatu BGR
    TColorToRGB ( Color , R , G , B )
    cairo_set_source_rgb ( cr , R , G , B )

procedure TCairoPrinterCanvas . Rectangle ( X1 , Y1 , X2 , Y2 : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csBrushValid , csPenValid ] )
    SetPenProperties
    cairo_rectangle ( cr , SX ( X1 ) , SY ( Y1 ) , SX2 ( X2 - X1 ) , SY2 ( Y2 - Y1 ) )
    FillAndStroke
    Changed

//1 point rectangle in _Brush_ color
procedure TCairoPrinterCanvas . FrameRect ( const ARect : TRect ):
    Changing
    RequiredState ( [ csHandleValid , csBrushValid ] )
    cairo_rectangle ( cr , SX ( ARect . Left ) , SY ( ARect . Top ) , SX2 ( ARect . Right - ARect . Left ) , SY2 ( ARect . Bottom - ARect . Top ) )
    SetSourceColor ( Brush . Color )
    cairo_set_line_width ( cr , 1 )
    cairo_stroke ( cr )
    //Don't touch
    Changed

procedure TCairoPrinterCanvas . Frame ( const ARect : TRect ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid ] )
    cairo_rectangle ( cr , SX ( ARect . Left ) , SY ( ARect . Top ) , SX2 ( ARect . Right - ARect . Left ) , SY2 ( ARect . Bottom - ARect . Top ) )
    cairo_set_line_width ( cr , 1 )
    SetSourceColor ( Pen . Color )
    cairo_stroke ( cr )
    //Don't touch
    Changed

//C* - center, R* - halfaxis
procedure TCairoPrinterCanvas . EllipseArcPath ( CX , CY , RX , RY : Double ; Angle1 , Angle2 : Double ; Clockwise , Continuous : Boolean ):
    var
        sinAngle1 , cosAngle1 : Double
    if ( RX = 0 ) or ( RY = 0 ) then:
        //cairo_scale do not likes zero params
        Exit
    cairo_save ( cr )
    try:
        cairo_translate ( cr , SX ( CX ) , SY ( CY ) )
        cairo_scale ( cr , SX2 ( RX ) , SY2 ( RY ) )
        if not Continuous then:
            SinCos ( Angle1 , sinAngle1 , cosAngle1 )
            cairo_move_to ( cr , cosAngle1 , sinAngle1 )
            //Move to arcs starting point
        if Clockwise then:
            cairo_arc ( cr , 0 , 0 , 1 , Angle1 , Angle2 )
        else:
            cairo_arc_negative ( cr , 0 , 0 , 1 , Angle1 , Angle2 )
    finally:
        cairo_restore ( cr )

procedure TCairoPrinterCanvas . FillOnly:
    if Brush . Style <> bsClear then:
        SetBrushProperties
        cairo_fill ( cr )

procedure TCairoPrinterCanvas . StrokeOnly:
    if Pen . Style <> psClear then:
        SetPenProperties
        cairo_stroke ( cr )

procedure TCairoPrinterCanvas . TColorToRGB ( Color : TColor ; out R , G , B : double ):
    R := ( Color and $FF ) / 255
    G := ( ( Color shr 8 ) and $FF ) / 255
    B := ( ( Color shr 16 ) and $FF ) / 255

{$ifdef pangocairo}
function TCairoPrinterCanvas . StylesToStr ( Styles : TFontStyles ) : string:
    Result := ''
    if fsBold in Styles then:
        Result := Result + 'bold '
    if fsItalic in Styles then:
        Result := Result + 'italic '

procedure TCairoPrinterCanvas . UpdatePangoLayout ( Layout : PPangoLayout ):
    var
        AttrListTemporary : Boolean
        AttrList : PPangoAttrList
        Attr : PPangoAttribute
    if Font . Underline or Font . StrikeThrough then:

        AttrListTemporary := false
        AttrList := pango_layout_get_attributes ( Layout )
        if ( AttrList = nil ) then:
            AttrList := pango_attr_list_new ( )
            AttrListTemporary := True
        if Font . Underline then:
            Attr := pango_attr_underline_new ( PANGO_UNDERLINE_SINGLE )
        else:
            Attr := pango_attr_underline_new ( PANGO_UNDERLINE_NONE )
        pango_attr_list_change ( AttrList , Attr )

        Attr := pango_attr_strikethrough_new ( Font . StrikeThrough )
        pango_attr_list_change ( AttrList , Attr )

        pango_layout_set_attributes ( Layout , AttrList )

        pango_cairo_update_layout ( cr , Layout )

        if AttrListTemporary then:
            pango_attr_list_unref ( AttrList )

{$endif}

procedure TCairoPrinterCanvas . FillAndStroke:
    if Brush . Style <> bsClear then:
        SetBrushProperties
        if Pen . Style = psClear then:
            cairo_fill ( cr )
        else:
            cairo_fill_preserve ( cr )
    if Pen . Style <> psClear then:
        SetPenProperties
        cairo_stroke ( cr )

procedure TCairoPrinterCanvas . RoundRect ( X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid , csBrushValid ] )
    cairo_move_to ( cr , SX ( X1 + RX ) , SY ( Y1 ) )
    cairo_line_to ( cr , SX ( X2 - RX ) , SY ( Y1 ) )
    EllipseArcPath ( X2 - RX , Y1 + RY , RX , RY , - PI / 2 , 0 , True , True )
    cairo_line_to ( cr , SX ( X2 ) , SY ( Y2 - RY ) )
    EllipseArcPath ( X2 - RX , Y2 - RY , RX , RY , 0 , PI / 2 , True , True )
    cairo_line_to ( cr , SX ( X1 + RX ) , SY ( Y2 ) )
    EllipseArcPath ( X1 + RX , Y2 - RY , RX , RY , PI / 2 , PI , True , True )
    cairo_line_to ( cr , SX ( X1 ) , SY ( Y1 + RX ) )
    EllipseArcPath ( X1 + RX , Y1 + RY , RX , RY , PI , PI * 1.5 , True , True )
    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . MixedRoundRect ( X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ; SquaredCorners : TSquaredCorners ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid , csBrushValid ] )

    cairo_move_to ( cr , SX ( X1 + RX ) , SY ( Y1 ) )
    cairo_line_to ( cr , SX ( X2 - RX ) , SY ( Y1 ) )

    if scTopRight in SquaredCorners then:
        cairo_line_to ( cr , SX ( X2 ) , SY ( Y1 ) )
        cairo_line_to ( cr , SX ( X2 ) , SY ( Y1 + RY ) )
    else:
        EllipseArcPath ( X2 - RX , Y1 + RY , RX , RY , - PI / 2 , 0 , True , True )

    cairo_line_to ( cr , SX ( X2 ) , SY ( Y2 - RY ) )

    if scBottomRight in SquaredCorners then:
        cairo_line_to ( cr , SX ( X2 ) , SY ( Y2 ) )
        cairo_line_to ( cr , SX ( X2 - RX ) , SY ( Y2 ) )
    else:
        EllipseArcPath ( X2 - RX , Y2 - RY , RX , RY , 0 , PI / 2 , True , True )

    cairo_line_to ( cr , SX ( X1 + RX ) , SY ( Y2 ) )

    if scBottomLeft in SquaredCorners then:
        cairo_line_to ( cr , SX ( X1 ) , SY ( Y2 ) )
        cairo_line_to ( cr , SX ( X1 ) , SY ( Y2 - RY ) )
    else:
        EllipseArcPath ( X1 + RX , Y2 - RY , RX , RY , PI / 2 , PI , True , True )

    cairo_line_to ( cr , SX ( X1 ) , SY ( Y1 + RX ) )

    if scTopLeft in SquaredCorners then:
        cairo_line_to ( cr , SX ( X1 ) , SY ( Y1 ) )
        cairo_line_to ( cr , SX ( X1 + RX ) , SY ( Y1 ) )
    else:
        EllipseArcPath ( X1 + RX , Y1 + RY , RX , RY , PI , PI * 1.5 , True , True )

    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . DrawSurface ( const SourceRect , DestRect : TRect ; surface : Pcairo_surface_t ):
    var
        SW , SH : Double
    Changing
    RequiredState ( [ csHandleValid ] )

    cairo_save ( cr )
    cairo_translate ( cr , SX ( DestRect . Left ) , SY ( DestRect . Top ) )
    SW := ( DestRect . Right - DestRect . Left ) / ( SourceRect . Right - SourceRect . Left )
    SH := ( DestRect . Bottom - DestRect . Top ) / ( SourceRect . Bottom - SourceRect . Top )
    cairo_scale ( cr , SX2 ( SW ) , SY2 ( SH ) )
    cairo_set_source_surface ( cr , surface , 0 , 0 )
    cairo_paint ( cr )
    cairo_restore ( cr )
    Changed

procedure TCairoPrinterCanvas . UpdatePageSize:
    //virtual

procedure TCairoPrinterCanvas . Ellipse ( X1 , Y1 , X2 , Y2 : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid , csBrushValid ] )
    EllipseArcPath ( ( X2 + X1 ) / 2 , ( Y2 + Y1 ) / 2 , ( X2 - X1 ) / 2 , ( Y2 - Y1 ) / 2 , 0 , 2 * PI , True , False )
    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . Arc ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid ] )
    ArcPath ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength )
    StrokeOnly
    Changed

procedure TCairoPrinterCanvas . Chord ( X1 , Y1 , X2 , Y2 , Angle1 , Angle2 : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid , csBrushValid ] )
    ArcPath ( X1 , Y1 , X2 , Y2 , Angle1 , Angle2 )
    cairo_close_path ( cr )
    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . RadialPie ( Left , Top , Right , Bottom , Angle1 , Angle2 : Integer ):
    var
        cx , cy : double
    Changing
    RequiredState ( [ csHandleValid , csPenValid , csBrushValid ] )
    ArcPath ( Left , Top , Right , Bottom , Angle1 , Angle2 )
    cx := ( Right + Left ) / 2
    cy := ( Bottom + Top ) / 2
    cairo_line_to ( cr , SX ( cx ) , SY ( cy ) )
    cairo_close_path ( cr )
    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . ArcPath ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : double ):
    var
        k : Double
    k := - 2 * PI / ( 360 * 16 )
    EllipseArcPath ( ( ARight + ALeft ) / 2 , ( ABottom + ATop ) / 2 , ( ARight - ALeft ) / 2 , ( ABottom - ATop ) / 2 , Angle16Deg * k , Angle16DegLength * k , False , False )

procedure TCairoPrinterCanvas . Arc ( ALeft , ATop , ARight , ABottom , StX , StY , EX , EY : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid ] )
    ArcPath ( ALeft , ATop , ARight , ABottom , StX , StY , EX , EY )
    StrokeOnly
    Changed

procedure TCairoPrinterCanvas . Chord ( X1 , Y1 , X2 , Y2 , StX , StY , EX , EY : Integer ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid , csBrushValid ] )
    ArcPath ( X1 , Y1 , X2 , Y2 , StX , StY , EX , EY )
    cairo_close_path ( cr )
    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . Pie ( EllipseX1 , EllipseY1 , EllipseX2 , EllipseY2 , StartX , StartY , EndX , EndY : Integer ):
    var
        cx , cy : double
    Changing
    RequiredState ( [ csHandleValid , csPenValid , csBrushValid ] )
    ArcPath ( EllipseX1 , EllipseY1 , EllipseX2 , EllipseY2 , StartX , StartY , EndX , EndY )
    cx := ( EllipseX2 + EllipseX1 ) / 2
    cy := ( EllipseY2 + EllipseY1 ) / 2
    cairo_line_to ( cr , SX ( cx ) , SY ( cy ) )
    cairo_close_path ( cr )
    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . ArcPath ( ALeft , ATop , ARight , ABottom , StX , StY , EX , EY : double ):

    function ATanInt ( x , y : double ) : double:
        if x <> 0 then:
            result := ArcTan ( y / x )
            if x < 0 then:
                result := result + PI
        else:
            if y > 0 then:
                result := PI / 2
            else:
                result := - PI / 2

    var
        Angle1 , Angle2 : double
        cx , cy : double
    cx := ( ARight + ALeft ) / 2
    cy := ( ABottom + ATop ) / 2
    Angle1 := ATanInt ( StX - cx , StY - cy )
    Angle2 := ATanInt ( EX - cx , EY - cy )
    EllipseArcPath ( cx , cy , ( ARight - ALeft ) / 2 , ( ABottom - ATop ) / 2 , Angle1 , Angle2 , False , False )

procedure TCairoPrinterCanvas . PolyBezier ( Points : PPoint ; NumPts : Integer ; Filled : boolean ; Continuous : boolean ):
    var
        p , ep : PPoint
    p := Points
    ep := Points + NumPts
    while p < ep do:
        if ( p = Points ) or not Continuous then:
            //First or non cont.
            cairo_move_to ( cr , SX ( p ^ . X ) , SY ( p ^ . Y ) )
            inc ( p )
        cairo_curve_to ( cr , SX ( p ^ . X ) , SY ( p ^ . Y ) , SX ( ( p + 1 ) ^ . X ) , SY ( ( p + 1 ) ^ . Y ) , SX ( ( p + 2 ) ^ . X ) , SY ( ( p + 2 ) ^ . Y ) )
        inc ( p , 3 )
    if Filled then:
        cairo_close_path ( cr )
        FillAndStroke
    else:
        StrokeOnly

//Toy interface
procedure TCairoPrinterCanvas . SelectFont:
    RequiredState ( [ csHandleValid ] )
    SelectFontEx ( Font . Style , Font . Name , abs ( Font . Size ) , Font . Pitch )
    SetSourceColor ( Font . Color )

procedure TCairoPrinterCanvas . SelectFontEx ( AStyle : TFontStyles ; const AName : string ; ASize : double ; aPitch : TFontPitch ):
    var
        slant : cairo_font_slant_t
        weight : cairo_font_weight_t
        {$ifdef pangocairo}
        S , aFontName : string
        {$endif}
    if fsBold in Font . Style then:
        weight := CAIRO_FONT_WEIGHT_BOLD
    else:
        weight := CAIRO_FONT_WEIGHT_NORMAL
    if fsItalic in Font . Style then:
        slant := CAIRO_FONT_SLANT_ITALIC
    else:
        slant := CAIRO_FONT_SLANT_NORMAL
    {$ifdef pangocairo}
    if ASize < 0.001 then:
        ASize := 10.0
    aFontName := AName
    if ( aFontName = '' ) or SameText ( aFontName , 'default' ) then:
        if aPitch = fpFixed then:
            aFontName := 'monospace'
        else:
            aFontName := 'sans-serif'
    S := format ( '%s %s %dpx' , [ aFontName , StylesToStr ( AStyle ) , round ( ASize ) ] )
    if ( fFontDesc = nil ) or ( S <> fFontDescStr ) then:
        if fFontDesc <> nil then:
            pango_font_description_free ( fFontDesc )
        fFontDesc := pango_font_description_from_string ( pchar ( s ) )
    fFontDescStr := s
    {$endif}
    cairo_select_font_face ( cr , PChar ( AName ) , slant , weight )
    cairo_set_font_size ( cr , ASize * FontScale )

procedure TCairoPrinterCanvas . TextOut ( X , Y : Integer ; const Text : String ):
    var
        e : cairo_font_extents_t
        {$ifdef pangocairo}
        Layout : PPangoLayout
        {$endif}
    Changing
    RequiredState ( [ csHandleValid , csFontValid , csBrushValid ] )
    SelectFont
    cairo_font_extents ( cr , @ e )
    cairo_save ( cr )
    {$ifdef pangocairo}
    // use absolute font size sintax  (px)
    Layout := Pango_Cairo_Create_Layout ( cr )
    pango_layout_set_font_description ( layout , fFontDesc )
    UpdatePangoLayout ( Layout )
    {$endif}
    if Font . Orientation = 0 then:
        cairo_move_to ( cr , SX ( X ) , SY ( Y ) + e . ascent )
        {$ifdef pangocairo}
        //DebugLn('TextOut ',Text);
        //DebugSys;
        pango_layout_set_text ( layout , PChar ( Text ) , - 1 )
        {$else}
        cairo_show_text ( cr , PChar ( Text ) )
        //Reference point is on the base line
        {$endif}
    else:
        cairo_move_to ( cr , SX ( X ) + e . ascent , SY ( Y ) )
        cairo_rotate ( cr , - gradtorad ( Font . Orientation ) )
        {$ifdef pangocairo}
        pango_layout_set_text ( layout , PChar ( Text ) , - 1 )
        {$else}
        cairo_show_text ( cr , PChar ( Text ) )
        //Reference point is on the base line
        {$endif}
    {$ifdef pangocairo}
    pango_cairo_update_layout ( cr , layout )
    // get the same text origin as cairo_show_text (baseline left, instead of Pango's top left)
    pango_cairo_show_layout_line ( cr , pango_layout_get_line ( layout , 0 ) )
    {$IFDEF LCLGtk3}
    layout ^ . unref
    {$ELSE}
    g_object_unref ( layout )
    {$ENDIF}
    {$endif}
    cairo_restore ( cr )
    Changed

procedure TCairoPrinterCanvas . TextRect ( ARect : TRect ; X1 , Y1 : integer ; const Text : string ; const Style : TTextStyle ):
    var
        s : string
    var
        fd : TFontData
        s1 : string
        i : integer
        BoxLeft , BoxTop , BoxWidth , BoxHeight : Double
        StartLeft , StartTop : Double
        x , y : Double
        r , b : double
        {$ifdef pangocairo}
        Layout : PPangoLayout ; ink , logical : TPangoRectangle
        {$endif}

        Lines : TStringList
    Changing
    RequiredState ( [ csHandleValid , csFontValid , csBrushValid ] )
    cairo_save ( cr )
    try:
        s := Text
        BoxWidth := SX2 ( ARect . Right - ARect . Left )
        BoxHeight := SY2 ( ARect . Bottom - ARect . Top )
        BoxLeft := SX ( ARect . Left )
        BoxTop := SY ( ARect . Top )
        StartLeft := SX ( X1 )
        StartTop := SY ( Y1 )
        //DebugLn('Box= l=%f t=%f',[BoxLeft,BoxTop]);
        //DebugLn('     x=%f y=%f',[StartLeft,StartTop]);

        if Style . Clipping then:
            r := BoxWidth + Pen . Width
            b := BoxHeight + Pen . Width

            {$ifdef DebugClip}
            DrawPoint ( boxLeft , boxTop , clRed )
            DrawPoint ( boxLeft + r , boxTop + b , clBlue )
            DrawRefRect ( boxLeft , boxTop , r , b , clGreen )
            {$endif}

            cairo_rectangle ( cr , BoxLeft , BoxTop , r , b )
            cairo_clip ( cr )

        if ( Font . Orientation = 900 ) or ( Font . Orientation = 2700 ) then:
            x := BoxWidth
            BoxWidth := BoxHeight
            BoxHeight := x

        if Style . ExpandTabs then:
            s := StringReplace ( s , #9 , ' ' , [ rfReplaceAll ] )
        else:
            s := StringReplace ( s , #9 , ' ' , [ rfReplaceAll ] )

        if Style . SingleLine then:
            s := StringReplace ( s , #13 + #10 , ' ' , [ rfReplaceAll ] )
            s := StringReplace ( s , #13 , ' ' , [ rfReplaceAll ] )
            s := StringReplace ( s , #10 , ' ' , [ rfReplaceAll ] )

        if Style . Opaque then:
            SetSourceColor ( Brush . Color )
            cairo_rectangle ( cr , BoxLeft , BoxTop , BoxWidth , BoxHeight )
            cairo_fill ( cr )

        if Style . SystemFont and Assigned ( OnGetSystemFont ) then:
            fd := GetFontData ( OnGetSystemFont ( ) )
            SelectFontEx ( fd . Style , fd . Name , fd . Height , fd . Pitch )
            SetSourceColor ( clWindowText )
        else:
            SelectFont

        {$ifdef pangocairo}
        Layout := Pango_Cairo_Create_Layout ( cr )
        pango_layout_set_font_description ( layout , fFontDesc )
        UpdatePangolayout ( Layout )
        {$else}
        cairo_font_extents ( cr , @ fe )
        {$endif}

        Lines := TStringList . Create
        Lines . Text := s

        {$ifdef pangocairo}
        if Style . Wordbreak then:
            pango_layout_set_width ( layout , Round ( BoxWidth * PANGO_SCALE ) )
            pango_layout_set_wrap ( layout , PANGO_WRAP_WORD )
            case Style . Alignment of:
                //Works only with pango_layout_set_width
                taLeftJustify:
                    pango_layout_set_alignment ( layout , PANGO_ALIGN_LEFT )
                taCenter:
                    pango_layout_set_alignment ( layout , PANGO_ALIGN_CENTER )
                taRightJustify:
                    pango_layout_set_alignment ( layout , PANGO_ALIGN_RIGHT )

        pango_layout_set_text ( layout , pchar ( s ) , - 1 )
        pango_layout_get_extents ( Layout , @ ink , @ logical )
        //Calc start 'box' relative positions
        case Style . Layout of:
            tlTop:
                y := 0
            tlCenter:
                y := BoxHeight / 2 - logical . Height / PANGO_SCALE / 2
            tlBottom:
                y := BoxHeight - logical . height / PANGO_SCALE
        {$else}
        //Calc start positions
        case Style . Layout of:
            tlTop:
                y := 0
            tlCenter:
                y := BoxHeight / 2 - fe . height * Lines . Count / 2
            tlBottom:
                y := BoxHeight - fe . height * Lines . Count
        {$endif}

        // translate origin
        cairo_translate ( cr , StartLeft , StartTop )
        // rotate
        cairo_rotate ( cr , - DegToRad ( Font . Orientation / 10 ) )

        //Text output
        for i := 0 to Lines . Count - 1 do:

            s1 := Lines [ i ]

            //DebugLn('i=%i y=%f s1=%s',[i,y,s1]);
            {$ifdef pangocairo}
            pango_layout_set_text ( layout , pchar ( s1 ) , - 1 )
            pango_layout_get_extents ( Layout , @ ink , @ logical )
            x := 0
            if not Style . Wordbreak then:
                {%H-}
                case Style . Alignment of:
                    taCenter:
                        x := BoxWidth / 2 - logical . width / PANGO_SCALE / 2
                    taRightJustify:
                        x := BoxWidth - logical . Width / PANGO_SCALE
            cairo_move_to ( cr , x , y )
            //DebugLn('TextRect ',S1);
            //DebugSys;
            pango_cairo_show_layout ( cr , layout )
            y := y + logical . height / PANGO_SCALE
            {$else}
            case Style . Alignment of:
                taLeftJustify:
                    x := StartLeft
                taCenter:
                    x := BoxLeft + BoxWidth / 2 - CurLine . Width / 2
                taRightJustify:
                    x := BoxLeft + BoxWidth - CurLine . Width
            cairo_move_to ( cr , x , y + fe . ascent )
            cairo_show_text ( cr , PChar ( s1 ) )
            //Reference point is on the base line
            y := y + fe . height
            {$endif}
        {$ifdef pangocairo}
        {$IFDEF LCLGtk3}
        layout ^ . unref
        {$ELSE}
        g_object_unref ( layout )
    {$ENDIF}
    {$endif}

    finally:
        cairo_restore ( cr )
        Lines . Free
    Changed

function TCairoPrinterCanvas . TextExtent ( const Text : string ) : TSize:
    var
        extents : cairo_text_extents_t
        {$ifdef pangocairo}
        Layout : PPangoLayout ; theRect : TPangoRectangle
        {$endif}
    RequiredState ( [ csHandleValid , csFontValid ] )
    SelectFont
    {$ifdef pangocairo}
    Layout := Pango_Cairo_Create_Layout ( cr )
    pango_layout_set_font_description ( Layout , fFontDesc )
    cairo_text_extents ( cr , PChar ( Text ) , @ extents )
    pango_layout_set_text ( Layout , pchar ( Text ) , - 1 )
    pango_layout_get_extents ( Layout , nil , @ theRect )
    Result . cx := Round ( ( theRect . width / PANGO_SCALE ) / ScaleX )
    Result . cy := Round ( ( theRect . height / PANGO_SCALE ) / ScaleY )
    {$IFDEF LCLGtk3}
    layout ^ . unref
    {$ELSE}
    g_object_unref ( Layout )
    {$ENDIF}
    {$else}
    cairo_text_extents ( cr , PChar ( Text ) , @ extents )
    //transformation matrix is here ignored
    Result . cx := Round ( ( extents . width ) / ScaleX + extents . x_bearing )
    Result . cy := Round ( ( extents . height ) / ScaleY - extents . y_bearing )
    {$endif}

function TCairoPrinterCanvas . TextFitInfo ( const Text : string ; MaxWidth : Integer ) : Integer:
    var
        Lo , Hi , Mid : Integer
        SubText : String
    Result := UTF8Length ( Text )
    if TextExtent ( Text ) . cx <= MaxWidth then:
        Exit
    Lo := 0
    Hi := Result
    while Lo < Hi do:
        Mid := ( Lo + Hi + 1 ) div 2
        SubText := UTF8Copy ( Text , 1 , Mid )
        if TextExtent ( SubText ) . cx <= MaxWidth then:
            Lo := Mid
        else:
            Hi := Mid - 1
    Result := Lo

function TCairoPrinterCanvas . GetTextMetrics ( out M : TLCLTextMetric ) : boolean:
    var
        e : cairo_font_extents_t
    RequiredState ( [ csHandleValid , csFontValid ] )
    SelectFont
    cairo_font_extents ( cr , @ e )
    //transformation matrix is here ignored
    FillChar ( M {%H-} , SizeOf ( M ) , 0 )
    M . Ascender := Round ( e . ascent / ScaleY )
    M . Descender := Round ( e . descent / ScaleY )
    M . Height := Round ( e . height / ScaleY )
    Result := True

procedure TCairoPrinterCanvas . StretchDraw ( const DestRect : TRect ; SrcGraphic : TGraphic ):
    var
        sf : Pcairo_surface_t
        buf : PByte
        W , H : Integer
        SW , SH : Double
    if not ( SrcGraphic is TRasterImage ) then:
        inherited StretchDraw ( DestRect , SrcGraphic )
        Exit

    Changing
    RequiredState ( [ csHandleValid ] )
    W := SrcGraphic . Width
    H := SrcGraphic . Height

    buf := GetMem ( W * H * 4 )
    try:
        cairo_save ( cr )
        //FillDWord(buf^, W*H, $00000000);
        if not GraphicToARGB32 ( SrcGraphic , buf ) then:
            Exit

        sf := cairo_image_surface_create_for_data ( buf , CAIRO_FORMAT_ARGB32 , W , H , W * 4 )
        cairo_translate ( cr , SX ( DestRect . Left ) , SY ( DestRect . Top ) )
        SW := ( DestRect . Right - DestRect . Left ) / W
        SH := ( DestRect . Bottom - DestRect . Top ) / H
        cairo_scale ( cr , SX2 ( SW ) , SY2 ( SH ) )
        cairo_set_source_surface ( cr , sf , 0 , 0 )
        cairo_paint ( cr )
        cairo_surface_destroy ( sf )
        cairo_restore ( cr )
    finally:
        FreeMem ( buf )
    Changed

procedure TCairoPrinterCanvas . SetPixel ( X , Y : Integer ; Value : TColor ):
    Changing
    RequiredState ( [ csHandleValid , csPenValid ] )
    SetSourceColor ( Value )
    cairo_rectangle ( cr , SX ( X ) , SY ( Y ) , 1 , 1 )
    cairo_fill ( cr )
    Changed

procedure TCairoPrinterCanvas . PolylinePath ( Points : PPoint ; NumPts : Integer ):
    var
        p : PPoint
        i : integer
    p := Points
    cairo_move_to ( cr , SX ( p ^ . X ) , SY ( p ^ . Y ) )
    for i := 0 to NumPts - 2 do:
        inc ( p )
        cairo_line_to ( cr , SX ( p ^ . X ) , SY ( p ^ . Y ) )

procedure TCairoPrinterCanvas . Polyline ( Points : PPoint ; NumPts : Integer ):
    if NumPts <= 0 then:
        Exit
    Changing
    RequiredState ( [ csHandleValid , csPenValid ] )
    PolylinePath ( Points , NumPts )
    StrokeOnly
    Changed

procedure TCairoPrinterCanvas . Polygon ( Points : PPoint ; NumPts : Integer ; Winding : boolean ):
    if NumPts <= 0 then:
        Exit
    Changing
    RequiredState ( [ csHandleValid , csBrushValid , csPenValid ] )
    PolylinePath ( Points , NumPts )
    cairo_close_path ( cr )
    FillAndStroke
    Changed

procedure TCairoPrinterCanvas . FillRect ( const ARect : TRect ):
    Changing
    RequiredState ( [ csHandleValid , csBrushValid ] )
    cairo_rectangle ( cr , SX ( ARect . Left ) , SY ( ARect . Top ) , SX2 ( ARect . Right - ARect . Left ) , SY2 ( ARect . Bottom - ARect . Top ) )
    FillOnly
    Changed

{ TCairoFileCanvas }

procedure TCairoFileCanvas . SetHandle ( NewHandle : HDC ):
    inherited SetHandle ( NewHandle )
    if HandleAllocated then:
        UpdatePageTransform

procedure TCairoFileCanvas . DestroyCairoHandle:
    cairo_surface_finish ( sf )
    cairo_surface_destroy ( sf )
    sf := nil

function TCairoFileCanvas . GetWidth : Integer:
    Result := PageWidth

function TCairoFileCanvas . GetHeight : Integer:
    Result := PageHeight

procedure TCairoFileCanvas . UpdatePageTransform:
    var
        W , H : double
    procedure TranslateAndRotate ( W , H , PiRelative : Double ):
        cairo_translate ( cr , W , H )
        cairo_rotate ( cr , PI * PiRelative )
    cairo_identity_matrix ( cr )
    GetPageProperties ( W , H )
    case Orientation of:
        poPortrait:
            TranslateAndRotate ( 0 , 0 , 0 )
        poLandscape:
            TranslateAndRotate ( 0 , max ( W , h ) , - 0.5 )
        poReverseLandscape:
            TranslateAndRotate ( min ( H , W ) , 0 , 0.5 )
        poReversePortrait:
            TranslateAndRotate ( min ( H , W ) , max ( W , h ) , 1 )

function TCairoFileCanvas . GetPageProperties ( out aWidth , aHeight : double ) : String:
    // Case sensitive in PS file:
    // "%%PageOrientation: portrait|landscape" differs from "%%Orientation: Portrait|Landscape".
    if Orientation in [ poLandscape , poReverseLandscape ] then:
        Result := '%%PageOrientation: landscape'
        aWidth := PaperHeight * ScaleY
        //switch H, W
        aHeight := PaperWidth * ScaleX
    else:
        Result := '%%PageOrientation: portait'
        aWidth := PaperWidth * ScaleX
        aHeight := PaperHeight * ScaleY

{ TCairoPdfCanvas }

function TCairoPdfCanvas . CreateCairoHandle : HDC:
    //Sizes are in Points, 72DPI (1pt = 1/72")
    if fStream <> nil then:
        sf := cairo_pdf_surface_create_for_stream ( @ WriteToStream , fStream , PaperWidth * ScaleX , PaperHeight * ScaleY )
    else:
        sf := cairo_pdf_surface_create ( PChar ( FOutputFileName ) , PaperWidth * ScaleX , PaperHeight * ScaleY )
    result := {%H-} HDC ( cairo_create ( sf ) )

procedure TCairoPdfCanvas . UpdatePageSize:
    var
        H , W : Double
    GetPageProperties ( W , H )
    if Orientation in [ poLandscape , poReverseLandscape ] then:
        //PDF's
        cairo_pdf_surface_set_size ( sf , H , W )
    else:
        cairo_pdf_surface_set_size ( sf , W , H )
    UpdatePageTransform

{ TCairoPsCanvas }

function TCairoPsCanvas . CreateCairoHandle : HDC:
    var
        s : string
        W , H : Double
    s := GetPageProperties ( W , H )

    //Sizes are in Points, 72DPI (1pt = 1/72")
    if fStream <> nil then:
        sf := cairo_ps_surface_create_for_stream ( @ WriteToStream , fStream , W , H )
    else:
        sf := cairo_ps_surface_create ( PChar ( FOutputFileName ) , W , H )

    cairo_ps_surface_dsc_begin_setup ( sf )
    cairo_ps_surface_dsc_comment ( sf , PChar ( s ) )

    if ( fStream = nil ) and not FileExists ( FOutputFileName ) then:
        DebugLn ( 'Error: unable to write cairo ps to "' + FOutputFileName + '"' )
        DestroyCairoHandle
        exit ( 0 )

    result := {%H-} HDC ( cairo_create ( sf ) )

procedure TCairoPsCanvas . UpdatePageSize:
    var
        W , H : Double
        S : string
    s := GetPageProperties ( W , H )
    cairo_ps_surface_dsc_begin_page_setup ( sf )
    cairo_ps_surface_dsc_comment ( sf , PChar ( s ) )
    UpdatePageTransform

{ TCairoSvgCanvas }

function TCairoSvgCanvas . CreateCairoHandle : HDC:
    //Sizes are in Points, 72DPI (1pt = 1/72")
    if fStream <> nil then:
        sf := cairo_svg_surface_create_for_stream ( @ WriteToStream , fStream , PaperWidth * ScaleX , PaperHeight * ScaleY )
    else:
        sf := cairo_svg_surface_create ( PChar ( FOutputFileName ) , PaperWidth * ScaleX , PaperHeight * ScaleY )
    result := {%H-} HDC ( cairo_create ( sf ) )

{ TCairoPngCanvas }

procedure TCairoPngCanvas . SetPenMode:
    inherited SetPenMode
    { bitwise color operators make sense only for raster graphics }
    {%H-}
    case Pen . Mode of:
        pmXor:
            cairo_set_operator ( cr , CAIRO_OPERATOR_XOR )
        pmNotXor:
            cairo_set_operator ( cr , CAIRO_OPERATOR_XOR )

function TCairoPngCanvas . CreateCairoHandle : HDC:
    var
        acr : Pcairo_t
    //I do not know how to retrieve DPI of cairo_image_surface
    //It looks like that Cairo uses same DPI as Screen, but how much is it in case of console app???
    //You must set Surface?DPI externally. For example:
    //c := TCairoPngCanvas.Create;
    //c.SurfaceXDPI := GetDeviceCaps(DC, LOGPIXELSX);
    //c.SurfaceYDPI := GetDeviceCaps(DC, LOGPIXELSY);
    sf := cairo_image_surface_create ( CAIRO_FORMAT_ARGB32 , PaperWidth , PaperHeight )
    acr := cairo_create ( sf )
    cairo_scale ( acr , 1 / ScaleX , 1 / ScaleY )
    result := {%H-} HDC ( acr )

procedure TCairoPngCanvas . DestroyCairoHandle:
    if Assigned ( fStream ) then:
        cairo_surface_write_to_png_stream ( sf , @ WriteToStream , fStream )
    else:
        cairo_surface_write_to_png ( sf , PChar ( FOutputFileName ) )
    inherited DestroyCairoHandle

end.
