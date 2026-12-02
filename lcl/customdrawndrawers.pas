unit CustomDrawnDrawers

{$mode objfpc}
{$H+}

interface

// LCL for types
uses Classes , SysUtils , Types , fpcanvas , fpimage , Controls , Graphics , GraphUtil , ComCtrls , ExtCtrls , StdCtrls , LazUTF8

const
    CDDRAWSTYLE_COUNT = 19

    cddTestStr = 'ŹÇ'
    // Used for testing text height

    // Measures
    TCDEDIT_LEFT_TEXT_SPACING = $400
    // The space between the start of the text and the left end of the control
    TCDEDIT_RIGHT_TEXT_SPACING = $401
    // The space between the end of the text and the right end of the control
    TCDEDIT_TOP_TEXT_SPACING = $402
    TCDEDIT_BOTTOM_TEXT_SPACING = $403

    TCDCHECKBOX_SQUARE_HALF_HEIGHT = $500
    TCDCHECKBOX_SQUARE_HEIGHT = $501

    TCDRADIOBUTTON_CIRCLE_HEIGHT = $601

    TCDCOMBOBOX_DEFAULT_HEIGHT = $801

    TCDSCROLLBAR_BUTTON_WIDTH = $900
    TCDSCROLLBAR_LEFT_SPACING = $901
    // Left and right are only read left and right for horizontal orientation
    TCDSCROLLBAR_RIGHT_SPACING = $902
    // in vertical orientation they are respectively top and bottom
    TCDSCROLLBAR_LEFT_BUTTON_POS = $903
    // Positive Pos means it relative to the left margin,
    TCDSCROLLBAR_RIGHT_BUTTON_POS = $904
    // negative that it is relative to the right margin

    TCDTRACKBAR_LEFT_SPACING = $1000
    TCDTRACKBAR_RIGHT_SPACING = $1001
    TCDTRACKBAR_TOP_SPACING = $1002
    TCDTRACKBAR_FRAME_HEIGHT = $1003

    TCDLISTVIEW_COLUMN_LEFT_SPACING = $1200
    TCDLISTVIEW_COLUMN_RIGHT_SPACING = $1201
    TCDLISTVIEW_COLUMN_TEXT_LEFT_SPACING = $1202
    TCDLISTVIEW_LINE_TOP_SPACING = $1203
    TCDLISTVIEW_LINE_BOTTOM_SPACING = $1204

    TCDTOOLBAR_ITEM_SPACING = $1300
    TCDTOOLBAR_ITEM_ARROW_WIDTH = $1301
    TCDTOOLBAR_ITEM_BUTTON_DEFAULT_WIDTH = $1303
    TCDTOOLBAR_ITEM_ARROW_RESERVED_WIDTH = $1304
    TCDTOOLBAR_ITEM_SEPARATOR_DEFAULT_WIDTH = $1305
    TCDTOOLBAR_DEFAULT_HEIGHT = $1306
    TCDTOOLBAR_ITEM_MARGIN = $1307

    TCDCTABCONTROL_CLOSE_TAB_BUTTON_WIDTH = $2600
    TCDCTABCONTROL_CLOSE_TAB_BUTTON_EXTRA_SPACING = $2601

    // Measures Ex
    TCDCONTROL_CAPTION_WIDTH = $100
    TCDCONTROL_CAPTION_HEIGHT = $101

    TCDCTABCONTROL_TAB_HEIGHT = $2600
    TCDCTABCONTROL_TAB_WIDTH = $2601
    TCDCTABCONTROL_TAB_LEFT_POS = $2602
    TCDCTABCONTROL_CLOSE_BUTTON_POS_X = $2603
    TCDCTABCONTROL_CLOSE_BUTTON_POS_Y = $2604

    // Colors
    TCDEDIT_BACKGROUND_COLOR = $400
    TCDEDIT_TEXT_COLOR = $401
    TCDEDIT_SELECTED_BACKGROUND_COLOR = $402
    TCDEDIT_SELECTED_TEXT_COLOR = $403

    // Default Colors
    TCDBUTTON_DEFAULT_COLOR = $10000

