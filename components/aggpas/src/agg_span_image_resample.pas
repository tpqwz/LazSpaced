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
// 05.03.2006-Milano: Unit port establishment
//
{ agg_span_image_resample.pas }
unit agg_span_image_resample

interface

{$I agg_mode.inc }

uses agg_basics , agg_color , agg_span_image_filter , agg_span_interpolator_linear , agg_rendering_buffer , agg_span_allocator , agg_image_filters

{ TYPES DEFINITION }
type
    span_image_resample_ptr = ^ span_image_resample
    span_image_resample = object ( span_image_filter ):
        m_scale_limit , m_blur_x , m_blur_y : int

        constructor Construct ( alloc : span_allocator_ptr ); overload;
        constructor Construct ( alloc : span_allocator_ptr ; src : rendering_buffer_ptr ; back_color : aggclr_ptr ; interpolator : span_interpolator_ptr ; filter : image_filter_lut_ptr ); overload;
        function _scale_limit : int
        procedure scale_limit_ ( v : int )

        function _blur_x : double
        function _blur_y : double
        procedure blur_x_ ( v : double )
        procedure blur_y_ ( v : double )
        procedure blur_ ( v : double )

    span_image_resample_affine = object ( span_image_filter ):
        m_rx , m_ry , m_rx_inv , m_ry_inv : int

        m_scale_limit , m_blur_x , m_blur_y : double

        constructor Construct ( alloc : span_allocator_ptr ); overload;
        constructor Construct ( alloc : span_allocator_ptr ; src : rendering_buffer_ptr ; back_color : aggclr_ptr ; interpolator : span_interpolator_ptr ; filter : image_filter_lut_ptr ); overload;
        function _scale_limit : int
        procedure scale_limit_ ( v : int )

        function _blur_x : double
        function _blur_y : double
        procedure blur_x_ ( v : double )
        procedure blur_y_ ( v : double )
        procedure blur_ ( v : double )

        procedure prepare ( max_span_len : unsigned ); virtual;

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor span_image_resample . Construct ( alloc : span_allocator_ptr ):
    inherited Construct ( alloc )

    m_scale_limit := 20

    m_blur_x := image_subpixel_size
    m_blur_y := image_subpixel_size

{ CONSTRUCT }
constructor span_image_resample . Construct ( alloc : span_allocator_ptr ; src : rendering_buffer_ptr ; back_color : aggclr_ptr ; interpolator : span_interpolator_ptr ; filter : image_filter_lut_ptr ):
    inherited Construct ( alloc , src , back_color , interpolator , filter )

    m_scale_limit := 20

    m_blur_x := image_subpixel_size
    m_blur_y := image_subpixel_size

{ _SCALE_LIMIT }
function span_image_resample . _scale_limit:
    result := m_scale_limit

{ SCALE_LIMIT_ }
procedure span_image_resample . scale_limit_:
    m_scale_limit := v

{ _BLUR_X }
function span_image_resample . _blur_x:
    result := m_blur_x / image_subpixel_size

{ _BLUR_Y }
function span_image_resample . _blur_y:
    result := m_blur_y / image_subpixel_size

{ BLUR_X_ }
procedure span_image_resample . blur_x_:
    m_blur_x := trunc ( v * image_subpixel_size + 0.5 )

{ BLUR_Y_ }
procedure span_image_resample . blur_y_:
    m_blur_y := trunc ( v * image_subpixel_size + 0.5 )

{ BLUR_ }
procedure span_image_resample . blur_:
    m_blur_x := trunc ( v * image_subpixel_size + 0.5 )
    m_blur_y := m_blur_x

{ CONSTRUCT }
constructor span_image_resample_affine . Construct ( alloc : span_allocator_ptr ):
    inherited Construct ( alloc )

    m_scale_limit := 200.0

    m_blur_x := 1.0
    m_blur_y := 1.0

{ CONSTRUCT }
constructor span_image_resample_affine . Construct ( alloc : span_allocator_ptr ; src : rendering_buffer_ptr ; back_color : aggclr_ptr ; interpolator : span_interpolator_ptr ; filter : image_filter_lut_ptr ):
    inherited Construct ( alloc , src , back_color , interpolator , filter )

    m_scale_limit := 200.0

    m_blur_x := 1.0
    m_blur_y := 1.0

{ _SCALE_LIMIT }
function span_image_resample_affine . _scale_limit:
    result := trunc ( m_scale_limit )

{ SCALE_LIMIT_ }
procedure span_image_resample_affine . scale_limit_:
    m_scale_limit := v

{ _BLUR_X }
function span_image_resample_affine . _blur_x:
    result := m_blur_x

{ _BLUR_Y }
function span_image_resample_affine . _blur_y:
    result := m_blur_y

{ BLUR_X_ }
procedure span_image_resample_affine . blur_x_:
    m_blur_x := v

{ BLUR_Y_ }
procedure span_image_resample_affine . blur_y_:
    m_blur_y := v

{ BLUR_ }
procedure span_image_resample_affine . blur_:
    m_blur_x := v
    m_blur_y := v

{ PREPARE }
procedure span_image_resample_affine . prepare:
    var
        scale_x , scale_y : double

    inherited prepare ( max_span_len )

    _interpolator . _transformer . scaling_abs ( @ scale_x , @ scale_y )

    m_rx := image_subpixel_size
    m_ry := image_subpixel_size
    m_rx_inv := image_subpixel_size
    m_ry_inv := image_subpixel_size

    scale_x := scale_x * m_blur_x
    scale_y := scale_y * m_blur_y

    if scale_x * scale_y > m_scale_limit then:
        scale_x := scale_x * m_scale_limit / ( scale_x * scale_y )
        scale_y := scale_y * m_scale_limit / ( scale_x * scale_y )

    if scale_x > 1.0001 then:
        if scale_x > m_scale_limit then:
            scale_x := m_scale_limit

        m_rx := trunc ( scale_x * image_subpixel_size + 0.5 )
        m_rx_inv := trunc ( 1.0 / scale_x * image_subpixel_size + 0.5 )

    if scale_y > 1.0001 then:
        if scale_y > m_scale_limit then:
            scale_y := m_scale_limit

        m_ry := trunc ( scale_y * image_subpixel_size + 0.5 )
        m_ry_inv := trunc ( 1.0 / scale_y * image_subpixel_size + 0.5 )

end.
