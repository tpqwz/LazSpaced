{%MainUnit ../dialogs.pp}
{******************************************************************************
                                  TFontDialog
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------
  Method: TFontDialog.Apply
  Params:  Wnd: HWND
  Returns: Nothing

  Called whenever the Apply button is clicked.
 ------------------------------------------------------------------------------}
procedure TFontDialog . ApplyClicked:
    if Assigned ( FOnApplyClicked ) then:
        FOnApplyClicked ( Self )

{------------------------------------------------------------------------------
  Method: TFontDialog.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TFontDialog . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fCompStyle := csFontDialog
    FFont := TFont . Create
    FOptions := [ fdEffects ]

destructor TFontDialog . Destroy:
    FFont . Free
    inherited Destroy

procedure TFontDialog . SetFont ( const AValue : TFont ):
    FFont . Assign ( AValue )

class procedure TFontDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterFontDialog

function TFontDialog . DefaultTitle : string:
    Result := rsSelectFontTitle
