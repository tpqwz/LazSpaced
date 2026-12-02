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
// Arc vertex generator
//
// [Pascal Port History] -----------------------------------------------------
//
// 17.01.2006-Milano: Unit port establishment
//
{ agg_arc.pas }
unit agg_arc

interface

{$I agg_mode.inc }

uses Math , agg_basics , agg_vertex_source

{ TYPES DEFINITION }
type
    arc = object ( vertex_source ):
        m_x , m_y , m_rx , m_ry , m_angle , m_start , m_end , m_scale , m_da : double

        m_ccw , m_initialized : boolean

        m_path_cmd : unsigned

        constructor Construct; overload;
        constructor Construct ( x , y , rx , ry , a1 , a2 : double ; ccw : boolean = true ); overload;
        procedure init ( x , y , rx , ry , a1 , a2 : double ; ccw : boolean = true )

        procedure approximation_scale_ ( s : double )
        function _approximation_scale : double

        procedure rewind ( path_id : unsigned ); virtual;
        function vertex ( x , y : double_ptr ) : unsigned; virtual;
        procedure normalize ( a1 , a2 : double ; ccw : boolean )

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor arc . Construct:
    m_x := 0
    m_y := 0
    m_rx := 0
    m_ry := 0
    m_angle := 0
    m_start := 0
    m_end := 0
    m_da := 0

    m_ccw := false
    m_path_cmd := 0

    m_scale := 1

    m_initialized := false

{ CONSTRUCT }
constructor arc . Construct ( x , y , rx , ry , a1 , a2 : double ; ccw : boolean = true ):
    Construct

    m_x := x
    m_y := y
    m_rx := rx
    m_ry := ry

    m_scale := 1

    normalize ( a1 , a2 , ccw )

{ INIT }
procedure arc . init:
    m_x := x
    m_y := y
    m_rx := rx
    m_ry := ry

    normalize ( a1 , a2 , ccw )

{ APPROXIMATION_SCALE_ }
procedure arc . approximation_scale_:
    m_scale := s

    if m_initialized then:
        normalize ( m_start , m_end , m_ccw )

{ _APPROXIMATION_SCALE }
function arc . _approximation_scale:
    result := m_scale

{ REWIND }
procedure arc . rewind:
    m_path_cmd := path_cmd_move_to
    m_angle := m_start

{ VERTEX }
function arc . vertex:
    var
        pf : unsigned
        sinangle , cosangle : Double

    if is_stop ( m_path_cmd ) then:
        result := path_cmd_stop
    else if ( m_angle < m_end - m_da / 4 ) <> m_ccw then:
        sincos ( m_end , sinangle , cosangle )
        x ^ := m_x + cosangle * m_rx
        y ^ := m_y + sinangle * m_ry

        m_path_cmd := path_cmd_stop

        result := path_cmd_line_to

    else:
        sincos ( m_angle , sinangle , cosangle )
        x ^ := m_x + cosangle * m_rx
        y ^ := m_y + sinangle * m_ry

        m_angle := m_angle + m_da

        pf := m_path_cmd
        m_path_cmd := path_cmd_line_to

        result := pf

{ NORMALIZE }
procedure arc . normalize:
    var
        ra : double

    ra := ( Abs ( m_rx ) + Abs ( m_ry ) ) / 2
    m_da := ArcCos ( ra / ( ra + 0.125 / m_scale ) ) * 2

    if ccw then:
        while a2 < a1 do:
            a2 := a2 + ( pi * 2.0 )
    else:
        while a1 < a2 do:
            a1 := a1 + ( pi * 2.0 )

        m_da := - m_da

    m_ccw := ccw
    m_start := a1
    m_end := a2

    m_initialized := true

end.
