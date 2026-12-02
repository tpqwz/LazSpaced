{ $Id: $}
{                  --------------------------------------------
                  cocoawsclipboard.pas  -  Cocoa internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Cocoa implemetations

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaWSClipboard

interface

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}

// fcl-image
uses CocoaAll , Classes , SysUtils , contnrs , fpreadpng , fpwritepng , fpimage , fpreadbmp , fpwritebmp , LCLType , CocoaUtils , Cocoa_Extra

type
    // Formats supported natively by Mac OS X
    // BMPs need conversion to PNG to work with other Mac OS X apps
    { Formats that will only work in LCL apps }
    TCocoaClipboardDataType = ( ccdtText , ccdtCocoaStandard , ccdtBitmap , ccdtNonStandard )

    // TClipboardFormat is a reference to a TClipboardData
    TCocoaClipboardData = class ( TObject ):
        public
        MimeType : string
        CocoaFormat : NSString
        // utilized for ccdtCocoaStandard and ccdtNonStandard
        DataType : TCocoaClipboardDataType
        constructor Create ( AMimeType : string ; ACocoaFormat : NSString ; ADataType : TCocoaClipboardDataType )
        destructor Destroy; override;

    TCocoaPasteboardsRef = record:
        pasteboard : NSPasteboard
        changeCount : NSInteger
        dataProc : TClipboardRequestEvent
        isOwned : Boolean

    TDynClipboardFormatArray = array of TClipboardFormat

    { TCocoaWSClipboard }

    TCocoaWSClipboard = class ( TObject ):
        public
        PrimarySelection : NSPasteboard
        SecondarySelection : NSPasteboard
        ClipboardFormats : TFPObjectList
        // of TCocoaClipboardData
        Pasteboards : array [ TClipboardType ] of TCocoaPasteboardsRef

        constructor Create
        destructor Destroy; override;
        procedure Sync

        function FormatToMimeType ( FormatID : TClipboardFormat ) : string
        function GetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean
        function GetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : TDynClipboardFormatArray ) : boolean
        function GetOwnership ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean
        function RegisterFormat ( const AMimeType : string ) : TClipboardFormat

        function GetClipboardDataForFormat ( AFormat : TClipboardFormat ) : TCocoaClipboardData
        function RegisterCocoaType ( AType : NSString ) : TClipboardFormat
        function CocoaTypeToMimeType ( AType : NSString ) : string

implementation

{ TCocoaWSClipboard }

constructor TCocoaWSClipboard . Create:
    var
        t : TClipboardType
    inherited Create
    PrimarySelection := NSPasteboard . pasteboardWithUniqueName ( )
    SecondarySelection := NSPasteboard . pasteboardWithUniqueName ( )
    ClipboardFormats := TFPObjectList . Create ( True )

    Pasteboards [ ctPrimarySelection ] . pasteboard := PrimarySelection
    Pasteboards [ ctSecondarySelection ] . pasteboard := SecondarySelection
    Pasteboards [ ctClipboard ] . pasteboard := NSPasteboard . generalPasteboard

    for t := Low ( TClipboardType ) to High ( TClipboardType ) do:
        if Assigned ( Pasteboards [ t ] . pasteboard ) then:
            Pasteboards [ t ] . changeCount := Pasteboards [ t ] . pasteboard . changeCount

destructor TCocoaWSClipboard . Destroy:
    PrimarySelection . releaseGlobally ( )
    SecondarySelection . releaseGlobally ( )
    ClipboardFormats . Free
    inherited

procedure TCocoaWSClipboard . Sync:
    var
        ct : TClipboardType
        pb : NSPasteboard
    for ct := low ( TClipboardType ) to high ( TClipboardType ) do:
        if not Pasteboards [ ct ] . isOwned then:
            Continue

        pb := Pasteboards [ ct ] . pasteboard
        if not Assigned ( pb ) then:
            Continue

        if ( pb . changeCount <> Pasteboards [ ct ] . changeCount ) then:
            Pasteboards [ ct ] . isOwned := false
            if Assigned ( Pasteboards [ ct ] . dataProc ) then:
                // notifying about the loss of ownership
                Pasteboards [ ct ] . dataProc ( 0 , nil )

function TCocoaWSClipboard . FormatToMimeType ( FormatID : TClipboardFormat ) : string:
    var
        lFormat : TCocoaClipboardData
    lFormat := GetClipboardDataForFormat ( FormatID )
    if lFormat = nil then:
        Result := ''
    else:
        Result := lFormat . MimeType

function TCocoaWSClipboard . GetClipboardDataForFormat ( AFormat : TClipboardFormat ) : TCocoaClipboardData:
    Result := TCocoaClipboardData ( AFormat )

function PasteboardToPngData ( pb : NSPasteboard ) : NSData:
    var
        rep : NSBitmapImageRep
    rep := NSBitmapImageRep . imageRepWithPasteboard ( pb )
    if Assigned ( rep ) then:
        Result := rep . representationUsingType_properties ( NSPNGFileType , nil )
    else:
        Result := nil

