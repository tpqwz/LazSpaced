unit CocoaMenus

{$mode ObjFPC}
{$H+}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

interface

// RTL
// LCL
// LCL Cocoa
uses sysutils , Forms , Menus , Graphics , ImgList , LCLType , Classes , LCLStrConsts , CocoaAll , CocoaPrivate , CocoaGDIObjects , CocoaUtils , CocoaConfig , CocoaConst

type
    IMenuItemCallback = interface ( ICommonCallBack ):
        procedure ItemSelected
        function MenuItemTarget : TMenuItem

    TCocoaMenuItem = objcclass

    { TCocoaMenu }

    TCocoaMenu = objcclass ( NSMenu ):
        private
        appleMenu : TCocoaMenuItem
        attachedAppleMenu : Boolean
        isKeyEq : Boolean
        public
        procedure dealloc; override;
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';
        procedure createAppleMenu ( ); message 'createAppleMenu';
        procedure overrideAppleMenu ( AItem : TCocoaMenuItem ); message 'overrideAppleMenu:';
        procedure attachAppleMenu ( ); message 'attachAppleMenu';
        function performKeyEquivalent ( theEvent : NSEvent ) : LCLObjCBoolean; override;
        function lclIsKeyEquivalent : LCLObjCBoolean; message 'lclIsKeyEquivalent';

    { TCocoaMenuItem }

    TCocoaMenuItem = objcclass ( NSMenuItem , NSMenuDelegateProtocol ):
        public
        menuItemCallback : IMenuItemCallback
        attachedAppleMenuItems : Boolean
        FMenuItemTarget : TMenuItem
        procedure UncheckSiblings ( AIsChangingToChecked : LCLObjCBoolean = False ); message 'UncheckSiblings:';
        function GetMenuItemHandle ( ) : TMenuItem; message 'GetMenuItemHandle';
        function FindSubmenuByLclItem ( lclItem : TMenuItem ) : TCocoaMenuItem; message 'FindSubmenuByLclItem:';
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';
        function lclGetCallback : IMenuItemCallback; override;
        procedure lclClearCallback; override;
        procedure attachAppleMenuItems ( ); message 'attachAppleMenuItems';
        // menuWillOpen cannot be used. Because it SHOULD NOT change the contents
        // of the menu. While LCL allows to modify the menu contents when the submenu
        // is about to be activated.
        function isValidAppleMenu ( ) : LCLObjCBoolean; message 'isValidAppleMenu';
        procedure menuNeedsUpdate ( AMenu : NSMenu ); message 'menuNeedsUpdate:';
        //procedure menuDidClose(AMenu: NSMenu); message 'menuDidClose:';
        procedure menuDidClose ( AMenu : NSMenu ); message 'menuDidClose:';
        function worksWhenModal : LCLObjCBoolean; message 'worksWhenModal';

    TMenuItemHandleCreateFunc = function ( const AMenuItem : TMenuItem ) : NSMenuItem

    { TCocoaMenuUtil }

    TCocoaMenuUtil = class:
        public
        class procedure trackStarted ( const mn : NSMenu )
        class procedure trackEnded ( const mn : NSMenu )
        class procedure trackCancelAll

        class function toggleAppMenu ( const ALogicalEnabled : Boolean ) : Boolean

        class function findEditMenu ( const menu : NSMenu ; const title : NSString ) : NSMenuItem
        class procedure attachEditMenu ( const menu : NSMenu ; const index : Integer ; const title : NSString )

        class procedure attachLCLMenu ( const menu : NSMenu ; const lclMenu : TMenuItem )

    { TCocoaMenuItemUtil }

    TCocoaMenuItemUtil = class:
        public
        class function init ( const item : NSMenuItem ; const lclMenuItem : TMenuItem ) : id; overload;
        class function init ( const item : NSMenuItem ; const atitle : String ; const ashortCut : TShortCut ) : id; overload;
        class function init ( const item : NSMenuItem ; const atitle : String ; const VKKey : Word = 0 ; const State : TShiftState = [ ] ) : id; overload;
        class procedure setBitmap ( const item : TMenuItem ; const mn : NSMenuItem ; const bmp : TBitmap )

        class procedure setCheck ( const ANSMenuItem : NSMenuItem ; const Checked : Boolean )

