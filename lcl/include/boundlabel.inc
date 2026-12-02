{%MainUnit ../extctrls.pp}

{******************************************************************************
                                 TBoundLabel
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TBoundLabel }

constructor TBoundLabel . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Name := 'SubLabel'
    Alignment := taLeftJustify
    Layout := tlCenter
    SetSubComponent ( True )
    if Assigned ( TheOwner ) then:
        Caption := TheOwner . Name

// included by extctrls.pp
