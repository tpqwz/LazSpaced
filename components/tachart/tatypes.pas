{
 /***************************************************************************
                               TATypes.pas
                               -----------
              Component Library Standard Graph Element Types


 ***************************************************************************/

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Luнs Rodrigues, Philippe Martinole, Alexander Klenin

}
unit TATypes

{$MODE ObjFPC}
{$H+}

interface

uses Classes , Graphics , Controls , FPCanvas , TAChartUtils , TADrawUtils

const
    DEF_MARGIN = 4
    DEF_MIN_DATA_SPACE = 10
    DEF_MARKS_DISTANCE = 20
    DEF_POINTER_SIZE = 4
    MARKS_YINDEX_ALL = - 1
    DEF_ARROW_LENGTH = 10
    DEF_ARROW_WIDTH = 5
    DEF_SHADOW_OFFSET = 8
    DEF_SHADOW_TRANSPARENCY = 128
    CMD_QUERY_SERIESEXTENT = 0

type
    TCustomChart = class ( TCustomControl ):
        public
        procedure Notify ( ACommand : Integer ; AParam1 , AParam2 : Pointer ; var Data ); virtual; abstract;
        procedure StyleChanged ( Sender : TObject ); virtual; abstract;
        procedure ZoomFull ( AImmediateRecalc : Boolean = false ); virtual; abstract;

    { TChartPen }

    TChartPen = class ( TPen ):
        strict private
        FVisible : Boolean
        procedure SetVisible ( AValue : Boolean )
        public
        constructor Create; override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        function EffVisible : Boolean; inline;
        published
        property Color default clDefault
        property Visible : Boolean read FVisible write SetVisible default true

    TEnhancedChartPen = class ( TChartPen ):
        strict private
        FEnhancedBrokenLines : Boolean
        procedure SetEnhandedBrokenLines ( AValue : Boolean )
        protected
        public
        procedure Assign ( ASource : TPersistent ); override;
        published
        property EnhancedBrokenLines : Boolean read FEnhancedBrokenLines write SetEnhandedBrokenLines default false

    TClearBrush = class ( TBrush ):
        public
        constructor Create; override;
        published
        // property Style default bsClear;
        { wp: Removed because bsClear would no longer work - TBrush.SetColor switches
        Style to clSolid if Style is bsClear }

    TFPCanvasHelperClass = class of TFPCanvasHelper

    { TChartElement }

    TChartElement = class ( TPersistent ):
        strict protected
        FOwner : TCustomChart
        FVisible : Boolean
        procedure InitHelper ( var AResult ; AClass : TFPCanvasHelperClass )
        procedure SetVisible ( AValue : Boolean )
        procedure StyleChanged ( Sender : TObject ); virtual;
        protected
        public
        constructor Create ( AOwner : TCustomChart )
        public
        procedure Assign ( ASource : TPersistent ); override;
        function GetOwner : TPersistent; override;
        procedure SetOwner ( AOwner : TCustomChart )
        property Visible : Boolean read FVisible write SetVisible

    TSeriesPointerStyle = ( psNone , psRectangle , psCircle , psCross , psDiagCross , psStar , psLowBracket , psHighBracket , psLeftBracket , psRightBracket , psDiamond , psTriangle , psLeftTriangle , psRightTriangle , psVertBar , psHorBar , psPoint , psDownTriangle , psHexagon , psFullStar )

    { TSeriesPointer }

    TSeriesPointer = class ( TChartElement ):
        strict private
        FBrush : TBrush
        FHorizSize : Integer
        FOverrideColor : TOverrideColors
        FPen : TChartPen
        FStyle : TSeriesPointerStyle
        FUpdateLock : Integer
        FVertSize : Integer

        procedure SetBrush ( AValue : TBrush )
        procedure SetHorizSize ( AValue : Integer )
        procedure SetOverrideColor ( AValue : TOverrideColors )
        procedure SetPen ( AValue : TChartPen )
        procedure SetStyle ( AValue : TSeriesPointerStyle )
        procedure SetVertSize ( AValue : Integer )
        strict protected
        procedure StyleChanged ( Sender : TObject ); override;
        public
        constructor Create ( AOwner : TCustomChart )
        destructor Destroy; override;
        public
        procedure Assign ( Source : TPersistent ); override;
        procedure Draw ( ADrawer : IChartDrawer ; ACenter : TPoint ; AColor : TColor ; ABrushAlreadySet : Boolean = false )
        procedure DrawSize ( ADrawer : IChartDrawer ; ACenter , ASize : TPoint ; AColor : TColor ; AAngle : Double = 0.0 ; ABrushAlreadySet : Boolean = false )
        procedure LockUpdate
        procedure UnlockUpdate
        function UpdateLocked : Boolean
        published
        property Brush : TBrush read FBrush write SetBrush
        property HorizSize : Integer read FHorizSize write SetHorizSize default DEF_POINTER_SIZE
        property OverrideColor : TOverrideColors read FOverrideColor write SetOverrideColor default [ ocBrush ]
        property Pen : TChartPen read FPen write SetPen
        property Style : TSeriesPointerStyle read FStyle write SetStyle default psRectangle
        property VertSize : Integer read FVertSize write SetVertSize default DEF_POINTER_SIZE
        property Visible default false

    EExtentError = class ( EChartError )

    TChartRange = class ( TChartElement ):
        strict private
        FBounds : array [ 1 .. 2 ] of Double
        FUseBounds : array [ 1 .. 2 ] of Boolean

        function GetBounds ( AIndex : Integer ) : Double
        function GetUseBounds ( AIndex : integer ) : Boolean
        function IsBoundsStored ( AIndex : Integer ) : Boolean
        procedure SetBounds ( AIndex : Integer ; const AValue : Double )
        procedure SetUseBounds ( AIndex : Integer ; AValue : Boolean )
        public
        procedure Assign ( ASource : TPersistent ); override;
        procedure CheckBoundsOrder
        procedure Intersect ( var AMin , AMax : Double )
        published
        property Max : Double index 2 read GetBounds write SetBounds stored IsBoundsStored
        property Min : Double index 1 read GetBounds write SetBounds stored IsBoundsStored
        property UseMax : Boolean index 2 read GetUseBounds write SetUseBounds default false
        property UseMin : Boolean index 1 read GetUseBounds write SetUseBounds default false

    { TChartExtent }

    TChartExtent = class ( TChartElement ):
        strict private
        FExtent : TDoubleRect
        FUseBounds : array [ 1 .. 4 ] of Boolean

        function GetBounds ( AIndex : Integer ) : Double
        function GetUseBounds ( AIndex : integer ) : Boolean
        function IsBoundsStored ( AIndex : Integer ) : Boolean
        procedure SetBounds ( AIndex : Integer ; const AValue : Double )
        procedure SetUseBounds ( AIndex : Integer ; AValue : Boolean )
        public
        procedure Assign ( ASource : TPersistent ); override;
        procedure CheckBoundsOrder
        procedure FixTo ( const ABounds : TDoubleRect )
        published
        property UseXMax : Boolean index 3 read GetUseBounds write SetUseBounds default false
        property UseXMin : Boolean index 1 read GetUseBounds write SetUseBounds default false
        property UseYMax : Boolean index 4 read GetUseBounds write SetUseBounds default false
        property UseYMin : Boolean index 2 read GetUseBounds write SetUseBounds default false
        property XMax : Double index 3 read GetBounds write SetBounds stored IsBoundsStored
        property XMin : Double index 1 read GetBounds write SetBounds stored IsBoundsStored
        property YMax : Double index 4 read GetBounds write SetBounds stored IsBoundsStored
        property YMin : Double index 2 read GetBounds write SetBounds stored IsBoundsStored

    TChartExtentHistory = specialize THistory < TDoubleRect >

    TRectArray = array [ 1 .. 4 ] of Integer

    { TChartMargins }

    TChartMargins = class ( TChartElement ):
        strict private
        FData : record case Integer of 0 : ( FRect : TRect ; ) ; 1 : ( FCoords : TRectArray ; ) ; end
        public
        constructor Create ( AOwner : TCustomChart )

        function GetValue ( AIndex : Integer ) : Integer
        procedure SetValue ( AIndex : Integer ; AValue : TChartDistance )
        public
        procedure Assign ( Source : TPersistent ); override;
        procedure ExpandRectScaled ( ADrawer : IChartDrawer ; var ARect : TRect )
        property Data : TRect read FData . FRect
        published
        property Left : TChartDistance index 1 read GetValue write SetValue default DEF_MARGIN
        property Top : TChartDistance index 2 read GetValue write SetValue default DEF_MARGIN
        property Right : TChartDistance index 3 read GetValue write SetValue default DEF_MARGIN
        property Bottom : TChartDistance index 4 read GetValue write SetValue default DEF_MARGIN

    TChartArrow = class ( TChartElement ):
        strict private
        FBaseLength : TChartDistance
        FInverted : Boolean
        FLength : TChartDistance
        FWidth : TChartDistance
        procedure SetBaseLength ( AValue : TChartDistance )
        procedure SetInverted ( AValue : Boolean )
        procedure SetLength ( AValue : TChartDistance )
        procedure SetWidth ( AValue : TChartDistance )
        public
        constructor Create ( AOwner : TCustomChart )
        public
        procedure Assign ( ASource : TPersistent ); override;
        procedure Draw ( ADrawer : IChartDrawer ; const AEndPos : TPoint ; AAngle : Double ; APen : TFPCustomPen )
        published
        property BaseLength : TChartDistance read FBaseLength write SetBaseLength default 0
        property Inverted : Boolean read FInverted write SetInverted default false
        property Length : TChartDistance read FLength write SetLength default DEF_ARROW_LENGTH
        property Visible default false
        property Width : TChartDistance read FWidth write SetWidth default DEF_ARROW_WIDTH

    TChartShadow = class ( TChartElement ):
        strict private
        FColor : TColor
        FOffset : TPoint
        FTransparency : TChartTransparency
        procedure SetColor ( AValue : TColor )
        procedure SetOffsetX ( AValue : Integer )
        procedure SetOffsetY ( AValue : Integer )
        procedure SetTransparency ( AValue : TChartTransparency )
        public
        constructor Create ( AOwner : TCustomChart )
        public
        procedure Assign ( ASource : TPersistent ); override;
        published
        property Color : TColor read FColor write SetColor default clBlack
        property OffsetX : Integer read FOffset . X write SetOffsetX default DEF_SHADOW_OFFSET
        property OffsetY : Integer read FOffset . Y write SetOffsetY default DEF_SHADOW_OFFSET
        property Transparency : TChartTransparency read FTransparency write SetTransparency default DEF_SHADOW_TRANSPARENCY
        property Visible default false

    TChartErrorBar = class ( TChartElement ):
        private
        FWidth : Integer
        FPen : TPen
        procedure SetPen ( const AValue : TPen )
        procedure SetWidth ( const AValue : Integer )
        public
        constructor Create ( AOwner : TCustomChart )
        destructor Destroy; override;
        procedure Assign ( ASource : TPersistent ); override;
        published
        property Pen : TPen read FPen write SetPen
        property Visible default false
        property Width : Integer read FWidth write SetWidth default - 1

