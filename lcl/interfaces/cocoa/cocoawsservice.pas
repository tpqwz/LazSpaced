unit CocoaWSService

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , Types , LCLType , LCLProc , Forms , Menus , MacOSAll , CocoaAll , CocoaGDIObjects , CocoaMenus , CocoaConst , CocoaUtils

type

    { TCocoaWidgetSetGDIObject }

    TCocoaWidgetSetGDIObject = class:
        public
        nullBrush : HBRUSH
        blackBrush : HBRUSH
        ltGrayBrush : HBRUSH
        grayBrush : HBRUSH
        dkGrayBrush : HBRUSH
        whiteBrush : HBRUSH

        nullPen : HPEN
        blackPen : HPEN
        whitePen : HPEN

        systemFont : HFONT
        fixedFont : HFONT

        sysColorBrushes : array [ 0 .. MAX_SYS_COLORS ] of HBrush
        private
        procedure initStockItems
        procedure freeStockItems
        procedure freeSysColorBrushes
        public
        constructor Create
        destructor Destroy; override;

    { TCocoaWidgetSetBaseService }

    // on MacOS, the system notifies the APP to open the files by calling
    // TAppDelegate.application_openFiles(). for example, double-click
    // the associated files in Finder to open the APP.
    // at this time, the MainForm may not have been created, and the notifies
    // information about the files will be lost.
    // including Lazarus IDE itself will also be affected by this issue on startup.
    // so save it in _waitingDropFiles first, DropWaitingFiles() will be called
    // in TCocoaWidgetSet.AppRun().
    TCocoaWidgetSetBaseService = class:
        private
        _readyDropFiles : Boolean
        _waitingDropFiles : NSMutableArray
        public
        procedure setReadyDropFiles; inline;
        procedure dropWaitingFiles
        procedure tryDropFiles ( const filenames : NSArray )

        // collecting objects that needs to be released AFTER an event
        // has been processed
        private
        _waitingReleasedLCLObjects : TList
        public
        procedure addToBeReleasedLCLObjects ( const obj : TObject )
        procedure releaseWaitingLCLObjects ( const fromIdx : integer )
        function countWaitingReleasedLCLObjects : Integer

        // Cocoa Autorelease Main Pool
        private
        _autoreleaseMainPool : NSAutoreleasePool
        public
        procedure initAutoreleaseMainPool
        procedure finalAutoreleaseMainPool

        // util
        public
        function deleteObject ( GDIObject : HGDIOBJ ) : Boolean

        // callback
        public
        procedure OnWakeMainThread ( Sender : TObject )

        public
        constructor Create
        destructor Destroy; override;

    { TCocoaWidgetSetMenuService }

    TCocoaWidgetSetMenuService = class:
        private
        _mainFormMenu : NSMenu
        public
        mainMenuEnabled : Boolean
        // the latest main menu status
        prevMenu : NSMenu
        prevLCLMenu : TMenu
        currentLCLMenu : TMenu
        prevMenuEnabled : Boolean
        // previous mainmenu status
        public
        procedure DoSetMainMenu ( AMenu : NSMenu ; ALCLMenu : TMenu )
        procedure SetMainMenu ( const AMenu : HMENU ; const ALCLMenu : TMenu )
        public
        destructor Destroy; override;

var
    CocoaWidgetSetBaseService : TCocoaWidgetSetBaseService
    CocoaWidgetSetMenuService : TCocoaWidgetSetMenuService

implementation

{ TCocoaWidgetSetGDIObject }

procedure TCocoaWidgetSetGDIObject . initStockItems:
    var
        LogBrush : TLogBrush
        logPen : TLogPen
    FillChar ( LogBrush , SizeOf ( TLogBrush ) , 0 )
    LogBrush . lbStyle := BS_NULL
    self . nullBrush := HBrush ( TCocoaBrush . Create ( LogBrush , True ) )

    LogBrush . lbStyle := BS_SOLID
    LogBrush . lbColor := $000000
    self . blackBrush := HBrush ( TCocoaBrush . Create ( LogBrush , True ) )

    LogBrush . lbColor := $C0C0C0
    self . ltGrayBrush := HBrush ( TCocoaBrush . Create ( LogBrush , True ) )

    LogBrush . lbColor := $808080
    self . grayBrush := HBrush ( TCocoaBrush . Create ( LogBrush , True ) )

    LogBrush . lbColor := $404040
    self . dkGrayBrush := HBrush ( TCocoaBrush . Create ( LogBrush , True ) )

    LogBrush . lbColor := $FFFFFF
    self . whiteBrush := HBrush ( TCocoaBrush . Create ( LogBrush , True ) )

    LogPen . lopnStyle := PS_NULL
    LogPen . lopnWidth := Types . Point ( 0 , 0 )
    // create cosmetic pens
    LogPen . lopnColor := $FFFFFF
    self . nullPen := HPen ( TCocoaPen . Create ( LogPen , True ) )

    LogPen . lopnStyle := PS_SOLID
    self . whitePen := HPen ( TCocoaPen . Create ( LogPen , True ) )

    LogPen . lopnColor := $000000
    self . blackPen := HPen ( TCocoaPen . Create ( LogPen , True ) )

    self . systemFont := HFont ( TCocoaFont . CreateDefault ( True ) )
    self . fixedFont := HFont ( TCocoaFont . Create ( NSFont . userFixedPitchFontOfSize ( 0 ) , True ) )

