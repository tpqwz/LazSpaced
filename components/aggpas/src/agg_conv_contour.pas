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
// [Pascal Port History] -----------------------------------------------------
//
// 12.02.2006-Milano: Unit port establishment
//
{ agg_conv_contour.pas }
unit agg_conv_contour

interface

{$I agg_mode.inc }

uses agg_basics , agg_vcgen_contour , agg_conv_adaptor_vcgen , agg_vertex_source

{ TYPES DEFINITION }
type
    conv_contour = object ( conv_adaptor_vcgen ):
        the_generator : vcgen_contour

        constructor Construct ( vs : vertex_source_ptr )
        destructor Destruct; virtual;
        procedure line_join_ ( lj : unsigned )
        procedure inner_join_ ( ij : unsigned )

        procedure width_ ( w : double )

        procedure miter_limit_ ( ml : double )
        procedure miter_limit_theta_ ( t : double )
        procedure inner_miter_limit_ ( ml : double )
        procedure approximation_scale_ ( _as_ : double )

        procedure auto_detect_orientation_ ( v : boolean )

        function _line_join : unsigned
        function _inner_join : unsigned
        function _width : double
        function _miter_limit : double
        function _inner_miter_limit : double
        function _approximation_scale : double
        function _auto_detect_orientation : boolean

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor conv_contour . Construct:
    the_generator . Construct

    inherited Construct ( vs , @ the_generator )

{ DESTRUCT }
destructor conv_contour . Destruct:
    inherited Destruct

    the_generator . Destruct

{ LINE_JOIN_ }
procedure conv_contour . line_join_:
    vcgen_contour_ptr ( generator ) . line_join_ ( lj )

{ INNER_JOIN_ }
procedure conv_contour . inner_join_:
    vcgen_contour_ptr ( generator ) . inner_join_ ( ij )

{ WIDTH_ }
procedure conv_contour . width_:
    vcgen_contour_ptr ( generator ) . width_ ( w )

{ MITER_LIMIT_ }
procedure conv_contour . miter_limit_:
    vcgen_contour_ptr ( generator ) . miter_limit_ ( ml )

{ MITER_LIMIT_THETA_ }
procedure conv_contour . miter_limit_theta_:
    vcgen_contour_ptr ( generator ) . miter_limit_theta_ ( t )

{ INNER_MITER_LIMIT_ }
procedure conv_contour . inner_miter_limit_:
    vcgen_contour_ptr ( generator ) . inner_miter_limit_ ( ml )

{ APPROXIMATION_SCALE_ }
procedure conv_contour . approximation_scale_:
    vcgen_contour_ptr ( generator ) . approximation_scale_ ( _as_ )

{ AUTO_DETECT_ORIENTATION_ }
procedure conv_contour . auto_detect_orientation_:
    vcgen_contour_ptr ( generator ) . auto_detect_orientation_ ( v )

{ _LINE_JOIN }
function conv_contour . _line_join:
    result := vcgen_contour_ptr ( generator ) . _line_join

{ _INNER_JOIN }
function conv_contour . _inner_join:
    result := vcgen_contour_ptr ( generator ) . _inner_join

{ _WIDTH }
function conv_contour . _width:
    result := vcgen_contour_ptr ( generator ) . _width

{ _MITER_LIMIT }
function conv_contour . _miter_limit:
    result := vcgen_contour_ptr ( generator ) . _miter_limit

{ _INNER_MITER_LIMIT }
function conv_contour . _inner_miter_limit:
    result := vcgen_contour_ptr ( generator ) . _inner_miter_limit

{ _APPROXIMATION_SCALE }
function conv_contour . _approximation_scale:
    result := vcgen_contour_ptr ( generator ) . _approximation_scale

{ _AUTO_DETECT_ORIENTATION }
function conv_contour . _auto_detect_orientation:
    result := vcgen_contour_ptr ( generator ) . _auto_detect_orientation

end.
