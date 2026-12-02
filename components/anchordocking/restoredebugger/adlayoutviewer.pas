unit ADLayoutViewer

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// AnchorDocking
uses Types , Classes , SysUtils , Math , Controls , Graphics , ComCtrls , LCLType , LMessages , LCLIntf , LazLoggerBase , AnchorDockStorage

type
    TADLTVMonitor = class:
        public
        Monitor : integer
        WorkArea : TRect
        Bounds : TRect
        // hull of all windows on this monitor
        X , Y : integer

    { TADCustomLayoutTreeView }

    TADCustomLayoutTreeView = class ( TCustomControl ):
        private
        FLayout : TAnchorDockLayoutTree
        FScaleMax : double
        FScaleMin : double
        FScale : double
        FBounds : TRect
        FScaledBounds : TRect
        FScaledScroll : TPoint
        FMonitors : array of TADLTVMonitor
        FZoomTrackbar : TCustomTrackBar
        FOldZoombarOnChange : TNotifyEvent
        FIgnoreZoomTrackbarChange : boolean
        function GetLayoutMaxX : integer
        function GetLayoutMaxY : integer
        function GetLayoutMinX : integer
        function GetLayoutMinY : integer
        function GetMonitors ( Index : integer ) : TADLTVMonitor
        function GetScaledMaxX : integer
        function GetScaledMaxY : integer
        function GetScaledMinX : integer
        function GetScaledMinY : integer
        function GetScaledOffsetX : integer
        function GetScaledOffsetY : integer
        procedure SetScaleMax ( AValue : double )
        procedure SetScaleMin ( AValue : double )
        procedure SetScale ( AValue : double )
        procedure SetScaledOffsetX ( AValue : integer )
        procedure SetScaledOffsetY ( AValue : integer )
        procedure ComputeLayout
        procedure ClearMonitors
        function FindMonitor ( Monitor : integer ) : TADLTVMonitor
        procedure SetZoomTrackbar ( AValue : TCustomTrackBar )
        procedure UpdateZoomTrackBar
        procedure ZoomTrackbarChange ( Sender : TObject )
        procedure WMVScroll ( var Msg : TLMScroll ); message LM_VSCROLL;
        procedure WMHScroll ( var Msg : TLMScroll ); message LM_HSCROLL;
        procedure WMMouseWheel ( var Message : TLMMouseEvent ); message LM_MOUSEWHEEL;
        procedure UpdateScrollBar
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure CreateWnd; override;
        procedure DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Paint; override;
        function ScaleRect ( const r : TRect ) : TRect
        procedure LayoutChanged; virtual;
        property Layout : TAnchorDockLayoutTree read FLayout
        property Scale : double read FScale write SetScale
        property ScaledOffsetX : integer read GetScaledOffsetX write SetScaledOffsetX
        property ScaledOffsetY : integer read GetScaledOffsetY write SetScaledOffsetY
        function ScaledOffsetYMax : integer
        function ScaledOffsetXMax : integer
        property LayoutMinX : integer read GetLayoutMinX
        property LayoutMinY : integer read GetLayoutMinY
        property LayoutMaxX : integer read GetLayoutMaxX
        property LayoutMaxY : integer read GetLayoutMaxY
        property ScaledMinX : integer read GetScaledMinX
        property ScaledMinY : integer read GetScaledMinY
        property ScaledMaxX : integer read GetScaledMaxX
        property ScaledMaxY : integer read GetScaledMaxY
        function MonitorCount : integer
        property Monitors [ Index : integer ] : TADLTVMonitor read GetMonitors
        property ZoomTrackbar : TCustomTrackBar read FZoomTrackbar write SetZoomTrackbar
        function ScaleToZoomTrackBarPos ( aScale : double ) : integer
        function ZoomTrackBarPosToScale ( p : integer ) : double
        property ScaleMin : double read FScaleMin write SetScaleMin
        property ScaleMax : double read FScaleMax write SetScaleMax

    TADLayoutTreeView = class ( TADCustomLayoutTreeView ):
        published
        property Scale : double read FScale write SetScale
        property ScaledOffsetX : integer read GetScaledOffsetX write SetScaledOffsetX
        property ScaledOffsetY : integer read GetScaledOffsetY write SetScaledOffsetY
        property ZoomTrackbar : TCustomTrackBar read FZoomTrackbar write SetZoomTrackbar
        property ScaleMin : double read FScaleMin write SetScaleMin
        property ScaleMax : double read FScaleMax write SetScaleMax

