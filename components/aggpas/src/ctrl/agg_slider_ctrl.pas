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
// classes slider_ctrl_impl, slider_ctrl
//
// [Pascal Port History] -----------------------------------------------------
//
// 21.12.2005-Milano: Complete unit port
// 18.12.2005-Milano: Unit port establishment
//
{ agg_slider_ctrl.pas }
unit agg_slider_ctrl

interface

{$I agg_mode.inc }

uses SysUtils , agg_basics , agg_ctrl , agg_color , agg_ellipse , agg_path_storage , agg_conv_stroke , agg_gsv_text , agg_math , agg_math_stroke

{ TYPES DEFINITION }
type
    slider_ctrl_impl = object ( ctrl ):
        m_border_width , m_border_extra , m_text_thickness , m_value , m_preview_value , m_min , m_max : double

        m_num_steps : unsigned
        m_descending : boolean

        m_label : array [ 0 .. 63 ] of byte

        m_xs1 , m_ys1 , m_xs2 , m_ys2 , m_pdx : double

        m_mouse_move : boolean

        m_vx , m_vy : array [ 0 .. 31 ] of double

        m_ellipse : ellipse

        m_idx , m_vertex : unsigned

        m_text : gsv_text
        m_text_poly : conv_stroke
        m_storage : path_storage

        constructor Construct ( x1 , y1 , x2 , y2 : double ; flip_y : boolean = false )
        destructor Destruct; virtual;
        procedure border_width_ ( t : double ; extra : double = 0.0 )

        procedure range_ ( min , max : double )
        procedure num_steps_ ( num : unsigned )
        procedure label_ ( fmt : PChar )
        procedure text_thickness_ ( t : double )

        function _descending : boolean
        procedure descending_ ( v : boolean )

        function _value : double
        procedure value_ ( v : double )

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
        function normalize_value ( preview_value_flag : boolean ) : boolean

    slider_ctrl_ptr = ^ slider_ctrl
    slider_ctrl = object ( slider_ctrl_impl ):
        m_background_color , m_triangle_color , m_text_color , m_pointer_preview_color , m_pointer_color : aggclr

        m_colors : array [ 0 .. 5 ] of aggclr_ptr

        constructor Construct ( x1 , y1 , x2 , y2 : double ; flip_y : boolean = false )

        procedure background_color_ ( c : aggclr_ptr )
        procedure pointer_color_ ( c : aggclr_ptr )

        function _color ( i : unsigned ) : aggclr_ptr; virtual;

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor slider_ctrl_impl . Construct:
    inherited Construct ( x1 , y1 , x2 , y2 , flip_y )

    m_ellipse . Construct
    m_text . Construct
    m_text_poly . Construct ( @ m_text )
    m_storage . Construct

    m_border_width := 1.0
    m_border_extra := ( y2 - y1 ) / 2
    m_text_thickness := 1.0
    m_pdx := 0.0
    m_mouse_move := false
    m_value := 0.5
    m_preview_value := 0.5
    m_min := 0.0
    m_max := 1.0
    m_num_steps := 0
    m_descending := false

    m_label [ 0 ] := 0

    calc_box

{ DESTRUCT }
destructor slider_ctrl_impl . Destruct:
    m_storage . Destruct
    m_text_poly . Destruct
    m_text . Destruct

{ BORDER_WIDTH_ }
procedure slider_ctrl_impl . border_width_:
    m_border_width := t
    m_border_extra := extra

    calc_box

{ RANGE_ }
procedure slider_ctrl_impl . range_:
    m_min := min
    m_max := max

{ NUM_STEPS_ }
procedure slider_ctrl_impl . num_steps_:
    m_num_steps := num

{ LABEL_ }
procedure slider_ctrl_impl . label_:
    var
        len : unsigned

    m_label [ 0 ] := 0

    if fmt <> NIL then:
        len := StrLen ( fmt )

        if len > 63 then:
            len := 63

        move ( fmt ^ , m_label [ 0 ] , len )

        m_label [ len ] := 0

{ TEXT_THICKNESS_ }
procedure slider_ctrl_impl . text_thickness_:
    m_text_thickness := t

{ _DESCENDING }
function slider_ctrl_impl . _descending:
    result := m_descending

{ DESCENDING_ }
procedure slider_ctrl_impl . descending_:
    m_descending := v

{ _VALUE }
function slider_ctrl_impl . _value:
    result := m_value * ( m_max - m_min ) + m_min

