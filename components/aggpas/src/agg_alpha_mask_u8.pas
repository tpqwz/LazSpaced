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
// 23.06.2006-Milano: ptrcomp adjustments
// 10.02.2006-Milano: amask_no_clip_u8
// 09.02.2006-Milano: Unit port establishment
//
{ agg_alpha_mask_u8.pas }
unit agg_alpha_mask_u8

interface

{$I agg_mode.inc }

uses agg_basics , agg_rendering_buffer

{ TYPES DEFINITION }
const
    cover_shift = 8
    cover_none = 0
    cover_full = 255

type
    func_mask_calculate = function ( p : int8u_ptr ) : unsigned

    //==========================================================alpha_mask_u8
    alpha_mask_ptr = ^ alpha_mask
    alpha_mask = object:
        procedure attach ( rbuf : rendering_buffer_ptr ); virtual; abstract;
        function mask_function : func_mask_calculate; virtual; abstract;
        function pixel ( x , y : int ) : int8u; virtual; abstract;
        function combine_pixel ( x , y : int ; val : int8u ) : int8u; virtual; abstract;
        procedure fill_hspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual; abstract;
        procedure combine_hspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual; abstract;
        procedure fill_vspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual; abstract;
        procedure combine_vspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual; abstract;

    alpha_mask_u8 = object ( alpha_mask ):
        Step , Offset : unsigned

        m_rbuf : rendering_buffer_ptr
        m_mask_function : func_mask_calculate

        constructor Construct ( MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ); overload;
        constructor Construct ( rbuf : rendering_buffer_ptr ; MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ); overload;
        procedure attach ( rbuf : rendering_buffer_ptr ); virtual;
        function mask_function : func_mask_calculate; virtual;
        function pixel ( x , y : int ) : int8u; virtual;
        function combine_pixel ( x , y : int ; val : int8u ) : int8u; virtual;
        procedure fill_hspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;
        procedure combine_hspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;
        procedure fill_vspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;
        procedure combine_vspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;

    alpha_mask_gray8 = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgb24r = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgb24g = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgb24b = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgr24r = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgr24g = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgr24b = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgba32r = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgba32g = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgba32b = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgba32a = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_argb32r = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_argb32g = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_argb32b = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_argb32a = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgra32r = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgra32g = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgra32b = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgra32a = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_abgr32r = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_abgr32g = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_abgr32b = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_abgr32a = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgb24gray = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgr24gray = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_rgba32gray = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_argb32gray = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_bgra32gray = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    alpha_mask_abgr32gray = object ( alpha_mask_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    //==========================================================amask_no_clip_u8
    amask_no_clip_u8 = object ( alpha_mask ):
        Step , Offset : unsigned

        m_rbuf : rendering_buffer_ptr
        m_mask_function : func_mask_calculate

        constructor Construct ( MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ); overload;
        constructor Construct ( rbuf : rendering_buffer_ptr ; MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ); overload;
        procedure attach ( rbuf : rendering_buffer_ptr ); virtual;
        function mask_function : func_mask_calculate; virtual;
        function pixel ( x , y : int ) : int8u; virtual;
        function combine_pixel ( x , y : int ; val : int8u ) : int8u; virtual;
        procedure fill_hspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;
        procedure combine_hspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;
        procedure fill_vspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;
        procedure combine_vspan ( x , y : int ; dst : int8u_ptr ; num_pix : int ); virtual;

    amask_no_clip_gray8 = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgb24r = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgb24g = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgb24b = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgr24r = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgr24g = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgr24b = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgba32r = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgba32g = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgba32b = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgba32a = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_argb32r = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_argb32g = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_argb32b = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_argb32a = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgra32r = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgra32g = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgra32b = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgra32a = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_abgr32r = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_abgr32g = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_abgr32b = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_abgr32a = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgb24gray = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgr24gray = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_rgba32gray = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_argb32gray = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_bgra32gray = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    amask_no_clip_abgr32gray = object ( amask_no_clip_u8 ):
        constructor Construct ( rbuf : rendering_buffer_ptr )

    { GLOBAL PROCEDURES }
function one_component_mask_u8 ( p : int8u_ptr ) : unsigned
function rgb_to_gray_mask_u8_012 ( p : int8u_ptr ) : unsigned
function rgb_to_gray_mask_u8_210 ( p : int8u_ptr ) : unsigned

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ ONE_COMPONENT_MASK_U8 }
function one_component_mask_u8:
    result := p ^

