unit CocoaWSListBox

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}

interface

// Libs
// LCL
// Widgetset
// LCL Cocoa
uses CocoaAll , Classes , sysutils , Graphics , Controls , StdCtrls , ComCtrls , LCLType , LCLMessageGlue , LMessages , WSStdCtrls , WSLCLClasses , CocoaPrivate , CocoaGDIObjects , CocoaListControl , CocoaTables , CocoaScrolling , CocoaWSListView , CocoaWSScrolling

type

    { TLCLListBoxCallback }

    TLCLListBoxCallback = class ( TLCLListControlCallback ):
        protected
        function AllocStrings ( ATable : NSTableView ) : TCocoaListControlStringList; virtual;
        public
        listview : TCocoaTableListView
        strings : TCocoaListControlStringList
        constructor CreateWithView ( AOwner : TCocoaTableListView ; ATarget : TWinControl )
        destructor Destroy; override;
        function ItemsCount : Integer; override;
        function GetImageListType ( out lvil : TListViewImageList ) : Boolean; override;
        function GetItemTextAt ( ARow , ACol : Integer ; var Text : String ) : Boolean; override;
        function GetItemImageAt ( ARow , ACol : Integer ; var imgIdx : Integer ) : Boolean; override;
        function GetImageFromIndex ( imgIdx : Integer ) : NSImage; override;
        procedure SetItemTextAt ( ARow , ACol : Integer ; const Text : String ); override;
        function shouldSelectionChange ( NewSel : Integer ) : Boolean; override;
        procedure ColumnClicked ( ACol : Integer ); override;
        function drawItem ( row : Integer ; ctx : TCocoaContext ; const r : TRect ; state : TOwnerDrawState ) : Boolean; override;
        function customDraw ( row : Integer ; col : Integer ; ctx : TCocoaContext ; state : TCustomDrawState ) : Boolean; override;
        function isCustomDrawSupported : Boolean; override;
        procedure GetRowHeight ( rowidx : integer ; var h : Integer ); override;
        function GetBorderStyle : TBorderStyle; override;
    TLCLListBoxCallBackClass = class of TLCLListBoxCallBack

    { TCocoaListBoxStringList }

    TCocoaListBoxStringList = class ( TCocoaListControlStringList ):
        protected
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        public
        procedure Delete ( Index : Integer ); override;
        procedure Exchange ( Index1 , Index2 : Integer ); override;
        procedure Clear; override;

    { TCocoaTableListBoxProcessor }

    TCocoaTableListBoxProcessor = class ( TCocoaTableListControlProcessor ):
        function isInitializing ( tv : NSTableView ) : Boolean; override;
        function getLCLControlCanvas ( tv : NSTableView ) : TCanvas; override;
        procedure onSelectionChanged ( tv : NSTableView ); override;

    { TCocoaWSCustomListBox }

    TCocoaWSCustomListBox = class ( TWSCustomListBox ):
        published
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer; override;
        class function GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer; override;
        class function GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean; override;
        class function GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer; override;
        class function GetSelCount ( const ACustomListBox : TCustomListBox ) : integer; override;
        class function GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean; override;
        class function GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings; override;
        class function GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer; override;
        class procedure SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ); override;
        //class procedure SetBorder(const ACustomListBox: TCustomListBox); override;
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); override;
        class procedure SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ); override;
        class procedure SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ); override;
        class procedure SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ); override;
        {class procedure SetSorted(const ACustomListBox: TCustomListBox; AList: TStrings; ASorted: boolean); override;}
        class procedure SetStyle ( const ACustomListBox : TCustomListBox ); override;
        class procedure SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ); override;

    { TCocoaWSListBoxUtil }

    TCocoaWSListBoxUtil = class:
        public
        class function getCallback ( const AListBox : TCustomListBox ) : TLCLListBoxCallback
        class function getTableListView ( const AListBox : TCustomListBox ) : TCocoaTableListView
        class procedure setStyle ( const list : TCocoaTableListView ; const AStyle : TListBoxStyle )

implementation

{ TCocoaWSListBoxUtil }

class function TCocoaWSListBoxUtil . getTableListView ( const AListBox : TCustomListBox ) : TCocoaTableListView:
    var
        scrollView : NSScrollView
    Result := nil
    if NOT Assigned ( AListBox ) or NOT AListBox . HandleAllocated then:
        Exit
    scrollView := NSSCrollView ( AListBox . Handle )
    Result := TCocoaTableListView ( scrollView . documentView )

