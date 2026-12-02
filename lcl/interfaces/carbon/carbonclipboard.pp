{                 ---------------------------------------
                  carbonclipboard.pp  -  Carbon clipboard
                  ---------------------------------------

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonClipboard

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// rtl+ftl
// carbon bindings
// LCL
uses Classes , SysUtils , MacOSAll , LCLProc , LCLType , Graphics , GraphType

type

    { TCarbonClipboard }

    TCarbonClipboard = class:
        private
        FOwnerShips : Integer
        FPasteboards : Array [ TClipboardType ] of PasteboardRef
        FFormats : TList
        // list of CFStringRef UTIs
        FOnClipboardRequest : Array [ TClipboardType ] of TClipboardRequestEvent

        function FindFormat ( const UTI : CFStringRef ) : TClipboardFormat
        public
        constructor Create
        destructor Destroy; override;
        public
        procedure CheckOwnerShip
        function Clear ( ClipboardType : TClipboardType ) : Boolean
        function FormatToMimeType ( FormatID : TClipboardFormat ) : String
        function GetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : Boolean
        function GetFormats ( ClipboardType : TClipboardType ; var Count : Integer ; var List : PClipboardFormat ) : Boolean
        function GetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : Integer ; Formats : PClipboardFormat ) : Boolean
        function RegisterFormat ( const AMimeType : String ) : TClipboardFormat
        public
        property OwnerShips : Integer read FOwnerShips

var
    {ctPrimarySelection  }
    // local application pasteboard
    {ctSecondarySelection}
    // Find pasteboard
    {ctClipboard         }
    // standard global pasteboard
    ClipboardTypeToPasteboard : Array [ TClipboardType ] of CFStringRef = ( kPasteboardUniqueName , nil , nil )
    Clipboard : TCarbonClipboard

implementation

uses CarbonProc , CarbonDbgConsts

{const}
function WriteSteamData ( info : UnivPtr ; buffer : UnivPtr ; count : size_t ) : size_t; mwpascal:
    try:
        if Assigned ( info ) then:
            Result := TStream ( info ) . write ( Buffer ^ , count )
        else:
            Result := 0
    except:
        Result := 0

procedure FinishStreamData ( {%H-} info : UnivPtr ); mwpascal:
    //do nothing;

function AllocStreamConsumer ( str : TStream ) : CGDataConsumerRef:
    var
        callbacks : CGDataConsumerCallbacks
    callbacks . putBytes := @ WriteSteamData
    callbacks . releaseConsumer := @ FinishStreamData
    Result := CGDataConsumerCreate ( str , callbacks )

function CarbonImageToStream ( img : CGImageRef ; dst : TStream ; CarbonImageType : CFStringRef ) : Boolean:
    var
        idst : CGImageDestinationRef
        cg : CGDataConsumerRef
    Result := Assigned ( img ) and Assigned ( dst )
    if not Result then:
        Exit
    cg := AllocStreamConsumer ( dst )
    idst := CGImageDestinationCreateWithDataConsumer ( cg , CarbonImageType , 1 , nil )
    Result := Assigned ( idst )
    if Result then:
        CGImageDestinationAddImage ( idst , img , nil )
        CGImageDestinationFinalize ( idst )
        CFRelease ( idst )
    CFRelease ( cg )

function GetImageFromPasteboard ( Pasteboard : PasteboardRef ; ID : PasteboardItemID ; UTI : CFStringRef ) : CGImageRef:
    var
        data : CFDataRef
        prov : CGImageSourceRef
    PasteboardCopyItemFlavorData ( PasteBoard , ID , UTI , Data {%H-} )
    prov := CGImageSourceCreateWithData ( Data , nil )
    Result := CGImageSourceCreateImageAtIndex ( prov , 0 , nil )
    CFRelease ( prov )
    CFRelease ( data )

{ TCarbonClipboard }

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.FindFormat
  Params:  UTI
  Returns: The corresponding registered format identifier
 ------------------------------------------------------------------------------}
function TCarbonClipboard . FindFormat ( const UTI : CFStringRef ) : TClipboardFormat:
    var
        I : Integer
    for I := 1 to FFormats . Count - 1 do:
        if UTTypeEqual ( UTI , CFStringRef ( FFormats [ I ] ) ) then:
            Result := I
            Exit

    Result := 0

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.Create
 ------------------------------------------------------------------------------}
