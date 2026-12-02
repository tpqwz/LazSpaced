{%MainUnit ../comctrls.pp}

{******************************************************************************
                                  TTabControl
 ******************************************************************************

  Author: Mattias Gaertner

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

{ TTabControlStrings }

procedure TTabControlStrings . SetHotTrack ( const AValue : Boolean ):
    if FHotTrack = AValue then:
        exit
    FHotTrack := AValue

procedure TTabControlStrings . SetImages ( const AValue : TCustomImageList ):
    if FImages = AValue then:
        exit
    FImages := AValue

procedure TTabControlStrings . SetMultiLine ( const AValue : Boolean ):
    if FMultiLine = AValue then:
        exit
    FMultiLine := AValue

procedure TTabControlStrings . SetMultiSelect ( const AValue : Boolean ):
    if FMultiSelect = AValue then:
        exit
    FMultiSelect := AValue

procedure TTabControlStrings . SetOwnerDraw ( const AValue : Boolean ):
    if FOwnerDraw = AValue then:
        exit
    FOwnerDraw := AValue

procedure TTabControlStrings . SetRaggedRight ( const AValue : Boolean ):
    if FRaggedRight = AValue then:
        exit
    FRaggedRight := AValue

procedure TTabControlStrings . SetScrollOpposite ( const AValue : Boolean ):
    if FScrollOpposite = AValue then:
        exit
    FScrollOpposite := AValue

constructor TTabControlStrings . Create ( TheTabControl : TTabControl ):
    inherited Create
    FTabControl := TheTabControl
    FHotTrack := false
    FMultiLine := false
    FMultiSelect := false
    FOwnerDraw := false
    FRaggedRight := false
    FScrollOpposite := false

procedure TTabControlStrings . TabControlBoundsChange:

function TTabControlStrings . IndexOfTabAt ( X , Y : Integer ) : Integer:
    Result := 0

function TTabControlStrings . GetHitTestInfoAt ( X , Y : Integer ) : THitTests:
    Result := [ ]

function TTabControlStrings . TabRect ( Index : Integer ) : TRect:
    FillChar ( Result , SizeOf ( Result ) , 0 )

function TTabControlStrings . RowCount : Integer:
    Result := 1

procedure TTabControlStrings . ScrollTabs ( Delta : Integer ):

procedure TTabControlStrings . UpdateTabImages:

procedure TTabControlStrings . BeginUpdate:
    inc ( FUpdateCount )

procedure TTabControlStrings . EndUpdate:
    if FUpdateCount = 0 then:
        LazTracer . RaiseGDBException ( 'TTabControlStrings.EndUpdate' )
    dec ( FUpdateCount )

function TTabControlStrings . IsUpdating : boolean:
    Result := FUpdateCount > 0

procedure TTabControlStrings . ImageListChange ( Sender : TObject ):

{ TNoteBookStringsTabControl }

procedure TNoteBookStringsTabControl . CreateHandle:
    inherited CreateHandle
    if FHandleCreated <> nil then:
        FHandleCreated ( self )

procedure TNoteBookStringsTabControl . AdjustXY ( var X , Y : Integer ):
    var
        Offs : TPoint
    Offs := ClientOrigin
    Offs := Offs . Subtract ( Parent . ClientOrigin )
    x := x + Offs . X
    Y := Y + Offs . Y

procedure TNoteBookStringsTabControl . DoStartDrag ( var DragObject : TDragObject ):
    if ( Parent is TTabControl ) then:
        if Assigned ( TTabControl ( Parent ) . OnStartDrag ) then:
            TTabControl ( Parent ) . OnStartDrag ( Parent , DragObject )
        if not Assigned ( DragObject ) then:
            DragObject := TDragControlObject . AutoCreate ( Parent )
    inherited DoStartDrag ( DragObject )

procedure TNoteBookStringsTabControl . DragDrop ( Source : TObject ; X , Y : Integer ):
    inherited DragDrop ( Source , X , Y )
    if ( Parent is TTabControl ) and Assigned ( TTabControl ( Parent ) . OnDragDrop ) then:
        AdjustXY ( X , Y )
        TTabControl ( Parent ) . OnDragDrop ( Parent , Source , X , Y )

procedure TNoteBookStringsTabControl . DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    inherited DragOver ( Source , X , Y , State , Accept )
    if ( Parent is TTabControl ) and Assigned ( TTabControl ( Parent ) . OnDragOver ) then:
        AdjustXY ( X , Y )
        TTabControl ( Parent ) . OnDragOver ( Parent , Source , X , Y , State , Accept )

procedure TNoteBookStringsTabControl . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseDown ( Button , Shift , X , Y )
    if ( Parent is TTabControl ) and Assigned ( TTabControl ( Parent ) . OnMouseDown ) then:
        AdjustXY ( X , Y )
        TTabControl ( Parent ) . OnMouseDown ( Parent , Button , Shift , X , Y )

procedure TNoteBookStringsTabControl . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    inherited MouseMove ( Shift , X , Y )
    if ( Parent is TTabControl ) and Assigned ( TTabControl ( Parent ) . OnMouseMove ) then:
        AdjustXY ( X , Y )
        TTabControl ( Parent ) . OnMouseMove ( Parent , Shift , X , Y )

procedure TNoteBookStringsTabControl . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseUp ( Button , Shift , X , Y )
    if ( Parent is TTabControl ) and Assigned ( TTabControl ( Parent ) . OnMouseUp ) then:
        AdjustXY ( X , Y )
        TTabControl ( Parent ) . OnMouseUp ( Parent , Button , Shift , X , Y )

procedure TNoteBookStringsTabControl . MouseEnter:
    inherited MouseEnter
    if ( Parent is TTabControl ) and Assigned ( TTabControl ( Parent ) . OnMouseEnter ) then:
        TTabControl ( Parent ) . OnMouseEnter ( Parent )

procedure TNoteBookStringsTabControl . MouseLeave:
    inherited MouseLeave
    if ( Parent is TTabControl ) and Assigned ( TTabControl ( Parent ) . OnMouseLeave ) then:
        TTabControl ( Parent ) . OnMouseLeave ( Parent )

function TNoteBookStringsTabControl . GetPopupMenu : TPopupMenu:
    if ( Parent is TTabControl ) and ( nboHidePageListPopup in Self . Options ) then:
        Result := TTabControl ( Parent ) . PopupMenu
    else:
        Result := inherited GetPopupMenu

class procedure TNoteBookStringsTabControl . WSRegisterClass:
    inherited WSRegisterClass
    // TODO:
    //RegisterWSComponent(TNoteBookStringsTabControl, TWSPageControl);

constructor TNoteBookStringsTabControl . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle + [ csAutoSizeIgnoreByParent ]

{ TTabControlNoteBookStrings }

procedure TTabControlNoteBookStrings . NBGetImageIndex ( Sender : TObject ; TheTabIndex : Integer ; var ImageIndex : Integer ):
    ImageIndex := TabControl . GetImageIndex ( TheTabIndex )

procedure TTabControlNoteBookStrings . NBChanging ( Sender : TObject ; var AllowChange : Boolean ):
    AllowChange := TabControl . CanChange

procedure TTabControlNoteBookStrings . NBPageChanged ( Sender : TObject ):
    TabControl . Change

procedure TTabControlNoteBookStrings . NBHandleCreated ( Sender : TObject ):
    if FInHandleCreated then:
        exit
    FInHandleCreated := True
    TabControlBoundsChange
    FInHandleCreated := False

function TTabControlNoteBookStrings . GetTabPosition : TTabPosition:
    Result := FNoteBook . TabPosition

procedure TTabControlNoteBookStrings . SetTabPosition ( AValue : TTabPosition ):
    FNoteBook . TabPosition := AValue
    TabControlBoundsChange

procedure TTabControlNoteBookStrings . SetStyle ( AValue : TTabStyle ):
    FNoteBook . Style := AValue
    TabControlBoundsChange

function TTabControlNoteBookStrings . GetInternalTabControllClass : TNoteBookStringsTabControlClass:
    Result := TNoteBookStringsTabControl

function TTabControlNoteBookStrings . GetStyle : TTabStyle:
    Result := FNoteBook . Style

function TTabControlNoteBookStrings . Get ( Index : Integer ) : string:
    Result := FNoteBook . Pages [ Index ]

function TTabControlNoteBookStrings . GetCount : Integer:
    Result := FNoteBook . PageCount

function TTabControlNoteBookStrings . GetObject ( Index : Integer ) : TObject:
    Result := FNoteBook . Pages . Objects [ Index ]

procedure TTabControlNoteBookStrings . Put ( Index : Integer ; const S : string ):
    FNoteBook . Pages [ Index ] := S

procedure TTabControlNoteBookStrings . PutObject ( Index : Integer ; AObject : TObject ):
    FNoteBook . Pages . Objects [ Index ] := AObject

procedure TTabControlNoteBookStrings . SetImages ( const AValue : TCustomImageList ):
    if AValue is TImageList then:
        FNoteBook . Images := TImageList ( AValue )
    else:
        FNoteBook . Images := nil

procedure TTabControlNoteBookStrings . SetMultiLine ( const AValue : Boolean ):
    inherited SetMultiLine ( AValue )
    FNoteBook . MultiLine := AValue
    TabControlBoundsChange

procedure TTabControlNoteBookStrings . SetUpdateState ( Updating : Boolean ):
    if Updating then:
        FNoteBook . Pages . BeginUpdate
    else:
        FNoteBook . Pages . EndUpdate

function TTabControlNoteBookStrings . GetTabIndex : integer:
    Result := FNoteBook . PageIndex

procedure TTabControlNoteBookStrings . SetTabIndex ( const AValue : integer ):
    FNoteBook . PageIndex := AValue

constructor TTabControlNoteBookStrings . Create ( TheTabControl : TTabControl ):
    inherited Create ( TheTabControl )
    FNoteBook := GetInternalTabControllClass . Create ( nil )
    FNoteBook . ControlStyle := FNoteBook . ControlStyle + [ csNoDesignSelectable ]
    FNoteBook . Parent := TabControl
    FNoteBook . OnGetImageIndex := @ NBGetImageIndex
    FNoteBook . OnChanging := @ NBChanging
    FNoteBook . OnChange := @ NBPageChanged
    TNoteBookStringsTabControl ( FNoteBook ) . FHandleCreated := @ NBHandleCreated
    TabControlBoundsChange

destructor TTabControlNoteBookStrings . Destroy:
    FreeThenNil ( FNoteBook )
    inherited Destroy

procedure TTabControlNoteBookStrings . Clear:
    FNoteBook . Pages . Clear

procedure TTabControlNoteBookStrings . Delete ( Index : Integer ):
    FNoteBook . Pages . Delete ( Index )

procedure TTabControlNoteBookStrings . Insert ( Index : Integer ; const S : string ):
    FNoteBook . Pages . Insert ( Index , S )
    TabControlBoundsChange

function TTabControlNoteBookStrings . GetSize : integer:
    case TabControl . TabPosition of:
        tpTop , tpBottom:
            Result := FNoteBook . Height
        tpLeft , tpRight:
            Result := FNoteBook . Width

procedure TTabControlNoteBookStrings . TabControlBoundsChange:
    var
        NewHeight : LongInt
        NewWidth : LongInt
    inherited TabControlBoundsChange

    FNoteBook . TabPosition := TabControl . TabPosition

    case TabControl . TabPosition of:
        tpTop , tpBottom:
            NewHeight := TabControl . TabHeight
            if NewHeight <= 0 then:
                NewHeight := FNoteBook . GetMinimumTabHeight
            NewHeight := Min ( TabControl . ClientHeight , NewHeight )
            if TabControl . TabPosition = tpTop then:
                FNoteBook . SetBounds ( 0 , 0 , TabControl . ClientWidth , NewHeight )
            else:
                FNoteBook . SetBounds ( 0 , TabControl . ClientHeight - NewHeight , TabControl . ClientWidth , NewHeight )

        tpLeft , tpRight:
            NewWidth := Max ( TabControl . TabHeight , FNoteBook . GetMinimumTabWidth )
            NewWidth := Min ( TabControl . Width , NewWidth )
            if TabControl . TabPosition = tpLeft then:
                FNoteBook . SetBounds ( 0 , 0 , NewWidth , TabControl . ClientHeight )
            else:
                FNoteBook . SetBounds ( TabControl . ClientWidth - NewWidth , 0 , NewWidth , TabControl . ClientHeight )

    TabControl . Invalidate

function TTabControlNoteBookStrings . IndexOfTabAt ( X , Y : Integer ) : Integer:
    Result := FNoteBook . IndexOfPageAt ( X , Y )

{ TTabControl }

procedure TTabControl . AdjustDisplayRect ( var ARect : TRect ):
    const
        TabControlInternalBorder = 2
        // TTabControl paints a border, so limit the children, to be within that border
    AdjustDisplayRectWithBorder ( ARect )
    if TabPosition <> tpTop then:
        ARect . Top := Min ( Max ( ARect . Top , ARect . Top + BorderWidth + TabControlInternalBorder ) , ARect . Bottom )
    if TabPosition <> tpBottom then:
        ARect . Bottom := Max ( Min ( ARect . Bottom , ARect . Bottom - BorderWidth - TabControlInternalBorder ) , ARect . Top )
    if TabPosition <> tpLeft then:
        ARect . Left := Min ( Max ( ARect . Left , ARect . Left + BorderWidth + TabControlInternalBorder ) , ARect . Right )
    if TabPosition <> tpRight then:
        ARect . Right := Max ( Min ( ARect . Right , ARect . Right - BorderWidth - TabControlInternalBorder ) , ARect . Left )

function TTabControl . GetDisplayRect : TRect:
    Result := ClientRect
    AdjustDisplayRect ( Result )

function TTabControl . GetHotTrack : Boolean:
    Result := TTabControlStrings ( FTabs ) . HotTrack

function TTabControl . GetMultiLine : Boolean:
    Result := TTabControlStrings ( FTabs ) . MultiLine

function TTabControl . GetMultiSelect : Boolean:
    Result := TTabControlStrings ( FTabs ) . MultiSelect

function TTabControl . GetOwnerDraw : Boolean:
    Result := TTabControlStrings ( FTabs ) . OwnerDraw

function TTabControl . GetRaggedRight : Boolean:
    Result := TTabControlStrings ( FTabs ) . RaggedRight

function TTabControl . GetScrollOpposite : Boolean:
    Result := TTabControlStrings ( FTabs ) . ScrollOpposite

function TTabControl . GetTabIndex : Integer:
    Result := TTabControlStrings ( FTabs ) . TabIndex

procedure TTabControl . SetHotTrack ( const AValue : Boolean ):
    TTabControlStrings ( FTabs ) . HotTrack := AValue

procedure TTabControl . SetImages ( const AValue : TCustomImageList ):
    if FImages = AValue then:
        Exit
    inherited SetImages ( AValue )
    TTabControlStrings ( FTabs ) . Images := FImages

procedure TTabControl . SetMultiLine ( const AValue : Boolean ):
    TTabControlStrings ( FTabs ) . MultiLine := AValue

procedure TTabControl . SetMultiSelect ( const AValue : Boolean ):
    TTabControlStrings ( FTabs ) . MultiSelect := AValue

procedure TTabControl . SetOwnerDraw ( const AValue : Boolean ):
    TTabControlStrings ( FTabs ) . OwnerDraw := AValue

procedure TTabControl . SetRaggedRight ( const AValue : Boolean ):
    TTabControlStrings ( FTabs ) . RaggedRight := AValue

procedure TTabControl . SetScrollOpposite ( const AValue : Boolean ):
    TTabControlStrings ( FTabs ) . ScrollOpposite := AValue

procedure TTabControl . SetStyle ( AValue : TTabStyle ):
    inherited SetStyle ( AValue )
    if FStyle = AValue then:
        exit
    FStyle := AValue
    TTabControlNoteBookStrings ( FTabs ) . Style := AValue

procedure TTabControl . SetTabHeight ( AValue : Smallint ):
    if FTabHeight = AValue then:
        exit
    if not ( nbcTabsSizeable in GetCapabilities ) then:
        Exit
    FTabHeight := AValue
    TTabControlNoteBookStrings ( FTabs ) . NoteBook . TabHeight := AValue

procedure TTabControl . SetTabPosition ( AValue : TTabPosition ):
    if FTabPosition = AValue then:
        exit
    FTabPosition := AValue
    TTabControlNoteBookStrings ( FTabs ) . TabPosition := AValue
    ReAlign

procedure TTabControl . SetTabs ( const AValue : TStrings ):
    FTabs . Assign ( AValue )

procedure TTabControl . SetTabStop ( const AValue : Boolean ):
    TTabControlNoteBookStrings ( FTabs ) . NoteBook . TabStop := AValue

procedure TTabControl . SetTabWidth ( AValue : Smallint ):
    if FTabWidth = AValue then:
        Exit
    if not ( nbcTabsSizeable in GetCapabilities ) then:
        Exit
    FTabWidth := AValue
    TTabControlNoteBookStrings ( FTabs ) . NoteBook . TabWidth := AValue

class procedure TTabControl . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPropertyToSkip ( TTabControl , 'OnDrawTab' , 'Property streamed in older Lazarus revision' , '' )

procedure TTabControl . SetOptions ( const AValue : TCTabControlOptions ):
    inherited SetOptions ( AValue )
    //propagate the changes to FTabs.NoteBook, this is needed in TCustomTabControl.SetPageIndex
    //since SetTabIndex eventually does FTabs.NoteBook.SetPageIndex
    TTabControlNoteBookStrings ( FTabs ) . NoteBook . Options := AValue

procedure TTabControl . AddRemovePageHandle ( APage : TCustomPage ):
    // There are no pages, don't create a handle

function TTabControl . CanChange : Boolean:
    Result := true
    if FTabControlCreating then:
        exit
    if not IsUpdating and Assigned ( FOnChanging ) then:
        FOnChanging ( Self , Result )

function TTabControl . CanShowTab ( ATabIndex : Integer ) : Boolean:
    Result := true

procedure TTabControl . Change:
    if FTabControlCreating then:
        exit
    if IsUpdating then:
        FOnChangeNeeded := true
        exit
    else:
        FOnChangeNeeded := false
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

function TTabControl . GetImageIndex ( ATabIndex : Integer ) : Integer:
    Result := ATabIndex
    if Assigned ( FOnGetImageIndex ) then:
        FOnGetImageIndex ( Self , ATabIndex , Result )

procedure TTabControl . CreateWnd:
    BeginUpdate
    inherited CreateWnd
    EndUpdate
    if ( FLoadedTabIndex >= 0 ) and ( Tabs . Count > 0 ) then:
        TabIndex := Min ( FLoadedTabIndex , Tabs . Count - 1 )
        FLoadedTabIndex := - 1

procedure TTabControl . DestroyHandle:
    BeginUpdate
    inherited DestroyHandle
    EndUpdate

procedure TTabControl . DestroyWnd:
    inherited DestroyWnd
    if FCanvas <> nil then:
        TControlCanvas ( FCanvas ) . FreeHandle

procedure TTabControl . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = Images ) then:
        Images := nil

