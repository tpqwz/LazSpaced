//----------------------------------------------------------------------------
// Anti-Grain Geometry - Version 2.4 (Public License)
// Copyright (C) 2002-2005 Maxim Shemanarev (http://www.antigrain.com)
//
// Anti-Grain Geometry - Version 2.4 Release Milano 3 (AggPas 2.4 RM3)
// Pascal Port By: Milan Marusinec alias Milano
//                 milan@marusinec.sk
//                 http://www.aggpas.org
// Copyright (c) 2005-2006
//
// Permission to copy, use, modify, sell and distribute this software
// is granted provided this copyright notice appears in all copies.
// This software is provided "as is" without express or implied
// warranty, and with no claim as to its suitability for any purpose.
//
//----------------------------------------------------------------------------
// Contact: mcseem@antigrain.com
//          mcseemagg@yahoo.com
//          http://www.antigrain.com
//
//----------------------------------------------------------------------------
//
// Polygon clipping converter
// There an optimized Liang-Basky algorithm is used.
// The algorithm doesn't optimize the degenerate edges, i.e. it will never
// break a closed polygon into two or more ones, instead, there will be
// degenerate edges coinciding with the respective clipping boundaries.
// This is a sub-optimal solution, because that optimization would require
// extra, rather expensive math while the rasterizer tolerates it quite well,
// without any considerable overhead.
//
// [Pascal Port History] -----------------------------------------------------
//
// 07.02.2006-Milano: Unit port establishment
//
{ agg_conv_clip_polygon.pas }
unit agg_conv_clip_polygon

interface

{$I agg_mode.inc }

uses agg_basics , agg_conv_adaptor_vpgen , agg_vpgen_clip_polygon , agg_vertex_source

{ TYPES DEFINITION }
type
    conv_clip_polygon = object ( conv_adaptor_vpgen ):
        the_generator : vpgen_clip_polygon

        constructor Construct ( vs : vertex_source_ptr )
        destructor Destruct; virtual;
        procedure clip_box ( x1 , y1 , x2 , y2 : double )

        function _x1 : double
        function _y1 : double
        function _x2 : double
        function _y2 : double

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor conv_clip_polygon . Construct:
    the_generator . Construct

    inherited Construct ( vs , @ the_generator )

{ DESTRUCT }
destructor conv_clip_polygon . Destruct:
    inherited Destruct

    the_generator . Destruct

{ CLIP_BOX_ }
procedure conv_clip_polygon . clip_box:
    vpgen_clip_polygon_ptr ( vpgen ) . clip_box_ ( x1 , y1 , x2 , y2 )

{ _X1 }
function conv_clip_polygon . _x1:
    result := vpgen_clip_polygon_ptr ( vpgen ) . _x1

{ _Y1 }
function conv_clip_polygon . _y1:
    result := vpgen_clip_polygon_ptr ( vpgen ) . _y1

{ _X2 }
function conv_clip_polygon . _x2:
    result := vpgen_clip_polygon_ptr ( vpgen ) . _x2

{ _Y2 }
function conv_clip_polygon . _y2:
    result := vpgen_clip_polygon_ptr ( vpgen ) . _y2

end.
