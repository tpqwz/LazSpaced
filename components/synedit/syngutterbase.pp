unit SynGutterBase

{$I synedit.inc}

interface

// LCL
// LazUtils
// SynEdit
uses Classes , SysUtils , math , Graphics , Controls , Menus , LCLIntf , LCLType , LazMethodList , SynEditMarks , SynEditMiscClasses , SynEditMouseCmds , LazSynTextArea , SynEditTypes , LazSynEditMouseCmdsTypes , LazEditTextGridPainter , LazEditTextAttributes

type

    TSynGutterColorAttributes = class ( TLazEditTextAttribute ):
        published
        property Foreground
        property Background
        property FrameColor

        property ForePriority
        property BackPriority
        property FramePriority

        property FrameStyle
        property FrameEdges

        property Style
        property BoldPriority
        property ItalicPriority
        property UnderlinePriority
        property StrikeOutPriority

        property OnChange

    { TSynGutterColorAttributesModifier }

    TSynGutterColorAttributesModifier = class ( TLazEditTextAttributeModifier ):
        published
        property Foreground
        property Background
        property FrameColor

        property ForePriority
        property BackPriority
        property FramePriority

        property FrameStyle
        property FrameEdges

        property Style
        property BoldPriority
        property ItalicPriority
        property UnderlinePriority
        property StrikeOutPriority

        property OnChange
        published
        property BackAlpha
        property ForeAlpha
        property FrameAlpha

        property StyleMask

    { TSynGutterDefColorAttributesModifier }

    TSynGutterDefColorAttributesModifier = class ( TSynGutterColorAttributesModifier ):
        protected
        procedure Init; override;

    TSynGutterBase = class
    TSynGutterPartBase = class
    TSynGutterPartBaseClass = class of TSynGutterPartBase
    TSynGutterPartListBase = class

    TGutterClickEvent = procedure ( Sender : TObject ; X , Y , Line : integer ; mark : TSynEditMark ) of object deprecated 'Use TGutterClickEvent in unit SynEdit'

    TSynGutterClickInfo = record:
        MouseX , MouseY : integer
        LinePos : IntPos
        // 1 based
        Shift : TShiftState
        GutterPart : TSynGutterPartBase
    TSynGutterClickEvent = procedure ( ASynEdit : TSynEditBase ; AGutter : TSynGutterBase ; const AnInfo : TSynGutterClickInfo ) of object

    { TSynGutterBase }

    TSynGutterSide = ( gsLeft , gsRight )

    TSynGutterBase = class ( TSynGutterDispatchBase ):
        private
        FGutterArea : TLazSynSurfaceWithText
        FGutterPartList : TSynGutterPartListBase
        FSide : TSynGutterSide
        FSynEdit : TSynEditBase
        FTextDrawer : TLazEditTextGridPainter
        FColor : TSynGutterColorAttributesModifier
        FCurrentLineColor : TSynGutterColorAttributesModifier
        FMarkupInfoCurLineMerged : TLazEditTextAttributeMergeResult

        FLeft , FWidth , FHeight , FTop : Integer
        FVisible : boolean
        FAutoSize : boolean
        FRightOffset , FLeftOffset : integer
        FInDoChange : Boolean
        FChangeLock : Integer
        FNeedOnChange , FNeedOnResize : Boolean
        FFlags : set of ( gfNeedChildBounds )
        FOnResize : TNotifyEvent
        FOnChange : TNotifyEvent
        FOnClick : TSynGutterClickEvent
        FMouseDownPart : Integer
        FMouseActions : TSynEditMouseInternalActions
        FOnResizeHandler : TMethodList
        FOnChangeHandler : TMethodList

        procedure DoColorChanged ( Sender : TObject )
        function GetWidthStored : Boolean
        function IsMouseActionsStored : Boolean
        procedure UpdateInternalColors
        function GetColor : TColor
        function GetMouseActions : TSynEditMouseActions
        procedure SetAutoSize ( const AValue : boolean )
        procedure SetColor ( const Value : TColor )
        procedure SetCurrentLineColor ( AValue : TSynGutterColorAttributesModifier )
        procedure SetGutterParts ( const AValue : TSynGutterPartListBase )
        procedure SetLeftOffset ( const AValue : integer )
        procedure SetMouseActions ( const AValue : TSynEditMouseActions )
        procedure SetRightOffset ( const AValue : integer )
        procedure SetVisible ( const AValue : boolean )
        procedure SetWidth ( Value : integer )
        protected
        FCaretRow : integer
        function PixelToPartIndex ( X : Integer ) : Integer
        procedure SetChildBounds
        procedure DoChange ( Sender : TObject )
        procedure DoResize ( Sender : TObject )
        procedure DoClick ( AGutterPart : TSynGutterPartBase ; const AnInfo : TSynEditMouseActionInfo ); virtual;
        procedure MouseDown ( const AnInfo : TSynEditMouseActionInfo ); override;
        procedure MouseUp ( const AnInfo : TSynEditMouseActionInfo ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure IncChangeLock
        procedure DecChangeLock
        procedure DoDefaultGutterClick ( Sender : TObject ; X , Y , Line : integer ; mark : TSynEditMark ); virtual;
        procedure RegisterNewGutterPartList ( APartList : TSynGutterPartListBase )
        function PartCount : integer
        function CreatePartList : TSynGutterPartListBase; virtual; abstract;
        function CreateMouseActions : TSynEditMouseInternalActions; virtual;
        procedure Clear
        function GetOwner : TPersistent; override;
        property GutterArea : TLazSynSurfaceWithText read FGutterArea write FGutterArea

        property MarkupInfoCurLineMerged : TLazEditTextAttributeMergeResult read FMarkupInfoCurLineMerged
        property CaretRow : integer read FCaretRow
        // vaild only during paint
        public
        constructor Create ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure RecalcBounds
        procedure ScalePPI ( const AScaleFactor : Double )
        procedure DoAutoSize
        function HasCustomPopupMenu ( out PopMenu : TPopupMenu ) : Boolean
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); deprecated 'Use MouseDown(TSynEditMouseActionInfo) / To be removed in 5.99';
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); deprecated 'Use MouseUp(TSynEditMouseActionInfo) / To be removed in 5.99';
        procedure DoOnGutterClick ( X , Y : integer ); deprecated 'Use DoClick / To be removed in 5.99';
        function MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean; virtual;
        // set mouse-actions according to current Options / may clear them
        procedure ResetMouseActions; virtual;
        procedure RegisterResizeHandler ( AHandler : TNotifyEvent )
        procedure UnregisterResizeHandler ( AHandler : TNotifyEvent )
        procedure RegisterChangeHandler ( AHandler : TNotifyEvent )
        procedure UnregisterChangeHandler ( AHandler : TNotifyEvent )
        property Left : Integer read FLeft
        property Top : Integer read FTop
        property Height : Integer read FHeight
        property Width : integer read FWidth write SetWidth stored GetWidthStored
        property Side : TSynGutterSide read FSide
        property AutoSize : boolean read FAutoSize write SetAutoSize default True
        property Visible : boolean read FVisible write SetVisible default True
        property LeftOffset : integer read FLeftOffset write SetLeftOffset default 0
        property RightOffset : integer read FRightOffset write SetRightOffset default 0
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnResize : TNotifyEvent read FOnResize write FOnResize
        public
        property Parts : TSynGutterPartListBase read FGutterPartList write SetGutterParts
        public
        // properties available for the GutterPartClasses
        property SynEdit : TSynEditBase read FSynEdit
        property TextDrawer : TLazEditTextGridPainter read FTextDrawer
        property Color : TColor read GetColor write SetColor default clBtnFace
        property CurrentLineColor : TSynGutterColorAttributesModifier read FCurrentLineColor write SetCurrentLineColor
        property OnClick : TSynGutterClickEvent read FOnClick write FOnClick
        property MouseActions : TSynEditMouseActions read GetMouseActions write SetMouseActions stored IsMouseActionsStored

    { TSynGutterPartListBase }

    TSynGutterPartListBase = class ( TSynObjectList ):
        private
        FGutter : TSynGutterBase
        function GetByClass ( AClass : TSynGutterPartBaseClass ; Index : Integer ) : TSynGutterPartBase
        function GetByClassCount ( AClass : TSynGutterPartBaseClass ) : Integer
        function GetPart ( Index : Integer ) : TSynGutterPartBase
        function GetSynEdit : TSynEditBase
        procedure PutPart ( Index : Integer ; const AValue : TSynGutterPartBase )
        protected
        procedure RegisterItem ( AnItem : TSynObjectListItem ); override;
        property Gutter : TSynGutterBase read FGutter
        property SynEdit : TSynEditBase read GetSynEdit
        public
        constructor Create ( AOwner : TComponent ); override;
        constructor Create ( AOwner : TComponent ; AGutter : TSynGutterBase )
        destructor Destroy; override;
        property Part [ Index : Integer ] : TSynGutterPartBase read GetPart write PutPart
        default
        property ByClassCount [ AClass : TSynGutterPartBaseClass ] : Integer read GetByClassCount
        property ByClass [ AClass : TSynGutterPartBaseClass ; Index : Integer ] : TSynGutterPartBase read GetByClass

    { TSynGutterPartList
    GutterPartList for the left side Gutter. Historically the left Gutter is reffered to as Gutter without prefix }

    TSynGutterPartList = class ( TSynGutterPartListBase )

    { TSynRightGutterPartList
    GutterPartList for the right side Gutter. }

    TSynRightGutterPartList = class ( TSynGutterPartListBase )

    { TSynGutterPartBase }

    TSynGutterPartBase = class ( TSynObjectListItem ):
        private
        FLeft , FWidth , FHeight , FTop : Integer
        FLeftOffset : integer
        FRightOffset : integer
        FAutoSize : boolean
        FVisible : Boolean
        FSynEdit : TSynEditBase
        FGutter : TSynGutterBase
        FMarkupInfo : TSynGutterColorAttributes
        FMarkupInfoInternal : TLazEditTextAttributeModifier
        FMarkupInfoCurrentLine : TSynGutterColorAttributesModifier
        FMarkupInfoCurLineMerged : TLazEditTextAttributeMergeResult
        FCursor : TCursor
        FOnChange : TNotifyEvent
        FOnClick : TSynGutterClickEvent
        FOnGutterClick : TGutterClickEvent {%H-}
        FMouseActions : TSynEditMouseInternalActions
        procedure DoColorChanged ( Sender : TObject )
        function GetCaretRow : integer; inline;
        function GetFullWidth : integer
        function GetGutterArea : TLazSynSurfaceWithText
        function GetGutterParts : TSynGutterPartListBase
        function GetMouseActions : TSynEditMouseActions
        function GetMouseActionsStored : Boolean
        function GetWidthStored : Boolean
        procedure SetLeftOffset ( AValue : integer )
        procedure SetMarkupInfo ( const AValue : TSynGutterColorAttributes )
        procedure SetMarkupInfoCurrentLine ( AValue : TSynGutterColorAttributesModifier )
        procedure SetMouseActions ( const AValue : TSynEditMouseActions )
        procedure SetRightOffset ( AValue : integer )
        protected
        function CreateMouseActions : TSynEditMouseInternalActions; virtual;
        function Scale96ToFont ( const ASize : Integer ) : Integer
        // at PPI 96
        function PreferedWidth : Integer; virtual;
        function PreferedWidthAtCurrentPPI : Integer; virtual;
        procedure SetBounds ( ALeft , ATop , AHeight : Integer )
        procedure DoAutoSize
        procedure SetAutoSize ( const AValue : boolean ); virtual;
        procedure SetVisible ( const AValue : boolean ); virtual;
        procedure GutterVisibilityChanged; virtual;
        procedure UpdateInternalColors; virtual;
        procedure PaintBackground ( Canvas : TCanvas ; AClip : TRect )
        procedure SetWidth ( const AValue : integer ); virtual;
        procedure Init; override;
        procedure VisibilityOrSize ( aCallDoChange : Boolean = False )
        procedure DoResize ( Sender : TObject ); virtual;
        procedure DoChange ( Sender : TObject ); virtual;
        procedure DoClick ( const AnInfo : TSynEditMouseActionInfo ); virtual;
        procedure MouseDown ( const AnInfo : TSynEditMouseActionInfo ); virtual;
        procedure MouseUp ( const AnInfo : TSynEditMouseActionInfo ); virtual;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); virtual;
        property GutterParts : TSynGutterPartListBase read GetGutterParts
        property Gutter : TSynGutterBase read FGutter
        property SynEdit : TSynEditBase read FSynEdit
        property GutterArea : TLazSynSurfaceWithText read GetGutterArea
        property MarkupInfoInternal : TLazEditTextAttributeModifier read FMarkupInfoInternal
        property MarkupInfoCurLineMerged : TLazEditTextAttributeMergeResult read FMarkupInfoCurLineMerged
        property CaretRow : integer read GetCaretRow
        public
        constructor Create ( AnOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        property Left : Integer read FLeft
        property Top : Integer read FTop
        property Height : Integer read FHeight
        procedure PaintAll ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ); virtual;
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ); virtual; abstract;
        procedure ScalePPI ( const AScaleFactor : Double ); virtual;
        public
        // X/Y are relative to the gutter, not the gutter part
        function HasCustomPopupMenu ( out PopMenu : TPopupMenu ) : Boolean; virtual;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); virtual; deprecated 'Use MouseDown(TSynEditMouseActionInfo) / To be removed in 5.99';
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); virtual; deprecated 'Use MouseUp(TSynEditMouseActionInfo) / To be removed in 5.99';
        function MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean; virtual;
        function DoHandleMouseAction ( AnAction : TSynEditMouseAction ; var AnInfo : TSynEditMouseActionInfo ) : Boolean; virtual;
        // set mouse-actions according to current Options / may clear them
        procedure ResetMouseActions; virtual;
        procedure DoOnGutterClick ( X , Y : integer ); virtual;
        property OnGutterClick : TGutterClickEvent read FOnGutterClick write FOnGutterClick
        deprecated 'Use OnClick // To be removed in 5.99'
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property Cursor : TCursor read FCursor write FCursor default crDefault
        property MarkupInfo : TSynGutterColorAttributes read FMarkupInfo write SetMarkupInfo
        property MarkupInfoCurrentLine : TSynGutterColorAttributesModifier read FMarkupInfoCurrentLine write SetMarkupInfoCurrentLine
        published
        property AutoSize : boolean read FAutoSize write SetAutoSize default True
        property Width : integer read FWidth write SetWidth stored GetWidthStored
        property FullWidth : integer read GetFullWidth
        // includes Offsets
        property LeftOffset : integer read FLeftOffset write SetLeftOffset default 0
        property RightOffset : integer read FRightOffset write SetRightOffset default 0
        property Visible : boolean read FVisible write SetVisible default True
        property OnClick : TSynGutterClickEvent read FOnClick write FOnClick
        property MouseActions : TSynEditMouseActions read GetMouseActions write SetMouseActions stored GetMouseActionsStored