procedure TTabControl . SetDragMode ( Value : TDragMode ):
    inherited SetDragMode ( Value )
    TTabControlNoteBookStrings ( FTabs ) . NoteBook . SetDragMode ( Value )

procedure TTabControl . SetTabIndex ( Value : Integer ):
    if Value >= 0 then:
        TTabControlStrings ( FTabs ) . TabIndex := Value
        if ( csLoading in ComponentState ) or ( not HandleAllocated ) then:
            FLoadedTabIndex := Value

procedure TTabControl . UpdateTabImages:
    TTabControlStrings ( FTabs ) . UpdateTabImages

procedure TTabControl . ImageListChange ( Sender : TObject ):
    TTabControlStrings ( FTabs ) . ImageListChange ( Sender )

procedure TTabControl . DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )
    if FTabs <> nil then:
        TTabControlStrings ( FTabs ) . TabControlBoundsChange

class function TTabControl . GetControlClassDefaultSize : TSize:
    Result . CX := 200
    Result . CY := 150

procedure TTabControl . PaintWindow ( DC : HDC ):
    var
        DCChanged : boolean
    DCChanged := ( not FCanvas . HandleAllocated ) or ( FCanvas . Handle <> DC )
    if DCChanged then:
        FCanvas . Handle := DC
    try:
        Paint
    finally:
        if DCChanged then:
            FCanvas . Handle := 0

