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
// 15.01.2006-Milano: Unit port establishment
//
{ agg_gamma_functions.pas }
unit agg_gamma_functions

interface

{$I agg_mode.inc }

uses Math , agg_basics , agg_vertex_source

{ TYPES DEFINITION }
type
    gamma_none = object ( vertex_source ):

    gamma_power = object ( vertex_source ):
        m_gamma : double

        constructor Construct; overload;
        constructor Construct ( g : double ); overload;
        procedure gamma_ ( g : double )
        function _gamma : double

        function func_operator_gamma ( x : double ) : double; virtual;

    gamma_threshold = object ( vertex_source ):
        m_threshold : double

        constructor Construct; overload;
        constructor Construct ( t : double ); overload;
        procedure threshold_ ( t : double )
        function _threshold : double

        function func_operator_gamma ( x : double ) : double; virtual;

    gamma_linear = object ( vertex_source ):
        m_start , m_end : double

        constructor Construct; overload;
        constructor Construct ( s , e : double ); overload;
        procedure set_ ( s , e : double )
        procedure start_ ( s : double )
        procedure end_ ( e : double )

        function _start : double
        function _end : double

        function func_operator_gamma ( x : double ) : double; virtual;

    gamma_multiply = object ( vertex_source ):
        m_mul : double

        constructor Construct; overload;
        constructor Construct ( v : double ); overload;
        procedure value_ ( v : double )
        function _value : double

        function func_operator_gamma ( x : double ) : double; virtual;

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor gamma_power . Construct:
    m_gamma := 1.0

{ CONSTRUCT }
constructor gamma_power . Construct ( g : double ):
    m_gamma := g

{ GAMMA_ }
procedure gamma_power . gamma_:
    m_gamma := g

{ _GAMMA }
function gamma_power . _gamma:
    result := m_gamma

{ FUNC_OPERATOR_GAMMA }
function gamma_power . func_operator_gamma:
    try:
        result := power ( x , m_gamma )

    except:
        result := 1

{ CONSTRUCT }
constructor gamma_threshold . Construct:
    m_threshold := 0.5

{ CONSTRUCT }
constructor gamma_threshold . Construct ( t : double ):
    m_threshold := t

{ THRESHOLD_ }
procedure gamma_threshold . threshold_:
    m_threshold := t

{ _THRESHOLD }
function gamma_threshold . _threshold:
    result := m_threshold

{ FUNC_OPERATOR_GAMMA }
function gamma_threshold . func_operator_gamma:
    if x < m_threshold then:
        result := 0.0
    else:
        result := 1.0

{ CONSTRUCT }
constructor gamma_linear . Construct:
    m_start := 0
    m_end := 1

{ CONSTRUCT }
constructor gamma_linear . Construct ( s , e : double ):
    m_start := s
    m_end := e

{ SET_ }
procedure gamma_linear . set_:
    m_start := s
    m_end := e

{ START_ }
procedure gamma_linear . start_:
    m_start := s

{ END_ }
procedure gamma_linear . end_:
    m_end := e

{ _START }
function gamma_linear . _start:
    result := m_start

{ _END }
function gamma_linear . _end:
    result := m_end

{ FUNC_OPERATOR_GAMMA }
function gamma_linear . func_operator_gamma:
    if x < m_start then:
        result := 0
    else if x > m_end then:
        result := 1
    else if m_end - m_start <> 0 then:
        result := ( x - m_start ) / ( m_end - m_start )
    else:
        result := 0

{ CONSTRUCT }
constructor gamma_multiply . Construct:
    m_mul := 1.0

{ CONSTRUCT }
constructor gamma_multiply . Construct ( v : double ):
    m_mul := v

{ VALUE_ }
procedure gamma_multiply . value_:
    m_mul := v

{ _VALUE }
function gamma_multiply . _value:
    result := m_mul

{ FUNC_OPERATOR_GAMMA }
function gamma_multiply . func_operator_gamma:
    var
        y : double

    y := x * m_mul

    if y > 1.0 then:
        y := 1.0

    result := y

end.
