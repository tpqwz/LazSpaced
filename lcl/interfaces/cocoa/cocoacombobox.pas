unit CocoaComboBox

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Types , Classes , SysUtils , LCLType , Graphics , Controls , StdCtrls , MacOSAll , CocoaAll , CocoaPrivate , CocoaGDIObjects , CocoaConfig , CocoaUtils

type
    TCocoaComboBox = objcclass
    TCocoaReadOnlyComboBox = objcclass

    { TCocoaComboBoxList }

    TCocoaComboBoxList = class ( TStringList )

    { TCocoaEditComboBoxList }

    TCocoaEditComboBoxList = class ( TCocoaComboBoxList ):
        protected
        FOwner : TCocoaComboBox
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        procedure Changed; override;
        public
        // Pass only 1 owner and nil for the other ones
        constructor Create ( AOwner : TCocoaComboBox )

    { IComboboxCallBack }

    IComboboxCallBack = interface ( ICommonCallBack ):
        procedure ComboBoxWillPopUp
        procedure ComboBoxWillDismiss
        procedure ComboBoxSelectionDidChange
        procedure ComboBoxSelectionIsChanging
        procedure ComboBoxResetTextIfNecessary ( ANewText : String )

        procedure GetRowHeight ( rowidx : integer ; var h : Integer )
        procedure ComboBoxDrawItem ( itemIndex : Integer ; ctx : TCocoaContext ; const r : TRect ; isSelected : Boolean ; backgroundPainted : Boolean )

    { TCocoaComboBoxItemCell }

    // represents an item in the combobox dropdown
    // it should be able to call "draw" callback

    TCocoaComboBoxItemCell = objcclass ( NSTextFieldCell ):
        procedure drawWithFrame_inView ( cellFrame : NSRect ; controlView_ : NSView ); override;

    { TCocoaComboBoxCell }

    // represents combobox itself. All functionality is implemented
    // in NSComboBoxCell. The cell is also acting as a delegate
    // for NSTextView, that's used in popup drop-down window.
    // Apple is deprecating "cells" so NSComboBox implementation
    // will change in future and it must be expected that NSComboBoxCell
    // would not be used in future.

    //function tableView_objectValueForTableColumn_row(tableView: NSTableView; tableColumn: NSTableColumn; row: NSInteger): id; message 'tableView:objectValueForTableColumn:row:';
    TCocoaComboBoxCell = objcclass ( NSComboBoxCell ):
        //function tableView_sizeToFitWidthOfColumn(tableView: NSTableView; column: NSInteger): CGFloat; message 'tableView:sizeToFitWidthOfColumn:';
        //procedure tableView_willDisplayCell_forTableColumn_row(tableView: NSTableView; cell: id; tableColumn: NSTableColumn; row: NSInteger); message 'tableView:willDisplayCell:forTableColumn:row:';
        //function tableView_heightOfRow(tableView: NSTableView; row: NSInteger): CGFloat; message 'tableView:heightOfRow:';
        function tableView_dataCellForTableColumn_row ( tableView : NSTableView ; tableColumn : NSTableColumn ; row : NSInteger ) : NSCell; message 'tableView:dataCellForTableColumn:row:';

    { TCocoaComboBox }

    TCocoaComboBox = objcclass ( NSComboBox , NSComboBoxDataSourceProtocol , NSComboBoxDelegateProtocol ):
        private
        userSel : boolean
        public
        callback : IComboboxCallBack
        list : TCocoaComboBoxList
        resultNS : NSString
        //use to return values to combo
        isDown : Boolean
        function acceptsFirstResponder : LCLObjCBoolean; override;
        // NSComboBoxDataSourceProtocol
        procedure textDidChange ( notification : NSNotification ); override;
        function comboBox_objectValueForItemAtIndex_ ( combo : TCocoaComboBox ; row : NSInteger ) : id; message 'comboBox:objectValueForItemAtIndex:';
        function comboBox_indexOfItemWithStringValue ( aComboBox : NSComboBox ; string_ : NSString ) : NSUInteger; message 'comboBox:indexOfItemWithStringValue:';
        //
        function numberOfItemsInComboBox ( combo : TCocoaComboBox ) : NSInteger; message 'numberOfItemsInComboBox:';
        procedure dealloc; override;
        function lclGetCallback : ICommonCallback; override;
        // NSComboBoxDelegateProtocol
        procedure lclClearCallback; override;
        procedure comboBoxWillPopUp ( notification : NSNotification ); message 'comboBoxWillPopUp:';
        procedure comboBoxWillDismiss ( notification : NSNotification ); message 'comboBoxWillDismiss:';
        procedure comboBoxSelectionDidChange ( notification : NSNotification ); message 'comboBoxSelectionDidChange:';
        //
        procedure comboBoxSelectionIsChanging ( notification : NSNotification ); message 'comboBoxSelectionIsChanging:';
        procedure setStringValue ( avalue : NSString ); override;
        // mouse
        function lclGetFrameToLayoutDelta : TRect; override;
        function acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean; override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure rightMouseDragged ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure otherMouseDragged ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;

    { TCocoaReadOnlyView }

    TCocoaReadOnlyView = objcclass ( NSView ):
        private
        itemIndex : Integer
        combobox : TCocoaReadOnlyComboBox
        public
        procedure drawRect ( dirtyRect : NSRect ); override;
        procedure mouseUp ( event : NSEvent ); override;

    { TCocoaReadOnlyComboBoxList }

    TCocoaReadOnlyComboBoxList = class ( TCocoaComboBoxList ):
        private
        FId : Integer
        protected
        FOwner : TCocoaReadOnlyComboBox
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure UpdateItemSize
        public
        // Pass only 1 owner and nil for the other ones
        constructor Create ( AOwner : TCocoaReadOnlyComboBox )
        procedure Delete ( Index : Integer ); override;
        procedure Clear; override;

    { TCocoaReadOnlyComboBoxMenuDelegate }

    TCocoaReadOnlyComboBoxMenuDelegate = objcclass ( NSObject , NSMenuDelegateProtocol ):
        private
        _lastHightlightItem : NSMenuItem
        _comboBox : NSPopUpButton
        procedure menu_willHighlightItem ( menu : NSMenu ; item : NSMenuItem )
        procedure menuDidClose ( menu : NSMenu )

    { TCocoaReadOnlyComboBox }

    TCocoaReadOnlyComboBox = objcclass ( NSPopUpButton ):
        private
        _menuDelegate : TCocoaReadOnlyComboBoxMenuDelegate
        _textColorAttribs : NSDictionary
        _defaultItemHeight : Integer
        public
        //Owner: TCustomComboBox;
        callback : IComboboxCallBack
        list : TCocoaComboBoxList
        resultNS : NSString
        //use to return values to combo
        lastSelectedItemIndex : Integer
        // -1 means invalid or none selected

        isOwnerDrawn : Boolean
        isOwnerMeasure : Boolean
        isComboBoxEx : Boolean

        function initWithFrame ( frameRect : NSRect ) : id; override;
        procedure setFrameSize ( newSize : NSSize ); override;
        procedure dealloc; override;
        function lclGetItemHeight ( row : Integer ) : Integer; message 'lclGetItemHeight:';
        function lclGetDefaultItemHeight : Integer; message 'lclGetDefaultItemHeight';
        procedure lclSetDefaultItemHeight ( itemHeight : Integer ); message 'lclSetItemHeight:';
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclGetFrameToLayoutDelta : TRect; override;
        procedure comboboxAction ( sender : id ); message 'comboboxAction:';
        // drawing
        function stringValue : NSString; override;
        procedure drawRect ( dirtyRect : NSRect ); override;
        procedure setTextColor ( newValue : NSColor ); message 'setTextColor:';
        // mouse
        function colorTitle ( ATitle : NSString ) : NSAttributedString; message 'colorTitle:';
        function acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean; override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure rightMouseDragged ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure otherMouseDragged ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;

    { TCocoaComboBoxUtil }

    TCocoaComboBoxUtil = class:
        public
        class function isReadOnly ( AStyle : TComboBoxStyle ) : Boolean; overload; inline;
        class function isReadOnly ( cmb : TCustomComboBox ) : Boolean; overload; inline;
        class function isOwnerDrawn ( AStyle : TComboBoxStyle ) : Boolean; inline;
        class function isVariable ( AStyle : TComboBoxStyle ) : Boolean; inline;
        class function getCurrentIndex ( const ACustomComboBox : TCustomComboBox ) : integer; overload;
        class function getCurrentIndex ( const AObject : TObject ) : integer; overload;
        class function getAutoComplete ( const AObject : TObject ) : boolean

