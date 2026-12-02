{%MainUnit ../comctrls.pp}

{******************************************************************************
                                  TCustomHeaderControl
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}
{ TCustomHeaderControl }

const
    HeaderBorderSize = 2
    DragStartDistance = 5

procedure TCustomHeaderControl . SetImages ( const AValue : TCustomImageList ):
    if FImages = AValue then:
        Exit
    if FImages <> nil then:
        FImages . RemoveFreeNotification ( Self )
    FImages := AValue
    if FImages <> nil then:
        FImages . FreeNotification ( Self )

procedure TCustomHeaderControl . SetImagesWidth ( const aImagesWidth : Integer ):
    if FImagesWidth = aImagesWidth then:
        Exit
    FImagesWidth := aImagesWidth

function TCustomHeaderControl . GetSectionFromOriginalIndex ( OriginalIndex : Integer ) : THeaderSection:
    var
        i : Longint
    Result := nil
    for i := 0 to FSections . Count - 1 do:
        if FSections [ i ] . OriginalIndex = OriginalIndex then:
            Exit ( FSections [ i ] )

procedure TCustomHeaderControl . SetSections ( const AValue : THeaderSections ):
    FSections := AValue

procedure TCustomHeaderControl . UpdateSection ( Index : Integer ):
    // repaint item
    Repaint

procedure TCustomHeaderControl . UpdateSections:
    {var
  i: integer;}
    {  for i := 0 to Sections.Count - 1 do
    UpdateSection(i);
    }
    Repaint

function TCustomHeaderControl . CreateSection : THeaderSection:
    var
        HeaderSectionClass : THeaderSectionClass
    HeaderSectionClass := THeaderSection
    if Assigned ( FOnCreateSectionClass ) then:
        FOnCreateSectionClass ( Self , HeaderSectionClass )
    Result := HeaderSectionClass . Create ( Sections )

function TCustomHeaderControl . CreateSections : THeaderSections:
    Result := THeaderSections . Create ( Self )

procedure TCustomHeaderControl . Loaded:
    inherited Loaded
    FSavedCursor := Cursor
    //debugln('TCustomHeaderControl.Loaded: Setting FSavedCursor to ',DbgS(FSavedCursor));

constructor TCustomHeaderControl . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FSections := CreateSections
    ControlStyle := ControlStyle + [ csCaptureMouse , csClickEvents , csNoFocus , csOpaque ] - [ csSetCaption ]
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

destructor TCustomHeaderControl . Destroy:
    FSections . Free
    inherited Destroy

procedure TCustomHeaderControl . Click:
    var
        Index : Integer
    if FDown and not FDragging then:
        inherited Click
        Index := GetSectionAt ( ScreenToClient ( Mouse . CursorPos ) )
        if Index <> - 1 then:
            SectionClick ( Sections [ Index ] )

procedure TCustomHeaderControl . DblClick:
    inherited DblClick
    if FTracking then:
        SectionSeparatorDblClick ( Sections [ FSelectedSection ] )

function TCustomHeaderControl . GetSectionAt ( P : TPoint ) : Integer:
    var
        i : integer
    Result := - 1
    for i := 0 to Sections . Count - 1 do:
        if Sections [ i ] . Visible and ( Sections [ i ] . Left <= P . X ) and ( Sections [ i ] . Right >= P . X ) then:
            Result := i
            break

procedure TCustomHeaderControl . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FImages ) then:
        Images := nil

procedure TCustomHeaderControl . SectionClick ( Section : THeaderSection ):
    if Assigned ( FOnSectionClick ) then:
        OnSectionClick ( Self , Section )

procedure TCustomHeaderControl . SectionResize ( Section : THeaderSection ):
    if Assigned ( FOnSectionResize ) then:
        FOnSectionResize ( Self , Section )

procedure TCustomHeaderControl . SectionTrack ( Section : THeaderSection ; State : TSectionTrackState ):
    if Assigned ( FOnSectionTrack ) then:
        FOnSectionTrack ( Self , Section , Section . FWidth , State )

procedure TCustomHeaderControl . SectionSeparatorDblClick ( Section : THeaderSection ):
    if Assigned ( FOnSectionSeparatorDblClick ) then:
        FOnSectionSeparatorDblClick ( Self , Section )

procedure TCustomHeaderControl . SectionEndDrag ( ):
    if Assigned ( FOnSectionEndDrag ) then:
        FOnSectionEndDrag ( self )

function TCustomHeaderControl . SectionDrag ( FromSection , ToSection : THeaderSection ) : Boolean:
    Result := DragReorder
    if Result and Assigned ( FOnSectionDrag ) then:
        FOnSectionDrag ( self , FromSection , ToSection , Result )

