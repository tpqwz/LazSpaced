{%mainunit appkit.pas}
(*
	NSControl.h
	Application Kit
	Copyright (c) 1994-2005, Apple Computer, Inc.
	All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSCONTROL_PAS_H}
{$define NSCONTROL_PAS_H}

{$include NSView.inc}
{$include NSText.inc}

//APPKIT_EXTERN NSString *NSControlTextDidBeginEditingNotification;	//	@"NSFieldEditor"
//APPKIT_EXTERN NSString *NSControlTextDidEndEditingNotification;	//	@"NSFieldEditor"
//APPKIT_EXTERN NSString *NSControlTextDidChangeNotification;		//	@"NSFieldEditor"
{$endif}
{$endif}

{$ifdef FORWARD}
NSControl = class

{$endif}

{$ifdef CLASSES}
{$ifndef NSCONTROL_PAS_C}
{$define NSCONTROL_PAS_C}

{$include NSView.inc}
{$include NSText.inc}

{ NSControl }

NSControl = class ( NSView ):
    public
    // All instance variables are private
    class function getClass : lobjc . id; override;
    class procedure setCellClass ( _factoryId : _Class )
    class function cellClass : _Class
    constructor initWithFrame ( _frameRect : NSRect )
    procedure sizeToFit
    procedure calcSize
    function cell : lobjc . id
    {NSCell}
    procedure setCell ( _aCell : lobjc . id )
    function selectedCell : lobjc . id
    function target : lobjc . id
    procedure setTarget ( _anObject : lobjc . id )
    function action : SEL
    procedure setAction ( _aSelector : SEL )
    function tag : Integer
    procedure setTag ( _anInt : Integer )
    function selectedTag : Integer
    procedure setIgnoresMultiClick ( _flag : LongBool )
    function ignoresMultiClick : LongBool
    function sendActionOn ( _mask : Integer ) : Integer
    function isContinuous : LongBool
    procedure setContinuous ( _flag : LongBool )
    function isEnabled : LongBool
    procedure setEnabled ( _flag : LongBool )
    procedure setFloatingPointFormat_left_right ( _autoRange : LongBool ; _leftDigits : LongWord ; _rightDigits : LongWord )
    function alignment : NSTextAlignment
    procedure setAlignment ( _mode : NSTextAlignment )
    function font : lobjc . id
    {NSFont}
    {NSFont}
    procedure setFont ( _fontObj : lobjc . id )
    {NSFormatter}
    procedure setFormatter ( _newFormatter : lobjc . id )
    function formatter : lobjc . id
    procedure setObjectValue ( _obj : lobjc . id )
    procedure setStringValue ( _aString : CFStringRef )
    procedure setIntValue ( _anInt : Integer )
    procedure setFloatValue ( _aFloat : Single )
    procedure setDoubleValue ( _aDouble : double )
    function objectValue : lobjc . id
    function stringValue : CFStringRef
    function intValue : Integer
    function floatValue : Single
    function doubleValue : double
    procedure setNeedsDisplay
    {NSCell}
    procedure updateCell ( _aCell : lobjc . id )
    {NSCell}
    procedure updateCellInside ( _aCell : lobjc . id )
    {NSCell}
    procedure drawCellInside ( _aCell : lobjc . id )
    {NSCell}
    procedure drawCell ( _aCell : lobjc . id )
    {NSCell}
    procedure selectCell ( _aCell : lobjc . id )
    function sendAction_to ( _theAction : SEL ; _theTarget : lobjc . id ) : LongBool
    procedure takeIntValueFrom ( _sender : lobjc . id )
    procedure takeFloatValueFrom ( _sender : lobjc . id )
    procedure takeDoubleValueFrom ( _sender : lobjc . id )
    procedure takeStringValueFrom ( _sender : lobjc . id )
    procedure takeObjectValueFrom ( _sender : lobjc . id )
    function currentEditor : lobjc . id
    {NSText}
    function abortEditing : LongBool
    procedure validateEditing
    {NSEvent}
    procedure mouseDown ( _theEvent : lobjc . id )
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
    function baseWritingDirection : NSWritingDirection
    procedure setBaseWritingDirection ( _writingDirection : NSWritingDirection )
    {.$endif}
    procedure performClick
    procedure setRefusesFirstResponder ( _flag : LongBool )
    function refusesFirstResponder : LongBool
    function attributedStringValue : lobjc . id
    {NSAttributedString}
    {NSAttributedString}
    procedure setAttributedStringValue ( _obj : lobjc . id )

