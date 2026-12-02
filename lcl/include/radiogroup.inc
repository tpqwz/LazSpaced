{%MainUnit ../extctrls.pas}
{******************************************************************************
                                TCustomRadioGroup
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Delphi compatibility:

   - the interface is almost like in delphi 5
}

type

    { TRadioGroupStringList }

    TRadioGroupStringList = class ( TStringList ):
        private
        FRadioGroup : TCustomRadioGroup
        protected
        procedure Changed; override;
        public
        constructor Create ( TheRadioGroup : TCustomRadioGroup )
        procedure Assign ( Source : TPersistent ); override;

    { TRadioGroupStringList }

procedure TRadioGroupStringList . Changed:
    inherited Changed
    if ( UpdateCount = 0 ) then:
        FRadioGroup . UpdateAll
    else:
        FRadioGroup . UpdateInternalObjectList
    FRadioGroup . FLastClickedItemIndex := FRadioGroup . FItemIndex

constructor TRadioGroupStringList . Create ( TheRadioGroup : TCustomRadioGroup ):
    inherited Create
    FRadioGroup := TheRadioGroup

procedure TRadioGroupStringList . Assign ( Source : TPersistent ):
    var
        SavedIndex : Integer
    SavedIndex := FRadioGroup . ItemIndex
    inherited Assign ( Source )
    if SavedIndex < Count then:
        FRadioGroup . ItemIndex := SavedIndex

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.Create
  Params:  TheOwner: the owner of the class
  Returns: Nothing

  Constructor for the radiogroup
 ------------------------------------------------------------------------------}
constructor TCustomRadioGroup . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle + [ csCaptureMouse , csClickEvents , csSetCaption , csDoubleClicks ]
    FItems := TRadioGroupStringList . Create ( Self )
    FAutoFill := true
    FItemIndex := - 1
    FLastClickedItemIndex := - 1
    FButtonList := TFPList . Create
    FColumns := 1
    FColumnLayout := clHorizontalThenVertical
    ChildSizing . Layout := cclLeftToRightThenTopToBottom
    ChildSizing . ControlsPerLine := FColumns
    ChildSizing . ShrinkHorizontal := crsScaleChilds
    ChildSizing . ShrinkVertical := crsScaleChilds
    ChildSizing . EnlargeHorizontal := crsHomogenousChildResize
    ChildSizing . EnlargeVertical := crsHomogenousChildResize
    ChildSizing . LeftRightSpacing := 6
    ChildSizing . TopBottomSpacing := 0

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.Destroy
  Params:  none
  Returns: Nothing

  Destructor for the radiogroup
 ------------------------------------------------------------------------------}
destructor TCustomRadioGroup . Destroy:
    FreeAndNil ( FItems )
    FreeAndNil ( FButtonList )
    FreeAndNil ( FHiddenButton )
    inherited Destroy

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.InitializeWnd
  Params:  none
  Returns: Nothing

  Create the visual component of the Radiogroup.
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . InitializeWnd:

    procedure RealizeItemIndex:
        var
            i : Integer
        if ( FItemIndex >= 0 ) and ( FItemIndex < FButtonList . Count ) then:
            TRadioButton ( FButtonList [ FItemIndex ] ) . Checked := true
        else if FHiddenButton <> nil then:
            FHiddenButton . Checked := true
        for i := 0 to FItems . Count - 1 do:
            TRadioButton ( FButtonList [ i ] ) . Checked := fItemIndex = i

    if FCreatingWnd then:
        RaiseGDBException ( 'TCustomRadioGroup.InitializeWnd' )
    FCreatingWnd := true
    //DebugLn(['[TCustomRadioGroup.InitializeWnd] A ',DbgSName(Self),' FItems.Count=',FItems.Count,' HandleAllocated=',HandleAllocated,' ItemIndex=',ItemIndex]);
    UpdateItems
    inherited InitializeWnd
    RealizeItemIndex
    //debugln(['TCustomRadioGroup.InitializeWnd END']);
    FCreatingWnd := false

function TCustomRadioGroup . Rows : integer:
    if FItems . Count > 0 then:
        Result := ( ( FItems . Count - 1 ) div Columns ) + 1
    else:
        Result := 0

procedure TCustomRadioGroup . ItemEnter ( Sender : TObject ):
    if Assigned ( FOnItemEnter ) then:
        FOnItemEnter ( Sender )

procedure TCustomRadioGroup . ItemExit ( Sender : TObject ):
    if Assigned ( FOnItemExit ) then:
        FOnItemExit ( Sender )

procedure TCustomRadioGroup . ItemResize ( Sender : TObject ):

