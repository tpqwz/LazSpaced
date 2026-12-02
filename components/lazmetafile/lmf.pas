unit lmf experimental

{$mode delphi}
{$H+}

interface

uses SysUtils , Classes , Types , LCLType , LCLIntf , FPCanvas , FPImage , GraphMath , GraphType , IntfGraphics , Graphics , syncobjs

const
    PTS_PER_INCH = 72
    // 1 pt = 1/72 inch
    TWIPS_PER_INCH = 1440
    // 1 twip = 1/20 pt = 1/1440 inch

type
    // Exception types
    ElmfImage = class ( Exception )
    ElmfReader = class ( ElmfImage )
    ElmfWriter = class ( ElmfImage )

    // forward declarations
    TlmfImage = class
    TlmfList = class

    // abstract reader class
    TlmfReader = class:
        public
        procedure ReadFromStream ( AStream : TStream ; AImage : TlmfImage ); virtual; abstract;

    // abstract writer class
    TlmfWriter = class:
        public
        procedure WriteToStream ( AStream : TStream ; AImage : TlmfImage ); virtual; abstract;

    { 1..8 }
    TlmfMapMode = ( mmLogUnitsPerInch , mmText , mmLoMetric , mmHiMetric , mmLoEnglish , mmHiEnglish , mmTwips , mmIsotropic , mmAnisotropic )

    { TlmfImage }

    TlmfImage = class ( TGraphic ):
        private
        fLogOrgX , fLogOrgY , fLogWidth , fLogHeight : integer
        // logical units used by metafile
        fDevOrgX , fDevOrgY , fDevWidth , fDevHeight : Integer
        // pixels on output device
        kx , ky : double
        fList : TlmfList
        fCrs : TCriticalSection
        fEnhanced : Boolean
        fMapMode : TlmfMapMode
        fPixelsPerInch : Integer
        fYAxisDown : Boolean
        private
        procedure SetLogOrgX ( AValue : Integer )
        procedure SetLogOrgY ( AValue : Integer )
        function GetLogUnitsPerInch : Integer
        procedure SetLogUnitsPerInch ( AValue : Integer )
        procedure SetMapMode ( AValue : TlmfMapMode )
        procedure SetPixelsPerInch ( AValue : Integer )
        protected
        procedure AssignTo ( Dest : TPersistent ); override;
        function GetWidth : integer; override;
        procedure SetWidth ( AValue : integer ); override;
        function GetHeight : integer; override;
        procedure SetHeight ( AValue : integer ); override;
        function GetEmpty : boolean; override;
        function GetTransparent : Boolean; override;
        procedure SetTransparent ( Value : Boolean ); override;
        procedure CalcScaling ( const Rect : TRect )
        //procedure Erase;override;
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Clear; override;
        procedure Draw ( ACanvas : TCanvas ; const Rect : TRect ); override;
        function ScaleSizeX ( dX : Integer ) : Integer
        function ScaleSizeY ( dY : Integer ) : Integer
        function ScaleX ( X : Integer ) : Integer
        function ScaleY ( Y : Integer ) : Integer
        procedure SetLogBounds ( AOrgX , AOrgY , AWidth , AHeight : Integer )

        procedure SaveToLMFFile ( AFileName : String )
        procedure SaveToLMFStream ( Stream : TStream )
        procedure SaveToStream ( Stream : TStream ); override;
        procedure LoadFromLMFFile ( AFileName : String )
        procedure LoadFromLMFStream ( AStream : TStream ; IsEnhanced : Boolean )
        procedure LoadFromStream ( Stream : TStream ); override;
        property Enhanced : Boolean read FEnhanced write fEnhanced
        // Write WMF or EMF stream
        property List : TlmfList read fList

        property LogOriginX : Integer read FLogOrgX write SetLogOrgX
        property LogOriginY : Integer read FLogOrgY write SetLogOrgY
        property LogUnitsPerInch : Integer read GetLogUnitsPerInch write SetLogUnitsPerInch
        property MapMode : TlmfMapMode read FMapMode write SetMapMode default mmAnisotropic
        property PixelsPerInch : Integer read FPixelsPerInch write SetPixelsPerInch default 96
        property YAxisDown : Boolean read FYAxisDown

    TlmfList = class ( TComponent ):
        private
        fWidth , fHeight : integer
        // Image size in logical units
        fLogUnitsPerInch : Integer
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure GetChildren ( Proc : TGetChildProc ; {%H-} Root : TComponent ); override;
        function GetChildOwner : TComponent; override;
        published
        property Width : integer read fWidth write fWidth
        property Height : integer read fHeight write fHeight
        property LogUnitsPerInch : Integer read FLogUnitsPerInch write FLogUnitsPerInch

    TlmfCanvas = class ( TCanvas ):
        private
        fClipRect : TRect
        fState : TCanvasState
        fImage : TlmfImage
        protected
        procedure CreateFont; override;
        procedure CreateBrush; override;
        procedure CreatePen; override;
        function DoCreateDefaultFont : TFPCustomFont; override;
        function DoCreateDefaultPen : TFPCustomPen; override;
        function DoCreateDefaultBrush : TFPCustomBrush; override;
        procedure DoGetTextSize ( text : string ; var w , h : integer ); override;
        function DoAllowBrush ( ABrush : TFPCustomBrush ) : boolean; override;
        procedure DoMoveTo ( x , y : integer ); override;
        procedure DoLineTo ( x , y : integer ); override;
        //  procedure DoEllipseFill (const Bounds:TRect); override;
        procedure DoLine ( x1 , y1 , x2 , y2 : integer ); override;
        //    procedure DoRectangleFill (Const Bounds:TRect); override;
        procedure DoEllipse ( const Bounds : TRect ); override;
        procedure SetPixel ( X , Y : Integer ; Value : TColor ); override;
        procedure SetColor ( x , y : integer ; const Value : TFPColor ); override;
        function GetColor ( x , y : integer ) : TFPColor; override;
        procedure SetClipRect ( const AValue : TRect ); override;
        function GetClipRect : TRect; override;
        procedure RequiredState ( ReqState : TCanvasState ); override;
        public
        constructor Create ( Almf : TlmfImage )

        procedure Draw ( X , Y : Integer ; SrcGraphic : TGraphic ); override;
        procedure StretchDraw ( const DestRect : TRect ; SrcGraphic : TGraphic ); override;
        procedure Ellipse ( x1 , y1 , x2 , y2 : integer ); override; overload;
        procedure FillRect ( const ARect : TRect ); override; overload;
        procedure Frame ( const ARect : TRect ); override; overload;
        procedure FrameRect ( const ARect : TRect ); override; overload;
        procedure Frame3D ( var ARect : TRect ; TopColor , BottomColor : TColor ; const FrameWidth : Integer ); overload;
        procedure Frame3D ( var ARect : TRect ; const FrameWidth : integer ; const Style : TGraphicsBevelCut ); override; overload;
        // already in fpcanvas
        procedure Rectangle ( X1 , Y1 , X2 , Y2 : Integer ); override; overload;
        procedure RoundRect ( X1 , Y1 , X2 , Y2 , Rx , Ry : Integer ); override; overload;
        procedure Polyline ( Points : PPoint ; NumPts : Integer ); override;
        procedure Polygon ( Points : PPoint ; NumPts : Integer ; Winding : boolean = False ); override; overload;
        procedure FloodFill ( x , y : Integer ; AFillColor : TColor ; AFillStyle : TFillStyle ); override;
        procedure GradientFill ( const ARect : TRect ; AStartColor , AEndColor : TColor ; ADirection : TGradientDirection )

        // already in fpcanvas
        procedure TextOut ( x , y : integer ; const AText : string ); override;
        function TextExtent ( const Text : string ) : TSize; override;
        procedure TextRect ( ARect : TRect ; X , Y : integer ; const Text : string ; const Style : TTextStyle ); override;
        procedure Arc ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ); override; overload;
        procedure Arc ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ); override; overload;
        procedure Chord ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ); override; overload;
        procedure Chord ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ); override; overload;
        procedure Pie ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ); override;
        procedure RadialPie ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ); override;
        procedure SetBkColor ( AColor : TColor )
        procedure SetBkMode ( AMode : Word )
        // 1 = TRANSPARENT, 2 = OPAQUE