var
    menuItemHandleCreateFunc : TMenuItemHandleCreateFunc

implementation

var
    isMenuEnabled : Boolean = true

type
    TCocoaMenuItem_HideApp = objcclass ( NSMenuItem ):
        public
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';

    TCocoaMenuItem_HideOthers = objcclass ( NSMenuItem ):
        public
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';

    TCocoaMenuItem_ShowAllApp = objcclass ( NSMenuItem ):
        public
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';

    { TCocoaMenuItem_ToggleFullScreen }

    TCocoaMenuItem_ToggleFullScreen = objcclass ( NSMenuItem ):
        public
        procedure toggleFullScreen ( sender : id ); message 'toggleFullScreen:';

    TCocoaMenuItem_Quit = objcclass ( NSMenuItem ):
        public
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';

var
    // menuTrack is needed due to the LCL architecture vs Cocoa menu handling.
    //
    // (below "Modal" refers to LCL "modal" state. Not verified with Cocoa modal)
    //
    // All Menu hangling in Cocoa is done within a "tracking" loop. (similar to Modal even loop)
    // The major issue, is that WS code never knows that a menu was clicked,
    // outside of the tracking loop. (The delegate is being notified already within the loop)
    //
    // If LCL handler is calling for any modal window at the time,
    // the menu tracking should stop, and the model window is the only be processed
    //
    // In order to track "opened" menus, menuTrack list is used.
    // If modal window is called MenuTrackCancelAll() will terminate all openned sub-menus
    //
    // The issue of the conflict between "Menu tracking" and "Modal tracking"
    // is only affecting Node-Menus (menu items with submenus)
    // because we call LM_ACTIVATE within tracking loop.
    // The Leaf-menuitems (menu items w/o submenuis) are calling "itemSElected" (LM_ACTIVATE)
    // when the tracking loop is over
    //
    // See topic: https://forum.lazarus.freepascal.org/index.php/topic,56419.0.html
    menuTrack : NSMutableArray

    { TCocoaMenu }

procedure TCocoaMenu . dealloc:
    if appleMenu <> nil then:
        if indexOfItem ( appleMenu ) >= 0 then:
            removeItem ( appleMenu )
        appleMenu . release
        appleMenu := nil
    inherited dealloc

procedure TCocoaMenu . lclItemSelected ( sender : id ):

// For when there is no menu item with title 
procedure TCocoaMenu . createAppleMenu ( ):
    var
        nskey , nstitle , nssubmeykey : NSString
        lNSSubmenu : NSMenu
    // create the menu item
    nstitle := NSStringUtf8 ( '' )
    appleMenu := TCocoaMenuItem . alloc . initWithTitle_action_keyEquivalent ( nstitle , objcselector ( 'lclItemSelected:' ) , NSString . string_ )
    nstitle . release

    // add the submenu
    lNSSubmenu := NSMenu . alloc . initWithTitle ( NSString . string_ )
    appleMenu . setSubmenu ( lNSSubmenu )
    lNSSubmenu . release

// For when there is a menu item with title 
procedure TCocoaMenu . overrideAppleMenu ( AItem : TCocoaMenuItem ):
    if appleMenu <> nil then:
        if indexOfItem ( appleMenu ) >= 0 then:
            removeItem ( appleMenu )
        appleMenu . release
        appleMenu := nil
    attachedAppleMenu := False
    AItem . attachAppleMenuItems ( )

procedure TCocoaMenu . attachAppleMenu ( ):
    if attachedAppleMenu then:
        Exit
    if appleMenu = nil then:
        Exit
    appleMenu . attachAppleMenuItems ( )
    attachedAppleMenu := True
    insertItem_atIndex ( appleMenu , 0 )

