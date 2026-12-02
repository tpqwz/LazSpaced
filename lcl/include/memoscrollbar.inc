{%MainUnit ../stdctrls.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TMemoScrollbar }

function TMemoScrollbar . GetHorzScrollBar : TControlScrollBar:
    Result := TCustomMemo ( FControl ) . HorzScrollBar

function TMemoScrollbar . GetVertScrollBar : TControlScrollBar:
    Result := TCustomMemo ( FControl ) . VertScrollBar

// included by stdctrls.pp
