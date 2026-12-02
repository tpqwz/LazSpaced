{%MainUnit cocoatoolbar.pas}

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}

interface

uses Classes , SysUtils , Graphics , Forms , Menus , CocoaAll , CocoaConfig , CocoaWindows , CocoaMenus , Cocoa_Extra , CocoaUtils

type
    PCocoaConfigToolBar = ^ TCocoaConfigToolBar

    PCocoaConfigToolBarItemBase = ^ TCocoaConfigToolBarItemBase
    PCocoaConfigToolBarItemWithUI = ^ TCocoaConfigToolBarItemWithUI
    PCocoaConfigToolBarItemWithAction = ^ TCocoaConfigToolBarItemWithAction
    PCocoaConfigToolBarItem = ^ TCocoaConfigToolBarItem

    { TCocoaConfigToolBarItemClassBase }

    // NSToolbarDelegateProtocol.toolbar_itemForItemIdentifier_willBeInsertedIntoToolbar()
    // requires NSToolBarItem to be created each time it is called,
    // corresponding to TCocoaConfigToolBarItemClassAbstract.createItem().
    //
    // so TCocoaConfigToolBarItemClassAbstract and its subclass should NOT
    // reference the created NSToolBarItem. that is, there should be no
    // other fields in it except the Config Data itself.
    //
    // use TCocoaToolBarUtils.findItemByIdentifier() to get the NSToolBarItem instance.
    TCocoaConfigToolBarItemClassBase = class ( TCocoaConfigToolBarItemClassAbstract ):
        protected
        _identifier : String
        _priority : NSInteger
        _navigational : Boolean
        _appValidates : Boolean
        protected
        procedure toClassConfig ( const pItemConfig : PCocoaConfigToolBarItemBase )
        public
        procedure setItemAttribs ( const item : NSToolBarItem ); virtual;
        function identifier : NSString; override;

    { TCocoaConfigToolBarItemClassWithUI }

    TCocoaConfigToolBarItemClassWithUI = class ( TCocoaConfigToolBarItemClassBase ):
        protected
        _iconName : String
        _alternateIconName : String
        _title : String
        _tips : String
        _bordered : Boolean
        protected
        procedure toClassConfig ( const pItemConfig : PCocoaConfigToolBarItemWithUI )
        public
        procedure setItemAttribs ( const item : NSToolBarItem ); override;
        function iconName : NSString; virtual;
        function alternateIconName : NSString; virtual;
        function title : NSString; virtual;
        function tips : NSString; virtual;

    { TCocoaConfigToolBarItemClassWithAction }

    TCocoaConfigToolBarItemClassWithAction = class ( TCocoaConfigToolBarItemClassWithUI ):
        protected
        _onAction : TCocoaToolBarItemActionHandler
        protected
        procedure toClassConfig ( const pItemConfig : PCocoaConfigToolBarItemWithAction )
        public
        procedure setItemAttribs ( const item : NSToolBarItem ); override;

    { TCocoaConfigToolBarItemClass }

    TCocoaConfigToolBarItemClass = class ( TCocoaConfigToolBarItemClassWithAction ):
        constructor Create ( const itemConfig : TCocoaConfigToolBarItem )
        function createItem : NSToolBarItem; override;

    { TCocoaConfigToolBarItemClassColorWell }

    TCocoaConfigToolBarItemClassColorWell = class ( TCocoaConfigToolBarItemClassWithAction ):
        protected
        _wellStyle : NSColorWellStyle
        _sizeWithStyle : NSSize
        _sizeWithoutStyle : NSSize
        _supportsAlpha : Boolean
        _autoClose : Boolean
        public
        constructor Create ( const itemConfig : TCocoaConfigToolBarItemColorWell )
        function createItem : NSToolBarItem; override;

    { TCocoaConfigToolBarItemClassSharing }

    TCocoaConfigToolBarItemClassSharing = class ( TCocoaConfigToolBarItemClassWithUI ):
        protected
        _onGetItems : TCocoaToolBarItemSharingOnGetItems
        public
        constructor Create ( const itemConfig : TCocoaConfigToolBarItemSharing )
        function createItem : NSToolBarItem; override;

    { TCocoaConfigToolBarItemClassSearch }

    TCocoaConfigToolBarItemClassSearch = class ( TCocoaConfigToolBarItemClassWithAction ):
        protected
        _sendWhole : Boolean
        _sendImmediately : Boolean
        _resignsWithCancel : Boolean
        _preferredWidth : Double
        public
        constructor Create ( const itemConfig : TCocoaConfigToolBarItemSearch )
        function createItem : NSToolBarItem; override;

    { TCocoaConfigToolBarItemClassMenu }

    TCocoaConfigToolBarItemClassMenu = class ( TCocoaConfigToolBarItemClassWithAction ):
        protected
        _showsIndicator : Boolean
        _dynamic : Boolean
        _onGetMenu : TCocoaToolBarItemMenuOnGetMenu
        public
        constructor Create ( const itemConfig : TCocoaConfigToolBarItemMenu )
        function createItem : NSToolBarItem; override;

    { TCocoaConfigToolBarItemClassGroup }

    TCocoaConfigToolBarItemClassGroup = class ( TCocoaConfigToolBarItemClassWithAction ):
        protected
        _representation : NSToolbarItemGroupControlRepresentation
        _selectionMode : NSToolbarItemGroupSelectionMode
        _selectedIndex : NSInteger
        _subitems : TCocoaConfigToolBarItems
        public
        constructor Create ( const itemConfig : TCocoaConfigToolBarItemGroup )
        function createItem : NSToolBarItem; override;

    TCocoaToolBarItemStateProtocol = objcprotocol:
        procedure lclSetState ( const state : Boolean ); message 'lclSetState:';
        function lclGetState : Boolean; message 'lclGetState';
        procedure lclSetAlternateIcon ( const icon : NSImage ); message 'lclSetAlternateIcon:';

    { TCocoaToolBarItem }

    TCocoaToolBarItem = objcclass ( NSToolBarItem , TCocoaToolBarItemStateProtocol ):
        private
        _state : Boolean
        // off/on, up/down
        _icon : NSImage
        _alternateIcon : NSImage
        _handler : TCocoaToolBarItemActionHandler
        procedure lclItemAction ( const sender : id ); message 'lclItemAction:';
        public
        // TCocoaToolBarItemStateProtocol
        procedure lclSetState ( const state : Boolean )
        function lclGetState : Boolean
        procedure lclSetAlternateIcon ( const icon : NSImage )

        procedure lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ); message 'lclSetHandler:';
        public
        procedure dealloc; override;

    { TCocoaToolBarItemColorWell }

    TCocoaToolBarItemColorWell = objcclass ( NSToolBarItem ):
        private
        _handler : TCocoaToolBarItemActionHandler
        _supportsAlpha : Boolean
        _autoClose : Boolean
        procedure lclItemAction ( const sender : id ); message 'lclItemAction:';
        public
        procedure lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ); message 'lclSetHandler:';
        function lclGetColor : TColor; message 'lclGetColor';
        procedure lclGetColorAlpha ( out AColor : TColor ; out AAlpha : Byte ); message 'lclGetColor:AColor:';
        procedure lclSetColor ( const AColor : TColor ); message 'lclSetColor:';
        procedure lclSetColorAlpha ( const AColor : TColor ; const AAlpha : Byte ); message 'lclSetColorAlpha:AColor:';

    { TCocoaToolBarItemSharing }

    TCocoaToolBarItemSharingDelegate = objcclass ( NSObject , NSSharingServicePickerToolbarItemDelegateProtocol ):
        private
        _onGetItems : TCocoaToolBarItemSharingOnGetItems
        public
        function itemsForSharingServicePickerToolbarItem ( pickerToolbarItem : NSSharingServicePickerToolbarItem ) : NSArray
        public
        procedure lclSetOnGetItems ( const onGetItems : TCocoaToolBarItemSharingOnGetItems ); message 'lclSetOnGetItems:';

    TCocoaToolBarItemSharing = objcclass ( NSSharingServicePickerToolbarItem ):
        public
        procedure dealloc; override;

    { TCocoaToolBarItemSearch }

    TCocoaToolBarItemSearch = objcclass ( NSSearchToolBarItem , NSSearchFieldDelegateProtocol ):
        private
        _isSearching : Boolean
        _handler : TCocoaToolBarItemActionHandler
        procedure lclItemAction ( sender : id ); message 'lclItemAction:';
        public
        procedure searchFieldDidStartSearching ( sender : NSSearchField )
        procedure searchFieldDidEndSearching ( sender : NSSearchField )
        public
        procedure lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ); message 'lclSetHandler:';

    { TCocoaToolBarItemMenu }

    TCocoaToolBarItemMenu = objcclass ( NSMenuToolBarItem , TCocoaToolBarItemStateProtocol ):
        private
        _state : Boolean
        // off/on, up/down
        _icon : NSImage
        _alternateIcon : NSImage
        _handler : TCocoaToolBarItemActionHandler

        _menu : TMenu
        _dynamic : Boolean
        _onGetMenu : TCocoaToolBarItemMenuOnGetMenu
        procedure lclItemAction ( sender : id ); message 'lclItemAction:';
        public
        // TCocoaToolBarItemStateProtocol
        procedure lclSetState ( const state : Boolean )
        function lclGetState : Boolean
        procedure lclSetAlternateIcon ( const icon : NSImage )

        procedure lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ); message 'lclSetHandler:';
        procedure lclSetDynamic ( const dynamic : Boolean ); message 'lclSetDynamic:';
        procedure lclSetOnGetMenu ( const onGetMenu : TCocoaToolBarItemMenuOnGetMenu ); message 'lclSetOnGetMenu:';
        function lclGetMenu : TMenu; message 'lclGetMenu';
        public
        procedure dealloc; override;

    { TCocoaToolBarItemGroupWrapper }

    TCocoaToolBarItemGroupWrapper = objcclass ( NSObject ):
        private
        _itemGroup : NSToolbarItemGroup
        _handler : TCocoaToolBarItemActionHandler
        procedure lclItemAction ( const sender : id ); message 'lclItemAction:';
        function lclGetSelectedItem : NSToolBarItem; message 'lclGetSelectedItem';
        public
        procedure lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ); message 'lclSetHandler:';
        procedure lclSetItemGroup ( const itemGroup : NSToolbarItemGroup ); message 'lclSetItemGroup:';
        procedure lclSetSelectedIndex ( const index : NSInteger ); message 'lclSetSelectedIndex:';

    { TCocoaToolBar }

    TCocoaToolBar = objcclass ( NSToolBar , NSToolbarDelegateProtocol ):
        private
        _itemCreator : TCocoaToolBarItemCreator
        _defaultItemIdentifiers : NSArray
        _allowedItemIdentifiers : NSArray
        _pToolBarItems : Pointer
        public
        function initWithIdentifier ( aIdentifier : NSString ) : id; override;
        procedure dealloc; override;
        public
        // NSToolbarDelegate
        function toolbar_itemForItemIdentifier_willBeInsertedIntoToolbar ( toolbar : NSToolbar ; itemIdentifier : NSString ; flag : ObjCBOOL ) : NSToolbarItem
        function toolbarDefaultItemIdentifiers ( toolbar : NSToolbar ) : NSArray
        function toolbarAllowedItemIdentifiers ( toolbar : NSToolbar ) : NSArray
        public
        procedure lclSetConfig ( const pConfig : Pointer ); message 'lclSetConfig:';
        procedure lclSetItemCreator ( const itemCreator : TCocoaToolBarItemCreator ); message 'lclSetItemCreator:';
        procedure lclSetDefaultItemIdentifiers ( identifiers : NSArray ); message 'lclSetDefaultItemIdentifiers:';
        procedure lclSetAllowedItemIdentifiers ( identifiers : NSArray ); message 'lclSetAllowedItemIdentifiers:';

    { TCocoaToolBarUtils }

    TCocoaToolBarUtils = class:
        public
        class function toClass ( const itemConfig : TCocoaConfigToolBarItem ) : TCocoaConfigToolBarItemClassAbstract
        class function toClass ( const itemConfig : TCocoaConfigToolBarItemColorWell ) : TCocoaConfigToolBarItemClassAbstract
        class function toClass ( const itemConfig : TCocoaConfigToolBarItemSharing ) : TCocoaConfigToolBarItemClassAbstract
        class function toClass ( const itemConfig : TCocoaConfigToolBarItemSearch ) : TCocoaConfigToolBarItemClassAbstract
        class function toClass ( const itemConfig : TCocoaConfigToolBarItemMenu ) : TCocoaConfigToolBarItemClassAbstract
        class function toClass ( const itemConfig : TCocoaConfigToolBarItemGroup ) : TCocoaConfigToolBarItemClassAbstract
        public
        class function createItem ( const identifier : String ; const itemsConfig : TCocoaConfigToolBarItems ) : NSToolbarItem
        class function createToolBar ( const toolBarConfig : TCocoaConfigToolBar ) : TCocoaToolBar
        class function getToolBar ( const form : TCustomForm ) : NSToolBar
        class function findItemByIdentifier ( const form : TCustomForm ; const identifier : String ) : NSToolbarItem
        class function findItemByIdentifier ( const toolBar : NSToolBar ; const identifier : String ) : NSToolbarItem
        class function findItemIndexByIdentifier ( const toolBar : NSToolBar ; const identifier : String ) : Integer
        class procedure addItemWithIdentifier ( const toolBar : NSToolBar ; const identifier : String )
        class procedure removeItemByIndex ( const toolBar : NSToolBar ; const index : Integer )
        class function getNSView ( const cocoaItem : NSToolBarItem ) : NSView

