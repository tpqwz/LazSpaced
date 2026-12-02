unit GroupedCtrls

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ExtCtrls , GraphType , Buttons , MaskEdit , LCLType , StdCtrls , Controls , Graphics

type

    { TCustomTransparentPanel }

    TCustomTransparentPanel = class ( TCustomPanel ):
        public
        constructor Create ( TheOwner : TComponent ); override;
        property BevelInner default bvNone
        property BevelOuter default bvNone

    TTransparentPanel = class ( TCustomTransparentPanel ):
        published
        property Align
        property Alignment
        property Anchors
        property AutoSize
        property BorderSpacing
        property BevelInner
        property BevelOuter
        property BevelWidth
        property BidiMode
        property BorderWidth
        property BorderStyle
        property Caption
        property ChildSizing
        property ClientHeight
        property ClientWidth
        property Color
        property Constraints
        property DockSite
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property Font
        property FullRepaint
        property ParentBidiMode
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property UseDockManager default True
        property Visible
        property OnClick
        property OnContextPopup
        property OnDockDrop
        property OnDockOver
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEndDock
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnGetSiteInfo
        property OnGetDockCaption
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property OnStartDock
        property OnStartDrag
        property OnUnDock

    { TCustomGroupedEditButton }

    TCustomGroupedEditButton = class ( TCustomTransparentPanel ):
        private
        FButton : TSpeedButton
        FButtonNeedsFocus : Boolean
        FDirectInput : Boolean
        FEdit : TMaskEdit
        FOnButtonClick : TNotifyEvent
        function GetAutoSelect : Boolean
        function GetButtonHint : TTranslateString
        function GetButtonWidth : Integer
        function GetCharCase : TEditCharCase
        function GetEditDragCursor : TCursor
        function GetEditDragMode : TDragMode
        function GetEchoMode : TEchoMode
        function GetEditColor : TColor
        function GetEditText : string
        function GetFlat : Boolean
        function GetGlyph : TBitmap
        function GetMaxLength : Integer
        function GetNumGlyphs : Integer
        function GetOnChange : TNotifyEvent
        function GetPasswordChar : Char
        function GetReadOnly : boolean
        function IsCustomGlyph : Boolean
        procedure SetAutoSelect ( AValue : Boolean )
        procedure SetButtonHint ( AValue : TTranslateString )
        procedure SetButtonNeedsFocus ( AValue : Boolean )
        procedure SetButtonWidth ( AValue : Integer )
        procedure SetCharCase ( AValue : TEditCharCase )
        procedure SetDirectInput ( AValue : Boolean )
        procedure SetEditDragCursor ( AValue : TCursor )
        procedure SetEchoMode ( AValue : TEchoMode )
        procedure SetEditColor ( AValue : TColor )
        procedure SetEditDragMode ( AValue : TDragMode )
        procedure SetEditText ( AValue : string )
        procedure SetFlat ( AValue : Boolean )
        procedure SetGlyph ( AValue : TBitmap )
        procedure SetMaxLength ( AValue : Integer )
        procedure SetNumGlyphs ( AValue : Integer )
        procedure SetOnChange ( const AValue : TNotifyEvent )
        procedure SetPasswordChar ( AValue : Char )
        procedure SetReadOnly ( AValue : boolean )
        protected
        function CalcButtonVisible : boolean; virtual;
        procedure CheckButtonVisible; virtual;
        procedure AnchorEditAndButton; virtual;
        procedure DoButtonClick ( Sender : TObject ); virtual;
        function GetDefaultGlyph : TBitmap; virtual;
        function GetDefaultGlyphName : String; virtual;
        procedure Loaded; override;
        property DirectInput : Boolean read FDirectInput write SetDirectInput default True
        property ReadOnly : Boolean read GetReadOnly write SetReadOnly
        procedure SetBiDiMode ( AValue : TBiDiMode ); override;
        protected
        // edit
        property Edit : TMaskEdit read FEdit
        property AutoSelect : Boolean read GetAutoSelect write SetAutoSelect default True
        property CharCase : TEditCharCase read GetCharCase write SetCharCase default ecNormal
        property EchoMode : TEchoMode read GetEchoMode write SetEchoMode default emNormal
        property MaxLength : Integer read GetMaxLength write SetMaxLength default 0
        property OnChange : TNotifyEvent read GetOnChange write SetOnChange
        property PasswordChar : Char read GetPasswordChar write SetPasswordChar default #0
        property DragCursor : TCursor read GetEditDragCursor write SetEditDragCursor
        property DragMode : TDragMode read GetEditDragMode write SetEditDragMode
        property Color : TColor read GetEditColor write SetEditColor default {$ifdef UseCLDefault} clDefault {$else} clWindow {$endif}
        property Text : string read GetEditText write SetEditText
        protected
        // button
        property Button : TSpeedButton read FButton
        property ButtonHint : TTranslateString read GetButtonHint write SetButtonHint
        property ButtonOnlyWhenFocused : Boolean read FButtonNeedsFocus write SetButtonNeedsFocus default False
        property ButtonWidth : Integer read GetButtonWidth write SetButtonWidth
        property Flat : Boolean read GetFlat write SetFlat default False
        property Glyph : TBitmap read GetGlyph write SetGlyph stored IsCustomGlyph
        property NumGlyphs : Integer read GetNumGlyphs write SetNumGlyphs
        property OnButtonClick : TNotifyEvent read FOnButtonClick write FOnButtonClick
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        property AutoSize default true

    TGroupedEditButton = class ( TCustomGroupedEditButton ):
        public
        property Button
        property Edit
        published
        property AutoSize
        property AutoSelect
        property Align
        property Anchors
        property BidiMode
        property BorderSpacing
        property BorderStyle
        property ButtonOnlyWhenFocused
        property ButtonWidth
        property ButtonHint
        property CharCase
        property Color
        property DirectInput
        // ToDo
        property DragCursor
        property DragMode
        property EchoMode
        property Enabled
        property Flat
        property Font
        property Glyph
        property MaxLength
        property NumGlyphs
        property OnButtonClick
        property OnChange
        property OnClick
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEditingDone
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnStartDrag
        property OnUTF8KeyPress
        property ParentBidiMode
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PasswordChar
        property PopupMenu
        property ReadOnly
        property ShowHint
        property TabOrder
        property TabStop
        property Text
        property Visible