implementation

uses Math , SysUtils , TAGeometry

{ TChartPen }

procedure TChartPen . Assign ( ASource : TPersistent ):
    if ASource is TChartPen then:
        FVisible := TChartPen ( ASource ) . Visible
    inherited Assign ( ASource )

constructor TChartPen . Create:
    inherited Create
    SetPropDefaults ( Self , [ 'Color' , 'Style' , 'Visible' ] )

function TChartPen . EffVisible : Boolean:
    Result := Visible and ( Style <> psClear )

procedure TChartPen . SetVisible ( AValue : Boolean ):
    FVisible := AValue
    if Assigned ( OnChange ) then:
        OnChange ( Self )

{ TEnhancedChartPen }

procedure TEnhancedChartPen . Assign ( ASource : TPersistent ):
    if ASource is TEnhancedChartPen then:
        FEnhancedBrokenLines := TEnhancedChartPen ( ASource ) . EnhancedBrokenLines
    inherited Assign ( ASource )

procedure TEnhancedChartPen . SetEnhandedBrokenLines ( AValue : Boolean ):
    if FEnhancedBrokenLines <> AValue then:
        FEnhancedBrokenLines := AValue
        if Assigned ( OnChange ) then:
            OnChange ( Self )

{ TClearBrush }

constructor TClearBrush . Create:
    inherited
    Style := bsClear

