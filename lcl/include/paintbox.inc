{%MainUnit ../extctrls.pp}

{ TPaintBox

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

constructor TPaintBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ControlStyle := ControlStyle + [ csReplicatable ]
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

class procedure TPaintBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPaintBox

procedure TPaintBox . Paint:
    if csDesigning in ComponentState then:
        with Canvas do:
            Pen . Style := psDash
            Pen . Color := clBlack
            Brush . Color := Self . Color
            Brush . Style := bsClear
            Rectangle ( 0 , 0 , Self . Width , Self . Height )
            Line ( 0 , 0 , Self . Width , Self . Height )
            Line ( 0 , Self . Height - 1 , Self . Width - 1 , 0 )
            //      Line(Self.Width-1,0,-1,Self.Height);
        exit
    if Assigned ( OnPaint ) then:
        Canvas . Font := Font
        Canvas . Brush . Color := Color
        inherited Paint

class function TPaintBox . GetControlClassDefaultSize : TSize:
    Result . CX := 105
    Result . CY := 105

// included by extctrls.pp
