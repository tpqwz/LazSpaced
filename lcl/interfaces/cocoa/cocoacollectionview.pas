unit CocoaCollectionView

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , MacOSAll , CocoaAll , CocoaPrivate , Cocoa_Extra , CocoaConfig , CocoaConst , CocoaUtils , CocoaListView , CocoaTextEdits , LCLType , Controls , ComCtrls , StdCtrls , ImgList , Forms

type

    { TCocoaCollectionItem }
    TCocoaCollectionItem = objcclass ( NSCollectionViewItem ):
        private
        _checkBox : NSButton
        private
        procedure checkboxAction ( sender : NSButton ); message 'checkboxAction:';
        public
        procedure loadView; override;
        function checkBox : NSButton; message 'checkBox';
        procedure createCheckBox; message 'createCheckBox';
        procedure prepareForReuse; message 'prepareForReuse';
        procedure dealloc; override;

    { TCocoaListView_CollectionView_StyleHandler }
    TCocoaListView_CollectionView_StyleHandler = class:
        private
        _collectionView : NSCollectionView
        public
        constructor Create ( collectionView : NSCollectionView ); virtual;
        function hasCheckBoxes : Boolean
        public
        procedure resetSize; virtual; abstract;
        procedure onInit; virtual;
        function isSupportIcon : Boolean; virtual;
        procedure onUpdateItemSize ( baseSize : NSSize ); virtual; abstract;
        procedure onUpdateItemLayout ( cocoaItem : TCocoaCollectionItem ); virtual; abstract;
        procedure onAdjustTextEditor ( lv : TCocoaListView ; var aFrame : NSRect ); virtual; abstract;

    { TCocoaCollectionItemView }
    TCocoaCollectionItemView = objcclass ( NSView ):
        private
        item : TCocoaCollectionItem
        trackingArea : NSTrackingArea
        public
        procedure updateTrackingAreas; override;
        procedure mouseEntered ( theEvent : NSEvent ); override;
        procedure mouseExited ( theEvent : NSEvent ); override;
        procedure drawRect ( dirtyRect : NSRect ); override;
        procedure dealloc; override;

    { TCocoaCollectionView }
    TCocoaCollectionView = objcclass ( NSCollectionView , NSCollectionViewDataSourceProtocol , NSCollectionViewDelegateProtocol_1011 , TCocoaListViewBackendControlProtocol ):
        private
        _checkBoxes : Boolean
        public
        styleHandler : TCocoaListView_CollectionView_StyleHandler
        iconSize : NSSize
        itemSize : NSSize

        procedure lclSetCheckBoxes ( checkBoxes : Boolean ); message 'lclSetCheckBoxes:';
        function lclHasCheckBoxes : Boolean; message 'lclHasCheckBoxes';
        public
        callback : TLCLListViewCallback
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        procedure lclExpectedKeys ( var wantTabs , wantKeys , wantReturn , wantAllKeys : Boolean ); override;
        procedure backend_setCallback ( cb : TLCLListViewCallback )
        procedure backend_reloadData
        procedure backend_onInit
        public
        procedure dealloc; override;
        procedure addSubview ( aView : NSView ); override;
        public
        procedure updateItemValue ( indexPath : NSIndexPath ; cocoaItem : TCocoaCollectionItem ); message 'updateItemValue:cocoaItem:';
        procedure updateItemSize ( baseSize : NSSize ); message 'updateItemSize:';
        procedure updateItemLayout ( item : TCocoaCollectionItem ); message 'updateItemLayout:';
        procedure redrawVisibleItems; message 'redrawVisibleItems';
        procedure restoreFromStableSelection; message 'restoreFromStableSelection';
        procedure reloadData; override;
        procedure selectOneItemByIndex ( index : Integer ; isSelected : Boolean ); message 'selectOneItemByIndex:isSelected:';
        public
        function collectionView_numberOfItemsInSection ( collectionView : NSCollectionView ; section : NSInteger ) : NSInteger
        function collectionView_itemForRepresentedObjectAtIndexPath ( collectionView : NSCollectionView ; indexPath : NSIndexPath ) : NSCollectionViewItem

        function collectionView_shouldChangeItemsAtIndexPaths_toHighlightState ( collectionView : NSCollectionView ; indexPaths : NSSet ; highlightState : NSCollectionViewItemHighlightState ) : NSSet
        procedure collectionView_didChangeItemsAtIndexPaths_toHighlightState ( collectionView : NSCollectionView ; indexPaths : NSSet ; highlightState : NSCollectionViewItemHighlightState )

        procedure collectionView_willDisplayItem_forRepresentedObjectAtIndexPath ( collectionView : NSCollectionView ; item : NSCollectionViewItem ; indexPath : NSIndexPath )
        procedure collectionView_didEndDisplayingItem_forRepresentedObjectAtIndexPath ( collectionView : NSCollectionView ; item : NSCollectionViewItem ; indexPath : NSIndexPath )

        function collectionView_shouldSelectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ) : NSSet; message 'collectionView:shouldSelectItemsAtIndexPaths:';
        procedure collectionView_didSelectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ); message 'collectionView:didSelectItemsAtIndexPaths:';
        function collectionView_shouldDeselectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ) : NSSet; message 'collectionView:shouldDeselectItemsAtIndexPaths:';
        procedure collectionView_didDeselectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ); message 'collectionView:didDeselectItemsAtIndexPaths:';
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;

    { TCocoaWSListView_CollectionViewHandler }

    TCocoaWSListView_CollectionViewHandler = class ( TCocoaWSListViewHandler ):
        private
        _listView : TCocoaListView
        _collectionView : TCocoaCollectionView
        private
        function getCallback : TLCLListViewCallback
        public
        constructor Create ( listView : TCocoaListView )
        public
        // Column
        procedure ColumnDelete ( const AIndex : Integer ); override;
        function ColumnGetWidth ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ) : Integer; override;
        procedure ColumnInsert ( const AIndex : Integer ; const AColumn : TListColumn ); override;
        procedure ColumnMove ( const AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ); override;
        procedure ColumnSetAlignment ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AAlignment : TAlignment ); override;
        procedure ColumnSetAutoSize ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AAutoSize : Boolean ); override;
        procedure ColumnSetCaption ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const ACaption : String ); override;
        procedure ColumnSetMaxWidth ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AMaxWidth : Integer ); override;
        procedure ColumnSetMinWidth ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AMinWidth : integer ); override;
        procedure ColumnSetWidth ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AWidth : Integer ); override;
        procedure ColumnSetVisible ( const AIndex : Integer ; const {%H-} AColumn : TListColumn ; const AVisible : Boolean ); override;
        // Item
        procedure ColumnSetSortIndicator ( const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ); override;
        procedure ItemDelete ( const AIndex : Integer ); override;
        function ItemDisplayRect ( const AIndex , ASubItem : Integer ; ACode : TDisplayCode ) : TRect; override;
        procedure ItemExchange ( const ALV : TCustomListView ; AItem : TListItem ; const AIndex1 , AIndex2 : Integer ); override;
        function ItemGetPosition ( const AIndex : Integer ) : TPoint; override;
        // returns True if supported
        function ItemGetState ( const AIndex : Integer ; const {%H-} AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean; override;
        procedure ItemInsert ( const AIndex : Integer ; const {%H-} AItem : TListItem ); override;
        procedure ItemSetChecked ( const AIndex : Integer ; const {%H-} AItem : TListItem ; const AChecked : Boolean ); override;
        procedure ItemSetImage ( const AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} ASubIndex , {%H-} AImageIndex : Integer ); override;
        procedure ItemSetState ( const AIndex : Integer ; const {%H-} AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ); override;
        procedure ItemSetText ( const AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} ASubIndex : Integer ; const {%H-} AText : String ); override;
        procedure ItemShow ( const AIndex : Integer ; const {%H-} AItem : TListItem ; const PartialOK : Boolean ); override;
        function GetFocused : Integer; override;
        function GetItemAt ( x , y : integer ) : Integer; override;
        function GetSelCount : Integer; override;
        function GetSelection : Integer; override;
        function GetTopItem : Integer; override;
        function GetVisibleRowCount : Integer; override;
        procedure SelectAll ( const AIsSet : Boolean ); override;
        procedure SetDefaultItemHeight ( const AValue : Integer ); override;
        procedure SetImageList ( const {%H-} AList : TListViewImageList ; const {%H-} AValue : TCustomImageListResolution ); override;
        procedure SetItemsCount ( const Avalue : Integer ); override;
        procedure SetProperty ( const AProp : TListViewProperty ; const AIsSet : Boolean ); override;
        procedure SetScrollBars ( const AValue : TScrollStyle ); override;
        procedure SetSort ( const {%H-} AType : TSortType ; const {%H-} AColumn : Integer ; const {%H-} ASortDirection : TSortDirection ); override;

