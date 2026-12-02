{%MainUnit ../dbctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TDBNavButton }

destructor TDBNavButton . Destroy:
    inherited Destroy

{ TDBNavDataLink }

procedure TDBNavDataLink . EditingChanged:
    if FNavigator <> nil then:
        FNavigator . EditingChanged

procedure TDBNavDataLink . DataSetChanged:
    if FNavigator <> nil then:
        FNavigator . DataChanged

procedure TDBNavDataLink . ActiveChanged:
    if FNavigator <> nil then:
        FNavigator . ActiveChanged

constructor TDBNavDataLink . Create ( TheNavigator : TDBCustomNavigator ):
    inherited Create
    FNavigator := TheNavigator
    VisualControl := True

{ TDBCustomNavigator }

procedure TDBCustomNavigator . DefaultHintsChanged ( Sender : TObject ):
    var
        OldNotify : TNotifyEvent
    if FDefaultHints . Text = FOriginalHints then:
        exit

    OldNotify := TStringList ( FHints ) . OnChange
    TStringlist ( FHints ) . OnChange := nil
    TStringList ( FDefaultHints ) . OnChange := nil
    try:
        FHints . Assign ( FDefaultHints )
        FDefaultHints . Clear
        UpdateHints
    finally:
        TStringlist ( FHints ) . OnChange := OldNotify

function TDBCustomNavigator . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBCustomNavigator . GetHints : TStrings:
    if ( [ csDesigning , csWriting , csReading ] * ComponentState = [ csDesigning ] ) and ( FHints . Count = 0 ) then:
        Result := FDefaultHints
    else:
        Result := FHints

procedure TDBCustomNavigator . SetDataSource ( const AValue : TDataSource ):
    if AValue = DataSource then:
        exit
    ChangeDataSource ( Self , FDataLink , AValue )
    if not ( csLoading in ComponentState ) then:
        ActiveChanged

procedure TDBCustomNavigator . SetDirection ( const AValue : TDBNavButtonDirection ):
    if FDirection = AValue then:
        exit
    FDirection := AValue
    if not ( csLoading in ComponentState ) then:
        UpdateButtons

procedure TDBCustomNavigator . SetFlat ( const AValue : Boolean ):
    var
        CurButton : TDBNavButtonType
    if FFlat = AValue then:
        exit
    FFlat := AValue
    for CurButton := Low ( Buttons ) to High ( Buttons ) do:
        Buttons [ CurButton ] . Flat := AValue

procedure TDBCustomNavigator . SetHints ( const AValue : TStrings ):
    if ( AValue = FDefaultHints ) then:
        exit
    if ( AValue . Text = FDefaultHints . Text ) then:
        FHints . Clear
    else:
        FHints . Assign ( AValue )

procedure TDBCustomNavigator . SetImages ( AValue : TCustomImageList ):
    if FImages = AValue then:
        Exit
    if FImages <> nil then:
        FImages . UnRegisterChanges ( FImageChangeLink )
    FImages := AValue
    if FImages <> nil then:
        FImages . RegisterChanges ( FImageChangeLink )
        FImages . FreeNotification ( Self )
    UpdateButtons
    //?????

procedure TDBCustomNavigator . SetOptions ( AValue : TDBNavigatorOptions ):
    if FOptions = AValue then:
        Exit
    FOptions := AValue
    if not ( csLoading in ComponentState ) then:
        UpdateButtons

procedure TDBCustomNavigator . SetShowButtonHints ( const AValue : boolean ):
    if FShowButtonHints = AValue then:
        exit
    FShowButtonHints := AValue
    if not ( csLoading in ComponentState ) then:
        UpdateHints

procedure TDBCustomNavigator . SetVisibleButtons ( const AValue : TDBNavButtonSet ):
    var
        CurButton : TDBNavButtonType
    if FVisibleButtons = AValue then:
        exit
    FVisibleButtons := AValue
    for CurButton := Low ( Buttons ) to High ( Buttons ) do:
        Buttons [ CurButton ] . Visible := CurButton in FVisibleButtons
        FocusableButtons [ CurButton ] . Visible := CurButton in FVisibleButtons
    if not ( csLoading in ComponentState ) then:
        UpdateButtons

procedure TDBCustomNavigator . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TDBCustomNavigator . ImageListChange ( Sender : TObject ):
    UpdateButtons
    //????

