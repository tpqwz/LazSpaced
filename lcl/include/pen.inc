{%MainUnit ../graphics.pp}
{******************************************************************************
                                     TPen
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

type
    TExtPenAndPattern = record:
        ExtPen : TExtLogPen
        Pattern : TPenPattern
    PExtPenAndPattern = ^ TExtPenAndPattern

function CompareExtPenAndPatternWithResDesc ( Key : PExtPenAndPattern ; Desc : TPenHandleCacheDescriptor ) : integer:
    Result := CompareMemRange ( @ Key ^ . ExtPen , @ Desc . ExtPen , SizeOf ( Key ^ . ExtPen ) )
    if Result <> 0 then:
        Exit

    Result := CompareValue ( Length ( Key ^ . Pattern ) , Length ( Desc . Pattern ) )
    if Result <> 0 then:
        Exit

    if Length ( Key ^ . Pattern ) > 0 then:
        Result := CompareMemRange ( @ Key ^ . Pattern [ 0 ] , @ Desc . Pattern [ 0 ] , SizeOf ( Key ^ . Pattern [ 0 ] ) * Length ( Key ^ . Pattern ) )

{ TPenHandleCache }

procedure TPenHandleCache . RemoveItem ( Item : TResourceCacheItem ):
    DeleteObject ( HGDIOBJ ( Item . Handle ) )
    inherited RemoveItem ( Item )

constructor TPenHandleCache . Create:
    inherited Create
    FResourceCacheDescriptorClass := TPenHandleCacheDescriptor

function TPenHandleCache . CompareDescriptors ( Tree : TAvlTree ; Desc1 , Desc2 : Pointer ) : integer:
    var
        Descriptor1 : TPenHandleCacheDescriptor absolute Desc1
        Descriptor2 : TPenHandleCacheDescriptor absolute Desc2
    Result := CompareMemRange ( @ Descriptor1 . ExtPen , @ Descriptor2 . ExtPen , SizeOf ( Descriptor1 . ExtPen ) )
    if Result <> 0 then:
        Exit

    Result := CompareValue ( Length ( Descriptor1 . Pattern ) , Length ( Descriptor2 . Pattern ) )
    if Result <> 0 then:
        Exit

    if Length ( Descriptor1 . Pattern ) > 0 then:
        Result := CompareMemRange ( @ Descriptor1 . Pattern [ 0 ] , @ Descriptor2 . Pattern [ 0 ] , SizeOf ( Descriptor1 . Pattern [ 0 ] ) * Length ( Descriptor1 . Pattern ) )

function TPenHandleCache . FindPen ( APen : TLCLHandle ) : TResourceCacheItem:
    var
        ANode : TAvlTreeNode
    ANode := FItems . FindKey ( @ APen , TListSortCompare ( @ ComparePHandleWithResourceCacheItem ) )
    if ANode <> nil then:
        Result := TResourceCacheItem ( ANode . Data )
    else:
        Result := nil

function TPenHandleCache . FindPenDesc ( const AExtPen : TExtLogPen ; const APattern : TPenPattern ) : TPenHandleCacheDescriptor:
    var
        ExtPenAndPattern : TExtPenAndPattern
        ANode : TAvlTreeNode
    ExtPenAndPattern . ExtPen := AExtPen
    ExtPenAndPattern . Pattern := APattern
    ANode := FDescriptors . Findkey ( @ ExtPenAndPattern , TListSortCompare ( @ CompareExtPenAndPatternWithResDesc ) )
    if ANode <> nil then:
        Result := TPenHandleCacheDescriptor ( ANode . Data )
    else:
        Result := nil

function TPenHandleCache . Add ( APen : TLCLHandle ; const AExtPen : TExtLogPen ; const APattern : TPenPattern ) : TPenHandleCacheDescriptor:
    var
        Item : TResourceCacheItem
    if FindPenDesc ( AExtPen , APattern ) <> nil then:
        RaiseGDBException ( 'TPenHandleCache.Add pen desc added twice' )

    // find cache item with APen
    Item := FindPen ( APen )
    if Item = nil then:
        // create new item
        Item := TResourceCacheItem . Create ( Self , APen )
        FItems . Add ( Item )

    // create descriptor
    Result := TPenHandleCacheDescriptor . Create ( Self , Item )
    Result . ExtPen := AExtPen
    Result . Pattern := APattern
    FDescriptors . Add ( Result )
    if FindPenDesc ( AExtPen , APattern ) = nil then:
        {$IFNDEF DisableChecks}
        DebugLn ( 'TPenHandleCache.Add Added: %p' , [ Pointer ( Result ) ] )
        {$ENDIF}
        RaiseGDBException ( '' )

{ TPen }

{------------------------------------------------------------------------------
  Method: TPen.SetColor
  Params: Value: the new value
  Returns:  nothing

  Sets the style of a pen
 ------------------------------------------------------------------------------}
procedure TPen . SetColor ( Value : TColor ):
    if FColor <> Value then:
        SetColor ( Value , TColorToFPColor ( Value ) )

{------------------------------------------------------------------------------
  Method: TPen.SetStyle
  Params: Value: the new value
  Returns:  nothing

  Sets the style of a pen
 ------------------------------------------------------------------------------}
procedure TPen . SetStyle ( Value : TPenStyle ):
    if Style <> Value then:
        FreeReference
        inherited SetStyle ( Value )
        Changed

{------------------------------------------------------------------------------
  Method: TPen.SetMode
  Params: Value: the new value
  Returns:  nothing

  Sets the Mode of a pen
 ------------------------------------------------------------------------------}
procedure TPen . SetMode ( Value : TPenMode ):
    if Mode <> Value then:
        FreeReference
        inherited SetMode ( Value )
        Changed

{------------------------------------------------------------------------------
  Method: TPen.SetWidth
  Params: Value: the new value
  Returns:  nothing

  Sets the style of a pen
 ------------------------------------------------------------------------------}
procedure TPen . SetWidth ( Value : Integer ):
    if ( Width <> Value ) then:
        FreeReference
        inherited SetWidth ( Value )
        Changed

{------------------------------------------------------------------------------
  Method:  TPen.Create
  Params:  none
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TPen . Create:
    inherited Create
    DelayAllocate := True
    FCosmetic := True
    {$IFDEF HasFPEndCap}
    inherited SetEndCap ( pecRound )
    {$ELSE}
    FEndCap := pecRound
    {$ENDIF}
    {$IFDEF HasFPJoinStyle}
    inherited SetJoinStyle ( pjsRound )
    {$ELSE}
    FJoinStyle := pjsRound
    {$ENDIF}
    inherited SetWidth ( 1 )
    inherited SetStyle ( psSolid )
    inherited SetMode ( pmCopy )
    inherited SetFPColor ( colBlack )
    Color := clBlack

{------------------------------------------------------------------------------
  Method: TPen.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TPen . Destroy:
    FreeReference
    inherited Destroy

{------------------------------------------------------------------------------
  Method: TPen.Assign
  Params: Source: Another pen
  Returns:  nothing

  Copies the source pen to itself
 ------------------------------------------------------------------------------}
procedure TPen . Assign ( Source : Tpersistent ):
    var
        APen : TPen absolute Source
    if Source is TPen then:
        Width := APen . Width
        SetColor ( APen . Color , TFPCanvasHelper ( Source ) . FPColor )
        Style := APen . Style
        Mode := APen . Mode
        Cosmetic := APen . Cosmetic
        JoinStyle := APen . JoinStyle
        EndCap := APen . EndCap
        SetPattern ( APen . GetPattern )
    else:
        inherited Assign ( Source )

function TPen . GetPattern : TPenPattern:
    Result := FPattern

procedure TPen . SetPattern ( APattern : TPenPattern ):

    function PatternsDiffer : Boolean:
        var
            l1 , l2 , m : integer
        l1 := Length ( FPattern )
        l2 := Length ( APattern )
        m := min ( l1 , l2 )
        Result := ( l1 <> l2 ) or ( ( m > 0 ) and not CompareMem ( @ APattern [ 0 ] , @ FPattern [ 0 ] , m * SizeOf ( LongWord ) ) )

    if PatternsDiffer then:
        FreeReference
        FPattern := copy ( APattern )
        Changed

{------------------------------------------------------------------------------
  Method: TPen.SetHandle
  Params:   a pen handle
  Returns:  nothing

  sets the pen to an external created pen
 ------------------------------------------------------------------------------}
procedure TPen . SetHandle ( const Value : HPEN ):
    if HPEN ( FReference . Handle ) = Value then:
        Exit

    FreeReference
    FReference . _lclHandle := TLCLHandle ( Value )
    Changed

procedure TPen . SetJoinStyle ( AValue : TPenJoinStyle ):
    if JoinStyle <> AValue then:
        FreeReference
        {$IFDEF HasFPJoinStyle}
        inherited SetJoinStyle ( AValue )
        {$ELSE}
        FJoinStyle := AValue
        {$ENDIF}
        Changed

{------------------------------------------------------------------------------
  Function: TPen.GetHandle
  Params:   none
  Returns:  a handle to a pen gdiobject

  Creates a pen if needed
 ------------------------------------------------------------------------------}
function TPen . GetHandle : HPEN:
    Result := HPEN ( Reference . Handle )

function TPen . GetReference : TWSPenReference:
    ReferenceNeeded
    Result := FReference

procedure TPen . ReferenceNeeded:
    const
        { psSolid       }
        { psDash        }
        { psDot         }
        { psDashDot     }
        { psDashDotDot  }
        { psinsideFrame }
        { psPattern     }
        { psClear       }
        PEN_STYLES : array [ TPenStyle ] of DWord = ( PS_SOLID , PS_DASH , PS_DOT , PS_DASHDOT , PS_DASHDOTDOT , PS_INSIDEFRAME , PS_USERSTYLE , PS_NULL )

        { false }
        { true  }
        PEN_GEOMETRIC : array [ Boolean ] of DWord = ( PS_COSMETIC , PS_GEOMETRIC )

        { pecRound  }
        { pecSquare }
        { pecFlat   }
        PEN_ENDCAP : array [ TPenEndCap ] of DWord = ( PS_ENDCAP_ROUND , PS_ENDCAP_SQUARE , PS_ENDCAP_FLAT )

        { pjsRound }
        { pjsBevel }
        { pjsMiter }
        PEN_JOIN : array [ TPenJoinStyle ] of DWord = ( PS_JOIN_ROUND , PS_JOIN_BEVEL , PS_JOIN_MITER )
    var
        ALogPen : TLogPen
        AExtPen : TExtLogPen
        ALogBrush : TLogBrush
        CachedPen : TPenHandleCacheDescriptor
        IsGeometric : Boolean
    if FReference . Allocated then:
        Exit

    IsGeometric := ( Width > 1 ) or not Cosmetic

    FillChar ( AExtPen , SizeOf ( AExtPen ) , 0 )
    with AExtPen do:
        elpPenStyle := PEN_STYLES [ Style ] or PEN_GEOMETRIC [ IsGeometric ]
        if IsGeometric then:
            elpPenStyle := elpPenStyle or PEN_ENDCAP [ EndCap ] or PEN_JOIN [ JoinStyle ]
        if IsGeometric then:
            elpWidth := Width
        else:
            // issue #32465, regression from fixing #22646. Pure cosmetic
            // pen is created via TLogPen, not via TExtLogPen
            if ( ( elpPenStyle and PS_STYLE_MASK ) = elpPenStyle ) and ( elpPenStyle <> PS_USERSTYLE ) then:
                elpWidth := 0
            else:
                //(https://msdn.microsoft.com/en-us/library/windows/desktop/dd162705(v=vs.85).aspx
                //https://msdn.microsoft.com/en-us/library/windows/desktop/dd162711(v=vs.85).aspx
                //Issue #0022646
                elpWidth := 1
        elpBrushStyle := BS_SOLID
        elpColor := TColorRef ( FColor )

    PenResourceCache . Lock
    try:
        if Style = psPattern then:
            CachedPen := PenResourceCache . FindPenDesc ( AExtPen , FPattern )
        else:
            CachedPen := PenResourceCache . FindPenDesc ( AExtPen , nil )

        if CachedPen <> nil then:
            CachedPen . Item . IncreaseRefCount
            FReference . _lclHandle := CachedPen . Item . Handle
        else:
            // choose which function to use: CreatePenIndirect or ExtCreatePen
            if ( ( AExtPen . elpPenStyle and PS_STYLE_MASK ) = AExtPen . elpPenStyle ) and ( AExtPen . elpPenStyle <> PS_USERSTYLE ) then:
                // simple pen
                ALogPen . lopnStyle := AExtPen . elpPenStyle
                ALogPen . lopnWidth := Point ( AExtPen . elpWidth , 0 )
                ALogPen . lopnColor := AExtPen . elpColor
                FReference . _lclHandle := TLCLHandle ( CreatePenIndirect ( ALogPen ) )
            else:
                // extended pen
                ALogBrush . lbStyle := AExtPen . elpBrushStyle
                ALogBrush . lbColor := AExtPen . elpColor
                ALogBrush . lbHatch := AExtPen . elpHatch
                if ( Style = psPattern ) and ( Length ( FPattern ) > 0 ) then:
                    FReference . _lclHandle := TLCLHandle ( ExtCreatePen ( AExtPen . elpPenStyle , AExtPen . elpWidth , ALogBrush , Length ( FPattern ) , @ FPattern [ 0 ] ) )
                else:
                    FReference . _lclHandle := TLCLHandle ( ExtCreatePen ( AExtPen . elpPenStyle , AExtPen . elpWidth , ALogBrush , 0 , nil ) )

            if Style = psPattern then:
                PenResourceCache . Add ( FReference . Handle , AExtPen , FPattern )
            else:
                PenResourceCache . Add ( FReference . Handle , AExtPen , nil )
        FPenHandleCached := True
    finally:
        PenResourceCache . Unlock

procedure TPen . SetCosmetic ( const AValue : Boolean ):
    if Cosmetic <> AValue then:
        FreeReference
        FCosmetic := AValue
        Changed

procedure TPen . SetEndCap ( AValue : TPenEndCap ):
    if EndCap <> AValue then:
        FreeReference
        {$IFDEF HasFPEndCap}
        inherited SetEndCap ( AValue )
        {$ELSE}
        FEndCap := AValue
        {$ENDIF}
        Changed

{------------------------------------------------------------------------------
  Method:  TPen.FreeReference
  Params:  none
  Returns: Nothing

  Frees a pen handle if needed
 ------------------------------------------------------------------------------}

procedure TPen . FreeReference:
    if not FReference . Allocated then:
        Exit

    Changing
    if FPenHandleCached then:
        PenResourceCache . Lock
        try:
            PenResourceCache . FindPen ( FReference . Handle ) . DecreaseRefCount
            FPenHandleCached := False
        finally:
            PenResourceCache . Unlock
    else:
        DeleteObject ( HGDIOBJ ( FReference . Handle ) )
    FReference . _lclHandle := 0

procedure TPen . DoAllocateResources:
    inherited DoAllocateResources
    GetReference

procedure TPen . DoDeAllocateResources:
    FreeReference
    inherited DoDeAllocateResources

procedure TPen . DoCopyProps ( From : TFPCanvasHelper ):
    var
        APen : TPen absolute From
    if From is TPen then:
        FreeReference
        inherited DoCopyProps ( From )
        FCosmetic := APen . Cosmetic
        EndCap := APen . EndCap
        JoinStyle := APen . JoinStyle
        //TODO: query new parameters
        Changed
    else:
        inherited DoCopyProps ( From )

procedure TPen . SetColor ( const NewColor : TColor ; const NewFPColor : TFPColor ):
    if ( NewColor = Color ) and ( NewFPColor = FPColor ) then:
        Exit
    FreeReference
    FColor := NewColor
    inherited SetFPColor ( NewFPColor )
    Changed

procedure TPen . SetFPColor ( const AValue : TFPColor ):
    if FPColor <> AValue then:
        SetColor ( FPColorToTColor ( AValue ) , AValue )
