{ $Id$}
{
 /***************************************************************************
                               DBGrids.pas
                               -----------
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
TDBGrid and TComponentDataLink for Lazarus
Copyright (C) 2003  Jesus Reyes Aguilar.
email: jesusrmx@yahoo.com.mx

TComponentDatalink idea was taken from Joanna Carter's article
"The Ultimate Datalink?" Delphi Magazine Issue #30 February 1998
}
unit DBGrids

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Math , FileUtil , DB , LazUTF8 , LazLoggerBase , LCLStrConsts , LCLIntf , LCLType , LMessages , Controls , StdCtrls , Graphics , Grids , Dialogs , Themes , Variants , Clipbrd , ImgList , Laz2_XMLCfg

const
    DEFINDICATORCOLWIDTH = 12

type
    TCustomDbGrid = class
    TColumn = class
    EInvalidGridOperation = class ( Exception )

    // Enable or disable editing data
    // Show column titles
    // Show current row indicator
    // Show vertical lines between columns
    // Show horizontal lines between rows
    // Allow using TAB key to navigate grid
    // Allow selection of multiple nonadjacent rows
    // any mouse button can move selection
    // disable deleting records with Ctrl+Delete
    // disable inserting (or append) records
    // show individual cell hints
    // show cell hints if cell text is too long
    // show ... if cell text is truncated
    // Highlight current row
    // dblclicking columns borders (on hdrs) resize col.
    // show memo content instead of (memo) for ftMemo fields
    TDBGridOption = ( dgEditing , dgTitles , dgIndicator , dgColumnResize , dgColumnMove , dgColLines , dgRowLines , dgTabs , dgAlwaysShowEditor , dgRowSelect , dgAlwaysShowSelection , dgConfirmDelete , dgCancelOnExit , dgMultiselect , dgHeaderHotTracking , dgHeaderPushedLook , dgPersistentMultiSelect , dgAutoSizeColumns , dgAnyButtonCanSelect , dgDisableDelete , dgDisableInsert , dgCellHints , dgTruncCellHints , dgCellEllipsis , dgRowHighlight , dgThumbTracking , dgDblClickAutoSize , dgDisplayMemoText )
    TDbGridOptions = set of TDbGridOption

    // if uncustomized columns, add them anyway?
    // enable the use of checkbox in columns
    TDbGridExtraOption = ( dgeAutoColumns , dgeCheckboxColumn )
    TDbGridExtraOptions = set of TDbGridExtraOption

    TDbGridStatusItem = ( gsUpdatingData , gsAddingAutoColumns , gsRemovingAutoColumns , gsAutoSized , gsStartEditing , gsLoadingGrid )
    TDbGridStatus = set of TDbGridStatusItem

    TDataSetScrolledEvent = procedure ( DataSet : TDataSet ; Distance : Integer ) of object

    TFocusControlEvent = procedure ( aField : TFieldRef ) of object

    TDBGridClickEvent = procedure ( Column : TColumn ) of object

    TMovedEvent = procedure ( Sender : TObject ; FromIndex , ToIndex : Integer ) of object

    TDrawColumnCellEvent = procedure ( Sender : TObject ; const Rect : TRect ; DataCol : Integer ; Column : TColumn ; State : TGridDrawState ) of object

    TGetDbEditMaskEvent = procedure ( Sender : TObject ; const Field : TField ; var Value : string ) of object

    TDbGridSelEditorEvent = procedure ( Sender : TObject ; Column : TColumn ; var Editor : TWinControl ) of object

    TPrepareDbGridCanvasEvent = procedure ( sender : TObject ; DataCol : Integer ; Column : TColumn ; AState : TGridDrawState ) of object

    TDbGridCheckBoxBitmapEvent = procedure ( Sender : TObject ; const CheckedState : TCheckboxState ; var ABitmap : TBitmap ) of object

    TDbGridCheckboxStateEvent = procedure ( Sender : TObject ; Column : TColumn ; var AState : TCheckboxState ) of object

    TDbGridCellHintEvent = procedure ( Sender : TObject ; Column : TColumn ; var AText : String ) of object

type

    TBookmarkList = class
    TBookmarkedRecordEnumeratorOptions = set of ( breDisableDataset , breStopOnInvalidBookmark , breRestoreCurrent )

    { TBookmarkedRecordEnumerator }

    TBookmarkedRecordEnumerator = class:
        private
        fBookmarkList : TBookmarkList
        fBookmarkIndex : Integer
        fCurrent , fBook : TBookmark
        fDataset : TDataset
        fOptions : TBookmarkedRecordEnumeratorOptions
        public
        constructor Create ( bookList : TBookmarkList ; aGrid : TCustomDbGrid ; anOptions : TBookmarkedRecordEnumeratorOptions )
        destructor Destroy; override;
        function MoveNext : boolean
        function GetEnumerator : TBookmarkedRecordEnumerator
        property Current : TBookmark read fCurrent
        property Options : TBookmarkedRecordEnumeratorOptions read fOptions write fOptions

    { TBookmarkList }

    TBookmarkList = class:
        private
        FList : TFPList
        // list of TBookmark
        FGrid : TCustomDbGrid
        FDataset : TDataset
        FCanDoBinarySearch : boolean
        function GetCount : integer
        function GetCurrentRowSelected : boolean
        function GetItem ( AIndex : Integer ) : TBookmark
        procedure SetCurrentRowSelected ( const AValue : boolean )
        procedure CheckActive
        public
        constructor Create ( AGrid : TCustomDbGrid )
        destructor Destroy; override;
        procedure Clear
        procedure Delete
        function Find ( const Item : TBookmark ; var AIndex : Integer ) : boolean
        function IndexOf ( const Item : TBookmark ) : Integer
        function Refresh : boolean
        function GetEnumerator ( opt : TBookmarkedRecordEnumeratorOptions = [ breDisableDataset , breRestoreCurrent ] ) : TBookmarkedRecordEnumerator

        property Count : integer read GetCount
        property CurrentRowSelected : boolean read GetCurrentRowSelected write SetCurrentRowSelected
        property Items [ AIndex : Integer ] : TBookmark read GetItem
        default

    { TComponentDataLink }

    TComponentDataLink = class ( TDatalink ):
        private
        FDataSet : TDataSet
        FDataSetName : string
        FModified : Boolean
        FOnDatasetChanged : TDatasetNotifyEvent
        fOnDataSetClose : TDataSetNotifyEvent
        fOnDataSetOpen : TDataSetNotifyEvent
        FOnDataSetScrolled : TDataSetScrolledEvent
        FOnEditingChanged : TDataSetNotifyEvent
        fOnFocusControl : TFocusControlEvent
        fOnInvalidDataSet : TDataSetNotifyEvent
        fOnInvalidDataSource : TDataSetNotifyEvent
        FOnLayoutChanged : TDataSetNotifyEvent
        fOnNewDataSet : TDataSetNotifyEvent
        FOnRecordChanged : TFieldNotifyEvent
        FOnUpdateData : TDataSetNotifyEvent

        function GetDataSetName : string
        function GetFields ( Index : Integer ) : TField
        procedure SetDataSetName ( const AValue : string )
        protected
        procedure RecordChanged ( Field : TField ); override;
        procedure DataSetChanged; override;
        procedure ActiveChanged; override;
        procedure LayoutChanged; override;
        procedure DataSetScrolled ( Distance : Integer ); override;
        // Testing Events
        procedure FocusControl ( Field : TFieldRef ); override;
        procedure CheckBrowseMode; override;
        procedure EditingChanged; override;
        procedure UpdateData; override;
        function MoveBy ( Distance : Integer ) : Integer; override;
        property Modified : Boolean read FModified write FModified
        public
        property OnRecordChanged : TFieldNotifyEvent read FOnRecordChanged write FOnRecordChanged
        property OnDataSetChanged : TDatasetNotifyEvent read FOnDatasetChanged write FOnDataSetChanged
        property OnNewDataSet : TDataSetNotifyEvent read fOnNewDataSet write fOnNewDataSet
        property OnDataSetOpen : TDataSetNotifyEvent read fOnDataSetOpen write fOnDataSetOpen
        property OnInvalidDataSet : TDataSetNotifyEvent read fOnInvalidDataSet write fOnInvalidDataSet
        property OnInvalidDataSource : TDataSetNotifyEvent read fOnInvalidDataSource write fOnInvalidDataSource
        property OnFocusControl : TFocusControlEvent read fOnFocusControl write fOnFocusControl
        property OnLayoutChanged : TDataSetNotifyEvent read FOnLayoutChanged write FOnLayoutChanged
        property OnDataSetClose : TDataSetNotifyEvent read fOnDataSetClose write fOnDataSetClose
        property OnDataSetScrolled : TDataSetScrolledEvent read FOnDataSetScrolled write FOnDataSetScrolled
        property OnEditingChanged : TDataSetNotifyEvent read FOnEditingChanged write FOnEditingChanged
        property OnUpdateData : TDataSetNotifyEvent read FOnUpdateData write FOnUpdateData
        property DataSetName : string read GetDataSetName write SetDataSetName
        property Fields [ Index : Integer ] : TField read GetFields
        property VisualControl

    { TColumn }

    TColumnTitle = class ( TGridColumnTitle ):
        protected
        function GetDefaultCaption : string; override;

    { TColumn }

    TColumn = class ( TGridColumn ):
        private
        FDisplayFormat : String
        FDisplayFormatChanged : boolean
        FFieldName : String
        FField : TField
        FIsAutomaticColumn : boolean
        FDesignIndex : Integer
        procedure ApplyDisplayFormat
        function GetDataSet : TDataSet
        function GetDisplayFormat : string
        function GetField : TField
        function GetIsDesignColumn : boolean
        function IsDisplayFormatStored : boolean
        procedure SetDisplayFormat ( const AValue : string )
        procedure SetField ( const AValue : TField )
        procedure SetFieldName ( const AValue : String )
        protected
        function CreateTitle : TGridColumnTitle; override;
        function GetDefaultAlignment : TAlignment; override;
        function GetDefaultDisplayFormat : string
        function GetDefaultValueChecked : string; override;
        function GetDefaultValueUnchecked : string; override;
        function GetDefaultVisible : boolean; override;
        function GetDisplayName : string; override;
        function GetDefaultReadOnly : boolean; override;
        function GetDefaultWidth : Integer; override;
        function GetPickList : TStrings; override;
        property IsAutomaticColumn : boolean read FIsAutomaticColumn
        property IsDesignColumn : boolean read GetIsDesignColumn
        procedure LinkField
        public
        constructor Create ( ACollection : TCollection ); override;
        procedure Assign ( Source : TPersistent ); override;
        function IsDefault : boolean; override;
        property DesignIndex : integer read FDesignIndex
        property Field : TField read GetField write SetField
        published
        property FieldName : String read FFieldName write SetFieldName
        property DisplayFormat : string read GetDisplayFormat write SetDisplayFormat stored IsDisplayFormatStored

    TColumnOrder = ( coDesignOrder , coFieldIndexOrder )

    { TDBGridColumns }
    TDBGridColumns = class ( TGridColumns ):
        private
        function GetColumn ( Index : Integer ) : TColumn
        procedure SetColumn ( Index : Integer ; Value : TColumn )
        protected
        procedure Update ( Item : TCollectionItem ); override;
        function ColumnFromField ( Field : TField ) : TColumn
        function HasAutomaticColumns : boolean
        function HasDesignColumns : boolean
        procedure RemoveAutoColumns
        public
        function Add : TColumn
        function ColumnByFieldname ( const aFieldname : string ) : TColumn
        function ColumnByTitle ( const aTitle : string ) : TColumn
        procedure LinkFields
        procedure ResetColumnsOrder ( ColumnOrder : TColumnOrder )
        property Items [ Index : Integer ] : TColumn read GetColumn write SetColumn
        default

    { TCustomDBGrid }

    TCustomDBGrid = class ( TCustomGrid ):
        private
        FDataLink : TComponentDataLink
        FExtraOptions : TDBGridExtraOptions
        FOnCellClick : TDBGridClickEvent
        FOnColEnter , FOnColExit : TNotifyEvent
        FOnColumnMoved : TMovedEvent
        FOnColumnSized : TNotifyEvent
        FOnDrawColumnCell : TDrawColumnCellEvent
        FOnDrawColumnTitle : TDrawColumnCellEvent
        FOnFieldEditMask : TGetDbEditMaskEvent
        FOnTitleClick : TDBGridClickEvent
        FOnSelectEditor : TDbGridSelEditorEvent
        FOnCheckboxBitmap : TDbGridCheckBoxBitmapEvent
        FOnCheckboxState : TDbGridCheckboxStateEvent
        FOptions : TDBGridOptions
        FReadOnly : Boolean
        FColEnterPending : Boolean
        FLayoutChangedCount : integer
        FTempText : string
        FDrawingActiveRecord : Boolean
        FDrawingMultiSelRecord : Boolean
        FDrawingEmptyDataset : Boolean
        FEditingColumn : Integer
        FOldPosition : Integer
        FDefaultColWidths : boolean
        FGridStatus : TDBGridStatus
        FOldControlStyle : TControlStyle
        FSelectedRows : TBookmarkList
        FOnPrepareCanvas : TPrepareDbGridCanvasEvent
        FKeySign : Integer
        FSavedRecord : Integer
        FOnGetCellHint : TDbGridCellHintEvent
        FOnRowMoved : TMovedEvent
        FFixedRowsExtra : Integer
        procedure EmptyGrid
        function GetColumns : TDBGridColumns
        function GetCurrentColumn : TColumn
        function GetCurrentField : TField
        function GetDataSource : TDataSource
        function GetFirstColumn : TColumn
        function GetLastColumn : TColumn
        function GetRecordCount : Integer
        function GetSelectedFieldRect : TRect
        function GetSelectedIndex : Integer
        procedure OnRecordChanged ( Field : TField )
        procedure OnDataSetChanged ( aDataSet : TDataSet )
        procedure OnDataSetOpen ( aDataSet : TDataSet )
        procedure OnDataSetClose ( aDataSet : TDataSet )
        procedure OnEditingChanged ( aDataSet : TDataSet )
        procedure OnInvalidDataSet ( aDataSet : TDataSet )
        procedure OnInvalidDataSource ( aDataSet : TDataset )
        procedure OnFocusControl ( aField : TFieldRef )
        procedure OnLayoutChanged ( aDataSet : TDataSet )
        procedure OnNewDataSet ( aDataSet : TDataset )
        procedure OnDataSetScrolled ( aDataSet : TDataSet ; Distance : Integer )
        procedure OnUpdateData ( aDataSet : TDataSet )
        procedure SetColumns ( const AValue : TDBGridColumns )
        //procedure ReadColumns(Reader: TReader);
        //procedure SetColumns(const AValue: TDBGridColumns);
        procedure SetCurrentField ( const AValue : TField )
        procedure SetDataSource ( const AValue : TDataSource )
        procedure SetExtraOptions ( const AValue : TDBGridExtraOptions )
        procedure SetFixedRowsExtra ( AValue : Integer )
        procedure SetOptions ( const AValue : TDBGridOptions )
        procedure SetRowMoved ( AValue : TMovedEvent )
        procedure SetSelectedIndex ( const AValue : Integer )
        procedure UpdateBufferCount

        // Temporal
        function GetColumnCount : Integer

        function DefaultFieldColWidth ( F : TField ) : Integer

        procedure UpdateGridColumnSizes
        procedure UpdateScrollbarRange
        procedure DoLayoutChanged
        //procedure WriteColumns(Writer: TWriter);

        procedure RestoreEditor
        function ISEOF : boolean
        function ValidDataSet : boolean
        function InsertCancelable : boolean
        procedure StartUpdating
        procedure EndUpdating
        function UpdatingData : boolean
        procedure SwapCheckBox
        procedure ToggleSelectedRow
        procedure SelectRecord ( AValue : boolean )
        procedure GetScrollbarParams ( out aRange , aPage , aPos : Integer )
        procedure CMGetDataLink ( var Message : TLMessage ); message CM_GETDATALINK;
        procedure ClearSelection ( selCurrent : boolean = false )
        function NeedAutoSizeColumns : boolean
        procedure RenewColWidths
        procedure InternalAutoSizeColumn ( aCol : Integer ; aCanvas : TCanvas ; aDatalinkActive : Boolean )
        procedure DoHeaderClick ( Index : Integer )
        protected
        procedure AddAutomaticColumns
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure AutoAdjustColumn ( aCol : Integer ); override;
        procedure BeforeMoveSelection ( const DCol , DRow : Integer ); override;
        procedure BeginLayout
        procedure CellClick ( const aCol , aRow : Integer ; const Button : TMouseButton ); override;
        function CheckDisplayMemo ( aField : TField ) : boolean
        procedure InvalidateSizes
        procedure ColRowMoved ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ); override;
        function ColumnEditorStyle ( aCol : Integer ; F : TField ) : TColumnButtonStyle
        function CreateColumns : TGridColumns; override;
        procedure CreateWnd; override;
        procedure DefineProperties ( Filer : TFiler ); override;
        procedure DefaultDrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState )
        function DefaultEditorStyle ( const Style : TColumnButtonStyle ; const F : TField ) : TColumnButtonStyle
        procedure DoCopyToClipboard; override;
        procedure DoExit; override;
        function DoMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ) : Boolean; override;
        function DoMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ) : Boolean; override;
        procedure DoOnChangeBounds; override;
        procedure DoPrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ); override;
        procedure DoLoadColumn ( sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ); override;
        procedure DoSaveColumn ( sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ); override;
        procedure DrawAllRows; override;
        procedure DrawFocusRect ( aCol , aRow : Integer ; ARect : TRect ); override;
        procedure DrawRow ( ARow : Integer ); override;
        procedure DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); override;
        procedure DrawCellBackground ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState )
        procedure DrawCheckboxBitmaps ( aCol : Integer ; aRect : TRect ; F : TField )
        procedure DrawFixedText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState )
        procedure DrawColumnText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); override;
        procedure DrawIndicator ( ACanvas : TCanvas ; R : TRect ; Opt : TDataSetState ; MultiSel : boolean ); virtual;
        procedure EditingColumn ( aCol : Integer ; Ok : boolean )
        procedure EditorCancelEditing
        procedure EditorDoGetValue; override;
        function EditorCanAcceptKey ( const ch : TUTF8Char ) : boolean; override;
        function EditorIsReadOnly : boolean; override;
        procedure EditorTextChanged ( const aCol , aRow : Integer ; const aText : string ); override;
        procedure EndLayout
        function FieldIndexFromGridColumn ( AGridCol : Integer ) : Integer
        function FirstGridColumn : Integer; override;
        function GetBufferCount : integer; virtual;
        function GetCellHintText ( aCol , aRow : Integer ) : String; override;
        function GetDefaultColumnAlignment ( Column : Integer ) : TAlignment; override;
        function GetDefaultColumnWidth ( Column : Integer ) : Integer; override;
        function GetDefaultColumnReadOnly ( Column : Integer ) : boolean; override;
        function GetDefaultColumnTitle ( Column : Integer ) : string; override;
        function GetDefaultRowHeight : integer; override;
        function GetDsFieldFromGridColumn ( Column : Integer ) : TField
        function GetEditMask ( aCol , aRow : Longint ) : string; override;
        function GetEditText ( aCol , aRow : Longint ) : string; override;
        function GetFieldFromGridColumn ( Column : Integer ) : TField
        function GetGridColumnFromField ( F : TField ) : Integer
        procedure GetImageForCheckBox ( const aCol , aRow : Integer ; CheckBoxView : TCheckBoxState ; var ImageList : TCustomImageList ; var ImageIndex : TImageIndex ; var Bitmap : TBitmap ); override;
        function GetIsCellSelected ( aCol , aRow : Integer ) : boolean; override;
        function GetIsCellTitle ( aCol , aRow : Integer ) : boolean; override;
        procedure GetSelectedState ( AState : TGridDrawState ; out IsSelected : boolean ); override;
        function GetSmoothScroll ( Which : Integer ) : Boolean; override;
        function GetTruncCellHintText ( aCol , aRow : Integer ) : string; override;
        function GridCanModify : boolean
        procedure GetSBVisibility ( out HsbVisible , VsbVisible : boolean ); override;
        procedure GetSBRanges ( const HsbVisible , VsbVisible : boolean ; out HsbRange , VsbRange , HsbPage , VsbPage , HsbPos , VsbPos : Integer ); override;
        procedure HeaderClick ( IsColumn : Boolean ; index : Integer ); override;
        procedure HeaderSized ( IsColumn : Boolean ; Index : Integer ); override;
        function IsColumnVisible ( aCol : Integer ) : boolean
        function IsValidChar ( AField : TField ; AChar : TUTF8Char ) : boolean
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure LinkActive ( Value : Boolean ); virtual;
        procedure LayoutChanged; virtual;
        procedure Loaded; override;
        procedure LoadGridOptions ( cfg : TXMLConfig ; Version : Integer ); override;
        procedure MoveSelection; override;
        function MouseButtonAllowed ( Button : TMouseButton ) : boolean; override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure PrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ); override;
        procedure PrepareCellHints ( aCol , aRow : Integer ); override;
        procedure RemoveAutomaticColumns
        procedure SaveGridOptions ( Cfg : TXMLConfig ); override;
        procedure SelectEditor; override;
        procedure SetEditText ( ACol , ARow : Longint ; const Value : string ); override;
        procedure SetFixedCols ( const AValue : Integer ); override;
        procedure UnprepareCellHints; override;
        procedure UpdateActive; virtual;
        procedure UpdateAutoSizeColumns
        procedure UpdateData; virtual;
        function UpdateGridCounts : Integer
        procedure WMVScroll ( var Message : TLMVScroll ); message LM_VScroll;
        procedure WndProc ( var TheMessage : TLMessage ); override;
        property Columns : TDBGridColumns read GetColumns write SetColumns
        property FixedRowsExtra : Integer read FFixedRowsExtra write SetFixedRowsExtra
        property GridStatus : TDBGridStatus read FGridStatus write FGridStatus
        property Datalink : TComponentDataLink read FDatalink
        property Options : TDBGridOptions read FOptions write SetOptions default [ dgColumnResize , dgColumnMove , dgTitles , dgIndicator , dgRowLines , dgColLines , dgConfirmDelete , dgCancelOnExit , dgTabs , dgEditing , dgAlwaysShowSelection ]
        property OptionsExtra : TDBGridExtraOptions read FExtraOptions write SetExtraOptions default [ dgeAutoColumns , dgeCheckboxColumn ]
        property ReadOnly : Boolean read FReadOnly write FReadOnly default false
        property SelectedRows : TBookmarkList read FSelectedRows

        property OnCellClick : TDBGridClickEvent read FOnCellClick write FOnCellClick
        property OnColEnter : TNotifyEvent read FOnColEnter write FOnColEnter
        property OnColExit : TNotifyEvent read FOnColExit write FOnColExit
        property OnColumnMoved : TMovedEvent read FOnColumnMoved write FOnColumnMoved
        property OnColumnSized : TNotifyEvent read FOnColumnSized write FOnColumnSized
        property OnDrawColumnCell : TDrawColumnCellEvent read FOnDrawColumnCell write FOnDrawColumnCell
        property OnDrawColumnTitle : TDrawColumnCellEvent read FOnDrawColumnTitle write FOnDrawColumnTitle
        property OnFieldEditMask : TGetDbEditMaskEvent read FOnFieldEditMask write FOnFieldEditMask
        property OnGetCellHint : TDbGridCellHintEvent read FOnGetCellHint write FOnGetCellHint
        property OnPrepareCanvas : TPrepareDbGridCanvasEvent read FOnPrepareCanvas write FOnPrepareCanvas
        property OnSelectEditor : TDbGridSelEditorEvent read FOnSelectEditor write FOnSelectEditor
        property OnTitleClick : TDBGridClickEvent read FOnTitleClick write FOnTitleClick
        property OnUserCheckboxBitmap : TDbGridCheckboxBitmapEvent read FOnCheckboxBitmap write FOnCheckboxBitmap
        property OnUserCheckboxState : TDbGridCheckboxStateEvent read FOnCheckboxState write FOnCheckboxState
        property OnRowMoved : TMovedEvent read FOnRowMoved write SetRowMoved
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure AutoAdjustColumns; override;
        procedure InitiateAction; override;
        procedure DefaultDrawColumnCell ( const Rect : TRect ; DataCol : Integer ; Column : TColumn ; State : TGridDrawState )
        function EditorByStyle ( Style : TColumnButtonStyle ) : TWinControl; override;
        procedure ResetColWidths
        destructor Destroy; override;
        function MouseToRecordOffset ( const x , y : Integer ; out Column : TColumn ; out RecordOffset : Integer ) : TGridZone
        function ExecuteAction ( AAction : TBasicAction ) : Boolean; override;
        function UpdateAction ( AAction : TBasicAction ) : Boolean; override;
        procedure SaveToFile ( FileName : string ); override;
        procedure SaveToStream ( AStream : TStream ); override;
        procedure LoadFromFile ( FileName : string ); override;
        procedure LoadFromStream ( AStream : TStream ); override;
        property AllowOutboundEvents
        property SelectedField : TField read GetCurrentField write SetCurrentField
        property SelectedIndex : Integer read GetSelectedIndex write SetSelectedIndex
        property SelectedColumn : TColumn read GetCurrentColumn
        property SelectedFieldRect : TRect read GetSelectedFieldRect
        property LastColumn : TColumn read GetLastColumn
        property FirstColumn : TColumn read GetFirstColumn
        property DataSource : TDataSource read GetDataSource write SetDataSource

    TDBGrid = class ( TCustomDBGrid ):
        public
        property BorderColor
        property Canvas
        property DefaultTextStyle
        property EditorBorderStyle
        property EditorMode
        property ExtendedColSizing
        property FastEditing
        property FocusColor
        property FocusRectVisible
        property GridLineColor
        property GridLineStyle
        property InplaceEditor
        property SelectedColor
        property SelectedRows
        property OnRowMoved
        published
        property Align
        property AlternateColor
        property Anchors
        property AutoAdvance default aaRightDown
        property AutoEdit
        property AutoFillColumns
        property BiDiMode
        property BorderSpacing
        property BorderStyle
        property CellHintPriority
        property Color
        property ColRowDraggingCursor
        property ColRowDragIndicatorColor
        property ColSizingCursor
        property Columns
        // stored false;
        property Constraints
        property DataSource
        property DefaultDrawing
        property DefaultRowHeight
        property DoubleBuffered
        property DragCursor
        //property DragKind;
        property DragMode
        property Enabled
        property FixedColor
        property FixedCols
        property FixedHotColor
        property Flat
        property Font
        property HeaderHotZones
        property HeaderPushZones
        //property ImeMode;
        //property ImeName;
        property Options
        property Options2
        property OptionsExtra
        property ParentBiDiMode
        property ParentColor default false
        property ParentDoubleBuffered
        property ParentFont
        //property ParentShowHint;
        property PopupMenu
        property ReadOnly
        property Scrollbars default ssBoth
        property ShowHint
        property TabAdvance
        property TabOrder
        property TabStop
        property TitleFont
        property TitleImageList
        property TitleStyle
        property UseXORFeatures
        property Visible

        property OnCellClick
        property OnColEnter
        property OnColExit
        property OnColumnMoved
        property OnColumnSized
        property OnContextPopup
        property OnDrawColumnCell
        property OnDrawColumnTitle
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEditButtonClick
        property OnEditingDone
        //property OnEndDock;
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnFieldEditMask
        property OnGetCellHint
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
        property OnPrepareCanvas
        property OnSelectEditor
        //property OnStartDock;
        property OnStartDrag
        property OnTitleClick
        property OnUserCheckboxBitmap
        property OnUserCheckboxImage
        property OnUserCheckboxState
        property OnUTF8KeyPress

procedure Register

implementation

procedure Register:
    RegisterComponents ( 'Data Controls' , [ TDBGrid ] )

function CalcCanvasCharWidth ( Canvas : TCanvas ) : integer:
    {$ifdef dbgDBGridExtra}
    DebugLnEnter ( 'CalcCanvasCharWidth INIT' )
    {$endif}
    if Canvas . HandleAllocated then:
        result := Canvas . TextWidth ( 'MX' ) div 2
    else:
        result := 8
    {$ifdef dbgDBGridExtra}
    DebugLnExit ( 'CalcCanvasCharWidth DONE result=%d' , [ result ] )
    {$endif}

function CalcColumnFieldWidth ( Canvas : TCanvas ; hasTitle : boolean ; aTitle : String ; aTitleFont : TFont ; Field : TField ) : Integer:
    var
        aCharWidth , aTitleWidth : Integer
        aFont : TFont
        UseTitleFont : boolean
    {$ifdef dbgDBGridExtra}
    DebugLnEnter ( 'CalcColumnFieldWidth INIT' )
    {$endif}
    if ( Field = nil ) or ( Field . DisplayWidth = 0 ) then:
        Result := DEFCOLWIDTH
    else:

        aCharWidth := CalcCanvasCharWidth ( Canvas )
        aTitleWidth := UTF8Length ( aTitle )
        if Field . DisplayWidth > aTitleWidth then:
            result := aCharWidth * Field . DisplayWidth
        else:
            result := aCharWidth * aTitleWidth

        if HasTitle then:
            UseTitleFont := ( Canvas . Font . Size <> aTitleFont . Size ) or ( Canvas . Font . Style <> aTitleFont . Style ) or ( Canvas . Font . CharSet <> aTitleFont . CharSet ) or ( Canvas . Font . Name <> aTitleFont . Name )
            if UseTitleFont then:
                aFont := TFont . Create
                aFont . Assign ( Canvas . Font )
                Canvas . Font := aTitleFont
            try:
                aCharWidth := Canvas . TextWidth ( ATitle ) + 6
                if aCharWidth > Result then:
                    Result := aCharWidth
            finally:
                if UseTitleFont then:
                    Canvas . Font := aFont
                    aFont . Free
        // if HasTitle ...
    // if (Field=nil) or (Field.DisplayWidth=0)
    {$ifdef dbgDBGridExtra}
    DebugLnExit ( 'CalcColumnFieldWidth DONE result=%d' , [ result ] )
    {$endif}

var
    LookupTmpSetActive : Boolean
    LookupBookMark : TBookmark

procedure LookupGetBookMark ( ALookupField : TField ):
    {$ifdef dbgDBGrid}
    DebugLn ( 'LookupGetBookMark' )
    {$endif}
    LookupTmpSetActive := not ALookupField . LookupDataSet . Active
    if LookupTmpSetActive then:
        ALookupField . LookupDataSet . Active := True
    else:
        LookupBookMark := ALookupField . LookupDataSet . GetBookmark
        ALookupField . LookupDataSet . DisableControls

procedure LookupGotoBookMark ( ALookupField : TField ):
    {$ifdef dbgDBGrid}
    DebugLn ( 'LookupGotoBookMark' )
    {$endif}
    if LookupTmpSetActive then:
        ALookupField . LookupDataSet . Active := False
        LookupTmpSetActive := False
    else:
        try:
            ALookupField . LookupDataSet . GotoBookmark ( LookupBookMark )
            ALookupField . LookupDataSet . FreeBookmark ( LookupBookMark )
        finally:
            ALookupField . LookupDataSet . EnableControls

{ TBookmarkedRecordEnumerator }

constructor TBookmarkedRecordEnumerator . Create ( bookList : TBookmarkList ; aGrid : TCustomDbGrid ; anOptions : TBookmarkedRecordEnumeratorOptions ):
    inherited Create
    fBookmarkList := bookList
    fBookmarkIndex := - 1
    fDataset := aGrid . Datasource . dataset
    fOptions := anOptions

destructor TBookmarkedRecordEnumerator . Destroy:
    if breRestoreCurrent in fOptions then:
        if fDataset . BookmarkValid ( fBook ) then:
            fDataset . GotoBookmark ( fBook )
        fDataset . FreeBookmark ( fBook )
    if breDisableDataset in fOptions then:
        fDataset . EnableControls
    inherited Destroy

function TBookmarkedRecordEnumerator . MoveNext : boolean:
    inc ( fBookmarkIndex )

    if fBookmarkIndex = 0 then:
        if breDisableDataset in fOptions then:
            fDataset . DisableControls
        if breRestoreCurrent in fOptions then:
            fBook := fDataset . GetBookmark

    result := fBookmarkIndex < fBookmarkList . Count
    if result then:
        fCurrent := fBookmarkList [ fBookmarkIndex ]
        if fDataset . BookmarkValid ( fCurrent ) then:
            fDataSet . GotoBookmark ( fCurrent )
        else if breStopOnInvalidBookmark in fOptions then:
            result := false

function TBookmarkedRecordEnumerator . GetEnumerator : TBookmarkedRecordEnumerator:
    result := self

{ TCustomDBGrid }

procedure TCustomDBGrid . OnRecordChanged ( Field : TField ):
    var
        c : Integer
    {$ifdef dbgDBGrid}
    DbgOut ( ClassName , '.OnRecordChanged(Field=' )
    if Field = nil then:
        DebugLn ( 'nil)' )
    else:
        DebugLn ( Field . FieldName , ')' )
    {$endif}
    if Field = nil then:
        UpdateActive
    else:
        c := GetGridColumnFromField ( Field )
        if c > 0 then:
            if EditorMode and ( Field = SelectedField ) then:
                EditorDoSetValue
            else:
                InvalidateCell ( C , Row )
        else:
            UpdateActive

function TCustomDBGrid . GetDataSource : TDataSource:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.GetDataSource' , [ ClassName ] )
    {$endif}
    Result := FDataLink . DataSource

function TCustomDBGrid . GetFirstColumn : TColumn:
    var
        i : Integer
    i := ColumnIndexFromGridColumn ( GetFirstVisibleColumn )
    if i >= 0 then:
        Result := Columns [ i ]
    else:
        Result := nil

function TCustomDBGrid . GetLastColumn : TColumn:
    var
        i : Integer
    i := ColumnIndexFromGridColumn ( GetLastVisibleColumn )
    if i >= 0 then:
        Result := Columns [ i ]
    else:
        Result := nil

function TCustomDBGrid . GetRecordCount : Integer:
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.GetRecordCount INIT' , [ ClassName ] )
    {$endif}
    result := FDataLink . DataSet . RecordCount
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.GetRecordCount DONE RecordCount=%d' , [ ClassName , result ] )
    {$endif}

function TCustomDBGrid . GetSelectedFieldRect : TRect:
    result := CellRect ( Col , Row )

function TCustomDBGrid . GetSelectedIndex : Integer:
    if Columns . Enabled then:
        Result := ColumnIndexFromGridColumn ( Col )
    else:
        Result := FieldIndexFromGridColumn ( Col )

procedure TCustomDBGrid . EmptyGrid:
    var
        OldFixedCols , OldFixedRows : Integer
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.EmptyGrid' , [ ClassName ] )
    {$endif}
    OldFixedCols := FixedCols
    OldFixedRows := FixedRows
    Clear
    RowCount := OldFixedRows + 1
    ColCount := OldFixedCols + 1
    if dgIndicator in Options then:
        ColWidths [ 0 ] := Scale96ToFont ( DEFINDICATORCOLWIDTH )

procedure TCustomDBGrid . DoHeaderClick ( Index : Integer ):
    var
        Column : TColumn
    if Assigned ( OnTitleClick ) then:
        Column := TColumn ( ColumnFromGridColumn ( Index ) )
        if Column <> nil then:
            OnTitleClick ( Column )

function TCustomDBGrid . GetColumns : TDBGridColumns:
    result := TDBGridColumns ( inherited Columns )

procedure TCustomDBGrid . InvalidateSizes:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.InvalidateSizes' , [ ClassName ] )
    {$endif}
    GridFlags := GridFlags + [ gfVisualChange ]

function TCustomDBGrid . GetCurrentColumn : TColumn:
    if Columns . Enabled then:
        Result := TColumn ( Columns [ SelectedIndex ] )
    else:
        Result := nil

function TCustomDBGrid . GetCurrentField : TField:
    result := GetFieldFromGridColumn ( Col )

procedure TCustomDBGrid . OnDataSetChanged ( aDataSet : TDataSet ):
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.OnDataSetChanged INIT name=%s aDataSet=%s' , [ ClassName , name , dbgsname ( ADataset ) ] )
    {$endif}
    if not ( gsStartEditing in FGridStatus ) then:
        GridFlags := GridFlags + [ gfEditingDone ]
        if EditorMode then:
            EditorMode := False
        GridFlags := GridFlags - [ gfEditingDone ]
        LayoutChanged
    UpdateActive
    if not ( gsStartEditing in FGridStatus ) then:
        SelectEditor
        if ( dgAlwaysShowEditor in Options ) and not EditorMode then:
            EditorMode := true
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.OnDataSetChanged DONE name=%s aDataSet=%s' , [ ClassName , name , dbgsname ( ADataset ) ] )
    {$endif}

procedure TCustomDBGrid . OnDataSetOpen ( aDataSet : TDataSet ):
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.OnDataSetOpen INIT' , [ ClassName ] )
    {$endif}
    RenewColWidths
    LinkActive ( True )
    UpdateActive
    SelectEditor
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.OnDataSetOpen DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . OnDataSetClose ( aDataSet : TDataSet ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.OnDataSetClose' , [ ClassName ] )
    {$endif}
    LinkActive ( False )

procedure TCustomDBGrid . OnEditingChanged ( aDataSet : TDataSet ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.OnEditingChanged' , [ ClassName ] )
    if aDataSet <> nil then:
        DebugLn ( [ 'Editing=' , dsEdit = aDataSet . State ] )
        DebugLn ( [ 'Inserting=' , dsInsert = aDataSet . State ] )
    else:
        DebugLn ( 'Dataset=nil' )
    {$endif}
    FDataLink . Modified := False
    UpdateActive

procedure TCustomDBGrid . OnInvalidDataSet ( aDataSet : TDataSet ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.OnInvalidDataSet' , [ ClassName ] )
    {$endif}
    LinkActive ( False )

procedure TCustomDBGrid . OnInvalidDataSource ( aDataSet : TDataset ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.OnInvalidDataSource' , [ ClassName ] )
    {$endif}
    LinkActive ( False )

procedure TCustomDBGrid . OnFocusControl ( aField : TFieldRef ):
    var
        aIndex : Integer
    if CanFocus and ( aField <> nil ) and ( aField ^ <> nil ) then:
        aIndex := GetGridColumnFromField ( aField ^ )
        if aIndex >= FirstGridColumn then:
            SelectedField := aField ^
            aField ^ := nil
            SetFocus

procedure TCustomDBGrid . OnLayoutChanged ( aDataSet : TDataSet ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.OnLayoutChanged' , [ ClassName ] )
    {$endif}
    LayoutChanged

procedure TCustomDBGrid . OnNewDataSet ( aDataSet : TDataset ):
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.OnNewDataSet INIT' , [ ClassName ] )
    {$endif}
    RenewColWidths
    LinkActive ( True )
    UpdateActive
    SelectEditor
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.OnNewDataSet DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . OnDataSetScrolled ( aDataSet : TDataSet ; Distance : Integer ):
    var
        OldEditorMode : boolean
        OldRow : Integer
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.OnDataSetScrolled Distance=%d ds.RecordCount=%d' , [ ClassName , Distance , aDataSet . RecordCount ] )
    {$endif}
    UpdateScrollBarRange
    // todo: Use a fast interface method to scroll a rectangular section of window
    //       if distance=+, Row[Distance] to Row[RowCount-2] UP
    //       if distance=-, Row[FixedRows+1] to Row[RowCount+Distance] DOWN

    OldEditorMode := EditorMode
    if OldEditorMode then:
        EditorMode := False

    if Distance <> 0 then:

        OldRow := Row
        Row := FixedRows + FDataLink . ActiveRecord
        if OldRow = Row then:
            // if OldRow<>NewRow SelectEditor will be called by MoveExtend
            SelectEditor
        // if OldRow=NewRow we need to manually call SelectEditor

        Invalidate
    else:
        UpdateActive

    if OldEditorMode and ( dgAlwaysShowEditor in Options ) then:
        EditorMode := True

procedure TCustomDBGrid . OnUpdateData ( aDataSet : TDataSet ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.OnUpdateData' , [ ClassName ] )
    {$endif}
    UpdateData

procedure TCustomDBGrid . SetColumns ( const AValue : TDBGridColumns ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.SetColumns' , [ ClassName ] )
    {$endif}
    inherited Columns := TGridColumns ( AValue )

{
procedure TCustomDBGrid.ReadColumns(Reader: TReader);
begin
  Columns.Clear;
  Reader.ReadValue;
  Reader.ReadCollection(Columns);
end;
procedure TCustomDBGrid.SetColumns(const AValue: TDBGridColumns);
begin
  Columns.Assign(AValue);
end;
}
procedure TCustomDBGrid . SetCurrentField ( const AValue : TField ):
    var
        i : Integer
    if Avalue <> SelectedField then:
        i := GetGridColumnFromField ( AValue )
        if ( i >= FirstGridColumn ) and ( i >= FixedCols ) then:
            Col := i

procedure TCustomDBGrid . SetDataSource ( const AValue : TDataSource ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.SetDataSource' , [ ClassName ] )
    {$endif}
    if AValue = FDatalink . Datasource then:
        Exit
    RenewColWidths
    FDataLink . DataSource := AValue
    UpdateActive

procedure TCustomDBGrid . SetExtraOptions ( const AValue : TDBGridExtraOptions ):
    var
        OldOptions : TDBGridExtraOptions
    function IsOptionChanged ( Op : TDBGridExtraOption ) : boolean:
        result := ( ( op in OldOptions ) and not ( op in AValue ) ) or ( not ( op in OldOptions ) and ( op in AValue ) )
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.SetExtraOptions' , [ ClassName ] )
    {$endif}
    if FExtraOptions = AValue then:
        exit
    OldOptions := FExtraOptions
    FExtraOptions := AValue

    if IsOptionChanged ( dgeCheckboxColumn ) then:
        Invalidate

    if IsOptionChanged ( dgeAutoColumns ) then:
        if dgeAutoColumns in aValue then:
            AddAutomaticColumns
        else if TDBGridColumns ( Columns ) . HasAutomaticColumns then:
            RemoveAutomaticColumns
        UpdateActive

procedure TCustomDBGrid . SetFixedRowsExtra ( AValue : Integer ):
    if FFixedRowsExtra = AValue then:
        Exit
    FFixedRowsExtra := AValue
    LayoutChanged

procedure TCustomDBGrid . SetOptions ( const AValue : TDBGridOptions ):
    var
        OldOptions : TGridOptions
        ChangedOptions : TDbGridOptions
        MultiSel : boolean
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.SetOptions INIT' , [ ClassName ] )
    {$endif}
    if FOptions <> AValue then:
        MultiSel := dgMultiSelect in FOptions
        ChangedOptions := ( FOptions - AValue ) + ( AValue - FOptions )
        FOptions := AValue
        OldOptions := inherited Options

        if dgRowSelect in FOptions then:
            FOptions := FOptions - [ dgEditing , dgAlwaysShowEditor , dgRowHighlight ]

        BeginLayout

        if dgRowLines in fOptions then:
            Include ( OldOptions , goHorzLine )
        else:
            Exclude ( OldOptions , goHorzLine )

        if dgColLines in fOptions then:
            Include ( OldOptions , goVertLine )
        else:
            Exclude ( OldOptions , goVertLine )

        if dgColumnResize in fOptions then:
            Include ( OldOptions , goColSizing )
        else:
            Exclude ( OldOptions , goColSizing )

        if dgColumnMove in fOptions then:
            Include ( OldOptions , goColMoving )
        else:
            Exclude ( OldOptions , goColMoving )

        if dgAlwaysShowEditor in FOptions then:
            Include ( OldOptions , goAlwaysShowEditor )
        else:
            Exclude ( OldOptions , goAlwaysShowEditor )

        if dgRowSelect in FOptions then:
            Include ( OldOptions , goRowSelect )
        else:
            Exclude ( OldOptions , goRowSelect )

        if dgEditing in FOptions then:
            Include ( OldOptions , goEditing )
        else:
            Exclude ( OldOptions , goediting )

        if dgTabs in FOptions then:
            Include ( OldOptions , goTabs )
        else:
            Exclude ( OldOptions , goTabs )

        if dgHeaderHotTracking in FOptions then:
            Include ( OldOptions , goHeaderHotTracking )
        else:
            Exclude ( OldOptions , goHeaderHotTracking )

        if dgHeaderPushedLook in FOptions then:
            Include ( OldOptions , goHeaderPushedLook )
        else:
            Exclude ( OldOptions , goHeaderPushedLook )

        if dgCellHints in FOptions then:
            Include ( OldOptions , goCellHints )
        else:
            Exclude ( OldOptions , goCellHints )

        if dgTruncCellHints in FOptions then:
            Include ( OldOptions , goTruncCellHints )
        else:
            Exclude ( OldOptions , goTruncCellHints )

        if dgCellEllipsis in FOptions then:
            Include ( OldOptions , goCellEllipsis )
        else:
            Exclude ( OldOptions , goCellEllipsis )

        if dgRowHighlight in FOptions then:
            Include ( OldOptions , goRowHighlight )
        else:
            Exclude ( OldOptions , goRowHighlight )

        if dgDblClickAutoSize in FOptions then:
            Include ( OldOptions , goDblClickAutoSize )
        else:
            Exclude ( OldOptions , goDblClickAutoSize )

        if ( dgIndicator in ChangedOptions ) then:
            if ( dgIndicator in FOptions ) then:
                FixedCols := FixedCols + 1
            else:
                FixedCols := Max ( FixedCols - 1 , 0 )

        if ( dgTitles in ChangedOptions ) then:
            if dgTitles in FOptions then:
                FixedRows := FixedRows + 1
            else:
                FixedRows := Max ( FixedRows - 1 , 0 )

        if ( dgAutoSizeColumns in ChangedOptions ) then:
            Exclude ( FGridStatus , gsAutoSized )

        if dgThumbTracking in ChangedOptions then:
            if dgThumbTracking in FOptions then:
                Include ( OldOptions , goThumbTracking )
            else:
                Exclude ( OldOptions , goThumbTracking )

        inherited Options := OldOptions

        if MultiSel and not ( dgMultiSelect in FOptions ) then:
            FSelectedRows . Clear

        EndLayout
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.SetOptions DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . SetRowMoved ( AValue : TMovedEvent ):
    if FOnRowMoved = AValue then:
        Exit
    FOnRowMoved := AValue
    if assigned ( OnRowMoved ) then:
        inherited Options := inherited Options + [ goRowMoving ]
    else:
        inherited Options := inherited Options - [ goRowMoving ]

procedure TCustomDBGrid . SetSelectedIndex ( const AValue : Integer ):
    Col := FirstGridColumn + AValue

procedure TCustomDBGrid . UpdateBufferCount:
    var
        BCount : Integer
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.UpdateBufferCount INIT' , [ ClassName ] )
    {$endif}
    if FDataLink . Active then:
        BCount := GetBufferCount
        if BCount < 1 then:
            BCount := 1
        FDataLink . BufferCount := BCount
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.UpdateBufferCount DONE BufferCount=%d' , [ ClassName , FDataLink . BufferCount ] )
    {$endif}

procedure TCustomDBGrid . UpdateData:
    var
        selField , edField : TField
        LookupKeyValues : Variant
    // get Editor text and update field content
    if not UpdatingData and ( FEditingColumn > - 1 ) and FDatalink . Editing then:
        SelField := SelectedField
        edField := GetFieldFromGridColumn ( FEditingColumn )

        if ( edField <> nil ) and ( edField = SelField ) then:
            {$ifdef dbgDBGrid}
            DebugLnEnter ( '%s.UpdateData INIT Field[%s(%s)]=%s' , [ ClassName , edField . Fieldname , edField . AsString , FTempText ] )
            {$endif}

            StartUpdating
            try:
                edField . Text := FTempText
                if edField . FieldKind = fkLookup then:
                    LookupKeyValues := Null
                    if edField . LookupCache then:
                        LookupKeyValues := edField . LookupList . FirstKeyByValue ( FTempText )
                    else:
                        LookupGetBookMark ( edField )
                        try:
                            if edField . LookupDataSet . Locate ( edField . LookupResultField , VarArrayOf ( [ FTempText ] ) , [ ] ) then:
                                LookupKeyValues := edField . LookupDataSet . FieldValues [ edField . LookupKeyFields ]
                        finally:
                            LookupGotoBookMark ( edField )
                    edField . DataSet . FieldValues [ edField . KeyFields ] := LookupKeyValues
            finally:
                EndUpdating
            EditingColumn ( FEditingColumn , False )
            {$ifdef dbgDBGrid}
            DebugLnExit ( '%s.UpdateData DONE Field=%s' , [ ClassName , edField . ASString ] )
            {$endif}

{$ifdef dbgDBGrid}
function SBCodeToStr ( Code : Integer ) : String:
    Case Code of:
        SB_LINEUP:
            result := 'SB_LINEUP'
        SB_LINEDOWN:
            result := 'SB_LINEDOWN'
        SB_PAGEUP:
            result := 'SB_PAGEUP'
        SB_PAGEDOWN:
            result := 'SB_PAGEDOWN'
        SB_THUMBTRACK:
            result := 'SB_THUMBTRACK'
        SB_THUMBPOSITION:
            result := 'SB_THUMBPOSITION'
        SB_ENDSCROLL:
            result := 'SB_SCROLLEND'
        SB_TOP:
            result := 'SB_TOP'
        SB_BOTTOM:
            result := 'SB_BOTTOM'
        else:
            result := IntToStr ( Code ) + ' -> ?'
{$endif}

procedure TCustomDBGrid . WMVScroll ( var Message : TLMVScroll ):
    var
        IsSeq : boolean
        aPos , aRange , aPage : Integer
        DeltaRec : integer

    function MaxPos : Integer:
        if IsSeq then:
            result := GetRecordCount - 1
        else:
            result := 4

    procedure DsMoveBy ( Delta : Integer ):
        FDataLink . MoveBy ( Delta )
        GetScrollbarParams ( aRange , aPage , aPos )

    procedure DsGoto ( BOF : boolean ):
        if BOF then:
            FDatalink . DataSet . First
        else:
            FDataLink . DataSet . Last
        GetScrollbarParams ( aRange , aPage , aPos )

    function DsPos : boolean:
        var
            oldMaxPos : Integer
        result := false
        aPos := Message . Pos
        if aPos = FOldPosition then:
            result := true
            exit
        oldMaxPos := MaxPos
        if aPos >= oldMaxPos then:
            dsGoto ( False )
        else if aPos <= 0 then:
            dsGoto ( True )
        else if IsSeq then:
            FDatalink . DataSet . RecNo := aPos + 1
            {$IFDEF MSWINDOWS}
            // Workaround for scrollbar range not being updated
            // probably only needed under windows, issue 33799
            if oldMaxPos <> MaxPos then:
                ScrollBarShow ( SB_VERT , false )
                ScrollBarShow ( SB_VERT , true )
            {$ENDIF}
        else:
            DeltaRec := Message . Pos - FOldPosition
            if DeltaRec = 0 then:
                result := true
                exit
            else if DeltaRec < - 1 then:
                DsMoveBy ( - VisibleRowCount )
            else if DeltaRec > 1 then:
                DsMoveBy ( VisibleRowCount )
            else:
                DsMoveBy ( DeltaRec )

    if not FDatalink . Active then:
        exit

    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.WMVScroll INIT Code=%s Position=%s OldPos=%s' , [ ClassName , SbCodeToStr ( Message . ScrollCode ) , dbgs ( Message . Pos ) , Dbgs ( FOldPosition ) ] )
    {$endif}

    aPos := 0
    IsSeq := FDatalink . DataSet . IsSequenced and not FDataLink . DataSet . Filtered
    case Message . ScrollCode of:
        SB_TOP:
            DsGoto ( True )
        SB_BOTTOM:
            DsGoto ( False )
        SB_PAGEUP:
            DsMoveBy ( - VisibleRowCount )
        SB_LINEUP:
            DsMoveBy ( - 1 )
        SB_LINEDOWN:
            DsMoveBy ( 1 )
        SB_PAGEDOWN:
            DsMoveBy ( VisibleRowCount )
        SB_THUMBPOSITION:
            if DsPos then:
                exit
        SB_THUMBTRACK:
            if dgThumbTracking in Options then:
                if not ( FDatalink . DataSet . IsSequenced ) or DsPos then:
                    {$ifdef dbgDBGrid}
                    DebugLnExit ( '%s.WMVScroll EXIT: SB_THUMBTRACK: DsPos or not sequenced' , [ ClassName ] )
                    {$endif}
                    exit
            else:
                {$ifdef dbgDBGrid}
                DebugLnExit ( '%s.WMVScroll EXIT: SB_THUMBTRACK: not using dgThumbTracking' , [ ClassName ] )
                {$endif}
                Exit
        else:
            {$ifdef dbgDBGrid}
            DebugLnExit ( '%s.WMVScroll EXIT: invalid ScrollCode: %d' , [ ClassName , message . ScrollCode ] )
            {$endif}
            Exit

    ScrollBarPosition ( SB_VERT , aPos )
    FOldPosition := aPos

    if EditorMode then:
        RestoreEditor
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.WMVScroll DONE Diff=%s FinalPos=%s' , [ ClassName , dbgs ( DeltaRec ) , dbgs ( aPos ) ] )
    {$endif}

procedure TCustomDBGrid . WndProc ( var TheMessage : TLMessage ):
    if ( TheMessage . Msg = LM_SETFOCUS ) and ( gsUpdatingData in FGridStatus ) then:
        {$ifdef dbgGrid}
        DebugLn ( '%s.LM_SETFOCUS while updating' , [ ClassName ] )
        {$endif}
        if EditorMode then:
            LCLIntf . SetFocus ( Editor . Handle )
            EditorSelectAll
        exit
    inherited WndProc ( TheMessage )

function TCustomDBGrid . DefaultFieldColWidth ( F : TField ) : Integer:
    if not HandleAllocated or ( F = nil ) then:
        result := DefaultColWidth
    else:
        if F . DisplayWidth = 0 then:
            if Canvas . HandleAllocated then:
                result := Canvas . TextWidth ( F . DisplayName ) + 3
            else:
                Result := DefaultColWidth
        else:
            result := F . DisplayWidth * CalcCanvasCharWidth ( Canvas )

function TCustomDBGrid . GetColumnCount : Integer:
    var
        i : integer
        F : TField
    result := 0
    if Columns . Enabled then:
        result := Columns . VisibleCount
    else if ( dgeAutoColumns in OptionsExtra ) and FDataLink . Active then:
        for i := 0 to FDataLink . DataSet . FieldCount - 1 do:
            F := FDataLink . DataSet . Fields [ i ]
            if ( F <> nil ) and F . Visible then:
                Inc ( Result )

// Get the visible field (from dataset fields) that corresponds to given column
function TCustomDBGrid . GetDsFieldFromGridColumn ( Column : Integer ) : TField:
    var
        i : Integer
    i := FieldIndexFromGridColumn ( Column )
    if i >= 0 then:
        Result := FDataLink . DataSet . Fields [ i ]
    else:
        Result := nil

function TCustomDBGrid . FirstGridColumn : Integer:
    if ( dgIndicator in Options ) then:
        Result := 1
    else:
        Result := 0

procedure TCustomDBGrid . PrepareCellHints ( aCol , aRow : Integer ):
    if not DataLink . Active then:
        Exit
    FSavedRecord := DataLink . ActiveRecord
    DataLink . ActiveRecord := ARow - FixedRows

procedure TCustomDBGrid . UnprepareCellHints:
    if not DataLink . Active then:
        Exit
    DataLink . ActiveRecord := FSavedRecord

function TCustomDBGrid . GetCellHintText ( aCol , aRow : Integer ) : String:
    var
        C : TColumn
    Result := ''
    if ( ARow < FixedRows ) then:
        exit
    if Assigned ( FOnGetCellHint ) then:
        C := ColumnFromGridColumn ( ACol ) as TColumn
        FOnGetCellHint ( self , C , Result )

function TCustomDBGrid . GetTruncCellHintText ( aCol , aRow : Integer ) : string:
    var
        F : TField
        C : TColumn
    Result := ''
    if ARow < FixedRows then:
        exit
    F := GetFieldFromGridColumn ( ACol )
    if ( F <> nil ) and not F . IsNull then:
        if CheckDisplayMemo ( f ) then:
            result := F . AsString
        else if ( F . DataType <> ftBlob ) then:
            Result := F . DisplayText
        else:
            Result := '(blob)'
    // pass to OnGetCellHint() only if chpTruncOnly
    if Assigned ( OnGetCellHint ) and ( CellHintPriority = chpTruncOnly ) then:
        C := ColumnFromGridColumn ( ACol ) as TColumn
        FOnGetCellHint ( self , C , Result )

// obtain the field either from a Db column or directly from dataset fields
function TCustomDBGrid . GetFieldFromGridColumn ( Column : Integer ) : TField:
    var
        i : integer
    if Columns . Enabled then:
        i := ColumnIndexFromGridColumn ( Column )
        if i >= 0 then:
            result := TDBGridColumns ( Columns ) [ i ] . FField
        else:
            result := nil
    else:
        result := GetDsFieldFromGridColumn ( Column )

// obtain the corresponding grid column for the given field
function TCustomDBGrid . GetGridColumnFromField ( F : TField ) : Integer:
    var
        i : Integer
    result := - 1
    for i := FirstGridColumn to ColCount - 1 do:
        if GetFieldFromGridColumn ( i ) = F then:
            result := i
            break

procedure TCustomDBGrid . GetImageForCheckBox ( const aCol , aRow : Integer ; CheckBoxView : TCheckBoxState ; var ImageList : TCustomImageList ; var ImageIndex : TImageIndex ; var Bitmap : TBitmap ):
    inherited GetImageForCheckBox ( aCol , aRow , CheckBoxView , ImageList , ImageIndex , Bitmap )
    if Assigned ( OnUserCheckboxBitmap ) then:
        OnUserCheckboxBitmap ( Self , CheckBoxView , Bitmap )

// obtain the visible field index corresponding to the grid column index
function TCustomDBGrid . FieldIndexFromGridColumn ( AGridCol : Integer ) : Integer:
    var
        i : Integer
        Column : TColumn
    result := - 1
    if not FDatalink . Active then:
        exit

    if Columns . Enabled then:
        Column := TColumn ( ColumnFromGridColumn ( AGridCol ) )
        if ( Column <> nil ) and ( Column . Field <> nil ) and Column . Field . Visible then:
            Result := FDatalink . Dataset . Fields . IndexOf ( Column . Field )
    else:
        AGridCol := AGridCol - FirstGridColumn
        i := 0
        while ( AGridCol >= 0 ) and ( i < FDatalink . DataSet . FieldCount ) do:
            if FDatalink . Fields [ i ] . Visible then:
                Dec ( AGridCol )
                if AGridCol < 0 then:
                    Result := i
                    break
            inc ( i )

function TCustomDBGrid . GetBufferCount : integer:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.GetBufferCount' , [ ClassName ] )
    {$endif}
    Result := ClientHeight div DefaultRowHeight
    if dgTitles in Options then:
        Dec ( Result , FixedRows )

procedure TCustomDBGrid . UpdateGridColumnSizes:
    var
        i : Integer
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.UpdateGridColumnSizes' , [ ClassName ] )
    {$endif}
    if FDefaultColWidths then:
        if dgIndicator in Options then:
            ColWidths [ 0 ] := Scale96ToFont ( 12 )
        if NeedAutoSizeColumns then:
            UpdateAutoSizeColumns

procedure TCustomDBGrid . UpdateScrollbarRange:
    var
        aRange , aPage , aPos : Integer
        ScrollInfo : TScrollInfo
    if not HandleAllocated then:
        exit

    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.UpdateScrollbarRange INIT' , [ ClassName ] )
    {$endif}

    GetScrollBarParams ( aRange , aPage , aPos )

    if ( ScrollBars in [ ssBoth , ssVertical ] ) or ( ( Scrollbars in [ ssAutoVertical , ssAutoBoth ] ) and ( aRange > aPage ) ) then:
        FillChar ( ScrollInfo , SizeOf ( ScrollInfo ) , 0 )
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )

        {TODO: try to move this out}
        {$ifdef WINDOWS}
        ScrollInfo . fMask := SIF_ALL or SIF_DISABLENOSCROLL ; ScrollInfo . ntrackPos := 0 ; {$else} ScrollInfo . fMask := SIF_ALL or SIF_UPDATEPOLICY
        if dgThumbTracking in Options then:
            ScrollInfo . ntrackPos := SB_POLICY_CONTINUOUS
        else:
            ScrollInfo . ntrackPos := SB_POLICY_DISCONTINUOUS
        {$endif}
        ScrollInfo . nMin := 0
        ScrollInfo . nMax := aRange
        ScrollInfo . nPos := Min ( aPos , aRange - aPage )
        ScrollInfo . nPage := aPage
        SetScrollInfo ( Handle , SB_VERT , ScrollInfo , True )

    FOldPosition := aPos
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.UpdateScrollBarRange DONE Handle=%d aRange=%d aPage=%d aPos=%d' , [ ClassName , Handle , aRange , aPage , aPos ] )
    {$endif}

procedure TCustomDBGrid . DoLayoutChanged:
    if csDestroying in ComponentState then:
        exit
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.doLayoutChanged INIT' , [ ClassName ] )
    {$endif}
    BeginUpdate
    if UpdateGridCounts = 0 then:
        EmptyGrid
    EndUpdate
    UpdateScrollbarRange
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.doLayoutChanged DONE' , [ ClassName ] )
    {$endif}
{
procedure TCustomDBGrid.WriteColumns(Writer: TWriter);
begin
  if Columns.IsDefault then
    Writer.WriteCollection(nil)
  else
    Writer.WriteCollection(Columns);
end;
}
procedure TCustomDBGrid . RestoreEditor:
    if EditorMode then:
        EditorMode := False
        EditorMode := True

function TCustomDBGrid . ISEOF : boolean:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.IsEOF' , [ ClassName ] )
    {$endif}
    Result := FDatalink . Active and FDatalink . DataSet . EOF

function TCustomDBGrid . ValidDataSet : boolean:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.ValidDataSet' , [ ClassName ] )
    {$endif}
    Result := FDatalink . Active And ( FDatalink . DataSet <> nil )

function TCustomDBGrid . InsertCancelable : boolean:
    with FDatalink . DataSet do:
        Result := ( State = dsInsert ) and not ( Modified or FDataLink . FModified )

procedure TCustomDBGrid . StartUpdating:
    if not UpdatingData then:
        {$ifdef dbgDBGrid}
        DebugLn ( '%s.StartUpdating' , [ ClassName ] )
        {$endif}
        Include ( FGridStatus , gsUpdatingData )
        FOldControlStyle := ControlStyle
        ControlStyle := ControlStyle + [ csActionClient ]
        LockEditor
    else:
        {$ifdef dbgDBGrid}
        DebugLn ( 'WARNING: multiple calls to StartUpdating' )
        {$endif}

procedure TCustomDBGrid . EndUpdating:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.EndUpdating' , [ ClassName ] )
    {$endif}
    Exclude ( FGridStatus , gsUpdatingData )
    ControlStyle := FOldControlStyle
    UnLockEditor
    if csActionClient in ControlStyle then:
        DebugLn ( 'WARNING: still got csActionClient' )

function TCustomDBGrid . UpdatingData : boolean:
    result := gsUpdatingData in FGridStatus

procedure TCustomDBGrid . AddAutomaticColumns:
    var
        i : Integer
        F : TField
    // add as many columns as there are fields in the dataset
    // do this only at runtime.
    if ( csDesigning in ComponentState ) or not FDatalink . Active or ( gsRemovingAutoColumns in FGridStatus ) or ( gsLoadingGrid in FGridStatus ) or not ( dgeAutoColumns in OptionsExtra ) then:
        exit
    Include ( FGridStatus , gsAddingAutoColumns )
    try:
        for i := 0 to FDataLink . DataSet . FieldCount - 1 do:

            F := FDataLink . DataSet . Fields [ i ]

            if TDBGridColumns ( Columns ) . ColumnFromField ( F ) <> nil then:
                // this field is already in the collection. This could only happen
                // if AddAutomaticColumns was called out of LayoutChanged.
                // to avoid duplicate columns skip this field.
                continue

            if ( F <> nil ) then:
                with TDBGridColumns ( Columns ) . Add do:
                    FIsAutomaticColumn := True
                    Field := F
                    Visible := F . Visible

        // honor the field.index
        TDBGridColumns ( Columns ) . ResetColumnsOrder ( coFieldIndexOrder )
    finally:
        Exclude ( FGridStatus , gsAddingAutoColumns )

procedure TCustomDBGrid . AssignTo ( Dest : TPersistent ):
    if Dest is TCustomDbGrid then:
        // TODO
    else:
        inherited AssignTo ( Dest )

procedure TCustomDBGrid . AutoAdjustColumn ( aCol : Integer ):
    var
        DatalinkActive : Boolean
        CurActiveRecord : Integer
        tmpCanvas : TCanvas
    BeginLayout

    DatalinkActive := FDatalink . Active
    if DatalinkActive then:
        CurActiveRecord := FDatalink . ActiveRecord

    tmpCanvas := GetWorkingCanvas ( Canvas )
    try:

        InternalAutoSizeColumn ( aCol , tmpCanvas , DatalinkActive )

    finally:
        if TmpCanvas <> Canvas then:
            FreeWorkingCanvas ( tmpCanvas )

        if DatalinkActive then:
            FDatalink . ActiveRecord := CurActiveRecord

        EndLayout

procedure TCustomDBGrid . UpdateAutoSizeColumns:
    var
        ACol : Integer
        DatalinkActive : boolean
        CurActiveRecord : Integer
        tmpCanvas : TCanvas
    if gsAutoSized in GridStatus then:
        exit

    BeginLayout

    DatalinkActive := FDatalink . Active
    if DatalinkActive then:
        CurActiveRecord := FDatalink . ActiveRecord

    tmpCanvas := GetWorkingCanvas ( Canvas )
    try:

        for aCol := FixedCols to ColCount - 1 do:
            InternalAutoSizeColumn ( ACol , tmpCanvas , DatalinkActive )

    finally:
        if TmpCanvas <> Canvas then:
            FreeWorkingCanvas ( tmpCanvas )

        if DatalinkActive then:
            FDatalink . ActiveRecord := CurActiveRecord

        include ( FGridStatus , gsAutoSized )

        EndLayout

procedure TCustomDBGrid . SwapCheckBox:
    var
        SelField : TField
        TempColumn : TColumn
    if not GridCanModify then:
        exit

    SelField := SelectedField
    TempColumn := TColumn ( ColumnFromGridColumn ( Col ) )
    if ( SelField <> nil ) and ( TempColumn <> nil ) and not TempColumn . ReadOnly and FDatalink . Edit then:
        if SelField . DataType = ftBoolean then:
            SelField . AsBoolean := not SelField . AsBoolean
        else:
            if TempColumn . ValueChecked = SelField . AsString then:
                SelField . AsString := TempColumn . ValueUnchecked
            else:
                SelField . AsString := TempColumn . ValueChecked

procedure TCustomDBGrid . ToggleSelectedRow:
    SelectRecord ( not FSelectedRows . CurrentRowSelected )

procedure TCustomDBGrid . LinkActive ( Value : Boolean ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.LinkActive' , [ ClassName ] )
    {$endif}
    if not Value then:
        FSelectedRows . Clear
        RemoveAutomaticColumns
    LayoutChanged

procedure TCustomDBGrid . LayoutChanged:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.LayoutChanged' , [ ClassName ] )
    {$endif}
    if csDestroying in ComponentState then:
        exit
    if FLayoutChangedCount = 0 then:
        BeginLayout
        if Columns . Count > 0 then:
            TDBGridColumns ( Columns ) . LinkFields
        else if not FDataLink . Active then:
            FDataLink . BufferCount := 0
        else:
            AddAutomaticColumns
        EndLayout

procedure TCustomDBGrid . Loaded:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.Loaded' , [ ClassName ] )
    {$endif}
    LayoutChanged
    inherited Loaded

procedure TCustomDBGrid . LoadGridOptions ( cfg : TXMLConfig ; Version : Integer ):
    var
        Opt : TDBGridOptions
        Path : string
    procedure GetValue ( optStr : string ; aOpt : TDBGridOption ):
        if Cfg . GetValue ( Path + OptStr + '/value' , False ) then:
            Opt := Opt + [ aOpt ]
    Opt := [ ]
    Path := 'grid/design/options/'
    GetValue ( 'dgEditing' , dgEditing )
    GetValue ( 'dgTitles' , dgTitles )
    GetValue ( 'dgIndicator' , dgIndicator )
    GetValue ( 'dgColumnResize' , dgColumnResize )
    GetValue ( 'dgColumnMove' , dgColumnMove )
    GetValue ( 'dgColLines' , dgColLines )
    GetValue ( 'dgRowLines' , dgRowLines )
    GetValue ( 'dgTabs' , dgTabs )
    GetValue ( 'dgAlwaysShowEditor' , dgAlwaysShowEditor )
    GetValue ( 'dgRowSelect' , dgRowSelect )
    GetValue ( 'dgAlwaysShowSelection' , dgAlwaysShowSelection )
    GetValue ( 'dgConfirmDelete' , dgConfirmDelete )
    GetValue ( 'dgCancelOnExit' , dgCancelOnExit )
    GetValue ( 'dgMultiselect' , dgMultiselect )
    GetValue ( 'dgHeaderHotTracking' , dgHeaderHotTracking )
    GetValue ( 'dgHeaderPushedLook' , dgHeaderPushedLook )
    GetValue ( 'dgPersistentMultiSelect' , dgPersistentMultiSelect )
    GetValue ( 'dgAutoSizeColumns' , dgAutoSizeColumns )
    GetValue ( 'dgAnyButtonCanSelect' , dgAnyButtonCanSelect )
    GetValue ( 'dgDisableDelete' , dgDisableDelete )
    GetValue ( 'dgDisableInsert' , dgDisableInsert )
    GetValue ( 'dgCellHints' , dgCellHints )
    GetValue ( 'dgTruncCellHints' , dgTruncCellHints )
    GetValue ( 'dgCellEllipsis' , dgCellEllipsis )
    GetValue ( 'dgRowHighlight' , dgRowHighlight )
    GetValue ( 'dgThumbTracking' , dgThumbTracking )
    Options := Opt

type
    TProtFields = class ( TFields ):

procedure TCustomDBGrid . ColRowMoved ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ):
    var
        F : TField
    if IsColumn then:
        if Columns . Enabled then:
            inherited ColRowMoved ( IsColumn , FromIndex , ToIndex )
        else if FDatalink . Active and ( FDataLink . DataSet <> nil ) then:
            F := GetDsFieldFromGridColumn ( FromIndex )
            if F <> nil then:
                TProtFields ( FDatalink . DataSet . Fields ) . SetFieldIndex ( F , ToIndex - FirstGridColumn )
        if Assigned ( OnColumnMoved ) then:
            OnColumnMoved ( Self , FromIndex , ToIndex )
    else if Assigned ( OnRowMoved ) then:
        OnRowMoved ( Self , FromIndex , ToIndex )

function TCustomDBGrid . ColumnEditorStyle ( aCol : Integer ; F : TField ) : TColumnButtonStyle:
    var
        gridcol : TGridColumn
    result := cbsAuto
    gridcol := ColumnFromGridColumn ( aCol )
    if Columns . Enabled and assigned ( gridcol ) then:
        result := gridcol . ButtonStyle

    result := DefaultEditorStyle ( result , F )

function TCustomDBGrid . CreateColumns : TGridColumns:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.CreateColumns' , [ ClassName ] )
    {$endif}
    result := TDBGridColumns . Create ( Self , TColumn )

procedure TCustomDBGrid . CreateWnd:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.CreateWnd' , [ ClassName ] )
    {$endif}
    inherited CreateWnd
    LayoutChanged
    if Scrollbars in [ ssBoth , ssVertical , ssAutoBoth , ssAutoVertical ] then:
        ScrollBarShow ( SB_VERT , True )

procedure TCustomDBGrid . DefineProperties ( Filer : TFiler ):
    {
  function HasColumns: boolean;
  var
    C: TGridColumns;
  begin
    if Filer.Ancestor <> nil then
      C := TCustomGrid(Filer.Ancestor).Columns
    else
      C := Columns;
    if C<>nil then
      result := not C.IsDefault
    else
      result := false;
  end;
  }
    // simply avoid to call TCustomGrid.DefineProperties method
    // which defines ColWidths,Rowheights,Cells
    //Filer.DefineProperty('Columns',  @ReadColumns,  @WriteColumns,  HasColumns);

procedure TCustomDBGrid . DefaultDrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):

    var
        S : string
        F : TField
        cbs : TColumnButtonStyle

    DrawCellBackground ( aCol , aRow , aRect , aState )

    if gdFixed in aState then:
        DrawFixedText ( aCol , aRow , aRect , aState )
    else if not FDrawingEmptyDataset then:

        F := GetFieldFromGridColumn ( aCol )
        cbs := ColumnEditorStyle ( aCol , F )
        case cbs of:
            cbsCheckBoxColumn:
                DrawCheckBoxBitmaps ( aCol , aRect , F )
            else:

                if cbs = cbsButtonColumn then:
                    DrawButtonCell ( aCol , aRow , aRect , aState )

                {$ifdef dbggridpaint}
                DbgOut ( ' Col=%d' , [ ACol ] )
                {$endif}
                if F <> nil then:
                    {$ifdef dbgGridPaint}
                    DbgOut ( ' Field=%s' , [ F . FieldName ] )
                    {$endif}
                    if CheckDisplayMemo ( F ) then:
                        S := F . AsString
                    else:
                        S := F . DisplayText
                else:
                    S := ''
                {$ifdef dbggridpaint}
                DbgOut ( ' Value=%s ' , [ S ] )
                {$endif}
                DrawCellText ( aCol , aRow , aRect , aState , S )

function TCustomDBGrid . DefaultEditorStyle ( const Style : TColumnButtonStyle ; const F : TField ) : TColumnButtonStyle:
    result := Style
    if ( Result = cbsAuto ) and ( F <> nil ) then:
        case F . DataType of:
            ftBoolean:
                Result := cbsCheckboxColumn
    if ( result = cbsCheckBoxColumn ) and not ( dgeCheckboxColumn in FExtraOptions ) then:
        Result := cbsAuto

procedure TCustomDBGrid . DoCopyToClipboard:
    var
        F : TField
    // copy current field to clipboard
    if not FDatalink . Active then:
        exit
    F := GetFieldFromGridColumn ( Col )
    if F <> nil then:
        Clipboard . AsText := F . AsString

procedure TCustomDBGrid . DoOnChangeBounds:
    BeginUpdate
    inherited DoOnChangeBounds
    if HandleAllocated then:
        LayoutChanged
    EndUpdate

procedure TCustomDBGrid . DoPrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ):
    var
        DataCol : Integer
        IsSelected : boolean
    if ( ARow >= FixedRows ) then:

        if not DefaultDrawing then:
            GetSelectedState ( aState , IsSelected )
            if IsSelected then:
                Canvas . Brush . Color := SelectedColor
                Canvas . Font . Color := clHighlightText

        if Assigned ( OnPrepareCanvas ) then:
            DataCol := ColumnIndexFromGridColumn ( aCol )
            if DataCol >= 0 then:
                OnPrepareCanvas ( Self , DataCol , TColumn ( Columns [ DataCol ] ) , aState )

procedure TCustomDBGrid . DoLoadColumn ( sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ):
    var
        c : TColumn
        s : string
    c := TColumn ( aColumn )
    s := aCfg . GetValue ( aPath + '/fieldname/value' , '' )
    if s <> '' then:
        c . FieldName := s
    s := aCfg . GetValue ( aPath + '/displayformat/value' , '' )
    if s <> '' then:
        c . DisplayFormat := s
    inherited DoLoadColumn ( sender , aColumn , aColIndex , aCfg , aVersion , aPath )

procedure TCustomDBGrid . DoSaveColumn ( sender : TCustomGrid ; aColumn : TGridColumn ; aColIndex : Integer ; aCfg : TXMLConfig ; aVersion : Integer ; aPath : string ):
    var
        c : TColumn
    c := TColumn ( aColumn )
    aCfg . SetValue ( aPath + '/fieldname/value' , c . FieldName )
    aCfg . SetValue ( aPath + '/displayformat/value' , c . DisplayFormat )
    inherited DoSaveColumn ( sender , aColumn , aColIndex , aCfg , aVersion , aPath )

procedure TCustomDBGrid . BeforeMoveSelection ( const DCol , DRow : Integer ):
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.BeforeMoveSelection INIT' , [ ClassName ] )
    {$endif}
    inherited BeforeMoveSelection ( DCol , DRow )
    if DCol <> Col then:
        if assigned ( OnColExit ) then:
            OnColExit ( Self )
        FColEnterPending := True
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.BeforeMoveSelection DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . HeaderClick ( IsColumn : Boolean ; index : Integer ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.HeaderClick' , [ ClassName ] )
    {$endif}
    if IsColumn then:
        DoHeaderClick ( Index )

procedure TCustomDBGrid . KeyDown ( var Key : Word ; Shift : TShiftState ):
    type
        TOperation = ( opMoveBy , opCancel , opAppend , opInsert , opDelete )
    var
        DeltaCol , DeltaRow : Integer
        preSelIndex , posSelIndex : Integer

    procedure DoOnKeyDown:
        {$ifdef dbgGrid}
        DebugLnEnter ( 'DoOnKeyDown INIT' )
        {$endif}
        if Assigned ( OnKeyDown ) then:
            OnKeyDown ( Self , Key , Shift )
        {$ifdef dbgGrid}
        DebugLnExit ( 'DoOnKeyDown DONE' )
        {$endif}

    {$ifdef dbgGrid}
    function OperToStr ( AOper : TOperation ) : string:
        case AOper of:
            opMoveBy:
                result := 'opMoveBy'
            opCancel:
                result := 'opCancel'
            opAppend:
                result := 'opAppend'
            opInsert:
                result := 'opInsert'
            opDelete:
                result := 'opDelete'
    {$endif}

    procedure DoOperation ( AOper : TOperation ; Arg : Integer = 0 ):
        {$ifdef dbgGrid}
        DebugLnEnter ( 'KeyDown.DoOperation(%s,%d) INIT' , [ OperToStr ( AOper ) , arg ] )
        {$endif}
        GridFlags := GridFlags + [ gfEditingDone ]
        case AOper of:
            opMoveBy:
                FDatalink . MoveBy ( Arg )
            opCancel:
                if EditorMode then:
                    EditorCancelEditing
                FDatalink . Dataset . Cancel
            opAppend:
                FDatalink . Dataset . Append
            opInsert:
                FDatalink . Dataset . Insert
            opDelete:
                FDatalink . Dataset . Delete
        GridFlags := GridFlags - [ gfEditingDone ]
        {$ifdef dbgGrid}
        DebugLnExit ( 'KeyDown.DoOperation(%s,%d) DONE' , [ OperToStr ( AOper ) , arg ] )
        {$endif}

    procedure SelectNext ( const AStart , ADown : Boolean ):
        var
            N , curActiveRecord : Integer
            CurBookmark : TBookmark
        if dgPersistentMultiSelect in Options then:
            exit

        if ( ssShift in Shift ) then:
            if dgMultiSelect in Options then:
                curBookmark := FDatalink . DataSet . GetBookmark
                try:
                    if AStart then:
                        preSelIndex := FSelectedRows . IndexOf ( curBookmark )
                    else:
                        posSelIndex := FSelectedRows . IndexOf ( curBookmark )
                    if not AStart then:
                        FSelectedRows . CurrentRowSelected := true
                        // deal with selection of previous (not prior) record
                        curActiveRecord := FDatalink . ActiveRecord
                        try:
                            if ADown then:
                                FDatalink . ActiveRecord := FDatalink . ActiveRecord - 1
                            else:
                                FDatalink . ActiveRecord := FDatalink . ActiveRecord + 1
                            if ( preSelIndex >= 0 ) and ( posSelIndex >= 0 ) then:
                                if preSelIndex <> posSelIndex then:
                                    FSelectedRows . CurrentRowSelected := false
                            else:
                                FSelectedRows . CurrentRowSelected := true
                        finally:
                            FDatalink . ActiveRecord := curActiveRecord
                finally:
                    FDatalink . DataSet . FreeBookmark ( CurBookmark )
        else:
            ClearSelection ( true )

    function doVKDown : boolean:
        {$ifdef dbgGrid}
        DebugLnEnter ( 'DoVKDown INIT' )
        {$endif}
        if InsertCancelable then:
            if IsEOF then:
                result := true
            else:
                doOperation ( opCancel )
                result := false
        else:
            result := false
            SelectNext ( true , true )
            doOperation ( opMoveBy , 1 )
            if GridCanModify and FDataLink . EOF then:
                if not ( dgDisableInsert in Options ) then:
                    doOperation ( opAppend )
            else:
                SelectNext ( false , true )
        {$ifdef dbgGrid}
        DebugLnExit ( 'DoVKDown DONE' )
        {$endif}

    function DoVKUP : boolean:
        {$ifdef dbgGrid}
        DebugLnEnter ( 'DoVKUP INIT' )
        {$endif}
        if InsertCancelable then:
            doOperation ( opCancel )
        else:
            SelectNext ( true , false )
            doOperation ( opMoveBy , - 1 )
            SelectNext ( false , false )
        result := FDatalink . DataSet . BOF
        {$ifdef dbgGrid}
        DebugLnExit ( 'DoVKUP DONE' )
        {$endif}

    procedure MoveSel ( AReset : boolean ):
        var
            ACol : Integer
        if ( DeltaCol <> 0 ) or ( DeltaRow <> 0 ) then:
            if DeltaRow > 0 then:
                if doVKDown then:
                    //DeltaCol:=0; // tochk: strict? already in EOF, don't change column
            else if DeltaRow < 0 then:
                if doVKUP then:
                    //DeltaCol:=0; // tochk: strict? already in BOF, don't change column
            GridFlags := GridFlags + [ gfEditingDone ]
            if ( DeltaCol <> 0 ) then:
                if Col + DeltaCol < FixedCols then:
                    Col := FixedCols
                else if Col + DeltaCol >= ColCount then:
                    Col := ColCount - 1
                else:
                    ACol := Col + DeltaCol
                    if ColWidths [ ACol ] > 0 then:
                        Col := ACol
                    else if DeltaCol < 0 then:
                        Col := GetFirstVisibleColumn
                    else:
                        Col := GetLastVisibleColumn
            GridFlags := GridFlags - [ gfEditingDone ]
        else if AReset then:
            ResetEditor

    {$ifdef dbgGrid}
    DebugLnEnter ( '%s.KeyDown %s INIT Key=%d' , [ ClassName , Name , Key ] )
    {$endif}
    case Key of:

        VK_TAB:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                if ( dgTabs in Options ) then:

                    if ( ( ssShift in shift ) and ( Col <= GetFirstVisibleColumn ) and ( Row <= GetFirstVisibleRow ) ) then:
                        if EditorKey then:
                            GridFlags := GridFlags + [ gfRevEditorTab ]
                        {$ifdef dbgGrid}
                        DebugLnExit ( '%s.KeyDown Exit: Tab: Shift' , [ ClassName ] )
                        {$endif}
                        exit

                    GetDeltaMoveNext ( ssShift in Shift , DeltaCol , DeltaRow , TabAdvance )

                    if ( not ( ssShift in Shift ) ) and ( Row >= GetLastVisibleRow ) and ( DeltaRow > 0 ) and ( Col = GetLastVisibleColumn ) and ( FDatalink . Editing or not GridCanModify ) then:
                        {$ifdef dbgGrid}
                        DebugLnExit ( '%s.KeyDown Exit: Tab: not shift' , [ ClassName ] )
                        {$endif}
                        exit

                    MoveSel ( false )
                    Key := 0

        VK_RETURN:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                key := 0
                if ( dgEditing in Options ) and not EditorMode then:
                    EditorMode := true
                else:
                    GetDeltaMoveNext ( ssShift in Shift , DeltaCol , DeltaRow , AutoAdvance )
                    MoveSel ( True )

        VK_DELETE:
            doOnKeyDown
            if ( Key <> 0 ) and ( ssCtrl in Shift ) and GridCanModify and ( not ( dgDisableDelete in Options ) ) and not FDataLink . DataSet . IsEmpty then:

                if not ( dgConfirmDelete in Options ) or ( MessageDlg ( rsDeleteRecord , mtConfirmation , mbOKCancel , 0 ) <> mrCancel ) then:
                    doOperation ( opDelete )
                    key := 0

        VK_DOWN:
            DoOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                doVKDown
                Key := 0

        VK_UP:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                doVKUp
                key := 0

        VK_NEXT:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                doOperation ( opMoveBy , VisibleRowCount )
                ClearSelection ( true )
                Key := 0

        VK_PRIOR:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                doOperation ( opMoveBy , - VisibleRowCount )
                ClearSelection ( true )
                key := 0

        VK_ESCAPE:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                if EditorMode then:
                    EditorCancelEditing
                    if FDatalink . Active and not FDatalink . Dataset . Modified then:
                        FDatalink . Modified := False
                    Key := 0
                else if FDataLink . Active then:
                    doOperation ( opCancel )

        VK_INSERT:
            doOnKeyDown
            if Key <> 0 then:
                if not ( dgDisableInsert in Options ) and GridCanModify then:
                    doOperation ( opInsert )
                    Key := 0

        VK_HOME:
            doOnKeyDown
            if Key <> 0 then:
                if FDatalink . Active then:
                    GridFlags := GridFlags + [ gfEditingDone ]
                    if ssCTRL in Shift then:
                        FDataLink . DataSet . First
                    else:
                        MoveNextSelectable ( False , FixedCols , Row )
                    GridFlags := GridFlags - [ gfEditingDone ]
                    ClearSelection ( true )
                    Key := 0

        VK_END:
            doOnKeyDown
            if Key <> 0 then:
                if FDatalink . Active then:
                    GridFlags := GridFlags + [ gfEditingDone ]
                    if ssCTRL in shift then:
                        FDatalink . DataSet . Last
                    else:
                        DeltaCol := GetLastVisibleColumn
                        if DeltaCol >= 0 then:
                            MoveNextSelectable ( False , DeltaCol , Row )
                    GridFlags := GridFlags - [ gfEditingDone ]
                    ClearSelection ( true )
                    Key := 0

        VK_SPACE:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset then:
                if ColumnEditorStyle ( Col , SelectedField ) = cbsCheckboxColumn then:
                    SwapCheckBox
                    Key := 0

        VK_MULTIPLY:
            doOnKeyDown
            if ( Key <> 0 ) and ValidDataset and ( ssCtrl in Shift ) then:
                ToggleSelectedRow

        else:
            inherited KeyDown ( Key , Shift )
    {$ifdef dbgGrid}
    DebugLnExit ( '%s.KeyDown DONE Key= %d' , [ ClassName , Key ] )
    {$endif}

procedure TCustomDBGrid . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Gz : TGridZone
        P : TPoint
        aoe : Boolean
    procedure doMouseDown:
        if not Focused and not ( csNoFocus in ControlStyle ) then:
            SetFocus
        if assigned ( OnMouseDown ) then:
            OnMouseDown ( Self , Button , Shift , X , Y )
    procedure doInherited:
        inherited MouseDown ( Button , Shift , X , Y )
    procedure doMoveBy:
        {$ifdef dbgGrid}
        DebugLnEnter ( '%s.MouseDown MoveBy INIT' , [ ClassName ] )
        {$endif}
        FDatalink . MoveBy ( P . Y - Row )
        {$ifdef dbgGrid}
        DebugLnExit ( '%s.MouseDown MoveBy DONE' , [ ClassName ] )
        {$endif}
    procedure doMoveToColumn:
        {$ifdef dbgGrid}
        DebugLnEnter ( '%s.MouseDown MoveToCol INIT Col=%d' , [ ClassName , P . X ] )
        {$endif}
        Col := P . X
        {$ifdef dbgGrid}
        DebugLnExit ( '%s.MouseDown MoveToCol DONE' , [ ClassName ] )
        {$endif}
    procedure DoCancel:
        {$ifdef dbgGrid}
        DebugLnEnter ( '%s.MouseDown Dataset.CANCEL INIT' , [ ClassName ] )
        {$endif}
        if EditorMode then:
            EditorCancelEditing
        FDatalink . Dataset . cancel
        {$ifdef dbgGrid}
        DebugLnExit ( '%s.MouseDown Dataset.CANCEL DONE' , [ ClassName ] )
        {$endif}
    procedure DoAcceptValue:
        if EditorMode and FDatalink . FModified then:
            EditorMode := False

    {or not GCache.ValidGrid }
    if ( csDesigning in componentState ) then:
        {$ifdef dbgDBGrid}
        DebugLn ( '%s.MouseDown - checkDesigning' , [ ClassName ] )
        {$endif}
        exit

    if UpdatingData then:
        {$ifdef dbgDBGrid}
        DebugLn ( '%s.MouseDown - UpdatingData' , [ ClassName ] )
        {$endif}
        exit

    if not MouseButtonAllowed ( Button ) then:
        {$ifdef dbgDBGrid}
        DebugLn ( '%s.MouseDown - no mouse allowed' , [ ClassName ] )
        {$endif}
        doInherited
        exit

    {$ifdef dbgGrid}
    DebugLnEnter ( '%s.MouseDown INIT' , [ ClassName ] )
    {$endif}
    Gz := MouseToGridZone ( X , Y )
    CacheMouseDown ( X , Y )
    case Gz of:
        gzInvalid:
            if ( cursor = crHSplit ) and ( dgColumnResize in Options ) then:
                // DBGrid normally doesn't allow outbound events and this is one of them
                // make GCache.HotGridZone valid for inherited mousedown. Issue #0034032
                aoe := AllowOutboundEvents
                AllowOutboundEvents := true
                inherited MouseMove ( shift , x , y )
                AllowOutBoundEvents := aoe
                doInherited
            else:
                doMouseDown

        gzFixedCells , gzFixedCols:
            doInherited
        else:

            P := MouseToCell ( Point ( X , Y ) )
            if Gz = gzFixedRows then:
                P . X := Col

            if P . Y = Row then:
                // The current active row was clicked again.
                //doAcceptValue;

                if ssCtrl in Shift then:
                    doMouseDown
                    // Don't unselect the row if Right-click was for PopupMenu.
                    if ( Button <> mbRight ) or ( PopupMenu = Nil ) then:
                        ToggleSelectedRow
                else:
                    if Button = mbLeft then:
                        ClearSelection ( true )
                    if gz = gzFixedRows then:
                        fGridState := gsRowMoving
                        ResetLastMove
                        doMouseDown
                    else:
                        doInherited

            else:
                doMouseDown
                if ValidDataSet then:
                    if InsertCancelable and IsEOF then:
                        doCancel
                    doMoveBy
                    if IsMouseOverCellButton ( X , Y ) then:
                        StartPushCell
                if ssCtrl in Shift then:
                    ToggleSelectedRow
                else:
                    if ( Button = mbLeft ) or ( dgAnyButtonCanSelect in Options ) then:
                        ClearSelection ( true )
                    doMoveToColumn
    {$ifdef dbgGrid}
    DebugLnExit ( '%s.MouseDown DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    if ( fGridState = gsSelecting ) and not Dragging then:
        if Assigned ( OnMouseMove ) then:
            OnMouseMove ( Self , Shift , x , y )
        exit
    else:
        inherited MouseMove ( Shift , X , Y )

procedure TCustomDBGrid . PrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ):
    inherited PrepareCanvas ( aCol , aRow , aState )

    if gdFixed in aState then:
        if gdHot in aState then:
            Canvas . Brush . Color := FixedHotColor
        else:
            Canvas . Brush . Color := GetColumnColor ( aCol , gdFixed in AState )

    if ( not FDatalink . Active ) and ( ( gdSelected in aState ) or ( gdFocused in aState ) ) then:
        Canvas . Brush . Color := Self . Color

procedure TCustomDBGrid . RemoveAutomaticColumns:
    if not ( csDesigning in ComponentState ) then:
        TDBGridColumns ( Columns ) . RemoveAutoColumns

procedure TCustomDBGrid . SaveGridOptions ( Cfg : TXMLConfig ):
    var
        Path : string
    Path := 'grid/design/options/'
    Cfg . SetValue ( Path + 'dgEditing/value' , dgEditing in Options )
    Cfg . SetValue ( Path + 'dgTitles/value' , dgTitles in Options )
    Cfg . SetValue ( Path + 'dgIndicator/value' , dgIndicator in Options )
    Cfg . SetValue ( Path + 'dgColumnResize/value' , dgColumnResize in Options )
    Cfg . SetValue ( Path + 'dgColumnMove/value' , dgColumnMove in Options )
    Cfg . SetValue ( Path + 'dgColLines/value' , dgColLines in Options )
    Cfg . SetValue ( Path + 'dgRowLines/value' , dgRowLines in Options )
    Cfg . SetValue ( Path + 'dgTabs/value' , dgTabs in Options )
    Cfg . SetValue ( Path + 'dgAlwaysShowEditor/value' , dgAlwaysShowEditor in Options )
    Cfg . SetValue ( Path + 'dgRowSelect/value' , dgRowSelect in Options )
    Cfg . SetValue ( Path + 'dgAlwaysShowSelection/value' , dgAlwaysShowSelection in Options )
    Cfg . SetValue ( Path + 'dgConfirmDelete/value' , dgConfirmDelete in Options )
    Cfg . SetValue ( Path + 'dgCancelOnExit/value' , dgCancelOnExit in Options )
    Cfg . SetValue ( Path + 'dgMultiselect/value' , dgMultiselect in Options )
    Cfg . SetValue ( Path + 'dgHeaderHotTracking/value' , dgHeaderHotTracking in Options )
    Cfg . SetValue ( Path + 'dgHeaderPushedLook/value' , dgHeaderPushedLook in Options )
    Cfg . SetValue ( Path + 'dgPersistentMultiSelect/value' , dgPersistentMultiSelect in Options )
    cfg . SetValue ( Path + 'dgAutoSizeColumns/value' , dgAutoSizeColumns in Options )
    cfg . SetValue ( Path + 'dgAnyButtonCanSelect/value' , dgAnyButtonCanSelect in Options )
    Cfg . SetValue ( Path + 'dgDisableDelete/value' , dgDisableDelete in Options )
    Cfg . SetValue ( Path + 'dgDisableInsert/value' , dgDisableInsert in Options )
    Cfg . SetValue ( Path + 'dgCellHints/value' , dgCellHints in Options )
    cfg . SetValue ( Path + 'dgTruncCellHints/value' , dgTruncCellHints in Options )
    Cfg . SetValue ( Path + 'dgCellEllipsis/value' , dgCellEllipsis in Options )
    Cfg . SetValue ( Path + 'dgRowHighlight/value' , dgRowHighlight in Options )
    Cfg . SetValue ( Path + 'dgThumbTracking/value' , dgThumbTracking in Options )

procedure TCustomDBGrid . SelectEditor:
    var
        aEditor : TWinControl
        aMaxLen : integer
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.SelectEditor INIT Editor=%s' , [ ClassName , dbgsname ( editor ) ] )
    {$endif}
    if ( FDatalink <> nil ) and FDatalink . Active then:
        inherited SelectEditor

        if ( SelectedField is TStringField ) then:
            aMaxLen := SelectedField . Size
        else:
            aMaxLen := 0

        if ( Editor is TCustomEdit ) then:
            TCustomEdit ( Editor ) . MaxLength := aMaxLen
        else if ( Editor is TCompositeCellEditor ) then:
            TCompositeCellEditor ( Editor ) . MaxLength := aMaxLen

        if Assigned ( OnSelectEditor ) then:
            aEditor := Editor
            OnSelectEditor ( Self , SelectedColumn , aEditor )
            Editor := aEditor
    else:
        Editor := nil
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.SelectEditor DONE Editor=%s' , [ ClassName , dbgsname ( editor ) ] )
    {$endif}

procedure TCustomDBGrid . SetEditText ( ACol , ARow : Longint ; const Value : string ):
    FTempText := Value

procedure TCustomDBGrid . SetFixedCols ( const AValue : Integer ):
    if ( FixedCols = AValue ) or ( AValue < FirstGridColumn ) then:
        exit
    inherited SetFixedCols ( AValue )

procedure TCustomDBGrid . BeginLayout:
    inc ( FLayoutChangedCount )

procedure TCustomDBGrid . EditingColumn ( aCol : Integer ; Ok : boolean ):
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.EditingColumn INIT aCol=%d Ok=%s' , [ ClassName , aCol , BoolToStr ( ok , true ) ] )
    {$endif}
    if Ok then:
        FEditingColumn := aCol
        FDatalink . Modified := True
    else:
        FEditingColumn := - 1
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.EditingColumn DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . EditorCancelEditing:
    EditingColumn ( FEditingColumn , False )
    // prevents updating the value
    if EditorMode then:
        EditorMode := False
        if dgAlwaysShowEditor in Options then:
            EditorMode := True

procedure TCustomDBGrid . EditorDoGetValue:
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.EditorDoGetValue INIT' , [ ClassName ] )
    {$endif}
    inherited EditordoGetValue
    UpdateData
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.EditorDoGetValue DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . CellClick ( const aCol , aRow : Integer ; const Button : TMouseButton ):
    {$ifdef dbgGrid}
    DebugLn ( '%s.CellClick' , [ ClassName ] )
    {$endif}
    if Button <> mbLeft then:
        exit

    if ( aCol >= FirstGridColumn ) then:
        if ( aRow >= FixedRows ) then:
            if IsColumnVisible ( aCol ) and ( ColumnEditorStyle ( ACol , SelectedField ) = cbsCheckboxColumn ) then:
                // react only if overriden editor is hidden
                if ( Editor = nil ) or not EditorMode then:
                    SwapCheckBox
            if Assigned ( OnCellClick ) then:
                OnCellClick ( TColumn ( ColumnFromGridColumn ( aCol ) ) )
        else:
            DoHeaderClick ( aCol )

function TCustomDBGrid . CheckDisplayMemo ( aField : TField ) : boolean:
    // note that this assumes that aField is not nil
    result := ( aField . DataType = ftMemo ) and ( dgDisplayMemoText in Options )

procedure TCustomDBGrid . EndLayout:
    dec ( FLayoutChangedCount )
    if FLayoutChangedCount = 0 then:
        DoLayoutChanged

function TCustomDBGrid . GetDefaultColumnAlignment ( Column : Integer ) : TAlignment:
    var
        F : TField
    F := GetDsFieldFromGridColumn ( Column )
    if F <> nil then:
        result := F . Alignment
    else:
        result := taLeftJustify

function TCustomDBGrid . GetDefaultColumnWidth ( Column : Integer ) : Integer:
    Result := DefaultFieldColWidth ( GetDsFieldFromGridColumn ( Column ) )

function TCustomDBGrid . GetDefaultColumnReadOnly ( Column : Integer ) : boolean:
    var
        F : Tfield
    result := true
    if not Self . ReadOnly and ( FDataLink . Active and not FDatalink . ReadOnly ) then:
        F := GetDsFieldFromGridColumn ( Column )
        result := ( F = nil ) or F . ReadOnly

function TCustomDBGrid . GetDefaultColumnTitle ( Column : Integer ) : string:
    var
        F : Tfield
    F := GetDsFieldFromGridColumn ( Column )
    if F <> nil then:
        Result := F . DisplayName
    else:
        Result := ''

function TCustomDBGrid . GetDefaultRowHeight : integer:
    result := inherited GetDefaultRowHeight
    Dec ( Result , 2 )
    // a litle smaller for dbgrid

procedure TCustomDBGrid . DoExit:
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.DoExit INIT' , [ ClassName ] )
    {$endif}
    if ValidDataSet and ( dgCancelOnExit in Options ) and InsertCancelable then:
        FDataLink . DataSet . Cancel
        EditingColumn ( FEditingColumn , False )
    inherited DoExit
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.DoExit DONE' , [ ClassName ] )
    {$endif}

function TCustomDBGrid . DoMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := False
    if Assigned ( OnMouseWheelDown ) then:
        OnMouseWheelDown ( Self , Shift , MousePos , Result )
    if not Result and FDatalink . Active then:
        FDatalink . MoveBy ( 1 )
        Result := True

function TCustomDBGrid . DoMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := False
    if Assigned ( OnMouseWheelUp ) then:
        OnMouseWheelUp ( Self , Shift , MousePos , Result )
    if not Result and FDatalink . Active then:
        FDatalink . MoveBy ( - 1 )
        Result := True

function TCustomDBGrid . GetEditMask ( aCol , aRow : Longint ) : string:
    var
        aField : TField
    Result := ''
    if FDataLink . Active then:
        aField := GetFieldFromGridColumn ( aCol )
        if ( aField <> nil ) then:
            Result := aField . EditMask
            if assigned ( OnFieldEditMask ) then:
                OnFieldEditMask ( Self , AField , Result )

function TCustomDBGrid . GetEditText ( aCol , aRow : Longint ) : string:
    var
        aField : TField
    Result := ''
    if FDataLink . Active then:
        aField := GetFieldFromGridColumn ( aCol )
        if aField <> nil then:
            if CheckDisplayMemo ( aField ) then:
                Result := aField . AsString
            else:
                Result := aField . Text

function TCustomDBGrid . GetIsCellSelected ( aCol , aRow : Integer ) : boolean:
    Result := inherited GetIsCellSelected ( aCol , aRow ) or FDrawingMultiSelRecord

function TCustomDBGrid . GetIsCellTitle ( aCol , aRow : Integer ) : boolean:
    result := ( FixedRows > 0 ) and ( aRow = 0 )
    if result and Columns . Enabled then:
        result := ( aCol >= FirstGridColumn )

procedure TCustomDBGrid . GetSelectedState ( AState : TGridDrawState ; out IsSelected : boolean ):
    inherited GetSelectedState ( AState , IsSelected )
    if IsSelected and not Self . Focused and not ( dgAlwaysShowSelection in Options ) then:
        IsSelected := false

function TCustomDBGrid . GetSmoothScroll ( Which : Integer ) : Boolean:
    if Which = SB_Vert then:
        Result := False
    else:
        Result := inherited GetSmoothScroll ( Which )

function TCustomDBGrid . GridCanModify : boolean:
    result := not ReadOnly and ( dgEditing in Options ) and not FDataLink . ReadOnly and FDataLink . Active and FDatalink . DataSet . CanModify

procedure TCustomDBGrid . GetSBVisibility ( out HsbVisible , VsbVisible : boolean ):
    var
        aRange , aPage , aPos : Integer
    inherited GetSBVisibility ( HsbVisible , VsbVisible )
    VSbVisible := ( ScrollBars in [ ssVertical , ssBoth ] )
    if not VSbVisible and ScrollBarAutomatic ( ssVertical ) then:
        GetScrollbarParams ( aRange , aPage , aPos )
        if ARange > aPage then:
            VSbVisible := True

procedure TCustomDBGrid . GetSBRanges ( const HsbVisible , VsbVisible : boolean ; out HsbRange , VsbRange , HsbPage , VsbPage , HsbPos , VsbPos : Integer ):
    inherited GetSBRanges ( HsbVisible , VsbVisible , HsbRange , VsbRange , HsbPage , VsbPage , HsbPos , VsbPos )
    if VSbVisible then:
        GetScrollbarParams ( VsbRange , VsbPage , VsbPos )
    else:
        VsbRange := 0
        VsbPage := 0
        VsbPos := 0

procedure TCustomDBGrid . MoveSelection:
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.MoveSelection INIT' , [ ClassName ] )
    {$endif}
    inherited MoveSelection
    if FColEnterPending and Assigned ( OnColEnter ) then:
        OnColEnter ( Self )
    FColEnterPending := False
    UpdateActive
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.MoveSelection DONE' , [ ClassName ] )
    {$endif}

function TCustomDBGrid . MouseButtonAllowed ( Button : TMouseButton ) : boolean:
    Result := FDataLink . Active and ( ( Button = mbLeft ) or ( dgAnyButtonCanSelect in Options ) )

procedure TCustomDBGrid . DrawAllRows:
    var
        CurActiveRecord : Integer
    if FDataLink . Active then:
        {$ifdef dbgGridPaint}
        DebugLnEnter ( '%s DrawAllRows INIT Link.ActiveRecord=%d, Row=%d' , [ Name , FDataLink . ActiveRecord , Row ] )
        {$endif}
        CurActiveRecord := FDataLink . ActiveRecord
        FDrawingEmptyDataset := FDatalink . DataSet . IsEmpty
    else:
        FDrawingEmptyDataset := True
    try:
        inherited DrawAllRows
    finally:
        if FDataLink . Active then:
            FDataLink . ActiveRecord := CurActiveRecord
            {$ifdef dbgGridPaint}
            DebugLnExit ( '%s DrawAllRows DONE Link.ActiveRecord=%d, Row=%d' , [ Name , FDataLink . ActiveRecord , Row ] )
            {$endif}

procedure TCustomDBGrid . DrawFocusRect ( aCol , aRow : Integer ; ARect : TRect ):
    var
        DrawBits : Byte
    // Draw focused cell if we have the focus
    if Self . Focused and ( dgAlwaysShowSelection in Options ) and FDatalink . Active and DefaultDrawing then:
        DrawBits := BF_RECT
        if ( dgRowSelect in Options ) then:
            if ( LeftCol > FixedCols ) or ( GCache . TLColOff <> 0 ) then:
                DrawBits := DrawBits and not BF_LEFT
            if ( GCache . VisibleGrid . Right < ColCount - 1 ) then:
                DrawBits := DrawBits and not BF_RIGHT
        CalcFocusRect ( aRect )
        DrawRubberRect ( Canvas , aRect , FocusColor , DrawBits )

//
procedure TCustomDBGrid . DrawRow ( ARow : Integer ):
    if ( ARow >= FixedRows ) and FDataLink . Active then:
        //if (Arow>=FixedRows) and FCanBrowse then
        FDataLink . ActiveRecord := ARow - FixedRows
        FDrawingActiveRecord := ARow = Row
        FDrawingMultiSelRecord := ( dgMultiSelect in Options ) and SelectedRows . CurrentRowSelected
    else:
        FDrawingActiveRecord := False
        FDrawingMultiSelRecord := False
    {$ifdef dbgGridPaint}
    DbgOut ( 'DrawRow Row=' , IntToStr ( ARow ) , ' Act=' , dbgs ( FDrawingActiveRecord ) )
    {$endif}
    inherited DrawRow ( ARow )
    {$ifdef dbgGridPaint}
    DebugLn ( 'End Row' )
    {$endif}

procedure TCustomDBGrid . DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    var
        DataCol : Integer
    PrepareCanvas ( aCol , aRow , aState )

    {$ifdef dbgGridPaint}
    DbgOut ( ' ' , IntToStr ( aCol ) )
    if gdSelected in aState then:
        DbgOut ( 'S' )
    if gdFocused in aState then:
        DbgOut ( '*' )
    if gdFixed in aState then:
        DbgOut ( 'F' )
    {$endif dbgGridPaint}

    if ( gdFixed in aState ) or DefaultDrawing then:
        DefaultDrawCell ( aCol , aRow , aRect , aState )
    else if not DefaultDrawing then:
        DrawCellBackground ( aCol , aRow , aRect , aState )

    if not ( csDesigning in ComponentState ) then:
        if ( ARow >= FixedRows ) and Assigned ( OnDrawColumnCell ) then:
            DataCol := ColumnIndexFromGridColumn ( aCol )
            if DataCol >= 0 then:
                OnDrawColumnCell ( Self , aRect , DataCol , TColumn ( Columns [ DataCol ] ) , aState )
        if ( ARow < FixedRows ) and Assigned ( OnDrawColumnTitle ) then:
            DataCol := ColumnIndexFromGridColumn ( aCol )
            if DataCol >= 0 then:
                OnDrawColumnTitle ( Self , aRect , DataCol , TColumn ( Columns [ DataCol ] ) , aState )

    DrawCellGrid ( aCol , aRow , aRect , aState )

procedure TCustomDBGrid . DrawCellBackground ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    // background
    if ( gdFixed in aState ) and ( TitleStyle = tsNative ) then:
        DrawThemedCell ( aCol , aRow , aRect , aState )
    else:
        Canvas . FillRect ( aRect )

procedure TCustomDBGrid . DrawCheckboxBitmaps ( aCol : Integer ; aRect : TRect ; F : TField ):
    var
        AState : TCheckboxState
    if ( aCol = Col ) and FDrawingActiveRecord then:
        // show checkbox only if overriden editor is hidden
        if EditorMode then:
            exit

    // by SSY
    if ( F <> nil ) then:
        if F . DataType = ftBoolean then:
            if F . IsNull then:
                AState := cbGrayed
            else if F . AsBoolean then:
                AState := cbChecked
            else:
                AState := cbUnChecked
        else if F . AsString = ColumnFromGridColumn ( aCol ) . ValueChecked then:
            AState := cbChecked

        else if F . AsString = ColumnFromGridColumn ( aCol ) . ValueUnChecked then:
            AState := cbUnChecked
        else:
            AState := cbGrayed
    else:
        AState := cbGrayed

    if assigned ( OnUserCheckboxState ) then:
        OnUserCheckboxState ( Self , TColumn ( ColumnFromGridColumn ( aCol ) ) , AState )

    {dummy}
    DrawGridCheckboxBitmaps ( aCol , Row , ARect , AState )

procedure TCustomDBGrid . DrawFixedText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):

    function GetDatasetState : TDataSetState:
        if FDatalink . Active then:
            result := FDataLink . DataSet . State
        else:
            result := dsInactive

    if ( ACol = 0 ) and ( dgIndicator in Options ) and FDrawingActiveRecord then:
        DrawIndicator ( Canvas , aRect , GetDataSetState , FDrawingMultiSelRecord )
        {$ifdef dbgGridPaint}
        dbgOut ( '>' )
        {$endif}
    else if ( ACol = 0 ) and ( dgIndicator in Options ) and FDrawingMultiSelRecord then:
        {dummy}
        DrawIndicator ( Canvas , aRect , dsCurValue , True )
    else:
        DrawColumnText ( aCol , aRow , aRect , aState )

procedure TCustomDBGrid . DrawColumnText ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    var
        F : TField
        s : String
    if GetIsCellTitle ( aCol , aRow ) then:
        inherited DrawColumnText ( aCol , aRow , aRect , aState )
    else if aRow < FixedRows then:
        // this case is for drawing fixed rows extra, the standard dbgrid
        // have nothing to draw here but it must avoid duplicate titles or
        // draw some field.
    else:
        F := GetFieldFromGridColumn ( aCol )
        if F <> nil then:
            if CheckDisplayMemo ( F ) then:
                s := F . AsString
            else:
                s := F . DisplayText
            DrawCellText ( aCol , aRow , aRect , aState , s )

procedure TCustomDBGrid . DrawIndicator ( ACanvas : TCanvas ; R : TRect ; Opt : TDataSetState ; MultiSel : boolean ):
    var
        dx , dy , x , y : Integer

    procedure CenterY:
        y := R . Top + ( R . Bottom - R . Top ) div 2

    procedure CenterX:
        X := R . Left + ( R . Right - R . Left ) div 2

    procedure DrawEdit ( clr : Tcolor ):
        ACanvas . Pen . Color := clr
        CenterY
        CenterX
        ACanvas . MoveTo ( X - 2 , Y - Dy )
        ACanvas . LineTo ( X + 3 , Y - Dy )
        ACanvas . MoveTo ( X , Y - Dy )
        ACanvas . LineTo ( X , Y + Dy )
        ACanvas . MoveTo ( X - 2 , Y + Dy )
        ACanvas . LineTo ( X + 3 , Y + Dy )

    dx := 6
    dy := 6
    x := 0
    y := 0
    case Opt of:
        dsBrowse:
            //
            ACanvas . Brush . Color := clBlack
            ACanvas . Pen . Color := clBlack
            CenterY
            x := R . Left + 3
            if MultiSel then:
                if BiDiMode = bdRightToLeft then:
                    ACanvas . Polyline ( [ point ( x + dx , y - dy ) , point ( x , y ) , point ( x + dx , y + dy ) , point ( x + dx , y + dy - 1 ) ] )
                    ACanvas . Polyline ( [ point ( x + dx , y - dy + 1 ) , point ( x + 1 , y ) , point ( x + dx , y + dy - 1 ) , point ( x + dx , y + dy - 2 ) ] )
                    CenterX
                    Dec ( X , 3 )
                    ACanvas . Ellipse ( Rect ( X + dx - 2 , Y - 2 , X + dx + 2 , Y + 2 ) )
                else:
                    ACanvas . Polyline ( [ point ( x , y - dy ) , point ( x + dx , y ) , point ( x , y + dy ) , point ( x , y + dy - 1 ) ] )
                    ACanvas . Polyline ( [ point ( x , y - dy + 1 ) , point ( x + dx - 1 , y ) , point ( x , y + dy - 1 ) , point ( x , y + dy - 2 ) ] )
                    CenterX
                    Dec ( X , 3 )
                    ACanvas . Ellipse ( Rect ( X - 2 , Y - 2 , X + 2 , Y + 2 ) )
            else:
                if BiDiMode = bdRightToLeft then:
                    ACanvas . Polygon ( [ point ( x , y ) , point ( x + dx , y - dy ) , point ( x + dx , y + dy ) , point ( x , y ) ] )
                else:
                    ACanvas . Polygon ( [ point ( x , y - dy ) , point ( x + dx , y ) , point ( x , y + dy ) , point ( x , y - dy ) ] )
        dsEdit:
            DrawEdit ( clBlack )
        dsInsert:
            DrawEdit ( clGreen )
        else:
            if MultiSel then:
                ACanvas . Brush . Color := clBlack
                ACanvas . Pen . Color := clBlack
                CenterX
                CenterY
                ACanvas . Ellipse ( Rect ( X - 3 , Y - 3 , X + 3 , Y + 3 ) )

function TCustomDBGrid . EditorCanAcceptKey ( const ch : TUTF8Char ) : boolean:
    var
        aField : TField
    result := False
    if FDataLink . Active then:
        aField := SelectedField
        if aField <> nil then:
            Result := IsValidChar ( AField , Ch ) and not aField . Calculated and ( aField . DataType <> ftAutoInc ) and ( aField . FieldKind <> fkLookup ) and ( not aField . IsBlob or CheckDisplayMemo ( aField ) )

function TCustomDBGrid . EditorIsReadOnly : boolean:
    var
        AField : TField
        FieldList : TList
        I : Integer
    Result := inherited EditorIsReadOnly
    if not Result then:

        AField := GetFieldFromGridColumn ( Col )
        if assigned ( AField ) then:

            // if field can't be modified, it's assumed readonly
            result := not AField . CanModify

            // if field is readonly, check if it's a lookup field
            if result and ( AField . FieldKind = fkLookup ) then:
                FieldList := TList . Create
                try:
                    AField . DataSet . GetFieldList ( FieldList , AField . KeyFields )
                    // check if any keyfields are there
                    result := ( FieldList . Count = 0 )
                    // if not simply is still readonly
                    // if yes assumed keyfields are modifiable
                    for I := 0 to FieldList . Count - 1 do:
                        if not TField ( FieldList [ I ] ) . CanModify then:
                            result := true
                            // at least one keyfield is readonly
                            break
                finally:
                    FieldList . Free

            // if it's not readonly and is not already editing, start editing.
            if not result and not FDatalink . Editing then:
                Include ( FGridStatus , gsStartEditing )
                Result := not FDataLink . Edit
                Exclude ( FGridStatus , gsStartEditing )

        else:
            result := true
        // field is nil so it's readonly

procedure TCustomDBGrid . EditorTextChanged ( const aCol , aRow : Integer ; const aText : string ):
    var
        isReadOnly : Boolean
    isReadOnly := EditorIsReadonly
    if not isReadOnly then:
        SetEditText ( aCol , aRow , aText )
    EditingColumn ( Col , not isReadOnly )

procedure TCustomDBGrid . HeaderSized ( IsColumn : Boolean ; Index : Integer ):
    var
        i : Integer
    if IsColumn then:
        if Columns . Enabled then:
            i := ColumnIndexFromGridColumn ( Index )
            if i >= 0 then:
                Columns [ i ] . Width := ColWidths [ Index ]
        FDefaultColWidths := False
        if Assigned ( OnColumnSized ) then:
            OnColumnSized ( Self )

function TCustomDBGrid . IsColumnVisible ( aCol : Integer ) : boolean:
    var
        gridcol : TGridColumn
    if Columns . Enabled then:
        gridcol := ColumnFromGridColumn ( aCol )
        result := ( gridcol <> nil ) and gridCol . Visible
    else:
        result := ( aCol >= FirstGridColumn ) and ( ColWidths [ aCol ] > 0 )

function TCustomDBGrid . IsValidChar ( AField : TField ; AChar : TUTF8Char ) : boolean:
    result := False

    if Length ( AChar ) > 1 then:
        // problem: AField should validate a unicode char, but AField has no
        //          such facility, ask the user, if user is not interested
        //          do ansi convertion and try with field.

        { TODO: is this really necessary?
    if Assigned(FOnValidateUTF8Char) then begin
      result := true;
      OnValidateUT8Char(Self, AField, AChar, Result)
      exit;
    end else
    }
        AChar := UTF8ToSys ( AChar )
    else if Length ( AChar ) = 0 then:
        exit

    Result := ( AChar [ 1 ] = #8 ) or AField . IsValidChar ( AChar [ 1 ] )

procedure TCustomDBGrid . UpdateActive:
    var
        PrevRow : Integer
        NewRow : Integer
    if ( csDestroying in ComponentState ) or ( FDatalink = nil ) or ( not FDatalink . Active ) or ( FDatalink . ActiveRecord < 0 ) then:
        exit
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.UpdateActive (%s): ActiveRecord=%d FixedRows=%d Row=%d' , [ ClassName , Name , FDataLink . ActiveRecord , FixedRows , Row ] )
    {$endif}
    PrevRow := Row
    NewRow := FixedRows + FDataLink . ActiveRecord
    if NewRow > RowCount - 1 then:
        NewRow := RowCount - 1
    Row := NewRow
    if PrevRow <> Row then:
        InvalidateCell ( 0 , PrevRow )
    //(InvalidateRow(PrevRow);
    InvalidateRow ( Row )

function TCustomDBGrid . UpdateGridCounts : Integer:
    var
        RecCount : Integer
        FRCount , FCCount : Integer
    // find out the column count, if result=0 then
    // there are no visible columns defined or dataset is inactive
    // or there are no visible fields, ie the grid is blank
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.UpdateGridCounts INIT' , [ ClassName ] )
    {$endif}
    BeginUpdate
    try:
        Result := GetColumnCount
        if Result > 0 then:
            FRCount := FixedRowsExtra
            if dgTitles in Options then:
                Inc ( FRCount )
            if dgIndicator in Options then:
                FCCount := 1
            else:
                FCCount := 0
            InternalSetColCount ( Result + FCCount )
            if FDataLink . Active then:
                UpdateBufferCount
                RecCount := FDataLink . RecordCount
                if RecCount < 1 then:
                    RecCount := 1
            else:
                RecCount := 0
                if FRCount = 0 then:
                    // need to be large enough to hold indicator
                    // if there is one, and if there are no titles
                    RecCount := FCCount
            Inc ( RecCount , FRCount )
            RowCount := RecCount
            FixedRows := FRCount
            UpdateGridColumnSizes
            if FDatalink . Active and ( FDatalink . ActiveRecord >= 0 ) then:
                AdjustEditorBounds ( Col , FixedRows + FDatalink . ActiveRecord )
    finally:
        EndUpdate
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.UpdateGridCounts DONE' , [ ClassName ] )
    {$endif}

constructor TCustomDBGrid . Create ( AOwner : TComponent ):
    FEditingColumn := - 1
    DragDx := 5
    inherited Create ( AOwner )

    FDataLink := TComponentDataLink . Create
    //(Self);
    FDataLink . OnRecordChanged := @ OnRecordChanged
    FDataLink . OnDatasetChanged := @ OnDataSetChanged
    FDataLink . OnDataSetOpen := @ OnDataSetOpen
    FDataLink . OnDataSetClose := @ OnDataSetClose
    FDataLink . OnNewDataSet := @ OnNewDataSet
    FDataLink . OnInvalidDataSet := @ OnInvalidDataset
    FDataLink . OnInvalidDataSource := @ OnInvalidDataSource
    FDataLink . OnDataSetScrolled := @ OnDataSetScrolled
    FDataLink . OnLayoutChanged := @ OnLayoutChanged
    FDataLink . OnEditingChanged := @ OnEditingChanged
    FDataLink . OnUpdateData := @ OnUpdateData
    FDatalink . OnFocusControl := @ OnFocusControl
    FDataLink . VisualControl := True

    FSelectedRows := TBookmarkList . Create ( Self )

    RenewColWidths

    FOptions := [ dgColumnResize , dgColumnMove , dgTitles , dgIndicator , dgRowLines , dgColLines , dgConfirmDelete , dgCancelOnExit , dgTabs , dgEditing , dgAlwaysShowSelection ]

    inherited Options := [ goFixedVertLine , goFixedHorzLine , goVertLine , goHorzLine , goSmoothScroll , goColMoving , goTabs , goEditing , goDrawFocusSelected , goColSizing ]

    FExtraOptions := [ dgeAutoColumns , dgeCheckboxColumn ]

    AutoAdvance := aaRightDown

    // What a dilema!, we need ssAutoHorizontal and ssVertical!!!
    ScrollBars := ssBoth
    AllowOutboundEvents := false

procedure TCustomDBGrid . AutoAdjustColumns:
    Exclude ( FGridStatus , gsAutoSized )
    UpdateAutoSizeColumns

procedure TCustomDBGrid . InitiateAction:
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.InitiateAction INIT' , [ ClassName ] )
    {$endif}
    inherited InitiateAction
    if ( gsUpdatingData in FGridStatus ) then:
        EndUpdating
        {
    if EditorMode then begin
      Editor.SetFocus;
      EditorSelectAll;
    end;
    }
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.InitiateAction DONE' , [ ClassName ] )
    {$endif}

procedure TCustomDBGrid . DefaultDrawColumnCell ( const Rect : TRect ; DataCol : Integer ; Column : TColumn ; State : TGridDrawState ):
    var
        S : string
        F : TField
        DataRow : Integer
    F := Column . Field

    DataCol := GridColumnFromColumnIndex ( DataCol )
    if FDataLink . Active then:
        DataRow := FixedRows + FDataLink . ActiveRecord
    else:
        DataRow := 0

    if DataCol >= FirstGridColumn then:
        case ColumnEditorStyle ( DataCol , F ) of:

            cbsCheckBoxColumn:
                DrawCheckBoxBitmaps ( DataCol , Rect , F )

            else:
                if F <> nil then:
                    if CheckDisplayMemo ( F ) then:
                        S := F . AsString
                    else if F . dataType <> ftBlob then:
                        S := F . DisplayText
                    else:
                        S := '(blob)'
                else:
                    S := ''
                DrawCellText ( DataCol , DataRow , Rect , State , S )

function TCustomDBGrid . EditorByStyle ( Style : TColumnButtonStyle ) : TWinControl:
    // we want override the editor style if it is cbsAuto because
    // field.datatype might be ftBoolean or some other cases
    if Style = cbsAuto then:
        Style := ColumnEditorStyle ( Col , SelectedField )

    Result := inherited EditorByStyle ( Style )

procedure TCustomDBGrid . ResetColWidths:
    if not FDefaultColWidths then:
        RenewColWidths
        LayoutChanged

procedure TCustomDBGrid . SelectRecord ( AValue : boolean ):
    {$ifdef dbgGrid}
    DebugLn ( '%s.SelectRecord' , [ ClassName ] )
    {$endif}
    if dgMultiSelect in Options then:
        FSelectedRows . CurrentRowSelected := AValue

procedure TCustomDBGrid . GetScrollbarParams ( out aRange , aPage , aPos : Integer ):
    if ( FDatalink <> nil ) and FDatalink . Active then:
        if FDatalink . dataset . IsSequenced then:
            aRange := GetRecordCount + VisibleRowCount - 1
            aPage := VisibleRowCount
            if aPage < 1 then:
                aPage := 1
            if FDatalink . BOF then:
                aPos := 0
            else if FDatalink . EOF then:
                aPos := aRange
            else:
                aPos := FDataLink . DataSet . RecNo - 1
                // RecNo is 1 based
                FDataLink . DataSet . UpdateCursorPos
                // FPC 3 bug #31532 workaround
            if aPos < 0 then:
                aPos := 0
            if aRange = 0 then:
                aRange := 1
            // there's always 1 (new) row
        else:
            aRange := 6
            aPage := 2
            if FDatalink . EOF then:
                aPos := 4
            else if FDatalink . BOF then:
                aPos := 0
            else:
                aPos := 2
    else:
        aRange := 0
        aPage := 0
        aPos := 0

procedure TCustomDBGrid . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TCustomDBGrid . ClearSelection ( selCurrent : boolean = false ):
    if [ dgMultiSelect , dgPersistentMultiSelect ] * Options = [ dgMultiSelect ] then:
        if SelectedRows . Count > 0 then:
            SelectedRows . Clear
        if SelCurrent then:
            SelectRecord ( true )

function TCustomDBGrid . NeedAutoSizeColumns : boolean:
    //and (HandleAllocated)
    result := ( dgAutoSizeColumns in Options )

procedure TCustomDBGrid . RenewColWidths:
    FDefaultColWidths := True
    exclude ( FGridStatus , gsAutoSized )

procedure TCustomDBGrid . InternalAutoSizeColumn ( aCol : Integer ; aCanvas : TCanvas ; aDatalinkActive : Boolean ):
    var
        Field : TField
        C : TGridColumn
        ColWidth : Integer
        ARow , w : Integer
        s : string

    Field := GetFieldFromGridColumn ( ACol )
    C := ColumnFromGridColumn ( ACol )

    if ( C <> nil ) and ( C . Title <> nil ) then:
        aCanvas . Font := C . Title . Font
        ColWidth := aCanvas . TextWidth ( trim ( C . Title . Caption ) )
        aCanvas . Font := C . Font
    else:
        if ( Field <> nil ) then:
            aCanvas . Font := TitleFont
            ColWidth := aCanvas . TextWidth ( Field . FieldName )
        else:
            ColWidth := 0
        aCanvas . Font := Font

    if ( Field <> nil ) and aDatalinkActive then:
        for ARow := FixedRows to RowCount - 1 do:

            FDatalink . ActiveRecord := ARow - FixedRows

            if CheckDisplayMemo ( Field ) then:
                s := Field . AsString
            else if Field . dataType <> ftBlob then:
                s := trim ( Field . DisplayText )
            else:
                s := '(blob)'
            w := aCanvas . TextWidth ( s )
            if w > ColWidth then:
                ColWidth := w

    if ColWidth = 0 then:
        ColWidth := GetColumnWidth ( ACol )

    ColWidths [ ACol ] := ColWidth + 15

destructor TCustomDBGrid . Destroy:
    {$ifdef dbgGrid}
    DebugLn ( '%s.Destroy' , [ ClassName ] )
    {$endif}
    FSelectedRows . Free
    FDataLink . OnDataSetChanged := nil
    FDataLink . OnRecordChanged := nil
    FDataLink . Free
    inherited Destroy

function TCustomDBGrid . MouseToRecordOffset ( const x , y : Integer ; out Column : TColumn ; out RecordOffset : Integer ) : TGridZone:
    var
        aCol , aRow : Integer
    Result := MouseToGridZone ( x , y )

    Column := nil
    RecordOffset := 0

    if ( Result = gzInvalid ) or ( Result = gzFixedCells ) then:
        exit

    MouseToCell ( x , y , aCol , aRow )

    if ( Result = gzFixedRows ) or ( Result = gzNormal ) then:
        RecordOffset := aRow - Row

    if ( Result = gzFixedCols ) or ( Result = gzNormal ) then:
        aRow := ColumnIndexFromGridColumn ( aCol )
        if aRow >= 0 then:
            Column := Columns [ aRow ]

function TCustomDBGrid . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := ( DataLink <> nil ) and DataLink . ExecuteAction ( AAction )

function TCustomDBGrid . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := ( DataLink <> nil ) and DataLink . UpdateAction ( AAction )

procedure TCustomDBGrid . SaveToFile ( FileName : string ):
    SaveOptions := [ soDesign ]
    inherited SaveToFile ( Filename )

procedure TCustomDBGrid . SaveToStream ( AStream : TStream ):
    SaveOptions := [ soDesign ]
    inherited SaveToStream ( AStream )

procedure TCustomDBGrid . LoadFromFile ( FileName : string ):
    SaveOptions := [ soDesign ]
    Include ( FGridStatus , gsLoadingGrid )
    inherited LoadFromFile ( Filename )
    Exclude ( FGridStatus , gsLoadingGrid )

procedure TCustomDBGrid . LoadFromStream ( AStream : TStream ):
    SaveOptions := [ soDesign ]
    Include ( FGridStatus , gsLoadingGrid )
    inherited LoadFromStream ( AStream )
    Exclude ( FGridStatus , gsLoadingGrid )

{ TComponentDataLink }

function TComponentDataLink . GetFields ( Index : Integer ) : TField:
    {$ifdef dbgGrid}
    DebugLn ( '%s.GetFields Index=%d' , [ ClassName , Index ] )
    {$endif}
    if ( index >= 0 ) and ( index < DataSet . FieldCount ) then:
        result := DataSet . Fields [ index ]
    else:
        result := nil

function TComponentDataLink . GetDataSetName : string:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.GetDataSetName' , [ ClassName ] )
    {$endif}
    Result := FDataSetName
    if DataSet <> nil then:
        Result := DataSet . Name

procedure TComponentDataLink . SetDataSetName ( const AValue : string ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.SetDataSetName' , [ ClassName ] )
    {$endif}
    if FDataSetName <> AValue then:
        FDataSetName := AValue

procedure TComponentDataLink . RecordChanged ( Field : TField ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.RecordChanged' , [ ClassName ] )
    {$endif}
    if Assigned ( OnRecordChanged ) then:
        OnRecordChanged ( Field )

procedure TComponentDataLink . DataSetChanged:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.DataSetChanged FirstRecord=%d' , [ ClassName , FirstRecord ] )
    {$endif}
    if Assigned ( OnDataSetChanged ) then:
        OnDataSetChanged ( DataSet )

procedure TComponentDataLink . ActiveChanged:
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.ActiveChanged INIT' , [ ClassName ] )
    {$endif}
    if Active then:
        fDataSet := DataSet
        if DataSetName <> fDataSetName then:
            fDataSetName := DataSetName
            if Assigned ( fOnNewDataSet ) then:
                fOnNewDataSet ( DataSet )
        else if Assigned ( fOnDataSetOpen ) then:
            fOnDataSetOpen ( DataSet )
    else:
        BufferCount := 0
        if ( DataSource = nil ) then:
            if Assigned ( fOnInvalidDataSource ) then:
                fOnInvalidDataSource ( fDataSet )
            fDataSet := nil
            fDataSetName := '[???]'
        else:
            if ( DataSet = nil ) or ( csDestroying in DataSet . ComponentState ) then:
                if Assigned ( fOnInvalidDataSet ) then:
                    fOnInvalidDataSet ( fDataSet )
                fDataSet := nil
                fDataSetName := '[???]'
            else:
                if Assigned ( FOnDataSetClose ) then:
                    FOnDataSetClose ( DataSet )
                    {$ifdef dbgDBGrid}
                    DebugLn ( '%s.ActiveChanged OnDataSetClose Called' , [ ClassName ] )
                    {$endif}
                if DataSet <> nil then:
                    FDataSetName := DataSetName
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.ActiveChanged DONE' , [ ClassName ] )
    {$endif}

procedure TComponentDataLink . LayoutChanged:
    {$ifdef dbgDBGrid}
    DebugLnEnter ( '%s.LayoutChanged INIT' , [ ClassName ] )
    {$endif}
    if Assigned ( OnLayoutChanged ) then:
        OnLayoutChanged ( DataSet )
    {$ifdef dbgDBGrid}
    DebugLnExit ( '%s.LayoutChanged DONE' , [ ClassName ] )
    {$endif}

procedure TComponentDataLink . DataSetScrolled ( Distance : Integer ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.DataSetScrolled Distance=%d' , [ ClassName , Distance ] )
    {$endif}
    if Assigned ( OnDataSetScrolled ) then:
        OnDataSetScrolled ( DataSet , Distance )

procedure TComponentDataLink . FocusControl ( Field : TFieldRef ):
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.FocusControl' , [ ClassName ] )
    {$endif}
    if Assigned ( OnFocusControl ) then:
        OnFocusControl ( Field )

procedure TComponentDataLink . CheckBrowseMode:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.CheckBrowseMode' , [ ClassName ] )
    {$endif}
    inherited CheckBrowseMode

procedure TComponentDataLink . EditingChanged:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.EditingChanged' , [ ClassName ] )
    {$endif}
    if Assigned ( OnEditingChanged ) then:
        OnEditingChanged ( DataSet )

procedure TComponentDataLink . UpdateData:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.UpdateData' , [ ClassName ] )
    {$endif}
    if Assigned ( OnUpdatedata ) then:
        OnUpdateData ( DataSet )

function TComponentDataLink . MoveBy ( Distance : Integer ) : Integer:
    (*
  {$ifdef dbgDBGrid}
  DebugLnEnter('%s.MoveBy INIT Distance=%d',[ClassName, Distance]);
  {$endif}
  *)
    Result := inherited MoveBy ( Distance )
    (*
  {$ifdef dbgDBGrid}
  DebugLnExit('%s.MoveBy DONE Result=%d',[ClassName, Result]);
  {$endif}
  *)

{ TDBGridColumns }

function TDBGridColumns . GetColumn ( Index : Integer ) : TColumn:
    result := TColumn ( inherited Items [ Index ] )

procedure TDBGridColumns . SetColumn ( Index : Integer ; Value : TColumn ):
    Items [ Index ] . Assign ( Value )

procedure TDBGridColumns . Update ( Item : TCollectionItem ):
    if ( Grid <> nil ) and not ( csLoading in Grid . ComponentState ) then:
        TCustomDBGrid ( Grid ) . LayoutChanged

function TDBGridColumns . ColumnFromField ( Field : TField ) : TColumn:
    var
        i : Integer
    if Field <> nil then:
        for i := 0 to Count - 1 do:
            result := Items [ i ]
            if ( result <> nil ) and ( result . Field = Field ) then:
                exit
    result := nil

function TDBGridColumns . HasAutomaticColumns : boolean:
    var
        i : Integer
    Result := False
    for i := 0 to Count - 1 do:
        if Items [ i ] . IsAutomaticColumn then:
            Result := true
            break

function TDBGridColumns . HasDesignColumns : boolean:
    var
        i : Integer
    Result := False
    for i := 0 to Count - 1 do:
        if Items [ i ] . IsDesignColumn then:
            Result := true
            break

procedure TDBGridColumns . RemoveAutoColumns:
    var
        i : Integer
        G : TCustomDBGrid
    if HasAutomaticColumns then:
        G := TCustomDBGrid ( Grid )
        G . GridStatus := G . GridStatus + [ gsRemovingAutoColumns ]
        BeginUpdate
        try:
            for i := Count - 1 downto 0 do:
                if Items [ i ] . IsAutomaticColumn then:
                    Delete ( i )
        finally:
            EndUpdate
            G . GridStatus := G . GridStatus - [ gsRemovingAutoColumns ]

function CompareFieldIndex ( P1 , P2 : Pointer ) : integer:
    if P1 = P2 then:
        Result := 0
    else if ( P1 = nil ) or ( TColumn ( P1 ) . Field = nil ) then:
        Result := 1
    else if ( P2 = nil ) or ( TColumn ( P2 ) . Field = nil ) then:
        Result := - 1
    else:
        Result := TColumn ( P1 ) . Field . Index - TColumn ( P2 ) . Field . Index

function CompareDesignIndex ( P1 , P2 : Pointer ) : integer:
    result := TColumn ( P1 ) . DesignIndex - TColumn ( P2 ) . DesignIndex

procedure TDBGridColumns . ResetColumnsOrder ( ColumnOrder : TColumnOrder ):
    var
        L : TList
        i : Integer
    L := TList . Create
    try:

        for i := 0 to Count - 1 do:
            L . Add ( Items [ i ] )

        case ColumnOrder of:
            coDesignOrder:
                if not HasDesignColumns then:
                    exit
                L . Sort ( @ CompareDesignIndex )
            coFieldIndexOrder:
                L . Sort ( @ CompareFieldIndex )
            else:
                exit

        for i := 0 to L . Count - 1 do:
            TColumn ( L . Items [ i ] ) . Index := i

    finally:
        L . Free

function TDBGridColumns . Add : TColumn:
    var
        G : TCustomDBGrid
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.Add' , [ ClassName ] )
    {$endif}
    G := TCustomDBGrid ( Grid )
    if G <> nil then:
        // remove automatic columns before adding user columns
        if not ( gsAddingAutoColumns in G . GridStatus ) then:
            RemoveAutoColumns
    result := TColumn ( inherited add )

function TDBGridColumns . ColumnByFieldname ( const aFieldname : string ) : TColumn:
    var
        i : Integer
    result := nil
    for i := 0 to Count - 1 do:
        if CompareText ( Items [ i ] . FieldName , aFieldname ) = 0 then:
            result := Items [ i ]
            break

function TDBGridColumns . ColumnByTitle ( const aTitle : string ) : TColumn:
    result := TColumn ( inherited ColumnByTitle ( aTitle ) )

procedure TDBGridColumns . LinkFields:
    var
        i : Integer
        G : TCustomDBGrid
    G := TCustomDBGrid ( Grid )
    if G <> nil then:
        G . BeginLayout
    for i := 0 to Count - 1 do:
        Items [ i ] . LinkField
    if G <> nil then:
        G . EndLayout

{ TColumn }

function TColumn . GetField : TField:
    if ( FFieldName <> '' ) and ( FField <> nil ) then:
        LinkField
    result := FField

function TColumn . GetIsDesignColumn : boolean:
    result := ( DesignIndex >= 0 ) and ( DesignIndex < 10000 )

function TColumn . GetPickList : TStrings:
    Result := inherited GetPickList
    if ( Field <> nil ) and ( FField . FieldKind = fkLookup ) then:
        if FField . LookupCache then:
            FField . LookupList . ValuesToStrings ( Result )
        else:
            Result . Clear
            LookupGetBookMark ( FField )
            try:
                with FField . LookupDataSet do:
                    First
                    while not EOF do:
                        Result . Add ( FieldbyName ( FField . LookupResultField ) . AsString )
                        Next
            finally:
                LookupGotoBookMark ( FField )

procedure TColumn . ApplyDisplayFormat:
    if ( FField <> nil ) and FDisplayFormatChanged then:
        if ( FField is TNumericField ) then:
            TNumericField ( FField ) . DisplayFormat := DisplayFormat
        else if ( FField is TDateTimeField ) then:
            TDateTimeField ( FField ) . DisplayFormat := DisplayFormat

function TColumn . GetDisplayFormat : string:
    if not FDisplayFormatChanged then:
        Result := GetDefaultDisplayFormat
    else:
        result := FDisplayFormat

function TColumn . IsDisplayFormatStored : boolean:
    Result := FDisplayFormatChanged

procedure TColumn . SetDisplayFormat ( const AValue : string ):
    if ( not FDisplayFormatChanged ) or ( CompareText ( AValue , FDisplayFormat ) <> 0 ) then:
        FDisplayFormat := AValue
        FDisplayFormatChanged := True
        ColumnChanged

procedure TColumn . SetField ( const AValue : TField ):
    if FField <> AValue then:
        FField := AValue
        if FField <> nil then:
            FFieldName := FField . FieldName
        ColumnChanged

procedure TColumn . SetFieldName ( const AValue : String ):
    if FFieldName = AValue then:
        exit
    FFieldName := AValue
    LinkField
    ColumnChanged

function TColumn . GetDataSet : TDataSet:
    var
        AGrid : TCustomDBGrid
    AGrid := TCustomDBGrid ( Grid )
    if ( AGrid <> nil ) then:
        result := AGrid . FDataLink . DataSet
    else:
        result := nil

procedure TColumn . Assign ( Source : TPersistent ):
    if Source is TColumn then:
        //DebugLn('Assigning TColumn[',dbgs(Index),'] a TColumn')
        Collection . BeginUpdate
        try:
            inherited Assign ( Source )
            FieldName := TColumn ( Source ) . FieldName
            DisplayFormat := TColumn ( Source ) . DisplayFormat
            ValueChecked := TColumn ( Source ) . ValueChecked
            ValueUnchecked := TColumn ( Source ) . ValueUnchecked
        finally:
            Collection . EndUpdate
    else:
        inherited Assign ( Source )

function TColumn . GetDefaultWidth : Integer:
    var
        AGrid : TCustomDBGrid
        tmpCanvas : TCanvas
    AGrid := TCustomDBGrid ( Grid )
    if AGrid <> nil then:

        tmpCanvas := GetWorkingCanvas ( aGrid . Canvas )
        tmpCanvas . Font := aGrid . Font

        if FField <> nil then:
            result := CalcColumnFieldWidth ( tmpCanvas , dgTitles in aGrid . Options , Title . Caption , Title . Font , FField )
        else:
            result := AGrid . DefaultColWidth

        if tmpCanvas <> AGrid . Canvas then:
            FreeWorkingCanvas ( tmpCanvas )

    else:
        result := - 1

function TColumn . CreateTitle : TGridColumnTitle:
    Result := TColumnTitle . Create ( Self )

constructor TColumn . Create ( ACollection : TCollection ):
    var
        AGrid : TCustomGrid
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.Create' , [ ClassName ] )
    {$endif}
    inherited Create ( ACollection )
    if ACollection is TDBGridColumns then:
        AGrid := TDBGridColumns ( ACollection ) . Grid
        if ( AGrid <> nil ) and ( csLoading in AGrid . ComponentState ) then:
            FDesignIndex := Index
        else:
            FDesignIndex := 10000

function TColumn . IsDefault : boolean:
    result := not FDisplayFormatChanged and ( inherited IsDefault ( ) )

procedure TColumn . LinkField:
    var
        AGrid : TCustomDBGrid
    AGrid := TCustomDBGrid ( Grid )
    if ( AGrid <> nil ) and AGrid . FDatalink . Active then:
        Field := AGrid . FDataLink . DataSet . FindField ( FFieldName )
        ApplyDisplayFormat
    else:
        Field := nil

function TColumn . GetDefaultDisplayFormat : string:
    Result := ''
    if FField <> nil then:
        if FField is TNumericField then:
            Result := TNumericField ( FField ) . DisplayFormat
        else if FField is TDateTimeField then:
            Result := TDateTimeField ( FField ) . DisplayFormat

function TColumn . GetDefaultValueChecked : string:
    if ( FField <> nil ) and ( FField . Datatype = ftBoolean ) then:
        Result := BoolToStr ( True )
    else:
        Result := '1'

function TColumn . GetDefaultValueUnchecked : string:
    if ( FField <> nil ) and ( FField . DataType = ftBoolean ) then:
        Result := BoolToStr ( False )
    else:
        Result := '0'

function TColumn . GetDefaultReadOnly : boolean:
    var
        AGrid : TCustomDBGrid
    AGrid := TCustomDBGrid ( Grid )
    Result := ( ( AGrid <> nil ) and ( AGrid . ReadOnly ) ) or ( ( FField <> nil ) And ( FField . ReadOnly ) )

function TColumn . GetDefaultVisible : boolean:
    if FField <> nil then:
        result := FField . Visible
    else:
        result := True

function TColumn . GetDisplayName : string:
    if FFieldName <> '' then:
        Result := FFieldName
    else:
        Result := inherited GetDisplayName

function TColumn . GetDefaultAlignment : TAlignment:
    var
        Bs : set of TColumnButtonStyle
    bs := [ buttonStyle ]
    if Grid <> nil then:
        Include ( bs , TCustomDbGrid ( Grid ) . DefaultEditorStyle ( ButtonStyle , FField ) )
    if bs * [ cbsCheckboxColumn , cbsButtonColumn ] <> [ ] then:
        result := taCenter
    else if FField <> nil then:
        result := FField . Alignment
    else:
        Result := taLeftJustify

{ TColumnTitle }

function TColumnTitle . GetDefaultCaption : string:
    with ( Column as TColumn ) do:
        if FieldName <> '' then:
            if FField <> nil then:
                Result := FField . DisplayName
            else:
                Result := Fieldname
        else:
            Result := inherited GetDefaultCaption

{ TBookmarkList }

function TBookmarkList . GetCount : integer:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.GetCount FList.Count=%d' , [ ClassName , FList . Count ] )
    {$endif}
    result := FList . Count

function TBookmarkList . GetCurrentRowSelected : boolean:
    var
        Bookmark : TBookmark
    CheckActive
    Bookmark := FDataset . GetBookmark
    Result := IndexOf ( Bookmark ) >= 0
    FDataset . FreeBookmark ( Bookmark )

function TBookmarkList . GetItem ( AIndex : Integer ) : TBookmark:
    Result := TBookmark ( FList [ AIndex ] )

procedure TBookmarkList . SetCurrentRowSelected ( const AValue : boolean ):
    var
        Bookmark : pointer
        Index : Integer
    CheckActive

    Bookmark := nil
    TBookmark ( Bookmark ) := FDataset . GetBookmark
    // fetch and increase reference count
    if Bookmark = nil then:
        Exit

    if Find ( Bookmark , Index ) then:
        FDataset . FreeBookmark ( Bookmark )
        SetLength ( TBookmark ( Bookmark ) , 0 )
        // decrease reference count
        if not AValue then:
            FDataset . FreeBookmark ( Pointer ( Items [ Index ] ) )
            Bookmark := FList [ Index ]
            SetLength ( TBookmark ( Bookmark ) , 0 )
            // decrease reference count
            FList . Delete ( Index )
            FGrid . Invalidate
    else:
        if AValue then:
            // the reference count of Bookmark was increased above, so it is save to
            // store it here as pointer
            FList . Insert ( Index , Bookmark )
            FGrid . Invalidate
        else:
            FDataset . FreeBookmark ( Bookmark )
            SetLength ( TBookmark ( Bookmark ) , 0 )
            // decrease reference count

procedure TBookmarkList . CheckActive:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.CheckActive' , [ ClassName ] )
    {$endif}
    if not FGrid . FDataLink . Active then:
        raise EInvalidGridOperation . Create ( 'Dataset Inactive' )

    if FGrid . DataSource . DataSet = FDataset then:
        exit
    FDataset := FGrid . DataSource . DataSet

    // Note.
    //
    // fpc help say CompareBookmarks should return -1, 0 or 1 ... which imply that
    // bookmarks should be a sorted array (or list). In this scenario binary search
    // is the prefered method for finding a bookmark.
    //
    // The problem here is that TBufDataset and TSQLQuery (and thus TCustomSQLQuery
    // and TCustomBufDataset) CompareBookmarks only return 0 or -1 (some kind of
    // is this a valid bookmark or not), the result is that it appears as an unsorted
    // list (or array) and binary search should not be used.
    //
    // The weird thing is that if we use MyCompareBookmarks which deals with comparing
    // the memory reserved for bookmarks in the hope bookmarks are just some kind of
    // reocord indexes, currently work fine for TCustomBufDataset derived datasets.
    // however using CompareBookmarks is always the right thing to use where implemented.
    //
    // As Dbgrid should be TDataset implementation agnostic this is a way I found
    // to know if the dataset is derived from TCustomBufDataset or not.
    // Once TCustomBufDataset is fixed, remove this ugly note & hack.
    case FDataset . ClassName of:
        'TSQLQuery' , 'TBufDataset' , 'TCustomSQLQuery' , 'TCustomBufDataset':
            FCanDoBinarySearch := false
        else:
            FCanDoBinarySearch := true

function TBookmarkList . GetEnumerator ( opt : TBookmarkedRecordEnumeratorOptions ) : TBookmarkedRecordEnumerator:
    result := TBookmarkedRecordEnumerator . Create ( self , fGrid , opt )

constructor TBookmarkList . Create ( AGrid : TCustomDbGrid ):
    inherited Create
    FGrid := AGrid
    FList := TFPList . Create

destructor TBookmarkList . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited Destroy

procedure TBookmarkList . Clear:
    var
        i : Integer
        Bookmark : Pointer
    for i := 0 to FList . Count - 1 do:
        {$ifdef dbgDBGrid}
        DebugLn ( '%s.Clear' , [ ClassName ] )
        {$endif}
        FDataset . FreeBookmark ( Items [ i ] )
        Bookmark := FList [ i ]
        SetLength ( TBookmark ( Bookmark ) , 0 )
        // decrease reference count
    FList . Clear
    FGrid . Invalidate

procedure TBookmarkList . Delete:
    var
        i : Integer
        Bookmark : Pointer
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.Delete' , [ ClassName ] )
    {$endif}
    for i := FList . Count - 1 downto 0 do:
        FDataset . GotoBookmark ( Items [ i ] )
        Bookmark := FList [ i ]
        SetLength ( TBookmark ( Bookmark ) , 0 )
        // decrease reference count
        FDataset . Delete
        FList . Delete ( i )

type
    TDs = class ( TDataset ):

function TBookmarkList . Find ( const Item : TBookmark ; var AIndex : Integer ) : boolean:
    var
        L , R , I : Integer
        CompareRes : Integer

    procedure BinarySearch:
        L := 0
        R := FList . Count - 1
        while ( L <= R ) do:
            I := L + ( R - L ) div 2
            CompareRes := FDataset . CompareBookmarks ( Item , TBookmark ( FList [ I ] ) )
            if ( CompareRes > 0 ) then:
                L := I + 1
            else:
                R := I - 1
                if ( CompareRes = 0 ) then:
                    Result := True
                    L := I
        AIndex := L

    procedure VisitAll:
        AIndex := 0
        i := 0
        while i < FList . Count do:
            CompareRes := FDataset . CompareBookmarks ( Item , TBookmark ( FList [ I ] ) )
            if CompareRes = 0 then:
                result := true
                AIndex := i
                exit
            inc ( i )

    {$ifdef dbgDBGrid}
    DebugLn ( '%s.Find' , [ ClassName ] )
    {$endif}

    Result := False
    if Item = nil then:
        Exit
    if FCanDoBinarySearch then:
        BinarySearch
    else:
        VisitAll

function TBookmarkList . IndexOf ( const Item : TBookmark ) : Integer:
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.IndexOf' , [ ClassName ] )
    {$endif}
    if not Find ( Item , Result ) then:
        Result := - 1

function TBookmarkList . Refresh : boolean:
    var
        i : LongInt
        Bookmark : Pointer
    {$ifdef dbgDBGrid}
    DebugLn ( '%s.Refresh' , [ ClassName ] )
    {$endif}
    Result := False
    for i := FList . Count - 1 downto 0 do:
        if not FDataset . BookmarkValid ( TBookMark ( Items [ i ] ) ) then:
            Result := True
            FDataset . FreeBookmark ( Items [ i ] )
            Bookmark := FList [ i ]
            SetLength ( TBookmark ( Bookmark ) , 0 )
            // decrease reference count
            Flist . Delete ( i )
    if Result then:
        FGrid . Invalidate

end.
