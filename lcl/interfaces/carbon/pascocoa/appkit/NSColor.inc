{%mainunit appkit.pas}
(*
	NSColor.h
	Application Kit
	Copyright (c) 1994-2005, Apple Computer, Inc.
	All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSCOLOR_PAS_H}
{$define NSCOLOR_PAS_H}

//#import <Foundation/NSObject.h>
//#import <Foundation/NSGeometry.h>
//#import <AppKit/AppKitDefines.h>
//#import <AppKit/NSCell.h>
//APPKIT_EXTERN NSString *NSSystemColorsDidChangeNotification;
{$endif}
{$endif}

{$ifdef FORWARD}
NSColor = class

{$endif}

{$ifdef CLASSES}
{$ifndef NSCOLOR_PAS_C}
{$define NSCOLOR_PAS_C}

{ NSColor }

NSColor = class ( NSObject ):
    public
    //  Create NSCalibratedWhiteColorSpace colors.
    class function getClass : lobjc . id; override;
    constructor colorWithCalibratedWhite_alpha ( _white : Single ; _alpha : Single )
    //  Create NSCalibratedRGBColorSpace colors.
    constructor colorWithCalibratedHue_saturation_brightness_alpha ( _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single )
    constructor colorWithCalibratedRed_green_blue_alpha ( _red : Single ; _green : Single ; _blue : Single ; _alpha : Single )
    //  Create colors in various device color spaces. In PostScript these colorspaces correspond
    // directly to the device-dependent operators setgray, sethsbcolor, setrgbcolor, and
    // setcmykcolor.
    constructor colorWithDeviceWhite_alpha ( _white : Single ; _alpha : Single )
    constructor colorWithDeviceHue_saturation_brightness_alpha ( _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single )
    constructor colorWithDeviceRed_green_blue_alpha ( _red : Single ; _green : Single ; _blue : Single ; _alpha : Single )
    constructor colorWithDeviceCyan_magenta_yellow_black_alpha ( _cyan : Single ; _magenta : Single ; _yellow : Single ; _black : Single ; _alpha : Single )
    //  Create named colors from standard color catalogs (such as Pantone).
    constructor colorWithCatalogName_colorName ( _listName : CFStringRef ; _colorName : CFStringRef )
    {NSColorSpace}
    constructor colorWithColorSpace_components_count ( _space : lobjc . id ; _components : Single ; _numberOfComponents : Integer )
    constructor blackColor
    //  0.0 white
    constructor darkGrayColor
    //  0.333 white
    constructor lightGrayColor
    //  0.667 white
    constructor whiteColor
    //  1.0 white
    constructor grayColor
    //  0.5 white
    constructor redColor
    //  1.0, 0.0, 0.0 RGB
    constructor greenColor
    //  0.0, 1.0, 0.0 RGB
    constructor blueColor
    //  0.0, 0.0, 1.0 RGB
    constructor cyanColor
    //  0.0, 1.0, 1.0 RGB
    constructor yellowColor
    //  1.0, 1.0, 0.0 RGB
    constructor magentaColor
    //  1.0, 0.0, 1.0 RGB
    constructor orangeColor
    //  1.0, 0.5, 0.0 RGB
    constructor purpleColor
    //  0.5, 0.0, 0.5 RGB
    constructor brownColor
    //  0.6, 0.4, 0.2 RGB
    constructor clearColor
    //  0.0 white, 0.0 alpha
    constructor controlShadowColor
    //  Dark border for controls
    constructor controlDarkShadowColor
    //  Darker border for controls
    constructor controlColor
    //  Control face and old window background color
    constructor controlHighlightColor
    //  Light border for controls
    constructor controlLightHighlightColor
    //  Lighter border for controls
    constructor controlTextColor
    //  Text on controls
    constructor controlBackgroundColor
    //  Background of large controls (browser, tableview, clipview, ...)
    constructor selectedControlColor
    //  Control face for selected controls
    constructor secondarySelectedControlColor
    //  Color for selected controls when control is not active (that is, not focused)
    constructor selectedControlTextColor
    //  Text on selected controls
    constructor disabledControlTextColor
    //  Text on disabled controls
    constructor textColor
    //  Document text
    constructor textBackgroundColor
    //  Document text background
    constructor selectedTextColor
    //  Selected document text
    constructor selectedTextBackgroundColor
    //  Selected document text background
    constructor gridColor
    //  Grids in controls
    constructor keyboardFocusIndicatorColor
    //  Keyboard focus ring around controls
    constructor windowBackgroundColor
    //  Background fill for window contents
    constructor scrollBarColor
    //  Scroll bar slot color
    constructor knobColor
    //  Knob face color for controls
    constructor selectedKnobColor
    //  Knob face color for selected controls
    constructor windowFrameColor
    //  Window frames
    constructor windowFrameTextColor
    //  Text on window frames
    constructor selectedMenuItemColor
    //  Highlight color for menus
    constructor selectedMenuItemTextColor
    //  Highlight color for menu text
    constructor highlightColor
    //  Highlight color for UI elements (this is abstract and defines the color all highlights
    // tend toward)
    constructor shadowColor
    //  Shadow color for UI elements (this is abstract and defines the color all shadows
    // tend toward)
    constructor headerColor
    //  Background color for header cells in Table/OutlineView
    constructor headerTextColor
    constructor alternateSelectedControlColor
    //  Similar to selectedControlColor; for use in lists and tables
    constructor alternateSelectedControlTextColor
    {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
    class function controlAlternatingRowBackgroundColors : CFArrayRef
    function highlightWithLevel ( _val : Single ) : lobjc . id
    {NSColor}
    //  val = 0 => receiver, val = 1 => highlightColor
    function shadowWithLevel ( _val : Single ) : lobjc . id
    {NSColor}
    //  val = 0 => receiver, val = 1 => shadowColor
    constructor colorForControlTint ( _controlTint : NSControlTint )
    class function currentControlTint : NSControlTint
    procedure set_
    procedure setFill
    procedure setStroke
    function colorSpaceName : CFStringRef
    //  Convert the color to another colorspace, using a colorspace name. This may return
    // nil if the specified conversion cannot be done. The abstract implementation of this
    // method returns the receiver if the specified colorspace matches that of the receiver;
    // otherwise it returns nil. Subclassers who can convert themselves to other colorspaces
    // override this method to do something better.
    // The version of this method which takes a device description allows the color to specialize
    // itself for the given device.  Device descriptions can be obtained from windows, screens,
    // and printers with the "deviceDescription" method.
    // If device is nil then the current device (as obtained from the currently lockFocus'ed
    // view's window or, if printing, the current printer) is used. The method without the
    // device: argument passes nil for the device.
    // If colorSpace is nil, then the most appropriate color space is used.
    function colorUsingColorSpaceName ( _colorSpace : CFStringRef ) : lobjc . id
    {NSColor}
    function colorUsingColorSpaceName_device ( _colorSpace : CFStringRef ; _deviceDescription : CFDictionaryRef ) : lobjc . id
    {NSColor}
    {NSColorSpace}
    function colorUsingColorSpace ( _space : lobjc . id ) : lobjc . id
    {NSColor}
    {NSColor}
    function blendedColorWithFraction_ofColor ( _fraction : Single ; _color : lobjc . id ) : lobjc . id
    {NSColor}
    //  Returns a color in the same color space as the receiver with the specified alpha
    // component. The abstract implementation of this method returns the receiver if alpha
    // is 1.0, otherwise it returns nil; subclassers who have explicit opacity components
    // override this method to actually return a color with the specified alpha.
    function colorWithAlphaComponent ( _alpha : Single ) : lobjc . id
    {NSColor}
    // ** Methods to get various components of colors. Not all of the methods apply to all
    // colors; if called, they raise. **
    //  Get the catalog and color name of standard colors from catalogs. These colors are
    // special colors which are usually looked up on each device by their name.
    function catalogNameComponent : CFStringRef
    function colorNameComponent : CFStringRef
    //  Return localized versions of the above.
    function localizedCatalogNameComponent : CFStringRef
    function localizedColorNameComponent : CFStringRef
    //  Get the red, green, or blue components of NSCalibratedRGB or NSDeviceRGB colors.
    function redComponent : Single
    function greenComponent : Single
    function blueComponent : Single
    procedure getRed_green_blue_alpha ( _red : Single ; _green : Single ; _blue : Single ; _alpha : Single )
    //  Get the components of NSCalibratedRGB or NSDeviceRGB colors as hue, saturation,
    // or brightness.
    function hueComponent : Single
    function saturationComponent : Single
    function brightnessComponent : Single
    procedure getHue_saturation_brightness_alpha ( _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single )
    //  Get the white component of NSCalibratedWhite or NSDeviceWhite colors.
    function whiteComponent : Single
    procedure getWhite_alpha ( _white : Single ; _alpha : Single )
    //  Get the CMYK components of NSDeviceCMYK colors.
    function cyanComponent : Single
    function magentaComponent : Single
    function yellowComponent : Single
    function blackComponent : Single
    procedure getCyan_magenta_yellow_black_alpha ( _cyan : Single ; _magenta : Single ; _yellow : Single ; _black : Single ; _alpha : Single )
    function colorSpace : lobjc . id
    {NSColorSpace}
    function numberOfComponents : Integer
    procedure getComponents ( _components : Single )
    function alphaComponent : Single
    //  Pasteboard methods
    {NSPasteboard}
    constructor colorFromPasteboard ( _pasteBoard : lobjc . id )
    {NSPasteboard}
    procedure writeToPasteboard ( _pasteBoard : lobjc . id )
    //  Pattern methods. Note that colorWithPatternImage: mistakenly returns a non-autoreleased
    // color in 10.1.x and earlier. This has been fixed in (NSAppKitVersionNumber >= NSAppKitVersionNumberWithPatternColorLeakFix),
    // for apps linked post-10.1.x.
    {NSImage}
    constructor colorWithPatternImage ( _image : lobjc . id )
    function patternImage : lobjc . id
    {NSImage}
    //  Draws the color and adorns it to indicate the type of color. Used by colorwells,
    // swatches, and other UI objects that need to display colors. Implementation in NSColor
    // simply draws the color (with an indication of transparency if the color isn't fully
    // opaque); subclassers can draw more stuff as they see fit.
    procedure drawSwatchInRect ( _rect : NSRect )
    //  Global flag for determining whether an application supports alpha.  This flag is
    // consulted when an application imports alpha (through color dragging, for instance).
    // The value of this flag also determines whether the color panel has an opacity slider.
    // This value is YES by default, indicating that the opacity components of imported
    // colors will be set to 1.0. If an application wants alpha, it can either set the "NSIgnoreAlpha"
    // default to NO or call the set method below.
    // This method provides a global approach to removing alpha which might not always be
    // appropriate. Applications which need to import alpha sometimes should set this flag
    // to NO and explicitly make colors opaque in cases where it matters to them.
    class procedure setIgnoresAlpha ( _flag : LongBool )
    class function ignoresAlpha : LongBool
    {CIColor}
    constructor colorWithCIColor ( _color : lobjc . id )

{$endif}
{$endif}

{$ifdef IMPLEMENTATION}
const
    StrNSColor_NSColor = 'NSColor'
    StrNSColor_colorWithCalibratedWhite_alpha = 'colorWithCalibratedWhite:alpha:'
    StrNSColor_colorWithCalibratedHue_saturation_brightness_alpha = 'colorWithCalibratedHue:saturation:brightness:alpha:'
    StrNSColor_colorWithCalibratedRed_green_blue_alpha = 'colorWithCalibratedRed:green:blue:alpha:'
    StrNSColor_colorWithDeviceWhite_alpha = 'colorWithDeviceWhite:alpha:'
    StrNSColor_colorWithDeviceHue_saturation_brightness_alpha = 'colorWithDeviceHue:saturation:brightness:alpha:'
    StrNSColor_colorWithDeviceRed_green_blue_alpha = 'colorWithDeviceRed:green:blue:alpha:'
    StrNSColor_colorWithDeviceCyan_magenta_yellow_black_alpha = 'colorWithDeviceCyan:magenta:yellow:black:alpha:'
    StrNSColor_colorWithCatalogName_colorName = 'colorWithCatalogName:colorName:'
    StrNSColor_colorWithColorSpace_components_count = 'colorWithColorSpace:components:count:'
    StrNSColor_blackColor = 'blackColor'
    StrNSColor_darkGrayColor = 'darkGrayColor'
    StrNSColor_lightGrayColor = 'lightGrayColor'
    StrNSColor_whiteColor = 'whiteColor'
    StrNSColor_grayColor = 'grayColor'
    StrNSColor_redColor = 'redColor'
    StrNSColor_greenColor = 'greenColor'
    StrNSColor_blueColor = 'blueColor'
    StrNSColor_cyanColor = 'cyanColor'
    StrNSColor_yellowColor = 'yellowColor'
    StrNSColor_magentaColor = 'magentaColor'
    StrNSColor_orangeColor = 'orangeColor'
    StrNSColor_purpleColor = 'purpleColor'
    StrNSColor_brownColor = 'brownColor'
    StrNSColor_clearColor = 'clearColor'
    StrNSColor_controlShadowColor = 'controlShadowColor'
    StrNSColor_controlDarkShadowColor = 'controlDarkShadowColor'
    StrNSColor_controlColor = 'controlColor'
    StrNSColor_controlHighlightColor = 'controlHighlightColor'
    StrNSColor_controlLightHighlightColor = 'controlLightHighlightColor'
    StrNSColor_controlTextColor = 'controlTextColor'
    StrNSColor_controlBackgroundColor = 'controlBackgroundColor'
    StrNSColor_selectedControlColor = 'selectedControlColor'
    StrNSColor_secondarySelectedControlColor = 'secondarySelectedControlColor'
    StrNSColor_selectedControlTextColor = 'selectedControlTextColor'
    StrNSColor_disabledControlTextColor = 'disabledControlTextColor'
    StrNSColor_textColor = 'textColor'
    StrNSColor_textBackgroundColor = 'textBackgroundColor'
    StrNSColor_selectedTextColor = 'selectedTextColor'
    StrNSColor_selectedTextBackgroundColor = 'selectedTextBackgroundColor'
    StrNSColor_gridColor = 'gridColor'
    StrNSColor_keyboardFocusIndicatorColor = 'keyboardFocusIndicatorColor'
    StrNSColor_windowBackgroundColor = 'windowBackgroundColor'
    StrNSColor_scrollBarColor = 'scrollBarColor'
    StrNSColor_knobColor = 'knobColor'
    StrNSColor_selectedKnobColor = 'selectedKnobColor'
    StrNSColor_windowFrameColor = 'windowFrameColor'
    StrNSColor_windowFrameTextColor = 'windowFrameTextColor'
    StrNSColor_selectedMenuItemColor = 'selectedMenuItemColor'
    StrNSColor_selectedMenuItemTextColor = 'selectedMenuItemTextColor'
    StrNSColor_highlightColor = 'highlightColor'
    StrNSColor_shadowColor = 'shadowColor'
    StrNSColor_headerColor = 'headerColor'
    StrNSColor_headerTextColor = 'headerTextColor'
    StrNSColor_alternateSelectedControlColor = 'alternateSelectedControlColor'
    StrNSColor_alternateSelectedControlTextColor = 'alternateSelectedControlTextColor'
    StrNSColor_controlAlternatingRowBackgroundColors = 'controlAlternatingRowBackgroundColors'
    StrNSColor_highlightWithLevel = 'highlightWithLevel:'
    StrNSColor_shadowWithLevel = 'shadowWithLevel:'
    StrNSColor_colorForControlTint = 'colorForControlTint:'
    StrNSColor_currentControlTint = 'currentControlTint'
    StrNSColor_set = 'set'
    StrNSColor_setFill = 'setFill'
    StrNSColor_setStroke = 'setStroke'
    StrNSColor_colorSpaceName = 'colorSpaceName'
    StrNSColor_colorUsingColorSpaceName = 'colorUsingColorSpaceName:'
    StrNSColor_colorUsingColorSpaceName_device = 'colorUsingColorSpaceName:device:'
    StrNSColor_colorUsingColorSpace = 'colorUsingColorSpace:'
    StrNSColor_blendedColorWithFraction_ofColor = 'blendedColorWithFraction:ofColor:'
    StrNSColor_colorWithAlphaComponent = 'colorWithAlphaComponent:'
    StrNSColor_catalogNameComponent = 'catalogNameComponent'
    StrNSColor_colorNameComponent = 'colorNameComponent'
    StrNSColor_localizedCatalogNameComponent = 'localizedCatalogNameComponent'
    StrNSColor_localizedColorNameComponent = 'localizedColorNameComponent'
    StrNSColor_redComponent = 'redComponent'
    StrNSColor_greenComponent = 'greenComponent'
    StrNSColor_blueComponent = 'blueComponent'
    StrNSColor_getRed_green_blue_alpha = 'getRed:green:blue:alpha:'
    StrNSColor_hueComponent = 'hueComponent'
    StrNSColor_saturationComponent = 'saturationComponent'
    StrNSColor_brightnessComponent = 'brightnessComponent'
    StrNSColor_getHue_saturation_brightness_alpha = 'getHue:saturation:brightness:alpha:'
    StrNSColor_whiteComponent = 'whiteComponent'
    StrNSColor_getWhite_alpha = 'getWhite:alpha:'
    StrNSColor_cyanComponent = 'cyanComponent'
    StrNSColor_magentaComponent = 'magentaComponent'
    StrNSColor_yellowComponent = 'yellowComponent'
    StrNSColor_blackComponent = 'blackComponent'
    StrNSColor_getCyan_magenta_yellow_black_alpha = 'getCyan:magenta:yellow:black:alpha:'
    StrNSColor_colorSpace = 'colorSpace'
    StrNSColor_numberOfComponents = 'numberOfComponents'
    StrNSColor_getComponents = 'getComponents:'
    StrNSColor_alphaComponent = 'alphaComponent'
    StrNSColor_colorFromPasteboard = 'colorFromPasteboard:'
    StrNSColor_writeToPasteboard = 'writeToPasteboard:'
    StrNSColor_colorWithPatternImage = 'colorWithPatternImage:'
    StrNSColor_patternImage = 'patternImage'
    StrNSColor_drawSwatchInRect = 'drawSwatchInRect:'
    StrNSColor_setIgnoresAlpha = 'setIgnoresAlpha:'
    StrNSColor_ignoresAlpha = 'ignoresAlpha'

    StrNSColor_colorWithCIColor = 'colorWithCIColor:'

    { NSColor }

class function NSColor . getClass : lobjc . id:
    Result := objc_getClass ( StrNSColor_NSColor )

constructor NSColor . colorWithCalibratedWhite_alpha ( _white : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _white : Single ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithCalibratedWhite_alpha ) ) , _white , _alpha )