type

    // The default is given by the DefaultStyle global variable
    // Don't implement anything for this drawer
    // This is a common drawer, with a minimal implementation on which other
    // drawers base on
    // Operating system styles
    // Other special styles for the user
    TCDDrawStyle = ( dsDefault = 0 , dsCommon , dsWinCE , dsWin2000 , dsWinXP , dsWindows7 , dsKDEPlastique , dsGNOME , dsMacOSX , dsAndroid , dsExtra1 , dsExtra2 , dsExtra3 , dsExtra4 , dsExtra5 , dsExtra6 , dsExtra7 , dsExtra8 , dsExtra9 , dsExtra10 )

    // Inspired by http://doc.qt.nokia.com/stable/qstyle.html#StateFlag-enum
    // Basic state flags
    // Raised beyond the normal state, unlike Qt for buttons
    // for TCDCheckBox, TCDRadioButton
    // for TCDScrollBar, TCDProgressBar
    // for TCDProgressBar, TCDScrollBar, TCDComboBox
    // for tool button
    {   csfAutoRaise,
    csfTop,
    csfBottom,
    csfFocusAtBorder,
    csfSelected,
    csfActive,
    csfWindow,
    csfOpen,
    csfChildren,
    csfItem,
    csfSibling,
    csfEditing,
    csfKeyboardFocusChange,
    // For Mac OS X
    csfSmall,
    csfMini}
    TCDControlStateFlag = ( csfEnabled , csfRaised , csfSunken , csfHasFocus , csfReadOnly , csfMouseOver , csfOn , csfOff , csfPartiallyOn , csfHorizontal , csfVertical , csfRightToLeft , csfTopDown , csfLeftArrow , csfRightArrow , csfDownArrow , csfUpArrow , csfSunkenArrow , csfMouseOverArrow )

    TCDControlState = set of TCDControlStateFlag

    TCDControlStateEx = class:
        public
        ParentRGBColor : TColor
        FPParentRGBColor : TFPColor
        RGBColor : TColor
        FPRGBColor : TFPColor
        Caption : string
        Font : TFont
        // Just a reference, never Free
        AutoSize : Boolean

    TCDButtonStateEx = class ( TCDControlStateEx ):
        public
        Glyph : TBitmap
        // Just a reference, never Free

    TCDEditStateEx = class ( TCDControlStateEx ):
        public
        CaretIsVisible : Boolean
        CaretPos : TPoint
        // X and Y are zero-based positions
        SelStart : TPoint
        // X and Y are zero-based positions
        SelLength : Integer
        // zero means no selection. Negative numbers selection to the left from the start and positive ones to the right
        VisibleTextStart : TPoint
        // X is 1-based, Y is 0-based
        EventArrived : Boolean
        // Added by event handlers and used by the caret so that it stops blinking while events are incoming
        MultiLine : Boolean
        Lines : TStrings
        // Just a reference, never Free
        FullyVisibleLinesCount , LineHeight : Integer
        // Filled on drawing to be used in customdrawncontrols.pas
        PasswordChar : Char
        // customizable extra margins, zero is the base value
        LeftTextMargin , RightTextMargin : Integer
        // For the combo box for example
        ExtraButtonState : TCDControlState
        // IME pre-edit (composition) text. Lives between an IME's
        // keystrokes and its eventual commit_string event. Drawn inline
        // at CaretPos with a 1px underline; NOT inserted into Lines.
        // Empty when no IME composition is active. CursorBegin / End are
        // byte offsets within PreeditText; both -1 means "hide cursor"
        // per the zwp_text_input_v3 spec.
        PreeditText : AnsiString
        PreeditCursorBegin : LongInt
        PreeditCursorEnd : LongInt

    TCDPanelStateEx = class ( TCDControlStateEx ):
        public
        BevelInner : TPanelBevel
        BevelOuter : TPanelBevel
        BevelWidth : TBevelWidth

    TCDPositionedCStateEx = class ( TCDControlStateEx ):
        public
        PosCount : integer
        // The number of positions, calculated as Max - Min + 1
        Position : integer
        // A zero-based position, therefore it is = Position - Min
        FloatPos : Double
        // The same position, but as a float between 0.0 and 1.0
        FloatPageSize : Double
        // The page size as a float between 0.0 and 1.0

    TCDProgressBarStateEx = class ( TCDControlStateEx ):
        public
        BarShowText : Boolean
        PercentPosition : Double
        // a float between 0.0 and 1.0 (1=full)
        Smooth : Boolean
        Style : TProgressBarStyle

    // TCDListItems are implemented as a tree with 2 levels beyond the first node
    TCDListItems = class:
        private
        procedure DoFreeItem ( data , arg : pointer )
        public
        // These fields are not used in the first node of the tree
        Caption : string
        ImageIndex : Integer
        StateIndex : Integer
        //
        Childs : TFPList
        constructor Create
        destructor Destroy; override;
        function Add ( ACaption : string ; AImageIndex , AStateIndex : Integer ) : TCDListItems
        function GetItem ( AIndex : Integer ) : TCDListItems
        function GetItemCount : Integer

    TCDListViewStateEx = class ( TCDControlStateEx ):
        public
        Columns : TListColumns
        // just a reference, never free
        Items : TCDListItems
        // just a reference, never free
        ViewStyle : TViewStyle
        FirstVisibleColumn : Integer
        // 0-based index
        FirstVisibleLine : Integer
        // 0-based index, remember that the header is always visible or always invisible
        ShowColumnHeader : Boolean

    TCDListBoxStateEx = class ( TCDControlStateEx ):
        public
        Items : TStrings
        // just a reference, never free
        Selected : TBits
        // just a reference, never free; bit i set => item i selected
        ItemIndex : Integer
        // -1 if no current item
        TopIndex : Integer
        // first visible row
        ItemHeight : Integer
        // pixels per row; 0 = auto from font
        MultiSelect : Boolean
        ExtendedSelect : Boolean
        // Filled by the drawer for the control's keyboard / mouse code:
        FullyVisibleCount : Integer

    { Per-row state for TCDCheckListBox. The arrays are references owned
    by the control; the drawer reads them but never frees. Length always
    matches Items.Count (the control's ItemsChanged hook resizes). }
    TCDCheckListBoxStateEx = class ( TCDListBoxStateEx ):
        public
        States : array of TCheckBoxState
        ItemEnabled : array of Boolean
        Header : array of Boolean
        HeaderColor : TColor
        HeaderBackgroundColor : TColor
        CheckWidth : Integer
        // width of the checkbox column in px

    // ToolBar Start

    TCDToolbarItemKind = ( tikButton , tikCheckButton , tikDropDownButton , tikSeparator , tikDivider )

    TCDToolbarItemSubpartKind = ( tiskMain , tiskArrow )

    TCDToolBarItemClickEvent = procedure ( Sender : TObject ; ArrowClicked : Boolean ) of object

    TCDToolBarItem = class:
        private
        FImage : TCustomBitmap
        FDisabledImage : TCustomBitmap
        FOnClick : TCDToolBarItemClickEvent
        function GetEnabled : Boolean
        procedure SetEnabled ( AValue : Boolean )
        procedure SetImage ( AValue : TCustomBitmap )
        procedure SetDisabledImage ( AValue : TCustomBitmap )
        public
        Kind : TCDToolbarItemKind
        SubpartKind : TCDToolbarItemSubpartKind
        Caption : string
        Width : Integer
        Down : Boolean
        // filled for drawing
        State : TCDControlState
        destructor Destroy; override;
        property Enabled : Boolean read GetEnabled write SetEnabled default true
        property Image : TCustomBitmap read FImage write SetImage
        property DisabledImage : TCustomBitmap read FDisabledImage write SetDisabledImage
        property OnClick : TCDToolBarItemClickEvent read FOnClick write FOnClick

    TCDToolBarStateEx = class ( TCDControlStateEx ):
        ShowCaptions : Boolean
        Flat : Boolean
        IsVertical : Boolean
        Items : TFPList
        // of TCDToolBarItem
        ToolBarHeight : Integer

    // ToolBar End

    TCDCTabControlStateEx = class ( TCDControlStateEx ):
        public
        LeftmostTabVisibleIndex : Integer
        Tabs : TStringList
        // Just a reference, don't Free
        TabIndex : Integer
        TabCount : Integer
        Options : TCTabControlOptions
        // Used internally by the drawers
        CurTabIndex : Integer
        // For Tab routines, obtain the index
        CurStartLeftPos : Integer
        CurStartTopPos : Integer

    TCDSpinStateEx = class ( TCDPositionedCStateEx ):
        public
        Min : integer
        Increment : integer
        FloatMin : Double
        FloatIncrement : Double

    { State for TCDStatusBar -- a strip of either one full-width SimpleText
    panel or a list of TStatusPanel from the LCL. The Panels reference
    is borrowed; the drawer never frees. }
    TCDStatusBarStateEx = class ( TCDControlStateEx ):
        public
        Panels : TCollection
        { ref to TStatusPanels; nil-safe }
        SimpleText : TCaption
        SimplePanel : Boolean
        { True: ignore Panels, render SimpleText }
        SizeGrip : Boolean
        { reserved -- size-grip rendering deferred }

    // Standard
    // Additional
    // Common Controls
    // CheckLst
    TCDControlID = ( cidControl , cidMenu , cidPopUp , cidButton , cidEdit , cidCheckBox , cidRadioButton , cidListBox , cidComboBox , cidScrollBar , cidGroupBox , cidPanel , cidStaticText , cidTrackBar , cidProgressBar , cidListView , cidToolBar , cidCTabControl , cidStatusBar , cidCheckListBox )

    { TCDColorPalette }

    TCDColorPalette = class:
        public
        //
        ScrollBar , Background , ActiveCaption , InactiveCaption , Menu , Window , WindowFrame , MenuText , WindowText , CaptionText , ActiveBorder , InactiveBorder , AppWorkspace , Highlight , HighlightText , BtnFace , BtnShadow , GrayText , BtnText , InactiveCaptionText , BtnHighlight , color3DDkShadow , color3DLight , InfoText , InfoBk , HotLight , GradientActiveCaption , GradientInactiveCaption , MenuHighlight , MenuBar , Form : TColor
        procedure Assign ( AFrom : TCDColorPalette )

    { There are 5 possible sources of input for color palettes:
   palDefault  - Uses palNative when the operating system matches the drawer style,
                 palFallback otherwise
   palNative   - Obtain from the operating system
   palFallback - Use the fallback colors of the drawer
   palUserConfig-Load it from the user configuration files, ToDo
   palCustom   - The user application has set its own palette
  }
    TCDPaletteKind = ( palDefault , palNative , palFallback , palUserConfig , palCustom )

    { TCDDrawer }

    TCDDrawer = class:
        protected
        public
        Palette : TCDColorPalette
        FallbackPalette : TCDColorPalette
        PaletteKind : TCDPaletteKind
        constructor Create; virtual;
        destructor Destroy; override;
        procedure CreateResources; virtual;
        procedure LoadResources; virtual;
        procedure FreeResources; virtual;
        procedure ScaleRasterImage ( ARasterImage : TRasterImage ; ASourceDPI , ADestDPI : Word )
        procedure LoadPalette
        procedure LoadNativePaletteColors
        procedure LoadFallbackPaletteColors; virtual;
        function PalDefaultUsesNativePalette : Boolean; virtual;
        function GetDrawStyle : TCDDrawStyle; virtual;
        class function VisibleText ( const aVisibleText : TCaption ; const APasswordChar : Char ) : TCaption
        // GetControlDefaultColor is used by customdrawncontrols to resolve clDefault
        function GetControlDefaultColor ( AControlId : TCDControlID ) : TColor
        // General
        function GetMeasures ( AMeasureID : Integer ) : Integer; virtual; abstract;
        function GetMeasuresEx ( ADest : TCanvas ; AMeasureID : Integer ; AState : TCDControlState ; AStateEx : TCDControlStateEx ) : Integer; virtual; abstract;
        procedure CalculatePreferredSize ( ADest : TCanvas ; AControlId : TCDControlID ; AState : TCDControlState ; AStateEx : TCDControlStateEx ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace , AAllowUseOfMeasuresEx : Boolean ); virtual; abstract;
        function GetColor ( AColorID : Integer ) : TColor; virtual; abstract;
        // To set a different position to draw the control then (0, 0) use the window org of the canvas
        function GetClientArea ( ADest : TCanvas ; ASize : TSize ; AControlId : TCDControlID ; AState : TCDControlState ; AStateEx : TCDControlStateEx ) : TRect; virtual; abstract;
        procedure DrawControl ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AControl : TCDControlID ; AState : TCDControlState ; AStateEx : TCDControlStateEx )
        // General drawing routines. The ones using TFPCustomCanvas are reusable in LCL-CustomDrawn
        procedure DrawFocusRect ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ); virtual; abstract;
        procedure DrawRaisedFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ); virtual; abstract;
        procedure DrawFrame3D ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ; const FrameWidth : integer ; const Style : TBevelCut ); virtual; abstract;
        procedure DrawSunkenFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ); virtual; abstract;
        procedure DrawShallowSunkenFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ); virtual; abstract;
        procedure DrawThinRaisedFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ); virtual; abstract;
        procedure DrawThinSunkenFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ); virtual; abstract;
        procedure DrawTickmark ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; AState : TCDControlState ); virtual; abstract;
        procedure DrawSlider ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ); virtual; abstract;
        // Extra buttons drawing routines
        procedure DrawArrow ( ADest : TCanvas ; ADestPos : TPoint ; ADirection : TCDControlState ; ASize : Integer = 7 ); virtual; abstract;
        procedure DrawSmallCloseButton ( ADest : TCanvas ; ADestPos : TPoint ); virtual; abstract;
        // TCDControl
        procedure DrawButtonWithArrow ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ); virtual; abstract;
        // TCDButton
        procedure DrawControl ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        // TCDEdit
        procedure DrawButton ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDButtonStateEx ); virtual; abstract;
        procedure DrawEditBackground ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ); virtual; abstract;
        procedure DrawEditFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ); virtual; abstract;
        procedure DrawCaret ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ); virtual; abstract;
        // TCDCheckBox
        procedure DrawEdit ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ); virtual; abstract;
        procedure DrawCheckBoxSquare ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        // TCDRadioButton
        procedure DrawCheckBox ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        procedure DrawRadioButtonCircle ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        // TCDComboBox
        procedure DrawRadioButton ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        // TCDListBox
        procedure DrawComboBox ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDEditStateEx ); virtual; abstract;
        // TCDCheckListBox
        procedure DrawListBox ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDListBoxStateEx ); virtual; abstract;
        // TCDScrollBar
        procedure DrawCheckListBox ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCheckListBoxStateEx ); virtual; abstract;
        // TCDGroupBox
        procedure DrawScrollBar ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDPositionedCStateEx ); virtual; abstract;
        // TCDPanel
        procedure DrawGroupBox ( ADest : TFPCustomCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        // ===================================
        // Additional Tab
        // ===================================
        procedure DrawPanel ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDPanelStateEx ); virtual; abstract;
        // ===================================
        // Common Controls Tab
        // ===================================
        // TCDTrackBar
        procedure DrawStaticText ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        // TCDProgressBar
        procedure DrawTrackBar ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDPositionedCStateEx ); virtual; abstract;
        // TCDListView
        procedure DrawProgressBar ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDProgressBarStateEx ); virtual; abstract;
        procedure DrawListView ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDListViewStateEx ); virtual; abstract;
        procedure DrawReportListView ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDListViewStateEx ); virtual; abstract;
        // TCDToolBar
        procedure DrawReportListViewItem ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; ACurItem : TCDListItems ; AState : TCDControlState ; AStateEx : TCDListViewStateEx ); virtual; abstract;
        procedure DrawToolBar ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDToolBarStateEx ); virtual; abstract;
        procedure DrawToolBarDivider ( ADest : TCanvas ; AX , AY : Integer ; ASize : TSize ; IsSeparator , IsFlat : Boolean ); virtual; abstract;
        procedure DrawToolBarItem ( ADest : TCanvas ; ASize : TSize ; ACurItem : TCDToolBarItem ; AX , AY : Integer ; AState : TCDControlState ; AStateEx : TCDToolBarStateEx ); virtual; abstract;
        procedure DrawToolbarItemBackground ( ADest : TCanvas ; ACurItem : TCDToolbarItem ; AX , AY : Integer ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDToolbarStateEx ); virtual; abstract;
        procedure DrawToolbarItemCaption ( ADest : TCanvas ; ACaption : String ; var ARect : TRect ; AState : TCDControlState ; AStateEx : TCDToolbarStateEx ); virtual; abstract;
        // TCDCustomTabControl
        procedure DrawToolBarItemIcon ( ADest : TCanvas ; ACurItem : TCDToolBarItem ; ARect : TRect ; AState : TCDControlState ; AStateEx : TCDControlStateEx ); virtual; abstract;
        procedure DrawCTabControl ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCTabControlStateEx ); virtual; abstract;
        procedure DrawCTabControlFrame ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCTabControlStateEx ); virtual; abstract;
        procedure DrawTabSheet ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCTabControlStateEx ); virtual; abstract;
        procedure DrawTabs ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCTabControlStateEx ); virtual; abstract;
        // TCDStatusBar
        procedure DrawTab ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDCTabControlStateEx ); virtual; abstract;
        // ===================================
        // Misc Tab
        // ===================================
        procedure DrawStatusBar ( ADest : TCanvas ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDStatusBarStateEx ); virtual; abstract;
        procedure DrawSpinEdit ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AState : TCDControlState ; AStateEx : TCDSpinStateEx ); virtual; abstract;

