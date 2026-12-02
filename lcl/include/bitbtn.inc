{%MainUnit ../buttons.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------
       TCustomBitBtn Constructor
------------------------------------------------------------------------------}
constructor TCustomBitBtn . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csBitBtn
    FDefaultCaption := False
    FKind := bkCustom
    FLayout := blGlyphLeft
    FSpacing := 4
    FMargin := - 1
    FButtonGlyph := TButtonGlyph . Create
    FButtonGlyph . NumGlyphs := 1
    FButtonGlyph . OnChange := @ GlyphChanged
    FButtonGlyph . IsDesigning := csDesigning in ComponentState
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    Align := alNone

{------------------------------------------------------------------------------
       TCustomBitBtn destructor
------------------------------------------------------------------------------}
destructor TCustomBitBtn . Destroy:
    FreeThenNil ( FButtonGlyph )
    FreeAndNil ( FImageChangeLink )
    inherited Destroy

procedure TCustomBitBtn . Click:
    var
        Form : TCustomForm
    { A TBitBtn with Kind = bkClose should
    - Close the ParentForm if ModalResult = mrNone.
      It should not set ParentForm.ModalResult in this case
    - Close a non-modal ParentForm if ModalResult in [mrNone, mrClose]
    - on nested forms it will close the non docked form
    - In all other cases it should behave like any other TBitBtn
  }
    if ( FKind = bkClose ) then:
        Form := GetTopFormSkipNonDocked ( Self )
        if ( Form <> nil ) then:
            if ( ModalResult = mrNone ) or ( ( ModalResult = mrClose ) and not ( fsModal in Form . FormState ) ) then:
                Form . Close
                Exit
    inherited Click

procedure TCustomBitBtn . LoadGlyphFromResourceName ( Instance : TLCLHandle ; const AName : String ):
    Buttons . LoadGlyphFromResourceName ( FButtonGlyph , Instance , AName )

procedure TCustomBitBtn . LoadGlyphFromLazarusResource ( const AName : String ):
    Buttons . LoadGlyphFromLazarusResource ( FButtonGlyph , AName )

procedure TCustomBitBtn . LoadGlyphFromResource ( idButton : TButtonImage ):
    Buttons . LoadGlyphFromResource ( FButtonGlyph , idButton )

procedure TCustomBitBtn . LoadGlyphFromStock ( idButton : Integer ):
    Buttons . LoadGlyphFromStock ( FButtonGlyph , idButton )

procedure TCustomBitBtn . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( FButtonGlyph <> nil ) and ( AComponent = FButtonGlyph . ExternalImages ) then:
        Images := nil

function TCustomBitBtn . CanShowGlyph ( const AWithShowMode : Boolean ) : Boolean:
    Result := FButtonGlyph . CanShowGlyph
    if AWithShowMode then:
        Result := Result and FButtonGlyph . CanShow

function TCustomBitBtn . GetDrawEffectsEnabled : TGlyphDrawEffectsEnabled:
    Result := FButtonGlyph . DrawEffectsEnabled

function TCustomBitBtn . GetGlyph : TBitmap:
    Result := FButtonGlyph . Glyph

function TCustomBitBtn . GetGlyphImageLayout : TGlyphImageLayout:
    Result := FButtonGlyph . GlyphImageLayout

function TCustomBitBtn . GetGlyphShowMode : TGlyphShowMode:
    Result := FButtonGlyph . ShowMode

function TCustomBitBtn . GetImageIndex ( AState : TButtonState ) : TImageIndex:
    Result := FButtonGlyph . FExternalImageIndexes [ AState ]

function TCustomBitBtn . GetImages : TCustomImageList:
    Result := FButtonGlyph . ExternalImages

function TCustomBitBtn . GetImageWidth : Integer:
    Result := FButtonGlyph . ExternalImageWidth

function TCustomBitBtn . GetNumGlyphs : Integer:
    Result := FButtonGlyph . FNumGlyphs

function TCustomBitBtn . IsGlyphStored : Boolean:
    var
        act : TCustomAction
    if Action <> nil then:
        result := true
        act := TCustomAction ( Action )
        if ( act . ActionList <> nil ) and ( act . ActionList . Images <> nil ) and ( act . ImageIndex >= 0 ) and ( act . ImageIndex < act . ActionList . Images . Count ) then:
            result := false
    else:
        Result := ( Kind = bkCustom ) and ( FButtonGlyph . Glyph <> nil ) and ( not FButtonGlyph . Glyph . Empty ) and ( FButtonGlyph . Glyph . Width > 0 ) and ( FButtonGlyph . Glyph . Height > 0 )