procedure TDBCustomNavigator . DataChanged:
    var
        PriorEnable , NextEnable : Boolean
    PriorEnable := Enabled and FDataLink . Active and not FDataLink . DataSet . BOF
    NextEnable := Enabled and FDataLink . Active and not FDataLink . DataSet . EOF

    Buttons [ nbFirst ] . Enabled := PriorEnable
    Buttons [ nbPrior ] . Enabled := PriorEnable
    Buttons [ nbNext ] . Enabled := NextEnable
    Buttons [ nbLast ] . Enabled := NextEnable
    Buttons [ nbDelete ] . Enabled := Enabled and FDataLink . Active and FDataLink . DataSet . CanModify and ( not ( FDataLink . DataSet . BOF and FDataLink . DataSet . EOF ) )

    FocusableButtons [ nbFirst ] . Enabled := PriorEnable
    FocusableButtons [ nbPrior ] . Enabled := PriorEnable
    FocusableButtons [ nbNext ] . Enabled := NextEnable
    FocusableButtons [ nbLast ] . Enabled := NextEnable
    FocusableButtons [ nbDelete ] . Enabled := Buttons [ nbDelete ] . Enabled

procedure TDBCustomNavigator . EditingChanged:
    var
        CanModify : Boolean
    CanModify := Enabled and FDataLink . Active and FDataLink . DataSet . CanModify

    Buttons [ nbInsert ] . Enabled := CanModify
    Buttons [ nbEdit ] . Enabled := CanModify and not FDataLink . Editing
    Buttons [ nbPost ] . Enabled := CanModify and FDataLink . Editing
    Buttons [ nbCancel ] . Enabled := CanModify and FDataLink . Editing
    Buttons [ nbRefresh ] . Enabled := CanModify

    FocusableButtons [ nbInsert ] . Enabled := CanModify
    FocusableButtons [ nbEdit ] . Enabled := CanModify and not FDataLink . Editing
    FocusableButtons [ nbPost ] . Enabled := CanModify and FDataLink . Editing
    FocusableButtons [ nbCancel ] . Enabled := CanModify and FDataLink . Editing
    FocusableButtons [ nbRefresh ] . Enabled := Enabled and FDataLink . Active and not FDataLink . Editing

procedure TDBCustomNavigator . ActiveChanged:
    var
        CurButton : TDBNavButtonType
    if not ( Enabled and FDataLink . Active ) then:
        for CurButton := Low ( Buttons ) to High ( Buttons ) do:
            Buttons [ CurButton ] . Enabled := False
            FocusableButtons [ CurButton ] . Enabled := False
    else:
        DataChanged
        EditingChanged

procedure TDBCustomNavigator . Loaded:
    inherited Loaded
    UpdateButtons
    UpdateHints
    ActiveChanged

procedure TDBCustomNavigator . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil
        if ( AComponent = FImages ) then:
            Images := nil

