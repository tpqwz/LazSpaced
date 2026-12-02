// ------------------------------------------------------------------------------------//
//    TODO: write cool acknowledgement here                                            //
//                                                                                     //
// original file name ThemeSrv.pas changed to themes.pas to be compatible with delphi  //
// adapted for Lazarus by Lazarus Team                                                 //
// ------------------------------------------------------------------------------------//

//----------------------------------------------------------------------------------------------------------------------
// Windows XP Theme Manager is freeware. You may freely use it in any software, including commercial software, provided
// you accept the following conditions:
//
// 1) The software may not be included into component collections and similar compilations which are sold. If you want
//    to distribute this software for money then contact me first and ask for my permission.
// 2) My copyright notices in the source code may not be removed or modified.
// 3) If you modify and/or distribute the code to any third party then you must not veil the original author. It must
//    always be clearly identifiable that I, Mike Lischke, am the original author.
// Although it is not required it would be a nice move to recognize my work by adding a citation to the application's
// about box or a similar place.
//
// The original code is ThemeSrv.pas, released 03. February 2002.
//
// The initial developer of the original code is:
//   Mike Lischke (public@soft-gems.net, www.soft-gems.net).
//
// Portions created by Mike Lischke are
// (C) 2001-2005 Mike Lischke. All Rights Reserved.
//----------------------------------------------------------------------------------------------------------------------
//
// This unit contains the implementation of TThemeServices which is a designed to manage all necessary aspects of
// the Windows XP (and up) theme APIs. The component is responsible for loading and unloading of the theme DLL
// and offers properties and methods to test for various aspects of the theme APIs and to ease painting of themed
// window content.
//
// The TThemeServices class is designed to work for controls which need XP paint stuff. It does not manipulate
// any VCL class (for this task TThemeManager is responsible) and can be used standalone (also as general support
// tool in an application). Using the global ThemeServices function you can implicitely create and use a single
// instance of the class. Theme Manager uses the same approach.
//----------------------------------------------------------------------------------------------------------------------
// For version information and history see ThemeMgr.pas source file.
//----------------------------------------------------------------------------------------------------------------------

unit Themes

{$mode objfpc}
{$H+}

interface

// LCL  -  Controls cannot be used here to prevent circular references
// LazUtils
uses Classes , SysUtils , Types , Math , LCLType , Graphics , TmSchema , GraphType

