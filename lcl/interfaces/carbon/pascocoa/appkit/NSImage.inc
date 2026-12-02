{%mainunit appkit.pas}
(*
	NSImage.h
	Application Kit
	Copyright (c) 1994-2005, Apple Computer, Inc.
	All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSIMAGE_PAS_H}
{$define NSIMAGE_PAS_H}

{$include NSGraphics.inc}
{$include NSBitmapImageRep.inc}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
{.$endif}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
{.$endif}
{.$endif}

type
    NSImageLoadStatus = ( NSImageLoadStatusCompleted , NSImageLoadStatusCancelled , NSImageLoadStatusInvalidData , NSImageLoadStatusUnexpectedEOF , NSImageLoadStatusReadError )

type
    NSImageCacheMode = ( NSImageCacheDefault , NSImageCacheAlways , NSImageCacheBySize , NSImageCacheNever )

    {$endif}
    {$endif}

    {$ifdef FORWARD}
    NSImage = class

    {$endif}

    {$ifdef CLASSES}
    {$ifndef NSIMAGE_PAS_C}
    {$define NSIMAGE_PAS_C}

    {$include NSGraphics.inc}
    {$include NSBitmapImageRep.inc}
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
    {.$endif}

    { NSImage }

    NSImage = class ( NSObject ):
        public
        // All instance variables are private
        class function getClass : lobjc . id; override;
        constructor imageNamed ( _name : CFStringRef )
        //  If this finds & creates the image, only name is saved when archived
        constructor initWithSize ( _aSize : NSSize )
        constructor initWithData ( _data : CFDataRef )
        //  When archived, saves contents
        constructor initWithContentsOfFile ( _fileName : CFStringRef )
        //  When archived, saves contents
        constructor initWithContentsOfURL ( _url : CFURLRef )
        //  When archived, saves contents
        constructor initByReferencingFile ( _fileName : CFStringRef )
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
        constructor initByReferencingURL ( _url : CFURLRef )
        {.$endif}
        {NSPasteboard}
        constructor initWithPasteboard ( _pasteboard : lobjc . id )
        procedure setSize ( _aSize : NSSize )
        function size : NSSize
        function setName ( __string : CFStringRef ) : LongBool
        function name : CFStringRef
        procedure setScalesWhenResized ( _flag : LongBool )
        function scalesWhenResized : LongBool
        procedure setDataRetained ( _flag : LongBool )
        function isDataRetained : LongBool
        procedure setCachedSeparately ( _flag : LongBool )
        function isCachedSeparately : LongBool
        procedure setCacheDepthMatchesImageDepth ( _flag : LongBool )
        function cacheDepthMatchesImageDepth : LongBool
        {NSColor}
        procedure setBackgroundColor ( _aColor : lobjc . id )
        function backgroundColor : lobjc . id
        {NSColor}
        procedure setUsesEPSOnResolutionMismatch ( _flag : LongBool )
        function usesEPSOnResolutionMismatch : LongBool
        procedure setPrefersColorMatch ( _flag : LongBool )
        function prefersColorMatch : LongBool
        procedure setMatchesOnMultipleResolution ( _flag : LongBool )
        function matchesOnMultipleResolution : LongBool
        procedure dissolveToPoint_fraction ( _point : NSPoint ; _aFloat : Single )
        procedure dissolveToPoint_fromRect_fraction ( _point : NSPoint ; _rect : NSRect ; _aFloat : Single )
        procedure compositeToPoint_operation ( _point : NSPoint ; _op : NSCompositingOperation )
        procedure compositeToPoint_fromRect_operation ( _point : NSPoint ; _rect : NSRect ; _op : NSCompositingOperation )
        procedure compositeToPoint_operation_fraction ( _point : NSPoint ; _op : NSCompositingOperation ; _delta : Single )
        procedure compositeToPoint_fromRect_operation_fraction ( _point : NSPoint ; _rect : NSRect ; _op : NSCompositingOperation ; _delta : Single )
        procedure drawAtPoint_fromRect_operation_fraction ( _point : NSPoint ; _fromRect : NSRect ; _op : NSCompositingOperation ; _delta : Single )
        procedure drawInRect_fromRect_operation_fraction ( _rect : NSRect ; _fromRect : NSRect ; _op : NSCompositingOperation ; _delta : Single )
        {NSImageRep}
        function drawRepresentation_inRect ( _imageRep : lobjc . id ; _rect : NSRect ) : LongBool
        procedure recache
        function TIFFRepresentation : CFDataRef
        function TIFFRepresentationUsingCompression_factor ( _comp : NSTIFFCompression ; _aFloat : Single ) : CFDataRef
        function representations : CFArrayRef
        procedure addRepresentations ( _imageReps : CFArrayRef )
        {NSImageRep}
        procedure addRepresentation ( _imageRep : lobjc . id )
        {NSImageRep}
        procedure removeRepresentation ( _imageRep : lobjc . id )
        function isValid : LongBool
        procedure lockFocus
        {NSImageRep}
        procedure lockFocusOnRepresentation ( _imageRepresentation : lobjc . id )
        procedure unlockFocus
        function bestRepresentationForDevice ( _deviceDescription : CFDictionaryRef ) : lobjc . id
        {NSImageRep}
        procedure setDelegate ( _anObject : lobjc . id )
        function delegate : lobjc . id
        //  These return union of all the types registered with NSImageRep.
        class function imageUnfilteredFileTypes : CFArrayRef
        class function imageUnfilteredPasteboardTypes : CFArrayRef
        class function imageFileTypes : CFArrayRef
        class function imagePasteboardTypes : CFArrayRef
        {NSPasteboard}
        class function canInitWithPasteboard ( _pasteboard : lobjc . id ) : LongBool
        procedure setFlipped ( _flag : LongBool )
        function isFlipped : LongBool
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
        procedure cancelIncrementalLoad
        procedure setCacheMode ( _mode : NSImageCacheMode )
        function cacheMode : NSImageCacheMode
        {.$endif}
        constructor initWithIconHandle ( _icon : Pointer )
        constructor initWithBitmapHandle ( _bitmap : Pointer )

    {.$endif}
    {$endif}
    {$endif}

    {$ifdef IMPLEMENTATION}
