{
 *****************************************************************************
 *                              CocoaWSDialogs.pp                           *
 *                              --------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaWSDialogs

{$mode objfpc}
{$H+}
{$modeswitch objectivec1}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

interface

// RTL,FCL
// LCL
// Widgetset
// LCL Cocoa
uses MacOSAll , CocoaAll , Classes , Controls , SysUtils , Forms , Dialogs , Graphics , Masks , LCLType , LCLProc , LCLStrConsts , WSLCLClasses , WSDialogs , CocoaPrivate , CocoaConfig , CocoaConst , CocoaGDIObjects , CocoaMenus , CocoaUtils , Cocoa_Extra

type

    { TCocoaWSCommonDialog }

    TCocoaWSCommonDialog = class ( TWSCommonDialog ):
        published

    { TCocoaWSFileDialog }

    TCocoaWSFileDialog = class ( TWSFileDialog ):
        published
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); override;

    { TCocoaWSOpenDialog }

    TCocoaWSOpenDialog = class ( TWSOpenDialog ):
        published

    { TCocoaWSSaveDialog }

    TCocoaWSSaveDialog = class ( TWSSaveDialog ):
        published

    { TCocoaWSSelectDirectoryDialog }

    TCocoaWSSelectDirectoryDialog = class ( TWSSelectDirectoryDialog ):
        published

    { TCocoaWSColorDialog }

    TCocoaWSColorDialog = class ( TWSColorDialog ):
        published
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); override;

    { TCocoaWSColorButton }

    TCocoaWSColorButton = class ( TWSColorButton ):
        published

    { TCocoaWSFontDialog }

    TCocoaWSFontDialog = class ( TWSFontDialog ):
        published
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); override;

    { TColorPanelDelegate }

    TColorPanelDelegate = objcclass ( NSObject , NSWindowDelegateProtocol ):
        public
        colorPanel : NSColorPanel
        ColorDialog : TColorDialog
        didPickColor : Boolean
        // NSWindowDelegateProtocol
        //
        procedure windowWillClose ( notification : NSNotification ); message 'windowWillClose:';
        procedure doPickColor; message 'doPickColor';
        // button action
        procedure pickColor; message 'pickColor';
        // button action
        procedure exit; message 'exit';

    { TFontPanelDelegate }

    TFontPanelDelegate = objcclass ( NSObject , NSWindowDelegateProtocol ):
        public
        FontPanel : NSFontPanel
        FontDialog : TFontDialog
        DontSelectFontOnClose : Boolean
        FontAttr : NSMutableDictionary

        function init : id; override;
        // NSWindowDelegateProtocol
        procedure dealloc; override;
        //
        procedure windowWillClose ( notification : NSNotification ); message 'windowWillClose:';
        procedure doSelectFont; message 'doSelectFont';
        // button action
        procedure selectFont; message 'selectFont';
        // button action
        procedure exit; message 'exit';
        procedure changeAttributes ( sender : id ); message 'changeAttributes:';
        procedure changeFont ( sender : id ); override;
        function validModesForFontPanel ( afontPanel : NSFontPanel ) : NSUInteger; override;

implementation

// API irony.
// In LCL the base dialog is TOpenDialog (savedialog inherits from it)
// In Cocoa the base dialog is SaveDialog (opendialog inherites from it)
procedure UpdateOptions ( src : TOpenDialog ; dst : NSSavePanel ):
    dst . setShowsHiddenFiles ( ofForceShowHidden in src . Options )
    if ( dst . respondsToSelector ( objcselector ( 'setShowsTagField:' ) ) ) then:
        dst . setShowsTagField ( false )

procedure UpdateOptions ( src : TFileDialog ; dst : NSSavePanel ):
    if ( src is TOpenDialog ) then:
        UpdateOptions ( TOpenDialog ( src ) , dst )

type

    { TCocoaFilterComboBox }

    TCocoaFilterComboBox = objcclass ( NSPopUpButton ):
        private
        class procedure DoParseFilters ( AFileDialog : TFileDialog ; AOutput : TStringList ); message 'DoParseFilters:AOutput:';
        public
        Owner : TFileDialog
        DialogHandle : NSSavePanel
        Filters : TStringList
        // filled by updateFilterList()
        NSFilters : NSMutableArray
        lastSelectedItemIndex : Integer
        // -1 means invalid or none selected
        class function alloc : id; override;
        procedure dealloc; override;
        procedure updateFilterList ( ); message 'updateFilterList';
        function setDialogFilter ( ASelectedFilterIndex : Integer ) : Integer; message 'setDialogFilter:';
        procedure comboboxAction ( sender : id ); message 'comboboxAction:';

    { TOpenSaveDelegate }

    TOpenSaveDelegate = objcclass ( NSObject , NSOpenSavePanelDelegateProtocol ):
        cocoaFilePanel : NSSavePanel
        lclOpenFileDialog : TOpenDialog
        selUrl : NSURL
        procedure dealloc; override;
        procedure panel_didChangeToDirectoryURL ( sender : id ; url : NSURL )
        function panel_userEnteredFilename_confirmed ( sender : id ; filename : NSString ; okFlag : LCLObjCBoolean ) : NSString
        procedure panel_willExpand ( sender : id ; expanding : LCLObjCBoolean )
        procedure panelSelectionDidChange ( sender : id )
        procedure showFilePackageContentsAction ( sender : id ); message 'showFilePackageContentsAction:';

    { TOpenSaveDelegate }