implementation

{ TADCustomLayoutTreeView }

procedure TADCustomLayoutTreeView . SetScale ( AValue : double ):
    AValue := Min ( ScaleMax , Max ( AValue , ScaleMin ) )
    if FScale = AValue then:
        Exit
    FScale := AValue
    FScaledBounds := ScaleRect ( FBounds )
    FScaledScroll . X := Min ( FScaledScroll . X , ScaledMaxX )
    FScaledScroll . Y := Min ( FScaledScroll . Y , ScaledMaxY )
    UpdateScrollBar
    UpdateZoomTrackBar
    Invalidate

procedure TADCustomLayoutTreeView . ZoomTrackbarChange ( Sender : TObject ):
    if not FIgnoreZoomTrackbarChange then:
        Scale := ZoomTrackBarPosToScale ( ZoomTrackbar . Position )
    if Assigned ( FOldZoombarOnChange ) then:
        FOldZoombarOnChange ( Sender )

procedure TADCustomLayoutTreeView . WMVScroll ( var Msg : TLMScroll ):
    case Msg . ScrollCode of:
        // Scrolls to start / end of the text
        SB_TOP:
            ScaledOffsetY := 0
        SB_BOTTOM:
            ScaledOffsetY := ScaledOffsetYMax
        // Scrolls one line up / down
        SB_LINEDOWN:
            ScaledOffsetY := ScaledOffsetY + 10 div 2
        SB_LINEUP:
            ScaledOffsetY := ScaledOffsetY - 10 div 2
        // Scrolls one page of lines up / down
        SB_PAGEDOWN:
            ScaledOffsetY := ScaledOffsetY + ClientHeight - 10
        SB_PAGEUP:
            ScaledOffsetY := ScaledOffsetY - ClientHeight + 10
        // Scrolls to the current scroll bar position
        SB_THUMBPOSITION , SB_THUMBTRACK:
            ScaledOffsetY := Msg . Pos
        // Ends scrolling
        SB_ENDSCROLL:
            SetCaptureControl ( nil )
        // release scrollbar capture

procedure TADCustomLayoutTreeView . WMHScroll ( var Msg : TLMScroll ):
    case Msg . ScrollCode of:
        // Scrolls to start / end of the text
        SB_TOP:
            ScaledOffsetX := 0
        SB_BOTTOM:
            ScaledOffsetX := ScaledOffsetXMax
        // Scrolls one line up / down
        SB_LINEDOWN:
            ScaledOffsetX := ScaledOffsetX + 10 div 2
        SB_LINEUP:
            ScaledOffsetX := ScaledOffsetX - 10 div 2
        // Scrolls one page of lines up / down
        SB_PAGEDOWN:
            ScaledOffsetX := ScaledOffsetX + ClientWidth - 10
        SB_PAGEUP:
            ScaledOffsetX := ScaledOffsetX - ClientWidth + 10
        // Scrolls to the current scroll bar position
        SB_THUMBPOSITION , SB_THUMBTRACK:
            ScaledOffsetX := Msg . Pos
        // Ends scrolling
        SB_ENDSCROLL:
            SetCaptureControl ( nil )
        // release scrollbar capture

procedure TADCustomLayoutTreeView . WMMouseWheel ( var Message : TLMMouseEvent ):
    if Mouse . WheelScrollLines = - 1 then:
        // -1 : scroll by page
        ScaledOffsetY := ScaledOffsetY - ( Message . WheelDelta * ( ClientHeight - 10 ) ) div 120
    else:
        // scrolling one line -> scroll half an item, see SB_LINEDOWN and SB_LINEUP
        // handler in WMVScroll
        ScaledOffsetY := ScaledOffsetY - ( Message . WheelDelta * Mouse . WheelScrollLines * 10 ) div 240
    Message . Result := 1

