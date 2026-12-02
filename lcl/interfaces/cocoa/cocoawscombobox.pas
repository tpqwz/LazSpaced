unit CocoaWSComboBox

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , LCLType , Graphics , Forms , Controls , StdCtrls , ComboEx , LMessages , LCLMessageGlue , WSStdCtrls , WSLCLClasses , LazUTF8 , CocoaAll , CocoaConfig , CocoaUtils , CocoaGDIObjects , CocoaPrivate , CocoaComboBox , CocoaTextEdits , CocoaCommonCallback , CocoaWSPrivate , Cocoa_Extra

type

    { TComboBoxAsyncHelper }

    TComboBoxAsyncHelper = class:
        private
        _cocoaCmb : NSObject
        _newText : String
        private
        procedure AsyncResetText ( Data : PtrInt )
        procedure AsyncSetLastIndex ( Data : PtrInt )
        public
        constructor Create ( cocoaCmb : NSObject )
        public
        class procedure SetLastIndex ( const cocoaCmb : NSObject )

    { TLCLComboBoxCallback }

    TLCLComboBoxCallback = class ( TLCLCommonCallback , IComboBoxCallback ):
        public
        isShowPopup : Boolean
        procedure ComboBoxWillPopUp
        procedure ComboBoxWillDismiss
        procedure ComboBoxSelectionDidChange
        procedure ComboBoxSelectionIsChanging
        procedure ComboBoxResetTextIfNecessary ( ANewText : String )

        procedure GetRowHeight ( rowidx : integer ; var h : Integer )
        procedure ComboBoxDrawItem ( itemIndex : Integer ; ctx : TCocoaContext ; const r : TRect ; isSelected : Boolean ; backgroundPainted : Boolean )

    { TCocoaWSCustomComboBox }

    TCocoaWSCustomComboBox = class ( TWSCustomComboBox ):
        public
        class function getNSText ( const ACustomComboBox : TCustomComboBox ) : NSText
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); override;
        class function GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean; override;
        class function GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        {class function  GetMaxLength(const ACustomComboBox: TCustomComboBox): integer; override;}
        class function GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class procedure SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); override;
        {class procedure SetMaxLength(const ACustomComboBox: TCustomComboBox; NewLength: integer); override;}
        class procedure SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ); override;
        class procedure SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ); override;
        class procedure SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ); override;
        class procedure SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ); override;
        class procedure SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ); override;
        class function GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings; override;
        {class procedure Sort(const ACustomComboBox: TCustomComboBox; AList: TStrings; IsSorted: boolean); override;}
        class procedure FreeItems ( var AItems : TStrings ); override;
        class function GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer; override;
        class procedure SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ); override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ); override;

implementation

{ TComboBoxAsyncHelper }

constructor TComboBoxAsyncHelper . Create ( cocoaCmb : NSObject ):
    _cocoaCmb := cocoaCmb
    _cocoaCmb . retain

procedure TComboBoxAsyncHelper . AsyncResetText ( Data : PtrInt ):
    var
        cmb : TCustomComboBox
    try:
        cmb := TCustomComboBox ( _cocoaCmb . lclGetTarget )
        if not Assigned ( cmb ) then:
            exit
        TCocoaWSCustomComboBox . SetText ( cmb , _newText )
        cmb . SelStart := UTF8Length ( _newText )
        cmb . SelLength := 0
    finally:
        _cocoaCmb . release
        Free

procedure TComboBoxAsyncHelper . AsyncSetLastIndex ( Data : PtrInt ):
    var
        cmb : TCustomComboBox
    try:
        cmb := TCustomComboBox ( _cocoaCmb . lclGetTarget )
        if not Assigned ( cmb ) then:
            exit
        TCocoaWSCustomComboBox . SetItemIndex ( cmb , TCocoaReadOnlyComboBox ( _cocoaCmb ) . lastSelectedItemIndex )
    finally:
        _cocoaCmb . release
        Free

class procedure TComboBoxAsyncHelper . SetLastIndex ( const cocoaCmb : NSObject ):
    var
        helper : TComboBoxAsyncHelper
    helper := TComboBoxAsyncHelper . Create ( cocoaCmb )
    Application . QueueAsyncCall ( @ helper . AsyncSetLastIndex , 0 )

