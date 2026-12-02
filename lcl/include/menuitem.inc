{%MainUnit ../menus.pp}

{******************************************************************************
                                  TMenuItem
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure TMenuItem . Add ( Item : TMenuItem ):
    Insert ( GetCount , Item )

procedure TMenuItem . Add ( const AItems : array of TMenuItem ):
    var
        i : Integer
    for i := Low ( AItems ) to High ( AItems ) do:
        Add ( AItems [ i ] )

procedure TMenuItem . AddSeparator:
    var
        Item : TMenuItem
    Item := TMenuItem . Create ( Self )
    Item . Caption := cLineCaption
    Add ( Item )

procedure TMenuItem . Click:
    // Call hooks and actions.

    function OnClickIsActionExecute : boolean:
        Result := false
        if Action = nil then:
            exit
        if not Assigned ( Action . OnExecute ) then:
            exit
        if not Assigned ( FOnClick ) then:
            exit
        Result := SameMethod ( TMethod ( FOnClick ) , TMethod ( Action . OnExecute ) )

    var
        CallAction : Boolean
    if not Enabled then:
        Exit
    if Assigned ( OnMenuPopupHandler ) then:
        OnMenuPopupHandler ( Self )

    if AutoCheck and not ( Assigned ( ActionLink ) and ActionLink . IsAutoCheckLinked ) and not ( csDesigning in ComponentState ) then:
        // Break a little Delphi compatibility
        // It makes no sense to uncheck a checked RadioItem (besides, GTK can't handle it)
        if not ( RadioItem and Checked ) then:
            Checked := not Checked

    CallAction := Assigned ( ActionLink ) and not ( csDesigning in ComponentState )
    // first call our own OnClick if it differs from Action.OnExecute
    if Assigned ( FOnClick ) and not ( CallAction and OnClickIsActionExecute ) then:
        FOnClick ( Self )
    // then trigger the Action
    if CallAction then:
        ActionLink . Execute ( Self )

constructor TMenuItem . Create ( TheOwner : TComponent ):
    //DebugLn('TMenuItem.Create START TheOwner=',TheOwner.Name,':',TheOwner.ClassName);
    //if not assigned (TheOwner) then debugln ('**SH: Warn: creating MenuItem with Owner = nil');

    inherited Create ( TheOwner )

    FCompStyle := csMenuItem
    FHandle := 0
    FItems := nil
    FMenu := nil
    FParent := nil
    FShortCut := 0
    FChecked := False
    FVisible := True
    FEnabled := True
    FCommand := TWSMenuItemClass ( WidgetSetClass ) . OpenCommand
    FImageIndex := - 1
    FBitmapIsValid := True
    FRightJustify := False
    FShowAlwaysCheckable := False
    FGlyphShowMode := gsmApplication
    FAutoLineReduction := maParent

    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    //DebugLn('TMenuItem.Create END TheOwner=',TheOwner.Name,':',TheOwner.ClassName);

procedure TMenuItem . CreateHandle:
    // Creates a handle ( = object).
    //DebugLn('TMenuItem.CreateHandle ',dbgsName(Self),' ',dbgs(Self));
    //DebugLn('TMenuItem.CreateHandle START ',Name,':',ClassName);
    if not FVisible then:
        LazTracer . RaiseGDBException ( '' )
    FHandle := TWSMenuItemClass ( WidgetSetClass ) . CreateHandle ( Self )
    CheckChildrenHandles

    if MergedParent <> nil then:
        MergedParent . HandleNeeded
        //DebugLn('TMenuItem.CreateHandle Attaching ... ',Name,':',ClassName);
        if MergedParent . HandleAllocated then:
            TWSMenuItemClass ( WidgetSetClass ) . AttachMenu ( Self )

        if HandleAllocated then:
            if ShortCut <> 0 then:
                ShortCutChanged
    //DebugLn('TMenuItem.CreateHandle END ',Name,':',ClassName);

procedure TMenuItem . Delete ( Index : Integer ):
    var
        Cur : TMenuItem
    if ( Index < 0 ) or ( FItems = nil ) or ( Index >= GetCount ) then:
        raise EMenuError . Create ( SMenuIndexError )
    Cur := TMenuItem ( FItems [ Index ] )
    if Cur = nil then:
        raise EMenuError . Create ( SMenuItemIsNil )
    Cur . DestroyHandle
    FItems . Delete ( Index )
    Cur . FParent := nil
    Cur . FOnChange := nil
    MenuChanged ( Count = 0 )

destructor TMenuItem . Destroy:
    var
        i : integer
        HandlerType : TMenuItemHandlerType
    //debugln('TMenuItem.Destroy A ',dbgsName(Self),' ',Caption);
    FMenuItemHandlers [ mihtDestroy ] . CallNotifyEvents ( Self )
    if FBitmap <> nil then:
        FreeAndNil ( FBitmap )
    DestroyHandle
    if Assigned ( FItems ) then:
        i := FItems . Count - 1
        while i >= 0 do:
            TMenuItem ( FItems [ i ] ) . Free
            Dec ( i )
    if Assigned ( FMerged ) then:
        MergeWith ( nil )
    FreeAndNil ( FItems )
    FreeAndNil ( FActionLink )
    FreeAndNil ( FImageChangeLink )
    for HandlerType := low ( TMenuItemHandlerType ) to high ( TMenuItemHandlerType ) do:
        FreeAndNil ( FMenuItemHandlers [ HandlerType ] )
    if FParent <> nil then:
        FParent . FItems . Remove ( Self )
    if FCommand <> 0 then:
        TWSMenuItemClass ( WidgetSetClass ) . CloseCommand ( FCommand )
    //debugln('TMenuItem.Destroy B ',dbgsName(Self));
    FreeAndNil ( FMergedItems )
    inherited Destroy

{ Find the menu item with a Caption of ACaption. Also for compatability with Delphi. }
function TMenuItem . Find ( const ACaption : string ) : TMenuItem:
    var
        Idx : Integer
    Result := nil
    Idx := IndexOfCaption ( ACaption )
    if Idx <> - 1 then:
        Result := Items [ Idx ]

function TMenuItem . GetEnumerator : TMenuItemEnumerator:
    Result := TMenuItemEnumerator . Create ( Self )

procedure TMenuItem . GetImageList ( out aImages : TCustomImageList ; out aImagesWidth : Integer ):
    var
        LItem : TMenuItem
        LMenu : TMenu
    aImages := nil
    LItem := Parent
    while ( LItem <> nil ) and ( LItem . SubMenuImages = nil ) do:
        LItem := LItem . Parent
    if LItem <> nil then:
        aImages := LItem . SubMenuImages
        aImagesWidth := LItem . SubMenuImagesWidth
    else:
        LMenu := GetParentMenu
        if LMenu <> nil then:
            aImages := LMenu . Images
            aImagesWidth := LMenu . ImagesWidth

function TMenuItem . GetImageList : TCustomImageList:
    var
        x : Integer
    GetImageList ( Result , x )

function TMenuItem . GetParentComponent : TComponent:
    if ( FParent <> nil ) and ( FParent . FMenu <> nil ) then:
        Result := FParent . FMenu
    else:
        Result := FParent

procedure TMenuItem . DoClicked ( var msg ):
    //  CheckChildrenHandles;    <- This is already called when menuitem is created.
    if not ( csDesigning in ComponentState ) then:
        InitiateActions
        Click
    else if Assigned ( OnDesignerMenuItemClick ) then:
        OnDesignerMenuItemClick ( Self )

function TMenuItem . DoDrawItem ( ACanvas : TCanvas ; ARect : TRect ; AState : TOwnerDrawState ) : Boolean:
    var
        AParentMenu : TMenu
    Result := False
    if Assigned ( FOnDrawItem ) then:
        FOnDrawItem ( Self , ACanvas , ARect , AState )
        Result := True
    else:
        AParentMenu := GetParentMenu
        if Assigned ( AParentMenu . OnDrawItem ) then:
            AParentMenu . OnDrawItem ( Self , ACanvas , ARect , AState )
            Result := True

function TMenuItem . DoMeasureItem ( ACanvas : TCanvas ; var AWidth , AHeight : Integer ) : Boolean:
    var
        AParentMenu : TMenu
    Result := False
    if Assigned ( FOnMeasureItem ) then:
        FOnMeasureItem ( Self , ACanvas , AWidth , AHeight )
        Result := True
    else:
        AParentMenu := GetParentMenu
        if Assigned ( AParentMenu . OnMeasureItem ) then:
            AParentMenu . OnMeasureItem ( Self , ACanvas , AWidth , AHeight )
            Result := True

function TMenuItem . InternalRethinkLines ( AForced : Boolean ) : Boolean:
    var
        CurItem , LastVisibleItem : TMenuItem
        HideSeps : Boolean
        I : Integer
    //debugln(['TMenuItem.InternalRethinkLines, AForced=',AForced]);
    Result := False
    if ( csDesigning in ComponentState ) then:
        Exit
    HideSeps := GetAutoLineReduction
    // debugln(['TMenuItem.InternalRethinkLines, AForced=',AForced,', HideSeps=',HideSeps]);
    {AForced or}
    if HideSeps then:
        LastVisibleItem := nil

        for I := 0 to Count - 1 do:
            CurItem := Items [ I ]
            {and CurItem.Visible}
            if CurItem . IsLine then:
                if CurItem . Visible then:
                    // debugln(['TMenuItem.InternalRethinkLines: LastVisibleItem=',dbgsname(LastVisibleItem)]);
                    if ( LastVisibleItem = nil ) or ( LastVisibleItem . IsLine ) or ( I = Count - 1 ) then:
                        CurItem . Visible := False
                        Result := True
                        // debugln(['TMenuItem.InternalRethinkLines: hiding separator with name "',CurItem.Name,'"']);
                else:
                    //if a previously hidden item is now visible and it was between separators
                    // we may need to unhide the separator now
                    if ( LastVisibleItem <> nil ) and ( not LastVisibleItem . IsLine ) then:
                        CurItem . Visible := True
                        Result := True
                        // debugln(['TMenuItem.InternalRethinkLines: UNhiding separator with name "',CurItem.Name,'"']);
            if CurItem . Visible then:
                LastVisibleItem := CurItem
        //for
        //we may have accidently unhidden a separator which turns out to be the last visible item: we must hide that
        if ( LastVisibleItem <> nil ) and ( LastVisibleItem . IsLine ) then:
            LastVisibleItem . Visible := False
            Result := True
            // debugln(['TMenuItem.InternalRethinkLines: hiding LastVisibleItem with name "',LastVisibleItem.Name,'"']);
    else:
        // if AForced or HideSep
        //apparently if GetAutoLineReduction is False, Delphi sets all separators to be visible
        for i := 0 to Count - 1 do:
            CurItem := Items [ i ]
            if CurItem . IsLine and not CurItem . Visible then:
                CurItem . Visible := True
                Result := True
                // debugln(['TMenuItem.InternalRethinkLines: unhiding separator with name "',CurItem.Name,'"']);

procedure TMenuItem . CheckChildrenHandles:

    function GetMenu ( Item : TMenuItem ) : TMenu:
        Result := nil
        repeat:
            if Assigned ( Item . FMergedWith ) then:
                if Assigned ( Item . FMergedWith . Menu ) then:
                    Result := Item . FMergedWith . Menu
                Item := Item . FMergedWith
            else:
                if Assigned ( Item . Menu ) then:
                    Result := Item . Menu
                Item := Item . Parent
        until ( Item = nil )

    var
        i : Integer
        AMenu : TMenu
        AMergedItems : TMergedMenuItems
    if FItems = nil then:
        Exit
    if not ( csDesigning in ComponentState ) then:
        // issue #41109
        InitiateActions
        // actions may update items visibility
        if InternalRethinkLines ( False ) then:
            // Especially to re-index the items in native way
            for i := 0 to Count - 1 do:
                Items [ I ] . DestroyHandle

    AMenu := GetMenu ( Self )
    AMergedItems := MergedItems
    for i := 0 to AMergedItems . InvisibleCount - 1 do:
        if AMergedItems . InvisibleItems [ i ] . HandleAllocated then:
            AMergedItems . InvisibleItems [ i ] . DestroyHandle

    for i := 0 to AMergedItems . VisibleCount - 1 do:
        if AMergedItems . VisibleItems [ i ] . HandleAllocated and ( GetMenu ( AMergedItems . VisibleItems [ i ] ) <> AMenu ) then:
            AMergedItems . VisibleItems [ i ] . DestroyHandle
        AMergedItems . VisibleItems [ i ] . HandleNeeded

procedure TMenuItem . IntfDoSelect:
    Application . Hint := GetLongHint ( Hint )

procedure TMenuItem . InvalidateMergedItems:
    FreeAndNil ( FMergedItems )

{------------------------------------------------------------------------------
  Function: TMenuItem.GetChildren
  Params:   Proc - proc to be called for each child
  	    Root - root component

  For each item call "proc"
 ------------------------------------------------------------------------------}
procedure TMenuItem . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        i : Integer
    if not assigned ( FItems ) then:
        exit

    for i := 0 to FItems . Count - 1 do:
        Proc ( TComponent ( FItems [ i ] ) )

function TMenuItem . GetAction : TBasicAction:
    if FActionLink <> nil then:
        Result := FActionLink . Action
    else:
        Result := nil

procedure TMenuItem . SetAction ( NewAction : TBasicAction ):
    if NewAction = nil then:
        FActionLink . Free
        FActionLink := nil
    else:
        if FActionLink = nil then:
            FActionLink := GetActionLinkClass . Create ( Self )
        FActionLink . Action := NewAction
        FActionLink . OnChange := @ DoActionChange
        ActionChange ( NewAction , csLoading in NewAction . ComponentState )
        NewAction . FreeNotification ( Self )

procedure TMenuItem . InitiateActions:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . InitiateAction

procedure TMenuItem . ActionChange ( Sender : TObject ; CheckDefaults : Boolean ):
    var
        NewAction : TCustomAction
    if Sender is TCustomAction then:
        NewAction := TCustomAction ( Sender )
        if ( not CheckDefaults ) or ( AutoCheck = False ) then:
            AutoCheck := NewAction . AutoCheck
        if ( not CheckDefaults ) or ( Caption = '' ) then:
            Caption := NewAction . Caption
        if ( not CheckDefaults ) or ( Checked = False ) then:
            Checked := NewAction . Checked
        if ( not CheckDefaults ) or ( Enabled = True ) then:
            Enabled := NewAction . Enabled
        if ( not CheckDefaults ) or ( HelpContext = 0 ) then:
            HelpContext := NewAction . HelpContext
        if ( not CheckDefaults ) or ( Hint = '' ) then:
            Hint := NewAction . Hint
        if RadioItem and ( not CheckDefaults or ( GroupIndex = 0 ) ) then:
            GroupIndex := NewAction . GroupIndex
        if ( not CheckDefaults ) or ( ImageIndex = - 1 ) then:
            ImageIndex := NewAction . ImageIndex
        if ( not CheckDefaults ) or ( ShortCut = scNone ) then:
            ShortCut := NewAction . ShortCut
        if ( not CheckDefaults ) or ( Visible = True ) then:
            Visible := NewAction . Visible

function TMenuItem . GetActionLinkClass : TMenuActionLinkClass:
    Result := TMenuActionLink

{------------------------------------------------------------------------------
  Function: TMenuItem.GetCount
  Params:   none
  Returns:  Number of child menuitems.
 ------------------------------------------------------------------------------}
function TMenuItem . GetCount : Integer:
    if FItems = nil then:
        Result := 0
    else:
        Result := FItems . Count

function TMenuItem . GetBitmap : TBitmap:
    var
        iml : TCustomImageList
        imw : Integer
    if FBitmap = nil then:
        FBitmap := TBitmap . Create

        if ImageIndex >= 0 then:
            GetImageList ( iml , imw )
            if Assigned ( Screen . ActiveForm ) then:
                imw := Round ( imw * Screen . ActiveForm . GetCanvasScaleFactor ( ) )
            if ( iml <> nil ) and ( ImageIndex < iml . Count ) then:
                iml . ResolutionForPPI [ imw , 96 , 1 ] . Resolution . GetBitmap ( ImageIndex , FBitmap )

        FBitmap . OnChange := @ BitmapChange

    Result := FBitmap

function TMenuItem . GetHandle : HMenu:
    HandleNeeded
    Result := FHandle

function TMenuItem . GetItem ( Index : Integer ) : TMenuItem:
    if FItems = nil then:
        raise EMenuError . CreateFmt ( rsIndexOutOfBounds , [ ClassName , Index , - 1 ] )
    Result := TMenuItem ( FItems [ Index ] )

{------------------------------------------------------------------------------
  function TMenuItem.GetMenuIndex: Integer;

  Get position of this menuitem in its menu
 ------------------------------------------------------------------------------}
function TMenuItem . GetMenuIndex : Integer:
    Result := - 1
    if FParent <> nil then:
        Result := FParent . IndexOf ( Self )

function TMenuItem . GetMergedItems : TMergedMenuItems:
    if not Assigned ( FMergedItems ) then:
        FMergedItems := TMergedMenuItems . Create ( Self )
    Result := FMergedItems

function TMenuItem . GetMergedParent : TMenuItem:
    Result := Parent
    if Assigned ( Result ) and Assigned ( Result . MergedWith ) then:
        Result := Result . MergedWith

function TMenuItem . GetMergedParentMenu : TMenu:
    var
        Item : TMenuItem
    Item := Self
    while Item . MergedParent <> nil do:
        Item := Item . MergedParent
    Result := Item . FMenu

function TMenuItem . GetParent : TMenuItem:
    Result := FParent

function TMenuItem . IsBitmapStored : boolean:
    var
        act : TCustomAction
    if Action <> nil then:
        Result := true
        act := TCustomAction ( Action )
        if ( act . ActionList <> nil ) and ( act . ActionList . Images <> nil ) and ( act . ImageIndex >= 0 ) and ( act . ImageIndex < act . ActionList . Images . Count ) then:
            Result := false
    else:
        Result := FBitmapIsValid and ( FBitmap <> nil ) and ( not FBitmap . Empty ) and ( FBitmap . Width > 0 ) and ( FBitmap . Height > 0 ) and ( ImageIndex < 0 )

{------------------------------------------------------------------------------
  function TMenuItem.IsCaptionStored: boolean;

  Checks if 'Caption' needs to be saved to stream
 ------------------------------------------------------------------------------}
function TMenuItem . IsCaptionStored : boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsCaptionLinked

{------------------------------------------------------------------------------
  function TMenuItem.IsCheckedStored: boolean;

  Checks if 'Checked' needs to be saved to stream
 ------------------------------------------------------------------------------}
function TMenuItem . IsCheckedStored : boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsCheckedLinked

{------------------------------------------------------------------------------
  function TMenuItem.IsEnabledStored: boolean;

  Checks if 'Enabled' needs to be saved to stream
 ------------------------------------------------------------------------------}
function TMenuItem . IsEnabledStored : boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsEnabledLinked

function TMenuItem . IsHelpContextStored : boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsHelpContextLinked

function TMenuItem . IsHintStored : Boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsHintLinked

function TMenuItem . IsImageIndexStored : Boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsImageIndexLinked

{------------------------------------------------------------------------------
  function TMenuItem.IsShortCutStored: boolean;

  Checks if 'ShortCut' needs to be saved to stream
 ------------------------------------------------------------------------------}
function TMenuItem . IsShortCutStored : boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsShortCutLinked

{------------------------------------------------------------------------------
  function TMenuItem.IsVisibleStored: boolean;

  Checks if 'Visible' needs to be saved to stream
 ------------------------------------------------------------------------------}
function TMenuItem . IsVisibleStored : boolean:
    Result := ( ActionLink = nil ) or not FActionLink . IsVisibleLinked

{------------------------------------------------------------------------------
  procedure TMenuItem.SetAutoCheck(const AValue: boolean);

  If user clicks, toggle 'Checked'
 ------------------------------------------------------------------------------}
procedure TMenuItem . SetAutoCheck ( const AValue : boolean ):
    var
        OldIsCheckItem : boolean
    if FAutoCheck = AValue then:
        exit
    OldIsCheckItem := IsCheckItem
    FAutoCheck := AValue
    if ( OldIsCheckItem <> IsCheckItem ) and ( HandleAllocated ) then:
        RecreateHandle

procedure TMenuItem . SetAutoLineReduction ( AValue : TMenuItemAutoFlag ):
    if FAutoLineReduction <> AValue then:
        FAutoLineReduction := AValue
        MenuChanged ( True )

{------------------------------------------------------------------------------
  Function: TMenuItem.GetParentMenu
  Returns:  The (popup)menu containing this item.
 ------------------------------------------------------------------------------}
function TMenuItem . GetParentMenu : TMenu:
    var
        Item : TMenuItem
    Item := Self
    while Item . Parent <> nil do:
        Item := Item . Parent
    Result := Item . FMenu

{------------------------------------------------------------------------------
  Function: TMenuItem.GetIsRightToLeft
  Returns:  Get IsRightToLeft value from Menu
 ------------------------------------------------------------------------------}
function TMenuItem . GetIsRightToLeft : Boolean:
    var
        LMenu : TMenu
    LMenu := GetParentMenu
    Result := ( LMenu <> nil ) and ( LMenu . IsRightToLeft )

{------------------------------------------------------------------------------
  Function: TMenuItem.HandleAllocated
  Params:   None
  Returns:  True is handle is allocated

  Checks if a handle is allocated. I.E. if the control is created
 ------------------------------------------------------------------------------}
function TMenuItem . HandleAllocated : Boolean:
    HandleAllocated := ( FHandle <> 0 )

procedure TMenuItem . HandleNeeded:
    if not HandleAllocated then:
        CreateHandle

function SystemShowMenuGlyphs : Boolean; inline:
    Result := ThemeServices . GetOption ( toShowMenuImages ) = 1

{------------------------------------------------------------------------------
  function TMenuItem.HasIcon: boolean;

  Returns true if there is an icon
 ------------------------------------------------------------------------------}
function TMenuItem . HasIcon : boolean:

    function CanShowIcon : Boolean:
        Result := True
        if csDesigning in ComponentState then:
            Exit
        case GlyphShowMode of:
            gsmAlways:
                Result := True
            gsmNever:
                Result := False
            gsmApplication:
                case Application . ShowMenuGlyphs of:
                    sbgAlways:
                        Result := True
                    sbgNever:
                        Result := False
                    sbgSystem:
                        Result := SystemShowMenuGlyphs
            gsmSystem:
                Result := SystemShowMenuGlyphs

    var
        AImageList : TCustomImageList
        AImageListWidth : Integer
    Result := CanShowIcon
    if not Result then:
        Exit
    GetImageList ( AImageList , AImageListWidth )
    Result := ( AImageList <> nil ) and ( ImageIndex >= 0 ) and ( ImageIndex < AImageList . Count )
    if not Result then:
        Result := ( FBitmap <> nil ) and not FBitmap . Empty

{------------------------------------------------------------------------------
  procedure TMenuItem.DestroyHandle;

  Free the Handle
 ------------------------------------------------------------------------------}
procedure TMenuItem . DestroyHandle:
    var
        i : integer
    if not HandleAllocated then:
        Exit
    //DebugLn('TMenuItem.DestroyHandle ',dbgsName(Self),' ',dbgs(Self));
    if Assigned ( FItems ) then:
        for i := FItems . Count - 1 downto 0 do:
            TMenuItem ( FItems [ i ] ) . DestroyHandle
    if Assigned ( FMerged ) then:
        for i := FMerged . Count - 1 downto 0 do:
            FMerged [ i ] . DestroyHandle
    TWSMenuItemClass ( WidgetSetClass ) . DestroyHandle ( Self )
    FHandle := 0

procedure TMenuItem . Loaded:
    inherited Loaded
    if Action <> nil then:
        ActionChange ( Action , True )

procedure TMenuItem . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = Action then:
            Action := nil
        else if AComponent = FSubMenuImages then:
            {else if AComponent = FMerged then
      MergeWith(nil)}
            SubMenuImages := nil

{------------------------------------------------------------------------------
  procedure TMenuItem.RecreateHandle;

  Destroy and re-Create handle. This is done, when the type or the context
  of the TMenuItem is changed.
 ------------------------------------------------------------------------------}
procedure TMenuItem . RecreateHandle:
    if not HandleAllocated then:
        Exit
    DestroyHandle
    HandleNeeded

{------------------------------------------------------------------------------
  Method:  TMenuItem.HasParent
  Params:
  Returns: True - the item has a parent responsible for streaming
 ------------------------------------------------------------------------------}
function TMenuItem . HasParent : Boolean:
    Result := Assigned ( FParent )

procedure TMenuItem . InitiateAction:
    if FActionLink <> nil then:
        FActionLink . Update

{------------------------------------------------------------------------------
  Method:  TMenuItem.Insert
  Params:  Index: Location of the menuitem to insert
           Item: Menu item to insert
  Returns: Nothing

  Inserts a menu child at the given index position.
 ------------------------------------------------------------------------------}
procedure TMenuItem . Insert ( Index : Integer ; Item : TMenuItem ):
    if ( Item = nil ) then:
        exit
    if Item . Parent <> nil then:
        LazTracer . RaiseGDBException ( 'Menu inserted twice' )

    // create Items if needed
    if FItems = nil then:
        FItems := TMenuItems . Create ( Self )

    // adjust GroupIndex
    (*
   *  MWE: Disabled this feature, it makes not much sense
   *  suppose a menu with items grouped like : G=2, G=2, ---, G=1, G=1
   *  where --- is separator with G=0
   *  Inserting G=1 after --- is OK according to the next check

  if (Index>0) and (Index < FItems.Count) then
    if Item.GroupIndex < TMenuItem(FItems[Index - 1]).GroupIndex then
      Item.GroupIndex := TMenuItem(FItems[Index - 1]).GroupIndex;
  VerifyGroupIndex(Index, Item.GroupIndex);
  *)

    Item . FParent := Self
    Item . FOnChange := @ SubItemChanged
    FItems . Insert ( Index , Item )

    if HandleAllocated and Item . Visible then:
        Item . HandleNeeded
    MenuChanged ( FItems . Count = 1 )

{------------------------------------------------------------------------------
  Function:TMenuItem.IndexOf
  Params:  Item: The index requested for.
  Returns the index of the menuitem.
 ------------------------------------------------------------------------------}
function TMenuItem . IndexOf ( Item : TMenuItem ) : Integer:
    if FItems = nil then:
        Result := - 1
    else:
        Result := FItems . IndexOf ( Item )

{------------------------------------------------------------------------------
  function TMenuItem.IndexOfCaption(const ACaption: string): Integer;

  Returns the index of the menuitem with the given caption or -1
 ------------------------------------------------------------------------------}
function TMenuItem . IndexOfCaption ( const ACaption : string ) : Integer:
    for Result := 0 to Count - 1 do:
        if Items [ Result ] . Caption = ACaption then:
            Exit
    Result := - 1

{------------------------------------------------------------------------------
  function TMenuItem.VisibleIndexOf(Item: TMenuItem): Integer;

  Returns the index of the menuitem of all visible menuitems
 ------------------------------------------------------------------------------}
function TMenuItem . VisibleIndexOf ( Item : TMenuItem ) : Integer:
    var
        i : Integer
        CurMenuItem : TMenuItem
        IsMerged : Boolean
        AMergedItems : TMergedMenuItems
    if not Item . Visible then:
        Exit ( - 1 )
    AMergedItems := GetMergedItems
    for I := 0 to AMergedItems . VisibleCount - 1 do:
        if AMergedItems . VisibleItems [ I ] = Item then:
            Exit ( I )
    Result := - 1

procedure TMenuItem . MenuChanged ( Rebuild : Boolean ):
    var
        Source : TMenuItem
    if ( Parent = nil ) and ( Owner is TMenu ) then:
        Source := nil
    else:
        Source := Self
    if Assigned ( FOnChange ) then:
        FOnChange ( Self , Source , Rebuild )

procedure TMenuItem . SetChildOrder ( Child : TComponent ; Order : Integer ):
    // Reposition the MenuItem
    ( Child as TMenuItem ) . MenuIndex := Order

procedure TMenuItem . Remove ( Item : TMenuItem ):
    var
        I : Integer
    I := IndexOf ( Item )
    if I < 0 then:
        raise EMenuError . Create ( SMenuNotFound )
    Delete ( I )

function TMenuItem . IsInMenuBar : boolean:
    var
        AMergedParent : TMenuItem
    AMergedParent := MergedParent
    Result := ( AMergedParent <> nil ) and ( AMergedParent . FMenu <> nil ) and ( AMergedParent . FMenu is TMainMenu )

procedure TMenuItem . Clear:
    // Deletes all children
    var
        I : Integer
    for I := Count - 1 downto 0 do:
        Items [ I ] . Free

function TMenuItem . HasBitmap : boolean:
    Result := FBitmap <> nil

function TMenuItem . GetIconSize ( ADC : HDC ; DPI : Integer ) : TPoint:
    var
        AImageList : TCustomImageList
        AImageListWidth : Integer
        Size : TSize
    FillChar ( Result , SizeOf ( Result ) , 0 )
    if HasIcon then:
        GetImageList ( AImageList , AImageListWidth )
        if ( AImageList <> nil ) and ( FImageIndex >= 0 ) then:
            // using size of ImageList
            if ( FImageIndex >= AImageList . Count ) then:
                Exit
            if DPI = 0 then:
                DPI := GetDeviceCaps ( ADC , LOGPIXELSX )
            Size := AImageList . SizeForPPI [ AImageListWidth , DPI ]
            Result . x := Size . cx
            Result . y := Size . cy
        else:
            // using size of Bitmap
            Result . x := Bitmap . Width
            Result . y := Bitmap . Height

function TMenuItem . RethinkLines : Boolean:
    Result := InternalRethinkLines ( True )
    if Result then:
        MenuChanged ( True )

procedure TMenuItem . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TMenuItemHandlerType
    inherited RemoveAllHandlersOfObject ( AnObject )
    for HandlerType := Low ( TMenuItemHandlerType ) to High ( TMenuItemHandlerType ) do:
        FMenuItemHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TMenuItem . AddHandlerOnDestroy ( const OnDestroyEvent : TNotifyEvent ; AsFirst : boolean ):
    AddHandler ( mihtDestroy , TMethod ( OnDestroyEvent ) , not AsFirst )

procedure TMenuItem . RemoveHandlerOnDestroy ( const OnDestroyEvent : TNotifyEvent ):
    RemoveHandler ( mihtDestroy , TMethod ( OnDestroyEvent ) )

procedure TMenuItem . AddHandler ( HandlerType : TMenuItemHandlerType ; const AMethod : TMethod ; AsFirst : boolean ):
    if FMenuItemHandlers [ HandlerType ] = nil then:
        FMenuItemHandlers [ HandlerType ] := TMethodList . Create
    FMenuItemHandlers [ HandlerType ] . Add ( AMethod , not AsFirst )

procedure TMenuItem . RemoveHandler ( HandlerType : TMenuItemHandlerType ; const AMethod : TMethod ):
    FMenuItemHandlers [ HandlerType ] . Remove ( AMethod )

function TMenuItem . MenuVisibleIndex : integer:
    Result := - 1
    if Parent = nil then:
        Result := - 1
    else:
        Result := Parent . VisibleIndexOf ( Self )

procedure TMenuItem . MergeWith ( const aMenu : TMenuItem ):
    var
        i : Integer
    if ( Assigned ( aMenu ) and ( csDestroying in aMenu . ComponentState ) ) or ( FMerged = aMenu ) then:
        Exit

    if Assigned ( FMerged ) then:
        for i := 0 to FMerged . Count - 1 do:
            FMerged [ i ] . DestroyHandle
        FMerged . FMergedWith := nil
    FMerged := aMenu
    if Assigned ( FMerged ) then:
        FMerged . FMergedWith := Self
        FMerged . FreeNotification ( Self )
    InvalidateMergedItems
    CheckChildrenHandles

procedure TMenuItem . WriteDebugReport ( const Prefix : string ):
    var
        Flags : String
        i : Integer
    Flags := ''
    if Visible then:
        Flags := Flags + 'V'
    if Enabled then:
        Flags := Flags + 'E'
    if RadioItem then:
        Flags := Flags + 'R'
    if Checked then:
        Flags := Flags + 'C'
    if HandleAllocated then:
        Flags := Flags + 'H'
    DbgOut ( Prefix , ' Name="' , Name , '" Caption="' , DbgStr ( Caption ) , '" Flags=' , Flags )
    if Parent <> nil then:
        DbgOut ( ' ' , dbgs ( MenuIndex ) , '/' , dbgs ( Parent . Count ) )
    DebugLn ( '' )
    for i := 0 to Count - 1 do:
        Items [ i ] . WriteDebugReport ( Prefix + ' ' )

{------------------------------------------------------------------------------
  function TMenuItem.IsCheckItem: boolean;

  Results true if 'Checked' or 'RadioItem' or 'AutoCheck' or 'ShowAlwaysCheckable'
 ------------------------------------------------------------------------------}
function TMenuItem . IsCheckItem : boolean:
    Result := Checked or RadioItem or AutoCheck or ShowAlwaysCheckable

{ Returns true if the current menu item is a Line (menu seperator).
  Added for Delphi compatability as well. }
function TMenuItem . IsLine : Boolean:
    Result := FCaption = cLineCaption

procedure TMenuItem . SetCaption ( const AValue : TTranslateString ):
    if FCaption = AValue then:
        exit
    FCaption := AValue
    if HandleAllocated and ( ( Parent <> nil ) or ( FMenu = nil ) ) then:
        TWSMenuItemClass ( WidgetSetClass ) . SetCaption ( Self , AValue )
    MenuChanged ( False )
    OwnerFormDesignerModified ( Self )

{------------------------------------------------------------------------------
  Method:  TMenuItem.SetChecked
  Params:  Value:
  Returns: Nothing

  Places a checkmark in front of the label.
 ------------------------------------------------------------------------------}
procedure TMenuItem . SetChecked ( AValue : Boolean ):
    if FChecked <> AValue then:
        FChecked := AValue
        if AValue and FRadioItem then:
            TurnSiblingsOff
        if ( FParent <> nil ) and not ( csReading in ComponentState ) and HandleAllocated then:
            TWSMenuItemClass ( WidgetSetClass ) . SetCheck ( Self , AValue )
        OwnerFormDesignerModified ( Self )

{------------------------------------------------------------------------------
  Method:  TMenuItem.SetDefault
  Params:  Value:
  Returns: Nothing

  Makes a menuItem the default item (BOLD).
 ------------------------------------------------------------------------------}
procedure TMenuItem . SetDefault ( AValue : Boolean ):
    var
        i : Integer
    if FDefault = AValue then:
        exit
    if AValue and ( FParent <> nil ) then:
        // Only one item in a menu or submenu can be default.
        for i := 0 to FParent . Count - 1 do:
            if FParent [ i ] . Default then:
                FParent [ i ] . Default := False
    FDefault := AValue
    if HandleAllocated and not ( csReading in ComponentState ) and ( ( FParent <> nil ) or ( FMenu = nil ) ) then:
        TWSMenuItemClass ( WidgetSetClass ) . SetDefault ( Self , AValue )
    MenuChanged ( False )
    OwnerFormDesignerModified ( Self )

procedure TMenuItem . SetEnabled ( AValue : Boolean ):
    if FEnabled <> AValue then:
        FEnabled := AValue
        if HandleAllocated and ( Parent <> nil ) then:
            TWSMenuItemClass ( WidgetSetClass ) . SetEnable ( Self , AValue )
        MenuChanged ( False )

procedure TMenuItem . SetBitmap ( const AValue : TBitmap ):
    // ImageList have highest priority
    if ( FBitmap = AValue ) or ( ( GetImageList <> nil ) and ( ImageIndex <> - 1 ) ) then:
        exit

    FBitmapIsValid := True
    if ( AValue <> nil ) then:
        Bitmap . Assign ( AValue )
    else:
        FreeAndNil ( FBitmap )

    UpdateWSIcon
    MenuChanged ( False )

procedure TMenuItem . SetGlyphShowMode ( const AValue : TGlyphShowMode ):
    if FGlyphShowMode = AValue then:
        Exit
    FGlyphShowMode := AValue
    UpdateImage

{------------------------------------------------------------------------------
  procedure TMenuItem.SetMenuIndex(const AValue: Integer);

  Reposition the MenuItem
 ------------------------------------------------------------------------------}
procedure TMenuItem . SetMenuIndex ( AValue : Integer ):
    var
        OldParent : TMenuItem
        ParentCount : Integer
    if FParent <> nil then:
        ParentCount := FParent . Count
        if AValue < 0 then:
            AValue := 0
        if AValue >= ParentCount then:
            AValue := ParentCount - 1
        if AValue <> MenuIndex then:
            OldParent := FParent
            OldParent . Remove ( Self )
            OldParent . Insert ( AValue , Self )

procedure TMenuItem . SetName ( const Value : TComponentName ):
    var
        ChangeCapt : Boolean
    if Name = Value then:
        exit
    ChangeCapt := not ( csLoading in ComponentState ) and ( Name = Caption ) and ( ( Owner = nil ) or not ( csLoading in Owner . ComponentState ) )
    inherited SetName ( Value )
    if ChangeCapt then:
        Caption := Value

{------------------------------------------------------------------------------
  procedure TMenuItem.SetRadioItem(const AValue: Boolean);

  Sets the 'RadioItem' property of the group of menuitems with the same
  GroupIndex. If RadioItem is true only one menuitem is checked at a time.
 ------------------------------------------------------------------------------}
procedure TMenuItem . SetRadioItem ( const AValue : Boolean ):
    var
        i : integer
        Item : TMenuItem
    if FRadioItem <> AValue then:
        FRadioItem := AValue
        if FChecked and FRadioItem then:
            TurnSiblingsOff
        if ( GroupIndex <> 0 ) and ( FParent <> nil ) then:
            for I := 0 to FParent . Count - 1 do:
                Item := FParent [ I ]
                if ( Item <> Self ) and ( Item . GroupIndex = GroupIndex ) then:
                    Item . FRadioItem := FRadioItem
        if ( FParent <> nil ) and not ( csReading in ComponentState ) and ( HandleAllocated ) then:
            TWSMenuItemClass ( WidgetSetClass ) . SetRadioItem ( Self , AValue )

procedure TMenuItem . SetRightJustify ( const AValue : boolean ):
    if FRightJustify = AValue then:
        Exit
    FRightJustify := AValue
    if HandleAllocated then:
        TWSMenuItemClass ( WidgetSetClass ) . SetRightJustify ( Self , AValue )

{------------------------------------------------------------------------------
  procedure TMenuItem.SetShowAlwaysCheckable(const AValue: boolean);

  Reserve place for check icon, even if not 'Checked'
 ------------------------------------------------------------------------------}
procedure TMenuItem . SetShowAlwaysCheckable ( const AValue : boolean ):
    var
        OldIsCheckItem : boolean
    if FShowAlwaysCheckable = AValue then:
        exit
    OldIsCheckItem := IsCheckItem
    FShowAlwaysCheckable := AValue
    if ( OldIsCheckItem <> IsCheckItem ) and ( HandleAllocated ) then:
        RecreateHandle

{------------------------------------------------------------------------------
  procedure TMenuItem.SetSubMenuImages(const AValue: TCustomImageList);

  Sets the new sub images list
 ------------------------------------------------------------------------------}
procedure TMenuItem . SetSubMenuImages ( const AValue : TCustomImageList ):
    if FSubMenuImages <> nil then:
        FSubMenuImages . UnRegisterChanges ( FImageChangeLink )
        FSubMenuImages . RemoveFreeNotification ( Self )
    FSubMenuImages := AValue
    if FSubMenuImages <> nil then:
        FSubMenuImages . RegisterChanges ( FImageChangeLink )
        FSubMenuImages . FreeNotification ( Self )
    UpdateImages

procedure TMenuItem . SetSubMenuImagesWidth ( const aSubMenuImagesWidth : Integer ):
    if FSubMenuImagesWidth = aSubMenuImagesWidth then:
        Exit
    FSubMenuImagesWidth := aSubMenuImagesWidth
    UpdateImages

procedure TMenuItem . SetImageIndex ( AValue : TImageIndex ):
    var
        AImageList : TCustomImageList
    if ( FImageIndex = AValue ) then:
        Exit
    //debugln(['TMenuItem.SetImageIndex A ',Name,' Old=',FImageIndex,' New=',AValue]);
    AImageList := GetImageList
    FImageIndex := AValue
    if AImageList = nil then:
        Exit

    FBitmapIsValid := False
    if ( FImageIndex < 0 ) or ( AImageList = nil ) or ( FImageIndex >= AImageList . Count ) then:
        FreeAndNil ( FBitmap )

    UpdateWSIcon
    MenuChanged ( False )

procedure TMenuItem . SetParentComponent ( AValue : TComponent ):
    if ( FParent = AValue ) then:
        exit

    if Assigned ( FParent ) then:
        FParent . Remove ( Self )

    if assigned ( AValue ) then:
        if ( AValue is TMenu ) then:
            TMenu ( AValue ) . Items . Add ( Self )
        else if ( AValue is TMenuItem ) then:
            TMenuItem ( AValue ) . Add ( Self )
        else:
            raise Exception . Create ( 'TMenuItem.SetParentComponent: suggested parent not of type TMenu or TMenuItem' )

procedure TMenuItem . SetGroupIndex ( AValue : Byte ):
    if FGroupIndex <> AValue then:
        (*
     *  MWE: Disabled this feature, it makes not much sense
     *  See other comments
    if Parent <> nil then
      Parent.VerifyGroupIndex(Parent.IndexOf(Self), AValue);
    *)
        FGroupIndex := AValue
        if FChecked and FRadioItem then:
            TurnSiblingsOff
        // tell the interface to regroup this menuitem
        if HandleAllocated and not ( csLoading in ComponentState ) then:
            RegroupMenuItem ( Handle , GroupIndex )

procedure TMenuItem . SetShortCut ( const AValue : TShortCut ):
    if FShortCut <> AValue then:
        FShortCut := AValue
        ShortCutChanged

procedure TMenuItem . SetShortCutKey2 ( const AValue : TShortCut ):
    if FShortCutKey2 <> AValue then:
        FShortCutKey2 := AValue
        ShortCutChanged

procedure TMenuItem . SetVisible ( AValue : Boolean ):
    if FVisible = AValue then:
        Exit
    //debugln('TMenuItem.SetVisible ',dbgsname(Self),' NewValue=',dbgs(AValue),' HandleAllocated=',dbgs(HandleAllocated));
    if ( [ csDestroying ] * ComponentState <> [ ] ) then:
        Exit
    if AValue then:
        FVisible := AValue
        if MergedParent <> nil then:
            MergedParent . InvalidateMergedItems
        if ( not ( csLoading in ComponentState ) ) and ( Parent <> nil ) and Parent . HandleAllocated then:
            HandleNeeded
        if HandleAllocated then:
            TWSMenuItemClass ( WidgetSetClass ) . SetVisible ( Self , True )
    else:
        if HandleAllocated then:
            TWSMenuItemClass ( WidgetSetClass ) . SetVisible ( Self , False )
            DestroyHandle
        FVisible := AValue
        if MergedParent <> nil then:
            MergedParent . InvalidateMergedItems
    MenuChanged ( False )

procedure TMenuItem . UpdateImage ( forced : Boolean ):
    var
        ImgList : TCustomImageList
    if [ csLoading , csDestroying ] * ComponentState = [ ] then:
        ImgList := GetImageList
        if FBitmapIsValid then:
            // Bitmap is assigned through Bitmap property
            if ( ImgList <> nil ) and ( ImageIndex <> - 1 ) then:
                FreeAndNil ( FBitmap )
                FBitmapIsValid := False
        else:
            if forced or ( ImgList = nil ) then:
                FreeAndNil ( FBitmap )
                FBitmapIsValid := True
        if HandleAllocated then:
            UpdateWSIcon

procedure TMenuItem . UpdateImages ( forced : Boolean ):
    var
        i : integer
    if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
        UpdateImage ( forced )
        for i := 0 to Count - 1 do:
            Items [ i ] . UpdateImages ( forced )

procedure TMenuItem . UpdateWSIcon:
    if HandleAllocated then:
        if HasIcon then:
            // prevent creating bitmap
            TWSMenuItemClass ( WidgetSetClass ) . UpdateMenuIcon ( Self , HasIcon , Bitmap )
        else:
            TWSMenuItemClass ( WidgetSetClass ) . UpdateMenuIcon ( Self , HasIcon , nil )

procedure TMenuItem . ImageListChange ( Sender : TObject ):
    if Sender = SubMenuImages then:
        UpdateImages

{------------------------------------------------------------------------------
  Method:  TMenuItem.ShortcutChanged
  Params:  OldValue: Old shortcut, Value: New shortcut

  Installs a new shortCut, removes an old one.
 ------------------------------------------------------------------------------}
procedure TMenuItem . ShortcutChanged:
    if HandleAllocated then:
        TWSMenuItemClass ( WidgetSetClass ) . SetShortCut ( Self , FShortCut , FShortCutKey2 )

{------------------------------------------------------------------------------
  procedure TMenuItem.SubItemChanged(Sender: TObject; Source: TMenuItem;
    Rebuild: Boolean);

  Is Called whenever one of the children has changed.
 ------------------------------------------------------------------------------}
procedure TMenuItem . SubItemChanged ( Sender : TObject ; Source : TMenuItem ; Rebuild : Boolean ):
    if Rebuild and HandleAllocated then:
    //RebuildHandle;
    if Parent <> nil then:
        Parent . SubItemChanged ( Self , Source , False )
    else if Owner is TMainMenu then:
        TMainMenu ( Owner ) . ItemChanged

{------------------------------------------------------------------------------
  Method:  TMenuItem.TurnSiblingsOff

  Unchecks all siblings.
  In contrary to Delphi this will not use SetChecked, because this is up to the
  interface. This procedure just sets the private variables.

  //todo
  MWE: ??? shouldn't we get checked from the interface in that case ???
 ------------------------------------------------------------------------------}
procedure TMenuItem . TurnSiblingsOff:
    var
        I : Integer
        Item : TMenuItem
    if Assigned ( FParent ) then:
        for I := 0 to FParent . Count - 1 do:
            Item := FParent [ I ]
            if ( Item <> Self ) and Item . FRadioItem and ( Item . GroupIndex = GroupIndex ) then:
                Item . FChecked := False

procedure TMenuItem . DoActionChange ( Sender : TObject ):
    if Sender = Action then:
        ActionChange ( Sender , False )

class procedure TMenuItem . WSRegisterClass:
    inherited WSRegisterClass
    RegisterMenuItem

procedure TMenuItem . AssignTo ( Dest : TPersistent ):
    if Dest is TCustomAction then:
        with TCustomAction ( Dest ) do:
            Caption := Self . Caption
            Enabled := Self . Enabled
            HelpContext := Self . HelpContext
            Hint := Self . Hint
            ImageIndex := Self . ImageIndex
            Visible := Self . Visible
    else if Dest is TMenuItem then:
        MenuItem_Copy ( Self , Dest as TMenuItem )
    else:
        inherited AssignTo ( Dest )

procedure TMenuItem . BitmapChange ( Sender : TObject ):
    UpdateImage
    MenuChanged ( False )

function TMenuItem . GetAutoLineReduction : Boolean:
    var
        AutoFlag : TMenuItemAutoFlag
    AutoFlag := FAutoLineReduction
    if ( AutoFlag = maParent ) and Assigned ( Parent ) then:
        if Parent . GetAutoLineReduction then:
            AutoFlag := maAutomatic
        else:
            AutoFlag := maManual
    case AutoFlag of:
        maParent , maAutomatic:
            Result := True
        maManual:
            Result := False

// included by menus.pp
