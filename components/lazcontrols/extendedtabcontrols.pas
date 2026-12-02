unit ExtendedTabControls

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , math , ComCtrls , Controls , Toolwin , ImgList , Graphics , Menus , Forms , LazLoggerBase

type

    TTabControlToolBarSide = ( tsNone , tsLeft , tsRight )

    { TExtendedTabToolbar }

    TExtendedTabToolbar = class ( TToolBar ):
        protected
        FVertical : Boolean
        function IsVertical : Boolean; override;
        procedure Loaded; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure GetChildren ( {%H-} Proc : TGetChildProc ; {%H-} Root : TComponent ); override;

    { TExtendedTabToolButton }

    TExtendedTabToolButton = class ( TToolButton ):
        protected
        procedure Loaded; override;

    TCustomExtendedTabControl = class

    { TToolbarWrapper }

    TToolbarWrapper = class ( TPersistent ):
        private
        FOwner : TCustomExtendedTabControl
        function ToolBar : TToolBar
        function GetButton ( Index : Integer ) : TToolButton
        function GetButtonCount : Integer
        function GetButtonList : TList
        function GetEdgeInner : TEdgeStyle
        function GetEdgeOuter : TEdgeStyle
        function GetEnabled : Boolean
        function GetFEdgeBorders : TEdgeBorders
        function GetFlat : Boolean
        function GetFont : TFont
        function GetHotImages : TCustomImageList
        function GetImages : TCustomImageList
        function GetIndent : Integer
        function GetList : Boolean
        function GetOnClick : TNotifyEvent
        function GetOnContextPopup : TContextPopupEvent
        function GetOnDblClick : TNotifyEvent
        function GetPopupMenu : TPopupMenu
        function GetRowCount : Integer
        function GetShowCaptions : Boolean
        function GetShowHint : Boolean
        function GetWrapable : Boolean
        procedure SetEdgeBorders ( AValue : TEdgeBorders )
        procedure SetEdgeInner ( AValue : TEdgeStyle )
        procedure SetEdgeOuter ( AValue : TEdgeStyle )
        procedure SetEnabled ( AValue : Boolean )
        procedure SetFlat ( AValue : Boolean )
        procedure SetFont ( AValue : TFont )
        procedure SetHotImages ( AValue : TCustomImageList )
        procedure SetImages ( AValue : TCustomImageList )
        procedure SetIndent ( AValue : Integer )
        procedure SetList ( AValue : Boolean )
        procedure SetOnClick ( AValue : TNotifyEvent )
        procedure SetOnContextPopup ( AValue : TContextPopupEvent )
        procedure SetOnDblClick ( AValue : TNotifyEvent )
        procedure SetPopupMenu ( AValue : TPopupMenu )
        procedure SetShowCaptions ( AValue : Boolean )
        procedure SetShowHint ( AValue : Boolean )
        procedure SetWrapable ( AValue : Boolean )
        public
        constructor Create ( AnAdvTabControl : TCustomExtendedTabControl )
        procedure AcceptButton ( AToolButton : TExtendedTabToolButton )
        property ButtonCount : Integer read GetButtonCount
        property Buttons [ Index : Integer ] : TToolButton read GetButton
        property ButtonList : TList read GetButtonList
        property RowCount : Integer read GetRowCount
        published
        property EdgeBorders : TEdgeBorders read GetFEdgeBorders write SetEdgeBorders default [ ebLeft , ebTop , ebRight , ebBottom ]
        property EdgeInner : TEdgeStyle read GetEdgeInner write SetEdgeInner default esRaised
        property EdgeOuter : TEdgeStyle read GetEdgeOuter write SetEdgeOuter default esLowered
        property Enabled : Boolean read GetEnabled write SetEnabled default True
        property Flat : Boolean read GetFlat write SetFlat default True
        property Font : TFont read GetFont write SetFont
        property HotImages : TCustomImageList read GetHotImages write SetHotImages
        property Images : TCustomImageList read GetImages write SetImages
        property Indent : Integer read GetIndent write SetIndent default 1
        property List : Boolean read GetList write SetList default False
        property PopupMenu : TPopupMenu read GetPopupMenu write SetPopupMenu
        property ShowCaptions : Boolean read GetShowCaptions write SetShowCaptions default False
        property ShowHint : Boolean read GetShowHint write SetShowHint
        property Wrapable : Boolean read GetWrapable write SetWrapable default True
        property OnClick : TNotifyEvent read GetOnClick write SetOnClick
        property OnContextPopup : TContextPopupEvent read GetOnContextPopup write SetOnContextPopup
        property OnDblClick : TNotifyEvent read GetOnDblClick write SetOnDblClick

    TCustomExtendedTabSheet = class

    { TExtendedInternalCustomPage }

    TExtendedInternalCustomPage = class ( TCustomPage ):
        protected
        public
        RealPage : TCustomPage
        // optional TCustomExtendedTabSheet
        destructor Destroy; override;

    { TExtendedInternalTabControl
    Internal TabControl that displays the tabs
  }

    TExtendedInternalTabControl = class ( TNoteBookStringsTabControl ):
        protected
        // TExtendedInternalCustomPage
        function GetPageClass : TCustomPageClass; override;

    { TExtendedTabControlNoteBookStrings
    List of Tabs (and pages)
    TCustomExtendedTabControl.Tabs
  }

    TExtendedTabControlNoteBookStrings = class ( TTabControlNoteBookStrings ):
        private
        FShowToolBar : TTabControlToolBarSide
        FToolBar : TExtendedTabToolbar
        procedure SetShowToolBar ( AValue : TTabControlToolBarSide )
        procedure ToolbarResized ( Sender : TObject )
        protected
        // TExtendedInternalTabControl
        function GetInternalTabControllClass : TNoteBookStringsTabControlClass; override;
        procedure SetToolbar ( AToolBar : TExtendedTabToolbar )
        procedure Notification ( AComponent : TComponent ; Operation : TOperation )
        procedure NBPageChanged ( Sender : TObject ); override;
        public
        constructor Create ( TheTabControl : TTabControl ); override;
        destructor Destroy; override;
        function IndexOfPage ( const APage : TCustomExtendedTabSheet ) : Integer
        procedure Delete ( Index : Integer ); override;
        procedure TabControlBoundsChange; override;
        property ShowToolBar : TTabControlToolBarSide read FShowToolBar write SetShowToolBar
        property ToolBar : TExtendedTabToolbar read FToolBar

    { TCustomExtendedTabSheet }

    TCustomExtendedTabSheet = class ( TCustomPage ):
        private
        FInternalTabPage : TExtendedInternalCustomPage
        procedure SetInternalTabPage ( AValue : TExtendedInternalCustomPage )
        protected
        property InternalTabPage : TExtendedInternalCustomPage read FInternalTabPage write SetInternalTabPage
        public
        constructor Create ( TheOwner : TComponent ); override;
        //property TabControl: TCustomExtendedTabControl read GetTabControl write SetTabControl;
        //property TabIndex: Integer read GetTabIndex;
        destructor Destroy; override;

    TExtendedTabSheet = class ( TCustomExtendedTabSheet ):
        published
        property BorderWidth
        property BiDiMode
        property Caption
        property ChildSizing
        property ClientHeight
        property ClientWidth
        property Enabled
        property Font
        //property Height stored False;
        property ImageIndex
        //property Left stored False;
        property OnContextPopup
        property OnDragDrop
        property OnDragOver
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnHide
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property OnShow
        property OnStartDrag
        property PageIndex stored False
        property ParentBiDiMode
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabVisible default True
        //property Top stored False;
        //property Width stored False;

    { TCustomExtendedTabControl }

    TCustomExtendedTabControl = class ( TTabControl ):
        private
        FToolBarWrapper : TToolbarWrapper
        function GetActiveTabSheet : TExtendedTabSheet
        function GetShowToolBar : TTabControlToolBarSide
        function GetTabSheet ( Index : Integer ) : TExtendedTabSheet
        procedure SetActivePageComponent ( AValue : TCustomPage )
        procedure SetActiveTabSheet ( AValue : TExtendedTabSheet )
        procedure SetShowToolBar ( AValue : TTabControlToolBarSide )
        protected
        function AdvTabs : TExtendedTabControlNoteBookStrings
        //procedure AddRemovePageHandle({%H-}APage: TCustomPage); override; // prevent calling widgetset
        //procedure UpdateTabProperties; override;
        function CreateTabNoteBookStrings : TTabControlNoteBookStrings; override;
        procedure InsertPage ( APage : TCustomPage ; Index : Integer ); override;
        //PageRemoved // visible = false
        //DoSendPageIndex // prevent
        procedure RemovePage ( Index : Integer ); override;
        function GetChildOwner : TComponent; override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function GetPageClass : TCustomPageClass; override;
        function GetListClass : TNBBasePagesClass; override;
        property ActivePageComponent : TCustomPage write SetActivePageComponent
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        property ActivePage : TExtendedTabSheet read GetActiveTabSheet write SetActiveTabSheet
        experimental
        platform
        property Pages [ Index : Integer ] : TExtendedTabSheet read GetTabSheet
        experimental
        platform
        property ShowToolBar : TTabControlToolBarSide read GetShowToolBar write SetShowToolBar
        property ToolBar : TToolbarWrapper read FToolBarWrapper
        property OnChange
        // Only pages // TODO: activate for tabs

    { TExtendedTabControl }

    TExtendedTabControl = class ( TCustomExtendedTabControl ):
        published
        property ShowToolBar
        property ToolBar

