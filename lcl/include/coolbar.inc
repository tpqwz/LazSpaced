{%MainUnit ../comctrls.pp}

{******************************************************************************
                                  TCoolBar
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

{ TCoolBand }

constructor TCoolBand . Create ( aCollection : TCollection ):
    FBreak := True
    FColor := clDefault
    FControl := Nil
    FFixedBackground := True
    FImageIndex := - 1
    FMinHeight := cDefMinHeight
    FMinWidth := cDefMinWidth
    FParentBitmap := True
    FParentColor := True
    FVisible := True
    FWidth := cDefWidth
    inherited Create ( aCollection )
    Assert ( aCollection is TCoolBands , 'TCoolBand.Create: aCollection is not TCoolBands' )
    FCoolBar := TCoolBands ( aCollection ) . FCoolBar
    FBitmap := TBitmap . Create
    FBitmap . OnChange := @ InvalidateCoolBar

destructor TCoolBand . Destroy:
    FBitmap . Free
    inherited Destroy

procedure TCoolBand . Assign ( aSource : TPersistent ):
    var
        src : TCoolBand
        SrcCtrl : TWinControl
    if aSource is TCoolBand then:
        src := TCoolBand ( aSource )
        Bitmap := src . Bitmap
        Break := src . Break
        Color := src . Color
        FixedBackground := src . FixedBackground
        FixedSize := src . FixedSize
        HorizontalOnly := src . HorizontalOnly
        ImageIndex := src . ImageIndex
        MinHeight := src . MinHeight
        MinWidth := src . MinWidth
        ParentBitmap := src . ParentBitmap
        ParentColor := src . ParentColor
        Text := src . Text
        Visible := src . Visible
        SrcCtrl := Nil
        if Assigned ( src . Control ) then:
            SrcCtrl := FCoolBar . Owner . FindComponent ( src . Control . Name ) as TWinControl
        Control := SrcCtrl
    else:
        inherited Assign ( aSource )

procedure TCoolBand . AutosizeWidth:
    var
        h , w : Integer
    if Assigned ( FControl ) and FControl . AutoSize then:
        FControl . GetPreferredSize ( w , h )
        if FCoolBar . Vertical then:
            w := h
        inc ( w , CalcControlLeft + FCoolBar . HorizontalSpacing + cDivider )
        Width := Math . max ( FMinWidth , w )

function TCoolBand . CalcControlLeft : Integer:
    var
        aImageSize , xHelp : Integer
    Result := cGrabIndent + FCoolBar . GrabWidth + FCoolBar . HorizontalSpacing
    xHelp := Result
    if ( Text <> '' ) and FCoolBar . ShowText then:
        inc ( Result , FTextWidth + FCoolBar . HorizontalSpacing )
    if Assigned ( FCoolBar . Images ) then:
        if not FCoolBar . Vertical then:
            aImageSize := FCoolBar . Images . WidthForPPI [ FCoolBar . ImagesWidth , FCoolBar . Font . PixelsPerInch ]
        else:
            aImageSize := FCoolBar . Images . HeightForPPI [ FCoolBar . ImagesWidth , FCoolBar . Font . PixelsPerInch ]
        if ImageIndex >= 0 then:
            inc ( Result , aImageSize + FCoolBar . HorizontalSpacing )
    if Result = xHelp then:
        inc ( Result , FCoolBar . HorizontalSpacing )

function TCoolBand . CalcPreferredHeight : Integer:
    Result := FMinHeight
    if not FCoolBar . Vertical then:
        if Assigned ( FControl ) then:
            Result := max ( Result , FControl . Height + 2 * FCoolBar . VerticalSpacing )
        if Assigned ( FCoolBar . Images ) and ( ImageIndex >= 0 ) then:
            Result := max ( Result , FCoolBar . Images . HeightForPPI [ FCoolBar . ImagesWidth , FCoolBar . Font . PixelsPerInch ] + 2 * FCoolBar . VerticalSpacing )
    else:
        if Assigned ( FControl ) then:
            Result := max ( Result , FControl . Width + 2 * FCoolBar . VerticalSpacing )
        if Assigned ( FCoolBar . Images ) and ( ImageIndex >= 0 ) then:
            Result := max ( Result , FCoolBar . Images . WidthForPPI [ FCoolBar . ImagesWidth , FCoolBar . Font . PixelsPerInch ] + 2 * FCoolBar . VerticalSpacing )
    if FCoolBar . FShowText then:
        Result := max ( Result , FCoolBar . FTextHeight + 2 * FCoolBar . VerticalSpacing )
    //DebugLn('CalcPreferredHeight ', CalcPreferredHeightHor);

function TCoolBand . CalcPreferredWidth : Integer:
    Result := CalcControlLeft
    if Assigned ( Control ) then:
        inc ( Result , Control . Width + FCoolBar . HorizontalSpacing )
    inc ( Result , cDivider )
    Result := max ( FMinWidth , Result )

procedure TCoolBand . CalcTextWidth:
    if Assigned ( FCoolBar ) and not ( csLoading in FCoolBar . ComponentState ) then:
        FTextWidth := FCoolBar . Canvas . TextWidth ( FText )

function TCoolBand . GetDisplayName : string:
    Result := Text
    if Result = '' then:
        Result := ClassName

function TCoolBand . GetRight : Integer:
    Result := FLeft + FWidth

function TCoolBand . IsBitmapStored : Boolean:
    Result := not ParentBitmap

function TCoolBand . IsColorStored : Boolean:
    Result := not ParentColor

procedure TCoolBand . InvalidateCoolBar ( Sender : TObject ):
    Changed ( False )

function TCoolBand . GetVisible : Boolean:
    Result := FVisible and not ( FCoolBar . Vertical and FHorizontalOnly )

procedure TCoolBand . SetBitmap ( AValue : TBitmap ):
    FParentBitmap := False
    FBitmap . Assign ( AValue )
    Changed ( False )

procedure TCoolBand . SetBorderStyle ( AValue : TBorderStyle ):
    if FBorderStyle = AValue then:
        Exit
    FBorderStyle := AValue
    Changed ( False )

procedure TCoolBand . SetBreak ( AValue : Boolean ):
    if FBreak = AValue then:
        Exit
    FBreak := AValue
    Changed ( True )

procedure TCoolBand . SetColor ( AValue : TColor ):
    if FColor = AValue then:
        Exit
    FColor := AValue
    FParentColor := False
    Changed ( False )

procedure TCoolBand . SetControl ( AValue : TControl ):
    var
        aBand : TCoolBand
    if FControl = AValue then:
        Exit
    FControl := AValue
    if Assigned ( AValue ) then:
        AValue . Align := alNone
        aBand := TCoolBands ( Collection ) . FindBand ( AValue )
        if Assigned ( aBand ) and ( aBand <> Self ) then:
            aBand . SetControl ( Nil )
        //remove old association
        AValue . Parent := FCoolBar
    Changed ( True )

procedure TCoolBand . SetFixedBackground ( AValue : Boolean ):
    if FFixedBackground = AValue then:
        Exit
    FFixedBackground := AValue
    Changed ( False )

procedure TCoolBand . SetHorizontalOnly ( AValue : Boolean ):
    if FHorizontalOnly = AValue then:
        Exit
    FHorizontalOnly := AValue
    Changed ( FCoolBar . Vertical )

procedure TCoolBand . SetImageIndex ( AValue : TImageIndex ):
    if FImageIndex = AValue then:
        Exit
    FImageIndex := AValue
    Changed ( True )

procedure TCoolBand . SetMinHeight ( AValue : Integer ):
    if FMinHeight = AValue then:
        Exit
    FMinHeight := AValue
    Changed ( False )

procedure TCoolBand . SetMinWidth ( AValue : Integer ):
    if FMinWidth = AValue then:
        Exit
    FMinWidth := AValue
    Changed ( False )

procedure TCoolBand . SetParentBitmap ( AValue : Boolean ):
    if FParentBitmap = AValue then:
        Exit
    FParentBitmap := AValue
    Changed ( False )

procedure TCoolBand . SetParentColor ( AValue : Boolean ):
    if FParentColor = AValue then:
        Exit
    FParentColor := AValue
    Changed ( False )

procedure TCoolBand . SetText ( const AValue : TTranslateString ):
    if AValue = FText then:
        Exit
    FText := AValue
    CalcTextWidth
    Changed ( True )

procedure TCoolBand . SetVisible ( AValue : Boolean ):
    if FVisible = AValue then:
        Exit
    FVisible := AValue
    if Assigned ( FControl ) then:
        FControl . Visible := AValue
    Changed ( True )

procedure TCoolBand . SetWidth ( AValue : Integer ):
    if AValue = FWidth then:
        Exit
    if AValue < FMinWidth then:
        AValue := FMinWidth
    FWidth := AValue
    Changed ( True )

{ TCoolBands }

constructor TCoolBands . Create ( ACoolBar : TCustomCoolBar ):
    inherited Create ( TCoolBand )
    FCoolBar := ACoolBar

function TCoolBands . Add : TCoolBand:
    Result := TCoolBand ( inherited Add )
    //DebugLn('TCoolBands.Add');

function TCoolBands . FindBand ( AControl : TControl ) : TCoolBand:
    var
        i : Integer
    Result := Nil
    for i := 0 to Count - 1 do:
        if GetItem ( i ) . FControl = AControl then:
            Exit ( GetItem ( i ) )

function TCoolBands . FindBandindex ( AControl : TControl ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Count - 1 do:
        if GetItem ( i ) . FControl = AControl then:
            Exit ( i )

procedure TCoolBands . Notify ( aItem : TCollectionItem ; aAction : TCollectionNotification ):
    inherited Notify ( aItem , aAction )
    if aAction = cnAdded then:
        //DebugLn('TCoolBands.Notify: aAction = cnAdded');
        TCoolBand ( aItem ) . FCoolBar := FCoolBar

procedure TCoolBands . Update ( aItem : TCollectionItem ):
    inherited Update ( aItem )
    if Assigned ( FCoolBar ) then:
        //DebugLn('Bands.Update calls CalcAndAlign');
        if not Assigned ( aItem ) then:
            FCoolBar . CalculateAndAlign
        FCoolBar . Invalidate

function TCoolBands . GetItem ( Index : Integer ) : TCoolBand:
    Result := TCoolBand ( inherited GetItem ( Index ) )

function TCoolBands . GetOwner : TPersistent:
    Result := FCoolBar

procedure TCoolBands . SetItem ( Index : Integer ; Value : TCoolBand ):
    inherited SetItem ( Index , Value )

{ TCustomCoolBar }

constructor TCustomCoolBar . Create ( AOwner : TComponent ):
    FBands := TCoolBands . Create ( Self )
    inherited Create ( AOwner )
    ControlStyle := ControlStyle - [ csSetCaption ] + [ csAcceptsControls , csNoFocus , csOpaque , csParentBackground , csReplicatable ]
    Align := alTop
    Height := 75
    ParentColor := True
    ParentFont := True
    FBandBorderStyle := bsSingle
    FBandMaximize := bmClick
    FBitmap := TBitmap . Create
    FBitmap . OnChange := @ BitmapOrImageListChange
    FBorderEdges := EdgeBorders
    FBorderLeft := 2
    FBorderTop := 2
    FBorderRight := 2
    FBorderBottom := 2
    FBorderWidth := 2
    FGrabStyle := cDefGrabStyle
    FGrabWidth := cDefGrabWidth
    FHorizontalSpacing := cDefHorSpacing
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ BitmapOrImageListChange
    FShowText := True
    FThemed := True
    FVerticalSpacing := cDefVertSpacing
    UseDockManager := True

destructor TCustomCoolBar . Destroy:
    FImageChangeLink . Free
    FBitmap . Free
    FBands . Free
    inherited Destroy

function TCustomCoolBar . GetAlign : TAlign:
    Result := inherited Align

procedure TCustomCoolBar . SetAlign ( aValue : TAlign ):
    var
        Old : TAlign
    Old := inherited Align
    if aValue = Old then:
        Exit
    inherited Align := aValue
    if csReading in ComponentState then:
        Exit
    Vertical := ( aValue in [ alLeft , alRight ] )

procedure TCustomCoolBar . SetAutoSize ( Value : Boolean ):
    inherited SetAutoSize ( Value )
    if Value then:
        CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . SetBandBorderStyle ( AValue : TBorderStyle ):
    if FBandBorderStyle = AValue then:
        Exit
    FBandBorderStyle := AValue
    Invalidate

procedure TCustomCoolBar . SetBands ( AValue : TCoolBands ):
    FBands . Assign ( AValue )

procedure TCustomCoolBar . SetBitmap ( AValue : TBitmap ):
    FBitmap . Assign ( AValue )

procedure TCustomCoolBar . SetCursor ( Value : TCursor ):
    inherited SetCursor ( Value )
    if not FLockCursor then:
        FCursorBkgnd := Value

procedure TCustomCoolBar . SetGrabStyle ( AValue : TGrabStyle ):
    if FGrabStyle = AValue then:
        Exit
    FGrabStyle := AValue
    Invalidate

procedure TCustomCoolBar . SetGrabWidth ( AValue : Integer ):
    if FGrabWidth = AValue then:
        Exit
    FGrabWidth := AValue
    CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . SetHorizontalSpacing ( AValue : Integer ):
    if FHorizontalSpacing = AValue then:
        Exit
    FHorizontalSpacing := AValue
    CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . SetImages ( AValue : TCustomImageList ):
    if Assigned ( FImages ) then:
        FImages . UnRegisterChanges ( FImageChangeLink )
    FImages := AValue
    if Assigned ( FImages ) then:
        AValue . RegisterChanges ( FImageChangeLink )
        AValue . FreeNotification ( Self )
    CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . SetImagesWidth ( const aImagesWidth : Integer ):
    if FImagesWidth = aImagesWidth then:
        Exit
    FImagesWidth := aImagesWidth
    CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . SetShowText ( AValue : Boolean ):
    if FShowText = AValue then:
        Exit
    FShowText := AValue
    CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . SetThemed ( AValue : Boolean ):
    if FThemed = AValue then:
        Exit
    FThemed := AValue
    Invalidate

procedure TCustomCoolBar . SetVertical ( AValue : Boolean ):
    var
        aRect : TRect
    if FVertical = aValue then:
        Exit
    FVertical := AValue
    AdjustSize
    CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . SetVerticalSpacing ( AValue : Integer ):
    if FVerticalSpacing = AValue then:
        Exit
    FVerticalSpacing := AValue
    CalculateAndAlign
    Invalidate

procedure TCustomCoolBar . AlignControls ( AControl : TControl ; var RemainingClientRect : TRect ):
    var
        aAnchor : TAnchorKind
        i : Integer
    //DebugLn('AlignControls');
    if wcfAligningControls in FWinControlFlags then:
        Exit
    if not FRightToLeft then:
        aAnchor := akLeft
    else:
        aAnchor := akRight
    for i := 0 to Bands . Count - 1 do:
        if Assigned ( Bands [ i ] . FControl ) then:
            Bands [ i ] . Control . Align := alNone
            Bands [ i ] . FControl . BorderSpacing . Around := 0
            Bands [ i ] . FControl . Anchors := [ akTop , aAnchor ]
            if not Vertical then:
                Bands [ i ] . FControl . AnchorParallel ( aAnchor , Bands [ i ] . FControlLeft , Self )
                Bands [ i ] . FControl . AnchorParallel ( akTop , Bands [ i ] . FControlTop , Self )
            else:
                Bands [ i ] . FControl . AnchorParallel ( akTop , Bands [ i ] . FControlLeft , Self )
                Bands [ i ] . FControl . AnchorParallel ( aAnchor , Bands [ i ] . FControlTop , Self )
    inherited AlignControls ( AControl , RemainingClientRect )

procedure TCustomCoolBar . AutosizeBands:
    var
        i : Integer
    BeginUpdate
    for i := 0 to Bands . Count - 1 do:
        Bands [ i ] . AutosizeWidth
    EndUpdate

procedure TCustomCoolBar . BitmapOrImageListChange ( Sender : TObject ):
    Invalidate

procedure TCustomCoolBar . CalculateAndAlign:
    var
        i , x , y , aBandHeight , aBorderLeft , aCountM1 , aLeft , aPrefSize , aStartIndex , aTop , aWidth , NewWidth , NewHeight : Integer
        aRowEnd : Boolean
    //DebugLn('CalculateAndAlign');
    if ( FUpdateCount > 0 ) or ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) then:
        Exit
    aCountM1 := FBands . Count - 1
    x := 0
    for i := 0 to aCountM1 do:
        if FBands [ i ] . Visible then:
            inc ( x )
    SetLength ( FVisiBands , x )
    x := 0
    for i := 0 to aCountM1 do:
        if FBands [ i ] . Visible then:
            FVisiBands [ x ] := FBands [ i ]
            inc ( x )
    aCountM1 := x - 1
    if not Vertical then:
        if not FRightToLeft then:
            aBorderLeft := FBorderLeft
        else:
            aBorderLeft := FBorderRight
        aPrefSize := FBorderTop + FBorderBottom
    else:
        aBorderLeft := FBorderTop
        aPrefSize := FBorderLeft + FBorderRight - TCoolBand . cDivider
    //do not use FBands from this point, only FVisiBands
    aBandHeight := 0
    aStartIndex := 0
    //set all Bands in row to uniform height
    aRowEnd := True
    aLeft := aBorderLeft
    for i := 0 to aCountM1 do:
        if aRowEnd or FVisiBands [ i ] . Break then:
            aLeft := aBorderLeft
        if FVisiBands [ i ] . Control is TToolBar then:
            if TToolBar ( FVisiBands [ i ] . Control ) . IsVertical then:
                TToolBar ( FVisiBands [ i ] . Control ) . WrapButtons ( Height , NewWidth , NewHeight , true )
            else:
                TToolBar ( FVisiBands [ i ] . Control ) . WrapButtons ( Width , NewWidth , NewHeight , true )
            FVisiBands [ i ] . Control . Width := NewWidth
            FVisiBands [ i ] . Control . Height := NewHeight
        aBandHeight := Max ( aBandHeight , FVisiBands [ i ] . CalcPreferredHeight )
        aRowEnd := ( i = aCountM1 )
        inc ( aLeft , FVisiBands [ i ] . Width )
        aRowEnd := aRowEnd or ( ( i < aCountM1 ) and RowEndHelper ( ALeft , i ) )
        if aRowEnd then:
            inc ( aPrefSize , aBandHeight + TCoolBand . cDivider )
            for y := aStartIndex to i do:
                FVisiBands [ y ] . FHeight := aBandHeight
            aBandHeight := 0
            aStartIndex := i + 1
    if not Vertical then:
        aTop := FBorderTop
    else:
        if not FRightToLeft then:
            aTop := FBorderLeft
        else:
            aTop := FBorderRight
            if not AutoSize then:
                aPrefSize := Width
    aRowEnd := True
    include ( FWinControlFlags , wcfAligningControls )
    for i := 0 to aCountM1 do:
        if aRowEnd or FVisiBands [ i ] . Break then:
            aLeft := aBorderLeft
        if not FRightToLeft or Vertical then:
            FVisiBands [ i ] . FLeft := aLeft
        else:
            FVisiBands [ i ] . FLeft := Width - aLeft - FVisiBands [ i ] . Width
        FVisiBands [ i ] . FRealLeft := FVisiBands [ i ] . FLeft
        if not Vertical or not FRightToLeft then:
            FVisiBands [ i ] . FTop := aTop
        else:
            FVisiBands [ i ] . FTop := Width - aTop - FVisiBands [ i ] . Height
        if Assigned ( FVisiBands [ i ] . Control ) then:
            x := FVisiBands [ i ] . CalcControlLeft
            aWidth := FVisiBands [ i ] . Width - x - HorizontalSpacing - TCoolBand . cDivider
            if not FRightToLeft then:
                inc ( x , aLeft )
                if not Vertical then:
                    FVisiBands [ i ] . Control . Left := x
                else:
                    FVisiBands [ i ] . Control . Top := x
                FVisiBands [ i ] . FControlLeft := x - aBorderLeft
            else:
                if not Vertical then:
                    x := FVisiBands [ i ] . FLeft + TCoolBand . cDivider + HorizontalSpacing
                    FVisiBands [ i ] . Control . Left := x
                    FVisiBands [ i ] . FControlLeft := Width - x - Bands [ i ] . FControl . Width - aBorderLeft
                else:
                    inc ( x , aLeft )
                    FVisiBands [ i ] . Control . Top := x
                    FVisiBands [ i ] . FControlLeft := x - aBorderLeft
            if not Vertical then:
                y := aTop + ( FVisiBands [ i ] . FHeight - FVisiBands [ i ] . Control . Height ) div 2
                FVisiBands [ i ] . FControlTop := y - FBorderTop
                FVisiBands [ i ] . Control . Top := FVisiBands [ i ] . FControlTop + FBorderTop
                FVisiBands [ i ] . Control . Width := aWidth
            else:
                y := aTop + ( FVisiBands [ i ] . FHeight - FVisiBands [ i ] . Control . Width ) div 2
                if not FRightToLeft then:
                    FVisiBands [ i ] . Control . Left := y
                    FVisiBands [ i ] . FControlTop := y - FBorderLeft
                else:
                    FVisiBands [ i ] . Control . Left := aPrefSize - y - FVisiBands [ i ] . Control . Width
                    FVisiBands [ i ] . FControlTop := y - FBorderRight
                FVisiBands [ i ] . Control . Height := aWidth
        x := FVisiBands [ i ] . Width
        inc ( aLeft , x )
        aRowEnd := IsRowEnd ( aLeft , i )
        if aRowEnd or ( i = aCountM1 ) then:
            if not Vertical then:
                FVisiBands [ i ] . FRealWidth := x + Width - aLeft - FBorderRight
                if FRightToLeft then:
                    FVisiBands [ i ] . FRealLeft := FBorderLeft
            else:
                FVisiBands [ i ] . FRealWidth := x + Height - aLeft - FBorderBottom
        else:
            FVisiBands [ i ] . FRealWidth := x
        if aRowEnd then:
            inc ( aTop , FVisiBands [ i ] . FHeight + TCoolBand . cDivider )
    if AutoSize then:
        if aCountM1 >= 0 then:
            DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomCoolBar.CalculateAndAlign' ) {$ENDIF}
        inc ( FUpdateCount )
        try:
            InvalidatePreferredSize
            AdjustSize
        finally:
            if aCountM1 >= 0 then:
                EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomCoolBar.CalculateAndAlign' ) {$ENDIF}
            dec ( FUpdateCount )
    exclude ( FWinControlFlags , wcfAligningControls )

procedure TCustomCoolBar . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        i , x , aCountM1 : Integer
    aCountM1 := length ( FVisiBands ) - 1
    if not Vertical then:
        if aCountM1 >= 0 then:
            PreferredHeight := FVisiBands [ aCountM1 ] . FTop + FVisiBands [ aCountM1 ] . FHeight + FBorderBottom
        else:
            PreferredHeight := FBorderTop + FBorderBottom
        PreferredWidth := 0
    else:
        PreferredHeight := 0
        if aCountM1 >= 0 then:
            if not FRightToLeft then:
                PreferredWidth := FVisiBands [ aCountM1 ] . FTop + FVisiBands [ aCountM1 ] . FHeight + FBorderRight
            else:
                PreferredWidth := FBorderLeft + FVisiBands [ 0 ] . FTop + FVisiBands [ 0 ] . FHeight - FVisiBands [ aCountM1 ] . FTop + FBorderRight
                x := FVisiBands [ aCountM1 ] . FTop - FBorderLeft
                for i := 0 to aCountM1 do:
                    FVisiBands [ i ] . FTop := FVisiBands [ i ] . FTop - x
        else:
            PreferredWidth := FBorderLeft + FBorderRight

function TCustomCoolBar . CalculateRealIndex ( AVisibleIndex : Integer ) : Integer:
    var
        i , aInvisibles , aVisibles : Integer
    aInvisibles := 0
    aVisibles := 0
    for i := 0 to FBands . Count - 1 do:
        if not FBands [ i ] . Visible then:
            inc ( aInvisibles )
        else:
            inc ( aVisibles )
        if aVisibles > AVisibleIndex then:
            break
    Result := AVisibleIndex + aInvisibles

procedure TCustomCoolBar . ChangeCursor ( ABand , AGrabber : Boolean ):
    FLockCursor := True
    if ABand then:
        if not AGrabber then:
            Cursor := crDefault
        else if not Vertical then:
            Cursor := crHSplit
        else:
            Cursor := crVSplit
    else:
        Cursor := FCursorBkgnd
    FLockCursor := False

procedure TCustomCoolBar . CMBiDiModeChanged ( var Message : TLMessage ):
    inherited CMBiDiModeChanged ( Message )
    FRightToLeft := IsRightToLeft
    CalculateAndAlign

procedure TCustomCoolBar . CreateWnd:
    inherited CreateWnd
    FCursorBkgnd := Cursor
    DoFontChanged
    CalculateAndAlign

procedure TCustomCoolBar . DoFontChanged:
    var
        i : Integer
    if not Canvas . HandleAllocated then:
        Exit
    FTextHeight := Canvas . TextHeight ( 'Žy|' )
    for i := 0 to FBands . Count - 1 do:
        FBands [ i ] . CalcTextWidth

procedure TCustomCoolBar . DrawTiledBitmap ( ARect : TRect ; ABitmap : TBitmap ):
    var
        i , j , x , y , aWidth , aHeight : Integer
    aWidth := ABitmap . Width
    aHeight := ABitmap . Height
    x := ( ARect . Right - ARect . Left ) div aWidth
    y := ( ARect . Bottom - ARect . Top ) div aHeight
    if ( ( ARect . Right - ARect . Left ) mod aWidth ) = 0 then:
        dec ( x )
    if ( ( ARect . Bottom - ARect . Top ) mod aHeight ) = 0 then:
        dec ( y )
    Canvas . Clipping := True
    Canvas . ClipRect := ARect
    for i := 0 to x do:
        for j := 0 to y do:
            Canvas . Draw ( ARect . Left + i * aWidth , ARect . Top + j * aHeight , ABitmap )
    Canvas . Clipping := False

procedure TCustomCoolBar . EndUpdate:
    inherited EndUpdate
    //DebugLn('EndUpdate calls CalculateAndAlign');
    if FUpdateCount = 0 then:
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomCoolBar.EndUpdate' ) {$ENDIF}
        try:
            CalculateAndAlign
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomCoolBar.EndUpdate' ) {$ENDIF}
        Invalidate

procedure TCustomCoolBar . FontChanged ( Sender : TObject ):
    inherited FontChanged ( Sender )
    DoFontChanged
    //DebugLn('FontChanged calls CalculateAndAlign');
    CalculateAndAlign

procedure TCustomCoolBar . InsertControl ( AControl : TControl ; Index : integer ):
    var
        aBand : TCoolBand
    inherited InsertControl ( AControl , Index )
    //DebugLn('TCustomCoolBar.InsertControl '+inttostr(FUpdateCount));
    if ( AControl is TWinControl ) and not ( csLoading in ComponentState ) then:
        aBand := Bands . FindBand ( AControl )
        if aBand = Nil then:
            //DebugLn('TCoolBar.InsertControl: Adding band for Comp=' + AControl.Name + ', class=' + AControl.ClassName);
            BeginUpdate
            aBand := FBands . Add
            aBand . Control := AControl
            aBand . Width := aBand . CalcPreferredWidth
            EndUpdate

procedure TCustomCoolBar . Invalidate:
    var
        aBorderWidth : Integer
    aBorderWidth := 0
    if EdgeOuter <> esNone then:
        inc ( aBorderWidth )
    if EdgeInner <> esNone then:
        inc ( aBorderWidth )
    if ( FBorderWidth <> aBorderWidth ) or ( FBorderEdges <> EdgeBorders ) then:
        FBorderWidth := aBorderWidth
        FBorderEdges := EdgeBorders
        if ebLeft in EdgeBorders then:
            FBorderLeft := aBorderWidth
        else:
            FBorderLeft := 0
        if ebTop in EdgeBorders then:
            FBorderTop := aBorderWidth
        else:
            FBorderTop := 0
        if ebRight in EdgeBorders then:
            FBorderRight := aBorderWidth
        else:
            FBorderRight := 0
        if ebBottom in EdgeBorders then:
            FBorderBottom := aBorderWidth
        else:
            FBorderBottom := 0
        CalculateAndAlign
        //DebugLn('Change BorderEdge');
    inherited Invalidate

function TCustomCoolBar . IsFirstAtRow ( ABand : Integer ) : Boolean:
    if not Vertical then:
        if not FRightToLeft then:
            Result := ( FVisiBands [ ABand ] . FLeft = FBorderLeft )
        else:
            Result := ( FVisiBands [ ABand ] . Right = Width - FBorderRight )
    else:
        Result := ( FVisiBands [ ABand ] . FLeft = FBorderTop )

function TCustomCoolBar . IsRowEnd ( ALeft , AVisibleIndex : Integer ) : Boolean:
    Result := ( AVisibleIndex < length ( FVisiBands ) - 1 ) and RowEndHelper ( ALeft , AVisibleIndex )

procedure TCustomCoolBar . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        aBand : Integer
        aGrabber : Boolean
    inherited MouseDown ( Button , Shift , X , Y )
    if Button = mbRight then:
        Cursor := crDefault
        Exit
    MouseToBandPos ( X , Y , aBand , aGrabber )
    FDraggedBandIndex := aBand
    if ( aBand >= 0 ) and ( length ( FVisiBands ) >= 1 ) then:
        //hit any Band
        if not aGrabber or IsFirstAtRow ( aBand ) or FFixedSize or FVisiBands [ aBand - 1 ] . FFixedSize then:
            if not FFixedOrder then:
                FDragBand := dbMove
            //move Band
        else:
            //resize Band
            if not FFixedSize and not FVisiBands [ aBand - 1 ] . FFixedSize then:
                FDragBand := dbResize
                if not Vertical then:
                    if not FRightToLeft then:
                        FDragInitPos := X - FVisiBands [ aBand - 1 ] . FWidth - FVisiBands [ aBand - 1 ] . FLeft
                    else:
                        FDragInitPos := FVisiBands [ aBand - 1 ] . FLeft - X
                else:
                    FDragInitPos := Y - FVisiBands [ aBand - 1 ] . FWidth - FVisiBands [ aBand - 1 ] . FLeft

procedure TCustomCoolBar . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        aBand : Integer
        aGrabber : Boolean
    inherited MouseMove ( Shift , X , Y )
    if length ( FVisiBands ) > 0 then:
        case FDragBand of:
            dbNone:
                MouseToBandPos ( X , Y , aBand , aGrabber )
                if aBand >= 0 then:
                    if aGrabber and ( aBand > 0 ) and not FVisiBands [ aBand - 1 ] . FixedSize and not FFixedSize and not IsFirstAtRow ( aBand ) then:
                        ChangeCursor ( True , True )
                    else if length ( FVisiBands ) > 1 then:
                        ChangeCursor ( not FixedOrder , False )
                else:
                    ChangeCursor ( False , False )
            dbResize:
                if not Vertical then:
                    if not FRightToLeft then:
                        FVisiBands [ FDraggedBandIndex - 1 ] . Width := X - FDragInitPos - FVisiBands [ FDraggedBandIndex - 1 ] . FLeft
                    else:
                        FVisiBands [ FDraggedBandIndex - 1 ] . Width := - X - FDragInitPos + FVisiBands [ FDraggedBandIndex - 1 ] . Right
                else:
                    FVisiBands [ FDraggedBandIndex - 1 ] . Width := Y - FDragInitPos - FVisiBands [ FDraggedBandIndex - 1 ] . FLeft
            dbMove:
                if FDraggedBandIndex > - 1 then:
                    Cursor := crDrag
                    if DragManager . CanStartDragging ( self , - 1 , X , Y ) then:
                        DragManager . DragStart ( FVisiBands [ FDraggedBandIndex ] . Control , True , - 1 , True )
                        Cursor := crDefault
                        FDraggedBandIndex := - 1

procedure TCustomCoolBar . MouseToBandPos ( X , Y : Integer ; out ABand : Integer ; out AGrabber : Boolean ):
    var
        i , aCountM1 , aLeft , aTop : Integer
    ABand := low ( Integer )
    AGrabber := False
    aCountM1 := length ( FVisiBands ) - 1
    if Vertical then:
        i := Y
        Y := X
        X := i
    if aCountM1 >= 0 then:
        if not Vertical or not FRightToLeft then:
            if Y > ( FVisiBands [ aCountM1 ] . Top + FVisiBands [ aCountM1 ] . Height + TCoolBand . cDivider ) then:
                ABand := cNewRowBelow
            //new row, i.e. free space below the last row
            else if Y < 0 then:
                ABand := cNewRowAbove
            //new row, i.e. free space above the first row
        else:
            if Y < ( FVisiBands [ aCountM1 ] . Top ) then:
                ABand := cNewRowBelow
            //new row, i.e. free space below the last row
            else if Y > Width then:
                ABand := cNewRowAbove
            //new row, i.e. free space space above the first row
        if ABand = low ( Integer ) then:
            for i := 0 to aCountM1 do:
                aLeft := FVisiBands [ i ] . FRealLeft
                aTop := FVisiBands [ i ] . FTop
                if PtInRect ( Rect ( aLeft , aTop , aLeft + FVisiBands [ i ] . FRealWidth , aTop + FVisiBands [ i ] . FHeight ) , Point ( X , Y ) ) then:
                    ABand := i
                    //DebugLn('Mouse over Band ', i);
                    if not FRightToLeft or Vertical then:
                        AGrabber := ( X <= ( aLeft + GrabWidth + 1 ) )
                    else:
                        AGrabber := ( X >= ( FVisiBands [ i ] . FLeft + FVisiBands [ i ] . Width - GrabWidth - 1 ) )
                    //DebugLn('Grabber '+BoolToStr(AGrabber), ' hit', ' not hit');
                    Exit
                    //Exit!

procedure TCustomCoolBar . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        aBand , w , h , offs : Integer
        newRowBelow , needRecalc , needBandMaximize , aGrabber : Boolean
    inherited MouseUp ( Button , Shift , X , Y )
    if FBandMaximize <> bmNone then:
        case FBandMaximize of:
            bmClick:
                needBandMaximize := true
            bmDblClick:
                needBandMaximize := ssDouble in Shift
            else:
                needBandMaximize := false
        if needBandMaximize then:
            MouseToBandPos ( X , Y , aBand , aGrabber )
            if aGrabber and Assigned ( FVisiBands [ aBand ] . control ) then:
                w := 0
                h := 0
                FVisiBands [ aBand ] . control . GetPreferredSize ( w , h )
                offs := FVisiBands [ aBand ] . CalcControlLeft + FVisiBands [ aBand ] . cDivider + HorizontalSpacing
                if vertical then:
                    FVisiBands [ aBand ] . width := offs + h
                else:
                    FVisiBands [ aBand ] . width := offs + w
                FDraggedBandIndex := - 1
    if ( FDragBand = dbMove ) and ( FDraggedBandIndex <> - 1 ) then:
        needRecalc := False
        MouseToBandPos ( X , Y , aBand , newRowBelow )
        //newRowBelow is NOT used here
        if aBand >= cNewRowAbove then:
            if aBand = cNewRowAbove then:
                if FDraggedBandIndex = 0 then:
                    if FVisiBands [ 0 ] . FTop = FVisiBands [ 1 ] . FTop then:
                        FVisiBands [ 1 ] . FBreak := True
                        needRecalc := True
                else:
                    FVisiBands [ 1 ] . FBreak := True
                    FVisiBands [ FDraggedBandIndex ] . Index := 0
            else:
                newRowBelow := ( aBand = cNewRowBelow )
                if newRowBelow then:
                    aBand := length ( FVisiBands ) - 1
                if Vertical then:
                    X := Y
                if aBand <> FDraggedBandIndex then:
                    //move to new position
                    if FVisiBands [ FDraggedBandIndex ] . FBreak and ( FDraggedBandIndex < ( length ( FVisiBands ) - 1 ) ) then:
                        FVisiBands [ FDraggedBandIndex + 1 ] . FBreak := True
                    if not newRowBelow and ( ( ( not FRightToLeft or Vertical ) and ( X > ( FVisiBands [ aBand ] . FLeft + FVisiBands [ aBand ] . Width ) ) ) or ( ( FRightToLeft and not Vertical ) and ( X < FVisiBands [ aBand ] . FLeft ) ) ) then:
                        //beyond the last band in row
                        FVisiBands [ FDraggedBandIndex ] . FBreak := False
                        if FDraggedBandIndex > aBand then:
                            FVisiBands [ FDraggedBandIndex ] . Index := CalculateRealIndex ( aBand + 1 )
                        else:
                            FVisiBands [ FDraggedBandIndex ] . Index := CalculateRealIndex ( aBand )
                        needRecalc := ( FDraggedBandIndex = ( aBand + 1 ) )
                    else:
                        //on another Band
                        FVisiBands [ FDraggedBandIndex ] . FBreak := FVisiBands [ aBand ] . Break
                        if FDraggedBandIndex > aBand then:
                            //move up or left
                            FVisiBands [ aBand ] . FBreak := False
                            FVisiBands [ FDraggedBandIndex ] . Index := CalculateRealIndex ( aBand )
                        else:
                            //move down or right
                            if not newRowBelow then:
                                if ( FVisiBands [ FDraggedBandIndex ] . FTop = FVisiBands [ aBand ] . FTop ) then:
                                    //the same row
                                    FVisiBands [ FDraggedBandIndex ] . FBreak := False
                                    FVisiBands [ FDraggedBandIndex ] . Index := CalculateRealIndex ( aBand )
                                else:
                                    //other row
                                    FVisiBands [ aBand ] . FBreak := False
                                    FVisiBands [ FDraggedBandIndex ] . Index := CalculateRealIndex ( aBand - 1 )
                                    needRecalc := ( FDraggedBandIndex = ( aBand - 1 ) )
                            else:
                                //new row
                                FVisiBands [ FDraggedBandIndex ] . FBreak := True
                                FVisiBands [ FDraggedBandIndex ] . Index := CalculateRealIndex ( aBand )
                else if newRowBelow then:
                    //last Band in last row moved to new row
                    FVisiBands [ aBand ] . FBreak := True
                    needRecalc := True
            if needRecalc then:
                //necessary only when no Index is changed
                CalculateAndAlign
                Invalidate
        Cursor := crDefault
        if Assigned ( FOnChange ) then:
            FOnChange ( Self )
    FDragBand := dbNone

procedure TCustomCoolBar . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if csDestroying in ComponentState then:
        Exit
    if Operation = opRemove then:
        //DebugLn('TCoolBar.Notification: Operation = opRemove');
        if AComponent = FImages then:
            Images := Nil

procedure TCustomCoolBar . Paint:
    var
        i : Integer
        aGrabDetails , aBackground : TThemedElementDetails
        aGrabStyle : TGrabStyle
        aRaisedBevel : Boolean
        aRect : TRect
    const
        arBevel : array [ False .. True ] of TColor = ( clBtnShadow , clBtnHighlight )

    function GetCaptionColorDisabled : TColor:
        var
            r1 , g1 , b1 : Byte
            aColor : TColor
        aColor := Font . Color
        if aColor = clDefault then:
            aColor := clBtnText
        GetRGBValues ( ColorToRGB ( aColor ) , r1 , g1 , b1 )
        i := r1 div 3 + g1 div 3 + b1 div 3
        GetRGBValues ( ColorToRGB ( Brush . Color ) , r1 , g1 , b1 )
        i := ( i + ( r1 div 3 + g1 div 3 + b1 div 3 ) ) div 2
        Result := RGBToColor ( i , i , i )

    procedure PaintGrabber ( aRect : TRect ):
        var
            l , w : SmallInt
        case aGrabStyle of:
            gsSimple:
                Canvas . Pen . Color := clBtnHighlight
                Canvas . Line ( aRect . Left , aRect . Top , aRect . Right , aRect . Top )
                Canvas . Line ( aRect . Left , aRect . Top , aRect . Left , aRect . Bottom + 1 )
                Canvas . Pen . Color := clBtnShadow
                Canvas . Line ( aRect . Left , aRect . Bottom , aRect . Right , aRect . Bottom )
                Canvas . Line ( aRect . Right , aRect . Top , aRect . Right , aRect . Bottom + 1 )
            gsDouble:
                w := ( FGrabWidth - 2 ) div 2
                Canvas . Pen . Color := clBtnHighlight
                if not Vertical then:
                    Canvas . Line ( aRect . Left , aRect . Top , aRect . Left + w , aRect . Top )
                    Canvas . Line ( aRect . Left , aRect . Top , aRect . Left , aRect . Bottom + 1 )
                    Canvas . Line ( aRect . Right - w , aRect . Top , aRect . Right , aRect . Top )
                    Canvas . Line ( aRect . Right - w , aRect . Top , aRect . Right - w , aRect . Bottom + 1 )
                else:
                    Canvas . Line ( aRect . Left , aRect . Top , aRect . Left , aRect . Top + w )
                    Canvas . Line ( aRect . Left , aRect . Top , aRect . Right + 1 , aRect . Top )
                    Canvas . Line ( aRect . Left , aRect . Bottom - w , aRect . Right , aRect . Bottom - w )
                    Canvas . Line ( aRect . Left , aRect . Bottom - w , aRect . Left , aRect . Bottom + 1 )
                Canvas . Pen . Color := clBtnShadow
                if not Vertical then:
                    Canvas . Line ( aRect . Left , aRect . Bottom , aRect . Left + w , aRect . Bottom )
                    Canvas . Line ( aRect . Left + w , aRect . Top , aRect . Left + w , aRect . Bottom + 1 )
                    Canvas . Line ( aRect . Right - w , aRect . Bottom , aRect . Right , aRect . Bottom )
                    Canvas . Line ( aRect . Right , aRect . Top , aRect . Right , aRect . Bottom + 1 )
                else:
                    Canvas . Line ( aRect . Left , aRect . Top + w , aRect . Right , aRect . Top + w )
                    Canvas . Line ( aRect . Right , aRect . Top , aRect . Right , aRect . Top + w + 1 )
                    Canvas . Line ( aRect . Left , aRect . Bottom , aRect . Right , aRect . Bottom )
                    Canvas . Line ( aRect . Right , aRect . Bottom - w , aRect . Right , aRect . Bottom + 1 )
            gsHorLines:
                l := ( aRect . Bottom - aRect . Top + 1 ) div 3
                inc ( aRect . Top )
                Canvas . Pen . Color := clBtnShadow
                for w := 0 to l - 1 do:
                    Canvas . Line ( aRect . Left , aRect . Top + w * 3 , aRect . Right , aRect . Top + w * 3 )
                Canvas . Pen . Color := clBtnHighlight
                inc ( aRect . Top )
                for w := 0 to l - 1 do:
                    Canvas . Line ( aRect . Left , aRect . Top + w * 3 , aRect . Right , aRect . Top + w * 3 )
            gsVerLines:
                l := ( aRect . Right - aRect . Left + 1 ) div 3
                inc ( aRect . Left )
                Canvas . Pen . Color := clBtnShadow
                for w := 0 to l - 1 do:
                    Canvas . Line ( aRect . Left + w * 3 , aRect . Top , aRect . Left + w * 3 , aRect . Bottom + 1 )
                Canvas . Pen . Color := clBtnHighlight
                inc ( aRect . Left )
                for w := 0 to l - 1 do:
                    Canvas . Line ( aRect . Left + w * 3 , aRect . Top , aRect . Left + w * 3 , aRect . Bottom + 1 )
            gsGripper:
                dec ( aRect . Top )
                inc ( aRect . Bottom )
                Canvas . ClipRect := aRect
                Canvas . Clipping := True
                ThemeServices . DrawElement ( Canvas . Handle , aGrabDetails , aRect )
                Canvas . Clipping := False
            gsButton:
                dec ( aRect . Top )
                inc ( aRect . Bottom )
                ThemeServices . DrawElement ( Canvas . Handle , aGrabDetails , aRect )

    procedure PaintSeparator ( Y : Integer ):
        //DebugLn('PaintSeparator');
        if not Vertical then:
            Canvas . Pen . Color := arBevel [ aRaisedBevel ]
            Canvas . Line ( FBorderLeft , Y , Width - FBorderRight , Y )
            inc ( Y )
            Canvas . Pen . Color := arBevel [ not aRaisedBevel ]
            Canvas . Line ( FBorderLeft , Y , Width - FBorderRight , Y )
        else:
            Canvas . Pen . Color := arBevel [ aRaisedBevel ]
            Canvas . Line ( Y , FBorderTop , Y , Height - FBorderBottom )
            inc ( Y )
            Canvas . Pen . Color := arBevel [ not aRaisedBevel ]
            Canvas . Line ( Y , FBorderTop , Y , Height - FBorderBottom )

    var
        k , x , aCountM1 , aLeft , aTop : Integer
        aRowEnd : Boolean
        aColor : TColor
        aDetails : TThemedElementDetails
        aFlags : Cardinal
        aImageSize : TSize
    inherited Paint
    if Assigned ( FImages ) then:
        aImageSize := FImages . SizeForPPI [ ImagesWidth , Font . PixelsPerInch ]
    //DebugLn('TCoolBar.Paint');
    //draw Bitmap Background
    if FBitmap . Width > 0 then:
        DrawTiledBitmap ( ClientRect , FBitmap )
    else:
        if FThemed then:
            aBackground := ThemeServices . GetElementDetails ( trRebarRoot )
            ThemeServices . DrawElement ( Canvas . Handle , aBackground , ClientRect )
    aCountM1 := length ( FVisiBands ) - 1
    if aCountM1 >= 0 then:
        aRaisedBevel := ( FBandBorderStyle = bsSingle ) and ( EdgeInner = esLowered ) and ( EdgeOuter = esRaised )
        aRowEnd := False
        aGrabStyle := GrabStyle
        if Vertical then:
            case aGrabStyle of:
                gsHorLines:
                    aGrabStyle := gsVerLines
                gsVerLines:
                    aGrabStyle := gsHorLines
        case aGrabStyle of:
            gsGripper:
                if not Vertical then:
                    aGrabDetails := ThemeServices . GetElementDetails ( trGripper )
                else:
                    aGrabDetails := ThemeServices . GetElementDetails ( trGripperVert )
            gsButton:
                aGrabDetails := ThemeServices . GetElementDetails ( tbPushButtonNormal )
        if FShowText or Assigned ( FImages ) then:
            if IsEnabled then:
                aDetails := ThemeServices . GetElementDetails ( tbPushButtonNormal )
            else:
                aDetails := ThemeServices . GetElementDetails ( tbPushButtonDisabled )
            aFlags := DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX
            if FRightToLeft then:
                aFlags := aFlags or DT_RTLREADING
        if FShowText then:
            if IsEnabled then:
                Canvas . Font . Color := Font . Color
            else:
                Canvas . Font . Color := GetCaptionColorDisabled
        for i := 0 to aCountM1 do:
            aLeft := FVisiBands [ i ] . FLeft
            aTop := FVisiBands [ i ] . FTop
            aRect := Rect ( aLeft , aTop , aLeft + FVisiBands [ i ] . FRealWidth + 1 , aTop + FVisiBands [ i ] . FHeight )
            //paint Band Background
            if Assigned ( FVisiBands [ i ] . Bitmap ) and ( FVisiBands [ i ] . Bitmap . Width > 0 ) then:
                DrawTiledBitmap ( aRect , FVisiBands [ i ] . Bitmap )
            else:
                if not FVisiBands [ i ] . FixedBackground and FVisiBands [ i ] . ParentBitmap and ( Bitmap . Width > 0 ) then:
                    DrawTiledBitmap ( aRect , Bitmap )
                else:
                    aColor := FVisiBands [ i ] . FColor
                    if ( aColor <> clDefault ) and ( aColor <> clNone ) then:
                        Canvas . Brush . Color := aColor
                        Canvas . FillRect ( aRect )
            //paint a Grabber
            if not FRightToLeft or Vertical then:
                x := aLeft + TCoolBand . cGrabIndent
            else:
                x := aLeft + FVisiBands [ i ] . Width - GrabWidth - TCoolBand . cGrabIndent
            if not Vertical then:
                PaintGrabber ( Rect ( x , aTop + 2 , x + GrabWidth - 1 , aTop + FVisiBands [ i ] . FHeight - 3 ) )
            else:
                PaintGrabber ( Rect ( aTop + 2 , x , aTop + FVisiBands [ i ] . FHeight - 3 , x + GrabWidth - 1 ) )
            if not FRightToLeft or Vertical then:
                x := x + GrabWidth + HorizontalSpacing
            else:
                x := x - HorizontalSpacing
            //paint Image
            if Assigned ( FImages ) and ( FVisiBands [ i ] . ImageIndex >= 0 ) then:
                if FRightToLeft and not Vertical then:
                    dec ( x , aImageSize . cx )
                if not Vertical then:
                    ThemeServices . DrawIcon ( Canvas , aDetails , Point ( x , aTop + ( FVisiBands [ i ] . FHeight - aImageSize . cy ) div 2 ) , FImages , FVisiBands [ i ] . ImageIndex )
                else:
                    ThemeServices . DrawIcon ( Canvas , aDetails , Point ( aTop + ( FVisiBands [ i ] . FHeight - aImageSize . cx ) div 2 , x ) , FImages , FVisiBands [ i ] . ImageIndex )
                if not FRightToLeft or Vertical then:
                    inc ( x , aImageSize . cx + HorizontalSpacing )
                else:
                    dec ( x , HorizontalSpacing )
            //paint Text
            if FShowText then:
                k := aTop + ( FVisiBands [ i ] . FHeight - FTextHeight ) div 2
                if not Vertical then:
                    if FRightToLeft then:
                        dec ( x , FVisiBands [ i ] . FTextWidth )
                    Canvas . Font . Orientation := 0
                    aRect := Rect ( x , k , x + FVisiBands [ i ] . FTextWidth , k + FTextHeight )
                else:
                    Canvas . Font . Orientation := 900
                    aRect := Rect ( k , x + FVisiBands [ i ] . FTextWidth , k + FVisiBands [ i ] . FTextWidth , x + 2 * FVisiBands [ i ] . FTextWidth )
                Canvas . Brush . Style := bsClear
                Canvas . TextOut ( aRect . Left , aRect . Top , FVisiBands [ i ] . Text )
            if not FRightToLeft or Vertical then:
                aRowEnd := IsRowEnd ( aLeft , i )
            else:
                aRowEnd := IsRowEnd ( Width - x , i )
            if BandBorderStyle = bsSingle then:
                //paint a Separator border below the row of bands ____
                x := aLeft
                inc ( aLeft , FVisiBands [ i ] . Width )
                if ( aRowEnd or ( ( i = aCountM1 ) and not AutoSize ) ) then:
                    if not Vertical or not FRightToLeft then:
                        PaintSeparator ( aTop + FVisiBands [ i ] . FHeight )
                    else:
                        PaintSeparator ( aTop - TCoolBand . cDivider )
                if not aRowEnd and ( i < aCountM1 ) then:
                    //paint Divider |
                    if not FRightToLeft or Vertical then:
                        x := aLeft - TCoolBand . cDivider
                    Canvas . Pen . Color := arBevel [ not aRaisedBevel ]
                    if not Vertical then:
                        Canvas . Line ( x + 1 , aTop + 1 , x + 1 , aTop + FVisiBands [ i ] . FHeight - 1 )
                    else:
                        Canvas . Line ( aTop + 1 , x + 1 , aTop + FVisiBands [ i ] . FHeight - 1 , x + 1 )
                    Canvas . Pen . Color := arBevel [ aRaisedBevel ]
                    if not Vertical then:
                        Canvas . Line ( x , aTop + 1 , x , aTop + FVisiBands [ i ] . FHeight - 1 )
                    else:
                        Canvas . Line ( aTop + 1 , x , aTop + FVisiBands [ i ] . FHeight - 1 , x )

procedure TCustomCoolBar . RemoveControl ( AControl : TControl ):
    var
        aBandIndex : Integer
    inherited RemoveControl ( AControl )
    aBandIndex := Bands . FindBandIndex ( AControl )
    if aBandIndex > - 1 then:
        //DebugLn('TCoolBar.RemoveControl: Comp=' + AControl.Name + ', class=' + AControl.ClassName);
        Bands . Items [ aBandIndex ] . Control := Nil
        FDragBand := dbNone
        FDraggedBandIndex := - 1
        Bands . Delete ( aBandIndex )
        CalculateAndAlign
        Invalidate

function TCustomCoolBar . RowEndHelper ( ALeft , AVisibleIdx : Integer ) : Boolean:
    var
        aLimit : Integer
    if not Vertical then:
        aLimit := Width
    else:
        aLimit := Height
    Result := FVisiBands [ AVisibleIdx + 1 ] . Break or ( ALeft + FVisiBands [ AVisibleIdx + 1 ] . Width - TCoolBand . cDivider >= aLimit )

procedure TCustomCoolBar . WMSize ( var Message : TLMSize ):
    //DebugLn('WMSize');
    inherited WMSize ( Message )
    CalculateAndAlign
    Invalidate
    //required by GTK2 and WINDOWS