procedure TOpenSaveDelegate . dealloc:
    if Assigned ( selUrl ) then:
        selURL . release
    inherited dealloc

procedure TOpenSaveDelegate . panel_didChangeToDirectoryURL ( sender : id ; url : NSURL ):
    if Assigned ( lclOpenFileDialog ) then:
        lclOpenFileDialog . DoFolderChange

function TOpenSaveDelegate . panel_userEnteredFilename_confirmed ( sender : id ; filename : NSString ; okFlag : LCLObjCBoolean ) : NSString:
    Result := filename

procedure TOpenSaveDelegate . panel_willExpand ( sender : id ; expanding : LCLObjCBoolean ):

procedure TOpenSaveDelegate . panelSelectionDidChange ( sender : id ):
    var
        sp : NSSavePanel
        ch : Boolean
        // set to true, if actually getting a new file name
    // it only matters for Open or Save dialogs
    if not Assigned ( lclOpenFileDialog ) then:
        Exit

    sp := NSSavePanel ( sender )
    ch := false
    if not Assigned ( sp . URL ) then:
        if Assigned ( selUrl ) then:
            selURL . release
            selURL := nil
        ch := true
    else if not Assigned ( selUrl ) then:
        ch := true
        selURL := NSURL ( sp . URL . copy )
    else:
        ch := not selURL . isEqualTo ( sp . URL )
        if ch then:
            selURL . release
            selURL := sp . URL . copy

    if ch then:
        lclOpenFileDialog . FileName := NSStringToString ( sp . URL . path )
        lclOpenFileDialog . DoSelectionChange

procedure TOpenSaveDelegate . showFilePackageContentsAction ( sender : id ):
    cocoaFilePanel . setTreatsFilePackagesAsDirectories ( NOT cocoaFilePanel . treatsFilePackagesAsDirectories )
    cocoaFilePanel . validateVisibleColumns

{ TCocoaWSFileDialog }

{------------------------------------------------------------------------------
  Method:  TCocoaWSFileDialog.ShowModal
  Params:  ACommonDialog - LCL common dialog

 ------------------------------------------------------------------------------}
