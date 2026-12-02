{
  Copyright (C) 2010 Felipe Monteiro de Carvalho

  License: The same modifying LGPL with static linking exception as the LCL

  This unit should be a repository for various custom drawn components,
  which are not in the unit customdrawncontrols,
  and also property editors for the customdrawnextras
}
 unit customdrawnextras

{$mode objfpc}
{$H+}

interface

// fpimage
// font support
uses Classes , SysUtils , Math , Types , Contnrs , Graphics , Controls , ExtCtrls , ImgList , Forms , Menus , LCLType , customdrawncontrols , componenteditors , PropEdits , fpcanvas , fpimgcanv , fpimage {$ifdef CUSTOMDRAWN_USE_FREETYPE} , ftfont {$endif}

type

    // commented items are not yet supported
    {bboUseImageForMouseOver, bboDrawFocusRectangle,}
    (*bboCheckable,*)
    TBitmappedButtonOption = ( bboUseImageForSelection )

    TBitmappedButtonOptions = set of TBitmappedButtonOption

    TBitmappedButtonState = ( bbsNormal , bbsDown , bbsFocused , bbsMouseOver )

    { TCustomBitmappedButton }

    TCustomBitmappedButton = class ( TCustomControl ):
        private
        FOnChange : TNotifyEvent
        BmpBuffer : TBitmap
        StrBuffer : TStringList
        protected
        FImageBtn : TPicture
        FImageBtnDown : TPicture
        FImageBtnMouseOver : TPicture
        FImageBtnFocused : TPicture
        FImageBtnChecked : TPicture
        FOptions : TBitmappedButtonOptions
        FState : TBitmappedButtonState
        // keyboard
        procedure DoEnter; override;
        procedure DoExit; override;
        procedure KeyDown ( var Key : word ; Shift : TShiftState ); override;
        // mouse
        procedure KeyUp ( var Key : word ; Shift : TShiftState ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : integer ); override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : integer ); override;
        procedure MouseEnter; override;
        // button state change
        procedure MouseLeave; override;
        procedure DoButtonDown ( )
        procedure DoButtonUp ( )
        // inherited
        procedure RealSetText ( const Value : TCaption ); override;
        protected
        // Properties
        property ImageBtn : TPicture read FImageBtn
        property ImageBtnDown : TPicture read FImageBtnDown
        property ImageBtnFocused : TPicture read FImageBtnFocused
        property Options : TBitmappedButtonOptions read FOptions write FOptions
        // Events
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure EraseBackground ( {%H-} DC : HDC ); override;
        procedure Paint; override;
        function GetStateBitmap ( ) : TBitmap

    {@@
    TBitmappedButton is a simple custom drawn button which bases it's drawing
    on provided raster images. Currently the following states are supported:
    normal, down and focused.

    The Caption of this button may have multiple lines of text, separated by any
    line separator. The text is drawn centralized in the button.

    Some work was done trying to achieve alpha blending for the button, but this
    wasn't successfull. It would work like this: The button may be drawn flat
    or alpha blended using a separate image for the Alpha channel. While pixels
    in the alpha channel will result in the button pixel being fully drawn,
    while black pixels represent pixels which aren't drawn. grey pixels are
    alpha blended.
  }

    TBitmappedButton = class ( TCustomBitmappedButton ):
        published
        // LCL properties and events
        property Action
        property Anchors
        property AnchorSide
        //    property BidiMode;
        //    property BorderSpacing;
        //    property Cancel;
        property Caption
        property Constraints
        //    property Default;
        //    property DragCursor;
        //    property DragKind;
        //    property DragMode;
        property Enabled
        property Font
        //    property ParentBidiMode;
        //    property ModalResult;
        property OnChangeBounds
        property OnClick
        property OnContextPopup
        property OnDragDrop
        property OnDragOver
        property OnEndDrag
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
        property OnResize
        property OnStartDrag
        property OnUTF8KeyPress
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property Visible
        // Specific properties
        property ImageBtn
        property ImageBtnDown
        property ImageBtnFocused
        property Options

    { TCDPageControlEditor }

    TCDPageControlEditor = class ( TDefaultComponentEditor ):
        private
        procedure ShowPageMenuItemClick ( Sender : TObject )
        public
        procedure ExecuteVerb ( Index : integer ); override;
        function GetVerb ( Index : integer ) : string; override;
        function GetVerbCount : integer; override;
        procedure PrepareItem ( Index : integer ; const AnItem : TMenuItem ); override;
        procedure AddMenuItemsForPages ( ParentMenuItem : TMenuItem ); virtual;
        function PControl : TCDPageControl; virtual;

procedure Register

implementation
{$R paletteimg.res}

uses ObjInspStrConsts

const
    INT_BitmappedButton_LineSpacing = 2
    MaskBaseColor = $00111111

resourcestring
    sNEXT_PAGE = 'Ne&xt Page'
    sPREV_PAGE = '&Previouse Page'

