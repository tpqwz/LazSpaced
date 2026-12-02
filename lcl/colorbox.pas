{
  TColorBox is component that displays colors in a combobox
  TColorListBox is component that displays colors in a listbox

  Copyright (C) 2005 Darius Blaszijk

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit ColorBox

{$mode objfpc}
{$H+}

interface

uses SysUtils , Types , Classes , LCLType , LCLStrConsts , Graphics , Controls , Forms , Dialogs , StdCtrls , LazStringUtils

const
    cDefaultColorRectWidth = 14
    cDefaultColorRectOffset = 3

type
    { TCustomColorBox }

    TCustomColorBox = class
    // 16 standard colors (look at graphics.pp)
    // 4 extended colors (look at graphics.pp)
    // system colors (look at graphics.pp)
    // include clNone
    // include clDefault
    // first color is customizable
    // use good looking color names - like Red for clRed
    TColorBoxStyles = ( cbStandardColors , cbExtendedColors , cbSystemColors , cbIncludeNone , cbIncludeDefault , cbCustomColor , cbPrettyNames , cbCustomColors )
    // call OnGetColors after all other colors processing
    TColorBoxStyle = set of TColorBoxStyles
    TGetColorsEvent = procedure ( Sender : TCustomColorBox ; Items : TStrings ) of object

    TCustomColorBox = class ( TCustomComboBox ):
        private
        FColorRectWidth : Integer
        FColorRectOffset : Integer
        FDefaultColorColor : TColor
        FNoneColorColor : TColor
        FColorDialog : TColorDialog
        FOnGetColors : TGetColorsEvent
        FStyle : TColorBoxStyle
        FSelected : TColor
        function GetColor ( Index : Integer ) : TColor
        function GetColorName ( Index : Integer ) : string
        function GetColorRectWidth : Integer
        function GetSelected : TColor
        procedure SetColorRectWidth ( AValue : Integer )
        procedure SetColorRectOffset ( AValue : Integer )
        procedure SetDefaultColorColor ( const AValue : TColor )
        procedure SetNoneColorColor ( const AValue : TColor )
        procedure SetSelected ( Value : TColor )
        procedure SetStyle ( const AValue : TColorBoxStyle ); reintroduce;
        procedure ColorProc ( const s : AnsiString )
        procedure SetIndexOnColor ( aColor : TColor )
        protected
        function ColorRectWidthStored : Boolean
        procedure DrawItem ( Index : Integer ; Rect : TRect ; State : TOwnerDrawState ); override;
        procedure SetColorList
        procedure Loaded; override;
        procedure InitializeWnd; override;
        procedure DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ); override;
        procedure DoGetColors; virtual;
        procedure CloseUp; override;
        function PickCustomColor : Boolean; virtual;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        property ColorRectWidth : Integer read GetColorRectWidth write SetColorRectWidth stored ColorRectWidthStored
        property ColorRectOffset : Integer read FColorRectOffset write SetColorRectOffset default cDefaultColorRectOffset
        property Style : TColorBoxStyle read FStyle write SetStyle default [ cbStandardColors , cbExtendedColors , cbSystemColors ]
        property Colors [ Index : Integer ] : TColor read GetColor
        property ColorNames [ Index : Integer ] : string read GetColorName
        property Selected : TColor read GetSelected write SetSelected default clBlack
        property DefaultColorColor : TColor read FDefaultColorColor write SetDefaultColorColor default clBlack
        property NoneColorColor : TColor read FNoneColorColor write SetNoneColorColor default clBlack
        property OnGetColors : TGetColorsEvent read FOnGetColors write FOnGetColors
        property ColorDialog : TColorDialog read FColorDialog write FColorDialog

    { TColorBox }

    TColorBox = class ( TCustomColorBox ):
        published
        property ColorRectWidth
        property ColorRectOffset
        property DefaultColorColor
        property NoneColorColor
        property Selected
        property Style
        property OnGetColors
        property ColorDialog
        property Align
        property Anchors
        property ArrowKeysTraverseList
        property AutoComplete
        property AutoCompleteText
        property AutoDropDown
        property AutoSelect
        property AutoSize
        property BidiMode
        property BorderSpacing
        property Color
        property Constraints
        property DragCursor
        property DragMode
        property DropDownCount
        property Enabled
        property Font
        property ItemHeight
        property ItemWidth
        property ParentBidiMode
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property Visible

        property OnChange
        property OnChangeBounds
        property OnClick
        property OnCloseUp
        property OnContextPopup
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEndDrag
        property OnDropDown
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnStartDrag
        property OnSelect
        property OnUTF8KeyPress

    { TCustomColorListBox }

    TCustomColorListBox = class
    TLBGetColorsEvent = procedure ( Sender : TCustomColorListBox ; Items : TStrings ) of object

    TCustomColorListBox = class ( TCustomListBox ):
        private
        FColorRectWidth : Integer
        FColorRectOffset : Integer
        FDefaultColorColor : TColor
        FNoneColorColor : TColor
        FOnGetColors : TLBGetColorsEvent
        FColorDialog : TColorDialog
        FSelected : TColor
        FStyle : TColorBoxStyle
        function GetColorRectWidth : Integer
        function GetColors ( Index : Integer ) : TColor
        function GetColorName ( Index : Integer ) : string
        function GetSelected : TColor
        procedure SetColorRectOffset ( AValue : Integer )
        procedure SetColorRectWidth ( AValue : Integer )
        procedure SetColors ( Index : Integer ; AValue : TColor )
        procedure SetDefaultColorColor ( const AValue : TColor )
        procedure SetNoneColorColor ( const AValue : TColor )
        procedure SetSelected ( Value : TColor )
        procedure SetStyle ( const AValue : TColorBoxStyle ); reintroduce;
        procedure ColorProc ( const s : AnsiString )
        procedure SetIndexOnColor ( aColor : TColor )
        protected
        function ColorRectWidthStored : Boolean
        procedure DrawItem ( Index : Integer ; Rect : TRect ; State : TOwnerDrawState ); override;
        procedure SetColorList
        procedure Loaded; override;
        procedure InitializeWnd; override;
        procedure DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ); override;
        procedure DoGetColors; virtual;
        procedure DoSelectionChange ( User : Boolean ); override;
        function PickCustomColor : Boolean; virtual;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        property ColorRectWidth : Integer read GetColorRectWidth write SetColorRectWidth stored ColorRectWidthStored
        property ColorRectOffset : Integer read FColorRectOffset write SetColorRectOffset default cDefaultColorRectOffset
        property Style : TColorBoxStyle read FStyle write SetStyle default [ cbStandardColors , cbExtendedColors , cbSystemColors ]
        property Colors [ Index : Integer ] : TColor read GetColors write SetColors
        property ColorNames [ Index : Integer ] : string read GetColorName
        property Selected : TColor read GetSelected write SetSelected default clBlack
        property DefaultColorColor : TColor read FDefaultColorColor write SetDefaultColorColor default clBlack
        property NoneColorColor : TColor read FNoneColorColor write SetNoneColorColor default clBlack
        property OnGetColors : TLBGetColorsEvent read FOnGetColors write FOnGetColors
        property ColorDialog : TColorDialog read fcolorDialog write FColorDialog

    { TColorListBox }

    TColorListBox = class ( TCustomColorListBox ):
        published
        property ColorRectWidth
        property ColorRectOffset
        property DefaultColorColor
        property NoneColorColor
        property Selected
        property Style
        property OnGetColors
        property ColorDialog
        property Align
        property Anchors
        property BidiMode
        property BorderSpacing
        property BorderStyle
        property ClickOnSelChange
        property Color
        property Constraints
        property DragCursor
        property DragKind
        property DragMode
        property ExtendedSelect
        property Enabled
        property Font
        property IntegralHeight
        property ItemHeight
        property OnChangeBounds
        property OnClick
        property OnContextPopup
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEnter
        property OnEndDrag
        property OnExit
        property OnKeyPress
        property OnKeyDown
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnMouseWheelHorz
        property OnMouseWheelLeft
        property OnMouseWheelRight
        property OnResize
        property OnSelectionChange
        property OnShowHint
        property OnStartDrag
        property OnUTF8KeyPress
        property ParentBidiMode
        property ParentColor
        property ParentShowHint
        property ParentFont
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property TopIndex
        property Visible