type
    { TCocoaListView_CollectionView_LargeIconHandler }
    TCocoaListView_CollectionView_LargeIconHandler = class ( TCocoaListView_CollectionView_StyleHandler ):
        procedure resetSize; override;
        procedure onUpdateItemSize ( baseSize : NSSize ); override;
        procedure onUpdateItemLayout ( cocoaItem : TCocoaCollectionItem ); override;
        procedure onAdjustTextEditor ( lv : TCocoaListView ; var aFrame : NSRect ); override;

    { TCocoaListView_CollectionView_SmallIconHandler }
    TCocoaListView_CollectionView_SmallIconHandler = class ( TCocoaListView_CollectionView_StyleHandler ):
        procedure resetSize; override;
        procedure onUpdateItemSize ( baseSize : NSSize ); override;
        procedure onUpdateItemLayout ( cocoaItem : TCocoaCollectionItem ); override;
        procedure onAdjustTextEditor ( lv : TCocoaListView ; var aFrame : NSRect ); override;

    { TCocoaListView_CollectionView_ListHandler }
    TCocoaListView_CollectionView_ListHandler = class ( TCocoaListView_CollectionView_StyleHandler ):
        procedure resetSize; override;
        function isSupportIcon : Boolean; override;
        procedure onUpdateItemSize ( baseSize : NSSize ); override;
        procedure onUpdateItemLayout ( cocoaItem : TCocoaCollectionItem ); override;
        procedure onAdjustTextEditor ( lv : TCocoaListView ; var aFrame : NSRect ); override;

implementation

function indexPathsWithOneIndex ( cv : NSCollectionView ; AIndex : Integer ) : NSSet:
    var
        indexPath : NSIndexPath
    indexPath := NSIndexPath . indexPathForItem_inSection ( AIndex , 0 )
    Result := NSSet . setWithObject ( indexPath )

// get the Real Visible Items.
// NSCollectionView returns the items that have been displayed.
function realVisibleItems ( cv : NSCollectionView ) : NSArray:
    var
        visibleRect : NSRect
        item : NSCollectionViewItem
        items : NSMutableArray Absolute Result
    Result := NSMutableArray . new . autorelease
    visibleRect := cv . visibleRect
    for item in cv . visibleItems do:
        if NSIntersectsRect ( item . view . frame , visibleRect ) then:
            items . addObject ( item )

{ TCocoaListView_CollectionView_StyleHandler }

constructor TCocoaListView_CollectionView_StyleHandler . Create ( collectionView : NSCollectionView ):
    _collectionView := collectionView

function TCocoaListView_CollectionView_StyleHandler . hasCheckBoxes : Boolean:
    Result := TCocoaCollectionView ( _collectionView ) . lclHasCheckBoxes

procedure TCocoaListView_CollectionView_StyleHandler . onInit:
    self . resetSize

function TCocoaListView_CollectionView_StyleHandler . isSupportIcon : Boolean:
    Result := True

{ TCocoaListView_CollectionView_LargeIconHandler }

