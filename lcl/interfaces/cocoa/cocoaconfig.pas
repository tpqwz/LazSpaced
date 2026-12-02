unit CocoaConfig

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Forms , SysUtils , Menus , CocoaAll , Cocoa_Extra , CocoaConst , CocoaUtils

type
    TCocoaConfigToolBarItemClassAbstract = class:
        public
        function identifier : NSString; virtual; abstract;
        function createItem : NSToolBarItem; virtual; abstract;

    TCocoaConfigToolBarItems = Array of TCocoaConfigToolBarItemClassAbstract

type
    TCocoaToolBarItemCreator = function ( const identifier : String ; const items : TCocoaConfigToolBarItems ) : NSToolbarItem
    TCocoaToolBarOnCreateHandler = procedure ( const form : TCustomForm )
    TCocoaToolBarItemActionHandler = procedure ( const Sender : id )
    TCocoaToolBarItemMenuOnGetMenu = procedure ( const menu : TMenu )
    TCocoaToolBarItemSharingOnGetItems = function ( item : NSToolBarItem ) : TStringArray

type
    { TCocoaConfigToolBarItemBase }

    TCocoaConfigToolBarItemBase = object:
        identifier : String
        priority : NSInteger
        navigational : Boolean
        appValidates : Boolean

    { TCocoaConfigToolBarItemWithUI }

    TCocoaConfigToolBarItemWithUI = object ( TCocoaConfigToolBarItemBase ):
        iconName : String
        title : String
        tips : String
        bordered : Boolean
        alternateIconName : String

    { TCocoaConfigToolBarItemWithAction }

    TCocoaConfigToolBarItemWithAction = object ( TCocoaConfigToolBarItemWithUI ):
        onAction : TCocoaToolBarItemActionHandler

    TCocoaConfigToolBarItem = TCocoaConfigToolBarItemWithAction

    TCocoaConfigToolBarItemColorWell = object ( TCocoaConfigToolBarItemWithAction ):
        wellStyle : NSColorWellStyle
        // only supported on macOS 13+
        sizeWithStyle : NSSize
        // size on macOS 13+
        sizeWithoutStyle : NSSize
        // size on macOS 13-
        supportsAlpha : Boolean
        // whether the color picker supports alpha values
        autoClose : Boolean
        // automatically close the Color Panel after selecting a color

    TCocoaConfigToolBarItemSharing = object ( TCocoaConfigToolBarItemWithUI ):
        onGetItems : TCocoaToolBarItemSharingOnGetItems

    TCocoaConfigToolBarItemSearch = object ( TCocoaConfigToolBarItemWithAction ):
        sendWhole : Boolean
        sendImmediately : Boolean
        resignsWithCancel : Boolean
        preferredWidth : Double

    TCocoaConfigToolBarItemMenu = object ( TCocoaConfigToolBarItemWithAction ):
        showsIndicator : Boolean
        dynamic : Boolean
        // dynamically load each time before displaying the menu
        onGetMenu : TCocoaToolBarItemMenuOnGetMenu

    TCocoaConfigToolBarItemGroup = object ( TCocoaConfigToolBarItemWithAction ):
        representation : NSToolbarItemGroupControlRepresentation
        selectionMode : NSToolbarItemGroupSelectionMode
        selectedIndex : NSInteger
        subitems : TCocoaConfigToolBarItems

    TCocoaConfigTitleBar = record:
        transparent : Boolean
        separatorStyle : NSTitlebarSeparatorStyle

    TCocoaConfigToolBar = record:
        identifier : String
        style : NSWindowToolbarStyle
        displayMode : NSToolbarDisplayMode
        autoHideInFullScreen : Boolean
        allowsUserCustomization : Boolean
        autosavesConfiguration : Boolean
        items : TCocoaConfigToolBarItems
        defaultItemsIdentifiers : TStringArray
        allowedItemsIdentifiers : TStringArray
        itemCreator : Pointer

    TCocoaConfigForm = record:
        name : String
        className : String
        isMainForm : Boolean
        titleBar : TCocoaConfigTitleBar
        toolBar : TCocoaConfigToolBar
        onCreate : TCocoaToolBarOnCreateHandler

    TCocoaConfigForms = Array of TCocoaConfigForm

var
    CocoaConfigForms : TCocoaConfigForms