{$endif}
{$endif}

{$ifdef IMPLEMENTATION}
const
    StrNSControl_NSControl = 'NSControl'
    StrNSControl_setCellClass = 'setCellClass:'
    StrNSControl_cellClass = 'cellClass'
    StrNSControl_initWithFrame = 'initWithFrame:'
    StrNSControl_sizeToFit = 'sizeToFit'
    StrNSControl_calcSize = 'calcSize'
    StrNSControl_cell = 'cell'
    StrNSControl_setCell = 'setCell:'
    StrNSControl_selectedCell = 'selectedCell'
    StrNSControl_target = 'target'
    StrNSControl_setTarget = 'setTarget:'
    StrNSControl_action = 'action'
    StrNSControl_setAction = 'setAction:'
    StrNSControl_tag = 'tag'
    StrNSControl_setTag = 'setTag:'
    StrNSControl_selectedTag = 'selectedTag'
    StrNSControl_setIgnoresMultiClick = 'setIgnoresMultiClick:'
    StrNSControl_ignoresMultiClick = 'ignoresMultiClick'
    StrNSControl_sendActionOn = 'sendActionOn:'
    StrNSControl_isContinuous = 'isContinuous'
    StrNSControl_setContinuous = 'setContinuous:'
    StrNSControl_isEnabled = 'isEnabled'
    StrNSControl_setEnabled = 'setEnabled:'
    StrNSControl_setFloatingPointFormat_left_right = 'setFloatingPointFormat:left:right:'
    StrNSControl_alignment = 'alignment'
    StrNSControl_setAlignment = 'setAlignment:'
    StrNSControl_font = 'font'
    StrNSControl_setFont = 'setFont:'
    StrNSControl_setFormatter = 'setFormatter:'
    StrNSControl_formatter = 'formatter'
    StrNSControl_setObjectValue = 'setObjectValue:'
    StrNSControl_setStringValue = 'setStringValue:'
    StrNSControl_setIntValue = 'setIntValue:'
    StrNSControl_setFloatValue = 'setFloatValue:'
    StrNSControl_setDoubleValue = 'setDoubleValue:'
    StrNSControl_objectValue = 'objectValue'
    StrNSControl_stringValue = 'stringValue'
    StrNSControl_intValue = 'intValue'
    StrNSControl_floatValue = 'floatValue'
    StrNSControl_doubleValue = 'doubleValue'
    StrNSControl_setNeedsDisplay = 'setNeedsDisplay'
    StrNSControl_updateCell = 'updateCell:'
    StrNSControl_updateCellInside = 'updateCellInside:'
    StrNSControl_drawCellInside = 'drawCellInside:'
    StrNSControl_drawCell = 'drawCell:'
    StrNSControl_selectCell = 'selectCell:'
    StrNSControl_sendAction_to = 'sendAction:to:'
    StrNSControl_takeIntValueFrom = 'takeIntValueFrom:'
    StrNSControl_takeFloatValueFrom = 'takeFloatValueFrom:'
    StrNSControl_takeDoubleValueFrom = 'takeDoubleValueFrom:'
    StrNSControl_takeStringValueFrom = 'takeStringValueFrom:'
    StrNSControl_takeObjectValueFrom = 'takeObjectValueFrom:'
    StrNSControl_currentEditor = 'currentEditor'
    StrNSControl_abortEditing = 'abortEditing'
    StrNSControl_validateEditing = 'validateEditing'
    StrNSControl_mouseDown = 'mouseDown:'
    StrNSControl_baseWritingDirection = 'baseWritingDirection'
    StrNSControl_setBaseWritingDirection = 'setBaseWritingDirection:'

    StrNSControl_performClick = 'performClick'
    StrNSControl_setRefusesFirstResponder = 'setRefusesFirstResponder:'
    StrNSControl_refusesFirstResponder = 'refusesFirstResponder'

    StrNSControl_attributedStringValue = 'attributedStringValue'
    StrNSControl_setAttributedStringValue = 'setAttributedStringValue:'

    { NSControl }