type
    // These are all elements which can be themed.
    TThemedElement = ( teButton , teClock , teComboBox , teEdit , teExplorerBar , teHeader , teListView , teMenu , tePage , teProgress , teRebar , teScrollBar , teSpin , teStartPanel , teStatus , teTab , teTaskBand , teTaskBar , teToolBar , teToolTip , teTrackBar , teTrayNotify , teTreeview , teWindow )

    // 'Button' theme data
    // The root part of each element is sometimes used for special painting and does not
    // belong to a certain state.
    TThemedButton = ( tbButtonDontCare , tbButtonRoot , tbPushButtonNormal , tbPushButtonHot , tbPushButtonPressed , tbPushButtonDisabled , tbPushButtonDefaulted , tbRadioButtonUncheckedNormal , tbRadioButtonUncheckedHot , tbRadioButtonUncheckedPressed , tbRadioButtonUncheckedDisabled , tbRadioButtonCheckedNormal , tbRadioButtonCheckedHot , tbRadioButtonCheckedPressed , tbRadioButtonCheckedDisabled , tbCheckBoxUncheckedNormal , tbCheckBoxUncheckedHot , tbCheckBoxUncheckedPressed , tbCheckBoxUncheckedDisabled , tbCheckBoxCheckedNormal , tbCheckBoxCheckedHot , tbCheckBoxCheckedPressed , tbCheckBoxCheckedDisabled , tbCheckBoxMixedNormal , tbCheckBoxMixedHot , tbCheckBoxMixedPressed , tbCheckBoxMixedDisabled , tbGroupBoxNormal , tbGroupBoxDisabled , tbUserButton )

    // 'Clock' theme data
    TThemedClock = ( tcClockDontCare , tcClockRoot , tcTimeNormal )

    // 'ComboBox' theme data
    TThemedComboBox = ( tcComboBoxDontCare , tcComboBoxRoot , tcDropDownButtonNormal , tcDropDownButtonHot , tcDropDownButtonPressed , tcDropDownButtonDisabled )

    // 'Edit' theme data
    TThemedEdit = ( teEditDontCare , teEditRoot , teEditTextNormal , teEditTextHot , teEditTextSelected , teEditTextDisabled , teEditTextFocused , teEditTextReadOnly , teEditTextAssist , teEditCaret )

    // 'ExplorerBar' theme data
    TThemedExplorerBar = ( tebExplorerBarDontCare , tebExplorerBarRoot , tebHeaderBackgroundNormal , tebHeaderBackgroundHot , tebHeaderBackgroundPressed , tebHeaderCloseNormal , tebHeaderCloseHot , tebHeaderClosePressed , tebHeaderPinNormal , tebHeaderPinHot , tebHeaderPinPressed , tebHeaderPinSelectedNormal , tebHeaderPinSelectedHot , tebHeaderPinSelectedPressed , tebIEBarMenuNormal , tebIEBarMenuHot , tebIEBarMenuPressed , tebNormalGroupBackground , tebNormalGroupCollapseNormal , tebNormalGroupCollapseHot , tebNormalGroupCollapsePressed , tebNormalGroupExpandNormal , tebNormalGroupExpandHot , tebNormalGroupExpandPressed , tebNormalGroupHead , tebSpecialGroupBackground , tebSpecialGroupCollapseSpecial , tebSpecialGroupCollapseHot , tebSpecialGroupCollapsePressed , tebSpecialGroupExpandSpecial , tebSpecialGroupExpandHot , tebSpecialGroupExpandPressed , tebSpecialGroupHead )

    // 'Header' theme data
    TThemedHeader = ( thHeaderDontCare , thHeaderRoot , thHeaderItemNormal , thHeaderItemHot , thHeaderItemPressed , thHeaderItemLeftNormal , thHeaderItemLeftHot , thHeaderItemLeftPressed , thHeaderItemRightNormal , thHeaderItemRightHot , thHeaderItemRightPressed , thHeaderSortArrowSortedUp , thHeaderSortArrowSortedDown )

    // 'ListView' theme data
    TThemedListview = ( tlListviewDontCare , tlListviewRoot , tlListItemNormal , tlListItemHot , tlListItemSelected , tlListItemDisabled , tlListItemSelectedNotFocus , tlListGroup , tlListDetail , tlListSortDetail , tlEmptyText )

    // 'Menu' theme data
    TThemedMenu = ( tmMenuDontCare , tmMenuRoot , tmMenuItemNormal , tmMenuItemSelected , tmMenuItemDemoted , tmMenuDropDown , tmMenuBarItem , tmMenuBarDropDown , tmChevron , tmSeparator , tmBarBackgroundActive , tmBarBackgroundInactive , tmBarItemNormal , tmBarItemHot , tmBarItemPushed , tmBarItemDisabled , tmBarItemDisabledHot , tmBarItemDisabledPushed , tmPopupBackground , tmPopupBorders , tmPopupCheckMarkNormal , tmPopupCheckMarkDisabled , tmPopupBulletNormal , tmPopupBulletDisabled , tmPopupCheckBackgroundDisabled , tmPopupCheckBackgroundNormal , tmPopupCheckBackgroundBitmap , tmPopupGutter , tmPopupItemNormal , tmPopupItemHot , tmPopupItemDisabled , tmPopupItemDisabledHot , tmPopupSeparator , tmPopupSubmenuNormal , tmPopupSubmenuDisabled , tmSystemCloseNormal , tmSystemCloseDisabled , tmSystemMaximizeNormal , tmSystemMaximizeDisabled , tmSystemMinimizeNormal , tmSystemMinimizeDisabled , tmSystemRestoreNormal , tmSystemRestoreDisabled )

    // 'Page' theme data
    TThemedPage = ( tpPageDontCare , tpPageRoot , tpUpNormal , tpUpHot , tpUpPressed , tpUpDisabled , tpDownNormal , tpDownHot , tpDownPressed , tpDownDisabled , tpUpHorzNormal , tpUpHorzHot , tpUpHorzPressed , tpUpHorzDisabled , tpDownHorzNormal , tpDownHorzHot , tpDownHorzPressed , tpDownHorzDisabled )

    // 'Progress' theme data
    TThemedProgress = ( tpProgressDontCare , tpProgressRoot , tpBar , tpBarVert , tpChunk , tpChunkVert )

    // 'Rebar' theme data
    TThemedRebar = ( trRebarDontCare , trRebarRoot , trGripper , trGripperVert , trBandNormal , trBandHot , trBandPressed , trBandDisabled , trBandChecked , trBandHotChecked , trChevronNormal , trChevronHot , trChevronPressed , trChevronDisabled , trChevronVertNormal , trChevronVertHot , trChevronVertPressed , trChevronVertDisabled )

    // 'ScrollBar' theme data
    TThemedScrollBar = ( tsScrollBarDontCare , tsScrollBarRoot , tsArrowBtnUpNormal , tsArrowBtnUpHot , tsArrowBtnUpPressed , tsArrowBtnUpDisabled , tsArrowBtnDownNormal , tsArrowBtnDownHot , tsArrowBtnDownPressed , tsArrowBtnDownDisabled , tsArrowBtnLeftNormal , tsArrowBtnLeftHot , tsArrowBtnLeftPressed , tsArrowBtnLeftDisabled , tsArrowBtnRightNormal , tsArrowBtnRightHot , tsArrowBtnRightPressed , tsArrowBtnRightDisabled , tsThumbBtnHorzNormal , tsThumbBtnHorzHot , tsThumbBtnHorzPressed , tsThumbBtnHorzDisabled , tsThumbBtnVertNormal , tsThumbBtnVertHot , tsThumbBtnVertPressed , tsThumbBtnVertDisabled , tsLowerTrackHorzNormal , tsLowerTrackHorzHot , tsLowerTrackHorzPressed , tsLowerTrackHorzDisabled , tsUpperTrackHorzNormal , tsUpperTrackHorzHot , tsUpperTrackHorzPressed , tsUpperTrackHorzDisabled , tsLowerTrackVertNormal , tsLowerTrackVertHot , tsLowerTrackVertPressed , tsLowerTrackVertDisabled , tsUpperTrackVertNormal , tsUpperTrackVertHot , tsUpperTrackVertPressed , tsUpperTrackVertDisabled , tsGripperHorzNormal , tsGripperHorzHot , tsGripperHorzPressed , tsGripperHorzDisabled , tsGripperVertNormal , tsGripperVertHot , tsGripperVertPressed , tsGripperVertDisabled , tsSizeBoxRightAlign , tsSizeBoxLeftAlign )

    // 'Spin' theme data
    TThemedSpin = ( tsSpinDontCare , tsSpinRoot , tsUpNormal , tsUpHot , tsUpPressed , tsUpDisabled , tsDownNormal , tsDownHot , tsDownPressed , tsDownDisabled , tsUpHorzNormal , tsUpHorzHot , tsUpHorzPressed , tsUpHorzDisabled , tsDownHorzNormal , tsDownHorzHot , tsDownHorzPressed , tsDownHorzDisabled )

    // 'StartPanel' theme data
    TThemedStartPanel = ( tspStartPanelDontCare , tspStartPanelRoot , tspUserPane , tspMorePrograms , tspMoreProgramsArrowNormal , tspMoreProgramsArrowHot , tspMoreProgramsArrowPressed , tspProgList , tspProgListSeparator , tspPlacesList , tspPlacesListSeparator , tspLogOff , tspLogOffButtonsNormal , tspLogOffButtonsHot , tspLogOffButtonsPressed , tspUserPicture , tspPreview )

    // 'Status' theme data
    TThemedStatus = ( tsStatusDontCare , tsStatusRoot , tsPane , tsGripperPane , tsGripper )

    // 'Tab' theme data
    TThemedTab = ( ttTabDontCare , ttTabRoot , ttTabItemNormal , ttTabItemHot , ttTabItemSelected , ttTabItemDisabled , ttTabItemFocused , ttTabItemLeftEdgeNormal , ttTabItemLeftEdgeHot , ttTabItemLeftEdgeSelected , ttTabItemLeftEdgeDisabled , ttTabItemLeftEdgeFocused , ttTabItemRightEdgeNormal , ttTabItemRightEdgeHot , ttTabItemRightEdgeSelected , ttTabItemRightEdgeDisabled , ttTabItemRightEdgeFocused , ttTabItemBothEdgeNormal , ttTabItemBothEdgeHot , ttTabItemBothEdgeSelected , ttTabItemBothEdgeDisabled , ttTabItemBothEdgeFocused , ttTopTabItemNormal , ttTopTabItemHot , ttTopTabItemSelected , ttTopTabItemDisabled , ttTopTabItemFocused , ttTopTabItemLeftEdgeNormal , ttTopTabItemLeftEdgeHot , ttTopTabItemLeftEdgeSelected , ttTopTabItemLeftEdgeDisabled , ttTopTabItemLeftEdgeFocused , ttTopTabItemRightEdgeNormal , ttTopTabItemRightEdgeHot , ttTopTabItemRightEdgeSelected , ttTopTabItemRightEdgeDisabled , ttTopTabItemRightEdgeFocused , ttTopTabItemBothEdgeNormal , ttTopTabItemBothEdgeHot , ttTopTabItemBothEdgeSelected , ttTopTabItemBothEdgeDisabled , ttTopTabItemBothEdgeFocused , ttPane , ttBody )

    // 'TaskBand' theme data
    TThemedTaskBand = ( ttbTaskBandDontCare , ttbTaskBandRoot , ttbGroupCount , ttbFlashButton , ttpFlashButtonGroupMenu )

    // 'TaskBar' theme data
    TThemedTaskBar = ( ttTaskBarDontCare , ttTaskBarRoot , ttbTimeNormal )

    // 'ToolBar' theme data
    TThemedToolBar = ( ttbToolBarDontCare , ttbToolBarRoot , ttbButtonNormal , ttbButtonHot , ttbButtonPressed , ttbButtonDisabled , ttbButtonChecked , ttbButtonCheckedHot , ttbDropDownButtonNormal , ttbDropDownButtonHot , ttbDropDownButtonPressed , ttbDropDownButtonDisabled , ttbDropDownButtonChecked , ttbDropDownButtonCheckedHot , ttbSplitButtonNormal , ttbSplitButtonHot , ttbSplitButtonPressed , ttbSplitButtonDisabled , ttbSplitButtonChecked , ttbSplitButtonCheckedHot , ttbSplitButtonDropDownNormal , ttbSplitButtonDropDownHot , ttbSplitButtonDropDownPressed , ttbSplitButtonDropDownDisabled , ttbSplitButtonDropDownChecked , ttbSplitButtonDropDownCheckedHot , ttbSeparatorNormal , ttbSeparatorHot , ttbSeparatorPressed , ttbSeparatorDisabled , ttbSeparatorChecked , ttbSeparatorCheckedHot , ttbSeparatorVertNormal , ttbSeparatorVertHot , ttbSeparatorVertPressed , ttbSeparatorVertDisabled , ttbSeparatorVertChecked , ttbSeparatorVertCheckedHot )

    // 'ToolTip' theme data
    TThemedToolTip = ( tttToolTipDontCare , tttToolTipRoot , tttStandardNormal , tttStandardLink , tttStandardTitleNormal , tttStandardTitleLink , tttBaloonNormal , tttBaloonLink , tttBaloonTitleNormal , tttBaloonTitleLink , tttCloseNormal , tttCloseHot , tttClosePressed )

    // 'TrackBar' theme data
    TThemedTrackBar = ( ttbTrackBarDontCare , ttbTrackBarRoot , ttbTrack , ttbTrackVert , ttbThumbNormal , ttbThumbHot , ttbThumbPressed , ttbThumbFocused , ttbThumbDisabled , ttbThumbBottomNormal , ttbThumbBottomHot , ttbThumbBottomPressed , ttbThumbBottomFocused , ttbThumbBottomDisabled , ttbThumbTopNormal , ttbThumbTopHot , ttbThumbTopPressed , ttbThumbTopFocused , ttbThumbTopDisabled , ttbThumbVertNormal , ttbThumbVertHot , ttbThumbVertPressed , ttbThumbVertFocused , ttbThumbVertDisabled , ttbThumbLeftNormal , ttbThumbLeftHot , ttbThumbLeftPressed , ttbThumbLeftFocused , ttbThumbLeftDisabled , ttbThumbRightNormal , ttbThumbRightHot , ttbThumbRightPressed , ttbThumbRightFocused , ttbThumbRightDisabled , ttbThumbTics , ttbThumbTicsVert )

    // 'TrayNotify' theme data
    TThemedTrayNotify = ( ttnTrayNotifyDontCare , ttnTrayNotifyRoot , ttnBackground , ttnAnimBackground )

    // 'Treeview' theme data
    TThemedTreeview = ( ttTreeviewDontCare , ttTreeviewRoot , ttItemNormal , ttItemHot , ttItemSelected , ttItemDisabled , ttItemSelectedNotFocus , ttGlyphClosed , ttGlyphOpened , ttBranch , ttHotGlyphClosed , ttHotGlyphOpened )

    // 'Window' theme data
    TThemedWindow = ( twWindowDontCare , twWindowRoot , twCaptionActive , twCaptionInactive , twCaptionDisabled , twSmallCaptionActive , twSmallCaptionInactive , twSmallCaptionDisabled , twMinCaptionActive , twMinCaptionInactive , twMinCaptionDisabled , twSmallMinCaptionActive , twSmallMinCaptionInactive , twSmallMinCaptionDisabled , twMaxCaptionActive , twMaxCaptionInactive , twMaxCaptionDisabled , twSmallMaxCaptionActive , twSmallMaxCaptionInactive , twSmallMaxCaptionDisabled , twFrameLeftActive , twFrameLeftInactive , twFrameRightActive , twFrameRightInactive , twFrameBottomActive , twFrameBottomInactive , twSmallFrameLeftActive , twSmallFrameLeftInactive , twSmallFrameRightActive , twSmallFrameRightInactive , twSmallFrameBottomActive , twSmallFrameBottomInactive , twSysButtonNormal , twSysButtonHot , twSysButtonPushed , twSysButtonDisabled , twSysButtonInactive , twMDISysButtonNormal , twMDISysButtonHot , twMDISysButtonPushed , twMDISysButtonDisabled , twMDISysButtonInactive , twMinButtonNormal , twMinButtonHot , twMinButtonPushed , twMinButtonDisabled , twMinButtonInactive , twMDIMinButtonNormal , twMDIMinButtonHot , twMDIMinButtonPushed , twMDIMinButtonDisabled , twMDIMinButtonInactive , twMaxButtonNormal , twMaxButtonHot , twMaxButtonPushed , twMaxButtonDisabled , twMaxButtonInactive , twCloseButtonNormal , twCloseButtonHot , twCloseButtonPushed , twCloseButtonDisabled , twCloseButtonInactive , twSmallCloseButtonNormal , twSmallCloseButtonHot , twSmallCloseButtonPushed , twSmallCloseButtonDisabled , twSmallCloseButtonInactive , twMDICloseButtonNormal , twMDICloseButtonHot , twMDICloseButtonPushed , twMDICloseButtonDisabled , twMDICloseButtonInactive , twRestoreButtonNormal , twRestoreButtonHot , twRestoreButtonPushed , twRestoreButtonDisabled , twRestoreButtonInactive , twMDIRestoreButtonNormal , twMDIRestoreButtonHot , twMDIRestoreButtonPushed , twMDIRestoreButtonDisabled , twMDIRestoreButtonInactive , twHelpButtonNormal , twHelpButtonHot , twHelpButtonPushed , twHelpButtonDisabled , twHelpButtonInactive , twMDIHelpButtonNormal , twMDIHelpButtonHot , twMDIHelpButtonPushed , twMDIHelpButtonDisabled , twMDIHelpButtonInactive , twHorzScrollNormal , twHorzScrollHot , twHorzScrollPushed , twHorzScrollDisabled , twHorzThumbNormal , twHorzThumbHot , twHorzThumbPushed , twHorzThumbDisabled , twVertScrollNormal , twVertScrollHot , twVertScrollPushed , twVertScrollDisabled , twVertThumbNormal , twVertThumbHot , twVertThumbPushed , twVertThumbDisabled , twDialog , twCaptionSizingTemplate , twSmallCaptionSizingTemplate , twFrameLeftSizingTemplate , twSmallFrameLeftSizingTemplate , twFrameRightSizingTemplate , twSmallFrameRightSizingTemplate , twFrameBottomSizingTemplate , twSmallFrameBottomSizingTemplate )

    PThemedElementDetails = ^ TThemedElementDetails
    TThemedElementDetails = record:
        Element : TThemedElement
        Part , State : Integer

    // show images on buttons
    // show images on menus
    // use hot/down effects on (button) glyphs
    TThemeOption = ( toShowButtonImages , toShowMenuImages , toUseGlyphEffects )

    // TThemeServices is a small foot print class to provide the user with pure
    // Windows XP theme related abilities like painting elements and text or
    // retrieving certain info.
    TThemeServices = class ( TObject ):
        private
        FThemesAvailable , FUseThemes , FThemedControlsEnabled : Boolean
        FOnThemeChange : TNotifyEvent
        // Called when the current window theme has changed.
        FDottedBrush : HBrush

        function GetThemesEnabled : Boolean
        function GetDottedBrush : HBrush
        protected
        function InitThemes : Boolean; virtual;
        procedure UnloadThemeData; virtual;
        function UseThemes : Boolean; virtual;
        function ThemedControlsEnabled : Boolean; virtual;
        function InternalColorToRGB ( Details : TThemedElementDetails ; Color : LongInt ) : COLORREF; virtual;
        procedure InternalDrawParentBackground ( Window : HWND ; Target : HDC ; Bounds : PRect ); virtual;
        public
        constructor Create
        destructor Destroy; override;
        //Base implementation returns if average theme brightness is <= 90, overrides
        //per WS should return correct value (win32 registry, gtk3, cocoa). Qt, Qt5 and Qt6
        //does not have such method, so we calc average brightness from important colors.
        procedure IntfDoOnThemeChange; virtual;
        // state helpers
        function IsDarkTheme : boolean; virtual;
        function IsDisabled ( Details : TThemedElementDetails ) : Boolean
        function IsPushed ( Details : TThemedElementDetails ) : Boolean
        function IsHot ( Details : TThemedElementDetails ) : Boolean
        function IsChecked ( Details : TThemedElementDetails ) : Boolean
        function IsMixed ( Details : TThemedElementDetails ) : Boolean

        function GetElementDetails ( Detail : TThemedButton ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedClock ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedComboBox ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedEdit ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedExplorerBar ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedHeader ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedListView ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedMenu ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedPage ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedProgress ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedRebar ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedScrollBar ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedSpin ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedStartPanel ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedStatus ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedTab ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedTaskBand ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedTaskBar ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedToolBar ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedToolTip ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedTrackBar ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedTrayNotify ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedTreeview ) : TThemedElementDetails; overload;
        function GetElementDetails ( Detail : TThemedWindow ) : TThemedElementDetails; overload;
        function GetDetailSize ( Details : TThemedElementDetails ) : TSize; virtual; deprecated 'use GetDetailSizeForPPI';
        function GetDetailSizeForWindow ( Details : TThemedElementDetails ; const AWindow : HWND ) : TSize; virtual;
        function GetDetailSizeForPPI ( Details : TThemedElementDetails ; PPI : Integer ) : TSize; virtual;
        function GetDetailRegion ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ) : HRGN; virtual;
        function GetStockImage ( StockID : LongInt ; out Image , Mask : HBitmap ) : Boolean; virtual;
        function GetStockImage ( StockID : LongInt ; const AWidth , AHeight : Integer ; out Image , Mask : HBitmap ) : Boolean; virtual;
        function GetOption ( AOption : TThemeOption ) : Integer; virtual;
        function GetTextExtent ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; Flags : Cardinal ; BoundingRect : PRect ) : TRect; virtual;
        function ColorToRGB ( Color : LongInt ; Details : PThemedElementDetails = nil ) : COLORREF
        function ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect; virtual;
        procedure DrawEdge ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; Edge , Flags : Cardinal ; AContentRect : PRect = nil ); virtual;
        procedure DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect = nil ); virtual;
        procedure DrawIcon ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; himl : HIMAGELIST ; Index : Integer ); virtual; overload;
        procedure DrawIcon ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const P : TPoint ; AImageList : TPersistent ; Index : Integer ; AImageWidth : Integer = 0 ; ARefControl : TPersistent = nil ); virtual; overload;
        procedure DrawParentBackground ( Window : HWND ; Target : HDC ; Details : PThemedElementDetails ; OnlyIfTransparent : Boolean ; Bounds : PRect = nil )
        procedure DrawText ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ); virtual; overload;
        procedure DrawText ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ); virtual; overload;
        function HasTransparentParts ( Details : TThemedElementDetails ) : Boolean; virtual;
        procedure PaintBorder ( Control : TObject ; EraseLRCorner : Boolean ); virtual;
        procedure UpdateThemes

        property DottedBrush : HBRUSH read GetDottedBrush
        property ThemesAvailable : Boolean read FThemesAvailable
        property ThemesEnabled : Boolean read GetThemesEnabled

        property OnThemeChange : TNotifyEvent read FOnThemeChange write FOnThemeChange