type

    TCocoaConfigMenuItem = record:
        defaultCheckImageName : NSString
        defaultRadioImageName : NSString

    TCocoaConfigAppMenuOnCreate = procedure ( appMenu : NSMenu )

    // Application interface provided to facilitate APP to operate App Menu.
    // it's easy to set About, Preferences, and customized menus,
    // only the LCL TMenuItem is needed to pass in.
    // and we can control whether Cocoa is needed to automatically add
    // Hide, Hide Others, Show All, and Quit menu items.
    TCocoaConfigAppMenu = record:
        aboutItem : TMenuItem
        preferencesItem : TMenuItem
        customMenus : TMenuItem
        onCreate : TCocoaConfigAppMenuOnCreate
        dontAutoCreateItems : Boolean

    // Application interface provided to facilitate APP to operate Dock Menu.
    // only the LCL TMenuItem is needed to pass in.
    TCocoaConfigDockMenu = record:
        customMenus : TMenuItem

    TCocoaConfigMenu = record:
        menuItem : TCocoaConfigMenuItem
        appMenu : TCocoaConfigAppMenu
        dockMenu : TCocoaConfigDockMenu

type
    // return True for event Handled, bypass post system processing
    TCocoaApplicationEventHandler = function ( event : NSEvent ) : Boolean of object
    // Platform specific NSEvent key translation to VK Keycode function
    TCocoaApplicationEventToVK = function ( AEvent : NSEvent ) : Word

    TCocoaConfigApplicationEvents = record:
        highestHandler : TCocoaApplicationEventHandler
        keyEventToVK : TCocoaApplicationEventToVK

    TCocoaConfigApplication = record:
        events : TCocoaConfigApplicationEvents

type
    TCocoaConfigGlobal = record:
        basePPI : Integer
        useIcon : Boolean
        useLocalizedFontName : Boolean

type
    TCocoaConfigFileDialogAccessoryView = record:
        showsFilePackagesSwitch : Boolean
        minWidth : Double
        baseY : Double
        horzSpacing : Double
        vertSpacing : Double

    TCocoaConfigFileDialogCommon = record:
        allowsFilePackagesContents : Boolean
        accessoryView : TCocoaConfigFileDialogAccessoryView

    TCocoaConfigFileDialog = record:
        open : TCocoaConfigFileDialogCommon
        save : TCocoaConfigFileDialogCommon
        selectDirectory : TCocoaConfigFileDialogCommon

type
    TCocoaConfigReadOnlyComboBoxItem = record:
        defaultHeight : Integer

    TCocoaConfigReadOnlyComboBox = record:
        minWidth : Integer
        roundSize : Integer
        buttonWidth : Integer
        item : TCocoaConfigReadOnlyComboBoxItem

    TCocoaConfigComboBox = record:
        minHeight : Integer
        maxHeight : Integer
        readOnly : TCocoaConfigReadOnlyComboBox

type
    TCocoaConfigSpinEdit = record:
        stepperDefaultWidth : Integer

    TCocoaConfigStatusBar = record:
        defaultHeight : Integer

    TCocoaConfigProgressIndicator = record:
        smallHeight : Integer

type
    TCocoaConfigTableRow = record:
        defaultHeight : Integer
        imageLineSpacing : Integer

    TCocoaConfigTableColumn = record:
        controlSpacing : Integer
        textFieldMinWidth : Integer

    // for performance, when the column divider is double-clicked to automatically
    // calculate the column width, the maximum number of rows calculated
    TCocoaConfigTableColumnAutoFit = record:
        maxCalcRows : Integer
        // min Column Width when the column divider is double-clicked
        minWidth : Double
        // additional width for header
        headerAdditionalWidth : Double

    // default NSTableViewStyle
    TCocoaConfigTable = record:
        tableViewStyle : NSTableViewStyle
        row : TCocoaConfigTableRow
        column : TCocoaConfigTableColumn
        columnAutoFit : TCocoaConfigTableColumnAutoFit

    TCocoaConfigCollectionItem = record:
        minSize : NSSize
        controlSpacing : Double
        textFieldAlignment : NSTextAlignment
        checkBoxOccupiedWidth : Double

    TCocoaConfigCollection = object:
        interitemSpacing : Double
        lineSpacing : Double
        item : TCocoaConfigCollectionItem

    TCocoaConfigCollectionIconImageView = record:
        minSize : NSSize
        padding : Double

    TCocoaConfigCollectionLargeIconTextField = record:
        defaultHeight : Double

    TCocoaConfigCollectionSmallIconTextField = record:
        iconWidthFactor : Double
        baseWidth : Double
        minWidth : Double

    TCocoaConfigCollectionIcon = object ( TCocoaConfigCollection ):
        imageView : TCocoaConfigCollectionIconImageView

    TCocoaConfigCollectionLargeIcon = object ( TCocoaConfigCollectionIcon ):
        textField : TCocoaConfigCollectionLargeIconTextField

    TCocoaConfigCollectionSmallIcon = object ( TCocoaConfigCollectionIcon ):
        textField : TCocoaConfigCollectionSmallIconTextField

    TCocoaConfigListView = record:
        vsReport : TCocoaConfigTable
        vsIcon : TCocoaConfigCollectionLargeIcon
        vsSmallIcon : TCocoaConfigCollectionSmallIcon
        vsList : TCocoaConfigCollection

