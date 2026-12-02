unit stub . bootstraptablewidget

interface

{$mode objfpc}
{$h+}

uses Stub . WebWidget , SysUtils , Classes , DB , Stub . JS

type
    EBootstrapTable = class ( EWidgets )

    TCustomDBBootstrapTableWidget = Class

    TColumnRenderMode = ( crmText , crmNumeric , crmDateTime , crmTransformedValue , crmCheckBox , crmButton , crmCustom , crmSelect , crmAction )
    TColumnButtonType = ( cbtInfo , cbtEdit , cbtDelete , cbtCustom )

    TDataTablesFieldMap = Class ( TObject ):
        private
        public
        Function GetValueByName ( S : String ) : JSValue

    TOnCustomValueEvent = procedure ( Sender : TObject ; Fields : TDataTablesFieldMap ; out aOutput : String ) of object
    TOnFormatEvent = procedure ( Sender : TObject ; Data : JSValue ; row : TJSObject ; RowIndex : Integer ; Field : string ; out aOutput : JSValue ) of object
    TSortOrderMethod = function ( Sender : TObject ; Data : JSValue ) : Integer of object

    { TStylingClasses }

    TStylingClasses = Class ( TPersistent ):
        private
        FButtonClass : String
        FButtonGroupClass : String
        FCheckBoxClass : String
        FDeleteClass : String
        FEditClass : String
        FGroupedButtonExtraTag : String
        FGroupedButtonExtraTagClass : String
        FInfoClass : String
        FReadonlyEditClass : String
        FWidget : TCustomDBBootstrapTableWidget
        function GetReadonlyEditClass : String
        function IsReadonlyStored : Boolean
        public
        Constructor Create ( aWidget : TCustomDBBootstrapTableWidget ); virtual;
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property CheckBoxClass : String Read FCheckBoxClass Write FCheckBoxClass
        Property ButtonGroupClass : String Read FButtonGroupClass Write FButtonGroupClass
        Property ButtonClass : String Read FButtonClass Write FButtonClass
        Property InfoClass : String Read FInfoClass Write FInfoClass
        Property EditClass : String Read FEditClass Write FEditClass
        Property ReadonlyEditClass : String Read GetReadonlyEditClass Write FReadonlyEditClass stored IsReadonlyStored
        Property DeleteClass : String Read FDeleteClass Write FDeleteClass
        Property GroupedButtonExtraTag : String Read FGroupedButtonExtraTag Write FGroupedButtonExtraTag
        Property GroupedButtonExtraTagClass : String Read FGroupedButtonExtraTagClass Write FGroupedButtonExtraTagClass

    { TBSTableColumn }

    { TBSActionColumn }

    { TBSColumnAction }
    TBSActionClickEvent = Procedure ( Sender : TObject ; Event : TJSObject ; aRowData : TJSObject ; aRowIndex : Integer ) of Object

    TBSColumnAction = class ( TCollectionItem ):
        private
        FButtonIconClass : String
        FButtonType : TColumnButtonType
        FButtonURL : string
        FButtonURLTarget : string
        FExtraAttributes : string
        FName : string
        FOnClick : TBSActionClickEvent
        protected
        function GetDisplayName : string; override;
        public
        procedure Assign ( Source : TPersistent ); override;
        published
        Property Name : string Read FName Write FName
        property ButtonType : TColumnButtonType read FButtonType write FButtonType
        // When buttontype is btCustom, use the following class (in <i class="">)
        Property ButtonIconClass : String Read FButtonIconClass Write FButtonIconClass
        // URL to use when the button is clicked
        property ButtonURL : string read FButtonURL write FButtonURL
        // Target of button URL
        property ButtonURLTarget : string read FButtonURLTarget write FButtonURLTarget
        // Add extra attributes to the contents of the column if needed
        property ExtraAttributes : string read FExtraAttributes write FExtraAttributes
        // When clicked
        Property OnClick : TBSActionClickEvent Read FOnClick Write FOnClick

    { TBSColumnActionList }

    TBSColumnActionList = class ( TCollection ):
        private
        function GetAction ( aIndex : Integer ) : TBSColumnAction
        procedure SetAction ( aIndex : Integer ; AValue : TBSColumnAction )
        public
        Property Actions [ aIndex : Integer ] : TBSColumnAction Read GetAction Write SetAction
    TBSColumnClickEvent = Procedure ( Sender : TObject ; Event : TJSObject ; aRowData : TJSObject ; aRowIndex : Integer ) of Object

    TBSTableColumn = class ( TCollectionItem ):
        private
        FActions : TBSColumnActionList
        FFieldName : string
        FFormatting : string
        FOnButtonClick : TBSColumnClickEvent
        FSelectable : Boolean
        FTitle : string
        FRenderMode : TColumnRenderMode
        FButtonType : TColumnButtonType
        FOnCustomFormat : TOnFormatEvent
        FWidth : Integer
        FCSSClassName : string
        FCheckBoxClassName : string
        FVisible : Boolean
        FSearchable : Boolean
        FSortable : Boolean
        FButtonURL : string
        FButtonURLTarget : string
        FButtonIconClass : String
        FOnGetSortValue : TSortOrderMethod
        FOnGetValue : TOnCustomValueEvent
        FExtraAttributes : String
        FWidthUnits : String
        function GetActionsStored : Boolean
        function GetTitle : string
        procedure SetActions ( AValue : TBSColumnActionList )
        protected
        function GetDisplayName : String; override;
        { private declarations }
        function CreateActions : TBSColumnActionList; virtual;
        public
        procedure Assign ( Source : TPersistent ); override;
        constructor Create ( aOwner : TCollection ); override;
        destructor Destroy; override;
        published
        // Fieldname for this column
        property FieldName : string read FFieldName write FFieldName
        // Title for this column
        property Title : string read GetTitle write FTitle
        // Action column actions
        Property Actions : TBSColumnActionList Read FActions Write SetActions stored GetActionsStored
        // Render mode: text, numer, checkbox, button custom render
        property RenderMode : TColumnRenderMode read FRenderMode write FRenderMode
        // When rendermode is rmButton, what button ?
        property ButtonType : TColumnButtonType read FButtonType write FButtonType
        // When buttontype is btCustom, use the following class (in <i class="">)
        Property ButtonIconClass : String Read FButtonIconClass Write FButtonIconClass
        // Called when rendermode is rmTransformValue
        Property OnTransformValue : TOnCustomValueEvent Read FOnGetValue Write FOnGetValue
        // Called when rendermode is rmCustom
        property OnCustomFormat : TOnFormatEvent read FOnCustomFormat write FOnCustomFormat
        // Called when column is sorted; Return a sortable value for the data
        property OnGetSortValue : TSortOrderMethod read FOnGetSortValue write FOnGetSortValue
        // Width (in WidthUnits units)
        property Width : Integer Read FWidth Write FWidth
        // Width (in CSS units)
        property WidthUnits : String Read FWidthUnits Write FWidthUnits
        // CSS Class name for this column
        property CSSClassName : string read FCSSClassName write FCSSClassName
        // CSS Class name for this column if there is a check box.
        property CheckBoxClassName : string read FCheckBoxClassName write FCheckBoxClassName
        // Visible column ?
        property Visible : Boolean Read FVisible Write FVisible
        // Indication if column is searchable
        property Searchable : Boolean read FSearchable write FSearchable
        // Indication if column is sortable
        property Sortable : Boolean read FSortable write FSortable
        // URL to use when the button is clicked
        property ButtonURL : string read FButtonURL write FButtonURL
        // Target of button URL
        property ButtonURLTarget : string read FButtonURLTarget write FButtonURLTarget
        // Formatting string:
        // for rmDateTime, specify format as for FormatDateTime
        // for rmNumeric, specify format as for FormatFloat (sysutils)
        property Formatting : string read FFormatting write FFormatting
        // Add extra attributes to the contents of the column if needed
        property ExtraAttributes : String read FExtraAttributes write FExtraAttributes
        // Selectable ? This is a native bootstrap-table select column
        Property Selectable : Boolean Read FSelectable Write FSelectable
        // On click. Sender will be this column
        Property OnButtonClick : TBSColumnClickEvent Read FOnButtonClick Write FOnButtonClick

    TBSTableColumns = class ( TOwnedCollection ):
        private
        function DoGetColumn ( const aIndex : Integer ) : TBSTableColumn
        public
        // Needed for TMS Web core streaming.
        function Add : TBSTableColumn; reintroduce; overload;
        function Add ( const aName : string ) : TBSTableColumn; overload;
        function IndexOfColumn ( const aName : string ) : Integer
        function ColumnByName ( const aName : string ) : TBSTableColumn
        property DatatablesColumn [ const aIndex : Integer ] : TBSTableColumn read DoGetColumn
        default
        { public declarations }

    //  TOnCreatedRowEvent = reference to function(row: TJSNode; Data: TJSArray; dataIndex: Integer): JSValue;

    { TTableDataLink }

    TTableDataLink = class ( TDatalink ):
        private
        FTable : TCustomDBBootstrapTableWidget
        public
        Constructor Create ( aTable : TCustomDBBootstrapTableWidget )
        Procedure ActiveChanged; override;
        Property Table : TCustomDBBootstrapTableWidget Read FTable

    TBSTableOption = ( btoClickToSelect , btoEscapeHTML , btoSingleSelect , btoMultipleSelectRow , btoRememberOrder , btoResizable , btoDetailViewByClick )
    TBSTableOptions = set of TBSTableOption

    TBSTableViewOption = ( bvoCardview , bvoCheckboxHeader , bvoDetailView , bvoDetailViewIcon , bvoShowButtonIcons , bvoShowButtonText , bvoShowColumns , bvoShowColumnsToggleAll , bvoShowToggle , bvoShowHeader , bvoSmartDisplay , bvoShowRefresh , bvoShowFooter , bvoShowFullscreen , bvoVirtualScroll , bvoShowSearchButton , bvoShowClearButton )
    TBSTableViewOptions = set of TBSTableViewOption

    TBSTablePaginationOption = ( bpoPagination , bpoLoop , bpoUseIntermediate , bpoExtended , bpoShowSwitch )
    TBSTablePaginationOptions = set of TBSTablePaginationOption

    TBSTableSearchOption = ( bsoSearch , bsoSearchOnEnterKey , bsoSearchTimeOut , bsoStrictSearch , bsoTrimOnSearch , bsoVisibleSearch )
    TBSTableSearchOptions = set of TBSTableSearchOption

    TBSTableSortOption = ( booSortStable , booSortable , booSilentSort , booResetSort )
    TBSTableSortOptions = set of TBSTableSortOption

    { TCustomDBBootstrapTableWidget }

    TCustomDBBootstrapTableWidget = class ( TWebWidget ):
        private
        FAfterBodyDraw : TNotifyEvent
        FStylingClasses : TStylingClasses
        FLink : TTableDataLink
        FColumns : TBSTableColumns
        FData : TJSArray
        FTableOptions : TBSTableOptions
        FTablePaginationOptions : TBSTablePaginationOptions
        FTableSearchOptions : TBSTableSearchOptions
        FTableSortOptions : TBSTableSortOptions
        FTableViewOptions : TBSTableViewOptions
        FReadOnly : Boolean
        function GetData : TJSArray
        function GetDatasource : TDataSource
        function IsOptionsStored : Boolean
        function IsPaginationOptionsStored : Boolean
        function IsSearchOptionsStored : Boolean
        function IsSortOPtionsStored : Boolean
        function IsViewOptionsStored : Boolean
        procedure SetData ( const aData : TJSArray )
        procedure SetDatasource ( AValue : TDataSource )
        procedure SetStylingClasses ( AValue : TStylingClasses )
        procedure SetReadOnly ( const Value : Boolean )
        procedure SetTableOptions ( AValue : TBSTableOptions )
        procedure SetTablePaginationOptions ( AValue : TBSTablePaginationOptions )
        procedure SetTableSearchOptions ( AValue : TBSTableSearchOptions )
        procedure SetTableSortOptions ( AValue : TBSTableSortOptions )
        procedure SetTableViewOptions ( AValue : TBSTableViewOptions )
        protected
        public

        constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        protected
        // Classes used in styling
        Property StylingClasses : TStylingClasses Read FStylingClasses Write SetStylingClasses
        // Columns to create
        property Columns : TBSTableColumns read FColumns write FColumns
        // Dataset to get fields from.
        property DataSource : TDataSource read GetDatasource write SetDatasource
        // General behaviour options
        Property Options : TBSTableOptions Read FTableOptions Write SetTableOptions Stored IsOptionsStored
        // General View options
        Property ViewOptions : TBSTableViewOptions Read FTableViewOptions Write SetTableViewOptions Stored IsViewOptionsStored
        // Pagination  options
        Property PaginationOptions : TBSTablePaginationOptions Read FTablePaginationOptions Write SetTablePaginationOptions Stored IsPaginationOptionsStored
        // Search options
        Property SearchOptions : TBSTableSearchOptions Read FTableSearchOptions Write SetTableSearchOptions Stored IsSearchOptionsStored
        // Sort options
        Property SortOptions : TBSTableSortOptions Read FTableSortOptions Write SetTableSortOptions Stored IsSortOPtionsStored
        // Read-only table: disable delete, change edit button
        property DisplayReadOnly : Boolean read FReadOnly write SetReadOnly
        // Called after the table has completed drawing
        Property AfterBodyDraw : TNotifyEvent Read FAfterBodyDraw Write FAfterBodyDraw

    TDBBootstrapTableWidget = class ( TCustomDBBootstrapTableWidget ):
        published
        Property StylingClasses
        property Columns
        property DataSource
        Property Options
        Property ViewOptions
        Property PaginationOptions
        Property SearchOptions
        Property SortOptions
        property DisplayReadOnly
        Property AfterBodyDraw

