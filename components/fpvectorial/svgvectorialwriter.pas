{
Writes an SVG Document

License: The same modified LGPL as the Free Pascal RTL
         See the file COPYING.modifiedLGPL for more details

AUTHORS: Felipe Monteiro de Carvalho
}
unit svgvectorialwriter

{$mode objfpc}
{$H+}

{.$define FPVECTORIAL_SVGWRITER_TEXT_OFFSET}

interface

uses Classes , SysUtils , Math , fpvectorial , fpvutils , fpimage , fpcanvas

type
    { TvSVGVectorialWriter }

    TvSVGVectorialWriter = class ( TvCustomVectorialWriter ):
        private
        FPointSeparator : TFormatSettings
        FLayerIndex : Integer
        FPathIndex : Integer
        FGradientIndex : Integer

        // helper routines
        procedure ConvertFPVCoordinatesToSVGCoordinates ( APage : TvVectorialPage ; const ASrcX , ASrcY : Double ; var ADestX , ADestY : double )
        procedure ConvertFPVSizeToSVGSize ( const ASrcX , ASrcY : Double ; var ADestX , ADestY : double )
        function FloatToSVGStr ( x : Double ) : String
        function GetBrushAsXMLStyle ( ABrush : TvBrush ) : String
        function GetGradientBrushAsXML ( ABrush : TvBrush ) : String
        function GetPenAsXMLStyle ( APen : TvPen ) : String
        procedure PrepareGradients ( AStrings : TStrings ; {%H-} ADoc : TvVectorialDocument ; APage : TvVectorialPage )

        procedure WriteDocumentSize ( AStrings : TStrings ; AData : TvVectorialDocument )
        procedure WriteDocumentName ( AStrings : TStrings ; {%H-} AData : TvVectorialDocument )
        procedure WriteViewBox ( AStrings : TStrings ; AData : TvVectorialDocument )

        // Writing of svg entities
        procedure WriteCircle ( AStrings : TStrings ; {%H-} ADoc : TvVectorialDocument ; APage : TvVectorialPage ; ACircle : TvCircle )
        procedure WriteEllipse ( AStrings : TStrings ; {%H-} ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AEllipse : TvEllipse )
        procedure WriteEntities ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage )
        procedure WriteLayer ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; ALayer : Tvlayer )
        procedure WriteParagraph ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AParagraph : TvParagraph )
        procedure WritePath ( AStrings : TStrings ; {%H-} ADoc : TvVectorialDocument ; APage : TvVectorialPage ; APath : TPath )
        procedure WritePolygon ( AStrings : TStrings ; {%H-} ADoc : TvVectorialDocument ; APage : TvVectorialPage ; APolygon : TvPolygon )
        procedure WriteRectangle ( AStrings : TStrings ; {%H-} ADoc : TvVectorialDocument ; APage : TvVectorialPage ; ARectangle : TvRectangle )
        procedure WriteText ( AStrings : TStrings ; {%H-} ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AText : TvText )

        protected
        procedure WriteEntity ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AEntity : TvEntity ); virtual;
        public
        { General reading methods }
        procedure WriteToStrings ( AStrings : TStrings ; AData : TvVectorialDocument ); override;

implementation

const
    // SVG requires hardcoding a DPI value

    // The Opera Browser and Inkscape use 90 DPI, so we follow that

    // 1 Inch = 25.4 milimiters
    // 90 inches per pixel = (1 / 90) * 25.4 = 0.2822
    // FLOAT_MILLIMETERS_PER_PIXEL = 0.3528; // DPI 72 = 1 / 72 inches per pixel

    //  FLOAT_MILLIMETERS_PER_PIXEL = 0.2822; // DPI 90 = 1 / 90 inches per pixel
    FLOAT_PIXELS_PER_MILLIMETER = 3.5433
    // DPI 90 = 1 / 90 inches per pixel

    { TvSVGVectorialWriter }

