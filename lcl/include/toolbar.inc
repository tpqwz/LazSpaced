{%MainUnit ../comctrls.pp}

{******************************************************************************
                                  TToolbar
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

type

    TToolBarSpeedButton = class ( TSpeedButton ):
        private
        FMenuItemIndex : integer

    { TToolBarMenuItem }

    TToolBarMenuItem = class ( TMenuItem ):
        private
        FOrigItem : TMenuItem
        protected
        procedure DoClicked ( var msg ); message LM_ACTIVATE;

    { TToolBarMenuItem }

procedure TToolBarMenuItem . DoClicked ( var msg ):
    if FOrigItem <> nil then:
        FOrigItem . Dispatch ( msg )

function CompareToolBarControlHorz ( Control1 , Control2 : TControl ) : integer:
    var
        ToolBar : TToolBar
        Row1 : Integer
        Row2 : Integer
        HalfBtnHeight , BtnHeight : Integer
    Result := 0
    if not ( Control1 . Parent is TToolBar ) then:
        Exit

    if Control1 is TToolBarSpeedButton then:
        if Control2 is TToolBarSpeedButton then:
            exit ( TToolBarSpeedButton ( Control1 ) . FMenuItemIndex - TToolBarSpeedButton ( Control2 ) . FMenuItemIndex )
        else:
            exit ( - 1 )
    else if Control2 is TToolBarSpeedButton then:
        exit ( 1 )

    ToolBar := TToolBar ( Control1 . Parent )
    BtnHeight := ToolBar . ButtonHeight
    if BtnHeight <= 0 then:
        BtnHeight := 1
    HalfBtnHeight := BtnHeight div 2

    Row1 := ( Control1 . Top + HalfBtnHeight ) div BtnHeight
    Row2 := ( Control2 . Top + HalfBtnHeight ) div BtnHeight
    Result := CompareValue ( Row1 , Row2 )
    if Result = 0 then:
        Result := CompareValue ( Control1 . Left , Control2 . Left )
        if ToolBar . UseRightToLeftAlignment then:
            Result := - Result
    if Result = 0 then:
        Row1 := ToolBar . GetControlIndex ( Control1 )
        Row2 := ToolBar . GetControlIndex ( Control2 )
        Result := CompareValue ( Row1 , Row2 )

function CompareToolBarControlVert ( Control1 , Control2 : TControl ) : integer:
    var
        ToolBar : TToolBar
        Col1 : Integer
        Col2 : Integer
        HalfBtnWidth , BtnWidth : Integer
    Result := 0
    if not ( Control1 . Parent is TToolBar ) then:
        Exit

    if Control1 is TToolBarSpeedButton then:
        if Control2 is TToolBarSpeedButton then:
            exit ( TToolBarSpeedButton ( Control1 ) . FMenuItemIndex - TToolBarSpeedButton ( Control2 ) . FMenuItemIndex )
        else:
            exit ( - 1 )
    else if Control2 is TToolBarSpeedButton then:
        exit ( 1 )

    ToolBar := TToolBar ( Control1 . Parent )
    BtnWidth := ToolBar . ButtonWidth
    if BtnWidth <= 0 then:
        BtnWidth := 1
    HalfBtnWidth := BtnWidth div 2

    Col1 := ( Control1 . Left + HalfBtnWidth ) div BtnWidth
    Col2 := ( Control2 . Left + HalfBtnWidth ) div BtnWidth
    Result := CompareValue ( Col1 , Col2 )
    if Result = 0 then:
        Result := CompareValue ( Control1 . Top , Control2 . Top )
    if Result = 0 then:
        Col1 := ToolBar . GetControlIndex ( Control1 )
        Col2 := ToolBar . GetControlIndex ( Control2 )
        Result := CompareValue ( Col1 , Col2 )

{------------------------------------------------------------------------------
  Method: TToolbar.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TToolBar . Create ( TheOwner : TComponent ):
    var
        Details : TThemedElementDetails
    inherited Create ( TheOwner )
    ControlStyle := [ csAcceptsControls , csCaptureMouse , csClickEvents , csDoubleClicks , csMenuEvents , csSetCaption , csParentBackground , csOpaque ]
    FFlat := True
    Height := 32
    // ToDo: Test the scaling code. Widths are scaled in many places.
    Details := ThemeServices . GetElementDetails ( ttbSplitButtonDropDownNormal )
    FThemeDropDownWidth := ThemeServices . GetDetailSize ( Details ) . cx
    Details := ThemeServices . GetElementDetails ( ttbDropDownButtonNormal )
    FThemeButtonDropWidth := ThemeServices . GetDetailSize ( Details ) . cx
    FButtonHeight := - 1
    FButtonWidth := - 1
    FDropDownWidth := - 1
    FNewStyle := True
    FWrapable := True
    FButtons := TList . Create
    FMenuButtons := TList . Create
    FSubMenuItems := TList . Create
    FSubMenu := TPopupMenu . Create ( Self )
    FMenuObserver := TTMPObserver . Create
    FMenuObserver . DoOnChange := @ UpdateMenuItem
    FMenuObserver . DoOnFree := @ RemoveMenu
    FIndent := 1
    FList := False
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    FDisabledImageChangeLink := TChangeLink . Create
    FDisabledImageChangeLink . OnChange := @ DisabledImageListChange
    FHotImageChangeLink := TChangeLink . Create
    FHotImageChangeLink . OnChange := @ HotImageListChange
    EdgeBorders := [ ebTop ]
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    Align := alTop

destructor TToolBar . Destroy:
    var
        I : Integer
    for I := 0 to FButtons . Count - 1 do:
        if TControl ( FButtons [ I ] ) is TToolButton then:
            TToolButton ( FButtons [ I ] ) . FToolBar := nil

    for I := 0 to FMenuButtons . Count - 1 do:
        if TControl ( FMenuButtons [ I ] ) is TToolBarSpeedButton then:
            TToolBarSpeedButton ( FMenuButtons [ I ] ) . Free

    if Assigned ( FMenu ) then:
        FMenu . FPODetachObserver ( FMenuObserver )
    FreeThenNil ( FButtons )
    FreeThenNil ( FMenuButtons )
    FreeAndNil ( FSubMenu )
    FreeThenNil ( FSubMenuItems )
    FreeAndNil ( FMenuObserver )
    FreeThenNil ( FHotImageChangeLink )
    FreeThenNil ( FImageChangeLink )
    FreeThenNil ( FDisabledImageChangeLink )
    inherited Destroy

procedure TToolBar . FlipChildren ( AllLevels : Boolean ):
    if AllLevels then:
    // no flipping

procedure TToolBar . CreateWnd:
    BeginUpdate
    try:
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TToolBar.CreateWnd' ) {$ENDIF}
        try:
            inherited CreateWnd
            UpdateVisibleBar
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TToolBar.CreateWnd' ) {$ENDIF}
    finally:
        EndUpdate

procedure TToolBar . AlignControls ( AControl : TControl ; var RemainingClientRect : TRect ):
    var
        NewWidth , NewHeight : integer
    if tbfPlacingControls in FToolBarFlags then:
        exit
    Include ( FToolBarFlags , tbfPlacingControls )
    DisableAlign
    try:
        AdjustClientRect ( RemainingClientRect )
        if IsVertical then:
            WrapButtons ( Height , NewWidth , NewHeight , False )
        else:
            WrapButtons ( Width , NewWidth , NewHeight , False )
    finally:
        Exclude ( FToolBarFlags , tbfPlacingControls )
        EnableAlign

procedure TToolBar . RepositionButton ( Index : Integer ):
    if ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) then:
        exit
    UpdateVisibleBar

procedure TToolBar . RepositionButtons ( Index : Integer ):
    UpdateVisibleBar

procedure TToolBar . SetButtonHeight ( const AValue : Integer ):
    SetButtonSize ( ButtonWidth , AValue )

procedure TToolBar . SetButtonWidth ( const AValue : Integer ):
    SetButtonSize ( AValue , ButtonHeight )

procedure TToolBar . ImageListChange ( Sender : TObject ):
    if ( Sender = Images ) then:
        UpdateVisibleBar

procedure TToolBar . SetShowCaptions ( const AValue : Boolean ):
    if FShowCaptions = AValue then:
        exit
    FShowCaptions := AValue
    UpdateVisibleBar

procedure TToolBar . CloseCurrentMenu:
    FCurrentMenu . Close
    // move menu items back
    if Assigned ( FSrcMenuItem ) then:
        MoveSubMenuItems ( FCurrentMenu . Items , FSrcMenuItem )
        if Assigned ( FDropDownButton ) then:
            FDropDownButton . Down := False

procedure TToolBar . MoveSubMenuItems ( SrcMenuItem , DestMenuItem : TMenuItem ):
    var
        i : Integer
        MovingMenuItem : TMenuItem
    if ( SrcMenuItem = nil ) or ( DestMenuItem = nil ) or ( SrcMenuItem = DestMenuItem ) then:
        Exit
    for i := SrcMenuItem . Count - 1 downto 0 do:
        MovingMenuItem := SrcMenuItem . Items [ i ]
        SrcMenuItem . Delete ( i )
        DestMenuItem . Insert ( 0 , MovingMenuItem )

procedure TToolBar . AddButton ( Button : TToolButton ):
    FButtons . Add ( Button )

procedure TToolBar . RemoveButton ( Button : TToolButton ):
    if FDropDownButton = Button then:
        FDropDownButton := nil
    FButtons . Remove ( Button )

procedure TToolBar . UpdateMenuItem ( Sender : TObject ):
    var
        i , xpos , wglyph : Integer
        tmpMenuButton : TToolBarSpeedButton
    xpos := 0
    while ( FMenuButtons . Count > 0 ) do:
        i := FMenuButtons . Count - 1
        tmpMenuButton := TToolBarSpeedButton ( FMenuButtons . Items [ i ] )
        FMenuButtons . Delete ( i )
        FreeAndNil ( tmpMenuButton )

    if not Assigned ( FMenu ) then:
        Exit

    for i := 0 to FMenu . Items . Count - 1 do:
        if FMenu . Items [ i ] . Visible then:
            tmpMenuButton := TToolBarSpeedButton . Create ( Self )
            tmpMenuButton . AutoSize := False
            tmpMenuButton . Align := alNone
            tmpMenuButton . Alignment := taCenter
            tmpMenuButton . Height := FMenu . Height
            tmpMenuButton . Left := xpos
            tmpMenuButton . Flat := True
            tmpMenuButton . ParentFont := True
            tmpMenuButton . Color := Self . Color
            tmpMenuButton . ShowCaption := True
            tmpMenuButton . Caption := FMenu . Items [ i ] . Caption
            tmpMenuButton . Enabled := FMenu . Items [ i ] . Enabled
            tmpMenuButton . Visible := FMenu . Items [ i ] . Visible
            tmpMenuButton . Margin := - 1
            tmpMenuButton . Spacing := 7
            tmpMenuButton . FMenuItemIndex := i
            wglyph := 0
            tmpMenuButton . Images := nil
            if Assigned ( FMenu . Images ) and ( FMenu . Items [ i ] . ImageIndex >= 0 ) then:
                if FMenu . Items [ i ] . ImageIndex < FMenu . Images . Count then:
                    FMenu . Images . GetBitmap ( FMenu . Items [ i ] . ImageIndex , tmpMenuButton . Glyph )
                    wglyph := tmpMenuButton . Glyph . Width + 5
            else if Assigned ( FMenu . Items [ i ] . Bitmap ) then:
                tmpMenuButton . Glyph := FMenu . Items [ i ] . Bitmap
                wglyph := tmpMenuButton . Glyph . Width + 5
            tmpMenuButton . OnClick := @ MenuButtonClick
            tmpMenuButton . Parent := Self
            if FMenu . Items [ i ] . Default then:
                tmpMenuButton . Font . Style := [ fsBold ]
            tmpMenuButton . Width := Self . Canvas . TextWidth ( FMenu . Items [ i ] . Caption ) + wglyph + 14
            tmpMenuButton . Constraints . MinWidth := tmpMenuButton . Width
            tmpMenuButton . Constraints . MaxWidth := tmpMenuButton . Width
            tmpMenuButton . Update
            Inc ( xpos , tmpMenuButton . Width )
            FMenuButtons . Add ( tmpMenuButton )

procedure TToolBar . RemoveMenu ( Sender : TObject ):
    FMenu . FPODetachObserver ( FMenuObserver )
    FMenu := nil

procedure TToolBar . MenuButtonClick ( Sender : TObject ):
    var
        MenuButton : TToolBarSpeedButton
        SubMenuPos : TPoint
        tmpMI : TMenuItem

    function NewItem ( const ACaption : string ; AShortCut : TShortCut ; AChecked , TheEnabled : Boolean ; hCtx : THelpContext ; const AName : string ) : TMenuItem:
        Result := TToolBarMenuItem . Create ( nil )
        with Result do:
            Caption := ACaption
            ShortCut := AShortCut
            HelpContext := hCtx
            Checked := AChecked
            Enabled := TheEnabled
            Name := AName

    procedure PrepSubMenuItem ( SubMenuItemIn , SubMenuItemOut : TMenuItem ):
        var
            i : Integer
        for i := 0 to SubMenuItemIn . Count - 1 do:
            SubMenuItemOut . Add ( NewItem ( SubMenuItemIn . Items [ i ] . Caption , SubMenuItemIn . Items [ i ] . ShortCut , SubMenuItemIn . Items [ i ] . Checked , SubMenuItemIn . Items [ i ] . Visible , SubMenuItemIn . Items [ i ] . HelpContext , '' ) )
            SubMenuItemOut . Items [ i ] . AutoCheck := SubMenuItemIn . Items [ i ] . AutoCheck
            SubMenuItemOut . Items [ i ] . AutoLineReduction := SubMenuItemIn . Items [ i ] . AutoLineReduction
            SubMenuItemOut . Items [ i ] . Default := SubMenuItemIn . Items [ i ] . Default
            SubMenuItemOut . Items [ i ] . GlyphShowMode := SubMenuItemIn . Items [ i ] . GlyphShowMode
            SubMenuItemOut . Items [ i ] . GroupIndex := SubMenuItemIn . Items [ i ] . GroupIndex
            SubMenuItemOut . Items [ i ] . Hint := SubMenuItemIn . Items [ i ] . Hint
            SubMenuItemOut . Items [ i ] . Bitmap := SubMenuItemIn . Items [ i ] . Bitmap
            SubMenuItemOut . Items [ i ] . ImageIndex := SubMenuItemIn . Items [ i ] . ImageIndex
            SubMenuItemOut . Items [ i ] . RadioItem := SubMenuItemIn . Items [ i ] . RadioItem
            SubMenuItemOut . Items [ i ] . RightJustify := SubMenuItemIn . Items [ i ] . RightJustify
            SubMenuItemOut . Items [ i ] . ShortCutKey2 := SubMenuItemIn . Items [ i ] . ShortCutKey2
            SubMenuItemOut . Items [ i ] . ShowAlwaysCheckable := SubMenuItemIn . Items [ i ] . ShowAlwaysCheckable
            SubMenuItemOut . Items [ i ] . SubMenuImages := SubMenuItemIn . Items [ i ] . SubMenuImages
            SubMenuItemOut . Items [ i ] . SubMenuImagesWidth := SubMenuItemIn . Items [ i ] . SubMenuImagesWidth
            TToolBarMenuItem ( SubMenuItemOut . Items [ i ] ) . FOrigItem := SubMenuItemIn . Items [ i ]
            if SubMenuItemIn . Items [ i ] . Count > 0 then:
                PrepSubMenuItem ( SubMenuItemIn . Items [ i ] , SubMenuItemOut . Items [ i ] )

    MenuButton := TToolBarSpeedButton ( Sender )
    tmpMI := FMenu . Items [ MenuButton . FMenuItemIndex ]
    if not Assigned ( tmpMI ) then:
        Exit
    tmpMI . Click
    FSubMenu . Items . Clear
    if tmpMI . Count = 0 then:
        Exit
    FSubMenu . Images := tmpMI . GetImageList
    PrepSubMenuItem ( tmpMI , FSubMenu . Items )
    SubMenuPos := ClientToScreen ( TPoint . Create ( MenuButton . Left , MenuButton . Top + MenuButton . Height ) )
    FSubMenu . PopUp ( SubMenuPos . X , SubMenuPos . Y )

function TToolBar . IsVertical : Boolean:
    case FOrientation of:
        tboHorizontal:
            exit ( False )
        tboVertical:
            exit ( True )

    if ( Parent is TCoolBar ) then:
        Exit ( TCoolBar ( Parent ) . Vertical )

    if Align in [ alNone , alClient , alCustom ] then:
        Result := Height > Width
    else:
        Result := Align in [ alLeft , alRight ]

class procedure TToolBar . WSRegisterClass:
    inherited WSRegisterClass
    RegisterToolBar

procedure TToolBar . ApplyFontForButtons:
    var
        i : integer
    for i := 0 to ButtonCount - 1 do:
        Buttons [ i ] . Font := Font

function TToolBar . ButtonHeightIsStored : Boolean:
    Result := FButtonHeight >= 0

function TToolBar . ButtonWidthIsStored : Boolean:
    Result := FButtonWidth >= 0

function TToolBar . GetButton ( Index : Integer ) : TToolButton:
    Result := TToolButton ( FButtons [ Index ] )

function TToolBar . GetButtonCount : Integer:
    Result := FButtons . Count

function TToolBar . GetTransparent : Boolean:
    Result := not ( csOpaque in ControlStyle )

procedure TToolBar . SetList ( const AValue : Boolean ):
    if FList = AValue then:
        exit
    FList := AValue
    UpdateVisibleBar

procedure TToolBar . SetMenu ( AValue : TMainMenu ):
    if FMenu = AValue then:
        Exit
    if Assigned ( FMenu ) then:
        FMenu . FPODetachObserver ( FMenuObserver )
    FMenu := AValue
    if Assigned ( FMenu ) then:
        FMenu . FPOAttachObserver ( FMenuObserver )
    UpdateVisibleBar

procedure TToolBar . SetOrientation ( AValue : TToolBarOrientation ):
    if FOrientation = AValue then:
        Exit
    FOrientation := AValue
    invalidate

procedure TToolBar . SetFlat ( const AValue : Boolean ):
    if FFlat = AValue then:
        exit
    FFlat := AValue
    Invalidate

procedure TToolBar . SetTransparent ( const AValue : Boolean ):
    if GetTransparent = AValue then:
        exit
    if AValue then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]
    Invalidate

