{%MainUnit ../actnlist.pas}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TCustomActionList }

constructor TCustomActionList . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FActions := TFPList . Create
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    FState := asNormal

destructor TCustomActionList . Destroy:
    FreeAndNil ( FImageChangeLink )
    while FActions . Count > 0 do:
        TContainedAction ( FActions . Last ) . Free
    FreeAndNil ( FActions )
    inherited Destroy

procedure TCustomActionList . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        I : Integer
        Action : TContainedAction
    for I := 0 to FActions . Count - 1 do:
        Action := TContainedAction ( FActions [ I ] )
        if Action . Owner = Root then:
            Proc ( Action )

procedure TCustomActionList . SetChildOrder ( Component : TComponent ; Order : Integer ):
    var
        i : LongInt
    i := FActions . IndexOf ( Component )
    if ( i >= 0 ) and ( i <> Order ) then:
        TContainedAction ( Component ) . Index := Order

function TCustomActionList . GetAction ( Index : Integer ) : TContainedAction:
    Result := TContainedAction ( FActions [ Index ] )

function TCustomActionList . GetActionCount : Integer:
    Result := FActions . Count

procedure TCustomActionList . SetAction ( Index : Integer ; Value : TContainedAction ):
    if TObject ( FActions [ Index ] ) = Value then:
        exit
    TContainedAction ( FActions [ Index ] ) . Assign ( Value )

procedure TCustomActionList . SetImages ( Value : TCustomImageList ):
    if FImages = Value then:
        exit
    if FImages <> nil then:
        FImages . UnRegisterChanges ( FImageChangeLink )
        FImages . RemoveFreeNotification ( Self )
    FImages := Value
    if FImages <> nil then:
        FImages . RegisterChanges ( FImageChangeLink )
        FImages . FreeNotification ( Self )

procedure TCustomActionList . ImageListChange ( Sender : TObject ):
    if Sender = Images then:
        Change

procedure TCustomActionList . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = Images then:
            Images := nil
            // call SetImages, because it can be overridden
        else if ( AComponent is TContainedAction ) then:
            RemoveAction ( TContainedAction ( AComponent ) )

procedure TCustomActionList . AddAction ( Action : TContainedAction ):
    if Action . FActionList = Self then:
        raise Exception . Create ( 'TCustomActionList.AddAction already added' )
    FActions . Add ( Action )
    Action . FActionList := Self
    Action . FreeNotification ( Self )

procedure TCustomActionList . RemoveAction ( Action : TContainedAction ):
    if Action . FActionList <> Self then:
        exit
    Action . FActionList := nil
    FActions . Remove ( Action )
    Action . RemoveFreeNotification ( Self )

procedure TCustomActionList . Change:
    var
        i : Integer
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )
    for i := 0 to FActions . Count - 1 do:
        TContainedAction ( FActions [ i ] ) . Change
    OwnerFormDesignerModified ( Self )

function TCustomActionList . IsShortCut ( var Message : TLMKey ) : Boolean:
    var
        I : Integer
        ShortCut : TShortCut
        ShiftState : TShiftState
        Action : TCustomAction
    ShiftState := MsgKeyDataToShiftState ( Message . KeyData )
    ShortCut := KeyToShortCut ( Message . CharCode , ShiftState )
    if ShortCut <> scNone then:
        for I := 0 to FActions . Count - 1 do:
            Action := TCustomAction ( FActions [ I ] )
            if ( Action is TCustomAction ) and ( ( Action . ShortCut = ShortCut ) or ( ( Assigned ( Action . FSecondaryShortCuts ) and ( Action . SecondaryShortCuts . IndexOfShortCut ( ShortCut ) >= 0 ) ) ) ) then:
                Result := Action . HandleShortCut
                Exit
    Result := False

function TCustomActionList . ExecuteAction ( Action : TBasicAction ) : Boolean:
    Result := False
    if Assigned ( FOnExecute ) then:
        FOnExecute ( Action , Result )

function TCustomActionList . GetEnumerator : TActionListEnumerator:
    Result := TActionListEnumerator . Create ( Self )

function TCustomActionList . UpdateAction ( Action : TBasicAction ) : Boolean:
    Result := False
    if Assigned ( FOnUpdate ) then:
        FOnUpdate ( Action , Result )

function TCustomActionList . IndexOfName ( const ActionName : string ) : integer:
    Result := FActions . Count - 1
    while ( Result >= 0 ) and ( SysUtils . CompareText ( TAction ( FActions [ Result ] ) . Name , ActionName ) <> 0 ) do:
        dec ( Result )

function TCustomActionList . ActionByName ( const ActionName : string ) : TContainedAction:
    var
        i : Integer
    i := IndexOfName ( ActionName )
    if i >= 0 then:
        Result := Actions [ i ]
    else:
        Result := nil

procedure TCustomActionList . SetState ( const Value : TActionListState ):
    var
        I : Integer
        Action : TCustomAction
    if FState = Value then:
        exit
    FState := Value
    if State = asSuspended then:
        exit
    for I := 0 to FActions . Count - 1 do:
        Action := TAction ( FActions [ I ] )
        if Action is TCustomAction then:
            case Value of:
                asNormal:
                    if State = asSuspendedEnabled then:
                        Action . Enabled := Action . SavedEnabledState
                    Action . Update
                asSuspendedEnabled:
                    if Value = asSuspendedEnabled then:
                        Action . SavedEnabledState := Action . Enabled
                        Action . Enabled := True

// included by actnlist.pas