class function NSControl . getClass : lobjc . id:
    Result := objc_getClass ( StrNSControl_NSControl )

class procedure NSControl . setCellClass ( _factoryId : _Class ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _factoryId : _Class )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( getClass , sel_registerName ( PChar ( StrNSControl_setCellClass ) ) , _factoryId )

class function NSControl . cellClass : _Class:
    Result := _Class ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSControl_cellClass ) ) , [ ] ) )

constructor NSControl . initWithFrame ( _frameRect : NSRect ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _frameRect : NSRect ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSControl_initWithFrame ) ) , _frameRect )

procedure NSControl . sizeToFit:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_sizeToFit ) ) , [ ] )

procedure NSControl . calcSize:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_calcSize ) ) , [ ] )

function NSControl . cell : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_cell ) ) , [ ] ) )

{NSCell}
procedure NSControl . setCell ( _aCell : lobjc . id ):
    type
        {NSCell}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aCell : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setCell ) ) , _aCell )

function NSControl . selectedCell : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_selectedCell ) ) , [ ] ) )

function NSControl . target : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_target ) ) , [ ] ) )

procedure NSControl . setTarget ( _anObject : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anObject : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setTarget ) ) , _anObject )

function NSControl . action : SEL:
    Result := SEL ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_action ) ) , [ ] ) )

procedure NSControl . setAction ( _aSelector : SEL ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aSelector : SEL )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setAction ) ) , _aSelector )

function NSControl . tag : Integer:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_tag ) ) , [ ] ) )

procedure NSControl . setTag ( _anInt : Integer ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anInt : Integer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setTag ) ) , _anInt )

function NSControl . selectedTag : Integer:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_selectedTag ) ) , [ ] ) )

procedure NSControl . setIgnoresMultiClick ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setIgnoresMultiClick ) ) , _flag )

function NSControl . ignoresMultiClick : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_ignoresMultiClick ) ) , [ ] ) )

function NSControl . sendActionOn ( _mask : Integer ) : Integer:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _mask : Integer ) : Integer
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := Integer ( vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_sendActionOn ) ) , _mask ) )

function NSControl . isContinuous : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_isContinuous ) ) , [ ] ) )

procedure NSControl . setContinuous ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setContinuous ) ) , _flag )

function NSControl . isEnabled : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_isEnabled ) ) , [ ] ) )

procedure NSControl . setEnabled ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setEnabled ) ) , _flag )

procedure NSControl . setFloatingPointFormat_left_right ( _autoRange : LongBool ; _leftDigits : LongWord ; _rightDigits : LongWord ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _autoRange : LongBool ; _leftDigits : LongWord ; _rightDigits : LongWord )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setFloatingPointFormat_left_right ) ) , _autoRange , _leftDigits , _rightDigits )

function NSControl . alignment : NSTextAlignment:
    Result := NSTextAlignment ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_alignment ) ) , [ ] ) )

procedure NSControl . setAlignment ( _mode : NSTextAlignment ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _mode : NSTextAlignment )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setAlignment ) ) , _mode )

function NSControl . font : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_font ) ) , [ ] ) )

{NSFont}
procedure NSControl . setFont ( _fontObj : lobjc . id ):
    type
        {NSFont}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _fontObj : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setFont ) ) , _fontObj )

{NSFormatter}
procedure NSControl . setFormatter ( _newFormatter : lobjc . id ):
    type
        {NSFormatter}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newFormatter : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setFormatter ) ) , _newFormatter )

function NSControl . formatter : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_formatter ) ) , [ ] ) )

procedure NSControl . setObjectValue ( _obj : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _obj : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setObjectValue ) ) , _obj )

procedure NSControl . setStringValue ( _aString : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aString : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setStringValue ) ) , _aString )