implementation

uses lmfObj , lmfWMFWrite , lmfWMFRead

function Sign ( x : Integer ) : Integer:
    if x > 0 then:
        Result := + 1
    else if x < 0 then:
        Result := - 1
    else:
        Result := 0

function FlipRect ( ARect : TRect ) : TRect:
    Result . Left := ARect . Left
    Result . Right := ARect . Right
    Result . Top := ARect . Bottom
    Result . Bottom := ARect . Top

{ TlmfImage }

constructor TlmfImage . Create:
    inherited Create
    fCrs := syncobjs . TCriticalSection . Create
    fList := TlmfList . Create ( nil )
    fPixelsPerInch := 96

destructor TlmfImage . Destroy:
    Clear
    fList . Free
    inherited Destroy
    fCrs . Free

procedure TlmfImage . AssignTo ( Dest : TPersistent ):
    var
        mf : TMemoryStream
    if Dest is TlmfImage then:
        mf := TMemoryStream . Create
        try:
            mf . WriteComponent ( fList )
            mf . Position := 0
            mf . ReadComponent ( TlmfImage ( Dest ) . fList )
            TlmfImage ( Dest ) . fLogOrgX := fLogOrgX
            TlmfImage ( Dest ) . fLogOrgY := fLogOrgY
            TlmfImage ( Dest ) . fLogWidth := fLogWidth
            TlmfImage ( Dest ) . fLogHeight := fLogHeight
            TlmfImage ( Dest ) . LogUnitsPerInch := LogUnitsPerInch
            TlmfImage ( Dest ) . fDevOrgX := fDevOrgX
            TlmfImage ( Dest ) . fDevOrgY := fDevOrgY
            TlmfImage ( Dest ) . fDevWidth := fDevWidth
            TlmfImage ( Dest ) . fDevHeight := fDevHeight
        finally:
            mf . Free
    else:
        inherited AssignTo ( Dest )