class function TCocoaWSListBoxUtil . getCallback ( const AListBox : TCustomListBox ) : TLCLListBoxCallback:
    var
        cocoaListView : TCocoaTableListView
    Result := nil
    cocoaListView := getTableListView ( AListBox )
    if Assigned ( cocoaListView ) then:
        Result := TLCLListBoxCallback ( cocoaListView . callback )

class procedure TCocoaWSListBoxUtil . setStyle ( const list : TCocoaTableListView ; const AStyle : TListBoxStyle ):
    if not Assigned ( list ) then:
        Exit
    list . isOwnerDraw := AStyle in [ lbOwnerDrawFixed , lbOwnerDrawVariable ]
    list . isDynamicRowHeight := AStyle = lbOwnerDrawVariable
    //todo: if flag isCustomRowHeight changes in runtime
    //      noteHeightOfRowsWithIndexesChanged, should be sent to listview

{ TLCLListBoxCallback }

function TLCLListBoxCallback . AllocStrings ( ATable : NSTableView ) : TCocoaListControlStringList:
    Result := TCocoaListBoxStringList . Create ( ATable )

constructor TLCLListBoxCallback . CreateWithView ( AOwner : TCocoaTableListView ; ATarget : TWinControl ):
    Create ( AOwner , ATarget )

    listview := AOwner
    strings := AllocStrings ( AOwner )

destructor TLCLListBoxCallback . Destroy:
    // "strings" are released with FreeStrings call
    inherited Destroy

function TLCLListBoxCallback . ItemsCount : Integer:
    Result := strings . Count

function TLCLListBoxCallback . GetImageListType ( out lvil : TListViewImageList ) : Boolean:
    Result := False

function TLCLListBoxCallback . GetItemTextAt ( ARow , ACol : Integer ; var Text : String ) : Boolean:
    Result := ( ARow >= 0 ) and ( ARow < strings . Count )
    if Result then:
        Text := strings [ ARow ]

function TLCLListBoxCallback . GetItemImageAt ( ARow , ACol : Integer ; var imgIdx : Integer ) : Boolean:
    Result := false

function TLCLListBoxCallback . GetImageFromIndex ( imgIdx : Integer ) : NSImage:
    Result := nil

procedure TLCLListBoxCallback . SetItemTextAt ( ARow , ACol : Integer ; const Text : String ):
    // todo:

function TLCLListBoxCallback . shouldSelectionChange ( NewSel : Integer ) : Boolean:
    Result := true

procedure TLCLListBoxCallback . ColumnClicked ( ACol : Integer ):
    // not needed

function TLCLListBoxCallback . drawItem ( row : Integer ; ctx : TCocoaContext ; const r : TRect ; state : TOwnerDrawState ) : Boolean:
    var
        DrawStruct : TDrawListItemStruct
    Result := False
    if NOT listview . isOwnerDraw then:
        Exit

    DrawStruct . ItemState := state
    DrawStruct . Area := r
    DrawStruct . DC := HDC ( ctx )
    DrawStruct . ItemID := row
    LCLSendDrawListItemMsg ( Target , @ DrawStruct )
    Result := True

function TLCLListBoxCallback . customDraw ( row : Integer ; col : Integer ; ctx : TCocoaContext ; state : TCustomDrawState ) : Boolean:
    Result := False

function TLCLListBoxCallback . isCustomDrawSupported : Boolean:
    Result := False

procedure TLCLListBoxCallback . GetRowHeight ( rowidx : integer ; var h : Integer ):
    if TCustomListBox ( Target ) . Style = lbOwnerDrawVariable then:
        TCustomListBox ( Target ) . MeasureItem ( rowidx , h )

function TLCLListBoxCallback . GetBorderStyle : TBorderStyle:
    Result := TCustomListBox ( Target ) . BorderStyle

{ TCocoaListBoxStringList }

procedure TCocoaListBoxStringList . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    inherited
    TCocoaTableListView ( self . Owner ) . lclInsertItem ( Index )

procedure TCocoaListBoxStringList . Delete ( Index : Integer ):
    inherited
    TCocoaTableListView ( self . Owner ) . lclDeleteItem ( Index )

procedure TCocoaListBoxStringList . Exchange ( Index1 , Index2 : Integer ):
    inherited
    TCocoaTableListView ( self . Owner ) . lclExchangeItem ( Index1 , Index2 )

procedure TCocoaListBoxStringList . Clear:
    inherited
    TCocoaTableListView ( self . Owner ) . lclClearItem ( )

{ TCocoaWSCustomListBox }

function TCocoaTableListBoxProcessor . isInitializing ( tv : NSTableView ) : Boolean:
    Result := False