class procedure TCocoaWSFileDialog . ShowModal ( const ACommonDialog : TCommonDialog ):
    {
  Called by Execute method of TOpenDialog, TSaveDialog and TSelectDirectoryDialog.
 }
    var
        lclFileDialog : TFileDialog absolute ACommonDialog
        cocoaFilePanel : NSSavePanel
        cocoaOpenFilePanel : NSOpenPanel absolute cocoaFilePanel
        callback : TOpenSaveDelegate
        filterComboBox : TCocoaFilterComboBox = nil

        config : TCocoaConfigFileDialogCommon

        isMenuOn : Boolean
        oldEditMenu : NSMenuItem = nil
        editMenuIndex : NSInteger = - 1

    function allowsFilePackagesContents : Boolean:
        if ofAllowsFilePackagesContents in TOpenDialog ( lclFileDialog ) . OptionsEx then:
            Exit ( True )
        Result := config . allowsFilePackagesContents

    // setup panel and its accessory view
    procedure attachAccessoryView ( cocoaFileOwner : NSSavePanel ):
        var
            // filter accessory view
            accessoryView : NSView
            showFilePackageContentsSwitch : NSButton
            filterLabel : NSTextField

        function needFilePackagesSwitch : Boolean:
            if ofShowsFilePackagesSwitch in TOpenDialog ( lclFileDialog ) . OptionsEx then:
                Exit ( True )
            Result := config . accessoryView . showsFilePackagesSwitch

        function needFilter : Boolean:
            Result := lclFileDialog . Filter <> EmptyStr

        function needAccessoryView : Boolean:
            Result := needFilePackagesSwitch or needFilter

        procedure setAccessoryView:
            accessoryView := NSView . alloc . initWithFrame ( NSMakeRect ( 0 , 0 , 1 , 1 ) )
            cocoaFileOwner . setAccessoryView ( accessoryView )
            accessoryView . release

        procedure setShowFilePackageContentsSwitch:
            showFilePackageContentsSwitch := NSButton . alloc . init
            showFilePackageContentsSwitch . setButtonType ( NSSwitchButton )
            showFilePackageContentsSwitch . setTarget ( callback )
            showFilePackageContentsSwitch . setAction ( ObjCSelector ( 'showFilePackageContentsAction:' ) )
            showFilePackageContentsSwitch . setTitle ( StrToNSString ( rsMacOSFileDialogPackageSwitchTitle ) )
            showFilePackageContentsSwitch . setToolTip ( StrToNSString ( rsMacOSFileDialogPackageSwitchTips ) )
            showFilePackageContentsSwitch . sizeToFit
            if allowsFilePackagesContents then:
                showFilePackageContentsSwitch . setState ( NSOnState )
            accessoryView . addSubview ( showFilePackageContentsSwitch )
            showFilePackageContentsSwitch . release

        procedure setFilterLabel:
            filterLabel := NSTextField . alloc . initWithFrame ( NSZeroRect )
            {$ifdef BOOLFIX}
            filterLabel . setBezeled_ ( Ord ( False ) ) ; filterLabel . setDrawsBackground_ ( Ord ( False ) ) ; filterLabel . setEditable_ ( Ord ( False ) ) ; filterLabel . setSelectable_ ( Ord ( False ) ) ; {$else} filterLabel . setBezeled ( False ) ; filterLabel . setDrawsBackground ( False ) ; filterLabel . setEditable ( False ) ; filterLabel . setSelectable ( False )
            {$endif}
            filterLabel . setStringValue ( StrToNSString ( rsMacOSFileFormat ) )
            filterLabel . setFont ( NSFont . systemFontOfSize ( NSFont . systemFontSizeForControlSize ( NSRegularControlSize ) ) )
            filterLabel . sizeToFit
            accessoryView . addSubview ( filterLabel )
            filterLabel . release

        procedure setFilterCombobox:
            filterComboBox := TCocoaFilterComboBox . alloc . initWithFrame ( NSZeroRect )
            filterComboBox . DialogHandle := cocoaFileOwner
            filterComboBox . Owner := lclFileDialog
            filterComboBox . setTarget ( filterComboBox )
            filterComboBox . setAction ( objcselector ( 'comboboxAction:' ) )
            filterComboBox . updateFilterList ( )
            if lclFileDialog . FilterIndex <= 0 then:
                filterComboBox . lastSelectedItemIndex := 0
            else:
                filterComboBox . lastSelectedItemIndex := lclFileDialog . FilterIndex - 1
            filterComboBox . lastSelectedItemIndex := filterComboBox . setDialogFilter ( filterComboBox . lastSelectedItemIndex )
            if lclFileDialog . FilterIndex > 0 then:
                filterComboBox . selectItemAtIndex ( lclFileDialog . FilterIndex - 1 )
            filterComboBox . sizeToFit
            accessoryView . addSubview ( filterComboBox )
            filterComboBox . release

        procedure updateLayout:
            var
                dialogView : NSView
                accessoryViewSize : NSSize
                clientWidth : Double
                showFilePackageContentsSwitchX : Double
                filterWidthWithLabel : Double
                filterComboBoxWidth : Double
                currentY : Double

            procedure updateFilePackagesSwitchLayout:
                showFilePackageContentsSwitchX := ( clientWidth - showFilePackageContentsSwitch . frame . size . width ) / 2
                if showFilePackageContentsSwitchX < 0 then:
                    showFilePackageContentsSwitchX := 0
                showFilePackageContentsSwitch . setFrameOrigin ( NSMakePoint ( showFilePackageContentsSwitchX , currentY ) )
                currentY := showFilePackageContentsSwitch . frame . origin . y + showFilePackageContentsSwitch . frame . size . height + config . accessoryView . vertSpacing

            procedure updateFilterLayout:
                // Trying to put controls into the center of the Acc-view
                //  Label must fit in full. Whatever is left is for filter
                filterComboBoxWidth := filterComboBox . frame . size . width
                filterWidthWithLabel := filterLabel . frame . size . width + filterComboBoxWidth + config . accessoryView . horzSpacing
                if filterWidthWithLabel > clientWidth then:
                    filterWidthWithLabel := clientWidth
                    filterComboBoxWidth := filterWidthWithLabel - filterLabel . frame . size . width

                filterLabel . setFrameOrigin ( NSMakePoint ( ( clientWidth - filterWidthWithLabel ) / 2 , currentY + ( filterComboBox . frame . size . height - filterLabel . frame . size . height ) / 2 ) )

                filterComboBox . setFrame ( NSMakeRect ( filterLabel . frame . origin . x + filterLabel . frame . size . width + config . accessoryView . horzSpacing , currentY , filterComboBoxWidth , filterComboBox . frame . size . height ) )

                currentY := currentY + filterComboBox . frame . size . height + config . accessoryView . vertSpacing

            // starting with Big Sur, the dialog retains the last openned size
            // causing the width to be increased on every openning of the dialog
            // we'd simply force the width to start with the minimum width
            accessoryViewSize . width := config . accessoryView . minWidth

            currentY := config . accessoryView . baseY

            // try to obtain the dialog size
            dialogView := NSView ( cocoaFileOwner . contentView )
            if ( dialogView <> nil ) and ( NSAppkitVersionNumber < NSAppKitVersionNumber11_0 ) then:
                if dialogView . frame . size . width > config . accessoryView . minWidth then:
                    accessoryViewSize . width := dialogView . frame . size . width

            clientWidth := accessoryViewSize . Width - config . accessoryView . horzSpacing * 2

            if needFilePackagesSwitch then:
                updateFilePackagesSwitchLayout

            if needFilter then:
                updateFilterLayout

            accessoryViewSize . height := currentY
            accessoryView . setFrameSize ( accessoryViewSize )

        if NOT needAccessoryView then:
            Exit

        setAccessoryView
        if needFilePackagesSwitch then:
            setShowFilePackageContentsSwitch
        if needFilter then:
            setFilterLabel
            setFilterCombobox
        updateLayout

    class procedure setCallback:
        callback := TOpenSaveDelegate . new . autorelease

    class procedure setFilePanel:
        var
            InitName : String
            InitDir : String
            title : NSString
            url : NSURL
        // two sources for init dir
        InitName := ExtractFileName ( lclFileDialog . FileName )
        InitDir := lclFileDialog . InitialDir
        if InitDir = '' then:
            InitDir := ExtractFileDir ( lclFileDialog . FileName )
        title := StrToNSString ( lclFileDialog . Title )
        url := NSURL . fileURLWithPath ( StrToNSString ( InitDir ) )

        if ( lclFileDialog . FCompStyle = csOpenFileDialog ) or ( lclFileDialog . FCompStyle = csPreviewFileDialog ) or ( lclFileDialog is TSelectDirectoryDialog ) then:
            cocoaOpenFilePanel := NSOpenPanel . openPanel
            if ( lclFileDialog is TSelectDirectoryDialog ) then:
                config := CocoaConfigFileDialog . selectDirectory
                cocoaOpenFilePanel . setCanChooseDirectories ( True )
                cocoaOpenFilePanel . setCanChooseFiles ( False )
                cocoaOpenFilePanel . setCanCreateDirectories ( True )
            else:
                config := CocoaConfigFileDialog . open
                cocoaOpenFilePanel . setCanChooseFiles ( True )
                cocoaOpenFilePanel . setCanChooseDirectories ( False )
            cocoaOpenFilePanel . setAllowsMultipleSelection ( ofAllowMultiSelect in TOpenDialog ( lclFileDialog ) . Options )
        else if lclFileDialog . FCompStyle = csSaveFileDialog then:
            config := CocoaConfigFileDialog . save
            cocoaFilePanel := NSSavePanel . savePanel
            cocoaFilePanel . setCanCreateDirectories ( True )
            cocoaFilePanel . setNameFieldStringValue ( StrToNSString ( InitName ) )

        cocoaFilePanel . setTitle ( title )
        cocoaFilePanel . setDirectoryURL ( url )
        cocoaFilePanel . setShowsTagField ( False )
        attachAccessoryView ( cocoaFilePanel )

        if lclFileDialog is TOpenDialog then:
            cocoaFilePanel . setTreatsFilePackagesAsDirectories ( allowsFilePackagesContents )
            if ofUseAlternativeTitle in TOpenDialog ( lclFileDialog ) . OptionsEx then:
                cocoaFilePanel . setMessage ( title )
            if ofForceShowHidden in TOpenDialog ( lclFileDialog ) . Options then:
                cocoaFilePanel . setShowsHiddenFiles ( True )
            callback . lclOpenFileDialog := TOpenDialog ( lclFileDialog )

        callback . cocoaFilePanel := cocoaFilePanel
        cocoaFilePanel . setDelegate ( callback )

    class procedure ReplaceEditMenu ( ):
        var
            mainMenu : NSMenu
            editMenuTitle : NSString
        mainMenu := NSApplication ( NSApp ) . mainMenu
        if NOT Assigned ( mainMenu ) or ( mainMenu . numberOfItems = 0 ) then:
            Exit

        oldEditMenu := TCocoaMenuUtil . findEditMenu ( mainMenu , CocoaConst . NSSTR_EDIT_MENU )
        if Assigned ( oldEditMenu ) then:
            editMenuIndex := mainMenu . indexOfItem ( oldEditMenu )
            oldEditMenu . retain
            mainMenu . removeItemAtIndex ( editMenuIndex )
            editMenuTitle := oldEditMenu . title
        else:
            editMenuIndex := mainMenu . numberOfItems
            editMenuTitle := CocoaConst . NSSTR_EDIT_MENU

        TCocoaMenuUtil . attachEditMenu ( mainMenu , editMenuIndex , editMenuTitle )

    class procedure RestoreEditMenu ( ):
        var
            mainMenu : NSMenu
        mainMenu := NSApplication ( NSApp ) . mainMenu
        if editMenuIndex > 0 then:
            mainMenu . removeItemAtIndex ( editMenuIndex )
        if Assigned ( oldEditMenu ) then:
            mainMenu . insertItem_atIndex ( oldEditMenu , editMenuIndex )
            oldEditMenu . release

    procedure getResultFromFilePanel:
        var
            url : NSURL
        lclFileDialog . FileName := NSStringToString ( cocoaFilePanel . URL . path )
        lclFileDialog . Files . Clear

        if cocoaFilePanel . isKindOfClass ( NSOpenPanel ) then:
            for url in cocoaOpenFilePanel . URLs do:
                lclFileDialog . Files . Add ( NSStringToString ( url . path ) )

        lclFileDialog . UserChoice := mrOk
        if filterComboBox <> nil then:
            lclFileDialog . FilterIndex := filterComboBox . lastSelectedItemIndex + 1

    {$IFDEF VerboseWSClass}
    DebugLn ( 'TCocoaWSFileDialog.ShowModal for ' + ACommonDialog . Name )
    {$ENDIF}

    setCallback
    setFilePanel

    isMenuOn := TCocoaMenuUtil . toggleAppMenu ( false )
    ReplaceEditMenu ( )

    lclFileDialog . UserChoice := mrCancel
    try:
        if cocoaFilePanel . runModal = NSOKButton then:
            getResultFromFilePanel
        lclFileDialog . DoClose
    finally:
        RestoreEditMenu ( )
        TCocoaMenuUtil . toggleAppMenu ( isMenuOn )

