{%MainUnit ../stdctrls.pp}

{
 TCustomScrollBar

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------}
{  function TCustomScrollBar.Create                                                      }
{------------------------------------------------------------------------------}
constructor TCustomScrollBar . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fCompStyle := csScrollBar
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    TabStop := True
    ControlStyle := ControlStyle + [ csFramed , csDoubleClicks , csOpaque ] - [ csAcceptsControls , csDoubleClicks , csCaptureMouse , csSetCaption ]
    FKind := sbHorizontal
    FPosition := 0
    FMin := 0
    FMax := 100
    FSmallChange := 1
    FLargeChange := 1

procedure TCustomScrollBar . CreateParams ( var Params : TCreateParams ):
    const
        Kinds : array [ TScrollBarKind ] of DWORD = ( SBS_HORZ , SBS_VERT )
    inherited CreateParams ( Params )
    Params . Style := Params . Style or Kinds [ FKind ]
    FRTLFactor := 1

procedure TCustomScrollBar . CreateWnd:
    var
        ScrollInfo : TScrollInfo
    inherited CreateWnd
    if not HandleAllocated then:
        LazTracer . RaiseGDBException ( 'TCustomScrollBar.CreateWnd HandleAllocated=false' )
    ScrollInfo . cbSize := SizeOf ( ScrollInfo )
    ScrollInfo . nMin := FMin
    ScrollInfo . nMax := FMax
    ScrollInfo . nPage := FPageSize
    ScrollInfo . fMask := SIF_PAGE or SIF_Range
    SetScrollInfo ( Handle , SB_CTL , ScrollInfo , False )
    if NotRightToLeft then:
        SetScrollPos ( Handle , SB_CTL , FPosition , True )
    else:
        SetScrollPos ( Handle , SB_CTL , FMax - FPosition , True )

function TCustomScrollBar . NotRightToLeft : Boolean:
    Result := True

procedure TCustomScrollBar . SetKind ( Value : TScrollBarKind ):
    var
        OldWidth : Integer
        OldHeight : Integer
    if FKind = Value then:
        Exit

    FKind := Value

    // the InterfaceConstraints need to get updated, even when loading
    OldWidth := Width
    OldHeight := Height
    Constraints . UpdateInterfaceConstraints

    // switch width and height, but not when loading, because we assume that
    // the lfm contains a consistent combination of kind and (width, height)
    if ( csLoading in ComponentState ) then:
        Exit

    if HandleAllocated then:
        TWSScrollBarClass ( WidgetSetClass ) . SetKind ( Self , FKind = sbHorizontal )

    SetBounds ( Left , Top , OldHeight , OldWidth )

procedure TCustomScrollBar . SetParams ( APosition , AMin , AMax , APageSize : Integer ):
    var
        ScrollInfo : TScrollInfo
    if AMax < AMin then:
        raise EInvalidOperation . Create ( rsScrollBarOutOfRange )
    if APosition < AMin then:
        APosition := AMin
    if APosition > AMax then:
        APosition := AMax
    if APageSize < 0 then:
        APageSize := 0
    if ( FMin <> AMin ) or ( FMax <> AMax ) or ( APageSize <> FPageSize ) then:
        FMin := AMin
        FMax := AMax
        FPageSize := APageSize
        if HandleAllocated then:
            ScrollInfo . fMask := SIF_PAGE or SIF_Range
            ScrollInfo . nMin := AMin
            ScrollInfo . nMax := AMax
            ScrollInfo . nPage := APageSize
            SetScrollInfo ( Handle , SB_CTL , ScrollInfo , FPosition = APosition )
    if FPosition <> APosition then:
        FPosition := APosition
        if HandleAllocated then:
            if NotRightToLeft then:
                SetScrollPos ( Handle , SB_CTL , FPosition , True )
            else:
                SetScrollPos ( Handle , SB_CTL , FMax - FPosition , True )
        Change
    if HandleAllocated then:
        TWSScrollBarClass ( WidgetSetClass ) . SetParams ( Self )

procedure TCustomScrollBar . SetParams ( APosition , AMin , AMax : Integer ):
    SetParams ( APosition , AMin , AMax , FPageSize )

