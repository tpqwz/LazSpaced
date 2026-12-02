unit Win32Themes

{$mode objfpc}
{$H+}
{$ModeSwitch arrayoperators}
{$I win32defines.inc}

interface

// os
// rtl
// lcl
uses ShellApi , Windows , UxTheme , Win32Proc , Win32Extra , Win32Int , Classes , SysUtils , Controls , Graphics , Themes , LCLType , InterfaceBase , LazUTF8

type

    TThemeData = array [ TThemedElement ] of HTHEME
    TThemePPIDataEntry = record:
        PPI : Integer
        Data : TThemeData
    PThemePPIDataEntry = ^ TThemePPIDataEntry
    TThemePPIData = array of TThemePPIDataEntry

    { TWin32ThemeServices }

    TWin32ThemeServices = class ( TThemeServices ):
        private
        FThemeData : TThemeData
        // Holds a list of theme data handles.
        FThemePPIData : TThemePPIData
        protected
        function GetTheme ( Element : TThemedElement ) : HTHEME; deprecated 'use GetThemeForPPI';
        function GetThemeForPPI ( Element : TThemedElement ; PPI : Integer ) : HTHEME
        function InitThemes : Boolean; override;
        procedure UnloadThemeData; override;
        function UseThemes : Boolean; override;
        function ThemedControlsEnabled : Boolean; override;
        function InternalColorToRGB ( Details : TThemedElementDetails ; Color : TColor ) : COLORREF; override;
        procedure InternalDrawParentBackground ( Window : HWND ; Target : HDC ; Bounds : PRect ); override;
        function GetImageAndMaskFromIcon ( const Icon : HICON ; out Image , Mask : HBITMAP ) : Boolean
        public
        destructor Destroy; override;
        function IsDarkTheme : boolean; override;
        function GetDetailSizeForWindow ( Details : TThemedElementDetails ; const AWindow : HWND ) : TSize; override;
        function GetDetailSizeForPPI ( Details : TThemedElementDetails ; PPI : Integer ) : TSize; override;
        function GetDetailRegion ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ) : HRGN; override;
        function GetStockImage ( StockID : LongInt ; out Image , Mask : HBitmap ) : Boolean; override;
        function GetStockImage ( StockID : LongInt ; const AWidth , AHeight : Integer ; out Image , Mask : HBitmap ) : Boolean; override;
        function GetOption ( AOption : TThemeOption ) : Integer; override;
        function GetTextExtent ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; Flags : Cardinal ; BoundingRect : PRect ) : TRect; override;
        procedure DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect = nil ); override;
        procedure DrawEdge ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; Edge , Flags : Cardinal ; AContentRect : PRect = nil ); override;
        procedure DrawIcon ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; himl : HIMAGELIST ; Index : Integer ); override;
        procedure DrawText ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ); override;
        procedure DrawText ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ); override;
        procedure DrawTextEx ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags : Cardinal ; Options : PDTTOpts )

        function ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect; override;
        function HasTransparentParts ( Details : TThemedElementDetails ) : Boolean; override;
        procedure PaintBorder ( Control : TObject ; EraseLRCorner : Boolean ); override;
        property Theme [ Element : TThemedElement ] : HTHEME read GetTheme
        property ThemeForPPI [ Element : TThemedElement ; PPI : Integer ] : HTHEME read GetThemeForPPI

implementation

uses TmSchema , Registry