function ThemeServices : TThemeServices
function ThemedElementDetailsEqual ( const D1 , D2 : TThemedElementDetails ) : Boolean
//----------------------------------------------------------------------------------------------------------------------

const
    // Do not modify the copyright in any way! Usage of this unit is prohibited without the copyright notice
    // in the compiled binary file.
    ThemeManagerCopyright : string = 'Theme manager © 2001-2005 Mike Lischke'
type
    TThemesImageDrawEvent = procedure ( AImageList : TPersistent ; ACanvas : TPersistent ; AX , AY , AIndex : Integer ; ADrawEffect : TGraphicsDrawEffect ; AImageWidth : Integer ; ARefControl : TPersistent )
var
    ThemesImageDrawEvent : TThemesImageDrawEvent = nil
    // set by unit ImgList if used

implementation

uses InterfaceBase , LCLIntf

//----------------------------------------------------------------------------------------------------------------------

function ThemeServices : TThemeServices:
    Result := WidgetSet . ThemeServices

function ThemedElementDetailsEqual ( const D1 , D2 : TThemedElementDetails ) : Boolean:
    Result := CompareMem ( @ D1 , @ D2 , SizeOf ( TThemedElementDetails ) )

//----------------- TThemeServices -------------------------------------------------------------------------------------

constructor TThemeServices . Create:
    FDottedBrush := 0

    FThemesAvailable := InitThemes
    UpdateThemes

//----------------------------------------------------------------------------------------------------------------------

destructor TThemeServices . Destroy:
    UnloadThemeData

    if FDottedBrush <> 0 then:
        DeleteObject ( FDottedBrush )

    inherited

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetThemesEnabled : Boolean:
    Result := FThemesAvailable and FUseThemes and FThemedControlsEnabled

function TThemeServices . GetDottedBrush : HBrush:
    const
        LineBitsDotted : array [ 0 .. 7 ] of Word = ( $55 , $AA , $55 , $AA , $55 , $AA , $55 , $AA )
    var
        DottedBitmap : HBitmap
    if FDottedBrush = 0 then:
        DottedBitmap := CreateBitmap ( 8 , 8 , 1 , 1 , @ LineBitsDotted )
        if DottedBitmap <> 0 then:
            FDottedBrush := CreatePatternBrush ( DottedBitmap )
            DeleteObject ( DottedBitmap )
    Result := FDottedBrush

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . IntfDoOnThemeChange:
    if Assigned ( FOnThemeChange ) then:
        FOnThemeChange ( Self )

function ColorBrightness ( AColor : TColor ) : Integer:
    var
        C : LongInt
        R , G , B : Integer
    C := ColorToRGB ( AColor )

    R := Red ( C )
    G := Green ( C )
    B := Blue ( C )

    //Perceived luminance, https://en.wikipedia.org/wiki/Rec._601
    Result := ( R * 299 + G * 587 + B * 114 ) div 1000