implementation

{ TCocoaComboBoxUtil }

class function TCocoaComboBoxUtil . isReadOnly ( AStyle : TComboBoxStyle ) : Boolean:
    Result := not AStyle . HasEditBox

class function TCocoaComboBoxUtil . isReadOnly ( cmb : TCustomComboBox ) : Boolean:
    Result := Assigned ( cmb ) and ( isReadOnly ( cmb . Style ) )

class function TCocoaComboBoxUtil . isOwnerDrawn ( AStyle : TComboBoxStyle ) : Boolean:
    Result := AStyle . IsOwnerDrawn

class function TCocoaComboBoxUtil . isVariable ( AStyle : TComboBoxStyle ) : Boolean:
    Result := AStyle . IsVariable

class function TCocoaComboBoxUtil . getCurrentIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        idx : NSInteger
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Result := - 1
        Exit

    if isReadOnly ( ACustomComboBox . Style ) then:
        idx := TCocoaReadOnlyComboBox ( ACustomComboBox . Handle ) . indexOfSelectedItem
    else:
        idx := ACustomComboBox . MatchListItem ( ACustomComboBox . Text )
    if idx = NSNotFound then:
        Result := - 1
    else:
        Result := Integer ( idx )

class function TCocoaComboBoxUtil . getCurrentIndex ( const AObject : TObject ) : integer:
    if AObject is TCustomComboBox then:
        Result := getCurrentIndex ( TCustomComboBox ( AObject ) )
    else:
        Result := - 1