const
    StrNSImage_NSImage = 'NSImage'
    StrNSImage_imageNamed = 'imageNamed:'
    StrNSImage_initWithSize = 'initWithSize:'
    StrNSImage_initWithData = 'initWithData:'
    StrNSImage_initWithContentsOfFile = 'initWithContentsOfFile:'
    StrNSImage_initWithContentsOfURL = 'initWithContentsOfURL:'
    StrNSImage_initByReferencingFile = 'initByReferencingFile:'
    StrNSImage_initByReferencingURL = 'initByReferencingURL:'
    StrNSImage_initWithPasteboard = 'initWithPasteboard:'
    StrNSImage_setSize = 'setSize:'
    StrNSImage_size = 'size'
    StrNSImage_setName = 'setName:'
    StrNSImage_name = 'name'
    StrNSImage_setScalesWhenResized = 'setScalesWhenResized:'
    StrNSImage_scalesWhenResized = 'scalesWhenResized'
    StrNSImage_setDataRetained = 'setDataRetained:'
    StrNSImage_isDataRetained = 'isDataRetained'
    StrNSImage_setCachedSeparately = 'setCachedSeparately:'
    StrNSImage_isCachedSeparately = 'isCachedSeparately'
    StrNSImage_setCacheDepthMatchesImageDepth = 'setCacheDepthMatchesImageDepth:'
    StrNSImage_cacheDepthMatchesImageDepth = 'cacheDepthMatchesImageDepth'
    StrNSImage_setBackgroundColor = 'setBackgroundColor:'
    StrNSImage_backgroundColor = 'backgroundColor'
    StrNSImage_setUsesEPSOnResolutionMismatch = 'setUsesEPSOnResolutionMismatch:'
    StrNSImage_usesEPSOnResolutionMismatch = 'usesEPSOnResolutionMismatch'
    StrNSImage_setPrefersColorMatch = 'setPrefersColorMatch:'
    StrNSImage_prefersColorMatch = 'prefersColorMatch'
    StrNSImage_setMatchesOnMultipleResolution = 'setMatchesOnMultipleResolution:'
    StrNSImage_matchesOnMultipleResolution = 'matchesOnMultipleResolution'
    StrNSImage_dissolveToPoint_fraction = 'dissolveToPoint:fraction:'
    StrNSImage_dissolveToPoint_fromRect_fraction = 'dissolveToPoint:fromRect:fraction:'
    StrNSImage_compositeToPoint_operation = 'compositeToPoint:operation:'
    StrNSImage_compositeToPoint_fromRect_operation = 'compositeToPoint:fromRect:operation:'
    StrNSImage_compositeToPoint_operation_fraction = 'compositeToPoint:operation:fraction:'
    StrNSImage_compositeToPoint_fromRect_operation_fraction = 'compositeToPoint:fromRect:operation:fraction:'
    StrNSImage_drawAtPoint_fromRect_operation_fraction = 'drawAtPoint:fromRect:operation:fraction:'
    StrNSImage_drawInRect_fromRect_operation_fraction = 'drawInRect:fromRect:operation:fraction:'
    StrNSImage_drawRepresentation_inRect = 'drawRepresentation:inRect:'
    StrNSImage_recache = 'recache'
    StrNSImage_TIFFRepresentation = 'TIFFRepresentation'
    StrNSImage_TIFFRepresentationUsingCompression_factor = 'TIFFRepresentationUsingCompression:factor:'
    StrNSImage_representations = 'representations'
    StrNSImage_addRepresentations = 'addRepresentations:'
    StrNSImage_addRepresentation = 'addRepresentation:'
    StrNSImage_removeRepresentation = 'removeRepresentation:'
    StrNSImage_isValid = 'isValid'
    StrNSImage_lockFocus = 'lockFocus'
    StrNSImage_lockFocusOnRepresentation = 'lockFocusOnRepresentation:'
    StrNSImage_unlockFocus = 'unlockFocus'
    StrNSImage_bestRepresentationForDevice = 'bestRepresentationForDevice:'
    StrNSImage_setDelegate = 'setDelegate:'
    StrNSImage_delegate = 'delegate'
    StrNSImage_imageUnfilteredFileTypes = 'imageUnfilteredFileTypes'
    StrNSImage_imageUnfilteredPasteboardTypes = 'imageUnfilteredPasteboardTypes'
    StrNSImage_imageFileTypes = 'imageFileTypes'
    StrNSImage_imagePasteboardTypes = 'imagePasteboardTypes'
    StrNSImage_canInitWithPasteboard = 'canInitWithPasteboard:'
    StrNSImage_setFlipped = 'setFlipped:'
    StrNSImage_isFlipped = 'isFlipped'
    StrNSImage_cancelIncrementalLoad = 'cancelIncrementalLoad'
    StrNSImage_setCacheMode = 'setCacheMode:'
    StrNSImage_cacheMode = 'cacheMode'

    StrNSImage_initWithIconHandle = 'initWithIconHandle:'
    StrNSImage_initWithBitmapHandle = 'initWithBitmapHandle:'

    { NSImage }