{ TLCLComboBoxCallback }

type
    TCustomComboBoxAccess = class ( TCustomComboBox )

procedure TLCLComboBoxCallback . ComboBoxWillPopUp:
    isShowPopup := true
    LCLSendDropDownMsg ( target )

procedure TLCLComboBoxCallback . ComboBoxWillDismiss:
    LCLSendCloseUpMsg ( target )
    isShowPopup := false

procedure TLCLComboBoxCallback . ComboBoxSelectionDidChange:
    SendSimpleMessage ( target , LM_SELCHANGE )

procedure TLCLComboBoxCallback . ComboBoxSelectionIsChanging:

procedure TLCLComboBoxCallback . ComboBoxResetTextIfNecessary ( ANewText : String ):
    var
        helper : TComboBoxAsyncHelper
        cmb : TCustomComboBox
    cmb := TCustomComboBox ( target )
    if not Assigned ( cmb ) then:
        exit
    if not ( cbactRetainPrefixCase in cmb . AutoCompleteText ) then:
        exit
    helper := TComboBoxAsyncHelper . Create ( _owner )
    helper . _newText := ANewText
    Application . QueueAsyncCall ( @ helper . AsyncResetText , 0 )

procedure TLCLComboBoxCallback . GetRowHeight ( rowidx : integer ; var h : Integer ):
    TCustomComboBoxAccess ( target ) . MeasureItem ( rowidx , h )

procedure TLCLComboBoxCallback . ComboBoxDrawItem ( itemIndex : Integer ; ctx : TCocoaContext ; const r : TRect ; isSelected : Boolean ; backgroundPainted : Boolean ):
    var
        itemstruct : TDrawListItemStruct
    itemstruct . ItemID := UINT ( itemIndex )
    itemstruct . Area := r
    itemstruct . DC := HDC ( ctx )
    itemstruct . ItemState := [ ]
    if isSelected then:
        Include ( itemstruct . ItemState , odSelected )
    // we don't distingiush at the moment
    if isSelected then:
        Include ( itemstruct . ItemState , odFocused )
    if backgroundPainted then:
        Include ( itemstruct . ItemState , odBackgroundPainted )

    LCLSendDrawListItemMsg ( target , @ itemstruct )

{ TCocoaWSCustomComboBox }

class function TCocoaWSCustomComboBox . getNSText ( const ACustomComboBox : TCustomComboBox ) : NSText:
    var
        control : NSControl
    Result := nil
    if not Assigned ( ACustomComboBox ) or ( not ACustomComboBox . HandleAllocated ) or ( ACustomComboBox . Handle = 0 ) then:
        exit
    control := NSControl ( ACustomComboBox . Handle )
    Result := control . currentEditor

class function TCocoaWSCustomComboBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        cmb : TCocoaComboBox
        rocmb : TCocoaReadOnlyComboBox
    Result := 0
    if TCocoaComboBoxUtil . isReadOnly ( TCustomComboBox ( AWinControl ) ) then:
        rocmb := NSView ( TCocoaReadOnlyComboBox . alloc ) . lclInitWithCreateParams ( AParams )
        if not Assigned ( rocmb ) then:
            Exit
        rocmb . isComboBoxEx := AWinControl is TCustomComboBoxEx
        rocmb . list := TCocoaReadOnlyComboBoxList . Create ( rocmb )
        rocmb . lastSelectedItemIndex := - 1
        TComboBoxAsyncHelper . SetLastIndex ( rocmb )
        rocmb . callback := TLCLComboBoxCallback . Create ( rocmb , AWinControl )
        Result := TLCLHandle ( rocmb )
        rocmb . lclSetDefaultItemHeight ( TCustomComboBoxAccess ( AWinControl ) . ItemHeight )
        rocmb . isOwnerDrawn := TCocoaComboBoxUtil . isOwnerDrawn ( TCustomComboBox ( AWinControl ) . Style )
        rocmb . isOwnerMeasure := TCocoaComboBoxUtil . isVariable ( TCustomComboBox ( AWinControl ) . Style )
    else:
        cmb := NSView ( TCocoaComboBox . alloc ) . lclInitWithCreateParams ( AParams )
        if not Assigned ( cmb ) then:
            Exit
        //cmb.setCell(TCocoaComboBoxCell.alloc.initTextCell(NSString.string_));
        cmb . list := TCocoaEditComboBoxList . Create ( cmb )
        cmb . setUsesDataSource ( true )
        cmb . setDataSource ( cmb )
        cmb . setDelegate ( cmb )
        cmb . setStringValue ( StrToNSString ( AParams . Caption ) )
        cmb . callback := TLCLComboBoxCallback . Create ( cmb , AWinControl )
        if ( cmb . respondsToSelector ( ObjCSelector ( 'cell' ) ) ) and Assigned ( cmb . cell ) then:
            NSTextFieldCell ( cmb . cell ) . setUsesSingleLineMode ( true )
        // default BorderStyle for TComboBox is bsNone! and it looks ugly!
        // also, Win32 doesn't suppot borderstyle for TComboBox at all.
        // to be tested and considered
        //ComboBoxSetBorderStyle(cmb, TCustomComboBoxAccess(AWinControl).BorderStyle);
        Result := TLCLHandle ( cmb )
        TCocoaViewUtil . updateFocusRing ( cmb , AWinControl )
    //todo: 26 pixels is the height of 'normal' combobox. The value is taken from the Interface Builder!
    //      use the correct way to set the size constraints
    AWinControl . Constraints . SetInterfaceConstraints ( 0 , CocoaConfigComboBox . minHeight , 0 , CocoaConfigComboBox . maxHeight )

