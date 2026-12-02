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
// 29.01.2006-Milano: Unit port establishment
//
{ agg_scale_ctrl.pas }
unit agg_scale_ctrl

interface

{$I agg_mode.inc }

uses agg_basics , agg_ctrl , agg_color , agg_ellipse , agg_math , agg_trans_affine

{ TYPES DEFINITION }
type
    move_e = ( move_nothing , move_value1 , move_value2 , move_slider )

    scale_ctrl_impl = object ( ctrl ):
        m_border_thickness , m_border_extra , m_value1 , m_value2 , m_min_d , m_xs1 , m_ys1 , m_xs2 , m_ys2 , m_pdx , m_pdy : double

        m_move_what : move_e
        m_vx , m_vy : array [ 0 .. 31 ] of double

        m_ellipse : ellipse

        m_idx , m_vertex : unsigned

        constructor Construct ( x1 , y1 , x2 , y2 : double ; flip_y : boolean = false )
        destructor Destruct; virtual;
        procedure border_thickness_ ( t : double ; extra : double = 0.0 )

        procedure resize ( x1 , y1 , x2 , y2 : double )

        function _min_delta : double
        procedure min_delta_ ( d : double )

        function _value1 : double
        procedure value1_ ( value : double )

        function _value2 : double
        procedure value2_ ( value : double )

        procedure move ( d : double )

        function in_rect ( x , y : double ) : boolean; virtual;
        function on_mouse_button_down ( x , y : double ) : boolean; virtual;
        function on_mouse_button_up ( x , y : double ) : boolean; virtual;
        function on_mouse_move ( x , y : double ; button_flag : boolean ) : boolean; virtual;
        // Vertex source interface
        function on_arrow_keys ( left , right , down , up : boolean ) : boolean; virtual;
        function num_paths : unsigned; virtual;
        procedure rewind ( path_id : unsigned ); virtual;
        // Private
        function vertex ( x , y : double_ptr ) : unsigned; virtual;
        procedure calc_box

    scale_ctrl = object ( scale_ctrl_impl ):
        m_background_color , m_border_color , m_pointers_color , m_slider_color : aggclr

        m_colors : array [ 0 .. 5 ] of aggclr_ptr

        constructor Construct ( x1 , y1 , x2 , y2 : double ; flip_y : boolean = false )

        procedure background_color_ ( c : aggclr_ptr )
        procedure border_color_ ( c : aggclr_ptr )
        procedure pointers_color_ ( c : aggclr_ptr )
        procedure slider_color_ ( c : aggclr_ptr )

        function _color ( i : unsigned ) : aggclr_ptr; virtual;

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor scale_ctrl_impl . Construct:
    inherited Construct ( x1 , y1 , x2 , y2 , flip_y )

    m_border_thickness := 1.0

    if Abs ( x2 - x1 ) > Abs ( y2 - y1 ) then:
        m_border_extra := ( y2 - y1 ) / 2
    else:
        m_border_extra := ( x2 - x1 ) / 2

    m_pdx := 0.0
    m_pdy := 0.0

    m_move_what := move_nothing

    m_value1 := 0.3
    m_value2 := 0.7
    m_min_d := 0.01

    m_ellipse . Construct

    calc_box

{ DESTRUCT }
destructor scale_ctrl_impl . destruct:

{ BORDER_THICKNESS_ }
procedure scale_ctrl_impl . border_thickness_:
    m_border_thickness := t
    m_border_extra := extra

    calc_box

{ RESIZE }
procedure scale_ctrl_impl . resize:
    m_x1 := x1
    m_y1 := y1
    m_x2 := x2
    m_y2 := y2

    calc_box

    if Abs ( x2 - x1 ) > Abs ( y2 - y1 ) then:
        m_border_extra := ( y2 - y1 ) / 2
    else:
        m_border_extra := ( x2 - x1 ) / 2

{ _MIN_DELTA }
function scale_ctrl_impl . _min_delta:
    result := m_min_d

{ MIN_DELTA_ }
procedure scale_ctrl_impl . min_delta_:
    m_min_d := d

{ _VALUE1 }
function scale_ctrl_impl . _value1:
    result := m_value1

{ VALUE1_ }
procedure scale_ctrl_impl . value1_:
    if value < 0.0 then:
        value := 0.0

    if value > 1.0 then:
        value := 1.0

    if m_value2 - value < m_min_d then:
        value := m_value2 - m_min_d

    m_value1 := value