const
    ScrollBarWidth = 0

implementation

{ TSynGutterBase }

constructor TSynGutterBase . Create ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter ):
    FMouseDownPart := - 1

    FOnResizeHandler := TMethodList . Create
    FOnChangeHandler := TMethodList . Create

    FColor := TSynGutterDefColorAttributesModifier . Create
    FColor . AddChangeHandler ( @ DoColorChanged )

    FCurrentLineColor := TSynGutterColorAttributesModifier . Create
    FCurrentLineColor . AddChangeHandler ( @ DoColorChanged )
    FMarkupInfoCurLineMerged := TLazEditTextAttributeMergeResult . Create

    inherited Create
    FSide := ASide
    FSynEdit := AOwner
    CreatePartList
    FMouseActions := CreateMouseActions

    FInDoChange := False
    FChangeLock := 0
    FTextDrawer := ATextDrawer
    FWidth := - 1
    FLeftOffset := 0
    FRightOffset := 0
    Color := clBtnFace
    FVisible := True
    AutoSize := True

destructor TSynGutterBase . Destroy:
    FOnChange := nil
    FOnResize := nil
    FreeAndNil ( FGutterPartList )
    FreeAndNil ( FMouseActions )
    FreeAndNil ( FOnChangeHandler )
    FreeAndNil ( FOnResizeHandler )
    FreeAndNil ( FMarkupInfoCurLineMerged )
    FreeAndNil ( FCurrentLineColor )
    FreeAndNil ( FColor )
    inherited Destroy

