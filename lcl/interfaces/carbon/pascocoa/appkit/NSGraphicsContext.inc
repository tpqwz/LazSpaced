{%mainunit appkit.pas}
(*
        NSGraphicsContext.h
        Application Kit
        Copyright (c) 1997-2004, Apple Computer, Inc.
        All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSGRAPHICSCONTEXT_PAS_H}
{$define NSGRAPHICSCONTEXT_PAS_H}

{$include AppKitDefines.inc}
{$include NSGraphics.inc}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
{.$endif}

//APPKIT_EXTERN NSString *NSGraphicsContextDestinationAttributeName; // Can be an instance of NSWindow, NSMutableData, NSBitmapImageRep, or NSURL.
//APPKIT_EXTERN NSString *NSGraphicsContextRepresentationFormatAttributeName; // Specifies destination file format
//APPKIT_EXTERN NSString *NSGraphicsContextPSFormat;
//APPKIT_EXTERN NSString *NSGraphicsContextPDFFormat;
type
    NSImageInterpolation = ( NSImageInterpolationDefault , NSImageInterpolationNone , NSImageInterpolationLow , NSImageInterpolationHigh )

    {$endif}
    {$endif}

    {$ifdef FORWARD}
    NSGraphicsContext = class

    {$endif}

    {$ifdef CLASSES}
    {$ifndef NSGRAPHICSCONTEXT_PAS_C}
    {$define NSGRAPHICSCONTEXT_PAS_C}

    {$include AppKitDefines.inc}
    {$include NSGraphics.inc}

    { NSGraphicsContext }

    NSGraphicsContext = class ( NSObject ):
        public
        //  Instantiates from an appropriate concrete subclass depending on NSGraphicsContextDestinationAttributeName
        // attribute
        class function getClass : lobjc . id; override;
        constructor graphicsContextWithAttributes ( _attributes : CFDictionaryRef )
        //  Convenience cover method for [NSGraphicsContext graphicsContextWithAttributes:[NSDictionary
        // dictionaryWithObject:<NSWindow instance> forKey:NSGraphicsContextDestinationAttributeName]]
        {NSWindow}
        constructor graphicsContextWithWindow ( _window : lobjc . id )
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        //  Convenience cover method for [NSGraphicsContext graphicsContextWithAttributes:[NSDictionary
        // dictionaryWithObject:<NSBitmapImageRep instance> forKey:NSGraphicsContextDestinationAttributeName]].
        // Only NSBitmapImageRep instances with isPlanar == NO are supported.
        {NSBitmapImageRep}
        constructor graphicsContextWithBitmapImageRep ( _bitmapRep : lobjc . id )
        //  Instantiates from an arbitrary graphicsPort (usually CGContextRef).  initialFlippedState
        // is used to determine the return value from -isFlipped when no view is focused in
        // the context.
        constructor graphicsContextWithGraphicsPort_flipped ( _graphicsPort : Pointer ; _initialFlippedState : LongBool )
        {.$endif}
        //  Setting and identifying the current context in the thread
        constructor currentContext
        {NSGraphicsContext}
        class procedure setCurrentContext ( _context : lobjc . id )
        //  Convenience cover method for [[NSGraphicsContext currentContext] isDrawingToScreen]
        class function currentContextDrawingToScreen : LongBool
        //  Graphics state controls
        //  Calls -saveGraphicsContext, and pushes the current context on per-thread stack.
        // It's functional equivalent of PSgsave
        class procedure saveGraphicsState_
        //  Pops a context from per-thread stack, makes it current, and calls -resotreGraphicsContext.
        // It's functional equivalent of PSgrestore
        class procedure restoreGraphicsState_
        //  Makes gState's context current, and resets graphics state. The gState must be created
        // in the calling thread
        class procedure setGraphicsState ( _gState : Integer )
        //  Returns attributes used to create this instance
        function attributes : CFDictionaryRef
        //  Testing the drawing destination
        function isDrawingToScreen : LongBool
        //  Controlling the context
        procedure saveGraphicsState
        procedure restoreGraphicsState
        procedure flushGraphics
        //  Focus Stack support (abstract)
        function focusStack : Pointer
        procedure setFocusStack ( _stack : Pointer )
        //  Platform specific drawing context (usually CGContextRef)
        function graphicsPort : Pointer
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        //  Returns the flip state of the receiver.  The state is determined by messaging -isFlipped
        // to the focus view in the context.  If no view has focus, returns NO unless the receiver
        // is instantiated via graphicsContextWithGraphicsPort:drawingToScreen:flipped: with
        // initialFlippedState == YES.
        function isFlipped : LongBool
        {.$endif}
        procedure setShouldAntialias ( _antialias : LongBool )
        function shouldAntialias : LongBool
        procedure setImageInterpolation ( _interpolation : NSImageInterpolation )
        function imageInterpolation : NSImageInterpolation
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
        procedure setPatternPhase ( _phase : NSPoint )
        function patternPhase : NSPoint
        {.$endif}
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        procedure setCompositingOperation ( _operation : NSCompositingOperation )
        function compositingOperation : NSCompositingOperation
        {.$endif}
        function CIContext : lobjc . id
        {CIContext}

    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
    {.$endif}
    {$endif}
    {$endif}

    {$ifdef IMPLEMENTATION}