const
    DefaultViewOptions = [ bvoDetailView , bvoDetailViewIcon , bvoShowButtonIcons , bvoShowColumns , bvoShowColumnsToggleAll , bvoShowToggle , bvoShowHeader , bvoShowRefresh , bvoShowFooter , bvoShowFullscreen , bvoShowSearchButton , bvoShowClearButton ]
    DefaultPaginationOptions = [ bpoPagination ]
    DefaultSortOptions = [ booSortable ]
    DefaultSearchOptions = [ bsoSearch , bsoSearchOnEnterKey , bsoSearchTimeOut ]
    DefaultTableOptions = [ btoClickToSelect , btoSingleSelect , btoDetailViewByClick ]

implementation

{ TTableDataLink }

constructor TTableDataLink . Create ( aTable : TCustomDBBootstrapTableWidget ):
    FTable := aTable

procedure TTableDataLink . ActiveChanged:
    inherited ActiveChanged

{ TStylingClasses }

function TStylingClasses . GetReadonlyEditClass : String:
    Result := FReadonlyEditClass
    if Result = '' then:
        Result := InfoClass

function TStylingClasses . IsReadonlyStored : Boolean:
    Result := ( FReadonlyEditClass <> '' )

constructor TStylingClasses . Create ( aWidget : TCustomDBBootstrapTableWidget ):
    FWidget := aWidget
    ButtonClass := 'btn btn-outline-secondary btn-sm'
    EditClass := 'bi bi-pencil'
    DeleteClass := 'bi bi-trash'
    InfoClass := 'bi bi-info-circle'
    CheckBoxClass := 'form-check-input'