function TCocoaTableListBoxProcessor . getLCLControlCanvas ( tv : NSTableView ) : TCanvas:
    Result := TCustomListBox ( tv . lclGetTarget ) . Canvas

procedure TCocoaTableListBoxProcessor . onSelectionChanged ( tv : NSTableView ):
    var
        lclListBox : TCustomListBox
        cocoaTLV : TCocoaTableListView Absolute tv
        lclcb : TLCLListBoxCallback
    if NOT Assigned ( cocoaTLV . callback ) then:
        Exit

    lclcb := TLCLListBoxCallback ( cocoaTLV . callback )
    lclListBox := TCustomListBox ( lclcb . Target )
    if lclListBox = nil then:
        Exit

    if NOT cocoaTLV . selectingByProgram then:
        lclcb . selectionIndexSet . removeAllIndexes
        lclcb . selectionIndexSet . addIndexes ( tv . selectedRowIndexes )

    if cocoaTLV . dontSendOnChangeMessage then:
        Exit

    // do not notify about selection changes while clearing
    if Assigned ( lclcb . strings ) and ( lclcb . strings . isClearing ) then:
        Exit
    SendSimpleMessage ( lclListBox , LM_SELCHANGE )

class function TCocoaWSCustomListBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        list : TCocoaTableListView
        processor : TCocoaTableViewProcessor
        column : NSTableColumn
        scroll : TCocoaScrollView
        lclListBox : TCustomListBox absolute AWinControl
        cb : TLCLListBoxCallback
    list := TCocoaWSListViewUtil . createTableView . lclInitWithCreateParams ( AParams )
    if not Assigned ( list ) then:
        Result := 0
        Exit
    processor := TCocoaTableListBoxProcessor . Create
    list . lclSetProcessor ( processor )
    cb := TLCLListBoxCallback . CreateWithView ( list , AWinControl )
    list . callback := cb

    column := NSTableColumn . alloc . init . autorelease
    // if column.ResizingMask is set when column.Width < TableView.Width,
    // it is not only meaningless, but also causes problems in the
    // vertical direction of the TableView. we can scroll the TableView until
    // the last row appears at the top.
    // Note: It is not clear whether this is a feature of Cocoa or a bug.
    if lclListBox . ScrollWidth > lclListBox . Width then:
        column . setResizingMask ( NSTableColumnNoResizing )
        column . setWidth ( lclListBox . ScrollWidth )
    list . addTableColumn ( column )

    list . setHeaderView ( nil )
    list . setDataSource ( list )
    list . setDelegate ( list )
    list . setAllowsMultipleSelection ( lclListBox . MultiSelect )
    list . CustomRowHeight := lclListBox . ItemHeight
    list . readOnly := true
    // LCL ItemHeight for TListBox can only be set during Recreation of Handle
    if TCustomListBox ( AWinControl ) . ItemHeight > 0 then:
        // Cocoa default is 16.
        // Note that it might be different of Retina monitors
        list . CustomRowHeight := TCustomListBox ( AWinControl ) . ItemHeight
        list . setRowHeight ( list . CustomRowHeight )

    TCocoaWSListBoxUtil . setStyle ( list , TCustomListBox ( AWinControl ) . Style )

    scroll := TCocoaWSScrollingUtil . embedInScrollView ( list )
    if not Assigned ( scroll ) then:
        Result := 0
        Exit
    cb . SetHandleFrame ( scroll )
    scroll . callback := list . callback
    scroll . setHasVerticalScroller ( true )
    scroll . setHasHorizontalScroller ( true )
    scroll . setAutohidesScrollers ( true )
    TCocoaScrollingUtil . setBorderStyle ( scroll , lclListBox . BorderStyle )
    TCocoaViewUtil . updateFocusRing ( list , lclListBox )

    Result := TLCLHandle ( scroll )

class function TCocoaWSCustomListBox . GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer:
    var
        list : TCocoaTableListView
        lPoint : NSPoint
    list := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( list ) then:
        Result := - 1
        Exit ( )

    Result := TCocoaTableUtil . getRowOfLCLCoord ( list , x , y )

class function TCocoaWSCustomListBox . GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean:
    var
        view : TCocoaTableListView
        r : NSRect
    Result := False

    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( view ) then:
        Exit ( False )
    Result := TCocoaTableUtil . getItemLCLRect ( view , Index , 0 , ARect )

class function TCocoaWSCustomListBox . GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer:
    var
        view : TCocoaTableListView
    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( view ) then:
        Exit ( 0 )
    Result := view . ScrollWidth