const
    StrNSGraphicsContext_NSGraphicsContext = 'NSGraphicsContext'
    StrNSGraphicsContext_graphicsContextWithAttributes = 'graphicsContextWithAttributes:'
    StrNSGraphicsContext_graphicsContextWithWindow = 'graphicsContextWithWindow:'
    StrNSGraphicsContext_graphicsContextWithBitmapImageRep = 'graphicsContextWithBitmapImageRep:'
    StrNSGraphicsContext_graphicsContextWithGraphicsPort_flipped = 'graphicsContextWithGraphicsPort:flipped:'
    StrNSGraphicsContext_currentContext = 'currentContext'
    StrNSGraphicsContext_setCurrentContext = 'setCurrentContext:'
    StrNSGraphicsContext_currentContextDrawingToScreen = 'currentContextDrawingToScreen'
    StrNSGraphicsContext_saveGraphicsState = 'saveGraphicsState'
    StrNSGraphicsContext_restoreGraphicsState = 'restoreGraphicsState'
    StrNSGraphicsContext_setGraphicsState = 'setGraphicsState:'
    StrNSGraphicsContext_attributes = 'attributes'
    StrNSGraphicsContext_isDrawingToScreen = 'isDrawingToScreen'
    StrNSGraphicsContext_flushGraphics = 'flushGraphics'
    StrNSGraphicsContext_focusStack = 'focusStack'
    StrNSGraphicsContext_setFocusStack = 'setFocusStack:'
    StrNSGraphicsContext_graphicsPort = 'graphicsPort'
    StrNSGraphicsContext_isFlipped = 'isFlipped'

    StrNSGraphicsContext_setShouldAntialias = 'setShouldAntialias:'
    StrNSGraphicsContext_shouldAntialias = 'shouldAntialias'
    StrNSGraphicsContext_setImageInterpolation = 'setImageInterpolation:'
    StrNSGraphicsContext_imageInterpolation = 'imageInterpolation'
    StrNSGraphicsContext_setPatternPhase = 'setPatternPhase:'
    StrNSGraphicsContext_patternPhase = 'patternPhase'
    StrNSGraphicsContext_setCompositingOperation = 'setCompositingOperation:'
    StrNSGraphicsContext_compositingOperation = 'compositingOperation'

    StrNSGraphicsContext_CIContext = 'CIContext'

    { NSGraphicsContext }

class function NSGraphicsContext . getClass : lobjc . id:
    Result := objc_getClass ( StrNSGraphicsContext_NSGraphicsContext )

constructor NSGraphicsContext . graphicsContextWithAttributes ( _attributes : CFDictionaryRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _attributes : CFDictionaryRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSGraphicsContext_graphicsContextWithAttributes ) ) , _attributes )

{NSWindow}
constructor NSGraphicsContext . graphicsContextWithWindow ( _window : lobjc . id ):
    type
        {NSWindow}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _window : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSGraphicsContext_graphicsContextWithWindow ) ) , _window )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
{NSBitmapImageRep}
constructor NSGraphicsContext . graphicsContextWithBitmapImageRep ( _bitmapRep : lobjc . id ):
    type
        {NSBitmapImageRep}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _bitmapRep : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSGraphicsContext_graphicsContextWithBitmapImageRep ) ) , _bitmapRep )

