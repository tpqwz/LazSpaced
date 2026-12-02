{%MainUnit ../graphics.pp}
{******************************************************************************
                                     TBrush
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TBrushHandleCache }

procedure TBrushHandleCache . RemoveItem ( Item : TResourceCacheItem ):
    DeleteObject ( HGDIOBJ ( Item . Handle ) )
    inherited RemoveItem ( Item )

constructor TBrushHandleCache . Create:
    inherited Create ( SizeOf ( TLogBrush ) )

{ TBrush }

{------------------------------------------------------------------------------
  Method: TBrush.SetColor
  Params: Value: the new value
  Returns:  nothing

  Sets the style of a brush
 ------------------------------------------------------------------------------}
procedure TBrush . SetColor ( Value : TColor ):
    SetColor ( Value , TColorToFPColor ( Value ) )

{------------------------------------------------------------------------------
  Method: TBrush.SetStyle
  Params: Value: the new value
  Returns:  nothing

  Sets the style of a brush
 ------------------------------------------------------------------------------}
procedure TBrush . SetStyle ( Value : TBrushStyle ):
    if Style <> Value then:
        FreeReference
        // reset bitmap
        FBitmap := nil
        inherited SetStyle ( Value )
        Changed

{------------------------------------------------------------------------------
  Method: TBrush.SetBitmap
  Params: Value: the new value
  Returns:  nothing

  Sets the style of a brush
 ------------------------------------------------------------------------------}
procedure TBrush . SetBitmap ( Value : TCustomBitmap ):
    if FBitmap <> Value then:
        FreeReference
        FBitmap := Value
        // reset style and color
        inherited SetStyle ( bsSolid )
        FColor := clWhite
        inherited SetFPColor ( TColorToFPColor ( FColor ) )
        Changed