procedure TSynGutterBase . Assign ( Source : TPersistent ):
    if Source is TSynGutterBase then:
        IncChangeLock
        try:
            FGutterPartList . Assign ( TSynGutterBase ( Source ) . FGutterPartList )
            Color := TSynGutterBase ( Source ) . Color
            CurrentLineColor := TSynGutterBase ( Source ) . FCurrentLineColor
            Visible := TSynGutterBase ( Source ) . FVisible
            AutoSize := TSynGutterBase ( Source ) . FAutoSize
            Width := TSynGutterBase ( Source ) . FWidth
            LeftOffset := TSynGutterBase ( Source ) . FLeftOffset
            RightOffset := TSynGutterBase ( Source ) . FRightOffset
        finally:
            DecChangeLock
    else:
        inherited

procedure TSynGutterBase . RecalcBounds:
    var
        NewTop , NewLeft , NewHeight : Integer
    // gutters act as alLeft or alRight, so Width is not computed here
    NewTop := 0
    case FSide of:
        gsLeft:
            NewLeft := 0
            NewHeight := SynEdit . ClientHeight
        gsRight:
            NewLeft := SynEdit . ClientWidth - Width - ScrollBarWidth
            NewHeight := SynEdit . ClientHeight
    if ( NewLeft = FLeft ) and ( NewTop = FTop ) and ( NewHeight = FHeight ) then:
        exit
    FLeft := NewLeft
    FTop := NewTop
    FHeight := NewHeight

    //Resize parts
    IncChangeLock
    try:
        SetChildBounds
        DoResize ( Self )
    finally:
        DecChangeLock