procedure TCustomRadioGroup . UpdateItems:
    var
        i : integer
        ARadioButton : TRadioButton
    if FUpdatingItems then:
        exit
    FUpdatingItems := true
    try:
        // destroy radiobuttons, if there are too many
        while FButtonList . Count > FItems . Count do:
            TRadioButton ( FButtonList [ FButtonList . Count - 1 ] ) . Free
            FButtonList . Delete ( FButtonList . Count - 1 )

        // create as many TRadioButton as needed
        while ( FButtonList . Count < FItems . Count ) do:
            ARadioButton := TRadioButton . Create ( Self )
            with ARadioButton do:
                //Don't set Name here, it may already exist if Components[x].Free was used. Issue #40261
                OnClick := @ Self . Clicked
                OnChange := @ Self . Changed
                OnEnter := @ Self . ItemEnter
                OnExit := @ Self . ItemExit
                OnKeyDown := @ Self . ItemKeyDown
                OnKeyUp := @ Self . ItemKeyUp
                OnKeyPress := @ Self . ItemKeyPress
                OnUTF8KeyPress := @ Self . ItemUTF8KeyPress
                OnResize := @ Self . ItemResize
                ParentFont := True
                BorderSpacing . CellAlignHorizontal := ccaLeftTop
                BorderSpacing . CellAlignVertical := ccaCenter
                ControlStyle := ControlStyle + [ csNoDesignSelectable ]
            FButtonList . Add ( ARadioButton )
        if FHiddenButton = nil then:
            FHiddenButton := TRadioButton . Create ( nil )
            with FHiddenButton do:
                Name := 'HiddenRadioButton'
                Visible := False
                ControlStyle := ControlStyle + [ csNoDesignSelectable , csNoDesignVisible ]

        if ( FItemIndex >= FItems . Count ) and not ( csLoading in ComponentState ) then:
            FItemIndex := FItems . Count - 1

        if FItems . Count > 0 then:
            // to reduce overhead do it in several steps

            // assign Caption and then Parent
            for i := 0 to FItems . Count - 1 do:
                ARadioButton := TRadioButton ( FButtonList [ i ] )
                ARadioButton . Caption := FItems [ i ]
                ARadioButton . Parent := Self
            FHiddenButton . Parent := Self

            // the checked and unchecked states can be applied only after all other
            for i := 0 to FItems . Count - 1 do:
                ARadioButton := TRadioButton ( FButtonList [ i ] )
                ARadioButton . Checked := ( i = FItemIndex )

            //FHiddenButton must remain the last item in Controls[], so that Controls[] is in sync with Items[]
            Self . RemoveControl ( FHiddenButton )
            Self . InsertControl ( FHiddenButton )
            if HandleAllocated then:
                FHiddenButton . HandleNeeded
            FHiddenButton . Checked := FItemIndex < 0
            UpdateTabStops
    finally:
        FUpdatingItems := false

procedure TCustomRadioGroup . UpdateControlsPerLine:
    var
        NewControlsPerLine : LongInt
    if ChildSizing . Layout = cclLeftToRightThenTopToBottom then:
        NewControlsPerLine := Max ( 1 , FColumns )
    else:
        NewControlsPerLine := Max ( 1 , Rows )
    ChildSizing . ControlsPerLine := NewControlsPerLine
    //DebugLn('TCustomRadioGroup.UpdateControlsPerLine ',dbgs(ChildSizing.ControlsPerLine),' ',dbgs(NewControlsPerLine),' FColumns=',dbgs(FColumns),' FItems.Count=',dbgs(FItems.Count),' ',dbgs(ChildSizing.Layout=cclLeftToRightThenTopToBottom));

procedure TCustomRadioGroup . ItemKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):

    procedure MoveSelection ( HorzDiff , VertDiff : integer ):
        var
            Count : integer
            StepSize : integer
            BlockSize : integer
            NewIndex : integer
            WrapOffset : integer
            Butt : TRadioButton
        Count := FButtonList . Count
        if FColumnLayout = clHorizontalThenVertical then:
            //add a row for ease wrapping
            BlockSize := Columns * ( Rows + 1 )
            StepSize := HorzDiff + VertDiff * Columns
            WrapOffSet := VertDiff
        else:
            //add a column for ease wrapping
            BlockSize := ( Columns + 1 ) * Rows
            StepSize := HorzDiff * Rows + VertDiff
            WrapOffSet := HorzDiff
        NewIndex := ItemIndex
        repeat:
            Inc ( NewIndex , StepSize )
            if ( NewIndex >= Count ) or ( NewIndex < 0 ) then:
                NewIndex := ( NewIndex + WrapOffSet + BlockSize ) mod BlockSize
                // Keep moving in the same direction until in valid range
                while NewIndex >= Count do:
                    NewIndex := ( NewIndex + StepSize ) mod BlockSize
            Butt := TRadioButton ( FButtonList [ NewIndex ] )
        until ( NewIndex = ItemIndex ) or ( Butt . Visible and Butt . Enabled )
        ItemIndex := NewIndex
        if Butt . CanSetFocus then:
            // ItemIndex = NewIndex, Butt is still valid.
            Butt . SetFocus
        Key := 0

    if Shift = [ ] then:
        case Key of:
            VK_LEFT:
                MoveSelection ( - 1 , 0 )
            VK_RIGHT:
                MoveSelection ( 1 , 0 )
            VK_UP:
                MoveSelection ( 0 , - 1 )
            VK_DOWN:
                MoveSelection ( 0 , 1 )
    if Key <> 0 then:
        KeyDown ( Key , Shift )

