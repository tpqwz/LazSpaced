{%MainUnit ../graphics.pp}

{ TSharedCustomBitmap

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

constructor TSharedCustomBitmap . Create:
    inherited Create
    FImage . Init

destructor TSharedCustomBitmap . Destroy:
    FreeAndNil ( FSaveStream )
    FreeHandle
    FreeImage
    inherited Destroy

procedure TSharedCustomBitmap . FreeHandle:
    FreePalette
    inherited FreeHandle

procedure TSharedCustomBitmap . FreeImage:
    FImage . FreeData
    FImage . Description . Format := ricfNone

procedure TSharedCustomBitmap . FreePalette:
    if FPalette = 0 then:
        Exit

    DeleteObject ( FPalette )
    FPalette := 0

function TSharedCustomBitmap . GetHeight : Integer:
    if FImage . Description . Format = ricfNone then:
        Result := 0
    else:
        Result := FImage . Description . Height

function TSharedCustomBitmap . HandleAllocated : boolean:
    Result := FHandle <> 0

function TSharedCustomBitmap . ImageAllocated : boolean:
    Result := FImage . Description . Format <> ricfNone

function TSharedCustomBitmap . ReleasePalette : HPALETTE:
    Result := FPalette
    FPalette := 0

function TSharedCustomBitmap . GetPixelFormat : TPixelFormat:
    if FImage . Description . Format = ricfNone then:
        Exit ( pfDevice )

    case FImage . Description . Depth of:
        1:
            Exit ( pf1Bit )
        4:
            Exit ( pf4Bit )
        8:
            Exit ( pf8Bit )
        15:
            Exit ( pf15Bit )
        16:
            Exit ( pf16Bit )
        24:
            Exit ( pf24Bit )
        32:
            Exit ( pf32Bit )
    Result := pfCustom

function TSharedCustomBitmap . IsEmpty : boolean:
    Result := inherited IsEmpty and not ( ( FImage . Description . Format <> ricfNone ) and ( FImage . Data <> nil ) and ( FImage . DataSize <> 0 ) )

function TSharedCustomBitmap . GetWidth : Integer:
    if FImage . Description . Format = ricfNone then:
        Result := 0
    else:
        Result := FImage . Description . Width

// included by graphics.pp