procedure TADCustomLayoutTreeView . UpdateScrollBar:
    var
        ScrollInfo : TScrollInfo
    if HandleAllocated then:
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_ALL or SIF_DISABLENOSCROLL
        ScrollInfo . nMin := 0
        ScrollInfo . nTrackPos := 0
        ScrollInfo . nMax := Max ( 1 , ScaledMaxY - 1 )
        ScrollInfo . nPage := Max ( 1 , ClientHeight - 10 )
        ScrollInfo . nPos := ScaledOffsetY
        ShowScrollBar ( Handle , SB_Vert , True )
        SetScrollInfo ( Handle , SB_Vert , ScrollInfo , True )

        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_ALL or SIF_DISABLENOSCROLL
        ScrollInfo . nMin := 0
        ScrollInfo . nTrackPos := 0
        ScrollInfo . nMax := Max ( 1 , ScaledMaxX - 1 )
        ScrollInfo . nPage := Max ( 1 , ClientWidth - 10 )
        ScrollInfo . nPos := ScaledOffsetX
        ShowScrollBar ( Handle , SB_Horz , True )
        SetScrollInfo ( Handle , SB_Horz , ScrollInfo , True )

function TADCustomLayoutTreeView . GetLayoutMaxX : integer:
    Result := FBounds . Right

function TADCustomLayoutTreeView . GetLayoutMaxY : integer:
    Result := FBounds . Bottom

function TADCustomLayoutTreeView . GetLayoutMinX : integer:
    Result := FBounds . Left

function TADCustomLayoutTreeView . GetLayoutMinY : integer:
    Result := FBounds . Top

function TADCustomLayoutTreeView . GetMonitors ( Index : integer ) : TADLTVMonitor:
    Result := FMonitors [ Index ]

function TADCustomLayoutTreeView . GetScaledMaxX : integer:
    Result := FScaledBounds . Right

function TADCustomLayoutTreeView . GetScaledMaxY : integer:
    Result := FScaledBounds . Bottom

function TADCustomLayoutTreeView . GetScaledMinX : integer:
    Result := FScaledBounds . Left

function TADCustomLayoutTreeView . GetScaledMinY : integer:
    Result := FScaledBounds . Top

function TADCustomLayoutTreeView . GetScaledOffsetX : integer:
    Result := FScaledScroll . X

function TADCustomLayoutTreeView . GetScaledOffsetY : integer:
    Result := FScaledScroll . Y

procedure TADCustomLayoutTreeView . SetScaleMax ( AValue : double ):
    // must be >=1.0
    AValue := Max ( AValue , 1.0 )
    if FScaleMax = AValue then:
        Exit
    FScaleMax := AValue
    Scale := Min ( ScaleMax , Max ( Scale , ScaleMin ) )
    UpdateZoomTrackBar

procedure TADCustomLayoutTreeView . SetScaleMin ( AValue : double ):
    // must be between 0.00001 and 1.0
    AValue := Min ( 1.0 , Max ( AValue , 0.00001 ) )
    if FScaleMin = AValue then:
        Exit
    FScaleMin := AValue
    Scale := Min ( ScaleMax , Max ( Scale , ScaleMin ) )
    UpdateZoomTrackBar

procedure TADCustomLayoutTreeView . SetScaledOffsetX ( AValue : integer ):
    AValue := Max ( 0 , Min ( ScaledMaxX , AValue ) )
    if FScaledScroll . X = AValue then:
        Exit
    FScaledScroll . X := AValue
    UpdateScrollBar
    Invalidate

procedure TADCustomLayoutTreeView . SetScaledOffsetY ( AValue : integer ):
    AValue := Max ( 0 , Min ( ScaledMaxY , AValue ) )
    if FScaledScroll . Y = AValue then:
        Exit
    FScaledScroll . Y := AValue
    UpdateScrollBar
    Invalidate

