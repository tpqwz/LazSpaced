{%MainUnit ../forms.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure TScrollingWinControl . SetAutoScroll ( Value : Boolean ):
    var
        LOldBounds : TRect
    if FAutoScroll = Value then:
        Exit
    FAutoScroll := Value
    LOldBounds := BoundsRect
    if Value then:
        UpdateScrollBars
    else:
        HideScrollbars
    if LOldBounds <> BoundsRect then:
        BoundsRect := LOldBounds

procedure TScrollingWinControl . CreateWnd:
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TScrollingWinControl.CreateWnd' ) {$ENDIF}
    try:
        inherited CreateWnd
        UpdateScrollBars
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TScrollingWinControl.CreateWnd' ) {$ENDIF}

procedure TScrollingWinControl . DestroyWnd:
    inherited DestroyWnd
    if FHorzScrollBar <> nil then:
        FHorzScrollBar . InvalidateScrollInfo
    if FVertScrollBar <> nil then:
        FVertScrollBar . InvalidateScrollInfo

function TScrollingWinControl . GetClientScrollOffset : TPoint:
    if ( HorzScrollBar <> nil ) and ( VertScrollBar <> nil ) then:
        Result . X := HorzScrollBar . Position
        Result . Y := VertScrollBar . Position
    else:
        Result . X := 0
        Result . Y := 0

function TScrollingWinControl . GetLogicalClientRect : TRect:
    Result := ClientRect
    {if (FHorzScrollBar.Range>Result.Right)
  or (FVertScrollBar.Range>Result.Bottom) then
    DebugLn(['TScrollingWinControl.GetLogicalClientRect Client=',ClientWidth,'x',ClientHeight,' Ranges=',FHorzScrollBar.Range,'x',FVertScrollBar.Range]);}
    if Assigned ( FHorzScrollBar ) and FHorzScrollBar . Visible and ( FHorzScrollBar . Range > Result . Right ) then:
        Result . Right := FHorzScrollBar . Range
    if Assigned ( FVertScrollBar ) and FVertScrollBar . Visible and ( FVertScrollBar . Range > Result . Bottom ) then:
        Result . Bottom := FVertScrollBar . Range

procedure TScrollingWinControl . DoOnResize:
    inherited DoOnResize

    if AutoScroll then:
        if ( HorzScrollBar = nil ) or ( VertScrollBar = nil ) then:
            Exit
        if HorzScrollBar . Visible or VertScrollBar . Visible then:
            UpdateScrollBars
    //debugln(['TScrollingWinControl.DoOnResize ',DbgSName(Self),' ',dbgs(BoundsRect),' ',dbgs(ClientRect),' ',dbgs(GetLogicalClientRect)]);

procedure TScrollingWinControl . GetPreferredSizeClientFrame ( out aWidth , aHeight : Integer ):
    // return frame width independent of scrollbars (i.e. as if scrollbars not shown)
    if AutoScroll and ( VertScrollBar <> nil ) then:
        aWidth := Width - VertScrollBar . ClientSizeWithoutBar
    else:
        aWidth := Width - ClientWidth
    if AutoScroll and ( HorzScrollBar <> nil ) then:
        aHeight := Height - HorzScrollBar . ClientSizeWithoutBar
    else:
        aHeight := Height - ClientHeight

procedure TScrollingWinControl . AlignControls ( AControl : TControl ; var ARect : TRect ):
    if AutoScroll then:
        if ( HorzScrollBar = nil ) or ( VertScrollBar = nil ) then:
            Exit
        inherited AlignControls ( AControl , ARect )

        UpdateScrollBars
    else:
        inherited AlignControls ( AControl , ARect )

function TScrollingWinControl . AutoScrollEnabled : Boolean:
    Result := not ( AutoSize or ( DockSite and UseDockManager ) )

procedure TScrollingWinControl . CalculateAutoRanges:
    var
        NeededClientW : Integer
        NeededClientH : Integer
        FrameWidth : integer
        FrameHeight : integer
    NeededClientW := 0
    NeededClientH := 0
    GetPreferredSize ( NeededClientW , NeededClientH , true , false )
    GetPreferredSizeClientFrame ( FrameWidth , FrameHeight )
    if NeededClientW > 0 then:
        NeededClientW -= FrameWidth
    if NeededClientH > 0 then:
        NeededClientH -= FrameHeight

    if HorzScrollBar . Visible then:
        HorzScrollBar . InternalSetRange ( NeededClientW )
    else:
        HorzScrollBar . InternalSetRange ( 0 )

    if VertScrollBar . Visible then:
        VertScrollBar . InternalSetRange ( NeededClientH )
    else:
        VertScrollBar . InternalSetRange ( 0 )

class function TScrollingWinControl . GetControlClassDefaultSize : TSize:
    Result . CX := 150
    Result . CY := 150

procedure TScrollingWinControl . SetHorzScrollBar ( Value : TControlScrollBar ):
    FHorzScrollbar . Assign ( Value )

procedure TScrollingWinControl . SetVertScrollBar ( Value : TControlScrollBar ):
    FVertScrollbar . Assign ( Value )

procedure TScrollingWinControl . HideScrollbars:
    if Assigned ( FHorzScrollBar ) and FHorzScrollBar . HandleAllocated then:
        ShowScrollBar ( FHorzScrollBar . ControlHandle , SB_Horz , False )
        FHorzScrollBar . Range := 0
        FHorzScrollBar . Page := 80
        FHorzScrollBar . Position := 0
    if Assigned ( FVertScrollBar ) and FVertScrollBar . HandleAllocated then:
        ShowScrollBar ( FVertScrollBar . ControlHandle , SB_Vert , False )
        FVertScrollBar . Range := 0
        FVertScrollBar . Page := 80
        FVertScrollBar . Position := 0

procedure TScrollingWinControl . WMSize ( var Message : TLMSize ):
    var
        NewState : TWindowState
    inherited
    if ( Message . SizeType and SIZE_SourceIsInterface ) <> 0 then:
        NewState := wsNormal
        case ( Message . SizeType xor SIZE_SourceIsInterface ) of:
            SIZE_MINIMIZED:
                NewState := wsMinimized
            SIZE_MAXIMIZED:
                NewState := wsMaximized
            SIZE_FULLSCREEN:
                NewState := wsFullScreen
        Resizing ( NewState )

procedure TScrollingWinControl . Resizing ( State : TWindowState ):
    //

procedure TScrollingWinControl . ComputeScrollbars:
    procedure UpdateBar ( aBar : TControlScrollBar ; aClientSize : integer ):
        var
            NewPage , NewRange : Integer
        // page (must be smaller than Range but at least 1)
        NewPage := Max ( 1 , Min ( Min ( aBar . Range , aClientSize ) , High ( HorzScrollbar . FPage ) ) )
        NewRange := Max ( 0 , aBar . Range - aClientSize )
        if ( aBar . FPage <> NewPage ) or ( aBar . FAutoRange <> NewRange ) then:
            Exclude ( FWinControlFlags , wcfAdjustedLogicalClientRectValid )
        aBar . FPage := NewPage
        aBar . FAutoRange := NewRange
        {$IFDEF VerboseScrollingWinControl}
        debugln ( [ 'TScrollingWinControl.ComputeScrollbars ' , DbgSName ( Self ) , ' ' , dbgs ( aBar . Kind ) , ' Page=' , aBar . Page , ' Range=' , aBar . Range , ' ClientSize=' , aClientSize ] )
        {$ENDIF}

    var
        ClientW : Integer
        ClientH : Integer
    CalculateAutoRanges

    ClientW := VertScrollBar . ClientSizeWithoutBar
    ClientH := HorzScrollBar . ClientSizeWithoutBar
    {$IFDEF VerboseScrollingWinControl}
    debugln ( [ 'TScrollingWinControl.ComputeScrollbars ' , DbgSName ( Self ) , ' Bounds=' , dbgs ( BoundsRect ) , ' ClientRect=' , dbgs ( ClientRect ) , ' ClientRectNoScrollBars=' , ClientW , 'x' , ClientH ] )
    {$ENDIF}

    if VertScrollBar . Range > ClientH then:
        // vertical does not fit -> vertical scrollbar will be shown
        ClientW := VertScrollBar . ClientSizeWithBar
    if HorzScrollBar . Range > ClientW then:
        // horizontal does not fit -> horizontal scrollbar will be shown
        ClientH := HorzScrollBar . ClientSizeWithBar
        if VertScrollBar . Range > ClientH then:
            // vertical does not fit, because of the other scrollbar
            // -> vertical scrollbar will be shown too
            ClientW := VertScrollBar . ClientSizeWithBar

    UpdateBar ( HorzScrollBar , ClientW )
    UpdateBar ( VertScrollBar , ClientH )

procedure TScrollingWinControl . UpdateScrollbars:
    if ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) then:
        Exit
    if not HandleAllocated then:
        Exit
    if ( HorzScrollBar = nil ) or ( VertScrollBar = nil ) then:
        Exit

    if FIsUpdating then:
        Exit

    FIsUpdating := True
    try:
        if AutoScroll then:
            ComputeScrollbars
        // page, autorange, IsScrollBarVisible
        FVertScrollbar . UpdateScrollbar
        FHorzScrollbar . UpdateScrollbar
    finally:
        FIsUpdating := False

