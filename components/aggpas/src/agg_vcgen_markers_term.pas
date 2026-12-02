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
// Terminal markers generator (arrowhead/arrowtail)
//
// [Pascal Port History] -----------------------------------------------------
//
// 24.02.2006-Milano: Unit port establishment
//
{ agg_vcgen_markers_term.pas }
unit agg_vcgen_markers_term

interface

{$I agg_mode.inc }

uses agg_basics , agg_array , agg_vertex_source , agg_vertex_sequence

{ TYPES DEFINITION }
type
    coord_type_ptr = ^ coord_type
    coord_type = object:
        x , y : double

        constructor Construct; overload;
        constructor Construct ( x_ , y_ : double ); overload;

    vcgen_markers_term = object ( vertex_source ):
        m_markers : pod_deque
        m_curr_id , m_curr_idx : unsigned

        constructor Construct
        // Vertex Generator Interface
        destructor Destruct; virtual;
        procedure remove_all; virtual;
        // Vertex Source Interface
        procedure add_vertex ( x , y : double ; cmd : unsigned ); virtual;
        procedure rewind ( path_id : unsigned ); virtual;
        function vertex ( x , y : double_ptr ) : unsigned; virtual;

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor coord_type . Construct:
    x := 0
    y := 0

{ CONSTRUCT }
constructor coord_type . Construct ( x_ , y_ : double ):
    x := x_
    y := y_

{ CONSTRUCT }
constructor vcgen_markers_term . Construct:
    m_markers . Construct ( sizeof ( coord_type ) , 6 )

    m_curr_id := 0
    m_curr_idx := 0

{ DESTRUCT }
destructor vcgen_markers_term . Destruct:
    m_markers . Destruct

{ REMOVE_ALL }
procedure vcgen_markers_term . remove_all:
    m_markers . remove_all

{ ADD_VERTEX }
procedure vcgen_markers_term . add_vertex:
    var
        ct : coord_type

    if is_move_to ( cmd ) then:
        if m_markers . size and 1 <> 0 then:
            // Initial state, the first coordinate was added.
            // If two of more calls of start_vertex() occur
            // we just modify the last one.
            ct . Construct ( x , y )
            m_markers . modify_last ( @ ct )

        else:
            ct . Construct ( x , y )
            m_markers . add ( @ ct )

    else if is_vertex ( cmd ) then:
        if m_markers . size and 1 <> 0 then:
            // Initial state, the first coordinate was added.
            // Add three more points, 0,1,1,0
            ct . Construct ( x , y )
            m_markers . add ( @ ct )
            m_markers . add ( m_markers . array_operator ( m_markers . size - 1 ) )
            m_markers . add ( m_markers . array_operator ( m_markers . size - 3 ) )

        else if m_markers . size <> 0 then:
            // Replace two last points: 0,1,1,0 -> 0,1,2,1
            ct . Construct ( x , y )

            move ( m_markers . array_operator ( m_markers . size - 2 ) ^ , m_markers . array_operator ( m_markers . size - 1 ) ^ , sizeof ( coord_type ) )

            move ( ct , m_markers . array_operator ( m_markers . size - 2 ) ^ , sizeof ( coord_type ) )

{ REWIND }
procedure vcgen_markers_term . rewind:
    m_curr_id := path_id * 2
    m_curr_idx := m_curr_id

{ VERTEX }
function vcgen_markers_term . vertex:
    var
        c : coord_type_ptr

    if ( m_curr_id > 2 ) or ( m_curr_idx >= m_markers . size ) then:
        result := path_cmd_stop

        exit

    c := m_markers . array_operator ( m_curr_idx )

    x ^ := c . x
    y ^ := c . y

    if m_curr_idx and 1 <> 0 then:
        inc ( m_curr_idx , 3 )

        result := path_cmd_line_to

        exit

    inc ( m_curr_idx )

    result := path_cmd_move_to

end.