class function NSImage . getClass : lobjc . id:
    Result := objc_getClass ( StrNSImage_NSImage )

constructor NSImage . imageNamed ( _name : CFStringRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _name : CFStringRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSImage_imageNamed ) ) , _name )

constructor NSImage . initWithSize ( _aSize : NSSize ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aSize : NSSize ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initWithSize ) ) , _aSize )

constructor NSImage . initWithData ( _data : CFDataRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _data : CFDataRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initWithData ) ) , _data )

constructor NSImage . initWithContentsOfFile ( _fileName : CFStringRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _fileName : CFStringRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initWithContentsOfFile ) ) , _fileName )

constructor NSImage . initWithContentsOfURL ( _url : CFURLRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _url : CFURLRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initWithContentsOfURL ) ) , _url )

constructor NSImage . initByReferencingFile ( _fileName : CFStringRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _fileName : CFStringRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initByReferencingFile ) ) , _fileName )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
constructor NSImage . initByReferencingURL ( _url : CFURLRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _url : CFURLRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initByReferencingURL ) ) , _url )

{.$endif}
{NSPasteboard}
constructor NSImage . initWithPasteboard ( _pasteboard : lobjc . id ):
    type
        {NSPasteboard}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _pasteboard : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initWithPasteboard ) ) , _pasteboard )

procedure NSImage . setSize ( _aSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setSize ) ) , _aSize )

function NSImage . size : NSSize:
    objc_msgSend_stret ( @ Result , Handle , sel_registerName ( PChar ( StrNSImage_size ) ) , [ ] )