procedure TCustomBitBtn . SetDrawEffectsEnabled ( AValue : TGlyphDrawEffectsEnabled ):
    FButtonGlyph . DrawEffectsEnabled := AValue
    RecreateWnd ( Self )

procedure TCustomBitBtn . SetGlyph ( AValue : TBitmap ):
    Kind := bkCustom
    FButtonGlyph . Glyph := AValue
    InvalidatePreferredSize
    AdjustSize

procedure TCustomBitBtn . SetGlyphImageLayout ( AValue : TGlyphImageLayout ):
    if FButtonGlyph . GlyphImageLayout <> AValue then:
        FButtonGlyph . GlyphImageLayout := AValue

procedure TCustomBitBtn . SetGlyphShowMode ( const AValue : TGlyphShowMode ):
    FButtonGlyph . ShowMode := AValue

procedure TCustomBitBtn . SetImageIndex ( AState : TButtonState ; const AImageIndex : TImageIndex ):
    FButtonGlyph . SetExternalImageIndex ( AState , AImageIndex )

procedure TCustomBitBtn . SetImages ( const aImages : TCustomImageList ):
    if FButtonGlyph . ExternalImages <> nil then:
        FButtonGlyph . ExternalImages . UnRegisterChanges ( FImageChangeLink )
        FButtonGlyph . ExternalImages . RemoveFreeNotification ( Self )
    FButtonGlyph . ExternalImages := aImages
    if FButtonGlyph . ExternalImages <> nil then:
        FButtonGlyph . ExternalImages . FreeNotification ( Self )
        FButtonGlyph . ExternalImages . RegisterChanges ( FImageChangeLink )
    InvalidatePreferredSize
    AdjustSize

procedure TCustomBitBtn . SetImageWidth ( const aImageWidth : Integer ):
    FButtonGlyph . ExternalImageWidth := aImageWidth
    InvalidatePreferredSize
    AdjustSize

procedure TCustomBitBtn . GlyphChanged ( Sender : TObject ):
    if HandleAllocated then:
        TWSBitBtnClass ( WidgetSetClass ) . SetGlyph ( Self , FButtonGlyph )
    InvalidatePreferredSize
    AdjustSize

procedure TCustomBitBtn . ImageListChange ( Sender : TObject ):
    if Sender = Images then:
        GlyphChanged ( Sender )

procedure TCustomBitBtn . ActionChange ( Sender : TObject ; CheckDefaults : Boolean ):
    var
        NewAct : TCustomAction
        Imgs : TCustomImageList
    inherited ActionChange ( Sender , CheckDefaults )
    if Sender is TCustomAction then:
        NewAct := TCustomAction ( Sender )
        if ( NewAct . ActionList = nil ) or ( NewAct . ImageIndex < 0 ) then:
            Exit
        Imgs := NewAct . ActionList . Images
        if ( Imgs = nil ) or ( NewAct . ImageIndex >= Imgs . Count ) then:
            Exit
        Images := Imgs
        ImageIndex := NewAct . ImageIndex

procedure TCustomBitBtn . SetKind ( AValue : TBitBtnKind ):
    if FKind = AValue then:
        Exit
    FKind := AValue
    if ( FKind <> bkCustom ) and not ( csLoading in ComponentState ) then:
        RealizeKind ( True )
    if not ( csLoading in ComponentState ) then:
        FDefaultCaption := FKind <> bkCustom

procedure TCustomBitBtn . SetLayout ( AValue : TButtonLayout ):
    if FLayout = AValue then:
        Exit
    FLayout := AValue
    if HandleAllocated then:
        TWSBitBtnClass ( WidgetSetClass ) . SetLayout ( Self , FLayout )
        InvalidatePreferredSize
    AdjustSize

procedure TCustomBitBtn . SetMargin ( const AValue : integer ):
    if FMargin = AValue then:
        Exit
    FMargin := AValue
    if HandleAllocated then:
        TWSBitBtnClass ( WidgetSetClass ) . SetMargin ( Self , FMargin )
    AdjustSize
    if csDesigning in ComponentState then:
        Invalidate

procedure TCustomBitBtn . SetNumGlyphs ( AValue : Integer ):
    if AValue < Low ( TNumGlyphs ) then:
        AValue := Low ( TNumGlyphs )
    if AValue > High ( TNumGlyphs ) then:
        AValue := High ( TNumGlyphs )

    if AValue <> FButtonGlyph . NumGlyphs then:
        FButtonGlyph . NumGlyphs := TNumGlyphs ( AValue )
        Invalidate