constructor NSColor . colorWithCalibratedHue_saturation_brightness_alpha ( _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithCalibratedHue_saturation_brightness_alpha ) ) , _hue , _saturation , _brightness , _alpha )

constructor NSColor . colorWithCalibratedRed_green_blue_alpha ( _red : Single ; _green : Single ; _blue : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _red : Single ; _green : Single ; _blue : Single ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithCalibratedRed_green_blue_alpha ) ) , _red , _green , _blue , _alpha )

constructor NSColor . colorWithDeviceWhite_alpha ( _white : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _white : Single ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithDeviceWhite_alpha ) ) , _white , _alpha )

constructor NSColor . colorWithDeviceHue_saturation_brightness_alpha ( _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithDeviceHue_saturation_brightness_alpha ) ) , _hue , _saturation , _brightness , _alpha )

constructor NSColor . colorWithDeviceRed_green_blue_alpha ( _red : Single ; _green : Single ; _blue : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _red : Single ; _green : Single ; _blue : Single ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithDeviceRed_green_blue_alpha ) ) , _red , _green , _blue , _alpha )

constructor NSColor . colorWithDeviceCyan_magenta_yellow_black_alpha ( _cyan : Single ; _magenta : Single ; _yellow : Single ; _black : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _cyan : Single ; _magenta : Single ; _yellow : Single ; _black : Single ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithDeviceCyan_magenta_yellow_black_alpha ) ) , _cyan , _magenta , _yellow , _black , _alpha )

