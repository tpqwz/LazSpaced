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
// conv_dash
//
// [Pascal Port History] -----------------------------------------------------
//
// 26.01.2006-Milano: Unit port establishment
//
{ agg_conv_dash.pas }
unit agg_conv_dash

interface

{$I agg_mode.inc }

uses agg_basics , agg_vertex_source , agg_conv_adaptor_vcgen , agg_vcgen_dash

{ TYPES DEFINITION }
type
    conv_dash = object ( conv_adaptor_vcgen ):
        the_generator : vcgen_dash

        constructor Construct ( vs : vertex_source_ptr )
        destructor Destruct; virtual;
        procedure remove_all_dashes
        procedure add_dash ( dash_len , gap_len : double )
        procedure dash_start ( ds : double )

        procedure shorten_ ( s : double )
        function _shorten : double

    { GLOBAL PROCEDURES }

implementation
{ LOCAL VARIABLES & CONSTANTS }
{ UNIT IMPLEMENTATION }
{ CONSTRUCT }
constructor conv_dash . Construct:
    the_generator . Construct

    inherited Construct ( vs , @ the_generator )

{ DESTRUCT }
destructor conv_dash . Destruct:
    inherited Destruct

    the_generator . Destruct

{ REMOVE_ALL_DASHES }
procedure conv_dash . remove_all_dashes:
    vcgen_dash_ptr ( generator ) . remove_all_dashes

{ ADD_DASH }
procedure conv_dash . add_dash:
    vcgen_dash_ptr ( generator ) . add_dash ( dash_len , gap_len )

{ DASH_START }
procedure conv_dash . dash_start:
    vcgen_dash_ptr ( generator ) . dash_start ( ds )

{ SHORTEN_ }
procedure conv_dash . shorten_:
    vcgen_dash_ptr ( generator ) . shorten_ ( s )

{ _SHORTEN }
function conv_dash . _shorten:
    result := vcgen_dash_ptr ( generator ) . _shorten

end.
