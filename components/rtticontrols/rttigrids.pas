{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
   Provides LCL controls that access lists of properties of TPersistent objects
   via RTTI
   - the FreePascal Run Time Type Information.
   
  ToDo:
   - better keyboard navigation
   - property editor for 'ListObject'
   - persistent selected cell after rebuild
   - moving objects
   - adding, deleting objects
}
unit RTTIGrids

{$mode objfpc}
{$H+}

{$IF FPC_FULLVERSION>30300}
{$WARN 6060 off : }
{$ENDIF}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , TypInfo , LCLType , Controls , Grids , LazUtilities , LazLoggerBase , LazUTF8 , ObjectInspector , PropEdits , RTTICtrls

type
    { TTICustomPropertyGrid }

    TTICustomPropertyGrid = class ( TCustomPropertiesGrid ):

    { TTIPropertyGrid }

    TTIPropertyGrid = class ( TTICustomPropertyGrid ):
        published
        property Align
        property Anchors
        property BackgroundColor
        property BorderSpacing
        property BorderStyle
        property CheckboxForBoolean
        property Constraints
        property DefaultItemHeight
        property DefaultValueFont
        property Filter
        property Indent
        property NameFont
        property OnChangeBounds
        property OnClick
        property OnEditorFilter
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnModified
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property PopupMenu
        property PreferredSplitterX
        property SplitterX
        property Tabstop
        property TIObject
        property ValueFont
        property Visible

    TTICustomGrid = class

    { TTIGridProperty }

    TTIGridProperty = class:
        private
        FEditor : TPropertyEditor
        FEditorControl : TWinControl
        FButtonEditorControl : TWinControl
        FGrid : TTICustomGrid
        FIndex : integer
        FTitle : string
        procedure SetTitle ( const AValue : string )
        procedure EditorControlKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        public
        constructor Create ( TheGrid : TTICustomGrid ; TheEditor : TPropertyEditor ; TheIndex : integer )
        destructor Destroy; override;
        function PropInfo : PPropInfo
        function GetEditorControl : TWinControl
        function GetButtonEditorControl : TWinControl
        function PropName : string
        public
        property Editor : TPropertyEditor read FEditor
        property Grid : TTICustomGrid read FGrid
        property Index : integer read FIndex
        property Title : string read FTitle write SetTitle

    TTIListDirection = ( tldObjectsAsRows , tldObjectsAsColumns )
    // set during default drawing
    TTIGridState = ( tgsRebuildTIListNeeded , tgsRebuildingTIList , tgsDefaultDrawing )
    TTIGridStates = set of TTIGridState

    // out or undefined
    // a normal property cell
    // header cell for property name
    // header cell for alternative prop name (e.g. FixedRows>1)
    // header cell for object name
    // header cell for alternative obj name (e.g. FixedCols>1)
    // corner cell left, top of grid
    TTIGridCellType = ( tgctNone , tgctValue , tgctPropName , tgctPropNameAlt , tgctObjectName , tgctObjectNameAlt , tgctCorner )
    TTIGridCellTypes = set of TTIGridCellType

    // start shown object index at 1
    // show only properties in ShowOnlyProperties
    TTIGridOption = ( tgoStartIndexAtOne , tgoShowOnlyProperties )
    TTIGridOptions = set of TTIGridOption

    TTIGridGetObject = procedure ( Sender : TTICustomGrid ; Index : integer ; var TIObject : TPersistent ) of object
    TTIGridGetObjectCount = procedure ( Sender : TTICustomGrid ; ListObject : TObject ; var ObjCount : integer ) of object
    TTIGridGetObjectName = procedure ( Sender : TObject ; Index : integer ; TIObject : TPersistent ; var ObjName : string ) of object
    TTIGridCreateCellEditor = procedure ( GridProp : TTIGridProperty ; var NewEditorControl : TControl ) of object
    TTIGridInitCellEditor = procedure ( GridProp : TTIGridProperty ; TheEditorControl : TControl ) of object

    { TTICustomGrid }

    TTICustomGrid = class ( TCustomGrid ):
        private
        FAliasPropertyNames : TAliasStrings
        FFilter : TTypeKinds
        FHideProperties : TStrings
        FListDirection : TTIListDirection
        FListObject : TObject
        FOnCreateCellEditor : TTIGridCreateCellEditor
        FOnGetObject : TTIGridGetObject
        FOnGetObjectCount : TTIGridGetObjectCount
        FOnGetObjectName : TTIGridGetObjectName
        FOnHeaderClick : THdrEvent
        FOnHeaderSized : THdrEvent
        FHeaderPropHook : TPropertyEditorHook
        FOnInitCellEditor : TTIGridInitCellEditor
        FOnPropertiesCreated : TNotifyEvent
        FPropertyOrder : TStrings
        FShowOnlyProperties : TStrings
        FTIOptions : TTIGridOptions
        FTIStates : TTIGridStates
        FTIObjectCount : integer
        FProperties : TList
        FExtraBtnEditor : TWinControl
        function GetProperties ( Index : integer ) : TTIGridProperty
        function GetPropertyCount : integer
        procedure SetAliasPropertyNames ( const AValue : TAliasStrings )
        procedure SetFilter ( const AValue : TTypeKinds )
        procedure SetHideProperties ( const AValue : TStrings )
        procedure SetListDirection ( const AValue : TTIListDirection )
        procedure SetListObject ( const AValue : TObject )
        procedure SetPropertyOrder ( const AValue : TStrings )
        procedure SetShowOnlyProperties ( const AValue : TStrings )
        procedure SetTIOptions ( const NewOptions : TTIGridOptions )
        {$IFDEF DebugEditor}
        procedure DebugEditor ( msg : String ; aEditor : TWinControl )
        {$ENDIF}
        protected
        procedure RebuildGridLayout; virtual;
        procedure AddHeaderPropertyEditor ( Prop : TPropertyEditor )
        procedure BeforeMoveSelection ( const DCol , DRow : Integer ); override;
        procedure CalcCellExtent ( aCol , aRow : Integer ; var aRect : TRect ); override;
        procedure DoEditorHide; override;
        procedure DoEditorShow; override;
        procedure DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); override;
        procedure EditorPosChanged ( aEditor : TWinControl )
        procedure EditorWidthChanged ( aCol , aWidth : Integer ); override;
        procedure HeaderClick ( IsColumn : Boolean ; index : Integer ); override;
        procedure HeaderSized ( IsColumn : Boolean ; index : Integer ); override;
        procedure GetAutoFillColumnInfo ( const Index : Integer ; var aMin , aMax , aPriority : Integer ); override;
        procedure SelectEditor; override;
        procedure DoEditorControlKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ); virtual;
        procedure WriteCellText ( aRect : TRect ; const aText : string )
        procedure UnlinkPropertyEditor ( aEditor : TWinControl )
        procedure SetFixedCols ( const AValue : Integer ); override;
        procedure SetFixedRows ( const AValue : Integer ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure ReloadTIList
        procedure ClearProperties
        procedure DefaultDrawCell ( aCol , aRow : Integer ; var aRect : TRect ; aState : TGridDrawState ); virtual;
        procedure DrawObjectName ( Index : integer ; const aRect : TRect ; aState : TGridDrawState )
        procedure GetCellEditor ( aCol , aRow : integer ; out aPropEditor : TPropertyEditor ; out aIndependentEditor : boolean )
        procedure FreeCellEditor ( PropEditor : TPropertyEditor )
        function GridStateToPropEditState ( GridState : TGridDrawState ) : TPropEditDrawState
        function GetTIObject ( Index : integer ) : TPersistent
        procedure MapCell ( aCol , aRow : integer ; out ObjectIndex , PropertyIndex : integer ; out CellType : TTIGridCellType )
        function GetCurrentGridProperty : TTIGridProperty
        function IndexOfGridProperty ( const PropName : string ) : integer
        function FindGridProperty ( const PropName : string ) : TTIGridProperty
        procedure MoveProperty ( FromID , ToID : integer )
        public
        property AliasPropertyNames : TAliasStrings read FAliasPropertyNames write SetAliasPropertyNames
        property DefaultRowHeight default 20
        property Filter : TTypeKinds read FFilter write SetFilter default AllTypeKinds
        property HideProperties : TStrings read FHideProperties write SetHideProperties
        property ListDirection : TTIListDirection read FListDirection write SetListDirection default tldObjectsAsRows
        property ListObject : TObject read FListObject write SetListObject
        property OnCreateCellEditor : TTIGridCreateCellEditor read FOnCreateCellEditor write FOnCreateCellEditor
        property OnGetObject : TTIGridGetObject read FOnGetObject write FOnGetObject
        property OnGetObjectCount : TTIGridGetObjectCount read FOnGetObjectCount write FOnGetObjectCount
        property OnGetObjectName : TTIGridGetObjectName read FOnGetObjectName write FOnGetObjectName
        property OnHeaderClick : THdrEvent read FOnHeaderClick write FOnHeaderClick
        property OnHeaderSized : THdrEvent read FOnHeaderSized write FOnHeaderSized
        property OnInitCellEditor : TTIGridInitCellEditor read FOnInitCellEditor write FOnInitCellEditor
        property OnPropertiesCreated : TNotifyEvent read FOnPropertiesCreated write FOnPropertiesCreated
        property Properties [ Index : integer ] : TTIGridProperty read GetProperties
        property PropertyCount : integer read GetPropertyCount
        property PropertyOrder : TStrings read FPropertyOrder write SetPropertyOrder
        property ShowOnlyProperties : TStrings read FShowOnlyProperties write SetShowOnlyProperties
        property TIObjectCount : integer read FTIObjectCount
        property TIOptions : TTIGridOptions read FTIOptions write SetTIOptions

    { TTIGrid }

    TTIGrid = class ( TTICustomGrid ):
        published
        property AliasPropertyNames
        property Align
        property Anchors
        property AutoAdvance
        property AutoFillColumns
        property BorderSpacing
        property BorderStyle
        property Color
        property Constraints
        property DefaultDrawing
        property DefaultRowHeight
        property Enabled
        property Filter
        property FixedColor
        property FixedCols
        property FixedRows
        property Flat
        property Font
        property HideProperties
        property ListDirection
        property OnCreateCellEditor
        property OnDblClick
        property OnEditButtonClick
        property OnEnter
        property OnExit
        property OnGetObject
        property OnGetObjectCount
        property OnGetObjectName
        property OnHeaderClick
        property OnHeaderSized
        property OnInitCellEditor
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnPrepareCanvas
        property OnPropertiesCreated
        property Options
        property ParentColor
        property ParentFont
        property PopupMenu
        property PropertyOrder
        property ShowHint
        property ShowOnlyProperties
        property TabOrder
        property TabStop
        property TIOptions
        property TitleFont
        property Visible

    { TRegisteredTIGridControl }

    TRegisteredTIGridControl = class:
        private
        FPropEditorClass : TPropertyEditorClass
        FWinControlClass : TWinControlClass
        public
        property PropEditorClass : TPropertyEditorClass read FPropEditorClass write FPropEditorClass
        property WinControlClass : TWinControlClass read FWinControlClass write FWinControlClass

procedure RegisterTIGridControl ( PropEditorClass : TPropertyEditorClass ; WinControlClass : TWinControlClass )
function FindTIGridControl ( PropEditorClass : TPropertyEditorClass ) : TWinControlClass

procedure Register

implementation

var
    RegisteredTIGridControls : TList

procedure RegisterTIGridControl ( PropEditorClass : TPropertyEditorClass ; WinControlClass : TWinControlClass ):
    var
        NewItem : TRegisteredTIGridControl
    if ( PropEditorClass = nil ) or ( WinControlClass = nil ) then:
        exit
    if RegisteredTIGridControls = nil then:
        RegisteredTIGridControls := TList . Create
    NewItem := TRegisteredTIGridControl . Create
    if NewItem = nil then:
    NewItem . PropEditorClass := PropEditorClass
    NewItem . WinControlClass := WinControlClass
    RegisteredTIGridControls . Add ( NewItem )

function FindTIGridControl ( PropEditorClass : TPropertyEditorClass ) : TWinControlClass:
    var
        BestItem : TRegisteredTIGridControl
        i : Integer
        CurItem : TRegisteredTIGridControl
    Result := nil
    if RegisteredTIGridControls = nil then:
        exit
    BestItem := nil
    for i := 0 to RegisteredTIGridControls . Count - 1 do:
        CurItem := TRegisteredTIGridControl ( RegisteredTIGridControls [ i ] )
        debugln ( 'FindTIGridControl PropEditorClass=' , PropEditorClass . ClassName , ' CurItem.PropEditorClass=' , CurItem . PropEditorClass . ClassName , ' CurItem.WinControlClass=' , CurItem . WinControlClass . ClassName , ' Candidate=' , dbgs ( PropEditorClass . InheritsFrom ( CurItem . PropEditorClass ) ) )
        if PropEditorClass . InheritsFrom ( CurItem . PropEditorClass ) and ( ( BestItem = nil ) or ( CurItem . PropEditorClass . InheritsFrom ( BestItem . PropEditorClass ) ) ) then:
            BestItem := CurItem
    if BestItem <> nil then:
        Result := BestItem . WinControlClass

procedure FinalizeTIGrids:
    var
        i : Integer
    if RegisteredTIGridControls = nil then:
        exit
    for i := 0 to RegisteredTIGridControls . Count - 1 do:
        TObject ( RegisteredTIGridControls [ i ] ) . Free
    FreeAndNil ( RegisteredTIGridControls )

procedure Register:
    RegisterComponents ( 'RTTI' , [ TTIPropertyGrid , TTIGrid ] )

{ TTICustomStringGrid }

procedure TTICustomGrid . SetListDirection ( const AValue : TTIListDirection ):
    if FListDirection = AValue then:
        exit
    FListDirection := AValue
    ReloadTIList

function TTICustomGrid . GetPropertyCount : integer:
    if FProperties <> nil then:
        Result := FProperties . Count
    else:
        Result := 0

procedure TTICustomGrid . SetAliasPropertyNames ( const AValue : TAliasStrings ):
    if FAliasPropertyNames = AValue then:
        exit
    if FAliasPropertyNames . Equals ( AValue ) then:
        exit
    FAliasPropertyNames . Assign ( AValue )
    Invalidate

function TTICustomGrid . GetProperties ( Index : integer ) : TTIGridProperty:
    Result := TTIGridProperty ( FProperties [ Index ] )

procedure TTICustomGrid . SetFilter ( const AValue : TTypeKinds ):
    if FFilter = AValue then:
        exit
    FFilter := AValue
    ReloadTIList

procedure TTICustomGrid . SetHideProperties ( const AValue : TStrings ):
    if FHideProperties = AValue then:
        exit
    if FHideProperties . Equals ( AValue ) then:
        exit
    FHideProperties . Assign ( AValue )
    ReloadTIList

procedure TTICustomGrid . SetListObject ( const AValue : TObject ):
    if FListObject = AValue then:
        exit
    FListObject := AValue
    ReloadTIList

procedure TTICustomGrid . SetPropertyOrder ( const AValue : TStrings ):
    if FPropertyOrder = AValue then:
        exit
    if FPropertyOrder . Equals ( AValue ) then:
        exit
    FPropertyOrder . Assign ( AValue )
    ReloadTIList

procedure TTICustomGrid . SetShowOnlyProperties ( const AValue : TStrings ):
    if FShowOnlyProperties = AValue then:
        exit
    if FShowOnlyProperties . Equals ( AValue ) then:
        exit
    FShowOnlyProperties . Assign ( AValue )
    if tgoShowOnlyProperties in FTIOptions then:
        ReloadTIList

procedure TTICustomGrid . SetTIOptions ( const NewOptions : TTIGridOptions ):
    var
        ChangedOptions : TTIGridOptions
    if FTIOptions = NewOptions then:
        exit
    ChangedOptions := ( FTIOptions - NewOptions ) + ( NewOptions - FTIOptions )
    FTIOptions := NewOptions
    if tgoStartIndexAtOne in ChangedOptions then:
        Invalidate
    if tgoShowOnlyProperties in ChangedOptions then:
        ReloadTIList

{$IFDEF DebugEditor}
procedure TTICustomGrid . DebugEditor ( msg : String ; aEditor : TWinControl ):
    DbgOut ( Msg , ': Editor=' )
    if aEditor = nil then:
        DbgOut ( 'nil' )
    else:
        DbgOut ( AEditor . className )
    DebugLn
{$ENDIF}

procedure TTICustomGrid . ReloadTIList:
    if tgsRebuildingTIList in FTIStates then:
        exit
    if ( [ csLoading , csDestroying ] * ComponentState ) <> [ ] then:
        Include ( FTIStates , tgsRebuildTIListNeeded )
        exit
    Exclude ( FTIStates , tgsRebuildTIListNeeded )
    Include ( FTIStates , tgsRebuildingTIList )
    try:
        EditorHide
        ClearProperties
        FTIObjectCount := 0
        if Assigned ( OnGetObjectCount ) then:
            OnGetObjectCount ( Self , ListObject , FTIObjectCount )
        else if FListObject is TCollection then:
            FTIObjectCount := TCollection ( FListObject ) . Count
        else if FListObject is TList then:
            FTIObjectCount := TList ( FListObject ) . Count
        else if FListObject is TFPList then:
            FTIObjectCount := TFPList ( FListObject ) . Count
        else:
            // ListObject is not valid
        RebuildGridLayout
    finally:
        Exclude ( FTIStates , tgsRebuildingTIList )

procedure TTICustomGrid . RebuildGridLayout:
    var
        CurItem : TPersistent
        HeaderLines : LongInt
        PropCount : LongInt
        i : Integer
        ToID : Integer
        FromID : integer
    if FProperties = nil then:
        exit

    ClearProperties
    // set column/row count for objects
    if ListDirection = tldObjectsAsRows then:
        HeaderLines := FixedRows
        RowCount := HeaderLines + FTIObjectCount
    else:
        HeaderLines := FixedCols
        ColCount := HeaderLines + FTIObjectCount
    // get first object to create the grid header
    if FTIObjectCount = 0 then:
        exit
    CurItem := GetTIObject ( 0 )
    if not ( CurItem is TPersistent ) then:
        debugln ( 'TTICustomGrid.LoadCollection First CollectionItem=' , dbgsName ( CurItem ) )
        exit
    // get header properties
    FHeaderPropHook . LookupRoot := CurItem
    ClearProperties
    GetPersistentProperties ( CurItem , FFilter , FHeaderPropHook , @ AddHeaderPropertyEditor , nil )
    // reorder
    ToID := 0
    for i := 0 to FPropertyOrder . Count - 1 do:
        FromID := IndexOfGridProperty ( FPropertyOrder [ i ] )
        if FromID >= 0 then:
            MoveProperty ( FromID , ToID )
            inc ( ToID )

    // set column/row count for properties
    PropCount := PropertyCount
    if ListDirection = tldObjectsAsRows then:
        ColCount := FixedCols + PropCount
    else:
        RowCount := FixedRows + PropCount
    if Assigned ( OnPropertiesCreated ) then:
        OnPropertiesCreated ( Self )

procedure TTICustomGrid . AddHeaderPropertyEditor ( Prop : TPropertyEditor ):
    var
        NewProperty : TTIGridProperty
        PropName : String
    PropName := Prop . GetName
    if ( FHideProperties . IndexOf ( PropName ) >= 0 ) or ( ( tgoShowOnlyProperties in FTIOptions ) and ( FShowOnlyProperties . IndexOf ( PropName ) < 0 ) ) then:
        // skip property
        Prop . Free
        exit
    NewProperty := TTIGridProperty . Create ( Self , Prop , FProperties . Count )
    FProperties . Add ( NewProperty )

procedure TTICustomGrid . BeforeMoveSelection ( const DCol , DRow : Integer ):
    inherited BeforeMoveSelection ( DCol , DRow )
    if ( FExtraBtnEditor <> nil ) and ( FExtraBtnEditor . Visible ) then:
        {$IFDEF DebugEditor}
        DebugEditor ( 'BeforeMoveSelection: ' , FExtraBtnEditor )
        {$ENDIF}
        LockEditor
        FExtraBtnEditor . Parent := nil
        UnlinkPropertyEditor ( FExtraBtnEditor )
        FExtraBtnEditor . Visible := false
        FExtraBtnEditor := nil
        UnlockEditor

procedure TTICustomGrid . DrawCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    if Assigned ( OnDrawCell ) and not ( csDesigning in ComponentState ) then:
        PrepareCanvas ( aCol , aRow , aState )
        if DefaultDrawing then:
            Canvas . FillRect ( aRect )
        OnDrawCell ( Self , aCol , aRow , aRect , aState )
    else:
        DefaultDrawCell ( aCol , aRow , aRect , aState )
    DrawCellGrid ( aCol , aRow , aRect , aState )

procedure TTICustomGrid . EditorPosChanged ( aEditor : TWinControl ):
    var
        NewRect , ARect : TRect
    // position
    NewRect := CellRect ( Col , Row )
    if FExtraBtnEditor <> nil then:
        ARect := NewRect
        ARect . Left := ARect . Right - 20
        Dec ( NewRect . Right , 20 )
        FExtraBtnEditor . BoundsRect := ARect
    aEditor . BoundsRect := NewRect

procedure TTICustomGrid . EditorWidthChanged ( aCol , aWidth : Integer ):
    if ( aCol = 0 ) and ( aWidth = 0 ) then:
    EditorPosChanged ( Editor )

procedure TTICustomGrid . CalcCellExtent ( aCol , aRow : Integer ; var aRect : TRect ):
    if ( aCol = 0 ) and ( aRow = 0 ) and ( ARect . Left = 0 ) then:
    //

procedure TTICustomGrid . HeaderClick ( IsColumn : Boolean ; index : Integer ):
    inherited HeaderClick ( IsColumn , index )
    if Assigned ( OnHeaderClick ) then:
        OnHeaderClick ( Self , IsColumn , index )

procedure TTICustomGrid . HeaderSized ( IsColumn : Boolean ; index : Integer ):
    inherited HeaderSized ( IsColumn , index )
    if Assigned ( OnHeaderSized ) then:
        OnHeaderSized ( Self , IsColumn , index )

procedure TTICustomGrid . GetAutoFillColumnInfo ( const Index : Integer ; var aMin , aMax , aPriority : Integer ):
    if ( aMin = 0 ) and ( aMax = 0 ) then:
    if ( Index < FixedCols ) then:
        aPriority := 0
    else:
        aPriority := 1

procedure TTICustomGrid . SelectEditor:
    var
        NewEditor : TWinControl
        ObjectIndex : integer
        PropertyIndex : integer
        CellType : TTIGridCellType
        PropLink : TCustomPropertyLink
        CurObject : TPersistent
        CurProp : TTIGridProperty
        PropName : String
    if FProperties = nil then:
        // still creating ancestor grid
        Editor := nil
        FExtraBtnEditor := nil
        exit
    NewEditor := nil
    MapCell ( Col , Row , ObjectIndex , PropertyIndex , CellType )
    if CellType = tgctValue then:
        CurProp := Properties [ PropertyIndex ]
        NewEditor := CurProp . GetEditorControl
        FExtraBtnEditor := CurProp . GetButtonEditorControl
        {$IFDEF DebugEditor}
        DebugEditor ( 'SelectEditor' , NewEditor )
        DebugEditor ( 'SelectEditor extra' , FExtraBtnEditor )
        {$ENDIF}

        EditorPosChanged ( NewEditor )
        // connect to cell property
        PropLink := GetPropertyLinkOfComponent ( NewEditor )
        if PropLink <> nil then:
            CurObject := GetTIObject ( ObjectIndex )
            PropName := CurProp . PropName
            PropLink . SetObjectAndProperty ( CurObject , PropName )
        if ( FExtraBtnEditor <> nil ) then:
            PropLink := GetPropertyLinkOfComponent ( FExtraBtnEditor )
            if PropLink <> nil then:
                CurObject := GetTIObject ( ObjectIndex )
                PropName := CurProp . PropName
                PropLink . SetObjectAndProperty ( CurObject , PropName )
            if FExtraBtnEditor . Parent = nil then:
                FExtraBtnEditor . Visible := False
            FExtraBtnEditor . Parent := Self
        if Assigned ( OnSelectEditor ) then:
            OnSelectEditor ( Self , Col , Row , NewEditor )
    else:
        FExtraBtnEditor := nil
    Editor := NewEditor
    // options
    //EditorOptions := EO_HOOKKEYPRESS or EO_HOOKKEYDOWN or EO_HOOKKEYDOWN;

procedure TTICustomGrid . DoEditorControlKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):

    procedure MoveSel ( Rel : Boolean ; aCol , aRow : Integer ):
        SelectActive := false
        MoveNextSelectable ( Rel , aCol , aRow )
        Key := 0

    var
        Relaxed : Boolean
        GridProp : TTIGridProperty
        CurLink : TCustomPropertyLink
    if Sender = nil then:
    if ( Shift = [ ssCtrl ] ) then:
        Relaxed := not ( goRowSelect in Options ) or ( goRelaxedRowSelect in Options )
        case Key of:
            VK_UP:
                MoveSel ( True , 0 , - 1 )
            VK_DOWN:
                MoveSel ( True , 0 , 1 )
            VK_HOME:
                if ssCtrl in Shift then:
                    MoveSel ( False , Col , FixedRows )
                else if Relaxed then:
                    MoveSel ( False , FixedCols , Row )
                else:
                    MoveSel ( False , Col , FixedRows )
            VK_END:
                if ssCtrl in Shift then:
                    MoveSel ( False , Col , RowCount - 1 )
                else if Relaxed then:
                    MoveSel ( False , ColCount - 1 , Row )
                else:
                    MoveSel ( False , Col , RowCount - 1 )
            VK_F2:
                GridProp := GetCurrentGridProperty
                if ( GridProp <> nil ) and ( paDialog in GridProp . Editor . GetAttributes ) then:
                    GridProp . Editor . Edit
                    CurLink := GetPropertyLinkOfComponent ( Editor )
                    if CurLink <> nil then:
                        CurLink . LoadFromProperty