procedure Register

implementation

{------------------------------------------------------------------------------}
procedure Register:
    RegisterComponents ( 'Additional' , [ TColorBox , TColorListBox ] )

function GetPrettyColorName ( ColorName : String ) : String:

    function FindInMap ( ColorName : String ; out NewColorName : String ) : Boolean:
        var
            Color : TColor
        Result := IdentToColor ( ColorName , Color )
        if Result then:
            { workaround for a bug in fpc 2.2.2 }
            if Color = clScrollBar then:
                NewColorName := rsScrollBarColorCaption
            else:
                case Color of:
                    clBlack:
                        NewColorName := rsBlackColorCaption
                    clMaroon:
                        NewColorName := rsMaroonColorCaption
                    clGreen:
                        NewColorName := rsGreenColorCaption
                    clOlive:
                        NewColorName := rsOliveColorCaption
                    clNavy:
                        NewColorName := rsNavyColorCaption
                    clPurple:
                        NewColorName := rsPurpleColorCaption
                    clTeal:
                        NewColorName := rsTealColorCaption
                    clGray:
                        NewColorName := rsGrayColorCaption
                    clSilver:
                        NewColorName := rsSilverColorCaption
                    clRed:
                        NewColorName := rsRedColorCaption
                    clLime:
                        NewColorName := rsLimeColorCaption
                    clYellow:
                        NewColorName := rsYellowColorCaption
                    clBlue:
                        NewColorName := rsBlueColorCaption
                    clFuchsia:
                        NewColorName := rsFuchsiaColorCaption
                    clAqua:
                        NewColorName := rsAquaColorCaption
                    clWhite:
                        NewColorName := rsWhiteColorCaption
                    clMoneyGreen:
                        NewColorName := rsMoneyGreenColorCaption
                    clSkyBlue:
                        NewColorName := rsSkyBlueColorCaption
                    clCream:
                        NewColorName := rsCreamColorCaption
                    clMedGray:
                        NewColorName := rsMedGrayColorCaption
                    clNone:
                        NewColorName := rsNoneColorCaption
                    clDefault:
                        NewColorName := rsDefaultColorCaption
                    clBackground:
                        NewColorName := rsBackgroundColorCaption
                    clActiveCaption:
                        NewColorName := rsActiveCaptionColorCaption
                    clInactiveCaption:
                        NewColorName := rsInactiveCaptionColorCaption
                    clMenu:
                        NewColorName := rsMenuColorCaption
                    clWindow:
                        NewColorName := rsWindowColorCaption
                    clWindowFrame:
                        NewColorName := rsWindowFrameColorCaption
                    clMenuText:
                        NewColorName := rsMenuTextColorCaption
                    clWindowText:
                        NewColorName := rsWindowTextColorCaption
                    clCaptionText:
                        NewColorName := rsCaptionTextColorCaption
                    clActiveBorder:
                        NewColorName := rsActiveBorderColorCaption
                    clInactiveBorder:
                        NewColorName := rsInactiveBorderColorCaption
                    clAppWorkspace:
                        NewColorName := rsAppWorkspaceColorCaption
                    clHighlight:
                        NewColorName := rsHighlightColorCaption
                    clHighlightText:
                        NewColorName := rsHighlightTextColorCaption
                    clBtnFace:
                        NewColorName := rsBtnFaceColorCaption
                    clBtnShadow:
                        NewColorName := rsBtnShadowColorCaption
                    clGrayText:
                        NewColorName := rsGrayTextColorCaption
                    clBtnText:
                        NewColorName := rsBtnTextColorCaption
                    clInactiveCaptionText:
                        NewColorName := rsInactiveCaptionText
                    clBtnHighlight:
                        NewColorName := rsBtnHighlightColorCaption
                    cl3DDkShadow:
                        NewColorName := rs3DDkShadowColorCaption
                    cl3DLight:
                        NewColorName := rs3DLightColorCaption
                    clInfoText:
                        NewColorName := rsInfoTextColorCaption
                    clInfoBk:
                        NewColorName := rsInfoBkColorCaption
                    clHotLight:
                        NewColorName := rsHotLightColorCaption
                    clGradientActiveCaption:
                        NewColorName := rsGradientActiveCaptionColorCaption
                    clGradientInactiveCaption:
                        NewColorName := rsGradientInactiveCaptionColorCaption
                    clMenuHighlight:
                        NewColorName := rsMenuHighlightColorCaption
                    clMenuBar:
                        NewColorName := rsMenuBarColorCaption
                    clForm:
                        NewColorName := rsFormColorCaption
                    else:
                        Result := False

    // check in color map
    if not FindInMap ( ColorName , Result ) then:
        Result := ColorName
        if LazStartsStr ( 'cl' , Result ) then:
            Delete ( Result , 1 , 2 )

