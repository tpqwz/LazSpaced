{ $Id$}
{
 /***************************************************************************
                               Grids.pas
                               ---------
                     An interface to DB aware Controls
                     Initial Revision : Sun Sep 14 2003


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{

TCustomGrid, TDrawGrid and TStringGrid for Lazarus
Copyright (C) 2002  Jesus Reyes Aguilar.
email: jesusrmx@yahoo.com.mx

}

unit Grids

{$mode objfpc}
{$H+}
{$modeswitch nestedprocvars}

interface

// RTL + FCL
// LCL
// LazUtils
uses Classes , SysUtils , Types , TypInfo , Math , FPCanvas , HtmlDefs , StrUtils , LCLStrConsts , LCLType , LCLIntf , Controls , Graphics , Forms , LMessages , StdCtrls , LResources , MaskEdit , Buttons , Clipbrd , Themes , imglist , LazFileUtils , DynamicArray , Maps , LazUTF8 , Laz2_XMLCfg , LazLoggerBase , LazUtilities , LCSVUtils , IntegerList {$ifdef WINDOWS} , messages , imm {$endif} , extctrls

const
    //GRIDFILEVERSION = 1; // Original
    //GRIDFILEVERSION = 2; // Introduced goSmoothScroll
    GRIDFILEVERSION = 3
    // Introduced Col/Row FixedAttr and NormalAttr

const
    GM_SETVALUE = LM_INTERFACELAST + 100
    GM_GETVALUE = LM_INTERFACELAST + 101
    GM_SETGRID = LM_INTERFACELAST + 102
    GM_SETBOUNDS = LM_INTERFACELAST + 103
    GM_SELECTALL = LM_INTERFACELAST + 104
    GM_SETMASK = LM_INTERFACELAST + 105
    GM_SETPOS = LM_INTERFACELAST + 106
    GM_READY = LM_INTERFACELAST + 107
    GM_GETGRID = LM_INTERFACELAST + 108

const
    EO_AUTOSIZE = $1
    EO_HOOKKEYDOWN = $2
    EO_HOOKKEYPRESS = $4
    EO_HOOKKEYUP = $8
    EO_SELECTALL = $10
    EO_IMPLEMENTED = $20

const
    DEFCOLWIDTH = 64
    DEFBUTTONWIDTH = 25
    DEFIMAGEPADDING = 2
    DEFMINSIZE = 0
    DEFMAXSIZE = 0
    DEFSIZEPRIORITY = 1

type
    EGridException = class ( Exception )

type
    // Enable CellExtent calculation
    // User can see focused cell on goRowSelect
    // Double-clicking column borders (on headers) resizes column
    // Switch scrolling mode (pixel scroll is by default)
    // Keeps focused cell visible while scrolling
    // Header cells change look when mouse is over them
    // Header cells looks pushed when clicked
    // Setting of Selection moves also cell cursor
    // Allow to resize fixed columns
    // Clicking partially visible cells will not scroll
    // Show individual cell hints
    // Show cell hints if cell text is too long
    // Show "..." if cell text is too long
    //Also add a row (if AutoAddRows in Options) if last row is empty
    // Highlight the current row
    TGridOption = ( goFixedVertLine , goFixedHorzLine , goVertLine , goHorzLine , goRangeSelect , goDrawFocusSelected , goRowSizing , goColSizing , goRowMoving , goColMoving , goEditing , goAutoAddRows , goTabs , goRowSelect , goAlwaysShowEditor , goThumbTracking , goColSpanning , goRelaxedRowSelect , goDblClickAutoSize , goSmoothScroll , goFixedRowNumbering , goScrollKeepVisible , goHeaderHotTracking , goHeaderPushedLook , goSelectionActive , goFixedColSizing , goDontScrollPartCell , goCellHints , goTruncCellHints , goCellEllipsis , goAutoAddRowsSkipContentCheck , goRowHighlight )
    TGridOptions = set of TGridOption

    // Allow scrolling to last column (so that last column can be LeftCol)
    // Allow scrolling to last row (so that last row can be TopRow)
    // Set editor's ParentColor to True
    // Set editor's ParentFont to True
    // Copy to clipboard without trailing linebreak
    TGridOption2 = ( goScrollToLastCol , goScrollToLastRow , goEditorParentColor , goEditorParentFont , goCopyWithoutTrailingLinebreak )
    TGridOptions2 = set of TGridOption2

    // Save grid structure (col/row count and Options)
    // Save grid attributes (Font,Brush,TextStyle)
    // Save Grid Content (Text in StringGrid)
    // Save Grid cursor and selection position
    TGridSaveOptions = ( soDesign , soAttributes , soContent , soPosition )
    TSaveOptions = set of TGridSaveOptions

    TGridDrawState = set of ( gdSelected , gdFocused , gdFixed , gdHot , gdPushed , gdRowHighlight )
    TGridState = ( gsNormal , gsSelecting , gsRowSizing , gsColSizing , gsRowMoving , gsColMoving , gsHeaderClicking , gsButtonColumnClicking )

    TGridZone = ( gzNormal , gzFixedCols , gzFixedRows , gzFixedCells , gzInvalid )
    TGridZoneSet = set of TGridZone

    TAutoAdvance = ( aaNone , aaDown , aaRight , aaLeft , aaRightDown , aaLeftDown , aaRightUp , aaLeftUp )

    { Option goRangeSelect: --> select a single range only, or multiple ranges }
    TRangeSelectMode = ( rsmSingle , rsmMulti )

    TItemType = ( itNormal , itCell , itColumn , itRow , itFixed , itFixedColumn , itFixedRow , itSelected )

    TColumnButtonStyle = ( cbsAuto , cbsEllipsis , cbsNone , cbsPickList , cbsCheckboxColumn , cbsButton , cbsButtonColumn )

    TTitleStyle = ( tsLazarus , tsStandard , tsNative )

    TGridFlagsOption = ( gfEditorUpdateLock , gfNeedsSelectActive , gfEditorTab , gfRevEditorTab , gfVisualChange , gfColumnsLocked , gfEditingDone , gfSizingStarted , gfPainting , gfUpdatingSize , gfClientRectChange , gfAutoEditPending , gfUpdatingScrollbar )
    TGridFlags = set of TGridFlagsOption

    TSortOrder = ( soAscending , soDescending )

    TPrefixOption = ( poNone , poHeaderClick )

    TMouseWheelOption = ( mwCursor , mwGrid )

    TCellHintPriority = ( chpAll , chpAllNoDefault , chpTruncOnly )
    // The grid can display three types of hint: the default hint (Hint property),
    // individual cell hints (OnCellHint event), and hints for truncated cells.
    // TCellHintPriority determines how the overall hint is combined when more
    // multiple hint texts are to be displayed.

    TCellProcessType = ( cpCopy , cpPaste )

const
    soAll : TSaveOptions = [ soDesign , soAttributes , soContent , soPosition ]

    DefaultGridOptions = [ goFixedVertLine , goFixedHorzLine , goVertLine , goHorzLine , goRangeSelect , goSmoothScroll ]
    DefaultGridOptions2 = [ ]

    constRubberSpace : byte = 2
    constCellPadding : byte = 3
    constColRowBorderTolerance : byte = 3

var
    // Values to be used after HighDPI scaling
    varRubberSpace : byte
    varCellpadding : byte
    varColRowBorderTolerance : byte

type

    TCustomGrid = class
    TGridColumn = class

    PCellProps = ^ TCellProps
    TCellProps = record:
        Attr : pointer
        Data : TObject
        Text : pchar

    PColRowProps = ^ TColRowProps
    TColRowProps = record:
        Size : Integer
        FixedAttr : pointer
        NormalAttr : pointer

    PGridMessage = ^ TGridMessage
    TGridMessage = record:
        LclMsg : TLMessage
        Grid : TCustomGrid
        Col , Row : Integer
        Value : string
        CellRect : TRect
        Options : Integer

type
    { Default cell editor for TStringGrid }
    { TStringCellEditor }

    TStringCellEditor = class ( TCustomMaskEdit ):
        private
        FGrid : TCustomGrid
        FCol , FRow : Integer
        protected
        procedure WndProc ( var TheMessage : TLMessage ); override;
        procedure Change; override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure msg_SetMask ( var Msg : TGridMessage ); message GM_SETMASK;
        procedure msg_SetValue ( var Msg : TGridMessage ); message GM_SETVALUE;
        procedure msg_GetValue ( var Msg : TGridMessage ); message GM_GETVALUE;
        procedure msg_SetGrid ( var Msg : TGridMessage ); message GM_SETGRID;
        procedure msg_SelectAll ( var Msg : TGridMessage ); message GM_SELECTALL;
        procedure msg_SetPos ( var Msg : TGridMessage ); message GM_SETPOS;
        procedure msg_GetGrid ( var Msg : TGridMessage ); message GM_GETGRID;
        public
        constructor Create ( Aowner : TComponent ); override;
        procedure EditingDone; override;
        property EditText
        property OnEditingDone

    { TButtonCellEditor }

    TButtonCellEditor = class ( TButton ):
        private
        FGrid : TCustomGrid
        FCol , FRow : Integer
        protected
        procedure msg_SetGrid ( var Msg : TGridMessage ); message GM_SETGRID;
        procedure msg_SetBounds ( var Msg : TGridMessage ); message GM_SETBOUNDS;
        procedure msg_SetPos ( var Msg : TGridMessage ); message GM_SETPOS;
        procedure msg_Ready ( var Msg : TGridMessage ); message GM_READY;
        procedure msg_GetGrid ( var Msg : TGridMessage ); message GM_GETGRID;
        public
        property Col : Integer read FCol
        property Row : Integer read FRow

    { TPickListCellEditor }

    TPickListCellEditor = class ( TCustomComboBox ):
        private
        FGrid : TCustomGrid
        FCol , FRow : Integer
        protected
        procedure WndProc ( var TheMessage : TLMessage ); override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure DropDown; override;
        procedure CloseUp; override;
        procedure Select; override;
        procedure Change; override;
        procedure msg_GetValue ( var Msg : TGridMessage ); message GM_GETVALUE;
        procedure msg_SetGrid ( var Msg : TGridMessage ); message GM_SETGRID;
        procedure msg_SetValue ( var Msg : TGridMessage ); message GM_SETVALUE;
        procedure msg_SetPos ( var Msg : TGridMessage ); message GM_SETPOS;
        procedure msg_GetGrid ( var Msg : TGridMessage ); message GM_GETGRID;
        public
        procedure EditingDone; override;
        property BorderStyle
        property OnEditingDone

    { TCompositeCellEditor }

    TEditorItem = record:
        Editor : TWinControl
        Align : TAlign
        ActiveControl : boolean

    TCompositeCellEditor = class ( TCustomControl ):
        private
        FGrid : TCustomGrid
        FCol , FRow : Integer
        FEditors : array of TEditorItem
        procedure DispatchMsg ( msg : TGridMessage )
        function GetMaxLength : Integer
        procedure SetMaxLength ( AValue : Integer )
        protected
        function DoUTF8KeyPress ( var UTF8Key : TUTF8Char ) : boolean; override;
        procedure msg_GetValue ( var Msg : TGridMessage ); message GM_GETVALUE;
        procedure msg_SetGrid ( var Msg : TGridMessage ); message GM_SETGRID;
        procedure msg_SetValue ( var Msg : TGridMessage ); message GM_SETVALUE;
        procedure msg_SetBounds ( var Msg : TGridMessage ); message GM_SETBOUNDS;
        procedure msg_SetMask ( var Msg : TGridMessage ); message GM_SETMASK;
        procedure msg_SelectAll ( var Msg : TGridMessage ); message GM_SELECTALL;
        procedure CMControlChange ( var Message : TLMEssage ); message CM_CONTROLCHANGE;
        procedure msg_SetPos ( var Msg : TGridMessage ); message GM_SETPOS;
        procedure msg_GetGrid ( var Msg : TGridMessage ); message GM_GETGRID;
        function GetActiveControl : TWinControl
        procedure VisibleChanging; override;
        function SendChar ( AChar : TUTF8Char ) : Integer
        procedure SetColor ( Value : TColor ); override;
        procedure WndProc ( var TheMessage : TLMessage ); override;
        procedure CustomAlignPosition ( AControl : TControl ; var ANewLeft , ANewTop , ANewWidth , ANewHeight : Integer ; var AlignRect : TRect ; AlignInfo : TAlignInfo ); override;
        public
        destructor Destroy; override;
        procedure AddEditor ( aEditor : TWinControl ; aAlign : TAlign ; ActiveCtrl : boolean )
        procedure SetFocus; override;
        function Focused : Boolean; override;
        property MaxLength : Integer read GetMaxLength write SetMaxLength
        property ActiveControl : TWinControl read GetActiveControl

    TOnDrawCell = procedure ( Sender : TObject ; aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ) of object

    TOnSelectCellEvent = procedure ( Sender : TObject ; aCol , aRow : Integer ; var CanSelect : Boolean ) of object

    TOnSelectEvent = procedure ( Sender : TObject ; aCol , aRow : Integer ) of object

    TGridOperationEvent = procedure ( Sender : TObject ; IsColumn : Boolean ; sIndex , tIndex : Integer ) of object

    THdrEvent = procedure ( Sender : TObject ; IsColumn : Boolean ; Index : Integer ) of object

    TOnCompareCells = procedure ( Sender : TObject ; ACol , ARow , BCol , BRow : Integer ; var Result : integer ) of object

    TSelectEditorEvent = procedure ( Sender : TObject ; aCol , aRow : Integer ; var Editor : TWinControl ) of object

    TOnPrepareCanvasEvent = procedure ( Sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState ) of object

    TUserCheckBoxBitmapEvent = procedure ( Sender : TObject ; const aCol , aRow : Integer ; const CheckedState : TCheckboxState ; var ABitmap : TBitmap ) of object

    TUserCheckBoxImageEvent = procedure ( Sender : TObject ; const aCol , aRow : Integer ; const CheckedState : TCheckBoxState ; var ImageList : TCustomImageList ; var ImageIndex : TImageIndex ) of object

    TValidateEntryEvent = procedure ( Sender : TObject ; aCol , aRow : Integer ; const OldValue : string ; var NewValue : String ) of object

    TToggledCheckboxEvent = procedure ( Sender : TObject ; aCol , aRow : Integer ; aState : TCheckboxState ) of object

    THeaderSizingEvent = procedure ( Sender : TObject ; const IsColumn : boolean ; const aIndex , aSize : Integer ) of object

    TCellProcessEvent = procedure ( Sender : TObject ; aCol , aRow : Integer ; processType : TCellProcessType ; var aValue : string ) of object

    TGetCellHintEvent = procedure ( Sender : TObject ; ACol , ARow : Integer ; var HintText : String ) of object

    TSaveColumnEvent = procedure ( Sender , aColumn : TObject ; aColIndex : Integer ; aCfg : TXMLConfig ; const aVersion : integer ; const aPath : string ) of object

    { TVirtualGrid }

    TVirtualGrid = class:
        private
        FColCount : Integer
        FRowCount : Integer
        FCellArr , FColArr , FRowArr : TPointerPointerArray
        function GetCells ( Col , Row : Integer ) : PCellProps
        function GetRows ( Row : Integer ) : PColRowProps
        function GetCols ( Col : Integer ) : PColRowProps
        procedure SetCells ( Col , Row : Integer ; const AValue : PCellProps )
        procedure SetRows ( Row : Integer ; const Avalue : PColRowProps )
        procedure SetColCount ( const Avalue : Integer )
        procedure SetRowCount ( const Avalue : Integer )
        procedure SetCols ( Col : Integer ; const Avalue : PColRowProps )
        protected
        procedure doDestroyItem ( Sender : TObject ; Col , Row : Integer ; var Item : Pointer )
        procedure doNewItem ( Sender : TObject ; Col , Row : Integer ; var Item : Pointer )
        procedure DeleteColRow ( IsColumn : Boolean ; index : Integer )
        procedure MoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer )
        procedure ExchangeColRow ( IsColumn : Boolean ; index , WithIndex : Integer )
        procedure InsertColRow ( IsColumn : Boolean ; Index : Integer )
        procedure DisposeCell ( var P : PCellProps ); virtual;
        procedure DisposeColRow ( var p : PColRowProps ); virtual;
        function IsColumnIndexValid ( AIndex : Integer ) : boolean; inline;
        function IsRowIndexValid ( AIndex : Integer ) : boolean; inline;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function GetDefaultCell : PcellProps
        function GetDefaultColRow : PColRowProps

        property ColCount : Integer read FColCount write SetColCount
        property RowCount : Integer read FRowCount write SetRowCount

        property Celda [ Col , Row : Integer ] : PCellProps read GetCells write SetCells
        property Cols [ Col : Integer ] : PColRowProps read GetCols write SetCols
        property Rows [ Row : Integer ] : PColRowProps read GetRows write SetRows

    { TGridColumnTitle }

    TGridColumnTitle = class ( TPersistent ):
        private
        FColumn : TGridColumn
        FCaption : PChar
        FColor : ^ TColor
        FAlignment : ^ TAlignment
        FFont : TFont
        FImageIndex : TImageIndex
        FImageLayout : TButtonLayout
        FIsDefaultTitleFont : boolean
        FLayout : ^ TTextLayout
        FPrefixOption : TPrefixOption
        FMultiline : Boolean
        FIsDefaultCaption : boolean
        procedure FontChanged ( Sender : TObject )
        function GetAlignment : TAlignment
        function GetColor : TColor
        function GetFont : TFont
        function GetLayout : TTextLayout
        function IsAlignmentStored : boolean
        function IsCaptionStored : boolean
        function IsColorStored : boolean
        function IsFontStored : boolean
        function IsLayoutStored : boolean
        procedure SetAlignment ( const AValue : TAlignment )
        procedure SetColor ( const AValue : TColor )
        procedure SetFont ( const AValue : TFont )
        procedure SetImageIndex ( const AValue : TImageIndex )
        procedure SetImageLayout ( const AValue : TButtonLayout )
        procedure SetLayout ( const AValue : TTextLayout )
        procedure SetMultiLine ( const AValue : Boolean )
        procedure SetPrefixOption ( const AValue : TPrefixOption )
        procedure WriteCaption ( Writer : TWriter )

        property IsDefaultFont : boolean read FIsDefaultTitleFont
        protected
        function GetDefaultCaption : string; virtual;
        function GetDefaultAlignment : TAlignment
        function GetDefaultColor : TColor
        function GetDefaultLayout : TTextLayout
        function GetOwner : TPersistent; override;
        function GetCaption : TCaption
        procedure SetCaption ( const AValue : TCaption ); virtual;
        procedure DefineProperties ( Filer : TFiler ); override;
        public
        constructor Create ( TheColumn : TGridColumn ); virtual;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure FillTitleDefaultFont
        procedure FixDesignFontsPPI ( const ADesignTimePPI : Integer ); virtual;
        procedure ScaleFontsPPI ( const AToPPI : Integer ; const AProportion : Double ); virtual;
        function IsDefault : boolean
        property Column : TGridColumn read FColumn
        published
        property Alignment : TAlignment read GetAlignment write SetAlignment stored IsAlignmentStored
        property Caption : TCaption read GetCaption write SetCaption stored IsCaptionStored
        property Color : TColor read GetColor write SetColor stored IsColorStored
        property Font : TFont read GetFont write SetFont stored IsFontStored
        property ImageIndex : TImageIndex read FImageIndex write SetImageIndex default - 1
        property ImageLayout : TButtonLayout read FImageLayout write SetImageLayout default blGlyphRight
        property Layout : TTextLayout read GetLayout write SetLayout stored IsLayoutStored
        property MultiLine : Boolean read FMultiLine write SetMultiLine default false
        property PrefixOption : TPrefixOption read FPrefixOption write SetPrefixOption default poNone

    { TGridColumn }

    TGridColumn = class ( TCollectionItem ):
        private
        FButtonStyle : TColumnButtonStyle
        FDropDownRows : Longint
        FTitle : TGridColumnTitle
        FWidthChanged : boolean
        FAlignment : ^ TAlignment
        FColor : ^ TColor
        FLayout : ^ TTextLayout
        FVisible : ^ Boolean
        FReadOnly : ^ Boolean
        FWidth : ^ Integer
        FFont : TFont
        FisDefaultFont : Boolean
        FPickList : TStrings
        FMinSize , FMaxSize , FSizePriority : ^ Integer
        FValueChecked , FValueUnchecked : PChar
        FTag : PtrInt
        procedure FontChanged ( Sender : TObject )
        function GetAlignment : TAlignment
        function GetColor : TColor
        function GetExpanded : Boolean
        function GetFont : TFont
        function GetGrid : TCustomGrid
        function GetLayout : TTextLayout
        function GetMaxSize : Integer
        function GetMinSize : Integer
        function GetSizePriority : Integer
        function GetReadOnly : Boolean
        function GetStoredWidth : Integer
        function GetVisible : Boolean
        function GetWidth : Integer
        function IsAlignmentStored : boolean
        function IsColorStored : boolean
        function IsFontStored : boolean
        function IsLayoutStored : boolean
        function IsMinSizeStored : boolean
        function IsMaxSizeStored : boolean
        function IsReadOnlyStored : boolean
        function IsSizePriorityStored : boolean
        function IsValueCheckedStored : boolean
        function IsValueUncheckedStored : boolean
        function IsVisibleStored : boolean
        function IsWidthStored : boolean
        procedure SetAlignment ( const AValue : TAlignment )
        procedure SetButtonStyle ( const AValue : TColumnButtonStyle )
        procedure SetColor ( const AValue : TColor )
        procedure SetExpanded ( const AValue : Boolean )
        procedure SetFont ( const AValue : TFont )
        procedure SetLayout ( const AValue : TTextLayout )
        procedure SetMaxSize ( const AValue : Integer )
        procedure SetMinSize ( const Avalue : Integer )
        procedure SetPickList ( const AValue : TStrings )
        procedure SetReadOnly ( const AValue : Boolean )
        procedure SetSizePriority ( const AValue : Integer )
        procedure SetTitle ( const AValue : TGridColumnTitle )
        procedure SetValueChecked ( const AValue : string )
        procedure SetValueUnchecked ( const AValue : string )
        procedure SetVisible ( const AValue : Boolean )
        procedure SetWidth ( const AValue : Integer )
        protected
        function GetDisplayName : string; override;
        function GetDefaultAlignment : TAlignment; virtual;
        function GetDefaultColor : TColor; virtual;
        function GetDefaultLayout : TTextLayout; virtual;
        function GetDefaultMaxSize : Integer; virtual;
        function GetDefaultMinSize : Integer; virtual;
        function GetDefaultReadOnly : boolean; virtual;
        function GetDefaultSizePriority : Integer
        function GetDefaultVisible : boolean; virtual;
        function GetDefaultValueChecked : string; virtual;
        function GetDefaultValueUnchecked : string; virtual;
        function GetDefaultWidth : Integer; virtual;
        function GetPickList : TStrings; virtual;
        function GetValueChecked : string
        function GetValueUnchecked : string
        procedure ColumnChanged; virtual;
        procedure AllColumnsChange
        function CreateTitle : TGridColumnTitle; virtual;
        procedure SetIndex ( Value : Integer ); override;
        property IsDefaultFont : boolean read FIsDefaultFont
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure FillDefaultFont
        procedure FixDesignFontsPPI ( const ADesignTimePPI : Integer ); virtual;
        procedure ScaleFontsPPI ( const AToPPI : Integer ; const AProportion : Double ); virtual;
        function IsDefault : boolean; virtual;
        property Grid : TCustomGrid read GetGrid
        property DefaultWidth : Integer read GetDefaultWidth
        property StoredWidth : Integer read GetStoredWidth
        property WidthChanged : boolean read FWidthChanged

        published
        property Alignment : TAlignment read GetAlignment write SetAlignment stored IsAlignmentStored
        property ButtonStyle : TColumnButtonStyle read FButtonStyle write SetButtonStyle default cbsAuto
        property Color : TColor read GetColor write SetColor stored IsColorStored
        property DropDownRows : Longint read FDropDownRows write FDropDownRows default 7
        property Expanded : Boolean read GetExpanded write SetExpanded default True
        property Font : TFont read GetFont write SetFont stored IsFontStored
        property Layout : TTextLayout read GetLayout write SetLayout stored IsLayoutStored
        property MinSize : Integer read GetMinSize write SetMinSize stored IsMinSizeStored
        property MaxSize : Integer read GetMaxSize write SetMaxSize stored isMaxSizeStored
        property PickList : TStrings read GetPickList write SetPickList
        property ReadOnly : Boolean read GetReadOnly write SetReadOnly stored IsReadOnlyStored
        property SizePriority : Integer read GetSizePriority write SetSizePriority stored IsSizePriorityStored
        property Tag : PtrInt read FTag write FTag default 0
        property Title : TGridColumnTitle read FTitle write SetTitle
        property Width : Integer read GetWidth write SetWidth stored IsWidthStored
        property Visible : Boolean read GetVisible write SetVisible stored IsVisibleStored
        property ValueChecked : string read GetValueChecked write SetValueChecked stored IsValueCheckedStored
        property ValueUnchecked : string read GetValueUnchecked write SetValueUnchecked stored IsValueUncheckedStored

    TGridPropertyBackup = record:
        ValidData : boolean
        FixedRowCount : Integer
        FixedColCount : Integer
        RowCount : Integer
        ColCount : Integer

    { TGridColumns }

    TGridColumns = class ( TCollection ):
        private
        FGrid : TCustomGrid
        function GetColumn ( Index : Integer ) : TGridColumn
        function GetEnabled : Boolean
        procedure SetColumn ( Index : Integer ; Value : TGridColumn )
        function GetVisibleCount : Integer
        protected
        function GetOwner : TPersistent; override;
        procedure Update ( Item : TCollectionItem ); override;
        procedure TitleFontChanged
        procedure FontChanged
        procedure RemoveColumn ( Index : Integer )
        procedure MoveColumn ( FromIndex , ToIndex : Integer ); virtual;
        procedure ExchangeColumn ( Index , WithIndex : Integer )
        procedure InsertColumn ( Index : Integer )
        public
        constructor Create ( AGrid : TCustomGrid ; aItemClass : TCollectionItemClass )
        function Add : TGridColumn
        procedure Clear
        function ColumnByTitle ( const aTitle : string ) : TGridColumn
        function RealIndex ( Index : Integer ) : Integer
        function IndexOf ( Column : TGridColumn ) : Integer
        function IsDefault : boolean
        function HasIndex ( Index : Integer ) : boolean
        function VisibleIndex ( Index : Integer ) : Integer
        property Grid : TCustomGrid read FGrid
        property Items [ Index : Integer ] : TGridColumn read GetColumn write SetColumn
        default
        property VisibleCount : Integer read GetVisibleCount
        property Enabled : Boolean read GetEnabled

type
    TGridCoord = TPoint
    TGridRect = TRect
    TGridRectArray = array of TGridRect

    TSizingRec = record:
        Index : Integer
        OffIni , OffEnd : Integer
        DeltaOff : Integer
        PrevLine : boolean
        PrevOffset : Integer

    TGridDataCache = record:
        FixedWidth : Integer
        // Sum( Fixed ColsWidths[i] )
        FixedHeight : Integer
        // Sum( Fixed RowsHeights[i] )
        GridWidth : Integer
        // Sum( ColWidths[i] )
        GridHeight : Integer
        // Sum( RowHeights[i] )
        ClientWidth : Integer
        // Width-VertScrollbar.Size
        ClientHeight : Integer
        // Height-HorzScrollbar.Size
        ClientRect : TRect
        // Cache for ClientRect - GetBorderWidth need for Bidi
        ScrollWidth : Integer
        // ClientWidth-FixedWidth
        ScrollHeight : Integer
        // ClientHeight-FixedHeight
        HScrollBarNetRange : Integer
        //ScrollBar Range-Page
        VisibleGrid : TRect
        // Visible non fixed rectangle of cellcoordinates
        MaxClientXY : Tpoint
        // VisibleGrid.BottomRight (pixel) coordinates
        ValidRows : boolean
        // true if there are not fixed columns to show
        ValidCols : boolean
        // true if there are not fixed rows to show
        ValidGrid : boolean
        // true if there are not fixed cells to show
        AccumWidth : TIntegerList
        // Accumulated width per column
        AccumHeight : TIntegerList
        // Accumulated Height per row
        TLColOff , TLRowOff : Integer
        // TopLeft Offset in pixels
        MaxTopLeft : TPoint
        // Max Top left ( cell coorditates)
        MaxTLOffset : TPoint
        // Max Top left offset of the last cell
        HotCell : TPoint
        // currently hot cell
        HotCellPainted : boolean
        // HotCell was already painter?
        HotGridZone : TGridZone
        // GridZone of last MouseMove
        ClickCell : TPoint
        // Cell coords of the latest mouse click
        ClickMouse : TPoint
        // mouse coords of the latest mouse click
        PushedCell : TPoint
        // Cell coords of cell being pushed
        PushedMouse : TPoint
        // mouse Coords of the cell being pushed
        ClickCellPushed : boolean
        // Header Cell is currently pushed?
        FullVisibleGrid : TRect
        // visible cells excluding partially visible cells
        MouseCell : TPoint
        // Cell which contains the mouse
        OldMaxTopLeft : TPoint
        // previous MaxTopleft (before col sizing)

    TGridCursorState = ( gcsDefault , gcsColWidthChanging , gcsRowHeightChanging , gcsDragging )

    TGridScrollerDoScroll = procedure ( Dir : TPoint ) of object

    { TGridScroller }

    TGridScroller = class:
        private
        Dir : TPoint
        Timer : TTimer
        Callback : TGridScrollerDoScroll
        procedure TimerTick ( Sender : TObject )
        public
        constructor Create ( DoScroll : TGridScrollerDoScroll )
        destructor Destroy; override;
        procedure Start ( ADir : TPoint )

type

    { TCustomGrid }

    TCustomGrid = class ( TCustomControl ):
        private
        FAlternateColor : TColor
        FAutoAdvance : TAutoAdvance
        FAutoEdit : boolean
        FAutoFillColumns : boolean
        FBorderColor : TColor
        FDefaultDrawing : Boolean
        FEditor : TWinControl
        FEditorHidingCount : Integer
        FEditorMode : Boolean
        FEditorOldValue : string
        FEditorShowing : Boolean
        FEditorKey : Boolean
        FEditorOptions : Integer
        FExtendedSelect : boolean
        FFastEditing : boolean
        FAltColorStartNormal : boolean
        FFlat : Boolean
        FOnAfterSelection : TOnSelectEvent
        FOnLoadColumn : TSaveColumnEvent
        FOnSaveColumn : TSaveColumnEvent
        FRangeSelectMode : TRangeSelectMode
        FSelections : TGridRectArray
        FOnUserCheckboxBitmap : TUserCheckboxBitmapEvent
        FOnUserCheckboxImage : TUserCheckBoxImageEvent
        FSortOrder : TSortOrder
        FSortColumn : Integer
        FSortLCLImages : TLCLGlyphs
        FTabAdvance : TAutoAdvance
        FTitleImageList : TCustomImageList
        FTitleImageListWidth : Integer
        FTitleStyle : TTitleStyle
        FAscImgInd : TImageIndex
        FDescImgInd : TImageIndex
        FOnCompareCells : TOnCompareCells
        FGridLineStyle : TPenStyle
        FGridLineWidth : Integer
        FDefColWidth , FDefRowHeight : Integer
        FRealizedDefColWidth , FRealizedDefRowHeight : Integer
        FCol , FRow , FFixedCols , FFixedRows : Integer
        FOnEditButtonClick : TNotifyEvent
        FOnButtonClick : TOnSelectEvent
        FOnPickListSelect : TNotifyEvent
        FOnCheckboxToggled : TToggledCheckboxEvent
        FOnPrepareCanvas : TOnPrepareCanvasEvent
        FOnSelectEditor : TSelectEditorEvent
        FOnValidateEntry : TValidateEntryEvent
        FGridLineColor , FFixedGridLineColor : TColor
        FFixedColor , FFixedHotColor , FFocusColor , FSelectedColor : TColor
        FDisabledFontColor : TColor
        FFadeUnfocusedSelection : boolean
        FFocusRectVisible : boolean
        FCols , FRows : TIntegerList
        FRowSizesValid : Boolean
        // see UpdateCachedSizes
        FRowSizesGeneration : Cardinal
        FsaveOptions : TSaveOptions
        FScrollBars : TScrollStyle
        FSelectActive : Boolean
        FTopLeft : TPoint
        FPivot : TPoint
        FRange : TRect
        FDragDx : Integer
        FMoveLast : TPoint
        FUpdateCount : Integer
        FGCache : TGridDataCache
        FOptions : TGridOptions
        FOptions2 : TGridOptions2
        FOnDrawCell : TOnDrawcell
        FOnBeforeSelection : TOnSelectEvent
        FOnSelection : TOnSelectEvent
        FOnTopLeftChanged : TNotifyEvent
        FUseXORFeatures : boolean
        FValidateOnSetSelection : boolean
        FVSbVisible , FHSbVisible : ShortInt
        // state: -1 not initialized, 0 hidden, 1 visible
        FDefaultTextStyle : TTextStyle
        FLastWidth : Integer
        FTitleFont , FLastFont : TFont
        FTitleFontIsDefault : boolean
        FColumns : TGridColumns
        FButtonEditor : TButtonCellEditor
        FStringEditor : TStringCellEditor
        FButtonStringEditor : TCompositeCellEditor
        FPickListEditor : TPickListCellEditor
        FExtendedColSizing : boolean
        FExtendedRowSizing : boolean
        FUpdatingAutoFillCols : boolean
        FGridBorderStyle : TBorderStyle
        FGridFlags : TGridFlags
        FGridPropBackup : TGridPropertyBackup
        FStrictSort : boolean
        FIgnoreClick : boolean
        FAllowOutboundEvents : boolean
        FColumnClickSorts : boolean
        FHeaderHotZones : TGridZoneSet
        FHeaderPushZones : TGridZoneSet
        FCursorChangeLock : Integer
        FCursorState : TGridCursorState
        FColRowDragIndicatorColor : TColor
        FSavedCursor : TCursor
        FSpecialCursors : array [ gcsColWidthChanging .. gcsDragging ] of TCursor
        FSizing : TSizingRec
        FRowAutoInserted : Boolean
        FMouseWheelOption : TMouseWheelOption
        FSavedHint : String
        FCellHintPriority : TCellHintPriority
        FOnGetCellHint : TGetCellHintEvent
        FScroller : TGridScroller
        procedure AdjustCount ( IsColumn : Boolean ; OldValue , NewValue : Integer )
        procedure CacheVisibleGrid
        procedure CancelSelection
        procedure CheckFixedCount ( aCol , aRow , aFCol , aFRow : Integer )
        procedure CheckCount ( aNewColCount , aNewRowCount : Integer ; FixEditor : boolean = true )
        procedure CheckIndex ( IsColumn : Boolean ; Index : Integer )
        function CheckTopLeft ( aCol , aRow : Integer ; CheckCols , CheckRows : boolean ) : boolean
        function GetQuickColRow : TPoint
        procedure SetQuickColRow ( AValue : TPoint )
        function IsCellButtonColumn ( ACell : TPoint ) : boolean
        function GetSelectedColumn : TGridColumn
        procedure SetAlternateColor ( const AValue : TColor )
        procedure SetAutoFillColumns ( const AValue : boolean )
        procedure SetBorderColor ( const AValue : TColor )
        procedure SetColumnClickSorts ( const AValue : boolean )
        procedure SetColumns ( const AValue : TGridColumns )
        procedure SetEditorOptions ( const AValue : Integer )
        procedure SetEditorBorderStyle ( const AValue : TBorderStyle )
        procedure SetAltColorStartNormal ( const AValue : boolean )
        procedure SetFlat ( const AValue : Boolean )
        procedure SetFocusRectVisible ( const AValue : Boolean )
        procedure ScrollerDoScroll ( Dir : TPoint )
        procedure SetScroller ( Dir : TPoint )
        procedure SetTitleImageList ( const AValue : TCustomImageList )
        procedure SetTitleImageListWidth ( const aTitleImageListWidth : Integer )
        procedure SetTitleFont ( const AValue : TFont )
        procedure SetTitleStyle ( const AValue : TTitleStyle )
        procedure SetUseXorFeatures ( const AValue : boolean )
        function doColSizing ( X , Y : Integer ) : Boolean
        function doRowSizing ( X , Y : Integer ) : Boolean
        procedure doColMoving ( X , Y : Integer )
        procedure doPushCell
        procedure doRowMoving ( X , Y : Integer )
        procedure doTopleftChange ( DimChg : Boolean )
        procedure DrawXORVertLine ( X : Integer )
        procedure DrawXORHorzLine ( Y : Integer )
        function EditorGetValue ( validate : boolean = false ) : boolean
        procedure EditorPos
        procedure EditorShowChar ( Ch : TUTF8Char )
        procedure EditorSetMode ( const AValue : Boolean )
        procedure EditorSetValue
        function EditorAlwaysShown : Boolean
        procedure FixPosition ( IsColumn : Boolean ; aIndex : Integer )
        procedure FixScroll
        function GetLeftCol : Integer
        function GetColCount : Integer
        function GetColWidths ( Acol : Integer ) : Integer
        function GetColumns : TGridColumns
        function GetDefColWidth : Integer
        function GetDefRowHeight : Integer
        function GetEditorBorderStyle : TBorderStyle
        function GetBorderWidth : Integer
        procedure GetTitleImageInfo ( aColumnIndex : Integer ; out ImgIndex : Integer ; out ImgLayout : TButtonLayout )
        procedure GetSortTitleImageInfo ( aColumnIndex : Integer ; out ImgList : TCustomImageList ; out ImgIndex , ImgListWidth : Integer ; out NativeSortGlyphs : Boolean )
        function GetRowCount : Integer
        function GetRowHeights ( Arow : Integer ) : Integer
        function GetSelectedRange ( AIndex : Integer ) : TGridRect
        function GetSelectedRangeCount : Integer
        function GetSelection : TGridRect
        function GetSpecialCursor ( ACursorState : TGridCursorState ) : TCursor
        function GetTopRow : Longint
        function GetVisibleColCount : Integer
        function GetVisibleGrid : TRect
        function GetVisibleRowCount : Integer
        procedure HeadersMouseMove ( const X , Y : Integer )
        procedure InternalAutoFillColumns
        function InternalNeedBorder : boolean
        procedure InternalSetColWidths ( aCol , aValue : Integer )
        procedure InternalUpdateColumnWidths
        procedure InvalidateMovement ( DCol , DRow : Integer ; OldRange : TRect )
        function IsAltColorStored : boolean
        function IsColumnsStored : boolean
        function IsPushCellActive : boolean
        procedure LoadColumns ( cfg : TXMLConfig ; Version : integer )
        function LoadResBitmapImage ( const ResName : string ) : TBitmap
        procedure LoadSub ( ACfg : TXMLConfig )
        procedure OnTitleFontChanged ( Sender : TObject )
        procedure ReadColumns ( Reader : TReader )
        procedure ReadColWidths ( Reader : TReader )
        procedure ReadRowHeights ( Reader : TReader )
        procedure ResetHotCell
        procedure ResetPushedCell ( ResetColRow : boolean = True )
        procedure RestoreCursor
        procedure SaveColumns ( cfg : TXMLConfig ; Version : integer )
        function ScrollToCell ( const aCol , aRow : Integer ; const ForceFullyVisible : Boolean = True ) : Boolean
        function ScrollGrid ( Relative : Boolean ; DCol , DRow : Integer ) : TPoint
        procedure SetCol ( AValue : Integer )
        procedure SetColWidths ( Acol : Integer ; Avalue : Integer )
        procedure SetColRowDragIndicatorColor ( const AValue : TColor )
        procedure SetDefColWidth ( AValue : Integer )
        procedure SetDefRowHeight ( AValue : Integer )
        procedure SetDefaultDrawing ( const AValue : Boolean )
        procedure SetEditor ( AValue : TWinControl )
        procedure SetFocusColor ( const AValue : TColor )
        procedure SetGridLineColor ( const AValue : TColor )
        procedure SetFixedGridLineColor ( const AValue : TColor )
        procedure SetGridLineStyle ( const AValue : TPenStyle )
        procedure SetGridLineWidth ( const AValue : Integer )
        procedure SetLeftCol ( const AValue : Integer )
        procedure SetOptions ( const AValue : TGridOptions )
        procedure SetOptions2 ( const AValue : TGridOptions2 )
        procedure SetRangeSelectMode ( const AValue : TRangeSelectMode )
        procedure SetRow ( AValue : Integer )
        procedure SetRowCount ( AValue : Integer )
        procedure SetRowHeights ( Arow : Integer ; Avalue : Integer )
        procedure SetScrollBars ( const AValue : TScrollStyle )
        procedure SetSelectActive ( const AValue : Boolean )
        procedure SetSelection ( const AValue : TGridRect )
        procedure SetSpecialCursor ( ACursorState : TGridCursorState ; const AValue : TCursor )
        procedure SetTopRow ( const AValue : Integer )
        function StartColSizing ( const X , Y : Integer ) : boolean
        procedure ChangeCursor ( ACursor : TCursor ; ASaveCurrentCursor : Boolean = true )
        function TitleFontIsStored : Boolean
        procedure TryScrollTo ( aCol , aRow : Integer ; ClearColOff , ClearRowOff : Boolean )
        procedure InvalidateRowSizes
        procedure UpdateCachedSizes
        procedure UpdateSBVisibility
        procedure UpdateSizes
        procedure WriteColumns ( Writer : TWriter )
        procedure WriteColWidths ( Writer : TWriter )
        procedure WriteRowHeights ( Writer : TWriter )
        procedure WMEraseBkgnd ( var message : TLMEraseBkgnd ); message LM_ERASEBKGND;
        procedure WMGetDlgCode ( var Msg : TLMNoParams ); message LM_GETDLGCODE;
        protected
        fGridState : TGridState
        function RTLSign : Integer
        class procedure WSRegisterClass; override;
        procedure AddSelectedRange
        procedure AdjustClientRect ( var ARect : TRect ); override;
        procedure AdjustEditorBounds ( NewCol , NewRow : Integer ); virtual;
        procedure AfterMoveSelection ( const prevCol , prevRow : Integer ); virtual;
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure AutoAdjustColumn ( aCol : Integer ); virtual;
        procedure BeforeMoveSelection ( const DCol , DRow : Integer ); virtual;
        procedure BeginAutoDrag; override;
        function BoxRect ( ALeft , ATop , ARight , ABottom : Longint ) : TRect
        procedure CacheMouseDown ( const X , Y : Integer )
        procedure CalcAutoSizeColumn ( const Index : Integer ; var AMin , AMax , APriority : Integer ); virtual;
        procedure CalcCellExtent ( acol , aRow : Integer ; var aRect : TRect ); overload; virtual; deprecated 'old function';
        procedure CalcFocusRect ( var ARect : TRect ; adjust : boolean = true )
        procedure CalcMaxTopLeft
        procedure CalcScrollbarsRange
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        function CanEditShow : Boolean; virtual;
        function CanGridAcceptKey ( Key : Word ; Shift : TShiftState ) : Boolean; virtual;
        procedure CellClick ( const aCol , aRow : Integer ; const Button : TMouseButton ); virtual;
        procedure CellExtent ( const aCol , aRow : Integer ; var R : TRect ; out exCol : Integer )
        procedure CheckLimits ( var aCol , aRow : Integer )
        procedure CheckLimitsWithError ( const aCol , aRow : Integer )
        procedure CMBiDiModeChanged ( var Message : TLMessage ); message CM_BIDIMODECHANGED;
        procedure CMMouseEnter ( var Message : TLMessage ); message CM_MOUSEENTER;
        procedure CMMouseLeave ( var Message : TLMessage ); message CM_MouseLeave;
        procedure ColRowDeleted ( IsColumn : Boolean ; index : Integer ); virtual;
        procedure ColRowExchanged ( IsColumn : Boolean ; index , WithIndex : Integer ); virtual;
        procedure ColRowInserted ( IsColumn : boolean ; index : integer ); virtual;
        procedure ColRowMoved ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ); virtual;
        function ColRowToOffset ( IsCol , Relative : Boolean ; Index : Integer ; out StartPos , EndPos : Integer ) : Boolean
        function ColumnIndexFromGridColumn ( Column : Integer ) : Integer
        function ColumnFromGridColumn ( Column : Integer ) : TGridColumn
        procedure ColumnsChanged ( aColumn : TGridColumn )
        procedure ColWidthsChanged; virtual;
        function CreateColumns : TGridColumns; virtual;
        procedure CheckNewCachedSizes ( var AGCache : TGridDataCache ); virtual;
        procedure CreateWnd; override;
        procedure CreateParams ( var Params : TCreateParams ); override;
        procedure Click; override;
        procedure DblClick; override;
        function DefaultColWidthIsStored : Boolean
        function DefaultRowHeightIsStored : Boolean
        procedure DefineProperties ( Filer : TFiler ); override;
        procedure DestroyHandle; override;
        function DialogChar ( var Message : TLMKey ) : boolean; override;
        function DoCompareCells ( Acol , ARow , Bcol , BRow : Integer ) : Integer; virtual;
        procedure DoCopyToClipboard; virtual;
        procedure DoCutToClipboard; virtual;
        procedure DoEditButtonClick ( const ACol , ARow : Integer ); virtual;
        procedure DoEditorHide; virtual;
        procedure DoEditorShow; virtual;
        procedure DoExit; override;
        procedure DoEnter; override;
        procedure DoLoadColumn ( Sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ); virtual;
        procedure DoSaveColumn ( Sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ); virtual;
        function DoMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean; override;
        function DoMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ) : Boolean; override;
        function DoMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ) : Boolean; override;
        function DoMouseWheelLeft ( Shift : TShiftState ; MousePos : TPoint ) : Boolean; override;
        function DoMouseWheelRight ( Shift : TShiftState ; MousePos : TPoint ) : Boolean; override;
        procedure DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ); override;
        procedure DoOnChangeBounds; override;
        procedure DoOPDeleteColRow ( IsColumn : Boolean ; index : Integer )
        procedure DoOPExchangeColRow ( IsColumn : Boolean ; index , WithIndex : Integer )
        procedure DoOPInsertColRow ( IsColumn : boolean ; index : integer )
        procedure DoOPMoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer )
        procedure DoPasteFromClipboard; virtual;
        procedure DoPrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ); virtual;
        procedure DoOnResize; override;
        procedure DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ); override;
        function DoUTF8KeyPress ( var UTF8Key : TUTF8Char ) : boolean; override;
        procedure DrawBorder
        procedure DrawAllRows; virtual;
        procedure DrawFillRect ( aCanvas : TCanvas ; R : TRect )
        // Use FillRect after calc the new rect depened on Right To Left
        procedure DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); virtual;
        procedure DrawCellGrid ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); virtual;
        procedure DrawTextInCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); virtual;
        procedure DrawThemedCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState )
        procedure DrawCellText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ; aText : String ); virtual;
        procedure DrawGridCheckboxBitmaps ( const aCol , aRow : Integer ; const aRect : TRect ; const aState : TCheckboxState ); virtual;
        procedure DrawButtonCell ( const aCol , aRow : Integer ; aRect : TRect ; const aState : TGridDrawState )
        procedure DrawColRowMoving
        procedure DrawColumnText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); virtual;
        procedure DrawColumnTitleImage ( var ARect : TRect ; AColumnIndex : Integer )
        procedure DrawEdges
        procedure DrawFocusRect ( aCol , aRow : Integer ; ARect : TRect ); virtual;
        procedure DrawRow ( aRow : Integer ); virtual;
        procedure EditButtonClicked ( Sender : TObject )
        procedure EditordoGetValue; virtual;
        procedure EditordoResetValue; virtual;
        procedure EditordoSetValue; virtual;
        function EditorCanAcceptKey ( const ch : TUTF8Char ) : boolean; virtual;
        function EditorIsReadOnly : boolean; virtual;
        procedure EditorHide; virtual;
        function EditorLocked : boolean
        // Returns true if grid and current column allow editing
        Function EditingAllowed ( ACol : Integer = - 1 ) : Boolean; virtual;
        procedure EditorSelectAll
        procedure EditorShow ( const SelAll : boolean ); virtual;
        procedure EditorShowInCell ( const aCol , aRow : Integer ); virtual;
        procedure EditorWidthChanged ( aCol , aWidth : Integer ); virtual;
        function FirstGridColumn : integer; virtual;
        function FixedGrid : boolean
        procedure FontChanged ( Sender : TObject ); override;
        procedure GetAutoFillColumnInfo ( const Index : Integer ; var aMin , aMax , aPriority : Integer ); virtual;
        function GetCellHintText ( ACol , ARow : Integer ) : string; virtual;
        function GetCells ( ACol , ARow : Integer ) : string; virtual;
        function GetColumnAlignment ( Column : Integer ; ForTitle : Boolean ) : TAlignment
        function GetColumnColor ( Column : Integer ; ForTitle : Boolean ) : TColor
        function GetColumnFont ( Column : Integer ; ForTitle : Boolean ) : TFont
        function GetColumnLayout ( Column : Integer ; ForTitle : boolean ) : TTextLayout
        function GetColumnReadonly ( Column : Integer ) : boolean
        function GetColumnTitle ( Column : Integer ) : string
        function GetColumnWidth ( Column : Integer ) : Integer
        function GetDeltaMoveNext ( const Inverse : boolean ; var ACol , ARow : Integer ; const AAutoAdvance : TAutoAdvance ) : boolean; virtual;
        function GetDefaultColumnAlignment ( Column : Integer ) : TAlignment; virtual;
        function GetDefaultColumnWidth ( Column : Integer ) : Integer; virtual;
        function GetDefaultColumnLayout ( Column : Integer ) : TTextLayout; virtual;
        function GetDefaultColumnReadOnly ( Column : Integer ) : boolean; virtual;
        function GetDefaultColumnTitle ( Column : Integer ) : string; virtual;
        function GetDefaultEditor ( Column : Integer ) : TWinControl; virtual;
        function GetDefaultRowHeight : integer; virtual;
        function GetGridDrawState ( ACol , ARow : Integer ) : TGridDrawState
        procedure GetImageForCheckBox ( const aCol , aRow : Integer ; CheckBoxView : TCheckBoxState ; var ImageList : TCustomImageList ; var ImageIndex : TImageIndex ; var Bitmap : TBitmap ); virtual;
        function GetScrollBarPosition ( Which : integer ) : Integer
        function GetSmoothScroll ( Which : Integer ) : Boolean; virtual;
        procedure GetSBVisibility ( out HsbVisible , VsbVisible : boolean ); virtual;
        procedure GetSBRanges ( const HsbVisible , VsbVisible : boolean ; out HsbRange , VsbRange , HsbPage , VsbPage , HsbPos , VsbPos : Integer ); virtual;
        procedure GetSelectedState ( AState : TGridDrawState ; out IsSelected : boolean ); virtual;
        function GetEditMask ( ACol , ARow : Longint ) : string; virtual;
        function GetEditText ( ACol , ARow : Longint ) : string; virtual;
        function GetFixedcolor : TColor; virtual;
        function GetFirstVisibleColumn : Integer
        function GetFirstVisibleRow : Integer
        function GetLastVisibleColumn : Integer
        function GetLastVisibleRow : Integer
        function GetSelectedColor : TColor; virtual;
        function GetTitleShowPrefix ( Column : Integer ) : boolean
        function GetPxTopLeft : TPoint
        function GetTruncCellHintText ( ACol , ARow : Integer ) : string; virtual;
        function GridColumnFromColumnIndex ( ColumnIndex : Integer ) : Integer
        procedure GridMouseWheel ( Shift : TShiftState ; Delta : Integer ); virtual;
        procedure HeaderClick ( IsColumn : Boolean ; index : Integer ); virtual;
        procedure HeaderSized ( IsColumn : Boolean ; index : Integer ); virtual;
        procedure HeaderSizing ( const IsColumn : boolean ; const AIndex , ASize : Integer ); virtual;
        procedure HideCellHintWindow
        procedure InternalSetColCount ( ACount : Integer )
        procedure InvalidateCell ( aCol , aRow : Integer ; Redraw : Boolean ); overload;
        procedure InvalidateFromCol ( ACol : Integer )
        procedure InvalidateGrid
        procedure InvalidateFocused
        function IsColumnIndexValid ( AIndex : Integer ) : boolean
        function IsRowIndexValid ( AIndex : Integer ) : boolean
        function IsColumnIndexVariable ( AIndex : Integer ) : boolean
        function IsRowIndexVariable ( AIndex : Integer ) : boolean
        function GetIsCellTitle ( aCol , aRow : Integer ) : boolean; virtual;
        function GetIsCellSelected ( aCol , aRow : Integer ) : boolean; virtual;
        function IsEmptyRow ( ARow : Integer ) : Boolean
        function IsMouseOverCellButton ( X , Y : Integer ) : boolean
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure KeyUp ( var Key : Word ; Shift : TShiftState ); override;
        procedure KeyPress ( var Key : char ); override;
        procedure LoadContent ( cfg : TXMLConfig ; Version : Integer ); virtual;
        procedure LoadGridOptions ( cfg : TXMLConfig ; Version : Integer ); virtual;
        procedure Loaded; override;
        procedure LockEditor
        function MouseButtonAllowed ( Button : TMouseButton ) : boolean; virtual;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        function MoveExtend ( Relative : Boolean ; DCol , DRow : Integer ; ForceFullyVisible : Boolean = True ) : Boolean
        function MoveNextAuto ( const Inverse : boolean ) : boolean
        function MoveNextSelectable ( Relative : Boolean ; DCol , DRow : Integer ) : Boolean; virtual;
        procedure MoveSelection; virtual;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function OffsetToColRow ( IsCol , Physical : Boolean ; Offset : Integer ; out Index , Rest : Integer ) : Boolean
        procedure Paint; override;
        procedure PickListItemSelected ( Sender : TObject )
        procedure PrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ); virtual;
        procedure PrepareCellHints ( ACol , ARow : Integer ); virtual;
        function RangeContains ( const ARange : TGridRect ; ACol , ARow : Integer ) : Boolean
        procedure ResetDefaultColWidths; virtual;
        procedure ResetEditor
        procedure ResetLastMove
        function ResetOffset ( chkCol , ChkRow : Boolean ) : Boolean
        procedure ResetSizes; virtual;
        procedure ResizeColumn ( aCol , aWidth : Integer )
        procedure ResizeRow ( aRow , aHeight : Integer )
        procedure RowHeightsChanged; virtual;
        procedure SaveContent ( cfg : TXMLConfig ); virtual;
        procedure SaveGridOptions ( cfg : TXMLConfig ); virtual;
        procedure ScrollBarRange ( Which : Integer ; aRange , aPage , aPos : Integer )
        procedure ScrollBarPosition ( Which , Value : integer )
        function ScrollBarIsVisible ( Which : Integer ) : Boolean
        procedure ScrollBarPage ( Which : Integer ; aPage : Integer )
        procedure ScrollBarShow ( Which : Integer ; aValue : boolean )
        function ScrollBarAutomatic ( Which : TScrollStyle ) : boolean; virtual;
        procedure ScrollBy ( DeltaX , DeltaY : Integer ); override;
        procedure SelectEditor; virtual;
        function SelectCell ( ACol , ARow : Integer ) : Boolean; virtual;
        procedure SetCanvasFont ( aFont : TFont )
        procedure SetColCount ( AValue : Integer ); virtual;
        procedure SetColor ( Value : TColor ); override;
        procedure SetColRow ( const ACol , ARow : Integer ; withEvents : boolean = false )
        procedure SetCursor ( AValue : TCursor ); override;
        procedure SetEditText ( ACol , ARow : Longint ; const Value : string ); virtual;
        procedure SetBorderStyle ( NewStyle : TBorderStyle ); override;
        procedure SetFixedcolor ( const AValue : TColor ); virtual;
        procedure SetFixedCols ( const AValue : Integer ); virtual;
        procedure SetFixedRows ( const AValue : Integer ); virtual;
        procedure SetRawColWidths ( ACol : Integer ; AValue : Integer )
        procedure SetSelectedColor ( const AValue : TColor ); virtual;
        procedure SetFadeUnfocusedSelection ( const AValue : boolean )
        procedure ShowCellHintWindow ( APoint : TPoint )
        procedure SizeChanged ( OldColCount , OldRowCount : Integer ); virtual;
        procedure Sort ( ColSorting : Boolean ; index , IndxFrom , IndxTo : Integer ); virtual;
        procedure StartPushCell
        procedure TopLeftChanged; virtual;
        function TryMoveSelection ( Relative : Boolean ; var DCol , DRow : Integer ) : Boolean
        function TrySmoothScrollBy ( aColDelta , aRowDelta : Integer ) : Boolean
        procedure UnLockEditor
        procedure UnprepareCellHints; virtual;
        procedure UpdateHorzScrollBar ( const aVisible : boolean ; const aRange , aPage , aPos : Integer ); virtual;
        procedure UpdateSelectionRange
        procedure UpdateVertScrollbar ( const aVisible : boolean ; const aRange , aPage , aPos : Integer ); virtual;
        procedure UpdateBorderStyle
        function ValidateEntry ( const ACol , ARow : Integer ; const OldValue : string ; var NewValue : string ) : boolean; virtual;
        procedure VisualChange; virtual;
        procedure WMSize ( var Message : TLMSize ); message LM_SIZE;
        procedure WMHScroll ( var message : TLMHScroll ); message LM_HSCROLL;
        procedure WMVScroll ( var message : TLMVScroll ); message LM_VSCROLL;
        procedure WMKillFocus ( var message : TLMKillFocus ); message LM_KILLFOCUS;
        procedure WMSetFocus ( var message : TLMSetFocus ); message LM_SETFOCUS;
        procedure WndProc ( var TheMessage : TLMessage ); override;
        property AllowOutboundEvents : boolean read FAllowOutboundEvents write FAllowOutboundEvents default true
        property AlternateColor : TColor read FAlternateColor write SetAlternateColor stored IsAltColorStored
        property AutoAdvance : TAutoAdvance read FAutoAdvance write FAutoAdvance default aaRight
        property AutoEdit : boolean read FAutoEdit write FAutoEdit default true
        property AutoFillColumns : boolean read FAutoFillColumns write SetAutoFillColumns default false
        property BorderStyle : TBorderStyle read FGridBorderStyle write SetBorderStyle default bsSingle
        property BorderColor : TColor read FBorderColor write SetBorderColor default cl3DDKShadow
        property CellHintPriority : TCellHintPriority read FCellHintPriority write FCellHintPriority default chpAllNoDefault
        property Col : Integer read FCol write SetCol
        property ColCount : Integer read GetColCount write SetColCount default 5
        property ColRow : TPoint read GetQuickColRow write SetQuickColRow
        property ColRowDraggingCursor : TCursor index gcsDragging read GetSpecialCursor write SetSpecialCursor default crMultiDrag
        property ColRowDragIndicatorColor : TColor read FColRowDragIndicatorColor write SetColRowDragIndicatorColor default clRed
        property ColSizingCursor : TCursor index gcsColWidthChanging read GetSpecialCursor write SetSpecialCursor default crHSplit
        property ColumnClickSorts : boolean read FColumnClickSorts write SetColumnClickSorts default false
        property Columns : TGridColumns read GetColumns write SetColumns stored IsColumnsStored
        property ColWidths [ aCol : Integer ] : Integer read GetColWidths write SetColWidths
        property DefaultColWidth : Integer read GetDefColWidth write SetDefColWidth stored DefaultColWidthIsStored
        property DefaultRowHeight : Integer read GetDefRowHeight write SetDefRowHeight stored DefaultRowHeightIsStored
        property DefaultDrawing : Boolean read FDefaultDrawing write SetDefaultDrawing default True
        property DefaultTextStyle : TTextStyle read FDefaultTextStyle write FDefaultTextStyle
        property DisabledFontColor : TColor read FDisabledFontColor write FDisabledFontColor default clGrayText
        property DragDx : Integer read FDragDx write FDragDx
        property Editor : TWinControl read FEditor write SetEditor
        property EditorBorderStyle : TBorderStyle read GetEditorBorderStyle write SetEditorBorderStyle
        property EditorMode : Boolean read FEditorMode write EditorSetMode
        property EditorKey : boolean read FEditorKey write FEditorKey
        property EditorOptions : Integer read FEditorOptions write SetEditorOptions
        property EditorShowing : boolean read FEditorShowing write FEditorShowing
        property ExtendedColSizing : boolean read FExtendedColSizing write FExtendedColSizing
        property ExtendedRowSizing : boolean read FExtendedRowSizing write FExtendedRowSizing
        property ExtendedSelect : boolean read FExtendedSelect write FExtendedSelect default true
        property FastEditing : boolean read FFastEditing write FFastEditing
        property AltColorStartNormal : boolean read FAltColorStartNormal write SetAltColorStartNormal
        property FixedCols : Integer read FFixedCols write SetFixedCols default 1
        property FixedRows : Integer read FFixedRows write SetFixedRows default 1
        property FixedColor : TColor read GetFixedColor write SetFixedcolor default clBtnFace
        property FixedGridLineColor : TColor read FFixedGridLineColor write SetFixedGridLineColor default cl3DDKShadow
        property FixedHotColor : TColor read FFixedHotColor write FFixedHotColor default cl3DLight
        property Flat : Boolean read FFlat write SetFlat default false
        property FocusColor : TColor read FFocusColor write SetFocusColor default clRed
        property FocusRectVisible : Boolean read FFocusRectVisible write SetFocusRectVisible default true
        property GCache : TGridDataCache read FGCAChe
        property GridFlags : TGridFlags read FGridFlags write FGridFlags
        property GridHeight : Integer read FGCache . GridHeight
        property GridLineColor : TColor read FGridLineColor write SetGridLineColor default clSilver
        property GridLineStyle : TPenStyle read FGridLineStyle write SetGridLineStyle default psSolid
        property GridLineWidth : Integer read FGridLineWidth write SetGridLineWidth default 1
        property GridWidth : Integer read FGCache . GridWidth
        property HeaderHotZones : TGridZoneSet read FHeaderHotZones write FHeaderHotZones default [ gzFixedCols ]
        property HeaderPushZones : TGridZoneSet read FHeaderPushZones write FHeaderPushZones default [ gzFixedCols ]
        property ImageIndexSortAsc : TImageIndex read FAscImgInd write FAscImgInd default - 1
        property ImageIndexSortDesc : TImageIndex read FDescImgInd write FDescImgInd default - 1
        property TabAdvance : TAutoAdvance read FTabAdvance write FTabAdvance default aaRightDown
        property TitleImageList : TCustomImageList read FTitleImageList write SetTitleImageList
        property TitleImageListWidth : Integer read FTitleImageListWidth write SetTitleImageListWidth default 0
        property InplaceEditor : TWinControl read FEditor
        property IsCellSelected [ aCol , aRow : Integer ] : boolean read GetIsCellSelected
        property LeftCol : Integer read GetLeftCol write SetLeftCol
        property MouseWheelOption : TMouseWheelOption read FMouseWheelOption write FMouseWheelOption default mwCursor
        property Options : TGridOptions read FOptions write SetOptions default DefaultGridOptions
        property Options2 : TGridOptions2 read FOptions2 write SetOptions2 default DefaultGridOptions2
        property RangeSelectMode : TRangeSelectMode read FRangeSelectMode write SetRangeSelectMode default rsmSingle
        property Row : Integer read FRow write SetRow
        property RowCount : Integer read GetRowCount write SetRowCount default 5
        property RowSizingCursor : TCursor index gcsRowHeightChanging read GetSpecialCursor write SetSpecialCursor default crVSplit
        property RowHeights [ aRow : Integer ] : Integer read GetRowHeights write SetRowHeights
        property SaveOptions : TSaveOptions read FsaveOptions write FSaveOptions
        property SelectActive : Boolean read FSelectActive write SetSelectActive
        property SelectedColor : TColor read GetSelectedColor write SetSelectedColor
        property FadeUnfocusedSelection : boolean read FFadeUnfocusedSelection write SetFadeUnfocusedSelection default false
        property SelectedColumn : TGridColumn read GetSelectedColumn
        property Selection : TGridRect read GetSelection write SetSelection
        property ScrollBars : TScrollStyle read FScrollBars write SetScrollBars default ssAutoBoth
        property StrictSort : boolean read FStrictSort write FStrictSort
        property TitleFont : TFont read FTitleFont write SetTitleFont stored TitleFontIsStored
        property TitleStyle : TTitleStyle read FTitleStyle write SetTitleStyle default tsLazarus
        property TopRow : Integer read GetTopRow write SetTopRow
        property UseXORFeatures : boolean read FUseXORFeatures write SetUseXorFeatures default false
        property ValidateOnSetSelection : boolean read FValidateOnSetSelection write FValidateOnSetSelection
        property VisibleColCount : Integer read GetVisibleColCount stored false
        property VisibleRowCount : Integer read GetVisibleRowCount stored false

        property OnAfterSelection : TOnSelectEvent read FOnAfterSelection write FOnAfterSelection
        property OnBeforeSelection : TOnSelectEvent read FOnBeforeSelection write FOnBeforeSelection
        property OnCheckboxToggled : TToggledCheckboxEvent read FOnCheckboxToggled write FOnCheckboxToggled
        property OnCompareCells : TOnCompareCells read FOnCompareCells write FOnCompareCells
        property OnPrepareCanvas : TOnPrepareCanvasEvent read FOnPrepareCanvas write FOnPrepareCanvas
        property OnDrawCell : TOnDrawCell read FOnDrawCell write FOnDrawCell
        // Deprecated in favor of OnButtonClick.
        property OnEditButtonClick : TNotifyEvent read FOnEditButtonClick write FOnEditButtonClick
        deprecated
        property OnButtonClick : TOnSelectEvent read FOnButtonClick write FOnButtonClick
        property OnPickListSelect : TNotifyEvent read FOnPickListSelect write FOnPickListSelect
        property OnSelection : TOnSelectEvent read fOnSelection write fOnSelection
        property OnSelectEditor : TSelectEditorEvent read FOnSelectEditor write FOnSelectEditor
        property OnTopLeftChanged : TNotifyEvent read FOnTopLeftChanged write FOnTopLeftChanged
        property OnUserCheckboxBitmap : TUserCheckboxBitmapEvent read FOnUserCheckboxBitmap write FOnUserCheckboxBitmap
        property OnUserCheckboxImage : TUserCheckBoxImageEvent read FOnUserCheckboxImage write FOnUserCheckboxImage
        property OnValidateEntry : TValidateEntryEvent read FOnValidateEntry write FOnValidateEntry
        // Bidi functions
        function FlipRect ( ARect : TRect ) : TRect
        function FlipPoint ( P : TPoint ) : TPoint
        function FlipX ( X : Integer ) : Integer
        // Hint-related
        property OnGetCellHint : TGetCellHintEvent read FOnGetCellHint write FOnGetCellHint
        property OnSaveColumn : TSaveColumnEvent read FOnSaveColumn write FOnSaveColumn
        property OnLoadColumn : TSaveColumnEvent read FOnLoadColumn write FOnLoadColumn
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Invalidate; override;
        { Exposed procs }
        procedure EditingDone; override;
        procedure AdjustInnerCellRect ( var ARect : TRect )
        procedure AutoAdjustColumns; virtual;
        procedure BeginUpdate
        function CellRect ( ACol , ARow : Integer ) : TRect
        function CellToGridZone ( aCol , aRow : Integer ) : TGridZone
        procedure CheckPosition
        function ClearCols : Boolean
        function ClearRows : Boolean
        procedure Clear
        procedure ClearSelections

        function EditorByStyle ( Style : TColumnButtonStyle ) : TWinControl; virtual;
        procedure EditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure EditorKeyPress ( Sender : TObject ; var Key : Char )
        procedure EditorUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char )
        procedure EditorKeyUp ( Sender : TObject ; var key : Word ; shift : TShiftState )
        procedure EditorTextChanged ( const aCol , aRow : Integer ; const aText : string ); virtual;
        procedure EndUpdate ( aRefresh : boolean = true )
        procedure EraseBackground ( DC : HDC ); override;
        procedure FixDesignFontsPPI ( const ADesignTimePPI : Integer ); override;
        function Focused : Boolean; override;
        function HasMultiSelection : Boolean
        procedure HideSortArrow
        procedure InvalidateCell ( aCol , aRow : Integer ); overload;
        procedure InvalidateCol ( ACol : Integer )
        procedure InvalidateRange ( const aRange : TRect )
        procedure InvalidateRow ( ARow : Integer )
        function IsCellVisible ( aCol , aRow : Integer ) : Boolean
        function IsFixedCellVisible ( aCol , aRow : Integer ) : boolean
        procedure LoadFromFile ( FileName : string ); virtual;
        procedure LoadFromStream ( AStream : TStream ); virtual;
        function MouseCoord ( X , Y : Integer ) : TGridCoord
        function MouseToCell ( const Mouse : TPoint ) : TPoint; overload;
        procedure MouseToCell ( X , Y : Integer ; out ACol , ARow : Longint ); overload;
        function MouseToLogcell ( Mouse : TPoint ) : TPoint
        function MouseToGridZone ( X , Y : Integer ) : TGridZone
        procedure SaveToFile ( FileName : string ); virtual;
        procedure SaveToStream ( AStream : TStream ); virtual;
        procedure ScaleFontsPPI ( const AToPPI : Integer ; const AProportion : Double ); override;
        procedure SetFocus; override;
        property CursorState : TGridCursorState read FCursorState
        property SelectedRange [ AIndex : Integer ] : TGridRect read GetSelectedRange
        property SelectedRangeCount : Integer read GetSelectedRangeCount
        property SortOrder : TSortOrder read FSortOrder write FSortOrder
        property SortColumn : Integer read FSortColumn
        property TabStop default true
        {$ifdef WINDOWS}
        protected
        procedure IMEStartComposition ( var Msg : TMessage ); message WM_IME_STARTCOMPOSITION;
        procedure IMEComposition ( var Msg : TMessage ); message WM_IME_COMPOSITION;
        procedure IMEEndComposition ( var Msg : TMessage ); message WM_IME_ENDCOMPOSITION; {$endif}

    TGetEditEvent = procedure ( Sender : TObject ; ACol , ARow : Integer ; var Value : string ) of object
    TSetEditEvent = procedure ( Sender : TObject ; ACol , ARow : Integer ; const Value : string ) of object
    TGetCheckboxStateEvent = procedure ( Sender : TObject ; ACol , ARow : Integer ; var Value : TCheckboxState ) of object
    TSetCheckboxStateEvent = procedure ( Sender : TObject ; ACol , ARow : Integer ; const Value : TCheckboxState ) of object

    { TCustomDrawGrid }

    TCustomDrawGrid = class ( TCustomGrid ):
        private
        FEditorRow , FEditorCol : Integer
        FOnColRowDeleted : TgridOperationEvent
        FOnColRowExchanged : TgridOperationEvent
        FOnColRowInserted : TGridOperationEvent
        FOnColRowMoved : TgridOperationEvent
        FOnGetCheckboxState : TGetCheckboxStateEvent
        FOnGetEditMask : TGetEditEvent
        FOnGetEditText : TGetEditEvent
        FOnHeaderClick , FOnHeaderSized : THdrEvent
        FOnHeaderSizing : THeaderSizingEvent
        FOnSelectCell : TOnSelectcellEvent
        FOnSetCheckboxState : TSetCheckboxStateEvent
        FOnSetEditText : TSetEditEvent
        function CellNeedsCheckboxBitmaps ( const aCol , aRow : Integer ) : boolean
        procedure DrawCellCheckboxBitmaps ( const aCol , aRow : Integer ; const aRect : TRect )
        function GetEditorValue ( ACol , ARow : Integer ) : String
        protected
        FGrid : TVirtualGrid
        procedure CellClick ( const aCol , aRow : Integer ; const Button : TMouseButton ); override;
        procedure ColRowDeleted ( IsColumn : Boolean ; index : Integer ); override;
        procedure ColRowExchanged ( IsColumn : Boolean ; index , WithIndex : Integer ); override;
        procedure ColRowInserted ( IsColumn : boolean ; index : integer ); override;
        procedure ColRowMoved ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ); override;
        function CreateVirtualGrid : TVirtualGrid; virtual;
        procedure DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); override;
        procedure DrawCellAutonumbering ( aCol , aRow : Integer ; aRect : TRect ; const aValue : string ); virtual;
        procedure DrawFocusRect ( aCol , aRow : Integer ; ARect : TRect ); override;
        function GetCells ( ACol , ARow : Integer ) : string; override;
        procedure GetCheckBoxState ( const aCol , aRow : Integer ; var aState : TCheckboxState ); virtual;
        function GetEditMask ( aCol , aRow : Longint ) : string; override;
        function GetEditText ( aCol , aRow : Longint ) : string; override;
        procedure GridMouseWheel ( shift : TShiftState ; Delta : Integer ); override;
        procedure HeaderClick ( IsColumn : Boolean ; index : Integer ); override;
        procedure HeaderSized ( IsColumn : Boolean ; index : Integer ); override;
        procedure HeaderSizing ( const IsColumn : boolean ; const AIndex , ASize : Integer ); override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure NotifyColRowChange ( WasInsert , IsColumn : boolean ; FromIndex , ToIndex : Integer )
        function SelectCell ( aCol , aRow : Integer ) : boolean; override;
        procedure SetColor ( Value : TColor ); override;
        procedure SetCheckboxState ( const aCol , aRow : Integer ; const aState : TCheckboxState ); virtual;
        procedure SetEditText ( ACol , ARow : Longint ; const Value : string ); override;
        procedure SizeChanged ( OldColCount , OldRowCount : Integer ); override;
        procedure ToggleCheckbox; virtual;
        property OnGetCheckboxState : TGetCheckboxStateEvent read FOnGetCheckboxState write FOnGetCheckboxState
        property OnSetCheckboxState : TSetCheckboxStateEvent read FOnSetCheckboxState write FOnSetCheckboxState

        public

        // to easy user call
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure DeleteColRow ( IsColumn : Boolean ; index : Integer )
        procedure DeleteCol ( Index : Integer ); virtual;
        procedure DeleteRow ( Index : Integer ); virtual;
        procedure ExchangeColRow ( IsColumn : Boolean ; index , WithIndex : Integer ); virtual;
        procedure InsertColRow ( IsColumn : boolean ; index : integer )
        procedure MoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer )
        procedure SortColRow ( IsColumn : Boolean ; index : Integer ); overload;
        procedure SortColRow ( IsColumn : Boolean ; Index , FromIndex , ToIndex : Integer ); overload;
        // properties
        procedure DefaultDrawCell ( aCol , aRow : Integer ; var aRect : TRect ; aState : TGridDrawState ); virtual;
        property AllowOutboundEvents
        property BorderColor
        property Canvas
        property Col
        property ColWidths
        property ColRow
        property DisabledFontColor
        property Editor
        property EditorBorderStyle
        property EditorMode
        property ExtendedColSizing
        property AltColorStartNormal
        property FastEditing
        property FixedGridLineColor
        property FocusColor
        property FocusRectVisible
        property GridHeight
        property GridWidth
        property IsCellSelected
        property LeftCol
        property Row
        property RowHeights
        property SaveOptions
        property SelectedColor
        property SelectedColumn
        property Selection
        property StrictSort
        //property TabStops;
        property TopRow
        property UseXORFeatures
        public
        property Align
        property Anchors
        property AutoAdvance
        property AutoFillColumns
        //property BiDiMode;
        property BorderSpacing
        property BorderStyle
        property Color default clWindow
        property ColCount
        property Columns
        property Constraints
        property DefaultColWidth
        property DefaultDrawing
        property DefaultRowHeight
        //property DragCursor;
        //property DragKind;
        //property DragMode;
        property Enabled
        property FadeUnfocusedSelection
        property FixedColor
        property FixedCols
        property FixedHotColor
        property FixedRows
        property Flat
        property Font
        property GridLineColor
        property GridLineStyle
        property GridLineWidth
        property Options
        property Options2
        //property ParentBiDiMode;
        //property ParentColor;
        //property ParentFont;
        property ParentShowHint
        property PopupMenu
        property RowCount
        property ScrollBars
        property ShowHint
        property TabAdvance
        property TabOrder
        property TabStop
        property Visible
        property VisibleColCount
        property VisibleRowCount

        property OnAfterSelection
        property OnBeforeSelection
        property OnClick
        property OnColRowDeleted : TgridOperationEvent read FOnColRowDeleted write FOnColRowDeleted
        property OnColRowExchanged : TgridOperationEvent read FOnColRowExchanged write FOnColRowExchanged
        property OnColRowInserted : TGridOperationEvent read FOnColRowInserted write FOnColRowInserted
        property OnColRowMoved : TgridOperationEvent read FOnColRowMoved write FOnColRowMoved
        property OnCompareCells
        property OnContextPopup
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnDrawCell
        property OnEditButtonClick
        deprecated
        property OnButtonClick
        property OnEndDock
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnGetEditMask : TGetEditEvent read FOnGetEditMask write FOnGetEditMask
        property OnGetEditText : TGetEditEvent read FOnGetEditText write FOnGetEditText
        property OnHeaderClick : THdrEvent read FOnHeaderClick write FOnHeaderClick
        property OnHeaderSized : THdrEvent read FOnHeaderSized write FOnHeaderSized
        property OnHeaderSizing : THeaderSizingEvent read FOnHeaderSizing write FOnHeaderSizing
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnPickListSelect
        property OnPrepareCanvas
        property OnSelectEditor
        property OnSelection
        property OnSelectCell : TOnSelectCellEvent read FOnSelectCell write FOnSelectCell
        property OnSetEditText : TSetEditEvent read FOnSetEditText write FOnSetEditText
        property OnStartDock
        property OnStartDrag
        property OnTopleftChanged
        property OnUTF8KeyPress
        property OnValidateEntry

    { TDrawGrid }

    TDrawGrid = class ( TCustomDrawGrid ):
        public
        property InplaceEditor
        published
        property Align
        property AllowOutBoundEvents
        property AlternateColor
        property Anchors
        property AutoAdvance
        property AutoEdit
        property AutoFillColumns
        //property BiDiMode;
        property BorderSpacing
        property BorderStyle
        //    property CellHintPriority;
        property Color
        property ColCount
        property ColRowDraggingCursor
        property ColRowDragIndicatorColor
        property ColSizingCursor
        property ColumnClickSorts
        property Columns
        property Constraints
        property DefaultColWidth
        property DefaultDrawing
        property DefaultRowHeight
        property DoubleBuffered
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property ExtendedSelect
        property FadeUnfocusedSelection
        property FixedColor
        property FixedCols
        property FixedRows
        property Flat
        property FocusColor
        property FocusRectVisible
        property Font
        property GridLineColor
        property GridLineStyle
        property GridLineWidth
        property HeaderHotZones
        property HeaderPushZones
        property ImageIndexSortAsc
        property ImageIndexSortDesc
        property MouseWheelOption
        property Options
        property Options2
        //property ParentBiDiMode;
        property ParentColor default false
        property ParentDoubleBuffered
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property RangeSelectMode
        property RowCount
        property RowSizingCursor
        property ScrollBars
        property ShowHint
        property TabAdvance
        property TabOrder
        property TabStop
        property TitleFont
        property TitleImageList
        property TitleImageListWidth
        property TitleStyle
        property UseXORFeatures
        property Visible

        property OnAfterSelection
        property OnBeforeSelection
        property OnCheckboxToggled
        property OnClick
        property OnColRowDeleted
        property OnColRowExchanged
        property OnColRowInserted
        property OnColRowMoved
        property OnCompareCells
        property OnContextPopup
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnDrawCell
        property OnEditButtonClick
        deprecated
        property OnButtonClick
        property OnEditingDone
        property OnEndDock
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnGetCellHint
        property OnGetCheckboxState
        property OnGetEditMask
        property OnGetEditText
        property OnHeaderClick
        property OnHeaderSized
        property OnHeaderSizing
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnMouseWheelHorz
        property OnMouseWheelLeft
        property OnMouseWheelRight
        property OnPickListSelect
        property OnPrepareCanvas
        property OnSelectEditor
        property OnSelection
        property OnSelectCell
        property OnSetCheckboxState
        property OnSetEditText
        property OnStartDock
        property OnStartDrag
        property OnTopleftChanged
        property OnUserCheckboxBitmap
        property OnUserCheckboxImage
        property OnUTF8KeyPress
        property OnValidateEntry

    TCustomStringGrid = class

    { TStringGridStrings }

    TStringGridStrings = class ( TStrings ):
        private
        FAddedCount : Integer
        FGrid : TCustomStringGrid
        FIsCol : Boolean
        FIndex : Integer
        FOwner : TMap
        function ConvertIndexLineCol ( Index : Integer ; var Line , Col : Integer ) : boolean
        protected
        function Get ( Index : Integer ) : string; override;
        function GetCount : Integer; override;
        function GetObject ( Index : Integer ) : TObject; override;
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure PutObject ( Index : Integer ; aObject : TObject ); override;
        public
        constructor Create ( aGrid : TCustomStringGrid ; OwnerMap : TMap ; aIsCol : Boolean ; aIndex : Longint )
        destructor Destroy; override;
        function Add ( const S : string ) : Integer; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Insert ( Index : Integer ; const S : string ); override;

    { TCustomStringGrid }

    TCustomStringGrid = class ( TCustomDrawGrid ):
        private
        FModified : boolean
        FColsMap , FRowsMap : TMap
        fOnCellProcess : TCellProcessEvent
        function GetCols ( index : Integer ) : TStrings
        function GetObjects ( ACol , ARow : Integer ) : TObject
        function GetRows ( index : Integer ) : TStrings
        procedure MapFree ( var aMap : TMap )
        function MapGetColsRows ( IsCols : boolean ; Index : Integer ; var AMap : TMap ) : TStrings
        procedure ReadCells ( Reader : TReader )
        procedure SetCols ( index : Integer ; const AValue : TStrings )
        procedure SetObjects ( ACol , ARow : Integer ; AValue : TObject )
        procedure SetRows ( index : Integer ; const AValue : TStrings )
        procedure WriteCells ( Writer : TWriter )
        procedure CopyCellRectToClipboard ( const R : TRect )
        protected
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure AutoAdjustColumn ( aCol : Integer ); override;
        procedure CalcCellExtent ( acol , aRow : Integer ; var aRect : TRect ); override;
        procedure DefineProperties ( Filer : TFiler ); override;
        procedure DefineCellsProperty ( Filer : TFiler ); virtual;
        function DoCompareCells ( Acol , ARow , Bcol , BRow : Integer ) : Integer; override;
        procedure DoCopyToClipboard; override;
        procedure DoCutToClipboard; override;
        procedure DoPasteFromClipboard; override;
        procedure DoCellProcess ( aCol , aRow : Integer ; processType : TCellProcessType ; var aValue : string ); virtual;
        procedure DrawColumnText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); override;
        procedure DrawTextInCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); override;
        //procedure EditordoGetValue; override;
        //procedure EditordoSetValue; override;
        procedure DrawCellAutonumbering ( aCol , aRow : Integer ; aRect : TRect ; const aValue : string ); override;
        function GetCells ( ACol , ARow : Integer ) : string; override;
        procedure GetCheckBoxState ( const aCol , aRow : Integer ; var aState : TCheckboxState ); override;
        function GetEditText ( aCol , aRow : Integer ) : string; override;
        procedure LoadContent ( cfg : TXMLConfig ; Version : Integer ); override;
        procedure Loaded; override;
        //procedure DrawInteriorCells; override;
        //procedure SelectEditor; override;
        procedure SaveContent ( cfg : TXMLConfig ); override;
        procedure SelectionSetText ( TheText : String )
        procedure SelectionSetHTML ( TheHTML , TheText : String )
        procedure SetCells ( ACol , ARow : Integer ; const AValue : string ); virtual;
        procedure SetCheckboxState ( const aCol , aRow : Integer ; const aState : TCheckboxState ); override;
        procedure SetEditText ( aCol , aRow : Longint ; const aValue : string ); override;
        property Modified : boolean read FModified write FModified
        property OnCellProcess : TCellProcessEvent read fOnCellProcess write fOnCellProcess

        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure AutoSizeColumn ( aCol : Integer )
        procedure AutoSizeColumns
        procedure Clean; overload;
        procedure Clean ( CleanOptions : TGridZoneSet ); overload;
        procedure Clean ( aRect : TRect ; CleanOptions : TGridZoneSet ); overload;
        procedure Clean ( StartCol , StartRow , EndCol , EndRow : integer ; CleanOptions : TGridZoneSet ); overload;
        procedure CopyToClipboard ( AUseSelection : boolean = false )
        procedure InsertRowWithValues ( Index : Integer ; Values : array of String )
        procedure LoadFromCSVStream ( AStream : TStream ; ADelimiter : Char = ',' ; UseTitles : boolean = true ; FromLine : Integer = 0 ; SkipEmptyLines : Boolean = true ); virtual;
        procedure LoadFromCSVFile ( AFilename : string ; ADelimiter : Char = ',' ; UseTitles : boolean = true ; FromLine : Integer = 0 ; SkipEmptyLines : Boolean = true )
        procedure SaveToCSVStream ( AStream : TStream ; ADelimiter : Char = ',' ; WriteTitles : boolean = true ; VisibleColumnsOnly : boolean = false )
        procedure SaveToCSVFile ( AFileName : string ; ADelimiter : Char = ',' ; WriteTitles : boolean = true ; VisibleColumnsOnly : boolean = false )

        property Cells [ ACol , ARow : Integer ] : string read GetCells write SetCells
        property Cols [ index : Integer ] : TStrings read GetCols write SetCols
        property DefaultTextStyle
        property EditorMode
        property ExtendedSelect
        property Objects [ ACol , ARow : Integer ] : TObject read GetObjects write SetObjects
        property Rows [ index : Integer ] : TStrings read GetRows write SetRows
        property UseXORFeatures
        property ValidateOnSetSelection

    { TStringGrid }

    TStringGrid = class ( TCustomStringGrid ):
        protected
        class procedure WSRegisterClass; override;
        public
        property Modified
        property InplaceEditor
        published
        property Align
        property AllowOutBoundEvents
        property AlternateColor
        property Anchors
        property AutoAdvance
        property AutoEdit
        property AutoFillColumns
        property BiDiMode
        property BorderSpacing
        property BorderStyle
        property CellHintPriority
        property Color
        property ColCount
        property ColRowDraggingCursor
        property ColRowDragIndicatorColor
        property ColSizingCursor
        property ColumnClickSorts
        property Columns
        property Constraints
        property DefaultColWidth
        property DefaultDrawing
        property DefaultRowHeight
        property DoubleBuffered
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property ExtendedSelect
        property FadeUnfocusedSelection
        property FixedColor
        property FixedCols
        property FixedRows
        property Flat
        property FocusColor
        property FocusRectVisible
        property Font
        property GridLineColor
        property GridLineStyle
        property GridLineWidth
        property HeaderHotZones
        property HeaderPushZones
        property ImageIndexSortAsc
        property ImageIndexSortDesc
        property MouseWheelOption
        property Options
        property Options2
        property ParentBiDiMode
        property ParentColor default false
        property ParentDoubleBuffered
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property RangeSelectMode
        property RowCount
        property RowSizingCursor
        property ScrollBars
        property ShowHint
        property TabAdvance
        property TabOrder
        property TabStop
        property TitleFont
        property TitleImageList
        property TitleStyle
        property UseXORFeatures
        property Visible

        property OnAfterSelection
        property OnBeforeSelection
        property OnCellProcess
        property OnChangeBounds
        property OnCheckboxToggled
        property OnClick
        property OnColRowDeleted
        property OnColRowExchanged
        property OnColRowInserted
        property OnColRowMoved
        property OnCompareCells
        property OnContextPopup
        property OnDragDrop
        property OnDragOver
        property OnDblClick
        property OnDrawCell
        property OnEditButtonClick
        deprecated
        property OnButtonClick
        property OnEditingDone
        property OnEndDock
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnGetCellHint
        property OnGetCheckboxState
        property OnGetEditMask
        property OnGetEditText
        property OnHeaderClick
        property OnHeaderSized
        property OnHeaderSizing
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnMouseWheelHorz
        property OnMouseWheelLeft
        property OnMouseWheelRight
        property OnPickListSelect
        property OnPrepareCanvas
        property OnResize
        property OnSelectEditor
        property OnSelection
        property OnSelectCell
        property OnSetCheckboxState
        property OnSetEditText
        property OnShowHint
        property OnStartDock
        property OnStartDrag
        property OnTopLeftChanged
        property OnUserCheckboxBitmap
        property OnUserCheckboxImage
        property OnUTF8KeyPress
        property OnValidateEntry

procedure DrawRubberRect ( Canvas : TCanvas ; aRect : TRect ; Color : TColor ; DrawBits : Byte = BF_RECT )
function GetWorkingCanvas ( const Canvas : TCanvas ) : TCanvas
procedure FreeWorkingCanvas ( canvas : TCanvas )

procedure Register

implementation

{$R lcl_grid_images.res}

uses WSGrids , GraphMath

{$WARN SYMBOL_DEPRECATED OFF}
{$IFDEF FPC_HAS_CPSTRING}
{$WARN IMPLICIT_STRING_CAST OFF}
{$WARN IMPLICIT_STRING_CAST_LOSS OFF}
{$ENDIF}

type
    TWinControlAccess = Class ( TWinControl )
    //used in TCustomGrid.DoEditorShow

const
    MULTISEL_MODIFIER = {$IFDEF Darwin} ssMeta {$ELSE} ssCtrl {$ENDIF}

function BidiFlipX ( X : Integer ; const Width : Integer ; const Flip : Boolean ) : Integer:
    if Flip then:
        //-1 because it zero based
        Result := Width - X - 1
    else:
        Result := X

function BidiFlipX ( X : Integer ; const ParentRect : TRect ; const Flip : Boolean ) : Integer:
    Result := BidiFlipX ( X , ParentRect . Right , Flip )

function BidiFlipPoint ( P : TPoint ; const ParentRect : TRect ; const Flip : Boolean ) : TPoint:
    Result := P
    Result . Y := BidiFlipX ( Result . Y , ParentRect , Flip )

function NormalizarRect ( const R : TRect ) : TRect:
    Result . Left := Min ( R . Left , R . Right )
    Result . Top := Min ( R . Top , R . Bottom )
    Result . Right := Max ( R . Left , R . Right )
    Result . Bottom := Max ( R . Top , R . Bottom )

procedure SwapInt ( var I1 , I2 : Integer ):
    var
        Tmp : Integer
    Tmp := I1
    I1 := I2
    I2 := Tmp

{$ifdef GridTraceMsg}
function TransMsg ( const S : String ; const TheMsg : TLMessage ) : String:
    case TheMsg . Msg of:
        CM_BASE .. CM_MOUSEWHEEL:
            case TheMsg . Msg of:
                CM_MOUSEENTER:
                    exit
                //Result := 'CM_MOUSEENTER';
                CM_MOUSELEAVE:
                    exit
                //Result := 'CM_MOUSELEAVE';
                CM_TEXTCHANGED:
                    Result := 'CM_TEXTCHANGED'
                CM_UIACTIVATE:
                    Result := 'CM_UIACTIVATE'
                CM_CONTROLLISTCHANGE:
                    Result := 'CM_CONTROLLISTCHANGE'

                CM_PARENTCOLORCHANGED:
                    Result := 'CM_PARENTCOLORCHANGED'
                CM_PARENTSHOWHINTCHANGED:
                    Result := 'CM_PARENTSHOWHINTCHANGED'
                CM_PARENTBIDIMODECHANGED:
                    Result := 'CM_PARENTBIDIMODECHANGED'
                CM_CONTROLCHANGE:
                    Result := 'CM_CONTROLCHANGE'
                CM_SHOWINGCHANGED:
                    Result := 'CM_SHOWINGCHANGED'
                CM_VISIBLECHANGED:
                    Result := 'CM_VISIBLECHANGED'
                CM_HITTEST:
                    exit
                //Result := 'CM_HITTEST';
                else:
                    Result := 'CM_BASE + ' + IntToStr ( TheMsg . Msg - CM_BASE )
        else:
            case TheMsg . Msg of:
                //CN_BASE MESSAGES
                CN_COMMAND:
                    Result := 'CN_COMMAND'
                CN_KEYDOWN:
                    Result := 'CN_KEYDOWN'
                CN_KEYUP:
                    Result := 'CN_KEYUP'
                CN_CHAR:
                    Result := 'CN_CHAR'

                // NORMAL MESSAGES
                LM_SETFOCUS:
                    Result := 'LM_SetFocus'
                LM_LBUTTONDOWN:
                    Result := 'LM_MOUSEDOWN'
                LM_LBUTTONUP:
                    Result := 'LM_LBUTTONUP'
                LM_LBUTTONDBLCLK:
                    Result := 'LM_LBUTTONDBLCLK'
                LM_RBUTTONDOWN:
                    Result := 'LM_RBUTTONDOWN'
                LM_RBUTTONUP:
                    Result := 'LM_RBUTTONUP'
                LM_RBUTTONDBLCLK:
                    Result := 'LM_RBUTTONDBLCLK'
                LM_GETDLGCODE:
                    Result := 'LM_GETDLGCODE'
                LM_KEYDOWN:
                    Result := 'LM_KEYDOWN'
                LM_KEYUP:
                    Result := 'LM_KEYUP'
                LM_CAPTURECHANGED:
                    Result := 'LM_CAPTURECHANGED'
                LM_ERASEBKGND:
                    Result := 'LM_ERASEBKGND'
                LM_KILLFOCUS:
                    Result := 'LM_KILLFOCUS'
                LM_CHAR:
                    Result := 'LM_CHAR'
                LM_SHOWWINDOW:
                    Result := 'LM_SHOWWINDOW'
                LM_SIZE:
                    Result := 'LM_SIZE'
                LM_WINDOWPOSCHANGED:
                    Result := 'LM_WINDOWPOSCHANGED'
                LM_HSCROLL:
                    Result := 'LM_HSCROLL'
                LM_VSCROLL:
                    Result := 'LM_VSCROLL'
                LM_MOUSEMOVE:
                    exit
                //Result := 'LM_MOUSEMOVE';
                LM_MOUSEWHEEL:
                    Result := 'LM_MOUSEWHEEL'
                1105:
                    exit
                //Result := '?EM_SETWORDBREAKPROCEX?';
                else:
                    Result := GetMessageName ( TheMsg . Msg )
    Result := S + '[' + IntToHex ( TheMsg . msg , 8 ) + '] W=' + IntToHex ( TheMsg . WParam , 8 ) + ' L=' + IntToHex ( TheMsg . LParam , 8 ) + ' ' + Result
    DebugLn ( Result )
{$Endif GridTraceMsg}

function dbgs ( zone : TGridZone ) : string; overload:
    case Zone of:
        gzFixedCells:
            Result := 'gzFixedCells'
        gzFixedCols:
            Result := 'gzFixedCols'
        gzFixedRows:
            Result := 'gzFixedRows'
        gzNormal:
            Result := 'gzNormal'
        gzInvalid:
            Result := 'gzInvalid'
        else:
            result := 'gz-error'

function dbgs ( zones : TGridZoneSet ) : string; overload:
    procedure add ( const s : string ):
        if result <> '' then:
            result := result + ',' + s
        else:
            result := s
    result := ''
    if gzFixedCells in zones then:
        add ( 'gzFixedCells' )
    if gzFixedCols in zones then:
        add ( 'gzFixedCols' )
    if gzFixedRows in zones then:
        add ( 'gzFixedRows' )
    if gzNormal in zones then:
        add ( 'gzNormal' )
    if gzInvalid in zones then:
        add ( 'gzInvalid' )
    result := '[' + result + ']'

{$ifdef DbgScroll}
function SbToStr ( Which : Integer ) : string:
    case Which of:
        SB_VERT:
            result := 'vert'
        SB_HORZ:
            result := 'horz'
        SB_BOTH:
            result := 'both'
        else:
            result := '????'
{$endif}

procedure CfgSetFontValue ( cfg : TXMLConfig ; AKey : WideString ; AFont : TFont ):
    cfg . SetValue ( AKey + '/name/value' , AFont . Name )
    cfg . SetValue ( AKey + '/size/value' , AFont . Size )
    cfg . SetValue ( AKey + '/color/value' , ColorToString ( AFont . Color ) )
    cfg . SetValue ( AKey + '/style/value' , Integer ( AFont . Style ) )

procedure CfgGetFontValue ( cfg : TXMLConfig ; AKey : WideString ; AFont : TFont ):
    AFont . Name := cfg . GetValue ( AKey + '/name/value' , 'default' )
    AFont . Size := cfg . GetValue ( AKey + '/size/value' , 0 )
    AFont . Color := StringToColor ( cfg . GetValue ( AKey + '/color/value' , 'clWindowText' ) )
    AFont . Style := TFontStyles ( cfg . GetValue ( AKey + '/style/value' , 0 ) )

// Draws a dotted rectangle by drawing each enabled side. By default all sides are
// enabled. The DrawBits parameter set sides to drawn, it has this layout: xxxxBRTL
procedure DrawRubberRect ( Canvas : TCanvas ; aRect : TRect ; Color : TColor ; DrawBits : Byte ):
    procedure DrawVertLine ( X1 , Y1 , Y2 : integer ):
        if Y2 < Y1 then:
            while Y2 < Y1 do:
                Canvas . Pixels [ X1 , Y1 ] := Color
                dec ( Y1 , varRubberSpace )
        else:
            while Y1 < Y2 do:
                Canvas . Pixels [ X1 , Y1 ] := Color
                inc ( Y1 , varRubberSpace )
    procedure DrawHorzLine ( X1 , Y1 , X2 : integer ):
        if X2 < X1 then:
            while X2 < X1 do:
                Canvas . Pixels [ X1 , Y1 ] := Color
                dec ( X1 , varRubberSpace )
        else:
            while X1 < X2 do:
                Canvas . Pixels [ X1 , Y1 ] := Color
                inc ( X1 , varRubberSpace )
    with aRect do:
        if ( DrawBits and BF_TOP = BF_TOP ) then:
            DrawHorzLine ( Left , Top , Right - 1 )
        if ( DrawBits and BF_RIGHT = BF_RIGHT ) then:
            DrawVertLine ( Right - 1 , Top , Bottom - 1 )
        if ( DrawBits and BF_BOTTOM = BF_BOTTOM ) then:
            DrawHorzLine ( Right - 1 , Bottom - 1 , Left )
        if ( DrawBits and BF_LEFT = BF_LEFT ) then:
            DrawVertLine ( Left , Bottom - 1 , Top )

function GetWorkingCanvas ( const Canvas : TCanvas ) : TCanvas:
    var
        DC : HDC

    if ( Canvas = nil ) or ( not Canvas . HandleAllocated ) then:
        DC := GetDC ( 0 )
        Result := TCanvas . Create
        Result . Handle := DC
    else:
        Result := Canvas

procedure FreeWorkingCanvas ( canvas : TCanvas ):

    ReleaseDC ( 0 , Canvas . Handle )
    Canvas . Free

function Between ( const AValue , AMin , AMax : Integer ) : boolean:
    if AMin < AMax then:
        result := InRange ( AValue , AMin , AMax )
    else:
        result := InRange ( AValue , AMax , AMin )

{ TGridScroller }

constructor TGridScroller . Create ( DoScroll : TGridScrollerDoScroll ):
    Callback := DoScroll
    Timer := TTimer . Create ( nil )
    Timer . OnTimer := @ TimerTick
    Timer . Interval := 200

destructor TGridScroller . Destroy:
    FreeAndNil ( Timer )
    inherited Destroy

procedure TGridScroller . TimerTick ( Sender : TObject ):
    if Assigned ( Callback ) then:
        Callback ( Dir )

procedure TGridScroller . Start ( ADir : TPoint ):
    Dir := ADir
    Timer . Enabled := True

{ TCustomGrid }

function TCustomGrid . GetRowHeights ( Arow : Integer ) : Integer:
    if IsRowIndexValid ( aRow ) then:
        Result := FRows [ aRow ]
    else:
        Result := - 1
    if Result < 0 then:
        Result := DefaultRowHeight

function TCustomGrid . GetTopRow : Longint:
    Result := fTopLeft . y

function TCustomGrid . GetVisibleColCount : Integer:
    with FGCache do:
        Result := VisibleGrid . Right - VisibleGrid . Left
        if GridWidth <= ClientWidth then:
            inc ( Result )

function TCustomGrid . GetVisibleRowCount : Integer:
    with FGCache do:
        Result := VisibleGrid . bottom - VisibleGrid . top
        if GridHeight <= ClientHeight then:
            inc ( Result )

procedure TCustomGrid . HeadersMouseMove ( const X , Y : Integer ):
    var
        P : TPoint
        Gz : TGridZone
        ButtonColumn : boolean
    with FGCache do:

        Gz := MouseToGridZone ( X , Y )
        ButtonColumn := IsMouseOverCellButton ( X , Y )
        P := MouseToCell ( Point ( X , Y ) )

        if ( gz <> HotGridZone ) or ( P . x <> HotCell . x ) or ( P . y <> HotCell . y ) then:
            ResetHotCell
            if ( P . x >= 0 ) and ( P . y >= 0 ) then:
                if ButtonColumn or ( goHeaderHotTracking in Options ) then:
                    InvalidateCell ( P . X , P . Y )
                    HotCell := P

        if ButtonColumn or ( goHeaderPushedLook in Options ) then:
            if ClickCellPushed then:
                if ( P . X <> PushedCell . x ) or ( P . Y <> PushedCell . Y ) then:
                    ResetPushedCell ( False )
            else if IsPushCellActive ( ) then:
                if ( P . X = PushedCell . X ) and ( P . Y = PushedCell . Y ) then:
                    ClickCellPushed := True
                    InvalidateCell ( P . X , P . Y )

        HotGridZone := Gz

procedure TCustomGrid . InternalAutoFillColumns:
    var
        i , availableSize , avgSize , rest : Integer
        widths : array of record aIndex , aMin , aMax , aPriority , aWidth : Integer ; end
        done , isMax , isMin : boolean

    procedure SetColumnWidth ( aCol , aWidth : Integer ):
        if csLoading in ComponentState then:
            SetRawColWidths ( aCol , aWidth )
        else:
            SetColWidths ( aCol , aWidth )

    procedure DeleteWidth ( aIndex : Integer ):
        if aIndex < Length ( widths ) - 1 then:
            move ( widths [ aIndex + 1 ] , widths [ aIndex ] , ( Length ( widths ) - aIndex - 1 ) * SizeOf ( widths [ 0 ] ) )
        SetLength ( widths , Length ( widths ) - 1 )

    if not AutoFillColumns then:
        exit

    if FUpdatingAutoFillCols then:
        exit

    FUpdatingAutoFillCols := True
    try:
        // if needed, last size can be obtained from FLastWidth
        // when InternalAutoFillColumns is called from DoChangeBounds
        // for example.

        // A simple algorithm is implemented:
        // if SizePriority=0, column size should be unmodified
        // if SizePriority<>0 means variable size column whose width
        // is the average available size respecting each column
        // MinSize and MaxSize constraints, such constraints
        // are valid only if they are bigger than 0.

        widths := nil
        SetLength ( widths , ColCount )

        availableSize := ClientWidth - GetBorderWidth
        for i := ColCount - 1 downto 0 do:
            with widths [ i ] do:
                aIndex := i
                GetAutoFillColumnInfo ( i , aMin , aMax , aPriority )
                aWidth := GetColWidths ( i )
                if aPriority = 0 then:
                    Dec ( availableSize , aWidth )
                    DeleteWidth ( i )

        if Length ( widths ) = 0 then:
            // it's an autofillcolumns grid either WITHOUT custom colums and
            // fixedCols=ColCount or WITH custom columns where all columns
            // have PrioritySize=0, resize the last column (inherited behavior)
            i := ColCount - 1
            if ( i >= FixedCols ) then:
                // aMax of last column ...
                SetColumnWidth ( i , AvailableSize + GetColWidths ( i ) )
            exit

        avgSize := availableSize div Length ( widths )

        repeat:
            done := true
            for i := Length ( widths ) - 1 downto 0 do:
                with widths [ i ] do:
                    isMax := ( ( aMax > 0 ) and ( avgSize > aMax ) )
                    isMin := ( ( aMin > 0 ) and ( avgSize < aMin ) )
                    if isMax or isMin then:
                        if isMax then:
                            aWidth := aMax
                        if isMin then:
                            aWidth := aMin
                        SetColumnWidth ( aIndex , aWidth )
                        availableSize := Max ( availableSize - aWidth , 0 )
                        DeleteWidth ( i )
                        if length ( widths ) > 0 then:
                            avgSize := availableSize div length ( widths )
                        done := false
                        break
        until done

        if length ( widths ) > 0 then:
            rest := availableSize mod length ( widths )
            for i := 0 to length ( widths ) - 1 do:
                with widths [ i ] do:
                    aWidth := Max ( avgSize , 0 )
                    if rest > 0 then:
                        inc ( aWidth )
                        dec ( rest )
                    SetColumnWidth ( aIndex , aWidth )

    finally:
        FUpdatingAutoFillCols := False

function TCustomGrid . InternalNeedBorder : boolean:
    result := FFlat and ( FGridBorderStyle = bsSingle )

procedure TCustomGrid . InternalSetColCount ( ACount : Integer ):
    var
        OldC : Integer
        NewRowCount : Integer
    OldC := FCols . Count
    if ACount = OldC then:
        Exit
    if ACount < 1 then:
        Clear
    else:
        if EditorMode and ( ACount <= Col ) then:
            EditorMode := False
        NewRowCount := RowCount
        if ( OldC = 0 ) and FGridPropBackup . ValidData then:
            NewRowCount := FGridPropBackup . RowCount
            FFixedRows := Min ( FGridPropBackup . FixedRowCount , NewRowCount )
            InvalidateRowSizes
            FFixedCols := Min ( FGridPropBackup . FixedColCount , ACount )
        CheckFixedCount ( ACount , NewRowCount , FFixedCols , FFixedRows )
        CheckCount ( ACount , NewRowCount )
        AdjustCount ( True , OldC , ACount )
        FGridPropBackup . ValidData := false

procedure TCustomGrid . InternalSetColWidths ( aCol , aValue : Integer ):
    var
        OldSize , NewSize : Integer
        R : TRect
        Bigger : boolean
    NewSize := AValue
    if NewSize < 0 then:
        AValue := - 1
        NewSize := DefaultColWidth

    OldSize := FCols [ ACol ]
    if NewSize <> OldSize then:

        if OldSize < 0 then:
            OldSize := DefaultColWidth

        Bigger := NewSize > OldSize
        SetRawColWidths ( ACol , AValue )

        if not ( csLoading in ComponentState ) and HandleAllocated then:

            if FUpdateCount = 0 then:
                UpdateSizes
                R := CellRect ( aCol , 0 )
                R . Bottom := FGCache . MaxClientXY . Y + GetBorderWidth + 1
                if UseRightToLeftAlignment then:
                    //Bigger or not bigger i will refresh
                    R . Left := FGCache . ClientRect . Left
                    if aCol = FTopLeft . x then:
                        R . Right := FGCache . ClientRect . Right - FGCache . FixedWidth
                else:
                    if Bigger then:
                        R . Right := FGCache . MaxClientXY . X + GetBorderWidth + 1
                    else:
                        R . Right := FGCache . ClientWidth
                    if aCol = FTopLeft . x then:
                        R . Left := FGCache . FixedWidth
                InvalidateRect ( handle , @ R , False )

            if ( FEditor <> nil ) and ( Feditor . Visible ) and ( ACol <= FCol ) then:
                EditorWidthChanged ( aCol , aValue )
            ColWidthsChanged

procedure TCustomGrid . InternalUpdateColumnWidths:
    var
        i : Integer
        C : TGridColumn
    for i := FixedCols to ColCount - 1 do:
        C := ColumnFromGridColumn ( i )
        if C <> nil then:
            SetRawColWidths ( i , C . Width )

procedure TCustomGrid . InvalidateMovement ( DCol , DRow : Integer ; OldRange : TRect ):

    procedure doInvalidateRange ( Col1 , Row1 , Col2 , Row2 : Integer ):
        InvalidateRange ( Rect ( Col1 , Row1 , Col2 , Row2 ) )

    if ( goRowHighlight in Options ) then:
        OldRange := Rect ( FFixedCols , OldRange . Top , Colcount - 1 , OldRange . Bottom )
    if SelectActive then:

        if DCol > FCol then:
            // expanded cols
            if not ( goRowSelect in Options ) then:
                doInvalidateRange ( FCol , OldRange . Top , DCol , Oldrange . Bottom )
            else if ( goRelaxedRowSelect in Options ) and ( DRow = FRow ) then:
                InvalidateRow ( DRow )
        else if DCol < FCol then:
            // shrunk cols
            if not ( goRowSelect in Options ) then:
                doInvalidateRange ( DCol , OldRange . Top , FCol , OldRange . Bottom )
            else if ( goRelaxedRowSelect in Options ) and ( DRow = FRow ) then:
                InvalidateRow ( DRow )

        if DRow > FRow then:
            // expanded rows
            doInvalidateRange ( OldRange . Left , FRow , OldRange . Right , DRow )
        else if DRow < FRow then:
            // shrunk rows
            doInvalidateRange ( OldRange . Left , DRow , OldRange . Right , FRow )

        if not ( ( goRowSelect in Options ) or ( goRowHighlight in Options ) ) then:

            // Above rules do work only if either rows or cols remain
            // constant, if both rows and cols change there may be gaps
            //
            // four cases are left.
            //

            if ( DCol > FCol ) and ( DRow < FRow ) then:
                // (1: I   Cuadrant)
                // Rect(FCol+1,FRow-1,DCol,DRow) normalized -v
                doInvalidateRange ( FCol + 1 , DRow , DCol , FRow - 1 )
            else if ( DCol < FCol ) and ( DRow < FRow ) then:
                // (2: II  Cuadrant)
                // Rect(FCol-1,FRow-1,DCol,DRow) normalized -v
                doInvalidateRange ( DCol , DRow , FCol - 1 , FRow - 1 )
            else if ( DCol < FCol ) and ( DRow > FRow ) then:
                // (3: III Cuadrant)
                // Rect(FCol-1,FRow+1,DCol,DRow) normalized -v
                doInvalidateRange ( DCol , FRow + 1 , FCol - 1 , DRow )
            else if ( DCol > FCol ) and ( DRow > FRow ) then:
                // (4: IV  Cuadrant)
                // normalization not needed
                doInvalidateRange ( FCol + 1 , FRow + 1 , DCol , DRow )

    else:

        if ( OldRange . Right - OldRange . Left > 0 ) or ( OldRange . Bottom - OldRange . Top > 0 ) then:
            // old selected range gone, invalidate old area
            InvalidateRange ( OldRange )
        else:
            // Single cell
            InvalidateCell ( FCol , FRow )

        // and invalidate current selecion, cell or full row
        if ( ( goRowSelect in Options ) or ( goRowHighlight in Options ) ) then:
            InvalidateRow ( Drow )
        else:
            InvalidateCell ( DCol , DRow )

function TCustomGrid . IsColumnsStored : boolean:
    result := Columns . Enabled

function TCustomGrid . IsPushCellActive : boolean:
    with FGCache do:
        result := ( PushedCell . X <> - 1 ) and ( PushedCell . Y <> - 1 )

function TCustomGrid . LoadResBitmapImage ( const ResName : string ) : TBitmap:
    var
        C : TPortableNetworkGraphic
    C := TPortableNetworkGraphic . Create
    try:
        C . LoadFromResourceName ( hInstance , ResName )
        Result := TBitmap . Create
        Result . Assign ( C )
    finally:
        C . Free

function TCustomGrid . MouseButtonAllowed ( Button : TMouseButton ) : boolean:
    result := ( Button = mbLeft )

function TCustomGrid . GetLeftCol : Integer:
    result := fTopLeft . x

function TCustomGrid . GetPxTopLeft : TPoint:
    if ( FTopLeft . x >= 0 ) and ( FTopLeft . x < FGCache . AccumWidth . Count ) then:
        Result . x := FGCache . AccumWidth [ FTopLeft . x ] + FGCache . TLColOff - FGCache . FixedWidth
    else if FTopLeft . x > 0 then:
        Result . x := FGCache . GridWidth + FGCache . TLColOff - FGCache . FixedWidth
    else:
        Result . x := 0

    if ( FTopLeft . y >= 0 ) and ( FTopLeft . y < FGCache . AccumHeight . Count ) then:
        Result . y := FGCache . AccumHeight [ FTopLeft . y ] + FGCache . TLRowOff - FGCache . FixedHeight
    else if FTopLeft . y > 0 then:
        Result . y := FGCache . GridHeight + FGCache . TLRowOff - FGCache . FixedHeight
    else:
        Result . y := 0

function TCustomGrid . GetColCount : Integer:
    Result := FCols . Count

function TCustomGrid . GetRowCount : Integer:
    Result := FRows . Count

function TCustomGrid . IsColumnIndexValid ( AIndex : Integer ) : boolean:
    Result := ( AIndex >= 0 ) and ( AIndex < ColCount )

function TCustomGrid . IsRowIndexValid ( AIndex : Integer ) : boolean:
    Result := ( AIndex >= 0 ) and ( AIndex < RowCount )

function TCustomGrid . IsColumnIndexVariable ( AIndex : Integer ) : boolean:
    Result := ( AIndex >= FFixedCols ) and ( AIndex < ColCount )

function TCustomGrid . IsRowIndexVariable ( AIndex : Integer ) : boolean:
    Result := ( AIndex >= FFixedRows ) and ( AIndex < RowCount )

function TCustomGrid . GetColWidths ( Acol : Integer ) : Integer:
    var
        C : TGridColumn
    if not Columns . Enabled or ( aCol < FirstGridColumn ) then:
        if IsColumnIndexValid ( aCol ) then:
            Result := FCols [ aCol ]
        else:
            Result := - 1
    else:
        C := ColumnFromGridColumn ( Acol )
        if C <> nil then:
            Result := C . Width
        else:
            Result := - 1
    if Result < 0 then:
        Result := DefaultColWidth

procedure TCustomGrid . SetEditor ( AValue : TWinControl ):
    var
        Msg : TGridMessage
    if FEditor = AValue then:
        exit

    {$ifdef DbgGrid}
    DebugLnEnter ( 'TCustomGrid.SetEditor %s oldEd=%s newEd=%s INIT' , [ dbgsName ( self ) , dbgsName ( FEditor ) , dbgsName ( Avalue ) ] )
    {$endif}
    if ( FEditor <> nil ) and FEditor . Visible then:
        EditorHide

    FEditor := AValue
    if FEditor <> nil then:

        if FEditor . Parent = nil then:
            FEditor . Visible := False

        if FEditor . Parent <> Self then:
            FEditor . Parent := Self

        Msg . LclMsg . msg := GM_SETGRID
        Msg . Grid := Self
        Msg . Options := 0
        FEditor . Dispatch ( Msg )

        FEditorOptions := Msg . Options + 1
        // force new editor setup
        SetEditorOptions ( Msg . Options )
    {$ifdef DbgGrid}
    DebugLnExit ( 'TCustomGrid.SetEditor DONE' )
    {$endif}

procedure TCustomGrid . SetFixedCols ( const AValue : Integer ):
    if FFixedCols = AValue then:
        if FixedGrid and FGridPropBackup . ValidData then:
            // user modified fixed properties in fixed grid
            // update stored values
            FGridPropBackup . FixedColCount := AValue
        exit
    CheckFixedCount ( ColCount , RowCount , AValue , FFixedRows )

    if EditorMode then:
        EditorMode := False

    FFixedCols := AValue
    FTopLeft . x := AValue

    if Columns . Enabled then:

        FCol := AValue
        UpdateSelectionRange
        if not ( csLoading in componentState ) then:
            doTopleftChange ( true )

        ColumnsChanged ( nil )
    else:

        if not ( csLoading in componentState ) then:
            doTopleftChange ( true )

        MoveNextSelectable ( False , FixedCols , FRow )
        UpdateSelectionRange

procedure TCustomGrid . SetFixedRows ( const AValue : Integer ):
    if FFixedRows = AValue then:
        if FixedGrid and FGridPropBackup . ValidData then:
            // user modified fixed properties in fixed grid
            // update stored values
            FGridPropBackup . FixedRowCount := AValue
        exit
    CheckFixedCount ( ColCount , RowCount , FFixedCols , AValue )

    if EditorMode then:
        EditorMode := False

    FFixedRows := AValue
    FTopLeft . y := AValue
    InvalidateRowSizes
    // FGCache.FixedHeight changed

    if not ( csLoading in ComponentState ) then:
        doTopleftChange ( true )

    MoveNextSelectable ( False , FCol , FixedRows )
    UpdateSelectionRange

procedure TCustomGrid . SetGridLineColor ( const AValue : TColor ):
    if FGridLineColor = AValue then:
        exit
    FGridLineColor := AValue
    Invalidate

procedure TCustomGrid . SetFixedGridLineColor ( const AValue : TColor ):
    if FFixedGridLineColor = AValue then:
        exit
    FFixedGridLineColor := AValue
    Invalidate

procedure TCustomGrid . SetLeftCol ( const AValue : Integer ):
    TryScrollTo ( AValue , FTopLeft . Y , True , False )

procedure TCustomGrid . SetOptions ( const AValue : TGridOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue
    UpdateSelectionRange
    if goEditing in Options then:
        SelectEditor
    if goAlwaysShowEditor in Options then:
        EditorShow ( true )
    else:
        EditorHide
    if goAutoAddRowsSkipContentCheck in Options then:
        FRowAutoInserted := False
    VisualChange

procedure TCustomGrid . SetOptions2 ( const AValue : TGridOptions2 ):
    if FOptions2 = AValue then:
        exit
    FOptions2 := AValue
    VisualChange

procedure TCustomGrid . SetScrollBars ( const AValue : TScrollStyle ):
    if FScrollBars = AValue then:
        exit
    FScrollBars := AValue
    VisualChange

procedure TCustomGrid . SetTopRow ( const AValue : Integer ):
    TryScrollTo ( FTopLeft . X , Avalue , False , True )

function TCustomGrid . StartColSizing ( const X , Y : Integer ) : boolean:
    var
        OrgIndex , TmpIndex : Integer
        ACase : Integer

    result := false
    with FSizing do:

        OrgIndex := FGCache . ClickCell . X
        if OrgIndex < 0 then:
            // invalid starting cell
            if not AllowOutBoundEvents and ( FCursorState = gcsColWidthChanging ) then:
                // resizing still allowed if mouse is within "resizeable region"
                OrgIndex := Index
            else:
                exit

        Index := OrgIndex
        ColRowToOffset ( true , true , Index , OffIni , OffEnd )

        if ( Min ( OffEnd , FGCache . ClientRect . Right ) - FGCache . ClickMouse . X ) < ( FGCache . ClickMouse . X - OffIni ) then:
            if X > FGCache . ClickMouse . X then:
                ACase := 4
            // dragging right side to the right
            else:
                ACase := 3
            // dragging right side to the left
        else:
            if X > FGCache . ClickMouse . X then:
                ACase := 2
            // dragging left side to the right
            else:
                ACase := 1
            // dragging left side to the left

        if UseRightToLeftAlignment then:
            case ACase of:
                1:
                    ACase := 4
                2:
                    ACase := 3
                3:
                    ACase := 2
                4:
                    ACase := 1

        case ACase of:
            3:;
            // current column is the right one to resize
            4:
                // find following covered column (visible 0-width) at the right side
                TmpIndex := Index
                while ( TmpIndex < ColCount - 1 ) and ( ColWidths [ TmpIndex + 1 ] = 0 ) do:
                    Inc ( TmpIndex )
                    if not Columns . Enabled or ColumnFromGridColumn ( TmpIndex ) . Visible then:
                        Index := TmpIndex
            2:
                // find previous visible (width>0) or covered column
                Dec ( Index )
                while ( Index > FixedCols ) do:
                    if not Columns . Enabled or ColumnFromGridColumn ( Index ) . Visible then:
                        break
                    Dec ( Index )
            1:
                // find previous visible (width>0) column
                Dec ( Index )
                while ( Index > FixedCols ) do:
                    if ColWidths [ Index ] > 0 then:
                        break
                    Dec ( Index )

        if OrgIndex <> Index then:
            ColRowToOffset ( True , True , Index , OffIni , OffEnd )

        // if precision on changing cursor from normal to split is expanded, there
        // will be a starting big jump on size, to fix it, uncomment next lines
        // TODO: check for RTL
        //DeltaOff := OffEnd - FGCache.ClickMouse.X;
        DeltaOff := 0

        if goFixedColSizing in Options then:
            result := ( Index >= 0 )
        else:
            result := ( Index >= FixedCols )

procedure TCustomGrid . ChangeCursor ( ACursor : TCursor ; ASaveCurrentCursor : Boolean = true ):
    if FCursorChangeLock = 0 then:
        if ASaveCurrentCursor then:
            FSavedCursor := Cursor
        inc ( FCursorChangeLock )
        Cursor := ACursor
        dec ( FCursorChangeLock )

procedure TCustomGrid . RestoreCursor:
    Cursor := FSavedCursor
    FCursorState := gcsDefault

procedure TCustomGrid . SetRowHeights ( Arow : Integer ; Avalue : Integer ):
    var
        OldSize , NewSize : Integer
        R : TRect
        Bigger : boolean

    NewSize := AValue
    if NewSize < 0 then:
        AValue := - 1
        NewSize := DefaultRowHeight

    OldSize := FRows [ ARow ]
    if AValue <> OldSize then:

        if OldSize < 0 then:
            OldSize := DefaultRowHeight

        bigger := NewSize > OldSize

        FRows [ ARow ] := AValue
        InvalidateRowSizes

        if not ( csLoading in ComponentState ) and HandleAllocated then:
            if FUpdateCount = 0 then:
                UpdateSizes

                R := CellRect ( 0 , aRow )
                if UseRightToLeftAlignment then:
                    R . Left := FlipX ( FGCache . MaxClientXY . X + GetBorderWidth )
                    R . Right := R . Right + 1
                else:
                    R . Right := FGCache . MaxClientXY . X + GetBorderWidth + 1
                if bigger then:
                    R . Bottom := FGCache . MaxClientXY . Y + GetBorderWidth + 1
                else:
                    R . Bottom := FGCache . ClientHeight
                if aRow = FTopLeft . y then:
                    R . Top := FGCache . FixedHeight

                InvalidateRect ( handle , @ R , False )

            if ( FEditor <> nil ) and ( Feditor . Visible ) and ( ARow <= FRow ) then:
                EditorPos
            RowHeightsChanged

procedure TCustomGrid . SetColWidths ( Acol : Integer ; Avalue : Integer ):
    var
        c : TGridColumn
        OldWidth : Integer
    if not Columns . Enabled or ( aCol < FFixedCols ) then:
        internalSetColWidths ( aCol , aValue )
    else:
        C := ColumnFromGridColumn ( ACol )
        if C <> nil then:
            OldWidth := C . Width
            C . Width := AValue
            SetRawColWidths ( ACol , AValue )
            if OldWidth <> C . Width then:
                EditorWidthChanged ( aCol , C . Width )

procedure TCustomGrid . SetRawColWidths ( ACol : Integer ; AValue : Integer ):
    if ACol < FCols . Count then:
        // Prevent a range error in case of a bug.
        FCols [ ACol ] := Avalue
    else:
        DebugLn ( [ 'TCustomGrid.SetRawColWidths with Range Error: ACol=' , ACol , ', Cols.Count=' , FCols . Count ] )

procedure TCustomGrid . AdjustCount ( IsColumn : Boolean ; OldValue , NewValue : Integer ):

    procedure AddDel ( Lst : TIntegerList ; aCount : Integer ):
        while lst . Count < aCount do:
            Lst . Add ( - 1 )
        // default width/height
        Lst . Count := aCount

    var
        OldCount , NewCount : integer
    if IsColumn then:
        AddDel ( FCols , NewValue )
        FGCache . AccumWidth . Count := NewValue
        OldCount := RowCount
        if ( OldValue = 0 ) and ( NewValue >= 0 ) then:
            FTopLeft . X := FFixedCols
            if RowCount = 0 then:
                if FGridPropBackup . ValidData then:
                    NewCount := FGridPropBackup . RowCount
                    FFixedRows := Min ( FGridPropBackup . FixedRowCount , NewCount )
                else:
                    NewCount := 1
                FTopLeft . Y := FFixedRows
                AddDel ( FRows , NewCount )
                FGCache . AccumHeight . Count := NewCount
                InvalidateRowSizes
        UpdateCachedSizes
        SizeChanged ( OldValue , OldCount )
        // if new count makes current col out of range, adjust position
        // if not, position should not change (fake changed col to be the last one)
        Dec ( NewValue )
        if NewValue < Col then:
            NewValue := Col
        FixPosition ( True , NewValue )
    else:
        AddDel ( FRows , NewValue )
        FGCache . AccumHeight . Count := NewValue
        InvalidateRowSizes
        OldCount := ColCount
        if ( OldValue = 0 ) and ( NewValue >= 0 ) then:
            FTopleft . Y := FFixedRows
            //DebugLn('TCustomGrid.AdjustCount B ',DbgSName(Self),' FTopLeft=',dbgs(FTopLeft));
            if FCols . Count = 0 then:
                if FGridPropBackup . ValidData then:
                    NewCount := FGridPropBackup . ColCount
                    FFixedCols := Min ( FGridPropBackup . FixedColCount , NewCount )
                else:
                    NewCount := 1
                    FFixedCols := 0
                FTopLeft . X := FFixedCols
                AddDel ( FCols , NewCount )
                FGCache . AccumWidth . Count := NewCount
        UpdateCachedSizes
        SizeChanged ( OldCount , OldValue )
        // if new count makes current row out of range, adjust position
        // if not, position should not change (fake changed row to be the last one)
        Dec ( NewValue )
        if NewValue < Row then:
            NewValue := Row
        FixPosition ( False , NewValue )

procedure TCustomGrid . AdjustEditorBounds ( NewCol , NewRow : Integer ):
    SetColRow ( NewCol , NewRow )
    if EditorMode then:
        EditorPos

procedure TCustomGrid . AfterMoveSelection ( const prevCol , prevRow : Integer ):
    if Assigned ( OnAfterSelection ) then:
        OnAfterSelection ( Self , prevCol , prevRow )

procedure TCustomGrid . AssignTo ( Dest : TPersistent ):
    var
        Target : TCustomGrid
    if Dest is TCustomGrid then:

        Target := TCustomGrid ( Dest )
        Target . BeginUpdate

        // structure
        Target . FixedCols := 0
        Target . FixedRows := 0
        if Columns . Enabled then:
            Target . Columns . Assign ( Columns )
        else:
            Target . ColCount := ColCount
        Target . RowCount := RowCount
        Target . FixedCols := FixedCols
        Target . FixedRows := FixedRows
        if DefaultRowHeightIsStored then:
            Target . DefaultRowHeight := DefaultRowHeight
        else:
            Target . DefaultRowHeight := - 1
        if DefaultColWidthIsStored then:
            Target . DefaultColWidth := DefaultColWidth
        else:
            Target . DefaultColWidth := - 1
        if not Columns . Enabled then:
            Target . FCols . Assign ( FCols )
        Target . FRows . Assign ( FRows )
        Target . InvalidateRowSizes

        // Options
        Target . Options := Options
        Target . Color := Color
        Target . FixedColor := FixedColor
        Target . AlternateColor := AlternateColor
        Target . Font := Font
        Target . TitleFont := TitleFont

        // position
        Target . TopRow := TopRow
        Target . LeftCol := LeftCol
        Target . Col := Col
        Target . Row := Row
        Target . FRange := FRange

        Target . EndUpdate

    else:
        inherited AssignTo ( Dest )

procedure TCustomGrid . SetColCount ( AValue : Integer ):
    if Columns . Enabled then:
        raise EGridException . Create ( 'Use Columns property to add/remove columns' )
    InternalSetColCount ( AValue )

procedure TCustomGrid . SetRowCount ( AValue : Integer ):
    var
        OldR , NewColCount : Integer
    OldR := FRows . Count
    if AValue <> OldR then:
        if AValue >= 0 then:
            if EditorMode and ( AValue <= Row ) then:
                EditorMode := False
            NewColCount := ColCount
            if ( OldR = 0 ) and FGridPropBackup . ValidData then:
                NewColCount := FGridPropBackup . ColCount
                FFixedCols := Min ( FGridPropBackup . FixedColCount , NewColCount )
                FFixedRows := Min ( FGridPropBackup . FixedRowCount , AValue )
                InvalidateRowSizes
                FTopLeft . X := FFixedCols
                FTopLeft . Y := FFixedRows
                // ignore backedup value of rowcount because
                // finally rowcount will be AValue
                FGridPropBackup . RowCount := AValue
            if Columns . Enabled then:
                // setup custom columns
                Self . ColumnsChanged ( nil )
                FGridPropBackup . ValidData := false
                // still need to adjust rowcount?
                if AValue = FRows . Count then:
                    exit
            CheckFixedCount ( NewColCount , AValue , FFixedCols , FFixedRows )
            CheckCount ( NewColCount , AValue )
            AdjustCount ( False , OldR , AValue )
        else:
            ClearRows

procedure TCustomGrid . SetDefColWidth ( AValue : Integer ):
    var
        OldLeft , OldRight , NewLeft , NewRight : Integer
    if AValue = fDefColwidth then:
        Exit
    FDefColWidth := AValue
    FRealizedDefColWidth := 0

    if EditorMode then:
        ColRowToOffset ( True , True , FCol , OldLeft , OldRight )

    ResetDefaultColWidths

    if EditorMode then:
        ColRowToOffset ( True , True , FCol , NewLeft , NewRight )
        if ( NewLeft <> OldLeft ) or ( NewRight <> OldRight ) then:
            EditorWidthChanged ( FCol , GetColWidths ( FCol ) )

procedure TCustomGrid . SetDefRowHeight ( AValue : Integer ):
    var
        i : Integer
        OldTop , OldBottom , NewTop , NewBottom : Integer
    if ( AValue <> fDefRowHeight ) or ( csLoading in ComponentState ) then:
        FDefRowheight := AValue
        FRealizedDefRowHeight := 0

        if EditorMode then:
            ColRowToOffSet ( False , True , FRow , OldTop , OldBottom )

        for i := 0 to RowCount - 1 do:
            FRows [ i ] := - 1
        InvalidateRowSizes
        VisualChange

        if EditorMode then:
            ColRowToOffSet ( False , True , FRow , NewTop , NewBottom )
            if ( NewTop <> OldTOp ) or ( NewBottom <> OldBottom ) then:
                EditorPos

procedure TCustomGrid . SetCol ( AValue : Integer ):
    if AValue = FCol then:
        Exit
    if not AllowOutboundEvents then:
        CheckLimitsWithError ( AValue , FRow )
    MoveExtend ( False , AValue , FRow , True )
    Click

procedure TCustomGrid . SetRangeSelectMode ( const AValue : TRangeSelectMode ):
    if FRangeSelectMode = AValue then:
        exit
    FRangeSelectMode := AValue
    ClearSelections

procedure TCustomGrid . SetRow ( AValue : Integer ):
    if AValue = FRow then:
        Exit
    if not AllowOutBoundEvents then:
        CheckLimitsWithError ( FCol , AValue )
    MoveExtend ( False , FCol , AValue , True )
    Click

procedure TCustomGrid . Sort ( ColSorting : Boolean ; index , IndxFrom , IndxTo : Integer ):
    procedure QuickSort ( L , R : Integer ):
        var
            I , J : Integer
            {,Q}
            P : Integer
        repeat:
            I := L
            J := R
            P := ( L + R ) div 2
            repeat:
                if ColSorting then:
                    while DoCompareCells ( index , P , index , I ) > 0 do:
                        I := I + 1
                    while DoCompareCells ( index , P , index , J ) < 0 do:
                        J := J - 1
                else:
                    while DoCompareCells ( P , index , I , index ) > 0 do:
                        I := I + 1
                    while DoCompareCells ( P , index , J , index ) < 0 do:
                        J := J - 1
                if I <= J then:

                    if I <> J then:
                        if not FStrictSort or ( ColSorting and ( DoCompareCells ( index , I , index , J ) <> 0 ) ) or ( not ColSorting and ( DoCompareCells ( I , index , J , index ) <> 0 ) ) then:
                            DoOPExchangeColRow ( not ColSorting , I , J )

                    if P = I then:
                        P := J
                    else if P = J then:
                        P := I

                    I := I + 1
                    J := J - 1
            until I > J

            if L < J then:
                QuickSort ( L , J )

            L := I
        until I >= R
    if RowCount > FixedRows then:
        CheckIndex ( ColSorting , Index )
        CheckIndex ( not ColSorting , IndxFrom )
        CheckIndex ( not ColSorting , IndxTo )
        BeginUpdate
        QuickSort ( IndxFrom , IndxTo )
        EndUpdate

procedure TCustomGrid . HideSortArrow:
    FSortColumn := - 1
    InvalidateGrid

procedure TCustomGrid . doTopleftChange ( DimChg : Boolean ):
    TopLeftChanged
    VisualChange

procedure TCustomGrid . DrawXORVertLine ( X : Integer ):
    var
        OldPenMode : TPenMode
        OldPenColor : TColor
    OldPenMode := Canvas . Pen . Mode
    OldPenColor := Canvas . Pen . Color
    Canvas . Pen . Color := clWhite
    Canvas . Pen . Mode := pmXOR
    Canvas . MoveTo ( X , 0 )
    Canvas . LineTo ( X , FGCache . MaxClientXY . Y )
    Canvas . Pen . Mode := OldPenMode
    Canvas . Pen . Color := OldPenColor

procedure TCustomGrid . DrawXORHorzLine ( Y : Integer ):
    var
        OldPenMode : TPenMode
        OldPenColor : TColor
    OldPenMode := Canvas . Pen . Mode
    OldPenColor := Canvas . Pen . Color
    Canvas . Pen . Color := clWhite
    Canvas . Pen . Mode := pmXOR
    if UseRightToLeftAlignment then:
        Canvas . MoveTo ( FlipX ( FGCache . MaxClientXY . X ) + 1 , Y )
        Canvas . LineTo ( FGCache . ClientRect . Right , Y )
    else:
        Canvas . MoveTo ( 0 , Y )
        Canvas . LineTo ( FGCache . MaxClientXY . X , Y )
    Canvas . Pen . Mode := OldPenMode
    Canvas . Pen . Color := OldPenColor

procedure TCustomGrid . VisualChange:
    if ( FUpdateCount <> 0 ) then:
        exit

    {$ifdef DbgVisualChange}
    DebugLn ( 'TCustomGrid.VisualChange INIT ' , DbgSName ( Self ) )
    {$endif}

    UpdateSizes

    Invalidate
    {$ifdef DbgVisualChange}
    DebugLn ( 'TCustomGrid.VisualChange END ' , DbgSName ( Self ) )
    {$endif}

procedure TCustomGrid . ResetSizes:
    //DebugLn('TCustomGrid.VisualChange ',DbgSName(Self));
    if ( FCols = nil ) or ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) or ( not HandleAllocated ) then:
        exit
    // not yet initialized or already destroyed

    UpdateCachedSizes
    CheckNewCachedSizes ( FGCache )
    CacheVisibleGrid
    {$Ifdef DbgVisualChange}
    DebugLn ( 'TCustomGrid.ResetSizes %s Width=%d Height=%d' , [ DbgSName ( Self ) , Width , Height ] )
    DebugLn ( ' Cache: ClientWidth=%d ClientHeight=%d GWidth=%d GHeight=%d' , [ FGCAche . ClientWidth , FGCache . ClientHeight , FGCache . GridWidth , FGCache . GridHeight ] )
    DebugLn ( ' Reald: ClientWidth=%d ClientHeight=%d' , [ ClientWidth , ClientHeight ] )
    DebugLn ( ' MaxTopLeft' , dbgs ( FGCache . MaxTopLeft ) )
    {$Endif}

procedure TCustomGrid . CreateParams ( var Params : TCreateParams ):
    const
        ClassStylesOff = CS_VREDRAW or CS_HREDRAW
    inherited CreateParams ( Params )
    with Params do:
        WindowClass . Style := WindowClass . Style and DWORD ( not ClassStylesOff )
        Style := Style or WS_VSCROLL or WS_HSCROLL or WS_CLIPCHILDREN

procedure TCustomGrid . Click:
    {$IFDEF dbgGrid}
    DebugLn ( 'FIgnoreClick=' , dbgs ( FIgnoreClick ) )
    {$ENDIF}
    if not FIgnoreClick then:
        inherited Click

procedure TCustomGrid . ScrollBarRange ( Which : Integer ; aRange , aPage , aPos : Integer ):
    var
        ScrollInfo : TScrollInfo
    if HandleAllocated then:
        {$Ifdef DbgScroll}
        DebugLn ( 'ScrollbarRange: Which=%s Range=%d Page=%d Pos=%d' , [ SbToStr ( Which ) , aRange , aPage , aPos ] )
        {$endif}
        FillChar ( ScrollInfo , SizeOf ( ScrollInfo ) , 0 )
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_RANGE or SIF_PAGE or SIF_DISABLENOSCROLL
        if not ( gfPainting in FGridFlags ) then:
            ScrollInfo . fMask := ScrollInfo . fMask or SIF_POS
        {$ifdef Unix}
        ScrollInfo . fMask := ScrollInfo . fMask or SIF_UPDATEPOLICY
        if goThumbTracking in Options then:
            ScrollInfo . ntrackPos := SB_POLICY_CONTINUOUS
        else:
            ScrollInfo . ntrackPos := SB_POLICY_DISCONTINUOUS
        {$endif}
        ScrollInfo . nMin := 0
        ScrollInfo . nMax := aRange
        ScrollInfo . nPos := aPos
        if APage < 0 then:
            APage := 0
        ScrollInfo . nPage := APage
        if ( Which = SB_HORZ ) and UseRightToLeftAlignment then:
            ScrollInfo . nPos := ScrollInfo . nMax - ScrollInfo . nPage - ScrollInfo . nPos
            {$Ifdef DbgScroll}
            DebugLn ( 'ScrollbarRange: RTL nPos=%d' , [ ScrollInfo . nPos ] )
            {$endif}
        SetScrollInfo ( Handle , Which , ScrollInfo , True )

procedure TCustomGrid . ScrollBarPosition ( Which , Value : integer ):
    var
        ScrollInfo : TScrollInfo
        Vis : Boolean
    if HandleAllocated then:
        {$Ifdef DbgScroll}
        DebugLn ( 'ScrollbarPosition: Which=' , SbToStr ( Which ) , ' Value= ' , IntToStr ( Value ) )
        {$endif}
        Vis := ScrollBarIsVisible ( Which )
        FillChar ( ScrollInfo , SizeOf ( ScrollInfo ) , 0 )
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        if ( Which = SB_HORZ ) and Vis and UseRightToLeftAlignment then:
            ScrollInfo . fMask := SIF_PAGE or SIF_RANGE
            GetScrollInfo ( Handle , SB_HORZ , ScrollInfo )
            Value := ( ScrollInfo . nMax - ScrollInfo . nPage ) - Value
            {$Ifdef DbgScroll}
            DebugLn ( 'ScrollbarPosition: Which=' , SbToStr ( Which ) , ' RTL Value= ' , IntToStr ( Value ) )
            {$endif}
        ScrollInfo . fMask := SIF_POS
        ScrollInfo . nPos := Value
        SetScrollInfo ( Handle , Which , ScrollInfo , Vis )

function TCustomGrid . ScrollBarIsVisible ( Which : Integer ) : Boolean:
    Result := false
    if HandleAllocated then:
        // Don't use GetScrollbarvisible from the widgetset - it sends WM_PAINT message (Gtk2). Issue #30160
        if Which = SB_VERT then:
            result := ( FVSbVisible = 1 )
        else if Which = SB_HORZ then:
            result := ( FHsbVisible = 1 )
        else if Which = SB_BOTH then:
            result := ( FVSbVisible = 1 ) and ( FHsbVisible = 1 )

procedure TCustomGrid . ScrollBarPage ( Which : Integer ; aPage : Integer ):
    var
        ScrollInfo : TScrollInfo
    if HandleAllocated then:
        {$Ifdef DbgScroll}
        DebugLn ( 'Scrollbar Page: Which=' , SbToStr ( Which ) , ' Avalue=' , dbgs ( aPage ) )
        {$endif}
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_PAGE
        ScrollInfo . nPage := aPage
        SetScrollInfo ( Handle , Which , ScrollInfo , True )

procedure TCustomGrid . ScrollBarShow ( Which : Integer ; aValue : boolean ):
    if HandleAllocated then:
        {$Ifdef DbgScroll}
        DebugLn ( 'ScrollbarShow: Which=' , SbToStr ( Which ) , ' Avalue=' , dbgs ( AValue ) )
        {$endif}
        Include ( FGridFlags , gfUpdatingScrollbar )
        try:
            ShowScrollBar ( Handle , Which , aValue )
        finally:
            Exclude ( FGridFlags , gfUpdatingScrollbar )
        if Which in [ SB_BOTH , SB_VERT ] then:
            FVSbVisible := Ord ( AValue )
        if Which in [ SB_BOTH , SB_HORZ ] then:
            FHSbVisible := Ord ( AValue )

procedure TCustomGrid . ScrollBy ( DeltaX , DeltaY : Integer ):
    var
        ClipArea : TRect
        ScrollFlags : Integer
    if ( DeltaX = 0 ) and ( DeltaY = 0 ) then:
        Exit

    ScrollFlags := SW_INVALIDATE or SW_ERASE
    if DeltaX <> 0 then:
        ClipArea := ClientRect
        if Flat then:
            InflateRect ( ClipArea , - 1 , - 1 )
        if BiDiMode <> bdRightToLeft then:
            Inc ( ClipArea . Left , FGCache . FixedWidth )
        else:
            Dec ( ClipArea . Right , FGCache . FixedWidth )
        ScrollWindowEx ( Handle , DeltaX , 0 , @ ClipArea , @ ClipArea , 0 , nil , ScrollFlags )
    if DeltaY <> 0 then:
        ClipArea := ClientRect
        if Flat then:
            InflateRect ( ClipArea , - 1 , - 1 )
        Inc ( ClipArea . Top , FGCache . FixedHeight )
        ScrollWindowEx ( Handle , 0 , DeltaY , @ ClipArea , @ ClipArea , 0 , nil , ScrollFlags )

    CacheVisibleGrid
    CalcScrollbarsRange

// accepts only ssHorizontal and ssVertical
function TCustomGrid . ScrollBarAutomatic ( Which : TScrollStyle ) : boolean:
    case Which of:
        ssHorizontal:
            result := FScrollBars in [ ssAutoBoth , ssAutoHorizontal ]
        ssVertical:
            result := FScrollBars in [ ssAutoBoth , ssAutoVertical ]
        else:
            result := false

// Returns a rectagle corresponding to a physical cell[aCol,aRow]
function TCustomGrid . CellRect ( ACol , ARow : Integer ) : TRect:
    var
        ok : Boolean
    ok := ColRowToOffset ( True , True , ACol , Result . Left , Result . Right )
    if ok then:
        ok := ColRowToOffSet ( False , True , ARow , Result . Top , Result . Bottom )
        if ok and ( goColSpanning in Options ) then:
            CalcCellExtent ( ACol , ARow , Result )

    if not ok then:
        Result := Rect ( 0 , 0 , 0 , 0 )

// The visible grid Depends on  TopLeft and ClientWidth,ClientHeight,
// Col/Row Count, So it Should be called inmediately after changing
// those properties.
function TCustomGrid . GetVisibleGrid : TRect:
    var
        W , H : Integer

    if ( FTopLeft . X < 0 ) or ( FTopLeft . y < 0 ) or ( csLoading in ComponentState ) then:
        Result := Rect ( 0 , 0 , - 1 , - 1 )
        FGCache . MaxClientXY := point ( 0 , 0 )
        Exit
    // visible TopLeft Cell
    Result . TopLeft := fTopLeft
    Result . BottomRight := Result . TopLeft

    // Left Margin of next visible Column and Rightmost visible cell
    if ColCount > FixedCols then:
        W := GetColWidths ( Result . Left ) + FGCache . FixedWidth
        if GetSmoothScroll ( SB_Horz ) then:
            W := W - FGCache . TLColOff
        while ( Result . Right < ColCount - 1 ) and ( W < FGCache . ClientWidth ) do:
            Inc ( Result . Right )
            W := W + GetColWidths ( Result . Right )
        FGCache . MaxClientXY . X := W
    else:
        FGCache . MaxClientXY . X := FGCache . FixedWidth
        Result . Right := Result . Left - 1
        // no visible cells here

    // Top Margin of next visible Row and Bottom most visible cell
    if RowCount > FixedRows then:
        H := GetRowheights ( Result . Top ) + FGCache . FixedHeight
        if GetSmoothScroll ( SB_Vert ) then:
            H := H - FGCache . TLRowOff
        while ( Result . Bottom < RowCount - 1 ) and ( H < FGCache . ClientHeight ) do:
            Inc ( Result . Bottom )
            H := H + GetRowHeights ( Result . Bottom )
        FGCache . MaxClientXY . Y := H
    else:
        FGCache . MaxClientXY . Y := FGCache . FixedHeight
        Result . Bottom := Result . Top - 1
        // no visible cells here

{ Scroll the grid until cell[aCol,aRow] is shown }
function TCustomGrid . ScrollToCell ( const aCol , aRow : Integer ; const ForceFullyVisible : Boolean ) : Boolean:
    var
        RNew , RNewStored : TRect
        OldTopLeft : TPoint
        Xinc , YInc : Integer
        CHeight , CWidth : Integer
        TLRowOffChanged , TLColOffChanged : Boolean
    OldTopLeft := fTopLeft
    TLRowOffChanged := False
    TLColOffChanged := False

    CHeight := FGCache . ClientHeight + GetBorderWidth
    CWidth := FGCache . ClientWidth + GetBorderWidth

    {$IFDEF dbgGridScroll}
    DebugLn ( 'aCol=%d aRow=%d FixHeight=%d CHeight=%d FixWidth=%d CWidth=%d' , [ aCol , aRow , FGCache . FixedHeight , CHeight , FGCache . FixedWidth , CWidth ] )
    {$Endif}

    while IsColumnIndexValid ( fTopLeft . x ) and IsRowIndexValid ( fTopLeft . y ) do:
        RNew := CellRect ( aCol , aRow )
        if UseRightToLeftAlignment then:
            XInc := RNew . Right
            RNew . Right := FlipX ( RNew . Left ) + 1
            RNew . Left := FlipX ( XInc ) + 1
        RNewStored := RNew

        Xinc := 0
        if RNew . Right <= FGCache . FixedWidth + GetBorderWidth then:
            Xinc := - 1
        // hidden at the left of fixedwidth line
        else if ( RNew . Left > FGCache . FixedWidth + GetBorderWidth ) and ( RNew . Left >= CWidth ) and not GetSmoothScroll ( SB_Horz ) then:
            Xinc := 1
        // hidden at the right of clientwidth line
        else if ( RNew . Left > FGCache . FixedWidth + GetBorderWidth ) and ( CWidth < RNew . Right ) and ( not ( goDontScrollPartCell in Options ) or ForceFullyVisible ) then:
            // hidden / partially visible at the right
            if not GetSmoothScroll ( SB_Horz ) then:
                Xinc := 1
            else:
                Inc ( FGCache . TLColOff , RNew . Right - CWidth )
                // support smooth scroll
                TLColOffChanged := True

        Yinc := 0
        if RNew . Bottom <= FGCache . FixedHeight + GetBorderWidth then:
            Yinc := - 1
        // hidden at the top of fixedheight line
        else if ( RNew . Top > FGCache . FixedHeight + GetBorderWidth ) and ( RNew . Top >= CHeight ) and not GetSmoothScroll ( SB_Vert ) then:
            YInc := 1
        // hidden at the bottom of clientheight line
        else if ( RNew . Top > FGCache . FixedHeight + GetBorderWidth ) and ( CHeight < RNew . Bottom ) and ( not ( goDontScrollPartCell in Options ) or ForceFullyVisible ) then:
            // hidden / partially visible at bottom
            if not GetSmoothScroll ( SB_Vert ) then:
                Yinc := 1
            else:
                Inc ( FGCache . TLRowOff , RNew . Bottom - CHeight )
                // support smooth scroll
                TLRowOffChanged := True

        {$IFDEF dbgGridScroll}
        with FTopLeft , RNew , FGCache do:
            DebugLn ( ' TL.C=%d TL.R=%d RNew:L=%d T=%d R=%d B=%d Xinc=%d YInc=%d ColOff=%d RowOff=%d' , [ X , Y , Left , Top , Right , Bottom , XInc , YInc , TLColOff , TLRowOff ] )
        {$ENDIF}

        // the cell is already visible
        // the cell is visible by definition
        if ( ( XInc = 0 ) and ( YInc = 0 ) ) or ( ( FTopLeft . X = aCol ) and ( FTopLeft . Y = aRow ) ) or not IsColumnIndexValid ( FTopLeft . X + XInc ) or not IsRowIndexValid ( FTopLeft . Y + YInc ) then:
            Break
        Inc ( FTopLeft . x , XInc )
        if XInc <> 0 then:
            FGCache . TLColOff := 0
        // cancel col-offset for next calcs
        Inc ( FTopLeft . y , YInc )
        if YInc <> 0 then:
            FGCache . TLRowOff := 0
        // cancel row-offset for next calcs

    // fix offsets
    while ( FTopLeft . x < ColCount - 1 ) and ( FGCache . TLColOff > ColWidths [ FTopLeft . x ] ) do:
        Dec ( FGCache . TLColOff , ColWidths [ FTopLeft . x ] )
        Inc ( FTopLeft . x )
        TLColOffChanged := True
    while ( FTopLeft . y < RowCount - 1 ) and ( FGCache . TLRowOff > RowHeights [ FTopLeft . y ] ) do:
        Dec ( FGCache . TLRowOff , RowHeights [ FTopLeft . y ] )
        Inc ( FTopLeft . y )
        TLRowOffChanged := True

    Result := ( OldTopLeft <> FTopLeft ) or TLColOffChanged or TLRowOffChanged

    BeginUpdate
    try:
        if Result then:
            if ( OldTopLeft <> FTopLeft ) then:
                doTopleftChange ( False )
            else:
                VisualChange
        if not ( goDontScrollPartCell in Options ) or ForceFullyVisible then:
            RNew := RNewStored
            // partially visible on left
            // partially visible on top
            if ResetOffset ( not GetSmoothScroll ( SB_Horz ) or ( RNew . Left < FGCache . FixedWidth + GetBorderWidth ) , ( not GetSmoothScroll ( SB_Vert ) or ( RNew . Top < FGCache . FixedHeight + GetBorderWidth ) ) ) then:
                Result := True
    finally:
        EndUpdate ( Result )

{Returns a valid TopLeft from a proposed TopLeft[DCol,DRow] which are
 relative or absolute coordinates }
function TCustomGrid . ScrollGrid ( Relative : Boolean ; DCol , DRow : Integer ) : TPoint:
    Result := FTopLeft
    if not Relative then:
        DCol := DCol - Result . x
        DRow := DRow - Result . y

    if DCol <> 0 then:
        if DCol + Result . x < FFixedCols then:
            DCol := Result . x - FFixedCols
        else if DCol + Result . x > ColCount - 1 then:
            DCol := ColCount - 1 - Result . x
    if DRow <> 0 then:
        if DRow + Result . y < FFixedRows then:
            DRow := Result . y - FFixedRows
        else if DRow + Result . y > RowCount - 1 then:
            DRow := RowCount - 1 - Result . y

    Inc ( Result . x , DCol )
    Inc ( Result . y , DRow )

    Result . x := Max ( FixedCols , Min ( Result . x , FGCache . MaxTopLeft . x ) )
    Result . y := Max ( FixedRows , Min ( Result . y , FGCache . MaxTopLeft . y ) )

procedure TCustomGrid . TopLeftChanged:
    if Assigned ( OnTopLeftChanged ) and not ( csDesigning in ComponentState ) then:
        OnTopLeftChanged ( Self )

procedure TCustomGrid . HeaderClick ( IsColumn : Boolean ; index : Integer ):
    var
        ColOfs : Integer
    if IsColumn and FColumnClickSorts then:
        // Determine the sort order.
        if index = FSortColumn then:
            case FSortOrder of:
                // Same column clicked again -> invert the order.
                soAscending:
                    FSortOrder := soDescending
                soDescending:
                    FSortOrder := soAscending
        else:
            FSortOrder := soAscending
        // Ascending order to start with.

        FSortColumn := index
        Sort ( True , index , FFixedRows , RowCount - 1 )

procedure TCustomGrid . HeaderSized ( IsColumn : Boolean ; index : Integer ):

procedure TCustomGrid . ColRowMoved ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ):

// Notification to inform derived grids to exchange their actual rows data
procedure TCustomGrid . ColRowExchanged ( IsColumn : Boolean ; index , WithIndex : Integer ):

procedure TCustomGrid . ColRowInserted ( IsColumn : boolean ; index : integer ):

procedure TCustomGrid . DrawFocusRect ( aCol , aRow : Integer ; ARect : TRect ):

procedure TCustomGrid . AutoAdjustColumn ( aCol : Integer ):

procedure TCustomGrid . SizeChanged ( OldColCount , OldRowCount : Integer ):

procedure TCustomGrid . ColRowDeleted ( IsColumn : Boolean ; index : Integer ):

function TCustomGrid . CanEditShow : Boolean:
    Result := EditingAllowed ( FCol ) and not ( csDesigning in ComponentState ) and CanFocus

procedure TCustomGrid . Paint:
    {$ifdef DbgPaint}
    var
        R : TRect
        {$endif}
    //
    {$ifdef DbgPaint}
    R := Canvas . ClipRect
    DebugLn ( 'TCustomGrid.Paint %s Row=%d Clip=%s' , [ DbgSName ( Self ) , Row , Dbgs ( R ) ] )
    {$endif}
    if ( [ gfVisualChange , gfClientRectChange ] * fGridFlags <> [ ] ) or ( ClientWidth <> FGCache . ClientWidth ) or ( ClientHeight <> FGCache . ClientHeight ) then:
        {$ifdef DbgVisualChange}
        DebugLnEnter ( 'Resetting Sizes in Paint INIT' )
        {$endif}
        FGridFlags := FGridFlags + [ gfPainting ]
        ResetSizes
        FGridFlags := FGridFlags - [ gfVisualChange , gfPainting , gfClientRectChange ]
        {$ifdef DbgVisualChange}
        DebugLnExit ( 'Resetting Sizes in Paint DONE' )
        {$endif}
    inherited Paint
    if FUpdateCount = 0 then:
        DrawEdges
        DrawAllRows
        DrawColRowMoving
        DrawBorder

procedure TCustomGrid . PickListItemSelected ( Sender : TObject ):
    if Assigned ( OnPickListSelect ) then:
        OnPickListSelect ( Self )

procedure TCustomGrid . PrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ):
    function GetNotSelectedColor : TColor:
        Result := GetColumnColor ( aCol , gdFixed in AState )
        if ( gdFixed in AState ) and ( gdHot in aState ) then:
            Result := FFixedHotColor
        if not ( gdFixed in AState ) and ( FAlternateColor <> Result ) then:
            if Result = Color then:
                // column color = grid Color, Allow override color
                // 1. default color after fixed rows
                // 2. always use absolute alternate color based in odd & even row
                {(1)}
                {(2)}
                if ( FAltColorStartNormal and Odd ( ARow - FixedRows ) ) or ( not FAltColorStartNormal and Odd ( ARow ) ) then:
                    Result := FAlternateColor
        if ( gdRowHighlight in aState ) and not ( gdFixed in AState ) then:
            Result := ColorToRGB ( Result ) xor $1F1F1F
    function SimpleColorDistance ( C1 , C2 : TColor ) : Double:
        var
            r1 , g1 , b1 , r2 , g2 , b2 : Byte
        RedGreenBlue ( C1 , r1 , g1 , b1 )
        RedGreenBlue ( C2 , r2 , g2 , b2 )
        Result := Sqrt ( Sqr ( Integer ( r1 ) - r2 ) + Sqr ( Integer ( g1 ) - g2 ) + Sqr ( Integer ( b1 ) - b2 ) )
    var
        C , C1 , FontColor : TColor
        CurrentTextStyle : TTextStyle
        IsSelected : boolean
        gc : TGridColumn
    if ( gdFixed in aState ) or DefaultDrawing then:
        Canvas . Pen . Mode := pmCopy
        GetSelectedState ( aState , IsSelected )
        if IsSelected then:
            FontColor := clHighlightText
            if FEditorMode and ( aCol = Self . Col ) and ( ( ( FEditor = FStringEditor ) and ( FStringEditor . BorderStyle = bsNone ) ) or ( FEditor = FButtonStringEditor ) ) then:
                Canvas . Brush . Color := FEditor . Color
            else if FEditorMode and ( aCol = Self . Col ) and ( FEditor = FPicklistEditor ) then:
                Canvas . Brush . Color := GetNotSelectedColor
            else if FadeUnfocusedSelection and not Focused then:
                C := ColorToRGB ( Color )
                C1 := ColorToRGB ( clBtnFace )
                if SimpleColorDistance ( C , C1 ) >= 25 then:
                    // Windows: clWindow = FFFFFF, clBtnFace = F0F0F0
                    Canvas . Brush . Color := clBtnFace
                    FontColor := clBtnText
                else:
                    Canvas . Brush . Color := clInactiveCaption
                    FontColor := clInactiveCaptionText
            else:
                Canvas . Brush . Color := SelectedColor
            SetCanvasFont ( GetColumnFont ( aCol , False ) )
            if not IsCellButtonColumn ( point ( aCol , aRow ) ) then:
                Canvas . Font . Color := FontColor
            FLastFont := nil
        else:
            Canvas . Brush . Color := GetNotSelectedColor
            SetCanvasFont ( GetColumnFont ( aCol , ( ( gdFixed in aState ) and ( aRow < FFixedRows ) ) ) )
        if not Enabled and ( FDisabledFontColor <> clNone ) then:
            Canvas . Font . Color := FDisabledFontColor
        CurrentTextStyle := DefaultTextStyle
        CurrentTextStyle . Alignment := BidiFlipAlignment ( GetColumnAlignment ( aCol , gdFixed in AState ) , UseRightToLeftAlignment )
        CurrentTextStyle . Layout := GetColumnLayout ( aCol , gdFixed in AState )
        CurrentTextStyle . ShowPrefix := ( ( gdFixed in aState ) and ( aRow < FFixedRows ) ) and GetTitleShowPrefix ( aCol )
        CurrentTextStyle . RightToLeft := UseRightToLeftReading
        CurrentTextStyle . EndEllipsis := ( goCellEllipsis in Options )
        gc := ColumnFromGridColumn ( aCol )
        CurrentTextStyle . SingleLine := ( gc = nil ) or ( not gc . Title . MultiLine )
        Canvas . TextStyle := CurrentTextStyle
    else:
        CurrentTextStyle := DefaultTextStyle
        CurrentTextStyle . Alignment := BidiFlipAlignment ( CurrentTextStyle . Alignment , UseRightToLeftAlignment )
        CurrentTextStyle . RightToLeft := UseRightToLeftAlignment
        Canvas . TextStyle := CurrentTextStyle
        Canvas . Brush . Color := clWindow
        Canvas . Font . Color := clWindowText

    DoPrepareCanvas ( aCol , aRow , aState )

procedure TCustomGrid . PrepareCellHints ( ACol , ARow : Integer ):

function TCustomGrid . RangeContains ( const ARange : TGridRect ; ACol , ARow : Integer ) : Boolean:
    Result := ( ARange . Left <= ACol ) and ( ACol <= ARange . Right ) and ( ARange . Top <= ARow ) and ( ARow <= ARange . Bottom )

procedure TCustomGrid . ResetDefaultColWidths:
    var
        i : Integer
    if not AutoFillColumns then:
        for i := 0 to ColCount - 1 do:
            FCols [ i ] := - 1
        VisualChange

procedure TCustomGrid . UnprepareCellHints:

procedure TCustomGrid . ResetEditor:
    EditorGetValue ( True )
    if EditorAlwaysShown then:
        EditorShow ( True )

// Reset the last Row or Col movement
procedure TCustomGrid . ResetLastMove:
    FMoveLast := Point ( - 1 , - 1 )

procedure TCustomGrid . ResetHotCell:
    with FGCache do:
        if HotCellPainted and IsColumnIndexValid ( HotCell . x ) and IsRowIndexValid ( HotCell . y ) then:
            InvalidateCell ( HotCell . X , HotCell . Y )
        HotCell := Point ( - 1 , - 1 )
        HotCellPainted := False
        HotGridZone := gzInvalid

procedure TCustomGrid . ResetPushedCell ( ResetColRow : boolean = True ):
    with FGCache do:
        if ClickCellPushed then:
            InvalidateCell ( PushedCell . X , PushedCell . Y )
        if ResetColRow then:
            PushedCell := Point ( - 1 , - 1 )
        ClickCellPushed := False

function TCustomGrid . ResetOffset ( chkCol , ChkRow : Boolean ) : Boolean:
    if ChkCol then:
        ChkCol := FGCache . TLColOff <> 0
    if ChkCol then:
        FGCache . TlColOff := 0
    if ChkRow then:
        ChkRow := FGCache . TLRowOff <> 0
    if ChkRow then:
        FGCache . TlRowOff := 0
    Result := ChkRow or ChkCol
    if Result then:
        CacheVisibleGrid
        VisualChange

procedure TCustomGrid . ResizeColumn ( aCol , aWidth : Integer ):
    if aWidth < 0 then:
        aWidth := 0
    ColWidths [ aCol ] := aWidth

procedure TCustomGrid . ResizeRow ( aRow , aHeight : Integer ):
    if aHeight < 0 then:
        aHeight := 0
    RowHeights [ aRow ] := aHeight

procedure TCustomGrid . HeaderSizing ( const IsColumn : boolean ; const AIndex , ASize : Integer ):

procedure TCustomGrid . ShowCellHintWindow ( APoint : TPoint ):
    var
        cell : TPoint
        txt1 , txt2 , txt , AppHint : String
        w : Integer
        gds : TGridDrawState

    procedure AddToHint ( var AHint : String ; const ANew : String ):
        if ANew = '' then:
            exit
        if AHint = '' then:
            AHint := ANew
        else:
            AHint := AHint + LineEnding + ANew

    if not ShowHint then:
        exit

    cell := MouseToCell ( APoint )
    if ( cell . x = - 1 ) or ( cell . y = - 1 ) then:
        exit

    txt1 := ''
    // Hint returned by OnGetCellHint
    txt2 := ''
    // Hint returned by GetTruncCellHintText
    AppHint := ''
    // Hint to be displayed in Statusbar
    txt := ''
    // Hint to be displayed as popup
    PrepareCellHints ( cell . x , cell . y )
    // in DBGrid, set the active record to cell.y
    try:
        if ( goCellHints in Options ) and ( FCellHintPriority <> chpTruncOnly ) then:
            txt1 := GetCellHintText ( cell . x , cell . y )
        if ( goTruncCellHints in Options ) then:
            txt2 := GetTruncCellHintText ( cell . x , cell . y )
            gds := GetGridDrawState ( cell . x , cell . y )
            PrepareCanvas ( cell . x , cell . y , gds )
            w := Canvas . TextWidth ( txt2 ) + varCellPadding * 2
            if w < ColWidths [ cell . x ] then:
                txt2 := ''
    finally:
        UnprepareCellHints

    case FCellHintPriority of:
        chpAll:
            AddToHint ( txt , GetShortHint ( FSavedHint ) )
            AddToHint ( txt , GetShortHint ( txt1 ) )
            AddToHint ( txt , txt2 )
            AddToHint ( AppHint , GetLongHint ( FSavedHint ) )
            AddToHint ( AppHint , GetLongHint ( txt1 ) )
        chpAllNoDefault:
            AddToHint ( txt , GetShortHint ( txt1 ) )
            AddToHint ( txt , txt2 )
            AddToHint ( AppHint , GetLongHint ( txt1 ) )
        chpTruncOnly:
            AddToHint ( txt , txt2 )
            AppHint := txt
            if Pos ( '|' , AppHint ) = 0 then:
                AppHint := AppHint + '|'

    (*
  if (txt = '') and (FSavedHint <> '') then
    txt := FSavedHint;
  if (AppHint = '') then AppHint := FSavedhint;
    *)

    if not EditorMode and not ( csDesigning in ComponentState ) then:
        Hint := txt
        //set Application.Hint as well (issue #0026957)
        Application . Hint := GetLongHint ( AppHint )
        Application . ActivateHint ( ClientToScreen ( APoint ) , true )
    else:
        HideCellHintWindow

procedure TCustomGrid . HideCellHintWindow:
    Hint := FSavedHint
    Application . CancelHint

procedure TCustomGrid . StartPushCell:
    fGridState := gsButtonColumnClicking
    DoPushCell

function TCustomGrid . TitleFontIsStored : Boolean:
    Result := not FTitleFontIsDefault

function TCustomGrid . SelectCell ( ACol , ARow : Integer ) : Boolean:
    Result := ( ColWidths [ aCol ] > 0 ) and ( RowHeights [ aRow ] > 0 )

procedure TCustomGrid . SetCanvasFont ( aFont : TFont ):
    if ( aFont <> FLastFont ) or not Canvas . Font . IsEqual ( aFont ) then:
        Canvas . Font := aFont
        FLastFont := AFont

procedure TCustomGrid . SetColor ( Value : TColor ):
    if AlternateColor = Color then:
        FAlternateColor := Value
    inherited SetColor ( Value )

procedure TCustomGrid . SetColRow ( const ACol , ARow : Integer ; withEvents : boolean ):
    if withEvents then:
        MoveExtend ( false , aCol , aRow , true )
        Click
    else:
        FCol := ACol
        FRow := ARow
        UpdateSelectionRange

procedure TCustomGrid . SetCursor ( AValue : TCursor ):
    inherited
    ChangeCursor ( AValue )

procedure TCustomGrid . DrawBorder:
    var
        R : TRect
    if InternalNeedBorder then:
        R := Rect ( 0 , 0 , ClientWidth - 1 , Clientheight - 1 )
        // The following line is a simple workaround for a more complex problem
        // caused by Canvas.SaveHandleState and Canvas.RestoreHandleState in DoDrawCell
        // see the notes in the related bug report #34890
        Canvas . Pen . Color := fBorderColor + 1
        Canvas . Pen . Color := fBorderColor
        Canvas . Pen . Width := 1
        Canvas . MoveTo ( 0 , 0 )
        Canvas . LineTo ( 0 , R . Bottom )
        Canvas . LineTo ( R . Right , R . Bottom )
        Canvas . LineTo ( R . Right , 0 )
        Canvas . LineTo ( 0 , 0 )

procedure TCustomGrid . DrawColRowMoving:
    {$ifdef AlternativeMoveIndicator}
    var
        x , y , dx , dy : Integer
        R : TRect
        {$endif}
    if ( FGridState = gsColMoving ) and ( fMoveLast . x >= 0 ) then:
        {$ifdef AlternativeMoveIndicator}
        dx := 4
        dy := 4
        Canvas . pen . Width := 1
        Canvas . Pen . Color := clBlack
        Canvas . Brush . Color := clWhite
        R := CellRect ( FMoveLast . X , 0 )
        Y := R . Top + ( R . Bottom - R . Top ) div 2
        X := R . Left - 2 * dx
        Canvas . Polygon ( [ Point ( x , y + dy ) , point ( x , y - dy ) , point ( x + dx , y ) , point ( x , y + dy ) ] )
        X := R . Left + 2 * dx
        Canvas . Polygon ( [ Point ( x , y + dy ) , point ( x , y - dy ) , point ( x - dx , y ) , point ( x , y + dy ) ] )
        {$else}
        Canvas . Pen . Width := 3
        Canvas . Pen . Color := FColRowDragIndicatorColor
        Canvas . MoveTo ( fMoveLast . y , 0 )
        Canvas . Lineto ( fMovelast . y , FGCache . MaxClientXY . Y )
        Canvas . Pen . Width := 1
        {$endif}
    else if ( FGridState = gsRowMoving ) and ( FMoveLast . y >= 0 ) then:
        {$ifdef AlternativeMoveIndicator}
        dx := 4
        dy := 4
        Canvas . pen . Width := 1
        Canvas . Pen . Color := clBlack
        Canvas . Brush . Color := clWhite
        R := CellRect ( 0 , FMoveLast . Y )
        X := R . Left + ( R . Right - R . Left ) div 2
        Y := R . Top - 2 * dy
        Canvas . Polygon ( [ Point ( x - dx , y ) , point ( x + dx , y ) , point ( x , y + dy ) , point ( x - dx , y ) ] )
        Y := R . Top + 2 * dy
        Canvas . Polygon ( [ Point ( x - dx , y ) , point ( x + dx , y ) , point ( x , y - dy ) , point ( x - dx , y ) ] )
        {$else}
        Canvas . Pen . Width := 3
        Canvas . Pen . Color := FColRowDragIndicatorColor
        if UseRightToLeftAlignment then:
            Canvas . MoveTo ( FGCache . ClientRect . Right , FMoveLast . X )
            Canvas . LineTo ( FlipX ( FGCache . MaxClientXY . X ) , FMoveLast . X )
        else:
            Canvas . MoveTo ( 0 , FMoveLast . X )
            Canvas . LineTo ( FGCache . MaxClientXY . X , FMoveLast . X )
        Canvas . Pen . Width := 1
        {$endif}

procedure TCustomGrid . DrawColumnText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    DrawColumnTitleImage ( aRect , aCol )
    DrawCellText ( aCol , aRow , aRect , aState , GetColumnTitle ( aCol ) )

procedure TCustomGrid . DrawColumnTitleImage ( var ARect : TRect ; AColumnIndex : Integer ):
    var
        w , h , rw , rh , ImgIndex , ImgListWidth : Integer
        p : TPoint
        r : TRect
        ImgLayout : TButtonLayout
        ImgList : TCustomImageList
        ImgRes : TScaledImageListResolution
        s : TSize
        Details : TThemedElementDetails
        NativeSortGlyphs : Boolean
    if FSortColumn = AColumnIndex then:
        GetSortTitleImageInfo ( AColumnIndex , ImgList , ImgIndex , ImgListWidth , NativeSortGlyphs )
        if NativeSortGlyphs then:
            // draw native sort buttons
            case FSortOrder of:
                soAscending:
                    Details := ThemeServices . GetElementDetails ( thHeaderSortArrowSortedUp )
                soDescending:
                    Details := ThemeServices . GetElementDetails ( thHeaderSortArrowSortedDown )
            // Maybe: s := ThemeServices.GetDetailSizeForPPI(Details, Font.PixelsPerInch);
            s := ThemeServices . GetDetailSize ( Details )
        else:
            s := Size ( - 1 , - 1 )
        if s . cx > 0 then:
            // theme services support sorted arrows
            w := Scale96ToFont ( s . cx )
            h := Scale96ToFont ( s . cy )

            if IsRightToLeft then:
                r . Left := ARect . Left + DEFIMAGEPADDING
                Inc ( ARect . Left , w + DEFIMAGEPADDING )
            else:
                Dec ( ARect . Right , w + DEFIMAGEPADDING )
                r . Left := ARect . Right - DEFIMAGEPADDING
            r . Right := r . Left + w
            r . Top := ARect . Top + ( ARect . Bottom - ARect . Top - h ) div 2
            r . Bottom := r . Top + h

            ThemeServices . DrawElement ( Canvas . Handle , Details , r , nil )
        else:
            ImgRes := ImgList . ResolutionForPPI [ ImgListWidth , Font . PixelsPerInch , GetCanvasScaleFactor ]
            w := ImgRes . Width
            h := ImgRes . Height

            if IsRightToLeft then:
                P . X := ARect . Left + DEFIMAGEPADDING
                Inc ( ARect . Left , w + DEFIMAGEPADDING )
            else:
                Dec ( ARect . Right , w + DEFIMAGEPADDING )
                p . X := ARect . Right - DEFIMAGEPADDING
            p . Y := ARect . Top + ( ARect . Bottom - ARect . Top - h ) div 2

            ImgRes . Draw ( Canvas , p . X , p . Y , ImgIndex )

    if FTitleImageList <> nil then:
        GetTitleImageInfo ( AColumnIndex , ImgIndex , ImgLayout )
        if ImgIndex >= 0 then:
            ImgRes := FTitleImageList . ResolutionForPPI [ FTitleImageListWidth , Font . PixelsPerInch , GetCanvasScaleFactor ]
            w := ImgRes . Width
            h := ImgRes . Height
            rw := ARect . Right - ARect . Left - DEFIMAGEPADDING * 2
            rh := ARect . Bottom - ARect . Top - DEFIMAGEPADDING * 2

            case ImgLayout of:
                blGlyphRight , blGlyphLeft:
                    p . Y := ARect . Top + ( rh - h ) div 2 + DEFIMAGEPADDING
                blGlyphTop , blGlyphBottom:
                    p . X := ARect . Left + ( rw - w ) div 2 + DEFIMAGEPADDING
            case ImgLayout of:
                blGlyphRight:
                    Dec ( ARect . Right , w + DEFIMAGEPADDING * 2 )
                    p . X := ARect . Right + DEFIMAGEPADDING
                blGlyphLeft:
                    p . X := ARect . Left + DEFIMAGEPADDING
                    Inc ( ARect . Left , w + DEFIMAGEPADDING * 2 )
                blGlyphTop:
                    p . Y := ARect . Top + DEFIMAGEPADDING
                    Inc ( ARect . Top , w + DEFIMAGEPADDING * 2 )
                blGlyphBottom:
                    Dec ( ARect . Bottom , w + DEFIMAGEPADDING * 2 )
                    p . Y := ARect . Bottom + DEFIMAGEPADDING

            ImgRes . Draw ( Canvas , p . X , p . Y , ImgIndex )

procedure TCustomGrid . DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    PrepareCanvas ( aCol , aRow , aState )
    DrawFillRect ( Canvas , aRect )
    DrawCellGrid ( aCol , aRow , aRect , aState )

procedure TCustomGrid . DrawAllRows:
    var
        i : Integer
    // Draw Rows
    with FGCache . VisibleGrid do:
        for i := Top to Bottom do:
            DrawRow ( i )
    // Draw Fixed Rows
    for i := 0 to FFixedRows - 1 do:
        DrawRow ( i )

procedure TCustomGrid . DrawFillRect ( aCanvas : TCanvas ; R : TRect ):
    if UseRightToLeftAlignment then:
        OffsetRect ( R , 1 , 0 )
    aCanvas . FillRect ( R )

function VerticalIntersect ( const aRect , bRect : TRect ) : boolean:
    result := ( aRect . Top < bRect . Bottom ) and ( aRect . Bottom > bRect . Top )

function HorizontalIntersect ( const aRect , bRect : TRect ) : boolean:
    result := ( aRect . Left < bRect . Right ) and ( aRect . Right > bRect . Left )

procedure TCustomGrid . DrawRow ( aRow : Integer ):
    var
        gds : TGridDrawState
        aCol , exCol , orgTop , orgBottom : Integer
        Rs , colSpanning : Boolean
        R : TRect
        ClipArea : Trect

    procedure DoDrawCell:
        with FGCache do:
            if ( aCol = HotCell . x ) and ( aRow = HotCell . y ) and not IsPushCellActive ( ) then:
                Include ( gds , gdHot )
                HotCellPainted := True
            if ClickCellPushed and ( aCol = PushedCell . x ) and ( aRow = PushedCell . y ) then:
                Include ( gds , gdPushed )

        Canvas . SaveHandleState
        try:
            InterSectClipRect ( Canvas . Handle , R . Left , R . Top , R . Right , R . Bottom )
            DrawCell ( aCol , aRow , R , gds )
        finally:
            Canvas . RestoreHandleState

    // Upper and Lower bounds for this row
    ColRowToOffSet ( False , True , aRow , R . Top , R . Bottom )
    orgTop := R . Top
    orgBottom := R . Bottom
    // is this row within the ClipRect?
    ClipArea := Canvas . ClipRect
    if ( R . Top >= R . Bottom ) or not VerticalIntersect ( R , ClipArea ) then:
        {$IFDEF DbgVisualChange}
        DebugLn ( 'Drawrow: Skipped row: ' , IntToStr ( aRow ) )
        {$ENDIF}
        exit

    colSpanning := ( goColSpanning in Options )

    // Draw columns in this row
    with FGCache . VisibleGrid do:

        aCol := left
        while aCol <= Right do:
            ColRowToOffset ( True , True , aCol , R . Left , R . Right )
            if ( R . Left < R . Right ) and HorizontalIntersect ( R , ClipArea ) then:

                if colSpanning then:
                    CellExtent ( aCol , aRow , R , exCol )

                gds := GetGridDrawState ( ACol , ARow )
                DoDrawCell

                if colSpanning then:
                    aCol := exCol
                    R . Top := orgTop
                    R . Bottom := orgBottom
            inc ( aCol )

        Rs := ( goRowSelect in Options )
        // Draw the focus Rect
        if FFocusRectVisible and ( ARow = FRow ) and ( ( Rs and ( ARow >= Top ) and ( ARow <= Bottom ) ) or IsCellVisible ( FCol , ARow ) ) then:
            if EditorMode then:
                //if EditorAlwaysShown and (FEditor<>nil) and FEditor.Visible then begin
                //DebugLn('No Draw Focus Rect');
            else:
                if Rs then:
                    CalcFocusRect ( R , false )
                // will be adjusted when calling DrawFocusRect
                else:
                    ColRowToOffset ( True , True , FCol , R . Left , R . Right )
                    if colSpanning then:
                        CellExtent ( FCol , aRow , R , exCol )
                // is this column within the ClipRect?
                if HorizontalIntersect ( R , ClipArea ) then:
                    DrawFocusRect ( FCol , FRow , R )

    // Draw Fixed Columns
    aCol := 0
    while aCol <= FFixedCols - 1 do:
        gds := [ gdFixed ]
        ColRowToOffset ( True , True , aCol , R . Left , R . Right )
        // is this column within the ClipRect?
        if ( R . Left < R . Right ) and HorizontalIntersect ( R , ClipArea ) then:
            if colSpanning then:
                CellExtent ( aCol , aRow , R , exCol )
            DoDrawCell
            if colSpanning then:
                aCol := exCol
                R . Top := orgTop
                R . Bottom := orgBottom
        inc ( aCol )

procedure TCustomGrid . EditButtonClicked ( Sender : TObject ):
    if Assigned ( OnEditButtonClick ) or Assigned ( OnButtonClick ) then:
        if Sender = FButtonEditor then:
            DoEditButtonClick ( FButtonEditor . Col , FButtonEditor . Row )
        else:
            DoEditButtonClick ( FCol , FRow )

procedure TCustomGrid . DrawEdges:
    var
        P : TPoint
        Cr : TRect
    P := FGCache . MaxClientXY
    Cr := Bounds ( 0 , 0 , FGCache . ClientWidth , FGCache . ClientHeight )
    if P . x < Cr . Right then:
        if UseRightToLeftAlignment then:
            Cr . Right := Cr . Right - P . x
        else:
            Cr . Left := P . x
        Canvas . Brush . Color := Color
        Canvas . FillRect ( cr )
        if UseRightToLeftAlignment then:
            Cr . Left := Cr . Right
            Cr . Right := FGCache . ClientWidth
        else:
            Cr . Right := Cr . Left
            Cr . Left := 0
    if P . y < Cr . Bottom then:
        Cr . Top := p . y
        Canvas . Brush . Color := Color
        Canvas . FillRect ( cr )

procedure TCustomGrid . DrawCellGrid ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    var
        dv , dh : Boolean
        OldCosmeticUsed , OldCosmetic : Boolean
    OldCosmeticUsed := false

    with Canvas do:

        // fixed cells
        if ( gdFixed in aState ) then:
            Dv := goFixedVertLine in Options
            Dh := goFixedHorzLine in Options
            Pen . Style := psSolid
            if FGridLineWidth > 0 then:
                Pen . Width := 1
            else:
                Pen . Width := 0
            if not FFlat then:
                if FTitleStyle = tsNative then:
                    exit
                else if FGridLineWidth > 0 then:
                    if gdPushed in aState then:
                        Pen . Color := cl3DShadow
                    else:
                        Pen . Color := cl3DHilight
                    if UseRightToLeftAlignment then:
                        //the light still on the left but need to new x
                        MoveTo ( aRect . Right , aRect . Top )
                        LineTo ( aRect . Left + 1 , aRect . Top )
                        LineTo ( aRect . Left + 1 , aRect . Bottom )
                    else:
                        MoveTo ( aRect . Right - 1 , aRect . Top )
                        LineTo ( aRect . Left , aRect . Top )
                        LineTo ( aRect . Left , aRect . Bottom )
                    if FTitleStyle = tsStandard then:
                        // more contrast
                        if gdPushed in aState then:
                            Pen . Color := cl3DHilight
                        else:
                            Pen . Color := cl3DShadow
                        if UseRightToLeftAlignment then:
                            MoveTo ( aRect . Left + 2 , aRect . Bottom - 2 )
                            LineTo ( aRect . Right , aRect . Bottom - 2 )
                            LineTo ( aRect . Right , aRect . Top )
                        else:
                            MoveTo ( aRect . Left + 1 , aRect . Bottom - 2 )
                            LineTo ( aRect . Right - 2 , aRect . Bottom - 2 )
                            LineTo ( aRect . Right - 2 , aRect . Top )
                Pen . Color := cl3DDKShadow
            else:
                Pen . Color := FFixedGridLineColor
        else:
            Dv := goVertLine in Options
            Dh := goHorzLine in Options
            OldCosmeticUsed := true
            OldCosmetic := Pen . Cosmetic
            Pen . Cosmetic := false
            Pen . Style := fGridLineStyle
            Pen . Color := fGridLineColor
            Pen . Width := fGridLineWidth

        // non-fixed cells
        if fGridLineWidth > 0 then:
            if Dh then:
                MoveTo ( aRect . Left , aRect . Bottom - 1 )
                LineTo ( aRect . Right , aRect . Bottom - 1 )
            if Dv then:
                if UseRightToLeftAlignment then:
                    MoveTo ( aRect . Left , aRect . Top )
                    LineTo ( aRect . Left , aRect . Bottom )
                else:
                    MoveTo ( aRect . Right - 1 , aRect . Top )
                    LineTo ( aRect . Right - 1 , aRect . Bottom )

        if OldCosmeticUsed then:
            Pen . Cosmetic := OldCosmetic
    // with canvas,rect

procedure TCustomGrid . DrawTextInCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    //

procedure TCustomGrid . DrawThemedCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    var
        details : TThemedElementDetails
    if gdPushed in aState then:
        Details := ThemeServices . GetElementDetails ( thHeaderItemPressed )
    else if gdHot in aState then:
        Details := ThemeServices . GetElementDetails ( thHeaderItemHot )
    else:
        Details := ThemeServices . GetElementDetails ( thHeaderItemNormal )
    ThemeSErvices . DrawElement ( Canvas . Handle , Details , aRect , nil )

procedure TCustomGrid . DrawCellText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ; aText : String ):
    var
        Rtxt , Rrot , R : TRect
        angle : Double
        ts : TTextStyle
    ts := Canvas . TextStyle

    if Canvas . Font . Orientation = 0 then:
        dec ( ARect . Right , varCellPadding )
        case Canvas . TextStyle . Alignment of:
            Classes . taLeftJustify:
                Inc ( ARect . Left , varCellPadding )
            Classes . taRightJustify:
                Dec ( ARect . Right , 1 )
        case Canvas . TextStyle . Layout of:
            tlTop:
                Inc ( ARect . Top , varCellPadding )
            tlBottom:
                Dec ( ARect . Bottom , varCellPadding )
    else:
        angle := Canvas . Font . Orientation * pi / 1800
        Rtxt . TopLeft := Point ( 0 , 0 )
        Rtxt . BottomRight := TPoint ( Canvas . TextExtent ( aText ) )
        Rrot := RotateRect ( Rtxt . Width , Rtxt . Height , angle )
        R := Rrot
        case Canvas . TextStyle . Alignment of:
            taLeftJustify:
                OffsetRect ( R , - Rrot . Left + varCellPadding , 0 )
            taCenter:
                OffsetRect ( R , ( ARect . Width - Rrot . Width ) div 2 - Rrot . Left , 0 )
            taRightJustify:
                OffsetRect ( R , ARect . Width - Rrot . Right - varCellPadding , 0 )
        case Canvas . TextStyle . Layout of:
            tlTop:
                OffsetRect ( R , 0 , - Rrot . Top + varCellPadding )
            tlCenter:
                OffsetRect ( R , 0 , ( ARect . Height - Rrot . Height ) div 2 - Rrot . Top )
            tlBottom:
                OffsetRect ( R , 0 , ARect . Height - Rrot . Bottom - varCellPadding )
        OffsetRect ( R , - Rrot . Left , - Rrot . Top )
        OffsetRect ( R , ARect . Left , ARect . Top )
        ARect := R
        ts . Clipping := false
        ts . Layout := tlTop
        ts . Alignment := taLeftJustify

    if ARect . Right < ARect . Left then:
        ARect . Right := ARect . Left
    if ARect . Left > ARect . Right then:
        ARect . Left := ARect . Right
    if ARect . Bottom < ARect . Top then:
        ARect . Bottom := ARect . Top
    if ARect . Top > ARect . Bottom then:
        ARect . Top := ARect . Bottom

    if ( ARect . Left <> ARect . Right ) and ( ARect . Top <> ARect . Bottom ) then:
        Canvas . TextRect ( aRect , ARect . Left , ARect . Top , aText , ts )

procedure TCustomGrid . DrawGridCheckboxBitmaps ( const aCol , aRow : Integer ; const aRect : TRect ; const aState : TCheckboxState ):
    const
        arrtb : array [ TCheckboxState ] of TThemedButton = ( tbCheckBoxUncheckedNormal , tbCheckBoxCheckedNormal , tbCheckBoxMixedNormal )
    var
        ChkBitmap : TBitmap
        XPos , YPos : Integer
        Details : TThemedElementDetails
        PaintRect : TRect
        CSize : TSize
        bmpAlign : TAlignment
        bmpLayout : TTextLayout
        ChkIL : TCustomImageList
        ChkII : TImageIndex
        ChkILRes : TScaledImageListResolution

    if Columns . Enabled then:
        bmpAlign := GetColumnAlignment ( aCol , false )
        bmpLayout := GetColumnLayout ( aCol , false )
    else:
        bmpAlign := taCenter
        bmpLayout := Canvas . TextStyle . Layout

    Details . State := - 1
    ChkIL := nil
    ChkILRes := TScaledImageListResolution . Create ( nil , 0 )
    ChkII := - 1
    ChkBitmap := nil

    GetImageForCheckBox ( aCol , aRow , AState , ChkIL , ChkII , ChkBitmap )
    if Assigned ( ChkBitmap ) then:
        CSize := Size ( ChkBitmap . Width , ChkBitmap . Height )
    else if ( Assigned ( ChkIL ) and ( ChkII >= 0 ) ) then:
        ChkILRes := ChkIL . ResolutionForPPI [ ChkIL . Width , Font . PixelsPerInch , GetCanvasScaleFactor ]
        CSize := ChkILRes . Size
    else:
        Details := ThemeServices . GetElementDetails ( arrtb [ AState ] )
        // Maybe: CSize := ThemeServices.GetDetailSizeForPPI(Details, Font.PixelsPerInch);
        CSize := ThemeServices . GetDetailSize ( Details )
        CSize . cx := MulDiv ( CSize . cx , Font . PixelsPerInch , Screen . PixelsPerInch )
        CSize . cy := MulDiv ( CSize . cy , Font . PixelsPerInch , Screen . PixelsPerInch )

    case bmpAlign of:
        taCenter:
            PaintRect . Left := ( aRect . Left + aRect . Right - CSize . cx ) div 2
        taLeftJustify:
            PaintRect . Left := ARect . Left + varCellPadding
        taRightJustify:
            PaintRect . Left := ARect . Right - CSize . Cx - varCellPadding - 1

    case bmpLayout of:
        tlTop:
            PaintRect . Top := aRect . Top + varCellPadding
        tlCenter:
            PaintRect . Top := ( aRect . Top + aRect . Bottom - CSize . cy ) div 2
        tlBottom:
            PaintRect . Top := aRect . Bottom - varCellPadding - CSize . cy - 1
    PaintRect := Bounds ( PaintRect . Left , PaintRect . Top , CSize . cx , CSize . cy )

    if Details . State >= 0 then:
        ThemeServices . DrawElement ( Canvas . Handle , Details , PaintRect , nil )
    else if Assigned ( ChkBitmap ) then:
        Canvas . StretchDraw ( PaintRect , ChkBitmap )
    else if Assigned ( ChkILRes . Resolution ) then:
        ChkILRes . StretchDraw ( Canvas , ChkII , PaintRect )

procedure TCustomGrid . DrawButtonCell ( const aCol , aRow : Integer ; aRect : TRect ; const aState : TGridDrawState ):
    var
        details : TThemedElementDetails
    Dec ( aRect . Right )
    Dec ( aRect . Bottom )
    if gdPushed in aState then:
        Details := ThemeServices . GetElementDetails ( tbPushButtonPressed )
    else if gdHot in aState then:
        Details := ThemeServices . GetElementDetails ( tbPushButtonHot )
    else:
        Details := ThemeServices . GetElementDetails ( tbPushButtonNormal )
    ThemeServices . DrawElement ( Canvas . Handle , Details , aRect , nil )

procedure TCustomGrid . OnTitleFontChanged ( Sender : TObject ):
    FTitleFontIsDefault := False
    if FColumns . Enabled then:
        FColumns . TitleFontChanged
        ColumnsChanged ( nil )
    else:
        VisualChange

procedure TCustomGrid . ReadColumns ( Reader : TReader ):
    Columns . Clear
    Reader . ReadValue
    Reader . ReadCollection ( Columns )

procedure TCustomGrid . ReadColWidths ( Reader : TReader ):
    var
        i : integer
    with Reader do:
        ReadListBegin
        for i := 0 to ColCount - 1 do:
            ColWidths [ I ] := ReadInteger
        ReadListEnd

procedure TCustomGrid . ReadRowHeights ( Reader : TReader ):
    var
        i : integer
    with Reader do:
        ReadListBegin
        for i := 0 to RowCount - 1 do:
            RowHeights [ I ] := ReadInteger
        ReadListEnd

procedure TCustomGrid . WMEraseBkgnd ( var message : TLMEraseBkgnd ):
    message . Result := 1

procedure TCustomGrid . WMGetDlgCode ( var Msg : TLMNoParams ):
    Msg . Result := DLGC_WANTARROWS or DLGC_WANTCHARS
    if goTabs in Options then:
        Msg . Result := Msg . Result or DLGC_WANTTAB

procedure TCustomGrid . WMHScroll ( var message : TLMHScroll ):
    var
        SP : TPoint
    SP := GetPxTopLeft

    case message . ScrollCode of:
        SB_THUMBPOSITION , SB_THUMBTRACK:
            if ( message . ScrollCode = SB_THUMBPOSITION ) or ( goThumbTracking in Options ) then:
                if BiDiMode = bdRightToLeft then:
                    TrySmoothScrollBy ( FGCache . HScrollBarNetRange - message . Pos - SP . x , 0 )
                else:
                    TrySmoothScrollBy ( message . Pos - SP . x , 0 )
            message . Result := 0
        SB_PAGELEFT:
            TrySmoothScrollBy ( - ( ClientWidth - FGCache . FixedWidth ) * RTLSign , 0 )
        SB_PAGERIGHT:
            TrySmoothScrollBy ( ( ClientWidth - FGCache . FixedWidth ) * RTLSign , 0 )
        SB_LINELEFT:
            TrySmoothScrollBy ( - DefaultColWidth * RTLSign , 0 )
        SB_LINERIGHT:
            TrySmoothScrollBy ( DefaultColWidth * RTLSign , 0 )

    if EditorMode then:
        EditorPos

procedure TCustomGrid . WMVScroll ( var message : TLMVScroll ):
    var
        SP : TPoint
    SP := GetPxTopLeft

    case message . ScrollCode of:
        SB_THUMBPOSITION , SB_THUMBTRACK:
            if ( message . ScrollCode = SB_THUMBPOSITION ) or ( goThumbTracking in Options ) then:
                TrySmoothScrollBy ( 0 , message . Pos - SP . y )
            message . Result := 0
        SB_PAGEUP:
            TrySmoothScrollBy ( 0 , - ( ClientHeight - FGCache . FixedHeight ) )
        SB_PAGEDOWN:
            TrySmoothScrollBy ( 0 , ClientHeight - FGCache . FixedHeight )
        SB_LINEUP:
            TrySmoothScrollBy ( 0 , - DefaultRowHeight )
        SB_LINEDOWN:
            TrySmoothScrollBy ( 0 , DefaultRowHeight )

    if EditorMode then:
        EditorPos

procedure TCustomGrid . WMKillFocus ( var message : TLMKillFocus ):
    if csDestroying in ComponentState then:
        exit
    {$ifdef dbgGrid}
    DbgOut ( '*** grid.WMKillFocus, FocusedWnd=%x WillFocus=' , [ Message . FocusedWnd ] )
    if EditorMode and ( Message . FocusedWnd = FEditor . Handle ) then:
        DebugLn ( 'Editor' )
    else:
        DbgOut ( 'ExternalWindow: ' )
        if GetProp ( Message . FocusedWnd , 'WinControl' ) <> nil then:
            DebugLn ( dbgsname ( TObject ( GetProp ( Message . FocusedWnd , 'WinControl' ) ) ) )
        else:
            DebugLn ( ' Unknown Window' )
    {$endif}
    inherited WMKillFocus ( Message )
    InvalidateFocused

procedure TCustomGrid . WMSetFocus ( var message : TLMSetFocus ):
    {$ifdef dbgGrid}
    DbgOut ( '*** grid.WMSetFocus, FocusedWnd=' , dbgs ( Message . FocusedWnd ) , '[' , dbgs ( pointer ( Message . FocusedWnd ) ) , '] ' )
    if EditorMode and ( Message . FocusedWnd = FEditor . Handle ) then:
        DebugLn ( 'Editor' )
    else:
        if Message . FocusedWnd = Self . Handle then:
            DebugLn ( 'Same Grid!' )
        else:
            DebugLn ( 'ExternalWindow' )
    {$endif}
    inherited WMSetFocus ( Message )
    InvalidateFocused

procedure TCustomGrid . WMSize ( var Message : TLMSize ):
    if gfUpdatingScrollbar in FGridFlags then:
        // ignore WMSize when updating scrollbars. issue #31715
        Exit
    inherited WMSize ( Message )

class procedure TCustomGrid . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomGrid

procedure TCustomGrid . AddSelectedRange:
    var
        n : Integer
    if ( goRangeSelect in Options ) and ( FRangeSelectMode = rsmMulti ) then:
        n := Length ( FSelections )
        SetLength ( FSelections , n + 1 )
        FSelections [ n ] := FRange

procedure TCustomGrid . AdjustClientRect ( var ARect : TRect ):
    inherited AdjustClientRect ( ARect )
    include ( FGridFlags , gfClientRectChange )

procedure TCustomGrid . WndProc ( var TheMessage : TLMessage ):
    {$ifdef GridTraceMsg}
    TransMsg ( 'GRID: ' , TheMessage )
    {$endif}
    case TheMessage . Msg of:
        LM_HSCROLL , LM_VSCROLL:
            if csDesigning in ComponentState then:
                exit
        {$IFDEF MSWINDOWS}
        // Ignore LM_SIZE while another sizing is being processed.
        // Windows sends WM_SIZE when showing/hiding scrollbars.
        // Scrollbars can be shown/hidden when processing DoOnChangeBounds.
        LM_SIZE:
            if gfUpdatingSize in FGridFlags then:
                exit
        {$ENDIF}
    inherited WndProc ( TheMessage )
    if not ( FGridState in [ gsColMoving , gsRowMoving ] ) then:
        //For sure if MouseUp event is lost
        FreeAndNil ( FScroller )

procedure TCustomGrid . CreateWnd:
    //DebugLn('TCustomGrid.CreateWnd ',DbgSName(Self));
    inherited CreateWnd
    FVSbVisible := Ord ( GetScrollbarvisible ( Handle , SB_Vert ) )
    FHSbVisible := Ord ( GetScrollbarvisible ( Handle , SB_Horz ) )
    CheckPosition
    VisualChange

{ Scroll grid to the given Topleft[aCol,aRow] as needed }
procedure TCustomGrid . TryScrollTo ( aCol , aRow : Integer ; ClearColOff , ClearRowOff : Boolean ):
    var
        TryTL : TPoint
        NewCol , NewRow : Integer
        TLChange : Boolean
    TryTL := ScrollGrid ( False , aCol , aRow )
    TLChange := ( TryTL <> FTopLeft )
    if TLChange or ( ( TryTL <> Point ( aCol , aRow ) ) and ( goSmoothScroll in Options ) ) or ( ClearColOff and ( FGCache . TLColOff <> 0 ) ) or ( ClearRowOff and ( FGCache . TLRowOff <> 0 ) ) then:
        NewCol := TryTL . X - FTopLeft . X + Col
        NewRow := TryTL . Y - FTopLeft . Y + Row
        FTopLeft := TryTL
        if ClearColOff then:
            FGCache . TLColOff := 0
        if ClearRowOff then:
            FGCache . TLRowOff := 0
        if ( aCol > TryTL . X ) and ( goSmoothScroll in Options ) then:
            FGCache . TLColOff := FGCache . MaxTLOffset . X
        if ( aRow > TryTL . Y ) and ( goSmoothScroll in Options ) then:
            FGCache . TLRowOff := FGCache . MaxTLOffset . Y
        {$ifdef dbgscroll}
        DebugLn ( 'TryScrollTo: TopLeft=%s NewCol=%d NewRow=%d' , [ dbgs ( FTopLeft ) , NewCol , NewRow ] )
        {$endif}
        // To-Do: move rect with ScrollBy_WS and invalidate only new (not scrolled) rects
        if TLChange then:
            doTopleftChange ( False )
        else:
            VisualChange
        if goScrollKeepVisible in Options then:
            MoveNextSelectable ( False , NewCol , NewRow )

function TCustomGrid . TrySmoothScrollBy ( aColDelta , aRowDelta : Integer ) : Boolean:
    var
        OldTopLeft , OldTopLeftXY , NewTopLeftXY , OldOff : TPoint
    if ( aColDelta = 0 ) and ( aRowDelta = 0 ) then:
        Exit ( True )

    OldTopLeft := FTopLeft
    OldTopLeftXY := GetPxTopLeft
    OldOff := Point ( FGCache . TLColOff , FGCache . TLRowOff )

    Inc ( FGCache . TLColOff , aColDelta )
    Inc ( FGCache . TLRowOff , aRowDelta )

    while ( FTopLeft . x < GCache . MaxTopLeft . x ) and ( FGCache . TLColOff >= ColWidths [ FTopLeft . x ] ) do:
        Dec ( FGCache . TLColOff , ColWidths [ FTopLeft . x ] )
        Inc ( FTopLeft . x )
    while ( FTopLeft . x > FixedCols ) and ( FGCache . TLColOff < 0 ) do:
        Dec ( FTopLeft . x )
        Inc ( FGCache . TLColOff , ColWidths [ FTopLeft . x ] )

    while ( FTopLeft . y < GCache . MaxTopLeft . y ) and ( FGCache . TLRowOff >= RowHeights [ FTopLeft . y ] ) do:
        Dec ( FGCache . TLRowOff , RowHeights [ FTopLeft . y ] )
        Inc ( FTopLeft . y )
    while ( FTopLeft . y > FixedRows ) and ( FGCache . TLRowOff < 0 ) do:
        Dec ( FTopLeft . y )
        Inc ( FGCache . TLRowOff , RowHeights [ FTopLeft . y ] )

    FGCache . TLColOff := Max ( 0 , FGCache . TLColOff )
    FGCache . TLRowOff := Max ( 0 , FGCache . TLRowOff )
    if FTopLeft . x = FGCache . MaxTopLeft . x then:
        FGCache . TLColOff := Min ( FGCache . MaxTLOffset . x , FGCache . TLColOff )
    if FTopLeft . y = FGCache . MaxTopLeft . y then:
        FGCache . TLRowOff := Min ( FGCache . MaxTLOffset . y , FGCache . TLRowOff )

    if not GetSmoothScroll ( SB_Horz ) then:
        FGCache . TLColOff := 0
    if not GetSmoothScroll ( SB_Vert ) then:
        FGCache . TLRowOff := 0

    if OldTopLeft <> FTopLeft then:
        TopLeftChanged
        if goScrollKeepVisible in Options then:
            MoveNextSelectable ( False , FTopLeft . x - oldTopLeft . x + col , FTopLeft . y - oldTopLeft . y + row )

    NewTopLeftXY := GetPxTopLeft
    ScrollBy ( ( OldTopLeftXY . x - NewTopLeftXY . x ) * RTLSign , OldTopLeftXY . y - NewTopLeftXY . y )

    //Result is false if this function failed due to a too high/wide cell (applicable only if goSmoothScroll not used)
    Result := ( OldTopLeftXY <> NewTopLeftXY ) or ( ( NewTopLeftXY . x = 0 ) and ( aColDelta < 0 ) ) or ( ( FTopLeft . x = FGCache . MaxTopLeft . x ) and ( FGCache . TLColOff = FGCache . MaxTLOffset . x ) and ( aColDelta > 0 ) ) or ( ( NewTopLeftXY . y = 0 ) and ( aRowDelta < 0 ) ) or ( ( FTopLeft . y = FGCache . MaxTopLeft . y ) and ( FGCache . TLRowOff = FGCache . MaxTLOffset . y ) and ( aRowDelta > 0 ) )

procedure TCustomGrid . SetGridLineWidth ( const AValue : Integer ):
    if FGridLineWidth = AValue then:
        exit
    FGridLineWidth := AValue
    Invalidate

procedure TCustomGrid . InvalidateRowSizes:
    // called whenever a row height, the row count or the fixed rows changed:
    // UpdateCachedSizes will rebuild FGCache.AccumHeight[] on its next call
    FRowSizesValid := False
    inc ( FRowSizesGeneration )

procedure TCustomGrid . UpdateCachedSizes:
    var
        i : Integer
        TLChanged : Boolean
        Generation : Cardinal
    if AutoFillColumns then:
        InternalAutoFillColumns

    // Calculate New Cached Values
    FGCache . GridWidth := 0
    FGCache . FixedWidth := 0
    for i := 0 to ColCount - 1 do:
        FGCache . AccumWidth [ i ] := FGCache . GridWidth
        FGCache . GridWidth := FGCache . GridWidth + GetColWidths ( i )
        if i < FixedCols then:
            FGCache . FixedWidth := FGCache . GridWidth

    // AccumHeight[]/GridHeight/FixedHeight only depend on the row heights, the
    // row count and FixedRows - not on the scrolling position: rebuild them
    // after InvalidateRowSizes only, since VisualChange (i.e. every scroll
    // step) calls this method, and the loop is O(RowCount)
    if not FRowSizesValid then:
        // set before the loop to bound the recursion if GetRowHeights() below
        // reenters; the generation tells afterwards whether that happened, i.e.
        // whether this rebuild is stale and has to run again
        Generation := FRowSizesGeneration
        FRowSizesValid := True
        FGCache . Gridheight := 0
        FGCache . FixedHeight := 0
        for i := 0 to RowCount - 1 do:
            FGCache . AccumHeight [ i ] := FGCache . Gridheight
            FGCache . Gridheight := FGCache . Gridheight + GetRowHeights ( i )
            if i < FixedRows then:
                FGCache . FixedHeight := FGCache . GridHeight
        FRowSizesValid := Generation = FRowSizesGeneration

    FGCache . ClientRect := ClientRect
    FGCache . ClientWidth := ClientWidth
    FGCache . ClientHeight := ClientHeight

    FGCache . ScrollWidth := FGCache . ClientWidth - FGCache . FixedWidth
    FGCache . ScrollHeight := FGCache . ClientHeight - FGCache . FixedHeight
    CalcMaxTopLeft

    TLChanged := False
    if fTopLeft . y > FGCache . MaxTopLeft . y then:
        fTopLeft . y := FGCache . MaxTopLeft . y
        FGCache . TLRowOff := FGCache . MaxTLOffset . y
        TLChanged := True
    else if FTopLeft . y < FixedRows then:
        fTopLeft . y := FixedRows
        TLChanged := True
    if fTopLeft . x > FGCache . MaxTopLeft . x then:
        fTopLeft . x := FGCache . MaxTopLeft . x
        FGCache . TLColOff := FGCache . MaxTLOffset . x
        TLChanged := True
    else if FTopLeft . x < FixedCols then:
        fTopLeft . x := FixedCols
        TLChanged := True
    if TopRow = FGCache . MaxTopLeft . y then:
        FGCache . TLRowOff := Min ( FGCache . TLRowOff , FGCache . MaxTLOffset . y )
    else:
        FGCache . TLRowOff := Min ( FGCache . TLRowOff , RowHeights [ TopRow ] )
    if LeftCol = FGCache . MaxTopLeft . x then:
        FGCache . TLColOff := Min ( FGCache . TLColOff , FGCache . MaxTLOffset . x )
    else:
        FGCache . TLColOff := Min ( FGCache . TLColOff , ColWidths [ LeftCol ] )
    if TLChanged then:
        TopLeftChanged

    {$ifdef dbgVisualChange}
    DebugLn ( 'TCustomGrid.updateCachedSizes: ' )
    with FGCache do:
        DebugLn ( ' GWidth=%d GHeight=%d FWidth=%d FHeight=%d CWidth=%d CHeight=%d MTL.X=%d MTL.Y=%d' , [ GridWidth , GridHeight , FixedWidth , FixedHeight , ClientWidth , ClientHeight , MaxTopLeft . X , MaxTopLeft . Y ] )
    {$endif}

procedure TCustomGrid . GetSBVisibility ( out HsbVisible , VsbVisible : boolean ):
    var
        autoVert , autoHorz : boolean
        ClientW , ClientH , ExtraW , ExtraH : Integer
        BarW , BarH : Integer
    AutoVert := ScrollBarAutomatic ( ssVertical )
    AutoHorz := ScrollBarAutomatic ( ssHorizontal )

    // get client bounds free of bars
    ClientW := ClientWidth
    ClientH := ClientHeight
    BarW := GetSystemMetrics ( SM_CXVSCROLL ) + GetSystemMetrics ( SM_SWSCROLLBARSPACING )
    if ScrollBarIsVisible ( SB_VERT ) then:
        ClientW := ClientW + BarW
    BarH := GetSystemMetrics ( SM_CYHSCROLL ) + GetSystemMetrics ( SM_SWSCROLLBARSPACING )
    if ScrollBarIsVisible ( SB_HORZ ) then:
        ClientH := ClientH + BarH
    ExtraW := 0
    if goScrollToLastCol in FOptions2 then:
        Inc ( ExtraW , ClientWidth - FGCache . FixedWidth )
        if ColCount > FixedCols then:
            Dec ( ExtraW , ColWidths [ ColCount - 1 ] )
    ExtraH := 0
    if goScrollToLastRow in FOptions2 then:
        Inc ( ExtraH , ClientHeight - FGCache . FixedHeight )
        if RowCount > FixedRows then:
            Dec ( ExtraH , RowHeights [ RowCount - 1 ] )

    // first find out if scrollbars need to be visible by
    // comparing against client bounds free of bars
    HsbVisible := ( FScrollBars in [ ssHorizontal , ssBoth ] ) or ( AutoHorz and ( FGCache . GridWidth + ExtraW > ClientW ) )

    VsbVisible := ( FScrollBars in [ ssVertical , ssBoth ] ) or ( AutoVert and ( FGCache . GridHeight + ExtraH > ClientH ) )

    // then for automatic scrollbars check if grid bounds are
    // in some part of area occupied by scrollbars
    if ExtraW > 0 then:
        Dec ( ExtraW , BarW )
    if not HsbVisible and AutoHorz and VsbVisible then:
        HsbVisible := FGCache . GridWidth + ExtraW > ( ClientW - BarW )

    if ExtraH > 0 then:
        Dec ( ExtraH , BarH )
    if not VsbVisible and AutoVert and HsbVisible then:
        VsbVisible := FGCache . GridHeight + ExtraH > ( ClientH - BarH )

    if AutoHorz then:
        HsbVisible := HsbVisible and not AutoFillColumns

    // update new cached client values according to visibility
    // of scrollbars
    if HsbVisible then:
        FGCache . ClientHeight := ClientH - BarH
    if VsbVisible then:
        FGCache . ClientWidth := ClientW - BarW

    {$ifdef dbgscroll}
    DebugLn ( 'TCustomGrid.GetSBVisibility:' )
    DebugLn ( [ ' Horz=' , HsbVisible , ' GW=' , FGCache . GridWidth , ' CW=' , ClientWidth , ' CCW=' , FGCache . ClientWidth , ' BarW=' , BarW ] )
    DebugLn ( [ ' Vert=' , VsbVisible , ' GH=' , FGCache . GridHeight , ' CH=' , ClientHeight , ' CCH=' , FGCache . ClientHeight , ' BarH=' , BarH ] )
    {$endif}

procedure TCustomGrid . GetSBRanges ( const HsbVisible , VsbVisible : boolean ; out HsbRange , VsbRange , HsbPage , VsbPage , HsbPos , VsbPos : Integer ):
    HsbRange := 0
    HsbPos := 0
    if HsbVisible then:
        if not GetSmoothScroll ( SB_Horz ) then:
            if IsColumnIndexValid ( FGCache . MaxTopLeft . x ) then:
                HsbRange := FGCache . AccumWidth [ FGCache . MaxTopLeft . x ] + ClientWidth - FGCache . FixedWidth
        else:
            HsbRange := GridWidth - GetBorderWidth
            if goScrollToLastCol in FOptions2 then:
                Inc ( HsbRange , ClientWidth - FGCache . FixedWidth )
                if ColCount > FixedCols then:
                    Dec ( HsbRange , ColWidths [ ColCount - 1 ] )
        if IsColumnIndexValid ( FTopLeft . x ) then:
            HsbPos := FGCache . AccumWidth [ FTopLeft . x ] + FGCache . TLColOff - FGCache . FixedWidth

    VsbRange := 0
    VsbPos := 0
    if VsbVisible then:
        if not GetSmoothScroll ( SB_Vert ) then:
            if IsRowIndexValid ( FGCache . MaxTopLeft . y ) then:
                VsbRange := FGCache . AccumHeight [ FGCache . MaxTopLeft . y ] + ClientHeight - FGCache . FixedHeight
        else:
            VSbRange := GridHeight - GetBorderWidth
            if goScrollToLastRow in FOptions2 then:
                Inc ( VsbRange , ClientHeight - FGCache . FixedHeight )
                if RowCount > FixedRows then:
                    Dec ( VsbRange , RowHeights [ RowCount - 1 ] )
        if IsRowIndexValid ( FTopLeft . y ) then:
            VsbPos := FGCache . AccumHeight [ FTopLeft . y ] + FGCache . TLRowOff - FGCache . FixedHeight

    HsbPage := ClientWidth
    VSbPage := ClientHeight

    FGCache . HScrollBarNetRange := HsbRange - HsbPage

    {$ifdef dbgscroll}
    DebugLn ( 'GetSBRanges: HRange=%d HPage=%d HPos=%d VRange=%d VPage=%d VPos=%d' , [ HSbRange , HsbPage , HsbPos , VsbRange , VsbPage , VsbPos ] )
    {$endif}

procedure TCustomGrid . GetSelectedState ( AState : TGridDrawState ; out IsSelected : boolean ):
    IsSelected := ( gdSelected in aState )
    if IsSelected and ( gdFocused in aState ) then:
        IsSelected := ( goDrawFocusSelected in Options ) or ( ( goRowSelect in Options ) and not ( goRelaxedRowSelect in Options ) )

procedure TCustomGrid . UpdateSBVisibility:
    var
        HSbVisible , VSbVisible : boolean
    GetSBVisibility ( HSbVisible , VSbVisible )
    ScrollBarShow ( SB_VERT , VSbVisible )
    ScrollBarShow ( SB_HORZ , HSbVisible )

procedure TCustomGrid . UpdateSizes:
    if ( FUpdateCount <> 0 ) then:
        exit

    Include ( FGridFlags , gfVisualChange )

    UpdateCachedSizes
    CacheVisibleGrid
    CalcScrollbarsRange

procedure TCustomGrid . UpdateSelectionRange:
    if ( ColCount = 0 ) and ( RowCount = 0 ) then:
        FRange := Rect ( - 1 , - 1 , - 1 , - 1 )
    // empty grid
    else if goRowSelect in Options then:
        FRange := Rect ( FFixedCols , FRow , ColCount - 1 , FRow )
    else:
        FRange := Rect ( FCol , FRow , FCol , FRow )

procedure TCustomGrid . WriteColumns ( Writer : TWriter ):
    if Columns . IsDefault then:
        Writer . WriteCollection ( nil )
    else:
        Writer . WriteCollection ( Columns )

procedure TCustomGrid . WriteColWidths ( Writer : TWriter ):
    var
        i : Integer
    with writer do:
        WriteListBegin
        for i := 0 to ColCount - 1 do:
            WriteInteger ( ColWidths [ i ] )
        WriteListEnd

procedure TCustomGrid . WriteRowHeights ( Writer : TWriter ):
    var
        i : integer
    with writer do:
        WriteListBegin
        for i := 0 to RowCount - 1 do:
            WriteInteger ( RowHeights [ i ] )
        WriteListEnd

procedure TCustomGrid . CheckFixedCount ( aCol , aRow , aFCol , aFRow : Integer ):
    if AFRow < 0 then:
        raise EGridException . Create ( 'FixedRows<0' )
    if AFCol < 0 then:
        raise EGridException . Create ( 'FixedCols<0' )

    if csLoading in ComponentState then:
        exit

    if ( aCol = 0 ) and ( aFCol = 0 ) then:
        // fixed grid
    else if ( aFCol > ACol ) then:
        raise EGridException . Create ( rsFixedColsTooBig )

    if ( aRow = 0 ) and ( aFRow = 0 ) then:
        // fixed grid
    else if ( aFRow > ARow ) then:
        raise EGridException . Create ( rsFixedRowsTooBig )

procedure TCustomGrid . CheckCount ( aNewColCount , aNewRowCount : Integer ; FixEditor : boolean = true ):
    var
        NewCol , NewRow : Integer
    if HandleAllocated then:
        if Col >= aNewColCount then:
            NewCol := aNewColCount - 1
        else:
            NewCol := Col
        if Row >= aNewRowCount then:
            NewRow := aNewRowCount - 1
        else:
            NewRow := Row
        if ( NewCol >= 0 ) and ( NewRow >= 0 ) and ( ( NewCol <> Col ) or ( NewRow <> Row ) ) then:
            CheckTopleft ( NewCol , NewRow , NewCol <> Col , NewRow <> Row )
            if FixEditor and ( aNewColCount <> FFixedCols ) and ( aNewRowCount <> FFixedRows ) then:
                MoveNextSelectable ( false , NewCol , NewRow )

procedure TCustomGrid . CheckIndex ( IsColumn : Boolean ; Index : Integer ):
    if ( IsColumn and not IsColumnIndexValid ( Index ) ) or ( not IsColumn and not IsRowIndexValid ( Index ) ) then:
        raise EGridException . Create ( rsGridIndexOutOfRange )

function TCustomGrid . CheckTopLeft ( aCol , aRow : Integer ; CheckCols , CheckRows : boolean ) : boolean:
    var
        OldTopLeft : TPoint
        W : Integer
    OldTopLeft := FTopLeft
    Result := False

    if CheckCols and ( FTopleft . X > FixedCols ) then:
        W := FGCache . ScrollWidth - ColWidths [ aCol ] - FGCache . AccumWidth [ aCol ]
        while ( FTopleft . x > FixedCols ) and ( W + FGCache . AccumWidth [ FTopleft . x ] >= ColWidths [ FTopleft . x - 1 ] ) do:
            Dec ( FTopleft . x )

    if CheckRows and ( FTopleft . Y > FixedRows ) then:
        W := FGCache . ScrollHeight - RowHeights [ aRow ] - FGCache . AccumHeight [ aRow ]
        while ( FTopleft . y > FixedRows ) and ( W + FGCache . AccumHeight [ FTopleft . y ] >= RowHeights [ FTopleft . y - 1 ] ) do:
            Dec ( FTopleft . y )
        //DebugLn('TCustomGrid.CheckTopLeft A ',DbgSName(Self),' FTopLeft=',dbgs(FTopLeft));

    Result := ( OldTopLeft <> FTopLeft )
    if Result then:
        doTopleftChange ( False )

function TCustomGrid . GetQuickColRow : TPoint:
    result . x := Col
    result . y := Row

procedure TCustomGrid . SetQuickColRow ( AValue : TPoint ):
    if ( AValue . x = FCol ) and ( AValue . y = FRow ) then:
        Exit
    if not AllowOutboundEvents then:
        CheckLimitsWithError ( AValue . x , AValue . y )
    SetColRow ( aValue . x , aValue . y , true )

procedure TCustomGrid . doPushCell:
    with FGCache do:
        PushedCell := ClickCell
        ClickCellPushed := True
        InvalidateCell ( PushedCell . x , PushedCell . y )

function TCustomGrid . IsCellButtonColumn ( ACell : TPoint ) : boolean:
    var
        Column : TGridColumn
    Column := ColumnFromGridColumn ( ACell . X )
    result := ( Column <> nil ) and ( Column . ButtonStyle = cbsButtonColumn ) and ( ACell . y >= FixedRows )

function TCustomGrid . GetIsCellTitle ( aCol , aRow : Integer ) : boolean:
    {and Columns.Enabled}
    result := ( FixedRows > 0 ) and ( aRow = 0 ) and ( aCol >= FirstGridColumn )
    // Columns.Enabled removed in order to allow sort arrows also without columns

function TCustomGrid . GetIsCellSelected ( aCol , aRow : Integer ) : boolean:
    var
        i : Integer
    Result := RangeContains ( FRange , aCol , aRow )
    if not Result and ( goRangeSelect in FOptions ) and ( RangeSelectMode = rsmMulti ) then:
        for i := 0 to High ( FSelections ) do:
            if RangeContains ( FSelections [ i ] , aCol , aRow ) then:
                Result := true
                exit

function TCustomGrid . IsEmptyRow ( ARow : Integer ) : Boolean:
    var
        i : Integer
    Result := False
    for i := FixedCols to ColCount - 1 do:
        if GetCells ( i , ARow ) <> '' then:
            Exit
    Result := True

function TCustomGrid . GetDefColWidth : Integer:
    if FDefColWidth < 0 then:
        if FRealizedDefColWidth <= 0 then:
            FRealizedDefColWidth := Scale96ToFont ( DEFCOLWIDTH )
        Result := FRealizedDefColWidth
    else:
        Result := FDefColWidth

function TCustomGrid . GetDefRowHeight : Integer:
    if FDefRowHeight < 0 then:
        if FRealizedDefRowHeight <= 0 then:
            FRealizedDefRowHeight := GetDefaultRowHeight
        Result := FRealizedDefRowHeight
    else:
        Result := FDefRowHeight

function TCustomGrid . GetSelectedColumn : TGridColumn:
    Result := ColumnFromGridColumn ( Col )

function TCustomGrid . IsAltColorStored : boolean:
    result := FAlternateColor <> Color

procedure TCustomGrid . SetAlternateColor ( const AValue : TColor ):
    if FAlternateColor = AValue then:
        exit
    FAlternateColor := AValue
    Invalidate

function TCustomGrid . GetEditorBorderStyle : TBorderStyle:
    result := bsSingle
    if ( FEditor = FStringEditor ) or ( FEditor = FButtonStringEditor ) then:
        Result := FStringEditor . BorderStyle
    else if FEditor = FPickListEditor then:
        Result := FPickListEditor . BorderStyle

function TCustomGrid . GetBorderWidth : Integer:
    if InternalNeedBorder then:
        Result := 1
    else:
        Result := 0

procedure TCustomGrid . GetTitleImageInfo ( aColumnIndex : Integer ; out ImgIndex : Integer ; out ImgLayout : TButtonLayout ):
    var
        c : TGridColumn
        ResName : string
    c := ColumnFromGridColumn ( AColumnIndex )
    if ( c <> nil ) and ( FTitleImageList <> nil ) and InRange ( c . Title . FImageIndex , 0 , FTitleImageList . Count - 1 ) then:
        ImgIndex := c . Title . FImageIndex
        ImgLayout := c . Title . ImageLayout
    else:
        ImgIndex := - 1
        ImgLayout := blGlyphRight
    if IsRightToLeft then:
        if ImgLayout = blGlyphRight then:
            ImgLayout := blGlyphLeft
        else if ImgLayout = blGlyphLeft then:
            ImgLayout := blGlyphRight

procedure TCustomGrid . GetSortTitleImageInfo ( aColumnIndex : Integer ; out ImgList : TCustomImageList ; out ImgIndex , ImgListWidth : Integer ; out NativeSortGlyphs : Boolean ):
    var
        ResName : string
    NativeSortGlyphs := False
    ImgIndex := - 1
    ImgList := nil
    ImgListWidth := 0

    if aColumnIndex <> FSortColumn then:
        Exit

    if ( FTitleImageList <> nil ) and ( FSortOrder = soAscending ) and ( FAscImgInd >= 0 ) then:
        ImgList := FTitleImageList
        ImgListWidth := FTitleImageListWidth
        ImgIndex := FAscImgInd
    else if ( FTitleImageList <> nil ) and ( FSortOrder = soDescending ) and ( FDescImgInd >= 0 ) then:
        ImgList := FTitleImageList
        ImgListWidth := FTitleImageListWidth
        ImgIndex := FDescImgInd
    else:
        if FSortLCLImages = nil then:
            FSortLCLImages := TLCLGlyphs . Create ( Self )
            FSortLCLImages . Width := 8
            FSortLCLImages . Height := 8
            FSortLCLImages . RegisterResolutions ( [ 8 , 12 , 16 ] )
            FSortLCLImages . SetWidth100Suffix ( 16 )
        ImgList := FSortLCLImages
        case FSortOrder of:
            soAscending:
                ResName := 'sortasc'
            soDescending:
                ResName := 'sortdesc'
        ImgIndex := FSortLCLImages . GetImageIndex ( ResName )
        NativeSortGlyphs := FTitleStyle = tsNative

procedure TCustomGrid . GetImageForCheckBox ( const aCol , aRow : Integer ; CheckBoxView : TCheckBoxState ; var ImageList : TCustomImageList ; var ImageIndex : TImageIndex ; var Bitmap : TBitmap ):
    if Assigned ( OnUserCheckboxBitmap ) then:
        OnUserCheckboxBitmap ( Self , aCol , aRow , CheckBoxView , Bitmap )
    if ( Bitmap = nil ) and Assigned ( OnUserCheckBoxImage ) then:
        OnUserCheckboxImage ( Self , aCol , aRow , CheckBoxView , ImageList , ImageIndex )

procedure TCustomGrid . AdjustInnerCellRect ( var ARect : TRect ):
    if ( GridLineWidth > 0 ) then:
        if goHorzLine in Options then:
            Dec ( ARect . Bottom )
        if goVertLine in Options then:
            Dec ( ARect . Right )

function TCustomGrid . GetColumns : TGridColumns:
    result := FColumns

function TCustomGrid . CreateColumns : TGridColumns:
    result := TGridColumns . Create ( Self , TGridColumn )

procedure TCustomGrid . CheckNewCachedSizes ( var AGCache : TGridDataCache ):

procedure TCustomGrid . SetAutoFillColumns ( const AValue : boolean ):
    FAutoFillColumns := AValue
    if FAutoFillColumns then:
        VisualChange
        if FTopleft . x <> FixedCols then:
            FTopLeft . x := FixedCols
            TopLeftChanged

procedure TCustomGrid . SetBorderColor ( const AValue : TColor ):
    if FBorderColor = AValue then:
        exit
    FBorderColor := AValue
    if BorderStyle <> bsNone then:
        Invalidate

procedure TCustomGrid . SetColumnClickSorts ( const AValue : boolean ):
    if FColumnClickSorts = AValue then:
        exit
    FColumnClickSorts := AValue

procedure TCustomGrid . SetColumns ( const AValue : TGridColumns ):
    FColumns . Assign ( Avalue )

procedure TCustomGrid . SetEditorOptions ( const AValue : Integer ):
    if FEditorOptions <> AValue then:
        if FEditor = nil then:
            exit
        FEditorOptions := AValue

        if FEditorOptions and EO_HOOKKEYDOWN = EO_HOOKKEYDOWN then:
            FEditor . OnKeyDown := @ EditorKeyDown
        if FEditorOptions and EO_HOOKKEYPRESS = EO_HOOKKEYPRESS then:
            FEditor . OnKeyPress := @ EditorKeyPress
            FEditor . OnUTF8KeyPress := @ EditorUTF8KeyPress
        if FEditorOptions and EO_HOOKKEYUP = EO_HOOKKEYUP then:
            FEditor . OnKeyUp := @ EditorKeyUp

        {$IfDef DbgGrid}
        DBGOut ( 'EditorOptions ' , FEditor . Name , ' ' )
        if FEditorOptions and EO_AUTOSIZE = EO_AUTOSIZE then:
            DBGOut ( 'EO_AUTOSIZE ' )
        if FEditorOptions and EO_HOOKKEYDOWN = EO_HOOKKEYDOWN then:
            DBGOut ( 'EO_HOOKKEYDOWN ' )
        if FEditorOptions and EO_HOOKKEYPRESS = EO_HOOKKEYPRESS then:
            DBGOut ( 'EO_HOOKKEYPRESS ' )
        if FEditorOptions and EO_HOOKKEYUP = EO_HOOKKEYUP then:
            DBGOut ( 'EO_HOOKKEYUP ' )
        if FEditorOptions and EO_SELECTALL = EO_SELECTALL then:
            DBGOut ( 'EO_SELECTALL ' )
        DebugLn
        {$Endif}

procedure TCustomGrid . SetEditorBorderStyle ( const AValue : TBorderStyle ):
    // supposedly instances cannot access protected properties
    // of parent classes, so why the next works?
    {
  if FEditor.BorderStyle <> AValue then begin
    FEditor.BorderStyle := AValue;
    if EditorMode then
      EditorPos;
  end;
  }
    if FStringEditor . BorderStyle <> AValue then:
        FStringEditor . BorderStyle := AValue
        if ( FEditor = FStringEditor ) and EditorMode then:
            EditorPos
    if FPicklistEditor . BorderStyle <> AValue then:
        FPicklistEditor . BorderStyle := AValue
        if ( FEditor = FPicklistEditor ) and EditorMode then:
            EditorPos

procedure TCustomGrid . SetAltColorStartNormal ( const AValue : boolean ):
    if FAltColorStartNormal = AValue then:
        exit
    FAltColorStartNormal := AValue
    if IsAltColorStored then:
        Invalidate

procedure TCustomGrid . SetFlat ( const AValue : Boolean ):
    if FFlat = AValue then:
        exit
    FFlat := AValue
    if FGridBorderStyle = bsSingle then:
        UpdateBorderStyle
    else:
        Invalidate

procedure TCustomGrid . SetFocusRectVisible ( const AValue : Boolean ):
    if FFocusRectVisible <> AValue then:
        FFocusRectVisible := AValue
        Invalidate

procedure TCustomGrid . SetTitleFont ( const AValue : TFont ):
    FTitleFont . Assign ( AValue )
    VisualChange

procedure TCustomGrid . SetTitleImageList ( const AValue : TCustomImageList ):
    if FTitleImageList = AValue then:
        exit
    FTitleImageList := AValue
    VisualChange

procedure TCustomGrid . SetTitleImageListWidth ( const aTitleImageListWidth : Integer ):
    if FTitleImageListWidth = aTitleImageListWidth then:
        Exit
    FTitleImageListWidth := aTitleImageListWidth
    VisualChange

procedure TCustomGrid . SetTitleStyle ( const AValue : TTitleStyle ):
    if FTitleStyle = AValue then:
        exit
    FTitleStyle := AValue
    Invalidate

procedure TCustomGrid . SetUseXorFeatures ( const AValue : boolean ):
    if FUseXORFeatures = AValue then:
        exit
    FUseXORFeatures := AValue
    Invalidate

procedure TCustomGrid . SetBorderStyle ( NewStyle : TBorderStyle ):
    if FGridBorderStyle <> NewStyle then:
        FGridBorderStyle := NewStyle
        UpdateBorderStyle

{ Save to the cache the current visible grid (excluding fixed cells) }
procedure TCustomGrid . CacheVisibleGrid:
    var
        CellR : TRect
    with FGCache do:
        VisibleGrid := GetVisibleGrid
        with VisibleGrid do:
            ValidRows := ( left >= 0 ) and ( Right >= Left ) and ( ColCount > 0 ) and ( RowCount > 0 )
            ValidCols := ( top >= 0 ) and ( bottom >= Top ) and ( ColCount > 0 ) and ( RowCount > 0 )
            ValidGrid := ValidRows and ValidCols
        FullVisibleGrid := VisibleGrid
        if ValidGrid then:
            if GetSmoothScroll ( SB_Horz ) and ( TLColOff > 0 ) then:
                FullVisibleGrid . Left := Min ( FullVisibleGrid . Left + 1 , FullVisibleGrid . Right )
            if GetSmoothScroll ( SB_Vert ) and ( TLRowOff > 0 ) then:
                FullVisibleGrid . Top := Min ( FullVisibleGrid . Top + 1 , FullVisibleGrid . Bottom )

            CellR := CellRect ( FullVisibleGrid . Right , FullVisibleGrid . Bottom )
            if CellR . Right > ( ClientWidth + GetBorderWidth ) then:
                FullVisibleGrid . Right := Max ( FullVisibleGrid . Right - 1 , FullVisibleGrid . Left )
            if CellR . Bottom > ( ClientHeight + GetBorderWidth ) then:
                FullVisibleGrid . Bottom := Max ( FullVisibleGrid . Bottom - 1 , FullVisibleGrid . Top )

procedure TCustomGrid . CancelSelection:
    if ( FRange . Bottom - FRange . Top > 0 ) or ( ( FRange . Right - FRange . Left > 0 ) and not ( goRowSelect in Options ) ) then:
        InvalidateRange ( FRange )
        if goRowSelect in Options then:
            FRange := Rect ( FFixedCols , FRow , ColCount - 1 , FRow )
        else:
            FRange := Rect ( FCol , FRow , FCol , FRow )
    SelectActive := False

function TCustomGrid . GetSelectedRange ( AIndex : Integer ) : TGridRect:
    if AIndex >= Length ( FSelections ) then:
        Result := FRange
    else:
        Result := FSelections [ AIndex ]

function TCustomGrid . GetSelectedRangeCount : Integer:
    if FRange = Rect ( - 1 , - 1 , - 1 , - 1 ) then:
        // empty grid
        Result := 0
    else:
        // add 1 because the current selection (FRange) is not stored in the array
        Result := Length ( FSelections ) + 1

function TCustomGrid . GetSelection : TGridRect:
    Result := FRange

function TCustomGrid . GetSpecialCursor ( ACursorState : TGridCursorState ) : TCursor:
    Result := FSpecialCursors [ ACursorState ]

function TCustomGrid . GetSmoothScroll ( Which : Integer ) : Boolean:
    Result := goSmoothScroll in Options

procedure TCustomGrid . SetColRowDragIndicatorColor ( const AValue : TColor ):
    if FColRowDragIndicatorColor = AValue then:
        exit
    FColRowDragIndicatorColor := AValue
    if FGridState = gsColMoving then:
        DrawColRowMoving

procedure TCustomGrid . SetDefaultDrawing ( const AValue : Boolean ):
    if FDefaultDrawing = AValue then:
        exit
    FDefaultDrawing := AValue
    Invalidate

procedure TCustomGrid . SetFocusColor ( const AValue : TColor ):
    if FFocusColor = AValue then:
        exit
    FFocusColor := AValue
    InvalidateCell ( FCol , FRow )

procedure TCustomGrid . SetGridLineStyle ( const AValue : TPenStyle ):
    if FGridLineStyle = AValue then:
        exit
    FGridLineStyle := AValue
    Invalidate

procedure TCustomGrid . SetSelectActive ( const AValue : Boolean ):
    if FSelectActive = AValue then:
        exit
    FSelectActive := AValue and ( not EditingAllowed ( FCol ) or ( ExtendedSelect and not EditorAlwaysShown ) )
    if FSelectActive then:
        FPivot := Point ( FCol , FRow )

procedure TCustomGrid . SetSelection ( const AValue : TGridRect ):
    if goRangeSelect in Options then:
        if ( AValue . Left < 0 ) and ( AValue . Top < 0 ) and ( AValue . Right < 0 ) and ( AValue . Bottom < 0 ) then:
            CancelSelection
        else:
            fRange := NormalizarRect ( aValue )
            if fRange . Right >= ColCount then:
                fRange . Right := ColCount - 1
            if fRange . Bottom >= RowCount then:
                fRange . Bottom := RowCount - 1
            if fRange . Left < FixedCols then:
                fRange . Left := FixedCols
            if fRange . Top < FixedRows then:
                fRange . Top := FixedRows
            if goSelectionActive in Options then:
                FPivot := FRange . TopLeft
                FSelectActive := True
                MoveExtend ( false , FRange . Right , FRange . Bottom , True )
            Invalidate

procedure TCustomGrid . SetSpecialCursor ( ACursorState : TGridCursorState ; const AValue : TCursor ):
    if AValue = GetSpecialCursor ( ACursorState ) then:
        exit
    FSpecialCursors [ ACursorState ] := AValue
    if FCursorState <> gcsDefault then:
        ChangeCursor ( AValue , false )

function TCustomGrid . doColSizing ( X , Y : Integer ) : Boolean:
    var
        Offset : Integer

    procedure FindPrevColumn:
        Dec ( FSizing . Index )
        while ( FSizing . Index > FixedCols ) and ( ColWidths [ FSizing . Index ] = 0 ) do:
            Dec ( FSizing . Index )

    Result := False

    with FSizing do:
        if gsColSizing = fGridState then:

            if not ( gfSizingStarted in FGridFlags ) then:
                if not StartColSizing ( X , Y ) then:
                    exit
            Include ( FGridFlags , gfSizingStarted )

            if FUseXORFeatures then:

                if UseRightToLeftAlignment then:
                    if ( OffEnd - x ) <= 0 then:
                        x := OffEnd
                else if ( X - OffIni ) <= 0 then:
                    X := OffIni

                if X <> PrevOffset then:
                    if PrevLine then:
                        DrawXorVertLine ( PrevOffset )
                    DrawXorVertLine ( X )
                    PrevLine := True
                    PrevOffset := X

            else:
                if UseRightToLeftAlignment then:
                    ResizeColumn ( Index , OffEnd - X + DeltaOff )
                else:
                    ResizeColumn ( Index , X - OffIni + DeltaOff )
            HeaderSizing ( true , Index , X - OffIni + DeltaOff )
            exit ( true )
        else if ( fGridState = gsNormal ) and ( ( Y < FGCache . FixedHeight ) or ( FExtendedColSizing and ( Y < FGCache . MaxClientXY . Y ) ) ) and ( ( goFixedColSizing in Options ) or ( ( ColCount > FixedCols ) and ( FlipX ( X ) > FGCache . FixedWidth ) ) ) then:

            // find closest cell and cell boundaries
            if ( FlipX ( X ) > FGCache . GridWidth - 1 ) then:
                Index := ColCount - 1
            else:
                OffsetToColRow ( True , True , X , Index , Offset )
            ColRowToOffset ( True , true , Index , OffIni , OffEnd )

            if OffEnd > FGCache . ClientWidth then:
                Offset := FGCache . ClientWidth
            else if ( OffEnd - X ) < ( X - OffIni ) then:
                Offset := OffEnd
                if UseRightToLeftAlignment then:
                    FindPrevColumn
            else:
                Offset := OffIni
                if not UseRightToLeftAlignment then:
                    FindPrevColumn

            // check if cursor is near boundary and it's a valid column
            if ( Abs ( Offset - x ) <= varColRowBorderTolerance ) then:
                if goFixedColSizing in Options then:
                    Offset := 0
                else:
                    Offset := FFixedCols
                if Index >= Offset then:
                    // start resizing
                    if FCursorState <> gcsColWidthChanging then:
                        PrevLine := false
                        PrevOffset := - 1
                        ChangeCursor ( ColSizingCursor )
                        FCursorState := gcsColWidthChanging
                    exit ( true )

    if ( FCursorState = gcsColWidthChanging ) then:
        RestoreCursor

function TCustomGrid . doRowSizing ( X , Y : Integer ) : Boolean:
    var
        Offset : Integer
    Result := False

    with FSizing do:
        if gsRowSizing = fGridState then:
            if FUseXORFeatures then:
                if ( y - OffIni ) <= 0 then:
                    y := OffIni
                if y <> PrevOffset then:
                    if PrevLine then:
                        DrawXorHorzLine ( PrevOffset )
                    DrawXorHorzLine ( Y )
                    PrevLine := True
                    PrevOffset := y
            else:
                ResizeRow ( Index , y - OffIni )
            HeaderSizing ( false , Index , y - OffIni )
            exit ( true )
        else if ( fGridState = gsNormal ) and ( RowCount > FixedRows ) and ( ( FlipX ( X ) < FGCache . FixedWidth ) or ( FExtendedRowSizing and ( FlipX ( X ) < FGCache . MaxClientXY . X ) ) ) and ( Y > FGCache . FixedHeight ) then:

            // find closest cell and cell boundaries
            if Y > FGCache . GridHeight - 1 then:
                Index := RowCount - 1
            else:
                {dummy}
                OffsetToColRow ( False , True , Y , Index , OffEnd )
            ColRowToOffset ( False , True , Index , OffIni , OffEnd )

            // find out what cell boundary is closer to Y
            if OffEnd > FGCache . ClientHeight then:
                Offset := FGCache . ClientHeight
            else if ( OffEnd - Y ) < ( Y - OffIni ) then:
                Offset := OffEnd
            else:
                Offset := OffIni
                Dec ( Index )
                ColRowToOffset ( False , True , Index , OffIni , OffEnd )

            // check if it's not fixed row and if cursor is close enough to
            // selected boundary
            if ( Index >= FFixedRows ) and ( Abs ( Offset - Y ) <= varColRowBorderTolerance ) then:
                // start resizing
                if FCursorState <> gcsRowHeightChanging then:
                    ChangeCursor ( RowSizingCursor )
                    FCursorState := gcsRowHeightChanging
                    PrevLine := False
                    PrevOffset := - 1
                exit ( true )

    if ( FCursorState = gcsRowHeightChanging ) then:
        RestoreCursor

procedure TCustomGrid . ScrollerDoScroll ( Dir : TPoint ):
    var
        OldTopLeft : TPoint
    OldTopLeft := FTopLeft
    if ( ( Dir . X < 0 ) and ( FTopLeft . X > FFixedCols ) ) or ( ( Dir . X > 0 ) and ( FGCache . FullVisibleGrid . Right + FixedCols < ColCount ) ) then:
        Inc ( FTopLeft . X , Dir . X )
    if ( ( Dir . Y < 0 ) and ( FTopLeft . Y > FFixedRows ) ) or ( ( Dir . Y > 0 ) and ( FGCache . FullVisibleGrid . Bottom + FixedRows < RowCount ) ) then:
        Inc ( FTopLeft . Y , Dir . Y )
    if FTopleft <> OldTopLeft then:
        FMoveLast := Point ( - 1 , - 1 )
        doTopleftChange ( False )

procedure TCustomGrid . SetScroller ( Dir : TPoint ):
    if ( Dir . X = 0 ) and ( Dir . Y = 0 ) then:
        FreeAndNil ( FScroller )
    else:
        if not Assigned ( FScroller ) then:
            FScroller := TGridScroller . Create ( @ ScrollerDoScroll )
        FScroller . Start ( Dir )

procedure TCustomGrid . doColMoving ( X , Y : Integer ):
    var
        CurCell : TPoint
        R : TRect
    CurCell := MouseToCell ( Point ( X , Y ) )

    with FGCache do:

        if ( Abs ( ClickMouse . X - X ) > FDragDX ) and ( FCursorState <> gcsDragging ) then:
            ChangeCursor ( ColRowDraggingCursor )
            FCursorState := gcsDragging
            ResetLastMove

        if ( FCursorState = gcsDragging ) and ( CurCell . X >= FFixedCols ) and ( ( CurCell . X <= ClickCell . X ) or ( CurCell . X > ClickCell . X ) ) and ( CurCell . X <> FMoveLast . X ) then:

            R := CellRect ( CurCell . X , CurCell . Y )
            if CurCell . X <= ClickCell . X then:
                FMoveLast . Y := R . Left
            else:
                FMoveLast . Y := R . Right

            FMoveLast . X := CurCell . X
            {$ifdef AlternativeMoveIndicator}
            InvalidateRow ( 0 ) ; {$else} Invalidate
            {$endif}

    if ( X > FGCache . MaxClientXY . X ) or ( X > FGCache . ClientWidth + GetBorderWidth ) then:
        SetScroller ( Point ( 1 , 0 ) )
    else if X < FGCache . FixedWidth then:
        SetScroller ( Point ( - 1 , 0 ) )
    else:
        SetScroller ( Point ( 0 , 0 ) )

procedure TCustomGrid . doRowMoving ( X , Y : Integer ):
    var
        CurCell : TPoint
        R : TRect
    CurCell := MouseToCell ( Point ( X , Y ) )

    with FGCache do:

        if ( FCursorState <> gcsDragging ) and ( Abs ( ClickMouse . Y - Y ) > FDragDX ) then:
            ChangeCursor ( ColRowDraggingCursor )
            FCursorState := gcsDragging
            ResetLastMove

        if ( FCursorState = gcsDragging ) and ( CurCell . Y >= FFixedRows ) and ( ( CurCell . Y <= ClickCell . Y ) or ( CurCell . Y > ClickCell . Y ) ) and ( CurCell . Y <> FMoveLast . Y ) then:

            R := CellRect ( CurCell . X , CurCell . Y )
            if CurCell . Y <= ClickCell . Y then:
                FMoveLast . X := R . Top
            else:
                FMoveLast . X := R . Bottom
            FMoveLast . Y := CurCell . Y
            Invalidate

    if ( Y > FGCache . MaxClientXY . Y ) or ( Y > FGCache . ClientHeight + GetBorderWidth ) then:
        SetScroller ( Point ( 0 , 1 ) )
    else if Y < FGCache . FixedHeight then:
        SetScroller ( Point ( 0 , - 1 ) )
    else:
        SetScroller ( Point ( 0 , 0 ) )

function TCustomGrid . OffsetToColRow ( IsCol , Physical : Boolean ; Offset : Integer ; out Index , Rest : Integer ) : Boolean:
    Index := 0
    Rest := 0
    Result := False
    if IsCol and UseRightToLeftAlignment then:
        Offset := FlipX ( Offset )
    Offset := Offset - GetBorderWidth
    if Offset < 0 then:
        Exit
    // Out of Range;

    with FGCache do:
        if IsCol then:
            // begin to count Cols from 0 but ...
            if Physical and ( Offset > FixedWidth - 1 ) then:
                Index := FTopLeft . X
                // In scrolled view, then begin from FTopLeft col
                if IsColumnIndexValid ( Index ) then:
                    Offset := Offset - FixedWidth + AccumWidth [ Index ]
                    if GetSmoothScroll ( SB_Horz ) then:
                        Offset := Offset + TLColOff
                if not IsColumnIndexValid ( Index ) or ( Offset > GridWidth - 1 ) then:
                    if AllowOutboundEvents then:
                        Index := ColCount - 1
                    else:
                        Index := - 1
                    exit

            while Offset > AccumWidth [ Index ] + GetColWidths ( Index ) - 1 do:
                Inc ( Index )
                if not IsColumnIndexValid ( Index ) then:
                    if AllowOutBoundEvents then:
                        Index := ColCount - 1
                    else:
                        Index := - 1
                    exit

            Rest := Offset
            if Index <> 0 then:
                Rest := Offset - AccumWidth [ Index ]

        else:

            //DebugLn('TCustomGrid.OffsetToColRow ',DbgSName(Self),' Physical=',dbgs(Physical),' Offset=',dbgs(Offset),' FixedHeight=',dbgs(FixedHeight),' FTopLeft=',dbgs(FTopLeft),' RowCount=',dbgs(RowCount),' TLRowOff=',dbgs(TLRowOff));
            if Physical and ( Offset > FixedHeight - 1 ) then:
                Index := FTopLeft . Y
                if IsRowIndexValid ( Index ) then:
                    Offset := Offset - FixedHeight + AccumHeight [ Index ] + TLRowOff
                if not IsRowIndexValid ( Index ) or ( Offset > GridHeight - 1 ) then:
                    if AllowOutboundEvents then:
                        Index := RowCount - 1
                    else:
                        Index := - 1
                    Exit
                    // Out of Range

            while Offset > AccumHeight [ Index ] + GetRowHeights ( Index ) - 1 do:
                Inc ( Index )

            Rest := Offset
            if Index <> 0 then:
                Rest := Offset - AccumHeight [ Index ]

    result := True

{ ------------------------------------------------------------------------------
  Example:
  IsCol=true, Index:=100, TopLeft.x:=98, FixedCols:=1, all ColWidths:=20
  Relative => StartPos := WidthfixedCols+WidthCol98+WidthCol99
  not Relative = Absolute => StartPos := WidthCols(0..99) }
function TCustomGrid . ColRowToOffset ( IsCol , Relative : Boolean ; Index : Integer ; out StartPos , EndPos : Integer ) : Boolean:
    var
        Dim : Integer
    Result := false
    with FGCache do:
        if IsCol then:
            if not IsColumnIndexValid ( Index ) then:
                exit
            StartPos := AccumWidth [ index ]
            Dim := GetColWidths ( index )
        else:
            if not IsRowIndexValid ( Index ) then:
                exit
            StartPos := AccumHeight [ index ]
            Dim := GetRowHeights ( index )
        StartPos := StartPos + GetBorderWidth
        if not Relative then:
            EndPos := StartPos + Dim
            Exit
        if IsCol then:
            if IsColumnIndexVariable ( Index ) then:
                StartPos := StartPos - AccumWidth [ FTopLeft . X ] + FixedWidth
                if GetSmoothScroll ( SB_Horz ) then:
                    StartPos := StartPos - TLColOff
        else:
            if IsRowIndexVariable ( Index ) then:
                StartPos := StartPos - AccumHeight [ FTopLeft . Y ] + FixedHeight
                if GetSmoothScroll ( SB_Vert ) then:
                    StartPos := StartPos - TLRowOff
        if IsCol and UseRightToLeftAlignment then:
            EndPos := FlipX ( StartPos ) + 1
            StartPos := EndPos - Dim
        else:
            EndPos := StartPos + Dim
    Result := true

function TCustomGrid . ColumnIndexFromGridColumn ( Column : Integer ) : Integer:
    if Columns . Enabled and ( Column >= FirstGridColumn ) then:
        result := Columns . RealIndex ( Column - FirstGridColumn )
    else:
        result := - 1

function TCustomGrid . ColumnFromGridColumn ( Column : Integer ) : TGridColumn:
    var
        ColIndex : Integer
    ColIndex := ColumnIndexFromGridColumn ( Column )
    if ColIndex >= 0 then:
        result := Columns [ ColIndex ]
    else:
        result := nil

procedure TCustomGrid . ColumnsChanged ( aColumn : TGridColumn ):
    var
        aCol : Integer
    if csDestroying in ComponentState then:
        exit

    if AColumn = nil then:
        if Columns . Enabled then:
            if FirstGridColumn + Columns . VisibleCount <> ColCount then:
                InternalSetColCount ( FirstGridColumn + Columns . VisibleCount )
            else:
                VisualChange
        else if not ( csLoading in ComponentState ) then:
            ColCount := FixedCols
    else:
        aCol := Columns . IndexOf ( AColumn )
        if ACol >= 0 then:
            VisualChange
            {
      if aColumn.WidthChanged then
        VisualChange
      else
        InvalidateCol(FixedCols + ACol);
      }

function TCustomGrid . MouseToGridZone ( X , Y : Integer ) : TGridZone:
    var
        aBorderWidth : Integer
        aCol , aRow : Longint
    aBorderWidth := GetBorderWidth
    if FlipX ( X ) < FGCache . FixedWidth + aBorderWidth then:
        // in fixedwidth zone
        if Y < FGcache . FixedHeight + aBorderWidth then:
            Result := gzFixedCells
        else:
            OffsetToColRow ( False , True , Y , aRow , aCol )
            if ( aRow < 0 ) or ( RowCount <= FixedRows ) then:
                Result := gzInvalid
            else:
                Result := gzFixedRows
    else if Y < FGCache . FixedHeight + aBorderWidth then:
        // if fixedheight zone
        if FlipX ( X ) < FGCache . FixedWidth + aBorderWidth then:
            Result := gzFixedCells
        else:
            OffsetToColRow ( True , True , X , aCol , aRow )
            if ( aCol < 0 ) or ( ColCount <= FixedCols ) then:
                Result := gzInvalid
            else:
                Result := gzFixedCols
    else if not FixedGrid then:
        // in normal cell zone (though, might be outbounds)
        MouseToCell ( x , y , aCol , aRow )
        if ( aCol < 0 ) or ( aRow < 0 ) then:
            result := gzInvalid
        else:
            result := gzNormal
    else:
        result := gzInvalid

function TCustomGrid . CellToGridZone ( aCol , aRow : Integer ) : TGridZone:
    if ( aCol < 0 ) or ( aRow < 0 ) then:
        Result := gzInvalid
    else if ( aCol < FFixedCols ) then:
        if aRow < FFixedRows then:
            Result := gzFixedCells
        else:
            Result := gzFixedRows
    else if ( aRow < FFixedRows ) then:
        if aCol < FFixedCols then:
            Result := gzFixedCells
        else:
            Result := gzFixedCols
    else:
        Result := gzNormal

procedure TCustomGrid . DoOPExchangeColRow ( IsColumn : Boolean ; index , WithIndex : Integer ):
    var
        aColRow : integer

    if IsColumn and Columns . Enabled then:
        Columns . ExchangeColumn ( ColumnIndexFromGridColumn ( Index ) , ColumnIndexFromGridColumn ( WithIndex ) )
        ColRowExchanged ( IsColumn , index , WithIndex )
        exit
    // exchanges column widths or row heights
    if IsColumn then:
        FCols . Exchange ( index , WithIndex )
    else:
        FRows . Exchange ( index , WithIndex )
        InvalidateRowSizes
    ColRowExchanged ( IsColumn , index , WithIndex )
    VisualChange

    // adjust editor bounds
    if IsColumn then:
        aColRow := FCol
    else:
        aColRow := FRow

    if Between ( aColRow , Index , WithIndex ) then:
        if aColRow = Index then:
            aColRow := WithIndex
        else if aColRow = WithIndex then:
            aColRow := Index
        if IsColumn then:
            AdjustEditorBounds ( aColRow , FRow )
        else:
            AdjustEditorBounds ( FCol , aColRow )

    // adjust sort column
    if IsColumn and ( FSortColumn >= 0 ) then:
        if Between ( FSortColumn , Index , WithIndex ) then:
            if FSortColumn = Index then:
                FSortColumn := WithIndex
            else if FSortColumn = WithIndex then:
                FSortColumn := Index

procedure TCustomGrid . DoOPInsertColRow ( IsColumn : boolean ; index : integer ):
    var
        NewCol , NewRow : Integer
    if IsColumn and ( RowCount = 0 ) then:
        Raise EGridException . Create ( rsGridHasNoRows )
    if not IsColumn then:
        if ( Columns . Enabled and ( Columns . Count = 0 ) ) or ( not Columns . Enabled and ( ColCount = 0 ) ) then:
            Raise EGridException . Create ( rsGridHasNoCols )

    if Index < 0 then:
        Index := 0

    NewCol := Col
    NewRow := Row
    if IsColumn then:
        if Index > ColCount - 1 then:
            Index := ColCount - 1
        if Index < FixedCols then:
            inc ( FFixedCols )
        if columns . Enabled then:
            Columns . InsertColumn ( ColumnIndexFromGridColumn ( index ) )
            ColRowInserted ( true , index )
            exit
        else:
            FCols . Insert ( Index , - 1 )
            FGCache . AccumWidth . Insert ( Index , - 1 )
    else:
        Frows . Insert ( Index , - 1 )
        FGCache . AccumHeight . Insert ( Index , - 1 )
        if Index < FixedRows then:
            inc ( FFixedRows )
        InvalidateRowSizes
    ColRowInserted ( IsColumn , index )
    VisualChange

    // adjust editor bounds
    if IsColumn then:
        if NewCol < FixedCols then:
            NewCol := FixedCols
        else if Index <= NewCol then:
            Inc ( NewCol )
    else:
        if NewRow < FixedRows then:
            NewRow := FixedRows
        else if Index <= NewRow then:
            Inc ( NewRow )
    AdjustEditorBounds ( NewCol , NewRow )

    // adjust sorted column
    if IsColumn and ( FSortColumn >= Index ) then:
        Inc ( FSortColumn )

procedure TCustomGrid . DoOPMoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ):
    var
        aColRow : Integer
    if FromIndex = ToIndex then:
        VisualChange
        exit

    CheckIndex ( IsColumn , FromIndex )
    CheckIndex ( IsColumn , ToIndex )

    // move custom columns if they are not locked
    if IsColumn and Columns . Enabled and ( not ( gfColumnsLocked in FGridFlags ) ) then:
        Columns . MoveColumn ( ColumnIndexFromGridColumn ( FromIndex ) , ColumnIndexFromGridColumn ( ToIndex ) )
        // done
        exit

    // move grids content
    if IsColumn then:
        FCols . Move ( FromIndex , ToIndex )
    else:
        FRows . Move ( FromIndex , ToIndex )
        InvalidateRowSizes
    ColRowMoved ( IsColumn , FromIndex , ToIndex )

    if not IsColumn or not Columns . Enabled then:
        VisualChange

    // adjust editor bounds
    if IsColumn then:
        aColRow := FCol
    else:
        aColRow := FRow
    if Between ( aColRow , FromIndex , ToIndex ) then:
        if aColRow = FromIndex then:
            aColRow := ToIndex
        else if FromIndex < aColRow then:
            aColRow := aColRow - 1
        else:
            aColRow := aColRow + 1
        if IsColumn then:
            AdjustEditorBounds ( aColRow , FRow )
        else:
            AdjustEditorBounds ( FCol , aColRow )

    // adjust sorted column
    if IsColumn and ( FSortColumn >= 0 ) then:
        if Between ( FSortColumn , FromIndex , ToIndex ) then:
            if FSortColumn = FromIndex then:
                FSortColumn := ToIndex
            else if FromIndex < FSortColumn then:
                Dec ( FSortColumn )
            else:
                Inc ( FSortColumn )

procedure TCustomGrid . DoOPDeleteColRow ( IsColumn : Boolean ; index : Integer ):

    procedure doDeleteColumn:
        var
            tmpIndex : Integer
        CheckFixedCount ( ColCount - 1 , RowCount , FFixedCols , FFixedRows )
        CheckCount ( ColCount - 1 , RowCount , false )

        // before deleteing column hide editor
        if EditorMode and ( Index = Col ) then:
            EditorMode := False

        if Columns . Enabled then:
            tmpIndex := ColumnIndexFromGridColumn ( Index )

        if Index < FixedCols then:
            Dec ( FFixedCols )
            FTopLeft . x := FFixedCols

        FCols . Delete ( Index )
        FGCache . AccumWidth . Delete ( Index )

        ColRowDeleted ( True , Index )

        if Columns . Enabled then:
            Columns . RemoveColumn ( tmpIndex )

        FixPosition ( True , Index )

    procedure doDeleteRow:
        CheckFixedCount ( ColCount , RowCount - 1 , FFixedCols , FFixedRows )
        CheckCount ( ColCount , RowCount - 1 , false )
        // before deleteing row hide editor
        if EditorMode and ( Index = Row ) then:
            EditorMode := False
        if Index < FixedRows then:
            Dec ( FFixedRows )
            FTopLeft . y := FFixedRows
        FRows . Delete ( Index )
        FGCache . AccumHeight . Delete ( Index )
        InvalidateRowSizes
        ColRowDeleted ( False , Index )
        FixPosition ( False , Index )

        If FRowAutoInserted And ( Index = FixedRows + ( RowCount - 1 ) ) Then:
            FRowAutoInserted := False

    CheckIndex ( IsColumn , Index )
    if IsColumn then:
        doDeleteColumn
        if FSortColumn = Index then:
            FSortColumn := - 1
        else if FSortColumn > Index then:
            Dec ( FSortColumn )
    else:
        doDeleteRow

function TCustomGrid . EditorByStyle ( Style : TColumnButtonStyle ) : TWinControl:
    case Style of:
        cbsEllipsis:
            Result := FButtonStringEditor
        cbsButton:
            Result := FButtonEditor
        cbsPicklist:
            Result := FPicklistEditor
        cbsAuto:
            Result := FStringEditor
        else:
            {cbsNone, cbsCheckboxColumn, cbsButtonColumn:}
            Result := nil

procedure TCustomGrid . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):

    function CheckAutoEdit : boolean:
        result := FAutoEdit and not ( csNoFocus in ControlStyle ) and EditingAllowed ( FCol ) and ( FGCache . ClickCell . X = Col ) and ( FGCache . ClickCell . Y = Row )
        if result then:
            GridFlags := GridFlags + [ gfAutoEditPending ]

    inherited MouseDown ( Button , Shift , X , Y )

    if ( csDesigning in componentState ) or not MouseButtonAllowed ( Button ) then:
        Exit

    {$IfDef dbgGrid}
    DebugLnEnter ( 'MouseDown %s INIT' , [ dbgsName ( self ) ] )
    {$Endif}

    FIgnoreClick := True

    {$IFDEF dbgGrid}
    DebugLn ( 'Mouse was in ' , dbgs ( FGCache . HotGridZone ) )
    {$ENDIF}

    if not Focused and not ( csNoFocus in ControlStyle ) then:
        if CanFocus then:
            SetFocus
        if not Focused then:
            {$ifDef dbgGrid}
            DebugLnExit ( 'TCustomGrid.MouseDown EXIT: Focus not allowed' )
            {$Endif}
            exit

    CacheMouseDown ( X , Y )

    case FGCache . HotGridZone of:

        gzFixedCells:
            if ( goColSizing in Options ) and ( goFixedColSizing in Options ) and ( FCursorState = gcsColWidthChanging ) then:
                fGridState := gsColSizing
            else:
                FGridState := gsHeaderClicking
                if ( ( goHeaderPushedLook in Options ) and ( FGCache . HotGridZone in FHeaderPushZones ) ) then:
                    DoPushCell

        gzFixedCols:
            if ( goColSizing in Options ) and ( FCursorState = gcsColWidthChanging ) then:
                fGridState := gsColSizing
                FGCache . OldMaxTopLeft := FGCache . MaxTopLeft
            else:
                // ColMoving or Clicking
                if fGridState <> gsColMoving then:
                    fGridState := gsColMoving
                    ResetLastMove

                if ( ( goHeaderPushedLook in Options ) and ( FGCache . HotGridZone in FHeaderPushZones ) ) then:
                    DoPushCell

        gzFixedRows:
            if ( goRowSizing in Options ) and ( FCursorState = gcsRowHeightChanging ) then:
                fGridState := gsRowSizing
            else:
                // RowMoving or Clicking
                fGridState := gsRowMoving
                ResetLastMove
                if ( ( goHeaderPushedLook in Options ) and ( FGCache . HotGridZone in FHeaderPushZones ) ) then:
                    DoPushCell

        gzNormal:
            LockEditor
            FIgnoreClick := False
            UnlockEditor
            if IsMouseOverCellButton ( X , Y ) then:
                StartPushCell
                Exit
            else if FExtendedColSizing and ( FCursorState = gcsColWidthChanging ) and ( goColSizing in Options ) then:
                // extended column sizing
                fGridState := gsColSizing

            else if not FixedGrid then:
                // normal selecting
                fGridState := gsSelecting

                if not EditingAllowed ( FCol ) or ( ExtendedSelect and not EditorAlwaysShown ) then:
                    if ssShift in Shift then:
                        SelectActive := ( goRangeSelect in Options )
                    else:
                        if ( goRangeSelect in Options ) and ( FRangeSelectMode = rsmMulti ) and not IsCellSelected [ FGCache . ClickCell . X , FGCache . ClickCell . Y ] then:
                            if ( MULTISEL_MODIFIER in Shift ) then:
                                AddSelectedRange
                            else:
                                ClearSelections
                                Invalidate

                        // shift is not pressed any more cancel SelectActive if necessary
                        if SelectActive then:
                            CancelSelection

                        if not SelectActive then:
                            CheckAutoEdit
                            GridFlags := GridFlags + [ gfNeedsSelectActive ]
                            FPivot := FGCache . ClickCell

                else if CheckAutoEDit then:
                    {$ifDef dbgGrid}
                    DebugLnExit ( 'MouseDown (autoedit) EXIT' )
                    {$Endif}
                    Exit

                include ( fGridFlags , gfEditingDone )
                try:
                    if not MoveExtend ( False , FGCache . ClickCell . X , FGCache . ClickCell . Y , False ) then:
                        if EditorAlwaysShown then:
                            SelectEditor
                            EditorShow ( true )
                        MoveSelection
                    else:
                        FGridState := gsSelecting
                finally:
                    exclude ( fGridFlags , gfEditingDone )

    {$ifDef dbgGrid}
    DebugLnExit ( 'MouseDown END' )
    {$Endif}

procedure TCustomGrid . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        p : TPoint
        obe : boolean
        // stored "AllowOutboundEvents"
    inherited MouseMove ( Shift , X , Y )

    if Dragging then:
        exit

    HeadersMouseMove ( X , Y )

    case FGridState of:
        gsHeaderClicking , gsButtonColumnClicking:;
        gsSelecting:
            if not FixedGrid and ( not EditingAllowed ( - 1 ) or ( ExtendedSelect and not EditorAlwaysShown ) ) then:
                P := MouseToLogcell ( Point ( X , Y ) )
                if gfNeedsSelectActive in GridFlags then:
                    SelectActive := ( P . x <> FPivot . x ) or ( P . y <> FPivot . y )
                MoveExtend ( false , P . X , P . Y , false )
        gsColMoving:
            if goColMoving in Options then:
                doColMoving ( X , Y )
        gsRowMoving:
            if goRowMoving in Options then:
                doRowMoving ( X , Y )

        else:
            if goColSizing in Options then:
                doColSizing ( X , Y )

            if goRowSizing in Options then:
                doRowSizing ( X , Y )

            obe := AllowOutboundEvents
            AllowOutboundEvents := false
            try:
                p := MouseCoord ( X , Y )
            finally:
                AllowOutboundEvents := obe

            // if we are not over a cell
            if p . X < 0 then:
                // empty hints
                Application . Hint := ''
                Hint := ''
                // if FCellHintPriority = chpAll, restore default hint
                if ShowHint and ( FCellHintPriority = chpAll ) then:
                    Hint := FSavedHint
                    Application . Hint := GetLongHint ( FSavedHint )

            with FGCache do:
                if ( MouseCell . X <> p . X ) or ( MouseCell . Y <> p . Y ) then:
                    Application . CancelHint
                    ShowCellHintWindow ( Point ( X , Y ) )
                    MouseCell := p

procedure TCustomGrid . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Cur : TPoint
        Gz : TGridZone

    function IsValidCellClick : boolean:
        result := ( Cur . X = FGCache . ClickCell . X ) and ( Cur . Y = FGCache . ClickCell . Y ) and ( gz <> gzInvalid )

    procedure DoAutoEdit:
        { and not (ssDouble in Shift)}
        if ( gfAutoEditPending in GridFlags ) then:
            SelectEditor
            EditorShow ( True )

    inherited MouseUp ( Button , Shift , X , Y )
    {$IfDef dbgGrid}
    DebugLn ( 'MouseUP INIT' )
    {$Endif}

    Cur := MouseToCell ( Point ( x , y ) )
    Gz := CellToGridZone ( cur . x , cur . y )

    case fGridState of:

        gsHeaderClicking , gsButtonColumnClicking:
            if IsValidCellClick then:
                if fGridState = gsHeaderClicking then:
                    HeaderClick ( True , FGCache . ClickCell . X )
                else if Assigned ( OnEditButtonClick ) or Assigned ( OnButtonClick ) then:
                    DoEditButtonClick ( Cur . X , Cur . Y )

        gsNormal:
            if not FixedGrid and IsValidCellClick then:
                doAutoEdit
                CellClick ( cur . x , cur . y , Button )

        gsSelecting:
            if SelectActive then:
                MoveExtend ( False , Cur . x , Cur . y , False )
            else:
                doAutoEdit
                CellClick ( cur . x , cur . y , Button )

        gsColMoving:
            //DebugLn('Move Col From ',Fsplitter.x,' to ', FMoveLast.x);
            RestoreCursor
            FreeAndNil ( FScroller )

            if FMoveLast . X >= 0 then:
                DoOPMoveColRow ( True , FGCache . ClickCell . X , FMoveLast . X )
            else if Cur . X = FGCache . ClickCell . X then:
                HeaderClick ( True , FGCache . ClickCell . X )

        gsRowMoving:
            //DebugLn('Move Row From ',Fsplitter.Y,' to ', FMoveLast.Y);
            RestoreCursor

            if FMoveLast . Y >= 0 then:
                DoOPMoveColRow ( False , FGCache . ClickCell . Y , FMoveLast . Y )
            else if Cur . Y = FGCache . ClickCell . Y then:
                HeaderClick ( False , FGCache . ClickCell . Y )

        gsColSizing:
            if gfSizingStarted in FGridFlags then:
                with FSizing do:
                    if FUseXORFeatures then:
                        if PrevLine then:
                            DrawXorVertLine ( PrevOffset )
                        PrevLine := False
                        PrevOffset := - 1
                    if UseRightToLeftAlignment then:
                        ResizeColumn ( Index , OffEnd - X + DeltaOff )
                    else:
                        ResizeColumn ( Index , X - OffIni + DeltaOff )
                    FixScroll
                    HeaderSized ( True , Index )

        gsRowSizing:
            with FSizing do:
                if FUseXORFeatures then:
                    if PrevLine then:
                        DrawXorHorzLine ( PrevOffset )
                    PrevLine := False
                    PrevOffset := - 1
                ResizeRow ( Index , Y - OffIni )
                HeaderSized ( False , Index )

    GridFlags := GridFlags - [ gfNeedsSelectActive , gfSizingStarted , gfAutoEditPending ]

    if IsPushCellActive ( ) then:
        ResetPushedCell

    if ( FMoveLast . X >= 0 ) or ( FMoveLast . Y >= 0 ) then:
        {$ifdef AlternativeMoveIndicator}
        if FMoveLast . X >= 0 then:
            InvalidateRow ( 0 )
        if FMoveLast . Y >= 0 then:
            InvalidateCol ( 0 )
        {$else}
        Invalidate
        {$endif}
        if not ( fGridState in [ gsColMoving , gsRowMoving ] ) then:
            RestoreCursor

    FGCache . ClickCell := point ( - 1 , - 1 )

    fGridState := gsNormal
    {$IfDef dbgGrid}
    DebugLn ( 'MouseUP END RND=' , FloatToStr ( Random ) )
    {$Endif}

procedure TCustomGrid . DblClick:
    var
        OldWidth : Integer
    {$IfDef dbgGrid}
    DebugLn ( 'DoubleClick INIT' )
    {$Endif}
    SelectActive := False
    fGridState := gsNormal
    if ( goColSizing in Options ) and ( FCursorState = gcsColWidthChanging ) then:
        if ( goDblClickAutoSize in Options ) then:
            OldWidth := ColWidths [ FSizing . Index ]
            AutoAdjustColumn ( FSizing . Index )
            if OldWidth <> ColWidths [ FSizing . Index ] then:
                RestoreCursor
                HeaderSized ( True , FSizing . Index )
        {else
      DebugLn('Got Doubleclick on Col Resizing: AutoAdjust?');}
    else if ( goDblClickAutoSize in Options ) and ( goRowSizing in Options ) and ( FCursorState = gcsRowHeightChanging ) then:
        {
        DebugLn('Got DoubleClick on Row Resizing: AutoAdjust?');
      }
    else:
        Inherited DblClick
    {$IfDef dbgGrid}
    DebugLn ( 'DoubleClick END' )
    {$Endif}

function TCustomGrid . DefaultColWidthIsStored : Boolean:
    Result := FDefColWidth >= 0

function TCustomGrid . DefaultRowHeightIsStored : Boolean:
    Result := FDefRowHeight >= 0

procedure TCustomGrid . DefineProperties ( Filer : TFiler ):

    function SonRowsIguales ( aGrid : TCustomGrid ) : boolean:
        var
            i : Integer
        result := aGrid . RowCount = RowCount
        if Result then:
            for i := 0 to RowCount - 1 do:
                if aGrid . RowHeights [ i ] <> RowHeights [ i ] then:
                    result := false
                    break

    function SonColsIguales ( aGrid : TCustomGrid ) : boolean:
        var
            i : Integer
        result := aGrid . ColCount = ColCount
        if Result then:
            for i := 0 to ColCount - 1 do:
                if aGrid . ColWidths [ i ] <> ColWidths [ i ] then:
                    result := false
                    break

    function SonDefault ( IsColumn : Boolean ; L1 : TIntegerList ) : boolean:
        var
            i : Integer
            DefValue : Integer
        Result := True
        if IsColumn then:
            DefValue := DefaultColWidth
        else:
            DefValue := DefaultRowHeight
        for i := 0 to L1 . Count - 1 do:
            Result := ( L1 [ i ] = DefValue ) or ( L1 [ i ] < 0 )
            if not Result then:
                break

    function NeedWidths : boolean:
        if Filer . Ancestor is TCustomGrid then:
            Result := not SonColsIguales ( TCustomGrid ( Filer . Ancestor ) )
        else:
            Result := not SonDefault ( True , FCols )
        //result := Result and not AutoFillColumns;

    function NeedHeights : boolean:
        if Filer . Ancestor is TCustomGrid then:
            Result := not SonRowsIguales ( TCustomGrid ( Filer . Ancestor ) )
        else:
            Result := not SonDefault ( false , FRows )

    function HasColumns : boolean:
        var
            C : TGridColumns
        if Filer . Ancestor is TCustomGrid then:
            C := TCustomGrid ( Filer . Ancestor ) . Columns
        else:
            C := Columns
        if C <> nil then:
            result := not C . IsDefault
        else:
            result := false

    inherited DefineProperties ( Filer )
    with Filer do:
        //DefineProperty('Columns',    @ReadColumns,    @WriteColumns,    HasColumns);
        DefineProperty ( 'ColWidths' , @ ReadColWidths , @ WriteColWidths , NeedWidths )
        DefineProperty ( 'RowHeights' , @ ReadRowHeights , @ WriteRowHeights , NeedHeights )

procedure TCustomGrid . DestroyHandle:
    inherited DestroyHandle
    editorGetValue

function TCustomGrid . DialogChar ( var Message : TLMKey ) : boolean:
    var
        i : Integer
    for i := 0 to Columns . Count - 1 do:
        if Columns [ i ] . Visible and ( Columns [ i ] . Title . PrefixOption <> poNone ) then:
            if IsAccel ( Message . CharCode , Columns [ i ] . Title . Caption ) then:
                result := true
                HeaderClick ( True , GridColumnFromColumnIndex ( i ) )
                exit
    result := inherited DialogChar ( Message )

function TCustomGrid . DoCompareCells ( Acol , ARow , Bcol , BRow : Integer ) : Integer:
    result := 0
    if Assigned ( OnCompareCells ) then:
        OnCompareCells ( Self , ACol , ARow , BCol , BRow , Result )

procedure TCustomGrid . DoCopyToClipboard:

procedure TCustomGrid . DoCutToClipboard:

procedure TCustomGrid . DoEditButtonClick ( const ACol , ARow : Integer ):
    var
        OldCol , OldRow : Integer
    OldCol := FCol
    OldRow := FRow
    try:
        FCol := ACol
        FRow := ARow
        if Assigned ( OnEditButtonClick ) then:
            OnEditButtonClick ( Self )
        if Assigned ( OnButtonClick ) then:
            OnButtonClick ( Self , ACol , ARow )
    finally:
        if ( FCol = ACol ) and ( FRow = ARow ) then:
            // didn't change FRow or FCol, restore old index.
            FCol := OldCol
            FRow := OldRow

procedure TCustomGrid . DoEditorHide:
    var
        ParentForm : TCustomForm
    {$ifdef dbgGrid}
    DebugLnEnter ( 'grid.DoEditorHide [' , Editor . ClassName , '] INIT' )
    {$endif}
    if gfEditingDone in FGridFlags then:
        ParentForm := GetParentForm ( Self )
        if Self . CanFocus then:
            ParentForm . ActiveControl := self
    Editor . Visible := False
    {$ifdef dbgGrid}
    DebugLnExit ( 'grid.DoEditorHide [' , Editor . ClassName , '] END' )
    {$endif}

procedure TCustomGrid . DoEditorShow:
    var
        ParentChanged : Boolean
        Column : TGridColumn
    {$ifdef dbgGrid}
    DebugLnEnter ( 'grid.DoEditorShow [' , Editor . ClassName , '] INIT' )
    {$endif}
    ScrollToCell ( FCol , FRow , True )
    // Under carbon, Editor.Parent:=nil destroy Editor handle, but not immediately
    // as in this case where keyboard event on editor is being handled.
    // After Editor.Visible:=true, a new handle is allocated but it's got overwritten
    // once the delayed destroying of previous handle happens, the result is a stalled
    // unparented editor ....
    ParentChanged := ( Editor . Parent <> Self )
    if ParentChanged then:
        Editor . Parent := nil
    EditorSetValue
    if ParentChanged then:
        Editor . Parent := Self
    if ( FEditor = FStringEditor ) or ( FEditor = FButtonStringEditor ) then:
        Column := ColumnFromGridColumn ( FCol )
        if Column <> nil then:
            FStringEditor . Alignment := Column . Alignment
        else:
            FStringEditor . Alignment := taLeftJustify
    TWinControlAccess ( FEditor ) . ParentColor := ( goEditorParentColor in Options2 )
    TWinControlAccess ( FEditor ) . ParentFont := ( goEditorParentFont in Options2 )
    if ( FEditor is TCompositeCellEditor ) then:
        TWinControlAccess ( TCompositeCellEditor ( FEditor ) . ActiveControl ) . ParentColor := ( goEditorParentColor in Options2 )
        TWinControlAccess ( TCompositeCellEditor ( FEditor ) . ActiveControl ) . ParentFont := ( goEditorParentFont in Options2 )

    Editor . Visible := True
    if Focused and Editor . CanFocus then:
        Editor . SetFocus
    InvalidateCell ( FCol , FRow , True )
    {$ifdef dbgGrid}
    DebugLnExit ( 'grid.DoEditorShow [' , Editor . ClassName , '] END' )
    {$endif}

procedure TCustomGrid . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    var
        i : Integer
        C : TGridColumn
    inherited

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        BeginUpdate
        try:
            for i := Columns . Count - 1 downto 0 do:
                C := Columns . Items [ i ]
                C . MaxSize := Round ( C . MaxSize * AXProportion )
                C . MinSize := Round ( C . MinSize * AXProportion )
                if C . IsWidthStored then:
                    C . Width := Round ( C . Width * AXProportion )

            for i := FRows . Count - 1 downto 0 do:
                if FRows [ i ] >= 0 then:
                    FRows [ i ] := Round ( FRows [ i ] * AYProportion )
            InvalidateRowSizes

            for i := FCols . Count - 1 downto 0 do:
                if FCols [ i ] >= 0 then:
                    FCols [ i ] := Round ( FCols [ i ] * AXProportion )

            if DefaultColWidthIsStored then:
                DefaultColWidth := Round ( DefaultColWidth * AXProportion )
            else:
                FRealizedDefColWidth := 0
            if DefaultRowHeightIsStored then:
                DefaultRowHeight := Round ( DefaultRowHeight * AYProportion )
            else:
                FRealizedDefRowHeight := 0
                InvalidateRowSizes
        finally:
            EndUpdate

procedure TCustomGrid . DoPasteFromClipboard:
    //

procedure TCustomGrid . DoPrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ):
    if Assigned ( OnPrepareCanvas ) then:
        OnPrepareCanvas ( Self , aCol , aRow , aState )

procedure TCustomGrid . DoOnResize:
    inherited DoOnResize
    if FUpdateCount = 0 then:
        TWSCustomGridClass ( WidgetSetClass ) . Invalidate ( Self )

procedure TCustomGrid . DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    FLastWidth := ClientWidth
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )

function TCustomGrid . DoUTF8KeyPress ( var UTF8Key : TUTF8Char ) : boolean:
    Result := inherited DoUTF8KeyPress ( UTF8Key )
    if EditingAllowed ( FCol ) and ( not result ) and ( Length ( UTF8Key ) > 1 ) then:
        EditorShowChar ( UTF8Key )
        UTF8Key := ''
        Result := true

function TCustomGrid . FlipRect ( ARect : TRect ) : TRect:
    Result := BidiFlipRect ( ARect , GCache . ClientRect , UseRightToLeftAlignment )

function TCustomGrid . FlipPoint ( P : TPoint ) : TPoint:
    Result := BidiFlipPoint ( P , GCache . ClientRect , UseRightToLeftAlignment )

function TCustomGrid . FlipX ( X : Integer ) : Integer:
    Result := BidiFlipX ( X , GCache . ClientRect , UseRightToLeftAlignment )

function TCustomGrid . IsMouseOverCellButton ( X , Y : Integer ) : boolean:
    var
        oldAOE : Boolean
        P : TPoint
    oldAOE := AllowOutboundEvents
    AllowOutboundEvents := false
    P := MouseToCell ( Point ( X , Y ) )
    AllowOutBoundEvents := OldAOE
    result := IsCellButtonColumn ( P )

procedure TCustomGrid . DoExit:
    if not ( csDestroying in ComponentState ) then:
        {$IfDef dbgGrid}
        DebugLnEnter ( 'DoExit - INIT' )
        {$Endif}
        if FEditorShowing then:
            {$IfDef dbgGrid}
            DebugLn ( 'DoExit - EditorShowing' )
            {$Endif}
        else:
            {$IfDef dbgGrid}
            DebugLn ( 'DoExit - Ext' )
            {$Endif}
            if not EditorAlwaysShown then:
                InvalidateFocused
            ResetEditor
            if FgridState = gsSelecting then:
                if SelectActive then:
                    FSelectActive := False
                FGridState := gsNormal
    inherited DoExit
    {$IfDef dbgGrid}
    DebugLnExit ( 'DoExit - END' )
    {$Endif}

procedure TCustomGrid . DoEnter:
    {$IfDef dbgGrid}
    DebugLnEnter ( 'DoEnter %s INIT' , [ dbgsname ( self ) ] )
    {$Endif}
    inherited DoEnter
    if EditorLocked then:
        {$IfDef dbgGrid}
        DebugLn ( 'DoEnter - EditorLocked' )
        {$Endif}
    else:
        {$IfDef dbgGrid}
        DebugLn ( 'DoEnter - Ext' )
        {$Endif}
        if EditorAlwaysShown then:
            // try to show editor only if focused cell is visible area
            // so a mouse click would use click coords to show up
            if IsCellVisible ( Col , Row ) then:
                SelectEditor
                if Feditor <> nil then:
                    EditorShow ( true )
            else:
                {$IfDef dbgGrid}
                DebugLn ( 'DoEnter - Ext - Cell was not visible' )
                {$Endif}
        else:
            InvalidateFocused
    {$IfDef dbgGrid}
    DebugLnExit ( 'DoEnter - END' )
    {$Endif}

procedure TCustomGrid . DoLoadColumn ( Sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ):
    if Assigned ( FOnLoadColumn ) then:
        FOnLoadColumn ( Self , aColumn , aColIndex , aCfg , aVersion , aPath )

procedure TCustomGrid . DoSaveColumn ( Sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ):
    if Assigned ( FOnSaveColumn ) then:
        FOnSaveColumn ( Self , aColumn , aColIndex , aCfg , aVersion , aPath )

function TCustomGrid . DoMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean:
    if FMouseWheelOption = mwCursor then:
        FSelectActive := false
    Result := inherited DoMouseWheel ( Shift , WheelDelta , MousePos )

function TCustomGrid . DoMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelDown INIT' )
    {$endif}
    Result := inherited DoMouseWheelDown ( Shift , MousePos )
    if not Result then:
        GridMouseWheel ( Shift , 1 )
        Result := True
        // handled, no further scrolling by the widgetset
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelDown END' )
    {$endif}

function TCustomGrid . DoMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelUP INIT' )
    {$endif}
    Result := inherited DoMouseWheelUp ( Shift , MousePos )
    if not Result then:
        GridMouseWheel ( Shift , - 1 )
        Result := True
        // handled, no further scrolling by the widgetset
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelUP END' )
    {$endif}

function TCustomGrid . DoMouseWheelLeft ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelLEFT INIT' )
    {$endif}
    Result := inherited DoMouseWheelLeft ( Shift , MousePos )
    if not Result then:
        GridMouseWheel ( [ ssCtrl ] , - 1 )
        Result := True
        // handled, no further scrolling by the widgetset
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelLEFT END' )
    {$endif}

function TCustomGrid . DoMouseWheelRight ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelRIGHT INIT' )
    {$endif}
    Result := inherited DoMouseWheelRight ( Shift , MousePos )
    if not Result then:
        GridMouseWheel ( [ ssCtrl ] , 1 )
        Result := True
        // handled, no further scrolling by the widgetset
    {$ifdef dbgScroll}
    DebugLn ( 'doMouseWheelRIGHT END' )
    {$endif}

procedure TCustomGrid . DoOnChangeBounds:
    var
        OldTopLeft : TPoint
        OldColOff , OldRowOff : Integer
    inherited DoOnChangeBounds

    if FUpdateCount = 0 then:
        OldTopLeft := fTopLeft
        OldColOff := FGCache . TLColOff
        OldRowOff := FGCache . TLRowOff
        UpdateSizes
        if ( OldTopLeft . X <> FTopLeft . X ) or ( OldTopLeft . Y <> FTopLeft . Y ) or ( OldColOff <> FGCache . TLColOff ) or ( OldRowOff <> FGCache . TLRowOff ) then:
            // reduce unnecessary repaints
            Invalidate

procedure TCustomGrid . KeyDown ( var Key : Word ; Shift : TShiftState ):
    var
        Sh , PreserveRowAutoInserted : Boolean
        R : TRect
        Relaxed : Boolean
        DeltaCol , DeltaRow : Integer

    procedure MoveSel ( Rel : Boolean ; aCol , aRow : Integer ):
        // Do not reset Offset in keyboard Events - see issue #29420
        //FGCache.TLColOff:=0;
        //FGCache.TLRowOff:=0;
        SelectActive := Sh
        Include ( FGridFlags , gfEditingDone )
        if MoveNextSelectable ( Rel , aCol , aRow ) then:
            Click
        Exclude ( FGridFlags , gfEditingDone )
        Key := 0
        { Flag key as handled, even if selected cell did not move }

    procedure TabCheckEditorKey:
        if FEditorKey then:
            {$IFDEF dbggrid}
            DebugLn ( 'Got TAB, shift=' , dbgs ( sh ) )
            {$endif}
            if sh then:
                GridFlags := GridFlags + [ gfRevEditorTab ]
            else:
                GridFlags := GridFlags + [ gfEditorTab ]

    const
        cBidiMove : array [ Boolean ] of Integer = ( 1 , - 1 )
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.KeyDown INIT Key=' , IntToStr ( Key ) )
    {$endif}
    inherited KeyDown ( Key , Shift )
    //Don't touch FRowAutoInserted flag if user presses only Ctrl,Shift,Altor Meta/Win key
    PreserveRowAutoInserted := ( Key in [ VK_SHIFT , VK_CONTROL , VK_LWIN , VK_RWIN , VK_MENU ] )

    //if not FGCache.ValidGrid then Exit;
    if not CanGridAcceptKey ( Key , Shift ) then:
        Key := 0
    // Allow CanGridAcceptKey to override Key behaviour
    Sh := ( ssShift in Shift )
    Relaxed := not ( goRowSelect in Options ) or ( goRelaxedRowSelect in Options )

    case Key of:
        VK_TAB:
            if goTabs in Options then:
                if GetDeltaMoveNext ( Sh , DeltaCol , DeltaRow , FTabAdvance ) then:
                    Sh := False
                    MoveSel ( True , DeltaCol , DeltaRow )
                    PreserveRowAutoInserted := True
                    Key := 0
                else if ( goAutoAddRows in Options ) and ( DeltaRow = 1 ) then:
                    //prevent selecting multiple cells when user presses Shift
                    Sh := False
                    if ( goAutoAddRowsSkipContentCheck in Options ) or ( not IsEmptyRow ( Row ) ) then:
                        MoveSel ( True , DeltaCol , DeltaRow )
                    Key := 0
                    PreserveRowAutoInserted := True
                else if ( TabAdvance = aaNone ) or ( ( TabAdvance = aaDown ) and ( Row >= GetLastVisibleRow ) ) or ( sh and ( Col <= GetFirstVisibleColumn ) ) or ( ( not sh ) and ( Col >= GetLastVisibleColumn ) ) then:
                    TabCheckEditorKey
                else:
                    Key := 0
            else:
                TabCheckEditorKey
        VK_LEFT:
            //Don't move to another cell is user is editing
            if not FEditorKey then:
                if Relaxed then:
                    MoveSel ( True , - cBidiMove [ UseRightToLeftAlignment ] , 0 )
                else:
                    MoveSel ( True , 0 , - 1 )
        VK_RIGHT:
            //Don't move to another cell is user is editing
            if not FEditorKey then:
                if Relaxed then:
                    MoveSel ( True , cBidiMove [ UseRightToLeftAlignment ] , 0 )
                else:
                    MoveSel ( True , 0 , 1 )
        VK_UP:
            MoveSel ( True , 0 , - 1 )
        VK_DOWN:
            MoveSel ( True , 0 , 1 )
        VK_PRIOR:
            R := FGCache . FullVisiblegrid
            MoveSel ( True , 0 , R . Top - R . Bottom )
        VK_NEXT:
            R := FGCache . FullVisibleGrid
            MoveSel ( True , 0 , R . Bottom - R . Top )
        VK_HOME:
            if not FEditorKey then:
                if ssCtrl in Shift then:
                    MoveSel ( False , FCol , FFixedRows )
                else if Relaxed then:
                    MoveSel ( False , FFixedCols , FRow )
                else:
                    MoveSel ( False , FCol , FFixedRows )
        VK_END:
            if not FEditorKey then:
                if ssCtrl in Shift then:
                    MoveSel ( False , FCol , RowCount - 1 )
                else if Relaxed then:
                    MoveSel ( False , ColCount - 1 , FRow )
                else:
                    MoveSel ( False , FCol , RowCount - 1 )
        VK_APPS:
            if not FEditorKey and EditingAllowed ( FCol ) then:
                EditorShow ( False )
        // Will show popup menu in the editor.
        VK_F2:
            if not FEditorKey and EditingAllowed ( FCol ) then:
                SelectEditor
                EditorShow ( False )
                Key := 0
        VK_BACK:
            // Workaround: LM_CHAR doesnt trigger with BACKSPACE
            if not FEditorKey and EditingAllowed ( FCol ) then:
                EditorShowChar ( ^H )
                key := 0
        VK_C:
            if not FEditorKey and ( Shift = [ ssModifier ] ) then:
                doCopyToClipboard
        VK_V:
            if not FEditorKey and ( Shift = [ ssModifier ] ) then:
                doPasteFromClipboard
        VK_X:
            if not FEditorKey and ( Shift = [ ssModifier ] ) then:
                doCutToClipboard
        VK_INSERT:
            if not FEditorKey then:
                if ( Shift = [ ssModifier ] ) then:
                    doCopyToClipboard
                else if ( Shift = [ ssShift ] ) then:
                    doPasteFromClipboard
        VK_DELETE:
            if not FEditorKey and EditingAllowed ( FCol ) and not ( csDesigning in ComponentState ) then:
                if Editor = nil then:
                    SelectEditor
                if Editor is TCustomEdit then:
                    EditorShow ( False )
                    TCustomEdit ( Editor ) . Text := ''
                    InvalidateCell ( FCol , FRow , True )
                    EditorShow ( True )
                    Key := 0
        VK_ESCAPE:
            if ( FEditor <> nil ) and FEditor . Visible then:
                EditordoResetValue
                EditorHide
                Key := 0
    if FEditorKey and ( not PreserveRowAutoInserted ) then:
        FRowAutoInserted := False
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.KeyDown END Key=' , IntToStr ( Key ) )
    {$endif}

procedure TCustomGrid . KeyUp ( var Key : Word ; Shift : TShiftState ):
    inherited KeyUp ( Key , Shift )

procedure TCustomGrid . KeyPress ( var Key : char ):
    const
        keypressBusy : boolean = false
    if keypressbusy then:
        exit
    keypressBusy := true
    inherited KeyPress ( Key )
    if not EditorKey then:
        // we are interested in these keys only if they came from the grid
        if not EditorMode and EditingAllowed ( FCol ) then:
            if ( Key = #13 ) then:
                SelectEditor
                EditorShow ( True )
                Key := #0
            else if ( Key in [ ^H , #32 .. #255 ] ) then:
                EditorShowChar ( Key )
                Key := #0
    keypressBusy := false

{ Convert a physical Mouse coordinate into a physical cell coordinate }
function TCustomGrid . MouseToCell ( const Mouse : TPoint ) : TPoint:
    MouseToCell ( Mouse . X , Mouse . Y , Result . X , Result . Y )

procedure TCustomGrid . MouseToCell ( X , Y : Integer ; out ACol , ARow : Longint ):
    var
        dummy : Integer
    // Do not raise Exception if out of range
    OffsetToColRow ( True , True , X , ACol , dummy )
    if ACol < 0 then:
        ARow := - 1
    else:
        OffsetToColRow ( False , True , Y , ARow , dummy )
        if ARow < 0 then:
            ACol := - 1

{ Convert a physical Mouse coordinate into a logical cell coordinate }
function TCustomGrid . MouseToLogcell ( Mouse : TPoint ) : TPoint:
    var
        gz : TGridZone
    Gz := MouseToGridZone ( Mouse . x , Mouse . y )
    Result := MouseToCell ( Mouse )
    if gz <> gzNormal then:
        if ( gz = gzFixedRows ) or ( gz = gzFixedCells ) then:
            Result . x := fTopLeft . x - 1
            if Result . x < FFixedCols then:
                Result . x := FFixedCols
        if ( gz = gzFixedCols ) or ( gz = gzFixedCells ) then:
            Result . y := fTopleft . y - 1
            if Result . y < fFixedRows then:
                Result . y := FFixedRows

function TCustomGrid . MouseCoord ( X , Y : Integer ) : TGridCoord:
    Result := MouseToCell ( Point ( X , Y ) )

function TCustomGrid . IsCellVisible ( aCol , aRow : Integer ) : Boolean:
    with FGCache . VisibleGrid do:
        Result := ( Left <= ACol ) and ( aCol <= Right ) and ( Top <= aRow ) and ( aRow <= Bottom )

function TCustomGrid . IsFixedCellVisible ( aCol , aRow : Integer ) : boolean:
    with FGCache . VisibleGrid do:
        result := ( ( aCol < FixedCols ) and ( ( aRow < FixedRows ) or ( ( aRow >= Top ) and ( aRow <= Bottom ) ) ) ) or ( ( aRow < FixedRows ) and ( ( aCol < FixedCols ) or ( ( aCol >= Left ) and ( aCol <= Right ) ) ) )

procedure TCustomGrid . InvalidateCol ( ACol : Integer ):
    var
        R : TRect
    {$ifdef dbgPaint}
    DebugLn ( 'InvalidateCol Col=' , IntToStr ( aCol ) )
    {$Endif}
    if not HandleAllocated then:
        exit
    R := CellRect ( aCol , FTopLeft . y )
    R . Top := 0
    // Full Column
    R . Bottom := FGCache . MaxClientXY . Y
    InvalidateRect ( Handle , @ R , True )

procedure TCustomGrid . InvalidateFromCol ( ACol : Integer ):
    var
        R : TRect
    {$IFDEF dbgPaint}
    DebugLn ( 'InvalidateFromCol Col=' , IntToStr ( aCol ) )
    {$Endif}
    if not HandleAllocated then:
        exit
    R := CellRect ( aCol , FTopLeft . y )
    R . Top := 0
    // Full Column
    R . BottomRight := FGCache . MaxClientXY
    InvalidateRect ( Handle , @ R , True )

procedure TCustomGrid . InvalidateRow ( ARow : Integer ):
    var
        R : TRect
    {$ifdef DbgPaint}
    DebugLn ( 'InvalidateRow Row=' , IntToStr ( aRow ) )
    {$Endif}
    if not HandleAllocated then:
        exit
    R := CellRect ( fTopLeft . x , aRow )
    if UseRightToLeftAlignment then:
        R . Left := FlipX ( FGCache . MaxClientXY . X )
        R . Right := FGCache . ClientRect . Right
    else:
        R . Left := 0
        // Full row
        R . Right := FGCache . MaxClientXY . X
    InvalidateRect ( Handle , @ R , True )

procedure TCustomGrid . InvalidateFocused:
    if FGCache . ValidGrid then:
        {$ifdef dbgGrid}
        DebugLn ( 'InvalidateFocused' )
        {$Endif}
        if ( ( goRowSelect in Options ) or ( goRowHighlight in Options ) ) then:
            InvalidateRow ( Row )
        else:
            InvalidateCell ( Col , Row )

function TCustomGrid . MoveExtend ( Relative : Boolean ; DCol , DRow : Integer ; ForceFullyVisible : Boolean ) : Boolean:
    var
        OldRange : TRect
        prevCol , prevRow : Integer
    Result := TryMoveSelection ( Relative , DCol , DRow )
    if ( not Result ) then:
        Exit

    Result := EditorGetValue ( true )
    if ( not Result ) then:
        Exit

    {$IfDef dbgGrid}
    DebugLnEnter ( 'MoveExtend INIT FCol= ' , IntToStr ( FCol ) , ' FRow= ' , IntToStr ( FRow ) )
    {$Endif}
    BeforeMoveSelection ( DCol , DRow )

    OldRange := FRange
    PrevRow := FRow
    PrevCol := FCol

    if goRowSelect in Options then:
        FRange := Rect ( FFixedCols , DRow , Colcount - 1 , DRow )
    else:
        FRange := Rect ( DCol , DRow , DCol , DRow )

    if SelectActive and ( goRangeSelect in Options ) then:
        if goRowSelect in Options then:
            FRange . Top := Min ( fPivot . y , DRow )
            FRange . Bottom := Max ( fPivot . y , DRow )
        else:
            FRange := NormalizarRect ( Rect ( Fpivot . x , FPivot . y , DCol , DRow ) )

    if not ScrollToCell ( DCol , DRow , ForceFullyVisible ) then:
        InvalidateMovement ( DCol , DRow , OldRange )

    FCol := DCol
    FRow := DRow

    MoveSelection
    SelectEditor

    if ( FEditor <> nil ) and EditorAlwaysShown then:
        // if editor visibility was changed on BeforeMoveSelection or MoveSelection
        // make sure editor will be updated.
        // TODO: cell coords of last time editor was visible
        //       could help here too, if they are not the same as the
        //       current cell, editor should be hidden first too.
        if FEditor . Visible then:
            EditorHide
        EditorShow ( true )

    AfterMoveSelection ( PrevCol , PrevRow )

    {$IfDef dbgGrid}
    DebugLnExit ( 'MoveExtend END FCol= ' , IntToStr ( FCol ) , ' FRow= ' , IntToStr ( FRow ) )
    {$Endif}

function TCustomGrid . MoveNextAuto ( const Inverse : boolean ) : boolean:
    var
        aCol , aRow : Integer
    Result := GetDeltaMoveNext ( Inverse , ACol , ARow , FAutoAdvance )
    if Result then:
        MoveNextSelectable ( true , aCol , aRow )

function TCustomGrid . MoveNextSelectable ( Relative : Boolean ; DCol , DRow : Integer ) : Boolean:
    var
        CInc , RInc : Integer
        NCol , NRow : Integer
    // Reference
    if not Relative then:
        NCol := DCol
        NRow := DRow
        DCol := NCol - FCol
        DRow := NRow - FRow
    else:
        NCol := FCol + DCol
        NRow := FRow + DRow
        if ( goEditing in options ) and ( goAutoAddRows in options ) then:
            if ( DRow = 1 ) and ( NRow >= RowCount ) then:
                // If the last row has data or goAutoAddRowsSkipContentCheck is set, add a new row.
                if ( not FRowAutoInserted ) then:
                    if ( goAutoAddRowsSkipContentCheck in Options ) or ( not IsEmptyRow ( FRow ) ) then:
                        RowCount := RowCount + 1
                        if not ( goAutoAddRowsSkipContentCheck in Options ) then:
                            FRowAutoInserted := True
            else if FRowAutoInserted and ( DRow = - 1 ) then:
                RowCount := RowCount - 1
                FRowAutoInserted := False
                ScrollToCell ( Col , Row , True )

    Checklimits ( NCol , NRow )

    // Increment
    if DCol < 0 then:
        CInc := - 1
    else if DCol > 0 then:
        CInc := 1
    else:
        CInc := 0
    if DRow < 0 then:
        RInc := - 1
    else if DRow > 0 then:
        RInc := 1
    else:
        RInc := 0

    // Calculate
    Result := False
    while ( ( ColWidths [ NCol ] = 0 ) and ( CInc <> 0 ) ) or ( ( RowHeights [ NRow ] = 0 ) and ( RInc <> 0 ) ) do:
        if not ( IsRowIndexVariable ( NRow + RInc ) and IsColumnIndexVariable ( NCol + CInc ) ) then:
            Exit
        Inc ( NCol , CInc )
        Inc ( NRow , RInc )
    Result := MoveExtend ( False , NCol , NRow , True )

    // whether or not a movement was valid if goAlwaysShowEditor
    // is set, editor should pop up.
    if not EditorMode and EditorAlwaysShown then:
        SelectEditor
        if Feditor <> nil then:
            EditorShow ( true )

function TCustomGrid . TryMoveSelection ( Relative : Boolean ; var DCol , DRow : Integer ) : Boolean:
    Result := False

    if FixedGrid then:
        exit

    if Relative then:
        Inc ( DCol , FCol )
        Inc ( DRow , FRow )

    CheckLimits ( DCol , DRow )

    // Change on Focused cell?
    if ( DCol = FCol ) and ( DRow = FRow ) then:
        SelectCell ( DCol , DRow )
    else:
        Result := SelectCell ( DCol , DRow )

procedure TCustomGrid . UnLockEditor:
    if FEDitorHidingCount > 0 then:
        Dec ( FEditorHidingCount )
    else:
        DebugLn ( 'WARNING: unpaired Unlock Editor' )
    {$ifdef dbgGrid}
    DebugLn ( '==< LockEditor: ' , dbgs ( FEditorHidingCount ) )
    {$endif}

procedure TCustomGrid . UpdateHorzScrollBar ( const aVisible : boolean ; const aRange , aPage , aPos : Integer ):
    var
        NeedUpdate : Boolean
    {$ifdef DbgScroll}
    DebugLn ( 'TCustomGrid.UpdateHorzScrollbar: Vis=%s Range=%d Page=%d aPos=%d' , [ dbgs ( aVisible ) , aRange , aPage , aPos ] )
    {$endif}
    NeedUpdate := FHSbVisible <> Ord ( AVisible )
    if NeedUpdate then:
        ScrollBarShow ( SB_HORZ , aVisible )
    {$if NOT defined(DARWIN)}
    // on Cocoa, Overly Style ScrollBar always needs the latest data
    if aVisible or NeedUpdate then:
        {$endif}
        ScrollBarRange ( SB_HORZ , aRange , aPage , aPos )

procedure TCustomGrid . UpdateVertScrollbar ( const aVisible : boolean ; const aRange , aPage , aPos : Integer ):
    {$ifdef DbgScroll}
    DebugLn ( 'TCustomGrid.UpdateVertScrollbar: Vis=%s Range=%d Page=%d aPos=%d' , [ dbgs ( aVisible ) , aRange , aPage , aPos ] )
    {$endif}
    if FVSbVisible <> Ord ( aVisible ) then:
        ScrollBarShow ( SB_VERT , aVisible )
    {$if NOT defined(DARWIN)}
    // on Cocoa, Overly Style ScrollBar always needs the latest data
    if aVisible then:
        {$endif}
        ScrollbarRange ( SB_VERT , aRange , aPage , aPos )

procedure TCustomGrid . UpdateBorderStyle:
    var
        ABorderStyle : TBorderStyle
    if not Flat and ( FGridBorderStyle = bsSingle ) then:
        ABorderStyle := bsSingle
    else:
        ABorderStyle := bsNone
    inherited SetBorderStyle ( ABorderStyle )
    if HandleAllocated and ( [ csDestroying , csLoading ] * ComponentState = [ ] ) then:
        VisualChange
        if CheckTopLeft ( Col , Row , True , True ) then:
            VisualChange

function TCustomGrid . ValidateEntry ( const ACol , ARow : Integer ; const OldValue : string ; var NewValue : string ) : boolean:
    result := true
    if assigned ( OnValidateEntry ) then:
        try:
            OnValidateEntry ( Self , ACol , ARow , OldValue , NewValue )
        except:
            on E : Exception do:
                result := false
                if FGridState = gsSelecting then:
                    FGridState := gsNormal
                Application . HandleException ( E )

procedure TCustomGrid . BeforeMoveSelection ( const DCol , DRow : Integer ):
    if Assigned ( OnBeforeSelection ) then:
        OnBeforeSelection ( Self , DCol , DRow )

procedure TCustomGrid . BeginAutoDrag:
    if ( ( goColSizing in Options ) and ( FCursorState = gcsColWidthChanging ) ) or ( ( goRowSizing in Options ) and ( FCursorState = gcsRowHeightChanging ) ) then:
        // TODO: Resizing in progress, add an option to forbid resizing
        //       when DragMode=dmAutomatic
    else:
        BeginDrag ( False )

procedure TCustomGrid . CalcAutoSizeColumn ( const Index : Integer ; var AMin , AMax , APriority : Integer ):
    APriority := 0

procedure TCustomGrid . CalcCellExtent ( acol , aRow : Integer ; var aRect : TRect ):
    //

procedure TCustomGrid . CalcFocusRect ( var ARect : TRect ; adjust : boolean = true ):
    if goRowSelect in Options then:

        if UseRightToLeftAlignment then:
            aRect . Left := GCache . ClientWidth - GCache . MaxClientXY . x
            aRect . Right := GCache . ClientWidth - GCache . FixedWidth
        else:
            aRect . Left := GCache . FixedWidth
            aRect . Right := GCache . MaxClientXY . x

        FlipRect ( aRect )

    if not adjust then:
        exit

    if goHorzLine in Options then:
        dec ( aRect . Bottom , 1 + FGridLineWidth div 2 )

    if goVertLine in Options then:
        if UseRightToLeftAlignment then:
            inc ( aRect . Left , 1 + FGridLineWidth div 2 )
        else:
            dec ( aRect . Right , 1 + FGridLineWidth div 2 )

procedure TCustomGrid . CalcScrollbarsRange:
    var
        HsbVisible , VsbVisible : boolean
        HsbRange , VsbRange : Integer
        HsbPage , VsbPage : Integer
        HsbPos , VsbPos : Integer
    with FGCache do:
        GetSBVisibility ( HsbVisible , VsbVisible )
        GetSBRanges ( HsbVisible , VsbVisible , HsbRange , VsbRange , HsbPage , VsbPage , HsbPos , VsbPos )
        UpdateVertScrollBar ( VsbVisible , VsbRange , VsbPage , VsbPos )
        UpdateHorzScrollBar ( HsbVisible , HsbRange , HsbPage , HsbPos )
        {$ifdef DbgScroll}
        DebugLn ( 'VRange=' , dbgs ( VsbRange ) , ' Visible=' , dbgs ( VSbVisible ) )
        DebugLn ( 'HRange=' , dbgs ( HsbRange ) , ' Visible=' , dbgs ( HSbVisible ) )
        {$endif}

procedure TCustomGrid . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredWidth := 0
    PreferredHeight := 0

procedure TCustomGrid . CalcMaxTopLeft:
    var
        i : Integer
        W , H : Integer
    FGCache . MaxTopLeft := Point ( ColCount - 1 , RowCount - 1 )
    FGCache . MaxTLOffset . x := 0
    FGCache . MaxTLOffset . y := 0
    W := 0
    if not ( goScrollToLastCol in FOptions2 ) then:
        for i := ColCount - 1 downto FFixedCols do:
            W := W + GetColWidths ( i )
            if W <= FGCache . ScrollWidth then:
                FGCache . MaxTopLeft . x := i
            else:
                if GetSmoothScroll ( SB_Horz ) then:
                    FGCache . MaxTopLeft . x := i
                    FGCache . MaxTLOffset . x := W - FGCache . ScrollWidth
                Break
    H := 0
    if not ( goScrollToLastRow in FOptions2 ) then:
        for i := RowCount - 1 downto FFixedRows do:
            H := H + GetRowHeights ( i )
            if H <= FGCache . ScrollHeight then:
                FGCache . MaxTopLeft . y := i
            else:
                if GetSmoothScroll ( SB_Vert ) then:
                    FGCache . MaxTopLeft . y := i
                    FGCache . MaxTLOffset . y := H - FGCache . ScrollHeight
                Break
    FGCache . MaxTopLeft . x := Max ( FGCache . MaxTopLeft . x , FixedCols )
    FGCache . MaxTopLeft . y := Max ( FGCache . MaxTopLeft . y , FixedRows )

procedure TCustomGrid . CellClick ( const aCol , aRow : Integer ; const Button : TMouseButton ):

procedure TCustomGrid . CellExtent ( const aCol , aRow : Integer ; var R : TRect ; out exCol : Integer ):
    var
        Extent : TRect
    Extent := R
    exCol := aCol
    CalcCellExtent ( aCol , aRow , R )
    // TODO: check RTL
    while ( exCol <= FGCache . VisibleGrid . Right ) and ( Extent . Right < R . Right ) do:
        inc ( exCol )
        ColRowToOffset ( True , True , exCol , Extent . Left , Extent . Right )

procedure TCustomGrid . CheckLimits ( var aCol , aRow : Integer ):
    if aCol < FFixedCols then:
        aCol := FFixedCols
    else if aCol > ColCount - 1 then:
        acol := ColCount - 1
    if aRow < FFixedRows then:
        aRow := FFixedRows
    else if aRow > RowCount - 1 then:
        aRow := RowCount - 1

// We don't want to do this inside CheckLimits() because keyboard handling
// shouldn't raise an error whereas setting the Row or Col property it should.
procedure TCustomGrid . CheckLimitsWithError ( const aCol , aRow : Integer ):
    if not IsColumnIndexValid ( aCol ) or not IsRowIndexValid ( aRow ) then:
        raise EGridException . Create ( rsGridIndexOutOfRange )

procedure TCustomGrid . ClearSelections:
    SetLength ( FSelections , 0 )
    UpdateSelectionRange
    if ( ColCount = 0 ) and ( RowCount = 0 ) then:
        FPivot := Point ( - 1 , - 1 )
    else:
        FPivot := Point ( Col , Row )
    InvalidateGrid

procedure TCustomGrid . CMBiDiModeChanged ( var Message : TLMessage ):
    VisualChange
    inherited CMBidiModeChanged ( Message )

procedure TCustomGrid . CMMouseEnter ( var Message : TLMessage ):
    inherited
    FSavedHint := Hint
    // Note: disable hint when entering grid's border, we'll manage our own hints
    Application . Hint := ''
    Application . CancelHint

procedure TCustomGrid . CMMouseLeave ( var Message : TLMessage ):
    Hint := FSavedHint
    ResetHotCell
    inherited CMMouseLeave ( Message )

// This procedure checks if cursor cell position is allowed
// if not it tries to find a suitable position based on
// AutoAdvance and SelectCell.
procedure TCustomGrid . CheckPosition:
    var
        OldAA : TAutoAdvance
        DeltaCol , DeltaRow : Integer
    // first tries to find if current position is allowed
    if SelectCell ( Col , Row ) then:
        exit

    // current position is not valid, look for another position
    OldAA := FAutoAdvance

    if OldAA = aaNone then:
        FAutoAdvance := aaRightDown

    try:
        // try first normal movement then inverse movement
        if GetDeltaMoveNext ( false , DeltaCol , DeltaRow , FAutoAdvance ) or GetDeltaMoveNext ( true , DeltaCol , DeltaRow , FAutoAdvance ) then:
            MoveNextSelectable ( True , DeltaCol , DeltaRow )
        else:
            // some combinations of AutoAdvance and current position
            // will always fail, for example if user set current
            // column not selectable and autoadvance is aaDown will
            // fail always, in this case as a last resource do a full
            // scan until a cell is available
            for DeltaCol := FixedCols to ColCount - 1 do:
                for DeltaRow := FixedRows to RowCount - 1 do:
                    if SelectCell ( DeltaCol , DeltaRow ) then:
                        // found one selectable cell
                        MoveNextSelectable ( False , DeltaCol , DeltaRow )
                        exit
            // user has created weird situation.
            // can't do more about it.

    finally:
        FAutoAdvance := OldAA

procedure TCustomGrid . MoveSelection:
    if Assigned ( OnSelection ) then:
        OnSelection ( Self , FCol , FRow )

procedure TCustomGrid . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FTitleImageList ) then:
        FTitleImageList := nil
        Invalidate

procedure TCustomGrid . BeginUpdate:
    Inc ( FUpdateCount )

function TCustomGrid . BoxRect ( ALeft , ATop , ARight , ABottom : Longint ) : TRect:
    if ARight < ALeft then:
        SwapInt ( ALeft , ARight )
    if ABottom < ATop then:
        SwapInt ( ATop , ABottom )

    Result := CellRect ( ALeft , ATop )
    Result . BottomRight := CellRect ( ARight , ABottom ) . BottomRight

    IntersectRect ( Result , Result , FGCache . VisibleGrid )

procedure TCustomGrid . CacheMouseDown ( const X , Y : Integer ):
    var
        ParentForm : TCustomForm
    FGCache . ClickMouse := Point ( X , Y )
    FGCache . ClickCell := MouseToCell ( FGCache . ClickMouse )
    if ( FGCache . HotGridZone = gzInvalid ) then:
        ParentForm := GetParentForm ( Self )
        if ( ParentForm <> nil ) and ParentForm . Active then:
            FGCache . HotGridZone := CellToGridZone ( FGCache . ClickCell . X , FGCache . ClickCell . Y )

procedure TCustomGrid . EndUpdate ( aRefresh : boolean = true ):
    Dec ( FUpdateCount )
    if ( FUpdateCount = 0 ) and aRefresh then:
        VisualChange

procedure TCustomGrid . EraseBackground ( DC : HDC ):
    //

function TCustomGrid . Focused : Boolean:
    Result := CanTab and ( HandleAllocated and ( FindOwnerControl ( GetFocus ) = Self ) or ( ( FEditor <> nil ) and FEditor . Visible and FEditor . Focused ) )

procedure TCustomGrid . InvalidateCell ( aCol , aRow : Integer ):
    InvalidateCell ( ACol , ARow , False )

function TCustomGrid . HasMultiSelection : Boolean:
    Result := ( goRangeSelect in Options ) and ( FRangeSelectMode = rsmMulti ) and ( Length ( FSelections ) > 0 )

procedure TCustomGrid . InvalidateCell ( aCol , aRow : Integer ; Redraw : Boolean ):
    var
        R : TRect
    {$IfDef dbgPaint}
    DebugLn ( [ 'InvalidateCell Col=' , aCol , ' Row=' , aRow , ' Redraw=' , Redraw ] )
    {$Endif}
    if HandleAllocated and ( IsCellVisible ( aCol , aRow ) or IsFixedCellVisible ( aCol , aRow ) ) then:
        R := CellRect ( aCol , aRow )
        InvalidateRect ( Handle , @ R , Redraw )

procedure TCustomGrid . InvalidateRange ( const aRange : TRect ):
    var
        RIni , RFin : TRect
    if not HandleAllocated then:
        exit
    RIni := CellRect ( aRange . Left , aRange . Top )
    RFin := CellRect ( aRange . Right , aRange . Bottom )
    if UseRightToLeftAlignment then:
        RIni . Left := RFin . Left
    else:
        RIni . Right := RFin . Right
    RIni . Bottom := RFin . Bottom
    InvalidateRect ( Handle , @ RIni , False )

procedure TCustomGrid . InvalidateGrid:
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomGrid . Invalidate:
    if FUpdateCount = 0 then:
        {$IfDef dbgPaint}
        DebugLn ( 'Invalidate' )
        {$Endif}
        inherited Invalidate

procedure TCustomGrid . EditingDone:
    if not FEditorShowing then:
        inherited EditingDone

function TCustomGrid . EditorGetValue ( validate : boolean = false ) : boolean:
    var
        CurValue , NewValue : string
    result := true
    if ( ( [ csDesigning , csDestroying ] * ComponentState ) = [ ] ) and ( Editor <> nil ) and Editor . Visible then:

        if validate then:
            CurValue := GetCells ( FCol , FRow )
            NewValue := CurValue
            result := ValidateEntry ( FCol , FRow , FEditorOldValue , NewValue )
            if ( CurValue <> NewValue ) then:
                SetEditText ( FCol , FRow , NewValue )
                if result then:
                    EditorHide
                else:
                    EditorDoSetValue
                exit

        if result then:
            EditorDoGetValue
            EditorHide

procedure TCustomGrid . EditorSetValue:
    if not ( csDesigning in ComponentState ) then:
        EditorPos
        EditordoSetValue

procedure TCustomGrid . EditorHide:
    var
        WasFocused : boolean
    if not EditorLocked and ( Editor <> nil ) and Editor . Visible then:
        FEditorMode := False
        FGridState := gsNormal
        if Editor . Parent <> nil then:
            // May be nil when the form is closing.
            WasFocused := Editor . Focused
            {$ifdef dbgGrid}
            DebugLnEnter ( 'EditorHide [' , Editor . ClassName , '] INIT FCol=' , IntToStr ( FCol ) , ' FRow=' , IntToStr ( FRow ) )
            {$endif}
            LockEditor
            try:
                DoEditorHide
            finally:
                if WasFocused then:
                    SetFocus
                UnLockEditor
            {$ifdef dbgGrid}
            DebugLnExit ( 'EditorHide END' )
            {$endif}

function TCustomGrid . EditorLocked : boolean:
    Result := FEditorHidingCount <> 0

function TCustomGrid . EditingAllowed ( ACol : Integer = - 1 ) : Boolean:
    var
        C : TGridColumn
    Result := ( goEditing in options ) and IsColumnIndexValid ( ACol ) and ( RowCount > FixedRows )
    if Result and Columns . Enabled then:
        C := ColumnFromGridColumn ( ACol )
        Result := ( C <> nil ) and ( not C . ReadOnly )

procedure TCustomGrid . EditorShow ( const SelAll : boolean ):
    if ( [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] ) or ( not Enabled ) or ( not IsVisible ) or ( not HandleAllocated ) then:
        Exit

    if EditingAllowed ( FCol ) and CanEditShow and ( not FEditorShowing ) and ( Editor <> nil ) and ( not Editor . Visible ) and ( not EditorLocked ) then:
        {$ifdef dbgGrid}
        DebugLnEnter ( 'EditorShow [' , Editor . ClassName , '] INIT FCol=' , IntToStr ( FCol ) , ' FRow=' , IntToStr ( FRow ) )
        {$endif}
        FEditorMode := True
        FEditorOldValue := GetCells ( FCol , FRow )
        FEditorShowing := True
        doEditorShow
        FEditorShowing := False
        if SelAll then:
            EditorSelectAll
        FGridState := gsNormal
        {$ifdef dbgGrid}
        DebugLnExit ( 'EditorShow END' )
        {$endif}

procedure TCustomGrid . EditorShowInCell ( const aCol , aRow : Integer ):
    var
        OldCol , OldRow : Integer
    OldCol := FCol
    OldRow := FRow
    try:
        EditorGetValue
        FCol := aCol
        FRow := aRow
        SelectEditor
        EditorShow ( True )
    finally:
        if ( FCol = aCol ) and ( FRow = aRow ) then:
            // Current col,row didn't change, restore old ones
            FCol := OldCol
            FRow := OldRow

procedure TCustomGrid . EditorTextChanged ( const aCol , aRow : Integer ; const aText : string ):
    SetEditText ( aCol , aRow , aText )

procedure TCustomGrid . EditorWidthChanged ( aCol , aWidth : Integer ):
    EditorPos

function TCustomGrid . FirstGridColumn : integer:
    result := FixedCols

procedure TCustomGrid . FixDesignFontsPPI ( const ADesignTimePPI : Integer ):
    var
        LTitleFontIsDefault : Boolean
        I : Integer
    inherited FixDesignFontsPPI ( ADesignTimePPI )

    LTitleFontIsDefault := FTitleFontIsDefault
    DoFixDesignFontPPI ( TitleFont , ADesignTimePPI )
    FTitleFontIsDefault := LTitleFontIsDefault
    for I := 0 to FColumns . Count - 1 do:
        FColumns [ I ] . FixDesignFontsPPI ( ADesignTimePPI )

function TCustomGrid . FixedGrid : boolean:
    result := ( FixedCols = ColCount ) or ( FixedRows = RowCount )

procedure TCustomGrid . FontChanged ( Sender : TObject ):
    FRealizedDefRowHeight := 0
    FRealizedDefColWidth := 0
    InvalidateRowSizes
    // the default row height is computed from the font
    if csCustomPaint in ControlState then:
        Canvas . Font := Font
    else:
        inherited FontChanged ( Sender )
        if FColumns . Enabled then:
            FColumns . FontChanged
        if FTitleFontIsDefault then:
            FTitleFont . Assign ( Font )
            FTitleFontIsDefault := True

procedure TCustomGrid . EditorPos:
    var
        msg : TGridMessage
        CellR , editorBounds : TRect
        PosValid : Boolean

    procedure CalcEditorBounds ( aEditor : TWinControl ; var refRect : TRect ):
        var
            handled : Boolean = False
        if ( aEditor = FStringEditor ) and ( EditorBorderStyle = bsNone ) then:
            refRect := TWSCustomGridClass ( WidgetSetClass ) . GetEditorBoundsFromCellRect ( Canvas , refRect , GetColumnLayout ( FCol , False ) )
            handled := True
        else if ( aEditor = FPickListEditor ) then:
            handled := TWSCustomGridClass ( WidgetSetClass ) . GetPickListEditorBoundsFromCellRect ( Canvas , refRect , GetColumnLayout ( FCol , False ) )

        if NOT handled then:
            AdjustInnerCellRect ( refRect )

    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorPos INIT' )
    {$endif}
    if HandleAllocated and ( FEditor <> nil ) then:

        // Make sure to use the grid font, not that of the title (issue #38203).
        Canvas . Font := GetColumnFont ( FCol , False )

        // send editor position
        Msg . LclMsg . msg := GM_SETPOS
        Msg . Grid := Self
        Msg . Col := FCol
        Msg . Row := FRow
        FEditor . Dispatch ( Msg )

        // send editor bounds
        PosValid := ColRowToOffset ( True , True , FCol , CellR . Left , CellR . Right ) and ColRowToOffSet ( False , True , FRow , CellR . Top , CellR . Bottom )
        if not PosValid then:
            // Can't position editor; ensure sane values
            CellR := Rect ( 0 , 0 , FEditor . Width , FEditor . Height )

        if not PosValid or ( CellR . Top < FGCache . FixedHeight ) or ( CellR . Top > FGCache . ClientHeight ) or ( UseRightToLeftAlignment and ( ( CellR . Right - 1 > FlipX ( FGCache . FixedWidth ) ) or ( CellR . Right < 0 ) ) ) or ( not UseRightToLeftAlignment and ( ( CellR . Left < FGCache . FixedWidth ) or ( CellR . Left > FGCache . ClientWidth ) ) ) then:
            // if editor will be out of sight, make the out of sight coords fixed
            // this should avoid range check errors on widgetsets that can't handle
            // high control coords (like GTK2)
            CellR := Bounds ( - FEditor . Width - 100 , - FEditor . Height - 100 , CellR . Right - CellR . Left , CellR . Bottom - CellR . Top )

        if FEditorOptions and EO_AUTOSIZE = EO_AUTOSIZE then:
            CalcEditorBounds ( FEditor , CellR )
            FEditor . BoundsRect := CellR
        else:
            if FEditor = FButtonStringEditor then:
                // here we ensure that FStringEditor which is the ActiveControl in
                // FButtonStringEditor get its bounds right
                editorBounds := CellR
                CalcEditorBounds ( FStringEditor , editorBounds )
                FStringEditor . BoundsRect := editorBounds
            Msg . LclMsg . msg := GM_SETBOUNDS
            Msg . CellRect := CellR
            Msg . Grid := Self
            Msg . Col := FCol
            Msg . Row := FRow
            FEditor . Dispatch ( Msg )
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorPos END' )
    {$endif}

procedure TCustomGrid . EditorSelectAll:
    var
        Msg : TGridMessage
    {$ifdef dbgGrid}
    DebugLn ( 'EditorSelectALL INIT' )
    {$endif}
    if FEditor <> nil then:
        if FEditorOptions and EO_SELECTALL = EO_SELECTALL then:
            Msg . LclMsg . msg := GM_SELECTALL
            FEditor . Dispatch ( Msg )
    {$ifdef dbgGrid}
    DebugLn ( 'EditorSelectALL END' )
    {$endif}

procedure TCustomGrid . EditordoGetValue:
    var
        msg : TGridMessage
    if ( FEditor <> nil ) and FEditor . Visible then:
        Msg . LclMsg . msg := GM_GETVALUE
        Msg . grid := Self
        Msg . Col := FCol
        Msg . Row := FRow
        Msg . Value := GetCells ( FCol , FRow )
        FEditor . Dispatch ( Msg )
        SetEditText ( Msg . Col , Msg . Row , Msg . Value )

procedure TCustomGrid . EditordoResetValue:
    var
        msg : TGridMessage
    if ( FEditor <> nil ) and FEditor . Visible then:
        Msg . LclMsg . msg := GM_SETVALUE
        Msg . grid := Self
        Msg . Col := FCol
        Msg . Row := FRow
        Msg . Value := FEditorOldValue
        FEditor . Dispatch ( Msg )
        SetEditText ( Msg . Col , Msg . Row , Msg . Value )

procedure TCustomGrid . EditordoSetValue:
    var
        msg : TGridMessage
    if FEditor <> nil then:
        // Set the editor mask
        Msg . LclMsg . msg := GM_SETMASK
        Msg . Grid := Self
        Msg . Col := FCol
        Msg . Row := FRow
        Msg . Value := GetEditMask ( FCol , FRow )
        FEditor . Dispatch ( Msg )
        // Set the editor value
        Msg . LclMsg . msg := GM_SETVALUE
        Msg . Grid := Self
        Msg . Col := FCol
        Msg . Row := FRow
        Msg . Value := GetEditText ( Fcol , FRow )
        FEditor . Dispatch ( Msg )

function TCustomGrid . EditorCanAcceptKey ( const ch : TUTF8Char ) : boolean:
    result := True

function TCustomGrid . EditorIsReadOnly : boolean:
    result := GetColumnReadonly ( Col )

procedure TCustomGrid . GetAutoFillColumnInfo ( const Index : Integer ; var aMin , aMax , aPriority : Integer ):
    var
        C : TGridColumn
    aMin := DEFMINSIZE
    aMax := DEFMAXSIZE
    if Index < FixedCols then:
        APriority := 0
    else if Columns . Enabled then:
        C := ColumnFromGridColumn ( Index )
        if C <> nil then:
            aMin := C . MinSize
            aMax := C . MaxSize
            aPriority := C . SizePriority
        else:
            APriority := 1
    else:
        APriority := 1

function TCustomGrid . GetCellHintText ( ACol , ARow : Integer ) : string:
    Result := ''
    if Assigned ( FOnGetCellHint ) then:
        FOnGetCellHint ( self , ACol , ARow , result )

function TCustomGrid . GetTruncCellHintText ( ACol , ARow : Integer ) : string:
    Result := GetCells ( ACol , ARow )
    if Assigned ( FOnGetCellHint ) and ( FCellHintPriority = chpTruncOnly ) then:
        FOnGetCellHint ( self , ACol , ARow , result )

function TCustomGrid . GetCells ( ACol , ARow : Integer ) : string:
    result := ''

procedure TCustomGrid . EditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorKeyDown Key=' , dbgs ( Key ) , ' INIT' )
    {$endif}
    FEditorKey := True
    // Just a flag to see from where the event comes
    KeyDown ( Key , shift )
    FEditorKey := False
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorKeyDown Key=' , dbgs ( Key ) , ' END' )
    {$endif}

procedure TCustomGrid . EditorKeyPress ( Sender : TObject ; var Key : Char ):
    var
        AChar : TUTF8Char
        {$ifdef dbgGrid}
    function PrintKey : String:
        Result := Dbgs ( ord ( key ) ) + ' $' + IntToHex ( ord ( key ) , 2 )
        if Key > #31 then:
            Result := Key + ' ' + Result
    {$endif}
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorKeyPress: INIT Key=' , PrintKey )
    {$Endif}
    FEditorKey := True
    KeyPress ( Key )
    // grid must get all keypresses, even if they are from the editor
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorKeyPress: inter Key=' , PrintKey )
    {$Endif}
    case Key of:
        #0 , ^C , ^V , ^X:;

        ^M:
            Include ( FGridFlags , gfEditingDone )
            if not MoveNextAuto ( GetKeyState ( VK_SHIFT ) < 0 ) then:
                ResetEditor
            Exclude ( FGridFlags , gfEditingDone )
            Key := #0

        else:
            AChar := Key
            if not EditorCanAcceptKey ( AChar ) or EditorIsReadOnly then:
                Key := #0
            else:
                Key := AChar [ 1 ]
    FEditorKey := False
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorKeyPress: END Key=' , PrintKey )
    {$Endif}

procedure TCustomGrid . EditorUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    FEditorKey := True
    UTF8KeyPress ( UTF8Key )
    FEditorKey := false

procedure TCustomGrid . EditorKeyUp ( Sender : TObject ; var key : Word ; shift : TShiftState ):
    FEditorKey := True
    KeyUp ( Key , Shift )
    FEditorKey := False

procedure TCustomGrid . SelectEditor:
    var
        aEditor : TWinControl
    {$ifdef DbgGrid}
    DebugLnEnter ( 'TCustomGrid.SelectEditor INIT' )
    {$endif}
    aEditor := GetDefaultEditor ( Col )
    if EditingAllowed ( FCol ) and Assigned ( OnSelectEditor ) then:
        // in some situations there are only non-selectable cells
        // if goAlwaysShowEditor is on set initially editor to nil,
        // user can modify this value in OnSelectEditor if needed
        if not SelectCell ( FCol , FRow ) then:
            aEditor := nil
        OnSelectEditor ( Self , fCol , FRow , aEditor )
    if aEditor <> Editor then:
        Editor := aEditor
    if Assigned ( Editor ) and not Assigned ( Editor . Popupmenu ) then:
        Editor . PopupMenu := PopupMenu
    {$ifdef DbgGrid}
    DebugLnExit ( 'TCustomGrid.SelectEditor END' )
    {$endif}

function TCustomGrid . EditorAlwaysShown : Boolean:
    Result := EditingAllowed ( FCol ) and ( goAlwaysShowEditor in Options ) and not FixedGrid

//
procedure TCustomGrid . FixPosition ( IsColumn : Boolean ; aIndex : Integer ):
    var
        OldCol , OldRow : Integer

    procedure FixSelection:
        if FRow > FRows . Count - 1 then:
            FRow := FRows . Count - 1
        else if ( FRow < FixedRows ) and ( FixedRows < FRows . Count ) then:
            FRow := FixedRows
        if FCol > FCols . Count - 1 then:
            FCol := FCols . Count - 1
        else if ( FCol < FixedCols ) and ( FixedCols < FCols . Count ) then:
            FCol := FixedCols
    procedure FixTopLeft:
        var
            oldTL : TPoint
            VisCount : Integer
        OldTL := FTopLeft
        VisCount := FGCache . VisibleGrid . Right - FGCache . VisibleGrid . Left + 1
        if OldTL . X + VisCount > FCols . Count then:
            OldTL . X := FCols . Count - VisCount
            if OldTL . X < FixedCols then:
                OldTL . X := FixedCols
        VisCount := FGCache . VisibleGrid . Bottom - FGCache . VisibleGrid . Top + 1
        if OldTL . Y + VisCount > FRows . Count then:
            OldTL . Y := FRows . Count - VisCount
            if OldTL . Y < FixedRows then:
                OldTL . Y := FixedRows
        if ( OldTL <> FTopLeft ) then:
            fTopLeft := OldTL
            //DebugLn('TCustomGrid.FixPosition ',DbgSName(Self),' FTopLeft=',dbgs(FTopLeft));
            topleftChanged
    procedure FixEditor:
        var
            ColRow : Integer
        if FixedGrid then:
            EditorMode := False
            exit
        if IsColumn then:
            ColRow := OldCol
        else:
            ColRow := OldRow
        {$ifdef dbgeditor}
        DebugLn ( 'FixEditor: aIndex=%d ColRow=%d EditorMode=%s' , [ aIndex , ColRow , dbgs ( EditorMode ) ] )
        {$endif}
        // Changed index is same as current colrow, new colrow may change
        if AIndex = ColRow then:
            EditorMode := False
            if EditorAlwaysShown then:
                SelectEditor
                EditorMode := True
        // Changed index in before current colrow, just translate editor
        else if ( AIndex < ColRow ) and EditorMode then:
            if IsColumn then:
                AdjustEditorBounds ( ColRow - 1 , OldRow )
            else:
                AdjustEditorBounds ( OldCol , ColRow - 1 )
        // else: changed index is after current colrow, it doesn't affect editor
    OldCol := Col
    OldRow := Row
    FixTopleft
    FixSelection
    CheckPosition
    UpdateSelectionRange
    VisualChange
    FixEditor

procedure TCustomGrid . FixScroll:
    var
        OldColOffset : Integer
        OldTopLeft : TPoint
    // TODO: fix rows too
    // column handling
    if FGCache . OldMaxTopLeft . x <> FGCache . MaxTopLeft . x then:
        // keeping FullVisibleGrid try to find a better topleft. We care are only
        // if the grid is smaller than before, comparing GridWidth should work also
        // but MaxTopLeft has better granularity
        if FGCache . MaxTopLeft . x < FGCache . OldMaxTopLeft . x then:
            OldColOffset := FGCache . TLColOff
            OldTopLeft := fTopLeft
            FGCache . TLColOff := 0
            fTopleft . x := FixedCols
            if not ScrollToCell ( FGCache . FullVisibleGrid . Right , Row , True ) then:
                // target cell is now visible ....
                if OldTopLeft . x <> fTopLeft . x then:
                    // but the supposed startig left col is not the same as the current one
                    doTopleftChange ( False )
                else:
                    FGCache . TLColOff := OldColOffset
                    fTopLeft := OldTopLeft

procedure TCustomGrid . EditorShowChar ( Ch : TUTF8Char ):
    SelectEditor
    if FEDitor <> nil then:
        if EditorCanAcceptKey ( ch ) and not EditorIsReadOnly then:
            EditorShow ( true )
            TWSCustomGridClass ( WidgetSetClass ) . SendCharToEditor ( Editor , Ch )
            //this method bypasses Self.KeyDown and therefore will not reset FRowAutoInserted there
            //So, set it to false, unless pressing a backspace caused the editor to pop-up
            if ( Ch <> ^H ) then:
                FRowAutoInserted := False

procedure TCustomGrid . EditorSetMode ( const AValue : Boolean ):
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorSetMode=' , dbgs ( Avalue ) , ' INIT' )
    {$endif}
    if not AValue then:
        EditorHide
    else:
        EditorShow ( false )
    {$ifdef dbgGrid}
    DebugLn ( 'Grid.EditorSetMode END' )
    {$endif}

function TCustomGrid . GetSelectedColor : TColor:
    Result := FSelectedColor

function TCustomGrid . GetTitleShowPrefix ( Column : Integer ) : boolean:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        result := C . Title . PrefixOption <> poNone
    else:
        result := false

function TCustomGrid . GridColumnFromColumnIndex ( ColumnIndex : Integer ) : Integer:
    result := ColumnIndex + FirstGridColumn
    if Result > ColCount - 1 then:
        Result := - 1

procedure TCustomGrid . GridMouseWheel ( Shift : TShiftState ; Delta : Integer ):
    // Ctrl-key is to support horiz scrolling with basic mouse
    if ssCtrl in Shift then:
        MoveNextSelectable ( true , Delta , 0 )
    else:
        MoveNextSelectable ( true , 0 , Delta )

function TCustomGrid . GetEditMask ( ACol , ARow : Longint ) : string:
    result := ''

function TCustomGrid . GetEditText ( ACol , ARow : Longint ) : string:
    result := ''

function TCustomGrid . GetColumnAlignment ( Column : Integer ; ForTitle : Boolean ) : TAlignment:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        if ForTitle then:
            Result := C . Title . Alignment
        else:
            Result := C . Alignment
    else:
        result := GetDefaultColumnAlignment ( Column )

function TCustomGrid . GetColumnColor ( Column : Integer ; ForTitle : Boolean ) : TColor:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        if ForTitle then:
            result := C . Title . Color
        else:
            result := C . Color
    else if ForTitle then:
        result := FixedColor
    else:
        result := Self . Color

function TCustomGrid . GetColumnFont ( Column : Integer ; ForTitle : Boolean ) : TFont:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        if ForTitle then:
            Result := C . Title . Font
        else:
            Result := C . Font
    else:
        if ForTitle then:
            Result := TitleFont
        else:
            Result := Self . Font

function TCustomGrid . GetColumnLayout ( Column : Integer ; ForTitle : boolean ) : TTextLayout:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        if ForTitle then:
            Result := C . Title . Layout
        else:
            Result := C . Layout
    else:
        result := GetDefaultColumnLayout ( Column )

function TCustomGrid . GetColumnReadonly ( Column : Integer ) : boolean:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        result := C . ReadOnly
    else:
        result := GetDefaultColumnReadOnly ( Column )

function TCustomGrid . GetColumnTitle ( Column : Integer ) : string:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        Result := C . Title . Caption
    else:
        result := GetDefaultColumnTitle ( Column )

function TCustomGrid . GetColumnWidth ( Column : Integer ) : Integer:
    var
        C : TGridColumn
    C := ColumnFromGridColumn ( Column )
    if C <> nil then:
        Result := C . Width
    else:
        Result := GetDefaultColumnWidth ( Column )

// return the relative cell coordinate of the next cell
// considering AutoAdvance property and selectable cells.
function TCustomGrid . GetDeltaMoveNext ( const Inverse : boolean ; var ACol , ARow : Integer ; const AAutoAdvance : TAutoAdvance ) : boolean:
    var

        DeltaCol , DeltaRow : Integer

    function CalcNextStep : boolean:
        var
            aa : TAutoAdvance
            cCol , cRow : Integer

        DeltaCol := 0
        DeltaRow := 0

        aa := AAutoAdvance
        if Inverse then:
            case aa of:
                aaRight:
                    aa := aaLeft
                aaLeft:
                    aa := aaRight
                aaRightDown:
                    aa := aaLeftUp
                aaLeftDown:
                    aa := aaRightUp
                aaRightUP:
                    aa := aaLeftDown
                aaLeftUP:
                    aa := aaRightDown

        case aa of:
            aaRight:
                DeltaCol := 1

            aaLeft:
                DeltaCol := - 1

            aaDown:
                DeltaRow := 1

            aaRightDown:
                if ACol < ColCount - 1 then:
                    DeltaCol := 1
                else:
                    DeltaCol := FixedCols - ACol
                    DeltaRow := 1

            aaRightUP:
                if ACol < ColCount - 1 then:
                    DeltaCol := 1
                else:
                    DeltaCol := FixedCols - ACol
                    DeltaRow := - 1

            aaLeftUP:
                if ACol > FixedCols then:
                    DeltaCol := - 1
                else:
                    DeltaCol := ColCount - 1 - ACol
                    DeltaRow := - 1

            aaLeftDown:
                if ACol > FixedCols then:
                    DeltaCol := - 1
                else:
                    DeltaCol := ColCount - 1 - ACol
                    DeltaRow := 1

        CCol := ACol + DeltaCol
        CRow := ARow + DeltaRow

        // is CCol,CRow within range?
        result := ( CCol <= ColCount - 1 ) and ( CCol >= FixedCols ) and ( CRow <= RowCount - 1 ) and ( CRow >= FixedRows )

    ACol := FCol
    ARow := FRow

    result := False

    if AAutoAdvance = aaNone then:
        ACol := 0
        ARow := 0
        exit
        // quick case, no auto movement allowed

    if [ goRowSelect , goRelaxedRowSelect ] * Options = [ goRowSelect ] then:
        if Inverse then:
            ACol := FixedCols
        else:
            ACol := ColCount - 1

    // browse the grid in autoadvance order
    while CalcNextStep do:
        ACol := ACol + DeltaCol
        ARow := ARow + DeltaRow
        // is cell ACol,ARow selectable?
        result := SelectCell ( ACol , ARow )
        if Result then:
            break

    if result then:
        // return relative position
        ACol := ACol - FCol
        ARow := ARow - FRow
    else:
        // no available next cell, return delta anyway
        ACol := DeltaCol
        ARow := DeltaRow

function TCustomGrid . GetDefaultColumnAlignment ( Column : Integer ) : TAlignment:
    result := DefaultTextStyle . Alignment

function TCustomGrid . GetDefaultEditor ( Column : Integer ) : TWinControl:
    var
        C : TGridColumn
        bs : TColumnButtonStyle
    result := nil
    if EditingAllowed ( Col ) then:
        C := ColumnFromGridColumn ( Column )
        if C <> nil then:
            bs := C . ButtonStyle
            if ( bs = cbsAuto ) and ( C . PickList <> nil ) and ( C . PickList . Count > 0 ) then:
                bs := cbsPicklist
        else:
            bs := cbsAuto

        result := EditorByStyle ( Bs )

        // by default do the editor setup here
        // if user wants to change our setup, this can
        // be done in OnSelectEditor
        if ( bs = cbsPickList ) and ( C <> nil ) and ( C . PickList <> nil ) and ( result = FPicklistEditor ) then:
            FPickListEditor . Items . Assign ( C . PickList )
            FPickListEditor . DropDownCount := C . DropDownRows

function TCustomGrid . GetDefaultRowHeight : integer:
    var
        TmpCanvas : TCanvas
    tmpCanvas := GetWorkingCanvas ( Canvas )
    tmpCanvas . Font := Font
    tmpCanvas . Font . PixelsPerInch := Font . PixelsPerInch
    result := tmpCanvas . TextHeight ( 'Fj' ) + 7
    if tmpCanvas <> Canvas then:
        FreeWorkingCanvas ( tmpCanvas )

function TCustomGrid . GetGridDrawState ( ACol , ARow : Integer ) : TGridDrawState:
    Result := [ ]
    if ARow < FFixedRows then:
        include ( Result , gdFixed )
    else:
        if ( aCol = FCol ) and ( aRow = FRow ) then:
            Result := Result + [ gdFocused , gdSelected ]
        else if IsCellSelected [ aCol , aRow ] then:
            include ( Result , gdSelected )
    if ( aRow = FRow ) and ( goRowHighlight in FOptions ) and not ( gdFixed in Result ) then:
        Result := Result + [ gdRowHighlight ]
    with FGCache do:
        if ( ACol = HotCell . x ) and ( ARow = HotCell . y ) and not IsPushCellActive ( ) then:
            Include ( Result , gdHot )
        if ClickCellPushed and ( ACol = PushedCell . x ) and ( ARow = PushedCell . y ) then:
            Include ( Result , gdPushed )

function TCustomGrid . GetScrollBarPosition ( Which : integer ) : Integer:
    var
        ScrollInfo : TScrollInfo
    if HandleAllocated then:
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_POS
        GetScrollInfo ( Handle , Which , ScrollInfo )
        Result := ScrollInfo . nPos
    else:
        Result := 0

function TCustomGrid . GetDefaultColumnWidth ( Column : Integer ) : Integer:
    Result := FDefColWidth

function TCustomGrid . GetDefaultColumnLayout ( Column : Integer ) : TTextLayout:
    result := DefaultTextStyle . Layout

function TCustomGrid . GetDefaultColumnReadOnly ( Column : Integer ) : boolean:
    result := false

function TCustomGrid . GetDefaultColumnTitle ( Column : Integer ) : string:
    result := ''

procedure TCustomGrid . SetEditText ( ACol , ARow : Longint ; const Value : string ):

function TCustomGrid . CanGridAcceptKey ( Key : Word ; Shift : TShiftState ) : Boolean:
    Result := True

procedure TCustomGrid . SetSelectedColor ( const AValue : TColor ):
    if FSelectedColor <> AValue then:
        FSelectedColor := AValue
        Invalidate

procedure TCustomGrid . SetFadeUnfocusedSelection ( const AValue : boolean ):
    if FFadeUnfocusedSelection <> AValue then:
        FFadeUnfocusedSelection := AValue
        if not Focused then:
            Invalidate

procedure TCustomGrid . SetFixedcolor ( const AValue : TColor ):
    if FFixedColor <> AValue then:
        FFixedColor := Avalue
        Invalidate

function TCustomGrid . GetFixedcolor : TColor:
    result := FFixedColor

function TCustomGrid . GetFirstVisibleColumn : Integer:
    result := FixedCols
    while ( result < ColCount ) and ( ColWidths [ result ] = 0 ) do:
        inc ( result )
    // extreme case may return colcount

function TCustomGrid . GetFirstVisibleRow : Integer:
    result := FixedRows
    while ( result < RowCount ) and ( RowHeights [ result ] = 0 ) do:
        inc ( result )
    // ditto

function TCustomGrid . GetLastVisibleColumn : Integer:
    result := ColCount - 1
    while ( result >= 0 ) and ( ColWidths [ result ] = 0 ) do:
        dec ( result )
    // extreme case may return -1

function TCustomGrid . GetLastVisibleRow : Integer:
    result := RowCount - 1
    while ( result >= 0 ) and ( RowHeights [ result ] = 0 ) do:
        dec ( result )
    // ditto

procedure TCustomGrid . ColWidthsChanged:
    //
procedure TCustomGrid . RowHeightsChanged:
    //

function TCustomGrid . RTLSign : Integer:
    const
        cRTLSign : array [ TBiDiMode ] of Integer = ( 1 , - 1 , 1 , 1 )
    Result := cRTLSign [ BiDiMode ]

procedure TCustomGrid . SaveColumns ( cfg : TXMLConfig ; Version : integer ):
    var
        Path , cPath : string
        i : Integer
        c : TGridColumn
    Path := 'grid/design/columns/'
    cfg . SetValue ( Path + 'columnsenabled' , True )
    cfg . SetValue ( Path + 'columncount' , columns . Count )
    for i := 0 to columns . Count - 1 do:
        c := Columns [ i ]
        cPath := Path + 'column' + IntToStr ( i )
        cfg . setValue ( cPath + '/index/value' , c . Index )
        if c . IsWidthStored then:
            cfg . setValue ( cPath + '/width/value' , c . Width )
        if c . IsMinSizeStored then:
            cfg . SetValue ( cPath + '/minsize/value' , c . MinSize )
        if c . IsMaxSizeStored then:
            cfg . SetValue ( cPath + '/maxsize/value' , c . MaxSize )
        if c . IsAlignmentStored then:
            cfg . setValue ( cPath + '/alignment/value' , ord ( c . Alignment ) )
        if c . IsLayoutStored then:
            cfg . setValue ( cPath + '/layout/value' , ord ( c . Layout ) )
        cfg . setValue ( cPath + '/buttonstyle/value' , ord ( c . ButtonStyle ) )
        if c . IsColorStored then:
            cfg . setValue ( cPath + '/color/value' , colortostring ( c . Color ) )
        if c . IsValueCheckedStored then:
            cfg . setValue ( cPath + '/valuechecked/value' , c . ValueChecked )
        if c . IsValueUncheckedStored then:
            cfg . setValue ( cPath + '/valueunchecked/value' , c . ValueUnChecked )
        if c . PickList . Count > 0 then:
            cfg . SetValue ( cPath + '/picklist/value' , c . PickList . CommaText )
        if c . IsSizePriorityStored then:
            cfg . SetValue ( cPath + '/sizepriority/value' , c . SizePriority )
        if not c . IsDefaultFont then:
            CfgSetFontValue ( cfg , cPath + '/font' , c . Font )
        cfg . setValue ( cPath + '/title/caption/value' , c . Title . Caption )
        if not c . Title . IsDefaultFont then:
            CfgSetFontValue ( cfg , cPath + '/title/font' , c . Title . Font )
        if c . Title . IsAlignmentStored then:
            cfg . setValue ( cPath + '/title/alignment/value' , ord ( c . Title . Alignment ) )
        if c . Title . IsColorStored then:
            cfg . setValue ( cPath + '/title/color/value' , colortostring ( c . Title . Color ) )
        if c . Title . IsLayoutStored then:
            cfg . setValue ( cPath + '/title/layout/value' , ord ( c . Title . Layout ) )

        doSaveColumn ( self , c , - 1 , Cfg , Version , cPath )

procedure TCustomGrid . SaveContent ( cfg : TXMLConfig ):
    var
        i , j , k : Integer
        Path , tmpPath : string
    cfg . SetValue ( 'grid/version' , GRIDFILEVERSION )

    Cfg . SetValue ( 'grid/saveoptions/create' , soDesign in SaveOptions )
    if soDesign in SaveOptions then:
        Cfg . SetValue ( 'grid/design/columncount' , ColCount )
        Cfg . SetValue ( 'grid/design/rowcount' , RowCount )
        Cfg . SetValue ( 'grid/design/fixedcols' , FixedCols )
        Cfg . SetValue ( 'grid/design/fixedrows' , Fixedrows )
        Cfg . SetValue ( 'grid/design/defaultcolwidth' , DefaultColWidth )
        Cfg . SetValue ( 'grid/design/isdefaultcolwidth' , ord ( DefaultColWidthIsStored ) )
        Cfg . SetValue ( 'grid/design/defaultrowheight' , DefaultRowHeight )
        Cfg . SetValue ( 'grid/design/isdefaultrowheight' , ord ( DefaultRowHeightIsStored ) )
        Cfg . Setvalue ( 'grid/design/color' , ColorToString ( Color ) )

        if Columns . Enabled then:
            saveColumns ( cfg , GRIDFILEVERSION )
        else:
            j := 0
            for i := 0 to ColCount - 1 do:
                k := FCols [ i ]
                if ( k >= 0 ) and ( k <> DefaultColWidth ) then:
                    inc ( j )
                    tmpPath := 'grid/design/columns/column' + IntToStr ( j )
                    cfg . SetValue ( 'grid/design/columns/columncount' , j )
                    cfg . SetValue ( tmpPath + '/index' , i )
                    cfg . SetValue ( tmpPath + '/width' , k )
                    doSaveColumn ( self , nil , i , Cfg , GRIDFILEVERSION , tmpPath )

        j := 0
        for i := 0 to RowCount - 1 do:
            k := FRows [ i ]
            if ( k >= 0 ) and ( k <> DefaultRowHeight ) then:
                inc ( j )
                cfg . SetValue ( 'grid/design/rows/rowcount' , j )
                cfg . SetValue ( 'grid/design/rows/row' + IntToStr ( j ) + '/index' , i )
                cfg . SetValue ( 'grid/design/rows/row' + IntToStr ( j ) + '/height' , k )

        SaveGridOptions ( Cfg )

    Cfg . SetValue ( 'grid/saveoptions/position' , soPosition in SaveOptions )
    if soPosition in SaveOptions then:
        Cfg . SetValue ( 'grid/position/topleftcol' , ftopleft . x )
        Cfg . SetValue ( 'grid/position/topleftrow' , ftopleft . y )
        Cfg . SetValue ( 'grid/position/col' , fCol )
        Cfg . SetValue ( 'grid/position/row' , fRow )
        if goRangeSelect in Options then:
            Cfg . SetValue ( 'grid/position/selection/left' , Selection . left )
            Cfg . SetValue ( 'grid/position/selection/top' , Selection . top )
            Cfg . SetValue ( 'grid/position/selection/right' , Selection . right )
            Cfg . SetValue ( 'grid/position/selection/bottom' , Selection . bottom )

procedure TCustomGrid . SaveGridOptions ( cfg : TXMLConfig ):
    var
        Path : string
    Path := 'grid/design/options/'
    Cfg . SetValue ( Path + 'goFixedVertLine/value' , goFixedVertLine in options )
    Cfg . SetValue ( Path + 'goFixedHorzLine/value' , goFixedHorzLine in options )
    Cfg . SetValue ( Path + 'goVertLine/value' , goVertLine in options )
    Cfg . SetValue ( Path + 'goHorzLine/value' , goHorzLine in options )
    Cfg . SetValue ( Path + 'goRangeSelect/value' , goRangeSelect in options )
    Cfg . SetValue ( Path + 'goDrawFocusSelected/value' , goDrawFocusSelected in options )
    Cfg . SetValue ( Path + 'goRowSizing/value' , goRowSizing in options )
    Cfg . SetValue ( Path + 'goColSizing/value' , goColSizing in options )
    Cfg . SetValue ( Path + 'goRowMoving/value' , goRowMoving in options )
    Cfg . SetValue ( Path + 'goColMoving/value' , goColMoving in options )
    Cfg . SetValue ( Path + 'goEditing/value' , goEditing in options )
    Cfg . SetValue ( Path + 'goAutoAddRows/value' , goAutoAddRows in options )
    Cfg . SetValue ( Path + 'goTabs/value' , goTabs in options )
    Cfg . SetValue ( Path + 'goRowSelect/value' , goRowSelect in options )
    Cfg . SetValue ( Path + 'goAlwaysShowEditor/value' , goAlwaysShowEditor in options )
    Cfg . SetValue ( Path + 'goThumbTracking/value' , goThumbTracking in options )
    Cfg . SetValue ( Path + 'goColSpanning/value' , goColSpanning in options )
    cfg . SetValue ( Path + 'goRelaxedRowSelect/value' , goRelaxedRowSelect in options )
    cfg . SetValue ( Path + 'goDblClickAutoSize/value' , goDblClickAutoSize in options )
    Cfg . SetValue ( Path + 'goSmoothScroll/value' , goSmoothScroll in Options )
    Cfg . SetValue ( Path + 'goAutoAddRowsSkipContentCheck/value' , goAutoAddRowsSkipContentCheck in Options )
    Cfg . SetValue ( Path + 'goRowHighlight/value' , goRowHighlight in Options )
    Cfg . SetValue ( Path + 'goScrollToLastCol/value' , goScrollToLastCol in Options2 )
    Cfg . SetValue ( Path + 'goScrollToLastRow/value' , goScrollToLastRow in Options2 )

procedure TCustomGrid . LoadColumns ( cfg : TXMLConfig ; Version : integer ):
    var
        i , k : integer
        path , cPath , s : string
        c : TGridColumn
    Path := 'grid/design/columns/'
    k := cfg . getValue ( Path + 'columncount' , 0 )
    for i := 0 to k - 1 do:
        Columns . Add
    for i := 0 to k - 1 do:
        c := Columns [ i ]
        cPath := Path + 'column' + IntToStr ( i )
        c . index := cfg . getValue ( cPath + '/index/value' , i )
        s := cfg . GetValue ( cPath + '/width/value' , '' )
        if s <> '' then:
            c . Width := StrToIntDef ( s , DEFCOLWIDTH )
        c . MinSize := cfg . GetValue ( cPath + '/minsize/value' , DEFMINSIZE )
        c . MaxSize := cfg . GetValue ( cPath + '/maxsize/value' , DEFMAXSIZE )
        s := cfg . getValue ( cPath + '/alignment/value' , '' )
        if s <> '' then:
            c . Alignment := TAlignment ( StrToIntDef ( s , 0 ) )
        s := cfg . GetValue ( cPath + '/layout/value' , '' )
        if s <> '' then:
            c . Layout := TTextLayout ( StrToIntDef ( s , 0 ) )
        s := cfg . getValue ( cPath + '/buttonstyle/value' , '0' )
        c . ButtonStyle := TColumnButtonStyle ( StrToInt ( s ) )
        s := cfg . getValue ( cPath + '/color/value' , '' )
        if s <> '' then:
            c . Color := StringToColor ( s )
        s := cfg . getValue ( cPath + '/valuechecked/value' , '' )
        if s <> '' then:
            c . ValueChecked := s
        s := cfg . getValue ( cPath + '/valueunchecked/value' , '' )
        if s <> '' then:
            c . ValueUnChecked := s
        s := cfg . GetValue ( cPath + '/picklist/value' , '' )
        if s <> '' then:
            c . PickList . CommaText := s
        s := cfg . GetValue ( cPath + '/sizepriority/value' , '' )
        if s <> '' then:
            c . SizePriority := StrToIntDef ( s , 0 )
        s := cfg . GetValue ( cPath + '/font/name/value' , '' )
        if s <> '' then:
            cfgGetFontValue ( cfg , cPath + '/font' , c . Font )
        c . Title . Caption := cfg . getValue ( cPath + '/title/caption/value' , 'title ' + IntToStr ( i ) )
        s := cfg . GetValue ( cPath + '/title/font/name/value' , '' )
        if s <> '' then:
            cfgGetFontValue ( cfg , cPath + '/title/font' , c . Title . Font )
        s := cfg . getValue ( cPath + '/title/alignment/value' , '' )
        if s <> '' then:
            c . Title . Alignment := TAlignment ( StrToIntDef ( s , 0 ) )
        s := cfg . getValue ( cPath + '/title/color/value' , '' )
        if s <> '' then:
            c . Title . Color := StringToColor ( s )
        s := cfg . GetValue ( cPath + 'title/layout/value' , '' )
        if s <> '' then:
            c . Title . Layout := TTextLayout ( StrToIntDef ( s , 0 ) )

        doLoadColumn ( self , c , - 1 , cfg , version , cpath )

procedure TCustomGrid . LoadContent ( cfg : TXMLConfig ; Version : Integer ):
    var
        CreateSaved : Boolean
        i , j , k : Integer
        Path , tmpPath : string
    if soDesign in FSaveOptions then:
        CreateSaved := Cfg . GetValue ( 'grid/saveoptions/create' , false )
        if CreateSaved then:
            Clear
            Columns . Clear
            FixedCols := 0
            FixedRows := 0

            if cfg . getValue ( 'grid/design/columns/columnsenabled' , False ) then:
                LoadColumns ( cfg , version )
            else:
                ColCount := Cfg . GetValue ( 'grid/design/columncount' , 5 )

            RowCount := Cfg . GetValue ( 'grid/design/rowcount' , 5 )
            FixedCols := Cfg . GetValue ( 'grid/design/fixedcols' , 1 )
            FixedRows := Cfg . GetValue ( 'grid/design/fixedrows' , 1 )

            k := Cfg . GetValue ( 'grid/design/isdefaultrowheight' , - 1 )
            if k <> 0 then:
                DefaultRowheight := Cfg . GetValue ( 'grid/design/defaultrowheight' , - 1 )
            else:
                DefaultRowheight := - 1

            k := Cfg . GetValue ( 'grid/design/isdefaultcolwidth' , - 1 )
            if k <> 0 then:
                DefaultColWidth := Cfg . getValue ( 'grid/design/defaultcolwidth' , - 1 )
            else:
                DefaultColWidth := - 1

            try:
                Color := StringToColor ( cfg . GetValue ( 'grid/design/color' , 'clWindow' ) )
            except:

            if not Columns . Enabled then:
                Path := 'grid/design/columns/'
                k := cfg . getValue ( Path + 'columncount' , 0 )
                for i := 1 to k do:
                    tmpPath := Path + 'column' + IntToStr ( i )
                    j := cfg . getValue ( tmpPath + '/index' , - 1 )
                    if IsColumnIndexValid ( j ) then:
                        ColWidths [ j ] := cfg . getValue ( tmpPath + '/width' , - 1 )
                        doLoadColumn ( self , nil , j , Cfg , Version , tmpPath )

            Path := 'grid/design/rows/'
            k := cfg . getValue ( Path + 'rowcount' , 0 )
            for i := 1 to k do:
                j := cfg . getValue ( Path + 'row' + IntToStr ( i ) + '/index' , - 1 )
                if IsRowIndexValid ( j ) then:
                    RowHeights [ j ] := cfg . getValue ( Path + 'row' + IntToStr ( i ) + '/height' , - 1 )

            LoadGridOptions ( cfg , Version )

        CreateSaved := Cfg . GetValue ( 'grid/saveoptions/position' , false )
        if CreateSaved then:
            i := Cfg . GetValue ( 'grid/position/topleftcol' , - 1 )
            j := Cfg . GetValue ( 'grid/position/topleftrow' , - 1 )
            if CellToGridZone ( i , j ) = gzNormal then:
                TryScrollTo ( i , j , True , True )
            i := Cfg . GetValue ( 'grid/position/col' , - 1 )
            j := Cfg . GetValue ( 'grid/position/row' , - 1 )
            if IsColumnIndexVariable ( i ) and IsRowIndexVariable ( j ) then:
                MoveExtend ( false , i , j , True )
            if goRangeSelect in Options then:
                FRange . left := Cfg . getValue ( 'grid/position/selection/left' , FCol )
                FRange . Top := Cfg . getValue ( 'grid/position/selection/top' , FRow )
                FRange . Right := Cfg . getValue ( 'grid/position/selection/right' , FCol )
                FRange . Bottom := Cfg . getValue ( 'grid/position/selection/bottom' , FRow )

procedure TCustomGrid . LoadGridOptions ( cfg : TXMLConfig ; Version : Integer ):
    var
        Opt : TGridOptions
        Opt2 : TGridOptions2
        Path : string

    procedure GetValue ( optStr : string ; aOpt : TGridOption ):
        if Cfg . GetValue ( Path + OptStr + '/value' , False ) then:
            Opt := Opt + [ aOpt ]
    procedure GetValue2 ( optStr : string ; aOpt : TGridOption2 ):
        if Cfg . GetValue ( Path + OptStr + '/value' , False ) then:
            Opt2 := Opt2 + [ aOpt ]
    Opt := [ ]
    Opt2 := [ ]
    Path := 'grid/design/options/'
    GetValue ( 'goFixedVertLine' , goFixedVertLine )
    GetValue ( 'goFixedHorzLine' , goFixedHorzLine )
    GetValue ( 'goVertLine' , goVertLine )
    GetValue ( 'goHorzLine' , goHorzLine )
    GetValue ( 'goRangeSelect' , goRangeSelect )
    GetValue ( 'goDrawFocusSelected' , goDrawFocusSelected )
    GetValue ( 'goRowSizing' , goRowSizing )
    GetValue ( 'goColSizing' , goColSizing )
    GetValue ( 'goRowMoving' , goRowMoving )
    GetValue ( 'goColMoving' , goColMoving )
    GetValue ( 'goEditing' , goEditing )
    GetValue ( 'goAutoAddRows' , goAutoAddRows )
    GetValue ( 'goRowSelect' , goRowSelect )
    GetValue ( 'goTabs' , goTabs )
    GetValue ( 'goAlwaysShowEditor' , goAlwaysShowEditor )
    GetValue ( 'goThumbTracking' , goThumbTracking )
    GetValue ( 'goColSpanning' , goColSpanning )
    GetValue ( 'goRelaxedRowSelect' , goRelaxedRowSelect )
    GetValue ( 'goDblClickAutoSize' , goDblClickAutoSize )
    GetValue ( 'goAutoAddRowsSkipContentCheck' , goAutoAddRowsSkipContentCheck )
    GetValue ( 'goRowHighlight' , goRowHighlight )
    if Version >= 2 then:
        GetValue ( 'goSmoothScroll' , goSmoothScroll )
    GetValue2 ( 'goScrollToLastRow' , goScrollToLastRow )
    GetValue2 ( 'goScrollToLastCol' , goScrollToLastCol )

    Options := Opt
    Options2 := Opt2

procedure TCustomGrid . Loaded:
    inherited Loaded
    VisualChange

procedure TCustomGrid . LockEditor:
    inc ( FEditorHidingCount )
    {$ifdef dbgGrid}
    DebugLn ( '==> LockEditor: ' , dbgs ( FEditorHidingCount ) )
    {$endif}

constructor TCustomGrid . Create ( AOwner : TComponent ):
    // Inherited create Calls SetBounds->WM_SIZE->VisualChange so
    // fGrid needs to be created before that
    FCols := TIntegerList . Create
    FRows := TIntegerList . Create
    FGCache . AccumWidth := TIntegerList . Create
    FGCache . AccumHeight := TIntegerList . Create
    FGCache . ClickCell := point ( - 1 , - 1 )
    inherited Create ( AOwner )

    FVSbVisible := - 1
    FHSbVisible := - 1

    FColumns := CreateColumns

    FTitleFont := TFont . Create
    FTitleFont . OnChange := @ OnTitleFontChanged
    FTitleFontIsDefault := True

    FAutoAdvance := aaRight
    FTabAdvance := aaRightDown
    FAutoEdit := True
    FFocusRectVisible := True
    FDefaultDrawing := True
    FExtendedSelect := True
    FOptions := [ goFixedVertLine , goFixedHorzLine , goVertLine , goHorzLine , goRangeSelect , goSmoothScroll ]
    FScrollbars := ssAutoBoth
    fGridState := gsNormal
    FDefColWidth := - 1
    FDefRowHeight := - 1
    FGridLineColor := clSilver
    FFixedGridLineColor := cl3DDKShadow
    FGridLineStyle := psSolid
    FGridLineWidth := 1
    fFocusColor := clRed
    FFixedColor := clBtnFace
    FFixedHotColor := cl3DLight
    FSelectedColor := clHighlight
    FFadeUnfocusedSelection := false
    FDisabledFontColor := clGrayText
    FRange := Rect ( - 1 , - 1 , - 1 , - 1 )
    FDragDx := 3
    SetBounds ( 0 , 0 , 200 , 100 )
    ColCount := 5
    RowCount := 5
    FixedCols := 1
    FixedRows := 1
    Editor := nil
    FBorderColor := cl3DDKShadow
    FGridBorderStyle := bsSingle
    UpdateBorderStyle
    FIgnoreClick := False

    ParentColor := False
    Color := clWindow
    FAlternateColor := Color
    FAltColorStartNormal := true

    FDefaultTextStyle := Canvas . TextStyle
    FDefaultTextStyle . Wordbreak := False
    FDefaultTextStyle . SingleLine := True

    FCellHintPriority := chpAllNoDefault

    FButtonEditor := TButtonCellEditor . Create ( nil )
    FButtonEditor . Name := 'ButtonEditor'
    FButtonEditor . Caption := '...'
    FButtonEditor . Visible := False
    FButtonEditor . Width := 25
    FButtonEditor . ParentFont := False
    FButtonEditor . OnClick := @ EditButtonClicked

    FStringEditor := TStringCellEditor . Create ( nil )
    FStringEditor . name := 'StringEditor'
    FStringEditor . Text := ''
    FStringEditor . Visible := False
    FStringEditor . Align := alNone
    FStringEditor . BorderStyle := bsNone
    FStringEditor . ParentFont := False

    FPicklistEditor := TPickListCellEditor . Create ( nil )
    FPickListEditor . Name := 'PickListEditor'
    FPickListEditor . Visible := False
    FPickListEditor . AutoSize := False
    FPickListEditor . ParentFont := False

    FButtonStringEditor := TCompositeCellEditor . Create ( nil )
    FButtonStringEditor . Name := 'ButtonTextEditor'
    FButtonStringEditor . Visible := False
    FButtonStringEditor . ParentFont := False
    FButtonStringEditor . AddEditor ( FStringEditor , alCustom , true )
    FButtonStringEditor . AddEditor ( FButtonEditor , alRight , false )

    FFastEditing := True
    TabStop := True
    FAllowOutboundEvents := True

    FHeaderHotZones := [ gzFixedCols ]
    FHeaderPushZones := [ gzFixedCols ]
    ResetHotCell
    ResetPushedCell
    ResetLastMove
    FSortOrder := soAscending
    FSortColumn := - 1
    FAscImgInd := - 1
    FDescImgInd := - 1

    FValidateOnSetSelection := false

    FColRowDragIndicatorColor := clRed

    FSpecialCursors [ gcsColWidthChanging ] := crHSplit
    FSpecialCursors [ gcsRowHeightChanging ] := crVSplit
    FSpecialCursors [ gcsDragging ] := crMultiDrag

    varRubberSpace := Scale96ToScreen ( constRubberSpace )
    varCellPadding := Scale96ToScreen ( constCellPadding )
    varColRowBorderTolerance := Scale96ToScreen ( constColRowBorderTolerance )

destructor TCustomGrid . Destroy:
    {$Ifdef DbgGrid}
    DebugLn ( 'TCustomGrid.Destroy' )
    {$Endif}
    FreeThenNil ( FButtonStringEditor )
    FreeThenNil ( FPickListEditor )
    FreeThenNil ( FStringEditor )
    FreeThenNil ( FButtonEditor )
    FreeThenNil ( FColumns )
    FreeThenNil ( FGCache . AccumWidth )
    FreeThenNil ( FGCache . AccumHeight )
    FreeThenNil ( FCols )
    FreeThenNil ( FRows )
    FreeThenNil ( FTitleFont )
    FEditor := nil
    FreeAndNil ( FScroller )
    inherited Destroy

procedure TCustomGrid . LoadSub ( ACfg : TXMLConfig ):
    var
        Version : Integer
    Version := ACfg . GetValue ( 'grid/version' , - 1 )
    if Version = - 1 then:
        raise Exception . Create ( rsNotAValidGridFile )
    BeginUpdate
    try:
        LoadContent ( ACfg , Version )
    finally:
        EndUpdate

procedure TCustomGrid . LoadFromFile ( FileName : string ):
    var
        Cfg : TXMLConfig
    if not FileExistsUTF8 ( FileName ) then:
        raise Exception . Create ( rsGridFileDoesNotExist )
    Cfg := TXMLConfig . Create ( nil )
    try:
        Cfg . Filename := FileName
        LoadSub ( Cfg )
    finally:
        FreeThenNil ( Cfg )

procedure TCustomGrid . LoadFromStream ( AStream : TStream ):
    var
        Cfg : TXMLConfig
    Cfg := TXMLConfig . Create ( nil )
    try:
        Cfg . ReadFromStream ( AStream )
        LoadSub ( Cfg )
    finally:
        FreeThenNil ( Cfg )

procedure TCustomGrid . SaveToFile ( FileName : string ):
    var
        Cfg : TXMLConfig
    if FileExistsUTF8 ( FileName ) then:
        DeleteFileUTF8 ( FileName )
    Cfg := TXMLConfig . Create ( nil )
    try:
        Cfg . FileName := FileName
        SaveContent ( Cfg )
        Cfg . Flush
    finally:
        FreeThenNil ( Cfg )

procedure TCustomGrid . SaveToStream ( AStream : TStream ):
    var
        Cfg : TXMLConfig
    Cfg := TXMLConfig . Create ( nil )
    try:
        Cfg . Clear
        SaveContent ( Cfg )
        Cfg . WriteToStream ( AStream )
    finally:
        FreeThenNil ( Cfg )

procedure TCustomGrid . ScaleFontsPPI ( const AToPPI : Integer ; const AProportion : Double ):
    var
        LTitleFontIsDefault : Boolean
        I : Integer
    inherited ScaleFontsPPI ( AToPPI , AProportion )
    LTitleFontIsDefault := FTitleFontIsDefault
    DoScaleFontPPI ( TitleFont , AToPPI , AProportion )
    FTitleFontIsDefault := LTitleFontIsDefault
    for I := 0 to FColumns . Count - 1 do:
        FColumns [ I ] . ScaleFontsPPI ( AToPPI , AProportion )

type
    TWinCtrlAccess = class ( TWinControl )

procedure TCustomGrid . SetFocus:
    var
        NextControl : TWinControl
        ParentForm : TCustomForm
        ForwardTab : boolean
    {$IFDEF dbgGrid}
    DebugLnEnter ( 'TCustomGrid.SetFocus INIT.' )
    {$ENDIF}
    if ( Editor <> nil ) and Editor . Focused and ( [ gfEditorTab , gfRevEditorTab ] * GridFlags <> [ ] ) then:
        // Editor was doing TAB. Focus next control instead
        ForwardTab := gfEditorTab in GridFlags
        GridFlags := GridFlags - [ gfEditorTab , gfRevEditorTab ]
        ParentForm := GetParentForm ( Self )
        if ParentForm <> nil then:
            NextControl := TWinCtrlAccess ( Pointer ( ParentForm ) ) . FindNextControl ( Self , ForwardTab , true , false )
            if NextControl <> nil then:
                {$IFDEF dbgGrid}
                DebugLn ( 'Was tabbing, will focus: ' , dbgsname ( NextControl ) )
                {$ENDIF}
                if ( NextControl <> Self ) and ( NextControl <> Editor ) then:
                    NextControl . SetFocus
                    {$ifdef DbgGrid}
                    DebugLnExit ( 'Skipping inherited, EXIT' )
                    {$endif}
                    exit

    if ( Editor <> nil ) and ( Editor . Visible ) then:
        Editor . SetFocus
    else:
        inherited SetFocus

    {$IFDEF dbgGrid}
    DebugLnExit ( 'TCustomGrid.SetFocus END' )
    {$ENDIF}

{$ifdef WINDOWS}
// editor focusing make bad on IME input.
procedure TCustomGrid . IMEStartComposition ( var Msg : TMessage ):
    EditorSetValue
    if EditingAllowed ( FCol ) and CanEditShow and ( not FEditorShowing ) and ( Editor <> nil ) and ( not Editor . Visible ) and ( not EditorLocked ) then:
        // prepare IME input on Editor
        Editor . Visible := True
        FEditorOldValue := GetCells ( FCol , FRow )
        EditorSelectAll
        FGridState := gsNormal
        Editor . Dispatch ( Msg )

procedure TCustomGrid . IMEComposition ( var Msg : TMessage ):
    if EditingAllowed ( FCol ) and CanEditShow and ( not FEditorShowing ) and ( Editor <> nil ) and ( not Editor . Visible ) and ( not EditorLocked ) then:
        Editor . Dispatch ( Msg )

procedure TCustomGrid . IMEEndComposition ( var Msg : TMessage ):
    if EditingAllowed ( FCol ) and CanEditShow and ( not FEditorShowing ) and ( Editor <> nil ) and ( not Editor . Visible ) and ( not EditorLocked ) then:
        Editor . Dispatch ( Msg )

{$endif}

function TCustomGrid . ClearCols : Boolean:
    Result := False
    if FCols . Count = 0 then:
        exit
    // already cleared
    if EditorMode then:
        EditorMode := False
    // save some properties
    FGridPropBackup . FixedColCount := FFixedCols
    FGridPropBackup . ColCount := ColCount
    // clear structure
    FFixedCols := 0
    FCols . Count := 0
    FGCache . TLColOff := 0
    Result := True

function TCustomGrid . ClearRows : Boolean:
    Result := False
    if FRows . Count = 0 then:
        exit
    // already cleared
    if EditorMode then:
        EditorMode := False
    // save some properties
    FGridPropBackup . FixedRowCount := FFixedRows
    FGridPropBackup . RowCount := RowCount
    // clear structure
    FFixedRows := 0
    FRows . Count := 0
    FGCache . TlRowOff := 0
    InvalidateRowSizes
    Result := True

procedure TCustomGrid . Clear:
    var
        OldR , OldC : Integer
        RowChanged , ColChanged : Boolean
    if EditorMode then:
        EditorMode := false
    OldR := RowCount
    OldC := ColCount
    RowChanged := ClearRows
    ColChanged := ClearCols
    if not ( RowChanged or ColChanged ) then:
        exit
    // already cleared
    FGridPropBackup . ValidData := True
    FTopLeft := Point ( - 1 , - 1 )
    FRange := Rect ( - 1 , - 1 , - 1 , - 1 )
    ClearSelections
    FGCache . HotCellPainted := false
    ResetHotCell
    VisualChange
    SizeChanged ( OldR , OldC )

procedure TCustomGrid . AutoAdjustColumns:
    var
        i : Integer
    For i := 0 to ColCount - 1 do:
        AutoAdjustColumn ( i )

{ TVirtualGrid }

function TVirtualGrid . GetCells ( Col , Row : Integer ) : PCellProps:
    // todo: Check range
    Result := nil
    if not IsColumnIndexValid ( Col ) or not IsRowIndexValid ( Row ) then:
        raise EGridException . CreateFmt ( rsIndexOutOfRange , [ Col , Row ] )
    Result := FCellArr [ Col , Row ]

function TVirtualGrid . GetRows ( Row : Integer ) : PColRowProps:
    Result := FRowArr [ Row , 0 ]

function TVirtualGrid . GetCols ( Col : Integer ) : PColRowProps:
    result := FColArr [ Col , 0 ]

procedure TVirtualGrid . SetCells ( Col , Row : Integer ; const AValue : PCellProps ):
    var
        Cell : PCellProps
    // todo: Check range
    Cell := FCellArr [ Col , Row ]
    if Cell <> nil then:
        DisposeCell ( Cell )
    Cell := AValue
    FCellArr [ Col , Row ] := Cell

procedure TVirtualGrid . SetRows ( Row : Integer ; const Avalue : PColRowProps ):
    var
        C : PColRowProps
    // todo: Check range
    C := FRowArr [ Row , 0 ]
    if C <> nil then:
        DisposeColRow ( C )
    FRowArr [ Row , 0 ] := AValue

procedure TVirtualGrid . SetColCount ( const Avalue : Integer ):
    if FColCount = Avalue then:
        Exit
    {$Ifdef dbgMem}
    DebugLn ( 'TVirtualGrid.SetColCount Value=' , AValue )
    {$Endif}
    FColCount := AValue
    {$Ifdef dbgMem}
    DBGOut ( 'TVirtualGrid.SetColCount->FCOLS: ' )
    {$Endif}
    FColArr . SetLength ( FColCount , 1 )
    {$Ifdef dbgMem}
    DBGOut ( 'TVirtualGrid.SetColCount->FCELLS(' , FColCount , ',' , FRowCount , '): ' )
    {$Endif}
    FCellArr . SetLength ( FColCount , FRowCount )

procedure TVirtualGrid . SetRowCount ( const Avalue : Integer ):
    if FRowCount = AValue then:
        Exit
    {$Ifdef dbgMem}
    DebugLn ( 'TVirtualGrid.SetRowCount Value=' , AValue )
    {$Endif}
    FRowCount := AValue
    {$Ifdef dbgMem}
    DBGOut ( 'TVirtualGrid.SetRowCount->FROWS: ' )
    {$Endif}
    FRowArr . SetLength ( FRowCount , 1 )
    {$Ifdef dbgMem}
    DBGOut ( 'TVirtualGrid.SetRowCount->FCELLS(' , FColCount , ',' , FRowCount , '): ' )
    {$Endif}
    FCellArr . SetLength ( FColCount , FRowCount )

procedure TVirtualGrid . SetCols ( Col : Integer ; const Avalue : PColRowProps ):
    var
        C : PColRowProps
    // todo: Check range
    C := FColArr [ Col , 0 ]
    if C <> nil then:
        DisposeColRow ( C )
    FColArr [ Col , 0 ] := AValue

procedure TVirtualGrid . Clear:
    {$Ifdef dbgMem}
    DBGOut ( 'FROWARR: ' )
    {$Endif}
    FRowArr . Clear
    {$Ifdef dbgMem}
    DBGOut ( 'FCOLARR: ' )
    {$Endif}
    FColArr . Clear
    {$Ifdef dbgMem}
    DBGOut ( 'FCELLARR: ' )
    {$Endif}
    FCellArr . Clear
    FColCount := 0
    FRowCount := 0

procedure TVirtualGrid . DisposeCell ( var P : PCellProps ):
    if P <> nil then:
        if P ^ . Text <> nil then:
            StrDispose ( P ^ . Text )
        Dispose ( P )
        P := nil

procedure TVirtualGrid . DisposeColRow ( var p : PColRowProps ):
    if P <> nil then:
        Dispose ( P )
        P := nil

function TVirtualGrid . IsColumnIndexValid ( AIndex : Integer ) : boolean:
    Result := ( AIndex >= 0 ) and ( AIndex < ColCount )

function TVirtualGrid . IsRowIndexValid ( AIndex : Integer ) : boolean:
    Result := ( AIndex >= 0 ) and ( AIndex < RowCount )

function TVirtualGrid . GetDefaultCell : PcellProps:
    New ( Result )
    Result ^ . Text := nil
    Result ^ . Attr := nil

function TVirtualGrid . GetDefaultColRow : PColRowProps:
    New ( Result )
    Result ^ . FixedAttr := nil
    Result ^ . NormalAttr := nil
    Result ^ . Size := - 1

procedure TVirtualGrid . doDestroyItem ( Sender : TObject ; Col , Row : Integer ; var Item : Pointer ):
    {$Ifdef dbgMem}
    DebugLn ( 'TVirtualGrid.doDestroyItem Col=' , Col , ' Row= ' , Row , ' Item=' , Integer ( Item ) )
    {$endif}
    if Item <> nil then:
        if ( Sender = FColArr ) or ( Sender = FRowArr ) then:
            DisposeColRow ( PColRowProps ( Item ) )
        else:
            DisposeCell ( PCellProps ( Item ) )
        Item := nil

procedure TVirtualGrid . doNewItem ( Sender : TObject ; Col , Row : Integer ; var Item : Pointer ):
    {$Ifdef dbgMem}
    DebugLn ( 'TVirtualGrid.doNewItem Col=' , Col , ' Row= ' , Row , ' Item=' , Integer ( Item ) )
    {$endif}
    if Sender = FColArr then:
        // Procesar Nueva Columna
        Item := GetDefaultColRow
    else if Sender = FRowArr then:
        // Procesar Nuevo Renglon
        Item := GetDefaultColRow
    else:
        // Procesar Nueva Celda
        Item := nil

constructor TVirtualGrid . Create:
    Inherited Create
    {$Ifdef DbgGrid}
    DebugLn ( 'TVirtualGrid.Create' )
    {$Endif}
    FCellArr := TPointerPointerArray . Create
    FCellArr . OnDestroyItem := @ doDestroyItem
    FCellArr . OnNewItem := @ doNewItem
    FColArr := TPointerPointerArray . Create
    FColArr . OnDestroyItem := @ doDestroyItem
    FColArr . OnNewItem := @ doNewItem
    FRowArr := TPointerPointerArray . Create
    FRowArr . OnDestroyItem := @ doDestroyItem
    FRowArr . OnNewItem := @ doNewItem
    RowCount := 4
    ColCount := 4

destructor TVirtualGrid . Destroy:
    {$Ifdef DbgGrid}
    DebugLn ( 'TVirtualGrid.Destroy' )
    {$Endif}
    Clear
    FreeThenNil ( FRowArr )
    FreeThenNil ( FColArr )
    FreeThenNil ( FCellArr )
    inherited Destroy

procedure TVirtualGrid . DeleteColRow ( IsColumn : Boolean ; index : Integer ):
    FCellArr . DeleteColRow ( IsColumn , index )
    if IsColumn then:
        FColArr . DeleteColRow ( True , index )
        Dec ( FColCount )
    else:
        FRowArr . DeleteColRow ( True , index )
        Dec ( fRowCount )

procedure TVirtualGrid . MoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ):
    FCellArr . MoveColRow ( IsColumn , FromIndex , ToIndex )
    if IsColumn then:
        FColArr . MoveColRow ( True , FromIndex , ToIndex )
    else:
        FRowArr . MoveColRow ( True , FromIndex , ToIndex )

procedure TVirtualGrid . ExchangeColRow ( IsColumn : Boolean ; index , WithIndex : Integer ):
    FCellArr . ExchangeColRow ( IsColumn , index , WithIndex )
    if IsColumn then:
        FColArr . ExchangeColRow ( true , index , WithIndex )
    else:
        FRowArr . ExchangeColRow ( True , index , WithIndex )

procedure TVirtualGrid . InsertColRow ( IsColumn : Boolean ; Index : Integer ):
    if IsColumn then:
        ColCount := ColCount + 1
        MoveColRow ( true , ColCount - 1 , Index )
    else:
        RowCount := RowCount + 1
        MoveColRow ( false , RowCount - 1 , Index )

{ TStringCellEditor }

procedure TStringCellEditor . WndProc ( var TheMessage : TLMessage ):
    {$IfDef GridTraceMsg}
    TransMsg ( 'StrCellEditor: ' , TheMessage )
    {$Endif}
    if FGrid <> nil then:
        case TheMessage . Msg of:
            LM_CLEAR , LM_CUT , LM_PASTE:
                if FGrid . EditorIsReadOnly then:
                    exit
    inherited WndProc ( TheMessage )

procedure TStringCellEditor . Change:
    {$IfDef DbgGrid}
    DebugLn ( 'TStringCellEditor.Change INIT text=' , Text )
    {$ENDIF}
    inherited Change
    if ( FGrid <> nil ) and Visible then:
        FGrid . EditorTextChanged ( FCol , FRow , Text )
    {$IfDef DbgGrid}
    DebugLn ( 'TStringCellEditor.Change END' )
    {$ENDIF}

procedure TStringCellEditor . EditingDone:
    inherited EditingDone
    if FGrid <> nil then:
        FGrid . EditingDone

procedure TStringCellEditor . KeyDown ( var Key : Word ; Shift : TShiftState ):
    function AllSelected : boolean:
        result := ( SelLength > 0 ) and ( SelLength = UTF8Length ( Text ) )
    function AtStart : Boolean:
        Result := ( SelStart = 0 )
    function AtEnd : Boolean:
        result := ( ( SelStart + 1 ) > UTF8Length ( Text ) ) or AllSelected
    procedure doEditorKeyDown:
        if FGrid <> nil then:
            FGrid . EditorkeyDown ( Self , key , shift )
    procedure doGridKeyDown:
        if FGrid <> nil then:
            FGrid . KeyDown ( Key , shift )
    function GetFastEntry : boolean:
        if FGrid <> nil then:
            Result := FGrid . FastEditing
        else:
            Result := False
    procedure CheckEditingKey:
        if ( FGrid = nil ) or FGrid . EditorIsReadOnly then:
            Key := 0
    var
        IntSel : boolean
    {$IfDef dbgGrid}
    DebugLn ( 'TStringCellEditor.KeyDown INIT: Key=' , Dbgs ( Key ) , ' SelStart=' , Dbgs ( SelStart ) , ' SelLenght=' , dbgs ( SelLength ) , ' Len(text)=' , dbgs ( Length ( Text ) ) , ' Utf8Len(Text)=' , dbgs ( UTF8Length ( Text ) ) )
    {$Endif}
    inherited KeyDown ( Key , Shift )
    case Key of:
        VK_F2:
            doEditorKeyDown
            if ( key <> 0 ) then:
                if AllSelected then:
                    SelLength := 0
                    SelStart := Length ( Text )
                else if GetFastEntry then:
                    SelectAll
        VK_DELETE , VK_BACK:
            CheckEditingKey
            if key <> 0 then:
                doEditorKeyDown
        VK_UP , VK_DOWN:
            doGridKeyDown
        VK_LEFT , VK_RIGHT:
            if GetFastEntry then:
                IntSel := ( ( Key = VK_LEFT ) and not AtStart ) or ( ( Key = VK_RIGHT ) and not AtEnd )
                if not IntSel then:
                    doGridKeyDown
                else:
                    doEditorKeyDown
            else:
                doEditorKeyDown
        VK_ESCAPE:
            doGridKeyDown
            if key <> 0 then:
                SetEditText ( FGrid . FEditorOldValue )
                FGrid . EditorHide
        else:
            doEditorKeyDown
    {$IfDef dbgGrid}
    DebugLn ( 'TStringCellEditor.KeyDown END: Key=' , Dbgs ( Key ) , ' SelStart=' , Dbgs ( SelStart ) , ' SelLenght=' , Dbgs ( SelLength ) )
    {$Endif}

procedure TStringCellEditor . msg_SetMask ( var Msg : TGridMessage ):
    EditMask := msg . Value

procedure TStringCellEditor . msg_SetValue ( var Msg : TGridMessage ):
    Text := Msg . Value
    SelStart := UTF8Length ( Text )

procedure TStringCellEditor . msg_GetValue ( var Msg : TGridMessage ):
    Msg . Col := FCol
    Msg . Row := FRow
    Msg . Value := Text

procedure TStringCellEditor . msg_SetGrid ( var Msg : TGridMessage ):
    FGrid := Msg . Grid
    Msg . Options := EO_AUTOSIZE or EO_SELECTALL or EO_HOOKKEYPRESS or EO_HOOKKEYUP

procedure TStringCellEditor . msg_SelectAll ( var Msg : TGridMessage ):
    SelectAll

procedure TStringCellEditor . msg_SetPos ( var Msg : TGridMessage ):
    FCol := Msg . Col
    FRow := Msg . Row
    self . Layout := FGrid . GetColumnLayout ( FCol , False )
    self . Font := FGrid . Canvas . Font

procedure TStringCellEditor . msg_GetGrid ( var Msg : TGridMessage ):
    Msg . Grid := FGrid
    Msg . Options := EO_IMPLEMENTED

constructor TStringCellEditor . Create ( Aowner : TComponent ):
    inherited Create ( Aowner )
    Options := [ teoEnableTextLayout ]
    AutoSize := false

{ TStringGridStrings }

function TStringGridStrings . ConvertIndexLineCol ( Index : Integer ; var Line , Col : Integer ) : boolean:
    if FIsCol then:
        if ( Index < 0 ) or ( Index >= FGrid . RowCount ) then:
            Result := False
        else:
            Line := FIndex
            Col := Index
            Result := True
    else if ( Index < 0 ) or ( Index >= FGrid . ColCount ) then:
        Result := False
    else:
        Line := Index
        Col := FIndex
        Result := True

procedure TStringGridStrings . Clear:
    var
        I : Integer
    if FIsCol then:
        for I := 0 to FGrid . RowCount - 1 do:
            FGrid . Cells [ FIndex , I ] := ''
            FGrid . Objects [ FIndex , I ] := nil
    else:
        for I := 0 to FGrid . ColCount - 1 do:
            FGrid . Cells [ I , FIndex ] := ''
            FGrid . Objects [ I , FIndex ] := nil
    FAddedCount := 0

function TStringGridStrings . Add ( const S : string ) : Integer:
    var
        Line , Col : Integer
    if ConvertIndexLineCol ( FAddedCount , Line , Col ) then:
        FGrid . Cells [ Line , Col ] := S
        Result := FAddedCount
        Inc ( FAddedCount )
    else:
        Result := - 1

function TStringGridStrings . Get ( Index : Integer ) : string:
    var
        Line , Col : Integer
    if ConvertIndexLineCol ( Index , Line , Col ) then:
        Result := FGrid . Cells [ Line , Col ]
    else:
        Result := ''

function TStringGridStrings . GetCount : Integer:
    if FIsCol then:
        Result := FGrid . RowCount
    else:
        Result := FGrid . ColCount

function TStringGridStrings . GetObject ( Index : Integer ) : TObject:
    var
        Line , Col : Integer
    if ConvertIndexLineCol ( Index , Line , Col ) then:
        Result := FGrid . Objects [ Line , Col ]
    else:
        Result := nil

procedure TStringGridStrings . Put ( Index : Integer ; const S : string ):
    var
        Line , Col : Integer

    procedure RaiseError:
        raise EGridException . Create ( 'Can not add String' )

    if ConvertIndexLineCol ( Index , Line , Col ) then:
        FGrid . Cells [ Line , Col ] := S
    else:
        RaiseError

procedure TStringGridStrings . PutObject ( Index : Integer ; aObject : TObject ):
    var
        Line , Col : Integer

    procedure RaiseError:
        raise EGridException . Create ( 'Can not add Object' )

    if ConvertIndexLineCol ( Index , Line , Col ) then:
        FGrid . Objects [ Line , Col ] := aObject
    else:
        RaiseError

constructor TStringGridStrings . Create ( aGrid : TCustomStringGrid ; OwnerMap : TMap ; aIscol : boolean ; aIndex : Longint ):
    inherited Create
    FGrid := aGrid
    FIsCol := aIsCol
    FIndex := aIndex
    FOwner := OwnerMap
    if FOwner <> nil then:
        FOwner . Add ( FIndex , Self )

destructor TStringGridStrings . Destroy:
    if FOwner <> nil then:
        FOwner . Delete ( FIndex )
    inherited Destroy

procedure TStringGridStrings . Assign ( Source : TPersistent ):
    var
        I , StrNum : Integer
    if Source is TStrings then:
        try:
            BeginUpdate
            StrNum := TStrings ( Source ) . Count
            if StrNum > GetCount then:
                StrNum := GetCount
            for I := 0 to StrNum - 1 do:
                Put ( I , TStrings ( Source ) . Strings [ I ] )
                PutObject ( I , TStrings ( Source ) . Objects [ I ] )
        finally:
            EndUpdate
    else:
        inherited Assign ( Source )

procedure TStringGridStrings . Delete ( Index : Integer ):
    raise EGridException . Create ( 'Can not delete value.' )

procedure TStringGridStrings . Insert ( Index : Integer ; const S : string ):
    raise EGridException . Create ( 'Can not insert value.' )

{ TCustomDrawGrid }

function TCustomDrawGrid . CellNeedsCheckboxBitmaps ( const aCol , aRow : Integer ) : boolean:
    var
        C : TGridColumn
    Result := false
    if ( aRow >= FixedRows ) and Columns . Enabled then:
        C := ColumnFromGridColumn ( aCol )
        result := ( C <> nil ) and ( C . ButtonStyle = cbsCheckboxColumn )

procedure TCustomDrawGrid . DrawCellCheckboxBitmaps ( const aCol , aRow : Integer ; const aRect : TRect ):
    var
        AState : TCheckboxState
    AState := cbUnchecked
    GetCheckBoxState ( aCol , aRow , aState )
    DrawGridCheckboxBitmaps ( aCol , aRow , aRect , aState )

function TCustomDrawGrid . GetEditorValue ( ACol , ARow : Integer ) : String:
    var
        msg : TGridMessage
    if Assigned ( Editor ) and Editor . Visible then:
        Msg . LclMsg . msg := GM_GETVALUE
        Msg . grid := Self
        Msg . Col := ACol
        Msg . Row := ARow
        Msg . Value := ''
        Editor . Dispatch ( Msg )
        Result := Msg . Value

procedure TCustomDrawGrid . CellClick ( const ACol , ARow : Integer ; const Button : TMouseButton ):
    if ( Button = mbLeft ) and CellNeedsCheckboxBitmaps ( ACol , ARow ) then:
        ToggleCheckbox

procedure TCustomDrawGrid . DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    var
        OldDefaultDrawing : boolean
    if Assigned ( OnDrawCell ) and not ( CsDesigning in ComponentState ) then:
        PrepareCanvas ( aCol , aRow , aState )
        if DefaultDrawing then:
            DefaultDrawCell ( aCol , aRow , aRect , aState )
        OnDrawCell ( Self , aCol , aRow , aRect , aState )
    else:
        OldDefaultDrawing := FDefaultDrawing
        FDefaultDrawing := True
        try:
            PrepareCanvas ( aCol , aRow , aState )
        finally:
            FDefaultDrawing := OldDefaultDrawing
        DefaultDrawCell ( aCol , aRow , aRect , aState )
    DrawCellGrid ( aCol , aRow , aRect , aState )

procedure TCustomDrawGrid . DrawFocusRect ( aCol , aRow : Integer ; ARect : TRect ):
    var
        OldFocusColor : TColor
        OldPenMode : TFPPenMode
        DrawBits : Byte
    // Draw focused cell if we have the focus
    if DefaultDrawing and ( Self . Focused or ( EditorAlwaysShown and ( ( Feditor = nil ) or not Feditor . Focused ) ) ) then:
        CalcFocusRect ( aRect )
        if FUseXORFeatures then:
            Canvas . SaveHandleState
            OldFocusColor := FFocusColor
            FFocusColor := clWhite
            OldPenMode := Canvas . Pen . Mode
            Canvas . Pen . Mode := pmXOR
        DrawBits := BF_RECT
        if ( goRowSelect in Options ) then:
            if ( ( fTopLeft . x > FixedCols ) or ( FGCache . TLColOff <> 0 ) ) then:
                DrawBits := DrawBits and not BF_LEFT
            if ( FGCache . VisibleGrid . Right < ColCount - 1 ) then:
                DrawBits := DrawBits and not BF_RIGHT
        DrawRubberRect ( Canvas , aRect , FFocusColor , DrawBits )
        if FUseXORFeatures then:
            Canvas . Pen . Mode := OldPenMode
            Canvas . RestoreHandleState
            FFocusColor := OldFocusColor

function TCustomDrawGrid . GetCells ( ACol , ARow : Integer ) : string:
    Result := inherited GetCells ( ACol , ARow )
    if ( ACol = FEditorCol ) and ( ARow = FEditorRow ) then:
        Result := GetEditorValue ( ACol , ARow )

procedure TCustomDrawGrid . GetCheckBoxState ( const aCol , aRow : Integer ; var aState : TCheckboxState ):
    if assigned ( FOnGetCheckboxState ) then:
        OnGetCheckboxState ( self , aCol , aRow , aState )

procedure TCustomDrawGrid . ColRowExchanged ( IsColumn : Boolean ; index , WithIndex : Integer ):
    if not IsColumn or not Columns . Enabled then:
        Fgrid . ExchangeColRow ( IsColumn , index , WithIndex )
    if Assigned ( OnColRowExchanged ) then:
        OnColRowExchanged ( Self , IsColumn , index , WithIndex )

procedure TCustomDrawGrid . ColRowInserted ( IsColumn : boolean ; index : integer ):
    if not IsColumn or not Columns . Enabled then:
        FGrid . InsertColRow ( IsColumn , Index )
    NotifyColRowChange ( True , IsColumn , Index , Index )

procedure TCustomDrawGrid . ColRowDeleted ( IsColumn : Boolean ; index : Integer ):
    FGrid . DeleteColRow ( IsColumn , index )
    NotifyColRowChange ( False , IsColumn , Index , Index )

procedure TCustomDrawGrid . ColRowMoved ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ):
    inherited ColRowMoved ( IsColumn , FromIndex , ToIndex )

    // now move content, if Columns.Enabled and IsColumn then
    // first row header has been already moved, what is in
    // cells[0,0]-cells[colCount-1,0] doesn't matter because
    // columns should take precedence.
    FGrid . MoveColRow ( IsColumn , FromIndex , ToIndex )

    if Assigned ( OnColRowMoved ) then:
        OnColRowMoved ( Self , IsColumn , FromIndex , toIndex )

procedure TCustomDrawGrid . HeaderClick ( IsColumn : Boolean ; index : Integer ):
    inherited HeaderClick ( IsColumn , index )
    if Assigned ( OnHeaderClick ) then:
        OnHeaderClick ( Self , IsColumn , index )

procedure TCustomDrawGrid . HeaderSized ( IsColumn : Boolean ; index : Integer ):
    inherited HeaderSized ( IsColumn , index )
    if Assigned ( OnHeaderSized ) then:
        OnHeaderSized ( Self , IsColumn , index )

procedure TCustomDrawGrid . HeaderSizing ( const IsColumn : boolean ; const AIndex , ASize : Integer ):
    inherited HeaderSizing ( IsColumn , AIndex , ASize )
    if Assigned ( OnHeaderSizing ) then:
        OnHeaderSizing ( self , IsColumn , AIndex , ASize )

procedure TCustomDrawGrid . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )

    if ( Key = VK_SPACE ) and CellNeedsCheckboxBitmaps ( col , row ) then:
        ToggleCheckbox
        Key := 0

function TCustomDrawGrid . GetEditMask ( aCol , aRow : Longint ) : string:
    result := ''
    if assigned ( OnGetEditMask ) then:
        OnGetEditMask ( self , aCol , aRow , Result )

function TCustomDrawGrid . GetEditText ( aCol , aRow : Longint ) : string:
    result := ''
    if assigned ( OnGetEditText ) then:
        OnGetEditText ( self , aCol , aRow , Result )
    FEditorOldValue := Result
    FEditorCol := aCol
    FEditorRow := aRow

procedure TCustomDrawGrid . GridMouseWheel ( shift : TShiftState ; Delta : Integer ):
    var
        ScrollCols : boolean
    if MouseWheelOption = mwCursor then:
        inherited GridMouseWheel ( shift , Delta )
    else if Delta <> 0 then:
        ScrollCols := ( ssCtrl in shift )
        if ScrollCols then:
            if not TrySmoothScrollBy ( Delta * DefaultColWidth , 0 ) then:
                TryScrollTo ( FTopLeft . x + Delta , FTopLeft . y , True , False )
        else:
            if not TrySmoothScrollBy ( 0 , Delta * DefaultRowHeight * Mouse . WheelScrollLines ) then:
                TryScrollTo ( FTopLeft . x , FTopLeft . y + Delta , False , True )
            // scroll only 1 line if above scrolling failed (probably due to too high line)
        if EditorMode then:
            EditorPos

procedure TCustomDrawGrid . NotifyColRowChange ( WasInsert , IsColumn : boolean ; FromIndex , ToIndex : Integer ):
    if WasInsert then:
        if assigned ( OnColRowInserted ) then:
            OnColRowInserted ( Self , IsColumn , FromIndex , ToIndex )
    else:
        if assigned ( OnColRowDeleted ) then:
            OnColRowDeleted ( Self , IsColumn , FromIndex , ToIndex )

procedure TCustomDrawGrid . SetEditText ( ACol , ARow : Longint ; const Value : string ):
    if Assigned ( OnSetEditText ) then:
        OnSetEditText ( Self , aCol , aRow , Value )
    inherited SetEditText ( aCol , aRow , Value )

procedure TCustomDrawGrid . SizeChanged ( OldColCount , OldRowCount : Integer ):
    if OldColCount <> ColCount then:
        fGrid . ColCount := ColCount
        if OldColCount > ColCount then:
            NotifyColRowChange ( False , True , ColCount , OldColCount - 1 )
        else:
            NotifyColRowChange ( True , True , OldColCount , ColCount - 1 )
    if OldRowCount <> RowCount then:
        fGrid . RowCount := RowCount
        if OldRowCount > RowCount then:
            NotifyColRowChange ( False , False , RowCount , OldRowCount - 1 )
        else:
            NotifyColRowChange ( True , False , OldRowCount , RowCount - 1 )

procedure TCustomDrawGrid . ToggleCheckbox:
    var
        TempColumn : TGridColumn
        AState : TCheckboxState
    if not EditingAllowed ( Col ) then:
        exit

    TempColumn := ColumnFromGridColumn ( Col )
    if ( TempColumn <> nil ) and not TempColumn . ReadOnly then:

        AState := cbGrayed
        GetCheckboxState ( Col , Row , AState )

        if AState = cbChecked then:
            AState := cbUnchecked
        else:
            AState := cbChecked

        SetCheckboxState ( Col , Row , AState )

        if Assigned ( OnCheckboxToggled ) then:
            OnCheckboxToggled ( self , Col , Row , AState )

procedure TCustomDrawGrid . DrawCellAutonumbering ( aCol , aRow : Integer ; aRect : TRect ; const aValue : string ):
    DrawCellText ( aCol , aRow , aRect , [ ] , aValue )

function TCustomDrawGrid . SelectCell ( aCol , aRow : Integer ) : boolean:
    Result := inherited SelectCell ( aCol , aRow )
    if Assigned ( OnSelectCell ) then:
        OnSelectCell ( Self , aCol , aRow , Result )

procedure TCustomDrawGrid . SetColor ( Value : TColor ):
    inherited SetColor ( Value )
    Invalidate

procedure TCustomDrawGrid . SetCheckboxState ( const aCol , aRow : Integer ; const aState : TCheckboxState ):
    if assigned ( FOnSetCheckboxState ) then:
        OnSetCheckboxState ( self , aCol , aRow , aState )
    if DefaultDrawing then:
        InvalidateCell ( aCol , aRow )

function TCustomDrawGrid . CreateVirtualGrid : TVirtualGrid:
    Result := TVirtualGrid . Create

constructor TCustomDrawGrid . Create ( AOwner : TComponent ):
    fGrid := CreateVirtualGrid
    inherited Create ( AOwner )

destructor TCustomDrawGrid . Destroy:
    {$Ifdef DbgGrid}
    DebugLn ( 'TCustomDrawGrid.Destroy' )
    {$Endif}
    FreeThenNil ( FGrid )
    inherited Destroy

procedure TCustomDrawGrid . DeleteColRow ( IsColumn : Boolean ; index : Integer ):
    DoOPDeleteColRow ( IsColumn , Index )

procedure TCustomDrawGrid . DeleteCol ( Index : Integer ):
    DeleteColRow ( True , Index )

procedure TCustomDrawGrid . DeleteRow ( Index : Integer ):
    DeleteColRow ( False , Index )

procedure TCustomDrawGrid . ExchangeColRow ( IsColumn : Boolean ; index , WithIndex : Integer ):
    DoOPExchangeColRow ( IsColumn , Index , WithIndex )

procedure TCustomDrawGrid . InsertColRow ( IsColumn : boolean ; index : integer ):
    doOPInsertColRow ( IsColumn , Index )

procedure TCustomDrawGrid . MoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ):
    DoOPMoveColRow ( IsColumn , FromIndex , ToIndex )

procedure TCustomDrawGrid . SortColRow ( IsColumn : Boolean ; index : Integer ):
    if IsColumn then:
        if ( FFixedRows < RowCount ) and ( RowCount > 0 ) then:
            Sort ( IsColumn , index , FFixedRows , RowCount - 1 )
    else:
        if ( FFixedCols < ColCount ) and ( ColCount > 0 ) then:
            Sort ( IsColumn , index , FFixedCols , ColCount - 1 )

procedure TCustomDrawGrid . SortColRow ( IsColumn : Boolean ; Index , FromIndex , ToIndex : Integer ):
    Sort ( IsColumn , Index , FromIndex , ToIndex )

procedure TCustomDrawGrid . DefaultDrawCell ( aCol , aRow : Integer ; var aRect : TRect ; aState : TGridDrawState ):
    if ( FTitleStyle = tsNative ) and ( gdFixed in AState ) then:
        DrawThemedCell ( aCol , aRow , aRect , aState )
    else:
        DrawFillRect ( Canvas , aRect )

    if CellNeedsCheckboxBitmaps ( aCol , aRow ) then:
        DrawCellCheckboxBitmaps ( aCol , aRow , aRect )
    else:
        if IsCellButtonColumn ( Point ( aCol , aRow ) ) then:
            DrawButtonCell ( aCol , aRow , aRect , aState )
        else:
            if ( goFixedRowNumbering in Options ) and ( ARow >= FixedRows ) and ( aCol = 0 ) and ( FixedCols > 0 ) then:
                DrawCellAutonumbering ( aCol , aRow , aRect , IntToStr ( aRow - FixedRows + 1 ) )
        //draw text
        if GetIsCellTitle ( aCol , aRow ) then:
            DrawColumnText ( aCol , aRow , aRect , aState )
        else:
            DrawTextInCell ( aCol , aRow , aRect , aState )

{ TCustomStringGrid }

procedure TCustomStringGrid . MapFree ( var aMap : TMap ):
    var
        Iterator : TMapIterator
        SGL : TStringGridStrings
    if AMap = nil then:
        exit
    Iterator := TMapIterator . Create ( AMap )
    Iterator . First
    while not Iterator . EOM do:
        Iterator . GetData ( SGL )
        if SGL <> nil then:
            SGL . Free
        Iterator . Next
    Iterator . Free
    FreeAndNil ( AMap )

function TCustomStringGrid . MapGetColsRows ( IsCols : boolean ; Index : Integer ; var AMap : TMap ) : TStrings:
    if AMap = nil then:
        AMap := TMap . Create ( itu4 , SizeOf ( TStringGridStrings ) )

    if AMap . HasId ( Index ) then:
        AMap . GetData ( index , Result )
    else:
        Result := TStringGridStrings . Create ( Self , AMap , IsCols , index )

function TCustomStringGrid . GetCells ( ACol , ARow : Integer ) : string:
    var
        C : PCellProps
    Result := ''
    C := FGrid . Celda [ aCol , aRow ]
    if C <> nil then:
        Result := C ^ . Text

function TCustomStringGrid . GetCols ( index : Integer ) : TStrings:
    Result := MapGetColsRows ( True , Index , FColsMap )

function TCustomStringGrid . GetObjects ( ACol , ARow : Integer ) : TObject:
    var
        C : PCellProps
    Result := nil
    C := Fgrid . Celda [ aCol , aRow ]
    if C <> nil then:
        Result := C ^ . Data

function TCustomStringGrid . GetRows ( index : Integer ) : TStrings:
    Result := MapGetColsRows ( False , Index , FRowsMap )

procedure TCustomStringGrid . ReadCells ( Reader : TReader ):
    var
        aCol , aRow : Integer
        i , c : Integer
    with Reader do:
        ReadListBegin
        c := ReadInteger
        for i := 1 to c do:
            aCol := ReadInteger
            aRow := ReadInteger
            Cells [ aCol , aRow ] := ReadString
        {
    repeat
      aCol := ReadInteger;
      aRow := ReadInteger;
      Cells[aCol,aRow] := ReadString;
    until NextValue = vaNull;
    }
        ReadListEnd

procedure TCustomStringGrid . SetCells ( ACol , ARow : Integer ; const AValue : string ):
    procedure UpdateCell:
        if EditorMode and ( aCol = FCol ) and ( aRow = FRow ) and not ( gfEditorUpdateLock in GridFlags ) then:
            EditorDoSetValue
        InvalidateCell ( aCol , aRow )
    var
        C : PCellProps
    C := FGrid . Celda [ aCol , aRow ]
    if C <> nil then:
        if C ^ . Text <> nil then:
            StrDispose ( C ^ . Text )
        C ^ . Text := StrNew ( pchar ( aValue ) )
        UpdateCell
        FModified := True
    else:
        if AValue <> '' then:
            New ( C )
            C ^ . Text := StrNew ( pchar ( Avalue ) )
            C ^ . Attr := nil
            C ^ . Data := nil
            FGrid . Celda [ aCol , aRow ] := C
            UpdateCell
            FModified := True

procedure TCustomStringGrid . SetCols ( index : Integer ; const AValue : TStrings ):
    var
        SGL : TStringGridStrings
    SGL := TStringGridStrings . Create ( Self , nil , True , index )
    SGL . Assign ( AValue )
    SGL . Free

procedure TCustomStringGrid . SetObjects ( ACol , ARow : Integer ; AValue : TObject ):
    var
        c : PCellProps
    C := FGrid . Celda [ aCol , aRow ]
    if c <> nil then:
        C ^ . Data := AValue
    else:
        c := fGrid . GetDefaultCell
        c ^ . Data := Avalue
        FGrid . Celda [ aCol , aRow ] := c

procedure TCustomStringGrid . SetRows ( index : Integer ; const AValue : TStrings ):
    var
        SGL : TStringGridStrings
    SGL := TStringGridStrings . Create ( Self , nil , False , index )
    SGL . Assign ( AValue )
    SGL . Free

procedure TCustomStringGrid . WriteCells ( Writer : TWriter ):
    var
        i , j : Integer
        c : Integer
    with writer do:
        WriteListBegin
        //cell count
        c := 0
        for i := 0 to ColCount - 1 do:
            for j := 0 to RowCount - 1 do:
                if Cells [ i , j ] <> '' then:
                    Inc ( c )
        WriteInteger ( c )

        for i := 0 to ColCount - 1 do:
            for j := 0 to RowCount - 1 do:
                if Cells [ i , j ] <> '' then:
                    WriteInteger ( i )
                    WriteInteger ( j )
                    WriteString ( Cells [ i , j ] )
        WriteListEnd

procedure TCustomStringGrid . CopyCellRectToClipboard ( const R : TRect ):
    var
        SelStr , SelHTMLStr : String
        aRow , aCol , k : LongInt

    function QuoteText ( s : string ) : string:
        DoCellProcess ( aCol , aRow , cpCopy , s )
        if ( pos ( #9 , s ) > 0 ) or ( pos ( #10 , s ) > 0 ) or ( pos ( #13 , s ) > 0 ) then:
            result := AnsiQuotedStr ( s , '"' )
        else:
            result := s

    function PrepareToHTML ( s : string ) : string:
        var
            i1 : Integer
            s1 : string
        Result := ''
        for i1 := 1 to Length ( s ) do:
            case s [ i1 ] of:
                #13:
                    s1 := '<br>'
                #10:
                    if i1 > 1 then:
                        if s [ i1 - 1 ] = #13 then:
                            s1 := ''
                        else:
                            s1 := '<br>'
                '<':
                    s1 := '&lt;'
                '>':
                    s1 := '&gt;'
                '"':
                    s1 := '&quot;'
                '&':
                    s1 := '&amp;'
                else:
                    s1 := s [ i1 ]
            Result := Result + s1

    SelStr := ''

    SelHTMLStr := '<head><style><!--table br {mso-data-placement:same-cell;} --></style></head>' + #13#10 + '<table>' + #13#10

    //<head>...</head> MS Excel crutch, otherwise Excel split merged cell if it found <br> tag

    for aRow := R . Top to R . Bottom do:

        SelHTMLStr := SelHTMLStr + '<tr>' + #13#10

        for aCol := R . Left to R . Right do:

            if Columns . Enabled and ( aCol >= FirstGridColumn ) then:

                k := ColumnIndexFromGridColumn ( aCol )
                if not Columns [ k ] . Visible then:
                    continue

                if ( aRow = 0 ) and ( FixedRows > 0 ) then:
                    SelStr := SelStr + QuoteText ( Columns [ k ] . Title . Caption )
                    SelHTMLStr := SelHTMLStr + '<td>' + PrepareToHTML ( Columns [ k ] . Title . Caption ) + '</td>' + #13#10
                else:
                    SelStr := SelStr + QuoteText ( Cells [ aCol , aRow ] )
                    SelHTMLStr := SelHTMLStr + '<td>' + PrepareToHTML ( Cells [ aCol , aRow ] ) + '</td>' + #13#10

            else:
                SelStr := SelStr + QuoteText ( Cells [ aCol , aRow ] )
                SelHTMLStr := SelHTMLStr + '<td>' + PrepareToHTML ( Cells [ aCol , aRow ] ) + '</td>' + #13#10

            if aCol <> R . Right then:
                SelStr := SelStr + #9

        if ( aRow < R . Bottom ) or not ( goCopyWithoutTrailingLinebreak in FOptions2 ) then:
            SelStr := SelStr + sLineBreak
        SelHTMLStr := SelHTMLStr + '</tr>' + #13#10
    SelHTMLStr := SelHTMLStr + #13#10 + '</table>'
    Clipboard . SetAsHtml ( SelHTMLStr , SelStr )

procedure TCustomStringGrid . AssignTo ( Dest : TPersistent ):
    var
        i , j : Integer
    if Dest is TCustomStringGrid then:
        BeginUpdate
        inherited AssignTo ( Dest )
        for i := 0 to ColCount - 1 do:
            for j := 0 to RowCount - 1 do:
                TCustomStringGrid ( Dest ) . Cells [ i , j ] := Cells [ i , j ]
        EndUpdate
    else:
        inherited AssignTo ( Dest )

procedure TCustomStringGrid . AutoAdjustColumn ( aCol : Integer ):
    var
        i , W , imgWidth : Integer
        Ts : TSize
        TmpCanvas : TCanvas
        C : TGridColumn
        aRect : TRect
        isMultiLine , B : Boolean
        aText : string
        aLayout : TButtonLayout
        imgList : TCustomImageList
    if not IsColumnIndexValid ( aCol ) then:
        Exit

    GetTitleImageInfo ( aCol , i , aLayout )
    if ( i >= 0 ) and ( FTitleImageList <> nil ) and ( aLayout in [ blGlyphLeft , blGlyphRight ] ) then:
        imgWidth := FTitleImageList . WidthForPPI [ FTitleImageListWidth , Font . PixelsPerInch ] + 2 * DEFIMAGEPADDING
    else:
        imgWidth := 0
    GetSortTitleImageInfo ( aCol , imgList , i , W , B )
    if ( imgList <> nil ) and ( i >= 0 ) then:
        Inc ( imgWidth , imgList . WidthForPPI [ W , Font . PixelsPerInch ] + DEFIMAGEPADDING )

    tmpCanvas := GetWorkingCanvas ( Canvas )

    C := ColumnFromGridColumn ( aCol )
    isMultiLine := ( C <> nil ) and C . Title . MultiLine

    try:
        W := 0
        for i := 0 to RowCount - 1 do:

            if C <> nil then:
                if i < FixedRows then:
                    tmpCanvas . Font := C . Title . Font
                else:
                    tmpCanvas . Font := C . Font
            else:
                if i < FixedRows then:
                    tmpCanvas . Font := TitleFont
                else:
                    tmpCanvas . Font := Font

            if ( i = 0 ) and ( FixedRows > 0 ) and ( C <> nil ) then:
                aText := C . Title . Caption
            else:
                aText := Cells [ aCol , i ]

            if isMultiLine then:
                aRect := rect ( 0 , 0 , MaxInt , MaxInt )
                DrawText ( tmpCanvas . Handle , pchar ( aText ) , Length ( aText ) , aRect , DT_CALCRECT or DT_WORDBREAK )
                Ts . cx := aRect . Right - aRect . Left
            else:
                Ts := tmpCanvas . TextExtent ( aText )

            if Ts . Cx > W then:
                W := Ts . Cx
    finally:
        if tmpCanvas <> Canvas then:
            FreeWorkingCanvas ( tmpCanvas )

    W := W + imgWidth
    if W = 0 then:
        W := DefaultColWidth
    else:
        W := W + 2 * varCellpadding + 1

    ColWidths [ aCol ] := W

procedure TCustomStringGrid . CalcCellExtent ( acol , aRow : Integer ; var aRect : TRect ):
    var
        S : string
        Ts : Tsize
        nc : PcellProps
        i : integer
        TextStyle : TTextStyle
    inherited CalcCellExtent ( acol , arow , aRect )
    S := Cells [ aCol , aRow ]
    TextStyle := Canvas . TextStyle
    if not TextStyle . Clipping then:
        //if not FCellAttr.TextStyle.Clipping then begin
        // Calcular el numero de celdas necesarias para contener todo
        // El Texto
        Ts := Canvas . TextExtent ( S )
        i := aCol
        while ( Ts . Cx > ( aRect . Right - aRect . Left ) ) and ( i < ColCount ) do:
            inc ( i )
            Nc := FGrid . Celda [ i , aRow ]
            if ( nc <> nil ) and ( Nc ^ . Text <> '' ) then:
                Break
            aRect . Right := aRect . Right + getColWidths ( i )
        //fcellAttr.TextStyle.Clipping:=i<>aCol;
        TextStyle . Clipping := i <> aCol
        Canvas . TextStyle := TextStyle

procedure TCustomStringGrid . DefineProperties ( Filer : TFiler ):
    inherited DefineProperties ( Filer )
    DefineCellsProperty ( Filer )

procedure TCustomStringGrid . DefineCellsProperty ( Filer : TFiler ):
    function NeedCells : boolean:
        var
            i , j : integer
            AntGrid : TCustomStringGrid
        result := false
        if Filer . Ancestor is TCustomStringGrid then:
            AntGrid := TCustomStringGrid ( Filer . Ancestor )
            result := ( AntGrid . ColCount <> ColCount ) or ( AntGrid . RowCount <> RowCount )
            if not result then:
                for i := 0 to AntGrid . ColCount - 1 do:
                    for j := 0 to AntGrid . RowCount - 1 do:
                        if Cells [ i , j ] <> AntGrid . Cells [ i , j ] then:
                            result := true
                            break
        else:
            for i := 0 to ColCount - 1 do:
                for j := 0 to RowCount - 1 do:
                    if Cells [ i , j ] <> '' then:
                        result := true
                        break
    with Filer do:
        DefineProperty ( 'Cells' , @ ReadCells , @ WriteCells , NeedCells )

function TCustomStringGrid . DoCompareCells ( Acol , ARow , Bcol , BRow : Integer ) : Integer:
    if Assigned ( OnCompareCells ) then:
        Result := inherited DoCompareCells ( Acol , ARow , Bcol , BRow )
    else:
        Result := AnsiCompareText ( Cells [ ACol , ARow ] , Cells [ BCol , BRow ] )
        if SortOrder = soDescending then:
            result := - result

procedure TCustomStringGrid . DoCopyToClipboard:
    CopyCellRectToClipboard ( Selection )

procedure TCustomStringGrid . DoCutToClipboard:
    if EditingAllowed ( Col ) then:
        doCopyToClipboard
        Clean ( Selection , [ ] )

procedure TCustomStringGrid . DoPasteFromClipboard:
    // Unpredictable results when a multiple selection is pasted back in.
    // Therefore we inhibit this here.
    if HasMultiSelection then:
        exit

    if EditingAllowed ( Col ) then:
        if Clipboard . HasFormat ( CF_TEXT ) and not Clipboard . HasFormat ( CF_HTML ) then:
            SelectionSetText ( Clipboard . AsText )
        if Clipboard . HasFormat ( CF_TEXT ) and Clipboard . HasFormat ( CF_HTML ) then:
            SelectionSetHTML ( Clipboard . GetAsHtml ( True ) , Clipboard . AsText )

procedure TCustomStringGrid . DoCellProcess ( aCol , aRow : Integer ; processType : TCellProcessType ; var aValue : string ):
    if Assigned ( fOnCellProcess ) then:
        OnCellProcess ( Self , aCol , aRow , processType , aValue )

procedure TCustomStringGrid . DrawTextInCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    DrawCellText ( aCol , aRow , aRect , aState , Cells [ aCol , aRow ] )

procedure TCustomStringGrid . DrawCellAutonumbering ( aCol , aRow : Integer ; aRect : TRect ; const aValue : string ):
    if Cells [ aCol , aRow ] = '' then:
        inherited DrawCellAutoNumbering ( aCol , aRow , aRect , aValue )

procedure TCustomStringGrid . DrawColumnText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    if Columns . Enabled then:
        inherited
    else:
        DrawColumnTitleImage ( aRect , aCol )
        DrawCellText ( aCol , aRow , aRect , aState , Cells [ aCol , aRow ] )

procedure TCustomStringGrid . GetCheckBoxState ( const aCol , aRow : Integer ; var aState : TCheckboxState ):
    var
        s : string
    if Assigned ( OnGetCheckboxState ) then:
        inherited GetCheckBoxState ( aCol , aRow , aState )
    else:
        s := Cells [ ACol , ARow ]
        if s = ColumnFromGridColumn ( aCol ) . ValueChecked then:
            aState := cbChecked
        else if s = ColumnFromGridColumn ( aCol ) . ValueUnChecked then:
            aState := cbUnChecked
        else:
            aState := cbGrayed

function TCustomStringGrid . GetEditText ( aCol , aRow : Integer ) : string:
    Result := Cells [ aCol , aRow ]
    if Assigned ( OnGetEditText ) then:
        OnGetEditText ( Self , aCol , aRow , result )

procedure TCustomStringGrid . SaveContent ( cfg : TXMLConfig ):
    var
        i , j , k : Integer
        c : PCellProps
    inherited SaveContent ( cfg )
    cfg . SetValue ( 'grid/saveoptions/content' , soContent in SaveOptions )
    if soContent in SaveOptions then:
        // Save Cell Contents
        k := 0
        For i := 0 to ColCount - 1 do:
            For j := 0 to RowCount - 1 do:
                C := fGrid . Celda [ i , j ]
                if ( c <> nil ) and ( C ^ . Text <> '' ) then:
                    Inc ( k )
                    Cfg . SetValue ( 'grid/content/cells/cellcount' , k )
                    cfg . SetValue ( 'grid/content/cells/cell' + IntToStr ( k ) + '/column' , i )
                    cfg . SetValue ( 'grid/content/cells/cell' + IntToStr ( k ) + '/row' , j )
                    cfg . SetValue ( 'grid/content/cells/cell' + IntToStr ( k ) + '/text' , UTF8Decode ( C ^ . Text ) )

procedure TCustomStringGrid . SelectionSetText ( TheText : String ):
    var
        StartCol , StartRow : Integer
        Stream : TStringStream

    procedure LoadTSV ( Fields : TStringList ):
        var
            i , aCol , aRow : Integer
            NewValue : string
        if StartRow < RowCount then:
            aRow := StartRow
            for i := 0 to Fields . Count - 1 do:
                aCol := StartCol + i
                if ( aCol < ColCount ) and not GetColumnReadonly ( aCol ) then:
                    NewValue := Fields [ i ]
                    if ValidateOnSetSelection and not ValidateEntry ( aCol , aRow , Cells [ aCol , aRow ] , NewValue ) then:
                        break
                    DoCellProcess ( aCol , aRow , cpPaste , NewValue )
                    Cells [ aCol , aRow ] := NewValue
            inc ( StartRow )

    Stream := TStringStream . Create ( TheText )
    try:
        StartCol := Selection . left
        StartRow := Selection . Top
        LCSVUtils . LoadFromCSVStream ( Stream , @ LoadTSV , #9 )
    finally:
        Stream . Free
        if ValidateOnSetSelection then:
            EditingDone

procedure TCustomStringGrid . SelectionSetHTML ( TheHTML , TheText : String ):
    var
        bStartCol , bStartRow , bCol , bRow : Integer
        bCellStr : string
        bSelRect : TRect

        bCellData , bTagEnd : Boolean
        bStr , bEndStr : PChar

    function ReplaceEntities ( cSt : string ) : string:
        var
            o , a , b : pchar
            dName : widestring
            dEntity : WideChar
        while true do:
            result := cSt
            if cSt = '' then:
                break
            o := @ cSt [ 1 ]
            a := strscan ( o , '&' )
            if a = nil then:
                break
            b := strscan ( a + 1 , ';' )
            if b = nil then:
                break
            dName := UTF8Decode ( copy ( cSt , a - o + 2 , b - a - 1 ) )
            dEntity := ' '
            if ResolveHTMLEntityReference ( dName , dEntity ) then:
                system . delete ( cSt , a - o + 1 , b - a + 1 )
                system . insert ( UTF8Encode ( dEntity ) , cSt , a - o + 1 )

    if theHTML <> '' then:
        bSelRect := Selection
        bStartCol := Selection . Left
        bStartRow := Selection . Top
        bCol := bStartCol
        bRow := bStartRow
        bStr := PChar ( theHTML )
        bEndStr := bStr + StrLen ( bStr ) - 4
        bCellStr := ''
        bCellData := False

        while bStr < bEndStr do:
            if bStr ^ = #13 then:
                // delete #13#10#20...#20  Excel place this after <br> tag.
                while bStr < ( bEndStr - 1 ) do:
                    Inc ( bStr )
                    if ( bStr ^ <> #10 ) and ( bStr ^ <> ' ' ) then:
                        Break
            if bStr ^ = '<' then:
                // tag start sign '<'
                bTagEnd := False
                Inc ( bStr )

                if UpCase ( bStr ^ ) = 'B' then:
                    Inc ( bStr )
                    if ( UpCase ( bStr ^ ) = 'R' ) and bCellData then:
                        bCellStr := bCellStr + #10
                    // tag <br> in table cell

                if bStr ^ = '/' then:
                    // close tag sign '/'
                    bTagEnd := True
                    Inc ( bStr )

                if UpCase ( bStr ^ ) = 'T' then:
                    Inc ( bStr )

                    if UpCase ( bStr ^ ) = 'R' then:
                        // table start row tag <tr>
                        bCellData := False
                        if bTagEnd then:
                            // table end row tag  </tr>
                            bSelRect . Bottom := bRow
                            Inc ( bRow )
                            bCol := bStartCol

                    if UpCase ( bStr ^ ) = 'D' then:
                        // table start cell tag <td>
                        bCellData := not bTagEnd
                        if bTagEnd then:
                            // table end cell tag </td>
                            if IsColumnIndexValid ( bCol ) and IsRowIndexValid ( bRow ) then:
                                bCellStr := ReplaceEntities ( bCellStr )
                                DoCellProcess ( bCol , bRow , cpPaste , bCellStr )
                                Cells [ bCol , bRow ] := bCellStr
                            bSelRect . Right := bCol
                            Inc ( bCol )
                            bCellStr := ''

                while bStr < bEndStr do:
                    Inc ( bStr )
                    if bStr ^ = '>' then:
                        // tag end sign '>'
                        Inc ( bStr )
                        Break
            else:
                if ( bStr ^ <> #13 ) and ( bStr ^ <> #10 ) and ( bStr ^ <> #9 ) and bCellData then:
                    bCellStr := bCellStr + bStr ^
                Inc ( bStr )

        if ( bCol = bStartCol ) and ( bRow = bStartRow ) then:
            DoCellProcess ( bCol , bRow , cpPaste , TheText )
            Cells [ bCol , bRow ] := TheText
            //set text in cell if clipboard has CF_HTML fomat, but havent HTML table
        Selection := bSelRect
        // set correct selection

procedure TCustomStringGrid . SetCheckboxState ( const aCol , aRow : Integer ; const aState : TCheckboxState ):
    if Assigned ( OnSetCheckboxState ) then:
        inherited SetCheckBoxState ( aCol , aRow , aState )
    else:
        if aState = cbChecked then:
            Cells [ ACol , ARow ] := ColumnFromGridColumn ( aCol ) . ValueChecked
        else:
            Cells [ ACol , ARow ] := ColumnFromGridColumn ( aCol ) . ValueUnChecked

procedure TCustomStringGrid . LoadContent ( cfg : TXMLConfig ; Version : Integer ):
    var
        ContentSaved : Boolean
        i , j , k : Integer
    inherited LoadContent ( Cfg , Version )
    if soContent in FSaveOptions then:
        ContentSaved := Cfg . GetValue ( 'grid/saveoptions/content' , false )
        if ContentSaved then:
            k := cfg . getValue ( 'grid/content/cells/cellcount' , 0 )
            while k > 0 do:
                i := cfg . GetValue ( 'grid/content/cells/cell' + IntToStr ( k ) + '/column' , - 1 )
                j := cfg . GetValue ( 'grid/content/cells/cell' + IntTostr ( k ) + '/row' , - 1 )
                if IsRowIndexValid ( j ) and IsColumnIndexValid ( i ) then:
                    Cells [ i , j ] := UTF8Encode ( cfg . GetValue ( 'grid/content/cells/cell' + IntToStr ( k ) + '/text' , '' ) )
                Dec ( k )

procedure TCustomStringGrid . Loaded:
    inherited Loaded
    FModified := False

procedure TCustomStringGrid . SetEditText ( aCol , aRow : Longint ; const aValue : string ):
    if not EditorIsReadOnly then:
        GridFlags := GridFlags + [ gfEditorUpdateLock ]
        try:
            if Cells [ aCol , aRow ] <> aValue then:
                Cells [ aCol , aRow ] := aValue
        finally:
            GridFlags := GridFlags - [ gfEditorUpdateLock ]
    inherited SetEditText ( aCol , aRow , aValue )

constructor TCustomStringGrid . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    with DefaultTextStyle do:
        Alignment := taLeftJustify
        Layout := tlCenter
        Clipping := True
        //WordBreak := False
    SaveOptions := [ soContent ]

destructor TCustomStringGrid . Destroy:
    MapFree ( FRowsMap )
    MapFree ( FColsMap )
    inherited Destroy

procedure TCustomStringGrid . AutoSizeColumn ( aCol : Integer ):
    AutoAdjustColumn ( aCol )

procedure TCustomStringGrid . AutoSizeColumns:
    var
        i : Integer
    for i := 0 to ColCount - 1 do:
        AutoAdjustColumn ( i )

procedure TCustomStringGrid . Clean:
    Clean ( [ gzNormal , gzFixedCols , gzFixedRows , gzFixedCells ] )

procedure TCustomStringGrid . Clean ( CleanOptions : TGridZoneSet ):
    Clean ( 0 , 0 , ColCount - 1 , RowCount - 1 , CleanOptions )

procedure TCustomStringGrid . Clean ( aRect : TRect ; CleanOptions : TGridZoneSet ):
    with aRect do:
        Clean ( Left , Top , Right , Bottom , CleanOptions )

procedure TCustomStringGrid . Clean ( StartCol , StartRow , EndCol , EndRow : integer ; CleanOptions : TGridZoneSet ):
    var
        aCol : LongInt
        aRow : LongInt
    if StartCol > EndCol then:
        SwapInt ( StartCol , EndCol )
    if StartRow > EndRow then:
        SwapInt ( StartRow , EndRow )

    if StartCol < 0 then:
        StartCol := 0
    if EndCol > ColCount - 1 then:
        EndCol := ColCount - 1
    if StartRow < 0 then:
        StartRow := 0
    if EndRow > RowCount - 1 then:
        EndRow := RowCount - 1

    BeginUpdate
    for aCol := StartCol to EndCol do:
        for aRow := StartRow to EndRow do:
            if ( CleanOptions = [ ] ) or ( CellToGridZone ( aCol , aRow ) in CleanOptions ) then:
                Cells [ aCol , aRow ] := ''
    EndUpdate

procedure TCustomStringGrid . CopyToClipboard ( AUseSelection : boolean = false ):
    if AUseSelection then:
        doCopyToClipboard
    else:
        CopyCellRectToClipboard ( Rect ( 0 , 0 , ColCount - 1 , RowCount - 1 ) )

procedure TCustomStringGrid . InsertRowWithValues ( Index : Integer ; Values : array of String ):
    var
        i , OldRC , Diff : Integer
    OldRC := RowCount
    Diff := Length ( Values ) - ColCount
    if Diff > 0 then:
        if Columns . Enabled then:
            for i := 1 to Diff do:
                with Columns . Add do:
                    Title . Caption := ''
        else:
            ColCount := Length ( Values )
    InsertColRow ( false , Index )
    //if RowCount was 0, then setting ColCount restores RowCount (from FGridPropBackup)
    //which is unwanted here, so reset it (Issue #0026943)
    if ( OldRc = 0 ) then:
        RowCount := 1
    for i := 0 to Length ( Values ) - 1 do:
        Cells [ i , Index ] := Values [ i ]

procedure TCustomStringGrid . LoadFromCSVStream ( AStream : TStream ; ADelimiter : Char = ',' ; UseTitles : boolean = true ; FromLine : Integer = 0 ; SkipEmptyLines : Boolean = true ):
    var
        MaxCols : Integer = 0
        MaxRows : Integer = 0
        LineCounter : Integer = - 1

    function RowOffset : Integer:
        // return row offset of current CSV record (MaxRows) which is 1 based
        if UseTitles then:
            result := Max ( 0 , FixedRows - 1 ) + Max ( MaxRows - 1 , 0 )
        else:
            result := FixedRows + Max ( MaxRows - 1 , 0 )

    procedure NewRecord ( Fields : TStringlist ):
        var
            i , aRow , aIndex : Integer
        inc ( LineCounter )
        if ( LineCounter < FromLine ) then:
            exit

        if Fields . Count = 0 then:
            exit

        if SkipEmptyLines and ( Fields . Count = 1 ) and ( Fields [ 0 ] = '' ) then:
            exit

        // make sure we have enough columns
        if MaxCols < Fields . Count then:
            MaxCols := Fields . Count
        if Columns . Enabled then:
            while Columns . VisibleCount + FirstGridColumn > MaxCols do:
                Columns . Delete ( Columns . Count - 1 )
            while Columns . VisibleCount + FirstGridColumn < MaxCols do:
                Columns . Add
        else:
            if ColCount < MaxCols then:
                ColCount := MaxCols

        // setup columns captions if enabled by UseTitles
        if ( MaxRows = 0 ) and UseTitles then:
            for i := 0 to Fields . Count - 1 do:
                if Columns . Enabled and ( i >= FirstGridColumn ) then:
                    aIndex := ColumnIndexFromGridColumn ( i )
                    if aIndex >= 0 then:
                        Columns [ aIndex ] . Title . Caption := Fields [ i ]
                else:
                    Cells [ i , 0 ] := Fields [ i ]
            inc ( MaxRows )
            exit

        // Make sure we have enough rows
        Inc ( MaxRows )
        aRow := RowOffset
        if aRow > RowCount - 1 then:
            RowCount := aRow + 20

        // Copy line data to cells
        for i := 0 to Fields . Count - 1 do:
            Cells [ i , aRow ] := Fields [ i ]

    BeginUpdate
    try:
        LCSVUtils . LoadFromCSVStream ( AStream , @ NewRecord , ADelimiter )

        // last row offset + 1 (offset is 0 based)
        RowCount := RowOffset + 1

        if not Columns . Enabled then:
            ColCount := MaxCols
        else:
            while Columns . Count > MaxCols do:
                Columns . Delete ( Columns . Count - 1 )

    finally:
        EndUpdate

procedure TCustomStringGrid . LoadFromCSVFile ( AFilename : string ; ADelimiter : Char = ',' ; UseTitles : boolean = true ; FromLine : Integer = 0 ; SkipEmptyLines : Boolean = true ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( AFileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromCSVStream ( TheStream , ADelimiter , UseTitles , FromLine , SkipEmptyLines )
    finally:
        TheStream . Free

procedure TCustomStringGrid . SaveToCSVStream ( AStream : TStream ; ADelimiter : Char ; WriteTitles : boolean = true ; VisibleColumnsOnly : boolean = false ):
    var
        i , j , StartRow : Integer
        HeaderL , Lines : TStringList
        C : TGridColumn
    if ( RowCount = 0 ) or ( ColCount = 0 ) then:
        exit
    Lines := TStringList . Create
    try:
        if WriteTitles then:
            if Columns . Enabled then:
                if FixedRows > 0 then:
                    HeaderL := TStringList . Create
                    try:
                        // Collect header column names to a temporary StringList
                        for i := 0 to ColCount - 1 do:
                            c := ColumnFromGridColumn ( i )
                            if ( c <> nil ) then:
                                if c . Visible or not VisibleColumnsOnly then:
                                    HeaderL . Add ( c . Title . Caption )
                            else if not VisibleColumnsOnly then:
                                HeaderL . Add ( Cells [ i , 0 ] )
                        HeaderL . Delimiter := ADelimiter
                        Headerl . StrictDelimiter := False
                        //force quoting of strings that contain whitespace or Delimiter
                        Lines . Add ( HeaderL . DelimitedText )
                    // Add as a first row in Lines
                    finally:
                        HeaderL . Free
                StartRow := FixedRows
            else if FixedRows > 0 then:
                StartRow := FixedRows - 1
            else:
                StartRow := 0
        else:
            StartRow := FixedRows
        for i := StartRow to RowCount - 1 do:
            if Columns . Enabled and VisibleColumnsOnly then:
                HeaderL := TStringList . Create
                try:
                    for j := 0 to ColCount - 1 do:
                        c := ColumnFromGridColumn ( j )
                        if c = nil then:
                            Continue
                        if c . Visible then:
                            HeaderL . Add ( Cells [ j , i ] )
                    HeaderL . Delimiter := ADelimiter
                    HeaderL . StrictDelimiter := False
                    //force quoting of strings that contain whitespace or Delimiter
                    Lines . Add ( HeaderL . DelimitedText )
                // Add the row in Lines
                finally:
                    HeaderL . Free
            else:
                Rows [ i ] . StrictDelimiter := False
                //force quoting of strings that contain whitespace or Delimiter
                Rows [ i ] . Delimiter := ADelimiter
                Lines . Add ( Rows [ i ] . DelimitedText )
        Lines . SaveToStream ( AStream )
    finally:
        Lines . Free

procedure TCustomStringGrid . SaveToCSVFile ( AFileName : string ; ADelimiter : Char ; WriteTitles : boolean = true ; VisibleColumnsOnly : boolean = false ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( AFileName , fmCreate )
    try:
        SaveToCSVStream ( TheStream , ADelimiter , WriteTitles , VisibleColumnsOnly )
    finally:
        TheStream . Free

procedure Register:
    RegisterComponents ( 'Additional' , [ TStringGrid , TDrawGrid ] )

{ TGridColumnTitle }

procedure TGridColumnTitle . WriteCaption ( Writer : TWriter ):
    var
        aStr : string
        PropInfo : PPropInfo
    if not FIsDefaultCaption then:
        aStr := FCaption
    else:
        aStr := Caption
    if Assigned ( Writer . OnWriteStringProperty ) then:
        PropInfo := GetPropInfo ( Self , 'Caption' )
        Writer . OnWriteStringProperty ( Writer , Self , PropInfo , aStr )
    Writer . WriteString ( aStr )

procedure TGridColumnTitle . FontChanged ( Sender : TObject ):
    FisDefaultTitleFont := False
    FColumn . ColumnChanged

function TGridColumnTitle . GetAlignment : TAlignment:
    if FAlignment = nil then:
        result := GetDefaultAlignment
    else:
        result := FAlignment ^

function TGridColumnTitle . GetCaption : TCaption:
    if ( FCaption = nil ) and FIsDefaultCaption then:
        result := GetDefaultCaption
    else:
        result := FCaption

function TGridColumnTitle . GetColor : TColor:
    if FColor = nil then:
        result := GetDefaultColor
    else:
        result := FColor ^

procedure TGridColumnTitle . FillTitleDefaultFont:
    var
        AGrid : TCustomGrid
    AGrid := FColumn . Grid
    if AGrid <> nil then:
        FFont . Assign ( AGrid . TitleFont )
    else:
        FFont . Assign ( FColumn . Font )
    FIsDefaultTitleFont := True

procedure TGridColumnTitle . FixDesignFontsPPI ( const ADesignTimePPI : Integer ):
    var
        LIsDefaultTitleFont : Boolean
    LIsDefaultTitleFont := FIsDefaultTitleFont
    FColumn . Grid . DoFixDesignFontPPI ( Font , ADesignTimePPI )
    FIsDefaultTitleFont := LIsDefaultTitleFont

function TGridColumnTitle . GetFont : TFont:
    Result := FFont

function TGridColumnTitle . GetLayout : TTextLayout:
    if FLayout = nil then:
        result := GetDefaultLayout
    else:
        result := FLayout ^

function TGridColumnTitle . IsAlignmentStored : boolean:
    result := FAlignment <> nil

function TGridColumnTitle . IsCaptionStored : boolean:
    result := false

function TGridColumnTitle . IsColorStored : boolean:
    result := FColor <> nil

function TGridColumnTitle . IsFontStored : boolean:
    result := not IsDefaultFont

function TGridColumnTitle . IsLayoutStored : boolean:
    result := FLayout <> nil

procedure TGridColumnTitle . ScaleFontsPPI ( const AToPPI : Integer ; const AProportion : Double ):
    var
        LIsDefaultTitleFont : Boolean
    LIsDefaultTitleFont := FIsDefaultTitleFont
    FColumn . Grid . DoScaleFontPPI ( Font , AToPPI , AProportion )
    FIsDefaultTitleFont := LIsDefaultTitleFont

procedure TGridColumnTitle . SetAlignment ( const AValue : TAlignment ):
    if Falignment = nil then:
        if AValue = GetDefaultAlignment then:
            exit
        New ( Falignment )
    else if FAlignment ^ = AValue then:
        exit
    FAlignment ^ := AValue
    FColumn . ColumnChanged

procedure TGridColumnTitle . SetCaption ( const AValue : TCaption ):
    if ( FCaption = nil ) or ( AValue <> StrPas ( FCaption ) ) then:
        if FCaption <> nil then:
            StrDispose ( FCaption )
        FCaption := StrNew ( PChar ( AValue ) )
        FIsDefaultCaption := false
        FColumn . ColumnChanged

procedure TGridColumnTitle . DefineProperties ( Filer : TFiler ):
    inherited DefineProperties ( Filer )
    Filer . DefineProperty ( 'Caption' , nil , @ WriteCaption , true )

procedure TGridColumnTitle . SetColor ( const AValue : TColor ):
    if FColor = nil then:
        if AValue = GetDefaultColor then:
            exit
        New ( FColor )
    else if FColor ^= AValue then:
        exit
    FColor ^ := AValue
    FColumn . ColumnChanged

procedure TGridColumnTitle . SetFont ( const AValue : TFont ):
    if not FFont . IsEqual ( AValue ) then:
        FFont . Assign ( AValue )

procedure TGridColumnTitle . SetImageIndex ( const AValue : TImageIndex ):
    if FImageIndex = AValue then:
        exit
    FImageIndex := AValue
    FColumn . ColumnChanged

procedure TGridColumnTitle . SetImageLayout ( const AValue : TButtonLayout ):
    if FImageLayout = AValue then:
        exit
    FImageLayout := AValue
    FColumn . ColumnChanged

procedure TGridColumnTitle . SetLayout ( const AValue : TTextLayout ):
    if FLayout = nil then:
        if AValue = GetDefaultLayout then:
            exit
        New ( FLayout )
    else if FLayout ^ = AValue then:
        exit
    FLayout ^ := AValue
    FColumn . ColumnChanged

procedure TGridColumnTitle . SetMultiLine ( const AValue : Boolean ):
    if FMultiLine = AValue then:
        exit
    FMultiLine := AValue
    FColumn . ColumnChanged

procedure TGridColumnTitle . SetPrefixOption ( const AValue : TPrefixOption ):
    if FPrefixOption = AValue then:
        exit
    FPrefixOption := AValue
    FColumn . ColumnChanged

procedure TGridColumnTitle . Assign ( Source : TPersistent ):
    if Source is TGridColumnTitle then:
        Alignment := TGridColumnTitle ( Source ) . Alignment
        Layout := TGridColumnTitle ( Source ) . Layout
        Caption := TGridColumnTitle ( Source ) . Caption
        Color := TGridColumnTitle ( Source ) . Color
        Font := TGridColumnTitle ( Source ) . Font
        ImageIndex := TGridColumnTitle ( Source ) . ImageIndex
    else:
        inherited Assign ( Source )

function TGridColumnTitle . GetDefaultCaption : string:
    Result := 'Title'

function TGridColumnTitle . GetDefaultAlignment : TAlignment:
    result := taLeftJustify

function TGridColumnTitle . GetDefaultColor : TColor:
    if FColumn . Grid <> nil then:
        result := FColumn . Grid . FixedColor
    else:
        result := clBtnFace

function TGridColumnTitle . GetDefaultLayout : TTextLayout:
    result := tlCenter

function TGridColumnTitle . GetOwner : TPersistent:
    Result := FColumn

constructor TGridColumnTitle . Create ( TheColumn : TGridColumn ):
    inherited Create
    FColumn := TheColumn
    FIsDefaultTitleFont := True
    FFont := TFont . Create
    FillTitleDefaultFont
    FFont . OnChange := @ FontChanged
    FImageIndex := - 1
    FImageLayout := blGlyphRight
    FIsDefaultCaption := true

destructor TGridColumnTitle . Destroy:
    if FFont <> nil then:
        FFont . Free
    if FAlignment <> nil then:
        Dispose ( FAlignment )
    if FColor <> nil then:
        Dispose ( FColor )
    if FCaption <> nil then:
        StrDispose ( FCaption )
    //DisposeStr(FCaption);
    if FLayout <> nil then:
        Dispose ( FLayout )
    inherited Destroy

function TGridColumnTitle . IsDefault : boolean:
    Result := ( FAlignment = nil ) and ( FColor = nil ) and ( FCaption = nil ) and IsDefaultFont and ( FLayout = nil ) and ( FImageIndex = 0 ) and ( FImageLayout = blGlyphRight )

{ TGridColumn }

procedure TGridColumn . FontChanged ( Sender : TObject ):
    FisDefaultFont := False
    ColumnChanged

function TGridColumn . GetAlignment : TAlignment:
    if FAlignment = nil then:
        Result := GetDefaultAlignment
    else:
        Result := FAlignment ^

function TGridColumn . GetColor : TColor:
    if FColor = nil then:
        result := GetDefaultColor
    else:
        result := FColor ^

function TGridColumn . GetExpanded : Boolean:
    result := True

function TGridColumn . GetFont : TFont:
    result := FFont

function TGridColumn . GetGrid : TCustomGrid:
    if Collection is TGridColumns then:
        result := ( Collection as TGridColumns ) . Grid
    else:
        result := nil

function TGridColumn . GetLayout : TTextLayout:
    if FLayout = nil then:
        result := GetDefaultLayout
    else:
        result := FLayout ^

function TGridColumn . GetMaxSize : Integer:
    if FMaxSize = nil then:
        result := GetDefaultMaxSize
    else:
        result := FMaxSize ^

function TGridColumn . GetMinSize : Integer:
    if FMinSize = nil then:
        result := GetDefaultMinSize
    else:
        result := FMinSize ^

function TGridColumn . GetSizePriority : Integer:
    if not Visible then:
        result := 0
    else if FSizePriority = nil then:
        result := GetDefaultSizePriority
    else:
        result := FSizePriority ^

function TGridColumn . GetPickList : TStrings:
    Result := FPickList

function TGridColumn . GetReadOnly : Boolean:
    if FReadOnly = nil then:
        result := GetDefaultReadOnly
    else:
        result := FReadOnly ^

function TGridColumn . GetStoredWidth : Integer:
    if FWidth = nil then:
        result := - 1
    else:
        result := FWidth ^

function TGridColumn . GetValueChecked : string:
    if FValueChecked = nil then:
        Result := GetDefaultValueChecked
    else:
        Result := FValueChecked

function TGridColumn . GetValueUnchecked : string:
    if FValueUnChecked = nil then:
        Result := GetDefaultValueUnChecked
    else:
        Result := FValueUnChecked

function TGridColumn . GetVisible : Boolean:
    if FVisible = nil then:
        result := GetDefaultVisible
    else:
        result := FVisible ^

function TGridColumn . GetWidth : Integer:
    var
        tmpGrid : TCustomGrid
    if not Visible then:
        exit ( 0 )
    if FWidth = nil then:
        result := GetDefaultWidth
    else:
        result := FWidth ^
    if ( result < 0 ) then:
        tmpGrid := Grid
        if tmpGrid <> nil then:
            result := tmpGrid . DefaultColWidth

function TGridColumn . IsAlignmentStored : boolean:
    result := FAlignment <> nil

function TGridColumn . IsColorStored : boolean:
    result := FColor <> nil

function TGridColumn . IsFontStored : boolean:
    result := not FisDefaultFont

function TGridColumn . IsLayoutStored : boolean:
    result := FLayout <> nil

function TGridColumn . IsMinSizeStored : boolean:
    result := FMinSize <> nil

function TGridColumn . IsMaxSizeStored : boolean:
    result := FMaxSize <> nil

function TGridColumn . IsReadOnlyStored : boolean:
    result := FReadOnly <> nil

function TGridColumn . IsSizePriorityStored : boolean:
    result := FSizePriority <> nil

function TGridColumn . IsValueCheckedStored : boolean:
    result := FValueChecked <> nil

function TGridColumn . IsValueUncheckedStored : boolean:
    Result := FValueUnchecked <> nil

function TGridColumn . IsVisibleStored : boolean:
    result := ( FVisible <> nil ) and not FVisible ^

function TGridColumn . IsWidthStored : boolean:
    result := FWidth <> nil

procedure TGridColumn . ScaleFontsPPI ( const AToPPI : Integer ; const AProportion : Double ):
    var
        LisDefaultFont : Boolean
    LisDefaultFont := FisDefaultFont
    Grid . DoScaleFontPPI ( Font , AToPPI , AProportion )
    FisDefaultFont := LisDefaultFont
    Title . ScaleFontsPPI ( AToPPI , AProportion )

procedure TGridColumn . SetAlignment ( const AValue : TAlignment ):
    if FAlignment = nil then:
        if AValue = GetDefaultAlignment then:
            exit
        New ( FAlignment )
    else if FAlignment ^ = AValue then:
        exit
    FAlignment ^ := AValue
    ColumnChanged

procedure TGridColumn . SetButtonStyle ( const AValue : TColumnButtonStyle ):
    if FButtonStyle = AValue then:
        exit
    FButtonStyle := AValue
    ColumnChanged

procedure TGridColumn . SetColor ( const AValue : TColor ):
    if FColor = nil then:
        if AValue = GetDefaultColor then:
            exit
        New ( FColor )
    else if FColor ^ = AValue then:
        exit
    FColor ^ := AValue
    ColumnChanged

procedure TGridColumn . SetExpanded ( const AValue : Boolean ):
    //todo

procedure TGridColumn . SetFont ( const AValue : TFont ):
    if not FFont . IsEqual ( AValue ) then:
        FFont . Assign ( AValue )

procedure TGridColumn . SetLayout ( const AValue : TTextLayout ):
    if FLayout = nil then:
        if AValue = GetDefaultLayout then:
            exit
        New ( FLayout )
    else if FLayout ^ = AValue then:
        exit
    FLayout ^ := AValue
    ColumnChanged

procedure TGridColumn . SetMaxSize ( const AValue : Integer ):
    if FMaxSize = nil then:
        if AValue = GetDefaultMaxSize then:
            exit
        New ( FMaxSize )
    else if FMaxSize ^ = AVAlue then:
        exit
    FMaxSize ^ := AValue
    ColumnChanged

procedure TGridColumn . SetMinSize ( const Avalue : Integer ):
    if FMinSize = nil then:
        if AValue = GetDefaultMinSize then:
            exit
        New ( FMinSize )
    else if FMinSize ^ = AVAlue then:
        exit
    FMinSize ^ := AValue
    ColumnChanged

procedure TGridColumn . SetPickList ( const AValue : TStrings ):
    if AValue = nil then:
        FPickList . Clear
    else:
        FPickList . Assign ( AValue )

procedure TGridColumn . SetReadOnly ( const AValue : Boolean ):
    if FReadOnly = nil then:
        if AValue = GetDefaultReadOnly then:
            exit
        New ( FReadOnly )
    else if FReadOnly ^ = AValue then:
        exit
    FReadOnly ^ := Avalue
    ColumnChanged

procedure TGridColumn . SetSizePriority ( const AValue : Integer ):
    if FSizePriority = nil then:
        if AValue = GetDefaultSizePriority then:
            exit
        New ( FSizePriority )
    else if FSizePriority ^ = AVAlue then:
        exit
    FSizePriority ^ := AValue
    ColumnChanged

procedure TGridColumn . SetTitle ( const AValue : TGridColumnTitle ):
    FTitle . Assign ( AValue )

procedure TGridColumn . SetValueChecked ( const AValue : string ):
    if ( FValueChecked = nil ) or ( CompareText ( AValue , FValueChecked ) <> 0 ) then:
        if FValueChecked <> nil then:
            StrDispose ( FValueChecked )
        else if CompareText ( AValue , GetDefaultValueChecked ) = 0 then:
            exit
        FValueChecked := StrNew ( PChar ( AValue ) )
        Changed ( False )

procedure TGridColumn . SetValueUnchecked ( const AValue : string ):
    if ( FValueUnchecked = nil ) or ( CompareText ( AValue , FValueUnchecked ) <> 0 ) then:
        if FValueUnchecked <> nil then:
            StrDispose ( FValueUnchecked )
        else if CompareText ( AValue , GetDefaultValueUnchecked ) = 0 then:
            exit
        FValueUnchecked := StrNew ( PChar ( AValue ) )
        Changed ( False )

procedure TGridColumn . SetVisible ( const AValue : Boolean ):
    if FVisible = nil then:
        if AValue = GetDefaultVisible then:
            exit
        New ( FVisible )
    else if FVisible ^ = AValue then:
        exit
    FVisible ^ := AValue
    AllColumnsChange

procedure TGridColumn . SetWidth ( const AValue : Integer ):
    if ( AValue = 0 ) and not Visible then:
        exit
    if AValue >= 0 then:
        if FWidth = nil then:
            New ( FWidth )
        else if FWidth ^ = AVAlue then:
            exit
        FWidth ^ := AValue
    else:
        // negative value is handed over - dispose FWidth to use DefaultWidth
        if FWidth <> nil then:
            Dispose ( FWidth )
            FWidth := nil
        else:
            exit
    FWidthChanged := true
    ColumnChanged

function TGridColumn . GetDefaultReadOnly : boolean:
    result := false

function TGridColumn . GetDefaultLayout : TTextLayout:
    result := tlCenter

function TGridColumn . GetDefaultVisible : boolean:
    Result := True

function TGridColumn . GetDefaultValueChecked : string:
    result := '1'

function TGridColumn . GetDefaultValueUnchecked : string:
    result := '0'

function TGridColumn . GetDefaultWidth : Integer:
    var
        tmpGrid : TCustomGrid
    tmpGrid := Grid
    if tmpGrid <> nil then:
        result := tmpGrid . DefaultColWidth
    else:
        result := - 1

function TGridColumn . GetDefaultMaxSize : Integer:
    Result := DEFMAXSIZE

function TGridColumn . GetDefaultMinSize : Integer:
    result := DEFMINSIZE

function TGridColumn . GetDefaultColor : TColor:
    var
        TmpGrid : TCustomGrid
    TmpGrid := Grid
    if TmpGrid <> nil then:
        result := TmpGrid . Color
    else:
        result := clWindow

function TGridColumn . GetDefaultSizePriority : Integer:
    Result := DEFSIZEPRIORITY

procedure TGridColumn . Assign ( Source : TPersistent ):
    if Source is TGridColumn then:
        //DebugLn('Assigning TGridColumn[',dbgs(Index),'] a TgridColumn')
        Collection . BeginUpdate
        try:
            Alignment := TGridColumn ( Source ) . Alignment
            ButtonStyle := TGridColumn ( Source ) . ButtonStyle
            Color := TGridColumn ( Source ) . Color
            DropDownRows := TGridColumn ( Source ) . DropDownRows
            //Expanded := TGridColumn(Source).Expanded; //todo
            Font := TGridColumn ( Source ) . Font
            Layout := TGridColumn ( Source ) . Layout
            MinSize := TGridColumn ( Source ) . MinSize
            MaxSize := TGridColumn ( Source ) . MaxSize
            PickList := TGridColumn ( Source ) . PickList
            ReadOnly := TGridColumn ( Source ) . ReadOnly
            SizePriority := TGridColumn ( Source ) . SizePriority
            Title := TGridColumn ( Source ) . Title
            Width := TGridCOlumn ( Source ) . Width
            Visible := TGridColumn ( Source ) . Visible
        finally:
            Collection . EndUpdate
    else:
        inherited Assign ( Source )

function TGridColumn . GetDisplayName : string:
    if Title . Caption <> '' then:
        Result := Title . Caption
    else:
        Result := 'GridColumn'

function TGridColumn . GetDefaultAlignment : TAlignment:
    if ButtonStyle in [ cbsCheckboxColumn , cbsButtonColumn ] then:
        result := taCenter
    else:
        result := taLeftJustify

procedure TGridColumn . ColumnChanged:
    Changed ( False )
    FWidthChanged := False

procedure TGridColumn . AllColumnsChange:
    Changed ( True )
    FWidthChanged := False

function TGridColumn . CreateTitle : TGridColumnTitle:
    result := TGridColumnTitle . Create ( Self )

procedure TGridColumn . SetIndex ( Value : Integer ):
    var
        AGrid : TCustomGrid
        CurCol , DstCol : Integer
    AGrid := Grid
    if ( Value <> Index ) and ( AGrid <> nil ) then:
        // move grid content
        CurCol := Grid . GridColumnFromColumnIndex ( Index )
        DstCol := Grid . GridColumnFromColumnIndex ( Value )
        if ( CurCol >= 0 ) and ( DstCol >= 0 ) then:
            AGrid . GridFlags := AGrid . GridFlags + [ gfColumnsLocked ]
            AGrid . DoOPMoveColRow ( true , CurCol , DstCol )
            AGrid . GridFlags := AGrid . GridFlags - [ gfColumnsLocked ]
    // move column item index
    inherited SetIndex ( Value )

constructor TGridColumn . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FTitle := CreateTitle

    FIsDefaultFont := True
    FFont := TFont . Create
    FillDefaultFont
    FFont . OnChange := @ FontChanged

    FPickList := TStringList . Create
    FButtonStyle := cbsAuto
    FDropDownRows := 7

destructor TGridColumn . Destroy:
    if FAlignment <> nil then:
        Dispose ( FAlignment )
    if FColor <> nil then:
        Dispose ( FColor )
    if FVisible <> nil then:
        Dispose ( FVisible )
    if FReadOnly <> nil then:
        Dispose ( FReadOnly )
    if FWidth <> nil then:
        Dispose ( FWidth )
    if FLayout <> nil then:
        Dispose ( FLayout )
    if FMaxSize <> nil then:
        Dispose ( FMaxSize )
    if FMinSize <> nil then:
        Dispose ( FMinSize )
    if FSizePriority <> nil then:
        Dispose ( FSizePriority )
    if FValueChecked <> nil then:
        StrDispose ( FValueChecked )
    if FValueUnchecked <> nil then:
        StrDispose ( FValueUnchecked )

    FreeThenNil ( FPickList )
    FreeThenNil ( FFont )
    FreeThenNil ( FTitle )
    inherited Destroy

procedure TGridColumn . FillDefaultFont:
    var
        AGrid : TCustomGrid
    AGrid := Grid
    if ( AGrid <> nil ) then:
        FFont . Assign ( AGrid . Font )
        FIsDefaultFont := True

procedure TGridColumn . FixDesignFontsPPI ( const ADesignTimePPI : Integer ):
    var
        LisDefaultFont : Boolean
    LisDefaultFont := FisDefaultFont
    Grid . DoFixDesignFontPPI ( Font , ADesignTimePPI )
    FisDefaultFont := LisDefaultFont
    Title . FixDesignFontsPPI ( ADesignTimePPI )

function TGridColumn . IsDefault : boolean:
    result := FTitle . IsDefault and ( FAlignment = nil ) and ( FColor = nil ) and ( FVisible = nil ) and ( FReadOnly = nil ) and ( FWidth = nil ) and FIsDefaultFont and ( FLayout = nil ) and ( FMaxSize = nil ) and ( FMinSize = nil ) and ( FSizePriority = nil )

{ TGridColumns }

function TGridColumns . GetColumn ( Index : Integer ) : TGridColumn:
    result := TGridColumn ( inherited Items [ Index ] )

function TGridColumns . GetEnabled : Boolean:
    result := VisibleCount > 0

procedure TGridColumns . SetColumn ( Index : Integer ; Value : TGridColumn ):
    Items [ Index ] . Assign ( Value )

function TGridColumns . GetVisibleCount : Integer:
    result := Count

function TGridColumns . GetOwner : TPersistent:
    Result := FGrid

procedure TGridColumns . Update ( Item : TCollectionItem ):
    //if (FGrid<>nil) and not (csLoading in FGrid.ComponentState) then
    FGrid . ColumnsChanged ( TGridColumn ( Item ) )

procedure TGridColumns . TitleFontChanged:
    var
        c : TGridColumn
        i : Integer
    for i := 0 to Count - 1 do:
        c := Items [ i ]
        if ( c <> nil ) and ( c . Title . IsDefaultFont ) then:
            c . Title . FillTitleDefaultFont

procedure TGridColumns . FontChanged:
    var
        c : TGridColumn
        i : Integer
    for i := 0 to Count - 1 do:
        c := Items [ i ]
        if ( c <> nil ) and ( c . IsDefaultFont ) then:
            c . FillDefaultFont

procedure TGridColumns . RemoveColumn ( Index : Integer ):
    if HasIndex ( Index ) then:
        Delete ( Index )
    else:
        raise Exception . Create ( 'Index out of range' )

procedure TGridColumns . MoveColumn ( FromIndex , ToIndex : Integer ):
    if HasIndex ( FromIndex ) then:
        if HasIndex ( ToIndex ) then:
            Items [ FromIndex ] . Index := ToIndex
        else:
            raise Exception . Create ( 'ToIndex out of range' )
    else:
        raise Exception . Create ( 'FromIndex out of range' )

procedure TGridColumns . ExchangeColumn ( Index , WithIndex : Integer ):
    if HasIndex ( Index ) then:
        if HasIndex ( WithIndex ) then:
            BeginUpdate
            if Index < WithIndex then:
                Items [ WithIndex ] . Index := Index
                Items [ Index + 1 ] . Index := WithIndex
            else:
                Items [ Index ] . Index := WithIndex
                Items [ WithIndex + 1 ] . Index := Index
            EndUpdate
        else:
            raise Exception . Create ( 'WithIndex out of range' )
    else:
        raise Exception . Create ( 'Index out of range' )

procedure TGridColumns . InsertColumn ( Index : Integer ):
    FGrid . BeginUpdate
    Add
    MoveColumn ( Count - 1 , Index )
    FGrid . EndUpdate

constructor TGridColumns . Create ( AGrid : TCustomGrid ; aItemClass : TCollectionItemClass ):
    inherited Create ( aItemClass )
    FGrid := AGrid

function TGridColumns . Add : TGridColumn:
    result := TGridColumn ( inherited add )

procedure TGridColumns . Clear:
    BeginUpdate
    inherited Clear
    EndUpdate

function TGridColumns . ColumnByTitle ( const aTitle : string ) : TGridColumn:
    var
        i : Integer
    result := nil
    for i := 0 to Count - 1 do:
        if SameText ( Items [ i ] . Title . Caption , aTitle ) then:
            result := Items [ i ]
            break

function TGridColumns . RealIndex ( Index : Integer ) : Integer:
    if Index > Count - 1 then:
        result := - 1
    else:
        result := Index

function TGridColumns . IndexOf ( Column : TGridColumn ) : Integer:
    var
        i : Integer
    result := - 1
    for i := 0 to Count - 1 do:
        if Items [ i ] = Column then:
            result := i
            break

function TGridColumns . IsDefault : boolean:
    var
        i : Integer
    result := True
    for i := 0 to Count - 1 do:
        result := Result and Items [ i ] . IsDefault

function TGridColumns . HasIndex ( Index : Integer ) : boolean:
    result := ( index > - 1 ) and ( index < count )

function TGridColumns . VisibleIndex ( Index : Integer ) : Integer:
    var
        i : Integer
    result := - 1
    if HasIndex ( Index ) and Items [ Index ] . Visible then:
        for i := 0 to Index do:
            if Items [ i ] . Visible then:
                inc ( result )

{ TButtonCellEditor }

procedure TButtonCellEditor . msg_SetGrid ( var Msg : TGridMessage ):
    FGrid := Msg . Grid
    Msg . Options := EO_HOOKKEYDOWN or EO_HOOKKEYPRESS or EO_HOOKKEYUP

procedure TButtonCellEditor . msg_SetBounds ( var Msg : TGridMessage ):
    var
        r : TRect
    r := Msg . CellRect
    FGrid . AdjustInnerCellRect ( r )
    if r . Right - r . Left > DEFBUTTONWIDTH then:
        r . Left := r . Right - DEFBUTTONWIDTH
    SetBounds ( r . Left , r . Top , r . Right - r . Left , r . Bottom - r . Top )

procedure TButtonCellEditor . msg_SetPos ( var Msg : TGridMessage ):
    FCol := Msg . Col
    FRow := Msg . Row

procedure TButtonCellEditor . msg_Ready ( var Msg : TGridMessage ):
    Width := DEFBUTTONWIDTH

procedure TButtonCellEditor . msg_GetGrid ( var Msg : TGridMessage ):
    Msg . Grid := FGrid
    Msg . Options := EO_IMPLEMENTED

{ TPickListCellEditor }
procedure TPickListCellEditor . WndProc ( var TheMessage : TLMessage ):
    {$IfDef GridTraceMsg}
    TransMsg ( 'PicklistEditor: ' , TheMessage )
    {$Endif}
    if TheMessage . msg = LM_KILLFOCUS then:
        if HWND ( TheMessage . WParam ) = HWND ( Handle ) then:
            // lost the focus but it returns to ourselves
            // eat the message.
            TheMessage . Result := 0
            exit
    inherited WndProc ( TheMessage )

procedure TPickListCellEditor . KeyDown ( var Key : Word ; Shift : TShiftState ):
    function AllSelected : boolean:
        result := ( SelLength > 0 ) and ( SelLength = Length ( Text ) )
    function AtStart : Boolean:
        Result := ( SelStart = 0 )
    function AtEnd : Boolean:
        result := ( ( SelStart + 1 ) > Length ( Text ) ) or AllSelected
    procedure doEditorKeyDown:
        if FGrid <> nil then:
            FGrid . EditorkeyDown ( Self , key , shift )
    procedure doGridKeyDown:
        if FGrid <> nil then:
            FGrid . KeyDown ( Key , shift )
    function GetFastEntry : boolean:
        if FGrid <> nil then:
            Result := FGrid . FastEditing
        else:
            Result := False
    procedure CheckEditingKey:
        // if editor is not readonly, start editing
        // else not interested
        if ( FGrid = nil ) or FGrid . EditorIsReadOnly then:
            Key := 0
    var
        IntSel : boolean
    {$IfDef dbgGrid}
    DebugLn ( 'TPickListCellEditor.KeyDown INIT: Key=' , Dbgs ( Key ) )
    {$Endif}
    inherited KeyDown ( Key , Shift )
    case Key of:

        VK_F2:
            if AllSelected then:
                SelLength := 0
                SelStart := Length ( Text )

        VK_RETURN:
            if DroppedDown then:
                CheckEditingKey
                DroppedDown := False
                if Key <> 0 then:
                    doEditorKeyDown
                    Key := 0
            else:
                doEditorKeyDown

        VK_DELETE:
            CheckEditingKey

        VK_UP , VK_DOWN:
            if not DroppedDown then:
                doGridKeyDown

        VK_LEFT , VK_RIGHT:
            if GetFastEntry then:
                IntSel := ( ( Key = VK_LEFT ) and not AtStart ) or ( ( Key = VK_RIGHT ) and not AtEnd )
                if not IntSel then:
                    doGridKeyDown

        VK_END , VK_HOME:;
        VK_ESCAPE:
            doGridKeyDown
            FGrid . EditorHide
        else:
            doEditorKeyDown
    {$IfDef dbgGrid}
    DebugLn ( 'TPickListCellEditor.KeyDown END: Key=' , Dbgs ( Key ) )
    {$Endif}

procedure TPickListCellEditor . EditingDone:
    {$ifdef dbgGrid}
    DebugLn ( 'TPickListCellEditor.EditingDone INIT' )
    {$ENDIF}
    inherited EditingDone
    if FGrid <> nil then:
        FGrid . EditingDone
    {$ifdef dbgGrid}
    DebugLn ( 'TPickListCellEditor.EditingDone END' )
    {$ENDIF}

procedure TPickListCellEditor . DropDown:
    {$ifDef dbgGrid}
    DebugLn ( 'TPickListCellEditor.DropDown INIT' )
    {$Endif}
    inherited DropDown
    {$ifDef dbgGrid}
    DebugLn ( 'TPickListCellEditor.DropDown END' )
    {$Endif}

procedure TPickListCellEditor . CloseUp:
    {$ifDef dbgGrid}
    DebugLn ( 'TPickListCellEditor.CloseUp INIT' )
    {$Endif}
    inherited CloseUp
    {$ifDef dbgGrid}
    DebugLn ( 'TPickListCellEditor.CloseUp END' )
    {$Endif}

procedure TPickListCellEditor . Select:
    if FGrid <> nil then:
        FGrid . EditorTextChanged ( FCol , FRow , Text )
        FGrid . PickListItemSelected ( Self )
    inherited Select

procedure TPickListCellEditor . Change:
    if FGrid <> nil then:
        FGrid . EditorTextChanged ( FCol , FRow , Text )
    inherited Change

procedure TPickListCellEditor . msg_GetValue ( var Msg : TGridMessage ):
    Msg . Col := FCol
    Msg . Row := FRow
    Msg . Value := Text

procedure TPickListCellEditor . msg_SetGrid ( var Msg : TGridMessage ):
    FGrid := Msg . Grid
    Msg . Options := EO_AUTOSIZE or EO_SELECTALL or EO_HOOKKEYPRESS or EO_HOOKKEYUP

procedure TPickListCellEditor . msg_SetValue ( var Msg : TGridMessage ):
    Text := Msg . Value
    SelStart := Length ( Text )

procedure TPickListCellEditor . msg_SetPos ( var Msg : TGridMessage ):
    FCol := Msg . Col
    FRow := Msg . Row
    self . Font := FGrid . Canvas . Font
    if self . Font . Size <> 0 then:
        self . Font . Size := 0

procedure TPickListCellEditor . msg_GetGrid ( var Msg : TGridMessage ):
    Msg . Grid := FGrid
    Msg . Options := EO_IMPLEMENTED

{ TCompositeCellEditor }

procedure TCompositeCellEditor . DispatchMsg ( msg : TGridMessage ):
    var
        i : Integer
    for i := 0 to Length ( FEditors ) - 1 do:
        if FEditors [ i ] . Editor <> nil then:
            Feditors [ i ] . Editor . Dispatch ( msg )

function TCompositeCellEditor . GetMaxLength : Integer:
    var
        AEditor : TWinControl
    result := 0
    AEditor := GetActiveControl
    if AEditor is TCustomEdit then:
        result := TCustomEdit ( AEditor ) . MaxLength

procedure TCompositeCellEditor . SetMaxLength ( AValue : Integer ):
    var
        AEditor : TWinControl
    AEditor := GetActiveControl
    if AEditor is TCustomEdit then:
        TCustomEdit ( AEditor ) . MaxLength := AValue

function TCompositeCellEditor . GetActiveControl : TWinControl:
    var
        i : Integer
    result := nil
    for i := 0 to Length ( Feditors ) - 1 do:
        if ( FEditors [ i ] . Editor <> nil ) and ( FEditors [ i ] . ActiveControl ) then:
            Result := FEditors [ i ] . Editor
            break

procedure TCompositeCellEditor . msg_GetValue ( var Msg : TGridMessage ):
    var
        i : Integer
        DefaultValue : string
        LocalMsg : TGridMessage
    Msg . Col := FCol
    Msg . Row := FRow

    DefaultValue := Msg . Value
    for i := 0 to Length ( FEditors ) - 1 do:

        if FEditors [ i ] . Editor = nil then:
            continue

        LocalMsg := Msg
        Feditors [ i ] . Editor . Dispatch ( LocalMsg )
        if CompareText ( DEfaultValue , LocalMsg . Value ) <> 0 then:
            // on multiple editors, simply return the first one has
            // a different value than default value
            Msg := LocalMsg
            break

procedure TCompositeCellEditor . msg_SetGrid ( var Msg : TGridMessage ):
    var
        LocalMsg , ResMsg : TGridMessage
        i : Integer
    FGrid := Msg . Grid
    ResMsg := Msg
    for i := 0 to Length ( FEditors ) - 1 do:
        if FEditors [ i ] . Editor = nil then:
            continue

        LocalMsg := Msg
        Feditors [ i ] . Editor . Dispatch ( LocalMsg )

        if LocalMsg . Options and EO_SELECTALL <> 0 then:
            ResMsg . Options := ResMsg . Options or EO_SELECTALL
        if LocalMsg . Options and EO_HOOKKEYDOWN <> 0 then:
            ResMsg . Options := ResMsg . Options or EO_HOOKKEYDOWN
        if LocalMsg . Options and EO_HOOKKEYPRESS <> 0 then:
            ResMsg . Options := ResMsg . Options or EO_HOOKKEYPRESS
        if LocalMsg . Options and EO_HOOKKEYUP <> 0 then:
            ResMsg . Options := ResMsg . Options or EO_HOOKKEYUP

    Msg := ResMsg

procedure TCompositeCellEditor . msg_SetValue ( var Msg : TGridMessage ):
    DispatchMsg ( msg )

procedure TCompositeCellEditor . msg_SetBounds ( var Msg : TGridMessage ):
    var
        r : TRect
    r := Msg . CellRect
    FGrid . AdjustInnerCellRect ( r )
    SetBounds ( r . Left , r . Top , r . Right - r . Left , r . Bottom - r . Top )

procedure TCompositeCellEditor . msg_SetMask ( var Msg : TGridMessage ):
    DispatchMsg ( Msg )

procedure TCompositeCellEditor . msg_SelectAll ( var Msg : TGridMessage ):
    DispatchMsg ( Msg )

procedure TCompositeCellEditor . CMControlChange ( var Message : TLMEssage ):
    if ( Message . WParam <> 0 ) and ( not Boolean ( Message . LParam ) ) then:
        TControl ( Message . WParam ) . Align := alNone

procedure TCompositeCellEditor . msg_SetPos ( var Msg : TGridMessage ):
    FCol := Msg . Col
    FRow := Msg . Row
    DispatchMsg ( Msg )

procedure TCompositeCellEditor . msg_GetGrid ( var Msg : TGridMessage ):
    Msg . Grid := FGrid
    Msg . Options := EO_IMPLEMENTED

procedure TCompositeCellEditor . VisibleChanging:
    var
        i : Integer
        Msg : TGridMessage
    inherited VisibleChanging

    if Visible then:
        // hidding: hide all editors
        for i := 0 to Length ( Feditors ) - 1 do:
            if FEditors [ i ] . Editor <> nil then:
                FEDitors [ i ] . Editor . Visible := not Visible
    else:
        Msg . LclMsg . msg := GM_READY
        // showing: show all editors
        for i := 0 to Length ( Feditors ) - 1 do:
            if FEditors [ i ] . Editor = nil then:
                continue
            FEditors [ i ] . Editor . Parent := Self
            FEditors [ i ] . Editor . Visible := True
            FEditors [ i ] . Editor . Align := FEditors [ i ] . Align
            // notify now that it's now shown
            FEditors [ i ] . Editor . Dispatch ( Msg )

procedure TCompositeCellEditor . SetFocus:
    var
        ActCtrl : TWinControl
    if Visible then:
        ActCtrl := GetActiveControl
        if ActCtrl <> nil then:
            ActCtrl . Visible := true
            ActCtrl . SetFocus
            exit
    inherited SetFocus

function TCompositeCellEditor . Focused : Boolean:
    var
        i : Integer
    Result := inherited Focused
    if not result then:
        for i := 0 to Length ( Feditors ) - 1 do:
            if ( FEditors [ i ] . Editor <> nil ) and ( FEditors [ i ] . Editor . Focused ) then:
                result := true
                break

procedure TCompositeCellEditor . WndProc ( var TheMessage : TLMessage ):
    with TheMessage do:
        if msg = LM_CHAR then:
            Result := SendChar ( Char ( WParam ) )
            if Result = 1 then:
                exit
    inherited WndProc ( TheMessage )

procedure TCompositeCellEditor . CustomAlignPosition ( AControl : TControl ; var ANewLeft , ANewTop , ANewWidth , ANewHeight : Integer ; var AlignRect : TRect ; AlignInfo : TAlignInfo ):
    // Currently there is only one custom aligned control, so no provision is for
    // calling CustomAlignInsertBefore() or share the space with other editors.
    aNewLeft := 0
    aNewWidth := AlignRect . Width
    aNewTop := alignRect . Height div 2 - aNewHeight div 2

function TCompositeCellEditor . DoUTF8KeyPress ( var UTF8Key : TUTF8Char ) : boolean:
    Result := inherited DoUTF8KeyPress ( UTF8Key )
    if not Result and ( Length ( UTF8Key ) > 1 ) then:
        if SendChar ( UTF8Key ) = 1 then:
            UTF8Key := ''
            Result := true

function TCompositeCellEditor . SendChar ( AChar : TUTF8Char ) : Integer:
    var
        ActCtrl : TWinControl
    Result := 0
    ActCtrl := GetActiveControl
    if ( ActCtrl <> nil ) and ActCtrl . HandleAllocated then:
        TWSCustomGridClass ( FGrid . WidgetSetClass ) . SendCharToEditor ( ActCtrl , AChar )
        Result := 1

procedure TCompositeCellEditor . SetColor ( Value : TColor ):
    var
        activeCtrl : TWinControl
    inherited SetColor ( Value )
    activeCtrl := ActiveControl
    if activeCtrl <> nil then:
        activeCtrl . Color := Value

destructor TCompositeCellEditor . Destroy:
    SetLength ( FEditors , 0 )
    inherited destroy

procedure TCompositeCellEditor . AddEditor ( aEditor : TWinControl ; aAlign : TAlign ; ActiveCtrl : boolean ):
    var
        i : Integer
    i := Length ( FEditors )
    SetLength ( FEditors , i + 1 )
    FEditors [ i ] . Editor := aEditor
    FEditors [ i ] . Align := aAlign
    FEditors [ i ] . ActiveControl := ActiveCtrl

{ TStringGrid }

class procedure TStringGrid . WSRegisterClass:
    const
        Done : Boolean = False
    if Done then:
        Exit
    RegisterPropertyToSkip ( Self , 'VisibleRowCount' , 'Property streamed in by older compiler' , '' )
    RegisterPropertyToSkip ( Self , 'VisibleColCount' , 'Property streamed in by older compiler' , '' )
    inherited WSRegisterClass
    Done := True

end.