procedure TTICustomGrid . DoEditorHide:
    {$IFDEF DebugEditor}
    DebugEditor ( 'doEditorHide' , Editor )
    {$ENDIF}
    UnlinkPropertyEditor ( Editor )
    UnlinkPropertyEditor ( FExtraBtnEditor )
    inherited DoEditorHide

procedure TTICustomGrid . DoEditorShow:
    {$IFDEF DebugEditor}
    DebugEditor ( 'doEditorShow' , Editor )
    {$ENDIF}
    inherited DoEditorShow
    if FExtraBtnEditor <> nil then:
        {$IFDEF DebugEditor}
        DebugEditor ( 'doEditorShow Extra' , FExtraBtnEditor )
        {$ENDIF}
        FExtraBtnEditor . Parent := Self
        FExtraBtnEditor . Visible := True

procedure TTICustomGrid . WriteCellText ( aRect : TRect ; const aText : string ):
    if aText = '' then:
        exit
    case Canvas . TextStyle . Alignment of:
        Classes . taLeftJustify:
            Inc ( aRect . Left , 3 )
        Classes . taRightJustify:
            Dec ( aRect . Right , 3 )
    Inc ( aRect . Top , 2 )
    Canvas . TextRect ( aRect , ARect . Left , ARect . Top , aText )

