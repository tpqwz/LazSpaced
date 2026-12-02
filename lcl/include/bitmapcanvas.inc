{%MainUnit ../graphics.pp}

{******************************************************************************
                                  TBitmapCanvas
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{------------------------------------------------------------------------------
  Method: TBitmapCanvas.Create
  Params:  ABitMap: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TBitmapCanvas . Create ( AImage : TRasterImage ):
    inherited Create
    // set FImage after inherited create to make sure that the inherited Create
    // won't trigger a call to FImage
    FImage := AImage

{------------------------------------------------------------------------------
  Method:  TBitmapCanvas.CreateHandle
  Params:  None
  Returns: Nothing

  Creates the handle.
 ------------------------------------------------------------------------------}
procedure TBitmapCanvas . CreateHandle:
    var
        DC : HDC
    if HandleAllocated then:
        exit
    if FImage = nil then:
        exit

    FImage . BitmapHandleNeeded
    FImage . PaletteNeeded
    if FImage . FSharedImage . BitmapCanvas <> nil then:
        ( FImage . FSharedImage . BitmapCanvas as TBitmapCanvas ) . FreeDC
    FImage . FSharedImage . BitmapCanvas := Self
    DC := CreateCompatibleDC ( 0 )

    if FImage . BitmapHandleAllocated then:
        FOldBitmap := SelectObject ( DC , FImage . BitmapHandle )
    else:
        FOldBitmap := 0

    if FImage . PaletteAllocated then:
        FOldPalette := SelectPalette ( DC , FImage . Palette , True )
        RealizePalette ( DC )
    else:
        FOldPalette := 0

    // since moveto doesn't force a unshare, it is possible that a moveto was
    // done in the old DC.
    with PenPos do:
        LCLIntf . MoveToEx ( DC , X , Y , nil )

    Handle := DC
    //DebugLn('TBitmapCanvas.CreateHandle END Self=',DbgS(Self),' DC=',DbgS(DC),
    //  ' Handle=',DbgS(GetUpdatedHandle([csHandleValid])));

{------------------------------------------------------------------------------
  Method: TBitmapCanvas.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TBitmapCanvas . Destroy:
    FreeDC
    inherited Destroy

{------------------------------------------------------------------------------
  Method:  TControlCanvas.FreeDC
  Params:  None
  Returns: Nothing

  Frees the device context
 ------------------------------------------------------------------------------}
procedure TBitmapCanvas . FreeDC:
    var
        OldHandle : HBITMAP
    if not HandleAllocated then:
        exit
    //DebugLn('TBitmapCanvas.FreeDC START Self=',DbgS(Self),' FBitmap=',DbgS(FBitmap));

    if FImage = nil then:
        Handle := 0
        Exit

    OldHandle := FHandle
    Handle := 0
    FImage . FSharedImage . BitmapCanvas := nil

    if FOldBitmap <> 0 then:
        SelectObject ( OldHandle , FOldBitmap )
        FOldBitmap := 0

    if FOldPalette <> 0 then:
        SelectPalette ( OldHandle , FOldPalette , True )
        FOldPalette := 0
    DeleteDC ( OldHandle )

// included by graphics.pp
