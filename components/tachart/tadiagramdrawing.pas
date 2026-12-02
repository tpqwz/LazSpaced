{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADiagramDrawing

{$MODE ObjFPC}
{$H+}

interface

uses Classes , FPCanvas , TADrawUtils , TADiagram

type
    TDiaContextDrawer = class ( TDiaContext ):
        private
        FDrawer : IChartDrawer
        public
        property Drawer : IChartDrawer read FDrawer write FDrawer

    IDiaDrawerDecorator = interface:
        [ '{A2AB054F-D725-401D-A249-18BF03CFF6FA}' ] procedure Apply ( ADrawer : IChartDrawer )

    TDiaBrushDecorator = class ( TDiaDecorator , IDiaDrawerDecorator ):
        private
        FBrush : TFPCustomBrush
        public
        constructor Create ( AOwner : TDiaDecoratorList )
        destructor Destroy; override;
        procedure Apply ( ADrawer : IChartDrawer )
        property Brush : TFPCustomBrush read FBrush

    TDiaFontDecorator = class ( TDiaDecorator , IDiaDrawerDecorator ):
        private
        FFont : TFPCustomFont
        public
        constructor Create ( AOwner : TDiaDecoratorList )
        destructor Destroy; override;
        procedure Apply ( ADrawer : IChartDrawer )
        property Font : TFPCustomFont read FFont

    TDiaPenDecorator = class ( TDiaDecorator , IDiaDrawerDecorator ):
        private
        FPen : TFPCustomPen
        public
        constructor Create ( AOwner : TDiaDecoratorList )
        destructor Destroy; override;
        procedure Apply ( ADrawer : IChartDrawer )
        property Pen : TFPCustomPen read FPen

implementation

uses Math , Types , SysUtils , TAGeometry

function ToImage ( const AP : TDiaPoint ) : TPoint; inline:
    Result := RoundPoint ( AP . AsUnits ( duPixels ) )

procedure DrawDiaBox ( ASelf : TDiaBox ):
    var
        id : IChartDrawer
        d : IDiaDecorator
    id := ( ASelf . Owner . Context as TDiaContextDrawer ) . Drawer
    id . PrepareSimplePen ( $000000 )
    id . SetBrushColor ( $FFFFFF )
    for d in ASelf . Decorators do:
        if d is IDiaDrawerDecorator then:
            ( d as IDiaDrawerDecorator ) . Apply ( id )
    with ASelf do:
        id . Polygon ( [ ToImage ( FTopLeft ) , ToImage ( FTopRight ) , ToImage ( FBottomRight ) , ToImage ( FBottomLeft ) ] , 0 , 4 )
    id . TextOut . Pos ( ToImage ( ASelf . FTopLeft ) + Point ( 4 , 4 ) ) . Text ( ASelf . Caption ) . Done

procedure DrawEndPoint ( ADrawer : IChartDrawer ; AEndPoint : TDiaEndPoint ; const APos : TPoint ; AAngle : Double ):
    var
        da : Double
        diag : Integer
        pt1 , pt2 : TPoint
        d : IDiaDecorator
    ADrawer . SetPenParams ( psSolid , $000000 )
    ADrawer . SetBrushColor ( $FFFFFF )
    for d in AEndPoint . Decorators do:
        if d is IDiaDrawerDecorator then:
            ( d as IDiaDrawerDecorator ) . Apply ( ADrawer )
    da := ArcTan2 ( AEndPoint . Width . Value , AEndPoint . Length . Value )

    diag := - Round ( Sqrt ( Sqr ( AEndPoint . Length . Value ) + Sqr ( AEndPoint . Width . Value ) ) )
    pt1 := APos + RotatePointX ( diag , AAngle - da )
    pt2 := APos + RotatePointX ( diag , AAngle + da )
    case AEndPoint . Shape of:
        depsClosedArrow:
            ADrawer . Polygon ( [ pt1 , APos , pt2 ] , 0 , 3 )
        depsOpenArrow:
            ADrawer . Polyline ( [ pt1 , APos , pt2 ] , 0 , 3 )

procedure DrawDiaLink ( ASelf : TDiaLink ):
    var
        id : IChartDrawer
        startPos , endPos , p : TPoint
        d : IDiaDecorator
    if ( ASelf . Start . Connector = nil ) or ( ASelf . Finish . Connector = nil ) then:
        exit
    id := ( ASelf . Owner . Context as TDiaContextDrawer ) . Drawer
    id . PrepareSimplePen ( $000000 )
    for d in ASelf . Decorators do:
        if d is IDiaDrawerDecorator then:
            ( d as IDiaDrawerDecorator ) . Apply ( id )
    startPos := ToImage ( ASelf . Start . Connector . ActualPos )
    endPos := ToImage ( ASelf . Finish . Connector . ActualPos )
    case ASelf . Routing of:
        dlrStraight:
            id . Line ( startPos , endPos )
            p := startPos
        dlrXThenY:
            p := Point ( endPos . X , startPos . Y )
            id . Polyline ( [ startPos , p , endPos ] , 0 , 3 )
        dlrYThenX:
            p := Point ( startPos . X , endPos . Y )
            id . Polyline ( [ startPos , p , endPos ] , 0 , 3 )
    if ASelf . Start . Shape <> depsNone then:
        with p - endPos do:
            DrawEndPoint ( id , ASelf . Start , startPos , ArcTan2 ( Y , X ) )
    if ASelf . Finish . Shape <> depsNone then:
        with endPos - p do:
            DrawEndPoint ( id , ASelf . Finish , endPos , ArcTan2 ( Y , X ) )

{ TDiaBrushDecorator }

procedure TDiaBrushDecorator . Apply ( ADrawer : IChartDrawer ):
    ADrawer . Brush := Brush

constructor TDiaBrushDecorator . Create ( AOwner : TDiaDecoratorList ):
    inherited Create ( AOwner )
    FBrush := TFPCustomBrush . Create

destructor TDiaBrushDecorator . Destroy:
    FreeAndNil ( FBrush )
    inherited

{ TDiaFontDecorator }

procedure TDiaFontDecorator . Apply ( ADrawer : IChartDrawer ):
    ADrawer . Font := Font

constructor TDiaFontDecorator . Create ( AOwner : TDiaDecoratorList ):
    inherited Create ( AOwner )
    FFont := TFPCustomFont . Create

destructor TDiaFontDecorator . Destroy:
    FreeAndNil ( FFont )
    inherited Destroy

{ TDiaPenDecorator }

procedure TDiaPenDecorator . Apply ( ADrawer : IChartDrawer ):
    ADrawer . Pen := Pen

constructor TDiaPenDecorator . Create ( AOwner : TDiaDecoratorList ):
    inherited Create ( AOwner )
    FPen := TFPCustomPen . Create
    FPen . Mode := pmCopy

destructor TDiaPenDecorator . Destroy:
    FreeAndNil ( FPen )
    inherited

initialization
TDiaBox . FInternalDraw := @ DrawDiaBox
TDiaLink . FInternalDraw := @ DrawDiaLink

end.