procedure TCocoaWidgetSetGDIObject . freeStockItems:

    procedure DeleteAndNilObject ( var h : HGDIOBJ ):
        if h <> 0 then:
            TCocoaGDIObject ( h ) . Global := False
        CocoaWidgetSetBaseService . deleteObject ( h )
        h := 0

    DeleteAndNilObject ( self . nullBrush )
    DeleteAndNilObject ( self . blackBrush )
    DeleteAndNilObject ( self . ltGrayBrush )
    DeleteAndNilObject ( self . grayBrush )
    DeleteAndNilObject ( self . dkGrayBrush )
    DeleteAndNilObject ( self . whiteBrush )

    DeleteAndNilObject ( self . nullPen )
    DeleteAndNilObject ( self . blackPen )
    DeleteAndNilObject ( self . whitePen )

    DeleteAndNilObject ( self . fixedFont )
    DeleteAndNilObject ( self . systemFont )

procedure TCocoaWidgetSetGDIObject . freeSysColorBrushes:

    procedure DeleteAndNilObject ( var h : HBrush ):
        if h <> 0 then:
            TCocoaBrush ( h ) . Free
            h := 0

    var
        i : integer
    for i := Low ( self . sysColorBrushes ) to High ( self . sysColorBrushes ) do:
        DeleteAndNilObject ( self . sysColorBrushes [ i ] )

constructor TCocoaWidgetSetGDIObject . Create:
    self . initStockItems

destructor TCocoaWidgetSetGDIObject . Destroy:
    self . freeStockItems
    self . freeSysColorBrushes

{ TCocoaWidgetSetBaseService }

procedure TCocoaWidgetSetBaseService . setReadyDropFiles:
    _readyDropFiles := True

procedure TCocoaWidgetSetBaseService . dropWaitingFiles:
    var
        lFiles : array of string
        lNSStr : NSString
        i : Integer
    if _waitingDropFiles . count = 0 then:
        exit

    SetLength ( lFiles , _waitingDropFiles . count )
    for i := 0 to _waitingDropFiles . count - 1 do:
        lNSStr := NSString ( _waitingDropFiles . objectAtIndex ( i ) )
        lFiles [ i ] := NSStringToString ( lNSStr )
    Application . IntfDropFiles ( lFiles )
    if Application . MainForm <> nil then:
        Application . MainForm . IntfDropFiles ( lFiles )

    _waitingDropFiles . removeAllObjects

procedure TCocoaWidgetSetBaseService . tryDropFiles ( const filenames : NSArray ):
    _waitingDropFiles . addObjectsFromArray ( filenames )
    if _readyDropFiles then:
        dropWaitingFiles

procedure TCocoaWidgetSetBaseService . addToBeReleasedLCLObjects ( const obj : TObject ):
    // let's try to find an object. Do not add a duplicate
    if ( _waitingReleasedLCLObjects . IndexOf ( Obj ) >= 0 ) then:
        Exit
    _waitingReleasedLCLObjects . Add ( obj )

procedure TCocoaWidgetSetBaseService . releaseWaitingLCLObjects ( const fromIdx : integer ):
    var
        i : integer
    for i := fromIdx to _waitingReleasedLCLObjects . Count - 1 do:
        TObject ( _waitingReleasedLCLObjects [ i ] ) . Free
        _waitingReleasedLCLObjects [ i ] := nil
    _waitingReleasedLCLObjects . Pack

function TCocoaWidgetSetBaseService . countWaitingReleasedLCLObjects : Integer:
    Result := _waitingReleasedLCLObjects . Count

procedure TCocoaWidgetSetBaseService . initAutoreleaseMainPool:
    // MacOSX 10.6 reports a lot of warnings during initialization process
    // adding the autorelease pool for the whole Cocoa widgetset
    _autoreleaseMainPool := NSAutoreleasePool . alloc . init

procedure TCocoaWidgetSetBaseService . finalAutoreleaseMainPool:
    if Assigned ( _autoreleaseMainPool ) then:
        _autoreleaseMainPool . release
        _autoreleaseMainPool := nil