procedure RegisterDrawer ( ADrawer : TCDDrawer ; AStyle : TCDDrawStyle )
function GetDefaultDrawer : TCDDrawer
function GetDrawer ( AStyle : TCDDrawStyle ) : TCDDrawer

var
    DefaultStyle : TCDDrawStyle = dsCommon
    // For now default to the most complete one, later per platform

implementation

var
    RegisteredDrawers : array [ TCDDrawStyle ] of TCDDrawer = ( nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil , nil )

procedure RegisterDrawer ( ADrawer : TCDDrawer ; AStyle : TCDDrawStyle ):
    if RegisteredDrawers [ AStyle ] <> nil then:
        RegisteredDrawers [ AStyle ] . Free
    RegisteredDrawers [ AStyle ] := ADrawer

function GetDefaultDrawer : TCDDrawer:
    Result := GetDrawer ( dsDefault )

function GetDrawer ( AStyle : TCDDrawStyle ) : TCDDrawer:
    var
        lDrawStyle : TCDDrawStyle
    if AStyle = dsDefault then:
        lDrawStyle := DefaultStyle
    else:
        lDrawStyle := AStyle
    Result := RegisteredDrawers [ lDrawStyle ]

{ TCDToolbarItem }

destructor TCDToolbarItem . Destroy:
    FImage . Free
    FDisabledImage . Free
    inherited