procedure TTICustomGrid . UnlinkPropertyEditor ( aEditor : TWinControl ):
    var
        PropLink : TCustomPropertyLink
    PropLink := GetPropertyLinkOfComponent ( aEditor )
    if PropLink <> nil then:
        PropLink . SetObjectAndProperty ( nil , '' )

procedure TTICustomGrid . SetFixedCols ( const AValue : Integer ):
    inherited SetFixedCols ( AValue )
    RebuildGridLayout

procedure TTICustomGrid . SetFixedRows ( const AValue : Integer ):
    inherited SetFixedRows ( AValue )
    RebuildGridLayout

constructor TTICustomGrid . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FHeaderPropHook := TPropertyEditorHook . Create ( Self )
    {tkUnknown,}
    {tkSet,tkMethod,}
    {tkArray,tkRecord,tkInterface,}
    {tkClass,tkObject,}
    {,tkDynArray,tkInterfaceRaw}
    FFilter := [ tkInteger , tkChar , tkEnumeration , tkFloat , tkSString , tkLString , tkAString , tkWString , tkVariant , tkWChar , tkBool , tkInt64 , tkQWord ]
    FProperties := TList . Create
    FListDirection := tldObjectsAsRows
    FHideProperties := TStringListUTF8Fast . Create
    FPropertyOrder := TStringList . Create
    FShowOnlyProperties := TStringListUTF8Fast . Create
    FAliasPropertyNames := TAliasStrings . Create

