{%mainunit appkit.pas}
(*
        NSMenuItem.h
        Application Kit
        Copyright (c) 1996-2005, Apple Computer, Inc.
        All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSMENUITEM_PAS_H}
{$define NSMENUITEM_PAS_H}

{$include AppKitDefines.inc}
{$include NSUserInterfaceValidation.inc}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}

//@protocol NSMenuItem <NSObject, NSCopying, NSCoding, NSValidatedUserInterfaceItem>
//+ (void)setUsesUserKeyEquivalents:(BOOL)flag;
//+ (BOOL)usesUserKeyEquivalents;
//+ (id <NSMenuItem>)separatorItem;
//- (id)initWithTitle:(NSString *)aString action:(SEL)aSelector keyEquivalent:(NSString *)charCode;
//- (void)setMenu:(NSMenu *)menu;
//- (NSMenu *)menu;
//- (BOOL)hasSubmenu;
//- (void)setSubmenu:(NSMenu *)submenu;
//- (NSMenu *)submenu;
//- (void)setTitle:(NSString *)aString;
//- (NSString *)title;
//- (void)setAttributedTitle:(NSAttributedString*)string;
//- (NSAttributedString*)attributedTitle;
//- (BOOL)isSeparatorItem;
//- (void)setKeyEquivalent:(NSString *)aKeyEquivalent;
//- (NSString *)keyEquivalent;
//- (void)setKeyEquivalentModifierMask:(unsigned int)mask;
//- (unsigned int)keyEquivalentModifierMask;
//- (NSString *)userKeyEquivalent;
//- (unsigned int)userKeyEquivalentModifierMask;
//- (void)setMnemonicLocation:(unsigned)location;
//- (unsigned)mnemonicLocation;
//- (NSString *)mnemonic;
//- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand;
//- (void)setImage:(NSImage *)menuImage;
//- (NSImage *)image;
//- (void)setState:(int)state;
//- (int)state;
//- (void)setOnStateImage:(NSImage *)image;  // checkmark by default
//- (NSImage *)onStateImage;
//- (void)setOffStateImage:(NSImage *)image;  // none by default
//- (NSImage *)offStateImage;
//- (void)setMixedStateImage:(NSImage *)image;  // horizontal line by default?
//- (NSImage *)mixedStateImage;
//- (void)setEnabled:(BOOL)flag;
//- (BOOL)isEnabled;
//- (void) setAlternate:(BOOL)isAlternate;
//- (BOOL) isAlternate;
//- (void) setIndentationLevel:(int)indentationLevel;
//- (int) indentationLevel;
//- (void)setTarget:(id)anObject;
//- (id)target;
//- (void)setAction:(SEL)aSelector;
//- (SEL)action;
//- (void)setTag:(int)anInt;
//- (int)tag;
//- (void)setRepresentedObject:(id)anObject;
//- (id)representedObject;
//- (void) setToolTip:(NSString*)toolTip;
//- (NSString*) toolTip;
//@end
{$endif}
{$endif}

{$ifdef FORWARD}
NSMenuItem = class

{$endif}

{$ifdef CLASSES}
{$ifndef NSMENUITEM_PAS_C}
{$define NSMENUITEM_PAS_C}