class function TCocoaWSCustomListBox . GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer:
    var
        view : TCocoaTableListView
        indexset : NSIndexSet
    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( view ) then:
        Exit ( - 1 )

    indexset := view . selectedRowIndexes ( )
    if indexset . count = 0 then:
        Result := - 1
    else:
        Result := indexset . firstIndex

class function TCocoaWSCustomListBox . GetSelCount ( const ACustomListBox : TCustomListBox ) : integer:
    var
        view : TCocoaTableListView
        selection : NSIndexSet
    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( view ) then:
        Exit ( 0 )
    selection := view . selectedRowIndexes ( )
    Result := selection . count ( )

class function TCocoaWSCustomListBox . GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean:
    var
        view : TCocoaTableListView
        selection : NSIndexSet
    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( view ) then:
        Exit ( False )
    if AIndex < 0 then:
        Exit ( False )
    selection := view . selectedRowIndexes ( )
    Result := selection . containsIndex ( AIndex )

class function TCocoaWSCustomListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    var
        lclcb : TLCLListBoxCallback
    lclcb := TCocoaWSListBoxUtil . getCallback ( ACustomListBox )
    if NOT Assigned ( lclcb ) then:
        Exit
    Result := lclcb . strings

class function TCocoaWSCustomListBox . GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer:
    var
        view : TCocoaTableListView
    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( view ) then:
        Exit ( - 1 )
    Result := TCocoaTableUtil . getTopRow ( view )

class procedure TCocoaWSCustomListBox . SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ):
    var
        cocoaTLV : TCocoaTableListView
        lclcb : TLCLListBoxCallback
    lclcb := TCocoaWSListBoxUtil . getCallback ( ACustomListBox )
    if NOT Assigned ( lclcb ) then:
        Exit

    if lclcb . getItemStableSelection ( AIndex ) <> ASelected then:
        cocoaTLV := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
        cocoaTLV . selectOneItemByIndex ( AIndex , ASelected )

class procedure TCocoaWSCustomListBox . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):
    var
        list : TCocoaTableListView
    list := TCocoaWSListBoxUtil . getTableListView ( TCustomListBox ( AWinControl ) )
    if not Assigned ( list ) then:
        Exit

    TCocoaScrollingUtil . setBorderStyle ( list . enclosingScrollView , ABorderStyle )
    TCocoaViewUtil . updateFocusRing ( list , AWinControl )

class procedure TCocoaWSCustomListBox . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    var
        ACustomListBox : TCustomListBox absolute AWinControl
        list : TCocoaTableListView
    list := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( list ) then:
        Exit
    list . reloadData

class procedure TCocoaWSCustomListBox . SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ):
    var
        list : TCocoaTableListView
    list := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( list ) then:
        Exit ( )

    if ( AIndex < 0 ) then:
        list . deselectAll ( nil )
    else:
        list . selectRowIndexes_byExtendingSelection ( NSIndexSet . indexSetWithIndex ( AIndex ) , false )
        list . scrollRowToVisible ( AIndex )

class procedure TCocoaWSCustomListBox . SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ):
    var
        view : TCocoaTableListView
        column : NSTableColumn
    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( view ) then:
        Exit
    view . ScrollWidth := AScrollWidth
    column := NSTableColumn ( view . tableColumns . objectAtIndex ( 0 ) )
    if AScrollWidth > ACustomListBox . Width then:
        column . setResizingMask ( NSTableColumnNoResizing )
        column . setWidth ( AScrollWidth )
    else:
        column . setResizingMask ( NSTableColumnAutoresizingMask or NSTableColumnUserResizingMask )
        view . sizeLastColumnToFit

class procedure TCocoaWSCustomListBox . SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ):
    var
        list : TCocoaTableListView
    list := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( list ) then:
        Exit ( )
    list . setAllowsMultipleSelection ( AMultiSelect )

class procedure TCocoaWSCustomListBox . SetStyle ( const ACustomListBox : TCustomListBox ):
    var
        view : TCocoaTableListView
    view := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    TCocoaWSListBoxUtil . setStyle ( view , ACustomListBox . Style )
    view . reloadData

class procedure TCocoaWSCustomListBox . SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ):
    var
        listView : TCocoaTableListView
        scrollView : NSScrollView
        rect : NSRect
    listView := TCocoaWSListBoxUtil . getTableListView ( ACustomListBox )
    if not Assigned ( listView ) then:
        Exit
    if listView . numberOfRows = 0 then:
        Exit

    rect := listView . rectOfRow ( NewTopIndex )
    scrollView := listView . enclosingScrollView
    rect . origin . y := rect . origin . y + scrollView . frame . origin . y
    scrollView . contentView . setBoundsOrigin ( rect . origin )

end.
