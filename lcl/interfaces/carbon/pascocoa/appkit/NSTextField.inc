{%mainunit appkit.pas}
(*
	NSTextField.h
	Application Kit
	Copyright (c) 1994-2005, Apple Computer, Inc.
	All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSTEXTFIELD_PAS_H}
{$define NSTEXTFIELD_PAS_H}

{$include NSControl.inc}
{$include NSTextFieldCell.inc}

{$endif}
{$endif}

{$ifdef FORWARD}
NSTextField = class

{$endif}

{$ifdef CLASSES}
{$ifndef NSTEXTFIELD_PAS_C}
{$define NSTEXTFIELD_PAS_C}

{$include NSControl.inc}
{$include NSTextFieldCell.inc}

{ NSTextField }

NSTextField = class ( NSControl ):
    public
    // All instance variables are private
    class function getClass : lobjc . id; override;
    {NSColor}
    procedure setBackgroundColor ( _color : lobjc . id )
    function backgroundColor : lobjc . id
    {NSColor}
    procedure setDrawsBackground ( _flag : LongBool )
    function drawsBackground : LongBool
    {NSColor}
    procedure setTextColor ( _color : lobjc . id )
    function textColor : lobjc . id
    {NSColor}
    function isBordered : LongBool
    procedure setBordered ( _flag : LongBool )
    function isBezeled : LongBool
    procedure setBezeled ( _flag : LongBool )
    function isEditable : LongBool
    procedure setEditable ( _flag : LongBool )
    function isSelectable : LongBool
    procedure setSelectable ( _flag : LongBool )
    procedure selectText ( _sender : lobjc . id )
    function delegate : lobjc . id
    procedure setDelegate ( _anObject : lobjc . id )
    {NSText}
    function textShouldBeginEditing ( _textObject : lobjc . id ) : LongBool
    {NSText}
    function textShouldEndEditing ( _textObject : lobjc . id ) : LongBool
    {NSNotification}
    procedure textDidBeginEditing ( _notification : lobjc . id )
    {NSNotification}
    procedure textDidEndEditing ( _notification : lobjc . id )
    {NSNotification}
    procedure textDidChange ( _notification : lobjc . id )
    function acceptsFirstResponder : LongBool
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
    procedure setBezelStyle ( _style : NSTextFieldBezelStyle )
    function bezelStyle : NSTextFieldBezelStyle
    {.$endif}
    procedure setTitleWithMnemonic ( _stringWithAmpersand : CFStringRef )
    function allowsEditingTextAttributes : LongBool
    procedure setAllowsEditingTextAttributes ( _flag : LongBool )
    function importsGraphics : LongBool
    procedure setImportsGraphics ( _flag : LongBool )

{$endif}
{$endif}

{$ifdef IMPLEMENTATION}
const
    StrNSTextField_NSTextField = 'NSTextField'
    StrNSTextField_setBackgroundColor = 'setBackgroundColor:'
    StrNSTextField_backgroundColor = 'backgroundColor'
    StrNSTextField_setDrawsBackground = 'setDrawsBackground:'
    StrNSTextField_drawsBackground = 'drawsBackground'
    StrNSTextField_setTextColor = 'setTextColor:'
    StrNSTextField_textColor = 'textColor'
    StrNSTextField_isBordered = 'isBordered'
    StrNSTextField_setBordered = 'setBordered:'
    StrNSTextField_isBezeled = 'isBezeled'
    StrNSTextField_setBezeled = 'setBezeled:'
    StrNSTextField_isEditable = 'isEditable'
    StrNSTextField_setEditable = 'setEditable:'
    StrNSTextField_isSelectable = 'isSelectable'
    StrNSTextField_setSelectable = 'setSelectable:'
    StrNSTextField_selectText = 'selectText:'
    StrNSTextField_delegate = 'delegate'
    StrNSTextField_setDelegate = 'setDelegate:'
    StrNSTextField_textShouldBeginEditing = 'textShouldBeginEditing:'
    StrNSTextField_textShouldEndEditing = 'textShouldEndEditing:'
    StrNSTextField_textDidBeginEditing = 'textDidBeginEditing:'
    StrNSTextField_textDidEndEditing = 'textDidEndEditing:'
    StrNSTextField_textDidChange = 'textDidChange:'
    StrNSTextField_acceptsFirstResponder = 'acceptsFirstResponder'
    StrNSTextField_setBezelStyle = 'setBezelStyle:'
    StrNSTextField_bezelStyle = 'bezelStyle'

    StrNSTextField_setTitleWithMnemonic = 'setTitleWithMnemonic:'

    StrNSTextField_allowsEditingTextAttributes = 'allowsEditingTextAttributes'
    StrNSTextField_setAllowsEditingTextAttributes = 'setAllowsEditingTextAttributes:'
    StrNSTextField_importsGraphics = 'importsGraphics'
    StrNSTextField_setImportsGraphics = 'setImportsGraphics:'

    { NSTextField }