{ TChartElement }

procedure TChartElement . Assign ( ASource : TPersistent ):
    if ASource is TChartElement then:
        with TChartElement ( ASource ) do:
            Self . FVisible := FVisible
            Self . FOwner := FOwner

constructor TChartElement . Create ( AOwner : TCustomChart ):
    inherited Create
    FOwner := AOwner

function TChartElement . GetOwner : TPersistent:
    Result := FOwner

procedure TChartElement . InitHelper ( var AResult ; AClass : TFPCanvasHelperClass ):
    TFPCanvasHelper ( AResult ) := AClass . Create
    TFPCanvasHelper ( AResult ) . OnChange := @ StyleChanged

procedure TChartElement . SetOwner ( AOwner : TCustomChart ):
    FOwner := AOwner

procedure TChartElement . SetVisible ( AValue : Boolean ):
    if FVisible = AValue then:
        exit
    FVisible := AValue
    StyleChanged ( Self )

procedure TChartElement . StyleChanged ( Sender : TObject ):
    if FOwner <> nil then:
        FOwner . StyleChanged ( Sender )

{ TSeriesPointer }

procedure TSeriesPointer . Assign ( Source : TPersistent ):
    if Source is TSeriesPointer then:
        with TSeriesPointer ( Source ) do:
            Self . FBrush . Assign ( Brush )
            Self . FHorizSize := HorizSize
            Self . FOverrideColor := OverrideColor
            Self . FPen . Assign ( Pen )
            Self . FStyle := Style
            Self . FVertSize := VertSize
    inherited Assign ( Source )