{$include AppKitDefines.inc}
{$include NSUserInterfaceValidation.inc}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}
{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{.$endif}

{ NSMenuItem }

NSMenuItem = class ( NSObject ):
    public
    // All instance variables are private
    class function getClass : lobjc . id; override;
    class procedure setUsesUserKeyEquivalents ( _flag : LongBool )
    class function usesUserKeyEquivalents : LongBool
    constructor separatorItem
    constructor initWithTitle_action_keyEquivalent ( _aString : CFStringRef ; _aSelector : SEL ; _charCode : CFStringRef )
    {NSMenu}
    procedure setMenu ( _menu : lobjc . id )
    function menu : lobjc . id
    {NSMenu}
    //  Never call the set method directly it is there only for subclassers.
    function hasSubmenu : LongBool
    {NSMenu}
    procedure setSubmenu ( _submenu : lobjc . id )
    function submenu : lobjc . id
    {NSMenu}
    procedure setTitle ( _aString : CFStringRef )
    function title : CFStringRef
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
    {NSAttributedString}
    procedure setAttributedTitle ( __string : lobjc . id )
    function attributedTitle : lobjc . id
    {NSAttributedString}
    {.$endif}
    function isSeparatorItem : LongBool
    procedure setKeyEquivalent ( _aKeyEquivalent : CFStringRef )
    function keyEquivalent : CFStringRef
    procedure setKeyEquivalentModifierMask ( _mask : LongWord )
    function keyEquivalentModifierMask : LongWord
    function userKeyEquivalent : CFStringRef
    procedure setMnemonicLocation ( _location : LongWord )
    function mnemonicLocation : LongWord
    function mnemonic : CFStringRef
    procedure setTitleWithMnemonic ( _stringWithAmpersand : CFStringRef )
    {NSImage}
    procedure setImage ( _menuImage : lobjc . id )
    function image : lobjc . id
    {NSImage}
    procedure setState ( _state : NSCellStateValue )
    function state : NSCellStateValue
    {NSImage}
    procedure setOnStateImage ( _image : lobjc . id )
    //  checkmark by default
    function onStateImage : lobjc . id
    {NSImage}
    {NSImage}
    procedure setOffStateImage ( _image : lobjc . id )
    //  none by default
    function offStateImage : lobjc . id
    {NSImage}
    {NSImage}
    procedure setMixedStateImage ( _image : lobjc . id )
    //  horizontal line by default?
    function mixedStateImage : lobjc . id
    {NSImage}
    procedure setEnabled ( _flag : LongBool )
    function isEnabled : LongBool
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
    procedure setAlternate ( _isAlternate : LongBool )
    function isAlternate : LongBool
    procedure setIndentationLevel ( _indentationLevel : Integer )
    function indentationLevel : Integer
    {.$endif}
    procedure setTarget ( _anObject : lobjc . id )
    function target : lobjc . id
    procedure setAction ( _aSelector : SEL )
    function action : SEL
    procedure setTag ( _anInt : PtrInt )
    function tag : PtrInt
    procedure setRepresentedObject ( _anObject : lobjc . id )
    function representedObject : lobjc . id
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
    procedure setToolTip ( _toolTip : CFStringRef )
    function toolTip : CFStringRef
    {.$endif}

{$endif}
{$endif}

{$ifdef IMPLEMENTATION}
const
    StrNSMenuItem_NSMenuItem = 'NSMenuItem'
    StrNSMenuItem_setUsesUserKeyEquivalents = 'setUsesUserKeyEquivalents:'
    StrNSMenuItem_usesUserKeyEquivalents = 'usesUserKeyEquivalents'
    StrNSMenuItem_separatorItem = 'separatorItem'
    StrNSMenuItem_initWithTitle_action_keyEquivalent = 'initWithTitle:action:keyEquivalent:'
    StrNSMenuItem_setMenu = 'setMenu:'
    StrNSMenuItem_menu = 'menu'
    StrNSMenuItem_hasSubmenu = 'hasSubmenu'
    StrNSMenuItem_setSubmenu = 'setSubmenu:'
    StrNSMenuItem_submenu = 'submenu'
    StrNSMenuItem_setTitle = 'setTitle:'
    StrNSMenuItem_title = 'title'
    StrNSMenuItem_setAttributedTitle = 'setAttributedTitle:'
    StrNSMenuItem_attributedTitle = 'attributedTitle'
    StrNSMenuItem_isSeparatorItem = 'isSeparatorItem'
    StrNSMenuItem_setKeyEquivalent = 'setKeyEquivalent:'
    StrNSMenuItem_keyEquivalent = 'keyEquivalent'
    StrNSMenuItem_setKeyEquivalentModifierMask = 'setKeyEquivalentModifierMask:'
    StrNSMenuItem_keyEquivalentModifierMask = 'keyEquivalentModifierMask'
    StrNSMenuItem_userKeyEquivalent = 'userKeyEquivalent'
    StrNSMenuItem_setMnemonicLocation = 'setMnemonicLocation:'
    StrNSMenuItem_mnemonicLocation = 'mnemonicLocation'
    StrNSMenuItem_mnemonic = 'mnemonic'
    StrNSMenuItem_setTitleWithMnemonic = 'setTitleWithMnemonic:'
    StrNSMenuItem_setImage = 'setImage:'
    StrNSMenuItem_image = 'image'
    StrNSMenuItem_setState = 'setState:'
    StrNSMenuItem_state = 'state'
    StrNSMenuItem_setOnStateImage = 'setOnStateImage:'
    StrNSMenuItem_onStateImage = 'onStateImage'
    StrNSMenuItem_setOffStateImage = 'setOffStateImage:'
    StrNSMenuItem_offStateImage = 'offStateImage'
    StrNSMenuItem_setMixedStateImage = 'setMixedStateImage:'
    StrNSMenuItem_mixedStateImage = 'mixedStateImage'
    StrNSMenuItem_setEnabled = 'setEnabled:'
    StrNSMenuItem_isEnabled = 'isEnabled'
    StrNSMenuItem_setAlternate = 'setAlternate:'
    StrNSMenuItem_isAlternate = 'isAlternate'
    StrNSMenuItem_setIndentationLevel = 'setIndentationLevel:'
    StrNSMenuItem_indentationLevel = 'indentationLevel'
    StrNSMenuItem_setTarget = 'setTarget:'
    StrNSMenuItem_target = 'target'
    StrNSMenuItem_setAction = 'setAction:'
    StrNSMenuItem_action = 'action'
    StrNSMenuItem_setTag = 'setTag:'
    StrNSMenuItem_tag = 'tag'
    StrNSMenuItem_setRepresentedObject = 'setRepresentedObject:'
    StrNSMenuItem_representedObject = 'representedObject'
    StrNSMenuItem_setToolTip = 'setToolTip:'
    StrNSMenuItem_toolTip = 'toolTip'

    { NSMenuItem }

class function NSMenuItem . getClass : lobjc . id:
    Result := objc_getClass ( StrNSMenuItem_NSMenuItem )

class procedure NSMenuItem . setUsesUserKeyEquivalents ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( getClass , sel_registerName ( PChar ( StrNSMenuItem_setUsesUserKeyEquivalents ) ) , _flag )

class function NSMenuItem . usesUserKeyEquivalents : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSMenuItem_usesUserKeyEquivalents ) ) , [ ] ) )