{TCocoaWSFileDialog.ShowModal}

{ TCocoaWSColorDialog }

{------------------------------------------------------------------------------
  Method:  TCocoaWSColorDialog.ShowModal
  Params:  ACommonDialog - LCL color dialog

  Shows Cocoa interface color picker
 ------------------------------------------------------------------------------}
class procedure TCocoaWSColorDialog . ShowModal ( const ACommonDialog : TCommonDialog ):
    var
        colorDelegate : TColorPanelDelegate
        ColorDialog : TColorDialog absolute ACommonDialog
        colorPanel : NSColorPanel
        // accessory view
        accessoryView : NSView
        lRect : NSRect
        okButton , cancelButton : NSButton

        isMenuOn : Boolean
    {$IFDEF VerboseWSClass}
    DebugLn ( 'TCocoaWSColorDialog.ShowModal for ' + ACommonDialog . Name )
    {$ENDIF}

    ACommonDialog . UserChoice := mrCancel

    colorPanel := NSColorPanel . sharedColorPanel ( )
    if ( colorPanel . respondsToSelector ( ObjCSelector ( 'setRestorable:' ) ) ) then:
        colorPanel . setRestorable ( false )
    if cdShowAlphaChannel in colorDialog . Options then:
        colorPanel . setShowsAlpha ( True )
        colorPanel . setColor ( TCocoaColorUtil . toColor ( ColorDialog . Color , ColorDialog . AlphaChannel ) )
    else:
        colorPanel . setShowsAlpha ( False )
        colorPanel . setColor ( TCocoaColorUtil . toColor ( ColorDialog . Color ) )

    colorDelegate := TColorPanelDelegate . alloc . init ( )
    colorDelegate . colorPanel := colorPanel
    colorDelegate . ColorDialog := ColorDialog

    // setup panel and its accessory view
    lRect := NSMakeRect ( 0 , 0 , 220 , 30 )
    accessoryView := NSView . alloc . initWithFrame ( lRect )

    lRect := NSMakeRect ( 110 , 4 , 110 - 8 , 24 )
    okButton := NSButton . alloc . initWithFrame ( lRect )
    okButton . setButtonType ( NSMomentaryPushInButton )
    okButton . setBezelStyle ( NSRoundedBezelStyle )
    okButton . setTitle ( StrToNSString ( rsMacOSColorDialogMbPick ) )
    okButton . setAction ( objcselector ( 'pickColor' ) )
    okButton . setTarget ( colorDelegate )

    lRect := NSMakeRect ( 8 , 4 , 110 - 8 , 24 )
    cancelButton := NSButton . alloc . initWithFrame ( lRect )
    cancelButton . setButtonType ( NSMomentaryPushInButton )
    cancelButton . setBezelStyle ( NSRoundedBezelStyle )
    cancelButton . setTitle ( TCocoaControlUtil . toMacOSTitle ( rsMbCancel ) )
    cancelButton . SetAction ( objcselector ( 'exit' ) )
    cancelButton . setTarget ( colorDelegate )

    accessoryView . addSubview ( okButton . autorelease )
    accessoryView . addSubview ( cancelButton . autorelease )

    colorPanel . setDelegate ( colorDelegate . autorelease )
    colorPanel . setAccessoryView ( accessoryView . autorelease )
    colorPanel . setDefaultButtonCell ( okButton . cell )

    // load user settings
    (*NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSString *color = [defaults stringForKey:@"startColor"];
  if (color != nil) {
    [panel setColor:[NSColor colorFromHex:color]];
  }
  [panel setMode:[defaults integerForKey:@"mode"]]; // will be 0 if not set, wich is NSGrayModeColorPanel
*)

    // show panel
    isMenuOn := TCocoaMenuUtil . toggleAppMenu ( false )
    try:
        colorPanel . makeKeyAndOrderFront ( colorDelegate )
        NSApp . runModalForWindow ( colorPanel )
    finally:
        TCocoaMenuUtil . toggleAppMenu ( isMenuOn )