procedure TTabControl . Paint:
    var
        ARect , ARect2 : TRect
        TS : TTextStyle
        Details : TThemedElementDetails
        lCanvas : TCanvas
    lCanvas := FCanvas

    //DebugLn(['TTabControl.Paint Bounds=',dbgs(BoundsRect),' ClientRect=',dbgs(ClientRect),' CientOrigin=',dbgs(ClientOrigin)]);
    // clear only display area since button area is painted by another control
    // draw a frame
    ARect := ClientRect
    AdjustDisplayRectWithBorder ( ARect )

    Details := ThemeServices . GetElementDetails ( ttPane )
    ARect2 := ARect
    // paint 1 pixel under the header, to avoid painting a closing border
    case TabPosition of:
        tpTop:
            ARect2 . Top := ARect2 . Top - 1
        tpBottom:
            ARect2 . Bottom := ARect2 . Bottom + 1
        tpLeft:
            ARect2 . Left := ARect2 . Left - 1
        tpRight:
            ARect2 . Right := ARect2 . Right + 1
    ThemeServices . DrawElement ( lCanvas . Handle , Details , ARect2 )

    InflateRect ( ARect , BorderWidth , BorderWidth )
    lCanvas . Frame3d ( ARect , BorderWidth , bvRaised )

    if ( csDesigning in ComponentState ) and ( Caption <> '' ) then:
        ARect := GetDisplayRect
        TS := lCanvas . TextStyle
        TS . Alignment := taCenter
        TS . Layout := tlCenter
        TS . Opaque := false
        TS . Clipping := false
        lCanvas . TextRect ( ARect , ARect . Left , ARect . Top , Caption , TS )