constructor NSColor . colorWithCatalogName_colorName ( _listName : CFStringRef ; _colorName : CFStringRef ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _listName : CFStringRef ; _colorName : CFStringRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithCatalogName_colorName ) ) , _listName , _colorName )

{NSColorSpace}
constructor NSColor . colorWithColorSpace_components_count ( _space : lobjc . id ; _components : Single ; _numberOfComponents : Integer ):
    type
        {NSColorSpace}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _space : lobjc . id ; _components : Single ; _numberOfComponents : Integer ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithColorSpace_components_count ) ) , _space , _components , _numberOfComponents )

constructor NSColor . blackColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_blackColor ) ) )

constructor NSColor . darkGrayColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_darkGrayColor ) ) )

constructor NSColor . lightGrayColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_lightGrayColor ) ) )

constructor NSColor . whiteColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_whiteColor ) ) )

constructor NSColor . grayColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_grayColor ) ) )

constructor NSColor . redColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_redColor ) ) )

constructor NSColor . greenColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_greenColor ) ) )

constructor NSColor . blueColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_blueColor ) ) )

constructor NSColor . cyanColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_cyanColor ) ) )

constructor NSColor . yellowColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_yellowColor ) ) )

constructor NSColor . magentaColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_magentaColor ) ) )