procedure TCocoaListView_CollectionView_LargeIconHandler . resetSize:
    var
        layout : NSCollectionViewFlowLayout
        minSize : NSSize
    layout := NSCollectionViewFlowLayout ( _collectionView . collectionViewLayout )
    minSize . width := CocoaConfigListView . vsIcon . item . minSize . width
    minSize . height := CocoaConfigListView . vsIcon . item . minSize . height

    if self . hasCheckBoxes then:
        minSize . width := minSize . width + CocoaConfigListView . vsIcon . item . checkBoxOccupiedWidth

    TCocoaCollectionView ( _collectionView ) . itemSize := minSize
    layout . setItemSize ( minSize )
    layout . setMinimumInteritemSpacing ( CocoaConfigListView . vsIcon . interitemSpacing )
    layout . setMinimumLineSpacing ( CocoaConfigListView . vsIcon . lineSpacing )

procedure TCocoaListView_CollectionView_LargeIconHandler . onUpdateItemSize ( baseSize : NSSize ):
    var
        cv : TCocoaCollectionView
    cv := TCocoaCollectionView ( _collectionView )
    cv . iconSize := baseSize
    if cv . iconSize . Width < CocoaConfigListView . vsIcon . imageView . minSize . width then:
        cv . iconSize . Width := CocoaConfigListView . vsIcon . imageView . minSize . width
    if cv . iconSize . Height < CocoaConfigListView . vsIcon . imageView . minSize . height then:
        cv . iconSize . Height := CocoaConfigListView . vsIcon . imageView . minSize . height

    cv . itemSize . Width := cv . iconSize . Width + CocoaConfigListView . vsIcon . imageView . padding * 2
    cv . itemSize . Height := cv . iconSize . Height + CocoaConfigListView . vsIcon . imageView . padding * 2 + CocoaConfigListView . vsIcon . item . controlSpacing + CocoaConfigListView . vsIcon . textField . defaultHeight
    if cv . itemSize . Width < CocoaConfigListView . vsIcon . item . minSize . width then:
        cv . itemSize . Width := CocoaConfigListView . vsIcon . item . minSize . width
    if cv . itemSize . Height < CocoaConfigListView . vsIcon . item . minSize . height then:
        cv . itemSize . Height := CocoaConfigListView . vsIcon . item . minSize . height

    if self . hasCheckBoxes then:
        cv . itemSize . Width := cv . itemSize . Width + CocoaConfigListView . vsIcon . item . checkBoxOccupiedWidth

procedure TCocoaListView_CollectionView_LargeIconHandler . onUpdateItemLayout ( cocoaItem : TCocoaCollectionItem ):
    var
        cv : TCocoaCollectionView
        aFrame : NSRect
        textField : NSTextField
        imageView : NSImageView
        checkBox : NSButton
    textField := cocoaItem . textField
    imageView := cocoaItem . imageView
    checkBox := cocoaItem . checkBox
    cv := TCocoaCollectionView ( _collectionView )

    aFrame . origin . x := round ( ( cv . itemSize . Width - cv . iconSize . Width ) / 2 )
    aFrame . origin . y := cv . itemSize . Height - cv . iconSize . Height - CocoaConfigListView . vsIcon . imageView . padding
    aFrame . size := cv . iconSize
    if Assigned ( checkBox ) then:
        aFrame . origin . x := aFrame . origin . x + CocoaConfigListView . vsIcon . item . checkBoxOccupiedWidth / 2
    imageView . setFrame ( aFrame )

    textField . sizeToFit
    aFrame . size . height := textField . frame . size . height
    aFrame . origin . y := round ( ( aFrame . origin . y - aFrame . size . height ) / 2 )
    aFrame . origin . x := 0
    if Assigned ( checkBox ) then:
        aFrame . origin . x := aFrame . origin . x + CocoaConfigListView . vsIcon . item . checkBoxOccupiedWidth
    aFrame . size . width := cv . itemSize . Width - aFrame . origin . x
    textField . setFrame ( aFrame )
    textField . setAlignment ( CocoaConfigListView . vsIcon . item . textFieldAlignment )

    if Assigned ( checkBox ) then:
        checkBox . sizeToFit
        aFrame . size := checkBox . frame . size
        aFrame . origin . x := CocoaConfigListView . vsIcon . item . checkBoxOccupiedWidth - checkBox . frame . size . width
        aFrame . origin . y := round ( ( cv . itemSize . Height - aFrame . size . height ) / 2 )
        checkBox . setFrame ( aFrame )

procedure TCocoaListView_CollectionView_LargeIconHandler . onAdjustTextEditor ( lv : TCocoaListView ; var aFrame : NSRect ):
    var
        offset : Double
        // FocusRing Occupied
    lv . setCaptionAlignment ( CocoaConfigListView . vsIcon . item . textFieldAlignment )

    offset := 1
    if NOT hasCheckBoxes then:
        offset := offset + 1
    aFrame . origin . x := aFrame . origin . x + offset
    aFrame . size . Width := aFrame . size . Width - offset * 2

{ TCocoaListView_CollectionView_SmallIconHandler }

procedure TCocoaListView_CollectionView_SmallIconHandler . resetSize:
    var
        layout : NSCollectionViewFlowLayout
        minSize : NSSize
    layout := NSCollectionViewFlowLayout ( _collectionView . collectionViewLayout )
    minSize . width := CocoaConfigListView . vsSmallIcon . item . minSize . width
    minSize . height := CocoaConfigListView . vsSmallIcon . item . minSize . height
    if self . hasCheckBoxes then:
        minSize . width := minSize . width + CocoaConfigListView . vsSmallIcon . item . checkBoxOccupiedWidth

    TCocoaCollectionView ( _collectionView ) . itemSize := minSize
    layout . setItemSize ( minSize )
    layout . setMinimumInteritemSpacing ( CocoaConfigListView . vsSmallIcon . interitemSpacing )
    layout . setMinimumLineSpacing ( CocoaConfigListView . vsSmallIcon . lineSpacing )

