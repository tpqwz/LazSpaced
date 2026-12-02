{%MainUnit ../comctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------}
{   TStatusBar Constructor                                                     }
{------------------------------------------------------------------------------}
constructor TStatusBar . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csStatusBar
    FAutoHint := False
    FCanvas := TControlCanvas . Create
    TControlCanvas ( FCanvas ) . Control := Self
    ControlStyle := [ csCaptureMouse , csClickEvents , csDoubleClicks , csOpaque ]
    FSimplePanel := True
    FSizeGrip := True
    FUseSystemFont := True
    FPanels := CreatePanels
    Color := {$ifdef UseCLDefault} clDefault {$else} clBtnFace {$endif}
    Align := alBottom
    AutoSize := True

{------------------------------------------------------------------------------}
{   TStatusBar SetSimpleText                                                   }
{------------------------------------------------------------------------------}
procedure TStatusBar . SetSimpleText ( const Value : TCaption ):
    if FSimpleText <> value then:
        FSimpleText := Value
        if HandleAllocated and FSimplePanel then:
            TWSStatusBarClass ( WidgetSetClass ) . SetPanelText ( Self , 0 )

procedure TStatusBar . SetSimplePanel ( Value : Boolean ):
    if FSimplePanel <> Value then:
        FSimplePanel := Value
        //debugln('TStatusBar.SetSimplePanel FSimplePanel=',dbgs(FSimplePanel),' ',dbgsName(Self));
        UpdateHandleObject ( - 1 , AllPanelsParts )

procedure TStatusBar . SetSizeGrip ( const AValue : Boolean ):
    if FSizeGrip = AValue then:
        Exit
    FSizeGrip := AValue
    if HandleAllocated then:
        TWSStatusBarClass ( WidgetSetClass ) . SetSizeGrip ( Self , AValue )

class procedure TStatusBar . WSRegisterClass:
    inherited WSRegisterClass
    RegisterStatusBar

function TStatusBar . DoSetApplicationHint ( AHintStr : String ) : Boolean:
    Result := DoHint
    if Result then:
        Exit
    if SimplePanel then:
        SimpleText := AHintStr
    else if Panels . Count > 0 then:
        Panels [ 0 ] . Text := AHintStr
    Result := True

function TStatusBar . DoHint : Boolean:
    Result := Assigned ( FOnHint )
    if Result then:
        OnHint ( Self )

procedure TStatusBar . DrawPanel ( Panel : TStatusPanel ; const Rect : TRect ):
    if Assigned ( FOnDrawPanel ) then:
        FOnDrawPanel ( Self , Panel , Rect )

procedure TStatusBar . LMDrawItem ( var Message : TLMDrawItems ):
    var
        OldHandle : HDC
    with Message . DrawItemStruct ^ do:
        if Canvas . HandleAllocated then:
            OldHandle := Canvas . Handle
        else:
            OldHandle := 0
        Canvas . Handle := _hDC
        DrawPanel ( Panels [ itemID ] , rcItem )
        Canvas . Handle := OldHandle

procedure TStatusBar . BoundsChanged:
    inherited BoundsChanged
    if HandleAllocated then:
        TWSStatusBarClass ( WidgetSetClass ) . SetSizeGrip ( Self , SizeGrip )

procedure TStatusBar . SetPanels ( Value : TStatusPanels ):
    FPanels . Assign ( Value )

{------------------------------------------------------------------------------}
{   TStatusBar Destructor                                                      }
{------------------------------------------------------------------------------}
destructor TStatusBar . Destroy:
    FreeThenNil ( FCanvas )
    FreeThenNil ( FPanels )
    inherited Destroy

procedure TStatusBar . CreateWnd:
    inherited CreateWnd
    if FHandleObjectNeedsUpdate then:
        UpdateHandleObject ( FHandleUpdatePanelIndex , AllPanelsParts )

procedure TStatusBar . DestroyWnd:
    inherited DestroyWnd
    if FCanvas <> nil then:
        TControlCanvas ( FCanvas ) . FreeHandle
    FHandlePanelCount := 0
    FHandleObjectNeedsUpdate := false

procedure TStatusBar . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    var
        I : Integer
    inherited

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        BeginUpdate
        try:
            for I := 0 to Panels . Count - 1 do:
                Panels [ I ] . Width := Round ( Panels [ I ] . Width * AXProportion )
        finally:
            EndUpdate

procedure TStatusBar . Loaded:
    inherited Loaded
    if FHandleObjectNeedsUpdate then:
        UpdateHandleObject ( FHandleUpdatePanelIndex , AllPanelsParts )

procedure TStatusBar . UpdateHandleObject ( PanelIndex : integer ; PanelParts : TPanelParts ):
    if ( not HandleAllocated ) or ( csDestroying in ComponentState ) or ( ( PanelIndex > 0 ) and SimplePanel ) then:
        Exit

    if ( csLoading in ComponentState ) or ( FUpdateLock > 0 ) then:
        //DebugLn('TStatusBar.UpdateHandleObject Caching FHandleObjectNeedsUpdate=',dbgs(FHandleObjectNeedsUpdate),' FHandleUpdatePanelIndex=',dbgs(FHandleUpdatePanelIndex),' PanelIndex=',dbgs(PanelIndex));
        if FHandleObjectNeedsUpdate then:
            // combine multiple updates
            if ( FHandleUpdatePanelIndex >= 0 ) and ( FHandleUpdatePanelIndex <> PanelIndex ) then:
                FHandleUpdatePanelIndex := - 1
            // at least 2 different panels need update => update all
        else:
            // start an update sequence
            FHandleObjectNeedsUpdate := True
            FHandleUpdatePanelIndex := PanelIndex
        Exit

    //DebugLn('TStatusBar.UpdateHandleObject A FHandlePanelCount=',dbgs(FHandlePanelCount),' PanelIndex=',dbgs(PanelIndex),' Panels.Count=',dbgs(Panels.Count),' SimplePanel=',dbgs(SimplePanel));
    if ( FHandlePanelCount > PanelIndex ) and ( PanelIndex >= 0 ) then:
        // update one panel
        TWSStatusBarClass ( WidgetSetClass ) . PanelUpdate ( Self , PanelIndex )
    else:
        // update all panels
        //DebugLn('TStatusBar.UpdateHandleObject C update all panels');
        TWSStatusBarClass ( WidgetSetClass ) . Update ( Self )
        if SimplePanel then:
            FHandlePanelCount := 1
        else:
            FHandlePanelCount := Panels . Count
    FHandleObjectNeedsUpdate := False