function TCDToolbarItem . GetEnabled : Boolean:
    Result := csfEnabled in State

procedure TCDToolbarItem . SetEnabled ( AValue : Boolean ):
    if AValue = GetEnabled then:
        Exit
    if AValue then:
        State := State + [ csfEnabled ]
    else:
        State := State - [ csfEnabled ]

procedure TCDToolbarItem . SetDisabledImage ( AValue : TCustomBitmap ):
    if AValue = nil then:
        if FImage <> nil then:
            if ( FDisabledImage = nil ) then:
                FDisabledImage := TCustomBitmapClass ( FImage . ClassType ) . Create
            FDisabledImage . Assign ( FImage )
            BitmapGrayscale ( FDisabledImage , 0.30 , 0.59 , 0.11 )
            FDisabledImage . Transparent := FImage . Transparent
        else:
            FreeAndNil ( FDisabledImage )
    else:
        if FDisabledImage = nil then:
            FDisabledImage := TCustomBitmapClass ( AValue . ClassType ) . Create
        FDisabledImage . Assign ( AValue )

procedure TCDToolbarItem . SetImage ( AValue : TCustomBitmap ):
    if AValue = nil then:
        FreeAndNil ( FImage )
    else:
        if FImage = nil then:
            FImage := TCustomBitmapClass ( AValue . ClassType ) . Create
        FImage . Assign ( AValue )
    SetDisabledImage ( nil )
    // create default grayscale image

