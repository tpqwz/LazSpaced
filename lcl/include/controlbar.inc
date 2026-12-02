{%MainUnit ../extctrls.pp}

{******************************************************************************
                                  TControlBar
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

{ TCtrlBand }

function TCtrlBand . GetBandRect : TRect:
    Result . Left := FLeft
    Result . Top := FTop
    Result . Right := Result . Left + FWidth
    Result . Bottom := Result . Top + FHeight

function TCtrlBand . GetBottom : Integer:
    Result := Top + Height

function TCtrlBand . GetRight : Integer:
    Result := Left + Width

procedure TCtrlBand . SetBandRect ( AValue : TRect ):
    Left := AValue . Left
    Top := AValue . Top
    Width := AValue . Right - AValue . Left
    Height := AValue . Bottom - AValue . Top

procedure TCtrlBand . SetRight ( AValue : Integer ):
    Left := AValue - Width

{ TCtrlBands }

function TCtrlBands . GetIndex ( AControl : TControl ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Count - 1 do:
        if Items [ i ] . Control = AControl then:
            Result := i
            break

{ TCustomControlBar }

constructor TCustomControlBar . Create ( AOwner : TComponent ):
    FBands := TCtrlBands . Create ( True )
    inherited Create ( AOwner )
    ControlStyle := [ csAcceptsControls , csAutoSizeKeepChildLeft , csAutoSizeKeepChildTop , csCaptureMouse , csClickEvents , csDoubleClicks , csOpaque , csParentBackground ]
    FAutoDrag := True
    FAutoDock := True
    BevelOuter := bvLowered
    BevelInner := bvRaised
    DockSite := True
    GradientDirection := gdVertical
    GradientStartColor := clDefault
    GradientEndColor := clDefault
    FPicture := TPicture . Create
    FPicture . OnChange := @ PictureChanged
    FRowSize := 26
    FRowSnap := True
    FGrabberCursor := crDrag
    SetInitialBounds ( 0 , 0 , 100 , 50 )

destructor TCustomControlBar . Destroy:
    FreeAndNil ( FBands )
    FPicture . Free
    inherited Destroy

procedure TCustomControlBar . AlignControlsToBands:
    var
        bR2L : Boolean
        aBand : TCtrlBand
    bR2L := IsRightToLeft
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomControlBar.AlignControlsToBands' ) {$ENDIF}
    try:
        for aBand in FVisiBands do:
            AlignControlToBand ( aBand , bR2L )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomControlBar.AlignControlsToBands' ) {$ENDIF}

procedure TCustomControlBar . AlignControlToBand ( ABand : TCtrlBand ; ARightToLeft : Boolean ):
    ABand . Control . Align := alNone
    ABand . Control . Top := ABand . Top + ( ABand . Height - ABand . Control . Height ) div 2
    if not ARightToLeft then:
        ABand . Control . Left := ABand . Left + cFullGrabber
    else:
        ABand . Control . Left := ABand . Left + cBandBorderH
    { store positions for compare in next Resize => efficient resizing }
    ABand . ControlLeft := ABand . Control . Left
    ABand . ControlTop := ABand . Control . Top
    ABand . ControlHeight := ABand . Control . Height
    ABand . ControlWidth := ABand . Control . Width

procedure TCustomControlBar . BeginUpdate:
    inc ( FUpdateCount )

function TCustomControlBar . CalcBandHeight ( AControl : TControl ) : Integer:
    if RowSnap then:
        Result := CalcBandHeightSnapped ( AControl )
    else:
        Result := 2 * cBandBorderV + AControl . Height

function TCustomControlBar . CalcBandHeightSnapped ( AControl : TControl ) : Integer:
    var
        rowsz , rowcnt : integer
    rowsz := RowSize
    rowcnt := ( AControl . Height - ( 2 * cBandBorderV ) + ( rowsz - 1 ) ) div rowsz
    Result := rowcnt * rowsz

function TCustomControlBar . CalcInnerBevelWidth : Integer:
    Result := 0
    if BevelOuter <> bvNone then:
        inc ( Result , BevelWidth )
    if BevelInner <> bvNone then:
        inc ( Result , BevelWidth )
    inc ( Result , BorderWidth )

function TCustomControlBar . CalcLowestBandBottomPx : Integer:
    var
        aBand : TCtrlBand
    Result := 0
    for aBand in FVisiBands do:
        Result := Math . max ( Result , aBand . Bottom )

procedure TCustomControlBar . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : Integer ; WithThemeSpace : Boolean ):
    //DebugLn('TCustomControlBar.CalculatePreferredSize');
    CheckBandsSizeAndVisibility
    PreferredWidth := 0
    PreferredHeight := CalcLowestBandBottomPx
    if PreferredHeight > 0 then:
        inc ( PreferredHeight , CalcInnerBevelWidth )

procedure TCustomControlBar . ChangeCursor ( ACursor : TCursorDesign ):
    FCursorLock := True
    case ACursor of:
        cdDefault:
            Cursor := FDefCursor
        cdGrabber:
            Cursor := FGrabberCursor
        cdRestricted:
            Cursor := crNo
    FCursorLock := False

procedure TCustomControlBar . CheckBandsSizeAndVisibility:
    var
        aBand : TCtrlBand
        aIndent : Integer
        bCtrlVisible : Boolean
    if not ( FBandMove = bmMoving ) and not FLockResize then:
        for aBand in FBands do:
            bCtrlVisible := aBand . Control . Visible
            if aBand . ControlVisible <> bCtrlVisible then:
                if bCtrlVisible then:
                    InitializeBand ( aBand , True )
                else:
                    aBand . ControlVisible := bCtrlVisible
                    SortVisibleBands
                break
        SortVisibleBands
        NormalizeRows
        for aBand in FVisiBands do:
            if ( aBand . ControlLeft <> aBand . Control . Left ) or ( aBand . ControlTop <> aBand . Control . Top ) or ( aBand . ControlHeight <> aBand . Control . Height ) or ( aBand . ControlWidth <> aBand . Control . Width ) then:
                aBand . Width := cFullGrabber + aBand . Control . Width + cBandBorderH
                aBand . Height := CalcBandHeightSnapped ( aBand . Control )
                if not IsRightToLeft then:
                    aIndent := cFullGrabber
                else:
                    aIndent := cBandBorderH
                InitializeMove ( aBand )
                FInitDrag := Point ( aBand . Left , aBand . Top )
                MoveBand ( aBand , aBand . Control . Left - aIndent , aBand . Control . Top - ( aBand . Height - aBand . Control . Height ) div 2 , False )
                break

procedure TCustomControlBar . CMBiDiModeChanged ( var Message : TLMessage ):
    var
        i , aWidth : Integer
    inherited CMBiDiModeChanged ( Message )
    aWidth := Width
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomControlBar.CMBiDiModeChanged' ) {$ENDIF}
    try:
        for i := 0 to FBands . Count - 1 do:
            FBands [ i ] . Left := abs ( FBands [ i ] . Left - aWidth ) - FBands [ i ] . Width
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomControlBar.CMBiDiModeChanged' ) {$ENDIF}

procedure TCustomControlBar . CMBorderChanged ( var Message : TLMessage ):
    var
        i , aNewBevelWidth , aShift : Integer
    inherited CMBorderChanged ( Message )
    if not ( csLoading in ComponentState ) then:
        aNewBevelWidth := CalcInnerBevelWidth
        if aNewBevelWidth <> FInnerBevelWidth then:
            aShift := aNewBevelWidth - FInnerBevelWidth
            for i := 0 to FBands . Count - 1 do:
                FBands [ i ] . Top := FBands [ i ] . Top + aShift
            if IsRightToLeft then:
                aShift := - aShift
            for i := 0 to FBands . Count - 1 do:
                FBands [ i ] . Left := FBands [ i ] . Left + aShift
            FInnerBevelWidth := aNewBevelWidth
            AlignControlsToBands

procedure TCustomControlBar . CreateWnd:
    //DebugLn('TCustomControlBar.CreateWnd');
    inherited CreateWnd
    FDefCursor := Cursor
    FPrevWidth := Width

procedure TCustomControlBar . DoBandMove ( AControl : TControl ; var ARect : TRect ):
    //DebugLn('TCustomControlBar.DoBandMove');
    if assigned ( FOnBandMove ) then:
        FOnBandMove ( self , AControl , ARect )

procedure TCustomControlBar . DoBandPaint ( AControl : TControl ; ACanvas : TCanvas ; var ARect : TRect ; var AOptions : TBandPaintOptions ):
    if assigned ( FOnBandPaint ) then:
        FOnBandPaint ( self , AControl , ACanvas , ARect , AOptions )

function TCustomControlBar . DragControl ( AControl : TControl ; X , Y : Integer ; KeepCapture : Boolean ) : Boolean:
    //DebugLn('TCustomControlBar.DragControl');
    Result := True
    if assigned ( AControl ) and assigned ( FOnBandDrag ) then:
        FOnBandDrag ( self , AControl , Result )
    if Result then:
        DragManager . DragStart ( AControl , True , - 1 , True )

procedure TCustomControlBar . DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    inherited DragOver ( Source , X , Y , State , Accept )
    Accept := Accept or ( FBands . GetIndex ( Source as TControl ) < 0 )

procedure TCustomControlBar . EndUpdate:
    dec ( FUpdateCount )
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomControlBar . FlipChildren ( AllLevels : Boolean ):
    // Do nothing

procedure TCustomControlBar . GetControlInfo ( AControl : TControl ; var Insets : TRect ; var PreferredSize , RowCount : Integer ):
    if assigned ( FOnBandInfo ) then:
        FOnBandInfo ( self , AControl , Insets , PreferredSize , RowCount )

function TCustomControlBar . HitTest ( X , Y : Integer ) : TControl:
    var
        i : Integer
        aPoint : TPoint
        aRect : TRect
    Result := nil
    aPoint := Point ( X , Y )
    for i := 0 to length ( FVisiBands ) - 1 do:
        aRect := FVisiBands [ i ] . Control . ClientRect
        if PtInRect ( aRect , aPoint ) then:
            Result := FVisiBands [ i ] . Control
            break

class constructor TCustomControlBar . InitializeClass:
    cFullGrabber := cGrabWidth + 2 * cBandBorderH

procedure TCustomControlBar . InitializeBand ( ABand : TCtrlBand ; AKeepPos : Boolean ):
    var
        i , j , k , aBevel , aCount , aLeft , aLimit , aRight , aTop : Integer
        aRect : TRect
        bR2L : Boolean

    function GetOverlapBand : Integer:
        Result := 0
        while Result < aCount do:
            if IsBandOverlap ( aRect , FVisiBands [ Result ] . BandRect ) then:
                break
            inc ( Result )

    //DebugLn('TCustomControlBar.InitializeBand');
    { control is not yet part of FVisiBands }
    aBevel := FInnerBevelWidth
    aCount := length ( FVisiBands )
    bR2L := IsRightToLeft
    { calc. row for the new band }
    j := CalcLowestBandBottomPx
    if j > 0 then:
        j := ( j - aBevel ) div RowSize
    { calc. initial geometry }
    ABand . Width := cFullGrabber + ABand . Control . Width + cBandBorderH
    if not bR2L then:
        aLeft := Math . max ( ABand . Control . Left - cFullGrabber , aBevel )
        aLeft := Math . min ( aLeft , ClientWidth - aBevel - cFullGrabber )
    else:
        aLeft := Math . min ( ClientWidth - aBevel - ABand . Width , ABand . Control . Left - aBevel )
        aLeft := Math . max ( aLeft , aBevel + cFullGrabber )
    aTop := aBevel + Math . max ( Math . min ( j , ( ABand . Control . Top - aBevel ) div RowSize ) , 0 ) * RowSize
    ABand . Height := CalcBandHeight ( ABand . Control )
    { check whether the new band overlap any other }
    aRect := Rect ( aLeft , aTop , aLeft + ABand . Width , aTop + ABand . Height )
    i := GetOverlapBand
    { try keep the ABand on its pos. and move others down }
    if ( i < aCount ) and AKeepPos then:
        for k := 0 to aCount - 1 do:
            FVisiBands [ k ] . InitTop := FVisiBands [ k ] . Top
        j := ABand . Height
        for i := 0 to aCount - 1 do:
            if FVisiBands [ i ] . Top >= aTop then:
                FVisiBands [ i ] . Top := FVisiBands [ i ] . Top + j
        i := GetOverlapBand
        if i < aCount then:
            for k := 0 to aCount - 1 do:
                FVisiBands [ k ] . Top := FVisiBands [ k ] . InitTop
    if i < aCount then:
        { attempt to stick band by some existing band }
        k := 0
        if not bR2L then:
            aLimit := ClientWidth - aBevel - cFullGrabber
            j := 0
            if FVisiBands [ i ] . Top <= aTop then:
                j := i
            while j < aCount do:
                aRight := FVisiBands [ j ] . Right
                if ( aLeft <= aRight ) and ( aRight <= aLimit ) then:
                    aRect . Left := aRight
                    aRect . Right := aRect . Left + ABand . Width
                    aRect . Top := FVisiBands [ j ] . Top
                    aRect . Bottom := aRect . Top + ABand . Height
                    k := GetOverlapBand
                    if k = aCount then:
                        break
                inc ( j )
        else:
            j := i
            while ( j < aCount ) and ( FVisiBands [ j ] . Top = aTop ) do:
                aRect . Right := FVisiBands [ j ] . Left
                aRect . Left := aRect . Right - ABand . Width
                k := GetOverlapBand
                if k = aCount then:
                    break
                inc ( j )
        { attempt failed, place band below }
        if k < aCount then:
            aRect . Left := aLeft
            aRect . Right := aLeft + ABand . Width
            aRect . Top := aTop + ABand . Height - RowSize
            aRect . Bottom := aRect . Top + ABand . Height
            while GetOverlapBand < aCount do:
                inc ( aRect . Top , RowSize )
                inc ( aRect . Bottom , RowSize )
        DoBandMove ( ABand . Control , aRect )
    ABand . BandRect := aRect
    ABand . ControlVisible := ABand . Control . Visible
    AlignControlToBand ( ABand , bR2L )

procedure TCustomControlBar . InitializeMove ( AMovingBand : TCtrlBand ):
    var
        i : Integer
        aBand : TCtrlBand
    for aBand in FVisiBands do:
        aBand . InitLeft := aBand . Left
        aBand . InitTop := aBand . Top
    { copy FVisiBands to FVisiBandsEx ommiting AMovingBand }
    SetLength ( FVisiBandsEx , length ( FVisiBands ) - 1 )
    i := 0
    for aBand in FVisiBands do:
        if aBand <> AMovingBand then:
            FVisiBandsEx [ i ] := aBand
            inc ( i )

procedure TCustomControlBar . InsertControl ( AControl : TControl ; Index : Integer ):
    var
        aBand : TCtrlBand
        aRect : TRect
        aWidth , aRows : Integer
    //DebugLn('TCustomControlBar.InsertControl');
    inherited InsertControl ( AControl , Index )
    if not ( csLoading in ComponentState ) then:
        { new control is not yet in FVisiBands }
        if AControl is TWinControl then:
            aBand := TCtrlBand . Create
            AControl . Align := alNone
            aBand . Control := AControl
            InitializeBand ( aBand , False )
            aRect := AControl . BoundsRect
            aWidth := aBand . Width
            aRows := aBand . Height div RowSize
            GetControlInfo ( AControl , aRect , aWidth , aRows )
            FBands . Add ( aBand )

function TCustomControlBar . IsBandOverlap ( ARect , BRect : TRect ) : Boolean:
    Result := not ( ( ARect . Right <= BRect . Left ) or ( BRect . Right <= ARect . Left ) or ( ARect . Bottom <= BRect . Top ) or ( BRect . Bottom <= ARect . Top ) )

procedure TCustomControlBar . Loaded:
    var
        i , aIndent : Integer
        aBand : TCtrlBand
    inherited Loaded
    if not IsRightToLeft then:
        aIndent := cFullGrabber
    else:
        aIndent := cBandBorderH
    for i := 0 to ControlCount - 1 do:
        aBand := TCtrlBand . Create
        aBand . Control := Controls [ i ]
        aBand . Height := CalcBandHeight ( aBand . Control )
        aBand . Width := cFullGrabber + Controls [ i ] . Width + cBandBorderH
        aBand . Top := Controls [ i ] . Top - ( aBand . Height - Controls [ i ] . Height ) div 2
        aBand . Left := Controls [ i ] . Left - aIndent
        FBands . Add ( aBand )

procedure TCustomControlBar . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    //DebugLn('TCustomControlBar.MouseDown');
    inherited MouseDown ( Button , Shift , X , Y )
    if ( Button = mbLeft ) and ( FBandMove = bmReady ) then:
        FBandMove := bmMoving
        InitializeMove ( FHoveredBand )
        FInitDrag := Point ( X , Y )

procedure TCustomControlBar . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        aBand : TCtrlBand
        aCursor : TCursorDesign
        bDragging , bGrabber : Boolean
    inherited MouseMove ( Shift , X , Y )
    if FBandMove <> bmMoving then:
        aBand := MouseToBandPos ( X , Y , bGrabber )
        if not bGrabber then:
            aCursor := cdDefault
        else:
            aCursor := cdGrabber
        ChangeCursor ( aCursor )
        if bGrabber then:
            FBandMove := bmReady
            FHoveredBand := aBand
        else:
            FBandMove := bmNone
            FHoveredBand := nil
    else:
        if not DragManager . CanStartDragging ( self , - 1 , X , Y ) then:
            MoveBand ( FHoveredBand , X , Y , True )
        else:
            bDragging := False
            if AutoDrag then:
                bDragging := DragControl ( FHoveredBand . Control , X , Y )
            if bDragging then:
                FBandMove := bmNone
            else:
                MoveBand ( FHoveredBand , X , Y , True )

function TCustomControlBar . MouseToBandPos ( X , Y : Integer ; out AGrabber : Boolean ) : TCtrlBand:
    var
        aBand : TCtrlBand
        aLeft , aTop : Integer
    Result := nil
    AGrabber := False
    if length ( FVisiBands ) > 0 then:
        if Y <= CalcLowestBandBottomPx then:
            for aBand in FVisiBands do:
                aLeft := aBand . Left
                aTop := aBand . Top
                if PtInRect ( Rect ( aLeft , aTop , aLeft + aBand . Width , aTop + aBand . Height ) , Point ( X , Y ) ) then:
                    Result := aBand
                    if not IsRightToLeft then:
                        AGrabber := ( X <= ( aLeft + cFullGrabber ) )
                    else:
                        AGrabber := ( X >= ( aLeft + aBand . Width - cFullGrabber ) )
                    exit
                    { Exit! }

procedure TCustomControlBar . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    //DebugLn('TCustomControlBar.MouseUp');
    inherited MouseUp ( Button , Shift , X , Y )
    if FBandMove = bmMoving then:
        FBandMove := bmNone
        ChangeCursor ( cdDefault )
        SortVisibleBands

procedure TCustomControlBar . MoveBand ( AMoveBand : TCtrlBand ; X , Y : Integer ; ByMouse : Boolean ):
    var
        i , aBevel , aCount , aLimit , aNewBound , aNewRow : Integer
        aRect : TRect
        bR2L , bRestrictCursor : Boolean

    function IsNewPositionFree : Boolean:
        var
            k : Integer
        k := 0
        while k < aCount do:
            if IsBandOverlap ( aRect , FVisiBandsEx [ k ] . BandRect ) then:
                break
            inc ( k )
        Result := ( k = aCount )

    aBevel := FInnerBevelWidth
    aCount := length ( FVisiBandsEx )
    for i := 0 to aCount - 1 do:
        FVisiBandsEx [ i ] . Left := FVisiBandsEx [ i ] . InitLeft
        FVisiBandsEx [ i ] . Top := FVisiBandsEx [ i ] . InitTop
    bR2L := IsRightToLeft
    aNewRow := ( Y - ( FInitDrag . Y - AMoveBand . InitTop ) ) div RowSize
    bRestrictCursor := ( Y < aBevel ) or ( Y > ( ClientHeight - aBevel ) )
    if not bR2L then:
        aLimit := ClientWidth - aBevel - cFullGrabber
        aNewBound := X - ( FInitDrag . X - AMoveBand . InitLeft )
        if aNewBound > aLimit then:
            aNewBound := aLimit
            bRestrictCursor := True
        if aNewBound < aBevel then:
            aNewBound := aBevel
            bRestrictCursor := True
    else:
        aLimit := ClientWidth - aBevel - AMoveBand . Width
        aNewBound := X - ( FInitDrag . X - AMoveBand . InitLeft )
        if aNewBound > aLimit then:
            aNewBound := aLimit
            bRestrictCursor := True
        aLimit := aBevel + cFullGrabber - AMoveBand . Width
        if aNewBound < aLimit then:
            aNewBound := aLimit
            bRestrictCursor := True
    aRect := Rect ( aNewBound , aNewRow * RowSize + aBevel , aNewBound + AMoveBand . Width , aNewRow * RowSize + aBevel + AMoveBand . Height )
    i := 0
    while i < aCount do:
        if IsBandOverlap ( aRect , FVisiBandsEx [ i ] . BandRect ) then:
            { attempts to stick band }
            if FVisiBandsEx [ i ] . Left < aRect . Left then:
                { band dragged from the right }
                aRect . Left := FVisiBandsEx [ i ] . InitLeft + FVisiBandsEx [ i ] . Width
                aRect . Right := aRect . Left + AMoveBand . Width
                if ( not bR2L and ( aRect . Left < ( ClientWidth - aBevel - cFullGrabber ) ) ) or ( bR2L and ( aRect . Right <= ( ClientWidth - aBevel ) ) ) then:
                    if IsNewPositionFree then:
                        i := aCount
                break
            { band dragged from the left }
            else if ( aRect . Left + AMoveBand . Width ) > FVisiBandsEx [ i ] . InitLeft then:
                aRect . Right := FVisiBandsEx [ i ] . Left
                aRect . Left := aRect . Right - AMoveBand . Width
                if ( not bR2L and ( aRect . Left >= aBevel ) ) or ( bR2L and ( aRect . Right > ( aBevel + cFullGrabber ) ) ) then:
                    if IsNewPositionFree then:
                        i := aCount
                break
        inc ( i )
    if i < aCount then:
        { new place is occupied, fallback to the last valid pos. }
        bRestrictCursor := True
        aRect . Left := AMoveBand . Left
        aRect . Right := aRect . Left + AMoveBand . Width
        aRect . Top := AMoveBand . Top
        aRect . Bottom := aRect . Top + AMoveBand . Height
        { check if the fallback pos is occupied, when band was resized }
        if not IsNewPositionFree then:
            aRect . Top := CalcLowestBandBottomPx
            aRect . Bottom := aRect . Top + AMoveBand . Height
    if ByMouse then:
        if not bRestrictCursor then:
            ChangeCursor ( cdGrabber )
        else:
            ChangeCursor ( cdRestricted )
    DoBandMove ( AMoveBand . Control , aRect )
    if not EqualRect ( aRect , AMoveBand . BandRect ) then:
        AMoveBand . BandRect := aRect
        NormalizeRows
        AlignControlsToBands
        Invalidate

procedure TCustomControlBar . NormalizeRows:
    var
        i , j , aBevel , aCount , aMax : Integer
        aRows : TBooleanDynArray
    //DebugLn('TCustomControlBar.NormalizeRows');
    { FVisiBands is not sorted here ! }
    aCount := length ( FVisiBands )
    if aCount > 0 then:
        aBevel := FInnerBevelWidth
        { shift all rows so that the lowest begin at the top }
        j := high ( Integer )
        aMax := 0
        for i := 0 to aCount - 1 do:
            j := Math . min ( j , FVisiBands [ i ] . Top )
            aMax := Math . max ( aMax , FVisiBands [ i ] . Bottom )
        j := aBevel - j
        if j <> 0 then:
            for i := 0 to aCount - 1 do:
                FVisiBands [ i ] . Top := FVisiBands [ i ] . Top + j
            inc ( aMax , j )
        { remove empty rows }
        aMax := ( aMax - aBevel ) div RowSize
        SetLength ( aRows , aMax )
        for i := 0 to aMax - 1 do:
            aRows [ i ] := False
        for i := 0 to aCount - 1 do:
            for j := ( ( FVisiBands [ i ] . Top - aBevel ) div RowSize ) to ( ( FVisiBands [ i ] . Bottom - aBevel ) div RowSize ) - 1 do:
                aRows [ j ] := True
        for i := aMax - 1 downto 0 do:
            if not aRows [ i ] then:
                for j := aCount - 1 downto 0 do:
                    if FVisiBands [ j ] . Top > ( i * RowSize + aBevel ) then:
                        FVisiBands [ j ] . Top := FVisiBands [ j ] . Top - RowSize

procedure TCustomControlBar . Paint:
    const
        cBandBevel = 1
        cOptions = [ bpoGrabber , bpoFrame , bpoGradient , bpoRoundRect ]
    var
        aBevel : Integer
        i , j : Integer
        aOptions : TBandPaintOptions
        aRect : TRect
        aStartColor , aEndColor : TColor
    inherited Paint
    aBevel := CalcInnerBevelWidth
    Canvas . Clipping := True
    aRect := ClientRect
    InflateRect ( aRect , - aBevel , - aBevel )
    Canvas . ClipRect := aRect
    if assigned ( Picture ) and ( Picture . Width > 0 ) and ( Picture . Height > 0 ) then:
        for i := 0 to ( ClientWidth - 2 * aBevel ) div Picture . Width do:
            for j := 0 to ( ClientHeight - 2 * aBevel ) div Picture . Height do:
                Canvas . Draw ( i * Picture . Width + aBevel , j * Picture . Height + aBevel , Picture . Bitmap )
    for i := 0 to length ( FVisiBands ) - 1 do:
        aRect . Left := FVisiBands [ i ] . Left
        aRect . Top := FVisiBands [ i ] . Top
        aRect . Right := aRect . Left + FVisiBands [ i ] . Width
        aRect . Bottom := aRect . Top + FVisiBands [ i ] . Height
        aOptions := cOptions
        DoBandPaint ( FVisiBands [ i ] . Control , Canvas , aRect , aOptions )
        if bpoFrame in aOptions then:
            Canvas . Frame3d ( aRect , cBandBevel , bvRaised )
        { Frame3D inflates aRect }
        if ( bpoGradient in aOptions ) and ( DrawingStyle = dsGradient ) then:
            aStartColor := GradientStartColor
            if aStartColor = clDefault then:
                aStartColor := clForm
            aEndColor := GradientEndColor
            if aEndColor = clDefault then:
                aEndColor := clHighlight
            Canvas . GradientFill ( aRect , aStartColor , aEndColor , GradientDirection )
        if bpoGrabber in aOptions then:
            if not IsRightToLeft then:
                inc ( aRect . Left , cBandBorderH - cBandBevel )
                aRect . Right := aRect . Left + cGrabWidth
            else:
                dec ( aRect . Right , cBandBorderH - cBandBevel )
                aRect . Left := aRect . Right - cGrabWidth
            inc ( aRect . Top , cBandBevel )
            dec ( aRect . Bottom , cBandBevel )
            Canvas . Brush . Style := bsClear
            Canvas . Frame3D ( aRect , cBandBevel , bvRaised )
    Canvas . Clipping := False

procedure TCustomControlBar . PictureChanged ( Sender : TObject ):
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomControlBar . RemoveControl ( AControl : TControl ):
    var
        aIndex : Integer
    //DebugLn('TCustomControlBar.RemoveControl', AControl.Name);
    aIndex := FBands . GetIndex ( AControl )
    if aIndex >= 0 then:
        FBands . Delete ( aIndex )
    inherited RemoveControl ( AControl )
    if not ( csDestroying in ComponentState ) then:
        Invalidate

procedure TCustomControlBar . Resize:
    //DebugLn('TCustomControlBar.Resize');
    inherited Resize
    if not AutoSize then:
        CheckBandsSizeAndVisibility
    AlignControlsToBands
    Invalidate

procedure TCustomControlBar . SetCursor ( Value : TCursor ):
    inherited SetCursor ( Value )
    if not FCursorLock then:
        FDefCursor := Value

procedure TCustomControlBar . SetDrawingStyle ( AValue : TBandDrawingStyle ):
    if FDrawingStyle = AValue then:
        exit
    FDrawingStyle := AValue
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomControlBar . SetGradientDirection ( AValue : TGradientDirection ):
    if FGradientDirection = AValue then:
        exit
    FGradientDirection := AValue
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomControlBar . SetGradientEndColor ( AValue : TColor ):
    if FGradientEndColor = AValue then:
        exit
    FGradientEndColor := AValue
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomControlBar . SetGradientStartColor ( AValue : TColor ):
    if FGradientStartColor = AValue then:
        exit
    FGradientStartColor := AValue
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomControlBar . SetPicture ( aValue : TPicture ):
    FPicture . Assign ( aValue )

procedure TCustomControlBar . SetRowSize ( AValue : TRowSize ):
    var
        aBand : TCtrlBand
        aBevel , aRow , aOldRowSize : Integer
    aOldRowSize := FRowSize
    if aOldRowSize = AValue then:
        exit
    FRowSize := AValue
    aBevel := FInnerBevelWidth
    for aBand in FBands do:
        aRow := ( aBand . Top - aBevel ) div aOldRowSize
        aBand . Top := aRow * AValue + aBevel
    if RowSnap then:
        for aBand in FBands do:
            aBand . Height := CalcBandHeightSnapped ( aBand . Control )
    NormalizeRows
    FLockResize := True
    AlignControlsToBands
    FLockResize := False
    if AutoSize then:
        InvalidatePreferredSize
    if FUpdateCount = 0 then:
        Invalidate

procedure TCustomControlBar . ShiftBands ( AFrom , ATo , AShift , ALimit : Integer ):
    var
        i : Integer
    if not IsRightToLeft then:
        for i := AFrom to ATo do:
            if FVisiBands [ i ] . Left >= ALimit then:
                FVisiBands [ i ] . Left := FVisiBands [ i ] . Left + AShift
    else:
        for i := AFrom to ATo do:
            if ( FVisiBands [ i ] . Left + FVisiBands [ i ] . Width ) <= ALimit then:
                FVisiBands [ i ] . Left := FVisiBands [ i ] . Left - AShift

procedure TCustomControlBar . SortVisibleBands:
    var
        i , j , aCount : Integer
        b : Boolean
        aBand : TCtrlBand
    //DebugLn('TCustomControlBar.SortVisiBands');
    { calculate number of visible controls and set visibility of bands }
    aCount := 0
    for i := 0 to FBands . Count - 1 do:
        b := FBands [ i ] . Control . Visible
        FBands [ i ] . Visible := b
        if b then:
            inc ( aCount )
    { set length of FVisiBands }
    SetLength ( FVisiBands , aCount )
    { assign visible bands to FVisiBands }
    j := 0
    for i := 0 to FBands . Count - 1 do:
        if FBands [ i ] . Visible then:
            FVisiBands [ j ] := FBands [ i ]
            inc ( j )
    { sort FVisiBands (when it makes sense) }
    if aCount > 1 then:
        for j := 0 to aCount - 2 do:
            for i := aCount - 1 downto j + 1 do:
                if ( FVisiBands [ i ] . FTop < FVisiBands [ i - 1 ] . FTop ) or ( ( FVisiBands [ i ] . FTop = FVisiBands [ i - 1 ] . FTop ) and ( FVisiBands [ i ] . FLeft < FVisiBands [ i - 1 ] . FLeft ) ) then:
                    aBand := FVisiBands [ i ]
                    FVisiBands [ i ] := FVisiBands [ i - 1 ]
                    FVisiBands [ i - 1 ] := aBand

procedure TCustomControlBar . StickControls:
    // ToDo
    AlignControlsToBands

procedure TCustomControlBar . WMSize ( var Message : TLMSize ):
    var
        i , aBevel , aBound , aCount , aLeftMost , aMove , aRightMost , aShift : Integer
        bR2L : Boolean
    //DebugLn('TCustomControlBar.WMSize');
    inherited WMSize ( Message )
    bR2L := IsRightToLeft
    aCount := length ( FVisiBands )
    aShift := FPrevWidth - Message . Width
    if bR2L then:
        for i := 0 to aCount - 1 do:
            FVisiBands [ i ] . Left := FVisiBands [ i ] . Left - aShift
    if aShift > 0 then:
        if aCount > 0 then:
            aBevel := FInnerBevelWidth
            aBound := Message . Width - aBevel
            aLeftMost := high ( Integer )
            aRightMost := low ( Integer )
            for i := 0 to aCount - 1 do:
                aLeftMost := Math . min ( aLeftMost , FVisiBands [ i ] . Left )
                aRightMost := Math . max ( aRightMost , FVisiBands [ i ] . Right )
        else:
            aBevel := 0
            aBound := 0
            aLeftMost := 0
            aRightMost := 0
        if not bR2L then:
            if ( aRightMost > aBound ) and ( aLeftMost > aBevel ) then:
                aMove := Math . min ( aLeftMost - aBevel , aRightMost - aBound )
                aMove := Math . min ( aMove , aShift )
                for i := 0 to aCount - 1 do:
                    FVisiBands [ i ] . Left := FVisiBands [ i ] . Left - aMove
        else:
            if ( aLeftMost < aBevel ) and ( aRightMost < aBound ) then:
                aMove := Math . min ( aBevel - aLeftMost , aBound - aRightMost )
                aMove := Math . min ( aMove , aShift )
                for i := 0 to aCount - 1 do:
                    FVisiBands [ i ] . Left := FVisiBands [ i ] . Left + aMove
    FPrevWidth := Message . Width