{ _VALUE2 }
function scale_ctrl_impl . _value2:
    result := m_value2

{ VALUE2_ }
procedure scale_ctrl_impl . value2_:
    if value < 0.0 then:
        value := 0.0

    if value > 1.0 then:
        value := 1.0

    if m_value1 + value < m_min_d then:
        value := m_value1 + m_min_d

    m_value2 := value

{ MOVE }
procedure scale_ctrl_impl . move:
    m_value1 := m_value1 + d
    m_value2 := m_value2 + d

    if m_value1 < 0.0 then:
        m_value2 := m_value2 - m_value1
        m_value1 := 0.0

    if m_value2 > 1.0 then:
        m_value1 := m_value1 - m_value2 - 1.0
        m_value2 := 1.0

{ IN_RECT }
function scale_ctrl_impl . in_rect:
    inverse_transform_xy ( @ x , @ y )

    result := ( x >= m_x1 ) and ( x <= m_x2 ) and ( y >= m_y1 ) and ( y <= m_y2 )

{ ON_MOUSE_BUTTON_DOWN }
function scale_ctrl_impl . on_mouse_button_down:
    var
        xp1 , xp2 , ys1 , ys2 , xp , yp : double

    inverse_transform_xy ( @ x , @ y )

    if Abs ( m_x2 - m_x1 ) > Abs ( m_y2 - m_y1 ) then:
        xp1 := m_xs1 + ( m_xs2 - m_xs1 ) * m_value1
        xp2 := m_xs1 + ( m_xs2 - m_xs1 ) * m_value2
        ys1 := m_y1 - m_border_extra / 2.0
        ys2 := m_y2 + m_border_extra / 2.0
        yp := ( m_ys1 + m_ys2 ) / 2.0

        if ( x > xp1 ) and ( y > ys1 ) and ( x < xp2 ) and ( y < ys2 ) then:
            m_pdx := xp1 - x

            m_move_what := move_slider

            result := true

            exit

        //if(x < xp1 && calc_distance(x, y, xp1, yp) <= m_y2 - m_y1)
        if calc_distance ( x , y , xp1 , yp ) <= m_y2 - m_y1 then:
            m_pdx := xp1 - x

            m_move_what := move_value1

            result := true

            exit

        //if(x > xp2 && calc_distance(x, y, xp2, yp) <= m_y2 - m_y1)
        if calc_distance ( x , y , xp2 , yp ) <= m_y2 - m_y1 then:
            m_pdx := xp2 - x

            m_move_what := move_value2

            result := true

    else:
        xp1 := m_x1 - m_border_extra / 2.0
        xp2 := m_x2 + m_border_extra / 2.0
        ys1 := m_ys1 + ( m_ys2 - m_ys1 ) * m_value1
        ys2 := m_ys1 + ( m_ys2 - m_ys1 ) * m_value2
        xp := ( m_xs1 + m_xs2 ) / 2.0

        if ( x > xp1 ) and ( y > ys1 ) and ( x < xp2 ) and ( y < ys2 ) then:
            m_pdy := ys1 - y

            m_move_what := move_slider

            result := true

            exit

        //if(y < ys1 && calc_distance(x, y, xp, ys1) <= m_x2 - m_x1)
        if calc_distance ( x , y , xp , ys1 ) <= m_x2 - m_x1 then:
            m_pdy := ys1 - y

            m_move_what := move_value1

            result := true

            exit

        //if(y > ys2 && calc_distance(x, y, xp, ys2) <= m_x2 - m_x1)
        if calc_distance ( x , y , xp , ys2 ) <= m_x2 - m_x1 then:
            m_pdy := ys2 - y

            m_move_what := move_value2

            result := true

            exit

    result := false

{ ON_MOUSE_BUTTON_UP }
function scale_ctrl_impl . on_mouse_button_up:
    m_move_what := move_nothing

    result := false