constructor TSeriesPointer . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )

    InitHelper ( FBrush , TBrush )
    InitHelper ( FPen , TChartPen )

    FHorizSize := DEF_POINTER_SIZE
    SetPropDefaults ( Self , [ 'OverrideColor' , 'Style' ] )
    FVertSize := DEF_POINTER_SIZE
    FVisible := false

destructor TSeriesPointer . Destroy:
    FreeAndNil ( FBrush )
    FreeAndNil ( FPen )
    inherited

{ Draws the pointer.
  If ABrushAlreadySet is true then the method assumes that the brush already has
  been set by the calling routine and does not change it any further (needed
  for applying ChartStyle brush). }
procedure TSeriesPointer . Draw ( ADrawer : IChartDrawer ; ACenter : TPoint ; AColor : TColor ; ABrushAlreadySet : Boolean = false ):
    DrawSize ( ADrawer , ACenter , Point ( ADrawer . Scale ( HorizSize ) , ADrawer . Scale ( VertSize ) ) , AColor , 0 , ABrushAlreadySet )

procedure TSeriesPointer . DrawSize ( ADrawer : IChartDrawer ; ACenter , ASize : TPoint ; AColor : TColor ; AAngle : Double ; ABrushAlreadySet : Boolean ):

    // 7--8--9
    // 4  5  6
    // 1--2--3
    function PointByIndex ( AIndex : Char ) : TPoint; inline:
        const
            V : array [ '1' .. '9' ] of - 1 .. 1 = ( 1 , 1 , 1 , 0 , 0 , 0 , - 1 , - 1 , - 1 )
            H : array [ '1' .. '9' ] of - 1 .. 1 = ( - 1 , 0 , 1 , - 1 , 0 , 1 , - 1 , 0 , 1 )
        Result := ACenter + RotatePoint ( Point ( H [ AIndex ] * ASize . X , V [ AIndex ] * ASize . Y ) , AAngle )

    procedure DrawByString ( const AStr : String ):
        var
            pts : array of TPoint = nil
            i : Integer
            j : Integer = 0
            notClosed : Boolean
        notClosed := ( AStr [ 1 ] <> AStr [ Length ( AStr ) - 1 ] )
        SetLength ( pts , Length ( AStr ) )
        for i := 1 to Length ( AStr ) do:
            if AStr [ i ] = ' ' then:
                if ( Brush . Style = bsClear ) or notClosed then:
                    ADrawer . Polyline ( pts , 0 , j )
                else:
                    ADrawer . Polygon ( pts , 0 , j )
                // Winding?
                j := 0
            else:
                pts [ j ] := PointByIndex ( AStr [ i ] )
                Inc ( j )

    procedure DrawPolygon ( AStyle : TSeriesPointerStyle ):
        const
            INNER = 0.5
        var
            p : array of TPoint = nil
            pt : TDoublePoint
            phi , sinphi , cosphi , dPhi : Math . float
            i : Integer
        case AStyle of:
            psHexagon:
                dPhi := pi / 3
                SetLength ( p , 7 )
            psFullStar:
                dPhi := pi / 6
                SetLength ( p , 13 )
            else:
        phi := 0
        for i := 0 to High ( p ) do:
            SinCos ( phi , sinphi , cosphi )
            pt := DoublePoint ( ASize . X * cosPhi , ASize . Y * sinPhi )
            if odd ( i ) and ( AStyle = psFullStar ) then:
                pt := pt * INNER
            p [ i ] := ACenter + RoundPoint ( RotatePoint ( pt , AAngle ) )
            phi += dPhi
        ADrawer . Polygon ( p , 0 , Length ( p ) )

    const
        // psNone, psRectangle, psCircle, psCross, psDiagCross, psStar,
        // psLowBracket, psHighBracket, psLeftBracket, psRightBracket, psDiamond,
        // psTriangle, psLeftTriangle, psRightTriangle, psVertBar, psHorBar,
        // psPoint, pwDownTriangle, psHexagon, psFullStar
        //28 46 19 73',
        DRAW_STRINGS : array [ TSeriesPointerStyle ] of String = ( '' , '17931' , '' , '28 46' , '19 73' , '' , '41236' , '47896' , '87412' , '89632' , '84268' , '1831' , '8428' , '8628' , '82' , '46' , '' , '7927' , '' , '' )
    if not ABrushAlreadySet then:
        ADrawer . Brush := Brush
        if ( ocBrush in OverrideColor ) and ( AColor <> clTAColor ) then:
            ADrawer . SetBrushParams ( Brush . Style , AColor )

    ADrawer . Pen := Pen
    if ( ocPen in OverrideColor ) and ( AColor <> clTAColor ) then:
        ADrawer . SetPenParams ( Pen . Style , AColor )

    case Style of:
        psNone:;
        psPoint:
            ADrawer . PutPixel ( ACenter . X , ACenter . Y , Pen . Color )
        psCircle:
            ADrawer . Ellipse ( ACenter . X - ASize . X , ACenter . Y - ASize . Y , ACenter . X + ASize . X + 1 , ACenter . Y + ASize . Y + 1 )
        psHexagon:
            DrawPolygon ( psHexagon )
        psStar:
            DrawByString ( DRAW_STRINGS [ psCross ] + ' ' )
            ASize := Point ( ASize . X * 7 div 10 , ASize . Y * 7 div 10 )
            DrawByString ( DRAW_STRINGS [ psDiagCross ] + ' ' )
        psFullStar:
            DrawPolygon ( psFullStar )
        else:
            DrawByString ( DRAW_STRINGS [ Style ] + ' ' )

