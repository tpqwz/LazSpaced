{%MainUnit ../stdctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

class procedure TCustomGroupBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomGroupBox

class function TCustomGroupBox . GetControlClassDefaultSize : TSize:
    Result . CX := 185
    Result . CY := 105

procedure TCustomGroupBox . SetParentBackground ( const AParentBackground : Boolean ):
    inherited SetParentBackground ( AParentBackground )

    if AParentBackground then:
        if ( ParentColor ) and Assigned ( Parent ) then:
            Color := Parent . Color
        else:
            Color := clDefault

    UpdateOpaque

procedure TCustomGroupBox . UpdateOpaque:
    if ParentBackground then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]

procedure TCustomGroupBox . CreateParams ( var Params : TCreateParams ):
    inherited CreateParams ( Params )
    Params . Style := Params . Style or BS_GROUPBOX

procedure TCustomGroupBox . SetColor ( Value : TColor ):
    inherited SetColor ( Value )
    if Color = clDefault then:
        Exit
    if Assigned ( Parent ) and ( Value = Parent . Color ) then:
        Exit
    ParentBackground := False

{------------------------------------------------------------------------------
  function TCustomGroupBox.Create
------------------------------------------------------------------------------}
constructor TCustomGroupBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fCompStyle := csGroupBox
    ControlStyle := ControlStyle + [ csAcceptsControls , csParentBackground ]
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

procedure TCustomGroupBox . CMParentColorChanged ( var Message : TLMessage ):
    inherited

    if csLoading in ComponentState then:
        Exit

    UpdateOpaque

// included by stdctrls.pp