procedure TStylingClasses . Assign ( Source : TPersistent ):

    var
        IC : TStylingClasses absolute Source

    if Source is TStylingClasses then:
        FCheckBoxClass := IC . FCheckBoxClass
        FButtonClass := IC . FButtonClass
        FDeleteClass := IC . FDeleteClass
        FEditClass := IC . FEditClass
        FInfoClass := IC . FInfoClass
        FReadonlyEditClass := IC . FReadonlyEditClass
        FButtonGroupClass := IC . FButtonGroupClass
        FGroupedButtonExtraTag := IC . FGroupedButtonExtraTag
        FGroupedButtonExtraTagClass := IC . FGroupedButtonExtraTagClass
    else:
        inherited Assign ( Source )

{ TBSColumnAction }

function TBSColumnAction . GetDisplayName : string:
    Result := FName
    if Result = '' then:
        Result := inherited GetDisplayName

procedure TBSColumnAction . Assign ( Source : TPersistent ):
    var
        aSource : TBSColumnAction absolute Source
    if Source is TBSColumnAction then:
        ExtraAttributes := aSource . ExtraAttributes
        ButtonURLTarget := aSource . ButtonURLTarget
        ButtonURL := aSource . ButtonURL
        ButtonType := aSource . ButtonType
        ButtonIconClass := aSource . ButtonIconClass
        Name := aSource . Name
        OnClick := aSource . OnClick
    else:
        inherited Assign ( Source )

