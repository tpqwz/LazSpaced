//----------------------------------------------------------------------------
// Anti-Grain Geometry - Version 2.4 (Public License)
// Copyright (C) 2002-2005 Maxim Shemanarev (http://www.antigrain.com)
//
// Anti-Grain Geometry - Version 2.4 Release Milano 3 (AggPas 2.4 RM3)
// Pascal Port By: Milan Marusinec alias Milano
//                 milan@marusinec.sk
//                 http://www.aggpas.org
// Copyright (c) 2005-2007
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
// 12.10.2007-Milano: Unit port establishment
//
{ agg_gradient_lut.pas }
unit agg_gradient_lut

interface

{$I agg_mode.inc }

uses agg_basics , agg_array , agg_dda_line , agg_color

{ TYPES DEFINITION }
type
    gradient_lut_ptr = ^ gradient_lut
    gradient_lut = object ( array_base ):
        private
        m_color_lut_size : unsigned
        m_color_profile : pod_bvector
        m_color_lut : pod_array

        public
        constructor Construct ( size_ : unsigned = 256 )
        destructor Destruct

        // Build Gradient Lut
        // First, call remove_all(), then add_color() at least twice,
        // then build_lut(). Argument "offset" in add_color must be
        // in range [0...1] and defines a color stop as it is described
        // in SVG specification, section Gradients and Patterns.
        // The simplest linear gradient is:
        //    gradient_lut.add_color(0.0, start_color);
        //    gradient_lut.add_color(1.0, end_color);
        procedure remove_all
        procedure add_color ( offset : double ; color : aggclr_ptr )
        procedure build_lut

        // Size-index Interface. This class can be used directly as the
        // ColorF in span_gradient. All it needs is two access methods
        // size() and operator [].
        function size : unsigned; virtual;
        function entry : unsigned; virtual;
        function array_operator ( i : unsigned ) : pointer; virtual;

    { GLOBAL VARIABLES & CONSTANTS }
    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
type
    color_point_ptr = ^ color_point
    color_point = object:
        offset : double
        color : aggclr

        constructor Construct; overload;
        constructor Construct ( off : double ; c : aggclr_ptr ); overload;

    color_interpolator = object:
        m_c1 , m_c2 : aggclr

        m_len , m_count : unsigned

        v , r , g , b , a : dda_line_interpolator

        m_is_gray : boolean

        constructor Construct ( c1 , c2 : aggclr_ptr ; len : unsigned ; is_gray : boolean = false )

        procedure operator_inc

        function color : aggclr

    { UNIT IMPLEMENTATION }
    { CONSTRUCT }
constructor color_point . Construct:
    offset := 0

    color . Construct

{ CONSTRUCT }
constructor color_point . Construct ( off : double ; c : aggclr_ptr ):
    offset := off

    color . Construct ( c )

    if offset < 0.0 then:
        offset := 0.0

    if offset > 1.0 then:
        offset := 1.0

{ CONSTRUCT }
constructor color_interpolator . Construct ( c1 , c2 : aggclr_ptr ; len : unsigned ; is_gray : boolean = false ):
    m_c1 . Construct ( c1 )
    m_c2 . Construct ( c2 )

    m_len := len
    m_count := 0

    m_is_gray := is_gray

    if m_is_gray then:
        v . Construct ( c1 . v , c2 . v , len , 14 )
    else:
        r . Construct ( c1 . r , c2 . r , len , 14 )
        g . Construct ( c1 . g , c2 . g , len , 14 )
        b . Construct ( c1 . b , c2 . b , len , 14 )

    a . Construct ( c1 . a , c2 . a , len , 14 )

{ OPERATOR_INC }
procedure color_interpolator . operator_inc:
    inc ( m_count )

    if m_is_gray then:
        v . plus_operator
    else:
        r . plus_operator
        g . plus_operator
        b . plus_operator

    a . plus_operator

{ COLOR }
function color_interpolator . color : aggclr:
    // result:=m_c1.gradient(@m_c2 ,m_count / m_len );

    if m_is_gray then:
        result . ConstrInt ( r . _y , a . _y )
    else:
        result . ConstrInt ( r . _y , g . _y , b . _y , a . _y )

{ CONSTRUCT }
constructor gradient_lut . Construct ( size_ : unsigned = 256 ):
    m_color_lut_size := size_

    m_color_profile . Construct ( sizeof ( color_point ) , 4 )
    m_color_lut . Construct ( sizeof ( aggclr ) , m_color_lut_size )

{ DESTRUCT }
destructor gradient_lut . Destruct:
    m_color_profile . Destruct
    m_color_lut . Destruct

{ REMOVE_ALL }
procedure gradient_lut . remove_all:
    m_color_profile . remove_all

{ ADD_COLOR }
procedure gradient_lut . add_color ( offset : double ; color : aggclr_ptr ):
    var
        cp : color_point

    cp . Construct ( offset , color )

    m_color_profile . add ( @ cp )

{ offset_less }
function offset_less ( a , b : color_point_ptr ) : boolean:
    result := a . offset < b . offset

{ offset_equal }
function offset_equal ( a , b : color_point_ptr ) : boolean:
    result := a . offset = b . offset

{ BUILD_LUT }
procedure gradient_lut . build_lut:
    var
        i , start , end_ : unsigned

        c : aggclr

        ci : color_interpolator

    quick_sort ( @ m_color_profile , @ offset_less )
    m_color_profile . cut_at ( remove_duplicates ( @ m_color_profile , @ offset_equal ) )

    if m_color_profile . size >= 2 then:
        start := uround ( color_point_ptr ( m_color_profile . array_operator ( 0 ) ) . offset * m_color_lut_size )

        c := color_point_ptr ( m_color_profile . array_operator ( 0 ) ) . color
        i := 0

        while i < start do:
            aggclr_ptr ( m_color_lut . array_operator ( i ) ) ^ := c

            inc ( i )

        i := 1

        while i < m_color_profile . size do:
            end_ := uround ( color_point_ptr ( m_color_profile . array_operator ( i ) ) . offset * m_color_lut_size )

            ci . Construct ( @ color_point_ptr ( m_color_profile . array_operator ( i - 1 ) ) . color , @ color_point_ptr ( m_color_profile . array_operator ( i ) ) . color , end_ - start + 1 )

            while start < end_ do:
                aggclr_ptr ( m_color_lut . array_operator ( start ) ) ^ := ci . color

                ci . operator_inc

                inc ( start )

            inc ( i )

        c := color_point_ptr ( m_color_profile . last ) . color

        while end_ < m_color_lut . size do:
            aggclr_ptr ( m_color_lut . array_operator ( end_ ) ) ^ := c

            inc ( end_ )

{ SIZE }
function gradient_lut . size : unsigned:
    result := m_color_lut_size

{ ENTRY }
function gradient_lut . entry : unsigned:
    result := m_color_lut . m_entry_sz

{ ARRAY_OPERATOR }
function gradient_lut . array_operator ( i : unsigned ) : pointer:
    result := m_color_lut . array_operator ( i )

end.