function defaultToolBarItemCreatorImplement ( const identifier : String ; const items : TCocoaConfigToolBarItems ) : NSToolbarItem

implementation

type

    { TCocoaColorWell }

    TCocoaColorWell = objcclass ( NSColorWell ):
        public
        procedure drawRect ( dirtyRect : NSRect ); override;

procedure TCocoaColorWell . drawRect ( dirtyRect : NSRect ):
    var
        path : NSBezierPath
        toolBarItem : NSToolBarItem
    path := NSBezierPath . bezierPathWithRoundedRect_xRadius_yRadius ( NSInsetRect ( self . bounds , 1 , 1 ) , 3 , 3 )

    toolBarItem := NSToolBarItem ( self . target )
    if toolBarItem . isEnabled then:
        self . color . set_
        path . fill

    if self . isBordered then:
        path . setLineWidth ( 0.5 )
        NSColor . textColor . colorWithAlphaComponent ( 0.5 ) . set_
        path . stroke

{ TCocoaToolBarUtils }

class function TCocoaToolBarUtils . toClass ( const itemConfig : TCocoaConfigToolBarItem ) : TCocoaConfigToolBarItemClassAbstract:
    Result := TCocoaConfigToolBarItemClass . Create ( itemConfig )

class function TCocoaToolBarUtils . toClass ( const itemConfig : TCocoaConfigToolBarItemColorWell ) : TCocoaConfigToolBarItemClassAbstract:
    Result := TCocoaConfigToolBarItemClassColorWell . Create ( itemConfig )

