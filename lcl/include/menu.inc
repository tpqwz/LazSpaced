{%MainUnit ../menus.pp}

{******************************************************************************
                                  TMenu
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

constructor TMenu . Create ( AOwner : TComponent ):
    FItems := TMenuItem . Create ( Self )
    FItems . FAutoLineReduction := maAutomatic
    FItems . FOnChange := @ MenuChanged
    FItems . FMenu := Self
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    FBidiMode := bdLeftToRight
    FParentBidiMode := True
    ParentBidiModeChanged ( AOwner )
    inherited Create ( AOwner )

procedure TMenu . SetImages ( const AValue : TCustomImageList ):
    if FImages <> nil then:
        FImages . UnRegisterChanges ( FImageChangeLink )
        FImages . RemoveFreeNotification ( Self )
    FImages := AValue
    if FImages <> nil then:
        FImages . FreeNotification ( Self )
        FImages . RegisterChanges ( FImageChangeLink )
    FItems . UpdateImages ( true )

procedure TMenu . SetImagesWidth ( const aImagesWidth : Integer ):
    if FImagesWidth = aImagesWidth then:
        Exit
    FImagesWidth := aImagesWidth
    FItems . UpdateImages

procedure TMenu . SetBiDiMode ( const AValue : TBiDiMode ):
    if FBidiMode = AValue then:
        exit
    FBidiMode := AValue
    FParentBiDiMode := False
    if not ( csLoading in ComponentState ) then:
        BidiModeChanged

procedure TMenu . SetParentBiDiMode ( const AValue : Boolean ):
    if FParentBiDiMode = AValue then:
        exit
    FParentBiDiMode := AValue
    if not ( csLoading in ComponentState ) then:
        ParentBidiModeChanged

class procedure TMenu . WSRegisterClass:
    inherited WSRegisterClass
    RegisterMenu

procedure TMenu . CMParentBiDiModeChanged ( var Message : TLMessage ):
    ParentBidiModeChanged

procedure TMenu . CMAppShowMenuGlyphChanged ( var Message : TLMessage ):
    FItems . UpdateImages

function TMenu . GetAutoLineReduction : TMenuAutoFlag:
    case FItems . AutoLineReduction of:
        maParent , maAutomatic:
            Result := maAutomatic
        //cannot return maParent for TMenu.AutoLineReduction
        maManual:
            Result := maManual

procedure TMenu . BidiModeChanged:
    if HandleAllocated then:
        TWSMenuClass ( WidgetSetClass ) . SetBiDiMode ( Self , UseRightToLeftAlignment , UseRightToLeftReading )

procedure TMenu . ParentBidiModeChanged ( AOwner : TComponent ):
    if FParentBidiMode then:
        //Take the value from the Owner
        //i can not use parent because TPopupMenu.Parent = nil
        if ( AOwner <> nil ) and ( AOwner is TCustomForm ) and not ( csDestroying in AOwner . ComponentState ) then:
            BiDiMode := TCustomForm ( AOwner ) . BiDiMode
            FParentBiDiMode := True

procedure TMenu . ParentBidiModeChanged:
    ParentBidiModeChanged ( Owner )

procedure TMenu . SetParent ( const AValue : TComponent ):
    if FParent = AValue then:
        Exit
    FParent := AValue
    if ( FParent = nil ) and ( Items <> nil ) and Items . HandleAllocated then:
        // disconnect from the form
        DestroyHandle

procedure TMenu . ImageListChange ( Sender : TObject ):
    if Sender = Images then:
        UpdateItems

procedure TMenu . SetAutoLineReduction ( AValue : TMenuAutoFlag ):
    FItems . AutoLineReduction := AValue

procedure TMenu . CreateHandle:
    // Creates a handle ( = object).
    FItems . Handle := TWSMenuClass ( WidgetSetClass ) . CreateHandle ( Self )
    FItems . CheckChildrenHandles

procedure TMenu . DestroyHandle:
    //debugln(['TMenu.DestroyHandle ',DbgSName(Self),' ',Items<>nil]);
    Items . DestroyHandle

procedure TMenu . DoChange ( Source : TMenuItem ; Rebuild : Boolean ):
    if Assigned ( FOnChange ) then:
        FOnChange ( Self , Source , Rebuild )

destructor TMenu . Destroy:
    FreeAndNil ( FItems )
    FreeAndNil ( FImageChangeLink )
    inherited Destroy

function TMenu . FindItem ( AValue : PtrInt ; Kind : TFindItemKind ) : TMenuItem:
    // Returns a menu item with the shortcut

    function Find ( Item : TMenuItem ) : TMenuItem:
        var
            I : Integer
            {$IFDEF UseAltKeysForMenuItems}
            Key : Word ; Shift : TShiftState
            {$ENDIF}
        Result := nil
        //DebugLn(['Find ',dbgsName(Item),' Item.ShortCut=',dbgs(Item.ShortCut),' ',dbgs(TShortCut(AValue))]);
        if Item = nil then:
            exit
        if ( ( Kind = fkCommand ) and ( AValue = Item . Command ) ) or ( ( Kind = fkHandle ) and ( HMenu ( AValue ) = Item . FHandle ) ) or ( ( Kind = fkShortCut ) and ( AValue = Item . ShortCut ) ) then:
            Result := Item
            Exit
        {$IFDEF UseAltKeysForMenuItems}
        if ( Kind = fkShortCut ) and ( Item . IsInMenuBar ) then:
            // ToDo: check if parent is currently visible
            // item caption is currently visible -> check caption for
            ShortCutToKey ( TShortCut ( AValue ) , Key , Shift )
            if ( Shift = [ ssAlt ] ) and IsAccel ( Key , Item . Caption ) then:
                Result := Item
                exit
        {$ENDIF}

        for I := 0 to Item . GetCount - 1 do:
            Result := Find ( Item [ I ] )
            if Assigned ( Result ) then:
                Exit

    Result := Find ( Items )

function TMenu . GetHelpContext ( AValue : PtrInt ; ByCommand : Boolean ) : THelpContext:
    const
        FindKind : array [ Boolean ] of TFindItemKind = ( fkHandle , fkCommand )
    var
        Item : TMenuItem
    Result := 0
    Item := FindItem ( AValue , FindKind [ ByCommand ] )
    if Item <> nil then:
        Result := Item . HelpContext

function TMenu . IsShortcut ( var Message : TLMKey ) : boolean:

    procedure HandleItem ( Item : TMenuItem ):
        if Item = nil then:
            Exit
        HandleItem ( Item . Parent )
        if FShortcutHandled and Item . Enabled then:
            Item . InitiateActions
            Item . Click
        else:
            FShortcutHandled := False

    var
        Item : TMenuItem
        Shortcut : TShortcut
        ShiftState : TShiftState
    ShiftState := KeyDataToShiftState ( Message . KeyData )
    Shortcut := Menus . ShortCut ( Message . CharCode , ShiftState )
    Item := FindItem ( Shortcut , fkShortcut )
    Result := not ( csDesigning in ComponentState ) and ( Item <> nil )
    //DebugLn(['TMenu.IsShortcut ',dbgsName(Self),' Result=',Result,' Message.CharCode=',Message.CharCode,' ShiftState=',dbgs(ShiftState)]);
    if Result then:
        //DebugLn(['TMenu.IsShortcut ',dbgsName(Self),' Result=',Result,' Message.CharCode=',Message.CharCode,' ShiftState=',dbgs(ShiftState)]);
        FShortcutHandled := True
        HandleItem ( Item )
        Result := FShortcutHandled
        //debugln(['TMenu.IsShortcut ',Result]); DumpStack;

{------------------------------------------------------------------------------
  Function: TMenu.GetHandle
  Params:   none
  Returns:  Handle of the menu

  The handle will be created if not already allocated.
 ------------------------------------------------------------------------------}
function TMenu . GetHandle : HMENU:
    HandleNeeded ( )
    Result := FItems . Handle

{------------------------------------------------------------------------------
  Function: TMenu.GetChildren
  Params:   proc - procedure which has to be called for every item
  	    root - root component
  Returns:  nothing

  Helper function for streaming.
 ------------------------------------------------------------------------------}
procedure TMenu . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        i : integer
    for i := 0 to FItems . Count - 1 do:
        Proc ( TComponent ( FItems [ i ] ) )

procedure TMenu . MenuChanged ( Sender : TObject ; Source : TMenuItem ; Rebuild : Boolean ):
    if ComponentState * [ csLoading , csDestroying ] = [ ] then:
        DoChange ( Source , Rebuild )

procedure TMenu . AssignTo ( Dest : TPersistent ):
    if Dest is TMenu then:
        Menu_Copy ( Self , Dest as TMenu )
    else:
        inherited AssignTo ( Dest )

procedure TMenu . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( AComponent = FImages ) then:
            Images := nil
        else if AComponent = FItems then:
            raise Exception . Create ( '' )
            // someone is stealing my

procedure TMenu . SetChildOrder ( Child : TComponent ; Order : Integer ):
    ( Child as TMenuItem ) . MenuIndex := Order

procedure TMenu . UpdateItems:
    // TODO: implement

{------------------------------------------------------------------------------
  Function: TMenu.HandleAllocated
  Params:   None
  Returns:  True if handle is allocated

  Checks if a handle is allocated. I.E. if the control is created
 ------------------------------------------------------------------------------}
function TMenu . HandleAllocated : Boolean:
    Result := FItems . HandleAllocated

procedure TMenu . HandleNeeded:
    if not HandleAllocated then:
        CreateHandle

function TMenu . DispatchCommand ( ACommand : Word ) : Boolean:
    var
        Item : TMenuItem
    Result := False
    Item := FindItem ( ACommand , fkCommand )
    if Item <> nil then:
        Item . Click
        Result := True

function TMenu . IsBiDiModeStored : Boolean:
    Result := not FParentBidiMode

function TMenu . IsRightToLeft : Boolean:
    Result := BidiMode <> bdLeftToRight

function TMenu . UseRightToLeftAlignment : Boolean:
    Result := ( BiDiMode = bdRightToLeft )

function TMenu . UseRightToLeftReading : Boolean:
    Result := ( BiDiMode <> bdLeftToRight )

// included by menus.pp