constructor NSColor . orangeColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_orangeColor ) ) )

constructor NSColor . purpleColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_purpleColor ) ) )

constructor NSColor . brownColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_brownColor ) ) )

constructor NSColor . clearColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_clearColor ) ) )

constructor NSColor . controlShadowColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_controlShadowColor ) ) )

constructor NSColor . controlDarkShadowColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_controlDarkShadowColor ) ) )

constructor NSColor . controlColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_controlColor ) ) )

constructor NSColor . controlHighlightColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_controlHighlightColor ) ) )

constructor NSColor . controlLightHighlightColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_controlLightHighlightColor ) ) )

constructor NSColor . controlTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_controlTextColor ) ) )

constructor NSColor . controlBackgroundColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_controlBackgroundColor ) ) )

constructor NSColor . selectedControlColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_selectedControlColor ) ) )

constructor NSColor . secondarySelectedControlColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_secondarySelectedControlColor ) ) )

constructor NSColor . selectedControlTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_selectedControlTextColor ) ) )

constructor NSColor . disabledControlTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_disabledControlTextColor ) ) )

constructor NSColor . textColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_textColor ) ) )

constructor NSColor . textBackgroundColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_textBackgroundColor ) ) )

constructor NSColor . selectedTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_selectedTextColor ) ) )