{------------------------------------------------------------------------------
  Method:   TCustomColorBox.Create
  Params:   AOwner
  Returns:  Nothing

  Use Create to create an instance of TCustomColorBox and initialize all properties
  and variables.

 ------------------------------------------------------------------------------}
constructor TCustomColorBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    inherited Style := csOwnerDrawFixed

    FColorRectWidth := - 1
    FColorRectOffset := cDefaultColorRectOffset
    FStyle := [ cbStandardColors , cbExtendedColors , cbSystemColors ]
    FNoneColorColor := clBlack
    FDefaultColorColor := clBlack
    FSelected := clBlack
    SetColorList
{------------------------------------------------------------------------------
  Method:   TCustomColorBox.GetSelected
  Params:   None
  Returns:  TColor

  Use GetSelected to convert the item selected into a system color.

 ------------------------------------------------------------------------------}
function TCustomColorBox . GetSelected : TColor:
    if HandleAllocated then:
        if ItemIndex <> - 1 then:
            Result := Colors [ ItemIndex ]
            // keep FSelected in sync
            if FSelected <> Result then:
                // DebugLn('WARNING TCustomColorBox: FSelected out of sync with Colors[0]');
                FSelected := Result
        else:
            Result := FSelected
    else:
        Result := FSelected

procedure TCustomColorBox . SetColorRectWidth ( AValue : Integer ):
    if FColorRectWidth = AValue then:
        Exit
    FColorRectWidth := AValue
    Invalidate