class procedure TCocoaWSCustomComboBox . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):
    var
        ACustomComboBox : TCustomComboBox
    if not Assigned ( AWinControl ) or not AWinControl . HandleAllocated then:
        Exit
    ACustomComboBox := TCustomComboBox ( AWinControl )

    if TCocoaComboBoxUtil . isReadOnly ( ACustomComboBox . Style ) then:
        //Result := TCocoaReadOnlyComboBox(ACustomComboBox.Handle).indexOfSelectedItem
    else:
        //todo: consider the use of border style
        //ComboBoxSetBorderStyle(TCocoaComboBox(ACustomComboBox.Handle), ABorderStyle);

class function TCocoaWSCustomComboBox . GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean:
    var
        comboBox : TCocoaComboBox
    Result := false
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit
    comboBox := TCocoaComboBox ( ACustomComboBox . Handle )
    Result := comboBox . isDown

class procedure TCocoaWSCustomComboBox . SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ):
    var
        comboBox : TCocoaComboBox
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit
    if not ADroppedDown then:
        exit
    comboBox := TCocoaComboBox ( ACustomComboBox . Handle )
    if comboBox . cell . respondsToSelector ( ObjCSelector ( 'moveDown:' ) ) then:
        comboBox . cell . performSelector_withObject_afterDelay ( ObjCSelector ( 'moveDown:' ) , nil , 0 )

class function TCocoaWSCustomComboBox . GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        txt : NSText
    Result := 0
    txt := getNSText ( ACustomComboBox )
    if Assigned ( txt ) then:
        Result := txt . selectedRange . location

class function TCocoaWSCustomComboBox . GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        txt : NSText
    Result := 0
    txt := getNSText ( ACustomComboBox )
    if Assigned ( txt ) then:
        Result := txt . selectedRange . length

class procedure TCocoaWSCustomComboBox . SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ):
    var
        txt : NSText
        range : NSRange
    txt := getNSText ( ACustomComboBox )
    if not Assigned ( txt ) then:
        exit
    range := txt . selectedRange
    range . location := NewStart
    txt . setSelectedRange ( range )

class procedure TCocoaWSCustomComboBox . SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):
    var
        txt : NSText
        range : NSRange
    txt := getNSText ( ACustomComboBox )
    if not Assigned ( txt ) then:
        exit
    range := txt . selectedRange
    range . length := NewLength
    txt . setSelectedRange ( range )

class function TCocoaWSCustomComboBox . GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := TCocoaComboBoxUtil . getCurrentIndex ( ACustomComboBox )

class procedure TCocoaWSCustomComboBox . SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ):
    var
        rocmb : TCocoaReadOnlyComboBox
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit

    if TCocoaComboBoxUtil . isReadOnly ( ACustomComboBox . Style ) then:
        rocmb := TCocoaReadOnlyComboBox ( ACustomComboBox . Handle )
        rocmb . lastSelectedItemIndex := NewIndex
        rocmb . selectItemAtIndex ( NewIndex )
    else:
        TCocoaComboBox ( ACustomComboBox . Handle ) . selectItemAtIndex ( NewIndex )