constructor NSColor . selectedTextBackgroundColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_selectedTextBackgroundColor ) ) )

constructor NSColor . gridColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_gridColor ) ) )

constructor NSColor . keyboardFocusIndicatorColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_keyboardFocusIndicatorColor ) ) )

constructor NSColor . windowBackgroundColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_windowBackgroundColor ) ) )

constructor NSColor . scrollBarColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_scrollBarColor ) ) )

constructor NSColor . knobColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_knobColor ) ) )

constructor NSColor . selectedKnobColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_selectedKnobColor ) ) )

constructor NSColor . windowFrameColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_windowFrameColor ) ) )

constructor NSColor . windowFrameTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_windowFrameTextColor ) ) )

constructor NSColor . selectedMenuItemColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_selectedMenuItemColor ) ) )

constructor NSColor . selectedMenuItemTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_selectedMenuItemTextColor ) ) )

constructor NSColor . highlightColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_highlightColor ) ) )

constructor NSColor . shadowColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_shadowColor ) ) )

constructor NSColor . headerColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_headerColor ) ) )

constructor NSColor . headerTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_headerTextColor ) ) )

constructor NSColor . alternateSelectedControlColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_alternateSelectedControlColor ) ) )

constructor NSColor . alternateSelectedControlTextColor:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_alternateSelectedControlTextColor ) ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
class function NSColor . controlAlternatingRowBackgroundColors : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSColor_controlAlternatingRowBackgroundColors ) ) , [ ] ) )