procedure TCustomBitBtn . SetSpacing ( AValue : Integer ):
    if ( FSpacing = AValue ) or ( AValue < - 1 ) then:
        Exit
    FSpacing := AValue
    if HandleAllocated then:
        TWSBitBtnClass ( WidgetSetClass ) . SetSpacing ( Self , FSpacing )
    AdjustSize
    if csDesigning in ComponentState then:
        Invalidate

procedure TCustomBitBtn . RealizeKind ( ForceDefaults : Boolean ):
    var
        GlyphValid , Handled : Boolean
        CustomGlyph : TGraphic
        BitmapHandle , MaskHandle : HBitmap
        idButton : LongInt
    if ( Kind <> bkCustom ) then:
        GlyphValid := False

        // first let the user override
        if GetDefaultBitBtnGlyph <> nil then:
            Handled := False
            CustomGlyph := GetDefaultBitBtnGlyph ( Kind , Handled )
            if Handled then:
                Glyph . Assign ( CustomGlyph )
                CustomGlyph . Free
                GlyphValid := True

        // then ask the widgetset
        if not GlyphValid then:
            if ThemeServices . GetStockImage ( BitBtnImages [ Kind ] , BitmapHandle , MaskHandle ) then:
                Glyph . Handle := BitmapHandle
                Glyph . MaskHandle := MaskHandle
                GlyphValid := True

        if not GlyphValid then:
            if ForceDefaults or ( Images = nil ) then:
                idButton := BitBtnImages [ Kind ]
                if ( idButton >= Low ( BitBtnResNames ) ) and ( idButton <= High ( BitBtnResNames ) ) and ( BitBtnResNames [ idButton ] <> '' ) then:
                    FButtonGlyph . LCLGlyphName := BitBtnResNames [ idButton ]
                else:
                    ImageIndex := - 1
                GlyphValid := True

    if ForceDefaults then:
        Caption := GetCaptionOfKind ( Kind )
        ModalResult := BitBtnModalResults [ Kind ]
        Default := Kind in [ bkOk , bkYes ]
        Cancel := Kind in [ bkCancel , bkNo ]

procedure TCustomBitBtn . SetDefaultCaption ( const AValue : Boolean ):
    if FDefaultCaption = AValue then:
        Exit
    FDefaultCaption := AValue
    if ( Kind <> bkCustom ) and DefaultCaption then:
        Caption := GetCaptionOfKind ( FKind )
        // will trigger TextChanged
        FDefaultCaption := True

{ Return the caption associated with the akind value.
  This function replaces BitBtnCaption const because the localizing
  do not work with an const array }
function TCustomBitBtn . GetCaptionOfKind ( AKind : TBitBtnKind ) : String:
    Result := GetButtonCaption ( BitBtnImages [ AKind ] )
    if Result = '?' then:
        Result := ''

class procedure TCustomBitBtn . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomBitBtn

procedure TCustomBitBtn . InitializeWnd:
    inherited InitializeWnd
    TWSBitBtnClass ( WidgetSetClass ) . SetGlyph ( Self , FButtonGlyph )
    TWSBitBtnClass ( WidgetSetClass ) . SetLayout ( Self , FLayout )
    TWSBitBtnClass ( WidgetSetClass ) . SetMargin ( Self , FMargin )
    TWSBitBtnClass ( WidgetSetClass ) . SetSpacing ( Self , FSpacing )

function TCustomBitBtn . IsCaptionStored : Boolean:
    Result := inherited IsCaptionStored and not DefaultCaption

procedure TCustomBitBtn . Loaded:
    inherited Loaded
    if ( Kind <> bkCustom ) then:
        RealizeKind ( False )
    if ( Kind <> bkCustom ) and DefaultCaption and ( Caption = '' ) then:
        Caption := GetCaptionOfKind ( Kind )
        // Will trigger TextChanged
        FDefaultCaption := True

procedure TCustomBitBtn . TextChanged:
    inherited TextChanged
    AdjustSize
    FDefaultCaption := False

class function TCustomBitBtn . GetControlClassDefaultSize : TSize:
    Result . CX := 75
    Result . CY := 30

procedure TCustomBitBtn . CMAppShowBtnGlyphChanged ( var Message : TLMessage ):
    if GlyphShowMode = gsmApplication then:
        FButtonGlyph . Refresh

// included by buttons.pp
