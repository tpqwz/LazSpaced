{%MainUnit ../graphics.pp}

{******************************************************************************
                                    TBitmap
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function TestStreamIsBMP ( const AStream : TStream ) : boolean:
    var
        Signature : array [ 0 .. 1 ] of Char
        ReadSize : Integer
        OldPosition : TStreamSeekType
    OldPosition := AStream . Position
    ReadSize := AStream . Read ( Signature , SizeOf ( Signature ) )
    Result := ( ReadSize = 2 ) and ( Signature [ 0 ] = 'B' ) and ( Signature [ 1 ] = 'M' )
    //debugln('TestStreamIsBMP ',DbgStr(Signature[0]),' ',DbgStr(Signature[1]));
    AStream . Position := OldPosition

type

    { THeaderStream }

    THeaderStream = class ( TStream ):
        private
        FSource : TStream
        FSourceStart : Int64
        FHeadPos : Integer
        FHeadPtr : PByte
        FHeadSize : Integer
        protected
        public
        function Read ( var Buffer ; Count : Longint ) : Longint; override;
        function Seek ( const Offset : Int64 ; Origin : TSeekOrigin ) : Int64; override;
        constructor Create ( ASource : TStream ; AHeader : Pointer ; ASize : Integer )

    { THeaderStream }

constructor THeaderStream . Create ( ASource : TStream ; AHeader : Pointer ; ASize : Integer ):
    inherited Create
    FSource := ASource
    FSourceStart := ASource . Position
    FHeadPtr := AHeader
    FHeadSize := ASize

function THeaderStream . Read ( var Buffer ; Count : Longint ) : Longint:
    var
        len : Integer
        buf : PByte
    if Count <= 0 then:
        Exit ( 0 )

    if FHeadPos < FHeadSize then:
        len := Min ( FHeadSize - FHeadPos , Count )
        Move ( FHeadPtr [ FHeadPos ] , Buffer , len )
        Dec ( Count , len )
        Inc ( FHeadPos , len )
        if Count = 0 then:
            Exit ( len )
        buf := @ Buffer
        Inc ( buf , len )
    else:
        len := 0
        buf := @ Buffer
    Result := FSource . Read ( buf ^ , Count ) + len

function THeaderStream . Seek ( const Offset : Int64 ; Origin : TSeekOrigin ) : Int64:
    case Origin of:
        soBeginning:
            Result := Offset
        soCurrent:
            Result := FHeadPos + Offset
            if FHeadPos = FHeadSize then:
                Inc ( Result , FSource . Position )
        soEnd:
            Result := FHeadSize + FSource . Size - FSourceStart + Offset

    if Result < FHeadSize then:
        FHeadPos := Result
        FSource . Seek ( FSourceStart , soBeginning )
    else:
        FHeadPos := FHeadSize
        FSource . Seek ( FSourceStart + Result - FHeadSize , soBeginning )

{ TBitmap }

class function TBitmap . GetFileExtensions : string:
    Result := 'bmp'

function TBitmap . GetResourceType : TResourceType:
    Result := RT_BITMAP

procedure TBitmap . LoadFromStream ( AStream : TStream ; ASize : Cardinal ):
    var
        S : THeaderStream
        Header : TBitmapFileHeader
    if AStream is TResourceStream then:
        if TestStreamIsBMP ( AStream ) then:
            { Handle the special case of an RC_RTDATA resource which contains a
        complete, functional TBitmap structure (BitmapFileHeader+BitmapInfoHeader). }
            inherited LoadFromStream ( AStream , ASize )
        else:
            { Normal case of an RT_BITMAP resource lacking the BitmapFileHeader }
            FillChar ( Header , SizeOf ( Header ) , 0 )
            { Create a BMP header ordered as it would be on disc, noting that if the CPU
        is big-endian this will be the "wrong way round" for numeric operations. }
            {$IFNDEF ENDIAN_BIG}
            Header . bfType := $4d42 ; Header . bfSize := SizeOf ( Header ) + ASize ; {$ELSE} Header . bfType := $424d ; Header . bfSize := swap ( SizeOf ( Header ) + ASize )
            {$ENDIF}
            //Header.bfOffBits := 0; //data follow immediately

            S := THeaderStream . Create ( AStream , @ Header , SizeOf ( Header ) )
            try:
                inherited LoadFromStream ( S , SizeOf ( Header ) + ASize )
            finally:
                S . Free
    else:
        inherited LoadFromStream ( AStream , ASize )

class function TBitmap . GetReaderClass : TFPCustomImageReaderClass:
    Result := TLazReaderBMP

class function TBitmap . GetSharedImageClass : TSharedRasterImageClass:
    Result := TSharedBitmap

class function TBitmap . GetWriterClass : TFPCustomImageWriterClass:
    Result := TLazWriterBMP

procedure TBitmap . InitializeReader ( AImage : TLazIntfImage ; AReader : TFPCustomImageReader ):
    var
        LazReader : TLazReaderBMP absolute AReader
    inherited

    if not ( AReader is TLazReaderBMP ) then:
        Exit

    // TransparentMode
    //   tmAuto: use left bottom pixel
    //   tmFixed: use color
    //
    // TransparentColor:
    //   clDefault: use left, bottom pixel color as transparent color (*)
    //   clNone: load image opaque (*)
    //   otherwise: use TransparentColor as transparent color
    //
    //   (*) these are Lazarus extensions

    if ( TransparentMode = tmAuto ) or ( TransparentColor = clDefault ) then:
        LazReader . MaskMode := lrmmAuto
    else:
        if TransparentColor = clNone then:
            LazReader . MaskMode := lrmmNone
        else:
            LazReader . MaskMode := lrmmColor
            LazReader . MaskColor := TColorToFPColor ( TransparentColor )