procedure TCustomScrollBar . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )
    if ( Kind = sbHorizontal ) and ( PreferredHeight = 0 ) then:
        PreferredHeight := GetSystemMetrics ( SM_CYHSCROLL )
    if ( Kind = sbVertical ) and ( PreferredWidth = 0 ) then:
        PreferredWidth := GetSystemMetrics ( SM_CYVSCROLL )

procedure TCustomScrollBar . SetPosition ( Value : Integer ):
    SetParams ( Value , FMin , FMax , FPageSize )

procedure TCustomScrollBar . SetPageSize ( Value : Integer ):
    SetParams ( FPosition , FMin , FMax , Value )

procedure TCustomScrollBar . SetMin ( Value : Integer ):
    SetParams ( FPosition , Value , FMax , FPageSize )

procedure TCustomScrollBar . SetMax ( Value : Integer ):
    SetParams ( FPosition , FMin , Value , FPageSize )

procedure TCustomScrollBar . Change:
    inherited Changed
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TCustomScrollBar . Scroll ( ScrollCode : TScrollCode ; var ScrollPos : Integer ):
    if Assigned ( FOnScroll ) then:
        FOnScroll ( Self , ScrollCode , ScrollPos )

procedure TCustomScrollBar . DoScroll ( var Message : TLMScroll ):
    var
        ScrollPos : Integer
        ScrollCode : TScrollCode
        NewPos : Longint
    NewPos := FPosition
    case Message . ScrollCode of:
        SB_LINEUP:
            ScrollCode := scLineUp
            Dec ( NewPos , FSmallChange * FRTLFactor )
        SB_LINEDOWN:
            ScrollCode := scLineDown
            Inc ( NewPos , FSmallChange * FRTLFactor )
        SB_PAGEUP:
            ScrollCode := scPageUp
            Dec ( NewPos , FLargeChange * FRTLFactor )
        SB_PAGEDOWN:
            ScrollCode := scPageDown
            Inc ( NewPos , FLargeChange * FRTLFactor )
        SB_THUMBPOSITION , SB_THUMBTRACK:
            if Message . ScrollCode = SB_THUMBPOSITION then:
                ScrollCode := scPosition
            else:
                ScrollCode := scTrack
            { We need to reverse the positioning because SetPosition below calls
        SetParams that reverses the position. This acts as a double negative. }
            if NotRightToLeft then:
                NewPos := Message . Pos
            else:
                NewPos := FMax - Message . Pos
        SB_TOP:
            ScrollCode := scTop
            NewPos := FMin
        SB_BOTTOM:
            ScrollCode := scBottom
            NewPos := FMax
        SB_ENDSCROLL:
            ScrollCode := scEndScroll
        else:
            Exit

    {see issue #20127 +1 follows winapi bug otherwise under mswindows at max position
  we'll have gap between slider and edge of scrollbar. Gtk2 and Qt are fine with this.}
    if NewPos + 1 > ( FMax - FPageSize ) + 1 then:
        NewPos := ( FMax - FPageSize ) + 1
    if NewPos < FMin then:
        NewPos := FMin

    ScrollPos := NewPos
    Scroll ( ScrollCode , ScrollPos )
    SetPosition ( ScrollPos )

procedure TCustomScrollBar . CNHScroll ( var Message : TLMHScroll ):
    DoScroll ( Message )

procedure TCustomScrollBar . CNVScroll ( var Message : TLMVScroll ):
    DoScroll ( Message )

procedure TCustomScrollBar . CNCtlColorScrollBar ( var Message : TLMessage ):
    //CallWIndowProc is not yet created so no code is here

procedure TCustomScrollBar . WMEraseBkgnd ( var Message : TLMEraseBkgnd ):
    DefaultHandler ( Message )

class procedure TCustomScrollBar . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomScrollBar

class function TCustomScrollBar . GetControlClassDefaultSize : TSize:
    Result . CX := 121
    Result . CY := GetSystemMetrics ( SM_CYHSCROLL )

// included by stdctrls.pp