constructor NSGraphicsContext . graphicsContextWithGraphicsPort_flipped ( _graphicsPort : Pointer ; _initialFlippedState : LongBool ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _graphicsPort : Pointer ; _initialFlippedState : LongBool ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSGraphicsContext_graphicsContextWithGraphicsPort_flipped ) ) , _graphicsPort , _initialFlippedState )

{.$endif}
constructor NSGraphicsContext . currentContext:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSGraphicsContext_currentContext ) ) )

{NSGraphicsContext}
class procedure NSGraphicsContext . setCurrentContext ( _context : lobjc . id ):
    type
        {NSGraphicsContext}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _context : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( getClass , sel_registerName ( PChar ( StrNSGraphicsContext_setCurrentContext ) ) , _context )

class function NSGraphicsContext . currentContextDrawingToScreen : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSGraphicsContext_currentContextDrawingToScreen ) ) , [ ] ) )

class procedure NSGraphicsContext . saveGraphicsState_:
    objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSGraphicsContext_saveGraphicsState ) ) , [ ] )

class procedure NSGraphicsContext . restoreGraphicsState_:
    objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSGraphicsContext_restoreGraphicsState ) ) , [ ] )

class procedure NSGraphicsContext . setGraphicsState ( _gState : Integer ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _gState : Integer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( getClass , sel_registerName ( PChar ( StrNSGraphicsContext_setGraphicsState ) ) , _gState )

function NSGraphicsContext . attributes : CFDictionaryRef:
    Result := CFDictionaryRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_attributes ) ) , [ ] ) )

function NSGraphicsContext . isDrawingToScreen : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_isDrawingToScreen ) ) , [ ] ) )

procedure NSGraphicsContext . saveGraphicsState:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_saveGraphicsState ) ) , [ ] )

procedure NSGraphicsContext . restoreGraphicsState:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_restoreGraphicsState ) ) , [ ] )

procedure NSGraphicsContext . flushGraphics:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_flushGraphics ) ) , [ ] )

function NSGraphicsContext . focusStack : Pointer:
    Result := Pointer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_focusStack ) ) , [ ] ) )

procedure NSGraphicsContext . setFocusStack ( _stack : Pointer ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _stack : Pointer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_setFocusStack ) ) , _stack )

function NSGraphicsContext . graphicsPort : Pointer:
    Result := Pointer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_graphicsPort ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
function NSGraphicsContext . isFlipped : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_isFlipped ) ) , [ ] ) )

{.$endif}
procedure NSGraphicsContext . setShouldAntialias ( _antialias : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _antialias : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_setShouldAntialias ) ) , _antialias )

function NSGraphicsContext . shouldAntialias : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_shouldAntialias ) ) , [ ] ) )

procedure NSGraphicsContext . setImageInterpolation ( _interpolation : NSImageInterpolation ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _interpolation : NSImageInterpolation )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_setImageInterpolation ) ) , _interpolation )

function NSGraphicsContext . imageInterpolation : NSImageInterpolation:
    Result := NSImageInterpolation ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_imageInterpolation ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
procedure NSGraphicsContext . setPatternPhase ( _phase : NSPoint ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _phase : NSPoint )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_setPatternPhase ) ) , _phase )

function NSGraphicsContext . patternPhase : NSPoint:
    objc_msgSend_stret ( @ Result , Handle , sel_registerName ( PChar ( StrNSGraphicsContext_patternPhase ) ) , [ ] )

{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
procedure NSGraphicsContext . setCompositingOperation ( _operation : NSCompositingOperation ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _operation : NSCompositingOperation )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_setCompositingOperation ) ) , _operation )

function NSGraphicsContext . compositingOperation : NSCompositingOperation:
    Result := NSCompositingOperation ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_compositingOperation ) ) , [ ] ) )

{.$endif}
function NSGraphicsContext . CIContext : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSGraphicsContext_CIContext ) ) , [ ] ) )

{$endif}