function NSImage . setName ( __string : CFStringRef ) : LongBool:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; __string : CFStringRef ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setName ) ) , __string ) )

function NSImage . name : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_name ) ) , [ ] ) )

procedure NSImage . setScalesWhenResized ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setScalesWhenResized ) ) , _flag )

function NSImage . scalesWhenResized : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_scalesWhenResized ) ) , [ ] ) )

procedure NSImage . setDataRetained ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setDataRetained ) ) , _flag )

function NSImage . isDataRetained : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_isDataRetained ) ) , [ ] ) )

procedure NSImage . setCachedSeparately ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setCachedSeparately ) ) , _flag )

function NSImage . isCachedSeparately : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_isCachedSeparately ) ) , [ ] ) )

procedure NSImage . setCacheDepthMatchesImageDepth ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setCacheDepthMatchesImageDepth ) ) , _flag )

function NSImage . cacheDepthMatchesImageDepth : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_cacheDepthMatchesImageDepth ) ) , [ ] ) )

{NSColor}
procedure NSImage . setBackgroundColor ( _aColor : lobjc . id ):
    type
        {NSColor}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aColor : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setBackgroundColor ) ) , _aColor )

function NSImage . backgroundColor : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_backgroundColor ) ) , [ ] ) )

procedure NSImage . setUsesEPSOnResolutionMismatch ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setUsesEPSOnResolutionMismatch ) ) , _flag )

function NSImage . usesEPSOnResolutionMismatch : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_usesEPSOnResolutionMismatch ) ) , [ ] ) )

procedure NSImage . setPrefersColorMatch ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setPrefersColorMatch ) ) , _flag )

function NSImage . prefersColorMatch : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_prefersColorMatch ) ) , [ ] ) )

procedure NSImage . setMatchesOnMultipleResolution ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setMatchesOnMultipleResolution ) ) , _flag )

function NSImage . matchesOnMultipleResolution : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_matchesOnMultipleResolution ) ) , [ ] ) )

procedure NSImage . dissolveToPoint_fraction ( _point : NSPoint ; _aFloat : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _point : NSPoint ; _aFloat : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_dissolveToPoint_fraction ) ) , _point , _aFloat )

procedure NSImage . dissolveToPoint_fromRect_fraction ( _point : NSPoint ; _rect : NSRect ; _aFloat : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _point : NSPoint ; _rect : NSRect ; _aFloat : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_dissolveToPoint_fromRect_fraction ) ) , _point , _rect , _aFloat )

procedure NSImage . compositeToPoint_operation ( _point : NSPoint ; _op : NSCompositingOperation ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _point : NSPoint ; _op : NSCompositingOperation )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_compositeToPoint_operation ) ) , _point , _op )

procedure NSImage . compositeToPoint_fromRect_operation ( _point : NSPoint ; _rect : NSRect ; _op : NSCompositingOperation ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _point : NSPoint ; _rect : NSRect ; _op : NSCompositingOperation )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_compositeToPoint_fromRect_operation ) ) , _point , _rect , _op )

procedure NSImage . compositeToPoint_operation_fraction ( _point : NSPoint ; _op : NSCompositingOperation ; _delta : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _point : NSPoint ; _op : NSCompositingOperation ; _delta : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_compositeToPoint_operation_fraction ) ) , _point , _op , _delta )

procedure NSImage . compositeToPoint_fromRect_operation_fraction ( _point : NSPoint ; _rect : NSRect ; _op : NSCompositingOperation ; _delta : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _point : NSPoint ; _rect : NSRect ; _op : NSCompositingOperation ; _delta : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_compositeToPoint_fromRect_operation_fraction ) ) , _point , _rect , _op , _delta )

procedure NSImage . drawAtPoint_fromRect_operation_fraction ( _point : NSPoint ; _fromRect : NSRect ; _op : NSCompositingOperation ; _delta : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _point : NSPoint ; _fromRect : NSRect ; _op : NSCompositingOperation ; _delta : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_drawAtPoint_fromRect_operation_fraction ) ) , _point , _fromRect , _op , _delta )