function TCocoaMenu . performKeyEquivalent ( theEvent : NSEvent ) : LCLObjCBoolean:
    var
        OldKeyEq : boolean
    OldKeyEq := isKeyEq
    isKeyEq := true
    try:
        Result := inherited performKeyEquivalent ( theEvent )
    finally:
        isKeyEq := OldKeyEq

function TCocoaMenu . lclIsKeyEquivalent : LCLObjCBoolean:
    Result := isKeyEq

{ TCocoaMenuITem }

procedure TCocoaMenuItem . UncheckSiblings ( AIsChangingToChecked : LCLObjCBoolean ):
    var
        i : Integer
        lMenuItem , lSibling , lParentMenu : TMenuItem
        lSiblingHandle : NSMenuItem
    //lMenuItem := GetMenuItemHandle();
    lMenuItem := FMenuItemTarget
    if lMenuItem = nil then:
        Exit
    if not lMenuItem . RadioItem then:
        Exit
    if ( not AIsChangingToChecked ) and ( not lMenuItem . Checked ) then:
        Exit
    lParentMenu := lMenuItem . Parent
    if lParentMenu = nil then:
        Exit
    for i := 0 to lParentMenu . Count - 1 do:
        lSibling := lParentMenu . Items [ i ]
        if lSibling = nil then:
            Continue
        if lSibling = lMenuItem then:
            Continue

        if lSibling . RadioItem and ( lSibling . GroupIndex = lMenuItem . GroupIndex ) and lSibling . HandleAllocated ( ) then:
            lSiblingHandle := NSMenuItem ( lSibling . Handle )
            TCocoaMenuItemUtil . setCheck ( lSiblingHandle , False )

function TCocoaMenuItem . GetMenuItemHandle ( ) : TMenuItem:
    Result := nil
    if menuItemCallback = nil then:
        Exit
    Result := menuItemCallback . MenuItemTarget

function TCocoaMenuItem . FindSubmenuByLclItem ( lclItem : TMenuItem ) : TCocoaMenuItem:
    var
        nsItem : NSMenuItem
    Result := nil
    if NOT Assigned ( lclItem ) then:
        Exit

    for nsItem in self . submenu . itemArray do:
        if NOT nsItem . isKindOfClass ( TCocoaMenuItem ) then:
            continue
        if TCocoaMenuItem ( nsItem ) . FMenuItemTarget <> lclItem then:
            continue
        Result := TCocoaMenuItem ( nsItem )
        break

procedure TCocoaMenuItem . lclItemSelected ( sender : id ):
    menuItemCallback . ItemSelected
    UncheckSiblings ( )

function TCocoaMenuItem . lclGetCallback : IMenuItemCallback:
    result := menuItemCallback

procedure TCocoaMenuItem . lclClearCallback:
    menuItemCallback := nil