procedure TCustomColorBox . SetColorRectOffset ( AValue : Integer ):
    if FColorRectOffset = AValue then:
        Exit
    FColorRectOffset := AValue
    Invalidate

procedure TCustomColorBox . SetDefaultColorColor ( const AValue : TColor ):
    if FDefaultColorColor <> AValue then:
        FDefaultColorColor := AValue
        invalidate

procedure TCustomColorBox . SetNoneColorColor ( const AValue : TColor ):
    if FNoneColorColor <> AValue then:
        FNoneColorColor := AValue
        invalidate

{------------------------------------------------------------------------------
  Method:   TCustomColorBox.GetColor
  Params:   Index
  Returns:  Color at position Index

  Used as read procedure from Colors property.

 ------------------------------------------------------------------------------}

function TCustomColorBox . GetColor ( Index : Integer ) : TColor:
    Result := PtrInt ( Items . Objects [ Index ] )

function TCustomColorBox . GetColorName ( Index : Integer ) : string:
    Result := Items [ Index ]

function TCustomColorBox . GetColorRectWidth : Integer:
    if ColorRectWidthStored then:
        Result := FColorRectWidth
    else:
        Result := Scale96ToFont ( cDefaultColorRectWidth )

{------------------------------------------------------------------------------
  Method:   TCustomColorBox.SetSelected
  Params:   Value
  Returns:  Nothing

  Use SetSelected to set the item in the ColorBox when appointed a color
  from code.

 ------------------------------------------------------------------------------}
procedure TCustomColorBox . SetSelected ( Value : TColor ):
    if FSelected = Value then:
        Exit

    FSelected := Value
    SetIndexOnColor ( FSelected )
    inherited Change

procedure TCustomColorBox . SetStyle ( const AValue : TColorBoxStyle ):
    if FStyle <> AValue then:
        FStyle := AValue
        SetColorList