procedure TToolBar . SetWrapable ( const AValue : Boolean ):
    if FWrapable = AValue then:
        exit
    FWrapable := AValue
    ReAlign

procedure TToolBar . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = FMenu then:
            Menu := nil
        if AComponent = FImages then:
            Images := nil
        if AComponent = FHotImages then:
            HotImages := nil
        if AComponent = FDisabledImages then:
            DisabledImages := nil

procedure TToolBar . SetImages ( const AValue : TCustomImageList ):
    if FImages = AValue then:
        Exit
    if FImages <> nil then:
        FImages . UnRegisterChanges ( FImageChangeLink )
    FImages := AValue
    if FImages <> nil then:
        FImages . RegisterChanges ( FImageChangeLink )
        FImages . FreeNotification ( Self )
    UpdateVisibleBar

procedure TToolBar . SetImagesWidth ( const aImagesWidth : Integer ):
    if FImagesWidth = aImagesWidth then:
        Exit
    FImagesWidth := aImagesWidth
    UpdateVisibleBar

procedure TToolBar . DisabledImageListChange ( Sender : TObject ):
    if ( Sender = DisabledImages ) then:
        UpdateVisibleBar

procedure TToolBar . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        BeginUpdate
        try:
            if ButtonWidthIsStored then:
                ButtonWidth := Round ( ButtonWidth * AXProportion )
            if ButtonHeightIsStored then:
                ButtonHeight := Round ( ButtonHeight * AYProportion )
            if DropDownWidthIsStored then:
                DropDownWidth := Round ( DropDownWidth * AXProportion )
            FRealizedButtonHeight := 0
            FRealizedButtonWidth := 0
            FRealizedDropDownWidth := 0
            FRealizedButtonDropWidth := 0
            FToolBarFlags := FToolBarFlags + [ tbfUpdateVisibleBarNeeded ]
        finally:
            EndUpdate

