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
// 20.01.2006-Milano: Unit port establishment
//
{ agg_clip_liang_barsky.pas }
unit agg_clip_liang_barsky

interface

{$I agg_mode.inc }

uses agg_basics

{ GLOBAL PROCEDURES }
function clipping_flags_int ( x , y : int ; clip_box : rect_ptr ) : unsigned
function clipping_flags_dbl ( x , y : double ; clip_box : rect_d_ptr ) : unsigned

function clipping_flags_x_int ( x : int ; clip_box : rect_ptr ) : unsigned
function clipping_flags_x_dbl ( x : double ; clip_box : rect_d_ptr ) : unsigned

function clipping_flags_y_int ( y : int ; clip_box : rect_ptr ) : unsigned
function clipping_flags_y_dbl ( y : double ; clip_box : rect_d_ptr ) : unsigned

function clip_liang_barsky_int ( x1 , y1 , x2 , y2 : int ; clip_box : rect_ptr ; x , y : int_ptr ) : unsigned
function clip_liang_barsky_d ( x1 , y1 , x2 , y2 : double ; clip_box : rect_d_ptr ; x , y : double_ptr ) : unsigned

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CLIPPING_FLAGS_INT }
//
// Determine the clipping code of the vertex according to the
// Cyrus-Beck line clipping algorithm
//
//        |        |
//  0110  |  0010  | 0011
//        |        |
// -------+--------+-------- clip_box.y2
//        |        |
//  0100  |  0000  | 0001
//        |        |
// -------+--------+-------- clip_box.y1
//        |        |
//  1100  |  1000  | 1001
//        |        |
//  clip_box.x1  clip_box.x2
//
//
function clipping_flags_int:
    result := unsigned ( x > clip_box . x2 ) or ( unsigned ( y > clip_box . y2 ) shl 1 ) or ( unsigned ( x < clip_box . x1 ) shl 2 ) or ( unsigned ( y < clip_box . y1 ) shl 3 )

{ CLIPPING_FLAGS_DBL }
function clipping_flags_dbl ( x , y : double ; clip_box : rect_d_ptr ) : unsigned:
    result := unsigned ( x > clip_box . x2 ) or ( unsigned ( y > clip_box . y2 ) shl 1 ) or ( unsigned ( x < clip_box . x1 ) shl 2 ) or ( unsigned ( y < clip_box . y1 ) shl 3 )

{ CLIPPING_FLAGS_X_INT }
function clipping_flags_x_int ( x : int ; clip_box : rect_ptr ) : unsigned:
    result := unsigned ( x > clip_box . x2 ) or ( unsigned ( x < clip_box . x1 ) shl 2 )

{ CLIPPING_FLAGS_X_DBL }
function clipping_flags_x_dbl ( x : double ; clip_box : rect_d_ptr ) : unsigned:
    result := unsigned ( x > clip_box . x2 ) or ( unsigned ( x < clip_box . x1 ) shl 2 )

{ CLIPPING_FLAGS_Y_INT }
function clipping_flags_y_int ( y : int ; clip_box : rect_ptr ) : unsigned:
    result := ( unsigned ( y > clip_box . y2 ) shl 1 ) or ( unsigned ( y < clip_box . y1 ) shl 3 )

{ CLIPPING_FLAGS_Y_DBL }
function clipping_flags_y_dbl ( y : double ; clip_box : rect_d_ptr ) : unsigned:
    result := ( unsigned ( y > clip_box . y2 ) shl 1 ) or ( unsigned ( y < clip_box . y1 ) shl 3 )