procedure TvSVGVectorialWriter . ConvertFPVCoordinatesToSVGCoordinates ( APage : TvVectorialPage ; const ASrcX , ASrcY : Double ; var ADestX , ADestY : double ):
    ADestX := ASrcX * FLOAT_PIXELS_PER_MILLIMETER
    if APage . UseTopLeftCoordinates then:
        ADestY := ASrcY * FLOAT_PIXELS_PER_MILLIMETER
    else:
        ADestY := ( APage . Height - ASrcY ) * FLOAT_PIXELS_PER_MILLIMETER

procedure TvSVGVectorialWriter . ConvertFPVSizeToSVGSize ( const ASrcX , ASrcY : Double ; var ADestX , ADestY : double ):
    ADestX := ASrcX * FLOAT_PIXELS_PER_MILLIMETER
    ADestY := ASrcY * FLOAT_PIXELS_PER_MILLIMETER

function TvSVGVectorialWriter . FloatToSVGStr ( x : Double ) : String:
    Result := FloatToStr ( x , FPointSeparator )

function TvSVGVectorialWriter . GetBrushAsXMLStyle ( ABrush : TvBrush ) : String:
    if ABrush . Kind = bkSimpleBrush then:
        if ABrush . Style = bsClear then:
            Result := 'fill:none;'
        else:
            Result := Format ( 'fill:#%s;' , [ FPColorToRGBHexString ( ABrush . Color ) ] )
            if ABrush . Color . Alpha <> alphaOpaque then:
                Result := Format ( '%s fill-opacity:%f' , [ Result , ABrush . Color . Alpha / alphaOpaque ] , FPointSeparator )
    else:
        inc ( FGradientIndex )
        Result := Format ( 'fill:url(#gradient%d);' , [ FGradientIndex ] )

function TvSVGVectorialWriter . GetGradientBrushAsXML ( ABrush : TvBrush ) : String:
    var
        gradientCol : TvGradientColor
        colorStr , opacityStr , gradientColors , gradientParams : String
        x1Str , y1Str , x2Str , y2Str : String
        cxstr , cystr , rstr , fxstr , fystr : String
        gradientTag : String
    if ABrush . Kind = bkRadialGradient then:
        gradientTag := 'radialGradient'
        if ABrush . Gradient_cx_Unit = vcuPercentage then:
            cxstr := Format ( '%f%%' , [ ABrush . Gradient_cx * 100 ] , FPointSeparator )
        else:
            cxstr := FloatToSVGStr ( ABrush . Gradient_cx )
        if ABrush . Gradient_cy_Unit = vcuPercentage then:
            cystr := Format ( '%f%%' , [ ABrush . Gradient_cy * 100 ] , FPointSeparator )
        else:
            cystr := FloatToSVGStr ( ABrush . Gradient_cy )
        if ABrush . Gradient_r_Unit = vcuPercentage then:
            rstr := Format ( '%f%%' , [ ABrush . Gradient_r * 100 ] , FPointSeparator )
        else:
            rstr := FloatToSVGStr ( ABrush . Gradient_r )
        if ABrush . Gradient_fx_Unit = vcuPercentage then:
            fxstr := Format ( '%f%%' , [ ABrush . Gradient_fx * 100 ] , FPointSeparator )
        else:
            fxstr := FloatToSVGStr ( ABrush . Gradient_fx )
        if ABrush . Gradient_fy_Unit = vcuPercentage then:
            fystr := Format ( '%f%%' , [ ABrush . Gradient_fy * 100 ] , FPointSeparator )
        else:
            fystr := FloatToSVGStr ( ABrush . Gradient_fy )
        gradientParams := Format ( 'cx="%s" cy="%s" r="%s" fx="%s" fy="%s"' , [ cxstr , cystr , rstr , fxstr , fystr ] )
    else:
        gradientTag := 'linearGradient'
        if gfRelStartX in ABrush . Gradient_flags then:
            x1Str := Format ( '%f%%' , [ ABrush . Gradient_start . X * 100 ] , FPointSeparator )
        else:
            x1Str := FloatToSVGStr ( ABrush . Gradient_start . X )
        if gfRelEndX in ABrush . Gradient_flags then:
            x2Str := Format ( '%f%%' , [ ABrush . Gradient_end . X * 100 ] , FPointSeparator )
        else:
            x2Str := FloatToSVGStr ( ABrush . Gradient_end . X )
        if gfRelStartY in ABrush . Gradient_flags then:
            y1Str := Format ( '%f%%' , [ ABrush . Gradient_start . Y * 100 ] , FPointSeparator )
        else:
            y1Str := FloatToSVGStr ( ABrush . Gradient_start . Y )
        if gfRelEndY in ABrush . Gradient_flags then:
            y2Str := Format ( '%f%%' , [ ABrush . Gradient_end . Y * 100 ] , FPointSeparator )
        else:
            y2Str := FloatToSVGStr ( ABrush . Gradient_end . Y )
        gradientParams := Format ( 'x1="%s" y1="%s" x2="%s" y2="%s"' , [ x1Str , y1Str , x2Str , y2Str ] )

    gradientColors := ''
    for gradientCol in ABrush . Gradient_colors do:
        colorStr := '#' + FPColorToRGBHexString ( gradientCol . Color )
        if gradientCol . Color . Alpha <> alphaOpaque then:
            opacityStr := Format ( 'stop-opacity="%f" ' , [ gradientCol . Color . Alpha / alphaOpaque ] , FPointSeparator )
        else:
            opacityStr := ''
        gradientColors := gradientColors + Format ( '<stop offset="%f%%" stop-color="%s" %s/>' , [ gradientCol . Position * 100 , colorStr , opacityStr ] , FPointSeparator )

    Result := Format ( ' <%s id="gradient%d" %s>%s</%s>' , [ gradientTag , FGradientIndex , gradientParams , gradientColors , gradientTag ] )