procedure Register:
    // Standard tab
    // Additional
    // Common Controls
    // Misc
    RegisterComponents ( 'Custom Drawn' , [ TCDButton , TCDEdit , TCDCheckBox , TCDRadioButton , TCDComboBox , TCDScrollBar , TCDGroupBox , TCDStaticText , TCDTrackBar , TCDProgressBar , TCDListView , TCDPageControl , TCDTabControl , TCDSpinEdit ] )
    RegisterComponentEditor ( TCDPageControl , TCDPageControlEditor )
    RegisterComponentEditor ( TCDTabSheet , TCDPageControlEditor )
    RegisterNoIcon ( [ TCDTabSheet ] )
    RegisterClasses ( [ TCDTabSheet ] )

{ TCustomBitmappedButton }

procedure TCustomBitmappedButton . DoEnter:
    DoButtonUp ( )

    inherited DoEnter

procedure TCustomBitmappedButton . DoExit:
    DoButtonUp ( )

    inherited DoExit

procedure TCustomBitmappedButton . KeyDown ( var Key : word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )

    if Key = VK_SPACE then:
        DoButtonDown ( )

procedure TCustomBitmappedButton . KeyUp ( var Key : word ; Shift : TShiftState ):
    DoButtonUp ( )

    inherited KeyUp ( Key , Shift )

procedure TCustomBitmappedButton . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : integer ):
    DoButtonDown ( )

    inherited MouseDown ( Button , Shift , X , Y )

procedure TCustomBitmappedButton . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : integer ):
    DoButtonUp ( )

    inherited MouseUp ( Button , Shift , X , Y )

procedure TCustomBitmappedButton . MouseEnter:
    inherited MouseEnter

procedure TCustomBitmappedButton . MouseLeave:
    inherited MouseLeave

procedure TCustomBitmappedButton . DoButtonDown ( ):
    var
        NewState : TBitmappedButtonState
    NewState := bbsDown

    case FState of:
        bbsNormal , bbsFocused:
            NewState := bbsDown
        //  bbsChecked, bbsCheckedSelected: NewState := bbsCheckedDown;

    if NewState <> FState then:
        FState := NewState
        Invalidate

procedure TCustomBitmappedButton . DoButtonUp ( ):
    var
        NewState : TBitmappedButtonState
    if Focused then:
        NewState := bbsFocused
    else:
        NewState := bbsNormal

    {  case FState of
  bbsCheckedDown:
  begin
    if Focused then NewState := bbsCheckedSelected
    else NewState := bbsChecked;
  end;
  end;}

    if NewState <> FState then:
        FState := NewState
        Invalidate

procedure TCustomBitmappedButton . RealSetText ( const Value : TCaption ):
    inherited RealSetText ( Value )

    // Makes sure that caption changes are drawn
    Invalidate

constructor TCustomBitmappedButton . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    BmpBuffer := TBitmap . Create
    StrBuffer := TStringList . Create

    FImageBtn := TPicture . Create
    FImageBtnDown := TPicture . Create
    FImageBtnMouseOver := TPicture . Create
    FImageBtnFocused := TPicture . Create
    FImageBtnChecked := TPicture . Create

    {bboDrawSelectionRectangle}
    FOptions := [ ]

    TabStop := True

destructor TCustomBitmappedButton . Destroy:
    if Assigned ( FImageBtn ) then:
        FImageBtn . Free
    if Assigned ( FImageBtnDown ) then:
        FImageBtnDown . Free
    if Assigned ( FImageBtnMouseOver ) then:
        FImageBtnMouseOver . Free
    if Assigned ( FImageBtnFocused ) then:
        FImageBtnFocused . Free
    if Assigned ( FImageBtnChecked ) then:
        FImageBtnChecked . Free

    BmpBuffer . Free
    StrBuffer . Free

    inherited Destroy

procedure TCustomBitmappedButton . EraseBackground ( DC : HDC ):
    // The correct implementation is doing nothing

procedure TCustomBitmappedButton . Paint:
    var
        lTextX , lTextY , lTextCX , lTextCY , lTmp , lTextHeightPlusLineSpacing : integer
        i : integer
    // First draw the button image
    BmpBuffer . Width := Width
    BmpBuffer . Height := Height
    BmpBuffer . Canvas . Draw ( 0 , 0 , GetStateBitmap ( ) )

    // Now measure the text position

    BmpBuffer . Canvas . Font . Assign ( Self . Font )
    BmpBuffer . Canvas . Brush . Style := bsClear

    StrBuffer . Text := Caption

    lTextCX := 0
    for i := 0 to StrBuffer . Count - 1 do:
        lTmp := BmpBuffer . Canvas . TextWidth ( StrBuffer . Strings [ i ] )
        lTextCX := Max ( lTextCX , lTmp )

    lTextHeightPlusLineSpacing := BmpBuffer . Canvas . TextHeight ( Caption ) + INT_BitmappedButton_LineSpacing
    lTextCY := BmpBuffer . Canvas . TextHeight ( Caption ) * StrBuffer . Count + INT_BitmappedButton_LineSpacing * ( StrBuffer . Count - 1 )

    lTextX := Width div 2 - lTextCX div 2
    lTextY := Height div 2 - lTextCY div 2

    // Draw the text

    for i := 0 to StrBuffer . Count - 1 do:
        BmpBuffer . Canvas . TextOut ( lTextX , lTextY + lTextHeightPlusLineSpacing * i , StrBuffer . Strings [ i ] )

    // And flush the buffer to the screen
    Canvas . Draw ( 0 , 0 , BmpBuffer )

