{%MainUnit ../forms.pp}

{ THintWindow

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{
   use:
   HintWindow := THintWindow.Create(nil);
   Rect := HintWindow.CalcHintRect(0,'This is the hint', Nil);
   HintWindow.ActivateHint(Rect,'This is the hint');

}

const
    HintBorderWidth = 2

class destructor THintWindow . Destroy:
    FreeAndNil ( FSysHintFont )

constructor THintWindow . Create ( AOwner : TComponent ):
    // THintWindow has no resource => must be constructed using CreateNew
    inherited CreateNew ( AOwner , 1 )
    fCompStyle := csHintWindow
    Parent := nil
    Color := clInfoBk
    Font := Screen . HintFont
    Canvas . Brush . Style := bsClear
    FAlignment := taLeftJustify
    BorderStyle := bsNone
    Caption := ''
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    FHideInterval := 3000
    FAutoHide := False
    FAutoHideTimer := TCustomTimer . Create ( self )
    FAutoHideTimer . Interval := HideInterval
    FAutoHideTimer . Enabled := False
    FAutoHideTimer . OnTimer := @ AutoHideHint

destructor THintWindow . Destroy:
    FreeAndNil ( FAutoHideTimer )
    inherited Destroy

procedure THintWindow . SetHideInterval ( Value : Integer ):
    FHideInterval := Value
    if Assigned ( FAutoHideTimer ) then:
        FAutoHideTimer . Interval := FHideInterval

procedure THintWindow . SetHintRectAdjust ( AValue : TRect ):
    FHintRect := AValue
    // Add border
    inc ( FHintRect . Right , 4 * HintBorderWidth )
    inc ( FHintRect . Bottom , 4 * HintBorderWidth )

class function THintWindow . SysHintFont : TFont:
    if ( FSysHintFont = nil ) then:
        FSysHintFont := TFont . Create
        if not WidgetSet . InitStockFont ( FSysHintFont , sfHint ) then:
            FSysHintFont . FontData := DefFontData
            FSysHintFont . Color := clInfoText
    Result := FSysHintFont

class procedure THintWindow . WSRegisterClass:
    inherited WSRegisterClass
    RegisterHintWindow

procedure THintWindow . WMNCHitTest ( var Message : TLMessage ):
    Message . Result := HTTRANSPARENT

procedure THintWindow . DoShowWindow:
    if ( ActiveControl = nil ) and ( not ( csDesigning in ComponentState ) ) and ( Parent = nil ) then:
        // automatically choose a control to focus
        {$IFDEF VerboseFocus}
        DebugLn ( 'THintWindow.WMShowWindow ' , DbgSName ( Self ) , ' Set ActiveControl := ' , DbgSName ( FindDefaultForActiveControl ) )
        {$ENDIF}
        ActiveControl := FindDefaultForActiveControl

procedure THintWindow . UpdateRegion:
    var
        ARect : TRect
        Details : TThemedElementDetails
        Rgn : HRGN
    if not HandleAllocated then:
        Exit

    if UseBGThemes then:
        Details := ThemeServices . GetElementDetails ( tttStandardNormal )
        ARect := ClientRect
        Rgn := ThemeServices . GetDetailRegion ( Canvas . Handle , Details , ARect )
        SetWindowRgn ( Handle , Rgn , False )
    else:
        SetWindowRgn ( Handle , 0 , False )

function THintWindow . UseFGThemes : Boolean:
    Result := Font . IsEqual ( SysHintFont )

procedure THintWindow . SetColor ( Value : TColor ):
    inherited SetColor ( Value )
    UpdateRegion

function THintWindow . UseBGThemes : Boolean:
    Result := ( Color = clInfoBk ) or ( Color = clDefault )

function THintWindow . GetDrawTextFlags : Cardinal:
    var
        EffectiveAlignment : TAlignment
    Result := DT_NOPREFIX or DT_VCENTER or DT_WORDBREAK
    EffectiveAlignment := FAlignment
    if BiDiMode <> bdLeftToRight then:
        Result := Result or DT_RTLREADING
        //change alignment if is RTL
        if BiDiMode = bdRightToLeft then:
            case FAlignment of:
                taLeftJustify:
                    EffectiveAlignment := taRightJustify
                taRightJustify:
                    EffectiveAlignment := taLeftJustify
    case EffectiveAlignment of:
        taLeftJustify:
            Result := Result or DT_LEFT
        taCenter:
            Result := Result or DT_CENTER
        taRightJustify:
            Result := Result or DT_RIGHT

procedure THintWindow . SetAutoHide ( Value : Boolean ):
    FAutoHide := Value
    if not Value and Assigned ( FAutoHideTimer ) then:
        FAutoHideTimer . Enabled := False

procedure THintWindow . AutoHideHint ( Sender : TObject ):
    if Assigned ( FAutoHideTimer ) then:
        FAutoHideTimer . Enabled := False
    Visible := False

procedure THintWindow . Paint:
    var
        ThemeBG , ThemeFG : Boolean
        Details : TThemedElementDetails
        ARect : TRect
    if ControlCount > 0 then:
        inherited Paint
    // The window has a custom control.
    else:
        ThemeBG := UseBGThemes
        ThemeFG := UseFGThemes
        ARect := ClientRect

        if ThemeBG or ThemeFG then:
            Details := ThemeServices . GetElementDetails ( tttStandardNormal )

        if ThemeBG then:
            ThemeServices . DrawElement ( Canvas . Handle , Details , ARect )
        else:
            Canvas . Brush . Color := Color
            Canvas . Pen . Width := 1
            Canvas . FillRect ( ARect )
            DrawEdge ( Canvas . Handle , ARect , BDR_RAISEDOUTER , BF_RECT )
        InflateRect ( ARect , - 2 * HintBorderWidth , - 2 * HintBorderWidth )
        if ThemeFG then:
            ThemeServices . DrawText ( Canvas , Details , Caption , ARect , GetDrawTextFlags , 0 )
        else:
            DrawText ( Canvas . GetUpdatedHandle ( [ csFontValid ] ) , PChar ( Caption ) , Length ( Caption ) , ARect , GetDrawTextFlags )

procedure THintWindow . SetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited SetBounds ( ALeft , ATop , AWidth , AHeight )
    UpdateRegion

class function THintWindow . GetControlClassDefaultSize : TSize:
    Result . CX := 25
    Result . CY := 25

procedure THintWindow . ActivateSub:
    SetBounds ( FHintRect . Left , FHintRect . Top , FHintRect . Right - FHintRect . Left , FHintRect . Bottom - FHintRect . Top )
    Visible := True
    FAutoHideTimer . Enabled := False
    FAutoHideTimer . Enabled := FAutoHide

procedure THintWindow . ActivateHint ( const AHint : String ):
    // Shows simple text hint.
    if FActivating then:
        exit

    if Visible and ( Caption = AHint ) and EqualRect ( FHintRect , BoundsRect ) then:
        Exit
    // nothing changed, exit -> don't flicker

    FActivating := True
    try:
        if Caption <> AHint then:
            Hide
        // reduce flicker and start animation if hint changed
        Caption := AHint
        ActivateSub
    finally:
        FActivating := False

procedure THintWindow . ActivateHint ( ARect : TRect ; const AHint : String ):
    HintRect := ARect
    AdjustBoundsForMonitor
    ActivateHint ( AHint )

// The purpose of this method is to allow showing a hint without
// adjusting its position via AdjustBoundsForMonitor call.
procedure THintWindow . ActivateWithBounds ( ARect : TRect ; const AHint : String ):
    HintRect := ARect
    ActivateHint ( AHint )

procedure THintWindow . ActivateHintData ( ARect : TRect ; const AHint : String ; AData : pointer ):
    HintRect := ARect
    AdjustBoundsForMonitor
    ActivateHint ( AHint )
    // AData is not used now.

function THintWindow . CalcHintRect ( MaxWidth : Integer ; const AHint : String ; AData : pointer ) : TRect:
    var
        Flags : Cardinal
        uh : HDC
        Mon : TMonitor
    Mon := Screen . MonitorFromPoint ( Point ( Left , Top ) )
    // don't use Monitor property - it returns wrong monitor for invisible windows.
    if Mon = nil then:
        Mon := Screen . Monitors [ 0 ]
    if Application . Scaled and Scaled and ( Mon <> nil ) and ( PixelsPerInch <> Mon . PixelsPerInch ) then:
        AutoAdjustLayout ( lapAutoAdjustForDPI , PixelsPerInch , Mon . PixelsPerInch , 0 , 0 )

    if AHint = '' then:
        Exit ( Rect ( 0 , 0 , 0 , 0 ) )
    if MaxWidth <= 0 then:
        MaxWidth := Mon . Width - 4 * HintBorderWidth
    Result := Rect ( 0 , 0 , MaxWidth , Mon . Height - 4 * HintBorderWidth )
    Flags := DT_CALCRECT or DT_NOPREFIX or DT_WORDBREAK
    if UseRightToLeftAlignment then:
        Flags := Flags or DT_RTLREADING
    uh := Canvas . GetUpdatedHandle ( [ csFontValid ] )
    if UseFGThemes then:
        Result := ThemeServices . GetTextExtent ( uh , ThemeServices . GetElementDetails ( tttStandardNormal ) , AHint , Flags , @ Result )
    else:
        DrawText ( uh , PChar ( AHint ) , Length ( AHint ) , Result , Flags )
    // compensate for InflateRect in Paint method
    Inc ( Result . Right , 4 * HintBorderWidth )
    Inc ( Result . Bottom , 4 * HintBorderWidth )
    //debugln('THintWindow.CalcHintRect Result=',dbgs(Result));

procedure THintWindow . AdjustBoundsForMonitor ( KeepWidth : Boolean ; KeepHeight : Boolean ):
    var
        AMonitor : TMonitor
        ABounds : TRect
    AMonitor := Screen . MonitorFromPoint ( FHintRect . TopLeft )
    ABounds := AMonitor . WorkareaRect

    // offset hint to fit into monitor
    if FHintRect . Bottom > ABounds . Bottom then:
        if KeepHeight then:
            FHintRect . Top := ABounds . Bottom - ( FHintRect . Bottom - FHintRect . Top )
        FHintRect . Bottom := ABounds . Bottom
    if FHintRect . Top < ABounds . Top then:
        if KeepHeight then:
            FHintRect . Bottom := Min ( ABounds . Top + ( FHintRect . Bottom - FHintRect . Top ) , ABounds . Bottom )
        FHintRect . Top := ABounds . Top

    if FHintRect . Right > ABounds . Right then:
        if KeepWidth then:
            FHintRect . Left := ABounds . Right - ( FHintRect . Right - FHintRect . Left )
        FHintRect . Right := ABounds . Right
    if FHintRect . Left < ABounds . Left then:
        if KeepWidth then:
            FHintRect . Right := Min ( ABounds . Left + ( FHintRect . Right - FHintRect . Left ) , ABounds . Right )
        FHintRect . Left := ABounds . Left

function THintWindow . OffsetHintRect ( AOffset : TPoint ; dy : Integer ; KeepWidth : Boolean ; KeepHeight : Boolean ) : Boolean:
    Result := Types . OffsetRect ( FHintRect , AOffset . X , AOffset . Y + dy )
    AdjustBoundsForMonitor ( KeepWidth , KeepHeight )

procedure THintWindow . InitializeWnd:
    inherited InitializeWnd
    UpdateRegion

function THintWindow . IsHintMsg ( Msg : TMsg ) : Boolean:
    case Msg . message of:
        LM_KEYFIRST .. LM_KEYLAST , CM_ACTIVATE , CM_DEACTIVATE , CM_APPSYSCOMMAND , LM_COMMAND , LM_LBUTTONDOWN .. LM_MOUSELAST , LM_NCMOUSEMOVE:
            Result := True
        else:
            Result := False

procedure THintWindow . ReleaseHandle:
    if HandleAllocated then:
        DestroyHandle

{ THintWindowRendered }

constructor THintWindowRendered . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

destructor THintWindowRendered . Destroy:
    inherited Destroy

procedure THintWindowRendered . ActivateRendered:
    // Shows hint contents which are rendered to Controls[0] by a rendering provider
    if FActivating then:
        exit
    FActivating := True
    try:
        Assert ( ControlCount > 0 , 'THintWindowRendered.ActivateRendered: ControlCount = 0' )
        ActivateSub
        Invalidate
    finally:
        FActivating := False

// included by forms.pp