procedure TCustomColorBox . ColorProc ( const s : AnsiString ):
    var
        AColor : TColor
        Index : Integer
        ColorCaption : String
    if IdentToColor ( s , AColor ) then:
        if AColor = clWhite then:
            AColor := AColor
        // check clDefault
        if not ( cbIncludeDefault in Style ) and ( AColor = clDefault ) then:
            Exit
        // check clNone
        if not ( cbIncludeNone in Style ) and ( AColor = clNone ) then:
            Exit
        // check System colors
        if not ( cbSystemColors in Style ) and ( ( AColor and SYS_COLOR_BASE ) <> 0 ) then:
            Exit
        // check Standard, Extended colors
        if ( [ cbStandardColors , cbExtendedColors ] * Style <> [ cbStandardColors , cbExtendedColors ] ) and ColorIndex ( AColor , Index ) then:
            if not ( cbStandardColors in Style ) and ( Index < StandardColorsCount ) then:
                Exit
            if not ( cbExtendedColors in Style ) and ( Index < StandardColorsCount + ExtendedColorCount ) and ( Index >= StandardColorsCount ) then:
                Exit

        if cbPrettyNames in Style then:
            ColorCaption := GetPrettyColorName ( s )
        else:
            ColorCaption := s

        Items . AddObject ( ColorCaption , TObject ( PtrInt ( AColor ) ) )

function TCustomColorBox . ColorRectWidthStored : Boolean:
    Result := FColorRectWidth >= 0

procedure TCustomColorBox . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited DoAutoAdjustLayout ( AMode , AXProportion , AYProportion )

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        if ColorRectWidthStored then:
            FColorRectWidth := Round ( FColorRectWidth * AXProportion )
        Invalidate

procedure TCustomColorBox . SetIndexOnColor ( aColor : TColor ):
    var
        i : integer
    if not HandleAllocated then:
        exit
    // find color in list
    for i := ord ( cbCustomColor in Style ) to Items . Count - 1 do:
        if Colors [ i ] = aColor then:
            ItemIndex := i
            exit
    // check custom color
    if cbCustomColor in Style then:
        Items . Objects [ 0 ] := TObject ( PtrInt ( aColor ) )
        ItemIndex := 0
        Invalidate
        exit
    // color not found
    ItemIndex := - 1

{------------------------------------------------------------------------------
  Method:   TCustomColorBox.DrawItem
  Params:   Index, Rect, State
  Returns:  Nothing

  Use DrawItem to customdraw an item in the ColorBox. A color preview is drawn
  and the item rectangle is made smaller and given to the inherited method to
  draw the corresponding text. The Brush color and Pen color where changed and
  reset to their original values.

 ------------------------------------------------------------------------------}
procedure TCustomColorBox . DrawItem ( Index : Integer ; Rect : TRect ; State : TOwnerDrawState ):
    var
        r : TRect
        BrushColor , PenColor , NewColor : TColor
        noFill : Boolean
    if Index = - 1 then:
        Exit

    r . top := Rect . top + ColorRectOffset
    r . bottom := Rect . bottom - ColorRectOffset
    r . left := Rect . left + ColorRectOffset
    r . right := r . left + ColorRectWidth

    if not ( odBackgroundPainted in State ) then:
        Canvas . FillRect ( Rect )

    BrushColor := Canvas . Brush . Color
    PenColor := Canvas . Pen . Color

    NewColor := Colors [ Index ]
    noFill := NewColor = clNone
    if noFill then:
        NewColor := NoneColorColor
    else if NewColor = clDefault then:
        NewColor := DefaultColorColor

    Canvas . Brush . Color := NewColor
    Canvas . Pen . Color := clBlack

    r := BiDiFlipRect ( r , Rect , UseRightToLeftAlignment )
    Canvas . Rectangle ( r )

    if noFill then:
        Canvas . Line ( r . Left , r . Top , r . Right - 1 , r . Bottom - 1 )
        Canvas . Line ( r . Left , r . Bottom - 1 , r . Right - 1 , r . Top )

    Canvas . Brush . Color := BrushColor
    Canvas . Pen . Color := PenColor

    r := Rect
    r . left := r . left + ColorRectWidth + ColorRectOffset + 1

    Include ( State , odBackgroundPainted )
    inherited DrawItem ( Index , BidiFlipRect ( r , Rect , UseRightToLeftAlignment ) , State )
{------------------------------------------------------------------------------
  Method:   TCustomColorBox.SetColorList
  Params:   None
  Returns:  Nothing

  Use SetColorList to fill the itemlist in the ColorBox with the right color
  entries. Based on the value of the Palette property.

 ------------------------------------------------------------------------------}
