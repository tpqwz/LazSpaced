{%MainUnit ../extctrls.pp}

{******************************************************************************
                            TCustomFlowPanel
 ******************************************************************************
                             Ondrej Pokorny
 ******************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 ******************************************************************************
}
{

  Delphi compatibility:

  - TFlowPanel is compatible with Delphi implementation
}

{ TFlowPanelControlList }

constructor TFlowPanelControlList . Create ( AOwner : TPersistent ):
    Assert ( AOwner is TCustomFlowPanel )
    inherited Create ( AOwner , TFlowPanelControl )

function TFlowPanelControlList . Add : TFlowPanelControl:
    Result := TFlowPanelControl ( inherited Add )

procedure TFlowPanelControlList . AddControl ( AControl : TControl ; AIndex : Integer ):
    var
        I : Integer
        Item : TFlowPanelControl
    if IndexOf ( AControl ) >= 0 then:
        Exit

    if AIndex = - 1 then:
        for I := 0 to Count - 1 do:
            if not Assigned ( Items [ I ] . Control ) then:
                AIndex := I
                break

    if AIndex = - 1 then:
        Item := Add
    else:
        Item := Items [ AIndex ]

    Item . FControl := AControl

function TFlowPanelControlList . AllowAdd : Boolean:
    Result := false

function TFlowPanelControlList . AllowDelete : Boolean:
    Result := false

function TFlowPanelControlList . FPOwner : TCustomFlowPanel:
    Result := TCustomFlowPanel ( GetOwner )

function TFlowPanelControlList . GetItem ( Index : Integer ) : TFlowPanelControl:
    Result := TFlowPanelControl ( inherited GetItem ( Index ) )

function TFlowPanelControlList . IndexOf ( AControl : TControl ) : Integer:
    for Result := 0 to Count - 1 do:
        if Items [ Result ] . Control = AControl then:
            Exit
    Result := - 1

procedure TFlowPanelControlList . RemoveControl ( AControl : TControl ):
    var
        I : Integer
    for I := Count - 1 downto 0 do:
        if Items [ I ] . Control = AControl then:
            Items [ I ] . FControl := nil
            Delete ( I )
            Exit

procedure TFlowPanelControlList . SetItem ( Index : Integer ; const AItem : TFlowPanelControl ):
    inherited SetItem ( Index , AItem )

{ TFlowPanelControl }

procedure TFlowPanelControl . AssignTo ( Dest : TPersistent ):
    var
        xDest : TFlowPanelControl
    if Dest is TFlowPanelControl then:
        xDest := TFlowPanelControl ( Dest )
        xDest . FWrapAfter := Self . FWrapAfter
    else:
        inherited AssignTo ( Dest )

function TFlowPanelControl . AllowAdd : Boolean:
    Result := false

function TFlowPanelControl . AllowDelete : Boolean:
    Result := false

function TFlowPanelControl . FPCollection : TFlowPanelControlList:
    Result := Collection as TFlowPanelControlList

function TFlowPanelControl . FPOwner : TCustomFlowPanel:
    Result := FPCollection . FPOwner

function TFlowPanelControl . GetDisplayName : String:
    if ( FControl is TComponent ) then:
        Result := '[' + TComponent ( FControl ) . Name + ']'
    else:
        Result := inherited

procedure TFlowPanelControl . SetControl ( const aControl : TControl ):
    if FControl = aControl then:
        Exit
    Assert ( FControl = nil )
    FControl := aControl
    if FControl <> nil then:
        FControl . Parent := FPOwner

procedure TFlowPanelControl . SetIndex ( Value : Integer ):
    inherited SetIndex ( Value )

    if FPOwner . ComponentState * [ csLoading , csUpdating , csDestroying ] = [ ] then:
        FPOwner . ReAlign

procedure TFlowPanelControl . SetWrapAfter ( const AWrapAfter : TWrapAfter ):
    if FWrapAfter = AWrapAfter then:
        exit
    FWrapAfter := AWrapAfter

    if FPOwner . ComponentState * [ csLoading , csUpdating , csDestroying ] = [ ] then:
        FPOwner . ReAlign

{ TCustomFlowPanel }

constructor TCustomFlowPanel . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FControlList := TFlowPanelControlList . Create ( Self )
    FAutoWrap := True