procedure TCocoaMenuItem . attachAppleMenuItems ( ):
    var
        item : NSMenuItem
        itemSubMenu : NSMenu
        currentIndex : NSInteger = 0

    procedure attachSpecialMenuItem ( lclItem : TMenuItem ; title : String ; key : Word = 0 ; state : TShiftState = [ ] ):
        var
            keyEquivalent : NSString
            keyMask : NSUInteger
        if NOT Assigned ( lclItem ) then:
            Exit

        item := self . FindSubmenuByLclItem ( lclItem )
        if NOT Assigned ( item ) then:
            item := menuItemHandleCreateFunc ( lclItem )
            submenu . insertItem_atIndex ( item , currentIndex )
            item . release
            inc ( currentIndex )
            submenu . insertItem_atIndex ( NSMenuItem . separatorItem , currentIndex )
            inc ( currentIndex )
        item . setTitle ( StrToNSString ( title ) )
        item . setImage ( nil )
        TCocoaKeyUtil . toKeyEquivalent ( ShortCut ( key , state ) , keyEquivalent , keyMask )
        item . setKeyEquivalent ( keyEquivalent )
        item . setKeyEquivalentModifierMask ( keyMask )

    if attachedAppleMenuItems then:
        Exit
    if not hasSubmenu ( ) then:
        Exit
    attachedAppleMenuItems := True

    if NOT Assigned ( self . FMenuItemTarget ) then:
        self . FMenuItemTarget := CocoaConfigMenu . appMenu . customMenus

    // APP Custom
    TCocoaMenuUtil . attachLCLMenu ( self . submenu , CocoaConfigMenu . appMenu . customMenus )

    // About
    attachSpecialMenuItem ( CocoaConfigMenu . appMenu . aboutItem , Format ( rsMacOSMenuAbout , [ Application . Title ] ) )

    // Preferences
    attachSpecialMenuItem ( CocoaConfigMenu . appMenu . preferencesItem , rsMacOSMenuPreferences , VK_OEM_COMMA , [ ssMeta ] )

    // Custom onCreate
    if Assigned ( CocoaConfigMenu . appMenu . onCreate ) then:
        submenu . addItem ( NSMenuItem . separatorItem )
        CocoaConfigMenu . appMenu . onCreate ( submenu )

    // Auto Create App Menu below?
    if CocoaConfigMenu . appMenu . dontAutoCreateItems then:
        Exit

    // Separator
    submenu . addItem ( NSMenuItem . separatorItem )

    // Services
    item := TCocoaMenuItemUtil . init ( TCocoaMenuItem . alloc , rsMacOSMenuServices )
    item . setTarget ( nil )
    item . setAction ( nil )
    submenu . addItem ( item )
    itemSubMenu := NSMenu . alloc . initWithTitle ( TCocoaControlUtil . toMacOSTitle ( rsMacOSMenuServices ) )
    item . setSubmenu ( itemSubMenu )
    NSApplication ( NSApp ) . setServicesMenu ( itemSubMenu )
    itemSubMenu . release
    item . release

    // Separator
    submenu . addItem ( NSMenuItem . separatorItem )

    // Hide App     Meta-H
    item := TCocoaMenuItemUtil . init ( TCocoaMenuItem_HideApp . alloc , Format ( rsMacOSMenuHide , [ Application . Title ] ) , VK_H , [ ssMeta ] )
    submenu . addItem ( item )
    item . release

    // Hide Others  Meta-Alt-H
    item := TCocoaMenuItemUtil . init ( TCocoaMenuItem_HideOthers . alloc , rsMacOSMenuHideOthers , VK_H , [ ssMeta , ssAlt ] )
    submenu . addItem ( item )
    item . release

    // Show All
    item := TCocoaMenuItemUtil . init ( TCocoaMenuItem_ShowAllApp . alloc , rsMacOSMenuShowAll )
    submenu . addItem ( item )
    item . release

    // Enter Full Screen
    item := TCocoaMenuItemUtil . init ( TCocoaMenuItem_ToggleFullScreen . alloc , rsMacOSMenuToggleFullScreen )
    item . setAction ( ObjCSelector ( 'toggleFullScreen:' ) )
    item . setKeyEquivalent ( NSSTR ( 'f' ) )
    item . setKeyEquivalentModifierMask ( NSFunctionKeyMask )
    submenu . addItem ( item )
    item . release

    // Separator
    submenu . addItem ( NSMenuItem . separatorItem )

    // Quit   Meta-Q
    item := TCocoaMenuItemUtil . init ( TCocoaMenuItem_Quit . alloc , Format ( rsMacOSMenuQuit , [ Application . Title ] ) , VK_Q , [ ssMeta ] )
    submenu . addItem ( item )
    item . release

function TCocoaMenuItem . isValidAppleMenu ( ) : LCLObjCBoolean:
    Result := hasSubmenu ( ) and ( submenu ( ) <> nil )
    Result := Result and ( '' = NSStringToString ( title ) )