function TvSVGVectorialWriter . GetPenAsXMLStyle ( APen : TvPen ) : String:
    var
        colorStr : String
        opacity : Double
        penWidth : Integer
    if APen . Style = psClear then:
        colorStr := 'none'
        opacity := 1.0
    else:
        colorStr := '#' + FPColorToRGBHexString ( APen . Color )
        opacity := APen . Color . Alpha / alphaOpaque

    if APen . Width >= 1 then:
        penWidth := APen . Width
    else:
        penWidth := 1

    Result := Format ( 'stroke:%s; stroke-width:%dpx; stroke-linecap:butt; stroke-linejoin:miter; stroke-opacity:%f;' , [ colorStr , penwidth , opacity ] , FPointSeparator )

    case APen . Style of:
        psDash:
            Result := Result + 'stroke-dasharray: 9, 5;'
        psDot:
            Result := Result + 'stroke-dasharray: 3, 5;'
        psDashDot:
            Result := Result + 'stroke-dasharray: 9, 5, 3, 5;'
        psDashDotDot:
            Result := Result + 'stroke-dasharray: 9, 5, 3, 5, 3, 5;'

{ Iterates through all entities of the page and creates a <defs> node containing
  all gradient definitions. Gradients are identified by a continuous number
  reset before processing. }
procedure TvSVGVectorialWriter . PrepareGradients ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ):

    procedure ProcessGradient ( ABrush : TvBrush ):
        if FGradientIndex = 0 then:
            AStrings . Add ( ' <defs>' )
        inc ( FGradientIndex )
        AStrings . Add ( GetGradientBrushAsXML ( ABrush ) )

    procedure ProcessEntity ( AEntity : TvEntity ):
        var
            entity : TvEntity
            brush : TvBrush
        if AEntity is TvEntityWithPenAndBrush then:
            brush := TvEntityWithPenAndBrush ( AEntity ) . Brush
            if IsGradientBrush ( brush ) then:
                ProcessGradient ( TvEntityWithPenAndBrush ( AEntity ) . Brush )
        if AEntity is TvLayer then:
            entity := TvLayer ( AEntity ) . GetFirstEntity
            while entity <> nil do:
                ProcessEntity ( entity )
                entity := TvLayer ( AEntity ) . GetNextEntity

    var
        entity : TvEntity
        i : Integer
    FGradientIndex := 0
    for i := 0 to APage . GetEntitiesCount ( ) - 1 do:
        entity := APage . GetEntity ( i )
        ProcessEntity ( entity )
    if FGradientIndex > 0 then:
        AStrings . Add ( ' </defs>' )
    FGradientIndex := 0