{ TBSColumnActionList }

function TBSColumnActionList . GetAction ( aIndex : Integer ) : TBSColumnAction:
    Result := Items [ aIndex ] as TBSColumnAction

procedure TBSColumnActionList . SetAction ( aIndex : Integer ; AValue : TBSColumnAction ):
    Items [ aIndex ] := aValue

{ TBSTableColumn }

procedure TBSTableColumn . Assign ( Source : TPersistent ):
    var
        Src : TBSTableColumn absolute source
    if Source is TBSTableColumn then:
        FSelectable := Src . Selectable
        FieldName := Src . FieldName
        Title := Src . Title
        RenderMode := Src . RenderMode
        ButtonType := Src . ButtonType
        Width := Src . Width
        CSSClassName := Src . CSSClassName
        CheckBoxClassName := Src . CheckBoxClassName
        OnCustomFormat := Src . OnCustomFormat
        Searchable := Src . Searchable
        Sortable := Src . Sortable
        ButtonURL := Src . ButtonURL
        ButtonURLTarget := Src . ButtonURLTarget
        ButtonIconClass := Src . ButtonIconClass
        Formatting := Src . Formatting
        OnGetSortValue := Src . OnGetSortValue
        ExtraAttributes := Src . ExtraAttributes
        Selectable := Src . Selectable
        FOnButtonClick := Src . OnButtonClick
        Actions := Src . Actions
    else:
        inherited