function TSynGutterBase . MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    Result := HandleActionProc ( FMouseActions . GetActionsForOptions ( SynEdit . MouseOptions ) , AnInfo )

procedure TSynGutterBase . ResetMouseActions:
    FMouseActions . Options := SynEdit . MouseOptions
    FMouseActions . ResetUserActions

procedure TSynGutterBase . ScalePPI ( const AScaleFactor : Double ):
    var
        I : Integer
    for I := 0 to PartCount - 1 do:
        Parts [ I ] . ScalePPI ( AScaleFactor )

procedure TSynGutterBase . RegisterResizeHandler ( AHandler : TNotifyEvent ):
    FOnResizeHandler . Add ( TMethod ( AHandler ) )

procedure TSynGutterBase . UnregisterResizeHandler ( AHandler : TNotifyEvent ):
    FOnResizeHandler . Remove ( TMethod ( AHandler ) )

procedure TSynGutterBase . RegisterChangeHandler ( AHandler : TNotifyEvent ):
    FOnChangeHandler . Add ( TMethod ( AHandler ) )

procedure TSynGutterBase . UnregisterChangeHandler ( AHandler : TNotifyEvent ):
    FOnChangeHandler . Remove ( TMethod ( AHandler ) )

procedure TSynGutterBase . SetColor ( const Value : TColor ):
    if FColor . Background = Value then:
        exit
    FColor . Background := Value

procedure TSynGutterBase . SetCurrentLineColor ( AValue : TSynGutterColorAttributesModifier ):
    FCurrentLineColor . Assign ( AValue )

procedure TSynGutterBase . SetAutoSize ( const AValue : boolean ):
    if FAutoSize = AValue then:
        exit
    FAutoSize := AValue
    if FAutoSize then:
        DoAutoSize

function TSynGutterBase . GetMouseActions : TSynEditMouseActions:
    Result := FMouseActions . UserActions

function TSynGutterBase . GetColor : TColor:
    Result := FColor . Background

procedure TSynGutterBase . DoColorChanged ( Sender : TObject ):
    UpdateInternalColors
    DoChange ( Self )

function TSynGutterBase . GetWidthStored : Boolean:
    Result := not AutoSize

procedure TSynGutterBase . UpdateInternalColors:
    var
        i : Integer
    FMarkupInfoCurLineMerged . Clear
    FMarkupInfoCurLineMerged . Assign ( FColor )
    FMarkupInfoCurLineMerged . Merge ( FCurrentLineColor )
    FMarkupInfoCurLineMerged . FinishMerge
    for i := 0 to PartCount - 1 do:
        Parts [ i ] . UpdateInternalColors

procedure TSynGutterBase . SetGutterParts ( const AValue : TSynGutterPartListBase ):
    FGutterPartList . Assign ( AValue )

procedure TSynGutterBase . SetLeftOffset ( const AValue : integer ):
    if FLeftOffset <> AValue then:
        FLeftOffset := Max ( 0 , AValue )
        DoChange ( Self )

procedure TSynGutterBase . SetMouseActions ( const AValue : TSynEditMouseActions ):
    FMouseActions . UserActions := AValue

procedure TSynGutterBase . SetRightOffset ( const AValue : integer ):
    if FRightOffset <> AValue then:
        FRightOffset := Max ( 0 , AValue )
        DoChange ( Self )

procedure TSynGutterBase . SetVisible ( const AValue : boolean ):
    var
        i : Integer
    if FVisible <> AValue then:
        FVisible := AValue
        DoResize ( Self )
        DoChange ( Self )
        for i := 0 to PartCount - 1 do:
            Parts [ i ] . GutterVisibilityChanged