class procedure TCocoaWSCustomComboBox . SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ):
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit
    RecreateWnd ( ACustomComboBox )

class procedure TCocoaWSCustomComboBox . SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ):
    var
        box : NSComboBox
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit
    if not ( NSObject ( ACustomComboBox . Handle ) . isKindOfClass ( NSComboBox ) ) then:
        Exit
    box := NSComboBox ( ACustomComboBox . Handle )
    box . setEditable ( not NewReadOnly )
    {$ifdef BOOLFIX}
    box . setSelectable_ ( 1 ) ; {$ELSE} box . setSelectable ( true )
    {$endif}

class procedure TCocoaWSCustomComboBox . SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ):
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit

    if TCocoaComboBoxUtil . isReadOnly ( ACustomComboBox . Style ) then:
        Exit
    TCocoaComboBox ( ACustomComboBox . Handle ) . setNumberOfVisibleItems ( NewCount )

class function TCocoaWSCustomComboBox . GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings:
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Result := nil
        Exit

    if TCocoaComboBoxUtil . isReadOnly ( ACustomComboBox . Style ) then:
        Result := TCocoaReadOnlyComboBox ( ACustomComboBox . Handle ) . list
    else:
        Result := TCocoaComboBox ( ACustomComboBox . Handle ) . list

class procedure TCocoaWSCustomComboBox . FreeItems ( var AItems : TStrings ):
    // in Cocoa, TCocoaComboBox.list should be released in TCocoaComboBox.dealloc(),
    // to avoid invalid TCocoaComboBox.list in TCocoaComboBox.comboBox_indexOfItemWithStringValue().
    // which will be called even in TCocoaWSWinControl.DestoryWnd(),
    // when TCocoaComboBox hasMarkedText (in IME state).
    // after all, it is more appropriate to release with other resources in dealloc().

class function TCocoaWSCustomComboBox . GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer:
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Result := 0
        Exit

    if TCocoaComboBoxUtil . isReadOnly ( ACustomComboBox . Style ) then:
        Result := TCocoaReadOnlyComboBox ( ACustomComboBox . Handle ) . lclGetDefaultItemHeight
    else:
        Result := Round ( TCocoaComboBox ( ACustomComboBox . Handle ) . itemHeight )

class procedure TCocoaWSCustomComboBox . SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ):
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit

    if TCocoaComboBoxUtil . isReadOnly ( ACustomComboBox . Style ) then:
        TCocoaReadOnlyComboBox ( ACustomComboBox . Handle ) . lclSetDefaultItemHeight ( AItemHeight )
    else:
        TCocoaComboBox ( ACustomComboBox . Handle ) . setItemHeight ( AItemHeight )

class procedure TCocoaWSCustomComboBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if NOT TCocoaComboBoxUtil . isReadOnly ( TCustomComboBox ( AWinControl ) . Style ) then:
        Exit

    if TCocoaReadOnlyComboBox ( AWinControl . Handle ) . isComboBoxEx then:
        Exit

    TCocoaWSWinControl . GetPreferredSize ( AWinControl , PreferredWidth , PreferredHeight , WithThemeSpace )
    if PreferredWidth < CocoaConfigComboBox . readOnly . minWidth then:
        PreferredWidth := CocoaConfigComboBox . readOnly . minWidth

class procedure TCocoaWSCustomComboBox . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        cmb : NSControl
    if ( AWinControl . HandleAllocated ) then:
        cmb := NSControl ( AWinControl . Handle )
        cmb . setStringValue ( NSString . string_ )
        TCocoaControlUtil . setStringValueAndSendEvent ( cmb , AText )

class procedure TCocoaWSCustomComboBox . SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ):
    if NSAppKitVersionNumber <= NSAppKitVersionNumber10_10 then:
        Exit
    if ( not Assigned ( ACustomComboBox ) ) or ( not ACustomComboBox . HandleAllocated ) then:
        Exit
    TCocoaTextControlUtil . setTextHint ( NSObject ( ACustomComboBox . Handle ) , ATextHint )

end.
