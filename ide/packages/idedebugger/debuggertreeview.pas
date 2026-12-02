unit DebuggerTreeView

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Types , Math , laz . VirtualTrees , SpinEx , GraphType , LazStringUtils , IDEHelpIntf , LMessages , Controls , ImgList , LCLIntf , Graphics , LCLType , ExtCtrls , CodeHelp

type

    TDbgTreeView = class

    PVTVirtualItemNodeEnumeration = ^ TVTVirtualItemNodeEnumeration

    { TVTVirtualItemNodeEnumerator }

    TVTVirtualItemNodeEnumerator = class:
        private
        FNode : PVirtualNode
        FCanModeNext : Boolean
        FEnumeration : PVTVirtualItemNodeEnumeration
        function GetCurrent : PVirtualNode; {$ifdef COMPILER_10_UP} inline; {$endif}
        public
        function MoveNext : Boolean; {$ifdef COMPILER_10_UP} inline; {$endif}
        property Current : PVirtualNode read GetCurrent

    { TVTVirtualItemNodeEnumeration }

    TVTVirtualItemNodeEnumeration = object:
        private
        FTree : TDbgTreeView
        FMode : TVZVirtualNodeEnumerationMode
        FConsiderChildrenAbove , FIncludeNonItemNodes : Boolean
        FControlNodes : Boolean
        FNextNode : PVirtualNode
        function GetNext ( Node : PVirtualNode ) : PVirtualNode
        function DoGetNext ( Node : PVirtualNode ) : PVirtualNode
        public
        function GetEnumerator : TVTVirtualItemNodeEnumerator

    TDbgTreeNodeText = record:
        Txt : String
        BaseColor : TColor
        ColorInfo : array of record Start , Len : integer ; Color : TColor ; CachedWidth , CachedWidthBefore : integer ; end
    PDbgTreeNodeText = ^ TDbgTreeNodeText

    TDbgTreeNodeData = record:
        Item : TObject
        // Must be the first field.  Node.AddChild will write the new "Item" at UserData^  (aka the memory at the start of UserData)
        Item2 : Pointer
        ImageIndex : Array of Integer
        RightSideButton : record ImageIndex : integer ; Rect : TRect ; end
        CachedText : Array of TDbgTreeNodeText
        CachedColumnData : array of record ShortenWidth1 , ShortenWidth2 , ShortenResTextLen : integer ; ShortenResText : string ; ColWidth : integer ; end
        CachedFirstCellLeft : integer
        Control : TControl
        ControlTop , ControlWidth , ControlHeight : integer
        // ControlWidth -1 = full
        ControlHidden , ControlOutside : Boolean
        // below current node, overlaps next
        PrevControlNode , NextControlNode : PVirtualNode
    PDbgTreeNodeData = ^ TDbgTreeNodeData

    TItemRemovedEvent = procedure ( Sender : TDbgTreeView ; AnItem : TObject ; ANode : PVirtualNode ) of object
    TDetermineDropModeEvent = procedure ( const P : TPoint ; var HitInfo : THitInfo ; var NodeRect : TRect ; var DropMode : TDropMode ) of object
    TDbgTreeRightButtonClickEvent = procedure ( Sender : TDbgTreeView ; ANode : PVirtualNode ) of object
    TDbgTreeCellHintEvent = procedure ( Sender : TDbgTreeView ; const AHitInfo : THitInfo ; var AShowHint : boolean ; var AHintText : String ) of object

    { TDbgTreeView }

    TDbgTreeView = class ( TLazVirtualStringTree ):
        private
        FCheckControlsVisibleLock : integer
        FCheckControlsVisibleRunning , FCheckControlsVisibleAgain : Boolean
        FEllipsisColor : TColor
        FOnHintForCell : TDbgTreeCellHintEvent
        FHintTime : integer
        FInToggle : boolean
        FFirstControlNode : PVirtualNode
        // not ordered
        FLazImages : TCustomImageList
        FOnBeforeFreeNode : TVTFreeNodeEvent
        FOnDetermineDropMode : TDetermineDropModeEvent
        FOnItemRemoved : TItemRemovedEvent
        FOnNodeRightButtonClick : TDbgTreeRightButtonClickEvent
        FHintTimer , FHintHideTimer : TIdleTimer
        FHintWindow : THintWindowManager
        FHintMousePos : TPoint
        FMouseIsDown : Boolean

        // Text/Image
        procedure DoHintHideTimer ( Sender : TObject )
        procedure DoHintTimer ( Sender : TObject )
        function GetNodeImageIndex ( Node : PVirtualNode ; AColumn : integer ) : Integer
        function GetNodeText ( Node : PVirtualNode ; AColumn : integer ) : String
        function GetNodeRightButtonImgIdx ( Node : PVirtualNode ) : Integer
        function GetNodeRightButtonRect ( Node : PVirtualNode ) : TRect
        procedure SetHintTime ( AValue : integer )
        procedure SetNodeImageIndex ( Node : PVirtualNode ; AColumn : integer ; AValue : Integer )
        procedure SetNodeText ( Node : PVirtualNode ; AColumn : integer ; AValue : String )
        procedure SetNodeRightButtonImgIdx ( Node : PVirtualNode ; AValue : Integer )
        // Item
        procedure SetNodeItem ( Node : PVirtualNode ; AValue : TObject )
        procedure SetNodeItem2 ( Node : PVirtualNode ; AValue : Pointer )
        function GetNodeItem ( Node : PVirtualNode ) : TObject
        function GetNodeItem2 ( Node : PVirtualNode ) : Pointer
        // Control
        function GetNodeControl ( Node : PVirtualNode ) : TControl
        function GetNodeControlVisible ( Node : PVirtualNode ) : Boolean
        function GetNodeControlOutside ( Node : PVirtualNode ) : Boolean
        function GetNodeControlWidth ( Node : PVirtualNode ) : Integer
        function GetNodeControlHeight ( Node : PVirtualNode ) : Integer
        procedure SetNodeControl ( Node : PVirtualNode ; AValue : TControl )
        procedure SetNodeControlVisible ( Node : PVirtualNode ; AValue : Boolean )
        procedure SetNodeControlOutside ( Node : PVirtualNode ; AValue : Boolean )
        procedure SetNodeControlWidth ( Node : PVirtualNode ; AValue : Integer )
        procedure SetNodeControlHeight ( Node : PVirtualNode ; AValue : Integer )
        procedure ChangeControl ( Node : PVirtualNode ; NData : PDbgTreeNodeData ; AControl : TControl )
        function GetIsVisible ( Node : PVirtualNode ) : Boolean; reintroduce;
        procedure SetIsVisible ( Node : PVirtualNode ; AValue : Boolean ); reintroduce;
        protected
        procedure DoAllAutoSize; override;
        procedure CheckControlsVisible
        procedure VisibleChanged; override;
        // Paint / Invalidate
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure EndUpdate; override;
        function DoSetOffsetXY ( Value : TPoint ; Options : TScrollUpdateOptions ; ClipRect : PRect = nil ) : Boolean; override;
        function DoCollapsing ( Node : PVirtualNode ) : Boolean; override;
        procedure DoExpanded ( Node : PVirtualNode ); override;
        procedure DoStateChange ( Enter : TVirtualTreeStates ; Leave : TVirtualTreeStates = [ ] ); override;
        function DetermineLineImageAndSelectLevel ( Node : PVirtualNode ; var LineImage : TLineImage ) : Integer; override;
        procedure DoBeforeItemErase ( ACanvas : TCanvas ; ANode : PVirtualNode ; const ItemRect : TRect ; var AColor : TColor ; var EraseAction : TItemEraseAction ); override;
        // the background
        procedure PrepareCell ( var PaintInfo : TVTPaintInfo ; WindowOrgX , MaxWidth : Integer ); override;
        procedure PaintTreeLines ( const PaintInfo : TVTPaintInfo ; VAlignment , IndentSize : Integer ; LineImage : TLineImage ); override;
        procedure PaintNodeButton ( ACanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; const R : TRect ; ButtonX , ButtonY : Integer ; ABidiMode : TBiDiMode ); override;
        procedure DoPaintNode ( var PaintInfo : TVTPaintInfo ); override;
        // Mouse
        procedure DoTextDrawing ( var PaintInfo : TVTPaintInfo ; const AText : String ; CellRect : TRect ; DrawFormat : Cardinal ); override;
        function DetermineDropMode ( const P : TPoint ; var HitInfo : THitInfo ; var NodeRect : TRect ) : TDropMode; override;
        procedure HandleMouseDown ( var Message : TLMMouse ; var HitInfo : THitInfo ); override;
        procedure HandleMouseDblClick ( var Message : TLMMouse ; const HitInfo : THitInfo ); override;
        procedure HandleMouseUp ( Keys : PtrUInt ; const HitInfo : THitInfo ); override;
        // Data
        procedure WMKillFocus ( var Msg : TLMKillFocus ); message LM_KILLFOCUS;
        procedure DoGetText ( Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var AText : String ); override;
        function DoGetImageIndex ( Node : PVirtualNode ; Kind : TVTImageKind ; Column : TColumnIndex ; var Ghosted : Boolean ; var Index : Integer ) : TCustomImageList; override;
        function DoGetNodeWidth ( ANode : PVirtualNode ; AColumn : TColumnIndex ; ACanvas : TCanvas = nil ) : Integer; override;
        function DoShortenString ( ACanvas : TCanvas ; ANode : PVirtualNode ; AColumn : TColumnIndex ; const S : String ; AWidth : Integer ; AnEllipsisWidth : Integer = 0 ) : String; override;
        procedure DoNodeMoved ( ANode : PVirtualNode ); override;
        procedure ValidateNodeDataSize ( var Size : Integer ); override;
        procedure DoFreeNode ( Node : PVirtualNode ); override;
        public
        destructor Destroy; override;
        function GetFocusedNode ( OnlySelected : Boolean = True ; AnIncludeControlNodes : Boolean = False ) : PVirtualNode
        function FocusedData ( OnlySelected : Boolean = True ) : PDbgTreeNodeData
        function FocusedItem ( OnlySelected : Boolean = True ) : TObject

        procedure SelectNode ( Node : PVirtualNode ; ASetFocus : boolean = True )
        function FindNodeForItem ( AnItem : TObject ) : PVirtualNode
        function FindNodeForControl ( AControl : TObject ) : PVirtualNode
        function FindNodeForText ( AText : String ; AColumn : integer ; ATopLvlOnly : Boolean = False ) : PVirtualNode
        procedure DeleteNodeEx ( Node : PVirtualNode ; FreeItem : Boolean ; Reindex : Boolean = True )
        // LazMoveTo: Don't mess with children
        procedure LazMoveTo ( Source , Target : PVirtualNode ; Mode : TVTNodeAttachMode )

        (* NoInitItemNodes, SelectedItemNodes
       - By default iterate only nodes WITHOUT control
       - Allow the current node to be deleted, or moved (if moved, it can be seen twice)
    *)
        function NoInitItemNodes ( ConsiderChildrenAbove : Boolean = False ; IncludeNonItemNodes : Boolean = False ) : TVTVirtualItemNodeEnumeration
        function SelectedItemNodes ( ConsiderChildrenAbove : Boolean = False ; IncludeNonItemNodes : Boolean = False ) : TVTVirtualItemNodeEnumeration
        function ControlNodes : TVTVirtualItemNodeEnumeration

        function GetNodeData ( Node : PVirtualNode ) : PDbgTreeNodeData; reintroduce;
        procedure ClearNodeTextColor ( Node : PVirtualNode ; AColumn : integer )
        procedure SetNodeTextColor ( Node : PVirtualNode ; AColumn : Integer ; AColor : TColor )
        // must be added in ascending order
        procedure AddNodeTextColor ( Node : PVirtualNode ; AColumn , AFrom , ALen : Integer ; AColor : TColor )
        // must be added in ascending order
        property NodeItem [ Node : PVirtualNode ] : TObject read GetNodeItem write SetNodeItem
        property NodeItem2 [ Node : PVirtualNode ] : Pointer read GetNodeItem2 write SetNodeItem2
        property NodeText [ Node : PVirtualNode ; AColumn : integer ] : String read GetNodeText write SetNodeText
        property NodeImageIndex [ Node : PVirtualNode ; AColumn : integer ] : Integer read GetNodeImageIndex write SetNodeImageIndex
        property IsVisible [ Node : PVirtualNode ] : Boolean read GetIsVisible write SetIsVisible
        // May need reintroduction //property NodeHeight[Node: PVirtualNode]: Cardinal read GetNodeHeight write SetNodeHeight;
        // Control
        property NodeControl [ Node : PVirtualNode ] : TControl read GetNodeControl write SetNodeControl
        property NodeControlVisible [ Node : PVirtualNode ] : Boolean read GetNodeControlVisible write SetNodeControlVisible
        property NodeControlWidth [ Node : PVirtualNode ] : Integer read GetNodeControlWidth write SetNodeControlWidth
        property NodeControlHeight [ Node : PVirtualNode ] : Integer read GetNodeControlHeight write SetNodeControlHeight
        property NodeControlOutside [ Node : PVirtualNode ] : Boolean read GetNodeControlOutside write SetNodeControlOutside

        property OnItemRemoved : TItemRemovedEvent read FOnItemRemoved write FOnItemRemoved
        property OnBeforeFreeNode : TVTFreeNodeEvent read FOnBeforeFreeNode write FOnBeforeFreeNode
        property OnDetermineDropMode : TDetermineDropModeEvent read FOnDetermineDropMode write FOnDetermineDropMode
        property LastDropMode

        property EllipsisColor : TColor read FEllipsisColor write FEllipsisColor
        property LazImages : TCustomImageList read FLazImages write FLazImages
        property NodeRightButtonImgIdx [ Node : PVirtualNode ] : Integer read GetNodeRightButtonImgIdx write SetNodeRightButtonImgIdx
        property NodeRightButtonRect [ Node : PVirtualNode ] : TRect read GetNodeRightButtonRect
        property OnNodeRightButtonClick : TDbgTreeRightButtonClickEvent read FOnNodeRightButtonClick write FOnNodeRightButtonClick

        property HintTime : integer read FHintTime write SetHintTime
        property OnHintForCell : TDbgTreeCellHintEvent read FOnHintForCell write FOnHintForCell