procedure TvSVGVectorialWriter . WriteDocumentSize ( AStrings : TStrings ; AData : TvVectorialDocument ):
    AStrings . Add ( ' width="' + FloatToSVGStr ( AData . Width ) + 'mm"' )
    AStrings . Add ( ' height="' + FloatToSVGStr ( AData . Height ) + 'mm"' )

procedure TvSVGVectorialWriter . WriteDocumentName ( AStrings : TStrings ; AData : TvVectorialDocument ):
    AStrings . Add ( ' sodipodi:docname="New document 1">' )

procedure TvSVGVectorialWriter . WriteViewbox ( AStrings : TStrings ; AData : TvVectorialDocument ):
    var
        x : Double = 0.0
        y : Double = 0.0
        w : Double = 0.0
        h : Double = 0.0
    x := 0
    y := 0
    ConvertFPVSizeToSVGSize ( AData . Width , AData . Height , w , h )
    AStrings . Add ( Format ( ' viewBox="%f %f %f %f"' , [ x , y , w , h ] , FPointSeparator ) )

procedure TvSVGVectorialWriter . WriteCircle ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; ACircle : TvCircle ):
    var
        cx : Double = 0.0
        cy : Double = 0.0
        cr : Double = 0.0
        dtmp : double = 0.0
        circleStr : string
    ConvertFPVCoordinatesToSVGCoordinates ( APage , ACircle . X , ACircle . Y , cx , cy )
    ConvertFPVSizeToSVGSize ( ACircle . Radius , 0 , cr , dtmp )
    circleStr := Format ( ' <circle cx="%g" cy="%g" r="%g" style="%s %s" />' , [ cx , cy , cr , GetPenAsXMLStyle ( ACircle . Pen ) , GetBrushAsXMLStyle ( ACircle . Brush ) ] , FPointSeparator )
    AStrings . Add ( circleStr )

// to do: "Angle" missing
procedure TvSVGVectorialWriter . WriteEllipse ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AEllipse : TvEllipse ):
    var
        cx : Double = 0.0
        cy : Double = 0.0
        rx : Double = 0.0
        ry : double = 0.0
        transformStr : string = ''
        ellipseStr : String
    ConvertFPVCoordinatesToSVGCoordinates ( APage , AEllipse . X , AEllipse . Y , cx , cy )
    ConvertFPVSizeToSVGSize ( AEllipse . HorzHalfAxis , AEllipse . VertHalfAxis , rx , ry )
    if AEllipse . Angle <> 0 then:
        transformStr := Format ( 'transform="rotate(%.2f %g %g)"' , [ RadToDeg ( AEllipse . Angle ) * APage . GetTopLeftCoords_Adjustment , cx , cy ] , FPointSeparator )
    ellipseStr := Format ( ' <ellipse cx="%g" cy="%g" rx="%g" ry="%g" style="%s %s" %s/>' , [ cx , cy , rx , ry , GetPenAsXMLStyle ( AEllipse . Pen ) , GetBrushAsXMLStyle ( AEllipse . Brush ) , transformStr ] , FPointSeparator )
    AStrings . Add ( ellipseStr )

procedure TvSVGVectorialWriter . WriteEntities ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ):
    var
        lEntity : TvEntity
        i : Integer
    for i := 0 to APage . GetEntitiesCount ( ) - 1 do:
        lEntity := APage . GetEntity ( i )
        WriteEntity ( AStrings , ADoc , APage , lEntity )