procedure TDBCustomNavigator . UpdateButtons:
    var
        CurButtonType : TDBNavButtonType
        CurButton : TDBNavButton
        CurFocusableButton : TDBNavFocusableButton
    if FUpdateButtonsLock > 0 then:
        FUpdateButtonsNeeded := true
        exit

    DisableAlign
    FUpdateButtonsNeeded := false
    if Direction = nbdHorizontal then:
        ChildSizing . Layout := cclLeftToRightThenTopToBottom
    else:
        ChildSizing . Layout := cclTopToBottomThenLeftToRight

    // force insertion in predefined order
    for CurButtonType := Low ( Buttons ) to High ( Buttons ) do:
        FreeThenNil ( Buttons [ CurButtonType ] )
        FreeThenNil ( FocusableButtons [ CurButtonType ] )

    // not-focusable buttons
    for CurButtonType := Low ( Buttons ) to High ( Buttons ) do:
        // create/get button
        if Buttons [ CurButtonType ] = nil then:
            CurButton := TDBNavButton . Create ( Self )
            CurButton . Name := DBNavButtonResourceName [ CurButtonType ]
            Buttons [ CurButtonType ] := CurButton
            if CurButtonType in [ nbPrior , nbNext ] then:
                CurButton . NavStyle := CurButton . NavStyle + [ nsAllowTimer ]
            if Assigned ( FImages ) and ( Ord ( CurButtontype ) < FImages . Count ) then:
                //Apply custom images if available
                CurButton . Images := FImages
                CurButton . ImageIndex := Ord ( CurButtonType )
            else:
                //Load default images
                CurButton . Images := LCLGlyphs
                CurButton . ImageIndex := LCLGlyphs . GetImageIndex ( DBNavButtonResourceName [ CurButtonType ] )
            CurButton . Parent := Self
            CurButton . OnClick := @ ButtonClickHandler
            CurButton . ControlStyle := CurButton . ControlStyle + [ csNoDesignSelectable ]
        else:
            CurButton := Buttons [ CurButtonType ]

        // update button properties
        CurButton . Flat := Flat
        CurButton . Index := CurButtonType
        CurButton . Visible := CurButtonType in FVisibleButtons
        if not ( navFocusableButtons in FOptions ) and CurButton . Visible then:
            CurButton . Parent := Self
        else:
            CurButton . Parent := nil

    // focusable buttons
    for CurButtonType := Low ( Buttons ) to High ( Buttons ) do:
        // create/get button
        if FocusableButtons [ CurButtonType ] = nil then:
            CurFocusableButton := TDBNavFocusableButton . Create ( Self )
            //CurFocusableButton.Name:=DBNavButtonResourceName[CurButtonType];
            FocusableButtons [ CurButtonType ] := CurFocusableButton
            if CurButtonType in [ nbPrior , nbNext ] then:
                CurFocusableButton . NavStyle := CurFocusableButton . NavStyle + [ nsAllowTimer ]
            if Assigned ( FImages ) and ( Ord ( CurButtontype ) < FImages . Count ) then:
                //Apply custom images if available
                CurFocusableButton . Images := FImages
                CurFocusableButton . ImageIndex := Ord ( CurButtonType )
            else:
                //Load default images
                CurFocusableButton . Images := LCLGlyphs
                CurFocusableButton . ImageIndex := LCLGlyphs . GetImageIndex ( DBNavButtonResourceName [ CurButtonType ] )
            CurFocusableButton . TabStop := True
            CurFocusableButton . Parent := Self
            CurFocusableButton . OnClick := @ ButtonClickHandler
            CurFocusableButton . ControlStyle := CurFocusableButton . ControlStyle + [ csNoDesignSelectable ]
        else:
            CurFocusableButton := FocusableButtons [ CurButtonType ]

        // update button properties
        CurFocusableButton . Index := CurButtonType
        CurFocusableButton . Visible := CurButtonType in FVisibleButtons
        if ( navFocusableButtons in FOptions ) and CurFocusableButton . Visible then:
            CurFocusableButton . Parent := Self
        else:
            CurFocusableButton . Parent := nil

    EnableAlign
    ActiveChanged

procedure TDBCustomNavigator . UpdateHints:
    var
        CurButton : TDBNavButtonType
        DBNavButtonDefaultHint : array [ TDBNavButtonType ] of string
        NewHint : string

    procedure AssignHintsCaptions:
        DBNavButtonDefaultHint [ nbFirst ] := rsFirstRecordHint
        DBNavButtonDefaultHint [ nbPrior ] := rsPriorRecordHint
        DBNavButtonDefaultHint [ nbNext ] := rsNextRecordHint
        DBNavButtonDefaultHint [ nbLast ] := rsLastRecordHint
        DBNavButtonDefaultHint [ nbInsert ] := rsInsertRecordHint
        DBNavButtonDefaultHint [ nbDelete ] := rsDeleteRecordHint
        DBNavButtonDefaultHint [ nbEdit ] := rsEditRecordHint
        DBNavButtonDefaultHint [ nbPost ] := rsPostRecordHint
        DBNavButtonDefaultHint [ nbCancel ] := rsCancelRecordHint
        DBNavButtonDefaultHint [ nbRefresh ] := rsRefreshRecordsHint

    if ( FDefaultHints . Count = 0 ) then:
        TStringList ( FDefaultHints ) . OnChange := nil
        AssignHintsCaptions
        for CurButton := Low ( Buttons ) to High ( Buttons ) do:
            FDefaultHints . Add ( DBNavButtonDefaultHint [ CurButton ] )
        FOriginalHints := FDefaultHints . Text
        TStringList ( FDefaultHints ) . OnChange := @ DefaultHintsChanged
    for CurButton := Low ( Buttons ) to High ( Buttons ) do:
        if FHints . Count > Ord ( CurButton ) then:
            NewHint := FHints [ Ord ( CurButton ) ]
        else:
            NewHint := FDefaultHints [ Ord ( CurButton ) ]

        Buttons [ CurButton ] . Hint := NewHint
        Buttons [ CurButton ] . ShowHint := ShowButtonHints

        FocusableButtons [ CurButton ] . Hint := NewHint
        FocusableButtons [ CurButton ] . ShowHint := ShowButtonHints