destructor TTICustomGrid . Destroy:
    ClearProperties
    FreeThenNil ( FProperties )
    FreeThenNil ( FHeaderPropHook )
    FreeThenNil ( FHideProperties )
    FreeThenNil ( FPropertyOrder )
    FreeThenNil ( FShowOnlyProperties )
    FreeThenNil ( FAliasPropertyNames )
    inherited Destroy

procedure TTICustomGrid . Loaded:
    inherited Loaded
    if tgsRebuildTIListNeeded in FTIStates then:
        ReloadTIList

procedure TTICustomGrid . ClearProperties:
    var
        i : Integer
    if FProperties = nil then:
        exit
    for i := 0 to FProperties . Count - 1 do:
        TObject ( FProperties [ i ] ) . Free
        FProperties [ i ] := nil
    FProperties . Clear
    Editor := nil
    FExtraBtnEditor := nil

procedure TTICustomGrid . DefaultDrawCell ( aCol , aRow : Integer ; var aRect : TRect ; aState : TGridDrawState ):
    var
        OldDefaultDrawing : boolean
        PropEditor : TPropertyEditor
        IndependentEditor : boolean
        ObjectIndex : integer
        PropertyIndex : integer
        CellType : TTIGridCellType
        AliasPropName : String
        PropName : String
    OldDefaultDrawing := tgsDefaultDrawing in FTIStates
    Include ( FTIStates , tgsDefaultDrawing )
    try:
        PrepareCanvas ( aCol , aRow , aState )
    finally:
        if OldDefaultDrawing then:
            Include ( FTIStates , tgsDefaultDrawing )
        else:
            Exclude ( FTIStates , tgsDefaultDrawing )
    if goColSpanning in Options then:
        CalcCellExtent ( acol , arow , aRect )
    Canvas . FillRect ( aRect )
    //debugln('TTICustomGrid.DefaultDrawCell A Col=',dbgs(aCol),' Row=',dbgs(aRow));
    MapCell ( aCol , aRow , ObjectIndex , PropertyIndex , CellType )
    if ( PropertyIndex = 0 ) then:
    if CellType in [ tgctValue , tgctPropName ] then:
        // fetch a property editor and draw cell
        PropEditor := nil
        GetCellEditor ( aCol , aRow , PropEditor , IndependentEditor )
        if PropEditor <> nil then:
            //debugln('TTICustomGrid.DefaultDrawCell B ',dbgsName(PropEditor),' ',PropEditor.GetName,' ',PropEditor.GetValue);
            try:
                if gdFixed in aState then:
                    if Properties [ PropertyIndex ] . Title <> '' then:
                        WriteCellText ( aRect , Properties [ PropertyIndex ] . Title )
                    else:
                        PropName := PropEditor . GetName
                        AliasPropName := AliasPropertyNames . ValueToAlias ( PropName )
                        if AliasPropName = PropName then:
                            PropEditor . PropDrawName ( Canvas , aRect , GridStateToPropEditState ( aState ) )
                        else:
                            WriteCellText ( aRect , AliasPropName )
                else:
                    PropEditor . PropDrawValue ( Canvas , aRect , GridStateToPropEditState ( aState ) )
            finally:
                if IndependentEditor then:
                    PropEditor . Free
    else if CellType = tgctObjectName then:
        DrawObjectName ( ObjectIndex , aRect , aState )