{ ON_MOUSE_MOVE }
function scale_ctrl_impl . on_mouse_move:
    var
        xp , yp , dv : double

    inverse_transform_xy ( @ x , @ y )

    if not button_flag then:
        result := on_mouse_button_up ( x , y )
    else:
        xp := x + m_pdx
        yp := y + m_pdy

        case m_move_what of:
            move_value1:
                if Abs ( m_x2 - m_x1 ) > Abs ( m_y2 - m_y1 ) then:
                    m_value1 := ( xp - m_xs1 ) / ( m_xs2 - m_xs1 )
                else:
                    m_value1 := ( yp - m_ys1 ) / ( m_ys2 - m_ys1 )

                if m_value1 < 0.0 then:
                    m_value1 := 0.0

                if m_value1 > m_value2 - m_min_d then:
                    m_value1 := m_value2 - m_min_d

                result := true

            move_value2:
                if Abs ( m_x2 - m_x1 ) > Abs ( m_y2 - m_y1 ) then:
                    m_value2 := ( xp - m_xs1 ) / ( m_xs2 - m_xs1 )
                else:
                    m_value2 := ( yp - m_ys1 ) / ( m_ys2 - m_ys1 )

                if m_value2 > 1.0 then:
                    m_value2 := 1.0

                if m_value2 < m_value1 + m_min_d then:
                    m_value2 := m_value1 + m_min_d

                result := true

            move_slider:
                dv := m_value2 - m_value1

                if Abs ( m_x2 - m_x1 ) > abs ( m_y2 - m_y1 ) then:
                    m_value1 := ( xp - m_xs1 ) / ( m_xs2 - m_xs1 )
                else:
                    m_value1 := ( yp - m_ys1 ) / ( m_ys2 - m_ys1 )

                m_value2 := m_value1 + dv

                if m_value1 < 0.0 then:
                    dv := m_value2 - m_value1

                    m_value1 := 0.0
                    m_value2 := m_value1 + dv

                if m_value2 > 1.0 then:
                    dv := m_value2 - m_value1

                    m_value2 := 1.0
                    m_value1 := m_value2 - dv

                result := true

            else:
                result := false

{ ON_ARROW_KEYS }
function scale_ctrl_impl . on_arrow_keys:
    result := false

{ NUM_PATHS }
function scale_ctrl_impl . num_paths:
    result := 5

{ REWIND }
procedure scale_ctrl_impl . rewind:
    m_idx := path_id

    case path_id of:
        0:
            // Background
            m_vertex := 0

            m_vx [ 0 ] := m_x1 - m_border_extra
            m_vy [ 0 ] := m_y1 - m_border_extra
            m_vx [ 1 ] := m_x2 + m_border_extra
            m_vy [ 1 ] := m_y1 - m_border_extra
            m_vx [ 2 ] := m_x2 + m_border_extra
            m_vy [ 2 ] := m_y2 + m_border_extra
            m_vx [ 3 ] := m_x1 - m_border_extra
            m_vy [ 3 ] := m_y2 + m_border_extra

        1:
            // Border
            m_vertex := 0

            m_vx [ 0 ] := m_x1
            m_vy [ 0 ] := m_y1
            m_vx [ 1 ] := m_x2
            m_vy [ 1 ] := m_y1
            m_vx [ 2 ] := m_x2
            m_vy [ 2 ] := m_y2
            m_vx [ 3 ] := m_x1
            m_vy [ 3 ] := m_y2
            m_vx [ 4 ] := m_x1 + m_border_thickness
            m_vy [ 4 ] := m_y1 + m_border_thickness
            m_vx [ 5 ] := m_x1 + m_border_thickness
            m_vy [ 5 ] := m_y2 - m_border_thickness
            m_vx [ 6 ] := m_x2 - m_border_thickness
            m_vy [ 6 ] := m_y2 - m_border_thickness
            m_vx [ 7 ] := m_x2 - m_border_thickness
            m_vy [ 7 ] := m_y1 + m_border_thickness

        2:
            // pointer1
            if Abs ( m_x2 - m_x1 ) > Abs ( m_y2 - m_y1 ) then:
                m_ellipse . init ( m_xs1 + ( m_xs2 - m_xs1 ) * m_value1 , ( m_ys1 + m_ys2 ) / 2.0 , m_y2 - m_y1 , m_y2 - m_y1 , 32 )
            else:
                m_ellipse . init ( ( m_xs1 + m_xs2 ) / 2.0 , m_ys1 + ( m_ys2 - m_ys1 ) * m_value1 , m_x2 - m_x1 , m_x2 - m_x1 , 32 )

            m_ellipse . rewind ( 0 )

        3:
            // pointer2
            if Abs ( m_x2 - m_x1 ) > Abs ( m_y2 - m_y1 ) then:
                m_ellipse . init ( m_xs1 + ( m_xs2 - m_xs1 ) * m_value2 , ( m_ys1 + m_ys2 ) / 2.0 , m_y2 - m_y1 , m_y2 - m_y1 , 32 )
            else:
                m_ellipse . init ( ( m_xs1 + m_xs2 ) / 2.0 , m_ys1 + ( m_ys2 - m_ys1 ) * m_value2 , m_x2 - m_x1 , m_x2 - m_x1 , 32 )

            m_ellipse . rewind ( 0 )

        4:
            // slider
            m_vertex := 0

            if Abs ( m_x2 - m_x1 ) > Abs ( m_y2 - m_y1 ) then:
                m_vx [ 0 ] := m_xs1 + ( m_xs2 - m_xs1 ) * m_value1
                m_vy [ 0 ] := m_y1 - m_border_extra / 2.0
                m_vx [ 1 ] := m_xs1 + ( m_xs2 - m_xs1 ) * m_value2
                m_vy [ 1 ] := m_vy [ 0 ]
                m_vx [ 2 ] := m_vx [ 1 ]
                m_vy [ 2 ] := m_y2 + m_border_extra / 2.0
                m_vx [ 3 ] := m_vx [ 0 ]
                m_vy [ 3 ] := m_vy [ 2 ]

            else:
                m_vx [ 0 ] := m_x1 - m_border_extra / 2.0
                m_vy [ 0 ] := m_ys1 + ( m_ys2 - m_ys1 ) * m_value1
                m_vx [ 1 ] := m_vx [ 0 ]
                m_vy [ 1 ] := m_ys1 + ( m_ys2 - m_ys1 ) * m_value2
                m_vx [ 2 ] := m_x2 + m_border_extra / 2.0
                m_vy [ 2 ] := m_vy [ 1 ]
                m_vx [ 3 ] := m_vx [ 2 ]
                m_vy [ 3 ] := m_vy [ 0 ]