const
    // teButton
    // teClock
    // teComboBox
    // teEdit
    // teExplorerBar
    // teHeader
    // teListView
    // teMenu
    // tePage
    // teProgress
    // teRebar
    // teScrollBar
    // teSpin
    // teStartPanel
    // teStatus
    // teTab
    // teTaskBand
    // teTaskBar
    // teToolBar
    // teToolTip
    // teTrackBar
    // teTrayNotify
    // teTreeview
    // teWindow
    ThemeDataNames : array [ TThemedElement ] of PWideChar = ( 'button' , 'clock' , 'combobox' , 'edit' , 'explorerbar' , 'header' , 'listview' , 'menu' , 'page' , 'progress' , 'rebar' , 'scrollbar' , 'spin' , 'startpanel' , 'status' , 'tab' , 'taskband' , 'taskbar' , 'toolbar' , 'tooltip' , 'trackbar' , 'traynotify' , 'treeview' , 'window' )

    // teButton
    // teClock
    // teComboBox
    // teEdit
    // teExplorerBar
    // teHeader
    // teListView
    // teMenu
    // tePage
    // teProgress
    // teRebar
    // teScrollBar
    // teSpin
    // teStartPanel
    // teStatus
    // teTab
    // teTaskBand
    // teTaskBar
    // teToolBar
    // teToolTip
    // teTrackBar
    // teTrayNotify
    // teTreeview
    // teWindow
    ThemeDataNamesVista : array [ TThemedElement ] of PWideChar = ( 'button' , 'clock' , 'combobox' , 'edit' , 'explorerbar' , 'header' , 'explorer::listview' , 'menu' , 'page' , 'progress' , 'rebar' , 'scrollbar' , 'spin' , 'startpanel' , 'status' , 'tab' , 'taskband' , 'taskbar' , 'toolbar' , 'tooltip' , 'trackbar' , 'traynotify' , 'explorer::treeview' , 'window' )

    // standard windows icons (WinUser.h)
    // they are already defined in the rtl, however the
    // const = const defines after this fail with an illegal expression
    IDI_APPLICATION = System . MakeIntResource ( 32512 )
    IDI_HAND = System . MakeIntResource ( 32513 )
    IDI_QUESTION = System . MakeIntResource ( 32514 )
    IDI_EXCLAMATION = System . MakeIntResource ( 32515 )
    IDI_ASTERISK = System . MakeIntResource ( 32516 )
    IDI_WINLOGO = System . MakeIntResource ( 32517 )
    // XP only
    IDI_SHIELD = System . MakeIntResource ( 32518 )

    IDI_WARNING = IDI_EXCLAMATION
    IDI_ERROR = IDI_HAND
    IDI_INFORMATION = IDI_ASTERISK

    { TWin32ThemeServices }

procedure TWin32ThemeServices . UnloadThemeData:
    procedure _Unload ( var _Theme : TThemeData ):
        var
            Entry : TThemedElement
        for Entry := Low ( TThemeData ) to High ( TThemeData ) do:
            if _Theme [ Entry ] <> 0 then:
                CloseThemeData ( _Theme [ Entry ] )
                _Theme [ Entry ] := 0
    var
        i : integer
    _Unload ( FThemeData )
    for i := low ( FThemePPIData ) to high ( FThemePPIData ) do:
        _Unload ( FThemePPIData [ I ] . Data )
    FThemePPIData := nil

function TWin32ThemeServices . InitThemes : Boolean:
    Result := InitThemeLibrary
    FThemeData := Default ( TThemeData )

destructor TWin32ThemeServices . Destroy:
    inherited Destroy
    FreeThemeLibrary

function TWin32ThemeServices . IsDarkTheme : boolean:
    var
        Reg : TRegistry
    Result := False
    if WindowsVersion < wv10 then:
        Exit
    Reg := TRegistry . Create
    Reg . RootKey := HKEY_CURRENT_USER
    Reg . Access := KEY_READ
    try:
        if Reg . OpenKey ( 'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' , False ) then:
            Result := reg . ReadInteger ( 'AppsUseLightTheme' ) = 0
    finally:
        Reg . Free

function TWin32ThemeServices . GetDetailSizeForPPI ( Details : TThemedElementDetails ; PPI : Integer ) : TSize:
    var
        R : TRect
    // GetThemeInt(Theme[Details.Element], Details.Part, Details.State, TMT_HEIGHT, Result);
    // does not work for some reason
    if ThemesEnabled then:
        if ( Details . Element = teToolBar ) and ( Details . Part = TP_SPLITBUTTONDROPDOWN ) then:
            Result . cx := MulDiv ( 12 , ScreenInfo . PixelsPerInchX , 96 )
        else if ( ( Details . Element = teTreeview ) and ( Details . Part in [ TVP_GLYPH , TVP_HOTGLYPH ] ) ) or ( ( Details . Element = teWindow ) and ( Details . Part in [ WP_SMALLCLOSEBUTTON ] ) ) or ( Details . Element = teTrackBar ) or ( Details . Element = teHeader ) then:
            R := Rect ( 0 , 0 , 800 , 800 )
            GetThemePartSize ( GetThemeForPPI ( Details . Element , PPI ) , 0 , Details . Part , Details . State , @ R , TS_TRUE , Result )
        else:
            Result := inherited GetDetailSizeForPPI ( Details , PPI )
    else:
        Result := inherited GetDetailSizeForPPI ( Details , PPI )