procedure TCocoaListView_CollectionView_SmallIconHandler . onUpdateItemSize ( baseSize : NSSize ):
    var
        cv : TCocoaCollectionView
        textWidth : CGFloat
    cv := TCocoaCollectionView ( _collectionView )
    cv . iconSize := baseSize
    if cv . iconSize . Width < CocoaConfigListView . vsSmallIcon . imageView . minSize . width then:
        cv . iconSize . Width := CocoaConfigListView . vsSmallIcon . imageView . minSize . width
    if cv . iconSize . Height < CocoaConfigListView . vsSmallIcon . imageView . minSize . height then:
        cv . iconSize . Height := CocoaConfigListView . vsSmallIcon . imageView . minSize . height

    textWidth := Round ( cv . iconSize . Width * CocoaConfigListView . vsSmallIcon . textField . iconWidthFactor + CocoaConfigListView . vsSmallIcon . textField . baseWidth )
    if textWidth < CocoaConfigListView . vsSmallIcon . textField . minWidth then:
        textWidth := CocoaConfigListView . vsSmallIcon . textField . minWidth
    cv . itemSize . Width := cv . iconSize . Width + CocoaConfigListView . vsSmallIcon . item . controlSpacing + textWidth + CocoaConfigListView . vsSmallIcon . imageView . padding * 2
    cv . itemSize . Height := cv . iconSize . Height + CocoaConfigListView . vsSmallIcon . imageView . padding * 2
    if cv . itemSize . Height < CocoaConfigListView . vsSmallIcon . item . minSize . height then:
        cv . itemSize . Height := CocoaConfigListView . vsSmallIcon . item . minSize . height

    if self . hasCheckBoxes then:
        cv . itemSize . width := cv . itemSize . width + CocoaConfigListView . vsSmallIcon . item . checkBoxOccupiedWidth

procedure TCocoaListView_CollectionView_SmallIconHandler . onUpdateItemLayout ( cocoaItem : TCocoaCollectionItem ):
    var
        cv : TCocoaCollectionView
        aFrame : NSRect
        textField : NSTextField
        imageView : NSImageView
        checkBox : NSButton
    textField := cocoaItem . textField
    imageView := cocoaItem . imageView
    checkBox := cocoaItem . checkBox
    cv := TCocoaCollectionView ( _collectionView )

    aFrame := NSZeroRect

    if Assigned ( checkBox ) then:
        checkBox . sizeToFit
        aFrame . size := checkBox . frame . size
        aFrame . origin . x := CocoaConfigListView . vsSmallIcon . item . checkBoxOccupiedWidth - checkBox . frame . size . width
        aFrame . origin . y := round ( ( cv . itemSize . Height - aFrame . size . height ) / 2 )
        checkBox . setFrame ( aFrame )

    aFrame . origin . x := aFrame . origin . x + aFrame . size . width + CocoaConfigListView . vsSmallIcon . imageView . padding + CocoaConfigListView . vsSmallIcon . item . controlSpacing
    aFrame . origin . y := round ( ( cv . itemSize . Height - cv . iconSize . height ) / 2 )
    aFrame . size := cv . iconSize
    imageView . setFrame ( aFrame )

    textField . sizeToFit
    aFrame . origin . x := aFrame . origin . x + aFrame . size . width + CocoaConfigListView . vsSmallIcon . item . controlSpacing
    aFrame . origin . y := round ( ( cv . itemSize . Height - textField . frame . size . height ) / 2 )
    aFrame . size . width := cv . itemSize . Width - aFrame . origin . x - CocoaConfigListView . vsSmallIcon . item . controlSpacing
    aFrame . size . height := textField . frame . size . height
    textField . setFrame ( aFrame )
    textField . setAlignment ( CocoaConfigListView . vsSmallIcon . item . textFieldAlignment )

procedure TCocoaListView_CollectionView_SmallIconHandler . onAdjustTextEditor ( lv : TCocoaListView ; var aFrame : NSRect ):
    lv . setCaptionAlignment ( CocoaConfigListView . vsSmallIcon . item . textFieldAlignment )

{ TCocoaListView_CollectionView_ListHandler }

procedure TCocoaListView_CollectionView_ListHandler . resetSize:
    var
        cv : TCocoaCollectionView
        layout : NSCollectionViewFlowLayout
        minSize : NSSize
    layout := NSCollectionViewFlowLayout ( _collectionView . collectionViewLayout )
    minSize . width := CocoaConfigListView . vsList . item . minSize . width
    minSize . height := CocoaConfigListView . vsList . item . minSize . height
    if self . hasCheckBoxes then:
        minSize . width := minSize . width + CocoaConfigListView . vsList . item . checkBoxOccupiedWidth

    TCocoaCollectionView ( _collectionView ) . itemSize := minSize
    layout . setItemSize ( minSize )
    layout . setMinimumInteritemSpacing ( CocoaConfigListView . vsList . interitemSpacing )
    layout . setMinimumLineSpacing ( CocoaConfigListView . vsList . lineSpacing )

    layout . setScrollDirection ( NSCollectionViewScrollDirectionHorizontal )

function TCocoaListView_CollectionView_ListHandler . isSupportIcon : Boolean:
    Result := False

procedure TCocoaListView_CollectionView_ListHandler . onUpdateItemSize ( baseSize : NSSize ):

procedure TCocoaListView_CollectionView_ListHandler . onUpdateItemLayout ( cocoaItem : TCocoaCollectionItem ):
    var
        cv : TCocoaCollectionView
        aFrame : NSRect
        textField : NSTextField
        checkBox : NSButton
    textField := cocoaItem . textField
    checkBox := cocoaItem . checkBox
    cv := TCocoaCollectionView ( _collectionView )

    aFrame := NSZeroRect

    if Assigned ( checkBox ) then:
        checkBox . sizeToFit
        aFrame . size := checkBox . frame . size
        aFrame . origin . x := CocoaConfigListView . vsList . item . checkBoxOccupiedWidth - checkBox . frame . size . width
        aFrame . origin . y := round ( ( cv . itemSize . Height - aFrame . size . height ) / 2 )
        checkBox . setFrame ( aFrame )

    textField . sizeToFit
    aFrame . origin . x := aFrame . origin . x + aFrame . size . width + CocoaConfigListView . vsList . item . controlSpacing
    aFrame . origin . y := round ( ( cv . itemSize . Height - textField . frame . size . height ) / 2 )
    aFrame . size . width := cv . itemSize . Width - aFrame . origin . x - CocoaConfigListView . vsList . item . controlSpacing
    aFrame . size . height := textField . frame . size . height
    textField . setFrame ( aFrame )
    textField . setAlignment ( CocoaConfigListView . vsList . item . textFieldAlignment )