{ RGB_TO_GRAY_MASK_U8_012 }
function rgb_to_gray_mask_u8_012:
    result := int8u ( ( int8u_ptr ( ptrcomp ( p ) + 0 * sizeof ( int8u ) ) ^ * 77 + int8u_ptr ( ptrcomp ( p ) + 1 * sizeof ( int8u ) ) ^ * 150 + int8u_ptr ( ptrcomp ( p ) + 2 * sizeof ( int8u ) ) ^ * 29 shr 8 ) )

{ RGB_TO_GRAY_MASK_U8_210 }
function rgb_to_gray_mask_u8_210:
    result := int8u ( ( int8u_ptr ( ptrcomp ( p ) + 2 * sizeof ( int8u ) ) ^ * 77 + int8u_ptr ( ptrcomp ( p ) + 1 * sizeof ( int8u ) ) ^ * 150 + int8u_ptr ( ptrcomp ( p ) + 0 * sizeof ( int8u ) ) ^ * 29 shr 8 ) )

{ CONSTRUCT }
constructor alpha_mask_u8 . Construct ( MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ):
    Step := Step_
    Offset := Offset_

    m_rbuf := NIL
    m_mask_function := MaskF

{ CONSTRUCT }
constructor alpha_mask_u8 . Construct ( rbuf : rendering_buffer_ptr ; MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ):
    Step := Step_
    Offset := Offset_

    m_rbuf := rbuf
    m_mask_function := MaskF

{ ATTACH }
procedure alpha_mask_u8 . attach:
    m_rbuf := rbuf

{ MASK_FUNCTION }
function alpha_mask_u8 . mask_function:
    result := @ m_mask_function

{ PIXEL }
function alpha_mask_u8 . pixel:
    if ( x >= 0 ) and ( y >= 0 ) and ( x < m_rbuf . _width ) and ( y < m_rbuf . _height ) then:
        result := int8u ( m_mask_function ( int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) ) ) )
    else:
        result := 0

{ COMBINE_PIXEL }
function alpha_mask_u8 . combine_pixel:
    if ( x >= 0 ) and ( y >= 0 ) and ( x < m_rbuf . _width ) and ( y < m_rbuf . _height ) then:
        result := int8u ( ( cover_full + val * m_mask_function ( int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) ) ) ) shr cover_shift )
    else:
        result := 0

{ FILL_HSPAN }
procedure alpha_mask_u8 . fill_hspan:
    var
        xmax , ymax , count , rest : int

        covers , mask : int8u_ptr

    xmax := m_rbuf . _width - 1
    ymax := m_rbuf . _height - 1

    count := num_pix
    covers := dst

    if ( y < 0 ) or ( y > ymax ) then:
        fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

        exit

    if x < 0 then:
        inc ( count , x )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( covers ^ , - x * sizeof ( int8u ) , 0 )

        dec ( covers , x )

        x := 0

    if x + count > xmax then:
        rest := x + count - xmax - 1

        dec ( count , rest )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( int8u_ptr ( ptrcomp ( covers ) + count * sizeof ( int8u ) ) ^ , rest * sizeof ( int8u ) , 0 )

    mask := int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) )

    repeat:
        covers ^ := int8u ( m_mask_function ( mask ) )

        inc ( ptrcomp ( covers ) , sizeof ( int8u ) )
        inc ( ptrcomp ( mask ) , Step * sizeof ( int8u ) )
        dec ( count )

    until count = 0

{ COMBINE_HSPAN }
procedure alpha_mask_u8 . combine_hspan:
    var
        xmax , ymax , count , rest : int

        covers , mask : int8u_ptr

    xmax := m_rbuf . _width - 1
    ymax := m_rbuf . _height - 1

    count := num_pix
    covers := dst

    if ( y < 0 ) or ( y > ymax ) then:
        fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

        exit

    if x < 0 then:
        inc ( count , x )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( covers ^ , - x * sizeof ( int8u ) , 0 )

        dec ( ptrcomp ( covers ) , x * sizeof ( int8u ) )

        x := 0

    if x + count > xmax then:
        rest := x + count - xmax - 1

        dec ( count , rest )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( int8u_ptr ( ptrcomp ( covers ) + count * sizeof ( int8u ) ) ^ , rest * sizeof ( int8u ) , 0 )

    mask := int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) )

    repeat:
        covers ^ := int8u ( ( cover_full + covers ^ * m_mask_function ( mask ) ) shr cover_shift )

        inc ( ptrcomp ( covers ) , sizeof ( int8u ) )
        inc ( mask , Step * sizeof ( int8u ) )
        dec ( count )

    until count = 0