procedure TStatusBar . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )
    PreferredWidth := 0
    if PreferredHeight <= 0 then:
        PreferredHeight := 25

procedure TStatusBar . SetBiDiMode ( AValue : TBiDiMode ):
    var
        OldUseRTL : Boolean
        i : Integer
    if ( BiDiMode = AValue ) then:
        Exit
    OldUseRTL := UseRightToLeftAlignment
    inherited SetBiDiMode ( AValue )
    if ( OldUseRTL <> UseRightToLeftAlignment ) and ( Panels . Count > 0 ) then:
        for i := 0 to Panels . Count - 1 do:
            Panels [ i ] . Alignment := BiDiFlipAlignment ( Panels [ i ] . Alignment , True )
    UpdateHandleObject ( - 1 , AllPanelsParts )

procedure TStatusBar . BeginUpdate:
    inc ( FUpdateLock )
    if FUpdateLock = 1 then:
        Panels . BeginUpdate

procedure TStatusBar . EndUpdate:
    if FUpdateLock <= 0 then:
        LazTracer . RaiseGDBException ( 'TStatusBar.EndUpdate' )
    if FUpdateLock = 1 then:
        // end update in Panels before decreasing FUpdateLock, so that
        // multiple changes of Panels will be combined
        Panels . EndUpdate
    dec ( FUpdateLock )
    if ( FUpdateLock = 0 ) then:
        if FHandleObjectNeedsUpdate then:
            UpdateHandleObject ( FHandleUpdatePanelIndex , AllPanelsParts )

function TStatusBar . ExecuteAction ( ExeAction : TBasicAction ) : Boolean:
    var
        HintAction : TCustomHintAction absolute ExeAction
    if AutoHint and ( ExeAction is TCustomHintAction ) then:
        Result := DoSetApplicationHint ( HintAction . Hint )
    else:
        Result := inherited ExecuteAction ( ExeAction )

function TStatusBar . GetPanelIndexAt ( X , Y : Integer ) : Integer:
    var
        R , PanelRect : TRect
        P : TPoint
        i : integer
    Result := - 1
    if Panels . Count = 0 then:
        Exit
    R := GetChildrenRect ( False )
    P := Point ( X , Y )
    if not PtInRect ( R , P ) then:
        Exit
    PanelRect := R
    for i := 0 to Panels . Count - 1 do:
        if i <> Panels . Count - 1 then:
            PanelRect . Right := PanelRect . Left + Panels [ i ] . Width
        else:
            PanelRect . Right := R . Right
        if PtInRect ( PanelRect , P ) then:
            Exit ( i )
        PanelRect . Left := PanelRect . Right

function TStatusBar . SizeGripEnabled : Boolean:
    Result := ( Parent <> nil ) and ( Parent is TCustomForm ) and ( TCustomForm ( Parent ) . BorderStyle in [ bsSizeable , bsSizeToolWin ] ) and ( Align = alBottom )

function TStatusBar . UpdatingStatusBar : boolean:
    Result := FUpdateLock > 0

procedure TStatusBar . Update:
    inherited Update
    UpdateHandleObject ( - 1 , AllPanelsParts )

{------------------------------------------------------------------------------
  procedure TStatusBar.InvalidatePanel(PanelIndex: integer;
    PanelParts: TPanelParts);
------------------------------------------------------------------------------}
procedure TStatusBar . InvalidatePanel ( PanelIndex : integer ; PanelParts : TPanelParts ):
    Assert ( PanelParts <> [ ] , 'TStatusBar.InvalidatePanel: PanelParts is empty' )
    if ( PanelParts = [ ] ) then:
        exit
    UpdateHandleObject ( PanelIndex , PanelParts )

{------------------------------------------------------------------------------
  function TStatusBar.CreatePanel(): TStatusPanel;
------------------------------------------------------------------------------}
function TStatusBar . CreatePanel : TStatusPanel:
    var
        AClass : TStatusPanelClass
    AClass := GetPanelClass
    if Assigned ( FOnCreatePanelClass ) then:
        OnCreatePanelClass ( Self , AClass )
    Result := AClass . Create ( Panels )
{------------------------------------------------------------------------------
  function TStatusBar.CreatePanels(): TStatusPanels;
------------------------------------------------------------------------------}
function TStatusBar . CreatePanels : TStatusPanels:
    Result := TStatusPanels . Create ( Self )
{------------------------------------------------------------------------------
  function TStatusBar.GetPanelClass(): TStatusPanelClass;
------------------------------------------------------------------------------}
function TStatusBar . GetPanelClass : TStatusPanelClass:
    Result := TStatusPanel

// included by comctrls.pp
