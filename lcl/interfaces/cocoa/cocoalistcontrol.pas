unit CocoaListControl

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}

interface

uses Classes , SysUtils , LCLType , Graphics , Controls , ComCtrls , StdCtrls , CocoaAll , CocoaPrivate , CocoaCommonCallback , CocoaGDIObjects

type
    {
    currently the following callbacks implement IListViewCallBack,
    need to be considered before modification:
    1. TLCLListViewCallback
    2. TLCLListBoxCallback
    3. TLCLCheckboxListCallback
  }

    { IListViewCallBack }

    IListViewCallBack = interface ( ICommonCallback ):
        function ItemsCount : Integer
        procedure GetRowHeight ( rowidx : Integer ; var height : Integer )
        function GetBorderStyle : TBorderStyle

        function GetImageListType ( out lvil : TListViewImageList ) : Boolean
        function GetItemTextAt ( ARow , ACol : Integer ; var Text : String ) : Boolean
        function GetItemCheckedAt ( row : Integer ; var CheckState : Integer ) : Boolean
        function GetItemImageAt ( ARow , ACol : Integer ; var imgIdx : Integer ) : Boolean
        function GetImageFromIndex ( imgIdx : Integer ) : NSImage

        procedure SetItemTextAt ( ARow , ACol : Integer ; const Text : String )
        procedure SetItemCheckedAt ( row : Integer ; CheckState : Integer )

        function selectionIndexSet : NSMutableIndexSet
        function checkedIndexSet : NSMutableIndexSet
        function shouldSelectionChange ( NewSel : Integer ) : Boolean
        function getItemStableSelection ( ARow : Integer ) : Boolean

        procedure ColumnClicked ( ACol : Integer )

        function drawItem ( row : Integer ; ctx : TCocoaContext ; const r : TRect ; state : TOwnerDrawState ) : Boolean
        function customDraw ( row : Integer ; col : Integer ; ctx : TCocoaContext ; state : TCustomDrawState ) : Boolean
        function isCustomDrawSupported : Boolean

    { TLCLListControlCallback }

    TLCLListControlCallback = class abstract ( TLCLCommonCallback , IListViewCallback ):
        private
        _selectionIndexSet : NSMutableIndexSet
        _checkedIndexSet : NSMutableIndexSet
        _mixedCheckedIndexSet : NSMutableIndexSet
        public
        constructor Create ( AOwner : NSObject ; ATarget : TWinControl ; AHandleFrame : NSView = nil ); override;
        destructor Destroy; override;
        function selectionIndexSet : NSMutableIndexSet; virtual;
        function checkedIndexSet : NSMutableIndexSet; virtual;
        function mixedCheckedIndexSet : NSMutableIndexSet; virtual;
        function getItemStableSelection ( ARow : Integer ) : Boolean; virtual;
        function getInternalCheckState ( row : Integer ; var CheckState : Integer ) : Boolean; virtual;
        procedure setInternalCheckState ( row : Integer ; CheckState : Integer ); virtual;
        public
        function ItemsCount : Integer; virtual; abstract;
        procedure GetRowHeight ( rowidx : Integer ; var height : Integer ); virtual; abstract;
        function GetBorderStyle : TBorderStyle; virtual; abstract;
        function GetImageListType ( out lvil : TListViewImageList ) : Boolean; virtual; abstract;
        function GetItemTextAt ( ARow , ACol : Integer ; var Text : String ) : Boolean; virtual; abstract;
        function GetItemImageAt ( ARow , ACol : Integer ; var imgIdx : Integer ) : Boolean; virtual; abstract;
        function GetImageFromIndex ( imgIdx : Integer ) : NSImage; virtual; abstract;
        procedure SetItemTextAt ( ARow , ACol : Integer ; const Text : String ); virtual; abstract;
        function GetItemCheckedAt ( row : Integer ; var CheckState : Integer ) : Boolean; virtual;
        procedure SetItemCheckedAt ( row : Integer ; CheckState : Integer ); virtual;
        function shouldSelectionChange ( NewSel : Integer ) : Boolean; virtual; abstract;
        procedure ColumnClicked ( ACol : Integer ); virtual; abstract;
        function drawItem ( row : Integer ; ctx : TCocoaContext ; const r : TRect ; state : TOwnerDrawState ) : Boolean; virtual; abstract;
        function customDraw ( row : Integer ; col : Integer ; ctx : TCocoaContext ; state : TCustomDrawState ) : Boolean; virtual; abstract;
        function isCustomDrawSupported : Boolean; virtual; abstract;

    {
    1. TCocoaTableListView related need to support
       TListView/TListBox/TCheckListBox, etc.
    2. the differences between these controls can be considered to be
       implemented in the callback.
    3. however, after careful consideration, we tried to keep the original
       intention of the callback, and added TCocoaTableViewProcessor to
       isolate these differences.
  }
    { TCocoaTableViewProcessor }

    TCocoaTableViewProcessor = class:
        function isInitializing ( tv : NSTableView ) : Boolean; virtual; abstract;
        function getLCLControlCanvas ( tv : NSTableView ) : TCanvas; virtual; abstract;
        procedure onReloadData ( tv : NSTableView ); virtual; abstract;
        procedure onSelectionChanged ( tv : NSTableView ); virtual; abstract;
        procedure onOwnerDrawItem ( rowView : NSView ); virtual abstract;

    { TCocoaTableListControlProcessor }

    TCocoaTableListControlProcessor = class ( TCocoaTableViewProcessor ):
        protected
        function getCallback ( tv : NSTableView ) : TLCLListControlCallback
        public
        procedure onReloadData ( tv : NSTableView ); override;
        procedure onOwnerDrawItem ( rowView : NSView ); override;

    { TCocoaListControlStringList }

    TCocoaListControlStringList = class ( TStringList ):
        protected
        procedure Changed; override;
        public
        Owner : NSTableView
        // some notificaitons (i.e. selection change)
        // should not be passed to LCL while clearing
        isClearing : Boolean
        constructor Create ( AOwner : NSTableView )
        procedure Clear; override;