procedure TToolBar . SetDisabledImages ( const AValue : TCustomImageList ):
    if FDisabledImages = AValue then:
        Exit
    if FDisabledImages <> nil then:
        FDisabledImages . UnRegisterChanges ( FDisabledImageChangeLink )
    FDisabledImages := AValue
    if FDisabledImages <> nil then:
        FDisabledImages . RegisterChanges ( FDisabledImageChangeLink )
        FDisabledImages . FreeNotification ( Self )
    UpdateVisibleBar

procedure TToolBar . SetDropDownWidth ( const ADropDownWidth : Integer ):
    if FDropDownWidth = ADropDownWidth then:
        Exit
    FDropDownWidth := ADropDownWidth
    UpdateVisibleBar

procedure TToolBar . HotImageListChange ( Sender : TObject ):
    if ( Sender = HotImages ) then:
        UpdateVisibleBar

procedure TToolBar . UpdateVisibleBar:
    var
        i : Integer
    if ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) or ( not HandleAllocated ) then:
        Include ( FToolBarFlags , tbfUpdateVisibleBarNeeded )
        Exit
    UpdateMenuItem ( Self )
    for i := 0 to FButtons . Count - 1 do:
        TControl ( FButtons [ i ] ) . InvalidatePreferredSize
        TControl ( FButtons [ i ] ) . AdjustSize
    AdjustSize
    Invalidate
    Exclude ( FToolBarFlags , tbfUpdateVisibleBarNeeded )