function TThemeServices . IsDarkTheme : boolean:
    var
        AvgBrightness : Integer
    //color importance order
    AvgBrightness := ( ColorBrightness ( clWindow ) * 4 + ColorBrightness ( clForm ) * 3 + ColorBrightness ( clBtnFace ) * 2 + ColorBrightness ( clMenu ) * 1 + ColorBrightness ( clBackground ) * 1 ) div 11

    //above 90 are grayish, non dark themes
    Result := AvgBrightness <= 90

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedButton ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teButton
    with Result do:
        case Detail of:
            tbPushButtonNormal .. tbPushButtonDefaulted:
                Part := BP_PUSHBUTTON
                Base := Ord ( tbPushButtonNormal )
            tbRadioButtonUncheckedNormal .. tbRadioButtonCheckedDisabled:
                Part := BP_RADIOBUTTON
                Base := Ord ( tbRadioButtonUncheckedNormal )
            tbCheckBoxUncheckedNormal .. tbCheckBoxMixedDisabled:
                Part := BP_CHECKBOX
                Base := Ord ( tbCheckBoxUncheckedNormal )
            tbGroupBoxNormal .. tbGroupBoxDisabled:
                Part := BP_GROUPBOX
                Base := Ord ( tbGroupBoxNormal )
            tbUserButton:
                Part := BP_USERBUTTON
                Base := Ord ( tbUserButton )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedClock ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teClock
    with Result do:
        case Detail of:
            tcTimeNormal:
                Part := CLP_TIME
                Base := Ord ( tcTimeNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedComboBox ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teComboBox
    with Result do:
        case Detail of:
            tcDropDownButtonNormal .. tcDropDownButtonDisabled:
                Part := CP_DROPDOWNBUTTON
                Base := Ord ( tcDropDownButtonNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedEdit ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teEdit
    with Result do:
        case Detail of:
            teEditTextNormal .. teEditTextAssist:
                Part := EP_EDITTEXT
                Base := Ord ( teEditTextNormal )
            teEditCaret:
                Part := EP_CARET
                Base := Ord ( teEditCaret )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedExplorerBar ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teExplorerBar
    with Result do:
        case Detail of:
            tebHeaderBackgroundNormal .. tebHeaderBackgroundPressed:
                Part := EBP_HEADERBACKGROUND
                Base := Ord ( tebHeaderBackgroundNormal )
            tebHeaderCloseNormal .. tebHeaderClosePressed:
                Part := EBP_HEADERCLOSE
                Base := Ord ( tebHeaderCloseNormal )
            tebHeaderPinNormal .. tebHeaderPinSelectedPressed:
                Part := EBP_HEADERPIN
                Base := Ord ( tebHeaderPinSelectedNormal )
            tebIEBarMenuNormal .. tebIEBarMenuPressed:
                Part := EBP_IEBARMENU
                Base := Ord ( tebIEBarMenuNormal )
            tebNormalGroupBackground:
                Part := EBP_NORMALGROUPBACKGROUND
                Base := Ord ( tebNormalGroupBackground )
            tebNormalGroupCollapseNormal .. tebNormalGroupCollapsePressed:
                Part := EBP_NORMALGROUPCOLLAPSE
                Base := Ord ( tebNormalGroupCollapseNormal )
            tebNormalGroupExpandNormal .. tebNormalGroupExpandPressed:
                Part := EBP_NORMALGROUPEXPAND
                Base := Ord ( tebNormalGroupExpandNormal )
            tebNormalGroupHead:
                Part := EBP_NORMALGROUPHEAD
                Base := Ord ( tebNormalGroupHead )
            tebSpecialGroupBackground:
                Part := EBP_SPECIALGROUPBACKGROUND
                Base := Ord ( tebSpecialGroupBackground )
            tebSpecialGroupCollapseSpecial .. tebSpecialGroupCollapsePressed:
                Part := EBP_SPECIALGROUPCOLLAPSE
                Base := Ord ( tebSpecialGroupCollapseSpecial )
            tebSpecialGroupExpandSpecial .. tebSpecialGroupExpandPressed:
                Part := EBP_SPECIALGROUPEXPAND
                Base := Ord ( tebSpecialGroupExpandSpecial )
            tebSpecialGroupHead:
                Part := EBP_SPECIALGROUPHEAD
                Base := Ord ( tebSpecialGroupHead )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedHeader ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teHeader
    with Result do:
        case Detail of:
            thHeaderItemNormal .. thHeaderItemPressed:
                Part := HP_HEADERITEM
                Base := Ord ( thHeaderItemNormal )
            thHeaderItemLeftNormal .. thHeaderItemLeftPressed:
                Part := HP_HEADERITEMLEFT
                Base := Ord ( thHeaderItemLeftNormal )
            thHeaderItemRightNormal .. thHeaderItemRightPressed:
                Part := HP_HEADERITEMRIGHT
                Base := Ord ( thHeaderItemRightNormal )
            thHeaderSortArrowSortedUp .. thHeaderSortArrowSortedDown:
                Part := HP_HEADERSORTARROW
                Base := Ord ( thHeaderSortArrowSortedUp )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedListView ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teListView
    with Result do:
        case Detail of:
            tlListItemNormal .. tlListItemSelectedNotFocus:
                Part := LVP_LISTITEM
                Base := Ord ( tlListItemNormal )
            tlListGroup:
                Part := LVP_LISTGROUP
                Base := Ord ( tlListGroup )
            tlListDetail:
                Part := LVP_LISTDETAIL
                Base := Ord ( tlListDetail )
            tlListSortDetail:
                Part := LVP_LISTSORTEDDETAIL
                Base := Ord ( tlListSortDetail )
            tlEmptyText:
                Part := LVP_EMPTYTEXT
                Base := Ord ( tlEmptyText )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedMenu ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teMenu
    with Result do:
        case Detail of:
            tmMenuItemNormal .. tmMenuItemDemoted:
                Part := MENU_MENUITEM_TMSCHEMA
                Base := Ord ( tmMenuItemNormal )
            tmMenuDropDown:
                Part := MENU_MENUDROPDOWN_TMSCHEMA
                Base := Ord ( tmMenuDropDown )
            tmMenuBarItem:
                Part := MENU_MENUBARITEM_TMSCHEMA
                Base := Ord ( tmMenuBarItem )
            tmMenuBarDropDown:
                Part := MENU_MENUBARDROPDOWN_TMSCHEMA
                Base := Ord ( tmMenuBarDropDown )
            tmChevron:
                Part := MENU_CHEVRON_TMSCHEMA
                Base := Ord ( tmChevron )
            tmSeparator:
                Part := MENU_SEPARATOR_TMSCHEMA
                Base := Ord ( tmSeparator )
            tmBarBackgroundActive .. tmBarBackgroundInactive:
                Part := MENU_BARBACKGROUND
                Base := Ord ( tmBarBackgroundActive )
            tmBarItemNormal .. tmBarItemDisabledPushed:
                Part := MENU_BARITEM
                Base := Ord ( tmBarItemNormal )
            tmPopupBackground:
                Part := MENU_POPUPBACKGROUND
                Base := Ord ( tmPopupBackground )
            tmPopupBorders:
                Part := MENU_POPUPBORDERS
                Base := Ord ( tmPopupBorders )
            tmPopupCheckMarkNormal .. tmPopupBulletDisabled:
                Part := MENU_POPUPCHECK
                Base := Ord ( tmPopupCheckMarkNormal )
            tmPopupCheckBackgroundDisabled .. tmPopupCheckBackgroundBitmap:
                Part := MENU_POPUPCHECKBACKGROUND
                Base := Ord ( tmPopupCheckBackgroundDisabled )
            tmPopupGutter:
                Part := MENU_POPUPGUTTER
                Base := Ord ( tmPopupGutter )
            tmPopupItemNormal .. tmPopupItemDisabledHot:
                Part := MENU_POPUPITEM
                Base := Ord ( tmPopupItemNormal )
            tmPopupSeparator:
                Part := MENU_POPUPSEPARATOR
                Base := Ord ( tmPopupSeparator )
            tmPopupSubmenuNormal .. tmPopupSubmenuDisabled:
                Part := MENU_POPUPSUBMENU
                Base := Ord ( tmPopupSubmenuNormal )
            tmSystemCloseNormal .. tmSystemCloseDisabled:
                Part := MENU_SYSTEMCLOSE
                Base := Ord ( tmSystemCloseNormal )
            tmSystemMaximizeNormal .. tmSystemMaximizeDisabled:
                Part := MENU_SYSTEMMAXIMIZE
                Base := Ord ( tmSystemMaximizeNormal )
            tmSystemMinimizeNormal .. tmSystemMinimizeDisabled:
                Part := MENU_SYSTEMMINIMIZE
                Base := Ord ( tmSystemMinimizeNormal )
            tmSystemRestoreNormal .. tmSystemRestoreDisabled:
                Part := MENU_SYSTEMRESTORE
                Base := Ord ( tmSystemRestoreNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedPage ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := tePage
    with Result do:
        case Detail of:
            tpUpNormal .. tpUpDisabled:
                Part := PGRP_UP
                Base := Ord ( tpUpNormal )
            tpDownNormal .. tpDownDisabled:
                Part := PGRP_DOWN
                Base := Ord ( tpDownNormal )
            tpUpHorzNormal .. tpUpHorzDisabled:
                Part := PGRP_UPHORZ
                Base := Ord ( tpUpHorzNormal )
            tpDownHorzNormal .. tpDownHorzDisabled:
                Part := PGRP_DOWNHORZ
                Base := Ord ( tpDownHorzNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedProgress ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teProgress
    with Result do:
        case Detail of:
            tpBar:
                Part := PP_BAR
                Base := Ord ( tpBar )
            tpBarVert:
                Part := PP_BARVERT
                Base := Ord ( tpBarVert )
            tpChunk:
                Part := PP_CHUNK
                Base := Ord ( tpChunk )
            tpChunkVert:
                Part := PP_CHUNKVERT
                Base := Ord ( tpChunkVert )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedRebar ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teRebar
    with Result do:
        case Detail of:
            trGripper:
                Part := RP_GRIPPER
                Base := Ord ( trGripper )
            trGripperVert:
                Part := RP_GRIPPERVERT
                Base := Ord ( trGripperVert )
            trBandNormal .. trBandHotChecked:
                Part := RP_BAND
                Base := Ord ( trBandNormal )
            trChevronNormal .. trChevronDisabled:
                Part := RP_CHEVRON
                Base := Ord ( trChevronNormal )
            trChevronVertNormal .. trChevronVertDisabled:
                Part := RP_CHEVRONVERT
                Base := Ord ( trChevronVertNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedScrollBar ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teScrollBar
    with Result do:
        case Detail of:
            tsArrowBtnUpNormal .. tsArrowBtnRightDisabled:
                Part := SBP_ARROWBTN
                Base := Ord ( tsArrowBtnUpNormal )
            tsThumbBtnHorzNormal .. tsThumbBtnHorzDisabled:
                Part := SBP_THUMBBTNHORZ
                Base := Ord ( tsThumbBtnHorzNormal )
            tsThumbBtnVertNormal .. tsThumbBtnVertDisabled:
                Part := SBP_THUMBBTNVERT
                Base := Ord ( tsThumbBtnVertNormal )
            tsLowerTrackHorzNormal .. tsLowerTrackHorzDisabled:
                Part := SBP_LOWERTRACKHORZ
                Base := Ord ( tsLowerTrackHorzNormal )
            tsUpperTrackHorzNormal .. tsUpperTrackHorzDisabled:
                Part := SBP_UPPERTRACKHORZ
                Base := Ord ( tsUpperTrackHorzNormal )
            tsLowerTrackVertNormal .. tsLowerTrackVertDisabled:
                Part := SBP_LOWERTRACKVERT
                Base := Ord ( tsLowerTrackVertNormal )
            tsUpperTrackVertNormal .. tsUpperTrackVertDisabled:
                Part := SBP_UPPERTRACKVERT
                Base := Ord ( tsUpperTrackVertNormal )
            tsGripperHorzNormal .. tsGripperHorzDisabled:
                Part := SBP_GRIPPERHORZ
                Base := Ord ( tsGripperHorzNormal )
            tsGripperVertNormal .. tsGripperVertDisabled:
                Part := SBP_GRIPPERVERT
                Base := Ord ( tsGripperVertNormal )
            tsSizeBoxRightAlign .. tsSizeBoxLeftAlign:
                Part := SBP_SIZEBOX
                Base := Ord ( tsSizeBoxRightAlign )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedSpin ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teSpin
    with Result do:
        case Detail of:
            tsUpNormal .. tsUpDisabled:
                Part := SPNP_UP
                Base := Ord ( tsUpNormal )
            tsDownNormal .. tsDownDisabled:
                Part := SPNP_DOWN
                Base := Ord ( tsDownNormal )
            tsUpHorzNormal .. tsUpHorzDisabled:
                Part := SPNP_UPHORZ
                Base := Ord ( tsUpHorzNormal )
            tsDownHorzNormal .. tsDownHorzDisabled:
                Part := SPNP_DOWNHORZ
                Base := Ord ( tsDownHorzNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedStartPanel ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teStartPanel
    with Result do:
        case Detail of:
            tspUserPane:
                Part := SPP_USERPANE
                Base := Ord ( tspUserPane )
            tspMorePrograms:
                Part := SPP_MOREPROGRAMS
                Base := Ord ( tspMorePrograms )
            tspMoreProgramsArrowNormal .. tspMoreProgramsArrowPressed:
                Part := SPP_MOREPROGRAMSARROW
                Base := Ord ( tspMoreProgramsArrowNormal )
            tspProgList:
                Part := SPP_PROGLIST
                Base := Ord ( tspProgList )
            tspProgListSeparator:
                Part := SPP_PROGLISTSEPARATOR
                Base := Ord ( tspProgListSeparator )
            tspPlacesList:
                Part := SPP_PLACESLIST
                Base := Ord ( tspPlacesList )
            tspPlacesListSeparator:
                Part := SPP_PLACESLISTSEPARATOR
                Base := Ord ( tspPlacesListSeparator )
            tspLogOff:
                Part := SPP_LOGOFF
                Base := Ord ( tspLogOff )
            tspLogOffButtonsNormal .. tspLogOffButtonsPressed:
                Part := SPP_LOGOFFBUTTONS
                Base := Ord ( tspLogOffButtonsNormal )
            tspUserPicture:
                Part := SPP_USERPICTURE
                Base := Ord ( tspUserPicture )
            tspPreview:
                Part := SPP_PREVIEW
                Base := Ord ( tspPreview )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedStatus ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teStatus
    with Result do:
        case Detail of:
            tsPane:
                Part := SP_PANE
                Base := Ord ( tsPane )
            tsGripperPane:
                Part := SP_GRIPPERPANE
                Base := Ord ( tsGripperPane )
            tsGripper:
                Part := SP_GRIPPER
                Base := Ord ( tsGripper )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedTab ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teTab
    with Result do:
        case Detail of:
            ttTabItemNormal .. ttTabItemFocused:
                Part := TABP_TABITEM
                Base := Ord ( ttTabItemNormal )
            ttTabItemLeftEdgeNormal .. ttTabItemLeftEdgeFocused:
                Part := TABP_TABITEMLEFTEDGE
                Base := Ord ( ttTabItemLeftEdgeNormal )
            ttTabItemRightEdgeNormal .. ttTabItemRightEdgeFocused:
                Part := TABP_TABITEMRIGHTEDGE
                Base := Ord ( ttTabItemRightEdgeNormal )
            ttTabItemBothEdgeNormal .. ttTabItemBothEdgeFocused:
                Part := TABP_TABITEMBOTHEDGE
                Base := Ord ( ttTabItemBothEdgeNormal )
            ttTopTabItemNormal .. ttTopTabItemFocused:
                Part := TABP_TOPTABITEM
                Base := Ord ( ttTopTabItemNormal )
            ttTopTabItemLeftEdgeNormal .. ttTopTabItemLeftEdgeFocused:
                Part := TABP_TOPTABITEMLEFTEDGE
                Base := Ord ( ttTopTabItemLeftEdgeNormal )
            ttTopTabItemRightEdgeNormal .. ttTopTabItemRightEdgeFocused:
                Part := TABP_TOPTABITEMRIGHTEDGE
                Base := Ord ( ttTopTabItemRightEdgeNormal )
            ttTopTabItemBothEdgeNormal .. ttTopTabItemBothEdgeFocused:
                Part := TABP_TOPTABITEMBOTHEDGE
                Base := Ord ( ttTopTabItemBothEdgeNormal )
            ttPane:
                Part := TABP_PANE
                Base := Ord ( ttPane )
            ttBody:
                Part := TABP_BODY
                Base := Ord ( ttBody )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedTaskBand ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teTaskBand
    with Result do:
        case Detail of:
            ttbGroupCount:
                Part := TDP_GROUPCOUNT
                Base := Ord ( ttbGroupCount )
            ttbFlashButton:
                Part := TDP_FLASHBUTTON
                Base := Ord ( ttbFlashButton )
            ttpFlashButtonGroupMenu:
                Part := TDP_FLASHBUTTONGROUPMENU
                Base := Ord ( ttpFlashButtonGroupMenu )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedTaskBar ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teTaskBar
    with Result do:
        case Detail of:
            ttbTimeNormal:
                Part := CLP_TIME
                Base := Ord ( ttbTimeNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedToolBar ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teToolBar
    with Result do:
        case Detail of:
            ttbButtonNormal .. ttbButtonCheckedHot:
                Part := TP_BUTTON
                Base := Ord ( ttbButtonNormal )
            ttbDropDownButtonNormal .. ttbDropDownButtonCheckedHot:
                Part := TP_DROPDOWNBUTTON
                Base := Ord ( ttbDropDownButtonNormal )
            ttbSplitButtonNormal .. ttbSplitButtonCheckedHot:
                Part := TP_SPLITBUTTON
                Base := Ord ( ttbSplitButtonNormal )
            ttbSplitButtonDropDownNormal .. ttbSplitButtonDropDownCheckedHot:
                Part := TP_SPLITBUTTONDROPDOWN
                Base := Ord ( ttbSplitButtonDropDownNormal )
            ttbSeparatorNormal .. ttbSeparatorCheckedHot:
                Part := TP_SEPARATOR
                Base := Ord ( ttbSeparatorNormal )
            ttbSeparatorVertNormal .. ttbSeparatorVertCheckedHot:
                Part := TP_SEPARATORVERT
                Base := Ord ( ttbSeparatorVertNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedToolTip ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teToolTip
    with Result do:
        case Detail of:
            tttStandardNormal .. tttStandardLink:
                Part := TTP_STANDARD
                Base := Ord ( tttStandardNormal )
            tttStandardTitleNormal .. tttStandardTitleLink:
                Part := TTP_STANDARDTITLE
                Base := Ord ( tttStandardTitleNormal )
            tttBaloonNormal .. tttBaloonLink:
                Part := TTP_BALLOON
                Base := Ord ( tttBaloonNormal )
            tttBaloonTitleNormal .. tttBaloonTitleLink:
                Part := TTP_BALLOONTITLE
                Base := Ord ( tttBaloonTitleNormal )
            tttCloseNormal .. tttClosePressed:
                Part := TTP_CLOSE
                Base := Ord ( tttCloseNormal )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedTrackBar ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teTrackBar
    with Result do:
        case Detail of:
            ttbTrack:
                Part := TKP_TRACK
                Base := Ord ( ttbTrack )
            ttbTrackVert:
                Part := TKP_TRACKVERT
                Base := Ord ( ttbTrackVert )
            ttbThumbNormal .. ttbThumbDisabled:
                Part := TKP_THUMB
                Base := Ord ( ttbThumbNormal )
            ttbThumbBottomNormal .. ttbThumbBottomDisabled:
                Part := TKP_THUMBBOTTOM
                Base := Ord ( ttbThumbBottomNormal )
            ttbThumbTopNormal .. ttbThumbTopDisabled:
                Part := TKP_THUMBTOP
                Base := Ord ( ttbThumbTopNormal )
            ttbThumbVertNormal .. ttbThumbVertDisabled:
                Part := TKP_THUMBVERT
                Base := Ord ( ttbThumbVertNormal )
            ttbThumbLeftNormal .. ttbThumbLeftDisabled:
                Part := TKP_THUMBLEFT
                Base := Ord ( ttbThumbLeftNormal )
            ttbThumbRightNormal .. ttbThumbRightDisabled:
                Part := TKP_THUMBRIGHT
                Base := Ord ( ttbThumbRightNormal )
            ttbThumbTics:
                Part := TKP_TICS
                Base := Ord ( ttbThumbTics )
            ttbThumbTicsVert:
                Part := TKP_TICSVERT
                Base := Ord ( ttbThumbTicsVert )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedTrayNotify ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teTrayNotify
    with Result do:
        case Detail of:
            ttnBackground:
                Part := TNP_BACKGROUND
                Base := Ord ( ttnBackground )
            ttnAnimBackground:
                Part := TNP_ANIMBACKGROUND
                Base := Ord ( ttnAnimBackground )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedTreeview ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teTreeView
    with Result do:
        case Detail of:
            ttItemNormal .. ttItemSelectedNotFocus:
                Part := TVP_TREEITEM
                Base := Ord ( ttItemNormal )
            ttGlyphClosed .. ttGlyphOpened:
                Part := TVP_GLYPH
                Base := Ord ( ttGlyphClosed )
            ttBranch:
                Part := TVP_BRANCH
                Base := Ord ( ttBranch )
            ttHotGlyphClosed .. ttHotGlyphOpened:
                Part := TVP_HOTGLYPH
                Base := Ord ( ttHotGlyphClosed )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . GetElementDetails ( Detail : TThemedWindow ) : TThemedElementDetails:
    var
        Base : Integer
    Result . Element := teWindow
    with Result do:
        case Detail of:
            twCaptionActive .. twCaptionDisabled:
                Part := WP_CAPTION
                Base := Ord ( twCaptionActive )
            twSmallCaptionActive .. twSmallCaptionDisabled:
                Part := WP_SMALLCAPTION
                Base := Ord ( twSmallCaptionActive )
            twMinCaptionActive .. twMinCaptionDisabled:
                Part := WP_MINCAPTION
                Base := Ord ( twMinCaptionActive )
            twSmallMinCaptionActive .. twSmallMinCaptionDisabled:
                Part := WP_SMALLMINCAPTION
                Base := Ord ( twSmallMinCaptionActive )
            twMaxCaptionActive .. twMaxCaptionDisabled:
                Part := WP_MAXCAPTION
                Base := Ord ( twMaxCaptionActive )
            twSmallMaxCaptionActive .. twSmallMaxCaptionDisabled:
                Part := WP_SMALLMAXCAPTION
                Base := Ord ( twSmallMaxCaptionActive )
            twFrameLeftActive .. twFrameLeftInactive:
                Part := WP_FRAMELEFT
                Base := Ord ( twFrameLeftActive )
            twFrameRightActive .. twFrameRightInactive:
                Part := WP_FRAMERIGHT
                Base := Ord ( twFrameRightActive )
            twFrameBottomActive .. twFrameBottomInactive:
                Part := WP_FRAMEBOTTOM
                Base := Ord ( twFrameBottomActive )
            twSmallFrameLeftActive .. twSmallFrameLeftInactive:
                Part := WP_SMALLFRAMELEFT
                Base := Ord ( twSmallFrameLeftActive )
            twSmallFrameRightActive .. twSmallFrameRightInactive:
                Part := WP_SMALLFRAMERIGHT
                Base := Ord ( twSmallFrameRightActive )
            twSmallFrameBottomActive .. twSmallFrameBottomInactive:
                Part := WP_SMALLFRAMEBOTTOM
                Base := Ord ( twSmallFrameBottomActive )
            twSysButtonNormal .. twSysButtonInactive:
                Part := WP_SYSBUTTON
                Base := Ord ( twSysButtonNormal )
            twMDISysButtonNormal .. twMDISysButtonInactive:
                Part := WP_MDISYSBUTTON
                Base := Ord ( twMDISysButtonNormal )
            twMinButtonNormal .. twMinButtonInactive:
                Part := WP_MINBUTTON
                Base := Ord ( twMinButtonNormal )
            twMDIMinButtonNormal .. twMDIMinButtonInactive:
                Part := WP_MDIMINBUTTON
                Base := Ord ( twMDIMinButtonNormal )
            twMaxButtonNormal .. twMaxButtonInactive:
                Part := WP_MAXBUTTON
                Base := Ord ( twMaxButtonNormal )
            twCloseButtonNormal .. twCloseButtonInactive:
                Part := WP_CLOSEBUTTON
                Base := Ord ( twCloseButtonNormal )
            twSmallCloseButtonNormal .. twSmallCloseButtonInactive:
                Part := WP_SMALLCLOSEBUTTON
                Base := Ord ( twSmallCloseButtonNormal )
            twMDICloseButtonNormal .. twMDICloseButtonInactive:
                Part := WP_MDICLOSEBUTTON
                Base := Ord ( twMDICloseButtonNormal )
            twRestoreButtonNormal .. twRestoreButtonInactive:
                Part := WP_RESTOREBUTTON
                Base := Ord ( twRestoreButtonNormal )
            twMDIRestoreButtonNormal .. twMDIRestoreButtonInactive:
                Part := WP_MDIRESTOREBUTTON
                Base := Ord ( twMDIRestoreButtonNormal )
            twHelpButtonNormal .. twHelpButtonInactive:
                Part := WP_HELPBUTTON
                Base := Ord ( twHelpButtonNormal )
            twMDIHelpButtonNormal .. twMDIHelpButtonInactive:
                Part := WP_MDIHELPBUTTON
                Base := Ord ( twMDIHelpButtonNormal )
            twHorzScrollNormal .. twHorzScrollDisabled:
                Part := WP_HORZSCROLL
                Base := Ord ( twHorzScrollNormal )
            twHorzThumbNormal .. twHorzThumbDisabled:
                Part := WP_HORZTHUMB
                Base := Ord ( twHorzThumbNormal )
            twVertScrollNormal .. twVertScrollDisabled:
                Part := WP_VERTSCROLL
                Base := Ord ( twVertScrollNormal )
            twVertThumbNormal .. twVertThumbDisabled:
                Part := WP_VERTTHUMB
                Base := Ord ( twVertThumbNormal )
            twDialog:
                Part := WP_DIALOG
                Base := Ord ( twDialog )
            twCaptionSizingTemplate:
                Part := WP_CAPTIONSIZINGTEMPLATE
                Base := Ord ( twCaptionSizingTemplate )
            twSmallCaptionSizingTemplate:
                Part := WP_SMALLCAPTIONSIZINGTEMPLATE
                Base := Ord ( twSmallCaptionSizingTemplate )
            twFrameLeftSizingTemplate:
                Part := WP_FRAMELEFTSIZINGTEMPLATE
                Base := Ord ( twFrameLeftSizingTemplate )
            twSmallFrameLeftSizingTemplate:
                Part := WP_SMALLFRAMELEFTSIZINGTEMPLATE
                Base := Ord ( twSmallFrameLeftSizingTemplate )
            twFrameRightSizingTemplate:
                Part := WP_FRAMERIGHTSIZINGTEMPLATE
                Base := Ord ( twFrameRightSizingTemplate )
            twSmallFrameRightSizingTemplate:
                Part := WP_SMALLFRAMERIGHTSIZINGTEMPLATE
                Base := Ord ( twSmallFrameRightSizingTemplate )
            twFrameBottomSizingTemplate:
                Part := WP_FRAMEBOTTOMSIZINGTEMPLATE
                Base := Ord ( twFrameBottomSizingTemplate )
            twSmallFrameBottomSizingTemplate:
                Part := WP_SMALLFRAMEBOTTOMSIZINGTEMPLATE
                Base := Ord ( twSmallFrameBottomSizingTemplate )
            else:
                Part := 0
                Base := 0
        State := Ord ( Detail ) - Base + 1

function TThemeServices . GetDetailSize ( Details : TThemedElementDetails ) : TSize:
    Result := GetDetailSizeForPPI ( Details , ScreenInfo . PixelsPerInchX )

function TThemeServices . GetDetailSizeForPPI ( Details : TThemedElementDetails ; PPI : Integer ) : TSize:
    // default values here
    // -1 mean that we do not know size of detail
    Result := Size ( - 1 , - 1 )
    case Details . Element of:
        teButton:
            if Details . Part in [ BP_RADIOBUTTON , BP_CHECKBOX ] then:
                Result := Size ( 13 , 13 )
            else if Details . Part = BP_PUSHBUTTON then:
                Result := Size ( 75 , 23 )
        teRebar:
            if Details . Part = RP_GRIPPER then:
                Result . cy := 30
            else if Details . Part = RP_GRIPPERVERT then:
                Result . cx := 30
        teToolBar:
            if Details . Part in [ TP_SPLITBUTTONDROPDOWN , TP_DROPDOWNBUTTON ] then:
                Result . cx := 12
        teTreeView:
            if Details . Part in [ TVP_GLYPH , TVP_HOTGLYPH ] then:
                Result := Size ( 9 , 9 )
        teWindow:
            if Details . Part in [ WP_SMALLCLOSEBUTTON , WP_MDICLOSEBUTTON , WP_MDIHELPBUTTON , WP_MDIMINBUTTON , WP_MDIRESTOREBUTTON , WP_MDISYSBUTTON ] then:
                Result := Size ( 9 , 9 )
        teHeader:
            if Details . Part in [ HP_HEADERSORTARROW ] then:
                Result := Size ( 8 , 5 )
    if ( Result . cx > 0 ) then:
        Result . cx := MulDiv ( Result . cx , PPI , 96 )
    if ( Result . cy > 0 ) then:
        Result . cy := MulDiv ( Result . cy , PPI , 96 )

function TThemeServices . GetDetailSizeForWindow ( Details : TThemedElementDetails ; const AWindow : HWND ) : TSize:
    Result := GetDetailSizeForPPI ( Details , ScreenInfo . PixelsPerInchX )

function TThemeServices . GetDetailRegion ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ) : HRGN:
    Result := 0

function TThemeServices . GetStockImage ( StockID : LongInt ; out Image , Mask : HBitmap ) : Boolean:
    Result := False

function TThemeServices . GetStockImage ( StockID : LongInt ; const AWidth , AHeight : Integer ; out Image , Mask : HBitmap ) : Boolean:
    Result := False

function TThemeServices . GetOption ( AOption : TThemeOption ) : Integer:
    case AOption of:
        toShowButtonImages:
            Result := 1
        toShowMenuImages:
            Result := 1
        toUseGlyphEffects:
            // toUseGlyphEffects seems to be OS-dependent.
            //   Linux: yes
            //   Win, OSX: no
            {$IFDEF LINUX}
            Result := 1
            {$ELSE}
            Result := 0
            {$ENDIF}
        else:
            Result := 0

function TThemeServices . GetTextExtent ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; Flags : Cardinal ; BoundingRect : PRect ) : TRect:
    if Assigned ( BoundingRect ) then:
        Result := BoundingRect ^
    else:
        Result := Rect ( 0 , 0 , 0 , 0 )
    LCLIntf . DrawText ( DC , PChar ( S ) , Length ( S ) , Result , DT_CALCRECT or Flags )

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . ColorToRGB ( Color : LongInt ; Details : PThemedElementDetails = nil ) : COLORREF:
    if ( Color and $80000000 = 0 ) then:
        Result := Color
    else if Details = nil then:
        Result := Graphics . ColorToRGB ( Color )
    else:
        Result := InternalColorToRGB ( Details ^ , Color )

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect:
    Result := BoundingRect
    if Details . Element in [ teHeader , teButton ] then:
        InflateRect ( Result , - 2 , - 2 )
    else:
        InflateRect ( Result , - 1 , - 1 )

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . DrawEdge ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; Edge , Flags : Cardinal ; AContentRect : PRect = nil ):
    var
        ARect : TRect
    // deafult painting
    ARect := R
    WidgetSet . DrawEdge ( DC , ARect , Edge , Flags )
    if ( Flags and DFCS_ADJUSTRECT <> 0 ) and ( AContentRect <> nil ) then:
        AContentRect ^ := R

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect = nil ):

    procedure DrawDropDownArrow ( const DropDownButtonRect : TRect ):
        const
            cArrowWidth = 10
        var
            ArrowRect : TRect
            Points : array [ 1 .. 3 ] of TPoint
            OldBrush , Brush : HBrush
        ArrowRect := DropDownButtonRect
        ArrowRect . Left := ( DropDownButtonRect . Left + DropDownButtonRect . Right - cArrowWidth - 1 ) div 2
        ArrowRect . Right := ArrowRect . Left + cArrowWidth
        ArrowRect . Left := ArrowRect . Left + 3
        ArrowRect . Right := Max ( ArrowRect . Right - 3 , ArrowRect . Left )
        ArrowRect . Top := ( DropDownButtonRect . Top + DropDownButtonRect . Bottom + ArrowRect . Left - ArrowRect . Right ) div 2
        ArrowRect . Bottom := ArrowRect . Top + Min ( 2 , ArrowRect . Right - ArrowRect . Left )
        Points [ 1 ] := Point ( ArrowRect . Left , ArrowRect . Top )
        Points [ 2 ] := Point ( ( ArrowRect . Left + ArrowRect . Right ) div 2 , ArrowRect . Bottom )
        Points [ 3 ] := Point ( ArrowRect . Right , ArrowRect . Top )
        Brush := CreateSolidBrush ( clBlack )
        OldBrush := SelectObject ( DC , Brush )
        Polygon ( Dc , @ Points [ 1 ] , 3 , False )
        DeleteObject ( SelectObject ( DC , OldBrush ) )

    procedure DrawVLine ( ARect : TRect ):
        ARect . Left := ( ( ARect . Left + ARect . Right ) div 2 ) - 1
        ARect . Right := ARect . Left + 2
        inc ( ARect . Top , 2 )
        inc ( ARect . Bottom , 2 )
        LCLIntf . DrawEdge ( DC , ARect , EDGE_ETCHED , BF_LEFT )

    procedure DrawHLine ( ARect : TRect ):
        ARect . Top := ( ( ARect . Top + ARect . Bottom ) div 2 ) - 1
        ARect . Bottom := ARect . Top + 2
        inc ( ARect . Left , 2 )
        inc ( ARect . Right , 2 )
        LCLIntf . DrawEdge ( DC , ARect , EDGE_ETCHED , BF_LEFT )

    procedure FillWithColor ( ARect : TRect ; AColor : TColor ):
        var
            Brush : HBrush
        Brush := CreateSolidBrush ( ColorToRGB ( AColor ) )
        FillRect ( DC , ARect , Brush )
        DeleteObject ( Brush )

    procedure FillWithDottedBrush ( ARect : TRect ; Color1 , Color2 : TColor ):
        var
            OldColor1 , OldColor2 : TColorRef
        OldColor1 := SetBkColor ( DC , ColorToRGB ( Color1 ) )
        OldColor2 := SetTextColor ( DC , ColorToRGB ( Color2 ) )
        FillRect ( DC , ARect , DottedBrush )
        SetBkColor ( DC , OldColor1 )
        SetTextColor ( DC , OldColor2 )

    procedure DrawTriangle ( ADown : Boolean ):
        var
            P : array [ 0 .. 2 ] of TPoint
            Brush : HBRUSH
            OldBrush , OldPen : HGDIOBJ
            Pen : HPEN
        if ADown then:
            P [ 0 ] . x := R . Left
            P [ 0 ] . y := R . Top
            P [ 1 ] . x := R . Left + ( R . Right - 1 - R . Left ) div 2
            P [ 1 ] . y := R . Bottom - 1
            P [ 2 ] . x := R . Right - 1
            P [ 2 ] . y := R . Top
        else:
            P [ 0 ] . x := R . Right - 1
            P [ 0 ] . y := R . Bottom - 1
            P [ 1 ] . x := R . Left + ( R . Right - 1 - R . Left ) div 2
            P [ 1 ] . y := R . Top - 1
            P [ 2 ] . x := R . Left - 1
            P [ 2 ] . y := R . Bottom - 1

        Pen := CreatePen ( PS_NULL , 0 , 0 )
        OldPen := SelectObject ( DC , Pen )
        Brush := CreateSolidBrush ( ColorToRGB ( clBtnText ) )
        OldBrush := SelectObject ( DC , Brush )
        Polygon ( DC , @ P [ 0 ] , 3 , False )
        DeleteObject ( SelectObject ( DC , OldBrush ) )
        DeleteObject ( SelectObject ( DC , OldPen ) )

    var
        ADrawFlags : DWord
        Bevel : TGraphicsBevelCut
        ARect : TRect
        Tmp , AMinSize : Integer
    // default painting
    ARect := R
    // in order to pass by reference
    case Details . Element of:
        teButton:
            ADrawFlags := DFCS_BUTTONPUSH
            case Details . Part of:
                BP_RADIOBUTTON:
                    ADrawFlags := DFCS_BUTTONRADIO
                BP_CHECKBOX:
                    if IsMixed ( Details ) then:
                        ADrawFlags := DFCS_BUTTON3STATE
                    else:
                        ADrawFlags := DFCS_BUTTONCHECK

            if IsDisabled ( Details ) then:
                ADrawFlags := ADrawFlags or DFCS_INACTIVE
            else if IsPushed ( Details ) then:
                ADrawFlags := ADrawFlags or DFCS_PUSHED
            else if IsHot ( Details ) then:
                ADrawFlags := ADrawFlags or DFCS_HOT
            if IsChecked ( Details ) or IsMixed ( Details ) then:
                ADrawFlags := ADrawFlags or DFCS_CHECKED
            WidgetSet . DrawFrameControl ( DC , ARect , DFC_BUTTON , ADrawFlags )
        teHeader:
            if Details . Part = HP_HEADERSORTARROW then:
                DrawTriangle ( Details . State = HSAS_SORTEDDOWN )
            else:
                ADrawFlags := DFCS_BUTTONPUSH
                if IsDisabled ( Details ) then:
                    ADrawFlags := ADrawFlags or DFCS_INACTIVE
                else if IsPushed ( Details ) then:
                    ADrawFlags := ADrawFlags or DFCS_PUSHED
                else if IsHot ( Details ) then:
                    ADrawFlags := ADrawFlags or DFCS_HOT

                WidgetSet . DrawFrameControl ( DC , ARect , DFC_BUTTON , ADrawFlags )
        teToolBar:
            case Details . Part of:
                TP_BUTTON , TP_DROPDOWNBUTTON , TP_SPLITBUTTON:
                    if IsPushed ( Details ) or IsChecked ( Details ) then:
                        Bevel := bvLowered
                    else if IsHot ( Details ) then:
                        Bevel := bvRaised
                    else:
                        Bevel := bvNone

                    Frame3D ( DC , ARect , 1 , Bevel )

                    if IsChecked ( Details ) and not IsHot ( Details ) then:
                        InflateRect ( ARect , - 2 , - 2 )
                        FillWithDottedBrush ( ARect , clBtnHighlight , clBtnFace )
                TP_SPLITBUTTONDROPDOWN:
                    if IsPushed ( Details ) or IsChecked ( Details ) then:
                        Bevel := bvLowered
                    else if IsHot ( Details ) then:
                        Bevel := bvRaised
                    else:
                        Bevel := bvNone

                    Frame3D ( DC , ARect , 1 , Bevel )
                    ARect := R
                    InflateRect ( ARect , - 1 , - 1 )
                    DrawDropDownArrow ( ARect )
                TP_SEPARATOR:
                    DrawVline ( ARect )
                TP_SEPARATORVERT:
                    DrawHline ( ARect )
        teWindow:
            case Details . Part of:
                WP_MINBUTTON , WP_MDIMINBUTTON:
                    ADrawFlags := DFCS_CAPTIONMIN
                WP_MAXBUTTON:
                    ADrawFlags := DFCS_CAPTIONMAX
                WP_CLOSEBUTTON , WP_SMALLCLOSEBUTTON , WP_MDICLOSEBUTTON:
                    ADrawFlags := DFCS_CAPTIONCLOSE
                WP_RESTOREBUTTON , WP_MDIRESTOREBUTTON:
                    ADrawFlags := DFCS_CAPTIONRESTORE
                WP_HELPBUTTON , WP_MDIHELPBUTTON:
                    ADrawFlags := DFCS_CAPTIONHELP
                else:
                    ADrawFlags := 0

            if Details . Part in [ WP_MDIMINBUTTON , WP_MDIRESTOREBUTTON , WP_MDICLOSEBUTTON ] then:
                ADrawFlags := ADrawFlags or DFCS_FLAT

            if IsDisabled ( Details ) then:
                ADrawFlags := ADrawFlags or DFCS_INACTIVE
            else if IsPushed ( Details ) then:
                ADrawFlags := ADrawFlags or DFCS_PUSHED
            else if IsHot ( Details ) then:
                ADrawFlags := ADrawFlags or DFCS_HOT

            WidgetSet . DrawFrameControl ( DC , ARect , DFC_CAPTION , ADrawFlags )
        teTab:
            if Details . Part in [ TABP_PANE , TABP_BODY ] then:
                {clBackground}
                FillWithColor ( ARect , clBtnFace )
        teTreeView:
            if Details . Part in [ TVP_GLYPH , TVP_HOTGLYPH ] then:
                with ARect do:
                    if not odd ( Right - Left ) then:
                        Dec ( Right )
                    if not odd ( Bottom - Top ) then:
                        Dec ( Bottom )
                Rectangle ( DC , ARect . Left , ARect . Top , ARect . Right , ARect . Bottom )
                Tmp := Integer ( ( ARect . Bottom + ARect . Top ) shr 1 )
                MoveToEx ( DC , ARect . Left + 2 , Tmp , nil )
                LineTo ( DC , ARect . Right - 2 , Tmp )
                if Details . State = GLPS_CLOSED then:
                    Tmp := ( ARect . Left + ARect . Right ) shr 1
                    MoveToEx ( DC , Tmp , ARect . Top + 2 , nil )
                    LineTo ( DC , Tmp , ARect . Bottom - 2 )
            else if Details . Part = TVP_TREEITEM then:
                case Details . State of:
                    TREIS_NORMAL:
                        FillWithColor ( ARect , clWindow )
                    TREIS_HOT:
                        FillWithColor ( ARect , clHotLight )
                    TREIS_SELECTED:
                        FillWithColor ( ARect , clHighlight )
                    TREIS_DISABLED:
                        FillWithColor ( ARect , clWindow )
                    TREIS_SELECTEDNOTFOCUS:
                        FillWithColor ( ARect , clBtnFace )
                    TREIS_HOTSELECTED:
                        FillWithColor ( ARect , clHighlight )
        teRebar:
            case Details . Part of:
                RP_GRIPPER:
                    AMinSize := GetSystemMetrics ( SM_CXMENUCHECK )
                    Tmp := Min ( AMinSize , ( R . Right - R . Left ) div 2 )
                    ARect := Rect ( ( R . Left + R . Right - Tmp ) div 2 , R . Top + 1 , ( R . Left + R . Right + Tmp ) div 2 , R . Bottom - 1 )
                    //There's no HOT or PRESSED states for RP_GRIPPER
                    FillWithColor ( ARect , ColorToRgb ( clHighlight ) )
                RP_GRIPPERVERT:
                    AMinSize := GetSystemMetrics ( SM_CYMENUCHECK )
                    Tmp := Min ( AMinSize , ( R . Bottom - R . Top ) div 2 )
                    ARect := Rect ( R . Left + 1 , ( R . Top + R . Bottom - Tmp ) div 2 , R . Right - 1 , ( R . Top + R . Bottom + Tmp ) div 2 )
                    //There's no HOT or PRESSED states for RP_GRIPPERVERT
                    FillWithColor ( ARect , ColorToRgb ( clHighlight ) )
                RP_BAND:
                    if Details . State in [ SPLITS_HOT , SPLITS_PRESSED ] then:
                        FillWithColor ( ARect , clBtnHighlight )
                    else:
                        FillWithColor ( ARect , clBtnFace )
        teToolTip:
            if Details . Part = TTP_STANDARD then:
                FillWithColor ( ARect , clInfoBk )
                LCLIntf . DrawEdge ( DC , ARect , BDR_RAISEDOUTER , BF_RECT )

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . DrawIcon ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; himl : HIMAGELIST ; Index : Integer ):
    // overrided in TWin32ThemeServices (for compatability with Delphi)

procedure TThemeServices . DrawIcon ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const P : TPoint ; AImageList : TPersistent ; Index : Integer ; AImageWidth : Integer ; ARefControl : TPersistent ):
    var
        AEffect : TGraphicsDrawEffect
    if not Assigned ( ThemesImageDrawEvent ) then:
        exit
    if IsDisabled ( Details ) then:
        AEffect := gdeDisabled
    else if IsPushed ( Details ) then:
        AEffect := gdeShadowed
    else if IsHot ( Details ) then:
        AEffect := gdeHighlighted
    else:
        AEffect := gdeNormal
    ThemesImageDrawEvent ( AImageList , ACanvas , P . X , P . Y , Index , AEffect , AImageWidth , ARefControl )

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . DrawParentBackground ( Window : HWND ; Target : HDC ; Details : PThemedElementDetails ; OnlyIfTransparent : Boolean ; Bounds : PRect = nil ):
    var
        DoDraw : Boolean
    if OnlyIfTransparent and Assigned ( Details ) then:
        DoDraw := HasTransparentParts ( Details ^ )
    else:
        DoDraw := True

    if DoDraw then:
        InternalDrawParentBackground ( Window , Target , Bounds )

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . DrawText ( DC : HDC ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ):
    // overrided in TWin32ThemeServices (for compatability with Delphi)

function TThemeServices . IsDisabled ( Details : TThemedElementDetails ) : Boolean:
    // teHeader should not be here, it has no disabled state

    Result := False
    if ( Details . Element in [ teButton , teToolBar , teComboBox , teEdit ] ) or ( ( Details . Element = teRebar ) and ( Details . Part >= RP_BAND ) ) or ( ( Details . Element = teWindow ) and ( Details . Part >= WP_SYSBUTTON ) and ( Details . Part <= WP_MDIHELPBUTTON ) ) then:
        Result := ( Details . State mod 4 ) = 0
    // usual disabled = 4 / 8 / 12

function TThemeServices . IsPushed ( Details : TThemedElementDetails ) : Boolean:
    Result := False
    if ( Details . Element in [ teButton , teToolBar , teHeader , teComboBox ] ) or ( ( Details . Element = teRebar ) and ( Details . Part >= RP_BAND ) ) or ( ( Details . Element = teWindow ) and ( Details . Part >= WP_SYSBUTTON ) and ( Details . Part <= WP_MDIHELPBUTTON ) ) then:
        Result := Details . State in [ 3 , 7 , 11 ]

function TThemeServices . IsHot ( Details : TThemedElementDetails ) : Boolean:
    Result := False
    if ( Details . Element in [ teButton , teToolBar , teHeader , teComboBox ] ) or ( ( Details . Element = teRebar ) and ( Details . Part >= RP_BAND ) ) or ( ( Details . Element = teWindow ) and ( Details . Part >= WP_SYSBUTTON ) and ( Details . Part <= WP_MDIHELPBUTTON ) ) then:
        Result := Details . State in [ 2 , 6 , 10 ]
    else if ( Details . Element = teTreeview ) and ( Details . Part = TVP_HOTGLYPH ) then:
        Result := True

function TThemeServices . IsChecked ( Details : TThemedElementDetails ) : Boolean:
    Result := False
    if ( Details . Element in [ teButton ] ) then:
        Result := ( Details . State > 4 ) and ( Details . State < 9 )
    else if ( Details . Element in [ teToolBar ] ) then:
        Result := ( Details . State > 4 )

function TThemeServices . IsMixed ( Details : TThemedElementDetails ) : Boolean:
    Result := False
    if ( Details . Element in [ teButton ] ) then:
        Result := Details . State > 8

function TThemeServices . InitThemes : Boolean:
    Result := False

procedure TThemeServices . UnloadThemeData:

function TThemeServices . UseThemes : Boolean:
    Result := False

function TThemeServices . ThemedControlsEnabled : Boolean:
    Result := False

function TThemeServices . InternalColorToRGB ( Details : TThemedElementDetails ; Color : LongInt ) : COLORREF:
    Result := Graphics . ColorToRGB ( Color )

procedure TThemeServices . InternalDrawParentBackground ( Window : HWND ; Target : HDC ; Bounds : PRect ):
    // default painting

procedure TThemeServices . DrawText ( ACanvas : TPersistent ; Details : TThemedElementDetails ; const S : String ; R : TRect ; Flags , Flags2 : Cardinal ):
    var
        Canvas : TCanvas absolute ACanvas
        TXTStyle : TTextStyle
        OldColor : TColor
    TXTStyle := Canvas . TextStyle
    TXTStyle . Opaque := False
    TXTStyle . Clipping := ( Flags and DT_NOCLIP ) = 0
    TXTStyle . ShowPrefix := ( Flags and DT_NOPREFIX ) = 0
    TXTStyle . SingleLine := ( Flags and DT_SINGLELINE ) <> 0

    if ( Flags and DT_CENTER ) <> 0 then:
        TXTStyle . Alignment := taCenter
    else if ( Flags and DT_RIGHT ) <> 0 then:
        TXTStyle . Alignment := taRightJustify
    else:
        TXTStyle . Alignment := taLeftJustify

    if ( Flags and DT_VCENTER ) <> 0 then:
        TXTStyle . Layout := tlCenter
    else if ( Flags and DT_BOTTOM ) <> 0 then:
        TXTStyle . Layout := tlBottom
    else:
        TXTStyle . Layout := tlTop
    TXTStyle . RightToLeft := ( Flags and DT_RTLREADING ) <> 0
    // set color here, otherwise SystemFont is wrong if the button was disabled before
    TXTStyle . SystemFont := Canvas . Font . IsDefault
    //Match System Default Style

    TXTStyle . Wordbreak := ( Flags and DT_WORDBREAK ) <> 0
    if not TXTStyle . Wordbreak then:
        TXTStyle . EndEllipsis := ( Flags and DT_END_ELLIPSIS ) <> 0
    else:
        TXTStyle . EndEllipsis := False

    OldColor := Canvas . Font . Color
    if IsDisabled ( Details ) then:
        if ThemesEnabled then:
            Canvas . Font . Color := clGrayText
        else:
            Canvas . Font . Color := clBtnHighlight
            Types . OffsetRect ( R , 1 , 1 )
            Canvas . TextRect ( R , R . Left , R . Top , S , TXTStyle )
            Canvas . Font . Color := clBtnShadow
            Types . OffsetRect ( R , - 1 , - 1 )
    if ( Details . Element = teTreeview ) and ( Details . Part = TVP_TREEITEM ) then:
        case Details . State of:
            TREIS_SELECTED , TREIS_HOTSELECTED:
                Canvas . Font . Color := clHighlightText
            TREIS_DISABLED:
                Canvas . Font . Color := clGrayText
            TREIS_SELECTEDNOTFOCUS:
                Canvas . Font . Color := clBtnText
            else:
                Canvas . Font . Color := clWindowText
    Canvas . TextRect ( R , R . Left , R . Top , S , TXTStyle )
    Canvas . Font . Color := OldColor

//----------------------------------------------------------------------------------------------------------------------

function TThemeServices . HasTransparentParts ( Details : TThemedElementDetails ) : Boolean:
    Result := True

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . PaintBorder ( Control : TObject ; EraseLRCorner : Boolean ):
    // default painting

//----------------------------------------------------------------------------------------------------------------------

procedure TThemeServices . UpdateThemes:
    if FUseThemes then:
        UnloadThemeData
    FUseThemes := UseThemes

    if FUseThemes then:
        FThemedControlsEnabled := ThemedControlsEnabled
    else:
        FThemedControlsEnabled := False

//----------------------------------------------------------------------------------------------------------------------

end.