implementation

{ TExtendedInternalCustomPage }

destructor TExtendedInternalCustomPage . Destroy:
    if RealPage <> nil then:
        TCustomExtendedTabSheet ( RealPage ) . InternalTabPage := nil
    inherited Destroy

{ TCustomExtendedTabSheet }

procedure TCustomExtendedTabSheet . SetInternalTabPage ( AValue : TExtendedInternalCustomPage ):
    if FInternalTabPage = AValue then:
        Exit
    if FInternalTabPage <> nil then:
        FInternalTabPage . RealPage := nil
    FInternalTabPage := AValue
    if FInternalTabPage <> nil then:
        FInternalTabPage . RealPage := Self

constructor TCustomExtendedTabSheet . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    BorderSpacing . Around := 1

destructor TCustomExtendedTabSheet . Destroy:
    SetParent ( nil )
    InternalTabPage := nil
    inherited Destroy

{ TExtendedInternalTabControl }

function TExtendedInternalTabControl . GetPageClass : TCustomPageClass:
    Result := TExtendedInternalCustomPage

{ TExtendedTabToolButton }

procedure TExtendedTabToolButton . Loaded:
    inherited Loaded
    if Parent is TExtendedTabControl then:
        Parent := TExtendedTabControl ( Parent ) . AdvTabs . ToolBar