procedure NSControl . setIntValue ( _anInt : Integer ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anInt : Integer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setIntValue ) ) , _anInt )

procedure NSControl . setFloatValue ( _aFloat : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aFloat : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setFloatValue ) ) , _aFloat )

procedure NSControl . setDoubleValue ( _aDouble : double ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aDouble : double )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setDoubleValue ) ) , _aDouble )

function NSControl . objectValue : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_objectValue ) ) , [ ] ) )

function NSControl . stringValue : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_stringValue ) ) , [ ] ) )

function NSControl . intValue : Integer:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_intValue ) ) , [ ] ) )

function NSControl . floatValue : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_floatValue ) ) , [ ] ) )

function NSControl . doubleValue : double:
    Result := objc_msgSend_fpret ( Handle , sel_registerName ( PChar ( StrNSControl_doubleValue ) ) , [ ] )

procedure NSControl . setNeedsDisplay:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_setNeedsDisplay ) ) , [ ] )

{NSCell}
procedure NSControl . updateCell ( _aCell : lobjc . id ):
    type
        {NSCell}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aCell : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_updateCell ) ) , _aCell )

{NSCell}
procedure NSControl . updateCellInside ( _aCell : lobjc . id ):
    type
        {NSCell}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aCell : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_updateCellInside ) ) , _aCell )

{NSCell}
procedure NSControl . drawCellInside ( _aCell : lobjc . id ):
    type
        {NSCell}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aCell : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_drawCellInside ) ) , _aCell )

{NSCell}
procedure NSControl . drawCell ( _aCell : lobjc . id ):
    type
        {NSCell}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aCell : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_drawCell ) ) , _aCell )

{NSCell}
procedure NSControl . selectCell ( _aCell : lobjc . id ):
    type
        {NSCell}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aCell : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_selectCell ) ) , _aCell )

function NSControl . sendAction_to ( _theAction : SEL ; _theTarget : lobjc . id ) : LongBool:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _theAction : SEL ; _theTarget : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_sendAction_to ) ) , _theAction , _theTarget ) )

procedure NSControl . takeIntValueFrom ( _sender : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _sender : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_takeIntValueFrom ) ) , _sender )

procedure NSControl . takeFloatValueFrom ( _sender : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _sender : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_takeFloatValueFrom ) ) , _sender )

procedure NSControl . takeDoubleValueFrom ( _sender : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _sender : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_takeDoubleValueFrom ) ) , _sender )

procedure NSControl . takeStringValueFrom ( _sender : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _sender : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_takeStringValueFrom ) ) , _sender )

procedure NSControl . takeObjectValueFrom ( _sender : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _sender : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_takeObjectValueFrom ) ) , _sender )

function NSControl . currentEditor : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_currentEditor ) ) , [ ] ) )

function NSControl . abortEditing : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_abortEditing ) ) , [ ] ) )

procedure NSControl . validateEditing:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_validateEditing ) ) , [ ] )

{NSEvent}
procedure NSControl . mouseDown ( _theEvent : lobjc . id ):
    type
        {NSEvent}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _theEvent : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_mouseDown ) ) , _theEvent )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
function NSControl . baseWritingDirection : NSWritingDirection:
    Result := NSWritingDirection ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_baseWritingDirection ) ) , [ ] ) )

procedure NSControl . setBaseWritingDirection ( _writingDirection : NSWritingDirection ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _writingDirection : NSWritingDirection )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setBaseWritingDirection ) ) , _writingDirection )

{.$endif}
procedure NSControl . performClick:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_performClick ) ) , [ ] )

procedure NSControl . setRefusesFirstResponder ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setRefusesFirstResponder ) ) , _flag )

function NSControl . refusesFirstResponder : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_refusesFirstResponder ) ) , [ ] ) )

function NSControl . attributedStringValue : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSControl_attributedStringValue ) ) , [ ] ) )

{NSAttributedString}
procedure NSControl . setAttributedStringValue ( _obj : lobjc . id ):
    type
        {NSAttributedString}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _obj : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSControl_setAttributedStringValue ) ) , _obj )

{$endif}