procedure TCustomRadioGroup . ItemKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key <> 0 then:
        KeyUp ( Key , Shift )

procedure TCustomRadioGroup . ItemKeyPress ( Sender : TObject ; var Key : Char ):
    if Key <> #0 then:
        KeyPress ( Key )

procedure TCustomRadioGroup . ItemUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    UTF8KeyPress ( UTF8Key )

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.SetColumns
  Params:  value - no of columns of the radiogroup
  Returns: Nothing

  Set the FColumns property which determines the number of columns in
  which the radiobuttons should be arranged.
  Range: 1 .. ???
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . SetColumns ( Value : integer ):
    if Value <> FColumns then:
        if ( Value < 1 ) then:
            raise Exception . Create ( 'TCustomRadioGroup: Columns must be >= 1' )
        FColumns := Value
        UpdateControlsPerLine

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.SetItems
  Params:  value - Stringlist containing items to be displayed as radiobuttons
  Returns: Nothing

  Assign items from a stringlist.
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . SetItems ( Value : TStrings ):
    if ( Value <> FItems ) then:
        FItems . Assign ( Value )
        UpdateItems
        UpdateControlsPerLine

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.SetItemIndex
  Params:  value - index of RadioButton to be selected
  Returns: Nothing

  Select one of the radiobuttons
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . SetItemIndex ( Value : integer ):
    var
        OldItemIndex : LongInt
        OldIgnoreClicks : Boolean
    //DebugLn('TCustomRadioGroup.SetItemIndex ',dbgsName(Self),' Old=',dbgs(FItemIndex),' New=',dbgs(Value));
    if Value = FItemIndex then:
        exit
    // needed later if handle isn't allocated
    OldItemIndex := FItemIndex
    if FReading then:
        FItemIndex := Value
    else:
        // -1 allowed
        if ( Value < - 1 ) or ( Value >= FItems . Count ) then:
            raise Exception . CreateFmt ( rsIndexOutOfBoundsMinusOne , [ ClassName , Value , FItems . Count - 1 ] )

        if ( HandleAllocated ) then:
            // the radiobuttons are grouped by the widget interface
            // and some does not allow to uncheck all buttons in a group
            // Therefore there is a hidden button
            FItemIndex := Value
            OldIgnoreClicks := FIgnoreClicks
            FIgnoreClicks := true
            try:
                if FItemIndex >= 0 then:
                    TRadioButton ( FButtonList [ FItemIndex ] ) . Checked := true
                else:
                    FHiddenButton . Checked := true
                // uncheck old radiobutton
                if OldItemIndex >= 0 then:
                    if OldItemIndex < FButtonList . Count then:
                        TRadioButton ( FButtonList [ OldItemIndex ] ) . Checked := false
                else:
                    FHiddenButton . Checked := false
            finally:
                FIgnoreClicks := OldIgnoreClicks
            // this has automatically unset the old button. But they do not recognize
            // it. Update the states.
            CheckItemIndexChanged
            UpdateTabStops

            OwnerFormDesignerModified ( Self )
        else:
            FItemIndex := Value
            // maybe handle was recreated. issue #26714
            FLastClickedItemIndex := - 1

            // trigger event to be delphi compat, even if handle isn't allocated.
            // issue #15989
            if ( Value <> OldItemIndex ) and not FCreatingWnd then:
                if Assigned ( FOnClick ) then:
                    FOnClick ( Self )
                if Assigned ( FOnSelectionChanged ) then:
                    FOnSelectionChanged ( Self )
                FLastClickedItemIndex := FItemIndex
    //DebugLn('TCustomRadioGroup.SetItemIndex ',dbgsName(Self),' END Old=',dbgs(FItemIndex),' New=',dbgs(Value));

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.GetItemIndex
  Params:  value - index of RadioButton to be selected
  Returns: Nothing

  Retrieve the index of the radiobutton currently selected.
 ------------------------------------------------------------------------------}
function TCustomRadioGroup . GetItemIndex : integer:
    //debugln('TCustomRadioGroup.GetItemIndex ',dbgsName(Self),' FItemIndex=',dbgs(FItemIndex));
    Result := FItemIndex