procedure TCocoaListView_CollectionView_ListHandler . onAdjustTextEditor ( lv : TCocoaListView ; var aFrame : NSRect ):
    lv . setCaptionAlignment ( CocoaConfigListView . vsList . item . textFieldAlignment )

{ TCocoaCollectionItem }

procedure TCocoaCollectionItem . createCheckBox:
    if NOT Assigned ( _checkBox ) then:
        _checkBox := NSButton . alloc . init
        _checkBox . setHidden ( True )
        _checkBox . setButtonType ( NSSwitchButton )
        _checkBox . setTitle ( CocoaConst . NSSTR_EMPTY )
        _checkBox . setTarget ( self )
        _checkBox . setAction ( ObjCSelector ( 'checkboxAction:' ) )
        self . View . addSubview ( _checkBox )

procedure TCocoaCollectionItem . checkboxAction ( sender : NSButton ):
    var
        row : Integer
        cv : TCocoaCollectionView
        indexPath : NSIndexPath
    cv := TCocoaCollectionView ( self . collectionView )
    indexPath := cv . indexPathForItem ( self )
    row := indexPath . item
    cv . callback . SetItemCheckedAt ( row , sender . state )
    if sender . state = NSOnState then:
        cv . selectOneItemByIndex ( row , True )
        self . view . window . makeFirstResponder ( self . collectionView )

procedure TCocoaCollectionItem . loadView:
    var
        itemView : TCocoaCollectionItemView
        fieldControl : NSTextField
        imageControl : NSImageView
        cell : NSTextFieldCell
    itemView := TCocoaCollectionItemView . alloc . initWithFrame ( NSZeroRect )
    itemView . item := self

    imageControl := NSImageView . alloc . initWithFrame ( NSZeroRect )
    imageControl . setImageScaling ( NSImageScaleProportionallyUpOrDown )
    self . setImageView ( imageControl )
    itemView . addSubview ( imageControl )

    fieldControl := NSTextField . alloc . initWithFrame ( NSZeroRect )
    fieldControl . setBordered ( False )
    fieldControl . setDrawsBackground ( False )
    fieldControl . setEditable ( False )
    fieldControl . setLineBreakMode ( NSLineBreakByTruncatingTail )
    fieldControl . setBezeled ( False )
    cell := NSTextFieldCell ( fieldControl . cell )
    cell . setWraps ( false )
    cell . setScrollable ( false )
    self . setTextField ( fieldControl )
    itemView . addSubview ( fieldControl )

    self . setView ( itemView )

function TCocoaCollectionItem . checkBox : NSButton:
    Result := _checkBox

procedure TCocoaCollectionItem . prepareForReuse:
    if Assigned ( _checkBox ) then:
        _checkBox . removeFromSuperview
        _checkBox . release
        _checkBox := nil

    self . imageView . setImage ( nil )
    self . view . removeFromSuperview

procedure TCocoaCollectionItem . dealloc:
    self . imageView . removeFromSuperview
    self . imageView . release

    self . textField . removeFromSuperview
    self . textField . release

    if Assigned ( _checkBox ) then:
        _checkBox . removeFromSuperview
        _checkBox . release

    self . view . removeFromSuperview
    self . view . release
    inherited dealloc

{ TCocoaCollectionItemView }

procedure TCocoaCollectionItemView . updateTrackingAreas:
    const
        options : NSTrackingAreaOptions = NSTrackingMouseEnteredAndExited or NSTrackingActiveAlways
    if Assigned ( self . trackingArea ) then:
        removeTrackingArea ( self . trackingArea )
        self . trackingArea . release

    self . trackingArea := NSTrackingArea . alloc . initWithRect_options_owner_userInfo ( self . bounds , options , self , nil )
    self . addTrackingArea ( self . trackingArea )

procedure TCocoaCollectionItemView . mouseEntered ( theEvent : NSEvent ):
    if Assigned ( self . item . checkBox ) then:
        self . item . checkBox . setHidden ( False )

procedure TCocoaCollectionItemView . mouseExited ( theEvent : NSEvent ):
    var
        checkBox : NSButton
    checkBox := self . item . checkBox
    if NOT Assigned ( checkBox ) then:
        Exit
    if checkBox . state = NSOnState then:
        Exit
    if self . item . isSelected then:
        Exit
    checkBox . setHidden ( True )

procedure TCocoaCollectionItemView . drawRect ( dirtyRect : NSRect ):
    inherited
    if self . item . isSelected then:
        NSColor . selectedControlColor . set_
        NSRectFill ( dirtyRect )

procedure TCocoaCollectionItemView . dealloc:
    if Assigned ( self . trackingArea ) then:
        removeTrackingArea ( self . trackingArea )
        self . trackingArea . release

{ TCocoaCollectionView }

procedure TCocoaCollectionView . lclSetCheckBoxes ( checkBoxes : Boolean ):
    if _checkBoxes = checkBoxes then:
        Exit

    _checkBoxes := checkBoxes
    self . styleHandler . resetSize
    self . updateItemSize ( self . iconSize )
    self . reloadData

function TCocoaCollectionView . lclHasCheckBoxes : Boolean:
    Result := _checkBoxes

function TCocoaCollectionView . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaCollectionView . lclClearCallback:
    callback := nil

procedure TCocoaCollectionView . lclExpectedKeys ( var wantTabs , wantKeys , wantReturn , wantAllKeys : Boolean ):
    wantTabs := false
    wantKeys := true
    wantReturn := false
    // todo: this should be "true" for editting purposes.
    //       or false, to let LCL handle editting
    wantAllKeys := false

procedure TCocoaCollectionView . backend_setCallback ( cb : TLCLListViewCallback ):
    self . callback := cb

procedure TCocoaCollectionView . backend_reloadData:
    self . reloadData

procedure TCocoaCollectionView . backend_onInit:
    self . styleHandler . onInit