class function NSTextField . getClass : lobjc . id:
    Result := objc_getClass ( StrNSTextField_NSTextField )

{NSColor}
procedure NSTextField . setBackgroundColor ( _color : lobjc . id ):
    type
        {NSColor}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _color : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setBackgroundColor ) ) , _color )

function NSTextField . backgroundColor : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_backgroundColor ) ) , [ ] ) )

procedure NSTextField . setDrawsBackground ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setDrawsBackground ) ) , _flag )

function NSTextField . drawsBackground : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_drawsBackground ) ) , [ ] ) )

{NSColor}
procedure NSTextField . setTextColor ( _color : lobjc . id ):
    type
        {NSColor}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _color : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setTextColor ) ) , _color )

function NSTextField . textColor : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_textColor ) ) , [ ] ) )

function NSTextField . isBordered : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_isBordered ) ) , [ ] ) )

procedure NSTextField . setBordered ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setBordered ) ) , _flag )

function NSTextField . isBezeled : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_isBezeled ) ) , [ ] ) )

procedure NSTextField . setBezeled ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setBezeled ) ) , _flag )

function NSTextField . isEditable : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_isEditable ) ) , [ ] ) )

procedure NSTextField . setEditable ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setEditable ) ) , _flag )

function NSTextField . isSelectable : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_isSelectable ) ) , [ ] ) )

procedure NSTextField . setSelectable ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setSelectable ) ) , _flag )

procedure NSTextField . selectText ( _sender : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _sender : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_selectText ) ) , _sender )

function NSTextField . delegate : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_delegate ) ) , [ ] ) )

procedure NSTextField . setDelegate ( _anObject : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anObject : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setDelegate ) ) , _anObject )

{NSText}
function NSTextField . textShouldBeginEditing ( _textObject : lobjc . id ) : LongBool:
    type
        {NSText}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _textObject : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_textShouldBeginEditing ) ) , _textObject ) )

{NSText}
function NSTextField . textShouldEndEditing ( _textObject : lobjc . id ) : LongBool:
    type
        {NSText}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _textObject : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_textShouldEndEditing ) ) , _textObject ) )

{NSNotification}
procedure NSTextField . textDidBeginEditing ( _notification : lobjc . id ):
    type
        {NSNotification}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _notification : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_textDidBeginEditing ) ) , _notification )

{NSNotification}
procedure NSTextField . textDidEndEditing ( _notification : lobjc . id ):
    type
        {NSNotification}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _notification : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_textDidEndEditing ) ) , _notification )

{NSNotification}
procedure NSTextField . textDidChange ( _notification : lobjc . id ):
    type
        {NSNotification}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _notification : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_textDidChange ) ) , _notification )

function NSTextField . acceptsFirstResponder : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_acceptsFirstResponder ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
procedure NSTextField . setBezelStyle ( _style : NSTextFieldBezelStyle ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _style : NSTextFieldBezelStyle )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setBezelStyle ) ) , _style )

function NSTextField . bezelStyle : NSTextFieldBezelStyle:
    Result := NSTextFieldBezelStyle ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_bezelStyle ) ) , [ ] ) )

{.$endif}
procedure NSTextField . setTitleWithMnemonic ( _stringWithAmpersand : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _stringWithAmpersand : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setTitleWithMnemonic ) ) , _stringWithAmpersand )

function NSTextField . allowsEditingTextAttributes : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_allowsEditingTextAttributes ) ) , [ ] ) )

procedure NSTextField . setAllowsEditingTextAttributes ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setAllowsEditingTextAttributes ) ) , _flag )

function NSTextField . importsGraphics : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextField_importsGraphics ) ) , [ ] ) )

procedure NSTextField . setImportsGraphics ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextField_setImportsGraphics ) ) , _flag )

{$endif}