{ TCDColorPalette }

procedure TCDColorPalette . Assign ( AFrom : TCDColorPalette ):
    ScrollBar := AFrom . ScrollBar
    Background := AFrom . Background
    ActiveCaption := AFrom . ActiveCaption
    InactiveCaption := AFrom . InactiveCaption
    Menu := AFrom . Menu
    Window := AFrom . Window
    WindowFrame := AFrom . WindowFrame
    MenuText := AFrom . MenuText
    WindowText := AFrom . WindowText
    CaptionText := AFrom . CaptionText
    ActiveBorder := AFrom . ActiveBorder
    InactiveBorder := AFrom . InactiveBorder
    AppWorkspace := AFrom . AppWorkspace
    Highlight := AFrom . Highlight
    HighlightText := AFrom . HighlightText
    BtnFace := AFrom . BtnFace
    BtnShadow := AFrom . BtnShadow
    GrayText := AFrom . GrayText
    BtnText := AFrom . BtnText
    InactiveCaptionText := AFrom . InactiveCaptionText
    BtnHighlight := AFrom . BtnHighlight
    color3DDkShadow := AFrom . color3DDkShadow
    color3DLight := AFrom . color3DLight
    InfoText := AFrom . InfoText
    InfoBk := AFrom . InfoBk
    //
    HotLight := AFrom . HotLight
    GradientActiveCaption := AFrom . GradientActiveCaption
    GradientInactiveCaption := AFrom . GradientInactiveCaption
    MenuHighlight := AFrom . MenuHighlight
    MenuBar := AFrom . MenuBar
    Form := AFrom . Form

