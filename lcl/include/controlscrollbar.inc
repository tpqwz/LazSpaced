{%MainUnit ../forms.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

const
    IntfBarKind : array [ TScrollBarKind ] of Integer = ( SB_HORZ , SB_VERT )

    TrackToPolicyMap : array [ Boolean ] of integer = ( SB_POLICY_DISCONTINUOUS , SB_POLICY_CONTINUOUS )

procedure TControlScrollBar . SetPosition ( const Value : Integer ):
    var
        MaxPos , PrevPosition : Integer
        ScrollInfo : TScrollInfo
    if csLoading in FControl . ComponentState then:
        FPosition := Value
        Exit

    if Value < 0 then:
        SetPosition ( 0 )
        exit

    if GetAutoScroll then:
        if Value > FAutoRange then:
            {$IFDEF VerboseScrollingWinControl}
            if DebugCondition then:
                DebugLn ( [ 'TControlScrollBar.SetPosition FAutoRange Value=' , Value , ' > AutoRange=' , FAutoRange ] )
            {$ENDIF}
            SetPosition ( FAutoRange )
            exit

    MaxPos := Range - Page
    if ( MaxPos >= 0 ) and ( Value > MaxPos ) then:
        {$IFDEF VerboseScrollingWinControl}
        if DebugCondition then:
            DebugLn ( [ 'TControlScrollBar.SetPosition Range Value=' , Value , ' > Range=' , Range ] )
        {$ENDIF}
        SetPosition ( MaxPos )
        exit

    {$IFDEF VerboseScrollingWinControl}
    if DebugCondition then:
        DebugLn ( [ 'TControlScrollBar.SetPosition Value=' , Value , ' FPosition=' , FPosition ] )
    {$ENDIF}
    if Value = FPosition then:
        exit

    PrevPosition := FPosition
    // position has to be set before FControl.ScrollBy !!!
    FPosition := Value

    // scroll logical client area of FControl
    if Kind = sbVertical then:
        FControl . ScrollBy ( 0 , PrevPosition - FPosition )
    else:
        FControl . ScrollBy ( PrevPosition - FPosition , 0 )

    // check that the new position is also set on the scrollbar
    if HandleAllocated and ( GetScrollPos ( ControlHandle , IntfBarKind [ Kind ] ) <> FPosition ) then:
        InvalidateScrollInfo
        {$IFDEF VerboseScrollingWinControl}
        if DebugCondition then:
            DebugLn ( [ 'TControlScrollBar.SetPosition FPosition=' , FPosition ] )
        {$ENDIF}
        // send position to interface and store it back to FPosition (this way LCL will have actual position value)
        FillChar ( ScrollInfo , SizeOf ( ScrollInfo ) , 0 )
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_POS
        ScrollInfo . nPos := FPosition

        FPosition := SetScrollInfo ( ControlHandle , IntfBarKind [ Kind ] , ScrollInfo , ScrollBarShouldBeVisible )

function TControlScrollBar . GetIncrement : TScrollBarInc:
    Result := FIncrement

function TControlScrollBar . GetPage : TScrollBarInc:
    var
        ScrollInfo : TScrollInfo
    if HandleAllocated and ( not ( FControl is TScrollingWinControl ) ) then:
        ScrollInfo . fMask := SIF_PAGE
        GetScrollInfo ( ControlHandle , IntfBarKind [ Kind ] , ScrollInfo )
        if FPage <> ScrollInfo . nPage then:
            FPage := ScrollInfo . nPage
            InvalidateScrollInfo
    Result := FPage

function TControlScrollBar . GetPosition : Integer:
    var
        ScrollInfo : TScrollInfo
    if HandleAllocated and ( not ( FControl is TScrollingWinControl ) ) then:
        ScrollInfo . fMask := SIF_POS
        GetScrollInfo ( ControlHandle , IntfBarKind [ Kind ] , ScrollInfo )
        if FPosition <> ScrollInfo . nPos then:
            FPosition := ScrollInfo . nPos
            InvalidateScrollInfo
    Result := FPosition

function TControlScrollBar . GetRange : Integer:
    var
        ScrollInfo : TScrollInfo
        NewRange : Integer
    if HandleAllocated and ( not ( FControl is TScrollingWinControl ) ) then:
        ScrollInfo . fMask := SIF_Range + SIF_Page
        GetScrollInfo ( ControlHandle , IntfBarKind [ Kind ] , ScrollInfo )
        NewRange := ScrollInfo . nMax - ScrollInfo . nMin
        if NewRange <> FRange then:
            FRange := NewRange
            InvalidateScrollInfo
    Result := FRange

function TControlScrollBar . GetSmooth : Boolean:
    Result := FSmooth

procedure TControlScrollBar . SetIncrement ( const AValue : TScrollBarInc ):
    // This value is only used by the ScrollHandler procedure
    FIncrement := AValue

procedure TControlScrollBar . SetPage ( const AValue : TScrollBarInc ):
    if FPage = AValue then:
        exit
    FPage := AValue
    ControlUpdateScrollBars

function TControlScrollBar . GetSize : integer:
    var
        KindID : integer
    if Kind = sbHorizontal then:
        KindID := SM_CYHSCROLL
    else:
        KindID := SM_CXVSCROLL
    if HandleAllocated then:
        Result := LCLIntf . GetScrollBarSize ( ControlHandle , KindID )
    else:
        Result := GetSystemMetrics ( KindID )

procedure TControlScrollBar . SetRange ( const AValue : Integer ):
    if not ( csLoading in FControl . ComponentState ) then:
        if FControl is TScrollingWinControl then:
            TScrollingWinControl ( FControl ) . FAutoScroll := False

    InternalSetRange ( AValue )

procedure TControlScrollBar . SetVisible ( const AValue : Boolean ):
    if FVisible = AValue then:
        Exit
    FVisible := AValue
    ControlUpdateScrollBars

procedure TControlScrollBar . SetSmooth ( const AValue : Boolean ):
    // only used by the ScrollHandler procedure
    FSmooth := AValue

procedure TControlScrollBar . UpdateScrollBar:
    var
        ScrollInfo : TScrollInfo
        NewVisible : Boolean
    if HandleAllocated and ( FControl is TScrollingWinControl ) then:
        FillChar ( ScrollInfo , SizeOf ( ScrollInfo ) , 0 )
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_ALL
        ScrollInfo . nMin := 0
        ScrollInfo . nMax := FRange
        ScrollInfo . nPos := FPosition
        ScrollInfo . nPage := FPage
        ScrollInfo . nTrackPos := FPosition
        NewVisible := ScrollBarShouldBeVisible
        if ( not FOldScrollInfoValid ) or ( not CompareMem ( @ ScrollInfo , @ FOldScrollInfo , SizeOf ( TScrollInfo ) ) ) then:
            FOldScrollInfo := ScrollInfo
            SetScrollInfo ( ControlHandle , IntfBarKind [ Kind ] , ScrollInfo , NewVisible )
            // update policy too
            ScrollInfo . fMask := SIF_UPDATEPOLICY
            ScrollInfo . nTrackPos := TrackToPolicyMap [ FTracking ]
            SetScrollInfo ( ControlHandle , IntfBarKind [ Kind ] , ScrollInfo , NewVisible )
            ShowScrollBar ( ControlHandle , IntfBarKind [ Kind ] , NewVisible )
        else if ( not FOldScrollInfoValid ) or ( FOldVisible <> NewVisible ) then:
            ShowScrollBar ( ControlHandle , IntfBarKind [ Kind ] , NewVisible )
        FOldVisible := NewVisible
        FOldScrollInfoValid := True
        {$IFDEF VerboseScrollingWinControl}
        //if DebugCondition then
        DebugLn ( [ 'TControlScrollBar.UpdateScrollBar ' , DbgSName ( FControl ) , ' ' , DbgSName ( Self ) , ' ' , dbgs ( Kind ) , ' FVisible=' , FVisible , ' Range=' , FRange , ' FPosition=' , FPosition , ' FPage=' , FPage , ' FAutoRange=' , FAutoRange , ' ShouldVisible=' , NewVisible , ' IsVisible=' , IsScrollBarVisible ] )
        {$ENDIF}

    SetPosition ( FPosition )

    if FControl is TScrollingWinControl then:
        // I am not positive that this is right, but it appeared to be when I
        // compared results to Delphi 4
        if FSmooth then:
            FIncrement := Max ( low ( FIncrement ) , FPage div 10 )

procedure TControlScrollBar . InvalidateScrollInfo:
    FOldScrollInfoValid := False

{$ifdef VerboseScrollingWinControl}
function TControlScrollBar . DebugCondition : Boolean:
    Result := ( Kind = sbHorizontal )
{$endif}

function TControlScrollBar . GetAutoScroll : boolean:
    if FControl is TScrollingWinControl then:
        Result := TScrollingWinControl ( FControl ) . AutoScroll
    else:
        Result := False

procedure TControlScrollBar . ScrollHandler ( var Message : TLMScroll ):
    var
        NewPos : Longint
    if ( csDesigning in FControl . ComponentState ) then:
        exit
    //prevent wierdness in IDE.

    NewPos := FPosition
    case Message . ScrollCode of:
        SB_LINEUP:
            Dec ( NewPos , FIncrement )
        SB_LINEDOWN:
            Inc ( NewPos , FIncrement )
        SB_PAGEUP:
            Dec ( NewPos , FPage )
        SB_PAGEDOWN:
            Inc ( NewPos , FPage )
        SB_THUMBPOSITION:
            NewPos := Message . Pos
        SB_THUMBTRACK:
            if Tracking then:
                NewPos := Message . Pos
        SB_TOP:
            NewPos := 0
        SB_BOTTOM:
            NewPos := Range
        else:
            Exit
    {$IFDEF VerboseScrollingWinControl}
    if DebugCondition then:
        DebugLn ( [ 'TControlScrollBar.ScrollHandler Message.ScrollCode=' , Message . ScrollCode , ' FPosition=' , FPosition , ' NewPos=' , NewPos , ' Range=' , Range ] )
    {$ENDIF}
    if NewPos < 0 then:
        NewPos := 0
    if NewPos > FRange then:
        NewPos := FRange
    if NewPos <> FPosition then:
        InvalidateScrollInfo
        SetPosition ( NewPos )
        Message . Result := 1

procedure TControlScrollBar . ControlUpdateScrollBars:
    if ( [ csLoading , csDestroying ] * FControl . ComponentState <> [ ] ) then:
        Exit
    if not HandleAllocated then:
        Exit
    if FControl is TScrollingWinControl then:
        TScrollingWinControl ( FControl ) . UpdateScrollBars

procedure TControlScrollBar . InternalSetRange ( const AValue : Integer ):
    var
        NewRange : Integer
    NewRange := AValue
    if NewRange < 0 then:
        NewRange := 0
    if FRange = NewRange then:
        Exit
    FRange := NewRange
    {$IFDEF VerboseScrollingWinControl}
    //if DebugCondition then
    DebugLn ( [ 'TControlScrollBar.InternalSetRange ' , dbgs ( Kind ) , ' ' , Self , ' FRange=' , FRange ] )
    {$ENDIF}
    ControlUpdateScrollBars

function TControlScrollBar . HandleAllocated : boolean:
    Result := ( FControl <> nil ) and FControl . HandleAllocated

function TControlScrollBar . IsRangeStored : boolean:
    Result := not GetAutoScroll

procedure TControlScrollBar . SetTracking ( const AValue : Boolean ):
    var
        ScrollInfo : TScrollInfo
    if FTracking = AValue then:
        Exit
    FTracking := AValue
    if not HandleAllocated then:
        Exit
    FillChar ( ScrollInfo , SizeOf ( ScrollInfo ) , 0 )
    ScrollInfo . cbSize := SizeOf ( ScrollInfo )
    ScrollInfo . fMask := SIF_UPDATEPOLICY
    ScrollInfo . nTrackPos := TrackToPolicyMap [ FTracking ]
    SetScrollInfo ( ControlHandle , IntfBarKind [ Kind ] , ScrollInfo , ScrollBarShouldBeVisible )

function TControlScrollBar . ControlHandle : HWnd:
    Result := FControl . Handle

function TControlScrollBar . ControlSize : integer:
    if Kind = sbVertical then:
        Result := FControl . Width
    else:
        Result := FControl . Height

constructor TControlScrollBar . Create ( AControl : TWinControl ; AKind : TScrollBarKind ):
    inherited Create
    FControl := AControl
    FKind := AKind
    FPage := 80
    FIncrement := 8
    FPosition := 0
    FRange := 0
    FSmooth := False
    FTracking := False
    FVisible := True

procedure TControlScrollBar . Assign ( Source : TPersistent ):
    if Source is TControlScrollBar then:
        with Source as TControlScrollBar do:
            Self . Increment := Increment
            Self . Position := Position
            Self . Range := Range
            Self . Visible := Visible
            Self . Smooth := Smooth
            // page and size depend on FControl, so no need to copy them
    else:
        inherited Assign ( Source )

function TControlScrollBar . IsScrollBarVisible : Boolean:
    Result := FVisible
    if HandleAllocated then:
        Result := GetScrollbarVisible ( ControlHandle , IntfBarKind [ Kind ] )

function TControlScrollBar . ScrollPos : Integer:
    if Visible then:
        Result := Position
    else:
        Result := 0

function TControlScrollBar . GetOtherScrollBar : TControlScrollBar:
    if Kind = sbVertical then:
        Result := GetHorzScrollBar
    else:
        Result := GetVertSCrollbar

function TControlScrollBar . ClientSize : integer:
    if Kind = sbVertical then:
        Result := FControl . ClientWidth
    else:
        Result := FControl . ClientHeight

function TControlScrollBar . ClientSizeWithBar : integer:
    Result := ClientSize
    if not IsScrollBarVisible then:
        Result := Max ( 0 , Result - GetSize - GetSystemMetrics ( SM_SWSCROLLBARSPACING ) )

function TControlScrollBar . ClientSizeWithoutBar : integer:
    Result := ClientSize
    if IsScrollBarVisible then:
        Result := Min ( ControlSize , Result + GetSize + GetSystemMetrics ( SM_SWSCROLLBARSPACING ) )

function TControlScrollBar . GetHorzScrollBar : TControlScrollBar:
    if FControl is TScrollingWinControl then:
        Result := TScrollingWinControl ( FControl ) . HorzScrollBar
    else:
        Result := nil

function TControlScrollBar . GetVertScrollBar : TControlScrollBar:
    if FControl is TScrollingWinControl then:
        Result := TScrollingWinControl ( FControl ) . VertScrollBar
    else:
        Result := nil

function TControlScrollBar . ScrollBarShouldBeVisible : Boolean:
    Result := FVisible and ( FRange > FPage )

// included by forms.pp