{ VALUE_ }
procedure slider_ctrl_impl . value_:
    m_preview_value := ( v - m_min ) / ( m_max - m_min )

    if m_preview_value > 1.0 then:
        m_preview_value := 1.0

    if m_preview_value < 0.0 then:
        m_preview_value := 0.0

    normalize_value ( true )

{ IN_RECT }
function slider_ctrl_impl . in_rect:
    inverse_transform_xy ( @ x , @ y )

    result := ( x >= m_x1 ) and ( x <= m_x2 ) and ( y >= m_y1 ) and ( y <= m_y2 )

{ ON_MOUSE_BUTTON_DOWN }
function slider_ctrl_impl . on_mouse_button_down:
    var
        xp , yp : double

    inverse_transform_xy ( @ x , @ y )

    xp := m_xs1 + ( m_xs2 - m_xs1 ) * m_value
    yp := ( m_ys1 + m_ys2 ) / 2.0

    if calc_distance ( x , y , xp , yp ) <= m_y2 - m_y1 then:
        m_pdx := xp - x

        m_mouse_move := true

        result := true

    else:
        result := false

{ ON_MOUSE_BUTTON_UP }
function slider_ctrl_impl . on_mouse_button_up:
    m_mouse_move := false

    normalize_value ( true )

    result := true

{ ON_MOUSE_MOVE }
function slider_ctrl_impl . on_mouse_move:
    var
        xp : double

    inverse_transform_xy ( @ x , @ y )

    if not button_flag then:
        on_mouse_button_up ( x , y )

        result := false

        exit

    if m_mouse_move then:
        xp := x + m_pdx

        m_preview_value := ( xp - m_xs1 ) / ( m_xs2 - m_xs1 )

        if m_preview_value < 0.0 then:
            m_preview_value := 0.0

        if m_preview_value > 1.0 then:
            m_preview_value := 1.0

        result := true

    else:
        result := false

{ ON_ARROW_KEYS }
function slider_ctrl_impl . on_arrow_keys:
    var
        d : double

    d := 0.005

    if m_num_steps <> 0 then:
        d := 1.0 / m_num_steps

    if right or up then:
        m_preview_value := m_preview_value + d

        if m_preview_value > 1.0 then:
            m_preview_value := 1.0

        normalize_value ( true )

        result := true

        exit

    if left or down then:
        m_preview_value := m_preview_value - d

        if m_preview_value < 0.0 then:
            m_preview_value := 0.0

        normalize_value ( true )

        result := true

    else:
        result := false

{ NUM_PATHS }
function slider_ctrl_impl . num_paths:
    result := 6

{ REWIND }
procedure slider_ctrl_impl . rewind:
    var
        i : unsigned

        d , x : double

        buf : array [ 0 .. 255 ] of byte

    label
        _0

    m_idx := path_id

    case path_id of:
        0:
            // Background
            _0 : m_vertex := 0

            m_vx [ 0 ] := m_x1 - m_border_extra
            m_vy [ 0 ] := m_y1 - m_border_extra
            m_vx [ 1 ] := m_x2 + m_border_extra
            m_vy [ 1 ] := m_y1 - m_border_extra
            m_vx [ 2 ] := m_x2 + m_border_extra
            m_vy [ 2 ] := m_y2 + m_border_extra
            m_vx [ 3 ] := m_x1 - m_border_extra
            m_vy [ 3 ] := m_y2 + m_border_extra

        1:
            // Triangle
            m_vertex := 0

            if m_descending then:
                m_vx [ 0 ] := m_x1
                m_vy [ 0 ] := m_y1
                m_vx [ 1 ] := m_x2
                m_vy [ 1 ] := m_y1
                m_vx [ 2 ] := m_x1
                m_vy [ 2 ] := m_y2
                m_vx [ 3 ] := m_x1
                m_vy [ 3 ] := m_y1

            else:
                m_vx [ 0 ] := m_x1
                m_vy [ 0 ] := m_y1
                m_vx [ 1 ] := m_x2
                m_vy [ 1 ] := m_y1
                m_vx [ 2 ] := m_x2
                m_vy [ 2 ] := m_y2
                m_vx [ 3 ] := m_x1
                m_vy [ 3 ] := m_y1

        2:
            m_text . text_ ( @ m_label [ 0 ] )

            if m_label [ 0 ] <> 0 then:
                sprintf ( @ buf [ 0 ] , @ m_label [ 0 ] , _value )

                m_text . text_ ( @ buf [ 0 ] )

            m_text . start_point_ ( m_x1 , m_y1 )
            m_text . size_ ( ( m_y2 - m_y1 ) * 1.2 , m_y2 - m_y1 )

            m_text_poly . width_ ( m_text_thickness )
            m_text_poly . line_join_ ( round_join )
            m_text_poly . line_cap_ ( round_cap )

            m_text_poly . rewind ( 0 )

        3:
            // pointer preview
            m_ellipse . init ( m_xs1 + ( m_xs2 - m_xs1 ) * m_preview_value , ( m_ys1 + m_ys2 ) / 2.0 , m_y2 - m_y1 , m_y2 - m_y1 , 32 )

        4:
            // pointer
            normalize_value ( false )

            m_ellipse . init ( m_xs1 + ( m_xs2 - m_xs1 ) * m_value , ( m_ys1 + m_ys2 ) / 2.0 , m_y2 - m_y1 , m_y2 - m_y1 , 32 )

            m_ellipse . rewind ( 0 )

        5:
            m_storage . remove_all

            if m_num_steps <> 0 then:
                d := ( m_xs2 - m_xs1 ) / m_num_steps

                if d > 0.004 then:
                    d := 0.004

                for i := 0 to m_num_steps do:
                    x := m_xs1 + ( m_xs2 - m_xs1 ) * i / m_num_steps

                    m_storage . move_to ( x , m_y1 )

                    m_storage . line_to ( x - d * ( m_x2 - m_x1 ) , m_y1 - m_border_extra )
                    m_storage . line_to ( x + d * ( m_x2 - m_x1 ) , m_y1 - m_border_extra )

        else:
            goto _0