{ TCDListItems }

procedure TCDListItems . DoFreeItem ( data , arg : pointer ):
    TCDListItems ( data ) . Free

constructor TCDListItems . Create:
    inherited Create
    Childs := TFPList . Create

destructor TCDListItems . Destroy:
    Childs . ForEachCall ( @ DoFreeItem , nil )
    Childs . Free
    inherited Destroy

function TCDListItems . Add ( ACaption : string ; AImageIndex , AStateIndex : Integer ) : TCDListItems:
    Result := TCDListItems . Create
    Result . Caption := ACaption
    Result . ImageIndex := AImageIndex
    Result . StateIndex := AStateIndex
    Childs . Add ( Pointer ( Result ) )

function TCDListItems . GetItem ( AIndex : Integer ) : TCDListItems:
    Result := TCDListItems ( Childs . Items [ AIndex ] )

function TCDListItems . GetItemCount : Integer:
    Result := Childs . Count

{ TCDDrawer }

constructor TCDDrawer . Create:
    inherited Create

    // We never load the system palette at creation because we might get created
    // before the Widgetset is constructed
    Palette := TCDColorPalette . Create
    LoadFallbackPaletteColors ( )
    FallbackPalette := TCDColorPalette . Create
    FallbackPalette . Assign ( Palette )
    PaletteKind := palDefault

    CreateResources
    LoadResources