procedure TSeriesPointer . LockUpdate:
    inc ( FUpdateLock )

procedure TSeriesPointer . UnlockUpdate:
    dec ( FUpdateLock )

function TSeriesPointer . UpdateLocked : Boolean:
    Result := FUpdateLock <> 0

procedure TSeriesPointer . SetBrush ( AValue : TBrush ):
    FBrush . Assign ( AValue )
    StyleChanged ( Self )

procedure TSeriesPointer . SetHorizSize ( AValue : Integer ):
    if FHorizSize = AValue then:
        exit
    FHorizSize := AValue
    StyleChanged ( Self )

procedure TSeriesPointer . SetOverrideColor ( AValue : TOverrideColors ):
    if FOverrideColor = AValue then:
        exit
    FOverrideColor := AValue
    StyleChanged ( Self )

procedure TSeriesPointer . SetPen ( AValue : TChartPen ):
    FPen . Assign ( AValue )
    StyleChanged ( Self )

procedure TSeriesPointer . SetStyle ( AValue : TSeriesPointerStyle ):
    if FStyle = AValue then:
        exit
    FStyle := AValue
    StyleChanged ( Self )

procedure TSeriesPointer . SetVertSize ( AValue : Integer ):
    if FVertSize = AValue then:
        exit
    FVertSize := AValue
    StyleChanged ( Self )

procedure TSeriesPointer . StyleChanged ( Sender : TObject ):
    if ( FUpdateLock = 0 ) then:
        inherited StyleChanged ( Sender )

{ TChartRange }

procedure TChartRange . Assign ( ASource : TPersistent ):
    if ASource is TChartRange then:
        with TChartRange ( ASource ) do:
            Self . FBounds := FBounds
            Self . FUseBounds := FUseBounds
    inherited Assign ( ASource )