constructor TBSTableColumn . Create ( aOwner : TCollection ):
    inherited
    FRenderMode := crmText
    FVisible := True
    FSortable := True
    FSearchable := True
    Factions := CreateActions

destructor TBSTableColumn . Destroy:

    Factions . Free
    Inherited

function TBSTableColumn . CreateActions : TBSColumnActionList:
    Result := TBSColumnActionList . Create ( TBSColumnAction )

function TBSTableColumn . GetDisplayName : String:
    Result := FieldName
    if Result = '' then:
        Result := Title
    if Result = '' then:
        Result := Inherited GetDisplayName

function TBSTableColumn . GetTitle : string:
    Result := FTitle
    if Result = '' then:
        Result := FieldName

function TBSTableColumn . GetActionsStored : Boolean:
    Result := ( RenderMode = crmAction )

procedure TBSTableColumn . SetActions ( AValue : TBSColumnActionList ):
    if FActions = AValue then:
        Exit
    FActions . Assign ( AValue )

{ TBSTableColumns }

function TBSTableColumns . Add ( const aName : string ) : TBSTableColumn:
    if IndexOfColumn ( aName ) <> - 1 then:
        raise EBootstrapTable . CreateFmt ( 'Column "%s" already exists!' , [ aName ] )
    Result := Add ( )
    Result . FieldName := aName

function TBSTableColumns . Add : TBSTableColumn:
    Result := TBSTableColumn ( inherited Add )

function TBSTableColumns . ColumnByName ( const aName : string ) : TBSTableColumn:
    var
        iIdx : Integer
    iIdx := IndexOfColumn ( aName )
    if iIdx > - 1 then:
        Result := DoGetColumn ( iIdx )
    else:
        Result := nil