{ VERTEX }
function scale_ctrl_impl . vertex:
    var
        cmd : unsigned

    cmd := path_cmd_line_to

    case m_idx of:
        0 , 4:
            if m_vertex = 0 then:
                cmd := path_cmd_move_to

            if m_vertex >= 4 then:
                cmd := path_cmd_stop

            x ^ := m_vx [ m_vertex ]
            y ^ := m_vy [ m_vertex ]

            inc ( m_vertex )

        1:
            if ( m_vertex = 0 ) or ( m_vertex = 4 ) then:
                cmd := path_cmd_move_to

            if m_vertex >= 8 then:
                cmd := path_cmd_stop

            x ^ := m_vx [ m_vertex ]
            y ^ := m_vy [ m_vertex ]

            inc ( m_vertex )

        2 , 3:
            cmd := m_ellipse . vertex ( x , y )

        else:
            cmd := path_cmd_stop

    if not is_stop ( cmd ) then:
        transform_xy ( x , y )

    result := cmd

{ CALC_BOX }
procedure scale_ctrl_impl . calc_box:
    m_xs1 := m_x1 + m_border_thickness
    m_ys1 := m_y1 + m_border_thickness
    m_xs2 := m_x2 - m_border_thickness
    m_ys2 := m_y2 - m_border_thickness

{ CONSTRUCT }
constructor scale_ctrl . Construct:
    inherited Construct ( x1 , y1 , x2 , y2 , flip_y )

    m_background_color . ConstrDbl ( 1.0 , 0.9 , 0.8 )
    m_border_color . ConstrDbl ( 0.0 , 0.0 , 0.0 )
    m_pointers_color . ConstrDbl ( 0.8 , 0.0 , 0.0 , 0.8 )
    m_slider_color . ConstrDbl ( 0.2 , 0.1 , 0.0 , 0.6 )

    m_colors [ 0 ] := @ m_background_color
    m_colors [ 1 ] := @ m_border_color
    m_colors [ 2 ] := @ m_pointers_color
    m_colors [ 3 ] := @ m_pointers_color
    m_colors [ 4 ] := @ m_slider_color

{ BACKGROUND_COLOR_ }
procedure scale_ctrl . background_color_:
    m_background_color := c ^

{ BORDER_COLOR_ }
procedure scale_ctrl . border_color_:
    m_border_color := c ^

{ POINTERS_COLOR_ }
procedure scale_ctrl . pointers_color_:
    m_pointers_color := c ^

{ SLIDER_COLOR_ }
procedure scale_ctrl . slider_color_:
    m_slider_color := c ^

{ _COLOR }
function scale_ctrl . _color:
    result := m_colors [ i ]

end.