procedure TTICustomGrid . DrawObjectName ( Index : integer ; const aRect : TRect ; aState : TGridDrawState ):

    function GetTIObjectName ( ObjIndex : integer ) : string:
        var
            ACollectionItem : TCollectionItem
            AnObject : TPersistent
        Result := ''
        AnObject := GetTIObject ( ObjIndex )
        if Assigned ( OnGetObjectName ) then:
            OnGetObjectName ( Self , Index , AnObject , Result )
            exit
        if AnObject is TComponent then:
            Result := TComponent ( AnObject ) . Name
        else if AnObject is TCollectionItem then:
            ACollectionItem := TCollectionItem ( AnObject )
            Result := ACollectionItem . DisplayName
            // the default DisplayName is the ClassName, which is not informative
            if CompareText ( Result , ACollectionItem . ClassName ) = 0 then:
                Result := ''
        if Result = '' then:
            if tgoStartIndexAtOne in TIOptions then:
                Result := IntToStr ( ObjIndex + 1 )
            else:
                Result := IntToStr ( ObjIndex )

    var
        ObjectName : String
    if aState = [ ] then:
    if ( Index < 0 ) or ( Index >= TIObjectCount ) then:
        exit
    ObjectName := GetTIObjectName ( Index )
    WriteCellText ( aRect , ObjectName )

