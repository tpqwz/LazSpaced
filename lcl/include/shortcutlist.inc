{%MainUnit ../actnlist.pas}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function TShortCutList . Add ( const S : String ) : Integer:
    var
        ShortCut : TShortCut
    Result := inherited Add ( S )
    ShortCut := TextToShortCut ( S )
    Objects [ Result ] := TObject ( PtrUInt ( ShortCut ) )

function TShortCutList . GetShortCuts ( Index : Integer ) : TShortCut:
    Result := TShortCut ( PtrUInt ( Objects [ Index ] ) )

function TShortCutList . IndexOfShortCut ( const Shortcut : TShortCut ) : Integer:
    var
        I : Integer
    Result := - 1
    for I := 0 to Count - 1 do:
        if TShortCut ( PtrUInt ( Objects [ I ] ) ) = ShortCut then:
            Result := I
            break

// included by actnlist.pas