procedure NSImage . drawInRect_fromRect_operation_fraction ( _rect : NSRect ; _fromRect : NSRect ; _op : NSCompositingOperation ; _delta : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect ; _fromRect : NSRect ; _op : NSCompositingOperation ; _delta : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_drawInRect_fromRect_operation_fraction ) ) , _rect , _fromRect , _op , _delta )

{NSImageRep}
function NSImage . drawRepresentation_inRect ( _imageRep : lobjc . id ; _rect : NSRect ) : LongBool:
    type
        {NSImageRep}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _imageRep : lobjc . id ; _rect : NSRect ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_drawRepresentation_inRect ) ) , _imageRep , _rect ) )

procedure NSImage . recache:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_recache ) ) , [ ] )

function NSImage . TIFFRepresentation : CFDataRef:
    Result := CFDataRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_TIFFRepresentation ) ) , [ ] ) )

function NSImage . TIFFRepresentationUsingCompression_factor ( _comp : NSTIFFCompression ; _aFloat : Single ) : CFDataRef:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _comp : NSTIFFCompression ; _aFloat : Single ) : CFDataRef
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := CFDataRef ( vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_TIFFRepresentationUsingCompression_factor ) ) , _comp , _aFloat ) )

function NSImage . representations : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_representations ) ) , [ ] ) )

procedure NSImage . addRepresentations ( _imageReps : CFArrayRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _imageReps : CFArrayRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_addRepresentations ) ) , _imageReps )

{NSImageRep}
procedure NSImage . addRepresentation ( _imageRep : lobjc . id ):
    type
        {NSImageRep}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _imageRep : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_addRepresentation ) ) , _imageRep )

{NSImageRep}
procedure NSImage . removeRepresentation ( _imageRep : lobjc . id ):
    type
        {NSImageRep}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _imageRep : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_removeRepresentation ) ) , _imageRep )

function NSImage . isValid : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_isValid ) ) , [ ] ) )

procedure NSImage . lockFocus:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_lockFocus ) ) , [ ] )

{NSImageRep}
procedure NSImage . lockFocusOnRepresentation ( _imageRepresentation : lobjc . id ):
    type
        {NSImageRep}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _imageRepresentation : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_lockFocusOnRepresentation ) ) , _imageRepresentation )

procedure NSImage . unlockFocus:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_unlockFocus ) ) , [ ] )

function NSImage . bestRepresentationForDevice ( _deviceDescription : CFDictionaryRef ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _deviceDescription : CFDictionaryRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_bestRepresentationForDevice ) ) , _deviceDescription ) )

procedure NSImage . setDelegate ( _anObject : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anObject : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setDelegate ) ) , _anObject )

function NSImage . delegate : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_delegate ) ) , [ ] ) )

class function NSImage . imageUnfilteredFileTypes : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSImage_imageUnfilteredFileTypes ) ) , [ ] ) )

class function NSImage . imageUnfilteredPasteboardTypes : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSImage_imageUnfilteredPasteboardTypes ) ) , [ ] ) )

class function NSImage . imageFileTypes : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSImage_imageFileTypes ) ) , [ ] ) )

class function NSImage . imagePasteboardTypes : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSImage_imagePasteboardTypes ) ) , [ ] ) )

{NSPasteboard}
class function NSImage . canInitWithPasteboard ( _pasteboard : lobjc . id ) : LongBool:
    type
        {NSPasteboard}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _pasteboard : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( getClass , sel_registerName ( PChar ( StrNSImage_canInitWithPasteboard ) ) , _pasteboard ) )

procedure NSImage . setFlipped ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setFlipped ) ) , _flag )

function NSImage . isFlipped : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_isFlipped ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
procedure NSImage . cancelIncrementalLoad:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_cancelIncrementalLoad ) ) , [ ] )

procedure NSImage . setCacheMode ( _mode : NSImageCacheMode ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _mode : NSImageCacheMode )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSImage_setCacheMode ) ) , _mode )

function NSImage . cacheMode : NSImageCacheMode:
    Result := NSImageCacheMode ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSImage_cacheMode ) ) , [ ] ) )

{.$endif}
constructor NSImage . initWithIconHandle ( _icon : Pointer ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _icon : Pointer ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initWithIconHandle ) ) , _icon )

constructor NSImage . initWithBitmapHandle ( _bitmap : Pointer ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _bitmap : Pointer ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSImage_initWithBitmapHandle ) ) , _bitmap )

{$endif}