function NSColor . highlightWithLevel ( _val : Single ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _val : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_highlightWithLevel ) ) , _val ) )

function NSColor . shadowWithLevel ( _val : Single ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _val : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_shadowWithLevel ) ) , _val ) )

constructor NSColor . colorForControlTint ( _controlTint : NSControlTint ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _controlTint : NSControlTint ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorForControlTint ) ) , _controlTint )

class function NSColor . currentControlTint : NSControlTint:
    Result := NSControlTint ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSColor_currentControlTint ) ) , [ ] ) )

procedure NSColor . set_:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_set ) ) , [ ] )

procedure NSColor . setFill:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_setFill ) ) , [ ] )

procedure NSColor . setStroke:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_setStroke ) ) , [ ] )

function NSColor . colorSpaceName : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_colorSpaceName ) ) , [ ] ) )

function NSColor . colorUsingColorSpaceName ( _colorSpace : CFStringRef ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _colorSpace : CFStringRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_colorUsingColorSpaceName ) ) , _colorSpace ) )

function NSColor . colorUsingColorSpaceName_device ( _colorSpace : CFStringRef ; _deviceDescription : CFDictionaryRef ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _colorSpace : CFStringRef ; _deviceDescription : CFDictionaryRef ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_colorUsingColorSpaceName_device ) ) , _colorSpace , _deviceDescription ) )

{NSColorSpace}
function NSColor . colorUsingColorSpace ( _space : lobjc . id ) : lobjc . id:
    type
        {NSColorSpace}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _space : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_colorUsingColorSpace ) ) , _space ) )