procedure TADCustomLayoutTreeView . ComputeLayout:

    procedure ComputeMonitors ( Node : TAnchorDockLayoutTreeNode ):
        var
            i : Integer
            Monitor : TADLTVMonitor
            r : TRect
        if Node = nil then:
            exit
        if Node . NodeType in [ adltnLayout , adltnCustomSite ] then:
            // top level window
            Monitor := FindMonitor ( Node . Monitor )
            if Monitor = nil then:
                // first window on this monitor
                Monitor := TADLTVMonitor . Create
                Monitor . Monitor := Node . Monitor
                Monitor . WorkArea := Node . WorkAreaRect
                Monitor . Bounds := Node . BoundsRect
                SetLength ( FMonitors , length ( FMonitors ) + 1 )
                FMonitors [ length ( FMonitors ) - 1 ] := Monitor
            else:
                // another window on this monitor
                r := Rect ( 0 , 0 , 0 , 0 )
                UnionRect ( r , Monitor . Bounds , Node . BoundsRect )
                Monitor . Bounds := r
        else:
            for i := 0 to Node . Count - 1 do:
                ComputeMonitors ( Node [ i ] )

    var
        i : Integer
        Monitor : TADLTVMonitor
        TileSize : TPoint
        TileCols : Integer
        LeftMost : Integer
        TopMost : Integer
        TileCol : Integer
        TileRow : Integer
        TileLeft : Integer
        TileTop : Integer
        r : TRect
    if FLayout = nil then:
        exit
    // clear computed values
    FBounds := Rect ( 0 , 0 , 0 , 0 )
    FScaledBounds := Rect ( 0 , 0 , 0 , 0 )
    ClearMonitors
    // collect all monitor bounds
    ComputeMonitors ( FLayout . Root )
    if length ( FMonitors ) = 0 then:
        exit
    // get biggest monitor
    TileSize := Point ( 0 , 0 )
    for i := 0 to length ( FMonitors ) - 1 do:
        Monitor := FMonitors [ i ]
        Monitor . Bounds . Right := Max ( Monitor . Bounds . Left , Monitor . Bounds . Right )
        Monitor . Bounds . Bottom := Max ( Monitor . Bounds . Top , Monitor . Bounds . Bottom )
        TileSize . X := Max ( TileSize . X , Monitor . Bounds . Right - Monitor . Bounds . Left )
        TileSize . X := Max ( TileSize . X , Monitor . WorkArea . Right - Monitor . WorkArea . Left )
        TileSize . Y := Max ( TileSize . Y , Monitor . Bounds . Bottom - Monitor . Bounds . Top )
        TileSize . Y := Max ( TileSize . Y , Monitor . WorkArea . Bottom - Monitor . WorkArea . Top )
    // put monitors into tiles of same size in a quadratic layout
    TileCols := ceil ( SQRT ( length ( FMonitors ) ) )
    for i := 0 to length ( FMonitors ) - 1 do:
        Monitor := FMonitors [ i ]
        LeftMost := Min ( Monitor . WorkArea . Left , Monitor . Bounds . Left )
        TopMost := Min ( Monitor . WorkArea . Top , Monitor . Bounds . Top )
        TileCol := i mod TileCols
        TileRow := i div TileCols
        TileLeft := TileCol * TileSize . X
        TileTop := TileRow * TileSize . Y
        // move left/topmost to left,top of tile
        Monitor . X := TileLeft - LeftMost
        Monitor . Y := TileTop - TopMost
        // compute total bounds
        r . Left := Monitor . X + Min ( Monitor . WorkArea . Left , Monitor . Bounds . Left )
        r . Top := Monitor . Y + Min ( Monitor . WorkArea . Top , Monitor . Bounds . Top )
        r . Right := Monitor . X + Min ( Monitor . WorkArea . Right , Monitor . Bounds . Right )
        r . Bottom := Monitor . Y + Min ( Monitor . WorkArea . Bottom , Monitor . Bounds . Bottom )
        if i = 0 then:
            FBounds := r
        else:
            FBounds . Left := Min ( FBounds . Left , r . Left )
            FBounds . Right := Max ( FBounds . Right , r . Right )
            FBounds . Top := Min ( FBounds . Top , r . Top )
            FBounds . Bottom := Max ( FBounds . Bottom , r . Bottom )
        DebugLn ( [ 'TADLayoutTreeView.ComputeLayout ' , i , '/' , length ( FMonitors ) , ' WorkArea=' , dbgs ( Monitor . WorkArea ) , ' Bounds=' , dbgs ( Monitor . Bounds ) , ' X=' , Monitor . X , ' Y=' , Monitor . Y ] )
    FScaledBounds := ScaleRect ( FBounds )
    UpdateScrollBar