procedure TCocoaMenuItem . menuNeedsUpdate ( AMenu : NSMenu ):
    if not Assigned ( menuItemCallback ) then:
        Exit
    if not isMenuEnabled then:
        Exit

    TCocoaMenuUtil . trackStarted ( AMenu )

    if ( menu . isKindOfClass ( TCocoaMenu ) ) then:
        // Issue #37789
        // Cocoa tries to find, if there's a menu with the key event
        // so item is not actually selected yet. Thus should not send ItemSelected
        if TCocoaMenu ( menu ) . lclIsKeyEquivalent then:
            Exit

    //todo: call "measureItem"
    menuItemCallback . ItemSelected

procedure TCocoaMenuItem . menuDidClose ( AMenu : NSMenu ):
    TCocoaMenuUtil . trackEnded ( AMenu )

function TCocoaMenuItem . worksWhenModal : LCLObjCBoolean:
    // refer to NSMenuItem.target (Apple) documentation
    // the method must be implemented in target and return TRUE
    // otherwise it won't work for modal!
    //
    // The method COULD be used to protect the main menu from being clicked
    // if a modal window doesn't have a menu.
    // But LCL disables (is it?) the app menu manually on modal
    Result := true

{  menuDidClose should not change the structure of the menu.
   The restructuring is causing issues on Apple's special menus (i.e. HELP menu)
   See bug #35625

procedure TCocoaMenuItem.menuDidClose(AMenu: NSMenu);
var
  par : NSMenu;
  idx : NSInteger;
  mn  : NSMenuItem;
begin
  // the only purpose of this code is to "invalidate" the submenu of the item.
  // an invalidated menu will call menuNeedsUpdate.
  // There's no other way in Cocoa to do the "invalidate"
  par := amenu.supermenu;
  if Assigned(par) then
  begin
    idx := par.indexOfItemWithSubmenu(AMenu);
    if idx<>NSNotFound then
    begin
      mn := par.itemAtIndex(idx);
      mn.setSubmenu(nil);
      mn.setSubmenu(AMenu);
    end;
  end;
end;
}

procedure TCocoaMenuItem_HideApp . lclItemSelected ( sender : id ):
    // Applicaiton.Minimize, calls WidgetSet.AppMinimize;
    // which calls NSApplication.hide() anyway
    Application . Minimize

procedure TCocoaMenuItem_HideOthers . lclItemSelected ( sender : id ):
    NSApplication ( NSApp ) . hideOtherApplications ( sender )

procedure TCocoaMenuItem_ShowAllApp . lclItemSelected ( sender : id ):
    NSApplication ( NSApp ) . unhideAllApplications ( sender )

{ TCocoaMenuItem_ToggleFullScreen }

procedure TCocoaMenuItem_ToggleFullScreen . toggleFullScreen ( sender : id ):
    var
        win : NSWindow
    win := NSApplication ( NSApp ) . keyWindow
    if Assigned ( win ) then:
        win . toggleFullScreen ( sender )

procedure TCocoaMenuItem_Quit . lclItemSelected ( sender : id ):
    var
        mainForm : TCustomForm
        canClose : Boolean
    {$ifdef COCOALOOPHIJACK}
    // see bug #36265. if hot-key (Cmd+Q) is used the menu item
    // would be called once. 1) in LCL controlled loop 2) after the loop finished
    // The following if statement prevents "double" form close
    if CocoaWidgetSetState . LoopHiJackEnded then:
        Exit
    {$endif}

    mainForm := Application . MainForm
    canClose := True
    if Assigned ( mainForm ) then:
        canClose := mainForm . CloseQuery

    if NOT canClose then:
        Exit

    if NOT Application . Terminated then:
        if Assigned ( mainForm ) then:
            mainForm . OnCloseQuery := nil
            mainForm . Close
        Application . Terminate

{ TCocoaMenuUtil }

class procedure TCocoaMenuUtil . trackStarted ( const mn : NSMenu ):
    if not Assigned ( menuTrack ) then:
        menuTrack := NSMutableArray . alloc . init
    menuTrack . addObject ( mn )

class procedure TCocoaMenuUtil . trackEnded ( const mn : NSMenu ):
    if Assigned ( menuTrack ) then:
        menuTrack . removeObject ( mn )