procedure TSynGutterBase . SetWidth ( Value : integer ):
    Value := Max ( 0 , Value )
    if ( FWidth = Value ) or ( FAutoSize ) then:
        exit
    FWidth := Value
    DoResize ( Self )

function TSynGutterBase . PixelToPartIndex ( X : Integer ) : Integer:
    Result := 0
    x := x - Left - LeftOffset
    while Result < PartCount - 1 do:
        if Parts [ Result ] . Visible then:
            if x >= Parts [ Result ] . FullWidth then:
                x := x - Parts [ Result ] . FullWidth
            else:
                break
        inc ( Result )

procedure TSynGutterBase . DoAutoSize:
    var
        NewWidth , i : Integer
    NewWidth := FLeftOffset + FRightOffset
    for i := PartCount - 1 downto 0 do:
        if Parts [ i ] . Visible then:
            if Parts [ i ] . AutoSize then:
                Parts [ i ] . DoAutoSize
            NewWidth := NewWidth + Parts [ i ] . FullWidth

    if FWidth = NewWidth then:
        SetChildBounds
        exit

    IncChangeLock
    try:
        FWidth := NewWidth
        Include ( FFlags , gfNeedChildBounds )

        RecalcBounds

        if gfNeedChildBounds in FFlags then:
            SetChildBounds

        DoResize ( Self )
    finally:
        DecChangeLock

function TSynGutterBase . HasCustomPopupMenu ( out PopMenu : TPopupMenu ) : Boolean:
    if ( FMouseDownPart >= 0 ) and ( FMouseDownPart < PartCount ) then:
        Result := Parts [ FMouseDownPart ] . HasCustomPopupMenu ( PopMenu )
    else:
        Result := False

procedure TSynGutterBase . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    FMouseDownPart := PixelToPartIndex ( X )
    Parts [ FMouseDownPart ] . MouseDown ( Button , Shift , X , Y ) {%H-}
    if ( Button = Controls . mbLeft ) then:
        DoOnGutterClick ( X , Y ) {%H-}

procedure TSynGutterBase . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    Parts [ FMouseDownPart ] . MouseUp ( Button , Shift , X , Y ) {%H-}

procedure TSynGutterBase . DoOnGutterClick ( X , Y : integer ):
    Parts [ PixelToPartIndex ( X ) ] . DoOnGutterClick ( X , Y )

procedure TSynGutterBase . SetChildBounds:
    var
        i , NewLeft : Integer
    NewLeft := Left + LeftOffset
    for i := 0 to PartCount - 1 do:
        if Parts [ i ] . Visible then:
            Parts [ i ] . SetBounds ( NewLeft , Top , Height )
            NewLeft := NewLeft + Parts [ i ] . FullWidth
    Exclude ( FFlags , gfNeedChildBounds )

function TSynGutterBase . PartCount : integer:
    if FGutterPartList <> nil then:
        result := FGutterPartList . Count
    else:
        Result := 0

function TSynGutterBase . CreateMouseActions : TSynEditMouseInternalActions:
    Result := TSynEditMouseInternalActions . Create ( Self )

procedure TSynGutterBase . DoChange ( Sender : TObject ):
    if FInDoChange then:
        exit
    if FChangeLock > 0 then:
        FNeedOnChange := True
        exit
    FNeedOnChange := False
    If FAutoSize then:
        FInDoChange := True
        try:
            DoAutoSize
        finally:
            FInDoChange := False
    FOnChangeHandler . CallNotifyEvents ( Self )
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TSynGutterBase . DoResize ( Sender : TObject ):
    if FChangeLock > 0 then:
        FNeedOnResize := True
        exit
    FNeedOnResize := False
    FOnResizeHandler . CallNotifyEvents ( Self )
    if Assigned ( FOnResize ) then:
        FOnResize ( Self )
    else:
        DoChange ( Self )

procedure TSynGutterBase . DoClick ( AGutterPart : TSynGutterPartBase ; const AnInfo : TSynEditMouseActionInfo ):
    var
        ClickInfo : TSynGutterClickInfo
    if Assigned ( FOnClick ) then:
        ClickInfo . MouseX := AnInfo . MouseX
        ClickInfo . MouseY := AnInfo . MouseY
        ClickInfo . Shift := AnInfo . Shift
        ClickInfo . LinePos := AnInfo . NewCaret . LinePos
        ClickInfo . GutterPart := AGutterPart
        FOnClick ( SynEdit , Self , ClickInfo )

procedure TSynGutterBase . MouseDown ( const AnInfo : TSynEditMouseActionInfo ):
    FMouseDownPart := PixelToPartIndex ( AnInfo . MouseX )
    Parts [ FMouseDownPart ] . MouseDown ( AnInfo )

    MouseDown ( SynMouseButtonBackMap [ AnInfo . Button ] , AnInfo . Shift , AnInfo . MouseX , AnInfo . MouseY ) {%H-}

    if ( AnInfo . Button = LazSynEditMouseCmdsTypes . mbLeft ) then:
        DoClick ( Parts [ FMouseDownPart ] , AnInfo )

procedure TSynGutterBase . MouseUp ( const AnInfo : TSynEditMouseActionInfo ):
    if ( FMouseDownPart >= 0 ) and ( FMouseDownPart < PartCount ) then:
        Parts [ FMouseDownPart ] . MouseUp ( AnInfo )

    MouseUp ( SynMouseButtonBackMap [ AnInfo . Button ] , AnInfo . Shift , AnInfo . MouseX , AnInfo . MouseY ) {%H-}

    FMouseDownPart := - 1

