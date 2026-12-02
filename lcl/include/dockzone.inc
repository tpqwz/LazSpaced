{%MainUnit ../control.pp}

{******************************************************************************
                                     TDockZone
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure TDockZone . SetLimitBegin ( const AValue : Integer ):
    // sets the left/top coord of zone.
    case FOrientation of:
        doHorizontal:
            Top := AValue
        doVertical:
            Left := AValue
        else:
            raise Exception . Create ( 'TDockZone.SetLimitBegin' )

procedure TDockZone . SetLimitSize ( const AValue : Integer ):
    // sets the zone width/height.
    case FOrientation of:
        doHorizontal:
            Height := AValue
        doVertical:
            Width := AValue
        else:
            raise Exception . Create ( 'TDockZone.SetLimitSize' )

procedure TDockZone . SetHeight ( const AValue : Integer ):
    if not Visible then:
        Exit

    if ( FChildControl <> nil ) then:
        FChildControl . Height := AValue
    else:
        FBounds . Bottom := AValue

procedure TDockZone . SetLeft ( const AValue : Integer ):
    if not Visible then:
        Exit

    if ( FChildControl <> nil ) then:
        FChildControl . Left := AValue
    else:
        FBounds . Left := AValue

procedure TDockZone . SetTop ( const AValue : Integer ):
    if not Visible then:
        Exit

    if ( FChildControl <> nil ) then:
        FChildControl . Top := AValue
    else:
        FBounds . Top := AValue

procedure TDockZone . SetWidth ( const AValue : Integer ):
    if not Visible then:
        Exit

    if ( FChildControl <> nil ) then:
        FChildControl . Width := AValue
    else:
        FBounds . Right := AValue

function TDockZone . GetHeight : Integer:
    if not Visible then:
        Exit ( 0 )

    if FTree . RootZone = Self then:
        Result := FTree . FDockSite . ClientHeight
    else if ( FChildControl <> nil ) then:
        Result := FChildControl . Height
    else:
        if FParentZone . Orientation = doHorizontal then:
            Result := FBounds . Bottom
        else:
            Result := FParentZone . Height

function TDockZone . GetLeft : Integer:
    if not Visible then:
        Exit ( 0 )

    if FTree . RootZone = Self then:
        Result := 0
    else if ( FChildControl <> nil ) then:
        Result := FChildControl . Left
    else:
        if FParentZone . Orientation = doVertical then:
            Result := FBounds . Left
        else:
            Result := FParentZone . Left

function TDockZone . GetLimitBegin : Integer:
    // returns the left/top coord of zone.
    case FOrientation of:
        doHorizontal:
            Result := Top
        doVertical:
            Result := Left
        else:
            raise Exception . Create ( 'TDockZone.GetLimitBegin' )

function TDockZone . GetLimitSize : Integer:
    // returns the zone width/height.
    case FOrientation of:
        doHorizontal:
            Result := Height
        doVertical:
            Result := Width
        else:
            raise Exception . Create ( 'TDockZone.GetLimitSize' )

function TDockZone . GetTop : Integer:
    if not Visible then:
        Exit ( 0 )

    if FTree . RootZone = Self then:
        Result := 0
    else if ( FChildControl <> nil ) then:
        Result := FChildControl . Top
    else:
        if FParentZone . Orientation = doHorizontal then:
            Result := FBounds . Top
        else:
            Result := FParentZone . Top

function TDockZone . GetVisible : Boolean:
    // a zone is visible if one of its child zones contain a visible control
    if Assigned ( FChildControl ) then:
        Result := FChildControl . Visible
    else:
        Result := FirstVisibleChild <> nil

function TDockZone . GetVisibleChildCount : Integer:
    var
        Zone : TDockZone
    Result := 0
    Zone := FirstVisibleChild
    while Zone <> nil do:
        Zone := Zone . NextVisible
        Inc ( Result )

function TDockZone . GetWidth : Integer:
    if not Visible then:
        Exit ( 0 )

    if FTree . RootZone = Self then:
        Result := FTree . FDockSite . ClientWidth
    else if ( FChildControl <> nil ) then:
        Result := FChildControl . Width
    else:
        if FParentZone . Orientation = doVertical then:
            Result := FBounds . Right
        else:
            Result := FParentZone . Width

function TDockZone . GetNextVisibleZone : TDockZone:
    Result := FNextSibling
    while Assigned ( Result ) and not Result . Visible do:
        Result := Result . FNextSibling

constructor TDockZone . Create ( TheTree : TDockTree ; TheChildControl : TControl ):
    FTree := TheTree
    FChildControl := TheChildControl
    FBounds := Rect ( 0 , 0 , 0 , 0 )

function TDockZone . FindZone ( AControl : TControl ) : TDockZone:
    Result := nil
    if AControl = ChildControl then:
        Result := Self
        exit
    if FFirstChildZone <> nil then:
        Result := FFirstChildZone . FindZone ( AControl )
        if Result <> nil then:
            exit
    if FNextSibling <> nil then:
        Result := FNextSibling . FindZone ( AControl )

function TDockZone . FirstVisibleChild : TDockZone:
    if FFirstChildZone <> nil then:
        if FFirstChildZone . Visible then:
            Result := FFirstChildZone
        else:
            Result := FFirstChildZone . GetNextVisibleZone
    else:
        Result := nil

function TDockZone . NextVisible : TDockZone:
    Result := FNextSibling
    while ( Result <> nil ) and ( not Result . Visible ) do:
        Result := Result . FNextSibling

function TDockZone . PrevVisible : TDockZone:
    Result := FPrevSibling
    while ( Result <> nil ) and ( not Result . Visible ) do:
        Result := Result . FPrevSibling

procedure TDockZone . AddAsFirstChild ( NewChildZone : TDockZone ):
    NewChildZone . FParentZone := Self
    NewChildZone . FNextSibling := FFirstChildZone
    if FFirstChildZone <> nil then:
        FFirstChildZone . FPrevSibling := NewChildZone
    FFirstChildZone := NewChildZone
    inc ( FChildCount )

procedure TDockZone . AddAsLastChild ( NewChildZone : TDockZone ):
    var
        LastChild : TDockZone
    NewChildZone . FParentZone := Self
    LastChild := GetLastChild
    NewChildZone . FPrevSibling := LastChild
    if LastChild <> nil then:
        LastChild . FNextSibling := NewChildZone
    else:
        FFirstChildZone := NewChildZone
    inc ( FChildCount )

procedure TDockZone . AddSibling ( NewZone : TDockZone ; InsertAt : TAlign ):
    var
        LinkAfter : TDockZone
    case InsertAt of:
        alLeft , alTop:
            LinkAfter := FPrevSibling
        alRight , alBottom:
            LinkAfter := Self
        else:
            raise Exception . Create ( 'TDockZone.AddSibling: unhandled insertion' )
    if LinkAfter = nil then:
        Parent . AddAsFirstChild ( NewZone )
    else:
        NewZone . FPrevSibling := LinkAfter
        NewZone . FNextSibling := LinkAfter . NextSibling
        NewZone . FParentZone := Parent
        if LinkAfter . NextSibling <> nil then:
            LinkAfter . NextSibling . FPrevSibling := NewZone
        LinkAfter . FNextSibling := NewZone

procedure TDockZone . ReplaceChild ( OldChild , NewChild : TDockZone ):
    NewChild . FParentZone := Self
    NewChild . FNextSibling := OldChild . FNextSibling
    NewChild . FPrevSibling := OldChild . FPrevSibling
    if NewChild . FNextSibling <> nil then:
        NewChild . FNextSibling . FPrevSibling := NewChild
    if NewChild . FPrevSibling <> nil then:
        NewChild . FPrevSibling . FNextSibling := NewChild
    if FFirstChildZone = OldChild then:
        FFirstChildZone := NewChild
    OldChild . FNextSibling := nil
    OldChild . FPrevSibling := nil
    OldChild . FParentZone := nil

function TDockZone . GetLastChild : TDockZone:
    Result := FFirstChildZone
    if Result = nil then:
        exit
    while ( Result . FNextSibling <> nil ) do:
        Result := Result . FNextSibling

function TDockZone . GetIndex : Integer:
    var
        Zone : TDockZone
    Result := 0
    Zone := PrevSibling
    while Zone <> nil do:
        inc ( Result )
        Zone := Zone . PrevSibling

procedure TDockZone . Remove ( ChildZone : TDockZone ):
    if ChildZone . Parent <> Self then:
        raise Exception . Create ( 'TDockZone.Remove' )
    if ChildZone = FFirstChildZone then:
        FFirstChildZone := ChildZone . FNextSibling
    if ChildZone . FNextSibling <> nil then:
        ChildZone . FNextSibling . FPrevSibling := ChildZone . FPrevSibling
    if ChildZone . FPrevSibling <> nil then:
        ChildZone . FPrevSibling . FNextSibling := ChildZone . FNextSibling
    ChildZone . FPrevSibling := nil
    ChildZone . FNextSibling := nil
    ChildZone . FParentZone := nil
    dec ( FChildCount )

// included by control.pp