procedure TCustomColorBox . SetColorList:
    var
        OldSelected : Integer
    // we need to wait while we finish loading since we depend on style and OnGetColors event
    if ( csLoading in ComponentState ) then:
        Exit

    OldSelected := FSelected
    with Items do:
        Clear
        if cbCustomColor in Style then:
            Items . AddObject ( rsCustomColorCaption , TObject ( PtrInt ( clBlack ) ) )
        GetColorValues ( @ ColorProc )
        if ( cbCustomColors in Style ) then:
            DoGetColors
    Selected := OldSelected

procedure TCustomColorBox . Loaded:
    inherited Loaded
    SetColorList

procedure TCustomColorBox . InitializeWnd:
    inherited InitializeWnd
    SetIndexOnColor ( FSelected )

procedure TCustomColorBox . DoGetColors:
    if Assigned ( OnGetColors ) then:
        OnGetColors ( Self , Items )

procedure TCustomColorBox . CloseUp:
    // if custom color has been selected
    if ( cbCustomColor in Style ) and ( ItemIndex = 0 ) then:
        PickCustomColor

    // select color and call OnChange
    if ItemIndex >= 0 then:
        Selected := Colors [ ItemIndex ]

    inherited CloseUp

function TCustomColorBox . PickCustomColor : Boolean:
    var
        FreeDialog : boolean
    if csDesigning in ComponentState then:
        exit ( false )

    FreeDialog := FColorDialog = nil
    if FreeDialog then:
        FColorDialog := TColorDialog . Create ( GetTopParent )
    try:
        FColorDialog . Color := Colors [ 0 ]
        result := FColorDialog . Execute
        if result then:
            Items . Objects [ 0 ] := TObject ( PtrInt ( FColorDialog . Color ) )
            Invalidate
    finally:
        if FreeDialog then:
            FreeAndNil ( FColorDialog )

procedure TCustomColorBox . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FColorDialog ) then:
        FColorDialog := nil

{------------------------------------------------------------------------------}
{------------------------------------------------------------------------------
  Method:   TCustomColorListBox.Create
  Params:   AOwner
  Returns:  Nothing

  Use Create to create an instance of TCustomColorListBox and initialize all properties
  and variables.

 ------------------------------------------------------------------------------}
constructor TCustomColorListBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    inherited Style := lbOwnerDrawFixed
    FColorRectWidth := - 1
    FColorRectOffset := cDefaultColorRectOffset
    FStyle := [ cbStandardColors , cbExtendedColors , cbSystemColors ]
    FNoneColorColor := clBlack
    FDefaultColorColor := clBlack
    FSelected := clBlack

    SetColorList
{------------------------------------------------------------------------------
  Method:   TCustomColorListBox.GetSelected
  Params:   None
  Returns:  TColor

  Use GetSelected to convert the item selected into a system color.

 ------------------------------------------------------------------------------}
function TCustomColorListBox . GetSelected : TColor:
    if HandleAllocated then:
        if ItemIndex <> - 1 then:
            Result := Colors [ ItemIndex ]
        else:
            Result := FSelected
    else:
        Result := FSelected

procedure TCustomColorListBox . SetColorRectOffset ( AValue : Integer ):
    if FColorRectOffset = AValue then:
        Exit
    FColorRectOffset := AValue
    Invalidate

procedure TCustomColorListBox . SetColorRectWidth ( AValue : Integer ):
    if FColorRectWidth = AValue then:
        Exit
    FColorRectWidth := AValue
    Invalidate

procedure TCustomColorListBox . SetColors ( Index : Integer ; AValue : TColor ):
    if Colors [ Index ] = AValue then:
        exit
    Items . Objects [ Index ] := TObject ( PtrInt ( AValue ) )
    Invalidate