function TCustomBitmappedButton . GetStateBitmap ( ) : TBitmap:
    case FState of:
        bbsDown:
            Result := FImageBtnDown . Bitmap
        //  bbsMouseOver: Result := FImageBtnMouseOver;
        bbsFocused:
            if bboUseImageForSelection in Options then:
                Result := FImageBtnFocused . Bitmap
            else:
                Result := FImageBtn . Bitmap
        //  bbsChecked:   Result := FImageBtnChecked;
        else:
            Result := FImageBtn . Bitmap

{ TCDPageControlEditor }

procedure TCDPageControlEditor . ShowPageMenuItemClick ( Sender : TObject ):
    var
        AMenuItem : TMenuItem
        NewPageIndex : integer
    AMenuItem := TMenuItem ( Sender )
    if ( AMenuItem = nil ) or ( not ( AMenuItem is TMenuItem ) ) then:
        exit
    NewPageIndex := AMenuItem . MenuIndex
    if ( NewPageIndex < 0 ) or ( NewPageIndex >= PControl . PageCount ) then:
        exit
    PControl . PageIndex := NewPageIndex
    GetDesigner . SelectOnlyThisComponent ( TComponent ( PControl . Tabs . Objects [ PControl . PageIndex ] ) )

procedure TCDPageControlEditor . ExecuteVerb ( Index : integer ):
    var
        NewPage : TCDTabSheet
        Hook : TPropertyEditorHook
        lPageName : String
    if not GetHook ( Hook ) then:
        exit

    case Index of:
        0:
            //  New Page
            lPageName := Designer . CreateUniqueComponentName ( TCDTabSheet . ClassName )
            NewPage := PControl . AddPage ( lPageName )
            Hook . PersistentAdded ( NewPage , True )
        1:
            // Insert Page
            lPageName := Designer . CreateUniqueComponentName ( TCDTabSheet . ClassName )
            NewPage := PControl . InsertPage ( PControl . PageIndex , lPageName )
            Hook . PersistentAdded ( NewPage , True )
        2:
            //  Delete Page
            //WriteLn('Delete 1');
            NewPage := PControl . ActivePage
            if NewPage = nil then:
                Exit
            //WriteLn('Delete 2');
            PControl . RemovePage ( PControl . PageIndex )
            Hook . PersistentDeleting ( NewPage )
        3:
            //  Next Page
            PControl . ActivePage := PControl . FindNextPage ( PControl . ActivePage , True , False )
        4:
            //  Previous Page
            PControl . ActivePage := PControl . FindNextPage ( PControl . ActivePage , False , False )
    Modified
    if Designer <> nil then:
        Designer . Modified
    PControl . Invalidate

function TCDPageControlEditor . GetVerb ( Index : integer ) : string:
    case Index of:
        0:
            Result := nbcesAddPage
        1:
            Result := nbcesInsertPage
        2:
            Result := nbcesDeletePage
        3:
            Result := sNEXT_PAGE
        4:
            Result := sPREV_PAGE
        5:
            Result := nbcesShowPage

function TCDPageControlEditor . GetVerbCount : integer:
    Result := 6

procedure TCDPageControlEditor . PrepareItem ( Index : integer ; const AnItem : TMenuItem ):
    inherited PrepareItem ( Index , AnItem )
    case Index of:
        0:;
        1:
            AnItem . Enabled := PControl . PageIndex >= 0
        2:
            AnItem . Enabled := PControl . PageIndex >= 0
        3:
            AnItem . Enabled := PControl . PageIndex < PControl . PageCount - 1
        4:
            AnItem . Enabled := PControl . PageIndex > 0
        5:
            AddMenuItemsForPages ( AnItem )

procedure TCDPageControlEditor . AddMenuItemsForPages ( ParentMenuItem : TMenuItem ):
    var
        i : integer
        NewMenuItem : TMenuItem
        TabPage : TCDTabSheet
    ParentMenuItem . Enabled := PControl . PageCount > 0
    for i := 0 to PControl . PageCount - 1 do:
        TabPage := PControl . GetPage ( i )
        NewMenuItem := TMenuItem . Create ( ParentMenuItem )
        NewMenuItem . Name := 'ShowPage' + IntToStr ( i )
        NewMenuItem . Caption := TabPage . Name + ' "' + TabPage . Caption + '"'
        NewMenuItem . OnClick := @ ShowPageMenuItemClick
        ParentMenuItem . Add ( NewMenuItem )

function TCDPageControlEditor . PControl : TCDPageControl:
    if Component is TCDPageControl then:
        Result := TCDPageControl ( Component )
    else if Component is TCDTabSheet then:
        Result := TCDPageControl ( TCDTabSheet ( Component ) . Parent )

end.