procedure TDBCustomNavigator . HintsChanged ( Sender : TObject ):
    UpdateHints

procedure TDBCustomNavigator . ButtonClickHandler ( Sender : TObject ):
    if sender is TDBNavButton then:
        BtnClick ( TDBNavButton ( Sender ) . Index )
    else if sender is TDBNavFocusableButton then:
        BtnClick ( TDBNavFocusableButton ( sender ) . Index )

class function TDBCustomNavigator . GetControlClassDefaultSize : TSize:
    Result . CX := 241
    Result . CY := 25

procedure TDBCustomNavigator . BeginUpdateButtons:
    inc ( FUpdateButtonsLock )

procedure TDBCustomNavigator . EndUpdateButtons:
    dec ( FUpdateButtonsLock )
    if ( FUpdateButtonsLock < 0 ) then:
        RaiseGDBException ( 'TDBCustomNavigator.EndUpdateButtons' )
    if ( FUpdateButtonsLock = 0 ) then:
        if FUpdateButtonsNeeded then:
            UpdateButtons

procedure TDBCustomNavigator . SetEnabled ( Value : Boolean ):
    if Value <> Enabled then:
        inherited SetEnabled ( Value )
        if not ( csLoading in ComponentState ) then:
            UpdateButtons

constructor TDBCustomNavigator . Create ( TheOwner : TComponent ):
    BeginUpdateButtons
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle - [ csAcceptsControls , csSetCaption ] + [ csOpaque ]
    FDirection := nbdHorizontal
    ChildSizing . Layout := cclLeftToRightThenTopToBottom
    ChildSizing . ControlsPerLine := 100
    ChildSizing . EnlargeHorizontal := crsScaleChilds
    ChildSizing . ShrinkHorizontal := crsScaleChilds
    ChildSizing . EnlargeVertical := crsScaleChilds
    ChildSizing . ShrinkVertical := crsScaleChilds
    FDataLink := TDBNavDataLink . Create ( Self )
    FVisibleButtons := DefaultDBNavigatorButtons
    FHints := TStringList . Create
    FShowButtonHints := true
    TStringList ( FHints ) . OnChange := @ HintsChanged
    FDefaultHints := TStringList . Create
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    BevelOuter := bvNone
    BevelInner := bvNone
    FConfirmDelete := True
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    UpdateButtons
    EndUpdateButtons
    UpdateHints

destructor TDBCustomNavigator . Destroy:
    FDataLink . Destroy
    FHints . Destroy
    FDefaultHints . Destroy
    FImageChangeLink . Destroy
    inherited Destroy

procedure TDBCustomNavigator . BtnClick ( Index : TNavigateBtn ):
    if ( DataSource <> nil ) and ( DataSource . State <> dsInactive ) then:
        if not ( csDesigning in ComponentState ) and Assigned ( BeforeAction ) then:
            BeforeAction ( Self , Index )
        with DataSource . DataSet do:
            case Index of:
                nbPrior:
                    Prior
                nbNext:
                    Next
                nbFirst:
                    First
                nbLast:
                    Last
                nbInsert:
                    Insert
                nbEdit:
                    Edit
                nbCancel:
                    Cancel
                nbPost:
                    Post
                nbRefresh:
                    Refresh
                nbDelete:
                    if ( not ConfirmDelete ) or ( MessageDlg ( rsDeleteRecord , mtConfirmation , mbOKCancel , 0 ) <> mrCancel ) then:
                        Delete
    if not ( csDesigning in ComponentState ) and Assigned ( OnClick ) then:
        OnClick ( Self , Index )

function TDBCustomNavigator . VisibleButtonCount : integer:
    var
        CurButton : TDBNavButtonType
    Result := 0
    for CurButton := Low ( Buttons ) to High ( Buttons ) do:
        if CurButton in FVisibleButtons then:
            inc ( Result )

// included by dbctrls.pp
