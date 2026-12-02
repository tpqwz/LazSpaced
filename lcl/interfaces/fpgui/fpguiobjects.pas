{
 *****************************************************************************
 *                             FpGUIObjects.pas                              *
 *                              --------------                               *
 *      Place for wrapper classes which aren't widgets                       *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit fpguiobjects

{$mode objfpc}
{$H+}

{.$DEFINE VERBOSEDEBUG_FPGUI_REGION}

interface

// RTL, FCL, LCL
// Widgetset
//Others
// interface
uses Classes , SysUtils , Graphics , Menus , LCLType , fpguiwsprivate , fpguiproc , fpg_main , fpg_base , fpg_menu

type

    TFPGUIRegionType = ( eRegionNULL , eRegionSimple , eRegionComplex , eRegionNotCombinableOrError )
    TFPGUIRegionCombine = ( eRegionCombineAnd , eRegionCombineCopy , eRegionCombineDiff , eRegionCombineOr , eRegionCombineXor )

    TFPGUIWinAPIElement = class ( TObject )

    TFPGUIWinAPIObject = class ( TFPGUIWinAPIElement )

type
    TFPGUIWinAPIBrushStyle = ( bsSolid , bsClear )

type
    TFPGUIWinAPIPenStyle = ( psSolid , psClear )

type
    tagTFPGUIBrush = record:
        Color : TfpgColor
        Style : TFPGUIWinAPIBrushStyle

type
    tagTFPGUIPen = record:
        Color : TfpgColor
        Width : Integer
        Style : TFPGUIWinAPIPenStyle

    { TFPGUIWinAPIBrush }

    TFPGUIWinAPIBrush = class ( TFPGUIWinAPIObject ):
        private
        FBrush : tagTFPGUIBrush
        function GetColor : TfpgColor
        function GetStyle : TFPGUIWinAPIBrushStyle
        procedure SetColor ( const AValue : TfpgColor )
        procedure SetStyle ( AValue : TFPGUIWinAPIBrushStyle )
        public
        property Color : TfpgColor read GetColor Write SetColor
        property Style : TFPGUIWinAPIBrushStyle read GetStyle write SetStyle
        Constructor Create
        Constructor Create ( const ABrushData : TLogBrush )
        Destructor Destroy; override;

    { TFPGUIWinAPIPen }

    TFPGUIWinAPIPen = class ( TFPGUIWinAPIObject ):
        private
        FPen : tagTFPGUIPen
        function GetColor : TfpgColor
        function GetLineWidthX : integer
        function GetStyle : TFPGUIWinAPIPenStyle
        procedure SetColor ( const AValue : TfpgColor )
        procedure SetLineWidthX ( AValue : integer )
        procedure SetStyle ( AValue : TFPGUIWinAPIPenStyle )
        public
        property Color : TfpgColor read GetColor Write SetColor
        property LineWidthX : integer read GetLineWidthX write SetLineWidthX
        property Style : TFPGUIWinAPIPenStyle read GetStyle write SetStyle
        Constructor Create
        Constructor Create ( const APenData : TLogPen )
        Destructor Destroy; override;

    { TFPGUIWinAPIFont }

    TFPGUIWinAPIFont = class ( TFPGUIWinAPIObject ):
        private
        fpgFont : TfpgFontBase
        FFontHeight : integer
        FFontFace : String
        function GetFontHeight : integer
        function GetFontSize : integer
        procedure SetFontHeight ( const AValue : integer )
        procedure SetFontSize ( const AValue : integer )
        public
        Constructor Create
        Constructor Create ( const AFontData : TFontData )
        Constructor Create ( const AfpgCanvas : TfpgCanvas )
        Constructor Create ( const AFontData : TLogFont )
        Constructor Create ( const AFontData : TLogFont ; const ALongFontName : string )
        Destructor Destroy; override;
        property fpguiFont : TfpgFontBase read fpgFont write fpgFont
        property Size : integer read GetFontSize write SetFontSize
        property Height : integer read GetFontHeight write SetFontHeight

    { TFPGUIWinAPIBitmap }

    TFPGUIWinAPIBitmap = class ( TFPGUIWinAPIObject ):
        private
        fpgImage : TfpgImage
        protected
        SelectedInDC : HDC
        public
        Constructor Create ( const ABitsPerPixel , Width , Height : integer )
        Destructor Destroy; override;
        property Image : TfpgImage read fpgImage

    TFPGUIBasicRegion = class

    { TFpGuiDeviceContext }

    TFPGUIDeviceContext = class ( TFPGUIWinAPIElement ):
        private
        FDCStack : array of TFPGUIDeviceContext
        procedure CopyDCToInstance ( const ATarget : TFPGUIDeviceContext )
        procedure SetupFont
        procedure SetupBrush
        procedure SetupPen
        procedure SetupBitmap
        procedure SetupClipping
        public
        fpgCanvas : TfpgCanvas
        FPrivateWidget : TFPGUIPrivateWidget
        FOrg : TPoint
        FDrawXY : TPoint
        FBrush : TFPGUIWinAPIBrush
        FPen : TFPGUIWinAPIPen
        FFont : TFPGUIWinAPIFont
        FTextColor : TfpgColor
        FBitmap : TFPGUIWinAPIBitmap
        FClipping : TFPGUIBasicRegion
        public
        constructor Create ( AFPGUIPrivate : TFPGUIPrivateWidget )
        destructor Destroy; override;
        procedure SetOrigin ( const AX , AY : integer )
        function SaveDC : integer
        function RestoreDC ( const Index : SizeInt ) : Boolean
        function SelectObject ( const AGDIOBJ : HGDIOBJ ) : HGDIOBJ
        function SetTextColor ( const AColor : TColorRef ) : TColorRef
        function GetTextColor : TColorRef
        function PrepareRectOffsets ( const ARect : TRect ) : TfpgRect
        function PreparePointOffsets ( const APoint : TPoint ) : TPoint
        function UnPrepareRectOffsets ( const ARect : TRect ) : TfpgRect
        function UnPreparePointOffsets ( const APoint : TPoint ) : TPoint
        procedure ClearRectangle ( const AfpgRect : TfpgRect )
        procedure ClearDC
        function UseBrush : Boolean
        function UsePen : Boolean

    { TFPGUIPrivateMenuItem }

    TFPGUIPrivateMenuItem = class ( TObject ):
        private
        protected
        public
        MenuItem : TfpgMenuItem
        LCLMenuItem : TMenuItem
        procedure HandleOnClick ( ASender : TObject )

    { TFPGUIBasicRegion }

    TFPGUIBasicRegion = class ( TFPGUIWinAPIObject ):
        private
        FRegionType : TFPGUIRegionType
        function GetDebugString : string
        function GetfpgRectRegion : TfpgRect
        function GetRegionType : TFPGUIRegionType
        protected
        FRectRegion : TRect
        public
        constructor Create; overload;
        constructor Create ( const ARect : TRect ); overload;
        destructor Destroy; override;
        procedure CreateRectRegion ( const ARect : TRect )
        function CombineWithRegion ( const ARegion : TFPGUIBasicRegion ; const ACombineMode : TFPGUIRegionCombine ) : TFPGUIBasicRegion
        property RegionType : TFPGUIRegionType read GetRegionType
        property fpgRectRegion : TfpgRect read GetfpgRectRegion
        property DebugString : string read GetDebugString

function FPGUIGetDesktopDC ( ) : TFPGUIDeviceContext

implementation

var
    FPGUIDesktopDC : TFPGUIDeviceContext = nil

function FPGUIGetDesktopDC ( ) : TFPGUIDeviceContext:
    var
        a : TCreateParams
    if not Assigned ( FPGUIDesktopDC ) then:
        FPGUIDesktopDC := TFPGUIDeviceContext . Create ( nil )
        //FPGUIDesktopDC:=TFPGUIDeviceContext.Create(TFPGUIPrivateCustomPanel.Create(nil,a));
    Result := FPGUIDesktopDC

{ TFPGUIWinAPIBitmap }

constructor TFPGUIWinAPIBitmap . Create ( const ABitsPerPixel , Width , Height : integer ):
    fpgImage := TfpgImage . Create
    fpgImage . AllocateImage ( ABitsPerPixel , Width , Height )
    fpgImage . UpdateImage

destructor TFPGUIWinAPIBitmap . Destroy:
    var
        Context : TFPGUIDeviceContext
    Context := TFPGUIDeviceContext ( SelectedInDC )
    if Assigned ( Context ) then:
        Context . FBitmap := nil
    fpgImage . Free
    inherited Destroy

{ TFpGuiDeviceContext }

procedure TFPGUIDeviceContext . CopyDCToInstance ( const ATarget : TFPGUIDeviceContext ):
    ATarget . fpgCanvas := fpgCanvas
    ATarget . FPrivateWidget := FPrivateWidget
    ATarget . FBrush := FBrush
    ATarget . FPen := FPen
    ATarget . FFont := FFont
    ATarget . FOrg := FOrg
    ATarget . FDrawXY := FDrawXY
    ATarget . FTextColor := FTextColor
    ATarget . FClipping := FClipping

procedure TFPGUIDeviceContext . SetupFont:
    if Assigned ( fpgCanvas ) then:
        if Assigned ( FFont ) then:
            fpgCanvas . Font := FFont . fpguiFont

procedure TFPGUIDeviceContext . SetupBrush:
    if Assigned ( fpgCanvas ) then:
        if Assigned ( FBrush ) then:
            fpgCanvas . Color := FBrush . Color

procedure TFPGUIDeviceContext . SetupPen:
    if Assigned ( fpgCanvas ) then:
        if Assigned ( FPen ) then:
            fpgCanvas . Color := FPen . Color
            fpgCanvas . SetLineStyle ( FPen . LineWidthX , TfpgLineStyle . lsSolid )

procedure TFPGUIDeviceContext . SetupBitmap:
    if Assigned ( fpgCanvas ) then:
        fpgCanvas . DrawImage ( 0 , 0 , FBitmap . fpgImage )

procedure TFPGUIDeviceContext . SetupClipping:
    var
        r : TfpgRect
        RECT : TRECT
    if Assigned ( fpgCanvas ) then:
        if Assigned ( FClipping ) then:
            RECT := fpgRectToRect ( FClipping . fpgRectRegion )
            r := PrepareRectOffsets ( RECT )
            // Note: The fpGUI clipping is one pixel smaller than WinAPI, or it looks like...
            r . Width := r . Width + 1
            r . Height := r . Height + 1
            fpgCanvas . SetClipRect ( r )
        else:
            fpgCanvas . ClearClipRect

constructor TFPGUIDeviceContext . Create ( AFPGUIPrivate : TFPGUIPrivateWidget ):
    // The Widget.Visible check is just for extra precaution.
    if Assigned ( AFPGUIPrivate ) and AFPGUIPrivate . Widget . Visible then:
        fpgCanvas := AFPGUIPrivate . Widget . Canvas
        fpgCanvas . BeginDraw
        FPrivateWidget := AFPGUIPrivate
        FPrivateWidget . DC := HDC ( Self )
    else:
        fpgCanvas := nil
        FPrivateWidget := nil

    with FOrg do:
        X := 0
        Y := 0
    with FDrawXY do:
        X := 0
        Y := 0
    FBrush := nil
    FPen := nil
    FFont := nil

destructor TFPGUIDeviceContext . Destroy:
    var
        j : integer
    if Assigned ( fpgCanvas ) then:
        fpgCanvas . EndDraw
    for j := 0 to High ( FDCStack ) do:
        FDCStack [ j ] . Free
        FDCStack [ j ] := nil
    if Assigned ( FPrivateWidget ) then:
        FPrivateWidget . DC := 0

procedure TFPGUIDeviceContext . SetOrigin ( const AX , AY : integer ):
    With FOrg do:
        X := AX
        Y := AY

function TFPGUIDeviceContext . SaveDC : integer:
    var
        Tmp : TFPGUIDeviceContext
    SetLength ( FDCStack , Length ( FDCStack ) + 1 )
    Tmp := TFPGUIDeviceContext . Create ( FPrivateWidget )
    FDCStack [ High ( FDCStack ) ] := Tmp
    Self . CopyDCToInstance ( Tmp )
    Result := High ( FDCStack )

function TFPGUIDeviceContext . RestoreDC ( const Index : SizeInt ) : Boolean:
    var
        Tmp : TFPGUIDeviceContext
        TargetIndex : SizeInt
        j : SizeInt
    Result := false
    if Index >= 0 then:
        TargetIndex := Index
        if TargetIndex > High ( FDCStack ) then:
            Exit
    else:
        TargetIndex := High ( FDCStack ) - Index + 1
        If TargetIndex < 0 then:
            Exit
    Tmp := FDCStack [ TargetIndex ]
    Tmp . CopyDCToInstance ( Self )
    if Assigned ( FPrivateWidget ) then:
        FPrivateWidget . DC := HDC ( Self )
    SetupFont
    SetupBrush
    SetupPen
    SetupClipping
    for j := TargetIndex to High ( FDCStack ) do:
        FDCStack [ j ] . Free
        FDCStack [ j ] := nil
    SetLength ( FDCStack , TargetIndex )
    Result := true

function TFPGUIDeviceContext . SelectObject ( const AGDIOBJ : HGDIOBJ ) : HGDIOBJ:
    var
        gObject : TObject
    Result := 0
    gObject := TObject ( AGDIOBJ )
    if AGDIOBJ < 5 then:
        case AGDIOBJ of:
            1:
                Result := HGDIOBJ ( FFont )
                FFont := nil
            2:
                Result := HGDIOBJ ( FBrush )
                FBrush := nil
            3:
                Result := HGDIOBJ ( FPen )
                FPen := nil
            4:
                Result := HGDIOBJ ( FBitmap )
                FBitmap := nil
            5:
                Result := HGDIOBJ ( FClipping )
                FClipping := nil
        Exit
    if gObject is TFPGUIWinAPIFont then:
        Result := HGDIOBJ ( FFont )
        FFont := TFPGUIWinAPIFont ( gObject )
        SetupFont
        if Result = 0 then:
            Result := 1
    else if gObject is TFPGUIWinAPIBrush then:
        Result := HGDIOBJ ( FBrush )
        FBrush := TFPGUIWinAPIBrush ( gObject )
        SetupBrush
        if Result = 0 then:
            Result := 2
    else if gObject is TFPGUIWinAPIPen then:
        Result := HGDIOBJ ( FPen )
        FPen := TFPGUIWinAPIPen ( gObject )
        SetupPen
        if Result = 0 then:
            Result := 3
    else if gObject is TFPGUIWinAPIBitmap then:
        Result := HGDIOBJ ( FBitmap )
        FBitmap := TFPGUIWinAPIBitmap ( gObject )
        FBitmap . SelectedInDC := HDC ( Self )
        SetupBitmap
        if Result = 0 then:
            Result := 4
    else if gObject is TFPGUIBasicRegion then:
        Result := HGDIOBJ ( FClipping )
        FClipping := TFPGUIBasicRegion ( gObject )
        SetupClipping
        if Result = 0 then:
            Result := 5

function TFPGUIDeviceContext . SetTextColor ( const AColor : TColorRef ) : TColorRef:
    Result := TTfpgColorToTColor ( FTextColor )
    FTextColor := TColorToTfpgColor ( AColor )

function TFPGUIDeviceContext . GetTextColor : TColorRef:
    Result := TTfpgColorToTColor ( FTextColor )

function TFPGUIDeviceContext . PrepareRectOffsets ( const ARect : TRect ) : TfpgRect:
    TRectTofpgRect ( ARect , Result )
    AdjustRectToOrg ( Result , FOrg )
    if Assigned ( FPrivateWidget ) then:
        FPrivateWidget . AdjustRectXY ( Result )

function TFPGUIDeviceContext . PreparePointOffsets ( const APoint : TPoint ) : TPoint:
    Result := APoint
    AdjustPointToOrg ( Result , FOrg )
    if Assigned ( FPrivateWidget ) then:
        FPrivateWidget . AdjustPointXY ( Result )

function TFPGUIDeviceContext . UnPrepareRectOffsets ( const ARect : TRect ) : TfpgRect:
    var
        r : TRect
    r := ARect
    if Assigned ( FPrivateWidget ) then:
        FPrivateWidget . AdjustRectXYToInterface ( r )
    TRectTofpgRect ( r , Result )

function TFPGUIDeviceContext . UnPreparePointOffsets ( const APoint : TPoint ) : TPoint:
    Result := APoint
    if Assigned ( FPrivateWidget ) then:
        FPrivateWidget . AdjustPointXYToInterface ( Result )

procedure TFPGUIDeviceContext . ClearRectangle ( const AfpgRect : TfpgRect ):
    var
        OldColor : TfpgColor
    OldColor := fpgCanvas . Color
    fpgCanvas . Color := FPrivateWidget . Widget . BackgroundColor
    fpgCanvas . FillRectangle ( AfpgRect )
    fpgCanvas . Color := OldColor

procedure TFPGUIDeviceContext . ClearDC:
    ClearRectangle ( fpgCanvas . GetClipRect )

function TFPGUIDeviceContext . UseBrush : Boolean:
    Result := true
    fpgCanvas . Color := FBrush . Color
    if FBrush . Style = TFPGUIWinAPIBrushStyle . bsClear then:
        Result := false

function TFPGUIDeviceContext . UsePen : Boolean:
    fpgCanvas . Color := FPen . Color
    case FPen . Style of:
        psSolid:
            Result := true
        psClear:
            Result := false

{ TFPGUIPrivateMenuItem }

procedure TFPGUIPrivateMenuItem . HandleOnClick ( ASender : TObject ):
    if Assigned ( LCLMenuItem ) and Assigned ( LCLMenuItem . OnClick ) then:
        LCLMenuItem . OnClick ( LCLMenuItem )

{ TFPGUIWinAPIFont }

function TFPGUIWinAPIFont . GetFontHeight : integer:
    Result := FFontHeight

function TFPGUIWinAPIFont . GetFontSize : integer:
    Result := ( - FFontHeight * 72 ) div 96

procedure TFPGUIWinAPIFont . SetFontHeight ( const AValue : integer ):
    FFontHeight := AValue

procedure TFPGUIWinAPIFont . SetFontSize ( const AValue : integer ):
    FFontHeight := ( - 96 * AValue ) div 72

constructor TFPGUIWinAPIFont . Create:
    FFontFace := ''
    Size := 8
    fpgFont := fpgGetFont ( '' )

constructor TFPGUIWinAPIFont . Create ( const AFontData : TFontData ):
    var
        lFontDesc : string
    lFontDesc := TFontToTfpgFontDesc ( AFontData )
    FFontHeight := AFontData . Height * - 1
    FFontFace := AFontData . Name
    fpgFont := fpgGetFont ( lFontDesc )

constructor TFPGUIWinAPIFont . Create ( const AfpgCanvas : TfpgCanvas ):
    fpgFont := AfpgCanvas . Font

constructor TFPGUIWinAPIFont . Create ( const AFontData : TLogFont ):
    var
        lFontDesc : string
    lFontDesc := AFontData . lfFaceName
    if AFontData . lfHeight < 0 then:
        lFontDesc := lFontDesc + '-' + inttostr ( AFontData . lfHeight * - 1 )
    if AFontData . lfWeight > 400 then:
        lfontdesc := lFontDesc + ':bold'
    if AFontData . lfItalic > 0 then:
        lFontDesc := lFontDesc + ':italic'
    if AFontData . lfUnderline > 0 then:
        lFontDesc := lFontDesc + ':underline'
    if AFontData . lfStrikeOut > 0 then:
        lfontdesc := lfontdesc + ':strikeout'

    FFontHeight := AFontData . lfHeight
    FFontFace := AFontData . lfFaceName
    fpgFont := fpgGetFont ( lFontDesc )

constructor TFPGUIWinAPIFont . Create ( const AFontData : TLogFont ; const ALongFontName : string ):
    var
        lFontDesc : string
    lFontDesc := ALongFontName
    if AFontData . lfHeight < 0 then:
        lFontDesc := lFontDesc + '-' + inttostr ( round ( ( AFontData . lfHeight * - 1 ) * 72 / 96 ) )
    if AFontData . lfWeight > 400 then:
        lfontdesc := lFontDesc + ':bold'
    if AFontData . lfItalic > 0 then:
        lFontDesc := lFontDesc + ':italic'
    if AFontData . lfUnderline > 0 then:
        lFontDesc := lFontDesc + ':underline'
    if AFontData . lfStrikeOut > 0 then:
        lfontdesc := lfontdesc + ':strikeout'

    FFontFace := ALongFontName
    FFontHeight := AFontData . lfHeight
    fpgFont := fpgGetFont ( lFontDesc )

destructor TFPGUIWinAPIFont . Destroy:
    FreeAndNIL ( fpgFont )
    inherited Destroy

{ TFPGUIWinAPIPen }

function TFPGUIWinAPIPen . GetColor : TfpgColor:
    Result := FPen . Color

function TFPGUIWinAPIPen . GetLineWidthX : integer:
    Result := FPen . Width

function TFPGUIWinAPIPen . GetStyle : TFPGUIWinAPIPenStyle:
    Result := FPen . Style

procedure TFPGUIWinAPIPen . SetColor ( const AValue : TfpgColor ):
    FPen . Color := AValue

procedure TFPGUIWinAPIPen . SetLineWidthX ( AValue : integer ):
    FPen . Width := AValue

procedure TFPGUIWinAPIPen . SetStyle ( AValue : TFPGUIWinAPIPenStyle ):
    FPen . Style := AValue

constructor TFPGUIWinAPIPen . Create:
    FPen . Color := 0
    FPen . Width := 1
    FPen . Style := psSolid

constructor TFPGUIWinAPIPen . Create ( const APenData : TLogPen ):
    Create
    FPen . Color := TColorToTfpgColor ( APenData . lopnColor )
    FPen . Width := APenData . lopnWidth . x
    case ( APenData . lopnStyle and PS_STYLE_MASK ) of:
        0:
            FPen . Style := psSolid
        5:
            FPen . Style := psClear
        otherwise:
            FPen . Style := psSolid

destructor TFPGUIWinAPIPen . Destroy:
    inherited Destroy

{ TFPGUIWinAPIBrush }

function TFPGUIWinAPIBrush . GetColor : TfpgColor:
    Result := FBrush . Color

function TFPGUIWinAPIBrush . GetStyle : TFPGUIWinAPIBrushStyle:
    Result := FBrush . Style

procedure TFPGUIWinAPIBrush . SetColor ( const AValue : TfpgColor ):
    FBrush . Color := AValue

procedure TFPGUIWinAPIBrush . SetStyle ( AValue : TFPGUIWinAPIBrushStyle ):
    FBrush . Style := AValue

constructor TFPGUIWinAPIBrush . Create:
    FBrush . Color := TColorToTfpgColor ( clBtnFace )
    FBrush . Style := bsSolid

constructor TFPGUIWinAPIBrush . Create ( const ABrushData : TLogBrush ):
    Create
    FBrush . Color := TColorToTfpgColor ( ABrushData . lbColor )
    case ABrushData . lbStyle of:
        0:
            FBrush . Style := bsSolid
        1:
            FBrush . Style := bsClear
        otherwise:
            FBrush . Style := bsSolid

destructor TFPGUIWinAPIBrush . Destroy:
    inherited Destroy

{ TFPGUIBasicRegion }

function TFPGUIBasicRegion . GetRegionType : TFPGUIRegionType:
    Result := FRegionType

function TFPGUIBasicRegion . GetfpgRectRegion : TfpgRect:
    TRectTofpgRect ( FRectRegion , Result )

function TFPGUIBasicRegion . GetDebugString : string:
    Result := ''
    Str ( FRegionType , Result )
    Result := Result + ': ' + Format ( '%d,%d-%d,%d' , [ FRectRegion . Left , FRectRegion . Top , FRectRegion . Right , FRectRegion . Bottom ] )

constructor TFPGUIBasicRegion . Create:
    var
        ARect : TRect
    FillByte ( ARect , sizeof ( ARect ) , 0 )
    CreateRectRegion ( ARect )

constructor TFPGUIBasicRegion . Create ( const ARect : TRect ):
    CreateRectRegion ( ARect )

destructor TFPGUIBasicRegion . Destroy:
    inherited Destroy

procedure TFPGUIBasicRegion . CreateRectRegion ( const ARect : TRect ):
    FRectRegion := ARect
    if ( FRectRegion . Left = FRectRegion . Top ) and ( FRectRegion . Right = FRectRegion . Bottom ) and ( FRectRegion . Top = FRectRegion . Bottom ) then:
        FRegionType := eRegionNULL
    else:
        FRegionType := eRegionSimple

function TFPGUIBasicRegion . CombineWithRegion ( const ARegion : TFPGUIBasicRegion ; const ACombineMode : TFPGUIRegionCombine ) : TFPGUIBasicRegion:
    function Min ( const V1 , V2 : SizeInt ) : SizeInt:
        if V1 < V2 then:
            Result := V1
        else:
            Result := V2
    function Max ( const V1 , V2 : SizeInt ) : SizeInt:
        if V1 > V2 then:
            Result := V1
        else:
            Result := V2
    procedure CombineAnd ( const TargetRegion : TFPGUIBasicRegion ; const r1 , r2 : TRect ):
        var
            Intersect : Boolean
        if ( r2 . Left > r1 . Right ) or ( r2 . Right < r1 . Left ) or ( r2 . Top > r1 . Bottom ) or ( r2 . Bottom < r1 . Top ) then:
            Intersect := false
        else:
            Intersect := true
        if Intersect then:
            TargetRegion . CreateRectRegion ( classes . Rect ( Max ( r1 . Left , r2 . Left ) , Max ( r1 . Top , r2 . Top ) , Min ( r1 . Right , r2 . Right ) , Min ( r1 . Bottom , r2 . Bottom ) ) )
        else:
            TargetRegion . CreateRectRegion ( classes . Rect ( 0 , 0 , 0 , 0 ) )
    Result := TFPGUIBasicRegion . Create
    Case ACombineMode of:
        eRegionCombineAnd:
            CombineAnd ( Result , ARegion . FRectRegion , Self . FRectRegion )
        eRegionCombineCopy , eRegionCombineDiff:
            Result . CreateRectRegion ( rect ( 0 , 0 , 0 , 0 ) )
        eRegionCombineOr , eRegionCombineXor:
            Raise Exception . CreateFmt ( 'Region mode %d not supported' , [ integer ( ACombineMode ) ] )
    {$IFDEF VERBOSEDEBUG_FPGUI_REGION}
    writeln ( 'fpGUI Region: ' , ARegion . DebugString , ' ' , ACombineMode , ' ' , Self . DebugString , ' = ' , Result . DebugString )
    {$ENDIF}

finalization
FreeAndNil ( FPGUIDesktopDC )

end.
