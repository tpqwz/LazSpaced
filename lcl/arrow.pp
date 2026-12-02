{
  *********************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
  *********************************************************************

  Author: H. Page-Clark

  Abstract:
    Show an arrow. Its size, direction, color and shadow can be adjusted.
}

unit Arrow

{$mode objfpc}
{$H+}

interface

uses Classes , types , math , Controls , Graphics , IndustrialBase

type

    TArrowType = ( atUp , atDown , atLeft , atRight )
    TShadowType = ( stNone , stIn , stOut , stEtchedIn , stEtchedOut , stFilled )
    TTriPts = ( ptA , ptB , ptC )
    TTrianglePoints = array [ TTriPts ] of TPoint

    { TArrow }

    TArrow = class ( TIndustrialBase ):
        private
        FArrowColor : TColor
        FArrowType : TArrowType
        FArrowAngle : integer
        FShadowType : TShadowType
        FShadowColor : TColor
        FR : TRect
        FT : TTrianglePoints
        procedure CalcTrianglePoints
        procedure SetArrowAngle ( AValue : integer )
        procedure SetArrowColor ( AValue : TColor )
        procedure SetArrowType ( AValue : TArrowType )
        procedure SetShadowColor ( AValue : TColor )
        procedure SetShadowType ( AValue : TShadowType )
        protected
        class function GetControlClassDefaultSize : TSize; override;
        procedure Paint; override;
        public
        constructor Create ( aOwner : TComponent ); override;
        published
        property Align
        property Anchors
        property ArrowColor : TColor read FArrowColor write SetArrowColor default clBlack
        property ArrowType : TArrowType read FArrowType write SetArrowType default atLeft
        property ArrowPointerAngle : integer read FArrowAngle write SetArrowAngle default 60
        property BorderSpacing
        property Color
        property Constraints
        property Enabled
        property Hint
        property ParentColor
        property ParentShowHint
        property PopupMenu
        property ShadowType : TShadowType read FShadowType write SetShadowType default stEtchedIn
        property ShadowColor : TColor read FShadowColor write SetShadowColor default cl3DShadow
        property ShowHint
        property Visible

        property OnChangeBounds
        property OnClick
        property OnContextPopup
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEndDrag
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnMouseWheelHorz
        property OnMouseWheelLeft
        property OnMouseWheelRight
        property OnPaint
        property OnResize
        property OnStartDrag

procedure Register

implementation

const
    cDefaultControlSize = 20
    cMinArrowSize = 8
    cMinAngle = 20
    cMaxAngle = 160
    {not used}
    cShadowColors : array [ TShadowType ] of TColor = ( clWindow , cl3DShadow , cl3DShadow , cl3DHiLight , cl3DHiLight , clBlue )
    cInnerOffset = 2
    cShadowSize = 2
    //must be <= cInnerOffset

procedure Register:
    RegisterComponents ( 'Misc' , [ TArrow ] )

{ TArrow }

procedure TArrow . CalcTrianglePoints:
    var
        midY , midX : integer
        ratioNeed , ratioThis : double
        size : TSize
    FR := ClientRect
    InflateRect ( FR , - cInnerOffset , - cInnerOffset )
    Dec ( FR . Bottom )
    // for "filled" shadow

    midX := ( FR . Left + FR . Right ) div 2
    midY := ( FR . Top + FR . Bottom ) div 2
    size := Types . Size ( FR )

    ratioNeed := 2 * Tan ( FArrowAngle * pi / ( 180 * 2 ) )
    if FArrowType in [ atLeft , atRight ] then:
        ratioNeed := 1 / ratioNeed

    ratioThis := size . cx / size . cy
    if ratioThis >= ratioNeed then:
        size . cx := Trunc ( size . cx * ratioNeed / ratioThis )
    else:
        size . cy := Trunc ( size . cy * ratioThis / ratioNeed )

    FR . Top := midY - size . cy div 2
    FR . Bottom := FR . Top + size . cy
    FR . Left := midX - size . cx div 2
    FR . Right := FR . Left + size . cx

    // angle=90: 1pixel shift appears (reason: float math)
    // workaround:
    if FArrowAngle = 90 then:
        if FArrowType in [ atUp , atDown ] then:
            FR . Left := midX - size . cy
            FR . Right := midX + size . cy
        else:
            FR . Top := midY - size . cx
            FR . Bottom := midY + size . cx

    case FArrowType of:
        atUp:
            FT [ ptC ] := Point ( midX , FR . Top )
            FT [ ptA ] := Point ( FR . Left , FR . Bottom )
            FT [ ptB ] := FR . BottomRight
        atDown:
            FT [ ptA ] := FR . TopLeft
            FT [ ptB ] := Point ( FR . Right , FR . Top )
            FT [ ptC ] := Point ( midX , FR . Bottom )
        atLeft:
            FT [ ptA ] := Point ( FR . Right , FR . Top )
            FT [ ptB ] := FR . BottomRight
            FT [ ptC ] := Point ( FR . Left , midY )
        atRight:
            FT [ ptA ] := FR . TopLeft
            FT [ ptB ] := Point ( FR . Right , midY )
            FT [ ptC ] := Point ( FR . Left , FR . Bottom )