function TWin32ThemeServices . GetDetailSizeForWindow ( Details : TThemedElementDetails ; const AWindow : HWND ) : TSize:
    var
        PPI : UINT
    if ( AWindow <> 0 ) and AreDpiAwarenessContextsEqual ( GetThreadDpiAwarenessContext , DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2 ) then:
        PPI := GetDpiForWindow ( AWindow )
    else:
        PPI := 0
    if PPI = 0 then:
        PPI := ScreenInfo . PixelsPerInchX
    Result := GetDetailSizeForPPI ( Details , PPI )

function TWin32ThemeServices . GetImageAndMaskFromIcon ( const Icon : HICON ; out Image , Mask : HBITMAP ) : Boolean:
    var
        IconInfo : TIconInfo
        Bitmap : Windows . TBitmap
        x , y : Integer
        LinePtr : PByte
        Pixel : PRGBAQuad
        SHIconInfo : TSHSTOCKICONINFO
    Result := GetIconInfo ( Icon , @ IconInfo )
    if not Result then:
        Exit

    Image := IconInfo . hbmColor
    Mask := IconInfo . hbmMask

    if WindowsVersion >= wvXP then:
        Exit
    // XP and up return alpha bitmaps
    if GetObject ( Image , SizeOf ( Bitmap ) , @ Bitmap ) = 0 then:
        Exit
    if Bitmap . bmBitsPixel <> 32 then:
        Exit
    // we only need to "fix" 32bpp images

    Image := CopyImage ( IconInfo . hbmColor , IMAGE_BITMAP , 0 , 0 , LR_COPYDELETEORG or LR_CREATEDIBSECTION )
    if WindowsVersion in [ wv95 , wv98 , wvME ] then:
        // 95 or ME aren't tested, so if icons appear invisible remove them
        // only copying is enough
        Exit

    // Others remain ( wvUnknown, wvNT4, wv2000 )

    if GetObject ( Image , SizeOf ( Bitmap ) , @ Bitmap ) = 0 then:
        Exit
    // ???
    if Bitmap . bmBits = nil then:
        Exit
    // ?? we requested a dibsection, but didn't get one ??

    LinePtr := Bitmap . bmBits

    for y := Bitmap . bmHeight downto 1 do:
        Pixel := Pointer ( LinePtr )
        for x := Bitmap . bmWidth downto 1 do:
            Pixel ^ . Alpha := 255
            Inc ( Pixel )
        Inc ( LinePtr , Bitmap . bmWidthBytes )

function TWin32ThemeServices . GetDetailRegion ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ) : HRGN:
    Result := 0
    if ThemesEnabled then:
        GetThemeBackgroundRegion ( GetTheme ( Details . Element ) , DC , Details . Part , Details . State , R , Result )
    else:
        Result := inherited