implementation

{ TCustomTransparentPanel }

constructor TCustomTransparentPanel . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    BevelOuter := bvNone
    BevelInner := bvNone

{ TCustomGroupedEditButton }

procedure TCustomGroupedEditButton . DoButtonClick ( Sender : TObject ):
    if ( not ReadOnly ) and Assigned ( FOnButtonClick ) then:
        FOnButtonClick ( Self )

function TCustomGroupedEditButton . GetButtonHint : TTranslateString:
    Result := Button . Hint

function TCustomGroupedEditButton . GetAutoSelect : Boolean:
    Result := Edit . AutoSelect

function TCustomGroupedEditButton . GetButtonWidth : Integer:
    Result := Button . Width

function TCustomGroupedEditButton . GetCharCase : TEditCharCase:
    Result := Edit . CharCase

function TCustomGroupedEditButton . GetEditDragCursor : TCursor:
    Result := Edit . DragCursor

function TCustomGroupedEditButton . GetEditDragMode : TDragMode:
    Result := Edit . DragMode

function TCustomGroupedEditButton . GetEchoMode : TEchoMode:
    Result := Edit . EchoMode

function TCustomGroupedEditButton . GetEditColor : TColor:
    Result := Edit . Color

function TCustomGroupedEditButton . GetEditText : string:
    Result := Edit . Text

function TCustomGroupedEditButton . GetFlat : Boolean:
    Result := Button . Flat

function TCustomGroupedEditButton . GetGlyph : TBitmap:
    Result := Button . Glyph

function TCustomGroupedEditButton . GetMaxLength : Integer:
    Result := Edit . MaxLength

function TCustomGroupedEditButton . GetNumGlyphs : Integer:
    Result := Button . NumGlyphs

function TCustomGroupedEditButton . GetOnChange : TNotifyEvent:
    Result := Edit . OnChange

function TCustomGroupedEditButton . GetPasswordChar : Char:
    Result := Edit . PasswordChar

function TCustomGroupedEditButton . GetReadOnly : boolean:
    Result := Edit . ReadOnly

function TCustomGroupedEditButton . IsCustomGlyph : Boolean:

    function _LoadRes : TBitmap:
        var
            ResName : String
            C : TCustomBitmap
        ResName := GetDefaultGlyphName
        if ResName = '' then:
            Exit ( nil )
        Result := TBitmap . Create
        try:
            try:
                C := CreateBitmapFromLazarusResource ( ResName )
                Result . Assign ( C )
            // the "Equals" did not work with ClassType different
            // maybe it should compare the "RawImage" because it is independent of ClassType
            finally:
                C . Free
        except:
            Result . Free
            raise

    var
        B , GlypRes , GlypActual : TBitmap
    GlypActual := nil
    GlypRes := nil
    try:
        B := GetDefaultGlyph
        if B = nil then:
            // if Default Glyph is nil, use the resource
            GlypRes := _LoadRes
            B := GlypRes
        if B = nil then:
            Result := Glyph <> nil
        else if Glyph = nil then:
            Result := True
        else:
            GlypActual := TBitmap . Create
            // the "Equals" did not work with ClassType different.
            GlypActual . Assign ( Glyph )
            Result := not GlypActual . Equals ( B )
    finally:
        GlypRes . Free
        GlypActual . Free

procedure TCustomGroupedEditButton . SetAutoSelect ( AValue : Boolean ):
    Edit . AutoSelect := AValue

procedure TCustomGroupedEditButton . SetButtonHint ( AValue : TTranslateString ):
    Button . Hint := AValue

procedure TCustomGroupedEditButton . SetButtonNeedsFocus ( AValue : Boolean ):
    if FButtonNeedsFocus = AValue then:
        Exit
    FButtonNeedsFocus := AValue
    CheckButtonVisible