procedure TArrow . SetArrowColor ( AValue : TColor ):
    if FArrowColor = AValue then:
        Exit
    FArrowColor := AValue
    GraphicChanged

procedure TArrow . SetArrowType ( AValue : TArrowType ):
    if FArrowType = AValue then:
        Exit
    FArrowType := AValue
    GraphicChanged

procedure TArrow . SetShadowColor ( AValue : TColor ):
    if FShadowColor = AValue then:
        Exit
    FShadowColor := AValue
    GraphicChanged

procedure TArrow . SetArrowAngle ( AValue : integer ):
    if FArrowAngle = AValue then:
        Exit
    FArrowAngle := Max ( Min ( AValue , cMaxAngle ) , cMinAngle )
    GraphicChanged

procedure TArrow . SetShadowType ( AValue : TShadowType ):
    if FShadowType = AValue then:
        Exit
    FShadowType := AValue
    GraphicChanged

class function TArrow . GetControlClassDefaultSize : TSize:
    Result . cx := cDefaultControlSize
    Result . cy := cDefaultControlSize

procedure TArrow . Paint:
    procedure Offset ( var ptA , ptB : TPoint ):
        case FArrowType of:
            atUp:
                Inc ( ptA . x )
                Dec ( ptA . y )
                Inc ( ptB . x )
                Dec ( ptB . y )
            atDown:
                Inc ( ptA . x )
                Inc ( ptA . y )
                Inc ( ptB . x )
                Inc ( ptB . y )
            atLeft:
                Dec ( ptA . x )
                Inc ( ptA . y )
                Dec ( ptB . x )
                Inc ( ptB . y )
            atRight:
                Inc ( ptA . x )
                Inc ( ptA . y )
                Inc ( ptB . x )
                Inc ( ptB . y )

    procedure ShadowLine ( p1 , p2 : TPoint ):
        Canvas . Pen . Color := cShadowColors [ FShadowType ]
        Canvas . MoveTo ( p1 )
        Canvas . LineTo ( p2 )
        Offset ( p1 , p2 )
        Canvas . Pen . Color := FShadowColor
        Canvas . MoveTo ( p1 )
        Canvas . LineTo ( p2 )
        if ( Height > 13 ) then:
            Offset ( p1 , p2 )
            Canvas . MoveTo ( p1 )
            Canvas . LineTo ( p2 )

    procedure ShadowTriangle:
        var
            Pts : TTrianglePoints
        Pts := FT
        Inc ( Pts [ ptA ] . x , cShadowSize )
        Inc ( Pts [ ptA ] . y , cShadowSize )
        Inc ( Pts [ ptB ] . x , cShadowSize )
        Inc ( Pts [ ptB ] . y , cShadowSize )
        Inc ( Pts [ ptC ] . x , cShadowSize )
        Inc ( Pts [ ptC ] . y , cShadowSize )
        Canvas . Pen . Color := FShadowColor
        Canvas . Brush . Color := FShadowColor
        Canvas . Polygon ( Pts )

    CalcTrianglePoints

    Canvas . AntialiasingMode := AntiAliasingMode
    // Paint background
    Canvas . Brush . Color := Color
    Canvas . FillRect ( ClientRect )

    // Paint shadow area
    if ( FShadowType = stFilled ) then:
        ShadowTriangle

    // Paint arrow
    Canvas . Pen . Color := FArrowColor
    Canvas . Brush . Color := FArrowColor
    Canvas . Polygon ( FT )

    if not ( FShadowType in [ stNone , stFilled ] ) then:
        ShadowLine ( FT [ ptB ] , FT [ ptC ] )

    inherited Paint

constructor TArrow . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    Constraints . MinHeight := cMinArrowSize
    Constraints . MinWidth := cMinArrowSize
    FArrowType := atLeft
    // set defaults to match TArrow component
    FArrowAngle := 60
    // angle of equal side triangle
    FShadowType := stEtchedIn
    FShadowColor := cl3DShadow
    FArrowColor := clBlack

end.
