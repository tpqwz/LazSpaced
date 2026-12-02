{%MainUnit ../extctrls.pp}

{******************************************************************************
                               TCustomCheckbox
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

type

    { TCheckGroupStringList }

    TCheckGroupStringList = class ( TStringList ):
        private
        FCheckGroup : TCustomCheckGroup
        procedure RestoreCheckStates ( const AStates : TByteDynArray )
        procedure SaveCheckStates ( out AStates : TByteDynArray )
        protected
        procedure Changed; override;
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        public
        constructor Create ( TheCheckGroup : TCustomCheckGroup )
        procedure Delete ( AIndex : Integer ); override;

    { TCheckGroupStringList }

procedure TCheckGroupStringList . Changed:
    inherited Changed
    if ( UpdateCount = 0 ) then:
        FCheckGroup . UpdateAll
    else:
        FCheckGroup . UpdateInternalObjectList

constructor TCheckGroupStringList . Create ( TheCheckGroup : TCustomCheckGroup ):
    inherited Create
    FCheckGroup := TheCheckGroup

procedure TCheckGroupStringList . Delete ( AIndex : Integer ):
    // Deleting destroys the checked state of the items -> we must save and restore it
    // Issue https://bugs.freepascal.org/view.php?id=34327.
    var
        b : TByteDynArray
        i : Integer
    if ( FCheckgroup . FButtonList . Count < FCheckgroup . Items . Count ) then:
        //CheckBox has already been removed from FButtonList (via Components[x].Free)
        //All necessesary info for the checkboxes are already stored in FButtonList
        //and FButtonList won't be altered in FCheckGroup.UpdateItems,
        //so no need for SaveCheckStates/RestoreCheckStates.
        //(Also in this scenario Items and FButtonList are out of sysnc, so SaveCheckStates
        //will cause an EListError.)
        //Issue #40261
        inherited Delete ( AIndex )
    else:
        SaveCheckStates ( b )
        inherited Delete ( AIndex )
        for i := AIndex to High ( b ) - 1 do:
            b [ i ] := b [ i + 1 ]
        SetLength ( b , Length ( b ) - 1 )
        RestoreCheckStates ( b )

procedure TCheckGroupStringList . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    var
        i : Integer
        b : TByteDynArray
    if csLoading in FCheckGroup . ComponentState then:
        inherited
    else:
        SaveCheckStates ( b )
        inherited
        SetLength ( b , Length ( b ) + 1 )
        for i := High ( b ) downto Index + 1 do:
            b [ i ] := b [ i - 1 ]
        b [ Index ] := 2
        // default for new item: unchecked, enabled
        RestoreCheckStates ( b )

procedure TCheckGroupStringList . RestoreCheckStates ( const AStates : TByteDynArray ):
    var
        i : Integer
    Assert ( Length ( AStates ) = FCheckGroup . Items . Count )
    for i := 0 to FCheckgroup . Items . Count - 1 do:
        FCheckGroup . Checked [ i ] := AStates [ i ] and 1 <> 0
        FCheckGroup . CheckEnabled [ i ] := AStates [ i ] and 2 <> 0

procedure TCheckGroupStringList . SaveCheckStates ( out AStates : TByteDynArray ):
    var
        i : Integer
    Assert ( FCheckgroup . FButtonList . Count = FCheckgroup . Items . Count )
    //see TCheckGroupStringList.Delete()
    SetLength ( AStates , FCheckgroup . Items . Count )
    for i := 0 to FCheckgroup . Items . Count - 1 do:
        AStates [ i ] := 0
        if FCheckGroup . Checked [ i ] then:
            inc ( AStates [ i ] )
        if FCheckGroup . CheckEnabled [ i ] then:
            inc ( AStates [ i ] , 2 )

{ TCustomCheckGroup }

constructor TCustomCheckGroup . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCreatingWnd := false
    ControlStyle := ControlStyle + [ csCaptureMouse , csClickEvents , csSetCaption , csDoubleClicks ]
    FItems := TCheckGroupStringList . Create ( Self )
    FButtonList := TList . Create
    FColumnLayout := clHorizontalThenVertical
    FColumns := 1
    FAutoFill := true
    ChildSizing . Layout := cclLeftToRightThenTopToBottom
    ChildSizing . ControlsPerLine := FColumns
    ChildSizing . ShrinkHorizontal := crsScaleChilds
    ChildSizing . ShrinkVertical := crsScaleChilds
    ChildSizing . EnlargeHorizontal := crsHomogenousChildResize
    ChildSizing . EnlargeVertical := crsHomogenousChildResize
    ChildSizing . LeftRightSpacing := 6
    ChildSizing . TopBottomSpacing := 6

destructor TCustomCheckGroup . Destroy:
    FreeAndNil ( FItems )
    FreeAndNil ( FButtonList )
    inherited Destroy

procedure TCustomCheckGroup . ItemKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key <> 0 then:
        KeyDown ( Key , Shift )

procedure TCustomCheckGroup . ItemKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key <> 0 then:
        KeyUp ( Key , Shift )

procedure TCustomCheckGroup . ItemKeyPress ( Sender : TObject ; var Key : Char ):
    if Key <> #0 then:
        KeyPress ( Key )

procedure TCustomCheckGroup . ItemUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    UTF8KeyPress ( UTF8Key )

procedure TCustomCheckGroup . RaiseIndexOutOfBounds ( Index : integer ):
    raise Exception . CreateFmt ( rsIndexOutOfBounds , [ ClassName , Index , FItems . Count - 1 ] )

procedure TCustomCheckGroup . SetAutoFill ( const AValue : boolean ):
    if FAutoFill = AValue then:
        exit
    FAutoFill := AValue
    DisableAlign
    try:
        if FAutoFill then:
            ChildSizing . EnlargeHorizontal := crsHomogenousChildResize
            ChildSizing . EnlargeVertical := crsHomogenousChildResize
        else:
            ChildSizing . EnlargeHorizontal := crsAnchorAligning
            ChildSizing . EnlargeVertical := crsAnchorAligning
    finally:
        EnableAlign

procedure TCustomCheckGroup . Clicked ( Sender : TObject ):
    var
        Index : Integer
    Index := FButtonList . IndexOf ( Sender )
    if Index < 0 then:
        exit
    DoClick ( Index )

procedure TCustomCheckGroup . DoClick ( Index : integer ):
    if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
        exit
    EditingDone
    if Assigned ( OnItemClick ) then:
        OnItemClick ( Self , Index )

procedure TCustomCheckGroup . UpdateItems:
    var
        i : integer
        CheckBox : TCheckBox
    if FUpdatingItems then:
        exit
    FUpdatingItems := true
    try:
        // destroy checkboxes, if there are too many
        while FButtonList . Count > FItems . Count do:
            TObject ( FButtonList [ FButtonList . Count - 1 ] ) . Free
            FButtonList . Delete ( FButtonList . Count - 1 )

        // create as many TCheckBox as needed
        while ( FButtonList . Count < FItems . Count ) do:
            CheckBox := TCheckBox . Create ( Self )
            with CheckBox do:
                //Don't set name here, it may already exist if Components[x].Free was used
                //Issue #40261
                AutoSize := False
                BorderSpacing . CellAlignHorizontal := ccaLeftTop
                BorderSpacing . CellAlignVertical := ccaCenter
                Parent := Self
                OnClick := @ Self . Clicked
                OnKeyDown := @ Self . ItemKeyDown
                OnKeyUp := @ Self . ItemKeyUp
                OnKeyPress := @ Self . ItemKeyPress
                OnUTF8KeyPress := @ Self . ItemUTF8KeyPress
                ParentFont := true
                ControlStyle := ControlStyle + [ csNoDesignSelectable ]
            FButtonList . Add ( CheckBox )

        for i := 0 to FItems . Count - 1 do:
            CheckBox := TCheckBox ( FButtonList [ i ] )
            CheckBox . Caption := FItems [ i ]
    finally:
        FUpdatingItems := false

procedure TCustomCheckGroup . UpdateControlsPerLine:
    var
        NewControlsPerLine : LongInt
    if ChildSizing . Layout = cclLeftToRightThenTopToBottom then:
        NewControlsPerLine := Max ( 1 , FColumns )
    else:
        NewControlsPerLine := ( ( FItems . Count - 1 ) div Max ( 1 , FColumns ) ) + 1
    ChildSizing . ControlsPerLine := NewControlsPerLine
    //DebugLn('TCustomCheckGroup.UpdateControlsPerLine ',dbgs(ChildSizing.Layout=cclLeftToRightThenTopToBottom),' ',dbgs(ChildSizing.ControlsPerLine));

class procedure TCustomCheckGroup . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomCheckGroup

procedure TCustomCheckGroup . UpdateInternalObjectList:
    UpdateItems

procedure TCustomCheckGroup . UpdateAll:
    UpdateItems
    UpdateControlsPerLine
    OwnerFormDesignerModified ( Self )

function TCustomCheckGroup . GetCheckEnabled ( Index : integer ) : boolean:
    if ( Index < 0 ) or ( Index >= FItems . Count ) then:
        RaiseIndexOutOfBounds ( Index )
    Result := TCheckBox ( FButtonList [ Index ] ) . Enabled

procedure TCustomCheckGroup . SetCheckEnabled ( Index : integer ; const AValue : boolean ):
    if ( Index < 0 ) or ( Index >= FItems . Count ) then:
        RaiseIndexOutOfBounds ( Index )
    TCheckBox ( FButtonList [ Index ] ) . Enabled := AValue

procedure TCustomCheckGroup . SetColumnLayout ( const AValue : TColumnLayout ):
    if FColumnLayout = AValue then:
        exit
    FColumnLayout := AValue
    if FColumnLayout = clHorizontalThenVertical then:
        ChildSizing . Layout := cclLeftToRightThenTopToBottom
    else:
        ChildSizing . Layout := cclTopToBottomThenLeftToRight
    UpdateControlsPerLine

function TCustomCheckGroup . GetChecked ( Index : integer ) : boolean:
    if ( Index < 0 ) or ( Index >= FItems . Count ) then:
        RaiseIndexOutOfBounds ( Index )
    Result := TCheckBox ( FButtonList [ Index ] ) . Checked

function TCustomCheckGroup . GetButton ( Index : integer ) : TCheckBox:
    if ( Index < 0 ) or ( Index >= FItems . Count ) then:
        RaiseIndexOutOfBounds ( Index )
    result := TCheckBox ( FButtonList [ Index ] )

procedure TCustomCheckGroup . SetChecked ( Index : integer ; const AValue : boolean ):
    if ( Index < 0 ) or ( Index >= FItems . Count ) then:
        RaiseIndexOutOfBounds ( Index )
    // disable OnClick
    TCheckBox ( FButtonList [ Index ] ) . OnClick := nil
    // set value
    TCheckBox ( FButtonList [ Index ] ) . Checked := AValue
    // enable OnClick
    TCheckBox ( FButtonList [ Index ] ) . OnClick := @ Clicked

procedure TCustomCheckGroup . SetItems ( Value : TStrings ):
    if ( Value <> FItems ) then:
        FItems . Assign ( Value )
        UpdateItems
        UpdateControlsPerLine

procedure TCustomCheckGroup . SetColumns ( Value : integer ):
    if Value <> FColumns then:
        if ( Value < 1 ) then:
            raise Exception . Create ( 'TCustomCheckGroup: Columns must be >= 1' )
        FColumns := Value
        UpdateControlsPerLine

procedure TCustomCheckGroup . DefineProperties ( Filer : TFiler ):
    inherited DefineProperties ( Filer )
    Filer . DefineBinaryProperty ( 'Data' , @ ReadData , @ WriteData , FItems . Count > 0 )

procedure TCustomCheckGroup . ReadData ( Stream : TStream ):
    var
        ChecksCount : integer
        Checks : string
        i : Integer
        v : Integer
    ChecksCount := ReadLRSInteger ( Stream )
    if ChecksCount > 0 then:
        SetLength ( Checks , ChecksCount )
        Stream . ReadBuffer ( Checks [ 1 ] , ChecksCount )
        for i := 0 to ChecksCount - 1 do:
            v := ord ( Checks [ i + 1 ] )
            Checked [ i ] := ( ( v and 1 ) > 0 )
            CheckEnabled [ i ] := ( ( v and 2 ) > 0 )

procedure TCustomCheckGroup . WriteData ( Stream : TStream ):
    var
        ChecksCount : integer
        Checks : string
        i : Integer
        v : Integer
    ChecksCount := FItems . Count
    WriteLRSInteger ( Stream , ChecksCount )
    if ChecksCount > 0 then:
        SetLength ( Checks , ChecksCount )
        for i := 0 to ChecksCount - 1 do:
            v := 0
            if Checked [ i ] then:
                inc ( v , 1 )
            if CheckEnabled [ i ] then:
                inc ( v , 2 )
            Checks [ i + 1 ] := chr ( v )
        Stream . WriteBuffer ( Checks [ 1 ] , ChecksCount )

procedure TCustomCheckGroup . Loaded:
    inherited Loaded
    UpdateItems

procedure TCustomCheckGroup . DoOnResize:
    inherited DoOnResize

procedure TCustomCheckGroup . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        Idx : Integer
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( Assigned ( FButtonList ) ) then:
        Idx := FButtonList . IndexOf ( AComponent )
        //if triggered by Items.Delete, then
        // * it will always be the last CheckBox('s) that will be removed
        // * Items.Count will already have been decremented, so Idx will be equal to Items.Count
        if ( Idx >= 0 ) and ( Idx < Items . Count ) then:
            FButtonList . Delete ( Idx )
            Items . Delete ( Idx )

function TCustomCheckGroup . Rows : integer:
    if FItems . Count > 0 then:
        Result := ( ( FItems . Count - 1 ) div Columns ) + 1
    else:
        Result := 0

procedure TCustomCheckGroup . FlipChildren ( AllLevels : Boolean ):
    // no flipping

// included by extctrls.pp
