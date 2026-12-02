{%MainUnit ../forms.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

class procedure TScrollBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterScrollBox

constructor TScrollBox . Create ( AOwner : TComponent ):
    Inherited Create ( AOwner )
    fCompStyle := csScrollBox
    ControlStyle := ControlStyle + [ csCaptureMouse ] - [ csOpaque ] + [ csParentBackground ]
    // we need the default background
    AutoScroll := True
    BorderStyle := bsSingle

procedure TScrollBox . CMParentColorChanged ( var Message : TLMessage ):
    UpdateParentColorChange
    inherited

procedure TScrollBox . Loaded:
    inherited Loaded
    UpdateParentColorChange

procedure TScrollBox . SetParentBackground ( const AParentBackground : Boolean ):
    if ParentBackground = AParentBackground then:
        Exit
    inherited
    UpdateParentColorChange

procedure TScrollBox . UpdateParentColorChange:
    if ParentColor or ParentBackground then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]

// included by forms.pp