type
    NSColorFunction = Function ( ) : NSColor
function getCocoaScrollerDefaultKnobColor : NSColor

type
    TCocoaConfgiScrollerKnob = object:
        radius : Double
        color : NSColorFunction
        pos : Double
        shrunkSize : Double

    TCocoaConfgiScrollerLegacyKnob = object ( TCocoaConfgiScrollerKnob ):
        alpha : Double
        alphaBlack : Double
        fadeStep : Double

    TCocoaConfgiScrollerOverlayKnob = object ( TCocoaConfgiScrollerKnob ):
        minSize : Double

    TCocoaConfigScrollerLegacy = record:
        knob : TCocoaConfgiScrollerLegacyKnob

    TCocoaConfigScrollerOverlayBar = record:
        autoShowDelayTime : Double
        autoHideDelayTime : Double
        alpha : Double
        alphaFadeStep : Double
        alphaFadeTo : Double
        expandTimeInterval : Double
        expandSize : Double

    TCocoaConfigScrollerOverlay = record:
        bar : TCocoaConfigScrollerOverlayBar
        knob : TCocoaConfgiScrollerOverlayKnob

    TCocoaConfigScroller = record:
        preferredStyle : NSScrollerStyle
        fadeTimeInterval : Double
        legacy : TCocoaConfigScrollerLegacy
        overlay : TCocoaConfigScrollerOverlay

type
    TCocoaConfigEdit = record:
        vertAlignCenter : Boolean

type
    TCocoaConfigToggleBox = record:
        bezelStyle : NSBezelStyle
        buttonType : NSButtonType

type
    TCocoaConfigPanel = record:
        classicFrame3d : Boolean

type
    TCocoaConfigDragImage = record:
        alpha : Double

type
    TCocoaConfigMouse = record:
        controlLeftToRightClick : Boolean

type
    TCocoaConfigNotification = record:
        alwaysPresent : Boolean

type

    { TCocoaConfigFocusRing }

    // on macOS, the FocusRing takes up extra space, which may cause strange
    // display in some cases. it may block other controls, or be partially cut off.
    // for example, in the Lazarus IDE - About dialog, the FocusRing of the
    // Tab of TPageControl is partially cut off.
    // by providing a configurable infrastructure, FocusRing can be controlled
    // for different control types.
    TCocoaConfigFocusRing = class {$scopedEnums on}:
        type
            // by macOS Default
            // no FoucsRing
            // have FocusRing
            // by LCL Control Border
            Strategy = ( default , none , required , border )
        private
        _strategies : NSMutableDictionary
        public
        constructor Create
        // set the FocusRing strategy of the control according to ClassName
        // (eg. 'TCocoaTabControl')
        // APP can change the default setting of Cocoa WidgetSet
        // by calling setStrategy() too.
        destructor Destroy; override;
        procedure setStrategy ( frs : Strategy ; AClassName : NSString )

        // getStrategy() is mainly used internally by Cocoa WidgetSet
        function getStrategy ( AClassName : NSString ) : Strategy

    // config data is stored in CocoaConfig.inc
    {$include cocoaconfig.inc}

var
    CocoaConfigFocusRing : TCocoaConfigFocusRing

implementation

constructor TCocoaConfigFocusRing . Create:
    _strategies := NSMutableDictionary . alloc . initWithCapacity ( 16 )
    // FocusRing config data is stored in CocoaConfigFocusRing.inc
    {$include cocoaconfigfocusring.inc}

destructor TCocoaConfigFocusRing . Destroy:
    inherited Destroy
    _strategies . release

procedure TCocoaConfigFocusRing . setStrategy ( frs : Strategy ; AClassName : NSString ):
    var
        valueObject : NSNumber
    valueObject := NSNumber . numberWithInt ( Ord ( frs ) )
    _strategies . setValue_forKey ( valueObject , AClassName )

function TCocoaConfigFocusRing . getStrategy ( AClassName : NSString ) : Strategy:
    var
        number : Integer
    number := TCocoaNumberUtil . toInt ( _strategies . valueForKey ( AClassName ) )
    Result := TCocoaConfigFocusRing . Strategy ( number )

function getCocoaScrollerDefaultKnobColor : NSColor:
    Result := NSColor . controlTextColor

initialization
CocoaConfigMenu . menuItem . defaultCheckImageName := NSSTR ( 'NSMenuCheckmark' )
CocoaConfigMenu . menuItem . defaultRadioImageName := NSSTR ( 'NSDatePickerCalendarHome' )

CocoaConfigFocusRing := TCocoaConfigFocusRing . Create

finalization
FreeAndNil ( CocoaConfigFocusRing )

end.