class function TCocoaToolBarUtils . toClass ( const itemConfig : TCocoaConfigToolBarItemSharing ) : TCocoaConfigToolBarItemClassAbstract:
    Result := TCocoaConfigToolBarItemClassSharing . Create ( itemConfig )

class function TCocoaToolBarUtils . toClass ( const itemConfig : TCocoaConfigToolBarItemSearch ) : TCocoaConfigToolBarItemClassAbstract:
    Result := TCocoaConfigToolBarItemClassSearch . Create ( itemConfig )

class function TCocoaToolBarUtils . toClass ( const itemConfig : TCocoaConfigToolBarItemMenu ) : TCocoaConfigToolBarItemClassAbstract:
    Result := TCocoaConfigToolBarItemClassMenu . Create ( itemConfig )

class function TCocoaToolBarUtils . toClass ( const itemConfig : TCocoaConfigToolBarItemGroup ) : TCocoaConfigToolBarItemClassAbstract:
    Result := TCocoaConfigToolBarItemClassGroup . Create ( itemConfig )

class function TCocoaToolBarUtils . createItem ( const identifier : String ; const itemsConfig : TCocoaConfigToolBarItems ) : NSToolbarItem:
    var
        i : Integer
        count : Integer
        identifierNSString : NSString
    Result := nil
    count := length ( itemsConfig )
    identifierNSString := StrToNSString ( identifier )
    for i := 0 to count - 1 do:
        if identifierNSString . isEqualToString ( itemsConfig [ i ] . identifier ) then:
            Result := itemsConfig [ i ] . createItem
            Exit