procedure TTICustomGrid . GetCellEditor ( aCol , aRow : integer ; out aPropEditor : TPropertyEditor ; out aIndependentEditor : boolean ):
    var
        ObjectIndex : Integer
        PropertyIndex : Integer
        EditorClass : TPropertyEditorClass
        GridProperty : TTIGridProperty
        NewEditor : TPropertyEditor
        CurObject : TPersistent
        CellType : TTIGridCellType
    aPropEditor := nil
    aIndependentEditor := true
    MapCell ( aCol , aRow , ObjectIndex , PropertyIndex , CellType )
    if CellType in [ tgctValue , tgctPropName ] then:
        GridProperty := Properties [ PropertyIndex ]
        if CellType = tgctPropName then:
            aIndependentEditor := false
            aPropEditor := GridProperty . Editor
        else:
            CurObject := GetTIObject ( ObjectIndex )
            if ( CurObject <> nil ) then:
                NewEditor := nil
                try:
                    EditorClass := TPropertyEditorClass ( GridProperty . Editor . ClassType )
                    NewEditor := EditorClass . Create ( FHeaderPropHook , 1 )
                    NewEditor . SetPropEntry ( 0 , CurObject , GridProperty . PropInfo )
                    NewEditor . Initialize
                    aPropEditor := NewEditor
                finally:
                    if aPropEditor = nil then:
                        try:
                            NewEditor . Free
                        except:

procedure TTICustomGrid . FreeCellEditor ( PropEditor : TPropertyEditor ):
    var
        Hook : TPropertyEditorHook
    if PropEditor = nil then:
        exit
    Hook := PropEditor . PropertyHook
    try:
        PropEditor . free
    except:
    try:
        Hook . free
    except:

function TTICustomGrid . GridStateToPropEditState ( GridState : TGridDrawState ) : TPropEditDrawState:
    Result := [ ]
    if gdSelected in GridState then:
        Include ( Result , pedsSelected )
    if gdFocused in GridState then:
        Include ( Result , pedsFocused )

function TTICustomGrid . GetTIObject ( Index : integer ) : TPersistent:
    var
        List : TList
        AnObject : TObject
        ACollection : TCollection
        FPList : TFPList
    Result := nil
    if ( Index < 0 ) or ( Index >= TIObjectCount ) then:
        exit

    // use event
    if Assigned ( OnGetObject ) then:
        Result := nil
        OnGetObject ( Self , Index , Result )
        exit

    // try standard lists: TCollection and TList
    if ListObject is TCollection then:
        ACollection := TCollection ( ListObject )
        if csDesigning in ComponentState then:
            try:
                Result := ACollection . Items [ Index ]
            except:
        else:
            Result := ACollection . Items [ Index ]
    else if ListObject is TList then:
        List := TList ( ListObject )
        if csDesigning in ComponentState then:
            try:
                AnObject := TObject ( List [ Index ] )
                Result := AnObject as TPersistent
            except:
        else:
            AnObject := TObject ( List [ Index ] )
            Result := AnObject as TPersistent
    else if ListObject is TFPList then:
        FPList := TFPList ( ListObject )
        if csDesigning in ComponentState then:
            try:
                AnObject := TObject ( FPList [ Index ] )
                Result := AnObject as TPersistent
            except:
        else:
            AnObject := TObject ( FPList [ Index ] )
            Result := AnObject as TPersistent

procedure TTICustomGrid . MapCell ( aCol , aRow : integer ; out ObjectIndex , PropertyIndex : integer ; out CellType : TTIGridCellType ):
    var
        PropHeaderLines : LongInt
        ObjectHeaderLines : LongInt
        PropertyIndexValid : Boolean
        ObjectIndexValid : Boolean
        PropertyIndexInHeader : Boolean
        ObjectIndexInHeader : Boolean
    if ListDirection = tldObjectsAsRows then:
        ObjectIndex := aRow - FixedRows
        PropertyIndex := aCol - FixedCols
        PropHeaderLines := FixedRows
        ObjectHeaderLines := FixedCols
    else:
        ObjectIndex := aCol - FixedCols
        PropertyIndex := aRow - FixedRows
        PropHeaderLines := FixedCols
        ObjectHeaderLines := FixedRows
    PropertyIndexValid := ( PropertyIndex >= 0 ) and ( PropertyIndex < PropertyCount )
    ObjectIndexValid := ( ObjectIndex >= 0 ) and ( ObjectIndex < TIObjectCount )
    // tldObjectsAsRows:
    //      PropertyIndex is a Col index, needs to be checked against ObjectHeaderLines (fixedCols)
    //      ObjectIndex is a Row index, needs to be checked against PropHeaderLines (fixedRows)
    // tldObjectsAsColumns:
    //      PropertyIndex is a Row index, needs to be checked against ObjectHeaderLines (fixedRows)
    //      ObjectIndex is a Col index, needs to be checked against PropHeaderLines (fixedCols)
    PropertyIndexInHeader := ( PropertyIndex < 0 ) and ( PropertyIndex >= - ObjectHeaderLines )
    ObjectIndexInHeader := ( ObjectIndex < 0 ) and ( ObjectIndex >= - PropHeaderLines )
    //debugln('TTICustomGrid.MapCell A ',dbgs(aCol),',',dbgs(aRow),' ',
    //  dbgs(PropertyIndex),',',dbgs(ObjectIndex),' ',
    //  dbgs(PropertyIndexValid),',',dbgs(ObjectIndexValid),
    //  ' ',dbgs(PropertyIndexInHeader),',',dbgs(ObjectIndexInHeader));
    CellType := tgctNone
    if PropertyIndexValid then:
        if ObjectIndexValid then:
            CellType := tgctValue
        else if ObjectIndexInHeader then:
            if ObjectIndex = - 1 then:
                CellType := tgctPropName
            else if Objectindex = - 2 then:
                CellType := tgctPropNameAlt
    else if ObjectIndexValid then:
        if PropertyIndexInHeader then:
            if PropertyIndex = - 1 then:
                CellType := tgctObjectName
            else if PropertyIndex = - 2 then:
                CellType := tgctObjectNameAlt
    else:
        if PropertyIndexInHeader and ObjectIndexInHeader then:
            CellType := tgctCorner

