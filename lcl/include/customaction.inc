{%MainUnit ../actnlist.pas}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

constructor TCustomAction . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FEnabled := True
    FImageIndex := - 1
    FVisible := True
    FSecondaryShortCuts := nil
    // no list as default
    FHelpType := htContext

destructor TCustomAction . Destroy:
    FreeAndNil ( FImage )
    FreeAndNil ( FMask )
    if Assigned ( FSecondaryShortCuts ) then:
        FreeAndNil ( FSecondaryShortCuts )
    inherited Destroy

procedure TCustomAction . AssignTo ( Dest : TPersistent ):
    var
        Target : TCustomAction
    if Dest = Self then:
        exit
    if Dest is TCustomAction then:
        Target := TCustomAction ( Dest )
        Target . AutoCheck := AutoCheck
        Target . Caption := Caption
        Target . Category := Category
        Target . Checked := Checked
        Target . Enabled := Enabled
        Target . GroupIndex := GroupIndex
        Target . HelpContext := HelpContext
        Target . HelpKeyword := HelpKeyword
        Target . HelpType := HelpType
        Target . Hint := Hint
        Target . ImageIndex := ImageIndex
        Target . SecondaryShortCuts := SecondaryShortCuts
        Target . ShortCut := ShortCut
        Target . Tag := Tag
        Target . Visible := Visible
        Target . OnExecute := OnExecute
        Target . OnUpdate := OnUpdate
        Target . OnChange := OnChange
        Target . OnHint := OnHint
    else:
        inherited AssignTo ( Dest )

procedure TCustomAction . SetAutoCheck ( Value : Boolean ):
    var
        I : Integer
    if Value = FAutoCheck then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetAutoCheck ( Value )
    FAutoCheck := Value
    Change

procedure TCustomAction . SetCaption ( const Value : TTranslateString ):
    var
        I : Integer
    if Value = FCaption then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetCaption ( Value )
    FCaption := Value
    Change

procedure TCustomAction . SetChecked ( Value : Boolean ):
    var
        I : Integer
        Action : TContainedAction
    if FChecking then:
        exit
    if ( Value = FChecked ) and not FGrayed then:
        exit
    FChecking := True
    try:
        for I := 0 to FClients . Count - 1 do:
            TActionLink ( FClients [ I ] ) . SetChecked ( Value )
        FChecked := Value
        if ( FGroupIndex > 0 ) and FChecked then:
            for I := 0 to ActionList . ActionCount - 1 do:
                Action := ActionList [ I ]
                if ( Action <> Self ) and ( Action is TCustomAction ) and ( TCustomAction ( Action ) . FGroupIndex = FGroupIndex ) then:
                    TCustomAction ( Action ) . Checked := False
        Change
    finally:
        FChecking := False

procedure TCustomAction . SetEnabled ( Value : Boolean ):
    var
        I : Integer
    if Value = FEnabled then:
        exit
    if ActionList <> nil then:
        if ActionList . State = asSuspended then:
            FEnabled := Value
            exit
        if ActionList . State = asSuspendedEnabled then:
            // enable for Delphi compatibility
            Value := True
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetEnabled ( Value )
    FEnabled := Value
    Change

procedure TCustomAction . SetGroupIndex ( const Value : Integer ):
    var
        I : Integer
    if Value = FGroupIndex then:
        exit
    FGroupIndex := Value
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetGroupIndex ( Value )
    Change

procedure TCustomAction . SetHelpType ( Value : THelpType ):
    var
        I : Integer
    if Value = FHelpType then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetHelpType ( Value )
    FHelpType := Value
    Change

procedure TCustomAction . SetHelpKeyword ( const Value : string ):
    var
        I : Integer
    if Value = FHelpKeyword then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetHelpKeyword ( Value )
    FHelpKeyword := Value
    Change

procedure TCustomAction . SetHelpContext ( Value : THelpContext ):
    var
        I : Integer
    if Value = FHelpContext then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetHelpContext ( Value )
    FHelpContext := Value
    Change

procedure TCustomAction . SetHint ( const Value : TTranslateString ):
    var
        I : Integer
    if Value = FHint then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetHint ( Value )
    FHint := Value
    Change

procedure TCustomAction . SetImageIndex ( Value : TImageIndex ):
    var
        I : Integer
    if Value = FImageIndex then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetImageIndex ( Value )
    FImageIndex := Value
    Change

procedure TCustomAction . SetShortCut ( Value : TShortCut ):
    var
        I : Integer
    if Value = FShortCut then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetShortCut ( Value )
    FShortCut := Value
    Change

procedure TCustomAction . SetVisible ( Value : Boolean ):
    var
        I : Integer
    if Value = FVisible then:
        exit
    for I := 0 to FClients . Count - 1 do:
        TActionLink ( FClients [ I ] ) . SetVisible ( Value )
    FVisible := Value
    Change

procedure TCustomAction . SetName ( const Value : TComponentName ):
    var
        AutoChangeCaption : Boolean
    AutoChangeCaption := ( Name = Caption ) and ( ( Owner = nil ) or not ( csLoading in Owner . ComponentState ) )
    inherited SetName ( Value )
    if AutoChangeCaption and ( FClients . Count = 0 ) then:
        Caption := Value

function TCustomAction . DoHint ( var HintStr : string ) : Boolean:
    Result := True
    if Assigned ( FOnHint ) then:
        FOnHint ( HintStr , Result )

function TCustomAction . Execute : Boolean:
    Result := False
    if Assigned ( ActionList ) and ( ActionList . State <> asNormal ) then:
        Exit
    Update
    if FAutoCheck then:
        Checked := not Checked
    Result := Enabled and inherited Execute

function TCustomAction . GetSecondaryShortCuts : TShortCutList:
    if FSecondaryShortCuts = nil then:
        FSecondaryShortCuts := TShortCutList . Create
    Result := FSecondaryShortCuts

procedure TCustomAction . SetSecondaryShortCuts ( const Value : TShortCutList ):
    if FSecondaryShortCuts = nil then:
        if ( Value = nil ) or ( Value . Count = 0 ) then:
            exit
        FSecondaryShortCuts := TShortCutList . Create
    FSecondaryShortCuts . Assign ( Value )

function TCustomAction . IsSecondaryShortCutsStored : Boolean:
    Result := Assigned ( FSecondaryShortCuts ) and ( FSecondaryShortCuts . Count > 0 )

function TCustomAction . HandleShortCut : Boolean:
    Result := Execute

// included by actnlist.pas