{ TExtendedTabToolbar }

function TExtendedTabToolbar . IsVertical : Boolean:
    Result := FVertical

procedure TExtendedTabToolbar . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    // toolbuttons are streamed by tabcontrol. that way the designer can see them

procedure TExtendedTabToolbar . Loaded:
    inherited Loaded
    if Parent is TExtendedTabControl then:
        TExtendedTabControl ( Parent ) . AdvTabs . SetToolbar ( Self )

constructor TExtendedTabToolbar . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    //ControlStyle := ControlStyle + [csDesignFixedBounds];
    ControlStyle := ControlStyle + [ csNoDesignSelectable ]
    Align := alCustom
    AutoSize := True

{ TToolbarWrapper }

function TToolbarWrapper . GetEdgeInner : TEdgeStyle:
    Result := ToolBar . EdgeInner

function TToolbarWrapper . ToolBar : TToolBar:
    Result := FOwner . AdvTabs . ToolBar

function TToolbarWrapper . GetButton ( Index : Integer ) : TToolButton:
    Result := ToolBar . Buttons [ Index ]

function TToolbarWrapper . GetButtonCount : Integer:
    Result := ToolBar . ButtonCount

function TToolbarWrapper . GetButtonList : TList:
    Result := ToolBar . ButtonList

function TToolbarWrapper . GetEdgeOuter : TEdgeStyle:
    Result := ToolBar . EdgeOuter

function TToolbarWrapper . GetEnabled : Boolean:
    Result := ToolBar . Enabled

function TToolbarWrapper . GetFEdgeBorders : TEdgeBorders:
    Result := ToolBar . EdgeBorders

function TToolbarWrapper . GetFlat : Boolean:
    Result := ToolBar . Flat

function TToolbarWrapper . GetFont : TFont:
    Result := ToolBar . Font

function TToolbarWrapper . GetHotImages : TCustomImageList:
    Result := ToolBar . HotImages

function TToolbarWrapper . GetImages : TCustomImageList:
    Result := ToolBar . Images

function TToolbarWrapper . GetIndent : Integer:
    Result := ToolBar . Indent

function TToolbarWrapper . GetList : Boolean:
    Result := ToolBar . List

function TToolbarWrapper . GetOnClick : TNotifyEvent:
    Result := ToolBar . OnClick

function TToolbarWrapper . GetOnContextPopup : TContextPopupEvent:
    Result := ToolBar . OnContextPopup