constructor NSMenuItem . separatorItem:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSMenuItem_separatorItem ) ) )

constructor NSMenuItem . initWithTitle_action_keyEquivalent ( _aString : CFStringRef ; _aSelector : SEL ; _charCode : CFStringRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aString : CFStringRef ; _aSelector : SEL ; _charCode : CFStringRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSMenuItem_initWithTitle_action_keyEquivalent ) ) , _aString , _aSelector , _charCode )

{NSMenu}
procedure NSMenuItem . setMenu ( _menu : lobjc . id ):
    type
        {NSMenu}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _menu : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setMenu ) ) , _menu )

function NSMenuItem . menu : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_menu ) ) , [ ] ) )

function NSMenuItem . hasSubmenu : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_hasSubmenu ) ) , [ ] ) )

{NSMenu}
procedure NSMenuItem . setSubmenu ( _submenu : lobjc . id ):
    type
        {NSMenu}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _submenu : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setSubmenu ) ) , _submenu )

function NSMenuItem . submenu : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_submenu ) ) , [ ] ) )

procedure NSMenuItem . setTitle ( _aString : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aString : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setTitle ) ) , _aString )

function NSMenuItem . title : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_title ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
{NSAttributedString}
procedure NSMenuItem . setAttributedTitle ( __string : lobjc . id ):
    type
        {NSAttributedString}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; __string : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setAttributedTitle ) ) , __string )

function NSMenuItem . attributedTitle : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_attributedTitle ) ) , [ ] ) )

{.$endif}
function NSMenuItem . isSeparatorItem : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_isSeparatorItem ) ) , [ ] ) )

procedure NSMenuItem . setKeyEquivalent ( _aKeyEquivalent : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aKeyEquivalent : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setKeyEquivalent ) ) , _aKeyEquivalent )

function NSMenuItem . keyEquivalent : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_keyEquivalent ) ) , [ ] ) )