procedure TvSVGVectorialWriter . WriteEntity ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AEntity : TvEntity ):
    if AEntity is TPath then:
        WritePath ( AStrings , ADoc , APage , TPath ( AEntity ) )
    else if AEntity is TvText then:
        WriteText ( AStrings , ADoc , APage , TvText ( AEntity ) )
    else if AEntity is TvCircle then:
        WriteCircle ( AStrings , ADoc , APage , TvCircle ( AEntity ) )
    else if AEntity is TvEllipse then:
        WriteEllipse ( AStrings , ADoc , APage , TvEllipse ( AEntity ) )
    else if AEntity is TvRectangle then:
        WriteRectangle ( AStrings , ADoc , APage , TvRectangle ( AEntity ) )
    else if AEntity is TvPolygon then:
        WritePolygon ( AStrings , ADoc , APage , TvPolygon ( AEntity ) )
    else if AEntity is TvLayer then:
        WriteLayer ( AStrings , ADoc , APage , TvLayer ( AEntity ) )
    else if AEntity is TvParagraph then:
        WriteParagraph ( AStrings , ADoc , APage , TvParagraph ( AEntity ) )

procedure TvSVGVectorialWriter . WriteLayer ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; ALayer : Tvlayer ):
    var
        lEntity : TvEntity
    inc ( FLayerIndex )
    AStrings . Add ( ' <g id="layer' + IntToStr ( FLayerIndex ) + '">' )
    lEntity := ALayer . GetFirstEntity
    while lEntity <> nil do:
        WriteEntity ( AStrings , ADoc , APage , lEntity )
        lEntity := ALayer . GetNextEntity
    AStrings . Add ( ' </g>' )

procedure TvSVGVectorialWriter . WriteParagraph ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AParagraph : TvParagraph ):
    var
        lEntity : TvEntity
        textEntity : TvText
        x , y : Double
    lEntity := AParagraph . GetFirstEntity
    while lEntity <> nil do:
        if ( lEntity is TvText ) then:
            textEntity := TvText ( lEntity )
            x := textEntity . X
            y := textEntity . Y
            textEntity . X := AParagraph . X + x
            textEntity . Y := AParagraph . Y + y
            WriteText ( AStrings , ADoc , APage , textEntity )
            textEntity . X := x
            textEntity . Y := y
        lEntity := AParagraph . GetNextEntity