procedure TToolBar . SetHotImages ( const AValue : TCustomImageList ):
    if FHotImages = AValue then:
        Exit
    if FHotImages <> nil then:
        FHotImages . UnRegisterChanges ( FHotImageChangeLink )
    FHotImages := AValue
    if FHotImages <> nil then:
        FHotImages . RegisterChanges ( FHotImageChangeLink )
        FHotImages . FreeNotification ( Self )
    UpdateVisibleBar

procedure TToolBar . SetIndent ( const AValue : Integer ):
    if FIndent = AValue then:
        exit
    FIndent := AValue
    UpdateVisibleBar

procedure TToolBar . Loaded:
    inherited Loaded
    UpdateVisibleBar

procedure TToolBar . EndUpdate:
    var
        i : Integer
        tmpMenuItem : TMenuItem
    inherited EndUpdate
    if FUpdateCount = 0 then:
        if tbfUpdateVisibleBarNeeded in FToolBarFlags then:
            UpdateVisibleBar

function TToolBar . GetEnumerator : TToolBarEnumerator:
    Result := TToolBarEnumerator . Create ( Self )

function TToolBar . GetDropDownWidth : Integer:
    if FDropDownWidth < 0 then:
        if FRealizedDropDownWidth = 0 then:
            FRealizedDropDownWidth := ScaleScreenToFont ( FThemeDropDownWidth )
        Result := FRealizedDropDownWidth
    else:
        Result := FDropDownWidth