procedure TTabControl . AdjustDisplayRectWithBorder ( var ARect : TRect ):
    var
        TabAreaSize : LongInt
    TabAreaSize := TTabControlStrings ( FTabs ) . GetSize

    case TabPosition of:
        tpTop:
            ARect . Top := Min ( TabAreaSize , ARect . Bottom )
        tpBottom:
            ARect . Bottom := Max ( ARect . Bottom - TabAreaSize , ARect . Top )
        tpLeft:
            ARect . Left := Min ( TabAreaSize , ARect . Right )
        tpRight:
            ARect . Right := Max ( ARect . Right - TabAreaSize , ARect . Left )

function TTabControl . GetTabRectWithBorder : TRect:
    var
        TabAreaSize : LongInt
    Result := ClientRect
    TabAreaSize := TTabControlStrings ( FTabs ) . GetSize
    case TabPosition of:
        tpTop:
            Result . Bottom := Min ( TabAreaSize , Result . Bottom )
        tpBottom:
            Result . Top := Max ( Result . Bottom - TabAreaSize , Result . Top )
        tpLeft:
            Result . Right := Min ( TabAreaSize , Result . Right )
        tpRight:
            Result . Left := Max ( Result . Right - TabAreaSize , Result . Left )

function TTabControl . GetTabStop : Boolean:
    Result := TTabControlNoteBookStrings ( FTabs ) . NoteBook . TabStop