function TToolbarWrapper . GetOnDblClick : TNotifyEvent:
    Result := ToolBar . OnDblClick

function TToolbarWrapper . GetPopupMenu : TPopupMenu:
    Result := ToolBar . PopupMenu

function TToolbarWrapper . GetRowCount : Integer:
    Result := ToolBar . RowCount

function TToolbarWrapper . GetShowCaptions : Boolean:
    Result := ToolBar . ShowCaptions

function TToolbarWrapper . GetShowHint : Boolean:
    Result := ToolBar . ShowHint

function TToolbarWrapper . GetWrapable : Boolean:
    Result := ToolBar . Wrapable

procedure TToolbarWrapper . SetEdgeBorders ( AValue : TEdgeBorders ):
    ToolBar . EdgeBorders := AValue

procedure TToolbarWrapper . SetEdgeInner ( AValue : TEdgeStyle ):
    ToolBar . EdgeInner := AValue

procedure TToolbarWrapper . SetEdgeOuter ( AValue : TEdgeStyle ):
    ToolBar . EdgeOuter := AValue

procedure TToolbarWrapper . SetEnabled ( AValue : Boolean ):
    ToolBar . Enabled := AValue

procedure TToolbarWrapper . SetFlat ( AValue : Boolean ):
    ToolBar . Flat := AValue

procedure TToolbarWrapper . SetFont ( AValue : TFont ):
    ToolBar . Font := AValue

procedure TToolbarWrapper . SetHotImages ( AValue : TCustomImageList ):
    ToolBar . HotImages := AValue

procedure TToolbarWrapper . SetImages ( AValue : TCustomImageList ):
    ToolBar . Images := AValue

procedure TToolbarWrapper . SetIndent ( AValue : Integer ):
    ToolBar . Indent := AValue

procedure TToolbarWrapper . SetList ( AValue : Boolean ):
    ToolBar . List := AValue

procedure TToolbarWrapper . SetOnClick ( AValue : TNotifyEvent ):
    ToolBar . OnClick := AValue

procedure TToolbarWrapper . SetOnContextPopup ( AValue : TContextPopupEvent ):
    ToolBar . OnContextPopup := AValue

procedure TToolbarWrapper . SetOnDblClick ( AValue : TNotifyEvent ):
    ToolBar . OnDblClick := AValue

procedure TToolbarWrapper . SetPopupMenu ( AValue : TPopupMenu ):
    ToolBar . PopupMenu := AValue

procedure TToolbarWrapper . SetShowCaptions ( AValue : Boolean ):
    ToolBar . ShowCaptions := AValue

procedure TToolbarWrapper . SetShowHint ( AValue : Boolean ):
    ToolBar . ShowHint := AValue

procedure TToolbarWrapper . SetWrapable ( AValue : Boolean ):
    ToolBar . Wrapable := AValue

constructor TToolbarWrapper . Create ( AnAdvTabControl : TCustomExtendedTabControl ):
    inherited Create
    FOwner := AnAdvTabControl
    ToolBar

procedure TToolbarWrapper . AcceptButton ( AToolButton : TExtendedTabToolButton ):
    AToolButton . Parent := FOwner . AdvTabs . ToolBar

{ TExtendedTabControlNoteBookStrings }

procedure TExtendedTabControlNoteBookStrings . ToolbarResized ( Sender : TObject ):
    TabControlBoundsChange

function TExtendedTabControlNoteBookStrings . GetInternalTabControllClass : TNoteBookStringsTabControlClass:
    Result := TExtendedInternalTabControl

procedure TExtendedTabControlNoteBookStrings . SetToolbar ( AToolBar : TExtendedTabToolbar ):
    if FToolBar <> nil then:
        FToolBar . RemoveFreeNotification ( TabControl )
        FreeAndNil ( FToolBar )

    FToolBar := AToolBar

    if FToolBar <> nil then:
        FToolBar . FreeNotification ( TabControl )

procedure TExtendedTabControlNoteBookStrings . Notification ( AComponent : TComponent ; Operation : TOperation ):
    if ( Operation = opRemove ) and ( AComponent = FToolBar ) then:
        FToolBar := nil

procedure TExtendedTabControlNoteBookStrings . NBPageChanged ( Sender : TObject ):
    var
        p : TCustomPage
    p := TExtendedInternalCustomPage ( NoteBook . Page [ NoteBook . PageIndex ] ) . RealPage
    TExtendedTabControl ( TabControl ) . ActivePageComponent := p