// this ensures that the identifier of the Toolbar is unique for each Form.
// this way, the toolbars in each form won't interfere with each other,
// even if multiple identical Forms are opened simultaneously.
var
    toolBarID : Integer

class function TCocoaToolBarUtils . createToolBar ( const toolBarConfig : TCocoaConfigToolBar ) : TCocoaToolBar:
    var
        identifier : String
        toolBar : TCocoaToolBar
        defaultArray : NSArray
        allowedArray : NSArray
    Result := nil
    if toolBarConfig . identifier . IsEmpty then:
        Exit

    inc ( toolBarID )
    identifier := toolBarConfig . identifier + '#' + toolBarID . ToString
    toolBar := TCocoaToolBar . alloc . initWithIdentifier ( StrToNSString ( identifier ) )
    toolBar . autorelease
    toolBar . lclSetConfig ( @ toolBarConfig )

    defaultArray := TCocoaCollectionUtil . stringArrayToNSArray ( toolBarConfig . defaultItemsIdentifiers )
    allowedArray := TCocoaCollectionUtil . stringArrayToNSArray ( toolBarConfig . allowedItemsIdentifiers )

    toolBar . setDisplayMode ( toolBarConfig . displayMode )
    toolBar . setAllowsUserCustomization ( toolBarConfig . allowsUserCustomization )
    toolBar . setAutosavesConfiguration ( toolBarConfig . autosavesConfiguration )
    toolBar . lclSetDefaultItemIdentifiers ( defaultArray )
    toolBar . lclSetAllowedItemIdentifiers ( allowedArray )

    if Assigned ( toolBarConfig . itemCreator ) then:
        toolBar . lclSetItemCreator ( TCocoaToolBarItemCreator ( toolBarConfig . itemCreator ) )

    Result := toolBar

class function TCocoaToolBarUtils . getToolBar ( const form : TCustomForm ) : NSToolBar:
    var
        content : TCocoaWindowContent
        win : NSWindow
    Result := nil
    if NOT Assigned ( form ) then:
        Exit

    content := TCocoaWindowContent ( form . handle )
    if NOT Assigned ( content ) then:
        Exit
    if content . isembedded then:
        Exit
    win := content . window
    if NOT Assigned ( win ) then:
        Exit

    Result := win . toolbar

class function TCocoaToolBarUtils . findItemByIdentifier ( const form : TCustomForm ; const identifier : String ) : NSToolbarItem:
    var
        toolBar : NSToolBar
    toolBar := TCocoaToolBarUtils . getToolBar ( form )
    Result := TCocoaToolBarUtils . findItemByIdentifier ( toolBar , identifier )

class function TCocoaToolBarUtils . findItemByIdentifier ( const toolBar : NSToolBar ; const identifier : String ) : NSToolbarItem:
    var
        index : Integer
    Result := nil
    index := TCocoaToolBarUtils . findItemIndexByIdentifier ( toolBar , identifier )
    if index < 0 then:
        Exit

    Result := NSToolbarItem ( toolBar . items . objectAtIndex ( index ) )

class function TCocoaToolBarUtils . findItemIndexByIdentifier ( const toolBar : NSToolBar ; const identifier : String ) : Integer:
    var
        cocoaIdentifier : NSString
        item : NSToolBarItem
        i : Integer
    Result := - 1
    if NOT Assigned ( toolBar ) then:
        Exit

    cocoaIdentifier := StrToNSString ( identifier )
    for i := 0 to toolBar . items . count - 1 do:
        item := NSToolBarItem ( toolBar . items . objectAtIndex ( i ) )
        if item . itemIdentifier . isEqualToString ( cocoaIdentifier ) then:
            Result := i
            Exit

class procedure TCocoaToolBarUtils . addItemWithIdentifier ( const toolBar : NSToolBar ; const identifier : String ):
    if NOT Assigned ( toolBar ) then:
        Exit
    toolBar . insertItemWithItemIdentifier_atIndex ( StrToNSString ( identifier ) , toolBar . items . Count )

class procedure TCocoaToolBarUtils . removeItemByIndex ( const toolBar : NSToolBar ; const index : Integer ):
    if NOT Assigned ( toolBar ) then:
        Exit
    toolBar . removeItemAtIndex ( index )

class function TCocoaToolBarUtils . getNSView ( const cocoaItem : NSToolBarItem ) : NSView:
    Result := cocoaItem . valueForKey ( NSSTR ( '_itemViewer' ) )

function defaultToolBarItemCreatorImplement ( const identifier : String ; const items : TCocoaConfigToolBarItems ) : NSToolbarItem:
    Result := TCocoaToolBarUtils . createItem ( identifier , items )

{ TCocoaToolBarItem }

procedure TCocoaToolBarItem . lclItemAction ( const sender : id ):
    self . lclSetState ( NOT _state )
    _handler ( sender )