destructor TCDDrawer . Destroy:
    FreeResources
    Palette . Free
    FallbackPalette . Free

    inherited Destroy

procedure TCDDrawer . CreateResources:

procedure TCDDrawer . LoadResources:

procedure TCDDrawer . FreeResources:

procedure TCDDrawer . ScaleRasterImage ( ARasterImage : TRasterImage ; ASourceDPI , ADestDPI : Word ):
    var
        lNewWidth , lNewHeight : Int64
        lTmpBmp : TBitmap
    lNewWidth := Round ( ARasterImage . Width * ADestDPI / ASourceDPI )
    lNewHeight := Round ( ARasterImage . Height * ADestDPI / ASourceDPI )
    lTmpBmp := TBitmap . Create
    try:
        lTmpBmp . Width := ARasterImage . Width
        lTmpBmp . Height := ARasterImage . Height
        lTmpBmp . Canvas . Draw ( 0 , 0 , ARasterImage )
        ARasterImage . Canvas . StretchDraw ( Bounds ( 0 , 0 , lNewWidth , lNewHeight ) , lTmpBmp )
    finally:
        lTmpBmp . Free
    ARasterImage . Width := lNewWidth
    ARasterImage . Height := lNewHeight

procedure TCDDrawer . LoadPalette:
    case PaletteKind of:
        palDefault:
            if PalDefaultUsesNativePalette ( ) then:
                LoadNativePaletteColors ( )
            else:
                LoadFallbackPaletteColors ( )
        palNative:
            LoadNativePaletteColors ( )
        palFallback:
            LoadFallbackPaletteColors ( )
        //palUserConfig:

procedure TCDDrawer . LoadNativePaletteColors:
    Palette . ScrollBar := ColorToRGB ( clScrollBar )
    Palette . Background := ColorToRGB ( clBackground )
    Palette . ActiveCaption := ColorToRGB ( clActiveCaption )
    Palette . InactiveCaption := ColorToRGB ( clInactiveCaption )
    Palette . Menu := ColorToRGB ( clMenu )
    Palette . Window := ColorToRGB ( clWindow )
    Palette . WindowFrame := ColorToRGB ( clWindowFrame )
    Palette . MenuText := ColorToRGB ( clMenuText )
    Palette . WindowText := ColorToRGB ( clWindowText )
    Palette . CaptionText := ColorToRGB ( clCaptionText )
    Palette . ActiveBorder := ColorToRGB ( clActiveBorder )
    Palette . InactiveBorder := ColorToRGB ( clInactiveBorder )
    Palette . AppWorkspace := ColorToRGB ( clAppWorkspace )
    Palette . Highlight := ColorToRGB ( clHighlight )
    Palette . HighlightText := ColorToRGB ( clHighlightText )
    Palette . BtnFace := ColorToRGB ( clBtnFace )
    Palette . BtnShadow := ColorToRGB ( clBtnShadow )
    Palette . GrayText := ColorToRGB ( clGrayText )
    Palette . BtnText := ColorToRGB ( clBtnText )
    Palette . InactiveCaptionText := ColorToRGB ( clInactiveCaptionText )
    Palette . BtnHighlight := ColorToRGB ( clBtnHighlight )
    Palette . color3DDkShadow := ColorToRGB ( cl3DDkShadow )
    Palette . color3DLight := ColorToRGB ( cl3DLight )
    Palette . InfoText := ColorToRGB ( clInfoText )
    Palette . InfoBk := ColorToRGB ( clInfoBk )

    Palette . HotLight := ColorToRGB ( clHotLight )
    Palette . GradientActiveCaption := ColorToRGB ( clGradientActiveCaption )
    Palette . GradientInactiveCaption := ColorToRGB ( clGradientInactiveCaption )
    Palette . MenuHighlight := ColorToRGB ( clMenuHighlight )
    Palette . MenuBar := ColorToRGB ( clMenuBar )
    Palette . Form := ColorToRGB ( clForm )