{@@
  SVG Coordinate system measures things only in pixels, so that we have to
  hardcode a DPI value for the screen, which is usually 72.
  FPVectorial uses only millimeters (mm).

  The initial point in FPVectorial is in the bottom-left corner of the document
  and it grows to the top and to the right. In SVG, on the other hand, the
  initial point is in the top-left corner, growing to the bottom and right.
  Besides that, coordinates in SVG are also lengths in comparison to the
  previous point and not absolute coordinates.

  SVG uses commas "," to separate the X,Y coordinates, so it always uses points
  "." as decimal separators and uses no thousand separators
}
procedure TvSVGVectorialWriter . WritePath ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; APath : TPath ):
    var
        j : Integer
        PathStr : string
        t1 , t2 : Double
        x1 , y1 , x2 , y2 : Double
        sweep , longarc : Integer
        segment : TPathSegment
        l2DSegment : T2DSegment absolute segment
        l2DBSegment : T2DBezierSegment absolute segment
        l2DArcSegment : T2dEllipticalArcSegment absolute segment
        styleStr : string
        OldPtX , OldPtY : double
        phi : Double
        cx : Double = 0.0
        cy : Double = 0.0
        rx : Double = 0.0
        ry : Double = 0.0
        PtX : Double = 0.0
        PtY : Double = 0.0
        BezierCP1X : Double = 0.0
        BezierCP1Y : Double = 0.0
        BezierCP2X : Double = 0.0
        BezierCP2Y : double = 0.0
    OldPtX := 0
    OldPtY := 0
    PathStr := ''

    APath . PrepareForSequentialReading ( )

    for j := 0 to APath . Len - 1 do:
        segment := TPathSegment ( APath . Next ( ) )

        if ( segment . SegmentType <> st2DLine ) and ( segment . SegmentType <> st2DLineWithPen ) and ( segment . SegmentType <> stMoveTo ) and ( segment . SegmentType <> st2DBezier ) and ( segment . SegmentType <> st2DEllipticalArc ) then:
            break
        // unsupported line type

        // Coordinate conversion from fpvectorial to SVG
        ConvertFPVCoordinatesToSVGCoordinates ( APage , l2DSegment . X , l2DSegment . Y , PtX , PtY )
        PtX := PtX - OldPtX
        PtY := PtY - OldPtY

        if ( segment . SegmentType = stMoveTo ) then:
            PathStr := PathStr + Format ( 'm %g,%g ' , [ PtX , PtY ] , FPointSeparator )
        else if ( segment . SegmentType = st2DLine ) or ( segment . SegmentType = st2DLineWithPen ) then:
            PathStr := PathStr + Format ( 'l %g,%g ' , [ PtX , PtY ] , FPointSeparator )
        else if ( segment . SegmentType = st2DBezier ) then:
            // Converts all coordinates to absolute values
            ConvertFPVCoordinatesToSVGCoordinates ( APage , l2DBSegment . X2 , l2DBSegment . Y2 , BezierCP1X , BezierCP1Y )
            ConvertFPVCoordinatesToSVGCoordinates ( APage , l2DBSegment . X3 , l2DBSegment . Y3 , BezierCP2X , BezierCP2Y )

            // Transforms them into values relative to the initial point
            BezierCP1X := BezierCP1X - OldPtX
            BezierCP1Y := BezierCP1Y - OldPtY
            BezierCP2X := BezierCP2X - OldPtX
            BezierCP2Y := BezierCP2Y - OldPtY

            // PtX and PtY already contains the destination point

            // Now render our 2D cubic bezier
            PathStr := PathStr + Format ( 'c %g,%g %g,%g %g,%g ' , [ BezierCP1X , BezierCP1Y , BezierCP2X , BezierCP2Y , PtX , PtY ] , FPointSeparator )
        else if ( segment . SegmentType = st2DEllipticalArc ) then:
            // Convert everything to svg coordinates. Note: this is top/left!
            ConvertFPVSizeToSVGSize ( l2DArcSegment . RX , l2DArcSegment . RY , rx , ry )
            ConvertFPVCoordinatesToSVGCoordinates ( APage , l2DArcSegment . CX , l2DArcSegment . CY , cx , cy )
            // Determine the large-arc flag
            x1 := OldPtX
            y1 := OldPtY
            x2 := OldPtX + PtX
            y2 := OldPtY + PtY
            phi := l2DArcSegment . XRotation * APage . GetTopLeftCoords_Adjustment ( )
            sweep := IfThen ( l2DArcSegment . ClockwiseArcFlag , 1 , 0 )
            t1 := CalcEllipsePointAngle ( x1 , y1 , rx , ry , cx , cy , phi )
            t2 := CalcEllipsePointAngle ( x2 , y2 , rx , ry , cx , cy , phi )
            if sweep = 1 then:
                // clockwise
                // We have top/left coords now --> angle increases --> t2 must be > t1
                if t2 < t1 then:
                    t2 := TWO_PI + t2
            else:
                // counter-clockwise
                // angle decreases in top/left coords --> t2 must be < t1
                if t2 > t1 then:
                    t1 := TWO_PI + t1
            longarc := IfThen ( abs ( t2 - t1 ) < pi , 0 , 1 )

            PathStr := PathStr + Format ( 'a %g,%g %g %d,%d %g,%g' , [ rx , ry , RadToDeg ( phi ) , longarc , sweep , PtX , PtY ] , FPointSeparator )

        // Store the current position for future points
        OldPtX := OldPtX + PtX
        OldPtY := OldPtY + PtY

    // Now effectively write the path
    AStrings . Add ( ' <path' )
    styleStr := Format ( ' style="%s %s"' , [ GetPenAsXMLStyle ( APath . Pen ) , GetBrushAsXMLStyle ( APath . Brush ) ] )
    AStrings . Add ( styleStr )
    AStrings . Add ( ' d="' + PathStr + '"' )
    inc ( FPathIndex )
    AStrings . Add ( ' id="path' + IntToStr ( FPathIndex ) + '" />' )

