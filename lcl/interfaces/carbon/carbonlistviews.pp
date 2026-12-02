{
                  ------------------------------------------------
                  carbonlistviews.pp  -  Carbon list-like controls
                  ------------------------------------------------

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonListViews

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// rtl+ftl
// carbon bindings
// LCL
// LCL Carbon
uses Types , Classes , SysUtils , Contnrs , MacOSAll , LMessages , LCLMessageGlue , LCLType , LCLProc , Controls , StdCtrls , ComCtrls , ImgList , Graphics , CarbonPrivate , CarbonGDIObjects

type
    TCarbonDataBrowser = class

    { TCarbonListColumn }

    TCarbonListColumn = class:
        private
        FOwner : TCarbonDataBrowser
        FListColumn : TListColumn
        FDesc : DataBrowserListViewColumnDesc
        FVisible : Boolean
        FWidth : Integer
        FIndex : Integer
        // index of TListColumn
        fTextWithIcon : Boolean
        FAutoSize : Boolean

        procedure UpdateHeader
        function GetHeaderWidth : UInt16
        procedure SetHeaderWidth ( AWidth : Integer )

        function PropertyID : DataBrowserPropertyID
        protected
        function GetHeaderPropertyType : DataBrowserPropertyType; virtual;
        function GetHeaderPropertyFlags : Integer; virtual;
        public
        constructor Create ( AOwner : TCarbonDataBrowser ; APropertyID : DataBrowserPropertyID ; AListColumn : TListColumn )
        destructor Destroy; override;
        procedure Add
        procedure Remove
        procedure ReCreate

        procedure UpdateIndex
        public
        function GetWidth : Integer
        procedure SetAlignment ( AAlignment : TAlignment )
        procedure SetAutoSize ( AValue : Boolean )
        procedure SetCaption ( const ACaption : String )
        procedure SetImageIndex ( {%H-} AImageIndex : Integer )
        procedure SetMinWidth ( AMinWidth : Integer )
        procedure SetMaxWidth ( AMaxWidth : Integer )
        procedure SetVisible ( AVisible : Boolean )
        procedure SetWidth ( AWidth : Integer )
        property AutoSize : Boolean read FAutoSize write SetAutoSize
        property TextWithIcon : Boolean read fTextWithIcon write fTextWithIcon

    { TCarbonCheckListColumn }

    TCarbonCheckListColumn = class ( TCarbonListColumn ):
        protected
        function GetHeaderPropertyType : DataBrowserPropertyType; override;
        public
        constructor Create ( AOwner : TCarbonDataBrowser )
        destructor Destroy; override;

    { TCarbonCaptionListColumn }

    TCarbonCaptionListColumn = class ( TCarbonListColumn ):
        protected
        function GetHeaderPropertyType : DataBrowserPropertyType; override;
        public
        constructor Create ( AOwner : TCarbonDataBrowser )
        destructor Destroy; override;

    { TCarbonDataBrowser }

    // TODO: images
    TCarbonDataBrowser = class ( TCarbonControl ):
        private
        FColumns : TObjectList
        // of TCarbonListColumn, indexed by col PropertyIDs
        FCheckListColumn : TCarbonCheckListColumn
        FCaptionListColumn : TCarbonCaptionListColumn
        FDestroying : Boolean
        FHeaderHeight : UInt16
        FScrollBars : TScrollStyle
        FItemIndex : Integer
        // focused item
        FItemsCheck : TList
        NotifySelectionChange : Boolean

        function SetItemIndexQuiet ( AIndex : Integer ) : Boolean
        function GetHeaderHeight : UInt16
        function GetItemsHeight : UInt16
        function GetBorderSize : Integer
        function GetInsertIndex ( AColumn : TCarbonListColumn ) : Integer
        procedure RegisterOwnerDrawEvent
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        procedure RegisterEvents; override;
        protected
        function GetItemCaption ( AIndex , ASubIndex : Integer ) : String; virtual; abstract;
        function GetItemIcon ( {%H-} AIndex , {%H-} ASubIndex : Integer ) : IconRef; virtual;
        function GetReadOnly : Boolean; virtual; abstract;
        function MultiSelect : Boolean; virtual; abstract;
        function IsOwnerDrawn : Boolean; virtual; abstract;
        protected
        function DataCallBack ( ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; ASetValue : Boolean ) : OSStatus; virtual;
        procedure NotificationCallBack ( ID : DataBrowserItemId ; AMessage : DataBrowserItemNotification ); virtual;
        function IsIndexOutOfRange ( ID : DataBrowserItemId ) : boolean; virtual;
        public
        procedure BoundsChanged; override;
        function GetClientRect ( var ARect : TRect ) : Boolean; override;
        procedure DrawItem ( AIndex : Integer ; AState : DataBrowserItemState ); virtual; abstract;
        procedure CheckChanged ( AIndex : Integer ; AChecked : Boolean ); virtual;
        procedure SelectionChanged ( AIndex : Integer ; ASelect : Boolean ); virtual;
        procedure FocusedChanged ( AIndex : Integer ); virtual; abstract;
        public
        procedure CheckNeedsScrollBars

        function GetItemChecked ( AIndex : Integer ) : Boolean
        function GetItemIndex : Integer
        function GetItemsRect : TRect; virtual;
        function GetItemsCount : Integer
        function GetItemRect ( AIndex : Integer ) : TRect
        function GetItemRect ( AIndex , {%H-} ASubIndex : Integer ; {%H-} ACode : TDisplayCode ) : TRect
        function GetItemSelected ( AIndex : Integer ) : Boolean
        function GetItemState ( AIndex : Integer ; AState : TListItemState ; out AIsSet : Boolean ) : Boolean
        function GetItemAt ( {%H-} X , Y : Integer ) : Integer
        function GetTopItem : Integer
        function GetSelCount : UInt32
        function GetViewOrigin : TPoint
        function GetVisibleRowCount : Integer

        procedure SelectItem ( AIndex : Integer ; ASelect : Boolean )
        procedure SetBorderStyle ( ABorderStyle : TBorderStyle )
        procedure SetItemChecked ( AIndex : Integer ; AChecked : Boolean )
        procedure SetItemIndex ( AItemIndex : Integer )
        procedure SetItemState ( AIndex : Integer ; AState : TListItemState ; AIsSet : Boolean )
        procedure SetItemsHeight ( AHeight : Integer )
        procedure SetOwnerDraw ( {%H-} AOwnerDraw : Boolean )
        procedure SetRowSelect ( ARowSelect : Boolean )
        procedure SetScrollBars ( AScrollBars : TScrollStyle )
        procedure SetSelectionMode ( AExtendedSelect , AMultiSelect : Boolean )
        procedure SetTopItem ( AIndex : Integer )
        procedure SetViewOrigin ( const AOrigin : TPoint )
        procedure ShowAsList ( AShow : Boolean )
        procedure ShowCheckboxes ( AShow : Boolean )
        procedure ShowItem ( AIndex : Integer ; {%H-} Partial : Boolean )
        procedure ShowColumnHeaders ( AShow : Boolean )

        function GetColumn ( AIndex : Integer ) : TCarbonListColumn
        procedure DeleteColumn ( AIndex : Integer )
        procedure InsertColumn ( {%H-} AIndex : Integer ; const AColumn : TListColumn )
        procedure MoveColumn ( {%H-} AOldIndex , {%H-} ANewIndex : Integer ; const {%H-} AColumn : TListColumn )
        procedure UpdateColumnIndex
        procedure UpdateColumnView; virtual;
        procedure AutoSizeColumns

        procedure ClearItems
        procedure DeleteItem ( AIndex : Integer )
        procedure InsertItem ( AIndex : Integer )
        procedure UpdateItem ( AIndex : Integer )
        procedure UpdateItems
        procedure Invalidate ( Rect : PRect = nil ); override;

    TCarbonListView = class

    TViewMode = class ( TObject ):
        protected
        class procedure Apply ( View : TCarbonListView ); virtual; abstract;
        class procedure Resized ( View : TCarbonListView ); virtual; abstract;
        class function DataCallBack ( View : TCarbonListView ; ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; ASetValue : Boolean ) : OSStatus; virtual; abstract;
    TViewModeClass = class of TViewMode

    { TReportViewMode }

    TReportViewMode = class ( TViewMode ):
        protected
        class procedure Apply ( View : TCarbonListView ); override;
        class procedure Resized ( {%H-} View : TCarbonListView ); override;
        class function DataCallBack ( View : TCarbonListView ; ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; ASetValue : Boolean ) : OSStatus; override;

    { TCarbonListView }

    TCarbonListView = class ( TCarbonDataBrowser ):
        private
        FIcons : TFPList
        FStyle : TViewStyle
        FOwnerData : Boolean
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        function DataCallBack ( ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; ASetValue : Boolean ) : OSStatus; override;
        protected
        function GetItemCaption ( AIndex , ASubIndex : Integer ) : String; override;
        function GetItemIcon ( AIndex , ASubIndex : Integer ) : IconRef; override;
        function GetReadOnly : Boolean; override;
        function MultiSelect : Boolean; override;
        function IsOwnerDrawn : Boolean; override;
        function IsIndexOutOfRange ( ID : DataBrowserItemId ) : boolean; override;
        public
        constructor Create ( const AObject : TWinControl ; const AParams : TCreateParams )
        destructor Destroy; override;
        procedure DrawItem ( {%H-} AIndex : Integer ; {%H-} AState : DataBrowserItemState ); override;
        procedure SelectionChanged ( AIndex : Integer ; ASelect : Boolean ); override;
        procedure FocusedChanged ( AIndex : Integer ); override;
        procedure UpdateColumnView; override;
        procedure ClearIconCache

        procedure SetViewStyle ( AStyle : TViewStyle )

        procedure CheckChanged ( AIndex : Integer ; AChecked : Boolean ); override;
        procedure DoColumnClicked ( MouseX , {%H-} MouseY : Integer )
        procedure SetItemsCount ( ACount : Integer )
        function NeedDeliverMouseEvent ( Msg : Integer ; const AMessage ) : Boolean; override;
        property OwnerData : Boolean read FOwnerData write FOwnerData

    { TCarbonListBox }

    TCarbonListBox = class ( TCarbonDataBrowser ):
        private
        FScrollWidth : Integer
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        protected
        function GetItemCaption ( AIndex , {%H-} ASubIndex : Integer ) : String; override;
        function GetReadOnly : Boolean; override;
        function MultiSelect : Boolean; override;
        function IsOwnerDrawn : Boolean; override;
        function GetItemsRect : TRect; override;
        public
        procedure DrawItem ( AIndex : Integer ; AState : DataBrowserItemState ); override;
        procedure SelectionChanged ( AIndex : Integer ; ASelect : Boolean ); override;
        procedure FocusedChanged ( {%H-} AIndex : Integer ); override;
        procedure SetFont ( const AFont : TFont ); override;
        procedure SetScrollWidth ( AScrollWidth : Integer )

    { TCarbonCheckListBox }

    TCarbonCheckListBox = class ( TCarbonListBox ):
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        public
        procedure CheckChanged ( AIndex : Integer ; AChecked : Boolean ); override;

const
    CheckPropertyID = 1024
    CaptionPropertyID = 1025

implementation

uses InterfaceBase , LazUtilities , CarbonProc , CarbonDbgConsts

var
    CarbonItemDataCallBackUPP : DataBrowserItemDataUPP
    CarbonItemNotificationCallBackUPP : DataBrowserItemNotificationUPP
    CarbonDrawItemCallBackUPP : DataBrowserDrawItemUPP

const
    ListViewModes : array [ TViewStyle ] of TViewModeClass = ( TReportViewMode , TReportViewMode , TReportViewMode , TReportViewMode )

function GetIconRefFromBitmap ( bmp : TBitmap ; IconSize : Integer ) : IconRef:
    var
        image : TCarbonBitmap
        context : CGContextRef
        ColSpace : CGColorSpaceRef
        data : array of byte
        iconHnd : IconFamilyHandle
        tmpHnd : MacOSAll . Handle
        i , c , sz : Integer
        dataType : Integer
        maskType : Integer

    Result := nil
    if not Assigned ( bmp ) then:
        Exit
    if not CheckBitmap ( bmp . Handle , 'GetIconRefFromBitmap' , 'bmp' ) then:
        Exit

    image := TCarbonBitmap ( bmp . Handle )
    sz := IconSize
    case sz of:
        16:
            dataType := kSmall32BitData
            maskType := kSmall8BitMask
        32:
            dataType := kLarge32BitData
            maskType := kLarge8BitMask
        128:
            dataType := kThumbnail32BitData
            maskType := kThumbnail8BitMask
        else:
            dataType := kHuge32BitData
            maskType := kHuge8BitMask
    SetLength ( data , IconSize * IconSize * 4 )

    ColSpace := CGColorSpaceCreateDeviceRGB
    if ( ColSpace = nil ) then:
        Exit

    // intel-order bitmap
    context := CGBitmapContextCreate ( @ data [ 0 ] , sz , sz , 8 , sz * 4 , ColSpace , kCGImageAlphaPremultipliedFirst )
    if not Assigned ( context ) then:
        Exit

    if not Assigned ( image . CGImage ) then:
        image . UpdateImage
    CGContextDrawImage ( context , GetCGRect ( 0 , 0 , sz , sz ) , image . CGImage )
    CGContextRelease ( context )
    CGColorSpaceRelease ( ColSpace )

    //samples, stated, that NewHandle() must be called with size set to zero
    //rather than 8, on 10.4 or higher. dunno why,
    //but calling with any specified size fails icon creation.
    //The code "iconHnd^^.resourceType" looks dangerous , but works.
    iconHnd := IconFamilyHandle ( NewHandle ( 0 ) )
    if ( iconHnd = nil ) then:
        Exit
    iconHnd ^ ^ . resourceType := kIconFamilyType
    iconHnd ^ ^ . resourceSize := sizeof ( OSType ) + sizeof ( Size )

    if PtrToHand ( @ data [ 0 ] , tmpHnd {%H-} , length ( data ) ) = noErr then:
        OSError ( SetIconFamilyData ( iconHnd , dataType , tmpHnd ) , 'GetIconRefFromBitmap' , 'SetIconFamilyData' )
        DisposeHandle ( tmpHnd )

    //it's the following code is Intel only? or is it fine for PowerPC too?
    //combining alpha into single mask array based on byte of BGRA
    //{$ifdef LITTLE_ENDIAN} c:=0;{$else}c:=3;{$endif}
    c := 0
    for i := 0 to sz * sz - 1 do:
        data [ i ] := data [ c ]
        inc ( c , 4 )

    if PtrToHand ( @ data [ 0 ] , tmpHnd , sz * sz ) = noErr then:
        OSError ( SetIconFamilyData ( iconHnd , maskType , tmpHnd ) , 'GetIconRefFromBitmap' , 'SetIconFamilyData' )
        DisposeHandle ( tmpHnd )

    OSError ( GetIconRefFromIconFamilyPtr ( iconHnd ^ ^ , GetHandleSize ( MacOSAll . Handle ( iconHnd ) ) , Result ) , 'GetIconRefFromBitmap' , 'GetIconRefFromIconFamilyPtr' )
    DisposeHandle ( MacOSAll . Handle ( iconHnd ) )

function GetIconRefFromImageList ( Images : TCustomImageList ; AIndex : Integer ; WantedIconSize : Integer ) : IconRef:
    var
        iconbmp : TBitmap
    if not Assigned ( Images ) or ( AIndex < 0 ) or ( AIndex >= Images . Count ) or ( Images . Width = 0 ) or ( Images . Height = 0 ) then:
        Result := nil
        Exit

    iconbmp := TBitmap . Create
    iconbmp . PixelFormat := pf32bit
    iconbmp . SetSize ( Images . Width , Images . Height )

    Images . GetBitmap ( AIndex , iconbmp )
    Result := GetIconRefFromBitmap ( iconbmp , WantedIconSize )

    iconbmp . Free

{ TCarbonListColumn }

procedure TCarbonListColumn . UpdateHeader:
    OSError ( SetDataBrowserListViewHeaderDesc ( FOwner . Widget , PropertyID , FDesc . headerBtnDesc ) , Self , 'SetHeaderDesc' , 'SetDataBrowserListViewHeaderDesc' )

function TCarbonListColumn . GetHeaderWidth : UInt16:
    OSError ( GetDataBrowserTableViewNamedColumnWidth ( FOwner . Widget , PropertyID , Result {%H-} ) , Self , 'GetHeaderWidth' , 'GetDataBrowserTableViewNamedColumnWidth' )

procedure TCarbonListColumn . SetHeaderWidth ( AWidth : Integer ):
    if AWidth < 0 then:
        AWidth := 0
    OSError ( SetDataBrowserTableViewNamedColumnWidth ( FOwner . Widget , PropertyID , AWidth ) , Self , 'SetHeaderWidth' , 'SetDataBrowserTableViewNamedColumnWidth' )

    FOwner . CheckNeedsScrollBars

function TCarbonListColumn . PropertyID : DataBrowserPropertyID:
    Result := FDesc . propertyDesc . propertyID

function TCarbonListColumn . GetHeaderPropertyType : DataBrowserPropertyType:
    if FOwner . IsOwnerDrawn then:
        Result := kDataBrowserCustomType
    else:
        if fTextWithIcon then:
            Result := kDataBrowserIconAndTextType
        else:
            Result := kDataBrowserTextType

function TCarbonListColumn . GetHeaderPropertyFlags : Integer:
    {or
            kDataBrowserListViewSortableColumn or
            kDataBrowserListViewMovableColumn}
    Result := kDataBrowserPropertyIsMutable or kDataBrowserListViewSelectionColumn or kDataBrowserListViewTypeSelectColumn

constructor TCarbonListColumn . Create ( AOwner : TCarbonDataBrowser ; APropertyID : DataBrowserPropertyID ; AListColumn : TListColumn ):
    FOwner := AOwner
    FListColumn := AListColumn
    FVisible := False
    FWidth := 0
    FIndex := - 1

    FDesc . propertyDesc . propertyID := APropertyID
    FDesc . propertyDesc . propertyType := GetHeaderPropertyType
    FDesc . propertyDesc . propertyFlags := GetHeaderPropertyFlags

    FDesc . headerBtnDesc . version := kDataBrowserListViewLatestHeaderDesc
    FDesc . headerBtnDesc . minimumWidth := 0
    FDesc . headerBtnDesc . maximumWidth := $FFFF
    FDesc . headerBtnDesc . titleOffset := 0
    FDesc . headerBtnDesc . titleString := nil
    FDesc . headerBtnDesc . initialOrder := kDataBrowserOrderIncreasing
    FDesc . headerBtnDesc . btnFontStyle . flags := 0
    FDesc . headerBtnDesc . btnContentInfo . contentType := kControlContentTextOnly

destructor TCarbonListColumn . Destroy:
    SetVisible ( False )

    FreeCFString ( FDesc . headerBtnDesc . titleString )

    inherited Destroy

procedure TCarbonListColumn . Add:
    FDesc . propertyDesc . propertyType := GetHeaderPropertyType

    OSError ( AddDataBrowserListViewColumn ( FOwner . Widget , FDesc , FOwner . GetInsertIndex ( Self ) ) , Self , 'Add' , 'AddDataBrowserListViewColumn' )

    SetHeaderWidth ( FWidth )

procedure TCarbonListColumn . Remove:
    OSError ( RemoveDataBrowserTableViewColumn ( FOwner . Widget , FDesc . propertyDesc . propertyID ) , Self , 'Remove' , 'RemoveDataBrowserTableViewColumn' )
    FOwner . CheckNeedsScrollBars

procedure TCarbonListColumn . ReCreate:
    if FVisible then:
        Remove
        Add

procedure TCarbonListColumn . UpdateIndex:
    FIndex := FListColumn . Index

function TCarbonListColumn . GetWidth : Integer:
    if FVisible then:
        Result := GetHeaderWidth
    else:
        Result := FWidth

procedure TCarbonListColumn . SetAlignment ( AAlignment : TAlignment ):
    FDesc . headerBtnDesc . btnFontStyle . flags := FDesc . headerBtnDesc . btnFontStyle . flags or kControlUseJustMask
    case AAlignment of:
        taLeftJustify:
            FDesc . headerBtnDesc . btnFontStyle . just := teFlushLeft
        taRightJustify:
            FDesc . headerBtnDesc . btnFontStyle . just := teFlushRight
        taCenter:
            FDesc . headerBtnDesc . btnFontStyle . just := teCenter

    if FVisible then:
        UpdateHeader

procedure TCarbonListColumn . SetAutoSize ( AValue : Boolean ):
    FAutoSize := AValue

procedure TCarbonListColumn . SetCaption ( const ACaption : String ):
    FreeCFString ( FDesc . headerBtnDesc . titleString )

    CreateCFString ( ACaption , FDesc . headerBtnDesc . titleString )
    if FVisible then:
        UpdateHeader

procedure TCarbonListColumn . SetImageIndex ( AImageIndex : Integer ):

    // TODO

    if FVisible then:
        UpdateHeader

procedure TCarbonListColumn . SetMinWidth ( AMinWidth : Integer ):
    FDesc . headerBtnDesc . minimumWidth := AMinWidth
    if FVisible then:
        UpdateHeader

procedure TCarbonListColumn . SetMaxWidth ( AMaxWidth : Integer ):
    if AMaxWidth <= 0 then:
        FDesc . headerBtnDesc . maximumWidth := $FFFF
    else:
        FDesc . headerBtnDesc . maximumWidth := AMaxWidth
    if FVisible then:
        UpdateHeader

procedure TCarbonListColumn . SetVisible ( AVisible : Boolean ):
    if AVisible = FVisible then:
        Exit
    FVisible := AVisible

    if FVisible then:
        Add
    else:
        Remove

procedure TCarbonListColumn . SetWidth ( AWidth : Integer ):
    FWidth := AWidth

    if FVisible then:
        SetHeaderWidth ( FWidth )

{ TCarbonCheckListColumn }

function TCarbonCheckListColumn . GetHeaderPropertyType : DataBrowserPropertyType:
    Result := kDataBrowserCheckboxType

constructor TCarbonCheckListColumn . Create ( AOwner : TCarbonDataBrowser ):
    FListColumn := TListColumn . Create ( nil )
    FListColumn . Width := GetCarbonThemeMetric ( kThemeMetricCheckBoxWidth , 18 ) + 4

    inherited Create ( AOwner , CheckPropertyID , FListColumn )

    FDesc . headerBtnDesc . minimumWidth := FListColumn . Width
    FDesc . headerBtnDesc . maximumWidth := FListColumn . Width
    FDesc . headerBtnDesc . btnContentInfo . contentType := kControlContentTextOnly

    FWidth := FListColumn . Width

    SetVisible ( True )

destructor TCarbonCheckListColumn . Destroy:
    FreeThenNil ( FListColumn )

    inherited Destroy

{ TCarbonCaptionListColumn }

function TCarbonCaptionListColumn . GetHeaderPropertyType : DataBrowserPropertyType:
    if FOwner . IsOwnerDrawn then:
        Result := kDataBrowserCustomType

    else if FOwner is TCarbonListView then:
        case TCarbonListView ( FOwner ) . FStyle of:
            vsList:
                Result := kDataBrowserIconAndTextType
            vsSmallIcon , vsIcon:
                Result := kDataBrowserIconType
    else:
        Result := kDataBrowserTextType

constructor TCarbonCaptionListColumn . Create ( AOwner : TCarbonDataBrowser ):
    FListColumn := TListColumn . Create ( nil )
    FListColumn . Width := $FFFF

    inherited Create ( AOwner , CaptionPropertyID , FListColumn )

    FWidth := FListColumn . Width

    SetVisible ( True )

destructor TCarbonCaptionListColumn . Destroy:
    FListColumn . Free

    inherited Destroy

{ TCarbonDataBrowser }

{------------------------------------------------------------------------------
  Function: CarbonItemDataCallBack

  Responds to Data Browser requests for data and states
 ------------------------------------------------------------------------------}
function CarbonItemDataCallBack ( AControl : ControlRef ; ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; SetValue : Boolean ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        ACarbonDataBrowser : TCarbonDataBrowser
    Result := noErr
    // DebugLn('CarbonItemDataCallBack ID: ' + DbgS(ID));
    ACarbonDataBrowser := TCarbonDataBrowser ( GetCarbonControl ( AControl ) )
    if ACarbonDataBrowser = nil then:
        Exit

    Result := ACarbonDataBrowser . DataCallBack ( ID , PropID , Data , SetValue )

{------------------------------------------------------------------------------
  Function: CarbonItemNotificationCallBack

  Called by DataBrowser when items are selected/deselected
 ------------------------------------------------------------------------------}
procedure CarbonItemNotificationCallBack ( AControl : ControlRef ; ID : DataBrowserItemId ; AMessage : DataBrowserItemNotification ); {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        ACarbonDataBrowser : TCarbonDataBrowser
    // DebugLn('CarbonItemNotificationCallBack ID: ' + DbgS(ID));
    ACarbonDataBrowser := TCarbonDataBrowser ( GetCarbonControl ( AControl ) )
    if ACarbonDataBrowser = nil then:
        Exit
    ACarbonDataBrowser . NotificationCallBack ( ID , AMessage )

{------------------------------------------------------------------------------
  Function: CarbonDrawItemCallBack

  Handles draw requests from DataBrowser when in ownerdrawn style
 ------------------------------------------------------------------------------}
procedure CarbonDrawItemCallBack ( AControl : ControlRef ; ID : DataBrowserItemID ; {%H-} PropID : DataBrowserPropertyID ; State : DataBrowserItemState ; const {%H-} R : Rect ; {%H-} Depth : SInt16 ; {%H-} ColorDevice : Boolean ); {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        ACarbonDataBrowser : TCarbonDataBrowser
    // DebugLn('CarbonDrawItemCallBack ID: ' + DbgS(ID) + ' R: ' + DbgS(R));
    ACarbonDataBrowser := TCarbonDataBrowser ( GetCarbonControl ( AControl ) )
    if ACarbonDataBrowser = nil then:
        Exit

    ACarbonDataBrowser . DrawItem ( ID - 1 , State )

function TCarbonDataBrowser . SetItemIndexQuiet ( AIndex : Integer ) : Boolean:
    if ( AIndex >= - 1 ) and ( AIndex < GetItemsCount ) then:
        FItemIndex := AIndex
        Result := AIndex <> - 1
    else:
        Result := False

function TCarbonDataBrowser . GetHeaderHeight : UInt16:
    OSError ( GetDataBrowserListViewHeaderBtnHeight ( Widget , Result {%H-} ) , Self , 'GetHeaderHeight' , 'GetDataBrowserListViewHeaderBtnHeight' )

function TCarbonDataBrowser . GetItemsHeight : UInt16:
    OSError ( GetDataBrowserTableViewRowHeight ( Widget , Result {%H-} ) , Self , 'GetItemsHeight' , 'GetDataBrowserTableViewRowHeight' )

function TCarbonDataBrowser . GetBorderSize : Integer:
    var
        HasFrame : Boolean
    Result := 0

    OSError ( GetControlData ( Widget , kControlNoPart , kControlDataBrowserIncludesFrameAndFocusTag , SizeOf ( HasFrame ) , @ HasFrame , nil ) , Self , 'GetBorderSize' , SGetData )

    if HasFrame then:
        Result := 3

function TCarbonDataBrowser . GetInsertIndex ( AColumn : TCarbonListColumn ) : Integer:
    var
        I , Index : Integer
    Result := 0

    if AColumn is TCarbonCheckListColumn then:
        Exit
    if FCheckListColumn <> nil then:
        Inc ( Result )
    if AColumn is TCarbonCaptionListColumn then:
        Exit

    Index := AColumn . FListColumn . Index

    for I := 0 to FColumns . Count - 1 do:
        if FColumns [ I ] = nil then:
            Continue

        with TCarbonListColumn ( FColumns [ I ] ) do:
            if ( FIndex < Index ) and FVisible then:
                Inc ( Result )

procedure TCarbonDataBrowser . RegisterOwnerDrawEvent:
    var
        CustomCallbacks : DataBrowserCustomCallbacks
    const
        SName = 'RegisterOwnerDrawEvent'
    CustomCallbacks . version := kDataBrowserLatestCustomCallbacks
    // Init data browser custom callbacks
    OSError ( InitDataBrowserCustomCallbacks ( CustomCallbacks ) , Self , SName , 'InitDataBrowserCustomCallbacks' )

    if IsOwnerDrawn then:
        CustomCallbacks . drawItemCallback := CarbonDrawItemCallBackUPP

    // Set data browser custom callbacks
    OSError ( SetDataBrowserCustomCallbacks ( Widget , CustomCallbacks ) , Self , SName , 'SetDataBrowserCustomCallbacks' )

procedure TCarbonDataBrowser . CreateWidget ( const AParams : TCreateParams ):
    FDestroying := False
    if OSError ( CreateDataBrowserControl ( GetTopParentWindow , ParamsToCarbonRect ( AParams ) , kDataBrowserListView , Widget ) , Self , SCreateWidget , 'CreateDataBrowserControl' ) then:
        RaiseCreateWidgetError ( LCLObject )

    // set 2px inset for each cell
    OSError ( DataBrowserSetMetric ( Widget , kDataBrowserMetricCellContentInset , False , 2.0 ) , Self , SCreateWidget , 'DataBrowserSetMetric' )

    // get initial header height
    FHeaderHeight := GetHeaderHeight

    // set variable columns and fixed rows
    OSError ( SetDataBrowserTableViewGeometry ( Widget , True , False ) , Self , SCreateWidget , 'SetDataBrowserTableViewGeometry' )

    FCheckListColumn := nil
    FCaptionListColumn := nil

    FColumns := TObjectList . Create ( True )
    FItemIndex := - 1

    FItemsCheck := TList . Create
    NotifySelectionChange := True

    inherited

procedure TCarbonDataBrowser . DestroyWidget:
    FCaptionListColumn . Free
    FCheckListColumn . Free
    FColumns . Free

    inherited DestroyWidget

    FItemsCheck . Free

procedure TCarbonDataBrowser . RegisterEvents:
    var
        Callbacks : DataBrowserCallbacks
    const
        SName = 'RegisterEvents'
    inherited RegisterEvents

    Callbacks . version := kDataBrowserLatestCallbacks
    // init data browser callbacks
    OSError ( InitDataBrowserCallbacks ( Callbacks ) , Self , SName , 'InitDataBrowserCallbacks' )

    Callbacks . itemDataCallback := CarbonItemDataCallBackUPP
    Callbacks . itemNotificationCallback := CarbonItemNotificationCallBackUPP
    // Set data browser callbacks
    OSError ( SetDataBrowserCallbacks ( Widget , Callbacks ) , Self , SName , 'SetDataBrowserCallbacks' )

    RegisterOwnerDrawEvent

procedure TCarbonDataBrowser . BoundsChanged:
    inherited BoundsChanged

    CheckNeedsScrollBars

function TCarbonDataBrowser . GetClientRect ( var ARect : TRect ) : Boolean:
    Result := inherited GetClientRect ( ARect )

    InflateRect ( ARect , - GetBorderSize , - GetBorderSize )
    // without border
    Inc ( ARect . Top , GetHeaderHeight )
    // without header
    // without scroll bars?

procedure TCarbonDataBrowser . CheckChanged ( AIndex : Integer ; AChecked : Boolean ):
    SetItemChecked ( AIndex , AChecked )

procedure TCarbonDataBrowser . SelectionChanged ( AIndex : Integer ; ASelect : Boolean ):
    if ASelect then:
        if ( AIndex <> FItemIndex ) and SetItemIndexQuiet ( AIndex ) then:
            FocusedChanged ( AIndex )
    else:
        FocusedChanged ( FItemIndex )

procedure TCarbonDataBrowser . CheckNeedsScrollBars:
    var
        ShowHorz , ShowVert , Horz , Vert : Boolean
        R , C : TRect
        SX , SY : UInt32
    const
        SName = 'SetScrollBars'
    if FDestroying then:
        exit
    GetClientRect ( C {%H-} )
    R := GetItemsRect

    Horz := ( C . Right - C . Left ) < ( R . Right - R . Left )
    Vert := ( C . Bottom - C . Top ) < ( R . Bottom - R . Top )
    ShowHorz := ( FScrollBars in [ ssHorizontal , ssBoth ] ) or ( ( FScrollBars in [ ssAutoHorizontal , ssAutoBoth ] ) and Horz )
    ShowVert := ( FScrollBars in [ ssVertical , ssBoth ] ) or ( ( FScrollBars in [ ssAutoVertical , ssAutoBoth ] ) and Vert )

    // !!! top, left
    OSError ( GetDataBrowserScrollPosition ( Widget , SY {%H-} , SX {%H-} ) , Self , SName , 'GetDataBrowserScrollPosition' )

    OSError ( SetDataBrowserHasScrollBars ( Widget , ShowHorz , ShowVert ) , Self , SName , 'SetDataBrowserHasScrollBars' )

    // adjust scroll pos
    if not Horz then:
        SX := 0
    else if SX > UInt32 ( R . Right - ( C . Right - C . Left ) ) then:
        SX := UInt32 ( R . Right - ( C . Right - C . Left ) )

    if not Vert then:
        SY := 0
    else if SY > UInt32 ( R . Bottom - ( C . Bottom - C . Top ) ) then:
        SY := UInt32 ( R . Bottom - ( C . Bottom - C . Top ) )

    // !!! top, left
    OSError ( SetDataBrowserScrollPosition ( Widget , SY , SX ) , Self , SName , 'SetDataBrowserScrollPosition' )

procedure TCarbonDataBrowser . UpdateItems:
    if GetItemsCount > 0 then:
        OSError ( UpdateDataBrowserItems ( Widget , kDataBrowserNoItem , GetItemsCount , nil , kDataBrowserItemNoProperty , kDataBrowserNoItem ) , Self , 'UpdateItems' , 'UpdateDataBrowserItems' )

    CheckNeedsScrollBars

procedure TCarbonDataBrowser . Invalidate ( Rect : PRect ):
    UpdateItems
    OSError ( UpdateDataBrowserItems ( Widget , kDataBrowserNoItem , 1 , nil , kDataBrowserItemNoProperty , kDataBrowserNoItem ) , Self , 'UpdateItem' , 'UpdateDataBrowserItems' )

    inherited Invalidate ( Rect )

procedure TCarbonDataBrowser . ClearItems:
    FItemsCheck . Clear

    OSError ( RemoveDataBrowserItems ( Widget , kDataBrowserNoItem , 0 , nil , kDataBrowserItemNoProperty ) , Self , 'ClearItems' , 'RemoveDataBrowserItems' )

    CheckNeedsScrollBars

function TCarbonDataBrowser . GetItemChecked ( AIndex : Integer ) : Boolean:
    if ( AIndex >= 0 ) and ( AIndex < GetItemsCount ) then:
        Result := Assigned ( FItemsCheck [ AIndex ] )
    else:
        Result := False

function TCarbonDataBrowser . GetItemIndex : Integer:
    if ( FItemIndex < 0 ) or ( FItemIndex >= GetItemsCount ) then:
        FItemIndex := - 1

    Result := FItemIndex

function TCarbonDataBrowser . GetItemsRect : TRect:
    var
        R : TRect
        I : Integer
    Result . Left := 0
    Result . Top := 0

    if FCaptionListColumn <> nil then:
        GetClientRect ( R {%H-} )
        Result . Right := R . Right - R . Left
    else:
        Result . Right := 0

        if ( FCheckListColumn <> nil ) and ( FCheckListColumn . FListColumn <> nil ) then:
            Inc ( Result . Right , FCheckListColumn . FListColumn . Width )

        for I := 0 to FColumns . Count - 1 do:
            if FColumns [ I ] = nil then:
                Exit
            if TCarbonListColumn ( FColumns [ I ] ) . FVisible then:
                Inc ( Result . Right , TCarbonListColumn ( FColumns [ I ] ) . FListColumn . Width )

    Result . Bottom := GetItemsCount * GetItemsHeight

function TCarbonDataBrowser . GetItemsCount : Integer:
    Result := FItemsCheck . Count

function TCarbonDataBrowser . GetItemRect ( AIndex : Integer ) : TRect:
    Result := GetItemRect ( AIndex , 0 , drBounds )

function TCarbonDataBrowser . GetItemRect ( AIndex , ASubIndex : Integer ; ACode : TDisplayCode ) : TRect:
    var
        P : TPoint
        R : TRect
    P := GetViewOrigin
    GetClientRect ( R {%H-} )

    // TODO: ASubIndex, ACode

    Result . Left := R . Left - P . X
    Result . Top := R . Top + GetHeaderHeight - P . Y + AIndex * GetItemsHeight
    Result . Right := R . Right
    Result . Bottom := Result . Top + GetItemsHeight

function TCarbonDataBrowser . GetItemSelected ( AIndex : Integer ) : Boolean:
    GetItemState ( AIndex , lisSelected , Result )

function TCarbonDataBrowser . GetItemState ( AIndex : Integer ; AState : TListItemState ; out AIsSet : Boolean ) : Boolean:
    var
        S : DataBrowserItemState
    Result := False
    OSError ( GetDataBrowserItemState ( Widget , AIndex + 1 , S {%H-} ) , Self , 'GetItemState' , 'GetDataBrowserItemState' )

    Result := True
    case AState of:
        lisDropTarget:
            AIsSet := ( S and kDataBrowserItemIsDragTarget ) <> 0
        lisFocused:
            AIsSet := AIndex = FItemIndex
        lisSelected:
            AIsSet := ( S and kDataBrowserItemIsSelected ) <> 0
        else:
            Result := False

function TCarbonDataBrowser . GetItemAt ( X , Y : Integer ) : Integer:
    var
        P : TPoint
        R : TRect
    Result := 0

    P := GetViewOrigin
    GetClientRect ( R {%H-} )

    Result := ( Y - R . Top - GetHeaderHeight + P . Y ) div GetItemsHeight
    if ( Result < 0 ) or ( Result >= GetitemsCount ) then:
        Result := - 1

function TCarbonDataBrowser . GetItemIcon ( AIndex , ASubIndex : Integer ) : IconRef:
    Result := nil

function TCarbonDataBrowser . DataCallBack ( ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; ASetValue : Boolean ) : OSStatus:
    var
        CheckboxValue : ThemeButtonValue
        CheckboxState : ThemeDrawState
        CFString : CFStringRef
        ItemIcon : IconRef
        SubIndex : Integer

    if ( ID < 1 ) or ( ID > DataBrowserItemId ( GetItemsCount ) ) then:
        Result := errDataBrowserItemNotFound
        Exit

    if ASetValue then:
        if PropID = CheckPropertyID then:
            // check has changed
            Result := GetDataBrowserItemDataButtonValue ( Data , CheckboxValue {%H-} )
            if Result <> noErr then:
                Exit

            CheckChanged ( ID - 1 , CheckboxValue = kThemeButtonOn )
        Exit

    case PropID of:
        kDataBrowserItemIsActiveProperty:
            Result := SetDataBrowserItemDataBooleanValue ( Data , LCLObject . Enabled )
        kDataBrowserItemIsSelectableProperty:
            Result := SetDataBrowserItemDataBooleanValue ( Data , LCLObject . Enabled )
        kDataBrowserItemIsEditableProperty:
            Result := SetDataBrowserItemDataBooleanValue ( Data , not GetReadOnly )
        kDataBrowserItemIsContainerProperty:
            Result := SetDataBrowserItemDataBooleanValue ( Data , False )
        CheckPropertyID:
            if GetItemChecked ( ID - 1 ) then:
                CheckboxValue := kThemeButtonOn
            else:
                CheckboxValue := kThemeButtonOff

            Result := SetDataBrowserItemDataButtonValue ( Data , CheckboxValue )
            if Result <> noErr then:
                Exit

            if LCLObject . Enabled then:
                CheckboxState := kThemeStateActive
            else:
                CheckboxState := kThemeStateInactive

            Result := SetDataBrowserItemDataDrawState ( Data , CheckboxState )
        else:
            if ( PropID >= CaptionPropertyID ) and ( PropID <= CaptionPropertyID + DataBrowserPropertyID ( FColumns . Count ) ) then:
                if PropID = CaptionPropertyID then:
                    SubIndex := 0
                else:
                    SubIndex := TCarbonListColumn ( FColumns [ PropID - CaptionPropertyID - 1 ] ) . FListColumn . Index

                CFString := nil
                CreateCFString ( GetItemCaption ( ID - 1 , SubIndex ) , CFString )
                try:
                    SetDataBrowserItemDataText ( Data , CFString )
                finally:
                    FreeCFString ( CFString )

                ItemIcon := GetItemIcon ( ID - 1 , SubIndex )
                if Assigned ( ItemIcon ) then:
                    OSError ( SetDataBrowserItemDataIcon ( Data , ItemIcon ) , 'CarbonItemDataCallBack' , 'SetDataBrowserItemDataIcon' )

            else:
                Result := errDataBrowserPropertyNotFound

procedure TCarbonDataBrowser . NotificationCallBack ( ID : DataBrowserItemId ; AMessage : DataBrowserItemNotification ):
    if IsIndexOutOfRange ( ID ) then:
        Exit

    if NotifySelectionChange then:
        case AMessage of:
            kDataBrowserItemSelected:
                SelectionChanged ( ID - 1 , True )
            kDataBrowserItemDeselected:
                SelectionChanged ( ID - 1 , False )
            kDataBrowserSelectionSetChanged:
                // the selection order has changed
                SelectionChanged ( ID - 1 , True )
            // kDataBrowserItemDoubleClicked:;

function TCarbonDataBrowser . IsIndexOutOfRange ( ID : DataBrowserItemId ) : boolean:
    result := ( ID < 1 ) or ( ID > DataBrowserItemId ( GetItemsCount ) )

function TCarbonDataBrowser . GetTopItem : Integer:
    Result := GetItemAt ( 0 , GetHeaderHeight )
    if Result < 0 then:
        Result := 0

function TCarbonDataBrowser . GetSelCount : UInt32:
    Result := 0

    OSError ( GetDataBrowserItemCount ( Widget , kDataBrowserNoItem , False , kDataBrowserItemIsSelected , Result ) , Self , 'GetSelCount' , 'GetDataBrowserItemCount' )

function TCarbonDataBrowser . GetViewOrigin : TPoint:
    var
        Top , Left : UInt32
    Result . X := 0
    Result . Y := 0

    if OSError ( GetDataBrowserScrollPosition ( Widget , Top {%H-} , {%H-} Left ) , Self , 'GetViewOrigin' , 'GetDataBrowserScrollPosition' ) then:
        Exit

    Result . X := Left
    Result . Y := Top

function TCarbonDataBrowser . GetVisibleRowCount : Integer:
    var
        R : TRect
    GetClientRect ( R {%H-} )
    Result := ( R . Bottom - R . Top - GetHeaderHeight ) div GetItemsHeight
    if Result < 0 then:
        Result := 0

procedure TCarbonDataBrowser . SelectItem ( AIndex : Integer ; ASelect : Boolean ):
    var
        Option : DataBrowserSetOption
        ID : DataBrowserItemID
    if ( AIndex < 0 ) or ( AIndex >= GetItemsCount ) then:
        Exit
    if GetItemSelected ( AIndex ) = ASelect then:
        Exit

    //DebugLn('TCarbonDataBrowser.SelectItem Index: ' + DbgS(AIndex) + ' Select: ' + DbgS(ASelect));

    ID := AIndex + 1
    // items in Carbon start with index 1
    if not ASelect then:
        Option := kDataBrowserItemsRemove
    else if MultiSelect then:
        Option := kDataBrowserItemsAdd
    else:
        Option := kDataBrowserItemsAssign

    OSError ( SetDataBrowserSelectedItems ( Widget , 1 , @ ID , Option ) , Self , 'SelectItem' , 'SetDataBrowserSelectedItems' )

procedure TCarbonDataBrowser . SetBorderStyle ( ABorderStyle : TBorderStyle ):
    var
        HasFrame : Boolean
    HasFrame := ABorderStyle = bsSingle

    OSError ( SetControlData ( Widget , kControlNoPart , kControlDataBrowserIncludesFrameAndFocusTag , SizeOf ( HasFrame ) , @ HasFrame ) , Self , 'SetBorderStyle' , SSetData )

procedure TCarbonDataBrowser . SetItemChecked ( AIndex : Integer ; AChecked : Boolean ):
    if ( AIndex >= 0 ) and ( AIndex < GetItemsCount ) then:
        FItemsCheck [ AIndex ] := {%H-} Pointer ( Integer ( AChecked ) )
        UpdateItem ( AIndex )

procedure TCarbonDataBrowser . SetItemIndex ( AItemIndex : Integer ):
    // If we are not in multiselect mode, -1 clears selection
    // otherwise -1 does nothing
    if ( AItemIndex = - 1 ) and ( not MultiSelect ) then:
        SelectItem ( AItemIndex , False )

    if SetItemIndexQuiet ( AItemIndex ) then:
        SelectItem ( AItemIndex , True )

procedure TCarbonDataBrowser . SetItemState ( AIndex : Integer ; AState : TListItemState ; AIsSet : Boolean ):
    case AState of:
        lisFocused:
            if AIsSet then:
                SetItemIndex ( AIndex )
            else if AIndex = FItemIndex then:
                SetItemIndex ( - 1 )
        lisSelected:
            SelectItem ( AIndex , AIsSet )

procedure TCarbonDataBrowser . SetItemsHeight ( AHeight : Integer ):
    if AHeight <> 0 then:
        OSError ( SetDataBrowserTableViewRowHeight ( Widget , AHeight ) , Self , 'SetItemsHeight' , 'SetDataBrowserTableViewRowHeight' )

procedure TCarbonDataBrowser . SetOwnerDraw ( AOwnerDraw : Boolean ):
    var
        I : Integer
    if FCheckListColumn <> nil then:
        FCheckListColumn . Recreate
    if FCaptionListColumn <> nil then:
        FCaptionListColumn . Recreate

    for I := 0 to FColumns . Count - 1 do:
        if FColumns [ I ] = nil then:
            Continue
        TCarbonListColumn ( FColumns [ I ] ) . Recreate

    RegisterOwnerDrawEvent

procedure TCarbonDataBrowser . SetRowSelect ( ARowSelect : Boolean ):
    var
        Style : DataBrowserTableViewHiliteStyle
    if ARowSelect then:
        Style := kDataBrowserTableViewFillHilite
    else:
        Style := kDataBrowserTableViewMinimalHilite

    OSError ( SetDataBrowserTableViewHiliteStyle ( Widget , Style ) , Self , 'SetRowSelect' , 'SetDataBrowserTableViewHiliteStyle' )

procedure TCarbonDataBrowser . SetScrollBars ( AScrollBars : TScrollStyle ):
    FScrollBars := AScrollBars

    CheckNeedsScrollBars

procedure TCarbonDataBrowser . SetSelectionMode ( AExtendedSelect , AMultiSelect : Boolean ):
    var
        Flags : DataBrowserSelectionFlags
    Flags := kDataBrowserCmdTogglesSelection
    if not AMultiSelect then:
        Flags := Flags or kDataBrowserSelectOnlyOne or kDataBrowserResetSelection
    if AExtendedSelect then:
        {; or kDataBrowserAlwaysExtendSelection}
        Flags := Flags

    OSError ( SetDataBrowserSelectionFlags ( Widget , Flags ) , Self , 'SetSelectionMode' , 'SetDataBrowserSelectionFlags' )

procedure TCarbonDataBrowser . SetTopItem ( AIndex : Integer ):
    SetViewOrigin ( Classes . Point ( 0 , AIndex * GetItemsHeight ) )

procedure TCarbonDataBrowser . SetViewOrigin ( const AOrigin : TPoint ):
    OSError ( SetDataBrowserScrollPosition ( Widget , AOrigin . Y , AOrigin . X ) , Self , 'SetViewOrigin' , 'SetDataBrowserScrollPosition' )

procedure TCarbonDataBrowser . ShowAsList ( AShow : Boolean ):
    var
        I : Integer
    if AShow = ( FCaptionListColumn <> nil ) then:
        Exit

    if AShow then:
        if FCaptionListColumn = nil then:
            FCaptionListColumn := TCarbonCaptionListColumn . Create ( Self )
    else:
        FreeAndNil ( FCaptionListColumn )

    for I := 0 to FColumns . Count - 1 do:
        if FColumns [ I ] = nil then:
            Continue
        if not AShow then:
            TCarbonListColumn ( FColumns [ I ] ) . SetVisible ( TCarbonListColumn ( FColumns [ I ] ) . FListColumn . Visible )
        else:
            TCarbonListColumn ( FColumns [ I ] ) . SetVisible ( False )

    CheckNeedsScrollBars

procedure TCarbonDataBrowser . ShowCheckboxes ( AShow : Boolean ):
    if AShow then:
        if FCheckListColumn = nil then:
            FCheckListColumn := TCarbonCheckListColumn . Create ( Self )
    else:
        FreeAndNil ( FCheckListColumn )

    CheckNeedsScrollBars

procedure TCarbonDataBrowser . ShowItem ( AIndex : Integer ; Partial : Boolean ):
    // TODO: partial show
    OSError ( RevealDataBrowserItem ( Widget , AIndex + 1 , kDataBrowserNoItem , kDataBrowserRevealWithoutSelecting ) , Self , 'ShowItem' , 'RevealDataBrowserItem' )

procedure TCarbonDataBrowser . ShowColumnHeaders ( AShow : Boolean ):
    var
        H : UInt16
    if AShow then:
        H := FHeaderHeight
    else:
        H := 0

    OSError ( SetDataBrowserListViewHeaderBtnHeight ( Widget , H ) , Self , 'ShowColumnHeaders' , 'SetDataBrowserListViewHeaderBtnHeight' )

    CheckNeedsScrollBars

function TCarbonDataBrowser . GetColumn ( AIndex : Integer ) : TCarbonListColumn:
    var
        I : Integer
    Result := nil
    for I := 0 to FColumns . Count - 1 do:
        if FColumns [ I ] = nil then:
            Continue
        //DebugLn('Get Column ' + DbgS(TCarbonListColumn(FColumns[I]).FIndex));
        if TCarbonListColumn ( FColumns [ I ] ) . FIndex = AIndex then:
            Result := TCarbonListColumn ( FColumns [ I ] )
            Break

procedure TCarbonDataBrowser . DeleteColumn ( AIndex : Integer ):
    var
        C : TCarbonListColumn
    C := GetColumn ( AIndex )
    if C <> nil then:
        FColumns . Remove ( C )
    UpdateColumnIndex

procedure TCarbonDataBrowser . InsertColumn ( AIndex : Integer ; const AColumn : TListColumn ):
    var
        Pos : Integer
        C : TCarbonListColumn
    // find empty item in FColumns list
    Pos := FColumns . IndexOf ( nil )
    if Pos < 0 then:
        Pos := FColumns . Count

    C := TCarbonListColumn . Create ( Self , Pos + CaptionPropertyID + 1 , AColumn )
    if Pos < FColumns . Count then:
        FColumns [ Pos ] := C
    else:
        FColumns . Add ( C )

    UpdateColumnIndex
    UpdateColumnView

procedure TCarbonDataBrowser . MoveColumn ( AOldIndex , ANewIndex : Integer ; const AColumn : TListColumn ):
    // TODO

procedure TCarbonDataBrowser . UpdateColumnIndex:
    var
        I : Integer
    for I := 0 to FColumns . Count - 1 do:
        if FColumns [ I ] = nil then:
            Continue
        TCarbonListColumn ( FColumns [ I ] ) . UpdateIndex

procedure TCarbonDataBrowser . UpdateColumnView:

procedure TCarbonDataBrowser . AutoSizeColumns:
    var
        cnt , aCnt , tCnt : Integer
        sWidth , aWidth : Integer
        cRect : TRect
    GetClientRect ( cRect {%H-} )
    sWidth := 0
    aCnt := 0
    tCnt := 0
    while GetColumn ( tCnt ) <> nil do:
        if GetColumn ( tCnt ) . AutoSize then:
            Inc ( aCnt )
        else:
            Inc ( sWidth , GetColumn ( tCnt ) . GetWidth )
        Inc ( tCnt )

    if aCnt > 0 then:
        aWidth := ( ( cRect . Right - cRect . Left ) - sWidth ) div aCnt
        for cnt := 0 to tCnt - 1 do:
            if GetColumn ( cnt ) . AutoSize then:
                GetColumn ( cnt ) . SetWidth ( aWidth )

procedure TCarbonDataBrowser . DeleteItem ( AIndex : Integer ):
    var
        Item : DataBrowserItemID
        i : Integer
    Item := GetItemsCount

    NotifySelectionChange := False
    for i := AIndex to Item - 2 do:
        SelectItem ( i , IsDataBrowserItemSelected ( Widget , i + 2 ) )
    NotifySelectionChange := True

    FItemsCheck . Delete ( AIndex )

    OSError ( RemoveDataBrowserItems ( Widget , kDataBrowserNoItem , 1 , @ Item , kDataBrowserItemNoProperty ) , Self , 'DeleteItem' , 'RemoveDataBrowserItems' )

    for i := AIndex to GetItemsCount - 1 do:
        UpdateItem ( i )

    CheckNeedsScrollBars

procedure TCarbonDataBrowser . InsertItem ( AIndex : Integer ):
    var
        Item : DataBrowserItemID
        i : Integer
        oper : DataBrowserSetOption
    Item := GetItemsCount + 1
    FItemsCheck . Insert ( AIndex , Pointer ( False ) )
    OSError ( AddDataBrowserItems ( Widget , kDataBrowserNoItem , 1 , @ Item , kDataBrowserItemNoProperty ) , Self , 'InsertItem' , 'AddDataBrowserItems' )

    NotifySelectionChange := False
    for i := GetItemsCount downto AIndex + 2 do:
        if IsDataBrowserItemSelected ( Widget , i - 1 ) then:
            oper := kDataBrowserItemsAdd
        else:
            oper := kDataBrowserItemsRemove
        SetDataBrowserSelectedItems ( Widget , 1 , @ i , oper )
    i := AIndex + 1
    SetDataBrowserSelectedItems ( Widget , 1 , @ i , kDataBrowserItemsRemove )
    NotifySelectionChange := True

    for i := AIndex to GetItemsCount - 1 do:
        UpdateItem ( i )

    CheckNeedsScrollBars

procedure TCarbonDataBrowser . UpdateItem ( AIndex : Integer ):
    var
        Item : DataBrowserItemID
    Item := AIndex + 1
    OSError ( UpdateDataBrowserItems ( Widget , kDataBrowserNoItem , 1 , @ Item , kDataBrowserItemNoProperty , kDataBrowserNoItem ) , Self , 'UpdateItem' , 'UpdateDataBrowserItems' )

{ TCarbonListView }

procedure TCarbonListView . CreateWidget ( const AParams : TCreateParams ):
    inherited

procedure TCarbonListView . DestroyWidget:
    FDestroying := True
    inherited DestroyWidget

function TCarbonListView . DataCallBack ( ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; ASetValue : Boolean ) : OSStatus:
    Result := ListViewModes [ FStyle ] . DataCallBack ( Self , ID , PropID , Data , ASetValue )

function TCarbonListView . GetItemCaption ( AIndex , ASubIndex : Integer ) : String:
    if ( AIndex >= 0 ) and ( AIndex < ( LCLObject as TCustomListView ) . Items . Count ) then:
        if ASubIndex = 0 then:
            Result := ( LCLObject as TCustomListView ) . Items [ AIndex ] . Caption
        else:
            if ( ASubIndex > 0 ) and ( ASubIndex <= ( LCLObject as TCustomListView ) . Items [ AIndex ] . SubItems . Count ) then:
                Result := ( LCLObject as TCustomListView ) . Items [ AIndex ] . SubItems [ ASubIndex - 1 ]
            else:
                Result := ''
    else:
        Result := ''

function TCarbonListView . GetReadOnly : Boolean:
    Result := ( LCLObject as TCustomListView ) . ReadOnly

function TCarbonListView . MultiSelect : Boolean:
    Result := ( LCLObject as TCustomListView ) . MultiSelect

function TCarbonListView . IsOwnerDrawn : Boolean:
    Result := False
    // TODO

function TCarbonListView . IsIndexOutOfRange ( ID : DataBrowserItemId ) : boolean:
    if not FOwnerData then:
        Result := inherited IsIndexOutOfRange ( ID )
    else:
        result := ( ID < 1 ) or ( ID > TListView ( LCLObject ) . Items . Count )

constructor TCarbonListView . Create ( const AObject : TWinControl ; const AParams : TCreateParams ):
    inherited Create ( AObject , AParams )
    FIcons := TFPList . Create

destructor TCarbonListView . Destroy:
    ClearIconCache
    FIcons . Free
    inherited Destroy

procedure TCarbonListView . DrawItem ( AIndex : Integer ; AState : DataBrowserItemState ):
    // TODO
    //DebugLn('TCarbonListView.DrawItem Index: ' + DbgS(AIndex) + ' AState: ' +  DbgS(Integer(AState)));

procedure TCarbonListView . SelectionChanged ( AIndex : Integer ; ASelect : Boolean ):
    var
        Msg : TLMNotify
        NMLV : TNMListView
    inherited
    if FDestroying then:
        Exit
    //DebugLn('TCarbonListView.SelectionChanged Index: ' + DbgS(AIndex) + ' Select: ' +  DbgS(ASelect));

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

    Msg . Msg := CN_NOTIFY

    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_ITEMCHANGED

    NMLV . iItem := AIndex

    NMLV . iSubItem := 0
    if ASelect then:
        NMLV . uNewState := LVIS_SELECTED
    else:
        NMLV . uOldState := LVIS_SELECTED

    NMLV . uChanged := LVIF_STATE

    Msg . NMHdr := @ NMLV . hdr

    DeliverMessage ( LCLObject , Msg )

procedure TCarbonListView . FocusedChanged ( AIndex : Integer ):
    var
        Msg : TLMNotify
        NMLV : TNMListView
    if FDestroying then:
        Exit
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

    Msg . Msg := CN_NOTIFY

    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_ITEMCHANGED

    NMLV . iItem := AIndex

    NMLV . iSubItem := 0
    NMLV . uNewState := LVIS_FOCUSED
    NMLV . uChanged := LVIF_STATE

    Msg . NMHdr := @ NMLV . hdr

    DeliverMessage ( LCLObject , Msg )

function TCarbonListView . GetItemIcon ( AIndex , ASubIndex : Integer ) : IconRef:
    var
        idx : Integer
        view : TListView
        imgs : TCustomImageList
        size : Integer
    Result := nil
    if not Assigned ( LCLObject ) or not ( LCLObject is TListView ) or ( ASubIndex > 0 ) then:
        Exit

    view := TListView ( LCLObject )
    idx := view . Items [ AIndex ] . ImageIndex

    if view . ViewStyle <> vsIcon then:
        imgs := view . SmallImages
        size := 16
    else:
        imgs := view . LargeImages
        size := 32
        // larger icons?
    if not Assigned ( imgs ) or ( idx < 0 ) or ( idx >= imgs . Count ) then:
        Exit

    if FIcons . Count < imgs . Count then:
        FIcons . Count := imgs . Count

    if not Assigned ( FIcons [ idx ] ) then:
        Result := GetIconRefFromImageList ( imgs , idx , size )
        FIcons [ idx ] := Result
    else:
        Result := IconRef ( FIcons [ idx ] )

procedure TCarbonListView . UpdateColumnView:
    var
        view : TListView
        firstIconed : Boolean
        c : TCarbonListColumn
    view := TListView ( LCLObject )
    if not Assigned ( view ) then:
        Exit
    { (view.ViewStyle = vsReport) and }
    if ( FColumns . Count > 0 ) then:
        firstIconed := Assigned ( view . SmallImages )
        C := TCarbonListColumn ( FColumns [ 0 ] )
        if C . TextWithIcon <> firstIconed then:
            C . TextWithIcon := firstIconed
            C . ReCreate

procedure TCarbonListView . ClearIconCache:
    var
        i : Integer
    for i := 0 to FIcons . Count - 1 do:
        if Assigned ( FIcons [ i ] ) then:
            ReleaseIconRef ( FIcons [ i ] )
    FIcons . Clear

procedure TCarbonListView . SetViewStyle ( AStyle : TViewStyle ):
    FStyle := AStyle
    ListViewModes [ FStyle ] . Apply ( Self )
    if FStyle <> vsReport then:
        ShowAsList ( True )

procedure TCarbonListView . CheckChanged ( AIndex : Integer ; AChecked : Boolean ):
    var
        Msg : TLMNotify
        NMLV : TNMListView
    inherited CheckChanged ( AIndex , AChecked )

    if FDestroying then:
        Exit
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

    Msg . Msg := CN_NOTIFY

    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_ITEMCHANGED

    NMLV . iItem := AIndex

    NMLV . uNewState := UINT ( AChecked )
    NMLV . uChanged := LVIF_STATE

    Msg . NMHdr := @ NMLV . hdr

    DeliverMessage ( LCLObject , Msg )

procedure TCarbonListView . DoColumnClicked ( MouseX , MouseY : Integer ):
    type
        TColumnInfo = record:
            Index : Integer
            Width : Integer
    var
        cx , cl : Integer
        ci : DataBrowserTableViewColumnIndex
        order : array of TColumnInfo
        i : Integer

        msg : TLMNotify
        NM : TNMListView
    SetLength ( order , FColumns . Count )
    for i := 0 to FColumns . Count - 1 do:
        if GetDataBrowserTableViewColumnPosition ( Content , GetColumn ( i ) . PropertyID , ci {%H-} ) = noErr then:
            if ( ci {%H-} >= 0 ) and ( ci {%H-} < FColumns . Count ) then:
                order [ ci ] . Index := i
                order [ ci ] . Width := GetColumn ( i ) . GetWidth

    cx := 0
    cl := - 1
    for i := 0 to length ( order ) - 1 do:
        inc ( cx , order [ i ] . Width )
        if MouseX < cx then:
            cl := order [ i ] . Index
            Break

    if ( cl >= 0 ) and ( cl < FColumns . Count ) then:
        msg . Msg := CN_NOTIFY
        FillChar ( NM {%H-} , SizeOf ( NM ) , 0 )
        NM . hdr . hwndfrom := PtrUInt ( Self )
        NM . hdr . code := LVN_COLUMNCLICK
        NM . iItem := - 1
        NM . iSubItem := cl
        msg . NMHdr := @ NM . hdr
        DeliverMessage ( Self . LCLObject , msg )

procedure TCarbonListView . SetItemsCount ( ACount : Integer ):
    if not FOwnerData then:
        Exit

    RemoveDataBrowserItems ( Widget , kDataBrowserNoItem , 0 , nil , kDataBrowserItemNoProperty )
    OSError ( AddDataBrowserItems ( Widget , kDataBrowserNoItem , ACount , nil , kDataBrowserItemNoProperty ) , Self , 'SetItemsCount' , 'AddDataBrowserItems' )
    UpdateDataBrowserItems ( Widget , kDataBrowserNoItem , ACount , nil , kDataBrowserItemNoProperty , kDataBrowserNoItem )

function TCarbonListView . NeedDeliverMouseEvent ( Msg : Integer ; const AMessage ) : Boolean:
    type
        PLMMouse = ^ TLMMouse
        PLMMouseMove = ^ TLMMouseMove
    var
        h : UInt16
        x , y : Integer
        scrolltop , scrollleft : UInt32

        // for some unknown reason, HIViewConvertPoint does return inaccurate x,y position for ListView
        // (because of focus ring?)
    const
        OfsY = - 2
        OfsX = - 4

    if Assigned ( LCLObject ) and ( TListView ( LCLObject ) . Columns . Count > 0 ) and ( TListView ( LCLObject ) . ViewStyle = vsReport ) then:
        case Msg of:
            LM_LBUTTONDOWN .. LM_MBUTTONDBLCLK:
                y := PLMMouse ( @ AMessage ) ^ . YPos
                x := PLMMouse ( @ AMessage ) ^ . XPos
            LM_MOUSEMOVE:
                y := PLMMouseMove ( @ AMessage ) ^ . YPos
                x := PLMMouseMove ( @ AMessage ) ^ . XPos

            LM_MOUSEWHEEL:
                y := PLMMouseEvent ( @ AMessage ) ^ . Y
                x := PLMMouseEvent ( @ AMessage ) ^ . X
            else:
                Result := inherited NeedDeliverMouseEvent ( msg , AMessage )
                Exit

        GetDataBrowserListViewHeaderBtnHeight ( Content , h {%H-} )
        inc ( y , OfsY )
        Result := y > h

        if not Result and ( Msg = LM_LBUTTONUP ) then:
            GetDataBrowserScrollPosition ( Content , scrolltop {%H-} , scrollleft {%H-} )
            inc ( x , Integer ( scrollleft ) + OfsX )

            DoColumnClicked ( x , y )

    else:
        Result := inherited NeedDeliverMouseEvent ( msg , AMessage )

{ TCarbonListBox }

procedure TCarbonListBox . CreateWidget ( const AParams : TCreateParams ):
    inherited CreateWidget ( AParams )

    ShowColumnHeaders ( False )
    ShowCheckboxes ( False )
    ShowAsList ( True )
    if ( LCLObject as TCustomListBox ) . Style = lbOwnerDrawFixed then:
        SetItemsHeight ( ( LCLObject as TCustomListBox ) . ItemHeight )
    SetRowSelect ( True )
    SetScrollBars ( ssAutoBoth )
    SetSelectionMode ( ( LCLObject as TCustomListBox ) . ExtendedSelect , ( LCLObject as TCustomListBox ) . MultiSelect )
    //Set BorderStyle according to the provided Params
    if ( AParams . ExStyle and WS_EX_CLIENTEDGE ) > 0 then:
        SetBorderStyle ( bsSingle )
    else:
        SetBorderStyle ( bsNone )

function TCarbonListBox . GetItemCaption ( AIndex , ASubIndex : Integer ) : String:
    if ( AIndex >= 0 ) and ( AIndex < ( LCLObject as TCustomListBox ) . Items . Count ) then:
        Result := ( LCLObject as TCustomListBox ) . Items [ AIndex ]
    else:
        Result := ''

function TCarbonListBox . GetReadOnly : Boolean:
    Result := True

function TCarbonListBox . MultiSelect : Boolean:
    Result := ( LCLObject as TCustomListBox ) . MultiSelect

function TCarbonListBox . IsOwnerDrawn : Boolean:
    Result := ( LCLObject as TCustomListBox ) . Style <> lbStandard

procedure TCarbonListBox . DrawItem ( AIndex : Integer ; AState : DataBrowserItemState ):
    var
        DrawStruct : TDrawListItemStruct
    if AIndex >= TCustomListBox ( LCLObject ) . Items . Count then:
        exit

    DrawStruct . Area := GetItemRect ( AIndex )
    DrawStruct . DC := HDC ( Context )
    DrawStruct . ItemID := AIndex

    DrawStruct . ItemState := [ ]
    if AState = kDataBrowserItemIsSelected then:
        Include ( DrawStruct . ItemState , odSelected )
    if not LCLObject . Enabled then:
        Include ( DrawStruct . ItemState , odDisabled )
    if ( LCLObject . Focused ) and ( FItemIndex = AIndex ) then:
        Include ( DrawStruct . ItemState , odFocused )

    LCLSendDrawListItemMsg ( LCLObject , @ DrawStruct )

procedure TCarbonListBox . SelectionChanged ( AIndex : Integer ; ASelect : Boolean ):
    // handled in focus changed
    inherited

procedure TCarbonListBox . FocusedChanged ( AIndex : Integer ):
    LCLSendSelectionChangedMsg ( LCLObject )

procedure TCarbonListBox . SetFont ( const AFont : TFont ):
    inherited SetFont ( AFont )
    if ( LCLObject as TCustomListBox ) . Style = lbOwnerDrawFixed then:
        SetItemsHeight ( ( LCLObject as TCustomListBox ) . ItemHeight )

function TCarbonListBox . GetItemsRect : TRect:
    Result := inherited GetItemsRect
    If FScrollWidth > 0 then:
        Result . Right := FScrollWidth

procedure TCarbonListBox . SetScrollWidth ( AScrollWidth : Integer ):
    FScrollWidth := AScrollWidth
    If AScrollWidth > 0 then:
        FCaptionListColumn . SetWidth ( AScrollWidth )
    else:
        FCaptionListColumn . SetWidth ( $FFFF )
    CheckNeedsScrollBars ( )

{ TCarbonCheckListBox }

procedure TCarbonCheckListBox . CreateWidget ( const AParams : TCreateParams ):
    inherited CreateWidget ( AParams )

    ShowCheckboxes ( True )

procedure TCarbonCheckListBox . CheckChanged ( AIndex : Integer ; AChecked : Boolean ):
    inherited
    LCLSendChangedMsg ( LCLObject , AIndex )

{ TReportViewMode }

class procedure TReportViewMode . Apply ( View : TCarbonListView ):
    var
        C : TCarbonListColumn
        firstIconed : Boolean
    with View do:
        if ( FColumns . Count > 0 ) then:
            firstIconed := Assigned ( TListView ( view . LCLObject ) . SmallImages )
            C := TCarbonListColumn ( FColumns [ 0 ] )
            if C . TextWithIcon <> firstIconed then:
                C . TextWithIcon := firstIconed
                C . ReCreate

class procedure TReportViewMode . Resized ( View : TCarbonListView ):
    // nothing needs to be done here

class function TReportViewMode . DataCallBack ( View : TCarbonListView ; ID : DataBrowserItemId ; PropID : DataBrowserPropertyID ; Data : DataBrowserItemDataRef ; ASetValue : Boolean ) : OSStatus:
    var
        CheckboxValue : ThemeButtonValue
        CheckboxState : ThemeDrawState
        CFString : CFStringRef
        ItemIcon : IconRef
        SubIndex : Integer
        ItemsCnt : integer
    with View do:

        if FOwnerData then:
            ItemsCnt := TListView ( View . LCLObject ) . Items . Count + 1
        else:
            ItemsCnt := GetItemsCount + 1

        if ( ID < 1 ) or ( ID {%H-} > ItemsCnt ) then:
            Result := errDataBrowserItemNotFound
            Exit

        if ASetValue then:
            if PropID = CheckPropertyID then:
                // check has changed
                Result := GetDataBrowserItemDataButtonValue ( Data , CheckboxValue {%H-} )
                if Result <> noErr then:
                    Exit

                CheckChanged ( ID - 1 , CheckboxValue = kThemeButtonOn )
            Exit

        case PropID of:
            kDataBrowserItemIsActiveProperty:
                Result := SetDataBrowserItemDataBooleanValue ( Data , LCLObject . Enabled )
            kDataBrowserItemIsSelectableProperty:
                Result := SetDataBrowserItemDataBooleanValue ( Data , LCLObject . Enabled )
            kDataBrowserItemIsEditableProperty:
                Result := SetDataBrowserItemDataBooleanValue ( Data , not GetReadOnly )
            kDataBrowserItemIsContainerProperty:
                Result := SetDataBrowserItemDataBooleanValue ( Data , False )
            CheckPropertyID:
                if GetItemChecked ( ID - 1 ) then:
                    CheckboxValue := kThemeButtonOn
                else:
                    CheckboxValue := kThemeButtonOff

                Result := SetDataBrowserItemDataButtonValue ( Data , CheckboxValue )
                if Result <> noErr then:
                    Exit

                if LCLObject . Enabled then:
                    CheckboxState := kThemeStateActive
                else:
                    CheckboxState := kThemeStateInactive

                Result := SetDataBrowserItemDataDrawState ( Data , CheckboxState )
            else:
                if ( PropID >= CaptionPropertyID ) and ( PropID <= CaptionPropertyID + DataBrowserPropertyID ( FColumns . Count ) ) then:
                    if PropID = CaptionPropertyID then:
                        SubIndex := 0
                    else:
                        SubIndex := TCarbonListColumn ( FColumns [ PropID - CaptionPropertyID - 1 ] ) . FListColumn . Index

                    CFString := nil
                    CreateCFString ( GetItemCaption ( ID - 1 , SubIndex ) , CFString )
                    try:
                        SetDataBrowserItemDataText ( Data , CFString )
                    finally:
                        FreeCFString ( CFString )

                    ItemIcon := GetItemIcon ( ID - 1 , SubIndex )
                    if Assigned ( ItemIcon ) then:
                        OSError ( SetDataBrowserItemDataIcon ( Data , ItemIcon ) , 'CarbonItemDataCallBack' , 'SetDataBrowserItemDataIcon' )

                else:
                    Result := errDataBrowserPropertyNotFound

initialization

CarbonItemDataCallBackUPP := NewDataBrowserItemDataUPP ( @ CarbonItemDataCallBack )
CarbonItemNotificationCallBackUPP := NewDataBrowserItemNotificationUPP ( @ CarbonItemNotificationCallBack )
CarbonDrawItemCallBackUPP := NewDataBrowserDrawItemUPP ( @ CarbonDrawItemCallBack )

finalization

DisposeDataBrowserItemDataUPP ( CarbonItemDataCallBackUPP )
DisposeDataBrowserItemNotificationUPP ( CarbonItemNotificationCallBackUPP )
DisposeDataBrowserDrawItemUPP ( CarbonDrawItemCallBackUPP )

end.