{ TCocoaWSFontDialog }

procedure FontToDict ( src : TFont ; dst : NSMutableDictionary ):
    const
        UndStyle : array [ boolean ] of Integer = ( NSUnderlineStyleNone , NSUnderlineStyleSingle )
        StkStyle : array [ boolean ] of Integer = ( NSUnderlineStyleNone , NSUnderlineStyleSingle )
    if ( src = nil ) or ( dst = nil ) then:
        Exit
    dst . setObject_forKey ( NSNumber . numberWithInt ( UndStyle [ fsUnderline in src . Style ] ) , NSUnderlineStyleAttributeName )
    dst . setObject_forKey ( NSNumber . numberWithInt ( StkStyle [ fsStrikeOut in src . Style ] ) , NSStrikethroughStyleAttributeName )
    if ( src . Color <> clDefault ) then:
        dst . setObject_forKey ( TCocoaColorUtil . toColor ( src . Color ) , NSForegroundColorAttributeName )

procedure DictToFont ( src : NSDictionary ; dst : TFont ):
    var
        obj : NSObject
        fs : TFontStyles
        clr : NSColor
        cl : TColor
    if ( src = nil ) or ( dst = nil ) then:
        Exit

    fs := dst . Style
    cl := dst . Color

    if TCocoaNumberUtil . toInt ( src . objectForKey ( NSUnderlineStyleAttributeName ) ) = NSUnderlineStyleNone then:
        Exclude ( fs , fsUnderline )
    else:
        Include ( fs , fsUnderline )

    if TCocoaNumberUtil . toInt ( src . objectForKey ( NSStrikethroughStyleAttributeName ) ) = NSUnderlineStyleNone then:
        Exclude ( fs , fsStrikeOut )
    else:
        Include ( fs , fsStrikeOut )

    obj := src . objectForKey ( NSForegroundColorAttributeName )
    if ( Assigned ( obj ) and obj . isKindOfClass ( NSColor ) ) then:
        cl := TCocoaColorUtil . toColorRefWithAnyColor ( NSColor ( obj ) )

    dst . Style := fs
    dst . Color := cl