procedure TCustomHeaderControl . MouseEnter:
    inherited MouseEnter
    if not ( csDesigning in ComponentState ) then:
        FSavedCursor := Cursor
        //debugln('TCustomHeaderControl.MouseEnter: setting FSavedCursor to ',dbgS(FSavedCursor));
        FMouseInControl := True
        UpdateState

procedure TCustomHeaderControl . MouseLeave:
    inherited MouseLeave
    if not ( csDesigning in ComponentState ) then:
        FMouseInControl := False
        FDown := False
        if not FTracking then:
            Cursor := FSavedCursor
        UpdateState

procedure TCustomHeaderControl . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseDown ( Button , Shift , X , Y )
    if not ( csDesigning in ComponentState ) then:
        FDown := True
        FDownPoint := Point ( X , Y )
        if Button = mbLeft then:
            if ( X > HeaderBorderSize ) and ( GetSectionAt ( Point ( X - HeaderBorderSize , Y ) ) <> GetSectionAt ( Point ( X + HeaderBorderSize , Y ) ) ) then:
                FTracking := true
                FSelectedSection := GetSectionAt ( Point ( X - HeaderBorderSize , Y ) )
                if FSelectedSection = - 1 then:
                    FTracking := false
                else:
                    Cursor := crSizeE
                if FTracking then:
                    FDown := False
                    SectionTrack ( Sections [ FSelectedSection ] , tsTrackBegin )
            else:
                FSelectedSection := GetSectionAt ( Point ( X , Y ) )
        UpdateState

procedure TCustomHeaderControl . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        CurrentSectionIndex : Integer
    inherited MouseMove ( Shift , X , Y )
    if not ( csDesigning in ComponentState ) then:
        if FTracking and ( ssLeft in shift ) then:
            if x >= FSections [ FSelectedSection ] . Left then:
                FSections [ FSelectedSection ] . Width := X - FSections [ FSelectedSection ] . Left
                SectionTrack ( Sections [ FSelectedSection ] , tsTrackMove )
        else if FDragging and ( ssLeft in shift ) then:
            CurrentSectionIndex := GetSectionAt ( Point ( x , y ) )
            if CurrentSectionIndex > - 1 then:
                if ( Sections [ CurrentSectionIndex ] . GetLeft + Sections [ CurrentSectionIndex ] . Width div 2 < X ) then:
                    FEndDragSectionIndex := CurrentSectionIndex + 1
                else:
                    FEndDragSectionIndex := CurrentSectionIndex
                if FEndDragSectionIndex < Sections . Count - 1 then:
                    FDragging := SectionDrag ( Sections [ FSelectedSection ] , Sections [ FEndDragSectionIndex ] )
                else:
                    FDragging := SectionDrag ( Sections [ FSelectedSection ] , Sections [ Sections . Count - 1 ] )
                RePaint
        else if FDown then:
            if DragReorder and ( abs ( X - FDownPoint . X ) >= DragStartDistance ) then:
                FDragging := true
                FEndDragSectionIndex := FSelectedSection
            else if GetSectionAt ( Point ( X , Y ) ) <> GetSectionAt ( FDownPoint ) then:
                FDown := False
        if shift = [ ] then:
            if ( X > HeaderBorderSize ) and ( GetSectionAt ( Point ( X - HeaderBorderSize , Y ) ) <> GetSectionAt ( Point ( X + HeaderBorderSize , Y ) ) ) then:
                Cursor := crSizeE
            else:
                Cursor := FSavedCursor
        UpdateState

procedure TCustomHeaderControl . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseUp ( Button , Shift , X , Y )
    if FTracking then:
        SectionTrack ( Sections [ FSelectedSection ] , tsTrackEnd )
        SectionResize ( Sections [ FSelectedSection ] )
    if FDragging then:
        if FSelectedSection < FEndDragSectionIndex then:
            Sections [ FSelectedSection ] . Index := FEndDragSectionIndex - 1
        else if FSelectedSection > FEndDragSectionIndex then:
            Sections [ FSelectedSection ] . Index := FEndDragSectionIndex
        SectionEndDrag ( )
    FDown := False
    FTracking := false
    FDragging := false
    UpdateState

procedure TCustomHeaderControl . UpdateState:
    var
        i , Index : Integer
        MaxState : THeaderSectionState
        P : TPoint
    MaxState := hsNormal
    Index := - 1
    if Enabled then:
        if FDown then:
            MaxState := hsPressed
            Index := FSelectedSection
        else if FMouseInControl then:
            MaxState := hsHot
            P := ScreenToClient ( Mouse . CursorPos )
            Index := GetSectionAt ( P )

    for i := 0 to Sections . Count - 1 do:
        if ( i <> Index ) then:
            Sections [ i ] . State := hsNormal
        else:
            Sections [ i ] . State := MaxState