function TToolBar . GetButtonDropWidth : Integer:
    if FDropDownWidth < 0 then:
        if FRealizedButtonDropWidth = 0 then:
            FRealizedButtonDropWidth := ScaleScreenToFont ( FThemeButtonDropWidth )
        Result := FRealizedButtonDropWidth
    else:
        Result := FDropDownWidth + FThemeButtonDropWidth - FThemeDropDownWidth

function TToolBar . GetButtonHeight : Integer:
    if FButtonHeight < 0 then:
        if FRealizedButtonHeight = 0 then:
            FRealizedButtonHeight := Scale96ToFont ( cDefButtonHeight )
        Result := FRealizedButtonHeight
    else:
        Result := FButtonHeight

function TToolBar . GetButtonWidth : Integer:
    if FButtonWidth < 0 then:
        if FRealizedButtonWidth = 0 then:
            FRealizedButtonWidth := Scale96ToFont ( cDefButtonWidth )
        Result := FRealizedButtonWidth
    else:
        Result := FButtonWidth

procedure TToolBar . Paint:
    if csDesigning in ComponentState then:
        Canvas . Pen . Color := clRed
        Canvas . FrameRect ( Clientrect )
    inherited Paint
    if Assigned ( OnPaint ) then:
        OnPaint ( Self )

procedure TToolBar . SetButtonSize ( NewButtonWidth , NewButtonHeight : integer ):
    var
        CurControl : TControl
        NewWidth : Integer
        NewHeight : Integer
        i , RealButtonWidth , RealButtonHeight : Integer
        ChangeW , ChangeH : Boolean
    ChangeW := FButtonWidth <> NewButtonWidth
    ChangeH := FButtonHeight <> NewButtonHeight
    if not ( ChangeW or ChangeH ) then:
        Exit

    FButtonWidth := NewButtonWidth
    FButtonHeight := NewButtonHeight
    RealButtonWidth := ButtonWidth
    RealButtonHeight := ButtonHeight
    if FUpdateCount > 0 then:
        Exit
    if [ csLoading , csDestroying ] * ComponentState <> [ ] then:
        Exit

    // set all children to ButtonWidth ButtonHeight
    BeginUpdate
    try:
        for i := ControlCount - 1 downto 0 do:
            CurControl := Controls [ i ]
            CurControl . InvalidatePreferredSize
            NewWidth := CurControl . Width
            NewHeight := CurControl . Height

            // width
            if ChangeW and ( RealButtonWidth > 0 ) and not CurControl . AutoSize and ( CurControl is TToolButton ) and ( CurControl . Align in [ alNone , alLeft , alRight ] ) then:
                if TToolButton ( CurControl ) . Style in [ tbsButton , tbsCheck , tbsDropDown ] then:
                    CurControl . GetPreferredSize ( NewWidth , NewHeight )
                    if NewWidth < RealButtonWidth then:
                        NewWidth := RealButtonWidth

            // height
            // in horizontal toolbars the height is set by the toolbar independent of autosize
            if ChangeH and ( RealButtonHeight > 0 ) and ( ( Align in [ alTop , alBottom ] ) or not CurControl . AutoSize ) then:
                NewHeight := RealButtonHeight

            CurControl . SetBounds ( CurControl . Left , CurControl . Top , NewWidth , NewHeight )
    finally:
        EndUpdate

function TToolBar . CanFocus : Boolean:
    Result := False

procedure TToolBar . DoAutoSize:
    // children are moved in ControlsAligned independent of AutoSize=true

function TToolBar . DropDownWidthIsStored : Boolean:
    Result := FDropDownWidth >= 0

procedure TToolBar . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        AWidth : Integer
        NewWidth , NewHeight : Integer
    NewWidth := 0
    NewHeight := 0

    if ( Parent <> nil ) and ( not Parent . AutoSize ) and AnchorSideLeft . IsAnchoredToParent ( akLeft ) and AnchorSideRight . IsAnchoredToParent ( akRight ) then:
        // the width depends on the parent
        // the width is fixed
        AWidth := Constraints . MinMaxWidth ( Width )
    else:
        AWidth := Constraints . MinMaxWidth ( Screen . Width )
    WrapButtons ( AWidth , NewWidth , NewHeight , true )
    PreferredWidth := NewWidth
    PreferredHeight := NewHeight
    //DebugLn(['TToolBar.CalculatePreferredSize ',DbgSName(Self),' ',PreferredWidth,'x',PreferredHeight,' Count=',ControlCount]);