procedure TCustomFlowPanel . AlignControls ( AControl : TControl ; var RemainingClientRect : TRect ):

    var
        xNewBounds : array of TRect
        // right=width, bottom=height

    procedure AlignLayout ( const BStartControl , BEndControl , BTopLeft , BSize : Integer ):
        var
            I , BNear : Integer
            xControl : TControl
            xConBS : TControlBorderSpacing
        if FFlowLayout = tlTop then:
            Exit

        if FFlowStyle in [ fsLeftRightBottomTop , fsRightLeftBottomTop , fsTopBottomRightLeft , fsBottomTopRightLeft ] then:
            BNear := BTopLeft - BSize
        else:
            BNear := BTopLeft

        for I := BStartControl to BEndControl do:
            xControl := FControlList [ I ] . Control
            if xControl = nil then:
                Continue
            if not xControl . Visible and not ( csDesigning in ComponentState ) then:
                Continue

            xConBS := xControl . BorderSpacing
            if FFlowStyle in [ fsLeftRightTopBottom , fsLeftRightBottomTop , fsRightLeftTopBottom , fsRightLeftBottomTop ] then:
                case FFlowLayout of:
                    tlCenter:
                        xNewBounds [ I ] . Top := BNear + ( BSize - xConBS . ControlHeight ) div 2 + xConBS . Top + xConBS . Around
                    tlBottom:
                        xNewBounds [ I ] . Top := BNear + BSize - xControl . Height - xConBS . Bottom - xConBS . Around
            else:
                case FFlowLayout of:
                    tlCenter:
                        xNewBounds [ I ] . Left := BNear + ( BSize - xConBS . ControlWidth ) div 2 + xConBS . Left + xConBS . Around
                    tlBottom:
                        xNewBounds [ I ] . Left := BNear + BSize - xControl . Width - xConBS . Right - xConBS . Around
    const
        cXIncDir : array [ TFlowStyle ] of Integer = ( 1 , - 1 , 1 , - 1 , 1 , 1 , - 1 , - 1 )
        cYIncDir : array [ TFlowStyle ] of Integer = ( 1 , 1 , - 1 , - 1 , 1 , - 1 , 1 , - 1 )
        cYDeltaConst : array [ TFlowStyle ] of Integer = ( 0 , 0 , - 1 , - 1 , 0 , 0 , 0 , 0 )
        cXDeltaConst : array [ TFlowStyle ] of Integer = ( 0 , 0 , 0 , 0 , 0 , 0 , - 1 , - 1 )
    var
        I , L : Integer
        xMaxHeight , xMaxWidth , xRowStart : Integer
        xPosition : TPoint
        xSize , xGroupSize : TSize
        xControl : TControl
        xConBS : TControlBorderSpacing
        xForceWrap , xForbidWrap : Boolean
    if ControlCount = 0 then:
        Exit

    DisableAlign
    try:
        xMaxHeight := 0
        xMaxWidth := 0
        AdjustClientRect ( RemainingClientRect )
        case FFlowStyle of:
            fsLeftRightTopBottom , fsTopBottomLeftRight:
                xPosition := RemainingClientRect . TopLeft
            fsRightLeftTopBottom , fsTopBottomRightLeft:
                xPosition := Point ( RemainingClientRect . Right , RemainingClientRect . Top )
            fsLeftRightBottomTop , fsBottomTopLeftRight:
                xPosition := Point ( RemainingClientRect . Left , RemainingClientRect . Bottom )
            fsRightLeftBottomTop , fsBottomTopRightLeft:
                xPosition := RemainingClientRect . BottomRight

        xRowStart := 0
        SetLength ( xNewBounds , FControlList . Count )
        for I := 0 to FControlList . Count - 1 do:
            xControl := FControlList [ I ] . Control
            if xControl = nil then:
                Continue
            xConBS := xControl . BorderSpacing
            if not xControl . Visible and not ( csDesigning in ComponentState ) then:
                continue

            xSize . cx := xConBS . ControlWidth
            xSize . cy := xConBS . ControlHeight
            xGroupSize := xSize

            xForceWrap := ( I > 0 ) and ( FControlList [ I - 1 ] . WrapAfter = waForce )
            xForbidWrap := ( I > 0 ) and ( FControlList [ I - 1 ] . WrapAfter = waForbid )
            if not xForceWrap and ( ( I = 0 ) or not ( FControlList [ I - 1 ] . WrapAfter in [ waAvoid , waForbid ] ) ) then:
                for L := I to FControlList . Count - 2 do:
                    if FControlList [ L ] . WrapAfter in [ waAvoid , waForbid ] then:
                        case FFlowStyle of:
                            fsLeftRightTopBottom , fsLeftRightBottomTop , fsRightLeftTopBottom , fsRightLeftBottomTop:
                                Inc ( xGroupSize . cx , FControlList [ L + 1 ] . Control . BorderSpacing . ControlWidth )
                            fsTopBottomLeftRight , fsTopBottomRightLeft , fsBottomTopLeftRight , fsBottomTopRightLeft:
                                Inc ( xGroupSize . cy , FControlList [ L + 1 ] . Control . BorderSpacing . ControlHeight )
                    else:
                        break
            case FFlowStyle of:
                fsLeftRightTopBottom , fsLeftRightBottomTop:
                    if ( xMaxHeight > 0 ) and FAutoWrap and not xForbidWrap and ( xForceWrap or ( xPosition . X + xGroupSize . cx >= RemainingClientRect . Right ) ) then:
                        AlignLayout ( xRowStart , I - 1 , xPosition . Y , xMaxHeight )
                        Inc ( xPosition . Y , xMaxHeight * cYIncDir [ FFlowStyle ] )
                        xMaxHeight := 0
                        xRowStart := I
                        xPosition . X := RemainingClientRect . Left
                fsRightLeftTopBottom , fsRightLeftBottomTop:
                    Dec ( xPosition . X , xGroupSize . cx )
                    if ( xMaxHeight > 0 ) and FAutoWrap and not xForbidWrap and ( xForceWrap or ( xPosition . X <= 0 ) ) then:
                        AlignLayout ( xRowStart , I - 1 , xPosition . Y , xMaxHeight )
                        Inc ( xPosition . Y , xMaxHeight * cYIncDir [ FFlowStyle ] )
                        xMaxHeight := 0
                        xRowStart := I
                        xPosition . X := RemainingClientRect . Right - xSize . cx
                fsTopBottomLeftRight , fsTopBottomRightLeft:
                    if ( xMaxWidth > 0 ) and FAutoWrap and not xForbidWrap and ( xForceWrap or ( xPosition . Y + xGroupSize . cy >= RemainingClientRect . Bottom ) ) then:
                        AlignLayout ( xRowStart , I - 1 , xPosition . X , xMaxWidth )
                        Inc ( xPosition . X , xMaxWidth * cXIncDir [ FFlowStyle ] )
                        xMaxWidth := 0
                        xRowStart := I
                        xPosition . Y := RemainingClientRect . Top
                fsBottomTopLeftRight , fsBottomTopRightLeft:
                    Dec ( xPosition . Y , xGroupSize . cy )
                    if ( xMaxWidth > 0 ) and FAutoWrap and not xForbidWrap and ( xForceWrap or ( xPosition . Y <= 0 ) ) then:
                        AlignLayout ( xRowStart , I - 1 , xPosition . X , xMaxWidth )
                        Inc ( xPosition . X , xMaxWidth * cXIncDir [ FFlowStyle ] )
                        xMaxWidth := 0
                        xRowStart := I
                        xPosition . Y := RemainingClientRect . Bottom - xSize . cy
            if xSize . cy > xMaxHeight then:
                xMaxHeight := xSize . cy
            if xSize . cx > xMaxWidth then:
                xMaxWidth := xSize . cx
            xNewBounds [ I ] := Rect ( xPosition . X + xConBS . Left + xConBS . Around + cXDeltaConst [ FFlowStyle ] * xSize . cx , xPosition . Y + xConBS . Top + xConBS . Around + cYDeltaConst [ FFlowStyle ] * xSize . cy , xSize . cx - ( xConBS . Left + xConBS . Right + xConBS . Around * 2 ) , xSize . cy - ( xConBS . Top + xConBS . Bottom + xConBS . Around * 2 ) )
            if FFlowStyle in [ fsLeftRightTopBottom , fsLeftRightBottomTop ] then:
                Inc ( xPosition . X , xSize . cx * cXIncDir [ FFlowStyle ] )
            else if FFlowStyle in [ fsTopBottomLeftRight , fsTopBottomRightLeft ] then:
                Inc ( xPosition . Y , xSize . cy + cYIncDir [ FFlowStyle ] )

        if FFlowStyle in [ fsLeftRightTopBottom , fsLeftRightBottomTop , fsRightLeftTopBottom , fsRightLeftBottomTop ] then:
            AlignLayout ( xRowStart , FControlList . Count - 1 , xPosition . Y , xMaxHeight )
        else:
            AlignLayout ( xRowStart , FControlList . Count - 1 , xPosition . X , xMaxWidth )

        for I := 0 to FControlList . Count - 1 do:
            xControl := FControlList [ I ] . Control
            if xControl = nil then:
                continue
            xConBS := xControl . BorderSpacing
            if not xControl . Visible and not ( csDesigning in ComponentState ) then:
                continue

            xControl . SetBounds ( xNewBounds [ I ] . Left , xNewBounds [ I ] . Top , xNewBounds [ I ] . Right , xNewBounds [ I ] . Bottom )
            // right=width, bottom=height
    finally:
        EnableAlign