class procedure TScrollingWinControl . WSRegisterClass:
    const
        Registered : boolean = False
    if Registered then:
        Exit
    inherited WSRegisterClass
    RegisterScrollingWinControl
    Registered := True

procedure TScrollingWinControl . ScrollBy ( DeltaX , DeltaY : Integer ):
    ScrollBy_WS ( DeltaX , DeltaY )

procedure TScrollingWinControl . ScrollInView ( AControl : TControl ):
    var
        LRect : TRect
        LPoint : TPoint
        LHorzVisible , LVertVisible : Boolean
    if ( AControl = nil ) or not IsParentOf ( AControl ) then:
        Exit
    LHorzVisible := HorzScrollBar . IsScrollBarVisible
    LVertVisible := VertScrollBar . IsScrollBarVisible
    if not LHorzVisible and not LVertVisible then:
        Exit
    LRect := Rect ( 0 , 0 , AControl . Width , AControl . Height )
    LPoint := AControl . ClientToParent ( Point ( 0 , 0 ) , Self )
    Types . OffsetRect ( LRect , LPoint . x , LPoint . y )
    if LHorzVisible then:
        if LRect . Left < 0 then:
            HorzScrollBar . Position := HorzScrollBar . Position + LRect . Left
        else if LRect . Right > ClientWidth then:
            if LRect . Right - LRect . Left > ClientWidth then:
                LRect . Right := LRect . Left + ClientWidth
            HorzScrollBar . Position := HorzScrollBar . Position + LRect . Right - ClientWidth
    if LVertVisible then:
        if LRect . Top < 0 then:
            VertScrollBar . Position := VertScrollBar . Position + LRect . Top
        else if LRect . Bottom > ClientHeight then:
            if LRect . Bottom - LRect . Top > ClientHeight then:
                LRect . Bottom := LRect . Top + ClientHeight
            VertScrollBar . Position := VertScrollBar . Position + LRect . Bottom - ClientHeight