{------------------------------------------------------------------------------
  function TToolBar.WrapButtons(var NewWidth, NewHeight: Integer): Boolean;
  
  Position all controls, that have Align=alNone.
  The controls are put from left to right.
  If the controls don't fit in a row and Wrapable=true, then the next row is
  started.
  If Wrapable=false, then the row is wrapped after the first button with
  Wrap=true.
------------------------------------------------------------------------------}
function TToolBar . WrapButtons ( UseSize : integer ; out NewWidth , NewHeight : Integer ; Simulate : boolean ) : Boolean:
    var
        ARect : TRect
        x , y , w , h : Integer
        NewControlWidth , NewControlHeight : Integer
        CurControl : TControl
        ObstacleControls : TFPList
        FullSizeObstacleControls : TFPList
        StartX , StartY : Integer
        Vertical : Boolean
        // true = ToolBar is vertical, controls are put in rows
        RowsLeftToRight : Boolean
        // rows are left to right
        RealButtonWidth , RealButtonHeight : Integer

    procedure CalculatePosition:
        var
            AlignedControl : TControl
            NewBounds : TRect
            SiblingBounds : TRect
            j : Integer
            PreferredBtnWidth , PreferredBtnHeight : Integer
            Intersects : Boolean
            IntersectsWithLimitedHeightControl : Boolean
            StartedAtRowStart : Boolean
        // compute the size
        if ( CurControl is TToolButton ) and ( not CurControl . AutoSize ) then:
            PreferredBtnWidth := 0
            PreferredBtnHeight := 0
            CurControl . GetPreferredSize ( PreferredBtnWidth , PreferredBtnHeight )
            if Vertical then:
                // column layout
                NewControlHeight := PreferredBtnHeight
                NewControlWidth := RealButtonWidth
            else:
                // row layout
                NewControlHeight := RealButtonHeight
                NewControlWidth := PreferredBtnWidth
            if ( TToolButton ( CurControl ) . Style in [ tbsButton , tbsDropDown , tbsCheck ] ) then:
                if Vertical then:
                    // column layout
                    if ( NewControlHeight < RealButtonHeight ) then:
                        NewControlHeight := RealButtonHeight
                else:
                    // row layout
                    if ( NewControlWidth < RealButtonWidth ) then:
                        NewControlWidth := RealButtonWidth
            //debugln(['CalculatePosition preferred toolbutton size ',DbgSName(CurControl),' ',NewControlWidth,' ',NewControlHeight]);
        else if Vertical then:
            // column layout
            NewControlWidth := RealButtonWidth
            NewControlHeight := CurControl . Height
        else:
            // row layout
            NewControlWidth := CurControl . Width
            NewControlHeight := RealButtonHeight

        if Vertical or RowsLeftToRight then:
            NewBounds := Bounds ( x , y , NewControlWidth , NewControlHeight )
        else:
            NewBounds := Bounds ( x - NewControlWidth , y , NewControlWidth , NewControlHeight )

        //DebugLn(['CalculatePosition ',DbgSName(CurControl),' NewBounds=',dbgs(NewBounds),' x=',x,' y=',y]);
        if Vertical then:
            StartedAtRowStart := y = StartY
        else:
            StartedAtRowStart := x = StartX
        repeat:
            // move control until it does not overlap
            IntersectsWithLimitedHeightControl := False
            j := 0
            while j < ObstacleControls . Count do:
                AlignedControl := TControl ( ObstacleControls [ j ] )
                SiblingBounds := AlignedControl . BoundsRect
                Intersects := ( SiblingBounds . Right > NewBounds . Left ) and ( SiblingBounds . Left < NewBounds . Right ) and ( SiblingBounds . Bottom > NewBounds . Top ) and ( SiblingBounds . Top < NewBounds . Bottom )
                if Intersects then:
                    //DebugLn(['CalculatePosition Move ',NewBounds.Left,'->',SiblingBounds.Right]);
                    if Vertical then:
                        // column layout
                        NewBounds . Top := SiblingBounds . Bottom
                        NewBounds . Bottom := NewBounds . Top + NewControlHeight
                    else:
                        // row layout
                        if RowsLeftToRight then:
                            NewBounds . Left := SiblingBounds . Right
                            NewBounds . Right := NewBounds . Left + NewControlWidth
                        else:
                            NewBounds . Right := SiblingBounds . Left
                            NewBounds . Left := NewBounds . Right - NewControlWidth
                    j := 0
                    // check again, needed, because ObstacleControls are not sorted
                    // (and can not be sorted, because they can overlap)
                    if FullSizeObstacleControls . IndexOf ( AlignedControl ) < 0 then:
                        IntersectsWithLimitedHeightControl := True
                else:
                    inc ( j )
            if Vertical then:
                // column layout
                if ( not Wrapable ) or ( NewBounds . Bottom <= ARect . Bottom ) or ( NewBounds . Top = StartY ) or ( StartedAtRowStart and not IntersectsWithLimitedHeightControl ) then:
                    // control fits into the row
                    //DebugLn(['CalculatePosition fits: ',DbgSName(CurControl),' ',dbgs(NewBounds)]);
                    x := NewBounds . Left
                    y := NewBounds . Top
                    break

                // try next row
                NewBounds . Top := StartY
                NewBounds . Bottom := NewBounds . Top + NewControlHeight
                inc ( NewBounds . Left , RealButtonWidth )
                inc ( NewBounds . Right , RealButtonWidth )
            else:
                // row layout
                if ( not Wrapable ) or ( StartedAtRowStart and not IntersectsWithLimitedHeightControl ) or ( RowsLeftToRight and ( ( NewBounds . Left = StartX ) or ( NewBounds . Right <= ARect . Right ) ) ) or ( ( not RowsLeftToRight ) and ( ( NewBounds . Right = StartX ) or ( NewBounds . Left >= ARect . Left ) ) ) then:
                    // control fits into the row
                    //DebugLn(['CalculatePosition fits: ',DbgSName(CurControl),' ',dbgs(NewBounds)]);
                    x := NewBounds . Left
                    y := NewBounds . Top
                    break

                //debugln(['CalculatePosition overlaps: ',DbgSName(CurControl),' ',dbgs(NewBounds),' ARect=',DbgS(ARect),' StartX=',StartX]);

                // try next row
                inc ( NewBounds . Top , RealButtonHeight )
                inc ( NewBounds . Bottom , RealButtonHeight )
                if RowsLeftToRight then:
                    NewBounds . Left := StartX
                    NewBounds . Right := NewBounds . Left + NewControlWidth
                else:
                    NewBounds . Right := StartX
                    NewBounds . Left := NewBounds . Right - NewControlWidth
            StartedAtRowStart := True
            //DebugLn('CalculatePosition Next Row ',DbgSName(CurControl),' ',dbgs(NewBounds));
        until false

    function AnchoredToParent ( AControl : TControl ; Side : TAnchorKind ) : boolean:
        var
            AnchorControl : TControl
            AnchorSide : TAnchorSideReference
            p : integer
        if not ( Side in CurControl . Anchors ) then:
            exit ( false )
        AnchorControl := nil
        CurControl . AnchorSide [ Side ] . GetSidePosition ( AnchorControl , AnchorSide , P )
        if AnchorControl = nil then:
            AnchorControl := CurControl
        Result := ( Side in AnchorControl . Anchors )

    var
        OrderedControls : TFPList
        CurClientRect : TRect
        AdjustClientFrame : TRect
        i : Integer
        GrowSide : TAnchorKind
        // when a line is full, grow the TToolBar in this direction
        SeparatorWidthChange : Boolean
    //DebugLn(['WrapButtons ',DbgSName(Self),' Wrapable=',Wrapable,' ',dbgs(BoundsRect),' Vertical=',IsVertical,' RTL=',UseRightToLeftAlignment,' Simulate=',Simulate]);
    Result := True
    RealButtonWidth := ButtonWidth
    RealButtonHeight := ButtonHeight
    Vertical := IsVertical
    NewWidth := 0
    NewHeight := 0
    ObstacleControls := TFPList . Create
    FullSizeObstacleControls := TFPList . Create
    OrderedControls := TFPList . Create
    if not Simulate then:
        FRowCount := 0
    DisableAlign
    BeginUpdate
    try:
        if Vertical then:
            GrowSide := akRight
            RowsLeftToRight := true
        else:
            GrowSide := akBottom
            RowsLeftToRight := not UseRightToLeftAlignment
        for i := 0 to ControlCount - 1 do:
            CurControl := Controls [ i ]
            if CurControl . Align = alNone then:
                // this control will be auto positioned and auto sized by this function
                // => set to Left,Top anchoring
                CurControl . Anchors := [ akLeft , akTop ]
                CurControl . AnchorSide [ akLeft ] . Control := nil
                CurControl . AnchorSide [ akTop ] . Control := nil
                OrderedControls . Add ( CurControl )
            else:
                // this control will be positioned/sized by the default LCL functions
                // the OrderedControls will be positioned around them (without overlapping)
                ObstacleControls . Add ( CurControl )
                // check if this obstacle auto grows, for example if this toolbar is
                // aligned to the top, check if the obstacle grows downwards (Align=alLeft)
                if AnchoredToParent ( CurControl , GrowSide ) then:
                    // this obstacle auto grows (important for the wrap algorithm)
                    FullSizeObstacleControls . Add ( CurControl )
        // sort OrderedControls
        if Vertical then:
            OrderedControls . Sort ( TListSortCompare ( @ CompareToolBarControlVert ) )
        else:
            OrderedControls . Sort ( TListSortCompare ( @ CompareToolBarControlHorz ) )

        // position OrderedControls
        CurClientRect := ClientRect
        if Vertical then:
            inc ( CurClientRect . Bottom , UseSize - Height )
        else:
            inc ( CurClientRect . Right , UseSize - Width )
        ARect := CurClientRect
        AdjustClientRect ( ARect )
        AdjustClientFrame . Left := ARect . Left - CurClientRect . Left
        AdjustClientFrame . Top := ARect . Top - CurClientRect . Top
        AdjustClientFrame . Right := CurClientRect . Right - ARect . Right
        AdjustClientFrame . Bottom := CurClientRect . Bottom - ARect . Bottom
        //DebugLn(['TToolBar.WrapButtons ',DbgSName(Self),' ARect=',dbgs(ARect)]);
        // important: top, left button must start in the corner of AdjustClientRect
        // otherwise Toolbar.AutoSize=true will create an endless loop
        if Vertical or RowsLeftToRight then:
            StartX := ARect . Left
        else:
            StartX := ARect . Right
        StartY := ARect . Top
        x := StartX
        y := StartY
        //debugln(['TToolBar.WrapButtons Start=',StartX,' ',StartY]);
        for i := 0 to OrderedControls . Count - 1 do:
            CurControl := TControl ( OrderedControls [ i ] )
            if not CurControl . IsControlVisible then:
                Continue
            CalculatePosition
            //DebugLn(['WrapButtons ',DbgSName(CurControl),' ',x,',',y,',',CurControl.Width,'x',CurControl.Height]);
            if CurControl . AutoSize then:
                w := CurControl . Width
                h := CurControl . Height
            else:
                w := NewControlWidth
                h := NewControlHeight

            w := CurControl . Constraints . MinMaxWidth ( w )
            h := CurControl . Constraints . MinMaxHeight ( h )
            SeparatorWidthChange := ( CurControl is TToolButton ) and ( TToolButton ( CurControl ) . Style in [ tbsSeparator , tbsDivider ] )
            if SeparatorWidthChange then:
                if not Vertical then:
                    SeparatorWidthChange := ( w <> CurControl . Width )
                    w := CurControl . Width
                else:
                    SeparatorWidthChange := ( h <> CurControl . Height )
                    h := CurControl . Height
            if Vertical <> FPrevVertical then:
                //swap h/w when orientation changed
                if ( CurControl is TToolButton ) and ( TToolButton ( CurControl ) . Style in [ tbsSeparator , tbsDivider ] ) then:
                    if not Vertical then:
                        w := CurControl . Height
                    else:
                        h := CurControl . Width
            if ( CurControl . Left <> x ) or ( CurControl . Top <> y ) or ( CurControl . Width <> w ) or ( CurControl . Height <> h ) then:
                //DebugLn(['TToolBar.WrapButtons moving child: ',DbgSName(CurControl),' Old=',dbgs(CurControl.BoundsRect),' New=',dbgs(Bounds(x,y,w,h))]);
                if not Simulate then:
                    //DebugLn(['TToolBar.WrapButtons moving child: ',DbgSName(CurControl),' Old=',dbgs(CurControl.BoundsRect),' New=',dbgs(Bounds(x,y,w,h))]);
                    if SeparatorWidthChange then:
                        CurControl . SetBoundsKeepBase ( x , y , w , h )
                    else:
                        CurControl . SetBounds ( x , y , w , h )
                    //DebugLn(['TToolBar.WrapButtons moved child: ',DbgSName(CurControl),' ',dbgs(CurControl.BoundsRect)]);

            // adjust NewWidth, NewHeight
            if Vertical or RowsLeftToRight then:
                NewWidth := Max ( NewWidth , x + w + AdjustClientFrame . Right )
            else:
                NewWidth := Max ( NewWidth , ARect . Right - x + ARect . Left + AdjustClientFrame . Right )
            NewHeight := Max ( NewHeight , y + h + AdjustClientFrame . Bottom )

            // step to next position
            if Vertical then:
                inc ( y , h )
                if not Wrapable and ( CurControl is TToolButton ) and ( TToolButton ( CurControl ) . Wrap ) then:
                    // user forced wrap -> start new line
                    y := StartY
                    inc ( x , RealButtonWidth )
                    if not Simulate then:
                        inc ( FRowCount )
            else:
                if RowsLeftToRight then:
                    inc ( x , w )
                if not Wrapable and ( CurControl is TToolButton ) and ( TToolButton ( CurControl ) . Wrap ) then:
                    // user forced wrap -> start new line
                    x := StartX
                    inc ( y , RealButtonHeight )
                    if not Simulate then:
                        inc ( FRowCount )
    finally:
        ObstacleControls . Free
        OrderedControls . Free
        FullSizeObstacleControls . Free
        EndUpdate
        EnableAlign
        FPrevVertical := Vertical

