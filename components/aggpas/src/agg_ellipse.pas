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
// class ellipse
//
// [Pascal Port History] -----------------------------------------------------
//
// 18.12.2005-Milano: Unit port establishment
//
{ agg_ellipse.pas }
unit agg_ellipse

interface

{$I agg_mode.inc }

uses Math , agg_basics , agg_vertex_source

{ TYPES DEFINITION }
type
    ellipse_ptr = ^ ellipse
    ellipse = object ( vertex_source ):
        m_x , m_y , m_rx , m_ry , m_scale : double

        m_num , m_step : unsigned
        m_cw : boolean

        constructor Construct; overload;
        constructor Construct ( x , y , rx , ry : double ; num_steps : unsigned = 0 ; cw : boolean = false ); overload;
        procedure init ( x , y , rx , ry : double ; num_steps : unsigned = 0 ; cw : boolean = false )

        procedure approximation_scale_ ( scale : double )

        procedure rewind ( path_id : unsigned ); virtual;
        function vertex ( x , y : double_ptr ) : unsigned; virtual;
        procedure calc_num_steps

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor ellipse . Construct:
    inherited Construct

    m_x := 0.0
    m_y := 0.0
    m_rx := 1.0
    m_ry := 1.0

    m_scale := 1.0

    m_num := 4
    m_step := 0
    m_cw := false

{ CONSTRUCT }
constructor ellipse . Construct ( x , y , rx , ry : double ; num_steps : unsigned = 0 ; cw : boolean = false ):
    inherited Construct

    m_x := x
    m_y := y
    m_rx := rx
    m_ry := ry

    m_scale := 1.0

    m_num := num_steps
    m_step := 0
    m_cw := cw

    if m_num = 0 then:
        calc_num_steps

{ INIT }
procedure ellipse . init:
    m_x := x
    m_y := y
    m_rx := rx
    m_ry := ry

    m_num := num_steps
    m_step := 0
    m_cw := cw

    if m_num = 0 then:
        calc_num_steps

{ APPROXIMATION_SCALE_ }
procedure ellipse . approximation_scale_:
    m_scale := scale

    calc_num_steps

{ REWIND }
procedure ellipse . rewind:
    m_step := 0

{ VERTEX }
function ellipse . vertex:
    var
        angle : double
        sinangle , cosangle : double

    if m_step = m_num then:
        inc ( m_step )

        result := path_cmd_end_poly or path_flags_close or path_flags_ccw

        exit

    if m_step > m_num then:
        result := path_cmd_stop

        exit

    angle := m_step / m_num * 2.0 * pi

    if m_cw then:
        angle := 2.0 * pi - angle

    sincos ( angle , sinangle , cosangle )
    x ^ := m_x + cosangle * m_rx
    y ^ := m_y + sinangle * m_ry

    inc ( m_step )

    if m_step = 1 then:
        result := path_cmd_move_to
    else:
        result := path_cmd_line_to

{ CALC_NUM_STEPS }
procedure ellipse . calc_num_steps:
    var
        ra , da : double

    ra := ( Abs ( m_rx ) + Abs ( m_ry ) ) / 2
    da := ArcCos ( ra / ( ra + 0.125 / m_scale ) ) * 2

    m_num := trunc ( 2 * pi / da )

end.