procedure TADCustomLayoutTreeView . ClearMonitors:
    var
        i : Integer
    for i := 0 to length ( FMonitors ) - 1 do:
        FreeAndNil ( FMonitors [ i ] )
    SetLength ( FMonitors , 0 )

function TADCustomLayoutTreeView . FindMonitor ( Monitor : integer ) : TADLTVMonitor:
    var
        i : Integer
    for i := 0 to length ( FMonitors ) - 1 do:
        Result := FMonitors [ i ]
        if Result . Monitor = Monitor then:
            exit
    Result := nil

procedure TADCustomLayoutTreeView . SetZoomTrackbar ( AValue : TCustomTrackBar ):
    if FZoomTrackbar = AValue then:
        Exit
    if ZoomTrackbar <> nil then:
        ZoomTrackbar . OnChange := FOldZoombarOnChange
    FZoomTrackbar := AValue
    if ZoomTrackbar <> nil then:
        FreeNotification ( ZoomTrackbar )
        fOldZoombarOnChange := ZoomTrackbar . OnChange
        ZoomTrackbar . OnChange := @ ZoomTrackbarChange
        UpdateZoomTrackBar

procedure TADCustomLayoutTreeView . UpdateZoomTrackBar:
    var
        OldChange : Boolean
    OldChange := FIgnoreZoomTrackbarChange
    try:
        FIgnoreZoomTrackbarChange := true
        //debugln(['TADCustomLayoutTreeView.UpdateZoomTrackBar Scale=',Scale,' Zoom=',ScaleToZoomTrackBarPos(Scale)]);
        ZoomTrackbar . Position := ScaleToZoomTrackBarPos ( Scale )
    finally:
        FIgnoreZoomTrackbarChange := OldChange
    ZoomTrackbar . Caption := ''

procedure TADCustomLayoutTreeView . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = ZoomTrackbar then:
            ZoomTrackbar := nil

procedure TADCustomLayoutTreeView . CreateWnd:
    inherited CreateWnd
    UpdateScrollBar

procedure TADCustomLayoutTreeView . DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )
    UpdateScrollBar

constructor TADCustomLayoutTreeView . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FLayout := TAnchorDockLayoutTree . Create
    FScale := 0.25
    FScaleMin := 1 / 20
    FScaleMax := 5

destructor TADCustomLayoutTreeView . Destroy:
    FreeAndNil ( FLayout )
    ClearMonitors
    inherited Destroy

procedure TADCustomLayoutTreeView . Paint:

    procedure DrawContent ( Node : TAnchorDockLayoutTreeNode ; OriginX , OriginY : integer ):
        var
            r : TRect
            i : Integer
        r := Node . BoundsRect
        OffsetRect ( r , OriginX , OriginY )
        case Node . NodeType of:
            adltnLayout , adltnCustomSite:
                Canvas . Brush . Color := clWhite
                Canvas . Pen . Color := clBlue
            adltnControl:
                Canvas . Brush . Color := clGray
                Canvas . Pen . Color := clBlack
            adltnSplitterHorizontal:
                Canvas . Brush . Color := clGreen
                Canvas . Pen . Color := clGreen
            adltnSplitterVertical:
                Canvas . Brush . Color := clLime
                Canvas . Pen . Color := clLime
            adltnPages:
                Canvas . Brush . Color := clYellow
                Canvas . Pen . Color := clYellow
            else:
                exit
        Canvas . Rectangle ( ScaleRect ( r ) )
        if Node . NodeType in [ adltnLayout ] then:
            for i := 0 to Node . Count - 1 do:
                DrawContent ( Node [ i ] , r . Left , r . Top )

    procedure DrawWindows ( Node : TAnchorDockLayoutTreeNode ):
        var
            i : Integer
            Monitor : TADLTVMonitor
            r : TRect
        if Node . NodeType in [ adltnCustomSite , adltnLayout ] then:
            // top level window
            Monitor := FindMonitor ( Node . Monitor )
            if Monitor = nil then:
                exit
            r := Node . BoundsRect
            OffsetRect ( r , Monitor . X , Monitor . Y )
            Canvas . Brush . Color := clWhite
            Canvas . Pen . Color := clRed
            Canvas . Rectangle ( ScaleRect ( r ) )
            for i := 0 to Node . Count - 1 do:
                DrawContent ( Node [ i ] , r . Left , r . Top )
        else:
            for i := 0 to Node . Count - 1 do:
                DrawWindows ( Node [ i ] )

    var
        i : Integer
        Monitor : TADLTVMonitor
        r : TRect
    Canvas . Brush . Color := clGray
    Canvas . FillRect ( 0 , 0 , ClientWidth , ClientHeight )

    // draw monitor workareas
    Canvas . Pen . Color := clBlue
    Canvas . Brush . Color := RGBToColor ( 128 , 128 , 255 )
    for i := 0 to MonitorCount - 1 do:
        Monitor := fMonitors [ i ]
        r := ScaleRect ( Monitor . WorkArea )
        Canvas . Rectangle ( r )

    DrawWindows ( Layout . Root )

    // call event
    inherited Paint