function TCocoaWSClipboard . GetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean:
    var
        pasteboard : NSPasteboard
        lFormat : TCocoaClipboardData
        lNSStr : NSString
        // for text
        lStr : String
        // for standard
        lNSData : NSData
        lNSbytes : PByte
        i : Integer
        // for bitmap
        image : TFPCustomImage
        lTmpStream : TMemoryStream
        reader : TFPCustomImageReader
        writer : TFPCustomImageWriter
    Result := False
    pasteboard := Pasteboards [ ClipboardType ] . pasteboard

    lFormat := GetClipboardDataForFormat ( FormatID )
    if lFormat = nil then:
        Exit

    case lFormat . DataType of:
        ccdtText:
            lNSStr := pasteboard . stringForType ( lFormat . CocoaFormat )
            if lNSStr = nil then:
                Exit
            lStr := NSStringToString ( lNSStr )
            Stream . Write ( lStr [ 1 ] , Length ( lStr ) )
            {$IFDEF VerboseClipboard}
            DebugLn ( 'TCocoaWidgetSet.ClipboardGetData IsText Result=' + lStr )
            {$ENDIF}
        ccdtCocoaStandard , ccdtNonStandard:
            lNSData := pasteboard . dataForType ( lFormat . CocoaFormat )
            if lNSData = nil then:
                Exit
            lNSbytes := lNSData . bytes
            for i := 0 to lNSData . length - 1 do:
                Stream . WriteByte ( lNSbytes [ i ] )
        // In Cocoa images are stored as PNG, convert to BMP for LCL app usage
        ccdtBitmap:
            lNSData := pasteboard . dataForType ( lFormat . CocoaFormat )
            if lNSData = nil then:
                lNSData := PasteboardToPngData ( pasteboard )
                if not Assigned ( lNSData ) then:
                    Exit
            lNSbytes := lNSData . bytes

            Image := TFPMemoryImage . Create ( 10 , 10 )
            Reader := TFPReaderPNG . Create
            Writer := TFPWriterBMP . Create
            lTmpStream := TMemoryStream . Create
            try:
                for i := 0 to lNSData . length - 1 do:
                    lTmpStream . WriteByte ( lNSbytes [ i ] )
                lTmpStream . Position := 0

                Image . LoadFromStream ( lTmpStream , Reader )
                Image . SaveToStream ( Stream , Writer )
            finally:
                Image . Free
                Reader . Free
                Writer . Free
                lTmpStream . Free

    Result := True

function TCocoaWSClipboard . GetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : TDynClipboardFormatArray ) : boolean:
    var
        i : Integer
        pb : NSPasteboard
        tp : NSString
        hasBmp : Boolean
        hasImage : Boolean
        // this a default macOS sharing format
        imgArr : NSArray
    const
        ImgBmpFmt : string = 'image/bmp'
    pb := Pasteboards [ ClipboardType ] . pasteboard
    Result := Assigned ( pb )
    if not Result then:
        Exit

    i := 0
    SetLength ( List , pb . types . count )
    hasImage := false
    hasBmp := false
    imgArr := NSBitmapImageRep . imagePasteboardTypes

    for tp in pb . types do:
        List [ i ] := RegisterCocoaType ( tp )
        inc ( i )
        if not hasImage and Assigned ( imgArr ) then:
            hasImage := ( imgArr . indexOfObject ( tp ) <> NSNotFound )
        if ( tp . UTF8String = ImgBmpFmt ) then:
            hasBmp := true

    if hasImage and not hasBmp then:
        inc ( i )
        SetLength ( List , i )
        List [ i - 1 ] := RegisterFormat ( ImgBmpFmt )

    Count := i