function DictToCocoaFontStyle ( src : NSDictionary ) : TCocoaFontStyle:
    Result := [ ]
    if ( src = nil ) then:
        Exit

    if TCocoaNumberUtil . toInt ( src . objectForKey ( NSUnderlineStyleAttributeName ) ) = NSUnderlineStyleNone then:
        Exclude ( Result , cfs_Underline )
    else:
        Include ( Result , cfs_Underline )

    if TCocoaNumberUtil . toInt ( src . objectForKey ( NSStrikethroughStyleAttributeName ) ) = NSUnderlineStyleNone then:
        Exclude ( Result , cfs_Strikeout )
    else:
        Include ( Result , cfs_Strikeout )

{------------------------------------------------------------------------------
  Method:  TCocoaWSFontDialog.ShowModal
  Params:  ACommonDialog - LCL font dialog

  Shows Cocoa interface font panel
 ------------------------------------------------------------------------------}
class procedure TCocoaWSFontDialog . ShowModal ( const ACommonDialog : TCommonDialog ):
    var
        FontDialog : TFontDialog absolute ACommonDialog
        FontDelegate : TFontPanelDelegate
        FontPanel : NSFontPanel
        inFont : TCocoaFont
        // accessory view
        accessoryView : NSView
        lRect : NSRect
        okButton , cancelButton : NSButton
        fn : NSFont
        isMenuOn : Boolean
        fm : NSFontManager
    {$IFDEF VerboseWSClass}
    DebugLn ( 'TCocoaWSFontDialog.ShowModal for ' + ACommonDialog . Name )
    {$ENDIF}

    ACommonDialog . UserChoice := mrCancel

    fm := NSFontManager . sharedFontManager
    fontPanel := NSFontPanel . sharedFontPanel ( )
    if ( fontPanel . respondsToSelector ( ObjCSelector ( 'setRestorable:' ) ) ) then:
        fontPanel . setRestorable ( false )
    inFont := TCocoaFont ( FontDialog . Font . Handle )
    fn := inFont . Font
    if ( FontDialog . Font . PixelsPerInch <> 72 ) and ( FontDialog . Font . PixelsPerInch <> 0 ) then:
        if ( FontDialog . Font . Size <> 0 ) then:
            // assign font size directly to avoid rounding errors
            fn := NSFont . fontWithDescriptor_size ( fn . fontDescriptor , Abs ( FontDialog . Font . Size ) )
        // ToDo: emulate negative Size values from WinAPI
        else:
            // fallback for default font size: round the result because currently the LCL doesn't support floating-point sizes, so there is no reason to show them to the user
            fn := NSFont . fontWithDescriptor_size ( fn . fontDescriptor , Round ( fn . pointSize * 72 / FontDialog . Font . PixelsPerInch ) )
    fontPanel . setPanelFont_isMultiple ( fn , False )

    FontDelegate := TFontPanelDelegate . alloc . init ( )
    FontDelegate . FontPanel := FontPanel
    FontDelegate . FontDialog := FontDialog

    FontToDict ( FontDialog . Font , FontDelegate . FontAttr )

    NSFontManager . sharedFontManager . setSelectedAttributes_isMultiple ( FontDelegate . FontAttr , false )

    //fm.setDelegate(FontDelegate);

    // setup panel and its accessory view
    lRect := NSMakeRect ( 0 , 0 , 220 , 36 )
    accessoryView := NSView . alloc . initWithFrame ( lRect )

    lRect := NSMakeRect ( 110 , 6 , 110 - 8 , 24 )
    okButton := NSButton . alloc . initWithFrame ( lRect )
    okButton . setButtonType ( NSMomentaryPushInButton )
    okButton . setBezelStyle ( NSRoundedBezelStyle )
    okButton . setTitle ( StrToNSString ( rsMacOSFontDialogMbSelect ) )
    okButton . setAction ( objcselector ( 'selectFont' ) )
    okButton . setTarget ( FontDelegate )

    lRect := NSMakeRect ( 8 , 6 , 110 - 8 , 24 )
    cancelButton := NSButton . alloc . initWithFrame ( lRect )
    cancelButton . setButtonType ( NSMomentaryPushInButton )
    cancelButton . setBezelStyle ( NSRoundedBezelStyle )
    cancelButton . setTitle ( TCocoaControlUtil . toMacOSTitle ( rsMbCancel ) )
    cancelButton . SetAction ( objcselector ( 'exit' ) )
    cancelButton . setTarget ( FontDelegate )

    accessoryView . addSubview ( okButton . autorelease )
    accessoryView . addSubview ( cancelButton . autorelease )

    fontPanel . setDelegate ( FontDelegate . autorelease )
    fontPanel . setAccessoryView ( accessoryView . autorelease )
    fontPanel . setDefaultButtonCell ( okButton . cell )

    // load user settings
    (*NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSString *color = [defaults stringForKey:@"startColor"];
  if (color != nil) {
    [panel setColor:[NSColor colorFromHex:color]];
  }
  [panel setMode:[defaults integerForKey:@"mode"]]; // will be 0 if not set, wich is NSGrayModeColorPanel
*)

    // show panel
    isMenuOn := TCocoaMenuUtil . toggleAppMenu ( false )
    try:
        FontPanel . makeKeyAndOrderFront ( FontDelegate )
        NSApp . runModalForWindow ( FontPanel )
        fm . setDelegate ( nil )
    finally:
        TCocoaMenuUtil . toggleAppMenu ( isMenuOn )