class function TCocoaComboBoxUtil . getAutoComplete ( const AObject : TObject ) : boolean:
    if AObject is TCustomComboBox then:
        Result := TCustomComboBox ( AObject ) . AutoComplete
    else:
        Result := false

{ TCocoaReadOnlyComboBoxList }

procedure TCocoaReadOnlyComboBoxList . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    var
        astr : NSString
        mn : NSMenuItem
        menuItem : TCocoaReadOnlyView
    inherited InsertItem ( Index , S , O )

    // Adding an item with its final name will cause it to be deleted,
    // so we need to first add all items with unique names, and then
    // rename all of them, see bug 30847
    astr := nsstr ( '@@@add' )
    if Index >= FOwner . numberOfItems then:
        FOwner . addItemWithTitle ( astr )
        Index := FOwner . numberOfItems - 1
    else:
        FOwner . insertItemWithTitle_atIndex ( astr , Index )

    // ItemIndex may be changed in addItemWithTitle() / insertItemWithTitle_atIndex()
    // keep compatibility with LCL by resetting ItemIndex
    FOwner . selectItemAtIndex ( FOwner . lastSelectedItemIndex )

    mn := FOwner . itemAtIndex ( Index )
    if not Assigned ( mn ) then:
        Exit

    // for TComboBoxEx, the parameter S passed in is always emtpy,
    // and NSPopUpButton always automatically sets the itemIndex according to
    // the title, so a unique title needs to be set.
    if not FOwner . isComboBoxEx then:
        astr := NSStringUtf8 ( S )
    else:
        astr := NSStringUtf8 ( FId . ToString )
        inc ( FId )
    mn . setTitle ( astr )
    mn . setAttributedTitle ( FOwner . colorTitle ( astr ) )
    astr . release

    if FOwner . isOwnerDrawn then:
        menuItem := TCocoaReadOnlyView . alloc . initWithFrame ( NSMakeRect ( 0 , 0 , FOwner . frame . size . width , FOwner . lclGetItemHeight ( index ) ) )
        menuItem . itemIndex := Index
        menuItem . combobox := FOwner
        mn . setView ( menuItem )
        menuItem . release

procedure TCocoaReadOnlyComboBoxList . Put ( Index : Integer ; const S : string ):
    var
        astr : NSString
        mn : NSMenuItem
    inherited Put ( Index , S )

    if ( Index < 0 ) or ( Index >= FOwner . numberOfItems ) then:
        Exit

    // ComboBoxEx renders via owner-drawn TCocoaReadOnlyView, and the NSMenuItem
    // title is a synthetic unique placeholder (see InsertItem). Don't touch it.
    if FOwner . isComboBoxEx then:
        Exit

    mn := FOwner . itemAtIndex ( Index )
    if not Assigned ( mn ) then:
        Exit

    // Update both title and attributedTitle. attributedTitle is set in InsertItem
    // (since the colorTitle change in 2024) and wins over title when displayed,
    // so updating only one of them leaves the dropdown showing stale text -- which
    // is the original symptom #41800 reported.
    astr := NSStringUtf8 ( S )
    mn . setTitle ( astr )
    mn . setAttributedTitle ( FOwner . colorTitle ( astr ) )
    astr . release

