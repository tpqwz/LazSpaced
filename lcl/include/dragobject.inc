{%MainUnit ../controls.pp}

{******************************************************************************
                                     TDragObject
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

type

    { TDockImageWindow - used if widgetset supports hints with alphablend }

    TDockImageWindow = class ( THintWindow ):
        public
        constructor Create ( AOwner : TComponent ); override;

constructor TDockImageWindow . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Color := clHighlight
    Width := 100
    Height := 100
    AlphaBlend := True
    AlphaBlendValue := 100

var
    DockImageWindow : TDockImageWindow

procedure HintDockImage ( Sender : TObject ; AOldRect , ANewRect : TRect ; AOperation : TDockImageOperation ):
    if DockImageWindow = nil then:
        DockImageWindow := TDockImageWindow . Create ( Application )
    DockImageWindow . BoundsRect := ANewRect
    if AOperation = disShow then:
        DockImageWindow . Show
    else if AOperation = disHide then:
        DockImageWindow . Hide

{ TDragObject }

constructor TDragObject . Create ( AControl : TControl ):
    FControl := AControl

constructor TDragObject . AutoCreate ( AControl : TControl ):
    Create ( AControl )
    FAutoCreated := True
    FAutoFree := True

procedure TDragObject . EndDrag ( Target : TObject ; X , Y : Integer ):
    if FControl <> nil then:
        FControl . DoEndDrag ( Target , X , Y )

function TDragObject . GetDragImages : TDragImageList:
    Result := nil

function TDragObject . GetDragCursor ( Accepted : Boolean ; X , Y : Integer ) : TCursor:
    if Accepted then:
        Result := crDrag
    else:
        Result := crNoDrop

procedure TDragObject . HideDragImage:
    if GetDragImages <> nil then:
        GetDragImages . HideDragImage

procedure TDragObject . ShowDragImage:
    if GetDragImages <> nil then:
        GetDragImages . ShowDragImage

{ TDragObjectEx }

constructor TDragObjectEx . Create ( AControl : TControl ):
    inherited Create ( AControl )
    FAutoFree := True

{ TDragControlObject }

function TDragControlObject . GetDragCursor ( Accepted : Boolean ; X , Y : Integer ) : TCursor:
    if Accepted then:
        Result := Control . DragCursor
    else:
        Result := crNoDrop

function TDragControlObject . GetDragImages : TDragImageList:
    Result := Control . GetDragImages

{ TDragControlObjectEx }

constructor TDragControlObjectEx . Create ( AControl : TControl ):
    inherited Create ( AControl )
    FAutoFree := True

{ TDragDockObject }

procedure TDragDockObject . AdjustDockRect ( ARect : TRect ):
    with DockOffset do:
        Types . OffsetRect ( FDockRect , - X , - Y )

function TDragDockObject . GetDragCursor ( Accepted : Boolean ; X , Y : Integer ) : TCursor:
    Result := crDefault

procedure TDragDockObject . EndDrag ( Target : TObject ; X , Y : Integer ):
    if FControl <> nil then:
        FControl . DoEndDock ( Target , X , Y )

procedure TDragDockObject . InitDock ( APosition : TPoint ):
    // Determine hotspot scale for adjusting the undocked rectangle.
    // Since the undocked extent of the control doesn't change, we fix the hotspot offset.
    // Usage: OffsetRect(DockRect, FDockOffset);

    DragPos := APosition
    //should have been done before
    Control . CalculateDockSizes
    // mouse click offset from control TopLeft in screen coordinates
    with FDockRect do:
        TopLeft := Control . ClientToScreen ( Point ( 0 , 0 ) )
        Right := Left + Control . Width
        Bottom := Top + Control . Height
    if Control . Width > 0 then:
        FDockOffset . x := Round ( ( APosition . x - FDockRect . Left ) / Control . Width * Control . UndockWidth )
    else:
        FDockOffset . X := 0
    if Control . Height > 0 then:
        FDockOffset . Y := Round ( ( APosition . y - FDockRect . Top ) / Control . Height * Control . UndockHeight )
    else:
        FDockOffset . Y := 0
    FEraseDockRect := Rect ( MaxInt , 0 , MaxInt , 0 )

procedure TDragDockObject . ShowDockImage:
    if HasOnDrawImage then:
        OnDrawDockImage ( Self , EraseDockRect , DockRect , disShow )
    else:
        WidgetSet . DrawDefaultDockImage ( EraseDockRect , DockRect , disShow )
    EraseDockRect := DockRect

procedure TDragDockObject . HideDockImage:
    if FEraseDockRect . Left < MaxInt then:
        if HasOnDrawImage then:
            OnDrawDockImage ( Self , EraseDockRect , DockRect , disHide )
        else:
            WidgetSet . DrawDefaultDockImage ( EraseDockRect , DockRect , disHide )
    FEraseDockRect := Rect ( MaxInt , 0 , MaxInt , 0 )

procedure TDragDockObject . MoveDockImage:
    //Draw the form outlines when the position has changed
    if not SameRect ( @ DockRect , @ EraseDockRect ) then:
        if HasOnDrawImage then:
            OnDrawDockImage ( Self , EraseDockRect , DockRect , disMove )
        else:
            WidgetSet . DrawDefaultDockImage ( EraseDockRect , DockRect , disMove )
        EraseDockRect := DockRect

function TDragDockObject . HasOnDrawImage : boolean:
    if Assigned ( OnDrawDockImage ) then:
        exit ( true )
    if WidgetSet . GetSystemMetrics ( SM_LCLHasFormAlphaBlend ) = 0 then:
        exit ( false )
    OnDrawDockImage := @ HintDockImage
    Result := true

{ TDragDockObjectEx }

constructor TDragDockObjectEx . Create ( AControl : TControl ):
    inherited Create ( AControl )
    FAutoFree := True

// included by controls.pp