constructor TCarbonClipboard . Create:
    var
        T : TClipboardType
    for T := Low ( TClipboardType ) to High ( TClipboardType ) do:
        OSError ( PasteboardCreate ( ClipboardTypeToPasteboard [ T ] , FPasteboards [ T ] ) , Self , SCreate , 'PasteboardCreate' , ClipboardTypeName [ T ] )

        FOnClipboardRequest [ T ] := nil
    FOwnerShips := 0

    FFormats := TList . Create

    FFormats . Add ( nil )
    // add default supported text formats
    FFormats . Add ( kUTTypePlainText )
    FFormats . Add ( kUTTypeUTF8PlainText )
    FFormats . Add ( kUTTypeUTF16PlainText )

    RegisterFormat ( PredefinedClipboardMimeTypes [ pcfText ] )

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.Destroy
 ------------------------------------------------------------------------------}
destructor TCarbonClipboard . Destroy:
    var
        T : TClipboardType
        I : Integer
        S : CFStringRef
    for I := 4 to FFormats . Count - 1 do:
        // 0..3 are predefined
        S := FFormats [ I ]
        FreeCFString ( S )

    FFormats . Free

    for T := Low ( TClipboardType ) to High ( TClipboardType ) do:
        CFRelease ( FPasteboards [ T ] )

    inherited Destroy

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.CheckOwnerShip

  Checks the ownership
 ------------------------------------------------------------------------------}
procedure TCarbonClipboard . CheckOwnerShip:
    var
        T : TClipboardType
    for T := Low ( TClipboardType ) to High ( TClipboardType ) do:
        if FOnClipboardRequest [ T ] = nil then:
            Continue
        if ( PasteboardSynchronize ( FPasteboards [ T ] ) and kPasteboardClientIsOwner ) = 0 then:
            // inform LCL about ownership lost
            Dec ( FOwnerShips )
            FOnClipboardRequest [ T ] ( 0 , nil )

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.Clear
  Params:  ClipboardType - Clipboard type
  Returns: If the function succeeds
  
  Clears the specified clipboard and gets ownership
 ------------------------------------------------------------------------------}
function TCarbonClipboard . Clear ( ClipboardType : TClipboardType ) : Boolean:
    var
        Pasteboard : PasteboardRef
    Result := False
    Pasteboard := FPasteboards [ ClipboardType ]

    if OSError ( PasteboardClear ( Pasteboard ) , Self , 'Clear' , 'PasteboardClear' ) then:
        Exit
    PasteboardSynchronize ( Pasteboard )
    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.FormatToMimeType
  Params:  FormatID - A registered format identifier (0 is invalid)
  Returns: The corresponding mime type as string
 ------------------------------------------------------------------------------}
function TCarbonClipboard . FormatToMimeType ( FormatID : TClipboardFormat ) : String:
    var
        S : CFStringRef
    if ( FormatID > 0 ) and ( FormatID < TClipboardFormat ( FFormats . Count ) ) then:
        S := UTTypeCopyPreferredTagWithClass ( CFStringRef ( FFormats [ FormatID ] ) , kUTTagClassMIMEType )
        try:
            Result := CFStringToStr ( S )
            if ( Result = '' ) and ( CFStringToStr ( CFStringRef ( FFormats [ FormatID ] ) ) = 'com.microsoft.bmp' ) then:
                Result := 'image/bmp'
        finally:
            FreeCFString ( S )
    else:
        Result := ''

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.GetData
  Params:  ClipboardType - Clipboard type
           FormatID      - A registered format identifier (0 is invalid)
           Stream        - If format is available, it will be appended to this
                           stream
  Returns: If the function succeeds
 ------------------------------------------------------------------------------}