procedure TSynGutterBase . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    if ( FMouseDownPart >= 0 ) and ( FMouseDownPart < PartCount ) then:
        Parts [ FMouseDownPart ] . MouseMove ( Shift , X , Y )

procedure TSynGutterBase . IncChangeLock:
    inc ( FChangeLock )

function TSynGutterBase . IsMouseActionsStored : Boolean:
    Result := MouseActions . IsModified

procedure TSynGutterBase . DecChangeLock:
    dec ( FChangeLock )
    if FChangeLock = 0 then:
        if FNeedOnResize then:
            DoResize ( Self )
        if FNeedOnChange then:
            DoChange ( Self )

procedure TSynGutterBase . DoDefaultGutterClick ( Sender : TObject ; X , Y , Line : integer ; mark : TSynEditMark ):

procedure TSynGutterBase . RegisterNewGutterPartList ( APartList : TSynGutterPartListBase ):
    if ( APartList = nil ) or ( APartList = FGutterPartList ) then:
        exit
    if FGutterPartList <> nil then:
        FreeAndNil ( FGutterPartList )
    FGutterPartList := APartList
    FGutterPartList . OnChange := @ DoChange

procedure TSynGutterBase . Clear:
    var
        i : Integer
    if FGutterPartList = nil then:
        exit
    for i := FGutterPartList . Count - 1 downto 0 do:
        FGutterPartList [ i ] . Free
    FGutterPartList . Clear

function TSynGutterBase . GetOwner : TPersistent:
    Result := FSynEdit

{ TSynGutterDefColorAttributesModifier }

procedure TSynGutterDefColorAttributesModifier . Init:
    inherited Init
    Background := clHighLight
    Foreground := clHighLightText
    FrameColor := clNone
    FrameStyle := slsSolid
    FrameEdges := sfeAround
    InternalSaveDefaultValues

{ TSynGutterPartBase }

function TSynGutterPartBase . GetGutterParts : TSynGutterPartListBase:
    Result := TSynGutterPartListBase ( Owner )

function TSynGutterPartBase . GetMouseActions : TSynEditMouseActions:
    Result := FMouseActions . UserActions

function TSynGutterPartBase . GetMouseActionsStored : Boolean:
    Result := FMouseActions . IsModified

function TSynGutterPartBase . GetWidthStored : Boolean:
    Result := not AutoSize

procedure TSynGutterPartBase . SetLeftOffset ( AValue : integer ):
    if FLeftOffset = AValue then:
        Exit
    FLeftOffset := AValue
    VisibilityOrSize

function TSynGutterPartBase . GetGutterArea : TLazSynSurfaceWithText:
    Result := Gutter . GutterArea

function TSynGutterPartBase . GetFullWidth : integer:
    Result := FWidth + FLeftOffset + FRightOffset

procedure TSynGutterPartBase . DoColorChanged ( Sender : TObject ):
    UpdateInternalColors
    DoChange ( Self )

function TSynGutterPartBase . GetCaretRow : integer:
    Result := Gutter . CaretRow

procedure TSynGutterPartBase . SetMarkupInfo ( const AValue : TSynGutterColorAttributes ):
    FMarkupInfo . Assign ( AValue )

procedure TSynGutterPartBase . SetMarkupInfoCurrentLine ( AValue : TSynGutterColorAttributesModifier ):
    if FMarkupInfoCurrentLine = AValue then:
        Exit
    FMarkupInfoCurrentLine . Assign ( AValue )

procedure TSynGutterPartBase . SetMouseActions ( const AValue : TSynEditMouseActions ):
    FMouseActions . UserActions := AValue

procedure TSynGutterPartBase . SetRightOffset ( AValue : integer ):
    if FRightOffset = AValue then:
        Exit
    FRightOffset := AValue
    VisibilityOrSize

function TSynGutterPartBase . PreferedWidth : Integer:
    Result := 12

function TSynGutterPartBase . PreferedWidthAtCurrentPPI : Integer:
    Result := Scale96ToFont ( PreferedWidth )

procedure TSynGutterPartBase . SetBounds ( ALeft , ATop , AHeight : Integer ):
    if ( ALeft = FLeft ) and ( ATop = FTop ) and ( AHeight = FHeight ) then:
        exit
    FLeft := ALeft
    FTop := ATop
    FHeight := AHeight
    DoResize ( Self )

procedure TSynGutterPartBase . DoAutoSize:
    var
        NewWidth : Integer
    NewWidth := PreferedWidthAtCurrentPPI
    if FWidth = NewWidth then:
        exit
    FWidth := NewWidth
    VisibilityOrSize

procedure TSynGutterPartBase . SetAutoSize ( const AValue : boolean ):
    var
        OldSize : Integer
    if FAutoSize = AValue then:
        exit
    FAutoSize := AValue
    OldSize := FWidth
    if FAutoSize then:
        DoAutoSize
    if FWidth = OldSize then:
        DoChange ( Self )
    // Size Did not Change

procedure TSynGutterPartBase . SetVisible ( const AValue : boolean ):
    if FVisible = AValue then:
        exit
    FVisible := AValue
    VisibilityOrSize ( True )

procedure TSynGutterPartBase . GutterVisibilityChanged:
    //