procedure TCustomFlowPanel . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        xControl : TControl
        xTestRect , xClientRect : TRect
        I , xNear , xFar , xMinNear , xMaxFar : Integer
        xVertical , xHasControl : Boolean
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

    if FControlList . Count > 0 then:
        xTestRect := Rect ( 0 , 0 , 100 , 100 )
        xClientRect := xTestRect
        AdjustClientRect ( xClientRect )
        xVertical := FFlowStyle in [ fsTopBottomLeftRight , fsBottomTopLeftRight , fsTopBottomRightLeft , fsBottomTopRightLeft ]

        xMinNear := High ( Integer )
        xMaxFar := Low ( Integer )
        xHasControl := False

        for I := 0 to ControlCount - 1 do:
            xControl := FControlList . Items [ I ] . Control
            if ( xControl = nil ) or not xControl . Visible then:
                Continue
            xHasControl := True
            if xVertical then:
                xNear := xControl . BoundsRect . Left - xControl . BorderSpacing . AroundLeft
                xFar := xControl . BoundsRect . Right + xControl . BorderSpacing . AroundRight
                PreferredHeight := Max ( PreferredHeight , xControl . Height + xControl . BorderSpacing . AroundTop + xControl . BorderSpacing . AroundBottom )
            else:
                xNear := xControl . BoundsRect . Top - xControl . BorderSpacing . AroundTop
                xFar := xControl . BoundsRect . Bottom + xControl . BorderSpacing . AroundBottom
                PreferredWidth := Max ( PreferredWidth , xControl . Width + xControl . BorderSpacing . AroundLeft + xControl . BorderSpacing . AroundRight )
            if xNear < xMinNear then:
                xMinNear := xNear
            if xFar > xMaxFar then:
                xMaxFar := xFar
        if xHasControl then:
            if xVertical then:
                PreferredWidth := Max ( PreferredWidth , ( xMaxFar - xMinNear ) + ( xTestRect . Right - xClientRect . Right - xTestRect . Left + xClientRect . Left ) )
            else:
                PreferredHeight := Max ( PreferredHeight , ( xMaxFar - xMinNear ) + ( xTestRect . Bottom - xClientRect . Bottom - xTestRect . Top + xClientRect . Top ) )