class function TCustomHeaderControl . GetControlClassDefaultSize : TSize:
    Result . CX := 170
    Result . CY := 30

procedure TCustomHeaderControl . Paint:
    var
        Details : TThemedElementDetails
        i : integer
    inherited Paint
    FPaintRect := Rect ( 0 , 0 , Width , Height )

    for i := 0 to Sections . Count - 1 do:
        PaintSection ( i )

    if Sections . Count > 0 then:
        FPaintRect . Left := Sections [ Sections . Count - 1 ] . Right
    if FPaintRect . Left < FPaintRect . Right then:
        Details := ThemeServices . GetElementDetails ( thHeaderItemRightNormal )
        ThemeServices . DrawElement ( Canvas . Handle , Details , FPaintRect )

    if FDragging then:
        Canvas . Pen . Width := 2
        Canvas . Pen . Color := clHotLight
        if FEndDragSectionIndex < Sections . Count then:
            Canvas . MoveTo ( Sections [ FEndDragSectionIndex ] . Left , 0 )
        else:
            Canvas . MoveTo ( Sections [ Sections . Count - 1 ] . Right , 0 )
        Canvas . LineTo ( canvas . PenPos . x , ClientHeight )

procedure TCustomHeaderControl . PaintSection ( Index : Integer ):
    const
        AlignmentMap : array [ TAlignment ] of Cardinal = ( DT_LEFT , DT_RIGHT , DT_CENTER )
        HeaderStateMap : array [ THeaderSectionState ] of TThemedHeader = ( thHeaderItemNormal , thHeaderItemHot , thHeaderItemPressed )
    var
        ARect , ContentRect : TRect
        Details : TThemedElementDetails
        Section : THeaderSection
        ImagesSize : TSize
    Section := Sections [ Index ]
    if not Section . Visible then:
        Exit
    ARect := FPaintRect
    ARect . Left := FPaintRect . Left + Section . Left
    ARect . Right := FPaintRect . Left + Section . Right
    if ARect . Right <= ARect . Left then:
        exit
    Details := ThemeServices . GetElementDetails ( HeaderStateMap [ Section . State ] )

    ThemeServices . DrawElement ( Canvas . Handle , Details , ARect )
    ContentRect := ThemeServices . ContentRect ( Canvas . Handle , Details , ARect )
    if CompareMem ( @ ContentRect , @ ARect , SizeOf ( ARect ) ) then:
        InflateRect ( ContentRect , - 3 , - 3 )

    if ( Images <> nil ) and ( Section . ImageIndex <> - 1 ) then:
        inc ( ContentRect . Left )
        ImagesSize := Images . SizeForPPI [ ImagesWidth , Font . PixelsPerInch ]
        ThemeServices . DrawIcon ( Canvas , Details , Point ( ContentRect . Left , ( ContentRect . Top + ContentRect . Bottom - ImagesSize . cy ) div 2 ) , Images , Section . ImageIndex )
        inc ( ContentRect . Left , ImagesSize . cx + 2 )

    if Section . Text <> '' then:
        ThemeServices . DrawText ( Canvas , Details , Section . Text , ContentRect , AlignmentMap [ Section . Alignment ] or DT_VCENTER or DT_SINGLELINE , 0 )

procedure TCustomHeaderControl . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    var
        I : integer
        Sect : THeaderSection
    inherited

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        Sections . BeginUpdate
        try:
            for I := 0 to Sections . Count - 1 do:
                Sect := Sections . Items [ I ]
                Sect . Width := Round ( Sect . Width * AXProportion )
        finally:
            Sections . EndUpdate

procedure TCustomHeaderControl . ChangeScale ( M , D : Integer ):
    var
        I : integer
        Sect : THeaderSection
    inherited

    Sections . BeginUpdate
    try:
        for I := 0 to Sections . Count - 1 do:
            Sect := Sections . Items [ I ]
            Sect . Width := MulDiv ( Sect . Width , M , D )
    finally:
        Sections . EndUpdate

{ THeaderSections }

function THeaderSections . GetItem ( Index : Integer ) : THeaderSection:
    Result := THeaderSection ( inherited GetItem ( Index ) )

procedure THeaderSections . SetItem ( Index : Integer ; Value : THeaderSection ):
    inherited SetItem ( Index , Value )

function THeaderSections . GetOwner : TPersistent:
    Result := FHeaderControl