procedure TCocoaCollectionView . dealloc:
    inherited dealloc
    FreeAndNil ( self . styleHandler )

procedure TCocoaCollectionView . addSubview ( aView : NSView ):
    var
        textField : TCocoaTextField Absolute aView
    inherited
    if NOT aView . isKindOfClass ( TCocoaTextField ) then:
        Exit
    if NOT Assigned ( self . callback ) then:
        Exit
    TCocoaListView ( self . callback . Owner ) . setCaptionEditor ( textField )

procedure TCocoaCollectionView . updateItemValue ( indexPath : NSIndexPath ; cocoaItem : TCocoaCollectionItem ):
    var
        row : Integer
        checkBox : NSButton
        checkedValue : Integer
        cocoaImage : NSImage
        lclImageIndex : Integer
        lclText : String
        isSelected : Boolean
    if NOT Assigned ( self . callback ) then:
        Exit

    row := indexPath . item

    isSelected := self . callback . getItemStableSelection ( row )
    cocoaItem . setSelected ( isSelected )

    if _checkBoxes then:
        cocoaItem . createCheckBox
    checkBox := cocoaItem . checkBox
    if Assigned ( checkBox ) then:
        self . callback . GetItemCheckedAt ( row , checkedValue {%H-} )
        checkBox . setState ( checkedValue )
        checkBox . setHidden ( NOT ( ( checkedValue = NSOnState ) or isSelected ) )

    if self . styleHandler . isSupportIcon then:
        self . callback . GetItemImageAt ( row , 0 , lclImageIndex {%H-} )
        cocoaImage := self . callback . GetImageFromIndex ( lclImageIndex )
        cocoaItem . imageView . setImage ( cocoaImage )

    self . callback . GetItemTextAt ( row , 0 , lclText {%H-} )
    cocoaItem . textField . setStringValue ( StrToNSString ( lclText ) )

procedure TCocoaCollectionView . updateItemSize ( baseSize : NSSize ):
    self . styleHandler . onUpdateItemSize ( baseSize )
    NSCollectionViewFlowLayout ( self . collectionViewLayout ) . setItemSize ( self . itemSize )

procedure TCocoaCollectionView . updateItemLayout ( item : TCocoaCollectionItem ):
    self . styleHandler . onUpdateItemLayout ( item )
    TCocoaTextControlUtil . setLCLFont ( item . textField , lclGetTarget )

procedure TCocoaCollectionView . redrawVisibleItems:
    var
        item : NSCollectionViewItem
    for item in realVisibleItems ( self ) do:
        item . view . setNeedsDisplay_ ( True )

procedure TCocoaCollectionView . restoreFromStableSelection:
    if Assigned ( self . callback ) then:
        self . setSelectionIndexes ( self . callback . selectionIndexSet )

procedure TCocoaCollectionView . reloadData:
    if NOT Assigned ( self . callback ) then:
        Exit

    if NOT TCocoaListView ( self . callback . Owner ) . initializing then:
        inherited reloadData
        self . cancelPreviousPerformRequestsWithTarget_selector_object ( self , ObjcSelector ( 'restoreFromStableSelection' ) , nil )
        self . performSelector_withObject_afterDelay ( ObjcSelector ( 'restoreFromStableSelection' ) , nil , 0 )

procedure TCocoaCollectionView . selectOneItemByIndex ( index : Integer ; isSelected : Boolean ):
    var
        indexPath : NSIndexPath
        indexPaths : NSSet
    indexPath := NSIndexPath . indexPathForItem_inSection ( index , 0 )
    indexPaths := NSSet . setWithObject ( indexPath )

    if isSelected then:
        if NOT self . allowsMultipleSelection then:
            if NOT self . selectionIndexPaths . containsObject ( indexPath ) then:
                self . deselectAll ( self )
                self . collectionView_didDeselectItemsAtIndexPaths ( self , self . selectionIndexPaths )
        if NOT self . selectionIndexPaths . containsObject ( indexPath ) then:
            self . selectItemsAtIndexPaths_scrollPosition ( indexPaths , NSCollectionViewScrollPositionNone )
            self . collectionView_didSelectItemsAtIndexPaths ( self , indexPaths )
    else:
        if self . selectionIndexPaths . containsObject ( indexPath ) then:
            self . deselectItemsAtIndexPaths ( indexPaths )
            self . collectionView_didDeselectItemsAtIndexPaths ( self , indexPaths )

function TCocoaCollectionView . collectionView_numberOfItemsInSection ( collectionView : NSCollectionView ; section : NSInteger ) : NSInteger:
    Result := 0
    if Assigned ( self . callback ) then:
        Result := self . callback . ItemsCount

function TCocoaCollectionView . collectionView_itemForRepresentedObjectAtIndexPath ( collectionView : NSCollectionView ; indexPath : NSIndexPath ) : NSCollectionViewItem:
    var
        item : TCocoaCollectionItem Absolute Result
    Result := collectionView . makeItemWithIdentifier_forIndexPath ( NSSTR ( 'Cell' ) , indexPath )
    self . updateItemValue ( indexPath , item )
    self . updateItemLayout ( item )

function TCocoaCollectionView . collectionView_shouldChangeItemsAtIndexPaths_toHighlightState ( collectionView : NSCollectionView ; indexPaths : NSSet ; highlightState : NSCollectionViewItemHighlightState ) : NSSet:
    Result := indexPaths

// don't remove
procedure TCocoaCollectionView . collectionView_didChangeItemsAtIndexPaths_toHighlightState ( collectionView : NSCollectionView ; indexPaths : NSSet ; highlightState : NSCollectionViewItemHighlightState ):

// don't remove
procedure TCocoaCollectionView . collectionView_willDisplayItem_forRepresentedObjectAtIndexPath ( collectionView : NSCollectionView ; item : NSCollectionViewItem ; indexPath : NSIndexPath ):

// don't remove
procedure TCocoaCollectionView . collectionView_didEndDisplayingItem_forRepresentedObjectAtIndexPath ( collectionView : NSCollectionView ; item : NSCollectionViewItem ; indexPath : NSIndexPath ):