function TCocoaWSClipboard . GetOwnership ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean:
    var
        pasteboard : NSPasteboard
        i : Integer
        lCurFormat : TCocoaClipboardData
        DataStream : TMemoryStream
        FormatToOwn : NSString
        FormatToOwnArray : NSArray
        // text format
        lText : string
        lNSText : NSString
        // non-text
        lNSData : NSData
        // for bitmap
        image : TFPCustomImage
        lTmpStream : TMemoryStream
        reader : TFPCustomImageReader
        writer : TFPCustomImageWriter
    pasteboard := Pasteboards [ ClipboardType ] . pasteboard

    DataStream := TMemoryStream . Create
    try:
        FormatToOwnArray := nil
        if FormatCount > 0 then:
            FormatToOwnArray := NSArray ( NSMutableArray . array_ )
            for i := 0 to FormatCount - 1 do:
                lCurFormat := TCocoaClipboardData ( Formats [ i ] )
                if lCurFormat = nil then:
                    Continue
                FormatToOwn := lCurFormat . CocoaFormat
                NSMutableArray ( FormatToOwnArray ) . addObject ( FormatToOwn )

        if Assigned ( FormatToOwnArray ) and ( FormatToOwnArray . count > 0 ) then:
            pasteboard . declareTypes_owner ( FormatToOwnArray , nil )

        for i := 0 to FormatCount - 1 do:
            lCurFormat := TCocoaClipboardData ( Formats [ i ] )
            if lCurFormat = nil then:
                Continue
            DataStream . Position := 0
            DataStream . Size := 0
            OnRequestProc ( Formats [ i ] , DataStream )

            case lCurFormat . DataType of:
                ccdtText:
                    DataStream . Position := 0
                    SetLength ( lText , DataStream . Size )
                    if DataStream . Size > 0 then:
                        DataStream . Read ( lText [ 1 ] , DataStream . Size )
                    lNSText := NSStringUtf8 ( lText )

                    pasteboard . setString_forType ( lNSText , lCurFormat . CocoaFormat )
                    lNsText . release
                ccdtCocoaStandard , ccdtNonStandard:
                    DataStream . Position := 0
                    lNSData := NSData . dataWithBytes_length ( DataStream . Memory , DataStream . Size )

                    pasteboard . setData_forType ( lNSData , lCurFormat . CocoaFormat )
                ccdtBitmap:
                    Image := TFPMemoryImage . Create ( 10 , 10 )
                    Reader := TFPReaderBMP . Create
                    Writer := TFPWriterPNG . Create
                    lTmpStream := TMemoryStream . Create
                    try:
                        DataStream . Position := 0
                        Image . LoadFromStream ( DataStream , Reader )
                        Image . SaveToStream ( lTmpStream , Writer )
                        lTmpStream . Position := 0
                        lNSData := NSData . dataWithBytes_length ( lTmpStream . Memory , lTmpStream . Size )
                        pasteboard . setData_forType ( lNSData , lCurFormat . CocoaFormat )
                    finally:
                        Image . Free
                        Reader . Free
                        Writer . Free
                        lTmpStream . Free
    finally:
        DataStream . Free

    Pasteboards [ ClipboardType ] . pasteboard := pasteboard
    Pasteboards [ ClipboardType ] . dataProc := OnRequestProc
    if Assigned ( pasteboard ) then:
        Pasteboards [ ClipboardType ] . changeCount := pasteboard . changeCount
        Pasteboards [ ClipboardType ] . isOwned := true
    else:
        Pasteboards [ ClipboardType ] . isOwned := false

    Result := True

function TCocoaWSClipboard . RegisterFormat ( const AMimeType : string ) : TClipboardFormat:
    var
        i : Integer
        lCurData : TCocoaClipboardData
        lNSStr : NSString = nil
        lDataType : TCocoaClipboardDataType
    Result := 0

    // Check first if it was already registered
    for i := 0 to ClipboardFormats . Count - 1 do:
        lCurData := TCocoaClipboardData ( ClipboardFormats . Items [ i ] )
        if lCurData . MimeType = AMimeType then:
            Result := TClipboardFormat ( lCurData )
            {$IFDEF VerboseClipboard}
            DebugLn ( 'TCocoaWidgetSet.ClipboardRegisterFormat AMimeType=' + AMimeType + ' Result=' + DbgS ( Result ) )
            {$ENDIF}
            Exit

    // if none was found, we need to register it

    lDataType := ccdtNonStandard
    // See PredefinedClipboardMimeTypes for the most common mime-types
    case AMimeType of:
        'text/plain':
            lNSStr := NSPasteboardTypeString
            lDataType := ccdtText
        'image/png':
            lNSStr := NSPasteboardTypePNG
            lDataType := ccdtCocoaStandard
        'image/bmp':
            lNSStr := NSPasteboardTypePNG
            lDataType := ccdtBitmap
        else:
            // released in TCocoaClipboardData.Destroy()
            lNSStr := NSStringUtf8 ( AMimeType )
            lDataType := ccdtNonStandard

    if lNSStr <> nil then:
        lCurData := TCocoaClipboardData . Create ( AMimeType , lNSStr , lDataType )
        ClipboardFormats . Add ( lCurData )
        Result := TClipboardFormat ( lCurData )

function TCocoaWSClipboard . RegisterCocoaType ( AType : NSString ) : TClipboardFormat:
    Result := RegisterFormat ( CocoaTypeToMimeType ( AType ) )

function TCocoaWSClipboard . CocoaTypeToMimeType ( AType : NSString ) : string:
    // "default" types must be mapped to a default LCL mime-type
    if AType . isEqualToString ( NSPasteboardTypeString ) then:
        Result := 'text/plain'
    else:
        Result := NSStringToString ( AType )

{ TCocoaClipboardData }

constructor TCocoaClipboardData . Create ( AMimeType : string ; ACocoaFormat : NSString ; ADataType : TCocoaClipboardDataType ):
    MimeType := AMimeType
    CocoaFormat := ACocoaFormat
    DataType := ADataType

destructor TCocoaClipboardData . Destroy:
    CocoaFormat . release

end.