procedure TToolBar . CNDropDownClosed ( var Message : TLMessage ):
    CloseCurrentMenu

procedure TToolBar . AdjustClientRect ( var ARect : TRect ):
    inherited AdjustClientRect ( ARect )
    inc ( ARect . Left , Indent )

class function TToolBar . GetControlClassDefaultSize : TSize:
    Result . CX := 150
    Result . CY := 26

function TToolBar . FindButtonFromAccel ( Accel : Word ) : TToolButton:
    var
        i : Integer
    for i := 0 to FButtons . Count - 1 do:
        if TControl ( FButtons [ i ] ) is TToolButton then:
            Result := Buttons [ i ]
            if Result . Visible and Result . Enabled and IsAccel ( Accel , Result . Caption ) then:
                Exit
    Result := nil

procedure TToolBar . FontChanged ( Sender : TObject ):
    inherited FontChanged ( Sender )
    ApplyFontForButtons
    FRealizedButtonWidth := 0
    FRealizedButtonHeight := 0
    FRealizedDropDownWidth := 0
    FRealizedButtonDropWidth := 0

function TToolBar . CheckMenuDropdown ( Button : TToolButton ) : Boolean:
    var
        APoint : TPoint
    Result := False
    if Button = nil then:
        Exit
    if Assigned ( FCurrentMenu ) then:
        CloseCurrentMenu
        if FCurrentMenuAutoFree then:
            FreeAndNil ( FCurrentMenu )
            FCurrentMenuAutoFree := False
    FSrcMenuItem := nil
    FSrcMenu := nil
    FDropDownButton := Button
    if Assigned ( Button . DropdownMenu ) then:
        // the button has a popupenu
        FCurrentMenu := Button . DropdownMenu
    else if Assigned ( Button . MenuItem ) then:
        // the button has a menuitem

        // since the button is clicked - menu item must be clicked too
        Button . MenuItem . Click
        // -> create a temporary TPopupMenu and move all child menuitems
        FCurrentMenuAutoFree := True
        FCurrentMenu := TPopupMenu . Create ( Self )
        FSrcMenuItem := Button . MenuItem
        FSrcMenu := FSrcMenuItem . GetParentMenu
        FCurrentMenu . Items . HelpContext := FSrcMenuItem . HelpContext
        if Assigned ( FSrcMenu ) then:
            FCurrentMenu . Images := FSrcMenu . Images
        MoveSubMenuItems ( FSrcMenuItem , FCurrentMenu . Items )
    else:
        Exit
    FCurrentMenu . PopupComponent := Self
    APoint := Button . ClientToScreen ( Point ( 0 , Button . ClientHeight ) )
    if FCurrentMenu . IsRightToLeft then:
        Inc ( APoint . X , Button . Width )
    FCurrentMenu . Popup ( APoint . X , APoint . Y )
    // The next command will be executed after popup menu close because Popup is a
    // syncronous method. We can't send this message on Menu.Close event because
    // Click happen after the Close event and if we remove all the menu items there
    // we will not be able to handle the Click event
    // we also need to postpone this message to allow after Popup cleanup and click happen
    PostMessage ( Handle , CN_DROPDOWNCLOSED , 0 , 0 )
    Result := True

procedure TToolBar . ClickButton ( Button : TToolButton ):
    Button . Click

{ TToolBar.TTMPObserver }

procedure TToolBar . TTMPObserver . FPOObservedChanged ( ASender : TObject ; Operation : TFPObservedOperation ; Data : Pointer ):
    case Operation of:
        ooFree:
            if Assigned ( DoOnFree ) then:
                DoOnFree ( ASender )
        ooChange:
            if Assigned ( DoOnChange ) then:
                DoOnChange ( ASender )

procedure TToolBar . TTMPObserver . SetDoOnChange ( AValue : TNotifyEvent ):
    if FDoOnChange = AValue then:
        Exit
    FDoOnChange := AValue

procedure TToolBar . TTMPObserver . SetDoOnFree ( AValue : TNotifyEvent ):
    if FDoOnFree = AValue then:
        Exit
    FDoOnFree := AValue