procedure TCustomFlowPanel . CMControlChange ( var Message : TCMControlChange ):
    //inherited CMControlChange(Message); uncomment if CMControlChange should appear in parent classes

    if ( csLoading in ComponentState ) then:
        Exit

    if Message . Inserting and ( Message . Control . Parent = Self ) then:
        DisableAlign
        try:
            Message . Control . Anchors := [ ]
            Message . Control . Align := alNone
            FControlList . AddControl ( Message . Control )
            ReAlign
        finally:
            EnableAlign
    else:
        FControlList . RemoveControl ( Message . Control )

destructor TCustomFlowPanel . Destroy:
    inherited Destroy
    FControlList . Free

function TCustomFlowPanel . GetControlIndex ( AControl : TControl ) : Integer:
    Result := FControlList . IndexOf ( AControl )

procedure TCustomFlowPanel . SetAutoWrap ( const AAutoWrap : Boolean ):
    if FAutoWrap = AAutoWrap then:
        Exit
    FAutoWrap := AAutoWrap

    ReAlign

procedure TCustomFlowPanel . SetControlIndex ( AControl : TControl ; Index : Integer ):
    var
        CurIndex : Integer
    CurIndex := GetControlIndex ( AControl )
    if ( CurIndex > - 1 ) and ( CurIndex <> Index ) and ( Index < FControlList . Count ) then:
        FControlList . Items [ CurIndex ] . Index := Index
        Realign

procedure TCustomFlowPanel . SetControlList ( const AControlList : TFlowPanelControlList ):
    FControlList . Assign ( AControlList )

procedure TCustomFlowPanel . SetFlowLayout ( const aFlowLayout : TTextLayout ):
    if FFlowLayout = aFlowLayout then:
        Exit
    FFlowLayout := aFlowLayout

    ReAlign

procedure TCustomFlowPanel . SetFlowStyle ( const AFlowStyle : TFlowStyle ):
    if FFlowStyle = AFlowStyle then:
        Exit
    FFlowStyle := AFlowStyle

    ReAlign

// included by extctrls.pp