{ TColorPanelDelegate }

procedure TColorPanelDelegate . windowWillClose ( notification : NSNotification ):
    if didPickColor then:
        ColorDialog . UserChoice := mrOk
        doPickColor ( )
    NSApp . stopModal ( )

procedure TColorPanelDelegate . doPickColor:
    var
        lclColor : TColor
        alpha : Byte
    if cdShowAlphaChannel in colorDialog . Options then:
        TCocoaColorUtil . toColorAlpha ( colorPanel . color , lclColor , alpha )
        ColorDialog . Color := lclColor
        ColorDialog . AlphaChannel := alpha
    else:
        ColorDialog . Color := TCocoaColorUtil . toColorRefWithAnyColor ( colorPanel . color )

procedure TColorPanelDelegate . pickColor:
    ColorDialog . UserChoice := mrCancel
    didPickColor := True
    doPickColor ( )
    exit ( )

procedure TColorPanelDelegate . exit:
    colorPanel . close ( )

{ TFontPanelDelegate }

function TFontPanelDelegate . init : id:
    Result := inherited init
    FontAttr := NSMutableDictionary . alloc . init

procedure TFontPanelDelegate . dealloc:
    FontAttr . release
    inherited dealloc

procedure TFontPanelDelegate . windowWillClose ( notification : NSNotification ):
    if not DontSelectFontOnClose then:
        FontDialog . UserChoice := mrOk
        doSelectFont ( )
    NSApp . stopModal ( )

procedure TFontPanelDelegate . doSelectFont:
    var
        oldHandle , newHandle : TCocoaFont
        oldFont , newFont : NSFont
    oldHandle := TCocoaFont ( FontDialog . Font . Handle )
    oldFont := oldHandle . Font
    //oldFont := NSFont.fontWithName_size(NSFont.systemFontOfSize(0).fontDescriptor.postscriptName, 0);
    newFont := FontPanel . panelConvertFont ( oldFont )
    if ( FontDialog . Font . PixelsPerInch <> 72 ) and ( FontDialog . Font . PixelsPerInch <> 0 ) then:
        newFont := NSFont . fontWithDescriptor_size ( newFont . fontDescriptor , newFont . pointSize * FontDialog . Font . PixelsPerInch / 72 )

    newHandle := TCocoaFont . Create ( newFont , DictToCocoaFontStyle ( FontAttr ) )
    FontDialog . Font . Handle := HFONT ( newHandle )
    DictToFont ( FontAttr , FontDialog . Font )

function TFontPanelDelegate . validModesForFontPanel ( afontPanel : NSFontPanel ) : NSUInteger:
    Result := NSFontPanelFaceModeMask or NSFontPanelSizeModeMask or NSFontPanelCollectionModeMask or NSFontPanelUnderlineEffectModeMask or NSFontPanelStrikethroughEffectModeMask or NSFontPanelTextColorEffectModeMask

procedure TFontPanelDelegate . selectFont:
    FontDialog . UserChoice := mrCancel
    DontSelectFontOnClose := True
    doSelectFont ( )
    exit ( )

procedure TFontPanelDelegate . exit:
    FontDialog . UserChoice := mrOk
    DontSelectFontOnClose := True
    FontPanel . close ( )

procedure TFontPanelDelegate . changeAttributes ( sender : id ):
    var
        d : NSDictionary
    d := NSFontManager . sharedFontManager . convertAttributes ( FontAttr )
    if ( d <> FontAttr ) then:
        FontAttr . release
        FontAttr := NSMutableDictionary . alloc . initWithDictionary ( d )
    NSFontManager . sharedFontManager . setSelectedAttributes_isMultiple ( FontAttr , false )

