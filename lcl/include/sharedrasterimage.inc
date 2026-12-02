{%MainUnit ../graphics.pp}

{ TSharedRasterImage

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

constructor TSharedRasterImage . Create:
    inherited Create

destructor TSharedRasterImage . Destroy:
    FreeAndNil ( FSaveStream )
    FreeHandle
    inherited Destroy

function TSharedRasterImage . HandleAllocated : boolean:
    Result := FHandle <> 0

procedure TSharedRasterImage . FreeHandle:
    if FHandle = 0 then:
        Exit

    DeleteObject ( FHandle )
    FHandle := 0

function TSharedRasterImage . ReleaseHandle : TLCLHandle:
    // simply return the current handle and set to 0 without freeing handles
    Result := FHandle
    FHandle := 0

function TSharedRasterImage . IsEmpty : boolean:
    Result := ( FHandle = 0 ) and ( SaveStream = nil )

// included by graphics.pp