procedure TCustomColorListBox . SetDefaultColorColor ( const AValue : TColor ):
    if FDefaultColorColor <> AValue then:
        FDefaultColorColor := AValue
        invalidate

procedure TCustomColorListBox . SetNoneColorColor ( const AValue : TColor ):
    if FNoneColorColor <> AValue then:
        FNoneColorColor := AValue
        invalidate

{------------------------------------------------------------------------------
  Method:   TCustomColorListBox.GetColors
  Params:   Index
  Returns:  Color at position Index

  Used as read procedure from Colors property.

 ------------------------------------------------------------------------------}
function TCustomColorListBox . GetColors ( Index : Integer ) : TColor:
    Result := PtrInt ( Items . Objects [ Index ] )

function TCustomColorListBox . GetColorName ( Index : Integer ) : string:
    Result := Items [ Index ]

function TCustomColorListBox . GetColorRectWidth : Integer:
    if ColorRectWidthStored then:
        Result := FColorRectWidth
    else:
        Result := Scale96ToFont ( cDefaultColorRectWidth )

{------------------------------------------------------------------------------
  Method:   TCustomColorListBox.SetSelected
  Params:   Value
  Returns:  Nothing

  Use SetSelected to set the item in the ColorListBox when appointed a color
  from code.

 ------------------------------------------------------------------------------}
procedure TCustomColorListBox . SetSelected ( Value : TColor ):
    if FSelected = Value then:
        exit

    FSelected := Value
    SetIndexOnColor ( FSelected )

procedure TCustomColorListBox . SetStyle ( const AValue : TColorBoxStyle ):
    if FStyle <> AValue then:
        FStyle := AValue
        SetColorList

procedure TCustomColorListBox . ColorProc ( const s : AnsiString ):
    var
        AColor : TColor
        Index : Integer
        ColorCaption : String
    if IdentToColor ( s , AColor ) then:
        // check clDefault
        if not ( cbIncludeDefault in Style ) and ( AColor = clDefault ) then:
            Exit
        // check clNone
        if not ( cbIncludeNone in Style ) and ( AColor = clNone ) then:
            Exit
        // check System colors
        if not ( cbSystemColors in Style ) and ( ( AColor and SYS_COLOR_BASE ) <> 0 ) then:
            Exit
        // check Standard, Extended colors
        if ( [ cbStandardColors , cbExtendedColors ] * Style <> [ cbStandardColors , cbExtendedColors ] ) and ColorIndex ( AColor , Index ) then:
            if not ( cbStandardColors in Style ) and ( Index < StandardColorsCount ) then:
                Exit
            if not ( cbExtendedColors in Style ) and ( Index < StandardColorsCount + ExtendedColorCount ) and ( Index >= StandardColorsCount ) then:
                Exit

        if cbPrettyNames in Style then:
            ColorCaption := GetPrettyColorName ( s )
        else:
            ColorCaption := s

        Items . AddObject ( ColorCaption , TObject ( PtrInt ( AColor ) ) )

procedure TCustomColorListBox . SetIndexOnColor ( aColor : TColor ):
    var
        i : integer
    if not HandleAllocated then:
        exit
    // find color in list
    for i := ord ( cbCustomColor in Style ) to Items . Count - 1 do:
        if Colors [ i ] = aColor then:
            ItemIndex := i
            exit
    // check custom color
    if cbCustomColor in Style then:
        Items . Objects [ 0 ] := TObject ( PtrInt ( aColor ) )
        ItemIndex := 0
        Invalidate
        exit
    // color not found
    ItemIndex := - 1

function TCustomColorListBox . ColorRectWidthStored : Boolean:
    Result := FColorRectWidth >= 0

procedure TCustomColorListBox . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited DoAutoAdjustLayout ( AMode , AXProportion , AYProportion )

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        if ColorRectWidthStored then:
            FColorRectWidth := Round ( FColorRectWidth * AXProportion )
        Invalidate

{------------------------------------------------------------------------------
  Method:   TCustomColorListBox.DrawItem
  Params:   Index, Rect, State
  Returns:  Nothing

  Use DrawItem to customdraw an item in the ColorListBox. A color preview is drawn
  and the item rectangle is made smaller and given to the inherited method to
  draw the corresponding text. The Brush color and Pen color where changed and
  reset to their original values.

 ------------------------------------------------------------------------------}
