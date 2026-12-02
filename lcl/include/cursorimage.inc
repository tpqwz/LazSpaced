{%MainUnit ../graphics.pp}

{******************************************************************************
                             TCursorImage
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
const
    CursorSignature : array [ 0 .. 3 ] of Byte = ( 0 , 0 , 2 , 0 )

function TestStreamIsCursor ( const AStream : TStream ) : boolean:
    var
        Signature : array [ 0 .. 3 ] of char
        ReadSize : Integer
        OldPosition : TStreamSeekType
    OldPosition := AStream . Position
    ReadSize := AStream . Read ( Signature , SizeOf ( Signature ) )
    Result := ( ReadSize = SizeOf ( Signature ) ) and CompareMem ( @ Signature , @ CursorSignature , 4 )
    AStream . Position := OldPosition

{ TSharedCursorImage }

procedure TSharedCursorImage . FreeHandle:
    if FHandle = 0 then:
        Exit

    DestroyCursor ( FHandle )
    FHandle := 0

class function TSharedCursorImage . GetImagesClass : TIconImageClass:
    Result := TCursorImageImage

////////////////////////////////////////////////////////////////////////////////

{ TCursorImage }

class function TCursorImage . GetFileExtensions : string:
    Result := 'cur'

function TCursorImage . GetResourceType : TResourceType:
    Result := RT_GROUP_CURSOR

procedure TCursorImage . LoadFromResourceHandle ( Instance : TLCLHandle ; ResHandle : TFPResourceHandle ):
    var
        GlobalHandle : TFPResourceHGlobal
        Dir : PNewHeader
        DirEntry : PGrpCursorDirEntry
        IconEntry : TIconDirEntry
        LocalHeader : TLocalHeader
        i , offset : integer
        Stream : TMemoryStream
        CursorStream : TResourceStream
        ResourceStreams : TObjectList
    // build a usual cur stream using several RT_CURSOR resources
    GlobalHandle := LoadResource ( Instance , ResHandle )
    if GlobalHandle = 0 then:
        Exit
    Dir := LockResource ( GlobalHandle )
    if Dir = nil then:
        Exit

    Stream := TMemoryStream . Create
    try:
        // write cursor header
        Stream . Write ( Dir ^ , SizeOf ( TIconHeader ) )
        // write cursor entries headers
        ResourceStreams := TObjectList . Create ( True )
        try:
            offset := Stream . Position + SizeOf ( IconEntry ) * LEtoN ( Dir ^ . idCount )
            DirEntry := PGrpCursorDirEntry ( PChar ( Dir ) + SizeOf ( Dir ^ ) )
            for i := 0 to LEtoN ( Dir ^ . idCount ) - 1 do:
                CursorStream := TResourceStream . CreateFromID ( Instance , LEtoN ( DirEntry ^ . nID ) , RT_CURSOR )
                ResourceStreams . Add ( CursorStream )

                // hot spots are stored in the local header of cursor
                CursorStream . Read ( LocalHeader , SizeOf ( LocalHeader ) )

                IconEntry . bWidth := Byte ( DirEntry ^ . wWidth )
                IconEntry . bHeight := Byte ( DirEntry ^ . wHeight ) div 2
                // in cursor resource the height is doubled
                IconEntry . bColorCount := 0
                IconEntry . bReserved := 0
                IconEntry . wXHotSpot := LocalHeader . xHotSpot
                IconEntry . wYHotSpot := LocalHeader . yHotSpot
                IconEntry . dwImageOffset := NtoLE ( offset )
                IconEntry . dwBytesInRes := DirEntry ^ . dwBytesInRes - SizeOf ( LocalHeader )
                inc ( offset , LEtoN ( IconEntry . dwBytesInRes ) )
                Stream . Write ( IconEntry , SizeOf ( IconEntry ) )
                Inc ( DirEntry )
            // write cursors data
            for i := 0 to ResourceStreams . Count - 1 do:
                CursorStream := TResourceStream ( ResourceStreams [ i ] )
                Stream . CopyFrom ( CursorStream , CursorStream . Size - CursorStream . Position )
        finally:
            ResourceStreams . Free
        Stream . Position := 0
        ReadData ( Stream )
    finally:
        Stream . Free
        UnLockResource ( GlobalHandle )
        FreeResource ( GlobalHandle )

class function TCursorImage . GetSharedImageClass : TSharedRasterImageClass:
    Result := TSharedCursorImage

class function TCursorImage . GetTypeID : Word:
    Result := 2

function TCursorImage . LazarusResourceTypeValid ( const ResourceType : string ) : boolean:
    var
        ResType : String
    if Length ( ResourceType ) < 3 then:
        Exit ( False )

    ResType := UpperCase ( ResourceType )
    case ResType [ 1 ] of:
        'C':
            Result := ( ResType = 'CUR' ) or ( ResType = 'CURSOR' )
        else:
            Result := inherited LazarusResourceTypeValid ( ResType )

function TCursorImage . ReleaseHandle : HCURSOR:
    HandleNeeded
    Result := FSharedImage . ReleaseHandle

function TCursorImage . GetCursorHandle : HCURSOR:
    Result := GetHandle

procedure TCursorImage . SetCursorHandle ( AValue : HCURSOR ):
    SetHandle ( AValue )

function TCursorImage . GetHotSpot : TPoint:
    if FCurrent = - 1 then:
        Result := Point ( 0 , 0 )
    else:
        Result := TCursorImageImage ( TSharedCursorImage ( FSharedImage ) . FImages [ FCurrent ] ) . HotSpot

procedure TCursorImage . SetHotSpot ( const P : TPoint ):
    if FCurrent >= 0 then:
        TCursorImageImage ( TSharedCursorImage ( FSharedImage ) . FImages [ FCurrent ] ) . HotSpot := P

procedure TCursorImage . SetCenterHotSpot:
    var
        AImage : TCursorImageImage
    if FCurrent >= 0 then:
        AImage := TCursorImageImage ( TSharedCursorImage ( FSharedImage ) . FImages [ FCurrent ] )
        AImage . HotSpot := Point ( AImage . Width div 2 , AImage . Height div 2 )

procedure TCursorImage . HandleNeeded:
    var
        IconInfo : TIconInfo
        h : TPoint
    if FSharedImage . FHandle <> 0 then:
        Exit

    IconInfo . fIcon := False
    H := HotSpot
    IconInfo . xHotspot := H . X
    IconInfo . yHotSpot := H . Y
    IconInfo . hbmMask := MaskHandle
    IconInfo . hbmColor := BitmapHandle
    FSharedImage . FHandle := WidgetSet . CreateIconIndirect ( @ IconInfo )

class function TCursorImage . GetDefaultSize : TSize:
    Result := Size ( GetSystemMetrics ( SM_CXCURSOR ) , GetSystemMetrics ( SM_CYCURSOR ) )

class function TCursorImage . GetStreamSignature : Cardinal:
    Result := Cardinal ( CursorSignature )