procedure TCocoaToolBarItem . lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ):
    _handler := handler

procedure TCocoaToolBarItem . lclSetState ( const state : Boolean ):
    var
        icon : NSImage
    if _state = state then:
        Exit

    _state := state
    if Assigned ( _alternateIcon ) then:
        if NOT state then:
            icon := _icon
        else:
            icon := _alternateIcon
        self . setImage ( icon )

function TCocoaToolBarItem . lclGetState : Boolean:
    Result := _state

procedure TCocoaToolBarItem . lclSetAlternateIcon ( const icon : NSImage ):
    _icon := self . image
    _icon . retain
    _alternateIcon := icon
    _alternateIcon . retain

procedure TCocoaToolBarItem . dealloc:
    if Assigned ( _icon ) then:
        _icon . release
    if Assigned ( _alternateIcon ) then:
        _alternateIcon . release

{ TCocoaToolBarItemColorWell }

procedure TCocoaToolBarItemColorWell . lclItemAction ( const sender : id ):
    _handler ( self )
    TCocoaColorUtil . setSystemColorPanelSupportsAlpha ( _supportsAlpha )
    if _autoClose then:
        if NOT _supportsAlpha then:
            NSColorPanel . sharedColorPanel . close

procedure TCocoaToolBarItemColorWell . lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ):
    _handler := handler

function TCocoaToolBarItemColorWell . lclGetColor : TColor:
    var
        colorWell : NSColorWell
    colorWell := NSColorWell ( self . view )
    Result := TCocoaColorUtil . toColorRefWithAnyColor ( colorWell . color )

procedure TCocoaToolBarItemColorWell . lclGetColorAlpha ( out AColor : TColor ; out AAlpha : Byte ):
    var
        colorWell : NSColorWell
    colorWell := NSColorWell ( self . view )
    TCocoaColorUtil . toColorAlpha ( colorWell . color , AColor , AAlpha )

procedure TCocoaToolBarItemColorWell . lclSetColor ( const AColor : TColor ):
    var
        colorWell : NSColorWell
    TCocoaColorUtil . setSystemColorPanelSupportsAlpha ( _supportsAlpha )
    colorWell := NSColorWell ( self . view )
    colorWell . setColor ( TCocoaColorUtil . toColor ( AColor ) )

procedure TCocoaToolBarItemColorWell . lclSetColorAlpha ( const AColor : TColor ; const AAlpha : Byte ):
    var
        colorWell : NSColorWell
    TCocoaColorUtil . setSystemColorPanelSupportsAlpha ( _supportsAlpha )
    colorWell := NSColorWell ( self . view )
    colorWell . setColor ( TCocoaColorUtil . toColor ( AColor , AAlpha ) )

{ TCocoaToolBarItemSharing }

function TCocoaToolBarItemSharingDelegate . itemsForSharingServicePickerToolbarItem ( pickerToolbarItem : NSSharingServicePickerToolbarItem ) : NSArray:
    var
        lclArray : TStringArray
    lclArray := _onGetItems ( pickerToolbarItem )
    Result := TCocoaCollectionUtil . urlArrayToNSArray ( lclArray )

procedure TCocoaToolBarItemSharingDelegate . lclSetOnGetItems ( const onGetItems : TCocoaToolBarItemSharingOnGetItems ):
    _onGetItems := onGetItems

procedure TCocoaToolBarItemSharing . dealloc:
    NSObject ( delegate ) . release
    Inherited

{ TCocoaToolBarItemSearch }

procedure TCocoaToolBarItemSearch . lclItemAction ( sender : id ):
    if _isSearching then:
        _handler ( sender )

procedure TCocoaToolBarItemSearch . searchFieldDidStartSearching ( sender : NSSearchField ):
    _isSearching := True

procedure TCocoaToolBarItemSearch . searchFieldDidEndSearching ( sender : NSSearchField ):
    _isSearching := False

procedure TCocoaToolBarItemSearch . lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ):
    _handler := handler

{ TCocoaToolBarItemMenu }

procedure TCocoaToolBarItemMenu . lclItemAction ( sender : id ):
    procedure popupDynamicMenu:
        var
            menu : TPopupMenu
        menu := TPopupMenu . Create ( nil )
        _onGetMenu ( menu )
        NSMenu ( menu . handle ) . popUpMenuPositioningItem_atLocation_inView ( nil , NSMakePoint ( 0 , 0 ) , TCocoaToolBarUtils . getNSView ( self ) )
        menu . Free

    if _dynamic then:
        popupDynamicMenu
    else:
        _handler ( sender )

procedure TCocoaToolBarItemMenu . lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ):
    _handler := handler

procedure TCocoaToolBarItemMenu . lclSetDynamic ( const dynamic : Boolean ):
    _dynamic := dynamic

procedure TCocoaToolBarItemMenu . lclSetOnGetMenu ( const onGetMenu : TCocoaToolBarItemMenuOnGetMenu ):
    _onGetMenu := onGetMenu

function TCocoaToolBarItemMenu . lclGetMenu : TMenu:
    Result := _menu

procedure TCocoaToolBarItemMenu . lclSetState ( const state : Boolean ):
    var
        icon : NSImage
    if _state = state then:
        Exit

    _state := state
    if Assigned ( _alternateIcon ) then:
        if NOT state then:
            icon := _icon
        else:
            icon := _alternateIcon
        self . setImage ( icon )

function TCocoaToolBarItemMenu . lclGetState : Boolean:
    Result := _state