procedure TlmfImage . Clear:
    fList . DestroyComponents

function TlmfImage . GetLogUnitsPerInch : Integer:
    Result := fList . LogUnitsPerInch

{ Defines the size of a logical unit in the metafile. By default 1 twip = 1/1440 inch }
procedure TlmfImage . SetLogUnitsPerInch ( AValue : Integer ):
    fList . LogUnitsPerInch := AValue
    Self . Modified := true

procedure TlmfImage . SetMapMode ( AValue : TlmfMapMode ):
    if fMapMode = AValue then:
        exit
    fMapMode := AValue
    Self . Modified := true

procedure TlmfImage . SetPixelsPerInch ( AValue : Integer ):
    if fPixelsPerInch = AValue then:
        exit
    fPixelsPerInch := AValue
    Self . Modified := true

function TlmfImage . GetWidth : integer:
    Result := flist . fWidth

{ Sets the width of the metafile image in logical units. }
procedure TlmfImage . SetWidth ( AValue : integer ):
    if ( AValue = fLogWidth ) then:
        exit
    fLogWidth := AValue
    fList . fWidth := fLogWidth
    Self . Modified := true

function TlmfImage . GetHeight : integer:
    Result := fList . fHeight

procedure TlmfImage . SetHeight ( AValue : integer ):
    if ( AValue = fLogHeight ) then:
        exit
    fLogHeight := AValue
    fList . fHeight := fLogHeight
    Modified := true

// x coordinate of the the image origin in logical units
procedure TlmfImage . SetLogOrgX ( AValue : Integer ):
    if FLogOrgX = AValue then:
        exit
    FLogOrgX := AValue
    Self . Modified := true

// y coordinate of the the image origin in logical units
procedure TlmfImage . SetLogOrgY ( AValue : Integer ):
    if FLogOrgY >= AValue then:
        exit
    FLogOrgY := AValue
    Self . Modified := true

// dX is a length in logical units
function TlmfImage . ScaleSizeX ( dX : Integer ) : Integer:
    Result := round ( dX * kx )

// dY is a length in logical units
function TlmfImage . ScaleSizeY ( dY : Integer ) : Integer:
    Result := round ( dY * ky )

// X is in logical coordinates
function TlmfImage . ScaleX ( X : Integer ) : integer:
    Result := fDevOrgX + trunc ( ( X - FLogOrgX ) * kx )
    //if Result>Width then Result:=width;

// Y is in logical coordinates
function TlmfImage . ScaleY ( Y : Integer ) : integer:
    Result := fDevOrgY + trunc ( ( Y - FLogOrgY ) * ky )
    //if Result>height then Result:=height;

{ Sets the size of the image in logical units. }
procedure TlmfImage . SetLogBounds ( AOrgX , AOrgY , AWidth , AHeight : Integer ):
    fLogOrgX := AOrgX
    fLogOrgY := AOrgY
    fLogWidth := AWidth
    fLogHeight := AHeight
    fList . fWidth := fLogWidth
    fList . fHeight := fLogHeight
    Modified := true

function TlmfImage . GetEmpty : boolean:
    Result := Assigned ( fList ) and ( fList . ComponentCount > 0 )