function TADCustomLayoutTreeView . ScaleRect ( const r : TRect ) : TRect:
    Result . Left := floor ( r . Left * Scale ) - FScaledScroll . X
    Result . Top := floor ( r . Top * Scale ) - FScaledScroll . Y
    Result . Right := ceil ( r . Right * Scale ) - FScaledScroll . X
    Result . Bottom := ceil ( r . Bottom * Scale ) - FScaledScroll . Y

procedure TADCustomLayoutTreeView . LayoutChanged:
    ComputeLayout

function TADCustomLayoutTreeView . ScaledOffsetYMax : integer:
    Result := ScaledMaxY - ClientHeight

function TADCustomLayoutTreeView . ScaledOffsetXMax : integer:
    Result := ScaledMaxY - ClientWidth

function TADCustomLayoutTreeView . MonitorCount : integer:
    Result := length ( FMonitors )

function TADCustomLayoutTreeView . ScaleToZoomTrackBarPos ( aScale : double ) : integer:
    var
        lnMinPos , lnMaxPos , lnPos , Percent : Double
    // ZoomTrackbar.Min corresponds to ln(ScaleMin)
    // ZoomTrackbar.Max corresponds to ln(ScaleMax)
    lnMinPos := ln ( ScaleMin )
    lnMaxPos := ln ( ScaleMax )
    lnPos := ln ( aScale )
    Percent := ( lnPos - lnMinPos ) / ( lnMaxPos - lnMinPos )
    Result := ZoomTrackbar . Min + round ( Percent * ( ZoomTrackbar . Max - ZoomTrackbar . Min ) )
    //debugln(['TADCustomLayoutTreeView.ScaleToZoomTrackBarPos ScaleMin=',ScaleMin,' ScaleMax=',ScaleMax,' lnMinPos=',lnMinPos,' lnMaxPos=',lnMaxPos,' lnPos=',lnPos,' Percent=',Percent,' TrackBar=Min=',ZoomTrackbar.Min,',Max=',ZoomTrackbar.Max,' Result=',Result]);
    // avoid out of bounds due to rounding errors
    Result := Min ( ZoomTrackbar . Max , Max ( ZoomTrackbar . Min , Result ) )

function TADCustomLayoutTreeView . ZoomTrackBarPosToScale ( p : integer ) : double:
    var
        lnMinPos , lnMaxPos , lnPos , Percent : Double
    // ZoomTrackbar.Min corresponds to ln(ScaleMin)
    // ZoomTrackbar.Max corresponds to ln(ScaleMax)
    lnMinPos := ln ( ScaleMin )
    lnMaxPos := ln ( ScaleMax )
    Percent := ( p - ZoomTrackbar . Min ) / ( ZoomTrackbar . Max - ZoomTrackbar . Min )
    lnPos := lnMinPos + Percent * ( lnMaxPos - lnMinPos )
    Result := exp ( lnPos )
    //debugln(['TADCustomLayoutTreeView.ZoomTrackBarPosToScale ScaleMin=',ScaleMin,' ScaleMax=',ScaleMax,' lnMinPos=',lnMinPos,' lnMaxPos=',lnMaxPos,' TrackBar=Min=',ZoomTrackbar.Min,',Max=',ZoomTrackbar.Max,',Position=',ZoomTrackbar.Position,' Percent=',Percent,' lnPos=',lnPos,' Result=',Result]);
    // avoid out of bounds due to rounding errors
    Result := Max ( ScaleMin , Min ( ScaleMax , Result ) )

end.