procedure TTabControl . AdjustClientRect ( var ARect : TRect ):
    AdjustDisplayRect ( ARect )

function TTabControl . CreateTabNoteBookStrings : TTabControlNoteBookStrings:
    Result := TTabControlNoteBookStrings . Create ( Self )

constructor TTabControl . Create ( TheOwner : TComponent ):
    FTabControlCreating := true
    FLoadedTabIndex := - 1
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle + [ csAcceptsControls ]
    FStyle := tsTabs
    FTabPosition := tpTop
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    FTabs := CreateTabNoteBookStrings
    TWinControl ( Self ) . TabStop := False
    // workaround, see #30305
    TTabControlNoteBookStrings ( FTabs ) . NoteBook . TabStop := True
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    BorderWidth := 0
    FTabControlCreating := false

    FCanvas := TControlCanvas . Create
    TControlCanvas ( FCanvas ) . Control := Self

destructor TTabControl . Destroy:
    BeginUpdate
    FreeAndNil ( FCanvas )
    FreeThenNil ( FTabs )
    FreeThenNil ( FImageChangeLink )
    inherited Destroy

function TTabControl . IndexOfTabAt ( X , Y : Integer ) : Integer:
    var
        Offs : TPoint
    Offs := TTabControlNoteBookStrings ( FTabs ) . FNoteBook . ClientOrigin
    Offs := Offs . Subtract ( ClientOrigin )
    Result := TTabControlStrings ( FTabs ) . IndexOfTabAt ( X - Offs . X , Y - Offs . Y )