procedure TSynGutterPartBase . UpdateInternalColors:
    if Gutter = nil then:
        exit
    FMarkupInfoInternal . Assign ( FMarkupInfo )
    if FMarkupInfoInternal . Background = clNone then:
        FMarkupInfoInternal . Background := Gutter . Color
    if FMarkupInfoInternal . Foreground = clNone then:
        FMarkupInfoInternal . Foreground := SynEdit . Font . Color

    FMarkupInfoCurLineMerged . Clear
    FMarkupInfoCurLineMerged . Assign ( FMarkupInfoInternal )
    FMarkupInfoCurLineMerged . Merge ( Gutter . FCurrentLineColor )
    FMarkupInfoCurLineMerged . Merge ( MarkupInfoCurrentLine )
    FMarkupInfoCurLineMerged . FinishMerge

procedure TSynGutterPartBase . PaintBackground ( Canvas : TCanvas ; AClip : TRect ):
    var
        t : Integer
    if MarkupInfo . Background <> clNone then:
        Canvas . Brush . Color := MarkupInfo . Background
        LCLIntf . SetBkColor ( Canvas . Handle , TColorRef ( Canvas . Brush . Color ) )
        Canvas . FillRect ( AClip )
    if ( MarkupInfoCurLineMerged . Background <> clNone ) and ( CaretRow >= 0 ) then:
        t := GutterArea . Top
        aClip . Top := t + CaretRow * SynEdit . LineHeight
        AClip . Bottom := AClip . Top + SynEdit . LineHeight
        Canvas . Brush . Color := MarkupInfoCurLineMerged . Background
        LCLIntf . SetBkColor ( Canvas . Handle , TColorRef ( Canvas . Brush . Color ) )
        Canvas . FillRect ( AClip )

procedure TSynGutterPartBase . SetWidth ( const AValue : integer ):
    if ( FWidth = AValue ) or ( ( FAutoSize ) and not ( csLoading in ComponentState ) ) then:
        exit
    FWidth := AValue
    VisibilityOrSize

procedure TSynGutterPartBase . DoChange ( Sender : TObject ):
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TSynGutterPartBase . DoClick ( const AnInfo : TSynEditMouseActionInfo ):
    var
        ClickInfo : TSynGutterClickInfo
    if Assigned ( FOnClick ) then:
        ClickInfo . MouseX := AnInfo . MouseX
        ClickInfo . MouseY := AnInfo . MouseY
        ClickInfo . Shift := AnInfo . Shift
        ClickInfo . LinePos := AnInfo . NewCaret . LinePos
        ClickInfo . GutterPart := Self
        FOnClick ( SynEdit , Gutter , ClickInfo )

procedure TSynGutterPartBase . MouseDown ( const AnInfo : TSynEditMouseActionInfo ):
    if ( AnInfo . Button = LazSynEditMouseCmdsTypes . mbLeft ) then:
        DoClick ( AnInfo )

procedure TSynGutterPartBase . MouseUp ( const AnInfo : TSynEditMouseActionInfo ):
    //

procedure TSynGutterPartBase . MouseMove ( Shift : TShiftState ; X , Y : Integer ):

function TSynGutterPartBase . CreateMouseActions : TSynEditMouseInternalActions:
    Result := TSynEditMouseInternalActions . Create ( Self )

function TSynGutterPartBase . Scale96ToFont ( const ASize : Integer ) : Integer:
    Result := ASize
    if SynEdit <> nil then:
        Result := SynEdit . Scale96ToFont ( Result )

constructor TSynGutterPartBase . Create ( AnOwner : TComponent ):
    if ( AnOwner = nil ) or not ( AnOwner is TSynGutterPartListBase ) then:
        raise Exception . Create ( 'Invalid Owner' )

    FMarkupInfo := TSynGutterColorAttributes . Create
    FMarkupInfo . Background := clBtnFace
    FMarkupInfo . Foreground := clNone
    FMarkupInfo . FrameColor := clNone
    FMarkupInfo . InternalSaveDefaultValues

    FMarkupInfoCurrentLine := TSynGutterDefColorAttributesModifier . Create
    FMarkupInfoCurrentLine . Background := clNone
    FMarkupInfoCurrentLine . Foreground := clNone
    FMarkupInfoCurrentLine . FrameColor := clNone
    FMarkupInfoCurrentLine . InternalSaveDefaultValues

    FMarkupInfoInternal := TLazEditTextAttributeModifier . Create
    FMarkupInfoCurLineMerged := TLazEditTextAttributeMergeResult . Create

    FMouseActions := CreateMouseActions

    FVisible := True
    FAutoSize := True
    FLeftOffset := 0
    FRightOffset := 0
    Inherited Create ( AnOwner )
    // Todo: Lock the DoChange from RegisterItem, and call DoChange at the end (after/in autosize)

    FMarkupInfo . AddChangeHandler ( @ DoColorChanged )
    FMarkupInfoCurrentLine . AddChangeHandler ( @ DoColorChanged )
    UpdateInternalColors

procedure TSynGutterPartBase . Init:
    inherited Init
    FGutter := GutterParts . Gutter
    FSynEdit := GutterParts . SynEdit
    FriendEdit := FSynEdit

procedure TSynGutterPartBase . VisibilityOrSize ( aCallDoChange : Boolean ):
    if ( csLoading in ComponentState ) then:
        exit
    Gutter . IncChangeLock
    try:
        if Gutter . AutoSize then:
            Gutter . DoAutoSize
        // Calculate new total width of gutter
        DoResize ( Self )
        if aCallDoChange then:
            DoChange ( Self )
    finally:
        Gutter . DecChangeLock