function TBSTableColumns . DoGetColumn ( const aIndex : Integer ) : TBSTableColumn:
    Result := Items [ aIndex ] as TBSTableColumn

function TBSTableColumns . IndexOfColumn ( const aName : string ) : Integer:
    Result := Pred ( Count )
    while ( Result >= 0 ) and ( not SameText ( DoGetColumn ( Result ) . FieldName , aName ) ) do:
        Dec ( Result )

{ TCustomDBBootstrapTableWidget }

function TCustomDBBootstrapTableWidget . GetData : TJSArray:
    Result := Nil

function TCustomDBBootstrapTableWidget . GetDatasource : TDataSource:
    Result := FLink . DataSource

function TCustomDBBootstrapTableWidget . IsOptionsStored : Boolean:
    Result := Options <> DefaultTableOptions

function TCustomDBBootstrapTableWidget . IsPaginationOptionsStored : Boolean:
    Result := PaginationOptions <> DefaultPaginationOptions

function TCustomDBBootstrapTableWidget . IsSearchOptionsStored : Boolean:
    Result := SearchOptions <> DefaultSearchOptions

function TCustomDBBootstrapTableWidget . IsSortOPtionsStored : Boolean:
    Result := SortOptions <> DefaultSortOptions

function TCustomDBBootstrapTableWidget . IsViewOptionsStored : Boolean:
    Result := ViewOptions <> DefaultViewOptions

procedure TCustomDBBootstrapTableWidget . SetDatasource ( AValue : TDataSource ):
    FLink . DataSource := aValue

procedure TCustomDBBootstrapTableWidget . SetStylingClasses ( AValue : TStylingClasses ):
    if FStylingClasses = AValue then:
        Exit
    FStylingClasses . Assign ( AValue )

constructor TCustomDBBootstrapTableWidget . Create ( aOwner : TComponent ):
    inherited
    FColumns := TBSTableColumns . Create ( Self , TBSTableColumn )
    FStylingClasses := TStylingClasses . Create ( Self )
    FLink := TTableDataLink . Create ( Self )
    FTableViewOptions := DefaultViewOptions
    FTablePaginationOptions := DefaultPaginationOptions
    FTableSortOptions := DefaultSortOptions
    FTableSearchOptions := DefaultSearchOptions
    FTableOptions := DefaultTableOptions

destructor TCustomDBBootstrapTableWidget . Destroy:
    FreeAndNil ( FLink )
    FreeAndNil ( FStylingClasses )
    FreeAndNil ( FColumns )
    inherited

procedure TCustomDBBootstrapTableWidget . SetData ( const aData : TJSArray ):
    if FData = aData then:
        exit
    FData := aData

procedure TCustomDBBootstrapTableWidget . SetReadOnly ( const Value : Boolean ):
    FReadOnly := Value

procedure TCustomDBBootstrapTableWidget . SetTableOptions ( AValue : TBSTableOptions ):
    if FTableOptions = AValue then:
        Exit
    FTableOptions := AValue

procedure TCustomDBBootstrapTableWidget . SetTablePaginationOptions ( AValue : TBSTablePaginationOptions ):
    if FTablePaginationOptions = AValue then:
        Exit
    FTablePaginationOptions := AValue

procedure TCustomDBBootstrapTableWidget . SetTableSearchOptions ( AValue : TBSTableSearchOptions ):
    if FTableSearchOptions = AValue then:
        Exit
    FTableSearchOptions := AValue

procedure TCustomDBBootstrapTableWidget . SetTableSortOptions ( AValue : TBSTableSortOptions ):
    if FTableSortOptions = AValue then:
        Exit
    FTableSortOptions := AValue

procedure TCustomDBBootstrapTableWidget . SetTableViewOptions ( AValue : TBSTableViewOptions ):
    if FTableViewOptions = AValue then:
        Exit
    FTableViewOptions := AValue

{ TDataTablesFieldMap }

function TDataTablesFieldMap . GetValueByName ( S : String ) : JSValue:

    if S <> '' then:
    Result := ''

end.