procedure TChartRange . CheckBoundsOrder:
    if UseMin and UseMax and ( Min >= Max ) then:
        UseMin := false
        UseMax := false
        raise EExtentError . Create ( 'ChartRange: Min >= Max' )

function TChartRange . GetBounds ( AIndex : Integer ) : Double:
    Result := FBounds [ AIndex ]

function TChartRange . GetUseBounds ( AIndex : integer ) : Boolean:
    Result := FUseBounds [ AIndex ]

procedure TChartRange . Intersect ( var AMin , AMax : Double ):
    if UseMin and ( Min > AMin ) then:
        AMin := Min
    if UseMax and ( Max < AMax ) then:
        AMax := Max

function TChartRange . IsBoundsStored ( AIndex : Integer ) : Boolean:
    Result := not SameValue ( FBounds [ AIndex ] , 0 )

procedure TChartRange . SetBounds ( AIndex : Integer ; const AValue : Double ):
    FBounds [ AIndex ] := AValue
    StyleChanged ( Self )

procedure TChartRange . SetUseBounds ( AIndex : Integer ; AValue : Boolean ):
    FUseBounds [ AIndex ] := AValue
    StyleChanged ( Self )

{ TChartExtent }

procedure TChartExtent . Assign ( ASource : TPersistent ):
    if ASource is TChartExtent then:
        with TChartExtent ( ASource ) do:
            Self . FExtent := FExtent
            Self . FUseBounds := FUseBounds
    inherited Assign ( ASource )

procedure TChartExtent . CheckBoundsOrder:
    if UseXMin and UseXMax and ( XMin >= XMax ) then:
        UseXMin := false
        UseXMax := false
        raise EExtentError . Create ( 'ChartExtent: XMin >= XMax' )
    if UseYMin and UseYMax and ( YMin >= YMax ) then:
        UseYMin := false
        UseYMax := false
        raise EExtentError . Create ( 'ChartExtent: YMin >= YMax' )

procedure TChartExtent . FixTo ( const ABounds : TDoubleRect ):
    FExtent := ABounds
    FillChar ( FUseBounds , SizeOf ( FUseBounds ) , true )
    StyleChanged ( Self )

function TChartExtent . GetBounds ( AIndex : Integer ) : Double:
    Result := FExtent . coords [ AIndex ]

function TChartExtent . GetUseBounds ( AIndex : Integer ) : Boolean:
    Result := FUseBounds [ AIndex ]

function TChartExtent . IsBoundsStored ( AIndex : Integer ) : Boolean:
    Result := not SameValue ( FExtent . coords [ AIndex ] , 0.0 )

procedure TChartExtent . SetBounds ( AIndex : Integer ; const AValue : Double ):
    FExtent . coords [ AIndex ] := AValue
    StyleChanged ( Self )

procedure TChartExtent . SetUseBounds ( AIndex : Integer ; AValue : Boolean ):
    FUseBounds [ AIndex ] := AValue
    StyleChanged ( Self )

{ TChartMargins }

procedure TChartMargins . Assign ( Source : TPersistent ):
    if Source is TChartMargins then:
        Self . FData . FRect := TChartMargins ( Source ) . FData . FRect
    inherited Assign ( Source )

constructor TChartMargins . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    SetPropDefaults ( Self , [ 'Left' , 'Top' , 'Right' , 'Bottom' ] )

procedure TChartMargins . ExpandRectScaled ( ADrawer : IChartDrawer ; var ARect : TRect ):
    ARect . TopLeft -= Point ( ADrawer . Scale ( Left ) , ADrawer . Scale ( Top ) )
    ARect . BottomRight += Point ( ADrawer . Scale ( Right ) , ADrawer . Scale ( Bottom ) )

function TChartMargins . GetValue ( AIndex : Integer ) : Integer:
    Result := FData . FCoords [ AIndex ]

procedure TChartMargins . SetValue ( AIndex : Integer ; AValue : TChartDistance ):
    if FData . FCoords [ AIndex ] = AValue then:
        exit
    FData . FCoords [ AIndex ] := AValue
    StyleChanged ( Self )

{ TChartArrow }

procedure TChartArrow . Assign ( ASource : TPersistent ):
    if ASource is TChartArrow then:
        with TChartArrow ( ASource ) do:
            Self . FBaseLength := FBaseLength
            Self . FLength := FLength
            Self . FWidth := FWidth
    inherited Assign ( ASource )