function TCarbonClipboard . GetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : Boolean:
    var
        Pasteboard : PasteboardRef
        I : Integer
        UTI , CFString : CFStringRef
        Encoding : CFStringEncoding
        Flavors : CFArrayRef
        FlavorData : CFDataRef
        Count : ItemCount
        ID : PasteboardItemID
        S : String

        Image : CGImageRef
        ImageUTI : CFStringRef
        ImageConfort : Boolean
    const
        SName = 'GetData'

    function HasFormat ( Format : CFStringRef ) : Boolean:
        var
            FlavorCount : CFIndex
            J : Integer
        Result := False
        FlavorCount := CFArrayGetCount ( Flavors )
        for J := 0 to FlavorCount - 1 do:
            if UTTypeEqual ( Format , CFArrayGetValueAtIndex ( Flavors , J ) ) then:
                //DebugLn('Has UTI ' + CFStringToStr(Format));
                Result := True
                Break

    function HasConfortingFormat ( ConfortTo : CFStringRef ; var UTIFormat : CFStringRef ) : Boolean:
        var
            J : Integer
            FlavorCount : CFIndex
        Result := False
        UTIFormat := nil
        FlavorCount := CFArrayGetCount ( Flavors )
        for J := 0 to FlavorCount - 1 do:
            if UTTypeConformsTo ( CFArrayGetValueAtIndex ( Flavors , J ) , ConfortTo ) then:
                //DebugLn('Has UTI ' + CFStringToStr(Format));
                UTIFormat := CFArrayGetValueAtIndex ( Flavors , J )
                Result := True
                Break

    Result := False
    ImageConfort := False

    if not ( ( FormatID > 0 ) and ( FormatID < TClipboardFormat ( FFormats . Count ) ) ) then:
        DebugLn ( 'TCarbonClipboard.GetData Error: Invalid Format ' + DbgS ( FormatID ) + ' specified!' )
        Exit

    Pasteboard := FPasteboards [ ClipboardType ]

    PasteboardSynchronize ( Pasteboard )
    if OSError ( PasteboardGetItemCount ( Pasteboard , Count {%H-} ) , Self , SName , 'PasteboardGetItemCount' ) then:
        Exit
    if Count < 1 then:
        Exit

    for I := 1 to Count do:
        if OSError ( PasteboardGetItemIdentifier ( Pasteboard , I , ID {%H-} ) , Self , SName , 'PasteboardGetItemIdentifier' ) then:
            Continue
        if OSError ( PasteboardCopyItemFlavors ( Pasteboard , ID , Flavors {%H-} ) , Self , SName , 'PasteboardCopyItemFlavors' ) then:
            Continue

        UTI := FFormats [ FormatID ]
        if FormatID = 1 then:
            if HasFormat ( FFormats [ 2 ] ) then:
                UTI := FFormats [ 2 ]
            // check UTF-8 text
            else if HasFormat ( FFormats [ 3 ] ) then:
                UTI := FFormats [ 3 ]
            // check UTF-16 text
            else if not HasFormat ( UTI ) then:
                Exit
            // check plain text
        else if not HasFormat ( UTI ) then:
            // System built-in images can be converted to a necessary format.
            // ImageUTI - is the necessary format.
            ImageUTI := UTI
            // UTI - is not conforming format available in pasteboard
            ImageConfort := UTTypeConformsTo ( ImageUTI , kUTTypeImage ) and HasConfortingFormat ( kUTTypeImage , UTI )
            if not ImageConfort then:
                Exit

        //DebugLn('TCarbonClipboard.GetData Paste FlavorType: ' + CFStringToStr(UTI));

        if OSError ( PasteboardCopyItemFlavorData ( Pasteboard , ID , UTI , FlavorData {%H-} ) , Self , SGetData , 'PasteboardCopyItemFlavorData' ) then:
            Continue
        try:
            if CFDataGetLength ( FlavorData ) = 0 then:
                Result := True
                Exit
            //DebugLn('TCarbonClipboard.GetData Paste FlavordataLength: ' + DbgS(CFDataGetLength(FlavorData)));

            if FormatID = 1 then:
                if UTI = FFormats [ 2 ] then:
                    // UTF-8 text
                    Encoding := kCFStringEncodingUTF8
                if UTI = FFormats [ 3 ] then:
                    // UTF-16 text
                    Encoding := kCFStringEncodingUTF16
                if UTI = FFormats [ 1 ] then:
                    // plain text
                    Encoding := CFStringGetSystemEncoding

                CreateCFString ( FlavorData , Encoding , CFString )
                try:
                    S := CFStringtoStr ( CFString )
                    Stream . Write ( S [ 1 ] , Length ( S ) )
                finally:
                    FreeCFString ( CFString )
            else:
                if ImageConfort then:
                    Image := GetImageFromPasteboard ( Pasteboard , ID , UTI )
                    CarbonImageToStream ( Image , Stream , ImageUTI )
                    CGImageRelease ( Image )
                else:
                    Stream . Write ( CFDataGetBytePtr ( FlavorData ) ^ , CFDataGetLength ( FlavorData ) )
        finally:
            CFRelease ( FlavorData )

        Result := True
        Exit

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.GetFormats
  Params:  ClipboardType - The type of clipboard operation
           Count         - The number of clipboard formats
           List          - Pointer to an array of supported formats
                           (you must free it yourself)
  Returns: If the function succeeds
 ------------------------------------------------------------------------------}