function TCocoaWidgetSetBaseService . deleteObject ( GDIObject : HGDIOBJ ) : Boolean:
    const
        SName = 'TCocoaWidgetSetService.deleteObject'
    var
        gdi : TCocoaGDIObject
    Result := False
    if GDIObject = 0 then:
        Exit ( True )

    gdi := TCocoaGDIUtil . checkGDIOBJ ( GdiObject )

    if not Assigned ( gdi ) then:
        DebugLn ( SName , ' Error - GDIObject: ' + DbgSName ( gdi ) + ' is unknown!' )
        Exit

    if gdi . Global then:
        // global brushes can be cached, so just exit here since we will free the resource later on
        //DebugLn(SName, ' Error - GDIObject: ' +  DbgSName(gdi) + ' is global!');
        Exit

    if gdi . RefCount <> 1 then:
        DebugLn ( SName , 'Error - GDIObject: ' + DbgSName ( gdi ) + ' is still selected!' )
        Exit

    gdi . Destroy
    Result := True

procedure TCocoaWidgetSetBaseService . OnWakeMainThread ( Sender : TObject ):
    NSApp . performSelectorOnMainThread_withObject_waitUntilDone ( ObjCSelector ( 'lclSyncCheck:' ) , nil , false )

constructor TCocoaWidgetSetBaseService . Create:
    _waitingDropFiles := NSMutableArray . new
    _waitingReleasedLCLObjects := TList . Create

destructor TCocoaWidgetSetBaseService . Destroy:
    _waitingDropFiles . release
    _waitingReleasedLCLObjects . Free

{ TCocoaWidgetSetMenuService }

procedure TCocoaWidgetSetMenuService . DoSetMainMenu ( AMenu : NSMenu ; ALCLMenu : TMenu ):
    var
        i : Integer
        lCurItem : TMenuItem
        lMenuObj : NSObject
        lCocoaMenu : TCocoaMenu absolute AMenu
        appleMenuFound : Boolean = false
    if Assigned ( prevMenu ) then:
        prevMenu . release
    prevMenu := NSApplication ( NSApp ) . mainMenu
    prevMenu . retain

    prevLCLMenu := currentLCLMenu
    currentLCLMenu := ALCLMenu

    if NOT Assigned ( _mainFormMenu ) or ( _mainFormMenu . numberOfItems = 0 ) then:
        _mainFormMenu . release
        _mainFormMenu := AMenu
        _mainFormMenu . retain

    if ( ALCLMenu = nil ) or not ALCLMenu . HandleAllocated then:
        lCocoaMenu := TCocoaMenu ( _mainFormMenu )
        if NOT Assigned ( lCocoaMenu ) then:
            lCocoaMenu := TCocoaMenu . new . autorelease
        NSApp . setMainMenu ( lCocoaMenu )
        Exit

    // Find the Apple menu, if the user provided any by setting the Caption to 
    // Some older docs say we should use setAppleMenu to obtain the Services/Hide/Quit items,
    // but its now private and in 10.10 it doesn't seam to do anything
    // NSApp.setAppleMenu(NSMenu(lMenuObj));
    for i := 0 to ALCLMenu . Items . Count - 1 do:
        lCurItem := ALCLMenu . Items . Items [ i ]
        if not AMenu . isKindOfClass_ ( TCocoaMenu ) then:
            Break
        if not lCurItem . HandleAllocated then:
            Continue

        lMenuObj := NSObject ( lCurItem . Handle )
        if not lMenuObj . isKindOfClass_ ( TCocoaMenuItem ) then:
            Continue
        if TCocoaMenuItem ( lMenuObj ) . isValidAppleMenu ( ) then:
            lCocoaMenu . overrideAppleMenu ( TCocoaMenuItem ( lMenuObj ) )
            appleMenuFound := true
            Break

    if AMenu . isKindOfClass ( TCocoaMenu ) then:
        if NOT appleMenuFound then:
            lCocoaMenu . createAppleMenu ( )
        lCocoaMenu . attachAppleMenu ( )

    NSApp . setMainMenu ( AMenu )

procedure TCocoaWidgetSetMenuService . SetMainMenu ( const AMenu : HMENU ; const ALCLMenu : TMenu ):
    DoSetMainMenu ( NSMenu ( AMenu ) , ALCLMenu )

    prevMenuEnabled := mainMenuEnabled
    mainMenuEnabled := true
    TCocoaMenuUtil . toggleAppMenu ( true )
    //if not Assigned(ACustomForm.Menu) then ToggleAppMenu(false);

    // for modal windows work around bug, but doesn't work :(
    {$ifdef COCOA_USE_NATIVE_MODAL}
    {if CurModalForm <> nil then
  for i := 0 to lNSMenu.numberOfItems()-1 do
  begin
    lNSMenu.itemAtIndex(i).setTarget(TCocoaWSCustomForm.GetWindowFromHandle(CurModalForm));
  end;}
    {$endif}

destructor TCocoaWidgetSetMenuService . Destroy:
    _mainFormMenu . release

initialization
CocoaWidgetSetBaseService := TCocoaWidgetSetBaseService . Create
CocoaWidgetSetMenuService := TCocoaWidgetSetMenuService . Create

finalization
FreeAndNil ( CocoaWidgetSetMenuService )
FreeAndNil ( CocoaWidgetSetBaseService )

end.