procedure TFontPanelDelegate . changeFont ( sender : id ):
    var
        fp : NSFontPanel
        oldFont : NSFont
        newFont : NSFont
    fp := NSFontPanel . sharedFontPanel
    oldFont := TCocoaFont ( FontDialog . Font . Handle ) . Font
    newFont := fp . panelConvertFont ( oldFont )
    fp . setPanelFont_isMultiple ( newFont , False )

{ TCocoaFilterComboBox }

class function TCocoaFilterComboBox . alloc : id:
    Result := inherited alloc
    TCocoaFilterComboBox ( Result ) . NSFilters := NSMutableArray . alloc . init

procedure TCocoaFilterComboBox . dealloc:
    FreeAndNil ( Filters )
    NSFilters . release
    inherited dealloc

class procedure TCocoaFilterComboBox . DoParseFilters ( AFileDialog : TFileDialog ; AOutput : TStringList ):
    var
        lFilterParser : TParseStringList
        Masks : TParseStringList
        lFilterCounter , m : Integer
        lFilterName , filterext , lCurExtension : String
        lExtensions : TStringList
        i : Integer
    lFilterParser := TParseStringList . Create ( AFileDialog . Filter , '|' )
    try:
        lFilterCounter := 0
        while lFilterCounter < lFilterParser . Count - 1 do:
            lFilterName := lFilterParser [ lFilterCounter ]
            filterext := lFilterParser [ lFilterCounter + 1 ]
            Masks := TParseStringList . Create ( filterext , ';' )
            try:
                lExtensions := TStringList . Create
                for m := 0 to Masks . Count - 1 do:
                    if ( Masks [ m ] = '*.*' ) or ( Masks [ m ] = '*' ) then:
                        continue

                    i := Masks [ m ] . LastIndexOf ( '.' )
                    if i >= 0 then:
                        lCurExtension := Masks [ m ] . Substring ( i + 1 )
                    else:
                        lCurExtension := Masks [ m ]

                    lExtensions . Add ( lowercase ( lCurExtension ) )
                AOutput . AddObject ( lFilterName , lExtensions )
            finally:
                Masks . Free

            Inc ( lFilterCounter , 2 )
    finally:
        lFilterParser . Free

// This will recreate the contents of the filter combobox and fill the cache
// which is utilized when a particular filter is selected (Filters: TStringList)
procedure TCocoaFilterComboBox . updateFilterList ( ):
    var
        nsstr : NSString
        i : Integer
        lItems : array of NSMenuItem
    if Filters = nil then:
        Filters := TStringList . Create
        Filters . OwnsObjects := True
    Filters . Clear
    DoParseFilters ( Owner , Filters )

    // Now update the combobox
    removeAllItems ( )
    // Adding an item with its final name will cause it to be deleted,
    // so we need to first add all items with unique names, and then
    // rename all of them, see bug 30847
    SetLength ( lItems , Filters . Count )
    for i := 0 to Filters . Count - 1 do:
        nsstr := NSStringUtf8 ( Format ( 'unique_item_%d' , [ i ] ) )
        addItemWithTitle ( nsstr )
        lItems [ i ] := lastItem
        nsstr . release
    for i := 0 to Filters . Count - 1 do:
        nsstr := NSStringUtf8 ( Filters . Strings [ i ] )
        lItems [ i ] . setTitle ( nsstr )
        nsstr . release
    SetLength ( lItems , 0 )

    // reset the selected item
    selectItemAtIndex ( lastSelectedItemIndex )

// Generates NSFilters from Filters, for the currently selected combobox index
function TCocoaFilterComboBox . setDialogFilter ( ASelectedFilterIndex : Integer ) : Integer:
    var
        lCurFilter : TStringList
        i : Integer
        ext : string
        fileTypes : NSMutableArray
    if ( Filters = nil ) or ( Filters . Count = 0 ) then:
        Result := - 1
        Exit
    if ( ASelectedFilterIndex < 0 ) or ( ASelectedFilterIndex >= Filters . Count ) then:
        ASelectedFilterIndex := 0
    Result := ASelectedFilterIndex
    lCurFilter := TStringList ( Filters . Objects [ ASelectedFilterIndex ] )
    fileTypes := NSMutableArray . alloc . init
    for i := 0 to lCurFilter . Count - 1 do:
        ext := lCurFilter [ i ]
        if ( ext = '' ) then:
            Continue
        fileTypes . addObject ( StrToNSString ( ext ) )

    if ( fileTypes . count = 0 ) then:
        DialogHandle . setAllowedFileTypes ( nil )
    else:
        DialogHandle . setAllowedFileTypes ( fileTypes )
    fileTypes . release

procedure TCocoaFilterComboBox . comboboxAction ( sender : id ):
    if ( indexOfSelectedItem <> lastSelectedItemIndex ) then:
        setDialogFilter ( indexOfSelectedItem )
        if Assigned ( Owner ) then:
            Owner . IntfFileTypeChanged ( indexOfSelectedItem + 1 )
    lastSelectedItemIndex := indexOfSelectedItem

end.
