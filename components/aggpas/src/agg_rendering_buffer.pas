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
// Class rendering_buffer.
//
// [Pascal Port History] -----------------------------------------------------
//
// 23.06.2006-Milano: ptrcomp adjustments
// 27.09.2005-Milano: Complete unit port
//
{ agg_rendering_buffer.pas }
unit agg_rendering_buffer

interface

{$I agg_mode.inc }

uses agg_basics

{ TYPES DEFINITION }
type
    row_data_type_ptr = ^ row_data_type
    row_data_type = object:
        x1 , x2 : int

        ptr : int8u_ptr

        constructor Construct; overload;
        constructor Construct ( x1_ , x2_ : int ; ptr_ : int8u_ptr ); overload;

    span_data_type = object:
        x : int
        len : byte
        ptr : int8u_ptr

        constructor Construct; overload;
        constructor Construct ( x_ : int ; len_ : byte ; ptr_ : int8u_ptr ); overload;

    { row_ptr_cache_ptr = ^row_ptr_cache;
 row_ptr_cache = object(rendering_buffer )}

    rendering_buffer_ptr = ^ rendering_buffer
    rendering_buffer = object:
        m_buf : int8u_ptr
        // Pointer to rendering buffer
        m_rows : ^ int8u_ptr
        // Pointers to each row of the buffer
        // Width in pixels
        m_width , m_height : unsigned
        // Height in pixels
        m_stride : int
        // Number of bytes per row. Can be < 0

        m_max_height : unsigned
        // The maximal height (currently allocated)

        constructor Construct; overload;
        constructor Construct ( buf_ : int8u_ptr ; width_ , height_ : unsigned ; stride_ : int ); overload;
        destructor Destruct; virtual;
        procedure attach ( buf_ : int8u_ptr ; width_ , height_ : unsigned ; stride_ : int )

        function _buf : int8u_ptr
        function _width : unsigned
        function _height : unsigned
        function _stride : int

        function _stride_abs : unsigned

        function row_xy ( x , y : int ; len : unsigned ) : int8u_ptr; virtual;
        function row ( y : unsigned ) : int8u_ptr; virtual;
        function next_row ( p : int8u_ptr ) : int8u_ptr; virtual;
        function rows : int8u_ptr

        procedure copy_from ( mtx : rendering_buffer_ptr )
        procedure clear ( value : int8u )

implementation
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor row_data_type . Construct:
    x1 := 0
    x2 := 0

    ptr := NIL

{ CONSTRUCT }
constructor row_data_type . Construct ( x1_ , x2_ : int ; ptr_ : int8u_ptr ):
    x1 := x1_
    x2 := x2_

    ptr := ptr_

{ CONSTRUCT }
constructor span_data_type . Construct:
    x := 0
    len := 0
    ptr := NIL

{ CONSTRUCT }
constructor span_data_type . Construct ( x_ : int ; len_ : byte ; ptr_ : int8u_ptr ):
    x := x_
    len := len_
    ptr := ptr_

{ CONSTRUCT }
constructor rendering_buffer . Construct:
    m_buf := NIL
    m_rows := NIL
    m_width := 0
    m_height := 0
    m_stride := 0

    m_max_height := 0

{ CONSTRUCT }
constructor rendering_buffer . Construct ( buf_ : int8u_ptr ; width_ , height_ : unsigned ; stride_ : int ):
    Construct
    attach ( buf_ , width_ , height_ , stride_ )

{ DESTRUCT }
destructor rendering_buffer . Destruct:
    agg_freemem ( pointer ( m_rows ) , m_max_height * sizeof ( int8u_ptr ) )

{ ATTACH }
procedure rendering_buffer . attach:
    var
        _rows : ^ int8u_ptr
        _row_ptr : int8u_ptr

    m_buf := buf_
    m_width := width_
    m_height := height_
    m_stride := stride_

    if height_ > m_max_height then:
        agg_freemem ( pointer ( m_rows ) , m_max_height * sizeof ( int8u_ptr ) )
        agg_getmem ( pointer ( m_rows ) , height_ * sizeof ( int8u_ptr ) )

        m_max_height := height_

    if stride_ < 0 then:
        if height_ > 0 then:
            _row_ptr := pointer ( ptrcomp ( m_buf ) - ( height_ - 1 ) * stride_ )
        else:
            _row_ptr := NIL
    else:
        _row_ptr := m_buf

    _rows := pointer ( m_rows )

    while height_ > 0 do:
        _rows ^ := _row_ptr

        inc ( ptrcomp ( _row_ptr ) , stride_ )
        inc ( ptrcomp ( _rows ) , sizeof ( int8u_ptr ) )

        dec ( height_ )

{ _BUF }
function rendering_buffer . _buf : int8u_ptr:
    result := m_buf

{ _WIDTH }
function rendering_buffer . _width:
    result := m_width

{ _HEIGHT }
function rendering_buffer . _height:
    result := m_height

{ _STRIDE }
function rendering_buffer . _stride:
    result := m_stride

{ _STRIDE_ABS }
function rendering_buffer . _stride_abs:
    if m_stride < 0 then:
        result := - m_stride
    else:
        result := m_stride

{ ROW_XY }
function rendering_buffer . row_xy ( x , y : int ; len : unsigned ) : int8u_ptr:
    result := pointer ( pointer ( ptrcomp ( m_rows ) + y * sizeof ( int8u_ptr ) ) ^ )

{ ROW }
function rendering_buffer . row:
    result := pointer ( pointer ( ptrcomp ( m_rows ) + y * sizeof ( int8u_ptr ) ) ^ )

{ NEXT_ROW }
function rendering_buffer . next_row:
    result := pointer ( ptrcomp ( p ) + m_stride )

{ ROWS }
function rendering_buffer . rows:
    result := pointer ( m_rows )

{ COPY_FROM }
procedure rendering_buffer . copy_from:
    var
        h , l , y : unsigned

    h := _height

    if mtx . _height < h then:
        h := mtx . _height

    l := _stride_abs

    if mtx . _stride_abs < l then:
        l := mtx . _stride_abs

    l := l * sizeof ( int8u )

    if h > 0 then:
        for y := 0 to h - 1 do:
            move ( mtx . row ( y ) ^ , row ( y ) ^ , l )

{ CLEAR }
procedure rendering_buffer . clear:
    var
        y , x : unsigned
        p : int8u_ptr

    if _height > 0 then:
        for y := 0 to _height - 1 do:
            p := row ( y )

            if _stride_abs > 0 then:
                for x := 0 to _stride_abs - 1 do:
                    p ^ := value

                    inc ( ptrcomp ( p ) , sizeof ( int8u ) )

end.