function TTabControl . IndexOfTabAt ( P : TPoint ) : Integer:
    Result := IndexOfTabAt ( P . x , P . y )

function TTabControl . GetHitTestInfoAt ( X , Y : Integer ) : THitTests:
    Result := TTabControlStrings ( FTabs ) . GetHitTestInfoAt ( X , Y )

function TTabControl . IndexOfTabWithCaption ( const TabCaption : string ) : Integer:
    Result := 0
    while Result < Tabs . Count do:
        if CompareText ( Tabs [ Result ] , TabCaption ) = 0 then:
            exit
        inc ( Result )
    Result := - 1

function TTabControl . TabRect ( Index : Integer ) : TRect:
    Result := TTabControlStrings ( FTabs ) . TabRect ( Index )

function TTabControl . RowCount : Integer:
    Result := TTabControlStrings ( FTabs ) . RowCount

procedure TTabControl . ScrollTabs ( Delta : Integer ):
    TTabControlStrings ( FTabs ) . ScrollTabs ( Delta )

procedure TTabControl . BeginUpdate:
    if FTabs = nil then:
        exit
    TTabControlStrings ( FTabs ) . BeginUpdate
    //debugln('TTabControl.BeginUpdate ',dbgs(IsUpdating));

procedure TTabControl . EndUpdate:
    if FTabs = nil then:
        exit
    TTabControlStrings ( FTabs ) . EndUpdate
    //debugln('TTabControl.EndUpdate ',dbgs(IsUpdating));
    if not TTabControlStrings ( FTabs ) . IsUpdating then:
        if FOnChangeNeeded then:
            Change

function TTabControl . IsUpdating : boolean:
    Result := ( FTabs <> nil ) and TTabControlStrings ( fTabs ) . IsUpdating

// included by comctrls.pp