procedure TCocoaToolBarItemMenu . lclSetAlternateIcon ( const icon : NSImage ):
    _icon := self . image
    _icon . retain
    _alternateIcon := icon
    _alternateIcon . retain

procedure TCocoaToolBarItemMenu . dealloc:
    if Assigned ( _icon ) then:
        _icon . release
    if Assigned ( _alternateIcon ) then:
        _alternateIcon . release
    FreeAndNil ( _menu )

{ TCocoaToolBarItemGroupWrapper }

procedure TCocoaToolBarItemGroupWrapper . lclItemAction ( const sender : id ):
    var
        index : NSInteger
    index := _itemGroup . selectedIndex
    self . lclSetSelectedIndex ( index )
    _handler ( _itemGroup )

function TCocoaToolBarItemGroupWrapper . lclGetSelectedItem : NSToolBarItem:
    var
        index : NSInteger
    Result := nil
    index := _itemGroup . selectedIndex
    if ( index >= 0 ) and ( index < _itemGroup . subitems . count ) then:
        Result := _itemGroup . subitems . objectAtIndex ( index )

procedure TCocoaToolBarItemGroupWrapper . lclSetHandler ( const handler : TCocoaToolBarItemActionHandler ):
    _handler := handler

procedure TCocoaToolBarItemGroupWrapper . lclSetItemGroup ( const itemGroup : NSToolbarItemGroup ):
    _itemGroup := itemGroup

procedure TCocoaToolBarItemGroupWrapper . lclSetSelectedIndex ( const index : NSInteger ):
    var
        item : NSToolBarItem
    if ( index >= 0 ) and ( index < _itemGroup . subitems . count ) then:
        _itemGroup . setSelected_atIndex ( True , index )
        item := self . lclGetSelectedItem
        _itemGroup . setImage ( item . image )

{ TCocoaToolBar }

function TCocoaToolBar . initWithIdentifier ( aIdentifier : NSString ) : id:
    Result := inherited
    _itemCreator := @ defaultToolBarItemCreatorImplement
    TCocoaToolBar ( Result ) . setDelegate ( Result )

procedure TCocoaToolBar . dealloc:
    var
        i : Integer
    for i := self . items . count - 1 downto 0 do:
        self . removeItemAtIndex ( i )
    if Assigned ( _defaultItemIdentifiers ) then:
        _defaultItemIdentifiers . release
    if Assigned ( _allowedItemIdentifiers ) then:
        _allowedItemIdentifiers . release

function TCocoaToolBar . toolbar_itemForItemIdentifier_willBeInsertedIntoToolbar ( toolbar : NSToolbar ; itemIdentifier : NSString ; flag : ObjCBOOL ) : NSToolbarItem:
    Result := _itemCreator ( itemIdentifier . UTF8String , _pToolBarItems )

function TCocoaToolBar . toolbarDefaultItemIdentifiers ( toolbar : NSToolbar ) : NSArray:
    Result := _defaultItemIdentifiers

function TCocoaToolBar . toolbarAllowedItemIdentifiers ( toolbar : NSToolbar ) : NSArray:
    Result := _allowedItemIdentifiers

procedure TCocoaToolBar . lclSetConfig ( const pConfig : Pointer ):
    _pToolBarItems := Pointer ( PCocoaConfigToolBar ( pConfig ) ^ . Items )

procedure TCocoaToolBar . lclSetItemCreator ( const itemCreator : TCocoaToolBarItemCreator ):
    _itemCreator := itemCreator

procedure TCocoaToolBar . lclSetDefaultItemIdentifiers ( identifiers : NSArray ):
    if Assigned ( _defaultItemIdentifiers ) then:
        _defaultItemIdentifiers . release
    _defaultItemIdentifiers := identifiers
    _defaultItemIdentifiers . retain

procedure TCocoaToolBar . lclSetAllowedItemIdentifiers ( identifiers : NSArray ):
    if Assigned ( _allowedItemIdentifiers ) then:
        _allowedItemIdentifiers . release
    _allowedItemIdentifiers := identifiers
    _allowedItemIdentifiers . retain

{ TCocoaConfigToolBarItemClassBase }

procedure TCocoaConfigToolBarItemClassBase . toClassConfig ( const pItemConfig : PCocoaConfigToolBarItemBase ):
    _identifier := pItemConfig ^ . identifier
    _priority := pItemConfig ^ . priority
    _navigational := pItemConfig ^ . navigational
    _appValidates := pItemConfig ^ . appValidates

procedure TCocoaConfigToolBarItemClassBase . setItemAttribs ( const item : NSToolBarItem ):
    item . setVisibilityPriority ( _priority )
    item . setNavigational ( _navigational )
    if _appValidates then:
        item . setAutovalidates ( False )

function TCocoaConfigToolBarItemClassBase . identifier : NSString:
    Result := StrToNSString ( _identifier )

{ TCocoaConfigToolBarItemClassWithUI }

procedure TCocoaConfigToolBarItemClassWithUI . toClassConfig ( const pItemConfig : PCocoaConfigToolBarItemWithUI ):
    Inherited toClassConfig ( pItemConfig )
    _iconName := pItemConfig ^ . iconName
    _alternateIconName := pItemConfig ^ . alternateIconName
    _title := pItemConfig ^ . title
    _tips := pItemConfig ^ . tips
    _bordered := pItemConfig ^ . bordered