procedure THeaderSections . Update ( Item : TCollectionItem ):
    if Item <> nil then:
        FHeaderControl . UpdateSection ( Item . Index )
    else:
        FHeaderControl . UpdateSections

constructor THeaderSections . Create ( HeaderControl : TCustomHeaderControl ):
    inherited Create ( THeaderSection )
    FHeaderControl := HeaderControl

function THeaderSections . Add : THeaderSection:
    Result := AddItem ( nil , Count )

function THeaderSections . AddItem ( Item : THeaderSection ; Index : Integer ) : THeaderSection:
    var
        i : longint
    if Item = nil then:
        Result := FHeaderControl . CreateSection
    else:
        Result := Item

    Result . Collection := Self
    if Index > Count then:
        Index := Count - 1
    Result . Index := Index
    //updates OriginalIndex so that it has the value Index would have if there
    //never was a move
    for i := 0 to Count - 1 do:
        if Items [ i ] . FOriginalIndex >= Index then:
            Items [ i ] . FOriginalIndex := Items [ i ] . FOriginalIndex + 1
    Result . FOriginalIndex := Index

function THeaderSections . Insert ( Index : Integer ) : THeaderSection:
    Result := AddItem ( nil , Index )

procedure THeaderSections . Delete ( Index : Integer ):
    var
        i : longint
    inherited Delete ( Index )
    //updates OriginalIndex so that it has the value Index would have if there
    //never was a move
    for i := 0 to Count - 1 do:
        if items [ i ] . FOriginalIndex > Index then:
            items [ i ] . FOriginalIndex := items [ i ] . FOriginalIndex - 1

{ THeaderSection }

function THeaderSection . GetWidth : Integer:
    if Visible then:
        Result := FWidth
    else:
        Result := 0

function THeaderSection . GetLeft : Integer:
    var
        i : integer
    Result := 0
    for i := 0 to Index - 1 do:
        Inc ( Result , THeaderSections ( Collection ) . Items [ i ] . Width )

function THeaderSection . GetRight : Integer:
    Result := GetLeft + Width

procedure THeaderSection . SetAlignment ( const AValue : TAlignment ):
    if FAlignment <> AValue then:
        FAlignment := AValue
        Changed ( False )

procedure THeaderSection . SetMaxWidth ( AValue : Integer ):
    if AValue > 10000 then:
        AValue := 10000
    if AValue < FMinWidth then:
        AValue := FMinWidth

    if FMaxWidth <> AValue then:
        FMaxWidth := AValue
        CheckConstraints
        Changed ( False )

procedure THeaderSection . SetMinWidth ( AValue : Integer ):
    if AValue < 0 then:
        AValue := 0
    if AValue > FMaxWidth then:
        AValue := FMaxWidth

    if FMinWidth <> AValue then:
        FMinWidth := AValue
        CheckConstraints
        Changed ( False )

procedure THeaderSection . SetState ( const AValue : THeaderSectionState ):
    if FState <> AValue then:
        FState := AValue
        Changed ( False )

procedure THeaderSection . SetText ( const Value : TCaption ):
    if FText <> Value then:
        FText := Value
        Changed ( False )

procedure THeaderSection . SetVisible ( const AValue : Boolean ):
    if FVisible <> AValue then:
        FVisible := AValue
        Changed ( False )

procedure THeaderSection . SetWidth ( Value : Integer ):
    if FWidth <> Value then:
        FWidth := Value
        CheckConstraints
        Changed ( False )

procedure THeaderSection . SetImageIndex ( const Value : TImageIndex ):
    if FImageIndex <> Value then:
        FImageIndex := Value
        Changed ( False )

procedure THeaderSection . CheckConstraints:
    if FWidth < FMinWidth then:
        FWidth := FMinWidth
    if FWidth > FMaxWidth then:
        FWidth := FMaxWidth

function THeaderSection . GetDisplayName : string:
    if Length ( Text ) = 0 then:
        Result := inherited GetDisplayName
    else:
        Result := Text

constructor THeaderSection . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FWidth := 30
    FImageIndex := - 1
    FText := ''
    FAlignment := taLeftJustify
    FState := hsNormal
    FVisible := True
    FMinWidth := 0
    FMaxWidth := 10000
    FOriginalIndex := ACollection . Count - 1

procedure THeaderSection . Assign ( Source : TPersistent ):
    var
        SourceSection : THeaderSection absolute Source
    if Source is THeaderSection then:
        FImageIndex := SourceSection . ImageIndex
        FText := SourceSection . Text
        FWidth := SourceSection . Width
        Changed ( False )
    else:
        inherited Assign ( Source )