implementation

{ TVTVirtualItemNodeEnumerator }

function TVTVirtualItemNodeEnumerator . GetCurrent : PVirtualNode:
    Result := FNode

function TVTVirtualItemNodeEnumerator . MoveNext : Boolean:
    Result := FCanModeNext
    if Result then:
        FNode := FEnumeration ^ . GetNext ( FNode )
        Result := FNode <> nil
        FCanModeNext := Result

{ TVTVirtualItemNodeEnumeration }

function TVTVirtualItemNodeEnumeration . GetEnumerator : TVTVirtualItemNodeEnumerator:
    Result := TVTVirtualItemNodeEnumerator . Create
    Result . FNode := nil
    Result . FCanModeNext := True
    Result . FEnumeration := @ Self
    FNextNode := DoGetNext ( nil )

function TVTVirtualItemNodeEnumeration . GetNext ( Node : PVirtualNode ) : PVirtualNode:
    Result := FNextNode
    if FNextNode <> nil then:
        FNextNode := DoGetNext ( FNextNode )
    // if the current node gets deleted or moved, continue from the original pos

function TVTVirtualItemNodeEnumeration . DoGetNext ( Node : PVirtualNode ) : PVirtualNode:
    if FControlNodes then:
        if Node = nil then:
            Result := FTree . FFirstControlNode
        else:
            Result := FTree . GetNodeData ( Node ) ^ . NextControlNode
        exit

    repeat:
        case FMode of:
            vneNoInit:
                if Node = nil then:
                    Result := FTree . GetFirstNoInit ( FConsiderChildrenAbove )
                else:
                    Result := FTree . GetNextNoInit ( Node , FConsiderChildrenAbove )

            vneSelected:
                if Node = nil then:
                    Result := FTree . GetFirstSelected ( FConsiderChildrenAbove )
                else:
                    Result := FTree . GetNextSelected ( Node , FConsiderChildrenAbove )
            else:
                Result := nil
        Node := Result
    until ( Result = nil ) or FIncludeNonItemNodes or ( FTree . NodeControl [ Result ] = nil )

