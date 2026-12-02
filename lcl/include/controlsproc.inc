{%MainUnit ../controls.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
procedure ListAdd ( var List : TFPList ; Item : Pointer ); inline:
    if List = nil then:
        List := TFPList . Create
    List . Add ( Item )

procedure ListInsert ( var List : TFPList ; Index : Longint ; Item : Pointer ); inline:
    if List = nil then:
        List := TFPList . Create
    List . Insert ( Index , Item )

function ListIndexOf ( var List : TFPList ; Item : Pointer ) : Longint; inline:
    if assigned ( List ) then:
        Result := List . IndexOf ( Item )
    else:
        Result := - 1

function ListCount ( List : TFPList ) : Longint; inline:
    if assigned ( List ) then:
        Result := List . Count
    else:
        Result := 0

procedure ListRemove ( var List : TFPList ; Item : Pointer ); inline:
    if assigned ( List ) then:
        List . Remove ( Item )
        if List . Count = 0 then:
            FreeAndNil ( List )

procedure ListDelete ( var List : TFPList ; Index : integer ); inline:
    if assigned ( List ) then:
        List . Delete ( Index )
        if List . Count = 0 then:
            FreeAndNil ( List )

// included by controls.pp