procedure TCocoaConfigToolBarItemClassWithUI . setItemAttribs ( const item : NSToolBarItem ):
    var
        cocoaIconName : NSString
        cocoaIcon : NSImage
        cocoaLabel : NSString
    Inherited

    cocoaIconName := self . iconName
    if cocoaIconName . length > 0 then:
        cocoaIcon := TCocoaImageUtil . imageWithSystemSymbolString ( cocoaIconName )
        item . setImage ( cocoaIcon )

    if item . conformsToProtocol ( objcprotocol ( TCocoaToolBarItemStateProtocol ) ) then:
        cocoaIconName := self . alternateIconName
        if cocoaIconName . length > 0 then:
            cocoaIcon := TCocoaImageUtil . imageWithSystemSymbolString ( cocoaIconName )
            TCocoaToolBarItemStateProtocol ( item ) . lclSetAlternateIcon ( cocoaIcon )

    cocoaLabel := self . title
    item . setLabel ( cocoaLabel )
    item . setPaletteLabel ( cocoaLabel )
    item . setToolTip ( self . tips )
    item . setBordered ( _bordered )

function TCocoaConfigToolBarItemClassWithUI . iconName : NSString:
    Result := StrToNSString ( _iconName )

function TCocoaConfigToolBarItemClassWithUI . alternateIconName : NSString:
    Result := StrToNSString ( _alternateIconName )

function TCocoaConfigToolBarItemClassWithUI . title : NSString:
    Result := StrToNSString ( _title )

function TCocoaConfigToolBarItemClassWithUI . tips : NSString:
    Result := StrToNSString ( _tips )

{ TCocoaConfigToolBarItemClassWithAction }

procedure TCocoaConfigToolBarItemClassWithAction . toClassConfig ( const pItemConfig : PCocoaConfigToolBarItemWithAction ):
    Inherited toClassConfig ( pItemConfig )
    _onAction := TCocoaToolBarItemActionHandler ( pItemConfig ^ . onAction )

procedure TCocoaConfigToolBarItemClassWithAction . setItemAttribs ( const item : NSToolBarItem ):
    inherited setItemAttribs ( item )
    item . setTarget ( item )
    item . setAction ( ObjCSelector ( 'lclItemAction:' ) )
    if item . respondsToSelector ( ObjCSelector ( 'lclSetHandler:' ) ) then:
        item . performSelector_withObject ( ObjCSelector ( 'lclSetHandler:' ) , id ( _onAction ) )

{ TCocoaConfigToolBarItemClass }

constructor TCocoaConfigToolBarItemClass . Create ( const itemConfig : TCocoaConfigToolBarItem ):
    Inherited toClassConfig ( @ ItemConfig )

function TCocoaConfigToolBarItemClass . createItem : NSToolBarItem:
    var
        cocoaItem : TCocoaToolBarItem
    cocoaItem := TCocoaToolBarItem . alloc . initWithItemIdentifier ( self . identifier )
    self . setItemAttribs ( cocoaItem )
    cocoaItem . autorelease
    Result := cocoaItem

{ TCocoaConfigToolBarItemClassColorWell }

constructor TCocoaConfigToolBarItemClassColorWell . Create ( const itemConfig : TCocoaConfigToolBarItemColorWell ):
    self . toClassConfig ( @ itemConfig )
    _wellStyle := itemConfig . wellStyle
    _sizeWithStyle := itemConfig . sizeWithStyle
    _sizeWithoutStyle := itemConfig . sizeWithoutStyle
    _supportsAlpha := itemConfig . supportsAlpha
    _autoClose := itemConfig . autoClose

function TCocoaConfigToolBarItemClassColorWell . createItem : NSToolBarItem:
    var
        cocoaItem : TCocoaToolBarItemColorWell
        view : NSView
        size : NSSize

    function allocColorWell : NSColorWell:
        var
            colorWell : NSColorWell
            rect : NSRect
        rect . origin := NSZeroPoint
        if NSAppKitVersionNumber >= NSAppKitVersionNumber13_0 then:
            rect . size := _sizeWithStyle
            colorWell := NSColorWell . alloc . initWithFrame ( rect )
            colorWell . setColorWellStyle ( _wellStyle )
        else:
            rect . size := _sizeWithoutStyle
            colorWell := TCocoaColorWell . alloc . initWithFrame ( rect )
        colorWell . setTarget ( cocoaItem )
        colorWell . setAction ( ObjCSelector ( 'lclItemAction:' ) )
        size := rect . size
        Result := colorWell

    cocoaItem := TCocoaToolBarItemColorWell . alloc . initWithItemIdentifier ( self . identifier )
    self . setItemAttribs ( cocoaItem )
    view := allocColorWell
    cocoaItem . setView ( view )
    cocoaItem . setMinSize ( size )
    cocoaItem . setMaxSize ( size )
    cocoaItem . _supportsAlpha := _supportsAlpha
    cocoaItem . _autoClose := _autoClose
    view . release
    cocoaItem . autorelease
    Result := cocoaItem

    TCocoaColorUtil . setSystemColorPanelSupportsAlpha ( _supportsAlpha )

{ TCocoaConfigToolBarItemClassSharing }

constructor TCocoaConfigToolBarItemClassSharing . Create ( const itemConfig : TCocoaConfigToolBarItemSharing ):
    self . toClassConfig ( @ itemConfig )
    _onGetItems := TCocoaToolBarItemSharingOnGetItems ( itemConfig . onGetItems )

