{%MainUnit ../stdctrls.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{------------------------------------------------------------------------------}

class procedure TToggleBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterToggleBox

class function TToggleBox . GetControlClassDefaultSize : TSize:
    //Use TButton's size
    Result := TButton . GetControlClassDefaultSize

procedure TToggleBox . CreateParams ( var Params : TCreateParams ):
    inherited CreateParams ( Params )
    Params . Style := ( Params . Style and not BS_3STATE ) or BS_AUTOCHECKBOX or BS_PUSHLIKE

constructor TToggleBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    fCompStyle := csToggleBox
    TabStop := True
    ParentColor := False

{------------------------------------------------------------------------------}

// included by stdctrls.pp