procedure TCustomRadioGroup . CheckItemIndexChanged:
    if FCreatingWnd or FUpdatingItems then:
        exit
    if [ csLoading , csDestroying ] * ComponentState <> [ ] then:
        exit
    UpdateRadioButtonStates
    if [ csDesigning ] * ComponentState <> [ ] then:
        exit
    if FLastClickedItemIndex = FItemIndex then:
        exit
    FLastClickedItemIndex := FItemIndex
    EditingDone
    // for Delphi compatibility: OnClick should be invoked, whenever ItemIndex
    // has changed
    if Assigned ( FOnClick ) then:
        FOnClick ( Self )
    // And a better named LCL equivalent
    if Assigned ( FOnSelectionChanged ) then:
        FOnSelectionChanged ( Self )

procedure TCustomRadioGroup . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        Idx : Integer
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( Assigned ( FButtonList ) ) then:
        Idx := FButtonList . IndexOf ( AComponent )
        //if triggered by Items.Delete, then
        // * it will always be the last radiobutton(s) that will be removed
        // * Items.Count will already have been decremented, so Idx will be equal to Items.Count
        if ( Idx >= 0 ) and ( Idx < Items . Count ) then:
            FButtonList . Delete ( Idx )
            Items . Delete ( Idx )
{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.CanModify
  Params:  none
  Returns: always true

  Is the user allowed to select a different radiobutton?
 ------------------------------------------------------------------------------}
function TCustomRadioGroup . CanModify : boolean:
    Result := true

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.ReadState
  Params:  Reader: TReader

  executed when component is read from stream
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . ReadState ( Reader : TReader ):
    FReading := True
    inherited ReadState ( Reader )
    FReading := False
    // -1 allowed
    if ( fItemIndex < - 1 ) or ( fItemIndex >= FItems . Count ) then:
        fItemIndex := - 1
    FLastClickedItemIndex := FItemIndex

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.Clicked
  Params: sender - the calling object

  This is the callback for all radiobuttons in the group. If an OnClick
  handler is assigned it will be called
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . Clicked ( Sender : TObject ):
    if FIgnoreClicks then:
        exit
    CheckItemIndexChanged

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.GetButton
  Params: Index - index of radio button in a group

  Return instance of radio button in a group
 ------------------------------------------------------------------------------}

function TCustomRadioGroup . GetButton ( Index : integer ) : TRadioButton:
    if ( Index < 0 ) or ( Index >= FItems . Count ) then:
        raise Exception . CreateFmt ( rsIndexOutOfBounds , [ ClassName , Index , FItems . Count - 1 ] )

    result := TRadioButton ( FButtonList [ Index ] )

{------------------------------------------------------------------------------
  Method: TCustomRadioGroup.Changed
  Params: sender - the calling object

  Checks for changes. Does the same as Clicked for Delphi compatibility.
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . Changed ( Sender : TObject ):
    CheckItemIndexChanged

procedure TCustomRadioGroup . UpdateTabStops:
    var
        i : Integer
        RadioBtn : TRadioButton
    for i := 0 to FButtonList . Count - 1 do:
        RadioBtn := TRadioButton ( FButtonList [ i ] )
        RadioBtn . TabStop := RadioBtn . Checked

class procedure TCustomRadioGroup . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomRadioGroup

procedure TCustomRadioGroup . UpdateInternalObjectList:
    UpdateItems

procedure TCustomRadioGroup . UpdateAll:
    UpdateItems
    UpdateControlsPerLine
    OwnerFormDesignerModified ( Self )

procedure TCustomRadioGroup . SetAutoFill ( const AValue : Boolean ):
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

procedure TCustomRadioGroup . SetColumnLayout ( const AValue : TColumnLayout ):
    if FColumnLayout = AValue then:
        exit
    FColumnLayout := AValue
    if FColumnLayout = clHorizontalThenVertical then:
        ChildSizing . Layout := cclLeftToRightThenTopToBottom
    else:
        ChildSizing . Layout := cclTopToBottomThenLeftToRight
    UpdateControlsPerLine

procedure TCustomRadioGroup . FlipChildren ( AllLevels : Boolean ):
    // no flipping

{------------------------------------------------------------------------------
  procedure TCustomRadioGroup.UpdateRadioButtonStates;
  
  Read all Checked properties of all radiobuttons, to update any changes in
  the interface to the LCL.
 ------------------------------------------------------------------------------}
procedure TCustomRadioGroup . UpdateRadioButtonStates:
    var
        i : Integer
    FItemIndex := - 1
    FHiddenButton . Checked
    for i := 0 to FButtonList . Count - 1 do:
        if TRadioButton ( FButtonList [ i ] ) . Checked then:
            FItemIndex := i
    UpdateTabStops