{NSColor}
function NSColor . blendedColorWithFraction_ofColor ( _fraction : Single ; _color : lobjc . id ) : lobjc . id:
    type
        {NSColor}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _fraction : Single ; _color : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_blendedColorWithFraction_ofColor ) ) , _fraction , _color ) )

function NSColor . colorWithAlphaComponent ( _alpha : Single ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _alpha : Single ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_colorWithAlphaComponent ) ) , _alpha ) )

function NSColor . catalogNameComponent : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_catalogNameComponent ) ) , [ ] ) )

function NSColor . colorNameComponent : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_colorNameComponent ) ) , [ ] ) )

function NSColor . localizedCatalogNameComponent : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_localizedCatalogNameComponent ) ) , [ ] ) )

function NSColor . localizedColorNameComponent : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_localizedColorNameComponent ) ) , [ ] ) )

function NSColor . redComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_redComponent ) ) , [ ] ) )

function NSColor . greenComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_greenComponent ) ) , [ ] ) )

function NSColor . blueComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_blueComponent ) ) , [ ] ) )

procedure NSColor . getRed_green_blue_alpha ( _red : Single ; _green : Single ; _blue : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _red : Single ; _green : Single ; _blue : Single ; _alpha : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_getRed_green_blue_alpha ) ) , _red , _green , _blue , _alpha )

function NSColor . hueComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_hueComponent ) ) , [ ] ) )

function NSColor . saturationComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_saturationComponent ) ) , [ ] ) )

function NSColor . brightnessComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_brightnessComponent ) ) , [ ] ) )

procedure NSColor . getHue_saturation_brightness_alpha ( _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _hue : Single ; _saturation : Single ; _brightness : Single ; _alpha : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_getHue_saturation_brightness_alpha ) ) , _hue , _saturation , _brightness , _alpha )

function NSColor . whiteComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_whiteComponent ) ) , [ ] ) )

procedure NSColor . getWhite_alpha ( _white : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _white : Single ; _alpha : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_getWhite_alpha ) ) , _white , _alpha )

function NSColor . cyanComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_cyanComponent ) ) , [ ] ) )

function NSColor . magentaComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_magentaComponent ) ) , [ ] ) )

function NSColor . yellowComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_yellowComponent ) ) , [ ] ) )

function NSColor . blackComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_blackComponent ) ) , [ ] ) )

procedure NSColor . getCyan_magenta_yellow_black_alpha ( _cyan : Single ; _magenta : Single ; _yellow : Single ; _black : Single ; _alpha : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _cyan : Single ; _magenta : Single ; _yellow : Single ; _black : Single ; _alpha : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_getCyan_magenta_yellow_black_alpha ) ) , _cyan , _magenta , _yellow , _black , _alpha )

function NSColor . colorSpace : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_colorSpace ) ) , [ ] ) )

function NSColor . numberOfComponents : Integer:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_numberOfComponents ) ) , [ ] ) )

procedure NSColor . getComponents ( _components : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _components : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_getComponents ) ) , _components )

function NSColor . alphaComponent : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_alphaComponent ) ) , [ ] ) )

{NSPasteboard}
constructor NSColor . colorFromPasteboard ( _pasteBoard : lobjc . id ):
    type
        {NSPasteboard}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _pasteBoard : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorFromPasteboard ) ) , _pasteBoard )

{NSPasteboard}
procedure NSColor . writeToPasteboard ( _pasteBoard : lobjc . id ):
    type
        {NSPasteboard}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _pasteBoard : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_writeToPasteboard ) ) , _pasteBoard )

{NSImage}
constructor NSColor . colorWithPatternImage ( _image : lobjc . id ):
    type
        {NSImage}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _image : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithPatternImage ) ) , _image )

function NSColor . patternImage : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSColor_patternImage ) ) , [ ] ) )

procedure NSColor . drawSwatchInRect ( _rect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSColor_drawSwatchInRect ) ) , _rect )

class procedure NSColor . setIgnoresAlpha ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( getClass , sel_registerName ( PChar ( StrNSColor_setIgnoresAlpha ) ) , _flag )

class function NSColor . ignoresAlpha : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSColor_ignoresAlpha ) ) , [ ] ) )

{CIColor}
constructor NSColor . colorWithCIColor ( _color : lobjc . id ):
    type
        {CIColor}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _color : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSColor_colorWithCIColor ) ) , _color )

{$endif}
