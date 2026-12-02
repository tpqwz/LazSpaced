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
// conv_stroke
//
// [Pascal Port History] -----------------------------------------------------
//
// 18.10.2007-Milano: conv_stroke_math
// 21.12.2005-Milano: Unit port establishment
//
{ agg_conv_stroke.pas }
unit agg_conv_stroke

interface

{$I agg_mode.inc }

uses agg_basics , agg_vertex_source , agg_vcgen_stroke , agg_conv_adaptor_vcgen

{ TYPES DEFINITION }
type
    conv_stroke_ptr = ^ conv_stroke
    conv_stroke = object ( conv_adaptor_vcgen ):
        the_generator : vcgen_stroke

        constructor Construct ( vs : vertex_source_ptr )
        destructor Destruct; virtual;
        procedure line_cap_ ( lc : unsigned )
        procedure line_join_ ( lj : unsigned )
        procedure inner_join_ ( ij : unsigned )

        function _line_cap : unsigned
        function _line_join : unsigned
        function _inner_join : unsigned

        procedure width_ ( w : double )
        procedure miter_limit_ ( ml : double )
        procedure miter_limit_theta_ ( t : double )
        procedure inner_miter_limit_ ( ml : double )
        procedure approximation_scale_ ( _as_ : double )

        function _width : double
        function _miter_limit : double
        function _inner_miter_limit : double
        function _approximation_scale : double

        procedure shorten_ ( s : double )
        function _shorten : double

    conv_stroke_math = object ( conv_adaptor_vcgen ):
        the_generator : vcgen_stroke_math

        constructor Construct ( vs : vertex_source_ptr )
        destructor Destruct; virtual;
        procedure line_cap_ ( lc : unsigned )
        procedure line_join_ ( lj : unsigned )
        procedure inner_join_ ( ij : unsigned )

        function _line_cap : unsigned
        function _line_join : unsigned
        function _inner_join : unsigned

        procedure width_ ( w : double )
        procedure miter_limit_ ( ml : double )
        procedure miter_limit_theta_ ( t : double )
        procedure inner_miter_limit_ ( ml : double )
        procedure approximation_scale_ ( _as_ : double )

        function _width : double
        function _miter_limit : double
        function _inner_miter_limit : double
        function _approximation_scale : double

        procedure shorten_ ( s : double )
        function _shorten : double

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor conv_stroke . Construct:
    the_generator . Construct

    inherited Construct ( vs , @ the_generator )

{ DESTRUCT }
destructor conv_stroke . Destruct:
    inherited Destruct

    the_generator . Destruct

{ LINE_CAP_ }
procedure conv_stroke . line_cap_:
    vcgen_stroke_ptr ( generator ) . line_cap_ ( lc )

{ LINE_JOIN_ }
procedure conv_stroke . line_join_:
    vcgen_stroke_ptr ( generator ) . line_join_ ( lj )

{ INNER_JOIN_ }
procedure conv_stroke . inner_join_:
    vcgen_stroke_ptr ( generator ) . inner_join_ ( ij )

{ _LINE_CAP }
function conv_stroke . _line_cap:
    result := vcgen_stroke_ptr ( generator ) . _line_cap

{ _LINE_JOIN }
function conv_stroke . _line_join:
    result := vcgen_stroke_ptr ( generator ) . _line_join

{ _INNER_JOIN }
function conv_stroke . _inner_join:
    result := vcgen_stroke_ptr ( generator ) . _inner_join

{ WIDTH_ }
procedure conv_stroke . width_:
    vcgen_stroke_ptr ( generator ) . width_ ( w )

{ MITER_LIMIT_ }
procedure conv_stroke . miter_limit_:
    vcgen_stroke_ptr ( generator ) . miter_limit_ ( ml )

{ MITER_LIMIT_THETA_ }
procedure conv_stroke . miter_limit_theta_:
    vcgen_stroke_ptr ( generator ) . miter_limit_theta_ ( t )

{ INNER_MITER_LIMIT_ }
procedure conv_stroke . inner_miter_limit_:
    vcgen_stroke_ptr ( generator ) . inner_miter_limit_ ( ml )