// don't remove
function TCocoaCollectionView . collectionView_shouldSelectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ) : NSSet:
    Result := indexPaths

procedure TCocoaCollectionView . collectionView_didSelectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ):
    var
        indexPath : NSIndexPath
        item : TCocoaCollectionItem
    for indexPath in indexPaths do:
        item := TCocoaCollectionItem ( self . itemAtIndexPath ( indexPath ) )
        if Assigned ( item ) then:
            item . setSelected ( True )
            item . textField . setToolTip ( item . textField . stringValue )
            if Assigned ( item . checkBox ) then:
                item . checkBox . setHidden ( False )
            item . view . setNeedsDisplay_ ( True )
        if Assigned ( self . callback ) then:
            self . callback . selectOne ( indexPath . item , True )

function TCocoaCollectionView . collectionView_shouldDeselectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ) : NSSet:
    Result := indexPaths

procedure TCocoaCollectionView . collectionView_didDeselectItemsAtIndexPaths ( collectionView : NSCollectionView ; indexPaths : NSSet ):
    var
        indexPath : NSIndexPath
        item : TCocoaCollectionItem
    for indexPath in indexPaths do:
        item := TCocoaCollectionItem ( self . itemAtIndexPath ( indexPath ) )
        if Assigned ( item ) then:
            item . setSelected ( False )
            item . textField . setToolTip ( nil )
            if Assigned ( item . checkBox ) then:
                item . checkBox . setHidden ( item . checkBox . state <> NSOnState )
            item . view . setNeedsDisplay_ ( True )
        if Assigned ( self . callback ) then:
            self . callback . selectOne ( indexPath . item , False )

procedure TCocoaCollectionView . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )

procedure TCocoaCollectionView . mouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaCollectionView . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaCollectionView . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

{ TCocoaWSListView_CollectionViewHandler }

constructor TCocoaWSListView_CollectionViewHandler . Create ( listView : TCocoaListView ):
    _listView := listView
    _collectionView := TCocoaCollectionView ( listView . documentView )

function TCocoaWSListView_CollectionViewHandler . getCallback : TLCLListViewCallback:
    Result := _collectionView . callback

procedure TCocoaWSListView_CollectionViewHandler . ColumnDelete ( const AIndex : Integer ):

function TCocoaWSListView_CollectionViewHandler . ColumnGetWidth ( const AIndex : Integer ; const AColumn : TListColumn ) : Integer:
    Result := - 1