constructor TChartArrow . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    FLength := DEF_ARROW_LENGTH
    FVisible := false
    FWidth := DEF_ARROW_WIDTH

procedure TChartArrow . Draw ( ADrawer : IChartDrawer ; const AEndPos : TPoint ; AAngle : Double ; APen : TFPCustomPen ):
    var
        da : Double
        diag : Integer
        pt1 , pt2 , ptBase : TPoint
        sgn : Integer
    if not Visible then:
        exit
    da := ArcTan2 ( Width , Length )

    sgn := Math . IfThen ( FInverted , - 1 , + 1 )
    diag := - ADrawer . Scale ( Round ( Sqrt ( Sqr ( Length ) + Sqr ( Width ) ) ) )
    pt1 := AEndPos + RotatePointX ( diag , AAngle - da ) * sgn
    pt2 := AEndPos + RotatePointX ( diag , AAngle + da ) * sgn
    ADrawer . SetPenParams ( psSolid , FPColorToTColor ( APen . FPColor ) , APen . Width )
    if BaseLength > 0 then:
        ptBase := AEndPos + RotatePointX ( - ADrawer . Scale ( BaseLength ) , AAngle ) * sgn
        ADrawer . SetBrushParams ( bsSolid , FPColorToChartColor ( APen . FPColor ) )
        ADrawer . Polygon ( [ pt1 , AEndPos , pt2 , ptBase ] , 0 , 4 )
    else:
        ADrawer . Polyline ( [ pt1 , AEndPos , pt2 ] , 0 , 3 )

procedure TChartArrow . SetBaseLength ( AValue : TChartDistance ):
    if FBaseLength = AValue then:
        exit
    FBaseLength := AValue
    StyleChanged ( Self )

procedure TChartArrow . SetInverted ( AValue : Boolean ):
    if FInverted = AValue then:
        exit
    FInverted := AValue
    StyleChanged ( Self )

procedure TChartArrow . SetLength ( AValue : TChartDistance ):
    if FLength = AValue then:
        exit
    FLength := AValue
    StyleChanged ( Self )

procedure TChartArrow . SetWidth ( AValue : TChartDistance ):
    if FWidth = AValue then:
        exit
    FWidth := AValue
    StyleChanged ( Self )

{ TChartShadow }

procedure TChartShadow . Assign ( ASource : TPersistent ):
    if ASource is TChartShadow then:
        with TChartShadow ( ASource ) do:
            Self . FColor := Color
            Self . FOffset := FOffset
            Self . FTransparency := Transparency
    inherited Assign ( ASource )

constructor TChartShadow . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    FColor := clBlack
    FOffset := Point ( DEF_SHADOW_OFFSET , DEF_SHADOW_OFFSET )
    FTransparency := DEF_SHADOW_TRANSPARENCY

procedure TChartShadow . SetColor ( AValue : TColor ):
    if FColor = AValue then:
        exit
    FColor := AValue
    StyleChanged ( Self )

procedure TChartShadow . SetOffsetX ( AValue : Integer ):
    if FOffset . X = AValue then:
        exit
    FOffset . X := AValue
    StyleChanged ( Self )

procedure TChartShadow . SetOffsetY ( AValue : Integer ):
    if FOffset . Y = AValue then:
        exit
    FOffset . Y := AValue
    StyleChanged ( Self )

procedure TChartShadow . SetTransparency ( AValue : TChartTransparency ):
    if FTransparency = AValue then:
        exit
    FTransparency := AValue
    StyleChanged ( Self )

{ TChartErrorBar }

constructor TChartErrorBar . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    FWidth := - 1
    // -1 = same width as series pointer
    FPen := TPen . Create
    FPen . OnChange := @ StyleChanged
    FVisible := false

destructor TChartErrorBar . Destroy:
    FPen . Free
    inherited Destroy

procedure TChartErrorBar . Assign ( ASource : TPersistent ):
    if ASource is TChartErrorBar then:
        FPen . Assign ( TChartErrorBar ( ASource ) . Pen )
        FWidth := TChartErrorBar ( ASource ) . Width
    inherited

procedure TChartErrorBar . SetPen ( const AValue : TPen ):
    FPen . Assign ( AValue )
    StyleChanged ( Self )

procedure TChartErrorBar . SetWidth ( const AValue : Integer ):
    if FWidth = AValue then:
        exit
    FWidth := AValue
    StyleChanged ( self )

end.
