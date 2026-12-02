{  $Id$  }
{
 /***************************************************************************
                              intfgraphics.pp
                              ---------------

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Classes and functions for easy handling of raw images (interface images).
}
unit IntfGraphics

{$mode objfpc}
{$H+}

interface

// RTL + FCL
// LazUtils
// LCL
uses Classes , SysUtils , Math , fpImage , FPReadBMP , FPWriteBMP , BMPComn , FPReadPNG , FPWritePNG , {$IFNDEF DisableLCLTIFF} FPReadTiff , FPWriteTiff , FPTiffCmn , {$ENDIF} AVL_Tree , GraphType , FPCAdds , LazLoggerBase , LazTracer , LCLType , LCLversion , IcnsTypes

type
    { TLazIntfImage }
    { This descendent of TFPCustomImage stores its image data as raw images and
    is therefore able to directly interchange images with the LCL interfaces.

    Usage examples:

    1. Loading a .xpm file into a TBitmap:

      var
        BmpHnd,MaskHnd: HBitmap;
        Bitmap1: TBitmap;
        IntfImg1: TLazIntfImage;
        Reader: TLazReaderXPM;
      begin
        // create a bitmap (or use an existing one)
        Bitmap1:=TBitmap.Create;
        // create the raw image for the screenformat you want
        IntfImg1:=TLazIntfImage.Create(0,0,[riqfRGB, riqfAlpha, riqfMask]);
        // create the XPM reader
        Reader:=TLazReaderXPM.Create;
        // load the image
        IntfImg1.LoadFromFile('filename.xpm',Reader);
        // create the bitmap handles
        IntfImg1.CreateBitmap(BmpHnd,MaskHnd);
        // apply handles to the Bitmap1
        Bitmap1.Handle:=BmpHnd;
        Bitmap1.MaskHandle:=MaskHnd;
        // clean up
        Reader.Free;
        IntfImg1.Free;
        // do something with the Bitmap1
        ...
      end;


    2. Saving a TBitmap to a .xpm file:

      var
        BmpHnd,MaskHnd: HBitmap;
        Bitmap1: TBitmap;
        IntfImg1: TLazIntfImage;
        Writer: TLazWriterXPM;
      begin
        ...
        // create the raw image
        IntfImg1:=TLazIntfImage.Create(0,0,[]);
        // load the raw image from the bitmap handles
        IntfImg1.LoadFromBitmap(Bitmap1.Handle,Bitmap1.MaskHandle);
        // create the XPM writer
        Writer:=TLazWriterXPM.Create;
        // save image to file
        IntfImg1.SaveToFile('filename.xpm',Writer);
        // clean up
        Writer.Free;
        IntfImg1.Free;
        ...
      end;
    }

    TLazIntfImageGetPixelProc = procedure ( x , y : integer ; out Color : TFPColor ) of object
    TLazIntfImageSetPixelProc = procedure ( x , y : integer ; const Color : TFPColor ) of object

    TOnReadRawImageBits = procedure ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word )

    TOnWriteRawImageBits = procedure ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word )

    { TLazIntfImage }

    TLazIntfImage = class ( TFPCustomImage ):
        private
        FRawImage : TRawImage
        FLineStarts : PRawImageLineStarts
        FMaskLineStarts : PRawImageLineStarts
        FMaskSet : Boolean
        // Set when at least one maskpixel is set
        FUpdateCount : integer
        fCreateAllDataNeeded : boolean
        FGetSetColorFunctionsUpdateNeeded : boolean
        FReadRawImageBits : TOnReadRawImageBits
        FWriteRawImageBits : TOnWriteRawImageBits
        FMaskReadRawImageBits : TOnReadRawImageBits
        FMaskWriteRawImageBits : TOnWriteRawImageBits
        FDataOwner : Boolean
        function GetMasked ( x , y : integer ) : Boolean
        function GetTColors ( x , y : integer ) : TGraphicsColor

        procedure InternalSetSize ( AWidth , AHeight : integer )

        procedure SetMasked ( x , y : integer ; const AValue : Boolean )
        procedure SetTColors ( x , y : integer ; const AValue : TGraphicsColor )
        protected
        FGetInternalColorProc : TLazIntfImageGetPixelProc
        FSetInternalColorProc : TLazIntfImageSetPixelProc
        procedure SetUsePalette ( Value : boolean ); override;
        procedure SetInternalColor ( x , y : integer ; const Value : TFPColor ); override;
        function GetInternalColor ( x , y : integer ) : TFPColor; override;
        procedure SetInternalPixel ( x , y : integer ; Value : integer ); override;
        function GetInternalPixel ( x , y : integer ) : integer; override;
        procedure FreeData; virtual;
        procedure SetDataDescription ( const ADescription : TRawImageDescription ); virtual;
        procedure ChooseGetSetColorFunctions; virtual;
        procedure ChooseRawBitsProc ( BitsPerPixel : cardinal ; ByteOrder : TRawImageByteOrder ; BitOrder : TRawImageBitOrder ; out ProcReadRawImageBits : TOnReadRawImageBits ; out ProcWriteRawImageBits : TOnWriteRawImageBits )
        // get color functions
        procedure GetColor_Generic ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_RGBA_NoPalette ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_RGB_NoPalette ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_Gray_NoPalette ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_GrayAlpha_NoPalette ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_NULL ( x , y : integer ; out Value : TFPColor )
        // 32 bpp alpha
        procedure GetColor_BPP32_A8R8G8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_A8B8G8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_A8G8R8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_A8G8B8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_A8R8B8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_A8B8R8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_B8G8R8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_R8G8B8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_G8B8R8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_G8R8B8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_B8R8G8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_R8B8G8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        // 32 bpp no alpha
        procedure GetColor_BPP32_X8R8G8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_X8B8G8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_X8G8R8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_X8G8B8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_X8R8B8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_X8B8R8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_B8G8R8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_R8G8B8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_G8B8R8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_G8R8B8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_B8R8G8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP32_R8B8G8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        // 24 bpp
        procedure GetColor_BPP24_B8G8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP24_R8G8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP24_G8B8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP24_G8R8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP24_B8R8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor )
        procedure GetColor_BPP24_R8B8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor )

        procedure GetMask_Generic ( x , y : integer ; out AValue : Boolean )

        // set color functions
        procedure SetColor_Generic ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_RGBA_NoPalette ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_RGB_NoPalette ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_Gray_NoPalette ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_GrayAlpha_NoPalette ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_NULL ( x , y : integer ; const Value : TFPColor )
        // 32 bpp alpha
        procedure SetColor_BPP32_A8R8G8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_A8B8G8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_A8G8R8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_A8G8B8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_A8R8B8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_A8B8R8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_B8G8R8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_R8G8B8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_G8B8R8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_G8R8B8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_B8R8G8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_R8B8G8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        // 32 bpp no alpha
        procedure SetColor_BPP32_X8R8G8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_X8B8G8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_X8G8R8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_X8G8B8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_X8R8B8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_X8B8R8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_B8G8R8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_R8G8B8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_G8B8R8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_G8R8B8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_B8R8G8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP32_R8B8G8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        // 24 bpp
        procedure SetColor_BPP24_B8G8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP24_R8G8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP24_G8B8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP24_G8R8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP24_B8R8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor )
        procedure SetColor_BPP24_R8B8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor )

        procedure SetMask_Generic ( x , y : integer ; const AValue : Boolean )
        public
        constructor Create ( AWidth , AHeight : integer ); override;
        constructor Create ( AWidth , AHeight : integer ; AFlags : TRawImageQueryFlags )
        constructor Create ( ARawImage : TRawImage ; ADataOwner : Boolean )
        constructor CreateCompatible ( IntfImg : TLazIntfImage ; AWidth , AHeight : integer )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure BeginUpdate
        procedure EndUpdate
        procedure SetSize ( AWidth , AHeight : integer ); override;
        function CheckDescription ( const ADescription : TRawImageDescription ; ExceptionOnError : boolean ) : boolean; virtual;
        procedure LoadFromDevice ( DC : HDC ); virtual;
        procedure LoadFromBitmap ( ABitmap , AMaskBitmap : HBitmap ; AWidth : integer = - 1 ; AHeight : integer = - 1 ); virtual;
        procedure CreateBitmaps ( out ABitmap , AMask : HBitmap ; ASkipMask : boolean = False ); virtual;
        procedure SetRawImage ( const ARawImage : TRawImage ; ADataOwner : Boolean = True ); virtual;
        procedure GetRawImage ( out ARawImage : TRawImage ; ATransferOwnership : Boolean = False ); virtual;
        procedure FillPixels ( const Color : TFPColor ); virtual;
        procedure CopyPixels ( ASource : TFPCustomImage ; XDst : Integer = 0 ; YDst : Integer = 0 ; AlphaMask : Boolean = False ; AlphaTreshold : Word = 0 ); virtual;
        procedure AlphaBlend ( ASource , ASourceAlpha : TLazIntfImage ; const ADestX , ADestY : Integer )
        procedure AlphaFromMask ( AKeepAlpha : Boolean = True )
        procedure Mask ( const AColor : TFPColor ; AKeepOldMask : Boolean = False )
        procedure GetXYDataPosition ( x , y : integer ; out Position : TRawImagePosition )
        procedure GetXYMaskPosition ( x , y : integer ; out Position : TRawImagePosition )
        function GetDataLineStart ( y : integer ) : Pointer
        // similar to Delphi TBitmap.ScanLine. Only works with lines aligned to whole bytes.
        procedure CreateData; virtual;
        function HasTransparency : boolean; virtual;
        function HasMask : boolean; virtual;
        procedure SetDataDescriptionKeepData ( const ADescription : TRawImageDescription )
        public
        property PixelData : PByte read FRawImage . Data
        property MaskData : PByte read FRawImage . Mask
        property DataDescription : TRawImageDescription read FRawImage . Description write SetDataDescription
        property GetInternalColorProc : TLazIntfImageGetPixelProc read FGetInternalColorProc
        property SetInternalColorProc : TLazIntfImageSetPixelProc read FSetInternalColorProc
        property TColors [ x , y : integer ] : TGraphicsColor read GetTColors write SetTColors
        property Masked [ x , y : integer ] : Boolean read GetMasked write SetMasked

    { TLazIntfImageMask }

    TLazIntfImageMask = class ( TFPCustomImage ):
        private
        FImage : TLazIntfImage
        protected
        procedure SetInternalColor ( x , y : integer ; const Value : TFPColor ); override;
        function GetInternalColor ( x , y : integer ) : TFPColor; override;
        procedure SetInternalPixel ( x , y : integer ; Value : integer ); override;
        function GetInternalPixel ( x , y : integer ) : integer; override;
        public
        constructor CreateWithImage ( TheImage : TLazIntfImage ); virtual;
        property Image : TLazIntfImage read FImage

    { TLazAVLPalette }
    { This descendent of TFPPalette uses an AVL tree for speed up. }

    TLazAVLPalette = class ( TFPPalette ):
        protected
        FAVLPalette : TAvlTree
        // tree of PLazAVLPaletteEntry 'color to index'
        FAVLNodes : PAvlTreeNode
        // 'index to node' array
        procedure SetCount ( NewCount : integer ); override;
        procedure SetColor ( Index : integer ; const NewColor : TFPColor ); override;
        function CompareEntries ( Index1 , Index2 : integer ) : integer
        function CompareColorWithEntries ( const AColor : TFPColor ; Index : integer ) : integer
        procedure EnlargeData; override;
        public
        destructor Destroy; override;
        function IndexOf ( const AColor : TFPColor ) : integer; override;
        function Add ( const NewColor : TFPColor ) : integer; override;
        procedure CheckConsistency; virtual;

    { TArrayNodesTree }

    PArrayNode = ^ TArrayNode
    TArrayNode = class:
        public
        Parent : TArrayNode
        Value : integer
        Children : PArrayNode
        StartValue : integer
        Capacity : integer
        Data : Pointer
        constructor Create
        destructor Destroy; override;
        procedure DeleteChilds
        procedure UnbindFromParent
        procedure CreateChildNode ( ChildValue : integer )
        function GetChildNode ( ChildValue : integer ; CreateIfNotExists : boolean ) : TArrayNode
        procedure Expand ( ValueToInclude : integer )
        function FindPrevSibling : TArrayNode
        function FindNextSibling : TArrayNode
        function FindNextUTF8 : TArrayNode
        function FindPrev : TArrayNode
        function FindFirstChild : TArrayNode
        function FindLastChild : TArrayNode
        function FindLastSubChild : TArrayNode
        function FindFirstSibling : TArrayNode
        function FindLastSibling : TArrayNode
        procedure ConsistencyCheck

    TArrayNodesTree = class:
        public
        Root : TArrayNode
        function FindNode ( Path : PInteger ; Count : integer ) : TArrayNode
        function FindData ( Path : PInteger ; Count : integer ) : Pointer
        function SetNode ( Path : PInteger ; Count : integer ; Data : Pointer ) : TArrayNode
        procedure Delete ( Node : TArrayNode )
        procedure Clear
        constructor Create
        destructor Destroy; override;
        procedure ConsistencyCheck

    { ILazImageReader }
    { Extension to TFPCustomImageReader to initialize a TRawImgeDescription based
    on the image to be read
  }

    ILazImageReader = interface:
        [ '{DD8B14DE-4E97-4816-8B40-DD6C4D8CCD1B}' ] function GetUpdateDescription : Boolean
        procedure SetUpdateDescription ( AValue : Boolean )

        property UpdateDescription : Boolean read GetUpdateDescription write SetUpdateDescription

    { ILazImageWriter }
    { Extension to TFPCustomImageWriter to initialize the writer based
    on the intfimage data. To be able to write different formats, the writer
    should initialize itself
  }
    ILazImageWriter = interface:
        [ '{DFE8D2A0-E318-45CE-87DE-9C6F1F1928E5}' ] procedure Initialize ( AImage : TLazIntfImage )
        procedure Finalize

    { TLazReaderXPM }
    { This is a FPImage reader for xpm images. }

    TLazReaderXPM = class ( TFPCustomImageReader , ILazImageReader ):
        private
        FWidth : Integer
        FHeight : Integer
        FColorCount : Integer
        FCharsPerPixel : Integer
        FXHot : Integer
        FYHot : Integer
        FPixelToColorTree : TArrayNodesTree
        FContinue : Boolean
        FUpdateDescription : Boolean
        // If set, update rawimagedescription
        public
        function GetUpdateDescription : Boolean
        procedure SetUpdateDescription ( AValue : Boolean )
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        protected
        procedure ClearPixelToColorTree
        procedure InternalRead ( Str : TStream ; Img : TFPCustomImage ); override;
        function InternalCheck ( Str : TStream ) : boolean; override;
        public
        constructor Create; override;
        destructor Destroy; override;
        property UpdateDescription : Boolean read GetUpdateDescription write SetUpdateDescription

    { TLazWriterXPM }
    { This is a FPImage writer for xpm images. }

    TLazWriterXPM = class ( TFPCustomImageWriter ):
        private
        FNibblesPerSample : word
        FRightShiftSample : cardinal
        FContinue : Boolean
        procedure SetNibblesPerSample ( const AValue : word )
        protected
        procedure InternalWrite ( Str : TStream ; Img : TFPCustomImage ); override;
        public
        constructor Create; override;
        property NibblesPerSample : word read FNibblesPerSample write SetNibblesPerSample

    { TLazReaderDIB }
    { This is an imroved FPImage reader for dib images. }

    // no mask is generated
    // a mask is generated based on the first pixel read (*)
    // a mask is generated based on the given color (*)
    TLazReaderMaskMode = ( lrmmNone , lrmmAuto , lrmmColor )
    // (*) Note: when reading images with an alpha channel and the alpha channel
    //           has no influence on the mask (unless the maskcolor is transparent)

    // for completion, don't know if they exist
    // for completion, don't know if they exist
    // for completion, don't know if they exist
    TLazReaderDIBEncoding = ( lrdeRGB , lrdeRLE , lrdeBitfield , lrdeJpeg , lrdePng , lrdeHuffman )

    TLazReaderDIBInfo = record:
        Width : Cardinal
        Height : Cardinal
        BitCount : Byte
        Encoding : TLazReaderDIBEncoding
        PaletteCount : Word
        UpsideDown : Boolean
        PixelMasks : packed record R , G , B , A : LongWord ; end
        MaskShift : record R , G , B , A : Byte ; end
        MaskSize : record R , G , B , A : Byte ; end

    { TLazReaderDIB }

    TLazReaderDIB = class ( TFPCustomImageReader , ILazImageReader ):
        private
        FImage : TLazIntfImage

        FMaskMode : TLazReaderMaskMode
        FMaskColor : TFPColor
        // color which should be interpreted as masked
        FMaskIndex : Integer
        // for palette based images, index of the color which should be interpreted as masked

        FReadSize : Integer
        // Size (in bytes) of 1 scanline.
        FDIBinfo : TLazReaderDIBInfo
        // Info about the bitmap as read from the stream
        FPalette : array of TFPColor
        // Buffer with Palette entries.
        FLineBuf : PByte
        // Buffer for 1 scanline. Can be Byte, Word, TColorRGB or TColorRGBA
        FUpdateDescription : Boolean
        // If set, update rawimagedescription
        FContinue : Boolean
        // for progress support
        FIgnoreAlpha : Boolean
        // if alpha-channel is declared but does not exists (all values = 0)

        function BitfieldsToFPColor ( const AColor : Cardinal ) : TFPcolor
        function RGBToFPColor ( const AColor : TColorRGBA ) : TFPcolor
        function RGBToFPColor ( const AColor : TColorRGB ) : TFPcolor
        function RGBToFPColor ( const AColor : Word ) : TFPcolor

        public
        function GetUpdateDescription : Boolean
        procedure SetUpdateDescription ( AValue : Boolean )
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        protected
        procedure InitLineBuf
        procedure FreeLineBuf

        procedure ReadScanLine ( Row : Integer ); virtual;
        // required by TFPCustomImageReader
        procedure WriteScanLine ( Row : Cardinal ); virtual;
        procedure InternalRead ( Stream : TStream ; Img : TFPCustomImage ); override;
        procedure InternalReadHead; virtual;
        procedure InternalReadBody; virtual;
        function InternalCheck ( Stream : TStream ) : boolean; override;
        property ReadSize : Integer read FReadSize
        property LineBuf : PByte read FLineBuf
        property Info : TLazReaderDIBInfo read FDIBInfo
        public
        constructor Create; override;
        destructor Destroy; override;
        property MaskColor : TFPColor read FMaskColor write FMaskColor
        property MaskMode : TLazReaderMaskMode read FMaskMode write FMaskMode
        property UpdateDescription : Boolean read GetUpdateDescription write SetUpdateDescription

    { TLazReaderBMP }

    TLazReaderBMP = class ( TLazReaderDIB ):
        private
        FDataOffset : Int64
        // some bitmaps can specify the data offset
        protected
        function InternalCheck ( Stream : TStream ) : boolean; override;
        procedure InternalReadHead; override;
        {$IF FPC_FullVersion < 30301}
        class function InternalSize ( Stream : TStream ) : TPoint; override; {$IFEND}

    { TLazWriterBMP }

    TLazWriterBMP = class ( TFPWriterBMP , ILazImageWriter ):
        public
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        public
        procedure Initialize ( AImage : TLazIntfImage )
        procedure Finalize

    { TLazReaderIconDIB }
    { This is a FPImage reader for a single DIB from an icon file }
    TLazReaderIconDIB = class ( TLazReaderDIB ):
        protected
        procedure InternalRead ( Stream : TStream ; Img : TFPCustomImage ); override;

    { TLazReaderPNG }

    TLazReaderPNG = class ( TFPReaderPNG , ILazImageReader ):
        private
        FAlphaPalette : Boolean
        FUpdateDescription : Boolean
        public
        function GetUpdateDescription : Boolean
        procedure SetUpdateDescription ( AValue : Boolean )
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        protected
        procedure DoDecompress; override;
        procedure HandleAlpha; override;
        procedure InternalRead ( Str : TStream ; Img : TFPCustomImage ); override;
        public
        property UpdateDescription : Boolean read GetUpdateDescription write SetUpdateDescription

    { TLazWriterPNG }

    TLazWriterPNG = class ( TFPWriterPNG , ILazImageWriter ):
        public
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        public
        procedure Initialize ( AImage : TLazIntfImage )
        procedure Finalize

    {$IFNDEF DisableLCLTIFF}

    { TLazReaderTiff }

const
    LazTiffExtraPrefix = 'LazTiff'
    LazTiffHostComputer = LazTiffExtraPrefix + 'HostComputer'
    LazTiffMake = LazTiffExtraPrefix + 'Make'
    LazTiffModel = LazTiffExtraPrefix + 'Model'
    LazTiffSoftware = LazTiffExtraPrefix + 'Software'

type
    TLazReaderTiff = class ( TFPReaderTiff , ILazImageReader ):
        private
        FUpdateDescription : Boolean
        protected
        procedure DoCreateImage ( ImgFileDir : TTiffIFD ); override;
        public
        function GetUpdateDescription : Boolean
        procedure SetUpdateDescription ( AValue : Boolean )
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        protected
        procedure InternalRead ( Str : TStream ; Img : TFPCustomImage ); override;
        public
        property UpdateDescription : Boolean read GetUpdateDescription write SetUpdateDescription

    { TLazWriterTiff }

    TLazWriterTiff = class ( TFPWriterTiff , ILazImageWriter ):
        public
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        protected
        procedure InternalWrite ( Stream : TStream ; Img : TFPCustomImage ); override;
        public
        procedure Initialize ( AImage : TLazIntfImage )
        procedure Finalize

    {$ENDIF}
    //DisableLCLTIFF

    { TLazReaderIcnsPart }

    TLazReaderIcnsPart = class ( TFPCustomImageReader , ILazImageReader ):
        private
        FUpdateDescription : Boolean
        FPalette : TFPPalette
        FImage : TLazIntfImage
        FData : PByte
        FCalcSize : Integer
        FDataSize : Integer
        FIconType : TicnsIconType
        FIconInfo : TicnsIconInfo
        protected
        function InternalCheck ( Str : TStream ) : boolean; override;
        procedure InternalRead ( Stream : TStream ; Img : TFPCustomImage ); override;
        procedure SetupRead ( AWidth , AHeight , ADepth : Integer ; IsMask : Boolean )
        function Create256ColorPalette : TFPPalette
        procedure DoReadRaw
        procedure DoReadRLE
        procedure DoReadJpeg2000
        procedure DoReadMask
        public
        function GetUpdateDescription : Boolean
        procedure SetUpdateDescription ( AValue : Boolean )
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        public
        constructor Create; override;
        destructor Destroy; override;
        property UpdateDescription : Boolean read GetUpdateDescription write SetUpdateDescription
        property IconType : TicnsIconType read FIconType
        property DataSize : Integer read FDataSize

    // extra Rawimage utility functions

function QueryDescription ( AFlags : TRawImageQueryFlags ; AWidth : Integer = - 1 ; AHeight : integer = - 1 ) : TRawImageDescription
procedure QueryDescription ( var ADesc : TRawImageDescription ; AFlags : TRawImageQueryFlags ; AWidth : Integer = - 1 ; AHeight : integer = - 1 )
function GetDescriptionFromDevice ( ADC : HDC ; AWidth : Integer = - 1 ; AHeight : integer = - 1 ) : TRawImageDescription
function GetDescriptionFromBitmap ( ABitmap : HBitmap ; AWidth : Integer = - 1 ; AHeight : integer = - 1 ) : TRawImageDescription
function AddAlphaToDescription ( var ADesc : TRawImageDescription ; APrec : Byte ) : Boolean

procedure DefaultReaderDescription ( AWidth , AHeight : Integer ; ADepth : Byte ; out ADesc : TRawImageDescription )

function ReadCompleteStreamToString ( Str : TStream ; StartSize : integer ) : string
procedure ReadCompleteStreamToStream ( SrcStream , DestStream : TStream ; StartSize : integer )

function dbgs ( const FPColor : TFPColor ) : string; overload;
implementation

uses Graphics , LCLIntf

type
    PFPColorBytes = ^ TFPColorBytes
    TFPColorBytes = record {$ifdef ENDIAN_LITTLE}:
        Rl , Rh , Gl , Gh , Bl , Bh , Al , Ah : Byte ; {$else} Rh , Rl , Gh , Gl , Bh , Bl , Ah , Al : Byte
        {$endif}

    PFourBytes = ^ TFourBytes
    TFourBytes = record:
        B0 , B1 , B2 , B3 : Byte

var
    IsSpaceChar , IsNumberChar , IsHexNumberChar : array [ char ] of Boolean

function ReadCompleteStreamToString ( Str : TStream ; StartSize : integer ) : string:
    var
        NewLength : Integer
        ReadLen : Integer
    if ( Str is TMemoryStream ) or ( Str is TFileStream ) or ( Str is TStringStream ) then:
        // read as one block
        SetLength ( Result , Str . Size - Str . Position )
        if Result <> '' then:
            Str . Read ( Result [ 1 ] , length ( Result ) )
    else:
        // read exponential
        if StartSize = 0 then:
            StartSize := 1024
        SetLength ( Result , StartSize )
        NewLength := 0
        repeat:
            ReadLen := Str . Read ( Result [ NewLength + 1 ] , length ( Result ) - NewLength )
            inc ( NewLength , ReadLen )
            if NewLength < length ( Result ) then:
                break
            SetLength ( Result , length ( Result ) * 2 )
        until false
        SetLength ( Result , NewLength )

procedure ReadCompleteStreamToStream ( SrcStream , DestStream : TStream ; StartSize : integer ):
    var
        NewLength : Integer
        ReadLen : Integer
        Buffer : string
    if ( SrcStream is TMemoryStream ) or ( SrcStream is TFileStream ) or ( SrcStream is TStringStream ) then:
        // read as one block
        if DestStream is TMemoryStream then:
            TMemoryStream ( DestStream ) . SetSize ( DestStream . Size + ( SrcStream . Size - SrcStream . Position ) )
        DestStream . CopyFrom ( SrcStream , SrcStream . Size - SrcStream . Position )
    else:
        // read exponential
        if StartSize <= 0 then:
            StartSize := 1024
        SetLength ( Buffer , StartSize )
        NewLength := 0
        repeat:
            ReadLen := SrcStream . Read ( Buffer [ NewLength + 1 ] , length ( Buffer ) - NewLength )
            inc ( NewLength , ReadLen )
            if NewLength < length ( Buffer ) then:
                break
            SetLength ( Buffer , length ( Buffer ) * 2 )
        until false
        if NewLength > 0 then:
            DestStream . Write ( Buffer [ 1 ] , NewLength )

function dbgs ( const FPColor : TFPColor ) : string:
    Result := 'r=' + hexStr ( FPColor . Red , 4 ) + ',g=' + hexStr ( FPColor . green , 4 ) + ',b=' + hexStr ( FPColor . blue , 4 ) + ',a=' + hexStr ( FPColor . alpha , 4 )

function QueryDescription ( AFlags : TRawImageQueryFlags ; AWidth : Integer = - 1 ; AHeight : integer = - 1 ) : TRawImageDescription:
    Exclude ( AFlags , riqfUpdate )
    Result {%H-} . Init
    QueryDescription ( Result , AFlags , AWidth , AHeight )

procedure QueryDescription ( var ADesc : TRawImageDescription ; AFlags : TRawImageQueryFlags ; AWidth : Integer = - 1 ; AHeight : integer = - 1 ):
    if RawImage_QueryDescription ( AFlags , ADesc ) then:
        if AWidth <> - 1 then:
            ADesc . Width := AWidth
        if AHeight <> - 1 then:
            ADesc . Height := AHeight
    else:
        if not ( riqfUpdate in AFlags ) then:
            ADesc . Init

function GetDescriptionFromDevice ( ADC : HDC ; AWidth , AHeight : integer ) : TRawImageDescription:
    Result {%H-} . Init
    if not RawImage_DescriptionFromDevice ( ADC , Result ) then:
        Exit
    if AWidth <> - 1 then:
        Result . Width := AWidth
    if AHeight <> - 1 then:
        Result . Height := AHeight

function GetDescriptionFromBitmap ( ABitmap : HBitmap ; AWidth : Integer = - 1 ; AHeight : integer = - 1 ) : TRawImageDescription:
    Result {%H-} . Init
    if not RawImage_DescriptionFromBitmap ( ABitmap , Result ) then:
        Exit
    if AWidth <> - 1 then:
        Result . Width := AWidth
    if AHeight <> - 1 then:
        Result . Height := AHeight

function AddAlphaToDescription ( var ADesc : TRawImageDescription ; APrec : Byte ) : Boolean:
    function CreateBitMask ( AShift , APrec : Byte ) : Cardinal; inline:
        Result := ( $FFFFFFFF shr ( 32 - APrec ) ) shl AShift
    var
        Mask : Cardinal
    Result := false
    if ADesc . AlphaPrec >= APrec then:
        Exit
    if ADesc . BitsPerPixel <> 32 then:
        Exit
    if ADesc . Depth <> 24 then:
        Exit

    Mask := CreateBitMask ( ADesc . RedShift , ADesc . RedPrec ) or CreateBitMask ( ADesc . GreenShift , ADesc . GreenPrec ) or CreateBitMask ( ADesc . BlueShift , ADesc . BluePrec )

    if ( Mask and $FF = 0 ) then:
        ADesc . AlphaShift := 0
        Result := True
    else if ( Mask and $FF000000 = 0 ) then:
        ADesc . AlphaShift := 24
        Result := True
    if Result then:
        ADesc . AlphaPrec := APrec
        ADesc . Depth := 32

procedure CheckAlphaDescription ( AImage : TFPCustomImage ):
    var
        Desc : TRawImageDescription
    if not ( AImage is TLazIntfImage ) then:
        Exit

    Desc := TLazIntfImage ( AImage ) . DataDescription
    if Desc . AlphaPrec >= 8 then:
        Exit

    if not AddAlphaToDescription ( Desc , 8 ) then:
        Desc . Init_BPP32_B8G8R8A8_BIO_TTB ( Desc . Width , Desc . Height )
        // copy mask description
        with TLazIntfImage ( AImage ) . DataDescription do:
            Desc . MaskBitsPerPixel := MaskBitsPerPixel
            Desc . MaskShift := MaskShift
            Desc . MaskLineEnd := MaskLineEnd
            Desc . MaskBitOrder := MaskBitOrder

    TLazIntfImage ( AImage ) . DataDescription := Desc

procedure DefaultReaderDescription ( AWidth , AHeight : Integer ; ADepth : Byte ; out ADesc : TRawImageDescription ):
    // Default description, assume 24bit for palettebased
    // Maybe when RawImage palette is supported, other descriptions need to be adjusted.

    ADesc . Init_BPP24_B8G8R8_M1_BIO_TTB ( AWidth , AHeight )

    case ADepth of:
        1:
            ADesc . Depth := 1
            ADesc . BitsPerPixel := 1
            ADesc . Format := ricfGray
            ADesc . LineEnd := rileWordBoundary
            ADesc . RedPrec := 1
            ADesc . RedShift := 0
            ADesc . GreenPrec := 1
            ADesc . GreenShift := 0
            ADesc . BluePrec := 1
            ADesc . BlueShift := 0
        2 .. 4:
            //      ADesc.Depth := 4;
            //      ADesc.BitsPerPixel := 4;
            ;
        5 .. 8:
            //      ADesc.Depth := 8;
            //      ADesc.BitsPerPixel := 8;
            ;
        9 .. 15:
            ADesc . Depth := 15
            ADesc . BitsPerPixel := 16
            ADesc . RedPrec := 5
            ADesc . RedShift := 10
            ADesc . GreenPrec := 5
            ADesc . GreenShift := 5
            ADesc . BluePrec := 5
            ADesc . BlueShift := 0
        16:
            ADesc . Depth := 16
            ADesc . BitsPerPixel := 16
            ADesc . RedPrec := 5
            ADesc . RedShift := 10
            ADesc . GreenPrec := 6
            ADesc . GreenShift := 5
            ADesc . BluePrec := 5
            ADesc . BlueShift := 0
        17 .. 24:
            // already default
            ;
        else:
            ADesc . Depth := 32
            ADesc . BitsPerPixel := 32
            ADesc . AlphaPrec := 8
            ADesc . AlphaShift := 24

// ReadRawImageBits_* routines are called multiple times, once for each channel
// Therefore Shift means the Shift in the raw image of the channel
// TheData points to beginning of the image data
// Position is the position in bytes to the start of the pixel in TheData
// Prec is the precision of the channel
// Bits is the value of the channel, which is the output

procedure ReadRawImageBits_1_2_4_BIO ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        OneByte : Byte
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    OneByte := P ^
    Bits := Word ( cardinal ( OneByte shr ( Shift + Position . Bit ) ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_1_2_4_BNIO ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        OneByte : Byte
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    OneByte := P ^
    Bits := Word ( cardinal ( OneByte shr ( Shift + 7 - Position . Bit ) ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_8 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        OneByte : Byte
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    OneByte := P ^
    Bits := Word ( cardinal ( OneByte shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_16 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        TwoBytes : Word
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    TwoBytes := PWord ( P ) ^
    Bits := Word ( cardinal ( TwoBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_ReversedBytes_16 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        TwoBytes : Word
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    TwoBytes := PWord ( P ) ^
    TwoBytes := ( TwoBytes shr 8 ) or ( ( TwoBytes and $ff ) shl 8 )
    // switch byte order
    Bits := Word ( cardinal ( TwoBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_24 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    {$ifdef Endian_Little}
    FourBytes := DWord ( PWord ( P ) ^ ) or ( DWord ( ( P + 2 ) ^ ) shl 16 )
    {$else}
    FourBytes := ( DWord ( PWord ( P ) ^ ) shl 8 ) or DWord ( ( P + 2 ) ^ )
    {$endif}
    Bits := Word ( cardinal ( FourBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_ReversedBytes_24 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    {$ifdef Endian_Little}
    FourBytes := ( DWord ( PWord ( P ) ^ ) shl 8 ) or DWord ( ( P + 2 ) ^ )
    {$else}
    FourBytes := DWord ( PWord ( P ) ^ ) or ( DWord ( ( P + 2 ) ^ ) shl 16 )
    {$endif}

    Bits := Word ( cardinal ( FourBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_32 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    FourBytes := PDWord ( P ) ^
    Bits := Word ( cardinal ( FourBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_ReversedBytes_32 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    FourBytes := PDWord ( P ) ^

    // switch byte order
    FourBytes := ( FourBytes shr 24 ) or ( ( FourBytes shr 8 ) and $FF00 ) or ( ( FourBytes and $ff00 ) shl 8 ) or ( ( FourBytes and $ff ) shl 24 )

    Bits := Word ( cardinal ( FourBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_48 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        EightBytes : QWord
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    {$ifdef Endian_Little}
    EightBytes := QWord ( PDWord ( P ) ^ ) or ( QWord ( PWord ( P + 4 ) ^ ) shl 32 )
    {$else}
    EightBytes := ( QWord ( PDWord ( P ) ^ ) shl 16 ) or QWord ( PWord ( P + 4 ) ^ )
    {$endif}
    Bits := Word ( cardinal ( EightBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_ReversedBytes_48 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        EightBytes : QWord
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    {$ifdef Endian_Little}
    EightBytes := ( QWord ( PDWord ( P ) ^ ) shl 16 ) or QWord ( PWord ( P + 4 ) ^ )
    {$else}
    EightBytes := QWord ( PDWord ( P ) ^ ) or ( QWord ( PWord ( P + 4 ) ^ ) shl 32 )
    {$endif}
    Bits := Word ( cardinal ( EightBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_64 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        EightBytes : QWord
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    EightBytes := PQWord ( P ) ^
    Bits := Word ( Cardinal ( EightBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure ReadRawImageBits_ReversedBytes_64 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        EightBytes : QWord
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    P := @ ( TheData [ Position . Byte ] )

    EightBytes := PQWord ( P ) ^

    // switch byte order
    EightBytes := swapendian ( EightBytes )

    Bits := Word ( Cardinal ( EightBytes shr Shift ) and PrecMask )

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure WriteRawImageBits_1_2_4_BIO ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        OneByte : Byte
        ShiftLeft : Integer
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    OneByte := P ^
    ShiftLeft := Shift + Position . Bit
    PrecMask := not ( PrecMask shl ShiftLeft )
    OneByte := OneByte and PrecMask
    // clear old
    OneByte := OneByte or ( Bits shl ShiftLeft )
    // set new
    P ^ := OneByte

procedure WriteRawImageBits_1_2_4_BNIO ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        OneByte : Byte
        ShiftLeft : Integer
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    OneByte := P ^
    ShiftLeft := Shift + 7 - Position . Bit
    PrecMask := not ( PrecMask shl ShiftLeft )
    OneByte := OneByte and PrecMask
    // clear old
    OneByte := OneByte or ( Bits shl ShiftLeft )
    // set new
    P ^ := OneByte

procedure WriteRawImageBits_8 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        OneByte : Byte
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    OneByte := P ^
    PrecMask := not ( PrecMask shl Shift )
    OneByte := OneByte and PrecMask
    // clear old
    OneByte := OneByte or ( Bits shl Shift )
    // set new
    P ^ := OneByte

procedure WriteRawImageBits_16 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        TwoBytes : Word
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    TwoBytes := PWord ( P ) ^
    PrecMask := not ( PrecMask shl Shift )
    TwoBytes := TwoBytes and PrecMask
    // clear old
    TwoBytes := TwoBytes or ( Bits shl Shift )
    // set new
    PWord ( P ) ^ := TwoBytes

procedure WriteRawImageBits_ReversedBytes_16 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        TwoBytes : Word
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    TwoBytes := PWord ( P ) ^
    TwoBytes := ( TwoBytes shr 8 ) or ( ( TwoBytes and $ff ) shl 8 )
    // switch byte order
    PrecMask := not ( PrecMask shl Shift )
    TwoBytes := TwoBytes and PrecMask
    // clear old
    TwoBytes := TwoBytes or ( Bits shl Shift )
    // set new
    TwoBytes := ( TwoBytes shr 8 ) or ( ( TwoBytes and $ff ) shl 8 )
    // switch byte order
    PWord ( P ) ^ := TwoBytes

procedure WriteRawImageBits_24 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    {$ifdef Endian_Little}
    FourBytes := DWord ( PWord ( P ) ^ ) or ( DWord ( ( P + 2 ) ^ ) shl 16 )
    {$else}
    FourBytes := ( DWord ( PWord ( P ) ^ ) shl 8 ) or DWord ( ( P + 2 ) ^ )
    {$endif}

    PrecMask := not ( PrecMask shl Shift )
    FourBytes := FourBytes and PrecMask
    // clear old
    FourBytes := FourBytes or cardinal ( Bits shl Shift )
    // set new

    {$ifdef Endian_little}
    PWord ( P ) ^ := Word ( FourBytes ) ; P [ 2 ] := Byte ( FourBytes shr 16 )
    {$else}
    PWord ( P ) ^ := Word ( FourBytes shr 8 )
    P [ 2 ] := Byte ( FourBytes )
    {$endif}

procedure WriteRawImageBits_ReversedBytes_24 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    {$ifdef Endian_Little}
    FourBytes := ( DWord ( PWord ( P ) ^ ) shl 8 ) or DWord ( P ^ )
    {$else}
    FourBytes := DWord ( PWord ( P ) ^ ) or ( DWord ( ( P + 2 ) ^ ) shl 16 )
    {$endif}

    PrecMask := not ( PrecMask shl Shift )
    FourBytes := FourBytes and PrecMask
    // clear old
    FourBytes := FourBytes or cardinal ( Bits shl Shift )
    // set new

    {$ifdef Endian_little}
    PWord ( P ) ^ := Word ( FourBytes shr 8 ) ; P ^ := Byte ( FourBytes )
    {$else}
    PWord ( P ) ^ := Word ( FourBytes )
    ( P + 2 ) ^ := Byte ( FourBytes shr 16 )
    {$endif}

procedure WriteRawImageBits_32 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    if Prec = 16 then:
        // fast update
        P := @ ( TheData [ Position . Byte ] )
        inc ( P , 2 - Shift shr 3 )
        PWORD ( P ) ^ := Bits
        Exit

    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    FourBytes := PDWord ( P ) ^
    PrecMask := not ( PrecMask shl Shift )
    FourBytes := FourBytes and PrecMask
    // clear old
    FourBytes := FourBytes or cardinal ( Bits shl Shift )
    // set new
    PDWord ( P ) ^ := FourBytes

procedure WriteRawImageBits_ReversedBytes_32 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : Cardinal
        FourBytes : Cardinal
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Cardinal ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    FourBytes := PDWord ( P ) ^

    // switch byte order
    FourBytes := ( FourBytes shr 24 ) or ( ( FourBytes shr 8 ) and $FF00 ) or ( ( FourBytes and $ff00 ) shl 8 ) or ( ( FourBytes and $ff ) shl 24 )

    PrecMask := not ( PrecMask shl Shift )
    FourBytes := FourBytes and PrecMask
    // clear old
    FourBytes := FourBytes or cardinal ( Bits shl Shift )
    // set new

    // switch byte order
    FourBytes := ( FourBytes shr 24 ) or ( ( FourBytes shr 8 ) and $FF00 ) or ( ( FourBytes and $ff00 ) shl 8 ) or ( ( FourBytes and $ff ) shl 24 )
    PDWord ( P ) ^ := FourBytes

procedure WriteRawImageBits_48 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : QWord
        EightBytes : QWord
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( QWord ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    {$ifdef Endian_Little}
    EightBytes := QWord ( PDWord ( P ) ^ ) or ( QWord ( PWord ( P + 4 ) ^ ) shl 32 )
    {$else}
    EightBytes := ( QWord ( PDWord ( P ) ^ ) shl 16 ) or QWord ( PWord ( P + 4 ) ^ )
    {$endif}

    PrecMask := not ( PrecMask shl Shift )
    EightBytes := EightBytes and PrecMask
    // clear old
    EightBytes := EightBytes or QWord ( Bits ) shl Shift
    // set new

    {$ifdef Endian_little}
    PDWord ( P ) ^ := DWord ( EightBytes )
    PWord ( P + 4 ) ^ := Word ( EightBytes shr 32 )
    {$else}
    PDWord ( P ) ^ := DWord ( EightBytes shr 16 )
    PWord ( P + 4 ) ^ := Word ( EightBytes )
    {$endif}

procedure WriteRawImageBits_ReversedBytes_48 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : QWord
        EightBytes : QWord
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( QWord ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    {$ifdef Endian_Little}
    EightBytes := ( QWord ( PDWord ( P ) ^ ) shl 16 ) or QWord ( PWord ( P + 4 ) ^ )
    {$else}
    EightBytes := QWord ( PDWord ( P ) ^ ) or ( QWord ( PWord ( P + 4 ) ^ ) shl 32 )
    {$endif}

    PrecMask := not ( PrecMask shl Shift )
    EightBytes := EightBytes and PrecMask
    // clear old
    EightBytes := EightBytes or QWord ( Bits ) shl Shift
    // set new

    {$ifdef Endian_little}
    PDWord ( P ) ^ := DWord ( EightBytes shr 16 )
    PWord ( P + 4 ) ^ := Word ( EightBytes )
    {$else}
    PDWord ( P ) ^ := DWord ( EightBytes )
    PWord ( P + 4 ) ^ := Word ( EightBytes shr 32 )
    {$endif}

procedure WriteRawImageBits_64 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : QWord
        EightBytes : QWord
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( Qword ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    EightBytes := PQWord ( P ) ^
    PrecMask := not ( PrecMask shl Shift )
    EightBytes := EightBytes and PrecMask
    // clear old
    EightBytes := EightBytes or QWord ( Bits ) shl Shift
    // set new
    PQWord ( P ) ^ := EightBytes

procedure WriteRawImageBits_ReversedBytes_64 ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):
    var
        P : PByte
        PrecMask : QWord
        EightBytes : QWord
    P := @ ( TheData [ Position . Byte ] )
    PrecMask := ( QWord ( 1 ) shl Prec ) - 1
    Bits := Bits shr ( 16 - Prec )

    EightBytes := PQWord ( P ) ^

    // switch byte order
    EightBytes := swapendian ( EightBytes )

    PrecMask := not ( PrecMask shl Shift )
    EightBytes := EightBytes and PrecMask
    // clear old
    EightBytes := EightBytes or QWord ( Bits ) shl Shift
    // set new

    // switch byte order
    EightBytes := swapendian ( EightBytes )
    PQWord ( P ) ^ := EightBytes

procedure ReadRawImageBits_NULL ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; var Bits : word ):
    Bits := 0

    if Prec < 16 then:
        // add missing bits
        Bits := ( Bits shl ( 16 - Prec ) )
        Bits := Bits or MissingBits [ Prec , Bits shr 13 ]

procedure WriteRawImageBits_NULL ( TheData : PByte ; const Position : TRawImagePosition ; Prec , Shift : cardinal ; Bits : word ):

{ TLazIntfImage }

procedure TLazIntfImage . SetDataDescription ( const ADescription : TRawImageDescription ):
    if CompareMem ( @ FRawImage . Description , @ ADescription , SizeOf ( TRawImageDescription ) ) then:
        Exit

    CheckDescription ( ADescription , True )
    BeginUpdate
    try:
        FreeData
        FRawImage . Description := ADescription
        ChooseGetSetColorFunctions
        InternalSetSize ( ADescription . Width , ADescription . Height )
        CreateData
    finally:
        EndUpdate

procedure TLazIntfImage . ChooseRawBitsProc ( BitsPerPixel : cardinal ; ByteOrder : TRawImageByteOrder ; BitOrder : TRawImageBitOrder ; out ProcReadRawImageBits : TOnReadRawImageBits ; out ProcWriteRawImageBits : TOnWriteRawImageBits ):
    case BitsPerPixel of:

        1 , 2 , 4:
            if BitOrder = riboBitsInOrder then:
                ProcReadRawImageBits := @ ReadRawImageBits_1_2_4_BIO
                ProcWriteRawImageBits := @ WriteRawImageBits_1_2_4_BIO
            else:
                ProcReadRawImageBits := @ ReadRawImageBits_1_2_4_BNIO
                ProcWriteRawImageBits := @ WriteRawImageBits_1_2_4_BNIO

        8:
            ProcReadRawImageBits := @ ReadRawImageBits_8
            ProcWriteRawImageBits := @ WriteRawImageBits_8

        16:
            if DefaultByteOrder = ByteOrder then:
                ProcReadRawImageBits := @ ReadRawImageBits_16
                ProcWriteRawImageBits := @ WriteRawImageBits_16
            else:
                ProcReadRawImageBits := @ ReadRawImageBits_ReversedBytes_16
                ProcWriteRawImageBits := @ WriteRawImageBits_ReversedBytes_16

        24:
            if DefaultByteOrder = ByteOrder then:
                ProcReadRawImageBits := @ ReadRawImageBits_24
                ProcWriteRawImageBits := @ WriteRawImageBits_24
            else:
                ProcReadRawImageBits := @ ReadRawImageBits_ReversedBytes_24
                ProcWriteRawImageBits := @ WriteRawImageBits_ReversedBytes_24

        32:
            if DefaultByteOrder = ByteOrder then:
                ProcReadRawImageBits := @ ReadRawImageBits_32
                ProcWriteRawImageBits := @ WriteRawImageBits_32
            else:
                ProcReadRawImageBits := @ ReadRawImageBits_ReversedBytes_32
                ProcWriteRawImageBits := @ WriteRawImageBits_ReversedBytes_32

        48:
            if DefaultByteOrder = ByteOrder then:
                ProcReadRawImageBits := @ ReadRawImageBits_48
                ProcWriteRawImageBits := @ WriteRawImageBits_48
            else:
                ProcReadRawImageBits := @ ReadRawImageBits_ReversedBytes_48
                ProcWriteRawImageBits := @ WriteRawImageBits_ReversedBytes_48

        64:
            if DefaultByteOrder = ByteOrder then:
                ProcReadRawImageBits := @ ReadRawImageBits_64
                ProcWriteRawImageBits := @ WriteRawImageBits_64
            else:
                ProcReadRawImageBits := @ ReadRawImageBits_ReversedBytes_64
                ProcWriteRawImageBits := @ WriteRawImageBits_ReversedBytes_64

        else:
            {$IFNDEF DisableChecks}
            DebugLn ( 'WARNING: TLazIntfImage.ChooseRawBitsProc Unsupported BitsPerPixel=' , dbgs ( BitsPerPixel ) )
            {$ENDIF}
            ProcReadRawImageBits := @ ReadRawImageBits_NULL
            ProcWriteRawImageBits := @ WriteRawImageBits_NULL

procedure TLazIntfImage . ChooseGetSetColorFunctions:

    function ChooseRGBA_32Bpp : Boolean:
        var
            Positions : Byte
        Result := False
        with FRawImage . Description do:
            if Depth <> 32 then:
                Exit
            if BitsPerPixel <> 32 then:
                Exit
            if LineOrder <> riloTopToBottom then:
                Exit
            if AlphaPrec <> 8 then:
                Exit
            if RedPrec <> 8 then:
                Exit
            if GreenPrec <> 8 then:
                Exit
            if BluePrec <> 8 then:
                Exit
            if AlphaShift and 7 <> 0 then:
                Exit
            if RedShift and 7 <> 0 then:
                Exit
            if GreenShift and 7 <> 0 then:
                Exit
            if BlueShift and 7 <> 0 then:
                Exit

            Positions := ( ( ( AlphaShift shr 3 ) and 3 ) shl 6 or ( ( RedShift shr 3 ) and 3 ) shl 4 or ( ( GreenShift shr 3 ) and 3 ) shl 2 or ( ( BlueShift shr 3 ) and 3 ) ) and $FF

            if ByteOrder = riboMSBFirst then:
                Positions := not Positions
            // reverse positions

        // the locations of A,R,G,B are now coded in 2 bits each: AARRGGBB
        // the 2-bit value (0..3) represents the location of the channel,
        // counting from left
        case Positions of:
            {AARRGGBB}
            %00011011:
                FGetInternalColorProc := @ GetColor_BPP32_A8R8G8B8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_A8R8G8B8_BIO_TTB
            {AARRGGBB}
            %00111001:
                FGetInternalColorProc := @ GetColor_BPP32_A8B8G8R8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_A8B8G8R8_BIO_TTB
            {AARRGGBB}
            %00100111:
                FGetInternalColorProc := @ GetColor_BPP32_A8G8R8B8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_A8G8R8B8_BIO_TTB
            {AARRGGBB}
            %00110110:
                FGetInternalColorProc := @ GetColor_BPP32_A8G8B8R8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_A8G8B8R8_BIO_TTB
            {AARRGGBB}
            %00011110:
                FGetInternalColorProc := @ GetColor_BPP32_A8R8B8G8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_A8R8B8G8_BIO_TTB
            {AARRGGBB}
            %00101101:
                FGetInternalColorProc := @ GetColor_BPP32_A8B8R8G8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_A8B8R8G8_BIO_TTB
            {AARRGGBB}
            %11100100:
                FGetInternalColorProc := @ GetColor_BPP32_B8G8R8A8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_B8G8R8A8_BIO_TTB
            {AARRGGBB}
            %11000110:
                FGetInternalColorProc := @ GetColor_BPP32_R8G8B8A8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_R8G8B8A8_BIO_TTB
            {AARRGGBB}
            %11100001:
                FGetInternalColorProc := @ GetColor_BPP32_G8B8R8A8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_G8B8R8A8_BIO_TTB
            {AARRGGBB}
            %11010010:
                FGetInternalColorProc := @ GetColor_BPP32_G8R8B8A8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_G8R8B8A8_BIO_TTB
            {AARRGGBB}
            %11011000:
                FGetInternalColorProc := @ GetColor_BPP32_B8R8G8A8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_B8R8G8A8_BIO_TTB
            {AARRGGBB}
            %11001001:
                FGetInternalColorProc := @ GetColor_BPP32_R8B8G8A8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_R8B8G8A8_BIO_TTB
            else:
                Exit
        Result := True

    function ChooseRGB_32Bpp : Boolean:
        var
            Positions : Byte
        Result := False
        with FRawImage . Description do:
            if Depth <> 24 then:
                Exit
            if BitsPerPixel <> 32 then:
                Exit
            if LineOrder <> riloTopToBottom then:
                Exit
            if RedPrec <> 8 then:
                Exit
            if GreenPrec <> 8 then:
                Exit
            if BluePrec <> 8 then:
                Exit
            if RedShift and 7 <> 0 then:
                Exit
            if GreenShift and 7 <> 0 then:
                Exit
            if BlueShift and 7 <> 0 then:
                Exit

            Positions := ( ( ( RedShift shr 3 ) and 3 ) shl 4 or ( ( GreenShift shr 3 ) and 3 ) shl 2 or ( ( BlueShift shr 3 ) and 3 ) ) and $FF

            if ByteOrder = riboMSBFirst then:
                Positions := not Positions and %00111111
            // reverse positions

        // the locations of R,G,B are now coded in 2 bits each: xxRRBBGG
        // the 2-bit value (0..3) represents the location of the channel,
        // counting from left
        case Positions of:
            {xxRRGGBB}
            %00011011:
                FGetInternalColorProc := @ GetColor_BPP32_X8R8G8B8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_X8R8G8B8_BIO_TTB
            {xxRRGGBB}
            %00111001:
                FGetInternalColorProc := @ GetColor_BPP32_X8B8G8R8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_X8B8G8R8_BIO_TTB
            {xxRRGGBB}
            %00100111:
                FGetInternalColorProc := @ GetColor_BPP32_X8G8R8B8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_X8G8R8B8_BIO_TTB
            {xxRRGGBB}
            %00110110:
                FGetInternalColorProc := @ GetColor_BPP32_X8G8B8R8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_X8G8B8R8_BIO_TTB
            {xxRRGGBB}
            %00011110:
                FGetInternalColorProc := @ GetColor_BPP32_X8R8B8G8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_X8R8B8G8_BIO_TTB
            {xxRRGGBB}
            %00101101:
                FGetInternalColorProc := @ GetColor_BPP32_X8B8R8G8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_X8B8R8G8_BIO_TTB
            {xxRRGGBB}
            %00100100:
                FGetInternalColorProc := @ GetColor_BPP32_B8G8R8X8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_B8G8R8X8_BIO_TTB
            {xxRRGGBB}
            %00000110:
                FGetInternalColorProc := @ GetColor_BPP32_R8G8B8X8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_R8G8B8X8_BIO_TTB
            {xxRRGGBB}
            %00100001:
                FGetInternalColorProc := @ GetColor_BPP32_G8B8R8X8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_G8B8R8X8_BIO_TTB
            {xxRRGGBB}
            %00010010:
                FGetInternalColorProc := @ GetColor_BPP32_G8R8B8X8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_G8R8B8X8_BIO_TTB
            {xxRRGGBB}
            %00011000:
                FGetInternalColorProc := @ GetColor_BPP32_B8R8G8X8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_B8R8G8X8_BIO_TTB
            {xxRRGGBB}
            %00001001:
                FGetInternalColorProc := @ GetColor_BPP32_R8B8G8X8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP32_R8B8G8X8_BIO_TTB
            else:
                Exit
        Result := True

    function ChooseRGB_24Bpp : Boolean:
        var
            Positions : Byte
        Result := False
        with FRawImage . Description do:
            if Depth <> 24 then:
                Exit
            if BitsPerPixel <> 24 then:
                Exit
            if LineOrder <> riloTopToBottom then:
                Exit
            if RedPrec <> 8 then:
                Exit
            if GreenPrec <> 8 then:
                Exit
            if BluePrec <> 8 then:
                Exit
            if RedShift and 7 <> 0 then:
                Exit
            if GreenShift and 7 <> 0 then:
                Exit
            if BlueShift and 7 <> 0 then:
                Exit

            if ByteOrder = riboMSBFirst then:
                Positions := ( ( 2 - ( ( RedShift shr 3 ) and 3 ) ) shl 4 or ( 2 - ( ( GreenShift shr 3 ) and 3 ) ) shl 2 or ( 2 - ( ( BlueShift shr 3 ) and 3 ) ) ) and $FF
            else:
                Positions := ( ( ( RedShift shr 3 ) and 3 ) shl 4 or ( ( GreenShift shr 3 ) and 3 ) shl 2 or ( ( BlueShift shr 3 ) and 3 ) ) and $FF

        // the locations of R,G,B are now coded in 2 bits each: xxRRBBGG
        // the 2-bit value (0..3) represents the location of the channel,
        // counting from left
        case Positions of:
            {xxRRGGBB}
            %00100100:
                FGetInternalColorProc := @ GetColor_BPP24_B8G8R8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP24_B8G8R8_BIO_TTB
            {xxRRGGBB}
            %00000110:
                FGetInternalColorProc := @ GetColor_BPP24_R8G8B8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP24_R8G8B8_BIO_TTB
            {xxRRGGBB}
            %00100001:
                FGetInternalColorProc := @ GetColor_BPP24_G8B8R8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP24_G8B8R8_BIO_TTB
            {xxRRGGBB}
            %00010010:
                FGetInternalColorProc := @ GetColor_BPP24_G8R8B8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP24_G8R8B8_BIO_TTB
            {xxRRGGBB}
            %00011000:
                FGetInternalColorProc := @ GetColor_BPP24_B8R8G8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP24_B8R8G8_BIO_TTB
            {xxRRGGBB}
            %00001001:
                FGetInternalColorProc := @ GetColor_BPP24_R8B8G8_BIO_TTB
                FSetInternalColorProc := @ SetColor_BPP24_R8B8G8_BIO_TTB
            else:
                Exit
        Result := True

    procedure ChooseRGBAFunctions:
        with FRawImage . Description do:
            ChooseRawBitsProc ( BitsPerPixel , ByteOrder , BitOrder , FReadRawImageBits , FWriteRawImageBits )

            if AlphaPrec > 0 then:
                FGetInternalColorProc := @ GetColor_RGBA_NoPalette
                FSetInternalColorProc := @ SetColor_RGBA_NoPalette
            else:
                FGetInternalColorProc := @ GetColor_RGB_NoPalette
                FSetInternalColorProc := @ SetColor_RGB_NoPalette

    // Default: use the generic functions, that can handle all kinds of RawImages
    FGetInternalColorProc := @ GetColor_Generic
    FSetInternalColorProc := @ SetColor_Generic

    if FUpdateCount > 0 then:
        FGetSetColorFunctionsUpdateNeeded := true
        Exit
    FGetSetColorFunctionsUpdateNeeded := false

    with FRawImage . Description do:
        if MaskBitsPerPixel > 0 then:
            ChooseRawBitsProc ( MaskBitsPerPixel , ByteOrder , MaskBitOrder , FMaskReadRawImageBits , FMaskWriteRawImageBits )

        if PaletteColorCount = 0 then:
            case Format of:
                ricfRGBA:
                    if not ( ChooseRGBA_32Bpp or ChooseRGB_32Bpp or ChooseRGB_24Bpp ) then:
                        ChooseRGBAFunctions
                ricfGray:
                    ChooseRawBitsProc ( BitsPerPixel , ByteOrder , BitOrder , FReadRawImageBits , FWriteRawImageBits )

                    if AlphaPrec = 0 then:
                        FGetInternalColorProc := @ GetColor_Gray_NoPalette
                        FSetInternalColorProc := @ SetColor_Gray_NoPalette
                    else:
                        FGetInternalColorProc := @ GetColor_GrayAlpha_NoPalette
                        FSetInternalColorProc := @ SetColor_GrayAlpha_NoPalette
        else:
            // palette
            // ToDo
            {$IFNDEF DisableChecks}
            DebugLn ( 'WARNING: TLazIntfImage.ChooseGetSetColorFunctions Palette is unsupported' )
            {$ENDIF}

procedure TLazIntfImage . GetColor_Generic ( x , y : integer ; out Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )

    if FRawImage . Description . PaletteColorCount = 0 then:
        FRawimage . ReadChannels ( Position , Value . Red , Value . Green , Value . Blue , Value . Alpha )
    else:
        // ToDo: read index, then palette
        Value . Red := 0
        Value . Green := 0
        Value . Blue := 0
        Value . Alpha := 0

procedure TLazIntfImage . GetMask_Generic ( x , y : integer ; out AValue : Boolean ):
    var
        Position : TRawImagePosition
    if FRawImage . Description . MaskBitsPerPixel = 0 then:
        Avalue := False
    else:
        GetXYMaskPosition ( x , y , Position )
        FRawimage . ReadMask ( Position , AValue )

procedure TLazIntfImage . SetColor_Generic ( x , y : integer ; const Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )

    if FRawImage . Description . PaletteColorCount = 0 then:
        FRawImage . WriteChannels ( Position , Value . Red , Value . Green , Value . Blue , Value . Alpha )
    else:
        // ToDo: Palette

procedure TLazIntfImage . SetMask_Generic ( x , y : integer ; const AValue : Boolean ):
    var
        Position : TRawImagePosition
    if FRawImage . Description . MaskBitsPerPixel = 0 then:
        Exit

    GetXYMaskPosition ( x , y , Position )
    FRawImage . WriteMask ( Position , AValue )

procedure TLazIntfImage . GetColor_RGBA_NoPalette ( x , y : integer ; out Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FReadRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )
        FReadRawImageBits ( FRawImage . Data , Position , GreenPrec , GreenShift , Value . Green )
        FReadRawImageBits ( FRawImage . Data , Position , BluePrec , BlueShift , Value . Blue )
        FReadRawImageBits ( FRawImage . Data , Position , AlphaPrec , AlphaShift , Value . Alpha )

procedure TLazIntfImage . GetColor_RGB_NoPalette ( x , y : integer ; out Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FReadRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )
        FReadRawImageBits ( FRawImage . Data , Position , GreenPrec , GreenShift , Value . Green )
        FReadRawImageBits ( FRawImage . Data , Position , BluePrec , BlueShift , Value . Blue )
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_Gray_NoPalette ( x , y : integer ; out Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FReadRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )
    Value . Green := Value . Red
    Value . Blue := Value . Red
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_GrayAlpha_NoPalette ( x , y : integer ; out Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FReadRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )
        FReadRawImageBits ( FRawImage . Data , Position , AlphaPrec , AlphaShift , Value . Alpha )
    Value . Green := Value . Red
    Value . Blue := Value . Red

procedure TLazIntfImage . GetColor_BPP32_A8B8G8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Ah := B0
        VBytes . Al := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Gh := B3
        VBytes . Gl := B3

procedure TLazIntfImage . GetColor_BPP32_A8B8R8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Ah := B0
        VBytes . Al := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Gh := B3
        VBytes . Gl := B3

procedure TLazIntfImage . GetColor_BPP32_A8G8B8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Ah := B0
        VBytes . Al := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
        VBytes . Rh := B3
        VBytes . Rl := B3

procedure TLazIntfImage . GetColor_BPP32_A8G8R8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Ah := B0
        VBytes . Al := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Bh := B3
        VBytes . Bl := B3

procedure TLazIntfImage . GetColor_BPP32_A8R8B8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Ah := B0
        VBytes . Al := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
        VBytes . Gh := B3
        VBytes . Gl := B3

procedure TLazIntfImage . GetColor_BPP32_A8R8G8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Ah := B0
        VBytes . Al := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
        VBytes . Bh := B3
        VBytes . Bl := B3

procedure TLazIntfImage . GetColor_BPP32_B8G8R8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Bh := B0
        VBytes . Bl := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Ah := B3
        VBytes . Al := B3

procedure TLazIntfImage . GetColor_BPP32_B8R8G8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Bh := B0
        VBytes . Bl := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
        VBytes . Ah := B3
        VBytes . Al := B3

procedure TLazIntfImage . GetColor_BPP32_G8B8R8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Gh := B0
        VBytes . Gl := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Ah := B3
        VBytes . Al := B3

procedure TLazIntfImage . GetColor_BPP32_G8R8B8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Gh := B0
        VBytes . Gl := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
        VBytes . Ah := B3
        VBytes . Al := B3

procedure TLazIntfImage . GetColor_BPP32_R8B8G8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Rh := B0
        VBytes . Rl := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
        VBytes . Ah := B3
        VBytes . Al := B3

procedure TLazIntfImage . GetColor_BPP32_R8G8B8A8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Rh := B0
        VBytes . Rl := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
        VBytes . Ah := B3
        VBytes . Al := B3

procedure TLazIntfImage . GetColor_BPP32_X8B8G8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Gh := B3
        VBytes . Gl := B3
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_X8B8R8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Gh := B3
        VBytes . Gl := B3
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_X8G8B8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
        VBytes . Rh := B3
        VBytes . Rl := B3
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_X8G8R8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
        VBytes . Bh := B3
        VBytes . Bl := B3
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_X8R8B8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
        VBytes . Gh := B3
        VBytes . Gl := B3
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_X8R8G8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
        VBytes . Bh := B3
        VBytes . Bl := B3
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_B8G8R8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Bh := B0
        VBytes . Bl := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_B8R8G8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Bh := B0
        VBytes . Bl := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_G8B8R8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Gh := B0
        VBytes . Gl := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_G8R8B8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Gh := B0
        VBytes . Gl := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_R8B8G8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Rh := B0
        VBytes . Rl := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP32_R8G8B8X8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        VBytes . Rh := B0
        VBytes . Rl := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP24_B8G8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=24 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=24
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        VBytes . Bh := B0
        VBytes . Bl := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP24_B8R8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=24 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=24
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        VBytes . Bh := B0
        VBytes . Bl := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP24_G8B8R8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=24 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=24
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        VBytes . Gh := B0
        VBytes . Gl := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Rh := B2
        VBytes . Rl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP24_G8R8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=24 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=24
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        VBytes . Gh := B0
        VBytes . Gl := B0
        VBytes . Rh := B1
        VBytes . Rl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP24_R8B8G8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=24 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=24
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        VBytes . Rh := B0
        VBytes . Rl := B0
        VBytes . Bh := B1
        VBytes . Bl := B1
        VBytes . Gh := B2
        VBytes . Gl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_BPP24_R8G8B8_BIO_TTB ( x , y : integer ; out Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=24 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=24
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        VBytes . Rh := B0
        VBytes . Rl := B0
        VBytes . Gh := B1
        VBytes . Gl := B1
        VBytes . Bh := B2
        VBytes . Bl := B2
    // no alpha -> set opaque
    Value . Alpha := high ( Value . Alpha )

procedure TLazIntfImage . GetColor_NULL ( x , y : integer ; out Value : TFPColor ):
    //var
    //  Position: TRawImagePosition;
    //  GetXYDataPosition(x,y,Position);
    Value . Red := 0
    Value . Green := 0
    Value . Blue := 0
    Value . Alpha := 0

procedure TLazIntfImage . SetColor_RGBA_NoPalette ( x , y : integer ; const Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FWriteRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )
        FWriteRawImageBits ( FRawImage . Data , Position , GreenPrec , GreenShift , Value . Green )
        FWriteRawImageBits ( FRawImage . Data , Position , BluePrec , BlueShift , Value . Blue )
        FWriteRawImageBits ( FRawImage . Data , Position , AlphaPrec , AlphaShift , Value . Alpha )

procedure TLazIntfImage . SetColor_RGB_NoPalette ( x , y : integer ; const Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FWriteRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )
        FWriteRawImageBits ( FRawImage . Data , Position , GreenPrec , GreenShift , Value . Green )
        FWriteRawImageBits ( FRawImage . Data , Position , BluePrec , BlueShift , Value . Blue )
    // no alpha -> ignore

procedure TLazIntfImage . SetColor_Gray_NoPalette ( x , y : integer ; const Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FWriteRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )

procedure TLazIntfImage . SetColor_GrayAlpha_NoPalette ( x , y : integer ; const Value : TFPColor ):
    var
        Position : TRawImagePosition
    GetXYDataPosition ( x , y , Position )
    with FRawImage . Description do:
        FWriteRawImageBits ( FRawImage . Data , Position , RedPrec , RedShift , Value . Red )
        FWriteRawImageBits ( FRawImage . Data , Position , AlphaPrec , AlphaShift , Value . Alpha )

procedure TLazIntfImage . SetColor_NULL ( x , y : integer ; const Value : TFPColor ):
    // NULL, not implemented

procedure TLazIntfImage . SetColor_BPP32_A8R8G8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Ah
        B1 := VBytes . Rh
        B2 := VBytes . Gh
        B3 := VBytes . Bh

procedure TLazIntfImage . SetColor_BPP32_A8B8G8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Ah
        B1 := VBytes . Bh
        B2 := VBytes . Gh
        B3 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP32_A8B8R8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Ah
        B1 := VBytes . Bh
        B2 := VBytes . Rh
        B3 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP32_A8G8B8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Ah
        B1 := VBytes . Gh
        B2 := VBytes . Bh
        B3 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP32_A8G8R8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Ah
        B1 := VBytes . Gh
        B2 := VBytes . Rh
        B3 := VBytes . Bh

procedure TLazIntfImage . SetColor_BPP32_A8R8B8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Ah
        B1 := VBytes . Rh
        B2 := VBytes . Bh
        B3 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP32_B8G8R8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Bh
        B1 := VBytes . Gh
        B2 := VBytes . Rh
        B3 := VBytes . Ah

procedure TLazIntfImage . SetColor_BPP32_B8R8G8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Bh
        B1 := VBytes . Rh
        B2 := VBytes . Gh
        B3 := VBytes . Ah

procedure TLazIntfImage . SetColor_BPP32_G8B8R8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Gh
        B1 := VBytes . Bh
        B2 := VBytes . Rh
        B3 := VBytes . Ah

procedure TLazIntfImage . SetColor_BPP32_G8R8B8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Gh
        B1 := VBytes . Rh
        B2 := VBytes . Bh
        B3 := VBytes . Ah

procedure TLazIntfImage . SetColor_BPP32_R8B8G8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Rh
        B1 := VBytes . Bh
        B2 := VBytes . Gh
        B3 := VBytes . Ah

procedure TLazIntfImage . SetColor_BPP32_R8G8B8A8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Rh
        B1 := VBytes . Gh
        B2 := VBytes . Bh
        B3 := VBytes . Ah

procedure TLazIntfImage . SetColor_BPP32_X8R8G8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B1 := VBytes . Rh
        B2 := VBytes . Gh
        B3 := VBytes . Bh

procedure TLazIntfImage . SetColor_BPP32_X8B8G8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B1 := VBytes . Bh
        B2 := VBytes . Gh
        B3 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP32_X8B8R8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B1 := VBytes . Bh
        B2 := VBytes . Rh
        B3 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP32_X8G8B8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B1 := VBytes . Gh
        B2 := VBytes . Bh
        B3 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP32_X8G8R8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B1 := VBytes . Gh
        B2 := VBytes . Rh
        B3 := VBytes . Bh

procedure TLazIntfImage . SetColor_BPP32_X8R8B8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B1 := VBytes . Rh
        B2 := VBytes . Bh
        B3 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP32_B8G8R8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Bh
        B1 := VBytes . Gh
        B2 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP32_B8R8G8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Bh
        B1 := VBytes . Rh
        B2 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP32_G8B8R8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Gh
        B1 := VBytes . Bh
        B2 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP32_G8R8B8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Gh
        B1 := VBytes . Rh
        B2 := VBytes . Bh

procedure TLazIntfImage . SetColor_BPP32_R8B8G8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Rh
        B1 := VBytes . Bh
        B2 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP32_R8G8B8X8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x shl 2 ) ) ^ do:
        B0 := VBytes . Rh
        B1 := VBytes . Gh
        B2 := VBytes . Bh

procedure TLazIntfImage . SetColor_BPP24_B8G8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        B0 := VBytes . Bh
        B1 := VBytes . Gh
        B2 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP24_B8R8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        B0 := VBytes . Bh
        B1 := VBytes . Rh
        B2 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP24_G8B8R8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        B0 := VBytes . Gh
        B1 := VBytes . Bh
        B2 := VBytes . Rh

procedure TLazIntfImage . SetColor_BPP24_G8R8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        B0 := VBytes . Gh
        B1 := VBytes . Rh
        B2 := VBytes . Bh

procedure TLazIntfImage . SetColor_BPP24_R8B8G8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        B0 := VBytes . Rh
        B1 := VBytes . Bh
        B2 := VBytes . Gh

procedure TLazIntfImage . SetColor_BPP24_R8G8B8_BIO_TTB ( x , y : integer ; const Value : TFPColor ):
    // Format=ricfRGBA HasPalette=false Depth=32 PaletteColorCount=0
    // BitOrder=riboBitsInOrder LineOrder=riloTopToBottom
    // BitsPerPixel=32
    var
        VBytes : TFPColorBytes absolute Value
    with PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte + ( x * 3 ) ) ^ do:
        B0 := VBytes . Rh
        B1 := VBytes . Gh
        B2 := VBytes . Bh

function TLazIntfImage . GetTColors ( x , y : integer ) : TGraphicsColor:
    Result := FPColorToTColor ( Colors [ x , y ] )

procedure TLazIntfImage . SetTColors ( x , y : integer ; const AValue : TGraphicsColor ):
    Colors [ x , y ] := TColorToFPColor ( AValue )

procedure TLazIntfImage . SetUsePalette ( Value : boolean ):
    inherited
    // we can SetUsePalette(False);  // Can't handle palettes at the moment

procedure TLazIntfImage . SetInternalColor ( x , y : integer ; const Value : TFPColor ):
    {if (x=0) and (y=0) then begin
    // a common bug in the readers is that Alpha is reversed
    DebugLn('TLazIntfImage.SetInternalColor ',x,',',y,' ',Value.Red,',',Value.Green,',',Value.Blue,',',Value.Alpha);
    if Value.Alpha<>alphaOpaque then
      RaiseGDBException('');
  end;}
    FSetInternalColorProc ( x , y , Value )
    {if y=Height-1 then
    DebugLn(['TLazIntfImage.SetInternalColor x=',x,' y=',y,' ',dbgs(Value),' ',dbgs(GetInternalColor(x,y))]);}

function TLazIntfImage . GetInternalColor ( x , y : integer ) : TFPColor:
    FGetInternalColorProc ( x , y , Result )

procedure TLazIntfImage . SetInternalPixel ( x , y : integer ; Value : integer ):
    if Palette = nil then:
        Exit
    if FRawImage . Description . PaletteColorCount = 0 then:
        // Non palettebased image so set the color
        SetInternalColor ( x , y , Palette . Color [ Value ] )
    else:
        // TODO: Setting of palette colors

procedure TLazIntfImage . SetMasked ( x , y : integer ; const AValue : Boolean ):
    //  CheckIndex(x,y);
    SetMask_Generic ( x , y , AValue )
    FMaskSet := FMaskSet or AValue

function TLazIntfImage . GetInternalPixel ( x , y : integer ) : integer:
    if Palette = nil then:
        Exit ( 0 )

    if FRawImage . Description . PaletteColorCount = 0 then:
        // Non palettebased image so lookup the color
        Result := Palette . IndexOf ( GetInternalColor ( x , y ) )
    else:
        // TODO: Setting of palette colors
        Result := 0

function TLazIntfImage . GetMasked ( x , y : integer ) : Boolean:
    //  CheckIndex (x,y);
    GetMask_Generic ( x , y , Result )

procedure TLazIntfImage . FreeData:
    //DebugLn(Format('[TLazIntfImage.FreeData] Self=%x Data=%x', [PtrUInt(Self), PtrUInt(FRawImage.Data)]));
    if FDataOwner then:
        ReallocMem ( FRawImage . Data , 0 )
    else:
        FRawImage . Data := nil
    FRawImage . DataSize := 0

    if FLineStarts <> nil then:
        Dispose ( FLineStarts )
    FLineStarts := nil

    if FDataOwner and ( FRawImage . Mask <> nil ) then:
        ReallocMem ( FRawImage . Mask , 0 )
    else:
        FRawImage . Mask := nil
    FRawImage . MaskSize := 0

    if FMaskLineStarts <> nil then:
        Dispose ( FMaskLineStarts )
    FMaskLineStarts := nil
    FMaskSet := False

    if FDataOwner and ( FRawImage . Palette <> nil ) then:
        ReallocMem ( FRawImage . Palette , 0 )
    else:
        FRawImage . Palette := nil
    FRawImage . PaletteSize := 0

    // old RawImage data has been cleared/destroyed => so new data must be owned by us
    FDataOwner := True

procedure TLazIntfImage . CreateData:
    if FUpdateCount > 0 then:
        FCreateAllDataNeeded := True
        Exit
    FCreateAllDataNeeded := False

    FreeData

    New ( FLineStarts )
    FLineStarts ^ . Init ( Width , Height , FRawImage . Description . BitsPerPixel , FRawImage . Description . LineEnd , FRawImage . Description . LineOrder )
    New ( FMaskLineStarts )
    FMaskLineStarts ^ . Init ( Width , Height , FRawImage . Description . MaskBitsPerPixel , FRawImage . Description . MaskLineEnd , FRawImage . Description . LineOrder )

    FRawImage . CreateData ( False )

function TLazIntfImage . HasTransparency : boolean:
    Result := FMaskSet or FRawImage . IsTransparent ( True )

function TLazIntfImage . HasMask : boolean:
    Result := FMaskSet

procedure TLazIntfImage . SetDataDescriptionKeepData ( const ADescription : TRawImageDescription ):
    FRawImage . Description := ADescription

constructor TLazIntfImage . Create ( AWidth , AHeight : integer ):
    Create ( AWidth , AHeight , [ ] )

constructor TLazIntfImage . Create ( AWidth , AHeight : integer ; AFlags : TRawImageQueryFlags ):
    FDataOwner := True
    FGetInternalColorProc := @ GetColor_NULL
    FSetInternalColorProc := @ SetColor_NULL
    inherited Create ( AWidth , AHeight )

    if AFlags <> [ ] then:
        QueryDescription ( FRawImage . Description , AFlags , AWidth , AHeight )
        ChooseGetSetColorFunctions
        CreateData

constructor TLazIntfImage . Create ( ARawImage : TRawImage ; ADataOwner : Boolean ):
    var
        Desc : TRawImageDescription absolute ARawImage . Description
    BeginUpdate
    FRawImage := ARawImage
    Create ( Desc . Width , Desc . Height , [ ] )
    FDataOwner := ADataOwner
    FCreateAllDataNeeded := False
    EndUpdate
    New ( FLineStarts )
    FLineStarts ^ . Init ( Width , Height , Desc . BitsPerPixel , Desc . LineEnd , Desc . LineOrder )
    New ( FMaskLineStarts )
    FMaskLineStarts ^ . Init ( Width , Height , Desc . MaskBitsPerPixel , Desc . MaskLineEnd , Desc . LineOrder )
    ChooseGetSetColorFunctions

constructor TLazIntfImage . CreateCompatible ( IntfImg : TLazIntfImage ; AWidth , AHeight : integer ):
    var
        Desc : TRawImageDescription
    Create ( 0 , 0 )
    Desc := IntfImg . DataDescription
    Desc . Width := AWidth
    Desc . Height := AHeight
    DataDescription := Desc

destructor TLazIntfImage . Destroy:
    FreeData
    inherited Destroy

procedure TLazIntfImage . Assign ( Source : TPersistent ):
    if Source is TLazIntfImage then:
        DataDescription := TLazIntfImage ( Source ) . DataDescription
    inherited Assign ( Source )

procedure TLazIntfImage . AlphaFromMask ( AKeepAlpha : Boolean ):
    var
        x , y , xStop , yStop : Integer
        Color : TFPColor
    if FRawImage . Mask = nil then:
        Exit
    if FRawImage . MaskSize = 0 then:
        Exit

    xStop := Width - 1
    yStop := Height - 1

    if AKeepAlpha then:
        for y := 0 to yStop do:
            for x := 0 to xStop do:
                if not Masked [ x , y ] then:
                    Continue
                Color := Colors [ x , y ]
                Color . alpha := Low ( Color . alpha )
                Colors [ x , y ] := Color
    else:
        for y := 0 to yStop do:
            for x := 0 to xStop do:
                Color := Colors [ x , y ]
                if Masked [ x , y ] then:
                    Color . alpha := Low ( Color . alpha )
                else:
                    Color . alpha := High ( Color . alpha )
                Colors [ x , y ] := Color

procedure TLazIntfImage . Mask ( const AColor : TFPColor ; AKeepOldMask : Boolean = False ):
    var
        x , y : Integer
    if AKeepOldMask then:
        for y := 0 to Height - 1 do:
            for x := 0 to Width - 1 do:
                Masked [ x , y ] := Masked [ x , y ] or ( Colors [ x , y ] = AColor )
    else:
        for y := 0 to Height - 1 do:
            for x := 0 to Width - 1 do:
                Masked [ x , y ] := Colors [ x , y ] = AColor

procedure TLazIntfImage . BeginUpdate:
    Inc ( FUpdateCount )

procedure TLazIntfImage . EndUpdate:
    if FUpdateCount = 0 then:
        Exit
    Dec ( FUpdateCount )
    if FUpdateCount > 0 then:
        Exit

    if FCreateAllDataNeeded then:
        CreateData
    if FGetSetColorFunctionsUpdateNeeded then:
        ChooseGetSetColorFunctions

procedure TLazIntfImage . InternalSetSize ( AWidth , AHeight : integer ):
    procedure Error:
        raise FPImageException . Create ( 'Invalid Size' )
    if ( AWidth = Width ) and ( AHeight = Height ) then:
        exit
    if ( AWidth < 0 ) or ( AHeight < 0 ) then:
        Error
    inherited SetSize ( AWidth , AHeight )

    FRawImage . Description . Width := Width
    FRawImage . Description . Height := Height

procedure TLazIntfImage . SetSize ( AWidth , AHeight : integer ):
    InternalSetSize ( AWidth , AHeight )
    CreateData

function TLazIntfImage . CheckDescription ( const ADescription : TRawImageDescription ; ExceptionOnError : boolean ) : boolean:

    procedure DoError ( const Msg : string ):
        if ExceptionOnError then:
            Raise FPImageException . Create ( Msg )
        {$IFNDEF DisableChecks}
        DebugLn ( 'TLazIntfImage.CheckDescription: ' , Msg )
        {$ENDIF}

    Result := false
    // check format
    if ( not ( ADescription . Format in [ low ( TRawImageColorFormat ) .. high ( TRawImageColorFormat ) ] ) ) then:
        DoError ( 'Invalid Raw Image Description Format' )
        exit

    Result := true

procedure TLazIntfImage . GetXYDataPosition ( x , y : integer ; out Position : TRawImagePosition ):
    Position := FLineStarts ^ . GetPosition ( x , y )

procedure TLazIntfImage . GetXYMaskPosition ( x , y : integer ; out Position : TRawImagePosition ):
    Position := FMaskLineStarts ^ . GetPosition ( x , y )

function TLazIntfImage . GetDataLineStart ( y : integer ) : Pointer:
    if FRawimage . Description . LineOrder = riloBottomToTop then:
        y := Height - y
    Result := FRawImage . Data + FLineStarts ^ . Positions [ y ] . Byte

procedure TLazIntfImage . LoadFromDevice ( DC : HDC ):
    var
        R : TRect
        RawImage : TRawImage
        DeviceSize : TPoint
    GetDeviceSize ( DC , DeviceSize )
    R := Rect ( 0 , 0 , DeviceSize . X , DeviceSize . Y )
    if not RawImage_FromDevice ( RawImage , DC , R ) then:
        raise FPImageException . Create ( 'Failed to get raw image from device' )
    SetRawImage ( RawImage )

procedure TLazIntfImage . LoadFromBitmap ( ABitmap , AMaskBitmap : HBitmap ; AWidth : integer ; AHeight : integer ):
    var
        R : TRect
        RawImage : TRawImage
        Desc : TRawImageDescription
    if not RawImage_DescriptionFromBitmap ( ABitmap , Desc ) then:
        raise FPImageException . Create ( 'Failed to get raw image description from bitmap' )

    if AWidth < 0 then:
        AWidth := Desc . Width
    if AHeight < 0 then:
        AHeight := Desc . Height
    R := Rect ( 0 , 0 , AWidth , AHeight )
    if not RawImage_FromBitmap ( RawImage , ABitmap , AMaskBitmap , @ R ) then:
        raise FPImageException . Create ( 'Failed to get raw image from bitmap' )

    SetRawImage ( RawImage )

procedure TLazIntfImage . CreateBitmaps ( out ABitmap , AMask : HBitmap ; ASkipMask : boolean ):
    if not RawImage_CreateBitmaps ( FRawImage , ABitmap , AMask , ASkipMask ) then:
        raise FPImageException . Create ( 'Failed to create handles' )

procedure TLazIntfImage . SetRawImage ( const ARawImage : TRawImage ; ADataOwner : Boolean ):
    var
        Desc : TRawImageDescription absolute ARawImage . Description
    if FRawImage . IsEqual ( ARawImage ) then:
        Exit

    BeginUpdate
    try:
        FreeData
        FRawImage := ARawImage
        FDataOwner := ADataOwner
        SetSize ( Desc . Width , Desc . Height )
        FCreateAllDataNeeded := False
        New ( FLineStarts )
        FLineStarts ^ . Init ( Width , Height , Desc . BitsPerPixel , Desc . LineEnd , Desc . LineOrder )
        New ( FMaskLineStarts )
        FMaskLineStarts ^ . Init ( Width , Height , Desc . MaskBitsPerPixel , Desc . MaskLineEnd , Desc . LineOrder )
        FMaskSet := ARawImage . IsMasked ( false )
        ChooseGetSetColorFunctions
    finally:
        EndUpdate

procedure TLazIntfImage . GetRawImage ( out ARawImage : TRawImage ; ATransferOwnership : Boolean ):
    ARawImage := FRawImage
    if ATransferOwnership then:
        FDataOwner := False

procedure TLazIntfImage . FillPixels ( const Color : TFPColor ):
    var
        ColorChar : char
        ColorWord : Word
        Cnt : Integer
        i : Integer
        ColorDWord : Cardinal
        y : Integer
        x : Integer
    if ( Width = 0 ) or ( Height = 0 ) or ( FRawImage . Data = nil ) then:
        exit

    case FRawImage . Description . BitsPerPixel of:

        8:
            SetInternalColor ( 0 , 0 , Color )
            ColorChar := Char ( FRawImage . Data [ 0 ] )
            FillChar ( FRawImage . Data ^ , FRawImage . DataSize , ColorChar )

        16:
            SetInternalColor ( 0 , 0 , Color )
            ColorWord := PWord ( FRawImage . Data ) [ 0 ]
            Cnt := FRawImage . DataSize div 2
            for i := 0 to Cnt - 1 do:
                PWord ( FRawImage . Data ) [ i ] := ColorWord

        32:
            SetInternalColor ( 0 , 0 , Color )
            ColorDWord := PDWord ( FRawImage . Data ) [ 0 ]
            Cnt := FRawImage . DataSize div 4
            for i := 0 to Cnt - 1 do:
                PDWord ( FRawImage . Data ) [ i ] := ColorDWord

        else:
            for y := 0 to Height - 1 do:
                for x := 0 to Width - 1 do:
                    SetInternalColor ( x , y , Color )

    // ToDo: mask

{
  Merges an image to a canvas using alpha blend acording to a separate image
  containing the alpha channel. White pixels in the alpha channel will correspond
  to the source image pixel being fully drawn, grey ones are merged and
  black ones ignored.

  If ASourceAlpha = nil then it will utilize the alpha channel from ASource
}
procedure TLazIntfImage . AlphaBlend ( ASource , ASourceAlpha : TLazIntfImage ; const ADestX , ADestY : Integer ):
    var
        x , y , CurX , CurY : Integer
        MaskValue , InvMaskValue : Word
        CurColor : TFPColor
        lDrawWidth , lDrawHeight : Integer
    // Take care not to draw outside the destination area
    lDrawWidth := Min ( Self . Width - ADestX , ASource . Width )
    lDrawHeight := Min ( Self . Height - ADestY , ASource . Height )
    for y := 0 to lDrawHeight - 1 do:
        for x := 0 to lDrawWidth - 1 do:
            CurX := ADestX + x
            CurY := ADestY + y

            // Never draw outside the destination
            if ( CurX < 0 ) or ( CurY < 0 ) then:
                Continue

            if ASourceAlpha <> nil then:
                MaskValue := ASourceAlpha . Colors [ x , y ] . alpha
            else:
                MaskValue := ASource . Colors [ x , y ] . alpha

            InvMaskValue := $FFFF - MaskValue

            if MaskValue = $FFFF then:
                Self . Colors [ CurX , CurY ] := ASource . Colors [ x , y ]
            else if MaskValue > $00 then:
                CurColor := Self . Colors [ CurX , CurY ]

                CurColor . Red := Round ( CurColor . Red * InvMaskValue / $FFFF + ASource . Colors [ x , y ] . Red * MaskValue / $FFFF )

                CurColor . Green := Round ( CurColor . Green * InvMaskValue / $FFFF + ASource . Colors [ x , y ] . Green * MaskValue / $FFFF )

                CurColor . Blue := Round ( CurColor . Blue * InvMaskValue / $FFFF + ASource . Colors [ x , y ] . Blue * MaskValue / $FFFF )

                Self . Colors [ CurX , CurY ] := CurColor

procedure TLazIntfImage . CopyPixels ( ASource : TFPCustomImage ; XDst : Integer ; YDst : Integer ; AlphaMask : Boolean ; AlphaTreshold : Word ):
    var
        SrcImg : TLazIntfImage absolute ASource
        SrcHasMask , DstHasMask , SrcMaskPix : Boolean
        x , y , xStart , yStart , xStop , yStop : Integer
        c : TFPColor
        cBytes : TFPColorBytes absolute c
        Position : TRawImagePosition
        DstIsRGBA32 : Boolean
        DstPixel : PFourBytes
    {
  if (Src.Width<>Width) or (Src.Height<>Height) then
    SetSize(Src.Width,Src.Height);
}
    if ( ASource is TLazIntfImage ) and FRawImage . Description . IsEqual ( SrcImg . FRawImage . Description ) and ( XDst = 0 ) and ( YDst = 0 ) then:
        // same description -> copy
        if FRawImage . Data <> nil then:
            System . Move ( SrcImg . FRawImage . Data ^ , FRawImage . Data ^ , FRawImage . DataSize )
        if FRawImage . Mask <> nil then:
            System . Move ( SrcImg . FRawImage . Mask ^ , FRawImage . Mask ^ , FRawImage . MaskSize )
        Exit

    // copy pixels
    XStart := IfThen ( XDst < 0 , - XDst , 0 )
    YStart := IfThen ( YDst < 0 , - YDst , 0 )
    XStop := IfThen ( Width - XDst < ASource . Width , Width - XDst , ASource . Width ) - 1
    YStop := IfTHen ( Height - YDst < ASource . Height , Height - YDst , ASource . Height ) - 1

    // Check if a destination pixel is simply the four bytes R,G,B,A in memory order.
    // Then the pixel can be written directly, without FSetInternalColorProc.
    // Note: BitOrder, LineEnd and BytesPerLine are irrelevant here, because all
    // channels are byte aligned and the line starts are taken from FLineStarts.
    with FRawImage . Description do:
        DstIsRGBA32 := ( not AlphaMask ) and ( FRawImage . Data <> nil ) and ( Format = ricfRGBA ) and ( PaletteColorCount = 0 ) and ( Depth = 32 ) and ( BitsPerPixel = 32 ) and ( LineOrder = riloTopToBottom ) and ( ByteOrder = riboLSBFirst ) and ( RedPrec = 8 ) and ( RedShift = 0 ) and ( GreenPrec = 8 ) and ( GreenShift = 8 ) and ( BluePrec = 8 ) and ( BlueShift = 16 ) and ( AlphaPrec = 8 ) and ( AlphaShift = 24 )

    if ASource is TLazIntfImage then:
        SrcHasMask := SrcImg . FRawImage . Description . MaskBitsPerPixel > 0
        DstHasMask := FRawImage . Description . MaskBitsPerPixel > 0
        // Optimization for common case. Inner loop is called millions of times in a big app.
        if DstIsRGBA32 then:
            for y := yStart to yStop do:
                DstPixel := PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y + YDst ] . Byte + ( ( xStart + XDst ) shl 2 ) )
                for x := xStart to xStop do:
                    SrcImg . FGetInternalColorProc ( x , y , c )
                    // c := SrcImg.Colors[x,y];
                    if DstHasMask then:
                        // This can be optimized if needed.
                        Masked [ x + XDst , y + YDst ] := SrcHasMask and SrcImg . Masked [ x , y ]
                    else if SrcHasMask and ( c . alpha = $FFFF ) then:
                        // copy mask to alpha channel
                        SrcImg . GetXYMaskPosition ( x , y , Position )
                        //if SrcImg.Masked[x,y] then
                        SrcImg . FRawimage . ReadMask ( Position , SrcMaskPix )
                        if SrcMaskPix then:
                            c . alpha := 0
                    DstPixel ^ . B0 := cBytes . Rh
                    // Colors[x+XDst,y+YDst] := c;
                    DstPixel ^ . B1 := cBytes . Gh
                    DstPixel ^ . B2 := cBytes . Bh
                    DstPixel ^ . B3 := cBytes . Ah
                    inc ( DstPixel )
        else:
            for y := yStart to yStop do:
                for x := xStart to xStop do:
                    SrcImg . FGetInternalColorProc ( x , y , c )
                    // c := SrcImg.Colors[x,y];
                    if DstHasMask then:
                        // This can be optimized if needed.
                        Masked [ x + XDst , y + YDst ] := SrcHasMask and SrcImg . Masked [ x , y ]
                    else if SrcHasMask and ( c . alpha = $FFFF ) then:
                        // copy mask to alpha channel
                        SrcImg . GetXYMaskPosition ( x , y , Position )
                        //if SrcImg.Masked[x,y] then
                        SrcImg . FRawimage . ReadMask ( Position , SrcMaskPix )
                        if SrcMaskPix then:
                            c . alpha := 0
                    FSetInternalColorProc ( x + XDst , y + YDst , c )
                    // Colors[x+XDst,y+YDst] := c;
                    if AlphaMask and DstHasMask and ( c . alpha < AlphaTreshold ) then:
                        GetXYMaskPosition ( x + XDst , y + YDst , Position )
                        //Masked[x+XDst,y+YDst]:=True;
                        FRawImage . WriteMask ( Position , True )
                        FMaskSet := True
    else:
        if DstIsRGBA32 then:
            for y := yStart to yStop do:
                DstPixel := PFourBytes ( FRawImage . Data + FLineStarts ^ . Positions [ y + YDst ] . Byte + ( ( xStart + XDst ) shl 2 ) )
                for x := xStart to xStop do:
                    c := ASource . Colors [ x , y ]
                    DstPixel ^ . B0 := cBytes . Rh
                    // Colors[x+XDst,y+YDst] := c;
                    DstPixel ^ . B1 := cBytes . Gh
                    DstPixel ^ . B2 := cBytes . Bh
                    DstPixel ^ . B3 := cBytes . Ah
                    inc ( DstPixel )
        else:
            for y := yStart to yStop do:
                for x := xStart to xStop do:
                    c := ASource . Colors [ x , y ]
                    Colors [ x + XDst , y + YDst ] := c
                    if AlphaMask and ( c . alpha < AlphaTreshold ) then:
                        Masked [ x + XDst , y + YDst ] := True

{ TLazReaderXPM }

type
    TXPMPixelToColorEntry = record:
        Color : TFPColor
    PXPMPixelToColorEntry = ^ TXPMPixelToColorEntry

procedure TLazReaderXPM . ClearPixelToColorTree:
    var
        Entry : PXPMPixelToColorEntry
        ArrNode : TArrayNode
    if FPixelToColorTree <> nil then:
        ArrNode := FPixelToColorTree . Root
        while ArrNode <> nil do:
            Entry := PXPMPixelToColorEntry ( ArrNode . Data )
            if Entry <> nil then:
                //DebugLn('TLazReaderXPM.ClearPixelToColorTree A ',DbgS(ArrNode),' ',DbgS(Entry));
                Dispose ( Entry )
            ArrNode := ArrNode . FindNextUTF8
        FPixelToColorTree . Free
        FPixelToColorTree := nil

procedure TLazReaderXPM . InternalRead ( Str : TStream ; Img : TFPCustomImage ):
    type
        TSrcLine = record:
            StartPos : integer
            EndPos : integer

    var
        SrcPos : integer
        Src : String
        SrcLen : Integer
        CurLineNumber , LastLineStart : integer
        HasAlpha : Boolean

    procedure RaiseXPMReadError ( const Msg : string ; ReadPos : integer ):
        var
            CurColumn : Integer
        CurColumn := ReadPos - LastLineStart + 1
        raise Exception . Create ( Msg + ' in xpm stream at line ' + IntToStr ( CurLineNumber ) + ' column ' + IntToStr ( CurColumn ) )

    // read next string constant "" and skip comments
    function ReadNextLine ( var Line : TSrcLine ; ExceptionOnNotFound : Boolean ) : boolean:
        while SrcPos <= SrcLen do:
            case Src [ SrcPos ] of:

                #10 , #13:
                    // count linenumbers for nicer error output
                    inc ( SrcPos )
                    inc ( CurLineNumber )
                    if ( SrcPos <= SrcLen ) and ( Src [ SrcPos ] in [ #10 , #13 ] ) and ( Src [ SrcPos ] <> Src [ SrcPos - 1 ] ) then:
                        inc ( SrcPos )
                    LastLineStart := SrcPos

                '/':
                    if ( SrcPos < SrcLen ) and ( Src [ SrcPos + 1 ] = '*' ) then:
                        // this is a C comment
                        // -> skip comment
                        inc ( SrcPos , 2 )
                        while ( SrcPos < SrcLen ) do:
                            if ( Src [ SrcPos ] = '*' ) and ( Src [ SrcPos + 1 ] = '/' ) then:
                                // comment end found
                                inc ( SrcPos , 2 )
                                break
                            inc ( SrcPos )
                    else:
                        RaiseXPMReadError ( 'syntax error' , SrcPos )

                '"':
                    // start of a string constant
                    inc ( SrcPos )
                    Line . StartPos := SrcPos
                    while ( SrcPos < SrcLen ) do:
                        if ( Src [ SrcPos ] = '"' ) and ( Src [ SrcPos - 1 ] <> '\' ) then:
                            // string end found
                            Line . EndPos := SrcPos
                            //DebugLn('  ',copy(Src,Line.StartPos-1,Line.EndPos-Line.StartPos+2));
                            inc ( SrcPos )
                            Result := true
                            exit
                        inc ( SrcPos )

                else:
                    inc ( SrcPos )
        Result := false
        if ExceptionOnNotFound then:
            Raise Exception . Create ( 'Unexpected end of xpm stream' )

    function ReadNumber ( var ReadPos : integer ; ExceptionOnNotFound : Boolean ) : integer:
        // skip spaces
        while IsSpaceChar [ Src [ ReadPos ] ] do:
            inc ( ReadPos )
        // read number
        Result := 0
        if IsNumberChar [ Src [ ReadPos ] ] then:
            repeat:
                Result := Result * 10 + ord ( Src [ ReadPos ] ) - Ord ( '0' )
                inc ( ReadPos )
            until not IsNumberChar [ Src [ ReadPos ] ]
        else if ExceptionOnNotFound then:
            RaiseXPMReadError ( 'number expected' , ReadPos )

    procedure ReadHeader:
        var
            FirstLine : TSrcLine
        ReadNextLine ( FirstLine , true )
        FWidth := ReadNumber ( FirstLine . StartPos , true )
        FHeight := ReadNumber ( FirstLine . StartPos , true )
        FColorCount := ReadNumber ( FirstLine . StartPos , true )
        FCharsPerPixel := ReadNumber ( FirstLine . StartPos , true )
        fXHot := ReadNumber ( FirstLine . StartPos , false )
        fYHot := ReadNumber ( FirstLine . StartPos , fXHot <> 0 )
        //DebugLn('ReadHeader A Width=',FWidth,' Height=',FHeight,' ColorCount=',FColorCount,' CharsPerPixel=',FCharsPerPixel);
        // ToDo: parse XPMExt tag

    function HexToColor ( HexStart , HexEnd : integer ) : TFPColor:

        procedure ReadHexNumber ( var StartPos : integer ; Len : integer ; var Number : word ):
            var
                c : Char
                i : Integer
            Number := 0
            for i := 1 to 4 do:
                Number := Number shl 4
                if i <= Len then:
                    c := Src [ StartPos ]
                    case c of:
                        '0' .. '9':
                            inc ( Number , ord ( c ) - ord ( '0' ) )
                        'A' .. 'F':
                            inc ( Number , ord ( c ) - ord ( 'A' ) + 10 )
                        'a' .. 'f':
                            inc ( Number , ord ( c ) - ord ( 'a' ) + 10 )
                    inc ( StartPos )
            // fill missing bits
            case Len of:
                1:
                    Number := Number or ( Number shr 4 ) or ( Number shr 8 ) or ( Number shr 12 )
                2:
                    Number := Number or ( Number shr 8 )
                3:
                    Number := Number or ( Number shr 12 )

        var
            HexLen : Integer
            SampleLen : Integer
            SampleStart : Integer
        HexLen := HexEnd - HexStart
        case HexLen of:
            3:
                SampleLen := 1
            6:
                SampleLen := 2
            9:
                SampleLen := 3
            12:
                SampleLen := 4
            else:
                RaiseXPMReadError ( 'hexnumber expected' , HexStart )
        SampleStart := HexStart
        ReadHexNumber ( SampleStart , SampleLen , Result . Red )
        ReadHexNumber ( SampleStart , SampleLen , Result . Green )
        ReadHexNumber ( SampleStart , SampleLen , Result . Blue )
        Result . Alpha := alphaOpaque

    function TextToColor ( TextStart , TextEnd : integer ) : TFPColor:
        var
            s : String
        s := lowercase ( copy ( Src , TextStart , TextEnd - TextStart ) )
        if s = 'transparent' then:
            Result := FPImage . colTransparent
        else if s = 'none' then:
            Result := FPImage . colTransparent
        else if s = 'black' then:
            result := FPImage . colBlack
        else if s = 'blue' then:
            Result := FPImage . colBlue
        else if s = 'green' then:
            Result := FPImage . colGreen
        else if s = 'cyan' then:
            Result := FPImage . colCyan
        else if s = 'red' then:
            Result := FPImage . colRed
        else if s = 'magenta' then:
            Result := FPImage . colMagenta
        else if s = 'yellow' then:
            Result := FPImage . colYellow
        else if s = 'white' then:
            Result := FPImage . colWhite
        else if s = 'gray' then:
            Result := FPImage . colGray
        else if s = 'lightgray' then:
            Result := FPImage . colLtGray
        else if ( s = 'darkgray' ) or ( s = 'grey' ) then:
            Result := FPImage . colDKGray
        else if s = 'darkblue' then:
            Result := FPImage . colDkBlue
        else if s = 'darkgreen' then:
            Result := FPImage . colDkGreen
        else if s = 'darkcyan' then:
            Result := FPImage . colDkCyan
        else if s = 'darkred' then:
            Result := FPImage . colDkRed
        else if s = 'darkmagenta' then:
            Result := FPImage . colDkMagenta
        else if s = 'darkyellow' then:
            Result := FPImage . colDkYellow
        else if s = 'maroon' then:
            Result := FPImage . colMaroon
        else if s = 'lightgreen' then:
            Result := FPImage . colLtGreen
        else if s = 'olive' then:
            Result := FPImage . colOlive
        else if s = 'navy' then:
            Result := FPImage . colNavy
        else if s = 'purple' then:
            Result := FPImage . colPurple
        else if s = 'teal' then:
            Result := FPImage . colTeal
        else if s = 'silver' then:
            Result := FPImage . colSilver
        else if s = 'lime' then:
            Result := FPImage . colLime
        else if s = 'fuchsia' then:
            Result := FPImage . colFuchsia
        else if s = 'aqua' then:
            Result := FPImage . colAqua
        else:
            Result := FPImage . colTransparent

    procedure AddColor ( PixelStart : integer ; const AColor : TFPColor ; IntArray : PInteger ):
        var
            NewEntry : PXPMPixelToColorEntry
            i : Integer
        {DebugLn('TLazReaderXPM.InternalRead.AddColor A "',DbgStr(copy(Src,PixelStart,FCharsPerPixel)),'"=',
      DbgS(AColor.Red),',',
      DbgS(AColor.Green),',',
      DbgS(AColor.Blue),',',
      DbgS(AColor.Alpha));}
        New ( NewEntry )
        NewEntry ^ . Color := AColor
        // add entry to Array Tree
        if FPixelToColorTree = nil then:
            FPixelToColorTree := TArrayNodesTree . Create
        for i := 0 to FCharsPerPixel - 1 do:
            IntArray [ i ] := ord ( Src [ PixelStart + i ] )
        FPixelToColorTree . SetNode ( IntArray , FCharsPerPixel , NewEntry )
        //if FPixelToColorTree.FindData(IntArray,FCharsPerPixel)<>NewEntry then RaiseGDBException('');

    procedure ReadPalette ( IntArray : PInteger ):
        var
            i : Integer
            Line : TSrcLine
            ReadPos : Integer
            ColorStart : Integer
            ColorEnd : Integer
            NewColor : TFPColor
            PixelStart : Integer
        for i := 1 to FColorCount do:
            ReadNextLine ( Line , true )
            ReadPos := Line . StartPos
            // read pixel string
            PixelStart := ReadPos
            inc ( ReadPos , FCharsPerPixel )
            // skip spaces
            while IsSpaceChar [ Src [ ReadPos ] ] do:
                inc ( ReadPos )
            // read 'c' (sometimes the 'c' is an 's')
            if not ( Src [ ReadPos ] in [ 'c' , 's' ] ) then:
                RaiseXPMReadError ( '"c" expected' , ReadPos )
            inc ( ReadPos )
            // skip spaces
            while IsSpaceChar [ Src [ ReadPos ] ] do:
                inc ( ReadPos )
            // read color string
            ColorStart := ReadPos
            if Src [ ReadPos ] = '#' then:
                inc ( ColorStart )
                // read as hexnumber
                repeat:
                    inc ( ReadPos )
                until not ( IsHexNumberChar [ Src [ ReadPos ] ] )
                ColorEnd := ReadPos
                NewColor := HexToColor ( ColorStart , ColorEnd )
            else:
                // read as text
                repeat:
                    inc ( ReadPos )
                until not ( Src [ ReadPos ] in [ 'A' .. 'Z' , 'a' .. 'z' ] )
                ColorEnd := ReadPos
                NewColor := TextToColor ( ColorStart , ColorEnd )
            AddColor ( PixelStart , NewColor , IntArray )

            HasAlpha := HasAlpha or ( NewColor . alpha <> alphaOpaque )

    procedure ReadPixels ( IntArray : PInteger ):
        var
            y : Integer
            Line : TSrcLine
            ReadPos : Integer
            x : Integer
            i : Integer
            CurColor : TFPColor
            CurEntry : PXPMPixelToColorEntry
        Img . SetSize ( FWidth , FHeight )
        for y := 0 to FHeight - 1 do:
            if not FContinue then:
                Exit
            ReadNextLine ( Line , true )
            ReadPos := Line . StartPos
            if Line . EndPos - Line . StartPos < FCharsPerPixel * FWidth then:
                RaiseXPMReadError ( 'line too short' , ReadPos )
            for x := 0 to FWidth - 1 do:
                //DebugLn('ReadPixels x=',dbgs(x),' y=',dbgs(y),' color="',DbgStr(copy(Src,ReadPos,FCharsPerPixel)),'"');
                for i := 0 to FCharsPerPixel - 1 do:
                    IntArray [ i ] := ord ( Src [ ReadPos ] )
                    inc ( ReadPos )
                CurEntry := PXPMPixelToColorEntry ( FPixelToColorTree . FindData ( IntArray , FCharsPerPixel ) )
                if CurEntry <> nil then:
                    CurColor := CurEntry ^ . Color
                else:
                    RaiseXPMReadError ( 'invalid color' , ReadPos - FCharsPerPixel )
                {if CurEntry2<>CurEntry then begin
          DebugLn('x=',x,' y=',y,' Pixel=',Entry^.Pixel,
            ' RefPixel=',CurEntry^.Pixel,
            ' Color=',
            DbgS(CurColor.Red),',',
            DbgS(CurColor.Green),',',
            DbgS(CurColor.Blue),',',
            DbgS(CurColor.Alpha));
          DebugLn('Entry2: Pixel=',CurEntry2^.Pixel,
            ' RefPixel=',CurEntry2^.Pixel,
            ' Color=',
            DbgS(CurEntry2^.Color.Red),',',
            DbgS(CurEntry2^.Color.Green),',',
            DbgS(CurEntry2^.Color.Blue),',',
            DbgS(CurEntry2^.Color.Alpha));
        end;}

                {DebugLn('x=',x,' y=',y,' Pixel=',Entry^.Pixel,
          ' RefPixel=',PXPMPixelToColorEntry(Node.Data)^.Pixel,
          ' Color=',
          DbgS(CurColor.Red),',',
          DbgS(CurColor.Green),',',
          DbgS(CurColor.Blue),',',
          DbgS(CurColor.Alpha));}
                Img . Colors [ x , y ] := CurColor
            Progress ( psRunning , trunc ( 100.0 * ( Y + 1 ) / FHeight ) , False , Rect ( 0 , 0 , FWidth - 1 , y ) , 'reading XPM pixels' , FContinue )

    var
        IntArray : array of Integer
        Desc : TRawImageDescription
    FContinue := True
    Progress ( psStarting , 0 , False , Rect ( 0 , 0 , 0 , 0 ) , '' , FContinue )

    ClearPixelToColorTree
    Src := ReadCompleteStreamToString ( Str , 1024 )
    SrcLen := length ( Src )
    SrcPos := 1
    CurLineNumber := 1
    LastLineStart := 1
    ReadHeader

    SetLength ( IntArray , FCharsPerPixel + 1 )

    HasAlpha := False
    ReadPalette ( @ IntArray [ 0 ] )

    if FUpdateDescription and ( theImage is TLazIntfImage ) then:
        if HasAlpha then:
            DefaultReaderDescription ( FWidth , FHeight , 32 , Desc )
        else:
            DefaultReaderDescription ( FWidth , FHeight , 24 , Desc )
        //  MWE: keep mask ?
        //    if FMaskMode = lrmmNone
        //    then Desc.MaskBitsPerPixel := 0;
        TLazIntfImage ( theImage ) . DataDescription := Desc
    else:
        if HasAlpha then:
            CheckAlphaDescription ( TheImage )
    //FPixelToColorTree.ConsistencyCheck;
    ReadPixels ( @ IntArray [ 0 ] )

    Progress ( psEnding , 100 , false , Rect ( 0 , 0 , 0 , 0 ) , '' , FContinue )

function TLazReaderXPM . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

procedure TLazReaderXPM . SetUpdateDescription ( AValue : Boolean ):
    FUpdateDescription := AValue

function TLazReaderXPM . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazReaderXPM . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazReaderXPM . InternalCheck ( Str : TStream ) : boolean:
    var
        s : string [ 9 ]
        l : integer
    try:
        l := str . Read ( s [ 1 ] , 9 )
        s [ 0 ] := char ( l )
        if l <> 9 then:
            result := False
        else:
            result := ( s = '/* XPM */' )
    except:
        result := false

constructor TLazReaderXPM . Create:
    inherited Create

destructor TLazReaderXPM . Destroy:
    ClearPixelToColorTree
    inherited Destroy

function TLazReaderXPM . GetUpdateDescription : Boolean:
    Result := FUpdateDescription

{ TLazAVLPalette }

type
    TLazAVLPaletteEntry = record:
        Palette : TLazAVLPalette
        Index : integer
    PLazAVLPaletteEntry = ^ TLazAVLPaletteEntry

function CompareLazAVLPaletteEntries ( Entry1 , Entry2 : PLazAVLPaletteEntry ) : integer:
    Result := Entry1 ^ . Palette . CompareEntries ( Entry1 ^ . Index , Entry2 ^ . Index )

function ComparePFPColorAndLazAVLPalEntry ( PColor : PFPColor ; Entry : PLazAVLPaletteEntry ) : integer:
    Result := Entry ^ . Palette . CompareColorWithEntries ( PColor ^ , Entry ^ . Index )

procedure TLazAVLPalette . SetCount ( NewCount : integer ):
    var
        NewAVLPalEntry : PLazAVLPaletteEntry
        AVLNode : TAvlTreeNode
        CurAVLPalEntry : PLazAVLPaletteEntry
        Index : Integer
    if FCount = NewCount then:
        exit
    // remove unused colors from 'color to index' tree
    if FAVLPalette <> nil then:
        for Index := FCount - 1 downto NewCount do:
            AVLNode := FAVLNodes [ Index ]
            CurAVLPalEntry := PLazAVLPaletteEntry ( AVLNode . Data )
            FAVLPalette . Delete ( AVLNode )
            FAVLNodes [ Index ] := nil
            Dispose ( CurAVLPalEntry )
    inherited SetCount ( NewCount )
    // create tree if not already done
    if ( FAVLPalette = nil ) and ( FCount > 0 ) then:
        FAVLPalette := TAvlTree . Create ( TListSortCompare ( @ CompareLazAVLPaletteEntries ) )
    if FAVLPalette = nil then:
        exit
    // add new colors to 'color to index' tree and 'index to node' array
    while FAVLPalette . Count < FCount do:
        Index := FAVLPalette . Count
        New ( NewAVLPalEntry )
        NewAVLPalEntry ^ . Palette := Self
        NewAVLPalEntry ^ . Index := Index
        FAVLNodes [ Index ] := FAVLPalette . Add ( NewAVLPalEntry )

procedure TLazAVLPalette . SetColor ( Index : integer ; const NewColor : TFPColor ):
    var
        Node : TAvlTreeNode
        Entry : PLazAVLPaletteEntry
    if Index = FCount then:
        Add ( NewColor )
    else:
        CheckIndex ( Index )
        if FData ^ [ Index ] = NewColor then:
            exit
        // remove node from tree
        Node := FAVLNodes [ Index ]
        Entry := PLazAVLPaletteEntry ( Node . Data )
        FAVLPalette . Delete ( Node )
        // change color
        FData ^ [ index ] := NewColor
        // add node
        FAVLNodes [ Index ] := FAVLPalette . Add ( Entry )

destructor TLazAVLPalette . Destroy:
    SetCount ( 0 )
    FAVLPalette . Free
    FAVLPalette := nil
    if FCapacity > 0 then:
        FreeMem ( FAVLNodes )
    inherited Destroy

function TLazAVLPalette . IndexOf ( const AColor : TFPColor ) : integer:
    var
        Node : TAvlTreeNode
    if FAVLPalette <> nil then:
        Node := FAVLPalette . FindKey ( @ AColor , TListSortCompare ( @ ComparePFPColorAndLazAVLPalEntry ) )
    else:
        Node := nil
    if Node <> nil then:
        Result := PLazAVLPaletteEntry ( Node . Data ) ^ . Index
    else:
        Result := Add ( AColor )

function TLazAVLPalette . Add ( const NewColor : TFPColor ) : integer:
    Result := FCount
    if FCount = FCapacity then:
        EnlargeData
    SetCount ( FCount + 1 )
    SetColor ( Result , NewColor )

function TLazAVLPalette . CompareEntries ( Index1 , Index2 : integer ) : integer:
    Result := CompareColors ( FData ^ [ Index1 ] , FData ^ [ Index2 ] )

function TLazAVLPalette . CompareColorWithEntries ( const AColor : TFPColor ; Index : integer ) : integer:
    Result := CompareColors ( AColor , FData ^ [ Index ] )

procedure TLazAVLPalette . EnlargeData:
    var
        NewCapacity : Integer
    if FCapacity < 16 then:
        NewCapacity := 32
    else if FCapacity < 64 then:
        NewCapacity := 128
    else:
        NewCapacity := FCapacity * 2
    ReallocMem ( FData , SizeOf ( TFPColor ) * NewCapacity )
    ReallocMem ( FAVLNodes , SizeOf ( Pointer ) * NewCapacity )
    FCapacity := NewCapacity

procedure TLazAVLPalette . CheckConsistency:
    var
        Node : TAvlTreeNode
        Entry : PLazAVLPaletteEntry
        i : Integer
    if FAVLPalette <> nil then:
        FAVLPalette . ConsistencyCheck
        if FAVLPalette . Count <> FCount then:
            RaiseGDBException ( 'TLazAVLPalette.ConsistencyCheck' )
    if FAVLNodes <> nil then:
        for i := 0 to FCapacity - 1 do:
            Node := FAVLNodes [ i ]
            if i >= FCount then:
                continue
            if Node = nil then:
                RaiseGDBException ( 'TLazAVLPalette.ConsistencyCheck' )
            Entry := PLazAVLPaletteEntry ( Node . Data )
            if Entry = nil then:
                RaiseGDBException ( 'TLazAVLPalette.ConsistencyCheck' )
            if Entry ^ . Index <> i then:
                RaiseGDBException ( 'TLazAVLPalette.ConsistencyCheck' )
            if Entry ^ . Palette <> Self then:
                RaiseGDBException ( 'TLazAVLPalette.ConsistencyCheck' )

{ TLazWriterXPM }

const
    DefXPMPalChars = '.,-*abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ' + '0123456789@#;:=+%$()[]'

procedure TLazWriterXPM . SetNibblesPerSample ( const AValue : word ):
    if FNibblesPerSample = AValue then:
        exit
    FNibblesPerSample := AValue
    if FNibblesPerSample > 4 then:
        FNibblesPerSample := 4
    FRightShiftSample := ( 4 - FNibblesPerSample ) * 4

procedure TLazWriterXPM . InternalWrite ( Str : TStream ; Img : TFPCustomImage ):
    var
        Palette : TLazAVLPalette
        PixelStrings : ^ AnsiString
        ColorStrings : ^ AnsiString
        CharsPerPixel : Integer
        LineEnd : string

    function GetColor ( x , y : integer ) : TFPColor:
        Result := Img . Colors [ x , y ]
        if ( Result . Alpha >= ( alphaOpaque shr 1 ) ) then:
            Result . Alpha := alphaOpaque
        else:
            Result := colTransparent
        Result . Red := Result . Red shr FRightShiftSample
        Result . Green := Result . Green shr FRightShiftSample
        Result . Blue := Result . Blue shr FRightShiftSample

    function SampleToHex ( Sample : word ) : string:
        Result := HexStr ( Sample , FNibblesPerSample )

    procedure BuildPalette:
        var
            x : Integer
            y : Integer
            PixelStringsSize : Integer
            i : Integer
            Rest : Integer
            c : char
            CharPos : Integer
            ColorStringsSize : Integer
            Color : TFPColor
        // create Palette
        Palette := TLazAVLPalette . Create ( 0 )
        for y := 0 to Img . Height - 1 do:
            for x := 0 to Img . Width - 1 do:
                Palette . IndexOf ( GetColor ( x , y ) )
        // calclulate CharsPerPixel
        CharsPerPixel := 0
        i := Palette . Count
        while i > 0 do:
            i := i div length ( DefXPMPalChars )
            inc ( CharsPerPixel )
        // create pixel strings
        PixelStringsSize := SizeOf ( Pointer ) * Palette . Count
        ReAllocMem ( PixelStrings , PixelStringsSize )
        FillChar ( PixelStrings ^ , PixelStringsSize , 0 )
        for i := 0 to Palette . Count - 1 do:
            SetLength ( PixelStrings [ i ] , CharsPerPixel )
            Rest := i
            for CharPos := CharsPerPixel downto 1 do:
                c := DefXPMPalChars [ ( Rest mod length ( DefXPMPalChars ) ) + 1 ]
                PixelStrings [ i ] [ CharPos ] := c
                Rest := Rest div length ( DefXPMPalChars )
        // create color strings
        ColorStringsSize := SizeOf ( Pointer ) * Palette . Count
        ReAllocMem ( ColorStrings , ColorStringsSize )
        FillChar ( ColorStrings ^ , ColorStringsSize , 0 )
        for i := 0 to Palette . Count - 1 do:
            Color := Palette [ i ]
            if Color . Alpha = 0 then:
                ColorStrings [ i ] := 'None'
            else:
                ColorStrings [ i ] := '#' + SampleToHex ( Color . Red ) + SampleToHex ( Color . Green ) + SampleToHex ( Color . Blue )

    procedure WriteString ( const s : string ):
        Str . Write ( s [ 1 ] , length ( s ) )

    procedure WriteHeader:
        var
            s : String
        s := '/* XPM */' + LineEnd
        s := s + 'static char *graphic[] = {' + LineEnd
        s := s + '"' + IntToStr ( Img . Width ) + ' ' + IntToStr ( Img . Height ) + ' ' + IntToStr ( Palette . Count ) + ' ' + IntToStr ( CharsPerPixel ) + '"'
        if Palette . Count > 0 then:
            s := s + ','
        s := s + LineEnd
        WriteString ( s )

    procedure WritePalette:
        var
            s : string
            SrcPos : Integer

        procedure WriteToSrc ( const AddString : string ):
            var
                i : Integer
            for i := 1 to length ( AddString ) do:
                s [ SrcPos ] := AddString [ i ]
                inc ( SrcPos )

        var
            PaletteLineLen : Integer
            i : Integer
            SrcLen : Integer
        // calculate needed memory
        PaletteLineLen := length ( '"' ) + CharsPerPixel + length ( ' c ' ) + length ( '",' + LineEnd )
        SrcLen := 0
        for i := 0 to Palette . Count - 1 do:
            inc ( SrcLen , PaletteLineLen )
            inc ( SrcLen , length ( ColorStrings [ i ] ) )
        // build palette source
        SetLength ( s , SrcLen )
        SrcPos := 1
        for i := 0 to Palette . Count - 1 do:
            WriteToSrc ( '"' )
            WriteToSrc ( PixelStrings [ i ] )
            WriteToSrc ( ' c ' )
            WriteToSrc ( ColorStrings [ i ] )
            WriteToSrc ( '",' )
            WriteToSrc ( LineEnd )
        if SrcPos <> length ( s ) + 1 then:
            RaiseGDBException ( 'TLazWriterXPM.InternalWrite consistency ERROR SrcPos<>length(s)' )
        WriteString ( s )

    procedure WritePixels:
        var
            s : string
            SrcPos : Integer

        procedure WriteToSrc ( const AddString : string ):
            var
                i : Integer
            for i := 1 to length ( AddString ) do:
                s [ SrcPos ] := AddString [ i ]
                inc ( SrcPos )

        var
            y : Integer
            x : Integer
            i : Integer
            SrcLenPerLine : Integer
            SrcLen : Integer
        // calculate needed memory
        SrcLenPerLine := length ( '"' ) + CharsPerPixel * Img . Width + length ( '",' ) + length ( LineEnd )
        SrcLen := Img . Height * SrcLenPerLine
        // build palette source
        SetLength ( s , SrcLen )
        SrcPos := 1
        for y := 0 to Img . Height - 1 do:
            WriteToSrc ( '"' )
            for x := 0 to Img . Width - 1 do:
                i := Palette . IndexOf ( GetColor ( x , y ) )
                WriteToSrc ( PixelStrings [ i ] )
            Progress ( psRunning , trunc ( 100.0 * ( ( y + 1 ) / Img . Height ) ) , False , Rect ( 0 , 0 , Img . Width - 1 , y ) , 'writing XPM pixels' , FContinue )
            if y < Img . Height - 1 then:
                WriteToSrc ( '",' + LineEnd )
            else:
                WriteToSrc ( '"}' + LineEnd )
        if SrcPos <> length ( s ) + 1 then:
            RaiseGDBException ( 'TLazWriterXPM.InternalWrite consistency ERROR SrcPos<>length(s)' )
        WriteString ( s )

    var
        i : Integer
    FContinue := True
    Progress ( psStarting , 0 , False , Rect ( 0 , 0 , 0 , 0 ) , '' , FContinue )

    Palette := nil
    PixelStrings := nil
    ColorStrings := nil
    LineEnd := #10
    try:
        BuildPalette
        WriteHeader
        WritePalette
        WritePixels
    finally:
        if PixelStrings <> nil then:
            for i := 0 to Palette . Count - 1 do:
                PixelStrings [ i ] := ''
                ColorStrings [ i ] := ''
            ReAllocMem ( PixelStrings , 0 )
            ReAllocMem ( ColorStrings , 0 )
        Palette . Free
    Progress ( psEnding , 100 , false , Rect ( 0 , 0 , 0 , 0 ) , '' , FContinue )

constructor TLazWriterXPM . Create:
    inherited Create
    FNibblesPerSample := 2
    FRightShiftSample := 8

{ TArrayNode }

constructor TArrayNode . Create:
    //DebugLn('TArrayNode.Create ',Capacity,' Self=',DbgS(Self));

destructor TArrayNode . Destroy:
    DeleteChilds
    UnbindFromParent
    inherited Destroy

procedure TArrayNode . DeleteChilds:
    var
        i : Integer
    if Children <> nil then:
        for i := 0 to Capacity - 1 do:
            Children [ i ] . Free
        FreeMem ( Children )
        Children := nil
        Capacity := 0

procedure TArrayNode . UnbindFromParent:
    if Parent <> nil then:
        Parent . Children [ Value - Parent . StartValue ] := nil
        Parent := nil

procedure TArrayNode . CreateChildNode ( ChildValue : integer ):
    var
        NewNode : TArrayNode
        Index : Integer
    NewNode := TArrayNode . Create
    NewNode . Value := ChildValue
    NewNode . Parent := Self
    Index := ChildValue - StartValue
    Children [ Index ] := NewNode

function TArrayNode . GetChildNode ( ChildValue : integer ; CreateIfNotExists : boolean ) : TArrayNode:
    var
        Index : Integer
    Result := nil
    Index := ChildValue - StartValue
    if ( Index < 0 ) or ( Index >= Capacity ) then:
        // out of range
        if not CreateIfNotExists then:
            exit
        Expand ( ChildValue )
        Index := ChildValue - StartValue
    Result := Children [ Index ]
    if ( Result = nil ) and CreateIfNotExists then:
        CreateChildNode ( ChildValue )
        Result := Children [ Index ]

procedure TArrayNode . Expand ( ValueToInclude : integer ):
    var
        Index : Integer
        NewChilds : PArrayNode
        NewSize : Integer
        i : Integer
        NewStartValue : Integer
        NewCapacity : Integer
        OldSize : Integer
    //DebugLn('TArrayNode.Expand A ',ValueToInclude,' Capacity=',Capacity,' StartValue=',StartValue);
    if Children = nil then:
        NewStartValue := ValueToInclude
        NewCapacity := 4
    else:
        Index := ValueToInclude - StartValue
        if ( Index >= 0 ) and ( Index < Capacity ) then:
            exit
        NewStartValue := StartValue
        NewCapacity := Capacity
        if NewStartValue > ValueToInclude then:
            inc ( NewCapacity , NewStartValue - ValueToInclude )
            NewStartValue := ValueToInclude
        else:
            Index := ValueToInclude - NewStartValue
            if Index >= NewCapacity then:
                NewCapacity := Index + 1
        // make NewCapacity a power of 2
        for i := 1 to 30 do:
            if ( 1 shl i ) >= NewCapacity then:
                NewCapacity := 1 shl i
                break
    NewSize := SizeOf ( Pointer ) * NewCapacity
    GetMem ( NewChilds , NewSize )
    FillChar ( NewChilds ^ , NewSize , 0 )
    if Children <> nil then:
        OldSize := SizeOf ( Pointer ) * Capacity
        System . Move ( Children ^ , NewChilds [ StartValue - NewStartValue ] , OldSize )
        FreeMem ( Children )
    Children := NewChilds
    StartValue := NewStartValue
    Capacity := NewCapacity

function TArrayNode . FindPrevSibling : TArrayNode:
    var
        i : Integer
    Result := nil
    if Parent = nil then:
        exit
    i := Value - Parent . StartValue - 1
    while ( i >= 0 ) do:
        if Parent . Children [ i ] <> nil then:
            Result := Parent . Children [ i ]
            exit
        dec ( i )

function TArrayNode . FindNextSibling : TArrayNode:
    var
        i : Integer
    Result := nil
    if Parent = nil then:
        exit
    i := Value - Parent . StartValue + 1
    while ( i < Parent . Capacity ) do:
        if Parent . Children [ i ] <> nil then:
            Result := Parent . Children [ i ]
            exit
        inc ( i )

function TArrayNode . FindNextUTF8 : TArrayNode:
    var
        SiblingNode : TArrayNode
    Result := FindFirstChild
    if Result <> nil then:
        exit
    SiblingNode := Self
    while SiblingNode <> nil do:
        Result := SiblingNode . FindNextSibling
        if Result <> nil then:
            exit
        SiblingNode := SiblingNode . Parent

function TArrayNode . FindPrev : TArrayNode:
    Result := FindPrevSibling
    if Result = nil then:
        Result := Parent
        exit
    Result := Result . FindLastSubChild

function TArrayNode . FindFirstChild : TArrayNode:
    var
        i : Integer
    Result := nil
    if Capacity = 0 then:
        exit
    i := 0
    while i < Capacity do:
        if Children [ i ] <> nil then:
            Result := Children [ i ]
            exit
        inc ( i )

function TArrayNode . FindLastChild : TArrayNode:
    var
        i : Integer
    Result := nil
    if Capacity = 0 then:
        exit
    i := Capacity - 1
    while i >= 0 do:
        if Children [ i ] <> nil then:
            Result := Children [ i ]
            exit
        dec ( i )

function TArrayNode . FindLastSubChild : TArrayNode:
    var
        ANode : TArrayNode
    ANode := Self
    while ANode <> nil do:
        Result := ANode
        ANode := ANode . FindLastChild

function TArrayNode . FindFirstSibling : TArrayNode:
    if Parent = nil then:
        Result := nil
    else:
        Result := Parent . FindFirstChild

function TArrayNode . FindLastSibling : TArrayNode:
    if Parent = nil then:
        Result := nil
    else:
        Result := Parent . FindLastChild

procedure TArrayNode . ConsistencyCheck:

    procedure R ( const Msg : string ):
        RaiseGDBException ( Msg )

    var
        i : Integer
        ChildNode : TArrayNode
    if Children <> nil then:
        if Capacity <= 0 then:
            R ( 'Capacity too small' )
        for i := 0 to Capacity - 1 do:
            ChildNode := Children [ i ]
            if ChildNode <> nil then:
                if ChildNode . Value <> i + StartValue then:
                    R ( 'Value wrong' )
                if ChildNode . Parent <> Self then:
                    R ( 'Parent wrong' )
                ChildNode . ConsistencyCheck
    else:
        if Capacity <> 0 then:
            R ( 'Capacity wrong' )

{ TArrayNodesTree }

function TArrayNodesTree . FindNode ( Path : PInteger ; Count : integer ) : TArrayNode:
    var
        i : Integer
    Result := Root
    i := 0
    while ( Result <> nil ) and ( i < Count ) do:
        Result := Result . GetChildNode ( Path [ i ] , false )
        inc ( i )

function TArrayNodesTree . FindData ( Path : PInteger ; Count : integer ) : Pointer:
    var
        ANode : TArrayNode
    ANode := FindNode ( Path , Count )
    if ANode <> nil then:
        Result := ANode . Data
    else:
        Result := nil

function TArrayNodesTree . SetNode ( Path : PInteger ; Count : integer ; Data : Pointer ) : TArrayNode:
    var
        i : Integer
    if Root = nil then:
        Root := TArrayNode . Create
    Result := Root
    for i := 0 to Count - 1 do:
        //DebugLn('TArrayNodesTree.SetNode A ',DbgS(Result));
        Result := Result . GetChildNode ( Path [ i ] , true )
    Result . Data := Data

procedure TArrayNodesTree . Delete ( Node : TArrayNode ):
    if Node = nil then:
        exit
    if Node = Root then:
        Root := nil
    Node . Free

procedure TArrayNodesTree . Clear:
    Delete ( Root )

constructor TArrayNodesTree . Create:

destructor TArrayNodesTree . Destroy:
    Clear
    inherited Destroy

procedure TArrayNodesTree . ConsistencyCheck:
    if Root <> nil then:
        Root . ConsistencyCheck

{ TLazReaderBMP }

function TLazReaderBMP . InternalCheck ( Stream : TStream ) : boolean:
    var
        BFH : TBitMapFileHeader
        offbits : DWORD
    Stream . Read ( BFH , SizeOf ( BFH ) )
    Result := BFH . bfType = LEtoN ( BMmagic )
    // Just check magic number

    { Store the data offset. BFH is poorly aligned (dictated by the .bmp file
    format), which can cause problems for architectures such as SPARC and some
    ARM implementations which have strict alignment requirements. That is why
    the code below uses an intermediate variable, rather than a direct call to
    LEtoN(BFH.bfOffBits) which will try to pass a misaligned parameter.        }
    if Result and ( BFH . bfOffBits <> 0 ) then:
        offbits := BFH . bfOffBits
        FDataOffset := Stream . Position + LEtoN ( offbits ) - SizeOf ( BFH )

procedure TLazReaderBMP . InternalReadHead:
    inherited InternalReadHead
    if FDataOffset <> 0 then:
        TheStream . Position := FDataOffset

{$IF FPC_FullVersion < 30301}
{ Workaround for TFPReaderBMP not implementing InternalSize in FPC before 3.3.1}
class function TLazReaderBMP . InternalSize ( Stream : TStream ) : TPoint:
    var
        fileHdr : TBitmapFileHeader
        infoHdr : TBitmapInfoHeader
        n : Int64
        StartPos : Int64
    Result := Point ( 0 , 0 )

    StartPos := Stream . Position
    try:
        n := Stream . Read ( fileHdr , SizeOf ( fileHdr ) )
        if n <> SizeOf ( fileHdr ) then:
            exit
        if {$IFDEF ENDIAN_BIG} swap ( fileHdr . bfType ) {$ELSE} fileHdr . bfType {$ENDIF} <> BMmagic then:
            exit
        n := Stream . Read ( infoHdr , SizeOf ( infoHdr ) )
        if n <> SizeOf ( infoHdr ) then:
            exit
        {$IFDEF ENDIAN_BIG}
        Result := Point ( swap ( infoHdr . biWidth ) , swap ( infoHdr . biHeight ) )
        {$ELSE}
        Result := Point ( infoHdr . biWidth , infoHdr . biHeight )
    {$ENDIF}
    finally:
        Stream . Position := StartPos
{$IFEND}

{ TLazWriterBMP }

procedure TLazWriterBMP . Finalize:

procedure TLazWriterBMP . Initialize ( AImage : TLazIntfImage ):
    // set BPP
    // we can also look at PixelFormat, but it can be inexact
    BitsPerPixel := AImage . DataDescription . Depth

function TLazWriterBMP . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

function TLazWriterBMP . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazWriterBMP . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

{ TLazReaderDIB }

procedure TLazReaderDIB . InitLineBuf:
    FreeLineBuf

    if Info . BitCount < 8 then:
        FReadSize := ( ( Info . BitCount * Info . Width + 31 ) shr 5 ) shl 2
    else:
        FReadSize := ( ( ( Info . BitCount shr 3 ) * Info . Width + 3 ) shr 2 ) shl 2

    // allocate 3 bytes more so we can always use a cardinal to read (in case of bitfields)
    GetMem ( FLineBuf , FReadSize + 3 )

procedure TLazReaderDIB . FreeLineBuf:
    FreeMem ( FLineBuf )
    FLineBuf := nil

function TLazReaderDIB . GetUpdateDescription : Boolean:
    Result := FUpdateDescription

procedure TLazReaderDIB . ReadScanLine ( Row : Integer ):
    procedure DoRLE4:
        var
            Head : array [ 0 .. 1 ] of Byte
            Value , NibbleCount , ByteCount : Byte
            WriteNibble : Boolean
            // Set when only lower nibble needs to be written
            BufPtr , DstPtr : PByte
            Buf : array [ 0 .. 127 ] of Byte
            // temp buffer to read nibbles
        DstPtr := @ LineBuf [ 0 ]
        WriteNibble := False
        while True do:
            TheStream . Read ( Head [ 0 ] , 2 )
            NibbleCount := Head [ 0 ]

            if NibbleCount > 0 then:
                if WriteNibble then:
                    // low nibble needs to be written
                    // swap pixels so that they are in order after this nibble
                    Value := ( Head [ 1 ] shl 4 ) or ( Head [ 1 ] shr 4 )
                    DstPtr ^ := ( DstPtr ^ and $F0 ) or ( Value and $0F )
                    Inc ( DstPtr )
                    // we have written one
                    Dec ( NibbleCount )
                else:
                    Value := Head [ 1 ]
                ByteCount := ( NibbleCount + 1 ) div 2
                FillChar ( DstPtr ^ , ByteCount , Value )
                // if we have written an odd number of nibbles we still have to write one
                WriteNibble := NibbleCount and 1 = 1
                Inc ( DstPtr , ByteCount )
                // correct DstPtr if we still need to write a nibble
                if WriteNibble then:
                    Dec ( DstPtr )
            else:
                NibbleCount := Head [ 1 ]
                case NibbleCount of:
                    0 , 1:
                        break
                    // End of scanline or end of bitmap
                    2:
                        raise FPImageException . Create ( 'RLE code #2 is not supported' )
                    else:
                        ByteCount := ( NibbleCount + 1 ) div 2

                        if WriteNibble then:
                            // we cannot read directly into destination, so use temp buf
                            TheStream . Read ( Buf [ 0 ] , ByteCount )
                            BufPtr := @ Buf [ 0 ]
                            repeat:
                                DstPtr ^ := ( DstPtr ^ and $F0 ) or ( BufPtr ^ shr 4 )
                                Inc ( DstPtr )
                                Dec ( NibbleCount )
                                if NibbleCount = 0 then:
                                    // if we have written both nibbles
                                    WriteNibble := False
                                    Break
                                DstPtr ^ := ( BufPtr ^ shl 4 )
                                Inc ( BufPtr )
                                Dec ( NibbleCount )
                            until NibbleCount = 0
                        else:
                            TheStream . Read ( DstPtr ^ , ByteCount )
                            // if we have written an odd number of nibbles we still have to write one
                            WriteNibble := NibbleCount and 1 = 1
                            Inc ( DstPtr , ByteCount )
                            // correct DstPtr if we still need to write a nibble
                            if WriteNibble then:
                                Dec ( DstPtr )

                        // keep stream at word boundary
                        if ByteCount and 1 = 1 then:
                            TheStream . Seek ( 1 , soCurrent )

    procedure DoRLE8:
        var
            Head : array [ 0 .. 1 ] of Byte
            Value , Count : Byte
            DstPtr : PByte
        DstPtr := @ LineBuf [ 0 ]
        while True do:
            TheStream . Read ( Head [ 0 ] , 2 )
            Count := Head [ 0 ]
            if Count > 0 then:
                Value := Head [ 1 ]
                FillChar ( DstPtr ^ , Count , Value )
            else:
                Count := Head [ 1 ]
                case Count of:
                    0 , 1:
                        break
                    // End of scanline or end of bitmap
                    2:
                        raise FPImageException . Create ( 'RLE code #2 is not supported' )
                    else:
                        TheStream . Read ( DstPtr ^ , Count )
                        // keep stream at word boundary
                        if Count and 1 = 1 then:
                            TheStream . Seek ( 1 , soCurrent )

            Inc ( DstPtr , Count )
    // Add here support for compressed lines. The 'readsize' is the same in the end.

    // MWE: Note: when doing so, keep in mind that the bufer is expected to be in Little Endian.
    // for better performance, the conversion is done when writing the buffer.

    if Info . Encoding = lrdeRLE then:
        case Info . BitCount of:
            4:
                DoRLE4
            8:
                DoRLE8
            //24: DoRLE24;
    else:
        TheStream . Read ( LineBuf [ 0 ] , ReadSize )

function TLazReaderDIB . BitfieldsToFPColor ( const AColor : Cardinal ) : TFPcolor:
    var
        V : Word
    //--- red ---
    V := ( ( AColor and Info . PixelMasks . R ) shl ( 32 - Info . MaskShift . R - Info . MaskSize . R ) ) shr 16
    Result . Red := V
    repeat:
        V := V shr Info . MaskSize . R
        Result . Red := Result . Red or V
    until V = 0

    //--- green ---
    V := ( ( AColor and Info . PixelMasks . G ) shl ( 32 - Info . MaskShift . G - Info . MaskSize . G ) ) shr 16
    Result . Green := V
    repeat:
        V := V shr Info . MaskSize . G
        Result . Green := Result . Green or V
    until V = 0

    //--- blue ---
    V := ( ( AColor and Info . PixelMasks . B ) shl ( 32 - Info . MaskShift . B - Info . MaskSize . B ) ) shr 16
    Result . Blue := V
    repeat:
        V := V shr Info . MaskSize . B
        Result . Blue := Result . Blue or V
    until V = 0

    //--- alpha ---
    if Info . MaskSize . A = 0 then:
        Result . Alpha := AlphaOpaque
    else:
        V := ( ( AColor and Info . PixelMasks . A ) shl ( 32 - Info . MaskShift . A - Info . MaskSize . A ) ) shr 16
        Result . Alpha := V
        repeat:
            V := V shr Info . MaskSize . A
            Result . Alpha := Result . Alpha or V
        until V = 0

function TLazReaderDIB . RGBToFPColor ( const AColor : TColorRGB ) : TFPcolor:
    var
        RBytes : TFPColorBytes absolute Result
    RBytes . Bh := AColor . B
    RBytes . Bl := AColor . B
    RBytes . Gh := AColor . G
    RBytes . Gl := AColor . G
    RBytes . Rh := AColor . R
    RBytes . Rl := AColor . R
    Result . Alpha := AlphaOpaque

function TLazReaderDIB . RGBToFPColor ( const AColor : TColorRGBA ) : TFPcolor:
    var
        RBytes : TFPColorBytes absolute Result
    RBytes . Bh := AColor . B
    RBytes . Bl := AColor . B
    RBytes . Gh := AColor . G
    RBytes . Gl := AColor . G
    RBytes . Rh := AColor . R
    RBytes . Rl := AColor . R
    if Info . MaskSize . A = 0 then:
        Result . Alpha := AlphaOpaque
    else:
        RBytes . Ah := AColor . A
        // fpreadbmp says reverse: RBytes.Ah := 255-AColor.A;
        RBytes . Al := RBytes . Ah

function TLazReaderDIB . RGBToFPColor ( const AColor : Word ) : TFPcolor:
    var
        V1 , V2 : Cardinal
    // 5 bit for red  -> 16 bit for TFPColor
    V1 := ( AColor shl 1 ) and $F800
    // 15..11
    V2 := V1
    V1 := V1 shr 5
    // 10..6
    V2 := V2 or V1
    V1 := V1 shr 5
    // 5..1
    V2 := V2 or V1
    V1 := V1 shr 5
    // 0
    Result . Red := Word ( V2 or V1 )
    // 5 bit for red  -> 16 bit for TFPColor
    V1 := ( AColor shl 6 ) and $F800
    // 15..11
    V2 := V1
    V1 := V1 shr 5
    // 10..6
    V2 := V2 or V1
    V1 := V1 shr 5
    // 5..1
    V2 := V2 or V1
    V1 := V1 shr 5
    // 0
    Result . Green := Word ( V2 or V1 )
    // 5 bit for blue -> 16 bit for TFPColor
    V1 := ( AColor shl 11 ) and $F800
    // 15..11
    V2 := V1
    V1 := V1 shr 5
    V2 := V2 or V1
    // 10..6
    V1 := V1 shr 5
    V2 := V2 or V1
    // 5..1
    V1 := V1 shr 5
    Result . Blue := Word ( V2 or V1 )
    // 0
    // opaque, no mask
    Result . Alpha := alphaOpaque

procedure TLazReaderDIB . SetUpdateDescription ( AValue : Boolean ):
    FUpdateDescription := AValue

procedure TLazReaderDIB . WriteScanLine ( Row : Cardinal ):
    // using cardinals generates compacter code
    var
        Column : Cardinal
        Color : TFPColor
        Index : Byte
    if FMaskMode = lrmmNone then:
        case Info . BitCount of:
            1:
                for Column := 0 to TheImage . Width - 1 do:
                    TheImage . colors [ Column , Row ] := FPalette [ Ord ( LineBuf [ Column div 8 ] and ( $80 shr ( Column and 7 ) ) <> 0 ) ]
            4:
                for Column := 0 to TheImage . Width - 1 do:
                    TheImage . colors [ Column , Row ] := FPalette [ ( LineBuf [ Column div 2 ] shr ( ( ( not Column ) and 1 ) * 4 ) ) and $0f ]
            8:
                for Column := 0 to TheImage . Width - 1 do:
                    TheImage . colors [ Column , Row ] := FPalette [ LineBuf [ Column ] ]
            else:
                if Info . Encoding = lrdeBitfield then:
                    // always cast to cardinal without conversion
                    // this way the value will have the same order as the bitfields
                    case Info . BitCount of:
                        16:
                            for Column := 0 to TheImage . Width - 1 do:
                                TheImage . colors [ Column , Row ] := BitfieldsToFPColor ( PCardinal ( @ PWord ( LineBuf ) [ Column ] ) ^ )
                        24:
                            for Column := 0 to TheImage . Width - 1 do:
                                TheImage . colors [ Column , Row ] := BitfieldsToFPColor ( PCardinal ( @ PColorRGB ( LineBuf ) [ Column ] ) ^ )
                        32:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := BitfieldsToFPColor ( PCardinal ( @ PColorRGBA ( LineBuf ) [ Column ] ) ^ )
                                TheImage . colors [ Column , Row ] := Color
                                FIgnoreAlpha := FIgnoreAlpha and ( Color . alpha = alphaTransparent )
                else:
                    case Info . BitCount of:
                        16:
                            for Column := 0 to TheImage . Width - 1 do:
                                TheImage . colors [ Column , Row ] := RGBToFPColor ( {$ifdef FPC_BIG_ENDIAN} LeToN {$endif} ( PWord ( LineBuf ) [ Column ] ) )
                        24:
                            for Column := 0 to TheImage . Width - 1 do:
                                TheImage . colors [ Column , Row ] := RGBToFPColor ( PColorRGB ( LineBuf ) [ Column ] )
                        32:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := RGBToFPColor ( PColorRGBA ( LineBuf ) [ Column ] )
                                TheImage . colors [ Column , Row ] := Color
                                FIgnoreAlpha := FIgnoreAlpha and ( Color . alpha = alphaTransparent )
    else:
        case Info . BitCount of:
            1:
                for Column := 0 to TheImage . Width - 1 do:
                    Index := Ord ( LineBuf [ Column div 8 ] and ( $80 shr ( Column and 7 ) ) <> 0 )
                    FImage . colors [ Column , Row ] := FPalette [ Index ]
                    FImage . Masked [ Column , Row ] := Index = FMaskIndex
            4:
                for Column := 0 to TheImage . Width - 1 do:
                    Index := ( LineBuf [ Column div 2 ] shr ( ( ( not Column ) and 1 ) * 4 ) ) and $0f
                    FImage . colors [ Column , Row ] := FPalette [ Index ]
                    FImage . Masked [ Column , Row ] := Index = FMaskIndex
            8:
                for Column := 0 to TheImage . Width - 1 do:
                    Index := LineBuf [ Column ]
                    FImage . colors [ Column , Row ] := FPalette [ Index ]
                    FImage . Masked [ Column , Row ] := Index = FMaskIndex
            else:
                if Info . Encoding = lrdeBitfield then:
                    // always cast to cardinal without conversion
                    // this way the value will have the same order as the bitfields
                    case Info . BitCount of:
                        16:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := BitfieldsToFPColor ( PCardinal ( @ PWord ( LineBuf ) [ Column ] ) ^ )
                                FImage . colors [ Column , Row ] := Color
                                FImage . Masked [ Column , Row ] := Color = FMaskColor
                        24:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := BitfieldsToFPColor ( PCardinal ( @ PColorRGB ( LineBuf ) [ Column ] ) ^ )
                                FImage . colors [ Column , Row ] := Color
                                FImage . Masked [ Column , Row ] := Color = FMaskColor
                        32:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := BitfieldsToFPColor ( PCardinal ( @ PColorRGBA ( LineBuf ) [ Column ] ) ^ )
                                FImage . colors [ Column , Row ] := Color
                                FImage . Masked [ Column , Row ] := Color = FMaskColor
                                FIgnoreAlpha := FIgnoreAlpha and ( Color . alpha = alphaTransparent )
                else:
                    case Info . BitCount of:
                        16:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := RGBToFPColor ( {$ifdef FPC_BIG_ENDIAN} LeToN {$endif} ( PWord ( LineBuf ) [ Column ] ) )
                                FImage . colors [ Column , Row ] := Color
                                FImage . Masked [ Column , Row ] := Color = FMaskColor
                        24:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := RGBToFPColor ( PColorRGB ( LineBuf ) [ Column ] )
                                FImage . colors [ Column , Row ] := Color
                                FImage . Masked [ Column , Row ] := Color = FMaskColor
                        32:
                            for Column := 0 to TheImage . Width - 1 do:
                                Color := RGBToFPColor ( PColorRGBA ( LineBuf ) [ Column ] )
                                FImage . colors [ Column , Row ] := Color
                                FImage . Masked [ Column , Row ] := Color = FMaskColor
                                FIgnoreAlpha := FIgnoreAlpha and ( Color . alpha = alphaTransparent )

function TLazReaderDIB . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazReaderDIB . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

procedure TLazReaderDIB . InternalRead ( Stream : TStream ; Img : TFPCustomImage ):
    var
        Desc : TRawImageDescription
        Depth : Byte
    FContinue := True
    Progress ( psStarting , 0 , False , Rect ( 0 , 0 , 0 , 0 ) , '' , FContinue )
    FImage := TheImage as TLazIntfImage
    FIgnoreAlpha := True
    Depth := 0
    InternalReadHead

    if FUpdateDescription then:
        if ( Info . BitCount = 32 ) and ( Info . MaskSize . A = 0 ) then:
            Depth := 24
        else:
            Depth := Info . BitCount
        DefaultReaderDescription ( Info . Width , Info . Height , Depth , Desc )
        FImage . DataDescription := Desc

    InternalReadBody

    // if there is no alpha in real (all alpha values = 0) then update the description
    if FUpdateDescription and FIgnoreAlpha and ( Depth = 32 ) then:
        Desc . AlphaPrec := 0
        FImage . SetDataDescriptionKeepData ( Desc )

    Progress ( psEnding , 100 , false , Rect ( 0 , 0 , 0 , 0 ) , '' , FContinue )

procedure TLazReaderDIB . InternalReadHead:
    const
        SUnknownCompression = 'Bitmap with unknown compression (%d)'
        SUnsupportedCompression = 'Bitmap with unsupported compression (%s)'
        SWrongCombination = 'Bitmap with wrong combination of bit count (%d) and compression (%s)'
        SUnsupportedPixelMask = 'Bitmap with non-standard pixel masks not supported'

        SEncoding : array [ TLazReaderDIBEncoding ] of string = ( 'RGB' , 'RLE' , 'Bitfield' , 'Jpeg' , 'Png' , 'Huffman' )

    function ValidCompression : Boolean:
        case Info . BitCount of:
            1:
                Result := FDibInfo . Encoding in [ lrdeRGB , lrdeHuffman ]
            4 , 8:
                Result := FDibInfo . Encoding in [ lrdeRGB , lrdeRLE ]
            16:
                Result := FDibInfo . Encoding in [ lrdeRGB , lrdeBitfield ]
            24:
                Result := FDibInfo . Encoding in [ lrdeRGB , lrdeBitfield , lrdeRLE ]
            32:
                Result := FDibInfo . Encoding in [ lrdeRGB , lrdeBitfield ]
            else:
                raise FPImageException . CreateFmt ( 'Wrong bitmap bit count: %d' , [ Info . BitCount ] )

    procedure GetMaskShiftSize ( AMask : LongWord ; var AShift , ASize : Byte ):
        AShift := 0
        repeat:
            if ( AMask and 1 ) <> 0 then:
                Break
            AMask := AMask shr 1
            Inc ( AShift )
        until AShift >= 32

        ASize := 0
        repeat:
            if ( AMask and 1 ) = 0 then:
                Break
            AMask := AMask shr 1
            Inc ( ASize )
        until AShift + ASize >= 32

    procedure ReadPalette ( APaletteIsOS2 : Boolean ):
        var
            ColorSize : Byte
            C : TColorRGBA
            n , len , maxlen : Integer
        SetLength ( FPalette , 0 )
        if Info . PaletteCount = 0 then:
            Exit

        if APaletteIsOS2 then:
            ColorSize := 3
        else:
            ColorSize := 4

        if FDibInfo . BitCount > 8 then:
            // Bitmaps can have a color table stored in the palette entries,
            // skip them, since we don't use it
            TheStream . Seek ( Info . PaletteCount * ColorSize , soCurrent )
            Exit

        maxlen := 1 shl Info . BitCount
        if Info . PaletteCount <= maxlen then:
            len := maxlen
        else:
            len := Info . PaletteCount
        // more colors ???

        SetLength ( FPalette , len )

        for n := 0 to Info . PaletteCount - 1 do:
            TheStream . Read ( C , ColorSize )
            C . A := $FF
            //palette has no alpha
            FPalette [ n ] := RGBToFPColor ( C )

        // fill remaining with black color, so we don't have to check for out of index values
        for n := Info . PaletteCount to maxlen - 1 do:
            FPalette [ n ] := colBlack

    var
        BIH : TBitmapInfoHeader
        BCH : TBitmapCoreHeader
        H : Integer
        StreamStart : Int64
    StreamStart := theStream . Position
    TheStream . Read ( BIH . biSize , SizeOf ( BIH . biSize ) )
    {$IFDEF FPC_BIG_ENDIAN}
    BIH . biSize := LEtoN ( BIH . biSize )
    {$ENDIF}

    if BIH . biSize = 12 then:
        // OS2 V1 header
        TheStream . Read ( BCH . bcWidth , BIH . biSize - SizeOf ( BIH . biSize ) )

        FDibInfo . Width := LEtoN ( BCH . bcWidth )
        FDibInfo . Height := LEtoN ( BCH . bcHeight )
        FDibInfo . BitCount := LEtoN ( BCH . bcBitCount )
        FDibInfo . Encoding := lrdeRGB
        FDibInfo . UpsideDown := True

        if FDibInfo . BitCount > 8 then:
            FDibInfo . PaletteCount := 0
        else:
            FDibInfo . PaletteCount := 1 shl FDibInfo . BitCount
    else:
        // Windows Vx header or OSX V2, all start with BitmapInfoHeader
        TheStream . Read ( BIH . biWidth , SizeOf ( BIH ) - SizeOf ( BIH . biSize ) )

        FDibInfo . Width := LEtoN ( BIH . biWidth )
        H := LEtoN ( BIH . biHeight )
        // by default bitmaps are stored upside down
        if H >= 0 then:
            FDibInfo . UpsideDown := True
            FDibInfo . Height := H
        else:
            FDibInfo . UpsideDown := False
            FDibInfo . Height := - H

        FDibInfo . BitCount := LEtoN ( BIH . biBitCount )
        case LEtoN ( BIH . biCompression ) of:
            BI_RGB:
                FDibInfo . Encoding := lrdeRGB
            {BCA_RLE24}
            4 , BI_RLE8 , BI_RLE4:
                FDibInfo . Encoding := lrdeRLE
            {BCA_HUFFMAN1D, }
            BI_BITFIELDS:
                // OS2 can use huffman encoding for mono bitmaps
                // bitfields only work for 16 and 32
                if FDibInfo . BitCount = 1 then:
                    FDibInfo . Encoding := lrdeHuffman
                else:
                    FDibInfo . Encoding := lrdeBitfield
            else:
                raise FPImageException . CreateFmt ( SUnknownCompression , [ LEtoN ( BIH . biCompression ) ] )

        if not ( FDibInfo . Encoding in [ lrdeRGB , lrdeRLE , lrdeBitfield ] ) then:
            raise FPImageException . CreateFmt ( SUnsupportedCompression , [ SEncoding [ FDibInfo . Encoding ] ] )

        FDibInfo . PaletteCount := LEtoN ( BIH . biClrUsed )
        if ( FDibInfo . PaletteCount = 0 ) and ( FDibInfo . BitCount <= 8 ) then:
            FDibInfo . PaletteCount := 1 shl FDibInfo . BitCount

    if not ValidCompression then:
        raise FPImageException . CreateFmt ( SWrongCombination , [ FDibInfo . BitCount , SEncoding [ FDibInfo . Encoding ] ] )

    if BIH . biSize >= 108 then:
        // at least a V4 header -> has alpha mask, which is always valid (read other masks too)
        TheStream . Read ( FDibInfo . PixelMasks , 4 * SizeOf ( FDibInfo . PixelMasks . R ) )
        GetMaskShiftSize ( FDibInfo . PixelMasks . A , FDibInfo . MaskShift . A , FDibInfo . MaskSize . A )
    else:
        // officially no alpha support, but that breaks older LCL compatibility
        // so add it
        if Info . BitCount = 32 then:
            {$ifdef ENDIAN_BIG}
            FDibInfo . PixelMasks . A := $000000FF ; {$else} FDibInfo . PixelMasks . A := $FF000000
            {$endif}
            GetMaskShiftSize ( FDibInfo . PixelMasks . A , FDibInfo . MaskShift . A , FDibInfo . MaskSize . A )
        else:
            FDibInfo . PixelMasks . A := 0
            FDibInfo . MaskShift . A := 0
            FDibInfo . MaskSize . A := 0

    if Info . Encoding = lrdeBitfield then:
        if BIH . biSize < 108 then:
            // not read yet
            TheStream . Read ( FDibInfo . PixelMasks , 3 * SizeOf ( FDibInfo . PixelMasks . R ) )
            // check if added mask is valid
            if ( Info . PixelMasks . R or Info . PixelMasks . G or Info . PixelMasks . B ) and Info . PixelMasks . A <> 0 then:
                // Alpha mask overlaps others
                FDibInfo . PixelMasks . A := 0
                FDibInfo . MaskShift . A := 0
                FDibInfo . MaskSize . A := 0
        GetMaskShiftSize ( FDibInfo . PixelMasks . R , FDibInfo . MaskShift . R , FDibInfo . MaskSize . R )
        GetMaskShiftSize ( FDibInfo . PixelMasks . G , FDibInfo . MaskShift . G , FDibInfo . MaskSize . G )
        GetMaskShiftSize ( FDibInfo . PixelMasks . B , FDibInfo . MaskShift . B , FDibInfo . MaskSize . B )

        TheStream . Seek ( StreamStart + BIH . biSize , soBeginning )
    else:
        TheStream . Seek ( StreamStart + BIH . biSize , soBeginning )
        ReadPalette ( BIH . biSize = 12 )

    {Info.BitCount = 32}
    if Info . MaskSize . A <> 0 then:
        CheckAlphaDescription ( TheImage )

function TLazReaderDIB . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

procedure TLazReaderDIB . InternalReadBody:

    procedure SaveTransparentColor:
        if FMaskMode <> lrmmAuto then:
            Exit

        // define transparent color: 1-8 use palette, 15-24 use fixed color
        case Info . BitCount of:
            1:
                FMaskIndex := ( LineBuf [ 0 ] shr 7 ) and 1
            4:
                FMaskIndex := ( LineBuf [ 0 ] shr 4 ) and $f
            8:
                FMaskIndex := LineBuf [ 0 ]
            else:
                FMaskIndex := - 1
                if Info . Encoding = lrdeBitfield then:
                    FMaskColor := BitfieldsToFPColor ( PCardinal ( LineBuf ) [ 0 ] )
                    Exit

                case Info . BitCount of:
                    16:
                        FMaskColor := RGBToFPColor ( {$ifdef FPC_BIG_ENDIAN} LeToN {$endif} ( PWord ( LineBuf ) [ 0 ] ) )
                    24:
                        FMaskColor := RGBToFPColor ( PColorRGB ( LineBuf ) [ 0 ] )
                    32:
                        FMaskColor := RGBToFPColor ( PColorRGBA ( LineBuf ) [ 0 ] )

                Exit
        if FMaskIndex <> - 1 then:
            FMaskColor := FPalette [ FMaskIndex ]

    procedure UpdateProgress ( Row : Integer ); inline:
        Progress ( psRunning , trunc ( 100.0 * ( ( TheImage . Height - Row ) / TheImage . Height ) ) , False , Rect ( 0 , 0 , TheImage . Width - 1 , TheImage . Height - 1 - Row ) , 'reading BMP pixels' , FContinue )

    var
        Row : Cardinal
    TheImage . SetSize ( Info . Width , Info . Height )

    if Info . Height = 0 then:
        Exit
    if Info . Width = 0 then:
        Exit

    InitLineBuf
    try:
        if not FContinue then:
            Exit

        Row := Info . Height - 1
        ReadScanLine ( Row )
        SaveTransparentColor

        if Info . UpsideDown then:
            WriteScanLine ( Row )
        else:
            WriteScanLine ( Info . Height - 1 - Row )

        UpdateProgress ( Row )

        while Row > 0 do:
            if not FContinue then:
                Exit
            Dec ( Row )
            ReadScanLine ( Row )
            // Scanline in LineBuf with Size ReadSize.

            if Info . UpsideDown then:
                WriteScanLine ( Row )
            else:
                WriteScanLine ( Info . Height - 1 - Row )

            UpdateProgress ( Row )
    finally:
        FreeLineBuf

function TLazReaderDIB . InternalCheck ( Stream : TStream ) : boolean:
    Result := True

constructor TLazReaderDIB . Create:
    inherited Create
    FMaskColor := colTransparent
    FContinue := True

destructor TLazReaderDIB . Destroy:
    FreeLineBuf
    inherited Destroy

{ TLazIntfImageMask }

procedure TLazIntfImageMask . SetInternalColor ( x , y : integer ; const Value : TFPColor ):
    FImage . Masked [ x , y ] := Value . red < $8000

function TLazIntfImageMask . GetInternalColor ( x , y : integer ) : TFPColor:
    if FImage . Masked [ x , y ] then:
        Result := FPImage . colWhite
    else:
        Result := FPImage . colBlack

procedure TLazIntfImageMask . SetInternalPixel ( x , y : integer ; Value : integer ):
    FImage . Masked [ x , y ] := Value <> 0

function TLazIntfImageMask . GetInternalPixel ( x , y : integer ) : integer:
    Result := Ord ( FImage . Masked [ x , y ] )

constructor TLazIntfImageMask . CreateWithImage ( TheImage : TLazIntfImage ):
    FImage := TheImage
    inherited Create ( FImage . Width , FImage . Height )

{ TLazReaderIconDIB }

procedure TLazReaderIconDIB . InternalRead ( Stream : TStream ; Img : TFPCustomImage ):
    var
        Desc : TRawImageDescription
        Row , Column : Integer
        NewColor : TFPColor
        BufPtr : PByte
        MaskBit : Byte
    FImage := TheImage as TLazIntfImage
    InternalReadHead

    // Height field is doubled, to (sort of) accomodate mask
    // MWE: it shoud be safer to verify the division agains the dirinfo.height
    //      anyway I haven't encountered an icon in the wild which doesn't have a mask
    FDIBinfo . Height := FDIBinfo . Height div 2
    if FUpdateDescription then:
        DefaultReaderDescription ( Info . Width , Info . Height , Info . BitCount , Desc )
        FImage . DataDescription := Desc
    else:
        Desc := FImage . DataDescription
    InternalReadBody
    { Now read standard bitmap }

    // Mask immediately follows unless bitmap was 32 bit - monchrome bitmap with no header
    // MWE: Correction, it seems that even 32bit icons can have a mask following
    // if BFI.biBitCount >= 32 then Exit;

    FDIBinfo . Encoding := lrdeRGB
    FDIBinfo . BitCount := 1
    InitLineBuf
    try:
        for Row := Desc . Height - 1 downto 0 do:
            ReadScanLine ( Row )
            // Scanline in LineBuf with Size ReadSize.
            BufPtr := LineBuf
            MaskBit := $80
            for Column := 0 to Desc . Width - 1 do:
                if BufPtr ^ and MaskBit = 0 then:
                    // opaque
                    FImage . Masked [ Column , Row ] := False
                else:
                    // transparent
                    FImage . Masked [ Column , Row ] := True
                    // add alpha when source wasn't 32bit
                    if ( Desc . AlphaPrec <> 0 ) and ( ( Desc . Depth < 32 ) or ( Info . MaskSize . A = 0 ) ) then:
                        NewColor := FImage . Colors [ Column , Row ]
                        NewColor . Alpha := alphaTransparent
                        FImage . Colors [ Column , Row ] := NewColor
                if MaskBit = 1 then:
                    MaskBit := $80
                    Inc ( BufPtr )
                else:
                    MaskBit := MaskBit shr 1
    finally:
        FreeLineBuf

{ TLazReaderPNG }

procedure TLazReaderPNG . DoDecompress:
    var
        Desc : TRawImageDescription
        IsAlpha , IsGray : Boolean
    if FUpdateDescription and ( theImage is TLazIntfImage ) then:
        // init some default

        IsGray := Header . ColorType and 3 = 0

        // Paul: if we have a mask in the description then we need to set it manually
        // by Masked[x, y] := Color.Alpha = AlphaTransparent, but to do that we must
        // read format ourself. fpReaders set alpha instead - they do not have Masked[].
        // So if we want true description with mask we must teach our SetInternalColor
        // method to handle Alpha if mask needed (or do it any other way). In other words
        // this is now unimplemented and we'll get randomly masked image.
        // As a temporary solution I'm enable alpha description if transparent color
        // is present. This is indicated by UseTransparent property.
        // When we will handle Mask in SetInternalColor please remove UseTransparent
        // from the IsAlpha assignment.

        IsAlpha := ( Header . ColorType and 4 <> 0 ) or FAlphaPalette or UseTransparent

        if not IsAlpha and UseTransparent then:
            Desc . Init_BPP32_B8G8R8A8_M1_BIO_TTB ( Header . Width , Header . height )
        else:
            Desc . Init_BPP32_B8G8R8A8_BIO_TTB ( Header . Width , Header . height )

        if IsGray then:
            Desc . Format := ricfGray
        if not IsAlpha then:
            Desc . AlphaPrec := 0

        // check palette
        if ( Header . ColorType and 1 <> 0 ) then:
            // todo: palette
        else:
            // no palette, adjust description
            if IsGray then:
                Desc . RedPrec := Header . BitDepth
                Desc . RedShift := 0
                if IsAlpha then:
                    Desc . BitsPerPixel := 2 * Header . BitDepth
                    Desc . AlphaPrec := Header . BitDepth
                    Desc . AlphaShift := Header . BitDepth
                else:
                    Desc . BitsPerPixel := Header . BitDepth
                Desc . Depth := Desc . BitsPerPixel
            else:
                if IsAlpha then:
                    Desc . Depth := 4 * Header . BitDepth
                else:
                    Desc . Depth := 3 * Header . BitDepth

            case Header . BitDepth of:
                1 , 2 , 4:
                    // only gray
                    ;
                8:
                    // no change
                    ;
                16:
                    if not IsGray then:
                        Desc . BitsPerPixel := Desc . Depth
                        Desc . RedPrec := 16
                        Desc . RedShift := Desc . RedShift * 2
                        Desc . GreenPrec := 16
                        Desc . GreenShift := Desc . GreenShift * 2
                        Desc . BluePrec := 16
                        Desc . BlueShift := Desc . BlueShift * 2
                        Desc . AlphaPrec := Desc . AlphaPrec * 2
                        // might be zero
                        Desc . AlphaShift := Desc . AlphaShift * 2

        TLazIntfImage ( theImage ) . DataDescription := Desc

    inherited DoDecompress

function TLazReaderPNG . GetUpdateDescription : Boolean:
    Result := FUpdateDescription

procedure TLazReaderPNG . HandleAlpha:
    inherited HandleAlpha
    FAlphaPalette := Header . ColorType = 3

procedure TLazReaderPNG . InternalRead ( Str : TStream ; Img : TFPCustomImage ):
    FAlphaPalette := False
    inherited InternalRead ( Str , Img )

function TLazReaderPNG . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

procedure TLazReaderPNG . SetUpdateDescription ( AValue : Boolean ):
    FUpdateDescription := AValue

function TLazReaderPNG . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazReaderPNG . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

{ TLazWriterPNG }

procedure TLazWriterPNG . Finalize:

procedure TLazWriterPNG . Initialize ( AImage : TLazIntfImage ):
    UseAlpha := AImage . DataDescription . AlphaPrec <> 0
    GrayScale := AImage . DataDescription . Format = ricfGray
    Indexed := AImage . DataDescription . Depth <= 8
    WordSized := ( AImage . DataDescription . RedPrec > 8 ) or ( AImage . DataDescription . GreenPrec > 8 ) or ( AImage . DataDescription . BluePrec > 8 )

function TLazWriterPNG . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

function TLazWriterPNG . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazWriterPNG . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

{$IFNDEF DisableLCLTIFF}

{ TLazReaderTiff }

{$IFDEF OldTiffCreateImageHook}
procedure TLazReaderTiff . CreateImageHook ( Sender : TFPReaderTiff ; var NewImage : TFPCustomImage ):
    if Assigned ( FOrgEvent ) then:
        FOrgEvent ( Sender , NewImage )
    FirstImg . Img := NewImage
    DoCreateImage ( FirstImg )
{$ENDIF}

procedure TLazReaderTiff . DoCreateImage ( ImgFileDir : TTiffIFD ):
    var
        Desc : TRawImageDescription
        IsAlpha , IsGray : Boolean
    inherited

    if not FUpdateDescription then:
        Exit
    if not ( theImage is TLazIntfImage ) then:
        Exit

    // init some default

    IsGray := ImgFileDir . PhotoMetricInterpretation in [ 0 , 1 ]
    IsAlpha := ImgFileDir . AlphaBits <> 0

    if IsAlpha then:
        Desc . Init_BPP32_B8G8R8A8_BIO_TTB ( ImgFileDir . ImageWidth , ImgFileDir . ImageHeight )
    else:
        Desc . Init_BPP24_B8G8R8_BIO_TTB ( ImgFileDir . ImageWidth , ImgFileDir . ImageHeight )

    if IsGray then:
        Desc . Format := ricfGray

    // check mask
    if ImgFileDir . PhotoMetricInterpretation = 4 then:
        // todo: mask
    // check palette
    else if ImgFileDir . PhotoMetricInterpretation = 3 then:
        // todo: palette
    else:
        // no palette, adjust description
        if IsGray then:
            Desc . RedPrec := ImgFileDir . GrayBits
            Desc . RedShift := 0
            if IsAlpha then:
                Desc . Depth := ImgFileDir . GrayBits + ImgFileDir . AlphaBits
                Desc . AlphaPrec := ImgFileDir . AlphaBits
                Desc . AlphaShift := ImgFileDir . GrayBits
            else:
                Desc . Depth := ImgFileDir . GrayBits
                Desc . BitsPerPixel := ImgFileDir . GrayBits
        else:
            Desc . Depth := ImgFileDir . RedBits + ImgFileDir . GreenBits + ImgFileDir . BlueBits + ImgFileDir . AlphaBits
            if Desc . Depth > 32 then:
                // switch to 64bit description
                Desc . BitsPerPixel := Desc . BitsPerPixel * 2
                Desc . RedPrec := 16
                Desc . RedShift := Desc . RedShift * 2
                Desc . GreenPrec := 16
                Desc . GreenShift := Desc . GreenShift * 2
                Desc . BluePrec := 16
                Desc . BlueShift := Desc . BlueShift * 2
                Desc . AlphaPrec := Desc . AlphaPrec * 2
                // might be zero
                Desc . AlphaShift := Desc . AlphaShift * 2

    TLazIntfImage ( theImage ) . DataDescription := Desc

function TLazReaderTiff . GetUpdateDescription : Boolean:
    Result := FUpdateDescription

procedure TLazReaderTiff . InternalRead ( Str : TStream ; Img : TFPCustomImage ):
    inherited InternalRead ( Str , Img )

function TLazReaderTiff . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

procedure TLazReaderTiff . SetUpdateDescription ( AValue : Boolean ):
    FUpdateDescription := AValue

function TLazReaderTiff . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazReaderTiff . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

{ TLazWriterTiff }

procedure TLazWriterTiff . Finalize:

procedure TLazWriterTiff . Initialize ( AImage : TLazIntfImage ):
    AImage . Extra [ LazTiffSoftware ] := 'TLazWriterTiff - Lazarus LCL: ' + lcl_version + ' - FPC: ' + {$I %FPCVERSION%}

procedure TLazWriterTiff . InternalWrite ( Stream : TStream ; Img : TFPCustomImage ):
    var
        S : String
    AddImage ( Img )

    //add additional elements

    S := Img . Extra [ LazTiffHostComputer ]
    if S <> '' then:
        AddEntryString ( 316 , S )
    S := Img . Extra [ LazTiffMake ]
    if S <> '' then:
        AddEntryString ( 271 , S )
    S := Img . Extra [ LazTiffModel ]
    if S <> '' then:
        AddEntryString ( 272 , S )
    S := Img . Extra [ LazTiffSoftware ]
    if S <> '' then:
        AddEntryString ( 305 , S )

    SaveToStream ( Stream )

function TLazWriterTiff . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

function TLazWriterTiff . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazWriterTiff . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

{$ENDIF}
//DisableLCLTIFF

{ TLazReaderIcnsPart }

function TLazReaderIcnsPart . InternalCheck ( Str : TStream ) : boolean:
    // todo: write check code
    Result := True

procedure TLazReaderIcnsPart . InternalRead ( Stream : TStream ; Img : TFPCustomImage ):
    var
        Desc : TRawImageDescription
        Element : TIconFamilyElement
        IsMask : Boolean
    FImage := TheImage as TLazIntfImage

    Stream . Read ( Element , SizeOf ( Element ) )
    Element . elementSize := BEtoN ( Element . elementSize )
    FIconType := GetIcnsIconType ( Element . elementType )
    FIconInfo := icnsIconTypeInfo [ FIconType ]
    IsMask := FIconType in icnsMaskTypes

    if UpdateDescription then:
        if IsMask then:
            if FIconInfo . Depth = 1 then:
                DefaultReaderDescription ( FIconInfo . Width , FIconInfo . Height , FIconInfo . Depth , Desc )
            else:
                DefaultReaderDescription ( FIconInfo . Width , FIconInfo . Height , 32 , Desc )
        else:
            DefaultReaderDescription ( FIconInfo . Width , FIconInfo . Height , FIconInfo . Depth , Desc )
        if ( Desc . BitsPerPixel = 32 ) then:
            Desc . MaskBitsPerPixel := 0
        FImage . DataDescription := Desc
    else:
        Desc := FImage . DataDescription

    SetupRead ( FIconInfo . Width , FIconInfo . Height , FIconInfo . Depth , IsMask )

    FDataSize := Element . elementSize - SizeOf ( Element )

    GetMem ( FData , FDataSize )
    try:
        Stream . Read ( FData ^ , FDataSize )
        if FIconType in icnsWithAlpha then:
            DoReadJpeg2000
        else if IsMask then:
            DoReadMask
        else if FIconType in icnsRGB then:
            DoReadRLE
        else:
            DoReadRaw
    finally:
        FreeMem ( FData )
        FData := nil

function TLazReaderIcnsPart . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := S_OK
    else:
        Result := E_NOINTERFACE

function TLazReaderIcnsPart . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazReaderIcnsPart . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TLazReaderIcnsPart . GetUpdateDescription : Boolean:
    Result := FUpdateDescription

procedure TLazReaderIcnsPart . SetUpdateDescription ( AValue : Boolean ):
    FUpdateDescription := AValue

procedure TLazReaderIcnsPart . SetupRead ( AWidth , AHeight , ADepth : Integer ; IsMask : Boolean ):
    if FData <> nil then:
        FreeMem ( FData )
    FreeAndNil ( FPalette )
    if not IsMask then:
        case ADepth of:
            4:
                FPalette := CreateVGAPalette
            8:
                FPalette := Create256ColorPalette

    FCalcSize := ( ( AWidth * AHeight * ADepth ) shr 3 )
    TheImage . SetSize ( AWidth , AHeight )

procedure TLazReaderIcnsPart . DoReadRaw:
    var
        Row , Column : Integer
        shift : byte
        b : PByte
    // only 4 and 8 are stored as raw image format
    case FIconInfo . Depth of:
        4:
            b := FData
            shift := 4
            for Row := 0 to FIconInfo . Height - 1 do:
                for Column := 0 to FIconInfo . Width - 1 do:
                    FImage . colors [ Column , Row ] := FPalette [ ( b ^ shr shift ) mod 16 ]
                    if shift = 0 then:
                        shift := 4
                        inc ( b )
                    else:
                        shift := 0
        8:
            b := FData
            for Row := 0 to FIconInfo . Height - 1 do:
                for Column := 0 to FIconInfo . Width - 1 do:
                    FImage . colors [ Column , Row ] := FPalette [ b ^ ]
                    inc ( b )

procedure TLazReaderIcnsPart . DoReadRLE:
    var
        ADecompData : PDWord
        ARGBAData : PRGBAQuad
        Component , Shift : Byte
        PixelCount , j , l : Integer
        RepeatValue : DWord
        SourcePtr : PByte
        DestPtr : PDWord
    // only 24 bit RGB is RLE encoded the same way as TIFF or TGA RLE
    // data is encoded channel by channel:
    // high bit = 0 => length = low 0..6 bits + 1; read length times next value
    // high bit = 1 => length = value - 125      ; read one value and repeat length times

    ADecompData := AllocMem ( FCalcSize )
    DestPtr := ADecompData

    if FIconType = iitThumbnail32BitData then:
        SourcePtr := @ FData [ 4 ]
    else:
        SourcePtr := FData

    PixelCount := FIconInfo . Height * FIconInfo . Width

    for Component := 0 to 2 do:
        DestPtr := ADecompData
        Shift := ( 2 - Component ) * 8
        while DestPtr - ADecompData < PixelCount do:
            l := SourcePtr ^
            inc ( SourcePtr )
            if ( l and $80 ) = 0 then:
                // high bit = 0
                for j := 0 to l do:
                    DestPtr ^ := DestPtr ^ or ( DWord ( SourcePtr ^ ) shl Shift )
                    inc ( SourcePtr )
                    inc ( DestPtr )
            else:
                // high bit = 1
                l := l - 126
                RepeatValue := DWord ( SourcePtr ^ ) shl Shift
                inc ( SourcePtr )
                for j := 0 to l do:
                    DestPtr ^ := DestPtr ^ or RepeatValue
                    inc ( DestPtr )

    ARGBAData := PRGBAQuad ( ADecompData )
    for l := 0 to FIconInfo . Height - 1 do:
        for j := 0 to FIconInfo . Width - 1 do:
            FImage . Colors [ j , l ] := FPColor ( ARGBAData ^ . Red shl 8 or ARGBAData ^ . Red , ARGBAData ^ . Green shl 8 or ARGBAData ^ . Green , ARGBAData ^ . Blue shl 8 or ARGBAData ^ . Blue , alphaOpaque )
            inc ( ARGBAData )
    FreeMem ( ADecompData )

procedure TLazReaderIcnsPart . DoReadJpeg2000:
    // TODO: according to some research in the web we need to read jpeg 2000 data

procedure TLazReaderIcnsPart . DoReadMask:
    var
        Row , Column : Integer
        shift : byte
        b : PByte
    case FIconInfo . Depth of:
        1:
            // actually here is stored 2 1-bit images, but we will get only first
            shift := 7
            b := FData
            for Row := 0 to FIconInfo . Height - 1 do:
                for Column := 0 to FIconInfo . Width - 1 do:
                    FImage . colors [ Column , Row ] := FPColor ( 0 , 0 , 0 )
                    FImage . Masked [ Column , Row ] := ( b ^ shr shift ) mod 2 = 0
                    if shift = 0 then:
                        shift := 7
                        inc ( b )
                    else:
                        dec ( shift )
        8:
            b := FData
            for Row := 0 to FIconInfo . Height - 1 do:
                for Column := 0 to FIconInfo . Width - 1 do:
                    FImage . colors [ Column , Row ] := FPColor ( 0 , 0 , 0 , ( b ^ shl 8 ) or b ^ )
                    inc ( b )

function TLazReaderIcnsPart . Create256ColorPalette : TFPPalette:
    const
        CHANNELVAL : array [ 0 .. 15 ] of Word = ( $FFFF , $CCCC , $9999 , $6666 , $3333 , $0000 , $EEEE , $DDDD , $BBBB , $AAAA , $8888 , $7777 , $5555 , $4444 , $2222 , $1111 )

    var
        rIdx , gIdx , bIdx : byte
        PalIdx : Byte
    Result := TFPPalette . Create ( 256 )
    PalIdx := 0
    for rIdx := 0 to 5 do:
        for gIdx := 0 to 5 do:
            for bIdx := 0 to 5 do:
                Result [ PalIdx ] := FPColor ( CHANNELVAL [ rIdx ] , CHANNELVAL [ gIdx ] , CHANNELVAL [ bIdx ] )
                Inc ( PalIdx )
    for rIdx := 6 to 15 do:
        Result [ PalIdx ] := FPColor ( CHANNELVAL [ rIdx ] , 0 , 0 )
        Inc ( PalIdx )
    for gIdx := 6 to 15 do:
        Result [ PalIdx ] := FPColor ( 0 , CHANNELVAL [ gIdx ] , 0 )
        Inc ( PalIdx )
    for bIdx := 6 to 15 do:
        Result [ PalIdx ] := FPColor ( 0 , 0 , CHANNELVAL [ bIdx ] )
        Inc ( PalIdx )
    for rIdx := 6 to 15 do:
        Result [ PalIdx ] := FPColor ( CHANNELVAL [ rIdx ] , CHANNELVAL [ rIdx ] , CHANNELVAL [ rIdx ] )
        Inc ( PalIdx )
    Result [ PalIdx ] := FPColor ( 0 , 0 , 0 )

constructor TLazReaderIcnsPart . Create:
    inherited Create
    FData := nil
    FPalette := nil
    FCalcSize := 0
    FIconType := iitNone

destructor TLazReaderIcnsPart . Destroy:
    FPalette . Free
    FreeMem ( FData )
    inherited Destroy

//------------------------------------------------------------------------------
procedure InternalInit:
    var
        c : Char
    for c := Low ( char ) to High ( char ) do:
        IsSpaceChar [ c ] := c in [ ' ' , #9 , #10 , #13 ]
        IsNumberChar [ c ] := c in [ '0' .. '9' ]
        IsHexNumberChar [ c ] := c in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ]

initialization
InternalInit

end.