implementation

{ TLCLListControlCallback }

constructor TLCLListControlCallback . Create ( AOwner : NSObject ; ATarget : TWinControl ; AHandleFrame : NSView ):
    inherited
    _selectionIndexSet := NSMutableIndexSet . new
    _checkedIndexSet := NSMutableIndexSet . new
    _mixedCheckedIndexSet := NSMutableIndexSet . new

destructor TLCLListControlCallback . Destroy:
    _selectionIndexSet . release
    _checkedIndexSet . release
    _mixedCheckedIndexSet . release
    inherited Destroy

function TLCLListControlCallback . selectionIndexSet : NSMutableIndexSet:
    Result := _selectionIndexSet

function TLCLListControlCallback . checkedIndexSet : NSMutableIndexSet:
    Result := _checkedIndexSet

function TLCLListControlCallback . mixedCheckedIndexSet : NSMutableIndexSet:
    Result := _mixedCheckedIndexSet

function TLCLListControlCallback . getInternalCheckState ( row : Integer ; var CheckState : Integer ) : Boolean:
    var
        checkStateArray : array [ Boolean ] of Integer = ( NSOffState , NSOnState )
        mixStateArray : array [ Boolean ] of Integer = ( NSOffState , NSMixedState )
    CheckState := checkStateArray [ self . checkedIndexSet . containsIndex ( row ) ]
    if CheckState = NSOffState then:
        CheckState := mixStateArray [ self . mixedCheckedIndexSet . containsIndex ( row ) ]
    Result := true

procedure TLCLListControlCallback . setInternalCheckState ( row : Integer ; CheckState : Integer ):
    case CheckState of:
        NSOnState:
            self . checkedIndexSet . addIndex ( row )
            self . mixedCheckedIndexSet . removeIndex ( row )
        NSMixedState:
            self . checkedIndexSet . removeIndex ( row )
            self . mixedCheckedIndexSet . addIndex ( row )
        else:
            self . checkedIndexSet . removeIndex ( row )
            self . mixedCheckedIndexSet . removeIndex ( row )

function TLCLListControlCallback . GetItemCheckedAt ( row : Integer ; var CheckState : Integer ) : Boolean:
    Result := self . getInternalCheckState ( row , CheckState )

procedure TLCLListControlCallback . SetItemCheckedAt ( row : Integer ; CheckState : Integer ):
    self . setInternalCheckState ( row , CheckState )

function TLCLListControlCallback . getItemStableSelection ( ARow : Integer ) : Boolean:
    Result := selectionIndexSet . containsIndex ( ARow )

{ TCocoaTableListControlProcessor }

function TCocoaTableListControlProcessor . getCallback ( tv : NSTableView ) : TLCLListControlCallback:
    Result := TLCLListControlCallback ( tv . lclGetCallback . GetCallbackObject )

procedure TCocoaTableListControlProcessor . onReloadData ( tv : NSTableView ):
    tv . cancelPreviousPerformRequestsWithTarget_selector_object ( tv , ObjcSelector ( 'restoreFromStableSelection' ) , nil )
    tv . performSelector_withObject_afterDelay ( ObjcSelector ( 'restoreFromStableSelection' ) , nil , 0 )

procedure TCocoaTableListControlProcessor . onOwnerDrawItem ( rowView : NSView ):
    TCocoaViewUtil . hideAllSubviews ( rowView )

{ TCocoaListControlStringList }

procedure TCocoaListControlStringList . Changed:
    inherited Changed
    Owner . reloadData

constructor TCocoaListControlStringList . Create ( AOwner : NSTableView ):
    Owner := AOwner
    inherited Create

procedure TCocoaListControlStringList . Clear:
    isClearing := true
    try:
        inherited Clear
    finally:
        isClearing := false

end.