procedure TvSVGVectorialWriter . WritePolygon ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; APolygon : TvPolygon ):
    var
        pointsStr : String
        styleStr : String
        i : Integer
        ptX : Double = 0.0
        ptY : Double = 0.0
    // Collect point coordinates in a string as x,y pairs
    pointsStr := ''
    for i := 0 to High ( APolygon . Points ) do:
        ConvertFPVCoordinatesToSVGCoordinates ( APage , APolygon . Points [ i ] . X , APolygon . Points [ i ] . Y , ptX , ptY )
        if i = 0 then:
            pointsStr := Format ( '%f,%f' , [ ptX , ptY ] , FPointSeparator )
        else:
            pointsStr := Format ( '%s %f,%f' , [ pointsStr , ptX , ptY ] , FPointSeparator )

    // Collect style items.
    styleStr := GetPenAsXMLStyle ( APolygon . Pen ) + ' ' + GetBrushAsXMLStyle ( APolygon . Brush )
    if APolygon . WindingRule = vcmNonZeroWindingRule then:
        styleStr := styleStr + 'fill-rule:nonzero;'
    else:
        styleStr := styleStr + 'fill-rule:evenodd;'

    // write the polygon xml
    AStrings . Add ( ' <polygon' )
    AStrings . Add ( ' points="' + pointsStr + '"' )
    AStrings . Add ( ' style="' + styleStr + '" />' )

procedure TvSVGVectorialWriter . WriteRectangle ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; ARectangle : TvRectangle ):
    var
        cx : Double = 0.0
        cy : Double = 0.0
        w : Double = 0.0
        h : Double = 0.0
        rx : Double = 0.0
        ry : Double = 0.0
        rectStr : string
        styleStr : String
        transformStr : String = ''
    ConvertFPVCoordinatesToSVGCoordinates ( APage , ARectangle . X , ARectangle . Y , cx , cy )
    ConvertFPVSizeToSVGSize ( ARectangle . CX , ARectangle . CY , w , h )
    ConvertFPVSizeToSVGSize ( ARectangle . RX , ARectangle . RY , rx , ry )
    rectStr := Format ( ' <rect x="%g" y="%g" width="%g" height="%g"' , [ cx , cy , w , h ] , FPointSeparator )
    if rx <> 0 then:
        rectStr := rectStr + Format ( ' rx="%g"' , [ rx ] , FPointSeparator )
    if ry <> 0 then:
        rectStr := rectStr + Format ( ' ry="%g"' , [ ry ] , FPointSeparator )
    if ARectangle . Angle <> 0 then:
        transformStr := Format ( ' transform="rotate(%.2f %g %g)"' , [ RadToDeg ( ARectangle . Angle ) * APage . GetTopLeftCoords_Adjustment , cx , cy ] , FPointSeparator )
    styleStr := Format ( ' style="%s %s"' , [ GetPenAsXMLStyle ( ARectangle . Pen ) , GetBrushAsXMLStyle ( ARectangle . Brush ) ] )
    rectStr := rectStr + styleStr + transformStr + '/>'
    AStrings . Add ( rectStr )

