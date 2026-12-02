{%MainUnit ../actnlist.pas}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
constructor TAction . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    DisableIfNoHandler := True

// included by actnlist.pas