{ FILL_VSPAN }
procedure alpha_mask_u8 . fill_vspan:
    var
        xmax , ymax , count , rest : int

        covers , mask : int8u_ptr

    xmax := m_rbuf . _width - 1
    ymax := m_rbuf . _height - 1

    count := num_pix
    covers := dst

    if ( x < 0 ) or ( x > xmax ) then:
        fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

        exit

    if y < 0 then:
        inc ( count , y )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( covers ^ , - y * sizeof ( int8u ) , 0 )

        dec ( ptrcomp ( covers ) , y * sizeof ( int8u ) )

        y := 0

    if y + count > ymax then:
        rest := y + count - ymax - 1

        dec ( count , rest )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( int8u_ptr ( ptrcomp ( covers ) + count * sizeof ( int8u ) ) ^ , rest * sizeof ( int8u ) , 0 )

    repeat:
        covers ^ := int8u ( m_mask_function ( mask ) )

        inc ( ptrcomp ( covers ) , sizeof ( int8u ) )
        inc ( ptrcomp ( mask ) , m_rbuf . _stride )
        dec ( count )

    until count = 0

{ COMBINE_VSPAN }
procedure alpha_mask_u8 . combine_vspan:
    var
        xmax , ymax , count , rest : int

        covers , mask : int8u_ptr

    xmax := m_rbuf . _width - 1
    ymax := m_rbuf . _height - 1

    count := num_pix
    covers := dst

    if ( x < 0 ) or ( x > xmax ) then:
        fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

        exit

    if y < 0 then:
        inc ( count , y )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( covers ^ , - y * sizeof ( int8u ) , 0 )

        dec ( ptrcomp ( covers ) , y * sizeof ( int8u ) )

        y := 0

    if y + count > ymax then:
        rest := y + count - ymax - 1

        dec ( count , rest )

        if count <= 0 then:
            fillchar ( dst ^ , num_pix * sizeof ( int8u ) , 0 )

            exit

        fillchar ( int8u_ptr ( ptrcomp ( covers ) + count * sizeof ( int8u ) ) ^ , rest * sizeof ( int8u ) , 0 )

    mask := int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) )

    repeat:
        covers ^ := int8u ( ( cover_full + covers ^ * m_mask_function ( mask ) ) shr cover_shift )

        inc ( ptrcomp ( covers ) , sizeof ( int8u ) )
        inc ( ptrcomp ( mask ) , m_rbuf . _stride )
        dec ( count )

    until count = 0

{ CONSTRUCT }
constructor alpha_mask_gray8 . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 1 , 0 )

{ CONSTRUCT }
constructor alpha_mask_rgb24r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 0 )

{ CONSTRUCT }
constructor alpha_mask_rgb24g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 1 )

{ CONSTRUCT }
constructor alpha_mask_rgb24b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 2 )

{ CONSTRUCT }
constructor alpha_mask_bgr24r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 2 )

{ CONSTRUCT }
constructor alpha_mask_bgr24g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 1 )

{ CONSTRUCT }
constructor alpha_mask_bgr24b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 0 )

{ CONSTRUCT }
constructor alpha_mask_rgba32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor alpha_mask_rgba32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor alpha_mask_rgba32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor alpha_mask_rgba32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor alpha_mask_argb32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor alpha_mask_argb32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor alpha_mask_argb32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor alpha_mask_argb32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor alpha_mask_bgra32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor alpha_mask_bgra32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor alpha_mask_bgra32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor alpha_mask_bgra32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor alpha_mask_abgr32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor alpha_mask_abgr32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor alpha_mask_abgr32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor alpha_mask_abgr32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor alpha_mask_rgb24gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_012 , 3 , 0 )

{ CONSTRUCT }
constructor alpha_mask_bgr24gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_210 , 3 , 0 )

{ CONSTRUCT }
constructor alpha_mask_rgba32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_012 , 4 , 0 )

{ CONSTRUCT }
constructor alpha_mask_argb32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_012 , 4 , 1 )

{ CONSTRUCT }
constructor alpha_mask_bgra32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_210 , 4 , 0 )

{ CONSTRUCT }
constructor alpha_mask_abgr32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_210 , 4 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_u8 . Construct ( MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ):
    Step := Step_
    Offset := Offset_

    m_rbuf := NIL
    m_mask_function := MaskF