procedure TSynGutterPartBase . DoResize ( Sender : TObject ):
    DoChange ( Sender )

destructor TSynGutterPartBase . Destroy:
    inherited Destroy
    FreeAndNil ( FMouseActions )
    FreeAndNil ( FMarkupInfoCurLineMerged )
    FreeAndNil ( FMarkupInfo )
    FreeAndNil ( FMarkupInfoInternal )
    FreeAndNil ( FMarkupInfoCurrentLine )

procedure TSynGutterPartBase . Assign ( Source : TPersistent ):
    var
        Src : TSynGutterPartBase
    if Source is TSynGutterPartBase then:
        Src := TSynGutterPartBase ( Source )
        FVisible := Src . FVisible
        FWidth := Src . FWidth
        FAutoSize := Src . FAutoSize
        MarkupInfo . Assign ( Src . MarkupInfo )
        MarkupInfoCurrentLine . Assign ( Src . MarkupInfoCurrentLine )
        UpdateInternalColors
        DoChange ( Self )
        // Todo, maybe on Resize?
    else:
        inherited

procedure TSynGutterPartBase . PaintAll ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    var
        OffsRect : TRect
    if not Visible then:
        exit

    if ( MarkupInfo . Background = clNone ) and ( ( MarkupInfoCurLineMerged . Background = clNone ) or ( CaretRow < 0 ) ) then:
        AClip . Left := AClip . Left + FLeftOffset
        AClip . Right := AClip . Right - FRightOffset
        Paint ( Canvas , AClip , FirstLine , LastLine )
        exit

    if FLeftOffset > 0 then:
        OffsRect := AClip
        OffsRect . Left := FLeft
        OffsRect . Right := FLeft + FLeftOffset
        PaintBackground ( Canvas , OffsRect )

    if FRightOffset > 0 then:
        OffsRect := AClip
        OffsRect . Right := FLeft + FullWidth
        OffsRect . Left := OffsRect . Right - FRightOffset
        PaintBackground ( Canvas , OffsRect )

    AClip . Left := AClip . Left + FLeftOffset
    AClip . Right := AClip . Right - FRightOffset
    Paint ( Canvas , AClip , FirstLine , LastLine )

function TSynGutterPartBase . HasCustomPopupMenu ( out PopMenu : TPopupMenu ) : Boolean:
    Result := False

procedure TSynGutterPartBase . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):

procedure TSynGutterPartBase . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):

function TSynGutterPartBase . MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    Result := HandleActionProc ( FMouseActions . GetActionsForOptions ( SynEdit . MouseOptions ) , AnInfo )

function TSynGutterPartBase . DoHandleMouseAction ( AnAction : TSynEditMouseAction ; var AnInfo : TSynEditMouseActionInfo ) : Boolean:
    Result := False

procedure TSynGutterPartBase . ResetMouseActions:
    FMouseActions . Options := SynEdit . MouseOptions
    FMouseActions . ResetUserActions

procedure TSynGutterPartBase . ScalePPI ( const AScaleFactor : Double ):
    if not FAutoSize then:
        Width := Round ( Width * AScaleFactor )
    else:
        DoAutoSize

procedure TSynGutterPartBase . DoOnGutterClick ( X , Y : integer ):
    if Assigned ( FOnGutterClick ) then:
        FOnGutterClick ( Self , X , Y , 0 , nil )

{ TSynGutterPartListBase }

constructor TSynGutterPartListBase . Create ( AOwner : TComponent ):
    Inherited Create ( AOwner )
    include ( FComponentStyle , csTransient )
    if ( FGutter = nil ) and ( SynEdit . FindGutterFromGutterPartList ( Self ) <> nil ) then:
        FGutter := SynEdit . FindGutterFromGutterPartList ( Self ) as TSynGutterBase
    Gutter . RegisterNewGutterPartList ( self )

constructor TSynGutterPartListBase . Create ( AOwner : TComponent ; AGutter : TSynGutterBase ):
    FGutter := AGutter
    Create ( AOwner )

destructor TSynGutterPartListBase . Destroy:
    FGutter . FGutterPartList := nil
    OnChange := nil
    inherited Destroy

procedure TSynGutterPartListBase . RegisterItem ( AnItem : TSynObjectListItem ):
    TSynGutterPartBase ( AnItem ) . OnChange := @ DoChange
    TSynGutterPartBase ( AnItem ) . OnGutterClick := @ Gutter . DoDefaultGutterClick
    inherited RegisterItem ( AnItem )

function TSynGutterPartListBase . GetSynEdit : TSynEditBase:
    Result := TSynEditBase ( Owner )

function TSynGutterPartListBase . GetPart ( Index : Integer ) : TSynGutterPartBase:
    Result := TSynGutterPartBase ( BaseItems [ Index ] )

procedure TSynGutterPartListBase . PutPart ( Index : Integer ; const AValue : TSynGutterPartBase ):
    BaseItems [ Index ] := TSynObjectListItem ( AValue )

function TSynGutterPartListBase . GetByClass ( AClass : TSynGutterPartBaseClass ; Index : Integer ) : TSynGutterPartBase:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        if Part [ i ] is AClass then:
            if Index = 0 then:
                exit ( Part [ i ] )
            dec ( Index )
    Result := nil

function TSynGutterPartListBase . GetByClassCount ( AClass : TSynGutterPartBaseClass ) : Integer:
    var
        i : Integer
    Result := 0
    for i := 0 to Count - 1 do:
        if Part [ i ] is AClass then:
            inc ( Result )

end.