procedure TCocoaReadOnlyComboBoxList . UpdateItemSize:
    var
        menuItem : NSMenuItem
        itemView : TCocoaReadOnlyView
        size : NSSize
    size . width := FOwner . frame . size . width
    for menuItem in FOwner . menu . itemArray do:
        itemView := TCocoaReadOnlyView ( menuItem . view )
        size . height := itemView . frame . size . height
        itemView . setFrameSize ( size )

constructor TCocoaReadOnlyComboBoxList . Create ( AOwner : TCocoaReadOnlyComboBox ):
    inherited Create
    FOwner := AOwner

procedure TCocoaReadOnlyComboBoxList . Delete ( Index : Integer ):
    inherited Delete ( Index )
    if ( Index >= 0 ) and ( Index < FOwner . numberOfItems ) then:
        FOwner . removeItemAtIndex ( Index )

procedure TCocoaReadOnlyComboBoxList . Clear:
    inherited Clear
    FOwner . removeAllItems

{ TCocoaReadOnlyView }

procedure TCocoaReadOnlyView . drawRect ( dirtyRect : NSRect ):
    var
        ctx : TCocoaContext
        ctxRect : TRect
        isHighlighted : Boolean
    inherited drawRect ( dirtyRect )

    if not Assigned ( combobox ) then:
        Exit

    isHighlighted := self . combobox . itemAtIndex ( itemIndex ) . isHighlighted

    ctx := TCocoaContext . Create ( NSGraphicsContext . currentContext )
    try:
        ctxRect := TCocoaTypeUtil . toRect ( bounds )
        ctx . InitDraw ( ctxRect . Width , ctxRect . Height )
        combobox . callback . ComboBoxDrawItem ( itemIndex , ctx , ctxRect , isHighlighted , false )
    finally:
        ctx . Free

procedure TCocoaReadOnlyView . mouseUp ( event : NSEvent ):
    inherited mouseUp ( event )
    if Assigned ( combobox ) then:
        combobox . selectItemAtIndex ( itemIndex )
        combobox . menu . cancelTracking

{ TCocoaComboBoxItemCell }

procedure TCocoaComboBoxItemCell . drawWithFrame_inView ( cellFrame : NSRect ; controlView_ : NSView ):
    inherited drawWithFrame_inView ( cellFrame , controlView_ )

function TCocoaComboBoxCell . tableView_dataCellForTableColumn_row ( tableView : NSTableView ; tableColumn : NSTableColumn ; row : NSInteger ) : NSCell:
    Result := TCocoaComboBoxItemCell . alloc . initTextCell ( NSString . string_ )

{
procedure TCocoaComboBoxCell.tableView_willDisplayCell_forTableColumn_row(
  tableView: NSTableView; cell: id; tableColumn: NSTableColumn; row: NSInteger);
var
  sz : NSSize;
  pr : NSView;
  frm : NSRect;
begin
  writeln('will display ', row);
  if row = 0 then
  begin
    sz := tableView.frame.size;
    sz.width := 300;
    tableView.setFrameSize(sz);
    pr := tableView;
    while Assigned(pr) do begin
      writeln(pr.lclClassname);
      pr := pr.superview;
    end;
    writeln('at 10: ', tableView.window.lclClassName);
    writeln('max size = ', tableView.window.maxSize.width:0:0);
    writeln('min size = ', tableView.window.minSize.width:0:0);
    frm := tableView.window.frame;
    writeln('    size = ', frm.size.width:0:0);
    frm := NSView(tableView.window.contentView).frame;
    writeln('clt size = ', frm.size.width:0:0);
    frm.size.width := 96 * 2; //frm.size.width * 2;
    tableView.window.setContentSize(frm.size);
    writeln('clt size = ', frm.size.width:0:0);
  end;
end;
}

{function TCocoaComboBoxCell.tableView_heightOfRow(tableView: NSTableView;
  row: NSInteger): CGFloat;
begin
  writeln('height of row ', row);
  Result := 32;
end;}

{ TCocoaEditComboBoxList }

procedure TCocoaEditComboBoxList . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    inherited InsertItem ( Index , S , O )
    FOwner . noteNumberOfItemsChanged