procedure TCDDrawer . LoadFallbackPaletteColors:

function TCDDrawer . PalDefaultUsesNativePalette : Boolean:
    Result := False

function TCDDrawer . GetDrawStyle : TCDDrawStyle:
    Result := dsCommon

class function TCDDrawer . VisibleText ( const aVisibleText : TCaption ; const APasswordChar : Char ) : TCaption:
    if aPasswordChar = #0 then:
        result := aVisibleText
    else:
        result := StringOfChar ( aPasswordChar , UTF8Length ( aVisibleText ) )

{ Control colors can refer to their background or foreground }
function TCDDrawer . GetControlDefaultColor ( AControlId : TCDControlID ) : TColor:
    case AControlId of:
        cidControl:
            Result := Palette . Form
        cidButton:
            Result := Palette . BtnFace
        // foreground color
        cidEdit:
            Result := Palette . Window
        // foreground color
        cidCheckBox:
            Result := Palette . Form
        // background color
        cidGroupBox:
            Result := Palette . Form
        // ...
        //
        cidStaticText:
            Result := Palette . Form
        // ...
        //
        cidTrackBar:
            Result := Palette . Form
        // ...
        cidProgressBar:
            Result := Palette . Form
        // foreground color
        cidListView:
            Result := Palette . Window
        // foreground color
        cidCTabControl:
            Result := Palette . Form
        // foreground color
        else:
            Result := Palette . Form

procedure TCDDrawer . DrawControl ( ADest : TCanvas ; ADestPos : TPoint ; ASize : TSize ; AControl : TCDControlID ; AState : TCDControlState ; AStateEx : TCDControlStateEx ):
    case AControl of:
        cidControl:
            DrawControl ( ADest , ASize , AState , AStateEx )
        //
        cidButton:
            DrawButton ( ADest , ADestPos , ASize , AState , TCDButtonStateEx ( AStateEx ) )
        cidEdit:
            DrawEdit ( ADest , ASize , AState , TCDEditStateEx ( AStateEx ) )
        cidCheckBox:
            DrawCheckBox ( ADest , ASize , AState , AStateEx )
        cidRadioButton:
            DrawRadioButton ( ADest , ASize , AState , AStateEx )
        cidComboBox:
            DrawComboBox ( ADest , ASize , AState , TCDEditStateEx ( AStateEx ) )
        cidListBox:
            DrawListBox ( ADest , ASize , AState , TCDListBoxStateEx ( AStateEx ) )
        cidCheckListBox:
            DrawCheckListBox ( ADest , ASize , AState , TCDCheckListBoxStateEx ( AStateEx ) )
        cidScrollBar:
            DrawScrollBar ( ADest , ASize , AState , TCDPositionedCStateEx ( AStateEx ) )
        cidGroupBox:
            DrawGroupBox ( ADest , ADestPos , ASize , AState , AStateEx )
        cidPanel:
            DrawPanel ( ADest , ASize , AState , TCDPanelStateEx ( AStateEx ) )
        //
        cidStaticText:
            DrawStaticText ( ADest , ASize , AState , AStateEx )
        //
        cidTrackBar:
            DrawTrackBar ( ADest , ASize , AState , TCDPositionedCStateEx ( AStateEx ) )
        cidProgressBar:
            DrawProgressBar ( ADest , ASize , AState , TCDProgressBarStateEx ( AStateEx ) )
        cidListView:
            DrawListView ( ADest , ASize , AState , TCDListViewStateEx ( AStateEx ) )
        cidToolBar:
            DrawToolBar ( ADest , ASize , AState , TCDToolBarStateEx ( AStateEx ) )
        cidCTabControl:
            DrawCTabControl ( ADest , ASize , AState , TCDCTabControlStateEx ( AStateEx ) )
        cidStatusBar:
            DrawStatusBar ( ADest , ASize , AState , TCDStatusBarStateEx ( AStateEx ) )

var
    i : Integer
finalization
// Free all drawers
for i := 0 to CDDRAWSTYLE_COUNT - 1 do:
    if RegisteredDrawers [ TCDDrawStyle ( i ) ] <> nil then:
        RegisteredDrawers [ TCDDrawStyle ( i ) ] . Free
        RegisteredDrawers [ TCDDrawStyle ( i ) ] := nil
end.