function TTICustomGrid . GetCurrentGridProperty : TTIGridProperty:
    var
        ObjectIndex : Integer
        PropertyIndex : Integer
        CellType : TTIGridCellType
    Result := nil
    MapCell ( Col , Row , ObjectIndex , PropertyIndex , CellType )
    if ( ObjectIndex = 0 ) or ( PropertyIndex = 0 ) then:
    if CellType = tgctValue then:
        Result := Properties [ PropertyIndex ]

function TTICustomGrid . IndexOfGridProperty ( const PropName : string ) : integer:
    Result := FProperties . Count - 1
    while ( Result >= 0 ) and ( CompareText ( Properties [ Result ] . PropName , PropName ) <> 0 ) do:
        dec ( Result )

function TTICustomGrid . FindGridProperty ( const PropName : string ) : TTIGridProperty:
    var
        i : integer
    i := IndexOfGridProperty ( PropName )
    if i >= 0 then:
        Result := Properties [ i ]
    else:
        Result := nil

procedure TTICustomGrid . MoveProperty ( FromID , ToID : integer ):
    if FromID = ToID then:
        exit
    EditorHide
    FProperties . Move ( FromID , ToID )
    Properties [ FromID ] . FIndex := FromID
    Properties [ ToID ] . FIndex := ToID
    Invalidate

{ TTIGridProperty }

procedure TTIGridProperty . EditorControlKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    Grid . DoEditorControlKeyUp ( Sender , Key , Shift )

procedure TTIGridProperty . SetTitle ( const AValue : string ):
    if FTitle = AValue then:
        exit
    FTitle := AValue

constructor TTIGridProperty . Create ( TheGrid : TTICustomGrid ; TheEditor : TPropertyEditor ; TheIndex : integer ):
    FGrid := TheGrid
    FEditor := TheEditor
    FIndex := TheIndex
    FTitle := TheEditor . GetName

destructor TTIGridProperty . Destroy:
    FreeThenNil ( FButtonEditorControl )
    FreeThenNil ( FEditorControl )
    FreeThenNil ( FEditor )
    inherited Destroy

function TTIGridProperty . PropInfo : PPropInfo:
    Result := Editor . GetPropInfo

function TTIGridProperty . GetEditorControl : TWinControl:
    var
        EditorClass : TWinControlClass
        Attr : TPropertyAttributes
    if FEditorControl = nil then:
        FButtonEditorControl := nil
        if Assigned ( Grid . OnCreateCellEditor ) then:
            Grid . OnCreateCellEditor ( Self , FEditorControl )
        if FEditorControl = nil then:
            EditorClass := FindTIGridControl ( TPropertyEditorClass ( Editor . ClassType ) )
            if EditorClass = nil then:
                Attr := Editor . GetAttributes
                if ( paDialog in Attr ) and ( paReadOnly in Attr ) then:
                    EditorClass := TTIButton
                else if ( paValueList in Attr ) then:
                    EditorClass := TTIComboBox
                    if ( paDialog in Attr ) then:
                        FButtonEditorControl := TTIButton . Create ( FGrid )
                else:
                    EditorClass := TTIEdit
            FEditorControl := EditorClass . Create ( FGrid )
        FEditorControl . OnKeyUp := @ EditorControlKeyUp
        //FEditorControl.AutoSize:=false;
        if Assigned ( Grid . OnInitCellEditor ) then:
            Grid . OnInitCellEditor ( Self , FEditorControl )
        if Assigned ( Grid . OnInitCellEditor ) and ( FButtonEditorControl <> nil ) then:
            Grid . OnInitCellEditor ( Self , FButtonEditorControl )
    Result := FEditorControl

function TTIGridProperty . GetButtonEditorControl : TWinControl:
    Result := FButtonEditorControl

function TTIGridProperty . PropName : string:
    Result := PropInfo ^ . Name

initialization
RegisteredTIGridControls := nil
// property editor for TTICustomPropertyGrid.TIObject
RegisterPropertyEditor ( ClassTypeInfo ( TPersistent ) , TTICustomPropertyGrid , 'TIObject' , TTIObjectPropertyEditor )

finalization
FinalizeTIGrids

end.