procedure TCocoaEditComboBoxList . Changed:
    inherited Changed
    FOwner . reloadData

constructor TCocoaEditComboBoxList . Create ( AOwner : TCocoaComboBox ):
    inherited Create
    FOwner := AOwner

{ TCocoaComboBox }

procedure TCocoaComboBox . setStringValue ( avalue : NSString ):
    var
        ch : Boolean
        s : NSString
    s := stringValue
    ch := ( Assigned ( s ) and Assigned ( avalue ) and ( s . compare ( avalue ) <> NSOrderedSame ) )

    inherited setStringValue ( avalue )

    if ch and userSel then:
        TCocoaLCLMessageUtil . SendOnChange ( self )

function TCocoaComboBox . lclGetFrameToLayoutDelta : TRect:
    // todo: on 10.7 or later there's a special API for that!
    // The data is received from 10.6 Interface Builder
    case NSCell ( Self . Cell ) . controlSize of:
        NSSmallControlSize:
            Result . Left := 0
            Result . Top := 1
            Result . Right := - 3
            Result . Bottom := - 4
        NSMiniControlSize:
            Result . Left := 0
            Result . Top := 1
            Result . Right := - 2
            Result . Bottom := - 4
        else:
            // NSRegularControlSize
            Result . Left := 0
            Result . Top := 2
            Result . Right := - 3
            Result . Bottom := - 4

function TCocoaComboBox . acceptsFirstResponder : LCLObjCBoolean:
    Result := TCocoaViewUtil . canLCLFocus ( Self )

procedure TCocoaComboBox . textDidChange ( notification : NSNotification ):
    inherited textDidChange ( notification )
    TCocoaLCLMessageUtil . SendOnChange ( self )

function TCocoaComboBox . comboBox_objectValueForItemAtIndex_ ( combo : TCocoaComboBox ; row : NSInteger ) : id:
    var
        ns : NSString
    if not Assigned ( list ) or ( row < 0 ) or ( row >= list . Count ) then:
        Result := nil
    else:
        ns := NSStringUtf8 ( list [ row ] )
        Result := ns
        ns . autorelease

function TCocoaComboBox . comboBox_indexOfItemWithStringValue ( aComboBox : NSComboBox ; string_ : NSString ) : NSUInteger:
    var
        idx : integer
        lclString : String
        lclCmb : TObject
        cb : IComboboxCallBack
    idx := indexOfSelectedItem
    lclString := string_ . UTF8String
    lclCmb := lclGetTarget
    if ( idx >= 0 ) and ( idx < list . Count ) and ( list [ idx ] = lclString ) then:
        // this is used for the case of the same items in the combobox
        Result := idx
    else:
        idx := TCocoaComboBoxUtil . getCurrentIndex ( lclCmb )
        if idx < 0 then:
            Result := NSNotFound
        else:
            // ComboBox.Text will be set to the List Item value after comboBox_indexOfItemWithStringValue()
            // so if cbactRetainPrefixCase set, ComboBox.Text should be reset Async
            cb := IComboboxCallBack ( lclGetCallback )
            if Assigned ( cb ) then:
                cb . ComboBoxResetTextIfNecessary ( lclString )
            Result := idx

function TCocoaComboBox . numberOfItemsInComboBox ( combo : TCocoaComboBox ) : NSInteger:
    if not Assigned ( list ) then:
        Result := 0
    else:
        Result := list . Count

procedure TCocoaComboBox . dealloc:
    FreeAndNil ( list )
    if Assigned ( resultNS ) then:
        resultNS . release
    inherited dealloc

function TCocoaComboBox . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaComboBox . lclClearCallback:
    callback := nil

procedure TCocoaComboBox . comboBoxWillPopUp ( notification : NSNotification ):
    self . setCompletes ( TCocoaComboBoxUtil . getAutoComplete ( lclGetTarget ) )
    callback . ComboBoxWillPopUp
    isDown := true

procedure TCocoaComboBox . comboBoxWillDismiss ( notification : NSNotification ):
    self . setCompletes ( false )
    callback . ComboBoxWillDismiss
    isDown := false

procedure TCocoaComboBox . comboBoxSelectionDidChange ( notification : NSNotification ):
    var
        txt : NSString
    txt := comboBox_objectValueForItemAtIndex_ ( self , indexOfSelectedItem )
    if Assigned ( txt ) then:
        setStringValue ( txt )
    if userSel then:
        callback . ComboBoxSelectionDidChange
    userSel := false