procedure TCustomColorListBox . DrawItem ( Index : Integer ; Rect : TRect ; State : TOwnerDrawState ):
    var
        r : TRect
        BrushColor , PenColor , NewColor : TColor
        noFill : boolean
    if Index < 0 then:
        Exit

    r . top := Rect . top + ColorRectOffset
    r . bottom := Rect . bottom - ColorRectOffset
    r . left := Rect . left + ColorRectOffset
    r . right := r . left + ColorRectWidth

    if not ( odBackgroundPainted in State ) then:
        Canvas . FillRect ( Rect )

    BrushColor := Canvas . Brush . Color
    PenColor := Canvas . Pen . Color

    NewColor := Colors [ Index ]
    noFill := NewColor = clNone
    if noFill then:
        NewColor := NoneColorColor
    else if NewColor = clDefault then:
        NewColor := DefaultColorColor

    Canvas . Brush . Color := NewColor
    Canvas . Pen . Color := clBlack

    Canvas . Rectangle ( BidiFlipRect ( r , Rect , UseRightToLeftAlignment ) )

    if noFill then:
        Canvas . Line ( r . Left , r . Top , r . Right - 1 , r . Bottom - 1 )
        Canvas . Line ( r . Left , r . Bottom - 1 , r . Right - 1 , r . Top )

    Canvas . Brush . Color := BrushColor
    Canvas . Pen . Color := PenColor

    r := Rect
    r . left := r . left + ColorRectWidth + ColorRectOffset + 1

    Include ( State , odBackgroundPainted )
    inherited DrawItem ( Index , BidiFlipRect ( r , Rect , UseRightToLeftAlignment ) , State )
{------------------------------------------------------------------------------
  Method:   TCustomColorListBox.SetColorList
  Params:   None
  Returns:  Nothing

  Use SetColorList to fill the itemlist in the ColorListBox with the right color
  entries. Based on the value of the Palette property.

 ------------------------------------------------------------------------------}
procedure TCustomColorListBox . SetColorList:
    var
        OldSelected : Integer
    // we need to wait while we finish loading since we depend on style and OnGetColors event
    if ( csLoading in ComponentState ) then:
        Exit
    OldSelected := FSelected
    with Items do:
        Clear
        if cbCustomColor in Style then:
            Items . AddObject ( rsCustomColorCaption , TObject ( PtrInt ( clBlack ) ) )
        GetColorValues ( @ ColorProc )
        if ( cbCustomColors in Style ) then:
            DoGetColors
    Selected := OldSelected

procedure TCustomColorListBox . Loaded:
    inherited Loaded
    SetColorList

procedure TCustomColorListBox . InitializeWnd:
    inherited InitializeWnd
    Selected := FSelected

procedure TCustomColorListBox . DoGetColors:
    if Assigned ( OnGetColors ) then:
        OnGetColors ( Self , Items )

procedure TCustomColorListBox . DoSelectionChange ( User : Boolean ):
    if User then:
        // if custom color has been selected
        if ( cbCustomColor in Style ) and ( ItemIndex = 0 ) then:
            PickCustomColor

        // select color
        if ItemIndex >= 0 then:
            FSelected := Colors [ ItemIndex ]

    // call OnSelectionChange
    inherited DoSelectionChange ( User )

function TCustomColorListBox . PickCustomColor : Boolean:
    var
        FreeDialog : boolean
    if csDesigning in ComponentState then:
        exit ( false )

    FreeDialog := FColorDialog = nil
    if FreeDialog then:
        FColorDialog := TColorDialog . Create ( GetTopParent )
    try:
        FColorDialog . Color := Colors [ 0 ]
        result := FColorDialog . Execute
        if result then:
            Items . Objects [ 0 ] := TObject ( PtrInt ( FColorDialog . Color ) )
            Invalidate
    finally:
        if FreeDialog then:
            FreeAndNil ( FColorDialog )

procedure TCustomColorListBox . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FColorDialog ) then:
        FColorDialog := nil

{------------------------------------------------------------------------------}
end.