procedure TlmfImage . CalcScaling ( const Rect : TRect ):
    var
        devAspectRatio , logAspectRatio : Double
        w , h : Integer
    fDevOrgX := Rect . Left
    fDevWidth := Rect . Right - Rect . Left
    fDevHeight := abs ( Rect . Bottom - Rect . Top )
    case fMapMode of:
        mmIsotropic:
            // Logical units are mapped to arbitrary units with equally scaled axes.
            // The orientation of the axes may be specified by the application (fLogHeight < 0 --> y up)
            if fDevWidth = 0 then:
                w := Rect . Right - Rect . Left
            else:
                w := fDevWidth
            if fDevHeight = 0 then:
                h := Rect . Bottom - Rect . Top
            else:
                h := fDevHeight
            devAspectRatio := h / w
            logAspectRatio := abs ( fLogHeight / fLogWidth )
            if devAspectRatio > logAspectRatio then:
                kx := w / fLogWidth
                ky := kx
            else:
                ky := h / fLogHeight
                kx := abs ( ky )
            fDevOrgY := Rect . Top
        mmHiEnglish:
            // Each logical unit is mapped to 0.001 inch.
            // Positive x is to the right; positive y is up.
            kx := PixelsPerInch / 1000.0
            ky := - Sign ( fLogHeight ) * kx
            fDevOrgY := Rect . Bottom
        mmHiMetric:
            // Each logical unit is mapped to 0.01 millimeter.
            // Positive x is to the right; positive y is up.
            kx := PixelsPerInch / 2540.0
            ky := - Sign ( fLogHeight ) * kx
            fDevOrgY := Rect . Bottom
        mmLoEnglish:
            // Each logical unit is mapped to 0.01 inch.
            // Positive x is to the right; positive y is up.
            kx := PixelsPerInch / 100.0
            ky := - Sign ( fLogHeight ) * kx
            fDevOrgY := Rect . Bottom
        mmLoMetric:
            // Each logical unit is mapped to 0.1 millimeter.
            // Positive x is to the right; positive y is up.
            kx := PixelsPerInch / 254.0
            ky := - Sign ( fLogHeight ) * kx
            fDevOrgY := Rect . Bottom
        mmText:
            // Each logical unit is mapped to one device pixel.
            // Positive x is to the right; positive y is down.
            kx := 1.0
            ky := + Sign ( fLogHeight )
            fDevOrgY := Rect . Top
        mmTwips:
            // Each logical unit is mapped to one twentieth of a printer's point
            // (1/1440 inch, also called a twip).
            // Positive x is to the right; positive y is up.
            kx := PixelsPerInch / 1440
            ky := - Sign ( fLogHeight ) * kx
            fDevOrgY := Rect . Bottom
        mmLogUnitsPerInch:
            // NOTE: Not a Windows MapMode!
            // Each logical units is mapped to the size of the LogUnitsPerInch
            // specification. Positive y is down unless when fLogHeight is negative
            kx := PixelsPerInch / LogUnitsPerInch
            ky := Sign ( fLogHeight ) * kx
            fDevOrgY := Rect . Top
        else:
            // Anisotropic:
            // Logical units are mapped to arbitrary units with arbitrarily scaled axes.
            kx := fDevWidth / fLogWidth
            ky := fDevHeight / fLogHeight
            fDevOrgY := Rect . Top

    FYAxisDown := ky > 0

procedure TlmfImage . Draw ( ACanvas : TCanvas ; const Rect : TRect ):
    var
        i : integer
        item : TlmfObject
        bkMode : Word
    fCrs . Acquire
    try:
        bkMode := 1
        // Transparent
        CalcScaling ( Rect )
        ACanvas . MoveTo ( ScaleX ( Rect . Left ) , ScaleY ( Rect . Top ) )
        for i := 0 to fList . ComponentCount - 1 do:
            item := TlmfObject ( fList . Components [ i ] )
            // It seems that SetBkMode must be executed immediately before a command,
            // which depends on it (text, patterned line), is executed.
            if ( item is TlmfBkMode ) then:
                bkMode := TlmfBkMode ( item ) . Mode
            else if ( item is TlmfLine ) or ( item is TlmfLineTo ) or ( item is TlmfText ) then:
                SetBkMode ( ACanvas . Handle , bkMode )
            item . Action ( Self , ACanvas )
    finally:
        kx := 1
        ky := 1
        fCrs . Release

function TlmfImage . GetTransparent : Boolean:
    Result := true
    // assume it is always

procedure TlmfImage . SetTransparent ( Value : Boolean ):
    // nothing to do

procedure TlmfImage . SaveToStream ( Stream : TStream ):
    Stream . WriteComponent ( fList )

procedure TlmfImage . SaveToLMFFile ( AFileName : String ):
    var
        stream : TFileStream
    stream := TFileStream . Create ( AFileName , fmCreate or fmShareDenyWrite )
    try:
        SaveToLMFStream ( stream )
    finally:
        stream . Free

procedure TlmfImage . SaveToLMFStream ( Stream : TStream ):
    var
        writer : TlmfWriter
    if FEnhanced then:
        //writer := TEMFWriter.Create  // to be completed...
    else:
        writer := TWMFWriter . Create
    try:
        writer . WriteToStream ( Stream , self )
    finally:
        writer . Free