procedure TCocoaWSListView_CollectionViewHandler . ColumnInsert ( const AIndex : Integer ; const AColumn : TListColumn ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnMove ( const AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetAlignment ( const AIndex : Integer ; const AColumn : TListColumn ; const AAlignment : TAlignment ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetAutoSize ( const AIndex : Integer ; const AColumn : TListColumn ; const AAutoSize : Boolean ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetCaption ( const AIndex : Integer ; const AColumn : TListColumn ; const ACaption : String ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetMaxWidth ( const AIndex : Integer ; const AColumn : TListColumn ; const AMaxWidth : Integer ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetMinWidth ( const AIndex : Integer ; const AColumn : TListColumn ; const AMinWidth : integer ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetWidth ( const AIndex : Integer ; const AColumn : TListColumn ; const AWidth : Integer ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetVisible ( const AIndex : Integer ; const AColumn : TListColumn ; const AVisible : Boolean ):

procedure TCocoaWSListView_CollectionViewHandler . ColumnSetSortIndicator ( const AIndex : Integer ; const AColumn : TListColumn ; const ASortIndicator : TSortIndicator ):

// when LCL call ItemDelete, the Item isn't Deleted at LCL
// delayed reload is necessary
procedure TCocoaWSListView_CollectionViewHandler . ItemDelete ( const AIndex : Integer ):
    _collectionView . reloadData

function TCocoaWSListView_CollectionViewHandler . ItemDisplayRect ( const AIndex , ASubItem : Integer ; ACode : TDisplayCode ) : TRect:
    var
        item : NSCollectionViewItem
        frame : NSRect
    Result := Bounds ( 0 , 0 , 0 , 0 )
    item := _collectionView . itemAtIndex ( AIndex )
    if NOT Assigned ( item ) then:
        Exit

    frame := item . view . frame
    case ACode of:
        drLabel:
            _listView . setCaptionFont ( item . textField . font )
            // to do: completely restore TFont
            _listView . getLCLControlCanvas . Font . Height := Round ( item . textField . font . pointSize )
            frame := item . textField . frame
            frame := item . view . convertRect_toView ( frame , _collectionView )
            _collectionView . styleHandler . onAdjustTextEditor ( _listView , frame )
        drIcon:
            frame := item . imageView . frame
            frame := item . view . convertRect_toView ( frame , _collectionView )

    Result := TCocoaTypeUtil . toRect ( frame )

procedure TCocoaWSListView_CollectionViewHandler . ItemExchange ( const ALV : TCustomListView ; AItem : TListItem ; const AIndex1 , AIndex2 : Integer ):
    // not supported yet

function TCocoaWSListView_CollectionViewHandler . ItemGetPosition ( const AIndex : Integer ) : TPoint:
    var
        rect : TRect
    rect := self . ItemDisplayRect ( AIndex , 0 , drBounds )
    Result := rect . TopLeft

function TCocoaWSListView_CollectionViewHandler . ItemGetState ( const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; out AIsSet : Boolean ) : Boolean:
    var
        lclcb : TLCLListViewCallback
    Result := false
    lclcb := getCallback
    if NOT Assigned ( lclcb ) then:
        Exit

    case AState of:
        lisSelected:
            Result := ( AIndex >= 0 ) and ( AIndex < _collectionView . numberOfItemsInSection ( 0 ) )
            AIsSet := lclcb . getItemStableSelection ( AIndex )

procedure TCocoaWSListView_CollectionViewHandler . ItemInsert ( const AIndex : Integer ; const AItem : TListItem ):
    var
        lclcb : TLCLListViewCallback
    lclcb := self . getCallback
    if NOT Assigned ( lclcb ) then:
        Exit

    if TCocoaListView ( lclcb . Owner ) . initializing then:
        Exit

    lclcb . selectionIndexSet . shiftIndexesStartingAtIndex_by ( AIndex , 1 )
    _collectionView . reloadData

procedure TCocoaWSListView_CollectionViewHandler . ItemSetChecked ( const AIndex : Integer ; const AItem : TListItem ; const AChecked : Boolean ):
    _collectionView . reloadData

procedure TCocoaWSListView_CollectionViewHandler . ItemSetImage ( const AIndex : Integer ; const AItem : TListItem ; const ASubIndex , AImageIndex : Integer ):
    _collectionView . reloadData

procedure TCocoaWSListView_CollectionViewHandler . ItemSetState ( const AIndex : Integer ; const AItem : TListItem ; const AState : TListItemState ; const AIsSet : Boolean ):
    var
        lclcb : TLCLListViewCallback
    lclcb := self . getCallback
    if NOT Assigned ( lclcb ) then:
        Exit

    case AState of:
        lisFocused , lisSelected:
            if lclcb . getItemStableSelection ( AIndex ) <> AIsSet then:
                _collectionView . selectOneItemByIndex ( AIndex , AIsSet )
                _collectionView . redrawVisibleItems

procedure TCocoaWSListView_CollectionViewHandler . ItemSetText ( const AIndex : Integer ; const AItem : TListItem ; const ASubIndex : Integer ; const AText : String ):
    _collectionView . reloadData

procedure TCocoaWSListView_CollectionViewHandler . ItemShow ( const AIndex : Integer ; const AItem : TListItem ; const PartialOK : Boolean ):
    var
        indexPaths : NSSet
    indexPaths := CocoaCollectionView . indexPathsWithOneIndex ( _collectionView , AIndex )
    _collectionView . scrollToItemsAtIndexPaths_scrollPosition ( indexPaths , NSCollectionViewScrollPositionTop )

// what is the function?
// never be called ???
function TCocoaWSListView_CollectionViewHandler . GetFocused : Integer:
    Result := self . GetSelection

function TCocoaWSListView_CollectionViewHandler . GetItemAt ( x , y : integer ) : Integer:
    var
        cocoaPoint : NSPoint
        indexPath : NSIndexPath
    Result := - 1
    cocoaPoint . x := x
    cocoaPoint . y := y
    indexPath := _collectionView . indexPathForItemAtPoint ( cocoaPoint )
    if Assigned ( indexPath ) then:
        Result := indexPath . item

function TCocoaWSListView_CollectionViewHandler . GetSelCount : Integer:
    Result := _collectionView . selectionIndexPaths . count

function TCocoaWSListView_CollectionViewHandler . GetSelection : Integer:
    var
        lclListView : TCustomListView
        lclItem : TListItem
    Result := - 1
    lclListView := TCustomListView ( _collectionView . lclGetTarget )
    if Assigned ( lclListView ) then:
        lclItem := lclListView . LastSelected
        if Assigned ( lclItem ) then:
            Result := lclItem . Index

function TCocoaWSListView_CollectionViewHandler . GetTopItem : Integer:
    var
        items : NSArray
        item : NSCollectionViewItem
    Result := - 1
    items := CocoaCollectionView . realVisibleItems ( _collectionView )
    if items . count > 0 then:
        item := NSCollectionViewItem ( items . firstObject )
        Result := _collectionView . indexPathForItem ( item ) . item

function TCocoaWSListView_CollectionViewHandler . GetVisibleRowCount : Integer:
    Result := CocoaCollectionView . realVisibleItems ( _collectionView ) . count

procedure TCocoaWSListView_CollectionViewHandler . SelectAll ( const AIsSet : Boolean ):
    if AIsSet then:
        _collectionView . selectAll ( _collectionView )
    else:
        _collectionView . deselectAll ( _collectionView )

procedure TCocoaWSListView_CollectionViewHandler . SetDefaultItemHeight ( const AValue : Integer ):

procedure TCocoaWSListView_CollectionViewHandler . SetImageList ( const AList : TListViewImageList ; const AValue : TCustomImageListResolution ):
    var
        lclcb : TLCLListViewCallback
        lvil : TListViewImageList
        iconSize : NSSize
    lclcb := getCallback
    if NOT Assigned ( lclcb ) then:
        Exit

    if NOT lclcb . GetImageListType ( lvil ) then:
        Exit

    if AList <> lvil then:
        Exit

    iconSize . Width := AValue . Width
    iconSize . Height := AValue . Height
    _collectionView . updateItemSize ( iconSize )

procedure TCocoaWSListView_CollectionViewHandler . SetItemsCount ( const Avalue : Integer ):
    _collectionView . reloadData

procedure TCocoaWSListView_CollectionViewHandler . SetProperty ( const AProp : TListViewProperty ; const AIsSet : Boolean ):
    var
        lclListView : TCustomListView
        index : Integer
    case AProp of:
        {lvpAutoArrange,}
        lvpCheckboxes:
            _collectionView . lclSetCheckBoxes ( AIsSet )
        {lvpHideSelection,
    lvpHotTrack,}
        lvpMultiSelect:
            _collectionView . setAllowsMultipleSelection ( AIsSet )
            if NOT AIsSet and ( _collectionView . selectionIndexPaths . count > 1 ) then:
                lclListView := TCustomListView ( _listView . lclGetTarget )
                if Assigned ( lclListView . ItemFocused ) then:
                    index := lclListView . ItemFocused . Index
                    _collectionView . deselectAll ( nil )
                    _collectionView . selectOneItemByIndex ( index , True )
        {lvpOwnerDraw,
    lvpReadOnly:
    lvpShowWorkAreas,
    lvpWrapText,
    lvpToolTips}

// scrollBars auto handled by NSCollectionView
procedure TCocoaWSListView_CollectionViewHandler . SetScrollBars ( const AValue : TScrollStyle ):

procedure TCocoaWSListView_CollectionViewHandler . SetSort ( const AType : TSortType ; const AColumn : Integer ; const ASortDirection : TSortDirection ):
    _collectionView . reloadData ( )

end.