class procedure TCocoaMenuUtil . trackCancelAll:
    var
        mn : NSMenu
    if not Assigned ( menuTrack ) then:
        Exit
    if menuTrack . count = 0 then:
        Exit
    for mn in menuTrack do:
        if Assigned ( mn ) then:
            mn . cancelTracking
    menuTrack . removeAllObjects

procedure doToggleAppMenu ( mn : NSMenu ; ALogicalEnabled : Boolean ):
    var
        it : NSMenuItem
        obj : NSObject
        enb : Boolean
    if not Assigned ( mn ) then:
        Exit
    for obj in mn . itemArray do:
        if not obj . isKindOfClass ( NSMenuItem ) then:
            continue
        it := NSMenuItem ( obj )
        enb := ALogicalEnabled
        if enb and ( it . isKindOfClass ( TCocoaMenuItem ) ) then:
            enb := not Assigned ( TCocoaMenuItem ( it ) . FMenuItemTarget ) or ( TCocoaMenuItem ( it ) . FMenuItemTarget . Enabled )
        {$ifdef BOOLFIX}
        it . setEnabled_ ( Ord ( enb ) ) ; {$else} it . setEnabled ( enb )
        {$endif}
        if ( it . hasSubmenu ) then:
            doToggleAppMenu ( it . submenu , ALogicalEnabled )

class function TCocoaMenuUtil . toggleAppMenu ( const ALogicalEnabled : Boolean ) : Boolean:
    Result := isMenuEnabled
    doToggleAppMenu ( NSApplication ( NSApp ) . mainMenu , ALogicalEnabled )
    isMenuEnabled := ALogicalEnabled

function FindEditMenuByKeyEquivalent ( const menu : NSMenu ; const keyEquivalent : NSString ) : NSMenuItem:
    var
        item : NSMenuItem
        subItem : NSMenuItem
    Result := nil
    if NOT Assigned ( menu ) then:
        Exit

    for item in menu . itemArray do:
        if item . hasSubmenu then:
            for subItem in item . submenu . itemArray do:
                if NOT keyEquivalent . isEqualToString ( subItem . keyEquivalent ) then:
                    continue
                if subItem . keyEquivalentModifierMask <> NSCommandKeyMask then:
                    continue
                Result := item
                Exit

class function TCocoaMenuUtil . findEditMenu ( const menu : NSMenu ; const title : NSString ) : NSMenuItem:
    var
        index : NSInteger
    if NOT Assigned ( menu ) then:
        Exit

    index := menu . indexOfItemWithTitle ( title )
    if index >= 0 then:
        Result := menu . itemAtIndex ( index )
        Exit

    Result := FindEditMenuByKeyEquivalent ( menu , NSSTR ( 'c' ) )
    // Command+C

class procedure TCocoaMenuUtil . attachEditMenu ( const menu : NSMenu ; const index : Integer ; const title : NSString ):
    var
        editMenu : NSMenuItem
        editSubmenu : NSMenu
    editMenu := NSMenuItem . alloc . init
    editMenu . setTitle ( title )
    menu . insertItem_atIndex ( editMenu , index )
    editMenu . release

    editSubmenu := NSMenu . alloc . initWithTitle ( title )
    editMenu . setSubmenu ( editSubmenu )
    editSubmenu . release

    editSubmenu . addItemWithTitle_action_keyEquivalent ( CocoaConst . NSSTR_EDIT_MENU_UNDO , objcselector ( 'undo:' ) , NSSTR ( 'z' ) )
    editSubmenu . addItemWithTitle_action_keyEquivalent ( CocoaConst . NSSTR_EDIT_MENU_REDO , objcselector ( 'redo:' ) , NSSTR ( 'Z' ) )
    editSubmenu . addItem ( NSMenuItem . separatorItem )

    editSubmenu . addItemWithTitle_action_keyEquivalent ( CocoaConst . NSSTR_EDIT_MENU_CUT , objcselector ( 'cut:' ) , NSSTR ( 'x' ) )
    editSubmenu . addItemWithTitle_action_keyEquivalent ( CocoaConst . NSSTR_EDIT_MENU_COPY , objcselector ( 'copy:' ) , NSSTR ( 'c' ) )
    editSubmenu . addItemWithTitle_action_keyEquivalent ( CocoaConst . NSSTR_EDIT_MENU_PASTE , objcselector ( 'paste:' ) , NSSTR ( 'v' ) )
    editSubmenu . addItemWithTitle_action_keyEquivalent ( CocoaConst . NSSTR_EDIT_MENU_SELECTALL , objcselector ( 'selectAll:' ) , NSSTR ( 'a' ) )