procedure NSMenuItem . setKeyEquivalentModifierMask ( _mask : LongWord ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _mask : LongWord )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setKeyEquivalentModifierMask ) ) , _mask )

function NSMenuItem . keyEquivalentModifierMask : LongWord:
    Result := {%H-} LongWord ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_keyEquivalentModifierMask ) ) , [ ] ) )

function NSMenuItem . userKeyEquivalent : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_userKeyEquivalent ) ) , [ ] ) )

procedure NSMenuItem . setMnemonicLocation ( _location : LongWord ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _location : LongWord )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setMnemonicLocation ) ) , _location )

function NSMenuItem . mnemonicLocation : LongWord:
    Result := {%H-} LongWord ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_mnemonicLocation ) ) , [ ] ) )

function NSMenuItem . mnemonic : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_mnemonic ) ) , [ ] ) )

procedure NSMenuItem . setTitleWithMnemonic ( _stringWithAmpersand : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _stringWithAmpersand : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setTitleWithMnemonic ) ) , _stringWithAmpersand )

{NSImage}
procedure NSMenuItem . setImage ( _menuImage : lobjc . id ):
    type
        {NSImage}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _menuImage : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setImage ) ) , _menuImage )

function NSMenuItem . image : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_image ) ) , [ ] ) )

procedure NSMenuItem . setState ( _state : NSCellStateValue ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _state : Integer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setState ) ) , Integer ( _state ) )

function NSMenuItem . state : NSCellStateValue:
    Result := NSCellStateValue ( {%H-} {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_state ) ) , [ ] ) ) )

{NSImage}
procedure NSMenuItem . setOnStateImage ( _image : lobjc . id ):
    type
        {NSImage}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _image : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setOnStateImage ) ) , _image )

function NSMenuItem . onStateImage : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_onStateImage ) ) , [ ] ) )

{NSImage}
procedure NSMenuItem . setOffStateImage ( _image : lobjc . id ):
    type
        {NSImage}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _image : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setOffStateImage ) ) , _image )

function NSMenuItem . offStateImage : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_offStateImage ) ) , [ ] ) )

{NSImage}
procedure NSMenuItem . setMixedStateImage ( _image : lobjc . id ):
    type
        {NSImage}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _image : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setMixedStateImage ) ) , _image )

function NSMenuItem . mixedStateImage : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_mixedStateImage ) ) , [ ] ) )

procedure NSMenuItem . setEnabled ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setEnabled ) ) , _flag )

function NSMenuItem . isEnabled : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_isEnabled ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
procedure NSMenuItem . setAlternate ( _isAlternate : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _isAlternate : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setAlternate ) ) , _isAlternate )

function NSMenuItem . isAlternate : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_isAlternate ) ) , [ ] ) )

procedure NSMenuItem . setIndentationLevel ( _indentationLevel : Integer ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _indentationLevel : Integer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setIndentationLevel ) ) , _indentationLevel )

function NSMenuItem . indentationLevel : Integer:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_indentationLevel ) ) , [ ] ) )

{.$endif}
procedure NSMenuItem . setTarget ( _anObject : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anObject : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setTarget ) ) , _anObject )

function NSMenuItem . target : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_target ) ) , [ ] ) )

procedure NSMenuItem . setAction ( _aSelector : SEL ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aSelector : SEL )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setAction ) ) , _aSelector )

function NSMenuItem . action : SEL:
    Result := SEL ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_action ) ) , [ ] ) )

procedure NSMenuItem . setTag ( _anInt : PtrInt ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anInt : PtrInt )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setTag ) ) , _anInt )

function NSMenuItem . tag : PtrInt:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_tag ) ) , [ ] ) )

procedure NSMenuItem . setRepresentedObject ( _anObject : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anObject : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setRepresentedObject ) ) , _anObject )

function NSMenuItem . representedObject : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_representedObject ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
procedure NSMenuItem . setToolTip ( _toolTip : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _toolTip : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSMenuItem_setToolTip ) ) , _toolTip )

function NSMenuItem . toolTip : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSMenuItem_toolTip ) ) , [ ] ) )

{.$endif}
{$endif}