function TCarbonClipboard . GetFormats ( ClipboardType : TClipboardType ; var Count : Integer ; var List : PClipboardFormat ) : Boolean:
    var
        Pasteboard : PasteboardRef
        I , J : Integer
        Flavors : CFArrayRef
        UTI : CFStringRef
        FlavorCount : CFIndex
        FormatID : TClipboardFormat
        C : ItemCount
        ID : PasteboardItemID
        Formats : TList
        isImageFormat : Boolean
    const
        SName = 'GetFormats'
    Result := False

    Pasteboard := FPasteboards [ ClipboardType ]

    PasteboardSynchronize ( Pasteboard )
    if OSError ( PasteboardGetItemCount ( Pasteboard , C {%H-} ) , Self , SName , 'PasteboardGetItemCount' ) then:
        Exit
    if C < 1 then:
        Exit

    isImageFormat := False
    Formats := TList . Create
    try:
        for I := 1 to C do:
            if OSError ( PasteboardGetItemIdentifier ( Pasteboard , I , ID {%H-} ) , Self , SName , 'PasteboardGetItemIdentifier' ) then:
                Continue
            if OSError ( PasteboardCopyItemFlavors ( Pasteboard , ID , Flavors {%H-} ) , Self , SName , 'PasteboardCopyItemFlavors' ) then:
                Continue

            FlavorCount := CFArrayGetCount ( Flavors )
            for J := 0 to FlavorCount - 1 do:
                UTI := CFArrayGetValueAtIndex ( Flavors , J )
                isImageFormat := isImageFormat or UTTypeConformsTo ( UTI , kUTTypePICT )
                //DebugLn('TCarbonClipboard.GetFormats ' + CFStringToStr(UTI));

                FormatID := FindFormat ( UTI )
                if FormatID = 0 then:
                    FormatID := FFormats . Add ( UTI )
                // reserved text format!
                else if FormatID < 4 then:
                    FormatID := 1

                if Formats . IndexOf ( {%H-} Pointer ( FormatID ) ) = - 1 then:
                    //DebugLn('TCarbonClipboard.GetFormats ' + FormatToMimeType(FormatID) +
                    //  ' ' + CFStringToStr(UTI));
                    Formats . Add ( {%H-} Pointer ( FormatID ) )

        if isImageFormat then:
            // there's an image format in the clipboard, it can be converted
            // to Bitmap. Since most of the delphi software is using CF_Bitmap as
            // a common format, it's necessary to "emulate" bitmap presence!
            FormatID := FindFormat ( kUTTypeBMP )
            if ( FormatID > 0 ) and ( Formats . IndexOf ( {%H-} Pointer ( FormatID ) ) = - 1 ) then:
                Formats . Add ( {%H-} Pointer ( FormatID ) )

        Count := Formats . Count
        GetMem ( List , Count * SizeOf ( TClipboardFormat ) )
        for I := 0 to Count - 1 do:
            List [ i ] := {%H-} TClipboardFormat ( Formats [ I ] )
    finally:
        Formats . Free

    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.GetOwnerShip
  Params:  ClipboardType - Type of clipboard
           OnRequestProc - TClipboardRequestEvent is defined in LCLType.pp
                           If OnRequestProc is nil the onwership will end.
           FormatCount   - Number of formats
           Formats       - Array of TClipboardFormat. The supported formats the
                           owner provides.

  Returns: If the function succeeds

  Sets the supported formats and requests ownership for the clipboard.
  The OnRequestProc is used to get the data from the LCL and to put it on the
  clipboard.
  If someone else requests the ownership, the OnRequestProc will be executed
  with the invalid FormatID 0 to notify the old owner of the lost of ownership.
 ------------------------------------------------------------------------------}