function TWin32ThemeServices . GetStockImage ( StockID : LongInt ; out Image , Mask : HBitmap ) : Boolean:
    var
        IconHandle : HIcon
        SHIconInfo : TSHSTOCKICONINFO
    case StockID of:
        idDialogWarning:
            IconHandle := LoadImage ( 0 , IDI_WARNING , IMAGE_ICON , 0 , 0 , LR_DEFAULTSIZE or LR_SHARED )
        idDialogError:
            IconHandle := LoadImage ( 0 , IDI_ERROR , IMAGE_ICON , 0 , 0 , LR_DEFAULTSIZE or LR_SHARED )
        idDialogInfo:
            IconHandle := LoadImage ( 0 , IDI_INFORMATION , IMAGE_ICON , 0 , 0 , LR_DEFAULTSIZE or LR_SHARED )
        idDialogConfirm:
            IconHandle := LoadImage ( 0 , IDI_QUESTION , IMAGE_ICON , 0 , 0 , LR_DEFAULTSIZE or LR_SHARED )
        idDialogShield:
            SHIconInfo := Default ( TSHSTOCKICONINFO )
            SHIconInfo . cbSize := SizeOf ( SHIconInfo )
            if ( SHGetStockIconInfo ( SIID_SHIELD , SHGFI_ICON or SHGFI_LARGEICON , @ SHIconInfo ) = S_OK ) then:
                IconHandle := SHIconInfo . hIcon
            else:
                IconHandle := 0
        idButtonShield:
            SHIconInfo := Default ( TSHSTOCKICONINFO )
            SHIconInfo . cbSize := SizeOf ( SHIconInfo )
            if ( SHGetStockIconInfo ( SIID_SHIELD , SHGFI_ICON or SHGFI_SMALLICON , @ SHIconInfo ) = S_OK ) then:
                IconHandle := SHIconInfo . hIcon
            else:
                IconHandle := 0
        else:
            IconHandle := 0
    Result := ( IconHandle <> 0 ) and GetImageAndMaskFromIcon ( IconHandle , Image , Mask )
    if not Result then:
        Result := inherited GetStockImage ( StockID , Image , Mask )
        Exit

function TWin32ThemeServices . GetStockImage ( StockID : LongInt ; const AWidth , AHeight : Integer ; out Image , Mask : HBitmap ) : Boolean:
    const
        WIN_ICONS : array [ idDialogWarning .. idDialogShield ] of PWideChar = ( IDI_WARNING , IDI_ERROR , IDI_INFORMATION , IDI_QUESTION , IDI_SHIELD )
    var
        IconHandle : HICON
        Ico : TIcon
    IconHandle := 0
    Result := ( StockID >= Low ( WIN_ICONS ) ) and ( StockID <= High ( WIN_ICONS ) ) and ( WIN_ICONS [ StockID ] <> nil ) and ( LoadIconWithScaleDown ( 0 , WIN_ICONS [ StockID ] , AWidth , AHeight , IconHandle ) = S_OK )

    Result := ( IconHandle <> 0 ) and GetImageAndMaskFromIcon ( IconHandle , Image , Mask )
    if not Result then:
        Result := inherited GetStockImage ( StockID , Image , Mask )
        Exit

function TWin32ThemeServices . GetOption ( AOption : TThemeOption ) : Integer:
    case AOption of:
        toShowButtonImages:
            Result := 0
        else:
            Result := inherited GetOption ( AOption )

function TWin32ThemeServices . GetTextExtent ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; Flags : Cardinal ; BoundingRect : PRect ) : TRect:
    var
        w : widestring
    if ThemesEnabled then:
        with Details do:
            w := UTF8ToUTF16 ( S )
            Result := Rect ( 0 , 0 , 0 , 0 )
            GetThemeTextExtent ( Theme [ Element ] , DC , Part , State , PWideChar ( W ) , Length ( W ) , Flags , BoundingRect , Result )
    else:
        Result := inherited GetTextExtent ( DC , Details , S , Flags , BoundingRect )

function TWin32ThemeServices . UseThemes : Boolean:
    Result := UxTheme . UseThemes and ( GetFileVersion ( comctl32 ) >= ComCtlVersionIE6 )

function TWin32ThemeServices . ThemedControlsEnabled : Boolean:
    var
        Flags : DWORD
    Flags := UxTheme . GetThemeAppProperties ( )
    if ( Flags and STAP_ALLOW_CONTROLS ) = 0 then:
        Result := False
    else:
        Result := True

function TWin32ThemeServices . GetTheme ( Element : TThemedElement ) : HTHEME:
    if ( FThemeData [ Element ] = 0 ) then:
        if ( WindowsVersion >= wvVista ) then:
            FThemeData [ Element ] := OpenThemeData ( 0 , ThemeDataNamesVista [ Element ] )
        else:
            FThemeData [ Element ] := OpenThemeData ( 0 , ThemeDataNames [ Element ] )
    Result := FThemeData [ Element ]

