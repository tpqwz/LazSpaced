{%mainunit appkit.pas}
(*
	NSTextFieldCell.h
	Application Kit
	Copyright (c) 1994-2005, Apple Computer, Inc.
	All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSTEXTFIELDCELL_PAS_H}
{$define NSTEXTFIELDCELL_PAS_H}

{$include NSActionCell.inc}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
{.$endif}

type
    NSTextFieldBezelStyle = ( NSTextFieldSquareBezel = 0 , NSTextFieldRoundedBezel = 1 )

    {$endif}
    {$endif}

    {$ifdef FORWARD}
    NSTextFieldCell = class

    {$endif}

    {$ifdef CLASSES}
    {$ifndef NSTEXTFIELDCELL_PAS_C}
    {$define NSTEXTFIELDCELL_PAS_C}

    {$include NSActionCell.inc}
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
    {.$endif}

    { NSTextFieldCell }

    NSTextFieldCell = class ( NSActionCell ):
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
        {NSText}
        function setUpFieldEditorAttributes ( _textObj : lobjc . id ) : lobjc . id
        {NSText}
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
        procedure setBezelStyle ( _style : NSTextFieldBezelStyle )
        function bezelStyle : NSTextFieldBezelStyle
        {.$endif}
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
        procedure setPlaceholderString ( __string : CFStringRef )
        function placeholderString : CFStringRef
        {NSAttributedString}
        procedure setPlaceholderAttributedString ( __string : lobjc . id )
        function placeholderAttributedString : lobjc . id
        {NSAttributedString}
        {.$endif}

    {$endif}
    {$endif}

    {$ifdef IMPLEMENTATION}
const
    StrNSTextFieldCell_NSTextFieldCell = 'NSTextFieldCell'
    StrNSTextFieldCell_setBackgroundColor = 'setBackgroundColor:'
    StrNSTextFieldCell_backgroundColor = 'backgroundColor'
    StrNSTextFieldCell_setDrawsBackground = 'setDrawsBackground:'
    StrNSTextFieldCell_drawsBackground = 'drawsBackground'
    StrNSTextFieldCell_setTextColor = 'setTextColor:'
    StrNSTextFieldCell_textColor = 'textColor'
    StrNSTextFieldCell_setUpFieldEditorAttributes = 'setUpFieldEditorAttributes:'
    StrNSTextFieldCell_setBezelStyle = 'setBezelStyle:'
    StrNSTextFieldCell_bezelStyle = 'bezelStyle'
    StrNSTextFieldCell_setPlaceholderString = 'setPlaceholderString:'
    StrNSTextFieldCell_placeholderString = 'placeholderString'
    StrNSTextFieldCell_setPlaceholderAttributedString = 'setPlaceholderAttributedString:'
    StrNSTextFieldCell_placeholderAttributedString = 'placeholderAttributedString'

    { NSTextFieldCell }

class function NSTextFieldCell . getClass : lobjc . id:
    Result := objc_getClass ( StrNSTextFieldCell_NSTextFieldCell )

{NSColor}
procedure NSTextFieldCell . setBackgroundColor ( _color : lobjc . id ):
    type
        {NSColor}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _color : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_setBackgroundColor ) ) , _color )

function NSTextFieldCell . backgroundColor : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_backgroundColor ) ) , [ ] ) )

procedure NSTextFieldCell . setDrawsBackground ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_setDrawsBackground ) ) , _flag )

function NSTextFieldCell . drawsBackground : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_drawsBackground ) ) , [ ] ) )

{NSColor}
procedure NSTextFieldCell . setTextColor ( _color : lobjc . id ):
    type
        {NSColor}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _color : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_setTextColor ) ) , _color )

function NSTextFieldCell . textColor : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_textColor ) ) , [ ] ) )

{NSText}
function NSTextFieldCell . setUpFieldEditorAttributes ( _textObj : lobjc . id ) : lobjc . id:
    type
        {NSText}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _textObj : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_setUpFieldEditorAttributes ) ) , _textObj ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
procedure NSTextFieldCell . setBezelStyle ( _style : NSTextFieldBezelStyle ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _style : NSTextFieldBezelStyle )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_setBezelStyle ) ) , _style )

function NSTextFieldCell . bezelStyle : NSTextFieldBezelStyle:
    Result := NSTextFieldBezelStyle ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_bezelStyle ) ) , [ ] ) )

{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
procedure NSTextFieldCell . setPlaceholderString ( __string : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; __string : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_setPlaceholderString ) ) , __string )

function NSTextFieldCell . placeholderString : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_placeholderString ) ) , [ ] ) )

{NSAttributedString}
procedure NSTextFieldCell . setPlaceholderAttributedString ( __string : lobjc . id ):
    type
        {NSAttributedString}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; __string : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_setPlaceholderAttributedString ) ) , __string )

function NSTextFieldCell . placeholderAttributedString : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSTextFieldCell_placeholderAttributedString ) ) , [ ] ) )

{.$endif}
{$endif}