{ CONSTRUCT }
constructor amask_no_clip_u8 . Construct ( rbuf : rendering_buffer_ptr ; MaskF : func_mask_calculate ; Step_ : unsigned = 1 ; Offset_ : unsigned = 0 ):
    Step := Step_
    Offset := Offset_

    m_rbuf := rbuf
    m_mask_function := MaskF

{ ATTACH }
procedure amask_no_clip_u8 . attach:
    m_rbuf := rbuf

{ MASK_FUNCTION }
function amask_no_clip_u8 . mask_function:
    result := @ m_mask_function

{ PIXEL }
function amask_no_clip_u8 . pixel:
    result := int8u ( m_mask_function ( int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) ) ) )

{ COMBINE_PIXEL }
function amask_no_clip_u8 . combine_pixel:
    result := int8u ( ( cover_full + val * m_mask_function ( int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) ) ) ) shr cover_shift )

{ FILL_HSPAN }
procedure amask_no_clip_u8 . fill_hspan:
    var
        mask : int8u_ptr

    mask := int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) )

    repeat:
        dst ^ := int8u ( m_mask_function ( mask ) )

        inc ( ptrcomp ( dst ) , sizeof ( int8u ) )
        inc ( ptrcomp ( mask ) , Step * sizeof ( int8u ) )
        dec ( num_pix )

    until num_pix = 0

{ COMBINE_HSPAN }
procedure amask_no_clip_u8 . combine_hspan:
    var
        mask : int8u_ptr

    mask := int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) )

    repeat:
        dst ^ := int8u ( ( cover_full + dst ^ * m_mask_function ( mask ) ) shr cover_shift )

        inc ( ptrcomp ( dst ) , sizeof ( int8u ) )
        inc ( ptrcomp ( mask ) , Step * sizeof ( int8u ) )
        dec ( num_pix )

    until num_pix = 0

{ FILL_VSPAN }
procedure amask_no_clip_u8 . fill_vspan:
    var
        mask : int8u_ptr

    mask := int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) )

    repeat:
        dst ^ := int8u ( m_mask_function ( mask ) )

        inc ( ptrcomp ( dst ) , sizeof ( int8u ) )
        inc ( ptrcomp ( mask ) , m_rbuf . _stride )
        dec ( num_pix )

    until num_pix = 0

{ COMBINE_VSPAN }
procedure amask_no_clip_u8 . combine_vspan:
    var
        mask : int8u_ptr

    mask := int8u_ptr ( ptrcomp ( m_rbuf . row ( y ) ) + ( x * Step + Offset ) * sizeof ( int8u ) )

    repeat:
        dst ^ := int8u ( ( cover_full + dst ^ * m_mask_function ( mask ) ) shr cover_shift )

        inc ( ptrcomp ( dst ) , sizeof ( int8u ) )
        inc ( ptrcomp ( mask ) , m_rbuf . _stride )
        dec ( num_pix )

    until num_pix = 0

{ CONSTRUCT }
constructor amask_no_clip_gray8 . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 1 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_rgb24r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_rgb24g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_rgb24b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 2 )

{ CONSTRUCT }
constructor amask_no_clip_bgr24r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 2 )

{ CONSTRUCT }
constructor amask_no_clip_bgr24g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_bgr24b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 3 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_rgba32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_rgba32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_rgba32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor amask_no_clip_rgba32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor amask_no_clip_argb32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_argb32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor amask_no_clip_argb32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor amask_no_clip_argb32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_bgra32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor amask_no_clip_bgra32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_bgra32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_bgra32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor amask_no_clip_abgr32r . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 3 )

{ CONSTRUCT }
constructor amask_no_clip_abgr32g . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 2 )

{ CONSTRUCT }
constructor amask_no_clip_abgr32b . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_abgr32a . Construct:
    inherited Construct ( rbuf , @ one_component_mask_u8 , 4 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_rgb24gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_012 , 3 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_bgr24gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_210 , 3 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_rgba32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_012 , 4 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_argb32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_012 , 4 , 1 )

{ CONSTRUCT }
constructor amask_no_clip_bgra32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_210 , 4 , 0 )

{ CONSTRUCT }
constructor amask_no_clip_abgr32gray . Construct:
    inherited Construct ( rbuf , @ rgb_to_gray_mask_u8_210 , 4 , 1 )

end.