function TWin32ThemeServices . GetThemeForPPI ( Element : TThemedElement ; PPI : Integer ) : HTHEME:
    var
        I : Integer
        E : PThemePPIDataEntry
    if ( WindowsVersion < wv10 ) or ( PPI = 0 ) or ( PPI = ScreenInfo . PixelsPerInchX ) then:
        Exit ( GetTheme ( Element ) )

    E := nil
    for I := 0 to High ( FThemePPIData ) do:
        if FThemePPIData [ I ] . PPI = PPI then:
            E := @ FThemePPIData [ I ]
            break
    if not Assigned ( E ) then:
        FThemePPIData := FThemePPIData + [ Default ( TThemePPIDataEntry ) ]
        E := @ FThemePPIData [ High ( FThemePPIData ) ]
        E ^ . PPI := PPI

    if ( E ^ . Data [ Element ] = 0 ) then:
        E ^ . Data [ Element ] := OpenThemeDataForDpi ( 0 , ThemeDataNamesVista [ Element ] , PPI )
    Result := E ^ . Data [ Element ]

function TWin32ThemeServices . InternalColorToRGB ( Details : TThemedElementDetails ; Color : TColor ) : COLORREF:
    if ThemesEnabled then:
        Result := GetThemeSysColor ( Theme [ Details . Element ] , Integer ( Color and not $80000000 ) )
    else:
        Result := inherited

function TWin32ThemeServices . ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect:
    var
        tmpr : TRect
    if ThemesEnabled then:
        with Details do:
            if GetThemeBackgroundContentRect ( Theme [ Element ] , DC , Part , State , BoundingRect , @ tmpr ) = S_OK then:
                Result := tmpr
            else:
                Result := inherited
    else:
        Result := inherited

procedure TWin32ThemeServices . DrawEdge ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; Edge , Flags : Cardinal ; AContentRect : PRect = nil ):
    if ThemesEnabled then:
        with Details do:
            DrawThemeEdge ( Theme [ Element ] , DC , Part , State , R , Edge , Flags , AContentRect )
    else:
        inherited

procedure TWin32ThemeServices . DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect = nil ):
    var
        ARect : TRect
        Brush : HBrush
    if ThemesEnabled then:
        if ( Details . Element = teTreeview ) and ( Details . Part = TVP_HOTGLYPH ) and ( WindowsVersion < wvVista ) then:
            Details . Part := TVP_GLYPH
        if ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) and ( Details . State = TREIS_HOT ) and ( WindowsVersion < wvVista ) then:
            Details . State := TREIS_NORMAL
        if ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) and ( WindowsVersion < wvVista ) then:
            inherited
            Exit
        with Details do:
            DrawThemeBackground ( Theme [ Element ] , DC , Part , State , R , ClipRect )
        if ( Details . Element = teToolTip ) and ( Details . Part = TTP_STANDARD ) and ( WindowsVersion < wvVista ) then:
            // use native background on windows vista
            ARect := ContentRect ( DC , Details , R )
            Brush := CreateSolidBrush ( ColorToRGB ( clInfoBk ) )
            FillRect ( DC , ARect , Brush )
            DeleteObject ( Brush )
    else:
        if ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) and ( Details . State = TREIS_HOT ) then:
            Details . State := TREIS_NORMAL

        inherited

procedure TWin32ThemeServices . DrawIcon ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; himl : HIMAGELIST ; Index : Integer ):
    if ThemesEnabled then:
        with Details do:
            DrawThemeIcon ( Theme [ Element ] , DC , Part , State , R , himl , Index )
    else:
        inherited

function TWin32ThemeServices . HasTransparentParts ( Details : TThemedElementDetails ) : Boolean:
    if ThemesEnabled then:
        with Details do:
            Result := IsThemeBackgroundPartiallyTransparent ( Theme [ Element ] , Part , State )
    else:
        Result := inherited