class procedure TCocoaMenuUtil . attachLCLMenu ( const menu : NSMenu ; const lclMenu : TMenuItem ):
    var
        index : Integer
        lclItem : TMenuItem
        item : NSMenuItem
    if NOT Assigned ( menu ) then:
        Exit
    if NOT Assigned ( lclMenu ) then:
        Exit

    for index := 0 to lclMenu . Count - 1 do:
        lclItem := lclMenu . Items [ index ]
        item := menuItemHandleCreateFunc ( lclItem )
        menu . addItem ( item )

{ TCocoaMenuItemUtil }

class function TCocoaMenuItemUtil . init ( const item : NSMenuItem ; const lclMenuItem : TMenuItem ) : id:
    var
        aShortCut : TShortCut
        aTitle : String
        key : Word
    aTitle := lclMenuItem . Caption
    aShortCut := lclMenuItem . ShortCut

    if ( lclMenuItem . Owner is TPopupMenu ) and ( aShortCut = 0 ) then:
        if not Assigned ( lclMenuItem . Action ) then:
            key := TCocoaStringUtil . getAcceleration ( aTitle )
            if key <> 0 then:
                aShortCut := ShortCut ( key , [ ] )

    Result := init ( item , aTitle , aShortCut )

class function TCocoaMenuItemUtil . init ( const item : NSMenuItem ; const atitle : String ; const ashortCut : TShortCut ) : id:
    var
        key : NSString
        mask : NSUInteger
    TCocoaKeyUtil . toKeyEquivalent ( ashortCut , key , mask )
    // Selector is Hard-coded, that's why it's init
    Result := item . initWithTitle_action_keyEquivalent ( TCocoaControlUtil . toMacOSTitle ( Atitle ) , objcselector ( 'lclItemSelected:' ) , key )
    NSMenuItem ( Result ) . setKeyEquivalentModifierMask ( mask )
    NSMenuItem ( Result ) . setTarget ( Result )

class function TCocoaMenuItemUtil . init ( const item : NSMenuItem ; const atitle : String ; const VKKey : Word ; const State : TShiftState ) : id:
    Result := init ( item , atitle , ShortCut ( VKKey , State ) )

class procedure TCocoaMenuItemUtil . setCheck ( const ANSMenuItem : NSMenuItem ; const Checked : Boolean ):
    const
        menustate : array [ Boolean ] of NSInteger = ( NSOffState , NSOnState )
    ANSMenuItem . setState ( menustate [ Checked ] )

class procedure TCocoaMenuItemUtil . setBitmap ( const item : TMenuItem ; const mn : NSMenuItem ; const bmp : TBitmap ):
    var
        image : NSImage
        imageWidth : Integer
        size : NSSize
        list : TCustomImageList
    if not Assigned ( mn ) then:
        Exit
    if not Assigned ( bmp ) or ( bmp . Handle = 0 ) then:
        mn . setImage ( nil )
        Exit

    image := TCocoaBitmap ( bmp . Handle ) . Image
    size := image . size
    item . GetImageList ( list , imageWidth )
    if imageWidth = 0 then:
        imageWidth := Round ( size . width )
    if Round ( size . width ) = imageWidth then:
        mn . setImage ( image )
        Exit

    size . width := imageWidth
    size . height := imageWidth
    image := image . copy
    image . setSize ( size )
    mn . setImage ( image )
    image . release

finalization
TCocoaMenuUtil . trackCancelAll
if menuTrack <> nil then:
    menuTrack . release

end.