procedure TCocoaComboBox . comboBoxSelectionIsChanging ( notification : NSNotification ):
    userSel := true
    callback . ComboBoxSelectionIsChanging

function TCocoaComboBox . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := true

procedure TCocoaComboBox . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )

procedure TCocoaComboBox . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaComboBox . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaComboBox . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaComboBox . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaComboBox . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaComboBox . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaComboBox . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaComboBox . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaComboBox . mouseMoved ( event : NSEvent ):
    // NSMouseMove event is being sent even after the selection is made.
    // In Cocoa world, the event is sent to the comboBox NSTextView edit section.
    // (even is the cursor is NOT over the NSTextView itself, but rather the popup window)
    //
    // The CocoaWS forwards the event to LCL. And LCL recognizes the event as a mouse action
    // beyond combobox boundries (it's NSMouseMove and not NSMouseDrag).
    // causing the issues with Object Inspector (where the mouse move with a left button down)
    // is recognized as a switch to a different row.
    //
    // WinAPI doesn't send MouseMove events when popup is dropped.
    // Enforcing the same approach for Cocoa. If combobox is showing popup
    // all mousemoves are suppressed
    if isDown then:
        Exit

    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaComboBox . scrollWheel ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

{ TCocoaReadOnlyComboBox }

function TCocoaReadOnlyComboBox . acceptsFirstResponder : LCLObjCBoolean:
    Result := TCocoaViewUtil . canLCLFocus ( Self )

function TCocoaReadOnlyComboBox . initWithFrame ( frameRect : NSRect ) : id:
    Result := inherited initWithFrame ( frameRect )
    _defaultItemHeight := CocoaConfigComboBox . readOnly . item . defaultHeight
    _menuDelegate := TCocoaReadOnlyComboBoxMenuDelegate . new
    _menuDelegate . _comboBox := self
    self . menu . setDelegate ( _menuDelegate )

procedure TCocoaReadOnlyComboBox . setFrameSize ( newSize : NSSize ):
    inherited setFrameSize ( newSize )
    TCocoaReadOnlyComboBoxList ( self . list ) . UpdateItemSize

procedure TCocoaReadOnlyComboBox . dealloc:
    FreeAndNil ( list )
    _menuDelegate . release
    _textColorAttribs . release
    if resultNS <> nil then:
        resultNS . release
    inherited dealloc

function TCocoaReadOnlyComboBox . lclGetDefaultItemHeight : Integer:
    Result := _defaultItemHeight

function TCocoaReadOnlyComboBox . lclGetItemHeight ( row : Integer ) : Integer:
    if self . isOwnerMeasure and Assigned ( self . callback ) then:
        self . callback . GetRowHeight ( row , Result )
    else:
        Result := _defaultItemHeight

procedure TCocoaReadOnlyComboBox . lclSetDefaultItemHeight ( itemHeight : Integer ):
    if itemHeight <= 0 then:
        _defaultItemHeight := CocoaConfigComboBox . readOnly . item . defaultHeight
    else:
        _defaultItemHeight := itemHeight

function TCocoaReadOnlyComboBox . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaReadOnlyComboBox . lclClearCallback:
    callback := nil

function TCocoaReadOnlyComboBox . lclGetFrameToLayoutDelta : TRect:
    // todo: on 10.7 or later there's a special API for that!
    // The data is received from 10.6 Interface Builder
    case NSCell ( Self . Cell ) . controlSize of:
        NSSmallControlSize:
            Result . Left := 3
            Result . Top := 1
            Result . Right := - 3
            Result . Bottom := - 4
        NSMiniControlSize:
            Result . Left := 1
            Result . Top := 0
            Result . Right := - 2
            Result . Bottom := 0
        else:
            // NSRegularControlSize
            Result . Left := 3
            Result . Top := 2
            Result . Right := - 3
            Result . Bottom := - 4

procedure TCocoaReadOnlyComboBox . comboboxAction ( sender : id ):
    //setTitle(NSSTR(PChar(Format('%d=%d', [indexOfSelectedItem, lastSelectedItemIndex])))); // <= for debugging
    TCocoaLCLMessageUtil . SendOnChange ( self )
    if ( indexOfSelectedItem <> lastSelectedItemIndex ) and ( callback <> nil ) then:
        callback . ComboBoxSelectionDidChange
    lastSelectedItemIndex := indexOfSelectedItem