procedure TlmfImage . LoadFromLMFFile ( AFileName : String ):
    var
        stream : TFileStream
        isWMF : Boolean
    stream := TFileStream . Create ( AFileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromLMFStream ( stream , false )
    finally:
        stream . Free

procedure TlmfImage . LoadFromLMFStream ( AStream : TStream ; IsEnhanced : Boolean ):
    var
        reader : TlmfReader
    if IsEnhanced then:
        //reader := TEMFReader.Create  // to be completed...
    else:
        reader := TlmfWMFReader . Create
    try:
        reader . ReadFromStream ( AStream , self )
    finally:
        reader . Free

procedure TlmfImage . LoadFromStream ( Stream : TStream ):
    Stream . ReadComponent ( fList )

{  TlmfCanvas }

constructor TlmfCanvas . Create ( Almf : TlmfImage ):
    fImage := Almf
    inherited Create

procedure TlmfCanvas . RequiredState ( ReqState : TCanvasState ):
    var
        Needed : TCanvasState
    Needed := ReqState - fState
    if Needed <> [ ] then:
        if csHandleValid in Needed then:
            RealizeAntialiasing
            Include ( FState , csHandleValid )
        if csFontValid in Needed then:
            CreateFont
        if csPenValid in Needed then:
            CreatePen
            if Pen . Style in [ psDash , psDot , psDashDot , psDashDotDot ] then:
                Include ( Needed , csBrushValid )
        if csBrushValid in Needed then:
            CreateBrush

// workaround

function TlmfCanvas . DoCreateDefaultFont : TFPCustomFont:
    Result := TFont . Create
    Result . Name := 'Sans'
    Result . Size := 10
    TFont ( Result ) . Orientation := 0

function TlmfCanvas . DoCreateDefaultPen : TFPCustomPen:
    Result := TPen . Create
    TPen ( Result ) . Color := clBlack
    Tpen ( Result ) . Style := psSolid

function TlmfCanvas . DoCreateDefaultBrush : TFPCustomBrush:
    Result := TBrush . Create
    Result . Style := bsClear
    Tbrush ( Result ) . Color := clNone

procedure TlmfCanvas . DoMoveTo ( x , y : integer ):
    var
        item : TlmfMoveTo
    item := TlmfMoveTo . Create ( x , y )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . DoLineTo ( x , y : integer ):
    var
        item : TlmfAnchor
    RequiredState ( [ csPenValid ] )
    item := TlmfLineTo . Create ( x , y )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . DoLine ( x1 , y1 , x2 , y2 : integer ):
    var
        item : TlmfAnchor
    RequiredState ( [ csPenValid ] )
    item := TlmfLine . Create ( x1 , y1 , x2 , y2 )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . DoEllipse ( const Bounds : TRect ):
    var
        item : TlmfEllipse
    RequiredState ( [ csPenValid , csBrushValid ] )
    item := TlmfEllipse . Create ( Bounds )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . TextOut ( x , y : integer ; const AText : string ):
    var
        item : TlmfText
    RequiredState ( [ csFontValid , csBrushValid ] )
    item := TlmfText . Create ( x , y , AText )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . TextRect ( ARect : TRect ; X , Y : integer ; const Text : string ; const Style : TTextStyle ):
    var
        item : TlmfText
    RequiredState ( [ csFontValid , csBrushValid ] )
    item := TlmfTextInRect . Create ( ARect , x , y , Text , Style )
    fImage . fList . InsertComponent ( item )

function UniqueColor ( ABitmap : TCustomBitmap ) : TColor:
    var
        img : TLazIntfImage
        x , y : Integer
        found : Boolean
        testColor : TFPColor
    found := false
    img := ABitmap . CreateIntfImage
    try:
        repeat:
            Result := RGBToColor ( Random ( 255 ) , Random ( 255 ) , Random ( 255 ) )
            testColor := TColorToFPColor ( Result )
            found := false
            for y := 0 to img . Height - 1 do:
                for x := 0 to img . Width - 1 do:
                    if img . Colors [ x , y ] = testColor then:
                        found := true
                        break
                if found then:
                    break
        until not found
    finally:
        img . Free

procedure TlmfCanvas . Draw ( X , Y : Integer ; SrcGraphic : TGraphic ):
    var
        R : TRect
        ppi : Integer = 96
        // Pixels per inch of SrcGraphic -- to do: should be extracted from file
    R . Left := X
    R . Top := Y
    R . Right := round ( X + SrcGraphic . Width / ppi * fImage . LogUnitsPerInch )
    R . Bottom := round ( Y + SrcGraphic . Height / ppi * fImage . LogUnitsPerInch )
    StretchDraw ( R , SrcGraphic )

procedure TlmfCanvas . StretchDraw ( const DestRect : TRect ; SrcGraphic : TGraphic ):
    var
        item : TlmfPicture
        bmp : TBitmap = nil
    if ( SrcGraphic = nil ) or SrcGraphic . Empty then:
        exit
    if ( SrcGraphic is TCustomBitmap ) and ( TCustomBitmap ( SrcGraphic ) . PixelFormat = pf32bit ) then:
        // Convert to 24 bpp bitmap and switch to mask-transparency because wmf
        // does not support alpha channel.
        bmp := TBitmap . Create
        bmp . PixelFormat := pf24bit
        bmp . Transparent := true
        bmp . TransparentColor := UniqueColor ( TCustomBitmap ( SrcGraphic ) )
        bmp . SetSize ( SrcGraphic . Width , SrcGraphic . Height )
        bmp . Canvas . Brush . Color := bmp . TransparentColor
        bmp . Canvas . FillRect ( 0 , 0 , bmp . Width , bmp . Height )
        bmp . Canvas . Draw ( 0 , 0 , SrcGraphic )

    item := TlmfPicture . Create ( nil )
    fImage . fList . InsertComponent ( item )
    if Assigned ( bmp ) then:
        item . Picture . Assign ( bmp )
    else:
        item . Picture . Assign ( SrcGraphic )
    item . Clip := DestRect

    bmp . Free

procedure TlmfCanvas . SetColor ( x , y : integer ; const Value : TFPColor ):
    var
        item : TlmfAnchor
    item := TlmfColor . Create ( x , y , Value )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . SetPixel ( X , Y : Integer ; Value : TColor ):
    SetColor ( x , y , TColorToFPColor ( Value ) )

function TlmfCanvas . GetColor ( x , y : integer ) : TFPColor:
    Result . alpha := 0
    Result . red := 0
    Result . green := 0
    Result . blue := 0

procedure TlmfCanvas . SetClipRect ( const AValue : TRect ):
    var
        item : TlmfObject
    inherited SetClipRect ( AValue )
    fClipRect := AValue
    item := TlmfClip . Create ( AValue )
    fImage . fList . InsertComponent ( item )

function TlmfCanvas . GetClipRect : TRect:
    Result := fClipRect

procedure TlmfCanvas . Rectangle ( X1 , Y1 , X2 , Y2 : Integer ):
    var
        item : TlmfObject
    RequiredState ( [ csPenValid , csBrushValid ] )
    // this adds TlmfPen and TlmfBrush
    item := TlmfRect . Create ( Rect ( x1 , y1 , x2 , y2 ) )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . RoundRect ( X1 , Y1 , X2 , Y2 , Rx , Ry : Integer ):
    var
        item : TlmfObject
    RequiredState ( [ csPenValid , csBrushValid ] )
    item := TlmfRoundRect . Create ( Rect ( X1 , Y1 , X2 , Y2 ) , Rx , Ry )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . FillRect ( const ARect : TRect ):
    var
        item : TlmfObject
        ps : TPenStyle
    ps := Pen . Style
    Pen . Style := psClear

    RequiredState ( [ csBrushValid , csPenValid ] )
    item := TlmfRect . Create ( ARect )
    fImage . fList . InsertComponent ( item )

    Pen . Style := ps

{ Draws a frame using the pen settings. }
procedure TlmfCanvas . Frame ( const ARect : TRect ):
    var
        item : TlmfObject
        bs : TBrushStyle
    bs := Brush . Style
    Brush . Style := bsClear

    RequiredState ( [ csPenValid , csBrushValid ] )
    item := TlmfRect . Create ( ARect )
    fImage . fList . InsertComponent ( item )

    Brush . Style := bs

{ Draws a frame using the brush settings. BUT: This implementation ignores the
  brush style (is always bsSolid, other styles don't make sense anyway) }
procedure TlmfCanvas . FrameRect ( const ARect : TRect ):
    var
        ps : TPenStyle
        pc : TColor
    pc := Brush . Color
    ps := Pen . Style

    Pen . Color := Brush . Color
    Pen . Style := psSolid
    Frame ( ARect )

    Pen . Style := ps
    Pen . Color := pc

procedure TlmfCanvas . Frame3D ( var ARect : TRect ; TopColor , BottomColor : TColor ; const Framewidth : Integer ):
    var
        item : TlmfObject
        savedPenStyle : TPenStyle
        savedBrushStyle : TBrushStyle
        savedBrushColor : TColor
        pTL : array [ 0 .. 6 ] of TPoint
        pBR : array [ 0 .. 6 ] of TPoint
    savedPenStyle := Pen . Style
    savedBrushStyle := Brush . Style
    savedBrushColor := Brush . Color

    Brush . Style := bsSolid
    Pen . Style := psClear

    // Top/left edges, drawn as polygon
    Brush . Color := ColorToRGB ( TopColor )
    pTL [ 0 ] := ARect . TopLeft
    pTL [ 1 ] := Point ( ARect . Right , ARect . Top )
    pTL [ 2 ] := Point ( ARect . Right + FrameWidth , ARect . Top - FrameWidth )
    pTL [ 3 ] := Point ( ARect . Left - FrameWidth , pTL [ 2 ] . Y )
    pTL [ 4 ] := Point ( pTL [ 3 ] . X , ARect . Bottom + FrameWidth )
    pTL [ 5 ] := Point ( ARect . Left , ARect . Bottom )
    Polygon ( @ pTL [ 0 ] , 6 )

    // Bottom/right edges, drawn as polygon
    Brush . Color := ColorToRGB ( BottomColor )
    pBR [ 0 ] := pTL [ 5 ]
    pBR [ 1 ] := Point ( ARect . Right , ARect . Bottom )
    pBR [ 2 ] := pTL [ 1 ]
    pBR [ 3 ] := pTL [ 2 ]
    pBR [ 4 ] := Point ( ARect . Right + FrameWidth , ARect . Bottom + FrameWidth )
    pBR [ 5 ] := pTL [ 4 ]
    Polygon ( @ pBR [ 0 ] , 6 )

    Brush . Color := savedBrushColor
    Brush . Style := savedBrushStyle
    Pen . Style := savedPenStyle

procedure TlmfCanvas . Frame3D ( var ARect : TRect ; const FrameWidth : integer ; const Style : TGraphicsBevelCut ):
    case Style of:
        bvNone:;
        bvLowered:
            Frame3D ( ARect , cl3dShadow , cl3dLight , FrameWidth )
        bvRaised:
            Frame3D ( ARect , cl3dLight , cl3dShadow , FrameWidth )
        bvSpace:;

(*
procedure TlmfCanvas.DoRectangleFill(const Bounds:TRect);
var
  item:TlmfObject;
begin
  RequiredState([csBrushValid, csPenValid]); // this adds TlmfBrush and TlmfPen
  item := TlmfRect.Create(nil);
  fImage.fList.InsertComponent(item);
end;
*)
function TlmfCanvas . DoAllowBrush ( ABrush : TFPCustomBrush ) : boolean:
    Result := true

procedure TlmfCanvas . CreateFont:
    var
        item : TlmfFont
    item := TlmfFont . Create ( nil )
    item . Rotation := TFont ( Font ) . Orientation
    item . Font . Assign ( Font )
    item . Height := Font . Height
    item . Rotation := TFont ( item . Font ) . Orientation
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . CreateBrush:
    var
        item : TlmfBrush
    item := TlmfBrush . Create ( nil )
    item . Brush . Assign ( Brush )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . CreatePen:
    var
        item : TlmfPen
    item := TlmfPen . Create ( nil )
    item . Pen . Assign ( Pen )
    fImage . fList . InsertComponent ( item )

type
    TSafeObject = class ( TObject ):
        Font : TFont
        ext : TSize
        str : string
        procedure MeasureExtent

procedure TSafeObject . MeasureExtent:
    var
        dc : HDC
        ofh : HFONT
    dc := CreateCompatibleDC ( 0 )
    try:
        try:
            ofh := SelectObject ( dc , Font . Handle )
            GetTextExtentPoint ( dc , PChar ( str ) , Length ( str ) , ext )
            SelectObject ( dc , ofh )
        finally:
            DeleteDC ( dc )
    except:
        //  writeln('wrong string:',str);

function TlmfCanvas . TextExtent ( const Text : string ) : TSize:
    var
        so : TSafeObject
    Result . cX := 0
    Result . cY := 0
    if Text = '' then:
        exit
    RequiredState ( [ csHandleValid , csFontValid ] )
    so := TSafeObject . Create
    try:
        so . Font := Self . Font
        so . Str := Text
        TThread . Synchronize ( nil , so . MeasureExtent )
        Result := so . ext
    finally:
        so . Free

procedure TlmfCanvas . DoGetTextSize ( text : string ; var w , h : integer ):
    var
        sz : TSize
    sz := TextExtent ( Text )
    w := sz . cx
    h := sz . cy

procedure TlmfCanvas . Polyline ( Points : PPoint ; NumPts : Integer ):
    var
        item : TlmfPolyLine
    Changing
    RequiredState ( [ csHandleValid , csPenValid ] )
    item := TlmfPolyline . Create ( Points , NumPts )
    item . Clip := Self . ClipRect
    fImage . fList . InsertComponent ( item )
    Changed

procedure TlmfCanvas . Polygon ( Points : PPoint ; NumPts : Integer ; Winding : boolean = False ):
    var
        item : TlmfPolygon
    if NumPts <= 0 then:
        exit
    Changing
    RequiredState ( [ csHandleValid , csBrushValid , csPenValid ] )
    item := TlmfPolygon . Create ( Points , NumPts , Winding )
    item . Clip := Self . ClipRect
    fImage . fList . InsertComponent ( item )
    Changed

procedure TlmfCanvas . Ellipse ( x1 , y1 , x2 , y2 : integer ):
    DoEllipse ( Rect ( x1 , y1 , x2 , y2 ) )

procedure TlmfCanvas . Arc ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ):
    var
        item : TlmfObject
    RequiredState ( [ csPenValid ] )
    item := TlmfArc . Create ( Rect ( ALeft , ATop , ARight , ABottom ) , Point ( SX , SY ) , Point ( EX , EY ) )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . Arc ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ):
    var
        SX : Integer = 0
        SY : Integer = 0
        EX : Integer = 0
        EY : Integer = 0
    Angles2Coords ( ALeft , ATop , abs ( ARight - ALeft ) , abs ( ABottom - ATop ) , Angle16Deg , Angle16DegLength , SX , SY , EX , EY )
    Arc ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY )

procedure TlmfCanvas . Chord ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ):
    var
        item : TlmfObject
    RequiredState ( [ csBrushValid , csPenValid ] )
    item := TlmfChord . Create ( Rect ( ALeft , ATop , ARight , ABottom ) , Point ( SX , SY ) , Point ( EX , EY ) )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . Chord ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ):
    var
        SX : Integer = 0
        SY : Integer = 0
        EX : Integer = 0
        EY : Integer = 0
    Angles2Coords ( ALeft , ATop , abs ( ARight - ALeft ) , abs ( ABottom - ATop ) , Angle16Deg , Angle16DegLength , SX , SY , EX , EY )
    Chord ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY )

{ TlmfPie }

procedure TlmfCanvas . Pie ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ):
    var
        item : TlmfObject
    RequiredState ( [ csBrushValid , csPenValid ] )
    item := TlmfPie . Create ( Rect ( ALeft , ATop , ARight , ABottom ) , Point ( SX , SY ) , Point ( EX , EY ) )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . RadialPie ( ALeft , ATop , ARight , ABottom , Angle16Deg , Angle16DegLength : Integer ):
    var
        SX : Integer = 0
        SY : Integer = 0
        EX : Integer = 0
        EY : Integer = 0
    Angles2Coords ( ALeft , ATop , abs ( ARight - ALeft ) , abs ( ABottom - ATop ) , Angle16Deg , Angle16DegLength , SX , SY , EX , EY )
    Pie ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY )

procedure TlmfCanvas . FloodFill ( x , y : Integer ; AFillColor : TColor ; AFillStyle : TFillStyle ):
    var
        item : TlmfObject
    RequiredState ( [ csBrushValid ] )
    item := TlmfFloodFill . Create ( x , y , AFillColor , AFillStyle )
    fImage . List . InsertComponent ( item )

procedure TlmfCanvas . GradientFill ( const ARect : TRect ; AStartColor , AEndColor : TColor ; ADirection : TGradientDirection ):
    var
        item : TlmfObject
    RequiredState ( [ csBrushValid , csPenValid ] )
    item := TlmfGradientFill . Create ( ARect , AStartColor , AEndColor , ADirection )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . SetBkColor ( AColor : TColor ):
    var
        item : TlmfObject
    RequiredState ( [ csBrushValid ] )
    item := TlmfBkColor . Create ( AColor )
    fImage . fList . InsertComponent ( item )

procedure TlmfCanvas . SetBkMode ( AMode : Word ):
    var
        item : TlmfObject
    RequiredState ( [ csBrushValid ] )
    item := TlmfBkMode . Create ( AMode )
    fImage . fList . InsertComponent ( item )

{ LMF list }

constructor TlmfList . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FLogUnitsPerInch := TWIPS_PER_INCH

procedure TlmfList . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        i : integer
    for i := 0 to ComponentCount - 1 do:
        Proc ( Components [ i ] )

function TlmfList . GetChildOwner : TComponent:
    Result := self

initialization
RegisterClasses ( [ TlmfList ] )

end.
