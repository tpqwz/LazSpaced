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
// 09.10.2006-Milano: Unit port establishment
//
{ agg_pixfmt_transposer.pas }
unit agg_pixfmt_transposer

interface

{$I agg_mode.inc }

uses agg_basics , agg_pixfmt , agg_color , agg_rendering_buffer

{ TYPES DEFINITION }
type
    pixel_formats_transposer_ptr = ^ pixel_formats_transposer
    pixel_formats_transposer = object ( pixel_formats ):
        private
        m_pixf : pixel_formats_ptr

        public
        constructor Construct ( src : pixel_formats_ptr )

        procedure attach ( src : pixel_formats_ptr )

        function _width : unsigned; virtual;
        function _height : unsigned; virtual;

    { GLOBAL VARIABLES & CONSTANTS }
    { GLOBAL PROCEDURES }
procedure pixfmt_transposer ( var pixf : pixel_formats_transposer ; src : pixel_formats_ptr )

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor pixel_formats_transposer . Construct:
    inherited Construct ( NIL )

    attach ( src )

{ ATTACH }
procedure pixel_formats_transposer . attach ( src : pixel_formats_ptr ):
    m_pixf := src
    m_rbuf := src . m_rbuf

    m_gamma := src . m_gamma
    m_apply := src . m_apply
    m_order := src . m_order

    m_comp_op := src . m_comp_op
    m_step := src . m_step
    m_offset := src . m_offset
    m_pix_width := src . m_pix_width

    blender := src . blender
    row := src . row

    copy_from := src . copy_from
    blend_from := src . blend_from

    for_each_pixel := src . for_each_pixel
    gamma_dir_apply := src . gamma_dir_apply
    gamma_inv_apply := src . gamma_inv_apply

{ _WIDTH }
function pixel_formats_transposer . _width : unsigned:
    result := m_pixf . _height

{ _HEIGHT }
function pixel_formats_transposer . _height : unsigned:
    result := m_pixf . _width

{ transposer_copy_pixel }
procedure transposer_copy_pixel ( this : pixel_formats_transposer_ptr ; x , y : int ; c : aggclr_ptr ):
    this . m_pixf . copy_pixel ( this . m_pixf , y , x , c )

{ transposer_blend_pixel }
procedure transposer_blend_pixel ( this : pixel_formats_transposer_ptr ; x , y : int ; c : aggclr_ptr ; cover : int8u ):
    this . m_pixf . blend_pixel ( this . m_pixf , y , x , c , cover )

{ transposer_pixel }
function transposer_pixel ( this : pixel_formats_transposer_ptr ; x , y : int ) : aggclr:
    result := this . m_pixf . pixel ( this . m_pixf , y , x )

{ transposer_copy_hline }
procedure transposer_copy_hline ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; c : aggclr_ptr ):
    this . m_pixf . copy_vline ( this . m_pixf , y , x , len , c )

{ transposer_copy_vline }
procedure transposer_copy_vline ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; c : aggclr_ptr ):
    this . m_pixf . copy_hline ( this . m_pixf , y , x , len , c )

{ transposer_blend_hline }
procedure transposer_blend_hline ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; c : aggclr_ptr ; cover : int8u ):
    this . m_pixf . blend_vline ( this . m_pixf , y , x , len , c , cover )

{ transposer_blend_vline }
procedure transposer_blend_vline ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; c : aggclr_ptr ; cover : int8u ):
    this . m_pixf . blend_hline ( this . m_pixf , y , x , len , c , cover )

{ transposer_blend_solid_hspan }
procedure transposer_blend_solid_hspan ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; c : aggclr_ptr ; covers : int8u_ptr ):
    this . m_pixf . blend_solid_vspan ( this . m_pixf , y , x , len , c , covers )

{ transposer_blend_solid_vspan }
procedure transposer_blend_solid_vspan ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; c : aggclr_ptr ; covers : int8u_ptr ):
    this . m_pixf . blend_solid_hspan ( this . m_pixf , y , x , len , c , covers )

{ transposer_copy_color_hspan }
procedure transposer_copy_color_hspan ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; colors : aggclr_ptr ):
    this . m_pixf . copy_color_vspan ( this . m_pixf , y , x , len , colors )

{ transposer_copy_color_vspan }
procedure transposer_copy_color_vspan ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; colors : aggclr_ptr ):
    this . m_pixf . copy_color_hspan ( this . m_pixf , y , x , len , colors )

{ transposer_blend_color_hspan }
procedure transposer_blend_color_hspan ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; colors : aggclr_ptr ; covers : int8u_ptr ; cover : int8u ):
    this . m_pixf . blend_color_vspan ( this . m_pixf , y , x , len , colors , covers , cover )

{ transposer_blend_color_vspan }
procedure transposer_blend_color_vspan ( this : pixel_formats_transposer_ptr ; x , y : int ; len : unsigned ; colors : aggclr_ptr ; covers : int8u_ptr ; cover : int8u ):
    this . m_pixf . blend_color_hspan ( this . m_pixf , y , x , len , colors , covers , cover )

{ PIXFMT_TRANSPOSER }
procedure pixfmt_transposer:
    pixf . Construct ( src )

    pixf . copy_pixel := @ transposer_copy_pixel
    pixf . blend_pixel := @ transposer_blend_pixel

    pixf . pixel := @ transposer_pixel

    pixf . copy_hline := @ transposer_copy_hline
    pixf . copy_vline := @ transposer_copy_vline

    pixf . blend_hline := @ transposer_blend_hline
    pixf . blend_vline := @ transposer_blend_vline

    pixf . blend_solid_hspan := @ transposer_blend_solid_hspan
    pixf . blend_solid_vspan := @ transposer_blend_solid_vspan

    pixf . copy_color_hspan := @ transposer_copy_color_hspan
    pixf . copy_color_vspan := @ transposer_copy_color_vspan

    pixf . blend_color_hspan := @ transposer_blend_color_hspan
    pixf . blend_color_vspan := @ transposer_blend_color_vspan

end.