{ CLIP_LIANG_BARSKY_INT }
function clip_liang_barsky_int:
    const
        nearzero = 1e-30

    var
        deltax , deltay , xin , xout , yin , yout , tinx , tiny , toutx , touty , tin1 , tin2 , tout1 : double

        np : unsigned

    deltax := x2 - x1
    deltay := y2 - y1

    np := 0

    // bump off of the vertical
    if deltax = 0.0 then:
        if x1 > clip_box . x1 then:
            deltax := - nearzero
        else:
            deltax := nearzero

    // bump off of the horizontal
    if deltay = 0.0 then:
        if y1 > clip_box . y1 then:
            deltay := - nearzero
        else:
            deltay := nearzero

    if deltax > 0.0 then:
        // points to right
        xin := clip_box . x1
        xout := clip_box . x2

    else:
        xin := clip_box . x2
        xout := clip_box . x1

    if deltay > 0.0 then:
        // points up
        yin := clip_box . y1
        yout := clip_box . y2

    else:
        yin := clip_box . y2
        yout := clip_box . y1

    tinx := ( xin - x1 ) / deltax
    tiny := ( yin - y1 ) / deltay

    if tinx < tiny then:
        // hits x first
        tin1 := tinx
        tin2 := tiny

    else:
        // hits y first
        tin1 := tiny
        tin2 := tinx

    if tin1 <= 1.0 then:
        if 0.0 < tin1 then:
            x ^ := trunc ( xin )
            y ^ := trunc ( yin )

            inc ( ptrcomp ( x ) , sizeof ( int ) )
            inc ( ptrcomp ( y ) , sizeof ( int ) )
            inc ( np )

        if tin2 <= 1.0 then:
            toutx := ( xout - x1 ) / deltax
            touty := ( yout - y1 ) / deltay

            if toutx < touty then:
                tout1 := toutx
            else:
                tout1 := touty

            if ( tin2 > 0.0 ) or ( tout1 > 0.0 ) then:
                if tin2 <= tout1 then:
                    if tin2 > 0.0 then:
                        if tinx > tiny then:
                            x ^ := trunc ( xin )
                            y ^ := trunc ( y1 + tinx * deltay )

                        else:
                            x ^ := trunc ( x1 + tiny * deltax )
                            y ^ := trunc ( yin )

                        inc ( ptrcomp ( x ) , sizeof ( int ) )
                        inc ( ptrcomp ( y ) , sizeof ( int ) )
                        inc ( np )

                    if tout1 < 1.0 then:
                        if toutx < touty then:
                            x ^ := trunc ( xout )
                            y ^ := trunc ( y1 + toutx * deltay )

                        else:
                            x ^ := trunc ( x1 + touty * deltax )
                            y ^ := trunc ( yout )

                    else:
                        x ^ := x2
                        y ^ := y2

                    inc ( ptrcomp ( x ) , sizeof ( int ) )
                    inc ( ptrcomp ( y ) , sizeof ( int ) )
                    inc ( np )

                else:
                    if tinx > tiny then:
                        x ^ := trunc ( xin )
                        y ^ := trunc ( yout )

                    else:
                        x ^ := trunc ( xout )
                        y ^ := trunc ( yin )

                    inc ( ptrcomp ( x ) , sizeof ( int ) )
                    inc ( ptrcomp ( y ) , sizeof ( int ) )
                    inc ( np )

    result := np

{ CLIP_LIANG_BARSKY_D }
function clip_liang_barsky_d:
    const
        nearzero = 1e-30

    var
        deltax , deltay , xin , xout , yin , yout , tinx , tiny , toutx , touty , tin1 , tin2 , tout1 : double

        np : unsigned

    deltax := x2 - x1
    deltay := y2 - y1

    np := 0

    // bump off of the vertical
    if deltax = 0.0 then:
        if x1 > clip_box . x1 then:
            deltax := - nearzero
        else:
            deltax := nearzero

    // bump off of the horizontal
    if deltay = 0.0 then:
        if y1 > clip_box . y1 then:
            deltay := - nearzero
        else:
            deltay := nearzero

    if deltax > 0.0 then:
        // points to right
        xin := clip_box . x1
        xout := clip_box . x2

    else:
        xin := clip_box . x2
        xout := clip_box . x1

    if deltay > 0.0 then:
        // points up
        yin := clip_box . y1
        yout := clip_box . y2

    else:
        yin := clip_box . y2
        yout := clip_box . y1

    tinx := ( xin - x1 ) / deltax
    tiny := ( yin - y1 ) / deltay

    if tinx < tiny then:
        // hits x first
        tin1 := tinx
        tin2 := tiny

    else:
        // hits y first
        tin1 := tiny
        tin2 := tinx

    if tin1 <= 1.0 then:
        if 0.0 < tin1 then:
            x ^ := xin
            y ^ := yin

            inc ( ptrcomp ( x ) , sizeof ( int ) )
            inc ( ptrcomp ( y ) , sizeof ( int ) )
            inc ( np )

        if tin2 <= 1.0 then:
            toutx := ( xout - x1 ) / deltax
            touty := ( yout - y1 ) / deltay

            if toutx < touty then:
                tout1 := toutx
            else:
                tout1 := touty

            if ( tin2 > 0.0 ) or ( tout1 > 0.0 ) then:
                if tin2 <= tout1 then:
                    if tin2 > 0.0 then:
                        if tinx > tiny then:
                            x ^ := xin
                            y ^ := y1 + tinx * deltay

                        else:
                            x ^ := x1 + tiny * deltax
                            y ^ := yin

                        inc ( ptrcomp ( x ) , sizeof ( int ) )
                        inc ( ptrcomp ( y ) , sizeof ( int ) )
                        inc ( np )

                    if tout1 < 1.0 then:
                        if toutx < touty then:
                            x ^ := xout
                            y ^ := y1 + toutx * deltay

                        else:
                            x ^ := x1 + touty * deltax
                            y ^ := yout

                    else:
                        x ^ := x2
                        y ^ := y2

                    inc ( ptrcomp ( x ) , sizeof ( int ) )
                    inc ( ptrcomp ( y ) , sizeof ( int ) )
                    inc ( np )

                else:
                    if tinx > tiny then:
                        x ^ := xin
                        y ^ := yout

                    else:
                        x ^ := xout
                        y ^ := yin

                    inc ( ptrcomp ( x ) , sizeof ( int ) )
                    inc ( ptrcomp ( y ) , sizeof ( int ) )
                    inc ( np )

    result := np

end.
