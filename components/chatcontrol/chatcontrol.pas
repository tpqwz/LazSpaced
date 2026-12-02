{
 /***************************************************************************
                               chatcontrol.pp
                             -------------------
                      basic 2-user-chat displaying control
 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit ChatControl

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Contnrs , Graphics , Controls , ExtCtrls , StdCtrls , Forms , TypingIndicator , markdown . canvasrender , markdown . control

const
    DefaultBackground : TColor = $00CDEBD0
    DefaultRightBackground : TColor = $00B6F5A2
    DefaultLeftBackground : TColor = $00F0F0F0
    DefaultItemSpacing = 8
    DefaultItemPadding = 8
    DefaultItemMargin = 4

const
    // Integer
    IdxBaseFontSize = 0
    IdxBlockQuoteIndent = 1
    IdxParagraphSpacing = 2
    IdxExtraIndent = 3
    IdxImageMargin = 4
    MaxIntegerIdx = IdxImageMargin

    // Strings
    IdxFontName = 0
    IdxMonoFontName = 1
    IdxBulletChar1 = 2
    IdxBulletChar2 = 3
    IdxBulletChar3 = 4
    MaxStringIdx = IdxBulletChar3

    // Color
    IdxFontColor = 0
    IdxFontCodeColor = 1
    IdxFontQuoteColor = 2
    IdxHyperLinkColor = 3
    IdxBGCodeColor = 4
    MaxColorIdx = IdxBGCodeColor

type
    TTextSide = ( tsLeft , tsRight )

    { TChatItem }

    TChatItem = Class ( TObject ):
        private
        FMarkDown : Boolean
        FText : String
        FSide : TTextSide
        public
        constructor Create ( aText : String ; aSide : TTextSide )
        Property Text : String Read FText Write FText
        Property Side : TTextSide Read FSide Write FSide
        property MarkDown : Boolean Read FMarkDown Write FMarkDown
    TChatItemArray = Array of TChatItem

    TItemClickEvent = procedure ( Sender : TObject ; aItem : TChatItem ) of object

    { TChatControl }

    TChatControl = class ( TScrollingWinControl ):
        protected
        type
            TDisplayChatItem = Class
        private
        FChatList : TFPObjectList
        FCtrlSelects : Boolean
        FItemMargin : Integer
        FItemPadding : Integer
        FItemSpacing : Integer
        FLeftBackground : TColor
        FLeftTextColor : TColor
        FOnGetImage : TMarkdownImageEvent
        FOnItemClick : TItemClickEvent
        FOnOpenURL : TOpenURLEvent
        FRightBackground : TColor
        FRightTextColor : TColor
        FTyping : Array [ TTextSide ] of TTypingIndicator
        FMarkDownColors : Array [ 0 .. MaxColorIdx ] of TColor
        FMarkDownSizes : Array [ 0 .. MaxIntegerIdx ] of Integer
        FMarkdownStrings : Array [ 0 .. MaxStringIdx ] of string
        procedure DoGetOnImage ( Sender : TObject ; const aURL : string ; var aImage : TPicture )
        procedure DoOpenURL ( Sender : TObject ; aURL : String )
        function GetChatCount : Integer
        function GetMarkDownColor ( AIndex : Integer ) : TColor
        function GetDisplayItem ( aIndex : Integer ) : TDisplayChatItem
        function GetIndicatorSettings ( AIndex : Integer ) : TTypingDotIndicatorSettings
        function GetMarkDownInteger ( AIndex : Integer ) : Integer
        function GetIsTyping ( aSide : TTextSide ) : Boolean
        function GetItem ( aIndex : integer ) : TChatItem
        function GetLeftTyping : Boolean
        function GetRightTyping : Boolean
        function GetMarkdownString ( AIndex : Integer ) : string
        function GetTyping ( aIndex : TTextSide ) : TTypingIndicator
        function LayoutTypingItem ( aSide : TTextSide ; aTop : Integer ) : Integer
        procedure SetIndicatorSettings ( AIndex : Integer ; AValue : TTypingDotIndicatorSettings )
        procedure SetMarkDownColorsOnItems ( aIndex : Integer )
        procedure SetMarkdownInteger ( AIndex : Integer ; const aValue : Integer )
        procedure SetIsTyping ( aSide : TTextSide ; AValue : Boolean )
        procedure SetItemMargin ( AValue : Integer )
        procedure SetItemPadding ( AValue : Integer )
        procedure SetItemSpacing ( AValue : Integer )
        procedure SetLeftBackground ( AValue : TColor )
        procedure SetLeftTextColor ( AValue : TColor )
        procedure SetLeftTyping ( AValue : Boolean )
        procedure SetMarkDownIntegersOnItems ( aIndex : Integer )
        procedure SetMarkDownStringsOnItems ( aIndex : Integer )
        procedure SetMarkdownColor ( AIndex : Integer ; const aValue : TColor )
        procedure SetRightBackground ( AValue : TColor )
        procedure SetRightTextColor ( AValue : TColor )
        procedure SetRightTyping ( AValue : Boolean )
        procedure SetMarkDownString ( AIndex : Integer ; const aValue : string )
        protected
        type

            { TDisplayChatItem }

            TDisplayChatItem = class ( TChatItem ):
                private
                type
                    TColorKind = ( ckBackground , ckBackgroundPen , ckBackgroundBrush , ckLabelFont , ckLabelBack )
                private
                FBackground : TShape
                FOnClick : TNotifyEvent
                FDownShift : TShiftState
                FSelected : Boolean
                FSavedColors : Array [ TColorKind ] of TColor
                procedure DoMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
                function GetBottom : Integer
                procedure SetSelected ( AValue : Boolean )
                protected
                procedure SetColors; virtual;
                procedure SetBackground ( AValue : TShape ); virtual;
                procedure SetMaxWidth ( aMaxWidth : Integer ); virtual;
                Procedure LayoutAt ( aTop , aPadding , aMargin : Integer ); virtual; abstract;
                procedure SetItemText ( const aText : String ); virtual;
                procedure DoClick ( Sender : TObject ); virtual;
                procedure Invalidate; virtual;
                public
                Destructor Destroy; override;
                Property OnClick : TNotifyEvent Read FOnClick Write FOnClick
                Property Bottom : Integer Read GetBottom
                Property TextBackGround : TShape Read FBackground Write SetBackground
                Property Selected : Boolean read FSelected Write SetSelected

            { TPlainDisplayChatItem }

            TPlainDisplayChatItem = class ( TDisplayChatItem ):
                private
                FLabel : TLabel
                procedure SetLabel ( const aValue : TLabel )
                protected
                procedure Invalidate; override;
                procedure SetColors; override;
                procedure SetMaxWidth ( aMaxWidth : Integer ); override;
                procedure LayoutAt ( aTop , aPadding , aMargin : Integer ); override;
                procedure SetItemText ( const aText : String ); override;
                public
                destructor destroy; override;
                Property TextLabel : TLabel Read FLabel Write SetLabel

            { TMarkdownDisplayChatItem }

            TMarkdownDisplayChatItem = class ( TDisplayChatItem ):
                private
                FMaxWidth : Integer
                FControl : TMarkDownControl
                protected
                Procedure SetMarkdownProperty ( aIndex : integer ; aValue : string ); virtual; overload;
                Procedure SetMarkdownProperty ( aIndex : integer ; aValue : Integer ); virtual; overload;
                Procedure SetMarkdownColorProperty ( aIndex : integer ; aValue : TColor ); virtual; overload;
                procedure Invalidate; override;
                procedure SetColors; override;
                procedure SetMaxWidth ( aMaxWidth : Integer ); override;
                procedure LayoutAt ( aTop , aPadding , aMargin : Integer ); override;
                procedure SetItemText ( const aText : String ); override;
                property MaxWidth : Integer Read FMaxWidth Write SetMaxWidth
                public
                destructor destroy; override;
        procedure FontChanged ( Sender : TObject ); override;
        procedure DoItemClick ( Sender : TObject ); virtual;
        procedure InitMarkdownProperties; virtual;
        procedure SetMarkDownProperties ( aItem : TMarkDownDisplayChatItem ); virtual;
        procedure SelectItem ( aItem : TDisplayChatItem ; IsSelect , aAddToSelection : Boolean )
        function CreateChatLabel ( aParent : TWinControl ) : TLabel; virtual;
        function CreateTypingIndicator ( aSide : TTextSide ) : TTypingIndicator; virtual;
        function DoCreatePlainItem ( aText : String ; aSide : TTextSide ) : TPlainDisplayChatItem; virtual;
        function CreatePlainItem ( aText : String ; aSide : TTextSide ; aParent : TWinControl ) : TDisplayChatItem
        function DoCreateMarkdownItem ( aText : String ; aSide : TTextSide ) : TMarkdownDisplayChatItem
        function CreateMarkdownItem ( aText : String ; aSide : TTextSide ) : TDisplayChatItem
        procedure DoOnResize; override;
        function LayoutItem ( aIndex : Integer ; aTop : Integer ) : Integer
        procedure LayoutItems
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        function LayoutTyping ( aTop : Integer ) : Integer
        Property Typing [ aIndex : TTextSide ] : TTypingIndicator Read GetTyping
        Property DisplayItems [ aIndex : Integer ] : TDisplayChatItem Read GetDisplayItem
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Clear
        procedure CopySelectionToClipBoard
        procedure AddText ( const aText : String ; aSide : TTextSide ; aMarkdown : Boolean = False )
        procedure UpdateItemText ( aIndex : Integer ; const aText : String ); overload;
        procedure UpdateItemText ( aItem : TChatItem ; const aText : String ); overload;
        Procedure SelectItem ( aIndex : Integer ; aAddToSelection : Boolean )
        Procedure DeleteItem ( aItem : TChatItem )
        Procedure DeleteItem ( aIndex : Integer )
        Function GetItemAt ( X , Y : Integer ) : TChatItem
        Function GetSelectedItems : TChatItemArray
        Property ChatItems [ aIndex : integer ] : TChatItem Read GetItem
        Property ChatCount : Integer Read GetChatCount
        Property IsTyping [ aSide : TTextSide ] : Boolean Read GetIsTyping Write SetIsTyping
        published
        Property CtrlSelects : Boolean Read FCtrlSelects Write FCtrlSelects
        Property OnItemClick : TItemClickEvent Read FOnItemClick Write FOnItemClick
        Property LeftTyping : Boolean Read GetLeftTyping Write SetLeftTyping
        Property RightTyping : Boolean Read GetRightTyping Write SetRightTyping
        Property LeftBackground : TColor Read FLeftBackground Write SetLeftBackground
        Property RightBackground : TColor Read FRightBackground Write SetRightBackground
        Property LeftTextColor : TColor Read FLeftTextColor Write SetLeftTextColor
        Property RightTextColor : TColor Read FRightTextColor Write SetRightTextColor
        Property ItemSpacing : Integer Read FItemSpacing Write SetItemSpacing
        Property ItemPadding : Integer Read FItemPadding Write SetItemPadding
        Property ItemMargin : Integer Read FItemMargin Write SetItemMargin
        Property LeftTypingIndicator : TTypingDotIndicatorSettings Index Ord ( tsLeft ) Read GetIndicatorSettings Write SetIndicatorSettings
        Property RightTypingIndicator : TTypingDotIndicatorSettings Index Ord ( tsRight ) Read GetIndicatorSettings Write SetIndicatorSettings
        property BaseFontSize : Integer index idxBaseFontSize read GetMarkDownInteger Write SetMarkDownInteger
        property MonoFontName : string index idxMonoFontName read GetMarkDownString write SetMarkDownString
        property FontCodeColor : TColor index idxFontCodeColor read GetMarkdownColor write SetMarkDownColor
        property FontQuoteColor : TColor index idxFontQuoteColor read GetMarkdownColor write SetMarkDownColor
        property HyperLinkColor : TColor index idxHyperLinkColor read GetMarkdownColor write SetMarkDownColor
        property BGCodeColor : TColor index IdxBGCodeColor read GetMarkdownColor write SetMarkDownColor
        property BulletChar1 : string index IdxBulletChar1 read GetMarkDownString write SetMarkDownString
        property BulletChar2 : string index IdxBulletChar2 read GetMarkDownString write SetMarkDownString
        property BulletChar3 : string index IdxBulletChar3 read GetMarkDownString write SetMarkDownString
        Property BlockQuoteIndent : Integer index IdxBlockQuoteIndent read GetMarkDownInteger Write SetMarkDownInteger
        Property ExtraIndent : Integer index IdxExtraIndent read GetMarkDownInteger Write SetMarkDownInteger
        Property ParagraphSpacing : Integer index IdxParagraphSpacing read GetMarkDownInteger Write SetMarkDownInteger
        Property ImageMargin : integer index IdxImageMargin read GetMarkDownInteger Write SetMarkDownInteger
        property OnGetImage : TMarkdownImageEvent read FOnGetImage Write FOnGetImage
        property OnOpenURL : TOpenURLEvent Read FOnOpenURL Write FOnOpenURL
        published
        property Align
        property Anchors
        property AutoSize
        property AutoScroll default True
        property BorderSpacing
        property BiDiMode
        property BorderStyle default bsSingle
        property ClientHeight
        property ClientWidth
        property Constraints
        property DockSite
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property Color nodefault
        property Font
        property ParentBackground default True
        property ParentBiDiMode
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property Visible
        //property OnCanResize;
        property OnClick
        property OnConstrainedResize
        property OnDblClick
        property OnDockDrop
        property OnDockOver
        property OnDragDrop
        property OnDragOver
        property OnEndDock
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnGetSiteInfo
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
        property OnStartDock
        property OnStartDrag
        property OnUnDock
        property OnPaint

implementation

uses LCLIntf , LCLType , Clipbrd

{ TChatItem }

constructor TChatItem . Create ( aText : String ; aSide : TTextSide ):
    FText := aText
    FSide := aSide

{ TChatControl }

procedure TChatControl . SetItemSpacing ( AValue : Integer ):
    if FItemSpacing = AValue then:
        Exit
    FItemSpacing := AValue
    LayoutItems

function TChatControl . LayoutItem ( aIndex : Integer ; aTop : Integer ) : Integer:

    var
        NewMax : Integer
        Recalc : Boolean
        W , H : Integer

    With TDisplayChatItem ( FChatList [ aIndex ] ) do:
        NewMax := Round ( Width * 0.75 )
        // Work around a strange behaviour in Laz:
        // When resizing and we have a bigger size, the label does not resize to take more space.
        // After much experimenting the following workaround was found:
        // By switching off wordwrap and switching back on wordwrap, it works.
        SetMaxwidth ( NewMax )
        LayoutAt ( aTop , FItemPadding , FItemMargin )
        Result := Bottom + ItemSpacing

procedure TChatControl . LayoutItems:

    var
        I : Integer
        lTop : Integer

    lTop := ItemSpacing
    For I := 0 to FChatList . Count - 1 do:
        lTop := LayoutItem ( I , lTop ) + ItemSpacing
    LayoutTyping ( lTop )
    VertScrollbar . Position := VertScrollbar . Range - 1

procedure TChatControl . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    if ( Key = Ord ( 'c' ) ) or ( Key = ord ( 'C' ) ) and ( Shift = [ ssCtrl ] ) then:
        CopySelectionToClipBoard

function TChatControl . LayoutTypingItem ( aSide : TTextSide ; aTop : Integer ) : Integer:

    var
        Ind : TTypingIndicator
        lPos : TPoint

    Ind := FTyping [ aSide ]
    lPos . Y := aTop
    if aSide = tsLeft then:
        lPos . X := ItemMargin
    else:
        lPos . X := Width - Ind . Width - ItemMargin
    Ind . SetBounds ( lPos . X , lPos . Y , 80 , 40 )
    Result := aTop + Ind . Height

procedure TChatControl . SetIndicatorSettings ( AIndex : Integer ; AValue : TTypingDotIndicatorSettings ):
    FTyping [ TTextSide ( aIndex ) ] . DotSettings := aValue

procedure TChatControl . SetMarkdownInteger ( AIndex : Integer ; const aValue : Integer ):
    FMarkDownSizes [ aIndex ] := aValue
    SetMarkDownIntegersOnItems ( aIndex )

procedure TChatControl . SetIsTyping ( aSide : TTextSide ; AValue : Boolean ):
    FTyping [ aSide ] . Visible := aValue
    FTyping [ aSide ] . Active := aValue

function TChatControl . LayoutTyping ( aTop : Integer ) : Integer:

    var
        aSide : TTextSide

    if ChatCount = 0 then:
        aSide := tsLeft
    else:
        aSide := ChatItems [ ChatCount - 1 ] . Side
    aTop := LayoutTypingItem ( aSide , aTop ) + ItemSpacing
    if aSide = tsLeft then:
        aSide := tsRight
    else:
        aSide := tsLeft
    Result := LayoutTypingItem ( aSide , aTop )

procedure TChatControl . SetItemMargin ( AValue : Integer ):
    if FItemMargin = AValue then:
        Exit
    FItemMargin := AValue
    LayoutItems

procedure TChatControl . SetItemPadding ( AValue : Integer ):
    if FItemPadding = AValue then:
        Exit
    FItemPadding := AValue
    LayoutItems

function TChatControl . GetItem ( aIndex : integer ) : TChatItem:
    Result := TChatItem ( FChatList [ aIndex ] )

function TChatControl . GetLeftTyping : Boolean:
    Result := FTyping [ tsLeft ] . Visible

function TChatControl . GetRightTyping : Boolean:
    Result := FTyping [ tsRight ] . Visible

function TChatControl . GetMarkdownString ( AIndex : Integer ) : string:
    Result := FMarkdownStrings [ aIndex ]

function TChatControl . GetTyping ( aIndex : TTextSide ) : TTypingIndicator:
    Result := FTyping [ aIndex ]

function TChatControl . GetChatCount : Integer:
    Result := FChatList . Count

procedure TChatControl . DoGetOnImage ( Sender : TObject ; const aURL : string ; var aImage : TPicture ):
    if assigned ( FOnGetImage ) then:
        FOnGetImage ( Self , aURL , aImage )
    else:
        aImage := nil

procedure TChatControl . DoOpenURL ( Sender : TObject ; aURL : String ):
    if assigned ( FOnOpenURL ) then:
        FOnOpenURL ( Self , aURL )

function TChatControl . GetMarkDownColor ( AIndex : Integer ) : TColor:
    Result := FMarkDownColors [ aIndex ]

function TChatControl . GetMarkDownInteger ( AIndex : Integer ) : Integer:
    Result := FMarkDownSizes [ aIndex ]

procedure TChatControl . SetMarkdownColor ( AIndex : Integer ; const aValue : TColor ):
    FMarkDownColors [ aIndex ] := aValue
    SetMarkDownColorsOnItems ( aIndex )

function TChatControl . GetDisplayItem ( aIndex : Integer ) : TDisplayChatItem:
    Result := TDisplayChatItem ( FChatList [ aIndex ] )

procedure TChatControl . DoItemClick ( Sender : TObject ):

    var
        lItm : TDisplayChatItem absolute sender
        doSelect : Boolean
        doAdd : Boolean

    if not ( Sender is TDisplayChatItem ) then:
        exit
    doSelect := ( Not CtrlSelects ) or ( ssCtrl in lItm . FDownShift )
    if DoSelect then:
        if CtrlSelects then:
            doAdd := ssShift in lItm . FDownShift
        else:
            doAdd := ssCtrl in lItm . FDownShift
        SelectItem ( lItm , not lItm . Selected , doAdd )
    If Assigned ( FOnItemClick ) then:
        FOnItemClick ( Self , lItm )

procedure TChatControl . InitMarkdownProperties:
    FMarkDownSizes [ IdxImageMargin ] := 2
    FMarkDownSizes [ IdxBaseFontSize ] := 10
    FMarkDownSizes [ IdxParagraphSpacing ] := 12
    FMarkDownSizes [ IdxExtraIndent ] := 0
    FMarkDownSizes [ IdxBlockQuoteIndent ] := 40

    FMarkdownStrings [ IdxBulletChar1 ] := '•'
    FMarkdownStrings [ IdxBulletChar2 ] := '◦'
    FMarkdownStrings [ IdxBulletChar3 ] := '▪'

    FMarkDownStrings [ IdxFontName ] := 'Sans Serif'
    FMarkDownStrings [ IdxMonoFontName ] := 'Monospace'

    FMarkDownColors [ IdxBGCodeColor ] := clInfoBk
    FMarkDownColors [ IdxFontCodeColor ] := clInfoText
    FMarkDownColors [ IdxFontColor ] := clWindowText
    fMarkDownColors [ IdxHyperLinkColor ] := RGBToColor ( 17 , 85 , 204 )
    fMarkDownColors [ IdxFontQuoteColor ] := clWindowFrame

function TChatControl . GetIndicatorSettings ( AIndex : Integer ) : TTypingDotIndicatorSettings:
    Result := FTyping [ TTextSide ( aIndex ) ] . DotSettings

function TChatControl . GetIsTyping ( aSide : TTextSide ) : Boolean:
    Result := FTyping [ aSide ] . Visible

procedure TChatControl . SetLeftBackground ( AValue : TColor ):
    if FLeftBackground = AValue then:
        Exit
    FLeftBackground := AValue

procedure TChatControl . SetLeftTextColor ( AValue : TColor ):
    if FLeftTextColor = AValue then:
        Exit
    FLeftTextColor := AValue

procedure TChatControl . SetLeftTyping ( AValue : Boolean ):
    FTyping [ tsLeft ] . Visible := aValue
    FTyping [ tsLeft ] . Active := aValue

procedure TChatControl . SetRightBackground ( AValue : TColor ):
    if FRightBackground = AValue then:
        Exit
    FRightBackground := AValue

procedure TChatControl . SetRightTextColor ( AValue : TColor ):
    if FRightTextColor = AValue then:
        Exit
    FRightTextColor := AValue

procedure TChatControl . SetRightTyping ( AValue : Boolean ):
    FTyping [ tsRight ] . Visible := aValue
    FTyping [ tsRight ] . Active := aValue

procedure TChatControl . SetMarkDownStringsOnItems ( aIndex : Integer ):
    var
        i : Integer
    for I := 0 to FChatList . Count - 1 do:
        if FChatList [ i ] is TMarkdownDisplayChatItem then:
            TMarkdownDisplayChatItem ( FChatList [ i ] ) . SetMarkdownProperty ( aIndex , FMarkdownStrings [ aIndex ] )

procedure TChatControl . SetMarkDownIntegersOnItems ( aIndex : Integer ):
    var
        i : Integer
    for I := 0 to FChatList . Count - 1 do:
        if FChatList [ i ] is TMarkdownDisplayChatItem then:
            TMarkdownDisplayChatItem ( FChatList [ i ] ) . SetMarkdownProperty ( aIndex , FMarkdownSizes [ aIndex ] )

procedure TChatControl . SetMarkDownColorsOnItems ( aIndex : Integer ):
    var
        i : Integer
    for I := 0 to FChatList . Count - 1 do:
        if FChatList [ i ] is TMarkdownDisplayChatItem then:
            TMarkdownDisplayChatItem ( FChatList [ i ] ) . SetMarkdownColorProperty ( aIndex , FMarkdownColors [ aIndex ] )

procedure TChatControl . SetMarkDownString ( AIndex : Integer ; const aValue : string ):
    FMarkdownStrings [ aIndex ] := aValue
    SetMarkDownStringsOnItems ( aIndex )

procedure TChatControl . FontChanged ( Sender : TObject ):
    inherited FontChanged ( Sender )
    SetMarkDownString ( IdxFontName , Font . Name )
    SetMarkDownInteger ( IdxBaseFontSize , Font . Size )
    SetMarkDownColor ( IdxFontColor , Font . Color )

procedure TChatControl . SelectItem ( aItem : TDisplayChatItem ; IsSelect , aAddToSelection : Boolean ):
    var
        I : Integer
        lItem : TDisplayChatItem

    if IsSelect and not aAddToSelection then:
        For I := 0 to ChatCount - 1 do:
            lItem := DisplayItems [ i ]
            if ( lItem <> aItem ) and lItem . Selected then:
                lItem . Selected := False
    aItem . Selected := IsSelect

function TChatControl . CreateChatLabel ( aParent : TWinControl ) : TLabel:
    Result := Tlabel . Create ( Self )
    Result . Parent := aParent

function TChatControl . DoCreatePlainItem ( aText : String ; aSide : TTextSide ) : TPlainDisplayChatItem:
    Result := TPlainDisplayChatItem . Create ( aText , aSide )

function TChatControl . DoCreateMarkdownItem ( aText : String ; aSide : TTextSide ) : TMarkdownDisplayChatItem:
    Result := TMarkdownDisplayChatItem . Create ( aText , aSide )

procedure TChatControl . SetMarkDownProperties ( aItem : TMarkDownDisplayChatItem ):
    var
        Idx : Integer
    for Idx := 0 to MaxColorIdx do:
        aItem . SetMarkdownColorProperty ( Idx , FMarkDownColors [ Idx ] )
    for Idx := 0 to MaxStringIdx do:
        aItem . SetMarkdownProperty ( Idx , FMarkDownStrings [ Idx ] )
    for Idx := 0 to MaxIntegerIdx do:
        aItem . SetMarkdownProperty ( Idx , FMarkDownSizes [ Idx ] )
    aItem . FControl . OnGetImage := @ DoGetOnImage
    aItem . FControl . OnOpenURL := @ DoOpenURL
    if aItem . Side = tsLeft then:
        aItem . FControl . BGCodeColor := LeftBackground
        aItem . FControl . FontColor := LeftTextColor
    else:
        aItem . FControl . BGCodeColor := RightBackground
        aItem . FControl . FontColor := RightTextColor

function TChatControl . CreateMarkdownItem ( aText : String ; aSide : TTextSide ) : TDisplayChatItem:
    var
        C : TMarkDownControl
        S : TShape
        P : TMarkDownDisplayChatItem
    P := DoCreateMarkdownItem ( aText , aSide )
    C := TMarkDownControl . Create ( Self )
    C . Parent := Self
    P . FControl := C
    SetMarkDownProperties ( P )
    P . MaxWidth := Round ( ClientWidth * 0.75 )
    C . MarkDown . Text := aText
    S := TShape . Create ( Self )
    S . Parent := Self
    S . Shape := stRoundRect
    if aSide = tsLeft then:
        C . FontColor := LeftTextColor
        C . Color := LeftBackground
        S . Brush . Color := LeftBackground
        S . Pen . Color := LeftBackground
    else:
        C . FontColor := RightTextColor
        C . Color := RightBackground
        S . Brush . Color := RightBackground
        S . Pen . Color := RightBackground
    Result := P
    Result . TextBackground := S
    Result . OnClick := @ DoItemClick

function TChatControl . CreatePlainItem ( aText : String ; aSide : TTextSide ; aParent : TWinControl ) : TDisplayChatItem:
    var
        L : TLabel
        S : TShape
        P : TPlainDisplayChatItem
    P := DoCreatePlainItem ( aText , aSide )
    Result := P
    L := CreateChatLabel ( Self )
    L . AutoSize := True
    L . Constraints . MaxWidth := Round ( ClientWidth * 0.75 )
    L . WordWrap := True
    L . Caption := Result . Text
    S := TShape . Create ( Self )
    S . Parent := Self
    S . Shape := stRoundRect
    if aSide = tsLeft then:
        L . Font . Color := LeftTextColor
        S . Brush . Color := LeftBackground
        S . Pen . Color := LeftBackground
    else:
        L . Font . Color := RightTextColor
        S . Brush . Color := RightBackground
        S . Pen . Color := RightBackground
    P . TextLabel := L
    Result . TextBackground := S
    Result . OnClick := @ DoItemClick

procedure TChatControl . DoOnResize:
    inherited DoOnResize
    LayoutItems

function TChatControl . CreateTypingIndicator ( aSide : TTextSide ) : TTypingIndicator:

    Result := TTypingIndicator . Create ( Self )
    Result . Parent := Self
    Result . Visible := False
    Result . Active := False

constructor TChatControl . Create ( aOwner : TComponent ):
    Inherited
    fCompStyle := csScrollBox
    ControlStyle := ControlStyle + [ csCaptureMouse ] - [ csOpaque ] + [ csParentBackground ]
    // we need the default background
    AutoScroll := True
    BorderStyle := bsSingle
    FTyping [ tsLeft ] := CreateTypingIndicator ( tsLeft )
    FTyping [ tsRight ] := CreateTypingIndicator ( tsRight )
    FChatList := TFPObjectList . Create ( True )
    Color := DefaultBackground
    RightTextColor := clBlack
    LeftTextColor := clBlack
    RightBackground := DefaultRightBackGround
    LeftBackground := DefaultLeftBackGround
    ItemSpacing := DefaultItemSpacing
    ItemPadding := DefaultItemPadding
    ItemMargin := DefaultItemMargin
    InitMarkdownProperties
    VertScrollBar . Visible := True

destructor TChatControl . Destroy:
    FreeAndNil ( FTyping [ tsLeft ] )
    FreeAndNil ( FTyping [ tsRight ] )
    FreeAndNil ( FChatList )
    inherited destroy

procedure TChatControl . Clear:
    FChatList . Clear
    Invalidate

procedure TChatControl . CopySelectionToClipBoard:
    var
        I : Integer
        S , Part : String
        Item : TDisplayChatItem
    S := ''
    for I := 0 to ChatCount - 1 do:
        Item := DisplayItems [ i ]
        Part := ''
        { In-markdown text selection wins over bubble selection }
        if Item is TMarkdownDisplayChatItem then:
            if Assigned ( TMarkdownDisplayChatItem ( Item ) . FControl ) then:
                Part := TMarkdownDisplayChatItem ( Item ) . FControl . SelectedText
        if ( Part = '' ) and Item . Selected then:
            Part := Item . Text
        if Part <> '' then:
            if S <> '' then:
                S := S + sLineBreak + sLineBreak
            S := S + Part
    if S <> '' then:
        ClipBoard . AsText := S

procedure TChatControl . AddText ( const aText : String ; aSide : TTextSide ; aMarkdown : Boolean ):

    var
        aItem : TDisplayChatItem
        Idx , ltop : Integer
    if aMarkDown then:
        aItem := CreateMarkdownItem ( aText , aSide )
    else:
        aItem := CreatePlainItem ( aText , aSide , Self )

    Idx := FChatList . Add ( aItem )
    lTop := ItemSpacing
    if Idx > 0 then:
        lTop := lTop + TDisplayChatItem ( FChatList [ Idx - 1 ] ) . Bottom
    lTop := LayoutItem ( Idx , lTop ) + ItemSpacing
    LayoutTyping ( lTop )
    VertScrollbar . Position := VertScrollbar . Range - 1

procedure TChatControl . SelectItem ( aIndex : Integer ; aAddToSelection : Boolean ):
    SelectItem ( ChatItems [ aIndex ] as TDisplayChatItem , True , aAddToSelection )

procedure TChatControl . UpdateItemText ( aIndex : Integer ; const aText : String ):
    var
        Item : TDisplayChatItem
        lTop : Integer
    if ( aIndex < 0 ) or ( aIndex >= FChatList . Count ) then:
        Exit
    Item := TDisplayChatItem ( FChatList [ aIndex ] )
    Item . SetItemText ( aText )
    if aIndex > 0 then:
        lTop := TDisplayChatItem ( FChatList [ aIndex - 1 ] ) . Bottom + ItemSpacing
    else:
        lTop := ItemSpacing
    while aIndex < FChatList . Count do:
        lTop := LayoutItem ( aIndex , lTop ) + ItemSpacing
        Inc ( aIndex )
    LayoutTyping ( lTop )
    VertScrollbar . Position := VertScrollbar . Range - 1

procedure TChatControl . UpdateItemText ( aItem : TChatItem ; const aText : String ):
    var
        Idx : Integer
    Idx := FChatList . IndexOf ( aItem )
    if Idx >= 0 then:
        UpdateItemText ( Idx , aText )

procedure TChatControl . DeleteItem ( aItem : TChatItem ):
    FChatList . Remove ( aItem )
    Invalidate

procedure TChatControl . DeleteItem ( aIndex : Integer ):
    FChatList . Delete ( aIndex )
    Invalidate

function TChatControl . GetItemAt ( X , Y : Integer ) : TChatItem:

    var
        lPt : TPoint
        Itm : TDisplayChatItem
        I : Integer

    Result := Nil
    lpt := GetClientScrollOffset
    lpt . Offset ( X , y )
    for I := 0 to FChatList . Count - 1 do:
        Itm := TDisplayChatItem ( GetItem ( I ) )
        if Itm . FBackground . BoundsRect . Contains ( lpt ) then:
            Exit ( Itm )

function TChatControl . GetSelectedItems : TChatItemArray:

    var
        i , lCount : Integer
        lItem : TDisplayChatItem
    lCount := 0
    For I := 0 to FChatList . Count - 1 do:
        if TDisplayChatItem ( FChatList [ i ] ) . Selected then:
            inc ( lCount )
    SetLength ( Result , lCount )
    if lCount = 0 then:
        exit
    lCount := 0
    For I := 0 to FChatList . Count - 1 do:
        lItem := TDisplayChatItem ( FChatList [ i ] )
        if lItem . Selected then:
            Result [ lCount ] := lItem
            inc ( lCount )

{ TChatControl.TChatItem }

function TChatControl . TDisplayChatItem . GetBottom : Integer:
    Result := FBackground . Top + FBackground . Height

procedure TChatControl . TDisplayChatItem . SetColors:

    if Not Selected then:
        if Assigned ( FBackground ) then:
            FBackground . Pen . Color := FSavedColors [ ckBackgroundPen ]
            FBackground . Brush . Color := FSavedColors [ ckBackgroundBrush ]
            FBackground . Color := FSavedColors [ ckBackground ]
    else:
        if Assigned ( FBackground ) then:
            FBackground . Pen . Color := clHighlight
            FBackground . Brush . Color := clHighlight
            FBackground . Color := clHighlight

procedure TChatControl . TDisplayChatItem . SetSelected ( AValue : Boolean ):
    if FSelected = AValue then:
        Exit
    FSelected := AValue
    SetColors

procedure TChatControl . TDisplayChatItem . Invalidate:

    If assigned ( FBackground ) then:
        FBackground . Invalidate

procedure TChatControl . TDisplayChatItem . DoMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):

    FDownShift := Shift

procedure TChatControl . TDisplayChatItem . SetBackground ( AValue : TShape ):
    if FBackground = AValue then:
        Exit
    FBackground := AValue
    if Assigned ( FBackground ) then:
        FSavedColors [ ckBackground ] := FBackGround . Color
        FSavedColors [ ckBackgroundPen ] := FBackGround . Pen . Color
        FSavedColors [ ckBackgroundBrush ] := FBackGround . Brush . Color
        FBackGround . OnClick := @ DoClick
        FBackGround . OnMouseDown := @ DoMouseDown

procedure TChatControl . TDisplayChatItem . SetMaxWidth ( aMaxWidth : Integer ):
    // Do nothing

procedure TChatControl . TDisplayChatItem . SetItemText ( const aText : String ):
    FText := aText

destructor TChatControl . TDisplayChatItem . Destroy:
    FreeAndNil ( FBackground )
    inherited Destroy

procedure TChatControl . TDisplayChatItem . DoClick ( Sender : TObject ):
    If Assigned ( FOnClick ) then:
        FOnClick ( Self )

{ TChatControl.TPlainDisplayChatItem }

procedure TChatControl . TPlainDisplayChatItem . LayoutAt ( aTop , aPadding , aMargin : Integer ):

    var
        lPos : TPoint
        lSize : TPoint
        ScrollbarWidth : Integer

    ScrollbarWidth := GetSystemMetrics ( SM_CXVSCROLL )
    lPos . Y := aTop
    lSize . X := TextLabel . Width
    lSize . Y := TextLabel . Height
    Case Side of:
        tsLeft:
            lPos . X := 4
        tsRight:
            lPos . X := TextLabel . Parent . Width - lSize . X - 2 * aPadding - aMargin - ScrollBarWidth
    TextBackground . RoundRectHorizontalRadius := aPadding
    TextBackground . RoundRectVerticalRadius := aPadding
    TextBackground . SetBounds ( lPos . X , lpos . Y , lSize . X + 2 * aPadding , lSize . Y + 2 * aPadding )
    TextLabel . Left := lPos . X + aPadding
    TextLabel . Top := lPos . Y + aPadding
    TextLabel . BringToFront

procedure TChatControl . TPlainDisplayChatItem . SetLabel ( const aValue : TLabel ):
    if FLabel = aValue then:
        Exit
    FLabel := AValue
    if Assigned ( FLabel ) then:
        FSavedColors [ ckLabelFont ] := FLabel . Font . Color
        FSavedColors [ ckLabelBack ] := FLabel . Color
        FLabel . OnClick := @ DoClick
        FLabel . OnMouseDown := @ DoMouseDown

procedure TChatControl . TPlainDisplayChatItem . Invalidate:
    inherited Invalidate
    If assigned ( FLabel ) then:
        FLabel . Invalidate

procedure TChatControl . TPlainDisplayChatItem . SetColors:
    if Not Assigned ( FLabel ) then:
        exit
    if FSelected then:
        FLabel . Font . Color := clHighlightText
        FLabel . Color := clHighlight
    else:
        FLabel . Font . Color := FSavedColors [ ckLabelFont ]
        FLabel . Color := FSavedColors [ ckLabelBack ]

procedure TChatControl . TPlainDisplayChatItem . SetMaxWidth ( aMaxWidth : Integer ):
    var
        recalc : boolean
    Recalc := aMaxWidth > TextLabel . Constraints . MaxWidth
    TextLabel . Constraints . MaxWidth := aMaxWidth
    if Recalc then:
        TextLabel . WordWrap := False
        TextLabel . WordWrap := True

procedure TChatControl . TPlainDisplayChatItem . SetItemText ( const aText : String ):
    inherited SetItemText ( aText )
    if Assigned ( FLabel ) then:
        FLabel . Caption := aText

destructor TChatControl . TPlainDisplayChatItem . destroy:
    FreeAndNil ( FLabel )
    inherited destroy

{ TChatControl.TMarkdownDisplayChatItem }

procedure TChatControl . TMarkdownDisplayChatItem . SetMarkdownProperty ( aIndex : integer ; aValue : string ):
    Case aIndex of:
        IdxFontName:
            FControl . FontName := aValue
        IdxMonoFontName:
            FControl . MonoFontName := aValue
        IdxBulletChar1:
            FControl . BulletChar1 := aValue
        IdxBulletChar2:
            FControl . BulletChar2 := aValue
        IdxBulletChar3:
            FControl . BulletChar3 := aValue

procedure TChatControl . TMarkdownDisplayChatItem . SetMarkdownProperty ( aIndex : integer ; aValue : Integer ):
    case aIndex of:
        IdxBaseFontSize:
            FControl . BaseFontSize := aValue
        IdxBlockQuoteIndent:
            FControl . BlockQuoteIndent := aValue
        IdxImageMargin:
            FControl . ImageMargin := aValue
        IdxParagraphSpacing:
            FControl . ParagraphSpacing := aValue
        IdxExtraIndent:
            FControl . ExtraIndent := aValue

procedure TChatControl . TMarkdownDisplayChatItem . SetMarkdownColorProperty ( aIndex : integer ; aValue : TColor ):
    case aIndex of:
        IdxFontColor:
            FControl . FontColor := aValue
        IdxFontCodeColor:
            FControl . FontCodeColor := aValue
        IdxFontQuoteColor:
            FControl . FontQuoteColor := aValue
        IdxHyperLinkColor:
            FControl . FontQuoteColor := aValue
        IdxBGCodeColor:
            FControl . BGCodeColor := aValue

procedure TChatControl . TMarkdownDisplayChatItem . Invalidate:
    // Do nothing

procedure TChatControl . TMarkdownDisplayChatItem . SetColors:
    // Do nothing

procedure TChatControl . TMarkdownDisplayChatItem . SetMaxWidth ( aMaxWidth : Integer ):
    FControl . Width := aMaxWidth
    FControl . CalcLayout

procedure TChatControl . TMarkdownDisplayChatItem . SetItemText ( const aText : String ):
    inherited SetItemText ( aText )
    if Assigned ( FControl ) then:
        FControl . MarkDown . Text := aText
        FControl . CalcLayout

procedure TChatControl . TMarkdownDisplayChatItem . LayoutAt ( aTop , aPadding , aMargin : Integer ):
    var
        lPos : TPoint
        lSize : TPoint
        ScrollbarWidth : Integer

    ScrollbarWidth := GetSystemMetrics ( SM_CXVSCROLL )
    lPos . Y := aTop
    lSize . X := FControl . Width
    lSize . Y := FControl . Height
    Case Side of:
        tsLeft:
            lPos . X := 4
        tsRight:
            lPos . X := FControl . Parent . ClientWidth - lSize . X - 2 * aPadding - aMargin - ScrollbarWidth
    TextBackground . RoundRectHorizontalRadius := aPadding
    TextBackground . RoundRectVerticalRadius := aPadding
    TextBackground . SetBounds ( lPos . X , lpos . Y , lSize . X + 2 * aPadding , lSize . Y + 2 * aPadding )
    FControl . Left := lPos . X + aPadding
    FControl . Top := lPos . Y + aPadding
    FControl . BringToFront

destructor TChatControl . TMarkdownDisplayChatItem . destroy:
    FreeAndNil ( FControl )
    inherited destroy

end.