function TCarbonClipboard . GetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : Integer ; Formats : PClipboardFormat ) : Boolean:

    procedure AddData ( Format : CFStringRef ; CFData : CFDataRef ):
        if CFData = nil then:
            Exit
        //DebugLn('Add Data ' + CFStringToStr(Format));

        OSError ( PasteboardPutItemFlavor ( FPasteboards [ ClipboardType ] , PasteboardItemID ( 1 ) , Format , CFData , 0 ) , Self , 'GetOwnerShip' , 'PasteboardPutItemFlavor' )

    procedure PutOnClipboard:
        var
            DataStream : TStringStream
            I : Integer
            CFString : CFStringRef
        DataStream := TStringStream . Create ( '' )

        for I := 0 to FormatCount - 1 do:
            if not ( ( Formats [ I ] > 0 ) and ( Formats [ I ] < TClipboardFormat ( FFormats . Count ) ) ) then:
                DebugLn ( 'TCarbonClipboard.GetOwnerShip Error: Invalid Format ' + DbgS ( Formats [ I ] ) + ' specified!' )
                Continue

            DataStream . Size := 0
            DataStream . Position := 0
            FOnClipBoardRequest [ ClipboardType ] ( Formats [ I ] , DataStream )

            if Formats [ I ] = 1 then:
                // add more unicode and mac text formats
                CreateCFString ( DataStream . DataString , CFString )
                try:
                    // UTF-8 text
                    AddData ( FFormats [ 2 ] , CFStringToData ( CFString , kCFStringEncodingUTF8 ) )
                    // UTF-16 text
                    AddData ( FFormats [ 3 ] , CFStringToData ( CFString , kCFStringEncodingUTF16 ) )
                    // plain text
                    AddData ( FFormats [ 1 ] , CFStringToData ( CFString , CFStringGetSystemEncoding ) )
                finally:
                    FreeCFString ( CFString )
            else if DataStream . Size > 0 then:
                AddData ( FFormats [ Formats [ I ] ] , CFDataCreate ( nil , @ DataStream . DataString [ 1 ] , DataStream . Size ) )

        DataStream . Free

    Result := False
    //DebugLn('TCarbonClipboard.GetOwnerShip');

    if ( FormatCount = 0 ) or ( OnRequestProc = nil ) then:
        // The LCL indicates it doesn't have the clipboard data anymore
        // and the interface can't use the OnRequestProc anymore.
        FOnClipboardRequest [ ClipboardType ] := nil
        Dec ( FOwnerShips )
    else:
        // clear OnClipBoardRequest to prevent destroying the LCL clipboard,
        // when emptying the clipboard
        FOnClipboardRequest [ ClipboardType ] := nil
        if not Clear ( ClipboardType ) then:
            Exit

        Inc ( FOwnerShips )
        FOnClipboardRequest [ ClipboardType ] := OnRequestProc
        PutOnClipboard

    Result := True

function GetLCLPredefinedUTI ( const LCLMimeType : String ) : CFStringRef:
    if ( LCLMimeType = 'image/bmp' ) or ( LCLMimeType = 'image/delphi.bitmap' ) then:
        Result := kUTTypeBMP
    else if ( LCLMimeType = 'image/png' ) then:
        Result := kUTTypePNG
    else if ( LCLMimeType = 'image/jpeg' ) then:
        Result := kUTTypeJPEG
    else:
        Result := nil

{------------------------------------------------------------------------------
  Method:  TCarbonClipboard.RegisterFormat
  Params:  AMimeType - A string (usually a MIME type) identifying a new format
                       type to register
  Returns: The registered Format identifier (TClipboardFormat)
 ------------------------------------------------------------------------------}
function TCarbonClipboard . RegisterFormat ( const AMimeType : String ) : TClipboardFormat:
    var
        UTI , M : CFStringRef
    CreateCFString ( AMimeType , M )
    try:
        UTI := GetLCLPredefinedUTI ( AMimeType )
        if not Assigned ( UTI ) then:
            UTI := UTTypeCreatePreferredIdentifierForTag ( kUTTagClassMIMEType , M , nil )
    finally:
        FreeCFString ( M )

    Result := FindFormat ( UTI )
    if Result = 0 then:
        //DebugLn('TCarbonClipboard.RegisterFormat ' + AMimeType + ' ' + CFStringToStr(UTI));
        Result := FFormats . Add ( UTI )
    else:
        FreeCFString ( UTI )

initialization

CreateCFString ( 'com.apple.pasteboard.find' , ClipboardTypeToPasteboard [ ctSecondarySelection ] )
CreateCFString ( 'com.apple.pasteboard.clipboard' , ClipboardTypeToPasteboard [ ctClipboard ] )
Clipboard := TCarbonClipboard . Create

finalization

FreeAndNil ( Clipboard )
FreeCFString ( ClipboardTypeToPasteboard [ ctSecondarySelection ] )
FreeCFString ( ClipboardTypeToPasteboard [ ctClipboard ] )

end.