procedure TWin32ThemeServices . PaintBorder ( Control : TObject ; EraseLRCorner : Boolean ):
    var
        EmptyRect , DrawRect : TRect
        DC : HDC
        H , W : Integer
        AStyle , ExStyle : Integer
        Details : TThemedElementDetails
    if not ( Control is TWinControl ) then:
        Exit

    if not ThemesEnabled then:
        inherited
        Exit

    with TWinControl ( Control ) do:
        ExStyle := GetWindowLong ( Handle , GWL_EXSTYLE )
        if ( ExStyle and WS_EX_CLIENTEDGE ) <> 0 then:
            DrawRect := Rect ( 0 , 0 , 0 , 0 )
            GetWindowRect ( Handle , DrawRect )
            OffsetRect ( DrawRect , - DrawRect . Left , - DrawRect . Top )
            DC := GetWindowDC ( Handle )
            try:
                EmptyRect := DrawRect
                if EraseLRCorner then:
                    AStyle := GetWindowLong ( Handle , GWL_STYLE )
                    if ( ( AStyle and WS_HSCROLL ) <> 0 ) and ( ( AStyle and WS_VSCROLL ) <> 0 ) then:
                        W := GetSystemMetrics ( SM_CXVSCROLL )
                        H := GetSystemMetrics ( SM_CYHSCROLL )
                        InflateRect ( EmptyRect , - 2 , - 2 )
                        EmptyRect := Rect ( EmptyRect . Right - W , EmptyRect . Bottom - H , EmptyRect . Right , EmptyRect . Bottom )
                        FillRect ( DC , EmptyRect , GetSysColorBrush ( COLOR_BTNFACE ) )
                with DrawRect do:
                    ExcludeClipRect ( DC , Left + 2 , Top + 2 , Right - 2 , Bottom - 2 )
                Details := ThemeServices . GetElementDetails ( teEditTextNormal )
                DrawElement ( DC , Details , DrawRect , nil )
            finally:
                ReleaseDC ( Handle , DC )

procedure TWin32ThemeServices . InternalDrawParentBackground ( Window : HWND ; Target : HDC ; Bounds : PRect ):
    if ThemesEnabled then:
        DrawThemeParentBackground ( Window , Target , Bounds )
    else:
        inherited

procedure TWin32ThemeServices . DrawText ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ):
    var
        w : widestring
    if ThemesEnabled then:
        with Details do:
            w := UTF8ToUTF16 ( S )
            DrawThemeText ( Theme [ Element ] , DC , Part , State , PWideChar ( w ) , Length ( w ) , Flags , Flags2 , R )
    else:
        inherited

procedure TWin32ThemeServices . DrawText ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ):

    var
        FontUnderlineSave : boolean
        DC : HDC
        DCIndex : Integer
        ARect : TRect

    procedure SaveState:
        if DCIndex <> 0 then:
            exit
        DCIndex := SaveDC ( DC )

    procedure RestoreState:
        if DCIndex = 0 then:
            exit
        RestoreDC ( DC , DCIndex )

    function NotImplementedInXP : Boolean; inline:
        Result := ( ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) ) or ( Details . Element = teToolTip ) or ( Details . Element = teMenu )

    if ( NotImplementedInXP and ( WindowsVersion < wvVista ) ) or not ThemesEnabled then:
        FontUnderlineSave := TCanvas ( ACanvas ) . Font . Underline
        if ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) and ( Details . State = TREIS_HOT ) then:
            TCanvas ( ACanvas ) . Font . Underline := true
        inherited
        TCanvas ( ACanvas ) . Font . Underline := FontUnderlineSave
        Exit
    if ThemesEnabled then:
        // windows does not paint disabled toolbar text properly - the only way is
        // to fix it here with disabled button text
        if ( Details . Element = teToolBar ) and ( Details . State = TS_DISABLED ) then:
            Details := GetElementDetails ( tbPushButtonDisabled )

        DCIndex := 0
        DC := TCanvas ( ACanvas ) . Handle
        if TCanvas ( ACanvas ) . Font . IsDefault then:
            SaveState
            SelectObject ( DC , OnGetSystemFont ( ) )
        DrawText ( DC , Details , S , R , Flags , Flags2 )
        RestoreState
    else:
        inherited

procedure TWin32ThemeServices . DrawTextEx ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags : Cardinal ; Options : PDTTOpts ):
    var
        w : widestring
    if ThemesEnabled and ( DrawThemeTextEx <> nil ) then:
        with Details do:
            w := UTF8ToUTF16 ( S )
            DrawThemeTextEx ( Theme [ Element ] , DC , Part , State , PWideChar ( w ) , Length ( w ) , Flags , @ R , Options )
    else:
        DrawText ( DC , Details , S , R , Flags , 0 )

end.