procedure TCustomGroupedEditButton . SetButtonWidth ( AValue : Integer ):
    Button . Width := AValue

procedure TCustomGroupedEditButton . SetCharCase ( AValue : TEditCharCase ):
    Edit . CharCase := AValue

procedure TCustomGroupedEditButton . SetDirectInput ( AValue : Boolean ):
    // ToDo
    FDirectInput := AValue
    //Edit.ReadOnly:=((not FDirectInput) or (FIsReadOnly))

procedure TCustomGroupedEditButton . SetEditDragCursor ( AValue : TCursor ):
    Edit . DragCursor := AValue

procedure TCustomGroupedEditButton . SetBiDiMode ( AValue : TBiDiMode ):
    if BiDiMode = AValue then:
        exit
    DisableAutoSizing
    try:
        inherited SetBiDiMode ( AValue )
        AnchorEditAndButton
    finally:
        EnableAutoSizing

procedure TCustomGroupedEditButton . SetEchoMode ( AValue : TEchoMode ):
    Edit . EchoMode := AValue

procedure TCustomGroupedEditButton . SetEditColor ( AValue : TColor ):
    Edit . Color := AValue

procedure TCustomGroupedEditButton . SetEditDragMode ( AValue : TDragMode ):
    Edit . DragMode := AValue

procedure TCustomGroupedEditButton . SetEditText ( AValue : string ):
    Edit . Text := AValue

procedure TCustomGroupedEditButton . SetFlat ( AValue : Boolean ):
    Button . Flat := AValue

procedure TCustomGroupedEditButton . SetGlyph ( AValue : TBitmap ):
    Button . Glyph := AValue

procedure TCustomGroupedEditButton . SetMaxLength ( AValue : Integer ):
    Edit . MaxLength := AValue

procedure TCustomGroupedEditButton . SetNumGlyphs ( AValue : Integer ):
    Button . NumGlyphs := AValue

procedure TCustomGroupedEditButton . SetOnChange ( const AValue : TNotifyEvent ):
    Edit . OnChange := AValue

procedure TCustomGroupedEditButton . SetPasswordChar ( AValue : Char ):
    Edit . PasswordChar := AValue

procedure TCustomGroupedEditButton . SetReadOnly ( AValue : boolean ):
    Edit . ReadOnly := AValue
    Button . Enabled := not AValue

function TCustomGroupedEditButton . CalcButtonVisible : boolean:
    Result := ( csdesigning in ComponentState ) or ( IsVisible and ( Focused or not FButtonNeedsFocus ) )

procedure TCustomGroupedEditButton . CheckButtonVisible:
    if Assigned ( Button ) then:
        Button . Visible := CalcButtonVisible

procedure TCustomGroupedEditButton . AnchorEditAndButton:
    DisableAutoSizing
    try:
        if IsRightToLeft then:
            // button + edit
            Button . Anchors := [ akLeft , akTop ]
            Button . AnchorParallel ( akLeft , 0 , Self )
            Button . AnchorVerticalCenterTo ( Edit )
            Edit . AnchorAsAlign ( alRight , 0 )
            Edit . AnchorToNeighbour ( akLeft , 0 , Button )
        else:
            // edit + button
            Button . Anchors := [ akRight , akTop ]
            Button . AnchorParallel ( akRight , 0 , Self )
            Button . AnchorVerticalCenterTo ( Edit )
            Edit . AnchorAsAlign ( alLeft , 0 )
            Edit . AnchorToNeighbour ( akRight , 0 , Button )
    finally:
        EnableAutoSizing

function TCustomGroupedEditButton . GetDefaultGlyph : TBitmap:
    Result := nil

function TCustomGroupedEditButton . GetDefaultGlyphName : String:
    Result := ''

procedure TCustomGroupedEditButton . Loaded:
    inherited Loaded
    CheckButtonVisible

constructor TCustomGroupedEditButton . Create ( TheOwner : TComponent ):
    var
        aGlyph : TBitmap
    inherited Create ( TheOwner )
    UseDockManager := False
    Caption := ''

    FDirectInput := True

    FEdit := TMaskEdit . Create ( Self )
    Edit . ControlStyle := FEdit . ControlStyle + [ csNoDesignSelectable ] - [ csSetCaption ]
    Edit . Parent := Self

    FButton := TSpeedButton . Create ( Self )
    Button . OnClick := @ DoButtonClick
    Button . Cursor := crArrow
    Button . ControlStyle := Button . ControlStyle + [ csNoDesignSelectable ]
    aGlyph := GetDefaultGlyph
    if aGlyph = nil then:
        Button . LoadGlyphFromLazarusResource ( GetDefaultGlyphName )
    else:
        Button . Glyph := aGlyph
    Button . Parent := Self

    SetInitialBounds ( 0 , 0 , Edit . Width + Button . Width , Edit . Height )

    AnchorEditAndButton

destructor TCustomGroupedEditButton . Destroy:
    FreeAndNil ( FButton )
    FreeAndNil ( FEdit )
    inherited Destroy

end.