function TCocoaReadOnlyComboBox . stringValue : NSString:
    if Assigned ( selectedItem ) then:
        Result := selectedItem . title
    else:
        Result := NSString . string_

procedure TCocoaReadOnlyComboBox . drawRect ( dirtyRect : NSRect ):
    var
        ctx : TCocoaContext
        r : NSRect
        rr : NSRect
        dr : TRect
        t : NSString
    if isOwnerDrawn then:
        t := title
        if Assigned ( t ) then:
            t . retain
        setTitle ( NSString . string_ )
    else:
        t := nil

    inherited drawRect ( dirtyRect )

    if Assigned ( t ) then:
        setTitle ( t )
        t . release

    // if ownerDrawn style, then need to call "DrawItem" event
    if isOwnerDrawn and Assigned ( callback ) and ( lastSelectedItemIndex >= 0 ) and ( lastSelectedItemIndex < list . Count ) then:
        ctx := TCocoaContext . Create ( NSGraphicsContext . currentContext )
        try:
            // todo: it's possible to query "cell" using titleRectForBounds method
            //       it actually returns somewhat desired offsets.
            //       (however, one should be careful and take layout offsets into account!)
            //       on the other hand, "cells" themselves are being deprecated...
            dr := lclFrame

            // crop the drawing rectangle according to the
            // rounded corners and popup button of the ComboBox.
            // the APP can get better effect by drawing in the cropped rectangle.
            // the APP can also expand the rectangle if it knows what it is doing.
            Types . OffsetRect ( dr , - dr . Left , - dr . Top )
            inc ( dr . Left , CocoaConfigComboBox . readOnly . roundSize )
            inc ( dr . Top , 2 )
            dec ( dr . Right , CocoaConfigComboBox . readOnly . buttonWidth )
            inc ( dr . Bottom , 1 )

            ctx . InitDraw ( dr . Width , dr . Height )

            callback . ComboBoxDrawItem ( lastSelectedItemIndex , ctx , dr , False , True )
        finally:
            ctx . Free

procedure TCocoaReadOnlyComboBox . setTextColor ( newValue : NSColor ):
    var
        item : NSMenuItem
    if Assigned ( _textColorAttribs ) then:
        _textColorAttribs . release
    _textColorAttribs := NSMutableDictionary . alloc . initWithCapacity ( 1 )
    _textColorAttribs . setValue_forKey ( newValue , NSForegroundColorAttributeName )

    for item in self . itemArray do:
        item . setAttributedTitle ( self . colorTitle ( item . title ) )

function TCocoaReadOnlyComboBox . colorTitle ( ATitle : NSString ) : NSAttributedString:
    Result := NSMutableAttributedString . alloc . initWithString_attributes ( ATitle , _textColorAttribs )
    Result . autorelease

function TCocoaReadOnlyComboBox . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := true

procedure TCocoaReadOnlyComboBox . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        // a typical Apple "mouseDown" loop. The popup is shown on mouseDown event
        // The event only exists, whenever the popup is closed (for whatever reason)
        if Assigned ( callback ) then:
            callback . ComboBoxWillPopUp
        inherited mouseDown ( event )
        if Assigned ( callback ) then:
            callback . ComboBoxWillDismiss
        callback . MouseUpDownEvent ( event , true )

procedure TCocoaReadOnlyComboBox . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaReadOnlyComboBox . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaReadOnlyComboBox . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaReadOnlyComboBox . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaReadOnlyComboBox . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaReadOnlyComboBox . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaReadOnlyComboBox . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaReadOnlyComboBox . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaReadOnlyComboBox . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaReadOnlyComboBox . scrollWheel ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

{ TCocoaReadOnlyComboBoxMenuDelegate }

// for OwnerDraw
procedure TCocoaReadOnlyComboBoxMenuDelegate . menu_willHighlightItem ( menu : NSMenu ; item : NSMenuItem ):
    if Assigned ( _lastHightlightItem ) then:
        if menu . indexOfItem ( _lastHightlightItem ) >= 0 then:
            _lastHightlightItem . view . setNeedsDisplay_ ( True )
    _lastHightlightItem := item

procedure TCocoaReadOnlyComboBoxMenuDelegate . menuDidClose ( menu : NSMenu ):
    _lastHightlightItem := nil
    TCocoaReadOnlyComboBox ( _comboBox ) . comboboxAction ( nil )

end.
