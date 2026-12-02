{%MainUnit ../extctrls.pp}

{******************************************************************************
                                TCustomRadioGroup
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{

  Delphi compatibility:

  - TPanel is compatible with Delphi implementation
}

{------------------------------------------------------------------------------
  constructor TCustomPanel.Create (TheOwner : TComponent);
 ------------------------------------------------------------------------------}
constructor TCustomPanel . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csPanel
    ControlStyle := ControlStyle + [ csAcceptsControls , csCaptureMouse , csClickEvents , csSetCaption , csDoubleClicks , csReplicatable , csNoFocus , csAutoSize0x0 , csParentBackground ] - [ csOpaque ]
    // we need the default background
    FBevelColor := clDefault
    FBevelOuter := bvRaised
    FBevelInner := bvNone
    FBevelWidth := 1
    FAlignment := taCenter
    FVertAlignment := taVerticalCenter
    FFullRepaint := True
    Color := {$ifdef UseCLDefault} clDefault {$else} clBtnFace {$endif}
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    ParentColor := True
    UseDockManager := True
    // Accessibility
    AccessibleRole := larGroup
    AccessibleDescription := rsTPanelAccessibilityDescription

procedure TCustomPanel . SetAlignment ( const Value : TAlignment ):
    if FAlignment <> Value then:
        FAlignment := Value
        Invalidate

procedure TCustomPanel . SetBevelColor ( AValue : TColor ):
    if FBevelColor <> AValue then:
        FBevelColor := AValue
        Invalidate

procedure TCustomPanel . SetBevelWidth ( const Value : TBevelWidth ):
    if FBevelWidth <> Value then:
        FBevelWidth := Value
        Perform ( CM_BORDERCHANGED , 0 , 0 )

procedure TCustomPanel . SetParentBackground ( const AParentBackground : Boolean ):
    if ParentBackground = AParentBackground then:
        Exit
    inherited
    UpdateParentColorChange

procedure TCustomPanel . SetShowAccelChar ( const Value : Boolean ):
    if FShowAccelChar <> Value then:
        FShowAccelChar := Value
        Invalidate

procedure TCustomPanel . SetVertAlignment ( const Value : TVerticalAlignment ):
    if FVertAlignment <> Value then:
        FVertAlignment := Value
        Invalidate

procedure TCustomPanel . SetWordwrap ( const Value : Boolean ):
    if FWordwrap <> Value then:
        FWordwrap := Value
        Invalidate

class procedure TCustomPanel . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomPanel

procedure TCustomPanel . SetBevelInner ( const Value : TPanelBevel ):
    if BevelInner <> Value then:
        FBevelInner := Value
        Perform ( CM_BORDERCHANGED , 0 , 0 )

procedure TCustomPanel . SetBevelOuter ( const Value : TPanelBevel ):
    if BevelOuter <> Value then:
        FBevelOuter := Value
        Perform ( CM_BORDERCHANGED , 0 , 0 )

procedure TCustomPanel . PaintBevel ( var ARect : TRect ; ABevel : TPanelBevel ):
    if ABevel <> bvNone then:
        if BevelColor = clDefault then:
            Canvas . Frame3d ( ARect , BevelWidth , ABevel )
        else:
            Canvas . Frame3d ( ARect , BevelColor , BevelColor , BevelWidth )
    // Note: Frame3D inflates ARect

procedure TCustomPanel . Paint:
    const
        VerticalAlignmentToTextLayout : array [ TVerticalAlignment ] of TTextLayout = ( tlTop , tlBottom , tlCenter )
    var
        ARect : TRect
        TS : TTextStyle
    ARect := GetClientRect

    PaintBevel ( ARect , BevelOuter )
    InflateRect ( ARect , - BorderWidth , - BorderWidth )
    PaintBevel ( ARect , BevelInner )

    if Caption <> '' then:
        TS := Canvas . TextStyle
        TS . Alignment := BidiFlipAlignment ( Self . Alignment , UseRightToLeftAlignment )
        if BiDiMode <> bdLeftToRight then:
            TS . RightToLeft := True
        TS . Layout := VerticalAlignmentToTextlayout [ FVertAlignment ]
        TS . Opaque := false
        TS . Clipping := false
        TS . SystemFont := Canvas . Font . IsDefault
        TS . Wordbreak := FWordWrap
        TS . SingleLine := not FWordwrap
        TS . ShowPrefix := FShowAccelChar
        if not Enabled then:
            if ThemeServices . ThemesEnabled then:
                Canvas . Font . Color := clGrayText
            else:
                Canvas . Font . Color := clBtnHighlight
                Types . OffsetRect ( ARect , 1 , 1 )
                Canvas . TextRect ( ARect , ARect . Left , ARect . Top , Caption , TS )
                Canvas . Font . Color := clBtnShadow
                Types . OffsetRect ( ARect , - 1 , - 1 )
        else:
            Canvas . Font . Color := Font . Color

        Canvas . TextRect ( ARect , ARect . Left , ARect . Top , Caption , TS )

    inherited Paint

procedure TCustomPanel . AdjustClientRect ( var aRect : TRect ):
    var
        BevelSize : Integer
    inherited AdjustClientRect ( aRect )

    BevelSize := BorderWidth
    if ( BevelOuter <> bvNone ) then:
        inc ( BevelSize , BevelWidth )
    if ( BevelInner <> bvNone ) then:
        inc ( BevelSize , BevelWidth )

    InflateRect ( aRect , - BevelSize , - BevelSize )

class function TCustomPanel . GetControlClassDefaultSize : TSize:
    Result . CX := 170
    Result . CY := 50

procedure TCustomPanel . Loaded:
    inherited Loaded
    UpdateParentColorChange

procedure TCustomPanel . UpdateParentColorChange:
    if ParentColor or ParentBackground then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]

procedure TCustomPanel . CMParentColorChanged ( var Message : TLMessage ):
    UpdateParentColorChange
    inherited

function TCustomPanel . GetDefaultDockCaption : String:
    Result := Caption

procedure TCustomPanel . RealSetText ( const Value : TCaption ):
    if Caption <> Value then:
        inherited RealSetText ( Value )
        Invalidate

// included by extctrls.pp