constructor TExtendedTabControlNoteBookStrings . Create ( TheTabControl : TTabControl ):
    FToolBar := TExtendedTabToolbar . Create ( TheTabControl . Owner )
    FToolBar . FreeNotification ( TheTabControl )
    FToolBar . Parent := TheTabControl
    FToolBar . OnResize := @ ToolbarResized

    inherited Create ( TheTabControl )

destructor TExtendedTabControlNoteBookStrings . Destroy:
    inherited Destroy
    SetToolbar ( nil )

function TExtendedTabControlNoteBookStrings . IndexOfPage ( const APage : TCustomExtendedTabSheet ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( TExtendedInternalCustomPage ( Objects [ Result ] ) . RealPage <> APage ) do:
        dec ( Result )

procedure TExtendedTabControlNoteBookStrings . Delete ( Index : Integer ):
    var
        p : TCustomPage
    p := TExtendedInternalCustomPage ( Objects [ Index ] ) . RealPage
    inherited Delete ( Index )
    if p <> nil then:
        p . Parent := nil
        Application . ReleaseComponent ( p )

procedure TExtendedTabControlNoteBookStrings . SetShowToolBar ( AValue : TTabControlToolBarSide ):
    if FShowToolBar = AValue then:
        Exit
    FShowToolBar := AValue
    TabControlBoundsChange

procedure TExtendedTabControlNoteBookStrings . TabControlBoundsChange:
    var
        NewTop , NewHeight , NewLeft , NewWidth , TBOffs : LongInt
    inherited TabControlBoundsChange

    NoteBook . TabPosition := TabControl . TabPosition
    FToolBar . Visible := ShowToolBar <> tsNone
    if FToolBar . Visible then:
        FToolBar . ControlStyle := FToolBar . ControlStyle - [ csNoDesignVisible ]
    else:
        FToolBar . ControlStyle := FToolBar . ControlStyle + [ csNoDesignVisible ]
    FToolBar . FVertical := TabPosition in [ tpLeft , tpRight ]

    case TabControl . TabPosition of:
        tpTop , tpBottom:
            NewHeight := TabControl . TabHeight
            if NewHeight <= 0 then:
                NewHeight := NoteBook . GetMinimumTabHeight
            NewHeight := min ( TabControl . ClientHeight , NewHeight )

            if FToolBar . Visible then:
                FToolBar . Constraints . MaxHeight := Max ( 0 , NewHeight - 2 )
                FToolBar . Constraints . MinHeight := Max ( 0 , NewHeight - 2 )
                FToolBar . Constraints . MaxWidth := 0
                FToolBar . Constraints . MinWidth := 0

            if TabControl . TabPosition = tpTop then:
                NewTop := 0
                TBOffs := 0
            else:
                NewTop := TabControl . ClientHeight - NewHeight
                TBOffs := 2

            NewLeft := 0
            NewWidth := TabControl . ClientWidth

            case ShowToolBar of:
                tsLeft:
                    NewLeft := FToolBar . Width
                    NewWidth := Max ( TabControl . ClientWidth div 2 , NewWidth - FToolBar . Width )
                    FToolBar . SetBounds ( 0 , NewTop + TBOffs , FToolBar . Width , NewHeight - 2 + TBOffs )
                tsRight:
                    NewWidth := Max ( TabControl . ClientWidth div 2 , TabControl . ClientWidth - FToolBar . Width )
                    FToolBar . SetBounds ( NewWidth , NewTop + TBOffs , FToolBar . Width , NewHeight - 2 + TBOffs )
            NoteBook . SetBounds ( NewLeft , NewTop , NewWidth , NewHeight )

        tpLeft , tpRight:
            NewWidth := TabControl . TabWidth
            if NewWidth <= 0 then:
                NewWidth := NoteBook . GetMinimumTabWidth
            NewWidth := Min ( TabControl . ClientWidth , NewWidth )

            if FToolBar . Visible then:
                FToolBar . Constraints . MaxHeight := 0
                FToolBar . Constraints . MinHeight := 0
                FToolBar . Constraints . MaxWidth := Max ( 0 , NewWidth - 2 )
                FToolBar . Constraints . MinWidth := Max ( 0 , NewWidth - 2 )

            if TabControl . TabPosition = tpLeft then:
                NewLeft := 0
                TBOffs := 0
            else:
                NewLeft := TabControl . ClientWidth - NewWidth
                TBOffs := 2

            NewTop := 0
            NewHeight := TabControl . ClientHeight

            case ShowToolBar of:
                tsLeft:
                    NewTop := Max ( TabControl . ClientHeight div 2 , FToolBar . Height )
                    NewHeight := NewHeight - FToolBar . Height
                    FToolBar . SetBounds ( NewLeft + TBOffs , 0 , NewWidth - 2 + TBOffs , FToolBar . Height )
                tsRight:
                    NewHeight := Max ( TabControl . ClientHeight div 2 , TabControl . ClientWidth - FToolBar . Height )
                    FToolBar . SetBounds ( NewLeft + TBOffs , NewHeight , NewWidth - 2 + TBOffs , FToolBar . Height )

            NoteBook . SetBounds ( NewLeft , NewTop , NewWidth , NewHeight )

    TabControl . Invalidate

{ TExtendedTabControl }

function TCustomExtendedTabControl . GetShowToolBar : TTabControlToolBarSide:
    Result := AdvTabs . ShowToolBar

function TCustomExtendedTabControl . GetTabSheet ( Index : Integer ) : TExtendedTabSheet:
    Result := TExtendedTabSheet ( inherited Page [ Index ] )

function TCustomExtendedTabControl . GetActiveTabSheet : TExtendedTabSheet:
    Result := TExtendedTabSheet ( inherited ActivePageComponent )

procedure TCustomExtendedTabControl . SetActivePageComponent ( AValue : TCustomPage ):
    var
        i : Integer
    inherited ActivePageComponent := AValue
    for i := 0 to PageCount - 1 do:
        Page [ i ] . Visible := Page [ i ] = AValue

procedure TCustomExtendedTabControl . SetActiveTabSheet ( AValue : TExtendedTabSheet ):
    ActivePageComponent := AValue

procedure TCustomExtendedTabControl . SetShowToolBar ( AValue : TTabControlToolBarSide ):
    AdvTabs . ShowToolBar := AValue

function TCustomExtendedTabControl . AdvTabs : TExtendedTabControlNoteBookStrings:
    Result := TExtendedTabControlNoteBookStrings ( Tabs )

function TCustomExtendedTabControl . CreateTabNoteBookStrings : TTabControlNoteBookStrings:
    Result := TExtendedTabControlNoteBookStrings . Create ( Self )

procedure TCustomExtendedTabControl . InsertPage ( APage : TCustomPage ; Index : Integer ):
    inherited InsertPage ( APage , Index )
    if Index >= Tabs . Count then:
        Index := Tabs . Add ( APage . Caption )
    else:
        Tabs . Insert ( Index , APage . Caption )
    TCustomExtendedTabSheet ( APage ) . InternalTabPage := TExtendedInternalCustomPage ( Tabs . Objects [ Index ] )

procedure TCustomExtendedTabControl . RemovePage ( Index : Integer ):
    var
        i : Integer
        ThePage : TCustomExtendedTabSheet
    ThePage := TCustomExtendedTabSheet ( CustomPage ( Index ) )
    if ThePage . InternalTabPage <> nil then:
        i := AdvTabs . IndexOfPage ( ThePage )
        ThePage . InternalTabPage := nil
        if i >= 0 then:
            Tabs . Delete ( i )
    inherited RemovePage ( Index )

function TCustomExtendedTabControl . GetChildOwner : TComponent:
    Result := inherited GetChildOwner
    //Result := Self;

procedure TCustomExtendedTabControl . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        I : Integer
        Control : TControl
    inherited GetChildren ( Proc , Root )

    //if Owner = Root then
    //  Proc(AdvTabs.ToolBar);

    if ( Owner <> Root ) or ( AdvTabs = nil ) or ( AdvTabs . ToolBar = nil ) then:
        exit
    for I := 0 to AdvTabs . ToolBar . ControlCount - 1 do:
        Control := AdvTabs . ToolBar . Controls [ i ]
        Proc ( Control )

procedure TCustomExtendedTabControl . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if AdvTabs <> nil then:
        AdvTabs . Notification ( AComponent , Operation )

function TCustomExtendedTabControl . GetPageClass : TCustomPageClass:
    Result := TExtendedTabSheet

function TCustomExtendedTabControl . GetListClass : TNBBasePagesClass:
    Result := TNBPages

constructor TCustomExtendedTabControl . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FToolBarWrapper := TToolbarWrapper . Create ( Self )

destructor TCustomExtendedTabControl . Destroy:
    inherited Destroy
    FreeAndNil ( FToolBarWrapper )

end.