{ VERTEX }
function slider_ctrl_impl . vertex:
    var
        cmd : unsigned

    cmd := path_cmd_line_to

    case m_idx of:
        0:
            if m_vertex = 0 then:
                cmd := path_cmd_move_to

            if m_vertex >= 4 then:
                cmd := path_cmd_stop

            x ^ := m_vx [ m_vertex ]
            y ^ := m_vy [ m_vertex ]

            inc ( m_vertex )

        1:
            if m_vertex = 0 then:
                cmd := path_cmd_move_to

            if m_vertex >= 4 then:
                cmd := path_cmd_stop

            x ^ := m_vx [ m_vertex ]
            y ^ := m_vy [ m_vertex ]

            inc ( m_vertex )

        2:
            cmd := m_text_poly . vertex ( x , y )

        3 , 4:
            cmd := m_ellipse . vertex ( x , y )

        5:
            cmd := m_storage . vertex ( x , y )

        else:
            cmd := path_cmd_stop

    if not is_stop ( cmd ) then:
        transform_xy ( x , y )

    result := cmd

{ CALC_BOX }
procedure slider_ctrl_impl . calc_box:
    m_xs1 := m_x1 + m_border_width
    m_ys1 := m_y1 + m_border_width
    m_xs2 := m_x2 - m_border_width
    m_ys2 := m_y2 - m_border_width

{ NORMALIZE_VALUE }
function slider_ctrl_impl . normalize_value:
    var
        ret : boolean
        step : int

    ret := true

    if m_num_steps <> 0 then:
        step := trunc ( m_preview_value * m_num_steps + 0.5 )
        ret := m_value <> ( step / m_num_steps )

        m_value := step / m_num_steps

    else:
        m_value := m_preview_value

    if preview_value_flag then:
        m_preview_value := m_value

    result := ret

{ CONSTRUCT }
constructor slider_ctrl . Construct:
    inherited Construct ( x1 , y1 , x2 , y2 , flip_y )

    m_background_color . ConstrDbl ( 1.0 , 0.9 , 0.8 )
    m_triangle_color . ConstrDbl ( 0.7 , 0.6 , 0.6 )
    m_text_color . ConstrDbl ( 0.0 , 0.0 , 0.0 )
    m_pointer_preview_color . ConstrDbl ( 0.6 , 0.4 , 0.4 , 0.4 )
    m_pointer_color . ConstrDbl ( 0.8 , 0.0 , 0.0 , 0.6 )

    m_colors [ 0 ] := @ m_background_color
    m_colors [ 1 ] := @ m_triangle_color
    m_colors [ 2 ] := @ m_text_color
    m_colors [ 3 ] := @ m_pointer_preview_color
    m_colors [ 4 ] := @ m_pointer_color
    m_colors [ 5 ] := @ m_text_color

{ BACKGROUND_COLOR_ }
procedure slider_ctrl . background_color_:
    m_background_color := c ^

{ POINTER_COLOR_ }
procedure slider_ctrl . pointer_color_:
    m_pointer_color := c ^

{ _COLOR }
function slider_ctrl . _color:
    result := m_colors [ i ]

end.
