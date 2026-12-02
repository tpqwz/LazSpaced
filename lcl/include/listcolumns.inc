{%MainUnit ../comctrls.pp}

{ $Id$

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------}
{   TListColumns                                                               }
{------------------------------------------------------------------------------}
function TListColumns . Add : TListColumn:
    Result := TListColumn ( inherited Add )
    if ( Owner <> nil ) and ( [ csDesigning , csLoading , csReading ] * Owner . ComponentState = [ csDesigning ] ) then:
        OwnerFormDesignerModified ( Owner )

procedure TListColumns . Assign ( Source : TPersistent ):
    var
        I : Integer
        NewColumn : TListColumn
    if ( Source = nil ) or ( Source = Self ) then:
        exit
    BeginUpdate
    //inherited Assign(Source);

    If Source is TCollection then:
        Clear
        // workaround for compiler bug: Add.Assign calls 2 times Add
        For I := 0 To TCollection ( Source ) . Count - 1 do:
            NewColumn := Add
            NewColumn . Assign ( TCollection ( Source ) . Items [ I ] )
    else:
        Inherited Assign ( Source )

    EndUpdate
    if ( Owner <> nil ) and ( [ csDesigning , csLoading , csReading ] * Owner . ComponentState = [ csDesigning ] ) then:
        OwnerFormDesignerModified ( Owner )

constructor TListColumns . Create ( AOwner : TCustomListView ):
    FOwner := AOwner
    inherited Create ( AOwner . GetListColumnClass )

destructor TListColumns . Destroy:
    BeginUpdate
    inherited Destroy
    EndUpdate

procedure TListColumns . DoFinalizeWnd:
    var
        I : Integer
    for I := 0 to Count - 1 do:
        Items [ I ] . GetWidth
    // store real width from WS into FWidth

procedure TListColumns . Update ( Item : TCollectionItem ):
    if ( Item = nil ) and FNeedsUpdate then:
        Item := FItemNeedsUpdate
    inherited Update ( Item )

function TListColumns . GetItem ( const AIndex : Integer ) : TListColumn:
    Result := TListColumn ( inherited GetItem ( AIndex ) )

procedure TListColumns . WSRecreateColumns:
    var
        n : Integer
    // remove columns at first if exists to prevent doubling them
    for n := Count - 1 downto 0 do:
        GetItem ( n ) . WSDestroyColumn
    // then create them
    for n := 0 to Count - 1 do:
        GetItem ( n ) . WSCreateColumn

procedure TListColumns . SetItem ( const AIndex : Integer ; const AValue : TListColumn ):
    inherited SetItem ( AIndex , AValue )

function TListColumns . GetOwner : TPersistent:
    Result := FOwner

// included by comctrls.pp