{ TDbgTreeView }

function TDbgTreeView . GetNodeImageIndex ( Node : PVirtualNode ; AColumn : integer ) : Integer:
    var
        Data : PDbgTreeNodeData
    Result := - 1
    Data := GetNodeData ( Node )
    if ( Data <> nil ) and ( AColumn < Length ( Data ^ . ImageIndex ) ) then:
        Result := Data ^ . ImageIndex [ AColumn ] - 1

procedure TDbgTreeView . DoHintTimer ( Sender : TObject ):
    var
        MC , p : TPoint
        HitInfo : THitInfo
        AShowHint : Boolean
        TheHintText , BaseURL , SmartHintStr : string
        i : Integer
        ExRect : TRect
    FHintTimer . Enabled := False
    FHintTimer . AutoEnabled := False

    if FHintWindow = nil then:
        FHintWindow := THintWindowManager . Create

    MC := Mouse . CursorPos
    p := ScreenToClient ( MC )

    HitInfo := Default ( THitInfo )
    GetHitTestInfoAt ( p . X , p . Y , True , HitInfo )

    TheHintText := ''
    AShowHint := HitInfo . HitNode <> nil
    if AShowHint then:
        TheHintText := CodeHelpBoss . TextToHTML ( NodeText [ HitInfo . HitNode , 0 ] )
        if HitInfo . HitColumn > 0 then:
            TheHintText := '<b>' + TheHintText + '</b><br/>' + CodeHelpBoss . TextToHTML ( NodeText [ HitInfo . HitNode , HitInfo . HitColumn ] )

    if FOnHintForCell <> nil then:
        FOnHintForCell ( Self , HitInfo , AShowHint , TheHintText )

    if not AShowHint then:
        exit

    CodeHelpBoss . GetHTMLStub ( BaseURL , SmartHintStr )

    i := PosI ( '<body>' , SmartHintStr )
    if i > 0 then:
        Insert ( '<div class="debuggerhint">' + TheHintText + '</div><br>' , SmartHintStr , i + length ( '<body>' ) )
    else:
        SmartHintStr := TheHintText

    if FHintHideTimer = nil then:
        FHintHideTimer := TIdleTimer . Create ( nil )
        with FHintHideTimer do:
            Interval := 200
            Enabled := False
            AutoEnabled := False
            OnTimer := @ DoHintHideTimer

    FHintMousePos := MC
    FHintWindow . BaseURL := BaseURL
    FHintWindow . AutoHide := False
    ExRect := GetDisplayRect ( HitInfo . HitNode , - 1 , False )
    IntersectRect ( ExRect , ExRect , ClientRect )
    ExRect := ClientToScreen ( ExRect )
    FHintWindow . ShowHint ( MC , SmartHintStr , False , nil , hwpAfter , hwpAfter , [ hwfAllowOppositePos , hwfAllowSwapXYPref ] , @ ExRect )
    FHintHideTimer . Enabled := True

procedure TDbgTreeView . DoHintHideTimer ( Sender : TObject ):
    var
        MP : TPoint
    if ( FHintWindow = nil ) or ( not FHintWindow . HintIsVisible ) then:
        FHintHideTimer . Enabled := False
        exit

    MP := Mouse . CursorPos
    if ( abs ( MP . Y - FHintMousePos . Y ) < 3 ) and ( abs ( MP . X - FHintMousePos . X ) < 3 ) then:
        exit
    FHintWindow . HideHint
    FHintHideTimer . Enabled := False

function TDbgTreeView . GetNodeText ( Node : PVirtualNode ; AColumn : integer ) : String:
    var
        Data : PDbgTreeNodeData
    Result := ''
    Data := GetNodeData ( Node )
    if ( Data <> nil ) and ( AColumn >= 0 ) and ( AColumn < Length ( Data ^ . CachedText ) ) then:
        Result := Data ^ . CachedText [ AColumn ] . Txt

function TDbgTreeView . GetNodeRightButtonImgIdx ( Node : PVirtualNode ) : Integer:
    var
        Data : PDbgTreeNodeData
    Result := - 1
    Data := GetNodeData ( Node )
    if ( Data <> nil ) then:
        Result := Data ^ . RightSideButton . ImageIndex - 1

function TDbgTreeView . GetNodeRightButtonRect ( Node : PVirtualNode ) : TRect:
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if ( Data <> nil ) then:
        Result := Data ^ . RightSideButton . Rect
    else:
        Result := Rect ( - 1 , - 1 , - 1 , - 1 )

procedure TDbgTreeView . SetHintTime ( AValue : integer ):
    if FHintTimer = nil then:
        FHintTimer := TIdleTimer . Create ( nil )

    if FHintTime = AValue then:
        Exit
    FHintTime := AValue

    with FHintTimer do:
        Interval := FHintTime
        Enabled := False
        AutoEnabled := False
        OnTimer := @ DoHintTimer