procedure TvSVGVectorialWriter . WriteText ( AStrings : TStrings ; ADoc : TvVectorialDocument ; APage : TvVectorialPage ; AText : TvText ):
    const
        TEXT_ANCHORS : array [ TvTextAnchor ] of string = ( 'start' , 'middle' , 'end' )
        TEXT_DECO : array [ 0 .. 3 ] of string = ( 'none' , 'underline' , 'line-through' , 'line-through,underline' )
    var
        FontName : String
        FontSize : Double
        TextStr : String
        PtX : Double = 0.0
        PtY : double = 0.0
    ConvertFPVCoordinatesToSVGCoordinates ( APage , AText . X , AText . Y , PtX , PtY )
    TextStr := AText . Value . Text
    if AText . Font . Name = '' then:
        FontName := 'Arial,Helvetica,sans-serif'
    else:
        FontName := AText . Font . Name
    FontSize := AText . Font . Size * FLOAT_PIXELS_PER_MILLIMETER

    AStrings . Add ( ' <text ' )
    // Discussion about this offset in bugs 22091 and 26817
    {$IFDEF FPVECTORIAL_SVGWRITER_TEXT_OFFSET}
    AStrings . Add ( ' x="' + FloatToStr ( PtX + 0.5 * lText . Font . Size , FPointSeparator ) + '"' ) ; AStrings . Add ( ' y="' + FloatToStr ( PtY - 6.0 * lText . Font . Size , FPointSeparator ) + '"' ) ; {$ELSE} AStrings . Add ( ' x="' + FloatToSVGStr ( PtX ) + '"' ) ; AStrings . Add ( ' y="' + FloatToSVGStr ( PtY ) + '"' )
    {$ENDIF}

    if AText . TextAnchor <> vtaStart then:
        AStrings . Add ( Format ( ' text-anchor="%s"' , [ TEXT_ANCHORS [ AText . TextAnchor ] ] ) )

    if AText . Font . Bold then:
        AStrings . Add ( ' font-weight="bold"' )

    if AText . Font . Italic then:
        AStrings . Add ( ' font-style="oblique"' )

    if AText . Font . Underline or AText . Font . Strikethrough then:
        AStrings . Add ( Format ( ' text-decoration="%s"' , [ TEXT_DECO [ ord ( AText . Font . UnderLine ) + 2 * ord ( AText . Font . StrikeThrough ) ] ] ) )

    if AText . Font . Orientation <> 0 then:
        AStrings . Add ( Format ( ' transform="rotate(%g,%g,%g)"' , [ - AText . Font . Orientation , PtX , PtY ] , FPointSeparator ) )

    AStrings . Add ( Format ( ' font-family="%s"' , [ FontName ] ) )

    AStrings . Add ( Format ( ' font-size="%f"' , [ FontSize ] , FPointSeparator ) )

    AStrings . Add ( Format ( ' fill="#%s"' , [ FPColorToRGBHexString ( AText . Font . Color ) ] ) )

    AStrings . Add ( ' >' + TextStr + '</text>' )

procedure TvSVGVectorialWriter . WriteToStrings ( AStrings : TStrings ; AData : TvVectorialDocument ):
    var
        lPage : TvVectorialPage
    // Format seetings to convert a string to a float
    FPointSeparator := DefaultFormatSettings
    FPointSeparator . DecimalSeparator := '.'
    FPointSeparator . ThousandSeparator := '#'
    // disable the thousand separator

    // Headers
    AStrings . Add ( '<?xml version="1.0" encoding="UTF-8" standalone="no"?>' )
    AStrings . Add ( '<!-- Created with fpVectorial (http://wiki.lazarus.freepascal.org/fpvectorial) -->' )
    AStrings . Add ( '' )
    AStrings . Add ( '<svg' )
    AStrings . Add ( ' xmlns:dc="http://purl.org/dc/elements/1.1/"' )
    AStrings . Add ( ' xmlns:cc="http://creativecommons.org/ns#"' )
    AStrings . Add ( ' xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"' )
    AStrings . Add ( ' xmlns:svg="http://www.w3.org/2000/svg"' )
    AStrings . Add ( ' xmlns="http://www.w3.org/2000/svg"' )
    AStrings . Add ( ' xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"' )
    WriteDocumentSize ( AStrings , AData )
    WriteViewbox ( AStrings , AData )
    AStrings . Add ( ' id="svg2"' )
    AStrings . Add ( ' version="1.1"' )
    WriteDocumentName ( AStrings , AData )

    lPage := AData . GetPageAsVectorial ( 0 )

    // Prepare gradient definitions
    PrepareGradients ( AStrings , AData , lPage )

    // Now data
    FLayerIndex := 1
    FPathIndex := 1
    AStrings . Add ( ' <g id="layer1">' )
    WriteEntities ( AStrings , AData , lPage )
    AStrings . Add ( ' </g>' )

    // finalization
    AStrings . Add ( '</svg>' )

initialization

RegisterVectorialWriter ( TvSVGVectorialWriter , vfSVG )

end.