procedure TScrollingWinControl . Loaded:
    inherited Loaded
    UpdateScrollbars

procedure TScrollingWinControl . SetAutoSize ( Value : Boolean ):
    if AutoSize = Value then:
        exit
    if Value then:
        ControlStyle := ControlStyle - [ csAutoSizeKeepChildLeft , csAutoSizeKeepChildTop ]
    else:
        ControlStyle := ControlStyle + [ csAutoSizeKeepChildLeft , csAutoSizeKeepChildTop ]
    inherited SetAutoSize ( Value )

procedure TScrollingWinControl . WMVScroll ( var Message : TLMVScroll ):
    VertScrollbar . ScrollHandler ( Message )

procedure TScrollingWinControl . WMHScroll ( var Message : TLMHScroll ):
    //DebugLn(['TScrollingWinControl.WMHScroll ',dbgsName(Self)]);
    HorzScrollbar . ScrollHandler ( Message )

constructor TScrollingWinControl . Create ( TheOwner : TComponent ):
    Inherited Create ( TheOwner )

    FAutoScroll := False
    FVertScrollbar := TControlScrollBar . Create ( Self , sbVertical )
    FHorzScrollbar := TControlScrollBar . Create ( Self , sbHorizontal )

    ControlStyle := [ csAcceptsControls , csClickEvents , csDoubleClicks , csAutoSizeKeepChildLeft , csAutoSizeKeepChildTop ]

    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

destructor TScrollingWinControl . Destroy:
    FreeThenNil ( FHorzScrollBar )
    FreeThenNil ( FVertScrollBar )
    inherited Destroy

function TScrollingWinControl . ScreenToClient ( const APoint : TPoint ) : TPoint:
    var
        P : TPoint
    P := GetClientScrollOffset
    Result := inherited
    Result . x := Result . x - P . x
    Result . y := Result . y - P . y

function TScrollingWinControl . ClientToScreen ( const APoint : TPoint ) : TPoint:
    var
        P : TPoint
    P := GetClientScrollOffset
    Result := inherited
    Result . x := Result . x + P . x
    Result . y := Result . y + P . y

// included by forms.pp