{ APPROXIMATION_SCALE_ }
procedure conv_stroke . approximation_scale_:
    vcgen_stroke_ptr ( generator ) . approximation_scale_ ( _as_ )

{ _WIDTH }
function conv_stroke . _width:
    result := vcgen_stroke_ptr ( generator ) . _width

{ _MITER_LIMIT }
function conv_stroke . _miter_limit:
    result := vcgen_stroke_ptr ( generator ) . _miter_limit

{ _INNER_MITER_LIMIT }
function conv_stroke . _inner_miter_limit:
    result := vcgen_stroke_ptr ( generator ) . _inner_miter_limit

{ _APPROXIMATION_SCALE }
function conv_stroke . _approximation_scale:
    result := vcgen_stroke_ptr ( generator ) . _approximation_scale

{ SHORTEN_ }
procedure conv_stroke . shorten_:
    vcgen_stroke_ptr ( generator ) . shorten_ ( s )

{ _SHORTEN }
function conv_stroke . _shorten:
    result := vcgen_stroke_ptr ( generator ) . _shorten

{ CONSTRUCT }
constructor conv_stroke_math . Construct:
    the_generator . Construct

    inherited Construct ( vs , @ the_generator )

{ DESTRUCT }
destructor conv_stroke_math . Destruct:
    inherited Destruct

    the_generator . Destruct

{ LINE_CAP_ }
procedure conv_stroke_math . line_cap_:
    vcgen_stroke_math_ptr ( generator ) . line_cap_ ( lc )

{ LINE_JOIN_ }
procedure conv_stroke_math . line_join_:
    vcgen_stroke_math_ptr ( generator ) . line_join_ ( lj )

{ INNER_JOIN_ }
procedure conv_stroke_math . inner_join_:
    vcgen_stroke_math_ptr ( generator ) . inner_join_ ( ij )

{ _LINE_CAP }
function conv_stroke_math . _line_cap:
    result := vcgen_stroke_math_ptr ( generator ) . _line_cap

{ _LINE_JOIN }
function conv_stroke_math . _line_join:
    result := vcgen_stroke_math_ptr ( generator ) . _line_join

{ _INNER_JOIN }
function conv_stroke_math . _inner_join:
    result := vcgen_stroke_math_ptr ( generator ) . _inner_join

{ WIDTH_ }
procedure conv_stroke_math . width_:
    vcgen_stroke_math_ptr ( generator ) . width_ ( w )

{ MITER_LIMIT_ }
procedure conv_stroke_math . miter_limit_:
    vcgen_stroke_math_ptr ( generator ) . miter_limit_ ( ml )

{ MITER_LIMIT_THETA_ }
procedure conv_stroke_math . miter_limit_theta_:
    vcgen_stroke_math_ptr ( generator ) . miter_limit_theta_ ( t )

{ INNER_MITER_LIMIT_ }
procedure conv_stroke_math . inner_miter_limit_:
    vcgen_stroke_math_ptr ( generator ) . inner_miter_limit_ ( ml )

{ APPROXIMATION_SCALE_ }
procedure conv_stroke_math . approximation_scale_:
    vcgen_stroke_math_ptr ( generator ) . approximation_scale_ ( _as_ )

{ _WIDTH }
function conv_stroke_math . _width:
    result := vcgen_stroke_math_ptr ( generator ) . _width

{ _MITER_LIMIT }
function conv_stroke_math . _miter_limit:
    result := vcgen_stroke_math_ptr ( generator ) . _miter_limit

{ _INNER_MITER_LIMIT }
function conv_stroke_math . _inner_miter_limit:
    result := vcgen_stroke_math_ptr ( generator ) . _inner_miter_limit

{ _APPROXIMATION_SCALE }
function conv_stroke_math . _approximation_scale:
    result := vcgen_stroke_math_ptr ( generator ) . _approximation_scale

{ SHORTEN_ }
procedure conv_stroke_math . shorten_:
    vcgen_stroke_math_ptr ( generator ) . shorten_ ( s )

{ _SHORTEN }
function conv_stroke_math . _shorten:
    result := vcgen_stroke_math_ptr ( generator ) . _shorten

end.