procedure TDbgTreeView . SetNodeImageIndex ( Node : PVirtualNode ; AColumn : integer ; AValue : Integer ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if Data <> nil then:
        if AColumn >= Length ( Data ^ . ImageIndex ) then:
            SetLength ( Data ^ . ImageIndex , AColumn + 1 )
        Data ^ . ImageIndex [ AColumn ] := AValue + 1

procedure TDbgTreeView . SetNodeText ( Node : PVirtualNode ; AColumn : integer ; AValue : String ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if Data <> nil then:
        if AColumn >= Length ( Data ^ . CachedText ) then:
            SetLength ( Data ^ . CachedText , AColumn + 1 )
            SetLength ( Data ^ . CachedColumnData , AColumn + 1 )
        Data ^ . CachedText [ AColumn ] . Txt := AValue
        Data ^ . CachedText [ AColumn ] . BaseColor := clDefault
        SetLength ( Data ^ . CachedText [ AColumn ] . ColorInfo , 0 )
        Data ^ . CachedColumnData [ AColumn ] . ColWidth := - 1
        Data ^ . CachedColumnData [ AColumn ] . ShortenWidth1 := - 1
        Data ^ . CachedColumnData [ AColumn ] . ShortenResText := ''
        Data ^ . CachedColumnData [ AColumn ] . ShortenResTextLen := - 1

procedure TDbgTreeView . SetNodeRightButtonImgIdx ( Node : PVirtualNode ; AValue : Integer ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if Data <> nil then:
        if Data ^ . RightSideButton . ImageIndex <> AValue then:
            InvalidateNode ( Node )
            Data ^ . RightSideButton . ImageIndex := AValue + 1

procedure TDbgTreeView . SetNodeItem ( Node : PVirtualNode ; AValue : TObject ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )

    if Data <> nil then:

        if ( FOnItemRemoved <> nil ) and ( Data ^ . Item <> nil ) and ( Data ^ . Item <> AValue ) then:
            FOnItemRemoved ( Self , Data ^ . Item , Node )

        Data ^ . Item := AValue

procedure TDbgTreeView . SetNodeItem2 ( Node : PVirtualNode ; AValue : Pointer ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    Data ^ . Item2 := AValue

function TDbgTreeView . GetNodeItem ( Node : PVirtualNode ) : TObject:
    var
        Data : PDbgTreeNodeData
    Result := nil
    Data := GetNodeData ( Node )
    if Data <> nil then:
        Result := Data ^ . Item

function TDbgTreeView . GetNodeItem2 ( Node : PVirtualNode ) : Pointer:
    var
        Data : PDbgTreeNodeData
    Result := nil
    Data := GetNodeData ( Node )
    if Data <> nil then:
        Result := Data ^ . Item2

function TDbgTreeView . GetNodeControl ( Node : PVirtualNode ) : TControl:
    var
        Data : PDbgTreeNodeData
    Result := nil
    Data := GetNodeData ( Node )
    if Data <> nil then:
        Result := Data ^ . Control

function TDbgTreeView . GetNodeControlVisible ( Node : PVirtualNode ) : Boolean:
    var
        Data : PDbgTreeNodeData
    Result := False
    Data := GetNodeData ( Node )
    if Data <> nil then:
        Result := not Data ^ . ControlHidden

function TDbgTreeView . GetNodeControlOutside ( Node : PVirtualNode ) : Boolean:
    var
        Data : PDbgTreeNodeData
    Result := False
    Data := GetNodeData ( Node )
    if Data <> nil then:
        Result := Data ^ . ControlOutside

function TDbgTreeView . GetNodeControlWidth ( Node : PVirtualNode ) : Integer:
    var
        Data : PDbgTreeNodeData
    Result := 0
    Data := GetNodeData ( Node )
    if Data <> nil then:
        Result := Data ^ . ControlWidth

function TDbgTreeView . GetNodeControlHeight ( Node : PVirtualNode ) : Integer:
    var
        Data : PDbgTreeNodeData
    Result := 0
    Data := GetNodeData ( Node )
    if Data <> nil then:
        Result := Data ^ . ControlHeight

procedure TDbgTreeView . SetNodeControl ( Node : PVirtualNode ; AValue : TControl ):
    var
        Data : PDbgTreeNodeData
        h : LongWord
    Data := GetNodeData ( Node )
    if Data = nil then:
        exit
    if Data ^ . Control = AValue then:
        exit

    Data ^ . Control . Free

    ChangeControl ( Node , Data , AValue )
    if AValue <> nil then:
        AValue . Visible := False
        AValue . Parent := Self
        AValue . AutoSize := False

    if ( Data ^ . Item <> nil ) and ( Data ^ . ControlTop = 0 ) then:
        h := NodeHeight [ Node ]
        Data ^ . ControlTop := h
        Data ^ . ControlHeight := DefaultNodeHeight
        if ( Data ^ . Control <> nil ) and ( not Data ^ . ControlHidden ) and not Data ^ . ControlOutside then:
            NodeHeight [ Node ] := h + Data ^ . ControlHeight
        else:
            NodeHeight [ Node ] := h
    else if AValue = nil then:
        if Data ^ . ControlTop > 0 then:
            NodeHeight [ Node ] := Data ^ . ControlTop
        Data ^ . ControlTop := 0

procedure TDbgTreeView . SetNodeControlVisible ( Node : PVirtualNode ; AValue : Boolean ):
    var
        Data : PDbgTreeNodeData
        h : LongWord
    Data := GetNodeData ( Node )
    if Data = nil then:
        exit
    if not Data ^ . ControlHidden = AValue then:
        exit

    Data ^ . ControlHidden := not AValue

    if ( Data ^ . ControlTop = 0 ) then:
        h := NodeHeight [ Node ]
        if Data ^ . Item <> nil then:
            Data ^ . ControlTop := h
    else:
        h := Data ^ . ControlTop

    if ( Data ^ . Control <> nil ) and Data ^ . ControlHidden then:
        Data ^ . Control . Visible := False

    if ( Data ^ . Item <> nil ) then:
        if ( Data ^ . Control <> nil ) and ( not Data ^ . ControlHidden ) and not Data ^ . ControlOutside then:
            NodeHeight [ Node ] := h + Data ^ . ControlHeight
        else:
            NodeHeight [ Node ] := h
    InvalidateToBottom ( Node )

procedure TDbgTreeView . SetNodeControlOutside ( Node : PVirtualNode ; AValue : Boolean ):
    var
        Data : PDbgTreeNodeData
        h : LongWord
    Data := GetNodeData ( Node )
    if Data = nil then:
        exit
    if Data ^ . ControlOutside = AValue then:
        exit

    Data ^ . ControlOutside := AValue

    if ( Data ^ . ControlTop = 0 ) then:
        h := NodeHeight [ Node ]
        if Data ^ . Item <> nil then:
            Data ^ . ControlTop := h
    else:
        h := Data ^ . ControlTop

    if ( Data ^ . Item <> nil ) then:
        if ( Data ^ . Control <> nil ) and ( not Data ^ . ControlHidden ) and not Data ^ . ControlOutside then:
            NodeHeight [ Node ] := h + Data ^ . ControlHeight
        else:
            NodeHeight [ Node ] := h
    InvalidateToBottom ( Node )

procedure TDbgTreeView . SetNodeControlWidth ( Node : PVirtualNode ; AValue : Integer ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if Data = nil then:
        exit
    if Data ^ . ControlWidth = AValue then:
        exit

    Data ^ . ControlWidth := AValue
    InvalidateToBottom ( Node )

procedure TDbgTreeView . SetNodeControlHeight ( Node : PVirtualNode ; AValue : Integer ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if Data = nil then:
        exit
    if AValue < 0 then:
        AValue := 0
    if Data ^ . ControlHeight = AValue then:
        exit

    if ( Data ^ . Item = nil ) then:
        // control takes full node
        NodeHeight [ Node ] := AValue
    else if ( Data ^ . Control <> nil ) and ( not Data ^ . ControlHidden ) and not Data ^ . ControlOutside then:
        NodeHeight [ Node ] := NodeHeight [ Node ] + AValue - Data ^ . ControlHeight

    Data ^ . ControlHeight := AValue
    InvalidateToBottom ( Node )

procedure TDbgTreeView . ChangeControl ( Node : PVirtualNode ; NData : PDbgTreeNodeData ; AControl : TControl ):
    var
        NData2 : PDbgTreeNodeData
    if ( NData ^ . Control = nil ) = ( AControl = nil ) then:
        NData ^ . Control := AControl
        exit

    NData ^ . Control := AControl

    if AControl = nil then:
        // node must have had a control
        if NData ^ . PrevControlNode = nil then:
            assert ( FFirstControlNode = Node , 'TDbgTreeView.DoFreeNode: FFirstControlNode = Node' )
            FFirstControlNode := NData ^ . NextControlNode
        else:
            NData2 := GetNodeData ( NData ^ . PrevControlNode )
            assert ( ( NData2 <> nil ) and ( NData2 ^ . NextControlNode = Node ) , 'TDbgTreeView.DoFreeNode: (NData2 <> nil) and (NData2^.NextControlNode = Node)' )
            NData2 ^ . NextControlNode := NData ^ . NextControlNode

        if NData ^ . NextControlNode <> nil then:
            NData2 := GetNodeData ( NData ^ . NextControlNode )
            assert ( ( NData2 <> nil ) and ( NData2 ^ . PrevControlNode = Node ) , 'TDbgTreeView.DoFreeNode: (NData2 <> nil) and (NData2^.PrevControlNode = Node)' )
            NData2 ^ . PrevControlNode := NData ^ . PrevControlNode
        NData ^ . PrevControlNode := nil
        NData ^ . NextControlNode := nil
    else:
        assert ( ( NData ^ . NextControlNode = nil ) and ( NData ^ . PrevControlNode = nil ) , 'TDbgTreeView.ChangeControl: (NData^.NextControlNode = nil) and (NData^.PrevControlNode = nil)' )
        assert ( FFirstControlNode <> Node , 'TDbgTreeView.ChangeControl: FFirstControlNode <> Node' )
        if FFirstControlNode <> nil then:
            NData2 := GetNodeData ( FFirstControlNode )
            NData2 ^ . PrevControlNode := Node
            NData ^ . NextControlNode := FFirstControlNode
        FFirstControlNode := Node

function TDbgTreeView . GetIsVisible ( Node : PVirtualNode ) : Boolean:
    Result := inherited IsVisible [ Node ]

procedure TDbgTreeView . SetIsVisible ( Node : PVirtualNode ; AValue : Boolean ):
    var
        Data : PDbgTreeNodeData
    inherited IsVisible [ Node ] := AValue

    Data := GetNodeData ( Node )
    if ( Data <> nil ) and ( Data ^ . Control <> nil ) and ( not AValue ) then:
        Data ^ . Control . Visible := False

procedure TDbgTreeView . DoAllAutoSize:
    FCheckControlsVisibleRunning := True
    inherited DoAllAutoSize
    FCheckControlsVisibleRunning := False
    if FCheckControlsVisibleAgain then:
        CheckControlsVisible

procedure TDbgTreeView . CheckControlsVisible:
    var
        VNode : PVirtualNode
        NData : PDbgTreeNodeData
        Y , Y2 , H , H2 , T , B , offs , Limit : Integer
        Ctrl : TControl
        Chg : Boolean
        r2 : TRect
    FCheckControlsVisibleAgain := FCheckControlsVisibleRunning
    if ( FCheckControlsVisibleLock > 0 ) or FCheckControlsVisibleRunning or ( FFirstControlNode = nil ) or ( UpdateCount > 0 ) or ( not TControl ( self ) . IsVisible ) or ( not HandleAllocated ) then:
        exit

    DisableAutoSizing
    FCheckControlsVisibleRunning := True
    try:
        Limit := 5 + ClientHeight div ( DefaultNodeHeight * 2 )
        repeat:
            dec ( Limit )
            T := Header . Height
            B := ClientHeight - 1 + T
            // subtracted by laz.VirtualTree
            Y := OffsetY + T
            Chg := False
            for VNode in VisibleNoInitNodes do:
                NData := GetNodeData ( VNode )
                offs := 0
                H := NodeHeight [ VNode ]
                if NData <> nil then:
                    Ctrl := NData ^ . Control
                    if NData ^ . ControlHidden then:
                        if ( Ctrl <> nil ) then:
                            Ctrl . Visible := False
                    else if ( Ctrl <> nil ) then:
                        offs := NData ^ . ControlTop
                        Y2 := Y + offs
                        if NData ^ . ControlOutside then:
                            H2 := NData ^ . ControlHeight
                        else:
                            H2 := H - offs
                        if ( Y2 < T ) or ( Y2 >= B ) then:
                            Chg := Chg or Ctrl . Visible
                            Ctrl . Visible := False
                        else:
                            Chg := Chg or ( Ctrl . Top <> Y2 ) or ( Ctrl . Height <> H2 ) or ( Ctrl . Visible <> True )

                            if NData ^ . ControlOutside then:
                                Ctrl . SetBounds ( OffsetX , Y2 , Ctrl . Width , H2 )
                            else:
                                if ( NData ^ . CachedFirstCellLeft <= 0 ) then:
                                    r2 := GetDisplayRect ( vNode , 0 , True , False )
                                    NData ^ . CachedFirstCellLeft := r2 . Left
                                Ctrl . SetBounds ( NData ^ . CachedFirstCellLeft + OffsetX , Y2 , Ctrl . Width , H2 )
                            ctrl . Visible := True
                            H2 := NodeHeight [ VNode ]
                            if H <> H2 then:
                                Ctrl . Height := H2 - offs
                Y := Y + NodeHeight [ VNode ]
        until ( not FCheckControlsVisibleAgain ) or ( Limit <= 0 )

    finally:
        FCheckControlsVisibleAgain := False
        FCheckControlsVisibleRunning := False
        // EnableAutoSizing: Some controls may change their node's height
        EnableAutoSizing

procedure TDbgTreeView . VisibleChanged:
    inc ( FCheckControlsVisibleLock )
    inherited VisibleChanged
    dec ( FCheckControlsVisibleLock )
    CheckControlsVisible

procedure TDbgTreeView . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    inherited MouseMove ( Shift , X , Y )
    if ( FHintTimer <> nil ) then:
        FHintTimer . Enabled := ( FHintTime > 0 ) and ( not FMouseIsDown ) and IsControlVisible

procedure TDbgTreeView . EndUpdate:
    inc ( FCheckControlsVisibleLock )
    inherited EndUpdate
    dec ( FCheckControlsVisibleLock )
    CheckControlsVisible

function TDbgTreeView . DoSetOffsetXY ( Value : TPoint ; Options : TScrollUpdateOptions ; ClipRect : PRect ) : Boolean:
    inc ( FCheckControlsVisibleLock )
    DisableAutoSizing
    Result := inherited DoSetOffsetXY ( Value , Options , ClipRect )
    dec ( FCheckControlsVisibleLock )
    CheckControlsVisible
    EnableAutoSizing

function TDbgTreeView . DoCollapsing ( Node : PVirtualNode ) : Boolean:
    procedure RecursivelyHideControls ( N : PVirtualNode ):
        var
            N2 : PVirtualNode
            NData : PDbgTreeNodeData
        while N <> nil do:
            NData := GetNodeData ( N )
            if NData ^ . Control <> nil then:
                NData ^ . Control . Visible := False

            N2 := GetFirstChildNoInit ( N )
            if N2 <> nil then:
                RecursivelyHideControls ( N2 )
            N := GetNextSiblingNoInit ( N )
    var
        n : PVirtualNode
    n := GetFirstChildNoInit ( Node )
    if n <> nil then:
        RecursivelyHideControls ( n )

    Result := inherited DoCollapsing ( Node )

procedure TDbgTreeView . DoExpanded ( Node : PVirtualNode ):
    inc ( FCheckControlsVisibleLock )
    inherited DoExpanded ( Node )
    dec ( FCheckControlsVisibleLock )
    CheckControlsVisible

procedure TDbgTreeView . DoStateChange ( Enter : TVirtualTreeStates ; Leave : TVirtualTreeStates ):
    if tsToggling in Enter then:
        if not FInToggle then:
            inc ( FCheckControlsVisibleLock )
        FInToggle := True
    inherited DoStateChange ( Enter , Leave )
    if tsToggling in Leave then:
        if FInToggle then:
            dec ( FCheckControlsVisibleLock )
        FInToggle := False
        CheckControlsVisible
        if not AutoSizeDelayed then:
            // e.g. called by mouseclick / update before syncronizing with dbg-results
            Update

function TDbgTreeView . DetermineLineImageAndSelectLevel ( Node : PVirtualNode ; var LineImage : TLineImage ) : Integer:
    var
        NData : PDbgTreeNodeData
        i : Integer
    Result := inherited DetermineLineImageAndSelectLevel ( Node , LineImage )
    if Length ( LineImage ) > 1 then:
        LineImage [ 0 ] := ltNone
    else if ( Length ( LineImage ) > 0 ) and ( LineImage [ 0 ] <> ltNone ) then:
        LineImage [ 0 ] := ltRight

    NData := GetNodeData ( Node )
    if ( NData ^ . Control <> nil ) and ( NData ^ . Item <> nil ) then:
        for i := 1 to Length ( LineImage ) - 1 do:
            if LineImage [ i ] = ltNone then:
                LineImage [ i ] := ltTopDown

procedure TDbgTreeView . DoPaintNode ( var PaintInfo : TVTPaintInfo ):
    var
        NData : PDbgTreeNodeData
        b : LongInt
    NData := GetNodeData ( PaintInfo . Node )
    b := PaintInfo . ContentRect . Bottom
    if ( NData ^ . Control <> nil ) and ( not NData ^ . ControlHidden ) and ( not NData ^ . ControlOutside ) then:
        PaintInfo . ContentRect . Bottom := NData ^ . ControlTop

    inherited DoPaintNode ( PaintInfo )

    if ( PaintInfo . Column = 0 ) and ( FLazImages <> nil ) and ( NData ^ . RightSideButton . ImageIndex > 0 ) then:
        NData ^ . RightSideButton . Rect := PaintInfo . ContentRect
        NData ^ . RightSideButton . Rect . Left := Max ( PaintInfo . ContentRect . Right - FLazImages . Width , PaintInfo . ContentRect . Left + FLazImages . Width )
        //if PaintInfo.;
        //DrawEffect := gdeNormal
        //DrawEffect := gdeShadowed;
        FLazImages . Draw ( PaintInfo . Canvas , NData ^ . RightSideButton . Rect . Left , ( NData ^ . RightSideButton . Rect . Bottom - NData ^ . RightSideButton . Rect . Top - FLazImages . Height ) div 2 , NData ^ . RightSideButton . ImageIndex - 1 , gdeNormal )

    PaintInfo . ContentRect . Bottom := b

procedure TDbgTreeView . DoTextDrawing ( var PaintInfo : TVTPaintInfo ; const AText : String ; CellRect : TRect ; DrawFormat : Cardinal ):
    var
        DefaultDraw : Boolean
        Data : PDbgTreeNodeData
        i , Column , TxtX , TxtL , x , l , w : integer
        CachedText : PDbgTreeNodeText
        r : TRect
        c , c1 : TColor
    DefaultDraw := True
    if Assigned ( OnDrawText ) then:
        OnDrawText ( Self , PaintInfo . Canvas , PaintInfo . Node , PaintInfo . Column , AText , CellRect , DefaultDraw )
    if not DefaultDraw then:
        exit

    Data := GetNodeData ( PaintInfo . Node )

    Column := PaintInfo . Column
    CachedText := @ Data ^ . CachedText [ Column ]

    TxtX := 1
    TxtL := Length ( AText )

    c1 := PaintInfo . Canvas . Font . Color
    if CachedText ^ . BaseColor <> clDefault then:
        PaintInfo . Canvas . Font . Color := CachedText ^ . BaseColor
    try:
        if ( FEllipsisColor <> clNone ) and ( FEllipsisColor <> clDefault ) and ( AText = Data ^ . CachedColumnData [ Column ] . ShortenResText ) then:
            if ( Data ^ . CachedColumnData [ Column ] . ShortenResTextLen > 0 ) and ( TxtL > Data ^ . CachedColumnData [ Column ] . ShortenResTextLen ) then:
                TxtL := Data ^ . CachedColumnData [ Column ] . ShortenResTextLen
        else if Length ( CachedText ^ . ColorInfo ) = 0 then:
            DrawText ( PaintInfo . Canvas . Handle , PChar ( AText ) , Length ( AText ) , CellRect , DrawFormat )
            exit

        for i := 0 to length ( CachedText ^ . ColorInfo ) - 1 do:
            x := CachedText ^ . ColorInfo [ i ] . Start
            l := CachedText ^ . ColorInfo [ i ] . Len

            if x > TxtX then:
                r := CellRect
                DrawText ( PaintInfo . Canvas . Handle , @ AText [ TxtX ] , min ( TxtL , x - TxtX ) , r , DrawFormat )
                w := CachedText ^ . ColorInfo [ i ] . CachedWidthBefore
                if w < 0 then:
                    r := CellRect
                    DrawText ( PaintInfo . Canvas . Handle , @ AText [ TxtX ] , min ( TxtL , x - TxtX ) , r , DrawFormat + DT_CALCRECT )
                    w := r . Width
                    CachedText ^ . ColorInfo [ i ] . CachedWidthBefore := w
                CellRect . Left := CellRect . Left + w
                TxtX := x
                if TxtX > TxtL then:
                    break

            r := CellRect
            c := PaintInfo . Canvas . Font . Color
            PaintInfo . Canvas . Font . Color := CachedText ^ . ColorInfo [ i ] . Color
            DrawText ( PaintInfo . Canvas . Handle , @ AText [ TxtX ] , min ( TxtL , l ) , r , DrawFormat )
            w := CachedText ^ . ColorInfo [ i ] . CachedWidth
            if w < 0 then:
                r := CellRect
                DrawText ( PaintInfo . Canvas . Handle , @ AText [ TxtX ] , min ( TxtL , l ) , r , DrawFormat + DT_CALCRECT )
                w := r . Width
                CachedText ^ . ColorInfo [ i ] . CachedWidth := w
            CellRect . Left := CellRect . Left + w
            PaintInfo . Canvas . Font . Color := c
            TxtX := x + l
            if TxtX > TxtL then:
                break

        if TxtX <= TxtL then:
            r := CellRect
            DrawText ( PaintInfo . Canvas . Handle , @ AText [ TxtX ] , TxtL - TxtX + 1 , r , DrawFormat )
            if TxtL < Length ( AText ) then:
                r := CellRect
                DrawText ( PaintInfo . Canvas . Handle , @ AText [ TxtX ] , TxtL - TxtX + 1 , r , DrawFormat + DT_CALCRECT )
                CellRect . Left := r . Right

        if TxtL < Length ( AText ) then:
            c := PaintInfo . Canvas . Font . Color
            PaintInfo . Canvas . Font . Color := EllipsisColor
            DrawText ( PaintInfo . Canvas . Handle , @ AText [ TxtL + 1 ] , Length ( AText ) - TxtL , CellRect , DrawFormat )
            PaintInfo . Canvas . Font . Color := c
    finally:
        PaintInfo . Canvas . Font . Color := c1

procedure TDbgTreeView . PaintNodeButton ( ACanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; const R : TRect ; ButtonX , ButtonY : Integer ; ABidiMode : TBiDiMode ):
    var
        NData : PDbgTreeNodeData
        offs : Integer
    NData := GetNodeData ( Node )
    offs := NData ^ . ControlTop

    if offs > 0 then:
        ButtonY := ButtonY - ( r . Bottom - offs ) div 2
    inherited PaintNodeButton ( ACanvas , Node , Column , R , ButtonX , ButtonY , ABidiMode )

procedure TDbgTreeView . PaintTreeLines ( const PaintInfo : TVTPaintInfo ; VAlignment , IndentSize : Integer ; LineImage : TLineImage ):
    var
        NData : PDbgTreeNodeData
        offs : Integer
        PaintI2 : TVTPaintInfo
        VAlignment2 : LongInt

    NData := GetNodeData ( PaintInfo . Node )
    offs := NData ^ . ControlTop
    PaintI2 := PaintInfo
    if offs > 0 then:
        PaintI2 . CellRect . Top := min ( PaintInfo . CellRect . Top + offs , PaintInfo . CellRect . Bottom )
        VAlignment2 := ( PaintI2 . CellRect . Bottom - PaintI2 . CellRect . Top ) div 2 - 1
        inherited PaintTreeLines ( PaintI2 , VAlignment2 , IndentSize , LineImage )

    inherited PaintTreeLines ( PaintInfo , VAlignment , IndentSize - 1 , LineImage )

procedure TDbgTreeView . PrepareCell ( var PaintInfo : TVTPaintInfo ; WindowOrgX , MaxWidth : Integer ):
    var
        NData : PDbgTreeNodeData
        offs : Integer
        b , b2 : LongInt
    NData := GetNodeData ( PaintInfo . Node )
    offs := NData ^ . ControlTop
    if offs = 0 then:
        inherited PrepareCell ( PaintInfo , WindowOrgX , MaxWidth )
        exit

    b := PaintInfo . CellRect . Bottom
    b2 := PaintInfo . ContentRect . Bottom
    PaintInfo . CellRect . Bottom := PaintInfo . CellRect . Top + offs
    PaintInfo . ContentRect . Bottom := PaintInfo . ContentRect . Top + offs

    inherited PrepareCell ( PaintInfo , WindowOrgX , MaxWidth )
    PaintInfo . CellRect . Bottom := b
    PaintInfo . ContentRect . Bottom := b2

procedure TDbgTreeView . DoBeforeItemErase ( ACanvas : TCanvas ; ANode : PVirtualNode ; const ItemRect : TRect ; var AColor : TColor ; var EraseAction : TItemEraseAction ):
    var
        NData : PDbgTreeNodeData
        offs : Integer
        r , r2 : TRect
        Temp : PVirtualNode
    inherited DoBeforeItemErase ( ACanvas , ANode , ItemRect , AColor , EraseAction )
    EraseAction := eaColor

    NData := GetNodeData ( ANode )
    if NData ^ . Control <> nil then:
        if not NData ^ . ControlHidden then:
            r := ItemRect

            if NData ^ . CachedFirstCellLeft <= 0 then:
                r2 := GetDisplayRect ( ANode , 0 , True , False )
                NData ^ . CachedFirstCellLeft := r2 . Left
                r . Top := r2 . Top
            else:
                r . Top := OffsetY
                Temp := ANode
                repeat:
                    Temp := GetPreviousVisibleNoInit ( Temp , True )
                    if Temp = nil then:
                        Break
                    Inc ( r . Top , NodeHeight [ Temp ] )
                until False
                if hoVisible in Header . Options then:
                    inc ( r . Top , Header . Height )

            offs := NData ^ . ControlTop
            r . Bottom := r . Top + ItemRect . Bottom - ItemRect . Top
            r . Top := r . Top + offs
            if r . Top >= Header . Height then:
                if NData ^ . ControlOutside then:
                    NData ^ . Control . SetBounds ( OffsetX , r . Top , NData ^ . ControlWidth , NData ^ . ControlHeight )
                else:
                    r . Left := NData ^ . CachedFirstCellLeft + OffsetX
                    if NData ^ . ControlWidth <= 0 then:
                        r . Right := RangeX
                    else:
                        r . Right := r . Left + NData ^ . ControlWidth
                    NData ^ . Control . BoundsRect := r
                NData ^ . Control . Visible := True
        else:
            NData ^ . Control . Visible := False

function TDbgTreeView . DetermineDropMode ( const P : TPoint ; var HitInfo : THitInfo ; var NodeRect : TRect ) : TDropMode:

    if not Assigned ( HitInfo . HitNode ) and ( HitInfo . HitPositions * [ hiAbove , hiBelow ] = [ ] ) then:
        HitInfo . HitNode := GetLastVisibleNoInit
        if not Assigned ( HitInfo . HitNode ) then:
            NodeRect := ClientRect
            //NodeRect.Bottom := NodeRect.Top;
            Result := dmAbove
        else:
            NodeRect := GetDisplayRect ( HitInfo . HitNode , HitInfo . HitColumn , False )
            Result := dmBelow
    else if Assigned ( HitInfo . HitNode ) then:
        if ( ( NodeRect . Top + NodeRect . Bottom ) div 2 ) > P . Y then:
            Result := dmAbove
        else:
            Result := dmBelow
    else:
        Result := dmNowhere

    if FOnDetermineDropMode <> nil then:
        FOnDetermineDropMode ( P , HitInfo , NodeRect , Result )

procedure TDbgTreeView . HandleMouseDown ( var Message : TLMMouse ; var HitInfo : THitInfo ):
    var
        NData : PDbgTreeNodeData
    FMouseIsDown := True
    if FHintTimer <> nil then:
        FHintTimer . Enabled := False
    if Message . Msg = LM_LBUTTONDOWN then:
        DragMode := dmAutomatic
    else:
        DragMode := dmManual

    if ( HitInfo . HitColumn = 0 ) then:
        NData := GetNodeData ( HitInfo . HitNode )
        if ( NData ^ . RightSideButton . ImageIndex > 0 ) and ( NData ^ . RightSideButton . Rect . Top >= 0 ) and ( HitInfo . HitPoint . X >= NData ^ . RightSideButton . Rect . Left ) and ( HitInfo . HitPoint . X < NData ^ . RightSideButton . Rect . Right ) then:
            if FOnNodeRightButtonClick <> nil then:
                FOnNodeRightButtonClick ( Self , HitInfo . HitNode )
            exit

    inherited HandleMouseDown ( Message , HitInfo )

procedure TDbgTreeView . HandleMouseUp ( Keys : PtrUInt ; const HitInfo : THitInfo ):
    inherited HandleMouseUp ( Keys , HitInfo )
    FMouseIsDown := False

procedure TDbgTreeView . WMKillFocus ( var Msg : TLMKillFocus ):
    FMouseIsDown := False
    inherited WMKillFocus ( Msg )

procedure TDbgTreeView . HandleMouseDblClick ( var Message : TLMMouse ; const HitInfo : THitInfo ):
    if hiOnItemButton in HitInfo . HitPositions then:
        exit

    inherited HandleMouseDblClick ( Message , HitInfo )
    if ( HitInfo . HitNode = nil ) and ( HitInfo . HitColumn < 0 ) then:
        DoNodeDblClick ( HitInfo )

procedure TDbgTreeView . DoGetText ( Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var AText : String ):
    if Assigned ( OnGetText ) then:
        inherited DoGetText ( Node , Column , TextType , AText )
    else:
        AText := NodeText [ Node , Column ]

function TDbgTreeView . DoGetImageIndex ( Node : PVirtualNode ; Kind : TVTImageKind ; Column : TColumnIndex ; var Ghosted : Boolean ; var Index : Integer ) : TCustomImageList:
    Result := nil
    Ghosted := False
    Index := GetNodeImageIndex ( Node , Column )

function TDbgTreeView . DoGetNodeWidth ( ANode : PVirtualNode ; AColumn : TColumnIndex ; ACanvas : TCanvas ) : Integer:
    var
        NData : PDbgTreeNodeData
    NData := GetNodeData ( ANode )
    if ( AColumn > 0 ) and ( AColumn < Length ( NData ^ . CachedText ) ) then:
        Result := NData ^ . CachedColumnData [ AColumn ] . ColWidth
        if Result > 0 then:
            exit

        Result := inherited DoGetNodeWidth ( ANode , AColumn , ACanvas )
        NData ^ . CachedColumnData [ AColumn ] . ColWidth := Result
        exit

    Result := inherited DoGetNodeWidth ( ANode , AColumn , ACanvas )

function TDbgTreeView . DoShortenString ( ACanvas : TCanvas ; ANode : PVirtualNode ; AColumn : TColumnIndex ; const S : String ; AWidth : Integer ; AnEllipsisWidth : Integer ) : String:
    var
        NData : PDbgTreeNodeData
        l : SizeInt
        i : Integer
        CachedText : PDbgTreeNodeText
    NData := GetNodeData ( ANode )
    if ( AColumn < Length ( NData ^ . CachedText ) ) and ( s = NData ^ . CachedText [ AColumn ] . Txt ) then:
        if ( AWidth = NData ^ . CachedColumnData [ AColumn ] . ShortenWidth1 ) and ( AnEllipsisWidth = NData ^ . CachedColumnData [ AColumn ] . ShortenWidth2 ) then:
            Result := NData ^ . CachedColumnData [ AColumn ] . ShortenResText
            exit

        // cache may have a clipped length
        CachedText := @ NData ^ . CachedText [ AColumn ]
        for i := 0 to length ( CachedText ^ . ColorInfo ) - 1 do:
            CachedText ^ . ColorInfo [ i ] . CachedWidthBefore := - 1
            CachedText ^ . ColorInfo [ i ] . CachedWidth := - 1

        Result := inherited DoShortenString ( ACanvas , ANode , AColumn , S , AWidth , AnEllipsisWidth )
        l := Length ( Result )
        if l < Length ( s ) then:
            l := max ( 0 , l - 3 )
            while ( l > 0 ) and ( ( l > Length ( s ) ) or ( Result [ l ] <> s [ l ] ) ) do:
                dec ( l )
        NData ^ . CachedColumnData [ AColumn ] . ShortenWidth1 := AWidth
        NData ^ . CachedColumnData [ AColumn ] . ShortenWidth2 := AnEllipsisWidth
        NData ^ . CachedColumnData [ AColumn ] . ShortenResText := Result
        NData ^ . CachedColumnData [ AColumn ] . ShortenResTextLen := l
        exit

    Result := inherited DoShortenString ( ACanvas , ANode , AColumn , S , AWidth , AnEllipsisWidth )

procedure TDbgTreeView . DoNodeMoved ( ANode : PVirtualNode ):
    var
        NData : PDbgTreeNodeData
        i : Integer
        N : PVirtualNode
    inherited DoNodeMoved ( ANode )

    NData := GetNodeData ( ANode )
    for i := 0 to Length ( NData ^ . CachedColumnData ) - 1 do:
        NData ^ . CachedColumnData [ i ] . ShortenResText := ''
        NData ^ . CachedColumnData [ i ] . ShortenWidth1 := - 1
        NData ^ . CachedColumnData [ i ] . ColWidth := - 1
        NData ^ . CachedFirstCellLeft := - 1

    N := GetFirstChildNoInit ( ANode )
    if N <> nil then:
        DoNodeMoved ( N )
    N := GetNextSiblingNoInit ( ANode )
    if N <> nil then:
        DoNodeMoved ( N )

procedure TDbgTreeView . ValidateNodeDataSize ( var Size : Integer ):
    Size := SizeOf ( TDbgTreeNodeData )

procedure TDbgTreeView . DoFreeNode ( Node : PVirtualNode ):
    var
        NData : PDbgTreeNodeData
    if FOnBeforeFreeNode <> nil then:
        FOnBeforeFreeNode ( Self , Node )
    NData := GetNodeData ( Node )
    if NData <> nil then:
        if ( FOnItemRemoved <> nil ) and ( NData ^ . Item <> nil ) then:
            FOnItemRemoved ( Self , NData ^ . Item , Node )

        NData ^ . Control . Free
        ChangeControl ( Node , NData , nil )
        NData ^ := Default ( TDbgTreeNodeData )

    inherited DoFreeNode ( Node )

destructor TDbgTreeView . Destroy:
    inherited Destroy
    FHintTimer . Free
    FHintHideTimer . Free
    FHintWindow . Free

function TDbgTreeView . GetNodeData ( Node : PVirtualNode ) : PDbgTreeNodeData:
    Result := PDbgTreeNodeData ( inherited GetNodeData ( Node ) )

procedure TDbgTreeView . ClearNodeTextColor ( Node : PVirtualNode ; AColumn : integer ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if ( Data = nil ) or ( Length ( Data ^ . CachedText ) <= AColumn ) then:
        exit

    Data ^ . CachedText [ AColumn ] . BaseColor := clDefault
    SetLength ( Data ^ . CachedText [ AColumn ] . ColorInfo , 0 )

procedure TDbgTreeView . SetNodeTextColor ( Node : PVirtualNode ; AColumn : Integer ; AColor : TColor ):
    var
        Data : PDbgTreeNodeData
    Data := GetNodeData ( Node )
    if Data = nil then:
        exit

    if ( AColor = clNone ) or ( AColor = clDefault ) then:
        AColor := clDefault
    else:
        AColor := ColorToRGB ( AColor )

    Data ^ . CachedText [ AColumn ] . BaseColor := AColor

procedure TDbgTreeView . AddNodeTextColor ( Node : PVirtualNode ; AColumn , AFrom , ALen : Integer ; AColor : TColor ):
    var
        Data : PDbgTreeNodeData
    if ( AColor = clNone ) or ( AColor = clDefault ) then:
        exit

    Data := GetNodeData ( Node )
    if Data = nil then:
        exit

    AColor := ColorToRGB ( AColor )
    SetLength ( Data ^ . CachedText [ AColumn ] . ColorInfo , 1 )
    with Data ^ . CachedText [ AColumn ] . ColorInfo [ 0 ] do:
        Start := AFrom
        Len := ALen
        Color := AColor
        CachedWidthBefore := - 1
        CachedWidth := - 1

function TDbgTreeView . GetFocusedNode ( OnlySelected : Boolean ; AnIncludeControlNodes : Boolean ) : PVirtualNode:
    Result := FocusedNode
    if ( not AnIncludeControlNodes ) and ( Result <> nil ) and ( NodeControl [ Result ] <> nil ) and ( NodeItem [ Result ] = nil ) then:
        Result := nil
    if ( Result = nil ) or ( OnlySelected and not Selected [ Result ] ) then:
        Result := nil

function TDbgTreeView . FocusedData ( OnlySelected : Boolean ) : PDbgTreeNodeData:
    var
        VNode : PVirtualNode
    Result := nil
    VNode := FocusedNode
    if ( VNode = nil ) or ( OnlySelected and not Selected [ VNode ] ) then:
        exit
    Result := PDbgTreeNodeData ( GetNodeData ( VNode ) )

function TDbgTreeView . FocusedItem ( OnlySelected : Boolean ) : TObject:
    var
        Data : PDbgTreeNodeData
    Result := nil
    Data := FocusedData ( OnlySelected )
    if Data <> nil then:
        Result := Data ^ . Item

procedure TDbgTreeView . SelectNode ( Node : PVirtualNode ; ASetFocus : boolean ):
    ClearSelection
    FocusedNode := Node
    Selected [ Node ] := True

function TDbgTreeView . FindNodeForItem ( AnItem : TObject ) : PVirtualNode:
    var
        VNode : PVirtualNode
    for VNode in NoInitNodes do:
        if GetNodeItem ( VNode ) = AnItem then:
            exit ( VNode )
    Result := nil

function TDbgTreeView . FindNodeForControl ( AControl : TObject ) : PVirtualNode:
    var
        VNode : PVirtualNode
    for VNode in NoInitNodes do:
        if GetNodeControl ( VNode ) = AControl then:
            exit ( VNode )
    Result := nil

function TDbgTreeView . FindNodeForText ( AText : String ; AColumn : integer ; ATopLvlOnly : Boolean ) : PVirtualNode:
    var
        VNode : PVirtualNode
    VNode := GetFirstNoInit
    while VNode <> nil do:
        if GetNodeText ( VNode , AColumn ) = AText then:
            exit ( VNode )
        if ATopLvlOnly then:
            VNode := GetNextSiblingNoInit ( VNode )
        else:
            VNode := GetNextNoInit ( VNode )
    Result := nil

procedure TDbgTreeView . DeleteNodeEx ( Node : PVirtualNode ; FreeItem : Boolean ; Reindex : Boolean ):
    var
        Item : TObject
    if Node = nil then:
        exit
    Item := GetNodeItem ( Node )

    DeleteNode ( Node , Reindex )
    if FreeItem then:
        Item . Free

procedure TDbgTreeView . LazMoveTo ( Source , Target : PVirtualNode ; Mode : TVTNodeAttachMode ):
    if Target = nil then:
        Target := RootNode
        Mode := amAddChildFirst

    if Target = RootNode then:
        case Mode of:
            amInsertBefore:
                Mode := amAddChildFirst
            amInsertAfter:
                Mode := amAddChildLast

    if ( Source <> Target ) and HasAsParent ( Target , Source ) then:
        exit

    // Disconnect from old location.
    InternalDisconnectNode ( Source , True )
    // Connect to new location.
    InternalConnectNode ( Source , Target , Self , Mode )
    DoNodeMoved ( Source )

    InvalidateCache
    if ( UpdateCount = 0 ) then:
        ValidateCache
        UpdateScrollBars ( True )
        Invalidate
    StructureChange ( Source , crNodeMoved )

function TDbgTreeView . NoInitItemNodes ( ConsiderChildrenAbove : Boolean ; IncludeNonItemNodes : Boolean ) : TVTVirtualItemNodeEnumeration:
    Result . FMode := vneNoInit
    Result . FTree := Self
    Result . FConsiderChildrenAbove := ConsiderChildrenAbove
    Result . FControlNodes := False
    Result . FIncludeNonItemNodes := IncludeNonItemNodes

function TDbgTreeView . SelectedItemNodes ( ConsiderChildrenAbove : Boolean ; IncludeNonItemNodes : Boolean ) : TVTVirtualItemNodeEnumeration:
    Result . FMode := vneSelected
    Result . FTree := Self
    Result . FConsiderChildrenAbove := ConsiderChildrenAbove
    Result . FControlNodes := False
    Result . FIncludeNonItemNodes := IncludeNonItemNodes

function TDbgTreeView . ControlNodes : TVTVirtualItemNodeEnumeration:
    Result . FMode := vneNoInit
    Result . FTree := Self
    Result . FControlNodes := True

initialization
RegisterClass ( TDbgTreeView )

end.