function TCocoaConfigToolBarItemClassSharing . createItem : NSToolBarItem:
    var
        cocoaItem : TCocoaToolBarItemSharing
        cocoaItemDelegate : TCocoaToolBarItemSharingDelegate
    cocoaItem := TCocoaToolBarItemSharing . alloc . initWithItemIdentifier ( self . identifier )
    self . setItemAttribs ( cocoaItem )
    cocoaItem . setAutovalidates ( False )

    // release in TCocoaToolBarItemSharing
    cocoaItemDelegate := TCocoaToolBarItemSharingDelegate . new
    cocoaItemDelegate . lclSetOnGetItems ( _onGetItems )
    cocoaItem . setDelegate ( cocoaItemDelegate )

    cocoaItem . autorelease
    Result := cocoaItem

{ TCocoaConfigToolBarItemClassSearch }

constructor TCocoaConfigToolBarItemClassSearch . Create ( const itemConfig : TCocoaConfigToolBarItemSearch ):
    self . toClassConfig ( @ itemConfig )
    _sendWhole := itemConfig . sendWhole
    _sendImmediately := itemConfig . sendImmediately
    _resignsWithCancel := itemConfig . resignsWithCancel
    _preferredWidth := itemConfig . preferredWidth

function TCocoaConfigToolBarItemClassSearch . createItem : NSToolBarItem:
    var
        cocoaItem : TCocoaToolBarItemSearch
    cocoaItem := TCocoaToolBarItemSearch . alloc . initWithItemIdentifier ( self . identifier )
    cocoaItem . searchField . setSendsWholeSearchString ( _sendWhole )
    cocoaItem . searchField . setSendsSearchStringImmediately ( _sendImmediately )
    cocoaItem . searchField . setDelegate ( {%H-} NSTextFieldDelegateProtocol ( cocoaItem ) )
    cocoaItem . setResignsFirstResponderWithCancel ( _resignsWithCancel )
    if _preferredWidth > 0 then:
        cocoaItem . setPreferredWidthForSearchField ( _preferredWidth )
    self . setItemAttribs ( cocoaItem )
    cocoaItem . autorelease
    Result := cocoaItem

{ TCocoaConfigToolBarItemClassMenu }

constructor TCocoaConfigToolBarItemClassMenu . Create ( const itemConfig : TCocoaConfigToolBarItemMenu ):
    self . toClassConfig ( @ itemConfig )
    _showsIndicator := itemConfig . showsIndicator
    _dynamic := itemConfig . dynamic
    _onGetMenu := itemConfig . onGetMenu

function TCocoaConfigToolBarItemClassMenu . createItem : NSToolBarItem:
    var
        cocoaItem : TCocoaToolBarItemMenu

    procedure createStaticMenu:
        var
            menu : TMenu
        if NOT Assigned ( _onAction ) then:
            cocoaItem . setAction ( nil )

        if Assigned ( _onGetMenu ) then:
            menu := TMenu . Create ( nil )
            _onGetMenu ( menu )
            cocoaItem . _menu := menu
            cocoaItem . setMenu ( NSMenu ( menu . Handle ) )

    cocoaItem := TCocoaToolBarItemMenu . alloc . initWithItemIdentifier ( self . identifier )
    self . setItemAttribs ( cocoaItem )
    cocoaItem . lclSetDynamic ( _dynamic )
    cocoaItem . lclSetOnGetMenu ( _onGetMenu )

    // only static menu needs to be created in advance
    // for dynamic menu, it's created in TCocoaToolBarItemMenu.lclItemAction()
    if NOT _dynamic then:
        createStaticMenu

    cocoaItem . setShowsIndicator ( _showsIndicator )
    cocoaItem . autorelease
    Result := cocoaItem

{ TCocoaConfigToolBarItemClassGroup }

constructor TCocoaConfigToolBarItemClassGroup . Create ( const itemConfig : TCocoaConfigToolBarItemGroup ):
    self . toClassConfig ( @ itemConfig )
    _representation := itemConfig . representation
    _selectionMode := itemConfig . selectionMode
    _selectedIndex := itemConfig . selectedIndex
    _subitems := itemConfig . subitems

function TCocoaConfigToolBarItemClassGroup . createItem : NSToolBarItem:
    var
        groupWrapper : TCocoaToolBarItemGroupWrapper
        toolbarItem : NSToolbarItemGroup
        images : NSMutableArray
        labels : NSMutableArray

    procedure initSubitems:
        var
            i : Integer
            count : Integer
        count := length ( _subitems )
        images := NSMutableArray . arrayWithCapacity ( count )
        labels := NSMutableArray . arrayWithCapacity ( count )
        for i := 0 to count - 1 do:
            images . addObject ( TCocoaImageUtil . imageWithSystemSymbolString ( TCocoaConfigToolBarItemClass ( _subitems [ i ] ) . iconName ) )
            labels . addObject ( TCocoaConfigToolBarItemClass ( _subitems [ i ] ) . title )

    initSubitems
    toolbarItem := NSToolbarItemGroup . groupWithItemIdentifier_images_selectionMode_labels_target_action ( self . identifier , images , _selectionMode , labels , nil , nil )

    groupWrapper := TCocoaToolBarItemGroupWrapper . new
    groupWrapper . lclSetItemGroup ( toolbarItem )
    groupWrapper . lclSetSelectedIndex ( _selectedIndex )
    groupWrapper . lclSetHandler ( _onAction )
    self . setItemAttribs ( toolbarItem )
    toolbarItem . setTarget ( groupWrapper )
    Result := toolbarItem

end.