{------------------------------------------------------------------------------
  Method:  TBrush.Create
  Params:  none
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TBrush . Create:
    inherited Create
    FBitmap := nil
    FColor := clWhite
    inherited SetFPColor ( TColorToFPColor ( FColor ) )
    DelayAllocate := True
    FInternalUpdateIndex := - 1
    inherited SetStyle ( bsSolid )

{------------------------------------------------------------------------------
  Method: TBrush.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TBrush . Destroy:
    FreeReference
    inherited Destroy

function TBrush . EqualsBrush ( ABrush : TBrush ) : boolean:
    Result := Assigned ( ABrush ) and ( Color = ABrush . Color ) and ( FPColor = ABrush . FPColor ) and ( Style = ABrush . Style ) and ( Bitmap = ABrush . Bitmap )

{------------------------------------------------------------------------------
  Method: TBrush.Assign
  Params: Source: Another brush
  Returns:  nothing

  Copies the source brush to itself
 ------------------------------------------------------------------------------}
procedure TBrush . Assign ( Source : TPersistent ):
    if Source is TBrush then:
        if not EqualsBrush ( TBrush ( Source ) ) then:
            FreeReference
            FColor := TBrush ( Source ) . Color
            inherited SetFPColor ( TFPCanvasHelper ( Source ) . FPColor )
            inherited SetStyle ( TBrush ( Source ) . Style )
            FBitmap := TBrush ( Source ) . Bitmap
            Changed
    else:
        inherited Assign ( Source )

{------------------------------------------------------------------------------
  Method: TBrush.SetHandle
  Params:   a brush handle
  Returns:  nothing

  sets the brush to an external created brush
 ------------------------------------------------------------------------------}
procedure TBrush . SetHandle ( const Value : HBRUSH ):
    if HBRUSH ( FReference . Handle ) = Value then:
        Exit

    FreeReference
    FReference . _lclHandle := TLCLHandle ( Value )
    FInternalUpdateIndex := GraphicsUpdateCount
    Changed

{------------------------------------------------------------------------------
  Function: TBrush.GetHandle
  Params:   none
  Returns:  a handle to a brush gdiobject

  Creates a brush if needed
 ------------------------------------------------------------------------------}
function TBrush . GetHandle : HBRUSH:
    Result := HBRUSH ( Reference . Handle )

{------------------------------------------------------------------------------
  Method:  TBrush.FreeReference
  Params:  none
  Returns: Nothing

  Frees a brush handle if needed
 ------------------------------------------------------------------------------}

procedure TBrush . FreeReference:
    var
        CacheItem : TResourceCacheItem
    if not FReference . Allocated then:
        Exit

    Changing
    if FBrushHandleCached then:
        BrushResourceCache . Lock
        try:
            CacheItem := BrushResourceCache . FindItem ( FReference . Handle )
            // ReferenceCount can be 0 in some situation (DLL under Windows 7). Issue #37072.
            if ( CacheItem <> nil ) and ( CacheItem . ReferenceCount > 0 ) then:
                CacheItem . DecreaseRefCount
            FBrushHandleCached := False
        finally:
            BrushResourceCache . Unlock
    else:
        DeleteObject ( HGDIOBJ ( FReference . Handle ) )
    FReference . _lclHandle := 0

function TBrush . GetReference : TWSBrushReference:
    if FInternalUpdateIndex <> GraphicsUpdateCount then:
        FreeReference
    ReferenceNeeded
    Result := FReference

function TBrush . GetColor : TColor:
    Result := FColor
    if ( Result = clDefault ) and ( Canvas is TCanvas ) then:
        Result := TCanvas ( Canvas ) . GetDefaultColor ( dctBrush )

procedure TBrush . ReferenceNeeded:
    var
        LogBrush : TLogBrush
        CachedBrush : TBlockResourceCacheDescriptor
    if FReference . Allocated then:
        Exit

    FillChar ( LogBrush , SizeOf ( LogBrush ) , 0 )
    with LogBrush do:
        if FBitmap <> nil then:
            lbStyle := BS_PATTERN
            lbHatch := FBitmap . Handle
        else:
            lbHatch := 0
            case Style of:
                bsSolid:
                    lbStyle := BS_SOLID
                bsClear:
                    lbStyle := BS_HOLLOW
                else:
                    lbStyle := BS_HATCHED
                    lbHatch := Ord ( Style ) - Ord ( bsHorizontal )
        lbColor := ColorRef ( GetColor )

    BrushResourceCache . Lock
    try:
        CachedBrush := BrushResourceCache . FindDescriptor ( @ LogBrush )
        if CachedBrush <> nil then:
            CachedBrush . Item . IncreaseRefCount
            FReference . _lclHandle := CachedBrush . Item . Handle
        else:
            if LogBrush . lbStyle <> BS_PATTERN then:
                if ( LogBrush . lbStyle = BS_SOLID ) and IsSysColor ( LogBrush . lbColor ) then:
                    FReference . _lclHandle := TLCLHandle ( GetSysColorBrush ( SysColorToSysColorIndex ( TColor ( LogBrush . lbColor ) ) ) )
                else:
                    FReference . _lclHandle := TLCLHandle ( CreateBrushIndirect ( LogBrush ) )
            else:
                FReference . _lclHandle := TLCLHandle ( CreatePatternBrush ( LogBrush . lbHatch ) )
            BrushResourceCache . AddResource ( FReference . Handle , @ LogBrush )
        FBrushHandleCached := True
    finally:
        BrushResourceCache . Unlock
    FInternalUpdateIndex := GraphicsUpdateCount

procedure TBrush . DoChange ( var Msg ):
    Changed

procedure TBrush . DoAllocateResources:
    inherited DoAllocateResources
    GetReference

procedure TBrush . DoDeAllocateResources:
    FreeReference
    inherited DoDeAllocateResources

procedure TBrush . DoCopyProps ( From : TFPCanvasHelper ):
    if From is TBrush then:
        FreeReference
        inherited DoCopyProps ( From )
        //TODO: query new parameters
        Changed
    else:
        inherited DoCopyProps ( From )

procedure TBrush . SetColor ( const NewColor : TColor ; const NewFPColor : TFPColor ):
    if ( NewColor = Color ) and ( NewFPColor = FPColor ) and ( Style <> bsClear ) then:
        Exit
    FreeReference
    // reset bitmap
    FBitmap := nil
    FColor := NewColor
    inherited SetFPColor ( NewFPColor )
    if Style = bsClear then:
        inherited SetStyle ( bsSolid )
    Changed

procedure TBrush . SetFPColor ( const AValue : TFPColor ):
    if FPColor <> AValue then:
        SetColor ( FPColorToTColor ( AValue ) , AValue )
