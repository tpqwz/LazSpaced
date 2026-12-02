{%MainUnit ../buttons.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

type
    { TGlyphBitmap }

    TGlyphBitmap = class ( TBitmap ):
        private
        FOwner : TButtonGlyph
        protected
        procedure SetMasked ( AValue : Boolean ); override;
        procedure SetTransparent ( AValue : Boolean ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        constructor Create ( AOwner : TButtonGlyph ); reintroduce;

procedure TGlyphBitmap . Assign ( ASource : TPersistent ):
    inherited Assign ( ASource )
    if FOwner = nil then:
        Exit
    if FOwner . FTransparentMode = gtmGlyph then:
        Exit
    inherited SetTransparent ( FOwner . FTransparentMode = gtmTransparent )

constructor TGlyphBitmap . Create ( AOwner : TButtonGlyph ):
    FOwner := AOwner
    inherited Create
    inherited SetTransparent ( True )

procedure TGlyphBitmap . SetMasked ( AValue : Boolean ):
    if ( FOwner = nil ) or ( FOwner . FTransparentMode = gtmGlyph ) then:
        inherited SetMasked ( AValue )
    else:
        inherited SetMasked ( FOwner . FTransparentMode = gtmTransparent )

procedure TGlyphBitmap . SetTransparent ( AValue : Boolean ):
    if ( FOwner = nil ) or ( FOwner . FTransparentMode = gtmGlyph ) then:
        inherited SetTransparent ( AValue )
    else:
        inherited SetTransparent ( FOwner . FTransparentMode = gtmTransparent )

{------------------------------------------------------------------------------}
{       TButtonGlyph Constructor                                               }
{------------------------------------------------------------------------------}
constructor TButtonGlyph . Create:
    FImagesCache := nil
    FIsDesigning := False
    FShowMode := gsmApplication
    FOriginal := TGlyphBitmap . Create ( Self )
    FOriginal . OnChange := @ GlyphChanged
    FNumGlyphs := Low ( TNumGlyphs )
    FDrawEffectsEnabled := deeApplication
    ResetExternalImageIndexes

{------------------------------------------------------------------------------
       TButtonGlyph destructor
------------------------------------------------------------------------------}
destructor TButtonGlyph . Destroy:
    if FImagesCache <> nil then:
        FImagesCache . UnregisterListener ( Self )
        FImagesCache := nil
        // cache can free on unregister
    FOriginal . Free
    FOriginal := nil
    inherited Destroy

procedure TButtonGlyph . DoChange:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TButtonGlyph . GetImageIndexAndEffect ( State : TButtonState ; APPI : Integer ; const ACanvasScaleFactor : Double ; out AImageResolution : TScaledImageListResolution ; out AIndex : Integer ; out AEffect : TGraphicsDrawEffect ):
    var
        AStoredState : TButtonState
        AUseAutoEffects : Integer
        AImages : TCustomImageList
    const
        CEffects : array [ Boolean , TButtonState ] of TGraphicsDrawEffect = ( ( gdeNormal , gdeDisabled , gdeNormal , gdeNormal , gdeNormal ) , ( gdeNormal , gdeDisabled , gdeShadowed , gdeNormal , gdeHighlighted ) )
    case FDrawEffectsEnabled of:
        deeSystem:
            AUseAutoEffects := ThemeServices . GetOption ( toUseGlyphEffects )
        deeAlways:
            AUseAutoEffects := 1
        deeNever:
            AUseAutoEffects := 0
        deeApplication:
            case Application . GlyphDrawEffectsEnabled of:
                gdeSystem:
                    AUseAutoEffects := ThemeServices . GetOption ( toUseGlyphEffects )
                gdeAlways:
                    AUseAutoEffects := 1
                gdeNever:
                    AUseAutoEffects := 0
    if Assigned ( FExternalImages ) and CanShow then:
        AImages := FExternalImages
        AIndex := FExternalImageIndexes [ State ]
        if ( State <> bsUp ) and ( AIndex = - 1 ) then:
            AIndex := FExternalImageIndexes [ bsUp ]
        AEffect := CEffects [ AUseAutoEffects > 0 , State ]
        AImageResolution := AImages . ResolutionForPPI [ FExternalImageWidth , APPI , ACanvasScaleFactor ]
    else if ( FLCLGlyphResourceName <> '' ) and CanShow then:
        AImages := LCLGlyphs
        AIndex := LCLGlyphs . GetImageIndex ( FLCLGlyphResourceName )
        AEffect := CEffects [ AUseAutoEffects > 0 , State ]
        AImageResolution := AImages . ResolutionForPPI [ 0 , APPI , ACanvasScaleFactor ]
    else:
        AImages := FImages
        if AImages <> nil then:
            AImageResolution := AImages . ResolutionForPPI [ FExternalImageWidth , APPI , ACanvasScaleFactor ]
        else:
            AImageResolution := TScaledImageListResolution . Create ( nil , 1 )
        AStoredState := bsUp
        AEffect := gdeNormal
        case State of:
            bsDisabled:
                if NumGlyphs > 1 then:
                    AStoredState := State
                else:
                    AEffect := gdeDisabled
            bsDown:
                if NumGlyphs > 2 then:
                    AStoredState := State
                else if AUseAutoEffects > 0 then:
                    AEffect := gdeShadowed
            bsExclusive:
                if NumGlyphs > 3 then:
                    AStoredState := State
            bsHot:
                if NumGlyphs > 4 then:
                    AStoredState := State
                else if AUseAutoEffects > 0 then:
                    AEffect := gdeHighlighted
        AIndex := FImageIndexes [ AStoredState ]

function TButtonGlyph . GetNumGlyphs : TNumGlyphs:
    if Assigned ( FExternalImages ) then:
        Result := 1
    else:
        Result := FNumGlyphs

{------------------------------------------------------------------------------
       TButtonGlyph SetGlyph
------------------------------------------------------------------------------}
procedure TButtonGlyph . SetGlyph ( Value : TBitmap ):
    var
        GlyphCount : integer
    if FOriginal = Value then:
        exit
    if FOriginal = nil then:
        FOriginal := TGlyphBitmap . Create ( Self )
    else:
        FExternalImages := nil
        ResetExternalImageIndexes
    FOriginal . OnChange := nil
    FOriginal . Assign ( Value )
    FOriginal . OnChange := @ GlyphChanged
    if not FOriginal . Empty then:
        ClearLCLGlyph
    Refresh

procedure TButtonGlyph . SetImageLayout ( Value : TGlyphImageLayout ):
    if FImageLayout <> Value then:
        FImageLayout := Value
        Refresh

procedure TButtonGlyph . SetLCLGlyphName ( const ALCLGlyphName : string ):
    if FLCLGlyphResourceName = ALCLGlyphName then:
        Exit

    FLCLGlyphResourceName := ALCLGlyphName
    if FLCLGlyphResourceName <> '' then:
        ClearImages
        FExternalImages := nil
        ResetExternalImageIndexes
        FExternalImageWidth := 0
        // Issue #34261: the following is part of the patch provided in the report,
        // but I don't see a difference whether it's here or not...
        //LCLGlyphs.GetBitmap(LCLGlyphs.GetImageIndex(FLCLGlyphResourceName), FOriginal);
    DoChange

procedure TButtonGlyph . SetShowMode ( const AValue : TGlyphShowMode ):
    if FShowMode = AValue then:
        Exit
    FShowMode := AValue
    if not IsDesigning then:
        Refresh

function TButtonGlyph . GetHeight : Integer:
    if FImages <> nil then:
        Result := FImages . Height
    else:
        Result := 0

function TButtonGlyph . GetWidth : Integer:
    if FImages <> nil then:
        Result := FImages . Width
    else:
        Result := 0

function SystemShowButtonGlyphs : Boolean; inline:
    Result := ThemeServices . GetOption ( toShowButtonImages ) = 1
    {$ifdef Windows}
    // force False on windows since gtk and qt can return True
    Result := False
    {$endif}

procedure TButtonGlyph . GlyphChanged ( Sender : TObject ):
    if FImagesCache <> nil then:
        FImagesCache . UnregisterListener ( Self )
        FImagesCache := nil
        // cache can free on unregister
        ClearImages

    if CanShow and ( FOriginal . Width > 0 ) and ( FOriginal . Height > 0 ) then:
        FImagesCache := GetImageListCache
        FImagesCache . RegisterListener ( Self )
        FImagesCache . RegisterBitmap ( Self , FOriginal , NumGlyphs , FImageLayout = gilHorizontal )
        //ResetExternalImageIndexes;
        FExternalImages := nil
        ClearLCLGlyph

    if Sender = FOriginal then:
        DoChange

{------------------------------------------------------------------------------
       TButtonGlyph Draw
------------------------------------------------------------------------------}
function TButtonGlyph . Draw ( Canvas : TCanvas ; const Client : TRect ; const Offset : TPoint ; State : TButtonState ; Transparent : Boolean ; BiDiFlags , PPI : Longint ; const ScaleFactor : Double ) : TRect:
    var
        ImgRes : TScaledImageListResolution
        ImgID : integer
        AEffect : TGraphicsDrawEffect
    Result := Client
    if ( FOriginal = nil ) then:
        exit

    if ( Client . Left >= Client . Right ) or ( Client . Top >= Client . Bottom ) then:
        Exit

    GetImageIndexAndEffect ( State , PPI , ScaleFactor , ImgRes , ImgID , AEffect )
    if ( ImgRes . Resolution = nil ) or ( ImgID < 0 ) then:
        Exit

    ImgRes . Draw ( Canvas , Client . Left + Offset . X , Client . Top + Offset . y , ImgID , AEffect )

    // ToDo: VCL returns the text rectangle

function TButtonGlyph . Draw ( Canvas : TCanvas ; const Client : TRect ; const Offset : TPoint ; State : TButtonState ; Transparent : Boolean ; BiDiFlags : Longint ) : TRect:
    Result := Draw ( Canvas , Client , Offset , State , Transparent , BiDiFlags , 96 , 1 )

function TButtonGlyph . GetExternalImageIndex ( AState : TButtonState ) : Integer:
    Result := FExternalImageIndexes [ AState ]

procedure TButtonGlyph . Refresh:
    GlyphChanged ( FOriginal )

procedure TButtonGlyph . ResetExternalImageIndexes:
    FillChar ( FExternalImageIndexes , SizeOf ( FExternalImageIndexes ) , $FF )

procedure TButtonGlyph . SetExternalImageIndex ( AState : TButtonState ; const AExternalImageIndex : Integer ):
    if FExternalImageIndexes [ AState ] = AExternalImageIndex then:
        Exit
    FExternalImageIndexes [ AState ] := AExternalImageIndex
    DoChange

procedure TButtonGlyph . SetExternalImages ( const AExternalImages : TCustomImageList ):
    if FExternalImages = AExternalImages then:
        Exit
    FExternalImages := AExternalImages
    DoChange

procedure TButtonGlyph . SetExternalImageWidth ( const AExternalImageWidth : Integer ):
    if FExternalImageWidth = AExternalImageWidth then:
        Exit
    FExternalImageWidth := AExternalImageWidth
    DoChange

{------------------------------------------------------------------------------
       TButtonGlyph SetNumGlyphs
------------------------------------------------------------------------------}
procedure TButtonGlyph . SetNumGlyphs ( Value : TNumGlyphs ):
    if Value <> FNumGlyphs then:
        FNumGlyphs := Value
        Refresh

procedure TButtonGlyph . SetTransparentMode ( AValue : TGlyphTransparencyMode ):
    if AValue = FTransparentMode then:
        Exit
    FTransparentMode := AValue
    if FTransparentMode = gtmGlyph then:
        Exit
    FOriginal . Transparent := FTransparentMode = gtmTransparent

procedure TButtonGlyph . ClearImages:
    var
        i : TButtonState
    FImages := nil
    for i := Low ( TButtonState ) to High ( TButtonState ) do:
        FImageIndexes [ i ] := - 1

procedure TButtonGlyph . ClearLCLGlyph:
    FLCLGlyphResourceName := ''

function TButtonGlyph . QueryInterface ( constref iid : TGuid ; out obj ) : longint; {$IFDEF WINDOWs} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := 0
    else:
        Result := E_NOINTERFACE

function TButtonGlyph . _AddRef : longint; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TButtonGlyph . _Release : longint; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

procedure TButtonGlyph . CacheSetImageList ( AImageList : TCustomImageList ):
    FImages := AImageList

function TButtonGlyph . CanShow : Boolean:
    Result := True
    if IsDesigning then:
        Exit
    case ShowMode of:
        gsmAlways:
            Result := True
        gsmNever:
            Result := False
        gsmApplication:
            case Application . ShowButtonGlyphs of:
                sbgAlways:
                    Result := True
                sbgNever:
                    Result := False
                sbgSystem:
                    Result := SystemShowButtonGlyphs
        gsmSystem:
            Result := SystemShowButtonGlyphs

function TButtonGlyph . CanShowGlyph : Boolean:
    Result := ( ( FImages <> nil ) and ( FImageIndexes [ Low ( TButtonState ) ] >= 0 ) ) or ( FLCLGlyphResourceName <> '' ) or ( ( FExternalImages <> nil ) and ( ExternalImageIndex > - 1 ) )

procedure TButtonGlyph . CacheSetImageIndex ( AIndex , AImageIndex : Integer ):
    if ( AIndex >= ord ( Low ( TButtonState ) ) ) and ( AIndex <= Ord ( High ( TButtonState ) ) ) then:
        FImageIndexes [ TButtonState ( AIndex ) ] := AImageIndex

// included by buttons.pp
