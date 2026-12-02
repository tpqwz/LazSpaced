{%MainUnit ../comctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TIconOptions }

procedure TIconOptions . SetArrangement ( Value : TIconArrangement ):
    if FArrangement <> Value then:
        FArrangement := Value
        if FListView . HandleAllocated then:
            TWSCustomListViewClass ( FListView . WidgetSetClass ) . SetIconArrangement ( FListView , Arrangement )

function TIconOptions . GetAutoArrange : Boolean:
    Result := FListView . GetProperty ( Ord ( lvpAutoArrange ) )

function TIconOptions . GetWrapText : Boolean:
    Result := FListView . GetProperty ( Ord ( lvpWrapText ) )

procedure TIconOptions . SetAutoArrange ( Value : Boolean ):
    FListView . SetProperty ( Ord ( lvpAutoArrange ) , Value )

procedure TIconOptions . SetWrapText ( Value : Boolean ):
    FListView . SetProperty ( Ord ( lvpWrapText ) , Value )

procedure TIconOptions . AssignTo ( Dest : TPersistent ):
    var
        DestOptions : TIconOptions absolute Dest
    if Dest is TIconOptions then:
        DestOptions . Arrangement := Arrangement
        DestOptions . AutoArrange := AutoArrange
        DestOptions . WrapText := WrapText
    else:
        inherited AssignTo ( Dest )

function TIconOptions . GetOwner : TPersistent:
    Result := FListView

constructor TIconOptions . Create ( AOwner : TCustomListView ):
    inherited Create
    FListView := AOwner
    FArrangement := iaTop

{ TCustomListViewEditor }

procedure TCustomListViewEditor . ListViewEditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Shift = [ ] ) and Visible then:
        if Key = VK_ESCAPE then:
            Key := 0
            FItem := nil
            Visible := False
            Parent . SetFocus
        else if Key = VK_RETURN then:
            Key := 0
            Parent . SetFocus

procedure TCustomListViewEditor . DoExit:
    TCustomListView ( Parent ) . HideEditor
    inherited DoExit

constructor TCustomListViewEditor . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FItem := nil
    OnKeyDown := @ ListViewEditorKeyDown

{------------------------------------------------------------------------------
   TCustomListView Constructor
------------------------------------------------------------------------------}
constructor TCustomListView . Create ( AOwner : TComponent ):
    var
        lvil : TListViewImageList
    inherited Create ( AOwner )
    ControlStyle := ControlStyle - [ csCaptureMouse ]
    FAutoSort := True
    FAutoWidthLastColumn := False
    FSortDirection := sdAscending
    FIconOptions := TIconOptions . Create ( Self )
    FColumns := CreateListColumns
    FListItems := CreateListItems
    BorderStyle := bsSingle
    FScrollBars := ssBoth
    FCompStyle := csListView
    FViewStyle := vsList
    FSortType := stNone
    FSortColumn := - 1

    for lvil := Low ( TListViewImageList ) to High ( TListViewImageList ) do:
        FImageChangeLinks [ lvil ] := TChangeLink . Create
        FImageChangeLinks [ lvil ] . OnChange := @ ImageChanged
        FImageChangeLinks [ lvil ] . OnDestroyResolutionHandle := @ ImageResolutionHandleDestroyed
    FHoverTime := - 1
    TabStop := true
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    ParentColor := False
    Color := {$ifdef UseCLDefault} clDefault {$else} clWindow {$endif}
    FCanvas := TControlCanvas . Create
    TControlCanvas ( FCanvas ) . Control := Self
    FProperties := [ lvpColumnClick , lvpHideSelection , lvpShowColumnHeaders , lvpToolTips , lvpWrapText ]

    FOwnerDataItem := TOwnerDataListItem . Create ( FListItems )
    FEditor := TCustomListViewEditor . Create ( Self )
    FEditor . ControlStyle := FEditor . ControlStyle + [ csNoDesignVisible , csNoDesignSelectable ]
    FEditor . AutoSize := False
    FEditor . Visible := False
    FEditor . Parent := Self

{------------------------------------------------------------------------------
   TCustomListView CustomDraw
------------------------------------------------------------------------------}
function TCustomListView . CustomDraw ( const ARect : TRect ; AStage : TCustomDrawStage ) : Boolean:
    Result := True
    if Assigned ( FOnCustomDraw ) and ( AStage = cdPrePaint ) then:
        FOnCustomDraw ( Self , ARect , Result )

    if Assigned ( FOnAdvancedCustomDraw ) then:
        FOnAdvancedCustomDraw ( Self , ARect , AStage , Result )

{------------------------------------------------------------------------------}
{   TCustomListView CustomDrawItem                                             }
{------------------------------------------------------------------------------}
function TCustomListView . CustomDrawItem ( AItem : TListItem ; AState : TCustomDrawState ; AStage : TCustomDrawStage ) : Boolean:
    Result := True
    if Assigned ( FOnCustomDrawItem ) and ( AStage = cdPrePaint ) then:
        FOnCustomDrawItem ( Self , AItem , AState , Result )

    if Assigned ( FOnAdvancedCustomDrawItem ) then:
        FOnAdvancedCustomDrawItem ( Self , AItem , AState , AStage , Result )

{------------------------------------------------------------------------------}
{   TCustomListView CustomDrawSubItem                                          }
{------------------------------------------------------------------------------}
function TCustomListView . CustomDrawSubItem ( AItem : TListItem ; ASubItem : Integer ; AState : TCustomDrawState ; AStage : TCustomDrawStage ) : Boolean:
    Result := True
    if Assigned ( FOnCustomDrawSubItem ) and ( AStage = cdPrePaint ) then:
        FOnCustomDrawSubItem ( Self , AItem , ASubItem , AState , Result )

    if Assigned ( FOnAdvancedCustomDrawSubItem ) then:
        FOnAdvancedCustomDrawSubItem ( Self , AItem , ASubItem , AState , AStage , Result )

{------------------------------------------------------------------------------}
{   TCustomListView Change                                                     }
{------------------------------------------------------------------------------}
procedure TCustomListView . Change ( AItem : TListItem ; AChange : Integer ):
    var
        ItemChange : TItemChange
    case AChange of:
        LVIF_TEXT:
            ItemChange := ctText
        LVIF_IMAGE:
            ItemChange := ctImage
        LVIF_STATE:
            ItemChange := ctState
        else:
            Exit
    if Assigned ( FOnChange ) then:
        FOnChange ( Self , AItem , ItemChange )

function TCustomListView . CanChange ( AItem : TListItem ; AChange : Integer ) : Boolean:
    var
        ItemChange : TItemChange
    Result := True
    case AChange of:
        LVIF_TEXT:
            ItemChange := ctText
        LVIF_IMAGE:
            ItemChange := ctImage
        LVIF_STATE:
            ItemChange := ctState
        else:
            Exit
    if Assigned ( FOnChanging ) then:
        FOnChanging ( Self , AItem , ItemChange , Result )

{------------------------------------------------------------------------------}
{   TCustomListView ColClick                                                   }
{------------------------------------------------------------------------------}
procedure TCustomListView . ColClick ( AColumn : TListColumn ):
    const
        DirToIndicator : array [ TSortDirection ] of TSortIndicator = ( siAscending , siDescending )
    var
        i : Integer
    if IsEditing then:
        if FEditor . Focused then:
            SetFocus
            HideEditor
    if Assigned ( FOnColumnClick ) and ColumnClick then:
        FOnColumnClick ( Self , AColumn )
    // we set autosort after FOnColumnClick, maybe programmer want to
    // stop autosorting after some special column is clicked.
    if FAutoSort then:
        if SortType <> stNone then:
            if AColumn . Index <> SortColumn then:
                if FAutoSortIndicator then:
                    for i := 0 to Columns . Count - 1 do:
                        if ( i <> AColumn . Index ) and ( Columns [ i ] . SortIndicator <> siNone ) then:
                            Columns [ i ] . SortIndicator := siNone

                SortColumn := AColumn . Index
                SortDirection := sdAscending
                if FAutoSortIndicator then:
                    AColumn . SortIndicator := siAscending
            else:
                // with same column we are changing only direction
                if SortDirection = sdAscending then:
                    SortDirection := sdDescending
                else:
                    SortDirection := sdAscending
                if FAutoSortIndicator then:
                    AColumn . SortIndicator := DirToIndicator [ SortDirection ]

{------------------------------------------------------------------------------}
{   TCustomListView CNNotify                                                   }
{------------------------------------------------------------------------------}
procedure TCustomListView . CNNotify ( var AMessage : TLMNotify ):
    var
        nm : PNMListView
        Item : TListItem
        n : Integer
        oldSelected : TListItem
        AllowChange : Boolean
    nm := PNMListView ( AMessage . NMHdr )
    // ignore any notifications while initializing items
    if ( nm ^ . iItem >= Items . Count ) or not ( OwnerData or ( lisfWSItemsCreated in FListItems . Flags ) ) then:
        Exit
    //remark: NMHdr^.code is normally unhanged by the win32 interface, so the others
    //        maps there codes to the of win32
    case AMessage . NMHdr ^ . code of:
        //  HDN_TRACK:
        //  NM_CUSTOMDRAW:
        // Custom Drawing is handled direct from the interfaces by IntfCustomDraw
        //  LVN_BEGINDRAG:
        LVN_DELETEITEM:
            Item := FListItems [ nm ^ . iItem ]
            if FSelected = Item then:
                InvalidateSelected
            if Item = nil then:
                Exit
            //? nm^.iItem > Items.Count ?
            Exclude ( Item . FFlags , lifCreated )
            if not ( lifDestroying in Item . FFlags ) then:
                Item . Delete
        LVN_DELETEALLITEMS:
            InvalidateSelected
            for n := FListItems . Count - 1 downto 0 do:
                Item := FListItems [ n ]
                Exclude ( Item . FFlags , lifCreated )
                if not ( lifDestroying in Item . FFlags ) then:
                    Item . Delete
        //    LVN_GETDISPINFO:
        //    LVN_ODCACHEHINT:
        //    LVN_ODFINDITEM:     implemented in win32 widgetset
        //    LVN_ITEMCHANGING:   implemented in win32 widgetset
        //    LVN_ODSTATECHANGED:
        //    LVN_BEGINLABELEDIT: implemented via TCustomListViewEditor
        //    LVN_ENDLABELEDIT:   implemented via TCustomListViewEditor
        LVN_COLUMNCLICK:
            ColClick ( Columns [ nm ^ . iSubItem ] )
        LVN_INSERTITEM:
            // don't call insert yet,
            // there is no solution available when we have inserted the item first
            // see delete
            // besides... who's inserting items
            ;

        LVN_ITEMCHANGING:
            //Currently implemented in win32 widgeset only
            //in response CanChange should be called and the result of that function most likely
            //should be handled at WS level (if at all possible for non-windows)
            ;

        LVN_ITEMCHANGED:
            if nm ^ . iItem < 0 then:
                Item := nil
            else:
                Item := Items [ nm ^ . iItem ]
            //DebugLn('TCustomListView.CNNotify Count=',dbgs(Items.Count),' nm^.iItem=',dbgs(nm^.iItem),' destroying=',dbgs(lifDestroying in Item.FFlags));
            if ( Item <> nil ) and ( not OwnerData ) and ( lifDestroying in Item . FFlags ) then:
                if Item = FFocused then:
                    FFocused := nil
                if Item = FSelected then:
                    InvalidateSelected
            else:
                if ( nm ^ . uChanged = LVIF_STATE ) then:
                    // checkbox
                    if Checkboxes then:
                        DoItemChecked ( Item )

                    // end editing
                    if ( IsEditing and OwnerData ) then:
                        if ( nm ^ . iItem = - 1 ) And ( FSelectedIdx <> - 1 ) then:
                            if TWSCustomListViewClass ( WidgetSetClass ) . MustHideEditor ( self , FSelectedIdx ) then:
                                HideEditor

                    // focus
                    if ( nm ^ . uOldState and LVIS_FOCUSED ) <> ( nm ^ . uNewState and LVIS_FOCUSED ) then:
                        // focus state changed
                        if ( nm ^ . uNewState and LVIS_FOCUSED ) = 0 then:
                            if FFocused = Item then:
                                FFocused := nil
                        else:
                            FFocused := Item
                    // select
                    if ( ( ( nm ^ . uOldState and LVIS_SELECTED ) <> ( nm ^ . uNewState and LVIS_SELECTED ) ) ) or ( not ( lffSelectedValid in FFlags ) and ( nm ^ . uNewState and LVIS_SELECTED <> 0 ) ) then:
                        oldSelected := FSelected
                        if MultiSelect and OwnerData then:
                            UpdateMultiSelList ( Item , nm ^ . uNewState and LVIS_SELECTED <> 0 )

                        // select state changed
                        if ( nm ^ . uNewState and LVIS_SELECTED ) = 0 then:
                            if not OwnerData then:
                                if FSelected = Item then:
                                    InvalidateSelected
                            else:
                                if ( nm ^ . iItem < 0 ) or ( nm ^ . iItem = FSelectedIdx ) then:
                                    if not MultiSelect then:
                                        InvalidateSelected
                                Item := oldSelected
                        else:
                            FSelected := Item
                            Include ( FFlags , lffSelectedValid )
                            if OwnerData then:
                                FSelectedIdx := nm ^ . iItem
                            //DebugLn('TCustomListView.CNNotify FSelected=',dbgs(FSelected));
                        Change ( Item , nm ^ . uChanged )
                        DoSelectItem ( Item , ( nm ^ . uNewState and LVIS_SELECTED ) <> 0 )
                else:
                    Change ( Item , nm ^ . uChanged )
        //    LVN_GETINFOTIP:
        //    NM_CLICK:
        //    NM_RCLICK:

procedure TCustomListView . DrawItem ( AItem : TListItem ; ARect : TRect ; AState : TOwnerDrawState ):
    if Assigned ( FOnDrawItem ) then:
        FOnDrawItem ( Self , AItem , ARect , AState )
    else:
        FCanvas . FillRect ( ARect )
        FCanvas . TextOut ( ARect . Left + 2 , ARect . Top , AItem . Caption )

procedure TCustomListView . CNDrawItem ( var Message : TLMDrawListItem ):
    var
        State : TOwnerDrawState
        SaveIndex : Integer
    if Assigned ( FCanvas ) then:
        with Message . DrawListItemStruct ^ do:
            State := ItemState
            SaveIndex := SaveDC ( DC )
            FCanvas . Lock
            try:
                FCanvas . Handle := DC
                FCanvas . Font := Font
                FCanvas . Brush := Brush
                if itemID = DWORD ( - 1 ) then:
                    FCanvas . FillRect ( Area )
                else:
                    DrawItem ( Items [ itemID ] , Area , State )
            finally:
                FCanvas . Handle := 0
                FCanvas . Unlock
                RestoreDC ( DC , SaveIndex )
        Message . Result := 1

procedure TCustomListView . InvalidateSelected:
    FSelected := nil
    FSelectedIdx := - 1
    Exclude ( FFlags , lffSelectedValid )

procedure TCustomListView . HideEditor:
    var
        S : String
    S := FEditor . Text
    if FEditor . Item <> nil then:
        if MultiSelect and OwnerData then:
            DoEndEdit ( Items [ FSelectedIdx ] , S )
        else:
            DoEndEdit ( FEditor . Item , S )
    FEditor . Item := nil
    FEditor . Visible := False
    FEditor . SetBounds ( 0 , 0 , 0 , 0 )

procedure TCustomListView . ShowEditor:
    var
        Item : TListItem
        R : TRect
        TempHeight : Integer
        S : String
    if ( ItemIndex >= 0 ) and ( ItemIndex < Items . Count ) then:
        Item := Items [ ItemIndex ]
    else:
        Item := nil
    HideEditor
    if Item = nil then:
        exit
    if not CanEdit ( Item ) then:
        exit

    R := Item . DisplayRect ( drLabel )
    if LCLIntf . IsRectEmpty ( R ) then:
        exit
    S := Item . Caption
    if S = '' then:
        S := 'H'
    TempHeight := Canvas . TextHeight ( S )
    if TempHeight >= R . Bottom - R . Top then:
        TempHeight := TempHeight - ( R . Bottom - R . Top ) + 4
    {border above and below text}
    else:
        TempHeight := 0
    with R do:
        FEditor . SetBounds ( Left , Top , Right - Left , ( Bottom - Top ) + TempHeight )
    FEditor . Item := Item
    FEditor . Text := Item . Caption
    FEditor . Visible := True
    FEditor . SetFocus

procedure TCustomListView . WMHScroll ( var message : TLMHScroll ):
    if IsEditing then:
        if FEditor . Focused then:
            SetFocus
        else:
            HideEditor

procedure TCustomListView . WMVScroll ( var message : TLMVScroll ):
    if IsEditing then:
        if FEditor . Focused then:
            SetFocus
        else:
            HideEditor

{------------------------------------------------------------------------------}
{   TCustomListView IsCustomDrawn                                              }
{------------------------------------------------------------------------------}
function TCustomListView . IsCustomDrawn ( ATarget : TCustomDrawTarget ; AStage : TCustomDrawStage ) : Boolean:
    case ATarget of:
        dtControl:
            Result := Assigned ( FOnAdvancedCustomDraw ) or Assigned ( FOnAdvancedCustomDrawItem ) or Assigned ( FOnAdvancedCustomDrawSubItem )
        dtItem:
            Result := Assigned ( FOnAdvancedCustomDrawItem ) or Assigned ( FOnAdvancedCustomDrawSubItem )
        dtSubItem:
            Result := Assigned ( FOnAdvancedCustomDrawSubItem )

    if Result then:
        exit

    // check the normal events only in the prepaint stage
    if AStage <> cdPrePaint then:
        Exit

    case ATarget of:
        dtControl:
            Result := Assigned ( FOnCustomDraw ) or Assigned ( FOnCustomDrawItem ) or Assigned ( FOnCustomDrawSubItem )
        dtItem:
            Result := Assigned ( FOnCustomDrawItem ) or Assigned ( FOnCustomDrawSubItem )
        dtSubItem:
            Result := Assigned ( FOnCustomDrawSubItem )

{------------------------------------------------------------------------------}
{   TCustomListView InitializeWnd                                              }
{------------------------------------------------------------------------------}
procedure TCustomListView . InitializeWnd:
    var
        LVC : TWSCustomListViewClass
        lvil : TListViewImageList
    inherited InitializeWnd

    LVC := TWSCustomListViewClass ( WidgetSetClass )

    // set the style first
    LVC . SetViewStyle ( Self , FViewStyle )

    // add columns
    FColumns . WSRecreateColumns

    // set imagelists and item depending properties
    for lvil := Low ( TListViewImageList ) to High ( TListViewImageList ) do:
        if FImages [ lvil ] <> nil then:
            LVC . SetImageList ( Self , lvil , FImages [ lvil ] . ResolutionForPPI [ FImagesWidth [ lvil ] , Font . PixelsPerInch , 1 ] . Resolution )
        // to-do: support scaling factor
    LVC . SetScrollBars ( Self , FScrollBars )
    LVC . SetViewOrigin ( Self , FViewOriginCache )
    LVC . SetProperties ( Self , FProperties )
    LVC . SetSort ( Self , FSortType , FSortColumn , FSortDirection )

    // add items
    if not OwnerData then:
        FListItems . WSCreateItems
        // set other properties
        LVC . SetAllocBy ( Self , FAllocBy )
    else:
        LVC . SetOwnerData ( Self , True )
        LVC . SetItemsCount ( Self , FListItems . Count )

    LVC . SetDefaultItemHeight ( Self , FDefaultItemHeight )
    LVC . SetHotTrackStyles ( Self , FHotTrackStyles )
    LVC . SetHoverTime ( Self , FHoverTime )

    if FSelected <> nil then:
        LVC . ItemSetState ( Self , FSelected . Index , FSelected , lisSelected , True )
    if FFocused <> nil then:
        LVC . ItemSetState ( Self , FFocused . Index , FFocused , lisFocused , True )

{------------------------------------------------------------------------------}
{   TCustomListView DoDeletion                                                 }
{------------------------------------------------------------------------------}
procedure TCustomListView . DoDeletion ( AItem : TListItem ):
    if not ( TMethod ( @ Self . Delete ) . Code = Pointer ( @ TCustomListView . Delete ) ) then:
        //There is an override for Delete, so use that for Delphi compatibility. Issue #0038263
        Delete ( AItem )
    //if you change the code below, make sure to change it in TCustomListView.Delete as well
    {not (csDestroying in ComponentState) and}
    else if Assigned ( FOnDeletion ) then:
        FOnDeletion ( Self , AItem )

{------------------------------------------------------------------------------}
{   TCustomListView Delete                                                     }
{------------------------------------------------------------------------------}
procedure TCustomListView . Delete ( AItem : TListItem ):
    {
    In Delphi Delete is called in reaction to Items.Delete, but
    if you call it directly it will also do the actual deletion and then call the OnDeletion handler
    In that case we simply call Items.Delete and this will then call Delete again and in the second run
    we call the OnDeletion handler.
    Not 100% Delphi compatible, but more compatible then it was before. (BB)
  }
    //debugln(['TCustomListView.Delete: (lifDestroying in AItem.FFlags)=',(lifDestroying in AItem.FFlags)]);
    if not ( lifDestroying in AItem . FFlags ) then:
        AItem . Delete
        Exit
    {not (csDestroying in ComponentState) and}
    if Assigned ( FOnDeletion ) then:
        FOnDeletion ( Self , AItem )

{------------------------------------------------------------------------------}
{   TCustomListView DoInsert                                                   }
{------------------------------------------------------------------------------}
procedure TCustomListView . DoInsert ( AItem : TListItem ):
    if not ( TMethod ( @ Self . InsertItem ) . Code = Pointer ( @ TCUstomListView . InsertItem ) ) then:
        //There is an override for InsertItem, so use that for Delphi compatibility. Issue #0038263
        InsertItem ( AItem )
    //if you change the code below, make sure to change it in TCustomListView.Delete as well
    else if Assigned ( FOnInsert ) then:
        FOnInsert ( Self , AItem )

{------------------------------------------------------------------------------}
{   TCustomListView InsertItem                                                 }
{------------------------------------------------------------------------------}
procedure TCustomListView . InsertItem ( AItem : TListItem ):
    if Assigned ( FOnInsert ) then:
        FOnInsert ( Self , AItem )

{------------------------------------------------------------------------------}
{   TCustomListView DoItemChecked                                              }
{------------------------------------------------------------------------------}
procedure TCustomListView . DoItemChecked ( AItem : TListItem ):
    var
        B : Boolean
    if ( not HandleAllocated ) or ( csLoading in ComponentState ) then:
        exit
    B := TWSCustomListViewClass ( WidgetSetClass ) . ItemGetChecked ( Self , AItem . Index , AItem )
    if B <> AItem . GetCheckedInternal then:
        AItem . Checked := B
        if Assigned ( FOnItemChecked ) then:
            FOnItemChecked ( Self , AItem )

{------------------------------------------------------------------------------}
{   TCustomListView DoSelectItem                                               }
{------------------------------------------------------------------------------}
procedure TCustomListView . DoSelectItem ( AItem : TListItem ; ASelected : Boolean ):
    if Assigned ( AItem ) then:
        AItem . Selected := ASelected
    if Assigned ( FOnSelectItem ) and ( [ lffItemsMoving , lffItemsSorting ] * FFlags = [ ] ) then:
        FOnSelectItem ( Self , AItem , ASelected )

procedure TCustomListView . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    var
        i : Integer
        C : TListColumn
        L : TListViewImageList
    inherited

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        for i := ColumnCount - 1 downto 0 do:
            C := Column [ i ]
            C . MaxWidth := Round ( C . MaxWidth * AXProportion )
            C . MinWidth := Round ( C . MinWidth * AXProportion )
            C . Width := Round ( C . Width * AXProportion )

        for L in TListViewImageList do:
            SetImageListWS ( L )

procedure TCustomListView . DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )
    if AutoWidthLastColumn then:
        ResizeLastColumn

procedure TCustomListView . DoEndEdit ( AItem : TListItem ; const AValue : String ):
    var
        S : string
    if not ( TMethod ( @ Self . Edit ) . Code = Pointer ( @ TCustomListView . Edit ) ) then:
        //There is an override for Edit, so use that for Delphi compatibility. Issue #0038263
        Edit ( AItem )
    else:
        //if you change the code below, make sure to change it in TCustomListView.Edit as well
        S := AValue
        if Assigned ( FOnEdited ) then:
            FOnEdited ( Self , AItem , S )
        if AItem <> nil then:
            AItem . Caption := S

procedure TCustomListView . Edit ( AItem : TListItem ):
    var
        S : String
    //debugln(['TCustomListView.Edit: FEditor.Text=',FEditor.Text]);
    S := FEditor . Text
    if Assigned ( FOnEdited ) then:
        FOnEdited ( Self , AItem , S )
    if AItem <> nil then:
        AItem . Caption := S

{------------------------------------------------------------------------------}
{   TCustomListView ItemDeleted                                                }
{------------------------------------------------------------------------------}
procedure TCustomListView . ItemDeleted ( const AItem : TListItem ):
    //called by TListItems
    //DebugLn('TCustomListView.ItemDeleted ',dbgs(AItem),' FSelected=',dbgs(FSelected));
    if FSelected = AItem then:
        InvalidateSelected
    if FFocused = AItem then:
        FFocused := nil
    DoDeletion ( AItem )

{------------------------------------------------------------------------------}
{   TCustomListView ItemInserted                                               }
{------------------------------------------------------------------------------}
procedure TCustomListView . ItemInserted ( const AItem : TListItem ):
    if csDestroying in Componentstate then:
        Exit
    DoInsert ( AItem )

class procedure TCustomListView . WSRegisterClass:
    RegisterPropertyToSkip ( Self , 'ItemIndex' , 'Property streamed in older Lazarus revision' , '' )
    RegisterPropertyToSkip ( Self , 'BevelKind' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TListItem , 'OverlayIndex' , 'VCL compatibility property' , '' )
    inherited WSRegisterClass
    RegisterCustomListView

class function TCustomListView . GetControlClassDefaultSize : TSize:
    Result . CX := 250
    Result . CY := 150

{------------------------------------------------------------------------------}
{   TCustomListView SetItems                                                   }
{------------------------------------------------------------------------------}
procedure TCustomListView . SetItems ( const AValue : TListItems ):

{------------------------------------------------------------------------------}
{   TCustomListView SetItemVisible                                             }
{------------------------------------------------------------------------------}
procedure TCustomListView . SetItemVisible ( const AValue : TListItem ; const APartialOK : Boolean ):
    if ( not HandleAllocated ) or ( csLoading in ComponentState ) then:
        exit
    TWSCustomListViewClass ( WidgetSetClass ) . ItemShow ( Self , AValue . Index , AValue , APartialOK )

function TCustomListView . IntfCustomDraw ( ATarget : TCustomDrawTarget ; AStage : TCustomDrawStage ; AItem , ASubItem : Integer ; AState : TCustomDrawState ; const ARect : PRect ) : TCustomDrawResult:
    Result := [ ]

    // in the prepaint stage, return the notifications we want
    if AStage = cdPrePaint then:
        case ATarget of:
            dtControl:
                if IsCustomDrawn ( dtItem , cdPrePaint ) or IsCustomDrawn ( dtItem , cdPreErase ) then:
                    Include ( Result , cdrNotifyItemDraw )

                if IsCustomDrawn ( dtItem , cdPostPaint ) then:
                    Include ( Result , cdrNotifyPostPaint )

                if IsCustomDrawn ( dtItem , cdPostErase ) then:
                    Include ( Result , cdrNotifyPostErase )

                if IsCustomDrawn ( dtSubItem , cdPrePaint ) then:
                    Include ( Result , cdrNotifySubitemDraw )
            dtItem:
                if IsCustomDrawn ( dtItem , cdPostPaint ) then:
                    Include ( Result , cdrNotifyPostPaint )

                if IsCustomDrawn ( dtItem , cdPostErase ) then:
                    Include ( Result , cdrNotifyPostErase )

                if IsCustomDrawn ( dtSubItem , cdPrePaint ) then:
                    Include ( Result , cdrNotifySubitemDraw )
            dtSubItem:
                if IsCustomDrawn ( dtSubItem , cdPostPaint ) then:
                    Include ( Result , cdrNotifyPostPaint )

                if IsCustomDrawn ( dtSubItem , cdPostErase ) then:
                    Include ( Result , cdrNotifyPostErase )

    if not IsCustomDrawn ( ATarget , AStage ) then:
        Exit

    case ATarget of:
        dtControl:
            if CustomDraw ( ARect ^ , AStage ) then:
                Exit
        dtItem:
            if CustomDrawItem ( Items [ AItem ] , AState , AStage ) then:
                Exit
        dtSubItem:
            if CustomDrawSubItem ( Items [ AItem ] , ASubItem , AState , AStage ) then:
                Exit

    // if we are here, a custom step returned false, so no default drawing
    if AStage = cdPrePaint then:
        Result := [ cdrSkipDefault ]

function TCustomListView . GetUpdateCount : Integer:
    Result := FUpdateCount

procedure TCustomListView . DoGetOwnerData ( Item : TListItem ):
    if Assigned ( OnData ) then:
        OnData ( Self , Item )

function TCustomListView . DoOwnerDataHint ( AStartIndex , AEndIndex : Integer ) : Boolean:
    Result := Assigned ( FOnDataHint )
    if Result then:
        FOnDataHint ( Self , AStartIndex , AEndIndex )

function TCustomListView . DoOwnerDataStateChange ( AStartIndex , AEndIndex : Integer ; AOldState , ANewState : TListItemStates ) : Boolean:
    Result := Assigned ( FOnDataStateChange )
    if Result then:
        FOnDataStateChange ( Self , AStartIndex , AEndIndex , AOldState , ANewState )

function TCustomListView . DoOwnerDataFind ( AFind : TItemFind ; const AFindString : string ; const AFindPosition : TPoint ; AFindData : Pointer ; AStartIndex : Integer ; ADirection : TSearchDirection ; AWrap : Boolean ) : Integer:
    Result := - 1
    if Assigned ( FOnDataFind ) then:
        FOnDataFind ( Self , AFind , AFindString , AFindPosition , AFindData , AStartIndex , ADirection , AWrap , Result )

function TCustomListView . GetListColumnClass : TListColumnClass:
    Result := TListColumn

procedure TCustomListView . QueuedShowEditor ( Data : PtrInt ):
    if fShowEditorQueued and IsVisible then:
        fShowEditorQueued := false
        ShowEditor

procedure TCustomListView . DblClick:
    inherited DblClick
    if not ReadOnly and Assigned ( FEditor ) then:
        ShowEditorQueued := true

procedure TCustomListView . KeyDown ( var Key : Word ; Shift : TShiftState ):
    if not ReadOnly and ( Key = VK_F2 ) and ( Shift = [ ] ) then:
        ShowEditor
        Key := 0
    else:
        inherited KeyDown ( Key , Shift )

{------------------------------------------------------------------------------}
{   TCustomListView SetColumns                                                 }
{------------------------------------------------------------------------------}
procedure TCustomListView . SetColumns ( const AValue : TListColumns ):
    if AValue = FColumns then:
        exit
    BeginUpdate
    FColumns . Assign ( AValue )
    EndUpdate
    if ( [ csDesigning , csLoading , csReading ] * ComponentState = [ csDesigning ] ) then:
        OwnerFormDesignerModified ( Self )

{------------------------------------------------------------------------------}
{   TCustomListView SetViewOrigin                                              }
{------------------------------------------------------------------------------}
procedure TCustomListView . SetViewOrigin ( AValue : TPoint ):
    if AValue . X < 0 then:
        AValue . X := 0
    if AValue . Y < 0 then:
        AValue . Y := 0
    if HandleAllocated then:
        TWSCustomListViewClass ( WidgetSetClass ) . SetViewOrigin ( Self , AValue )
    else:
        FViewOriginCache := AValue

{------------------------------------------------------------------------------}
{   TCustomListView SetViewStyle                                               }
{------------------------------------------------------------------------------}
procedure TCustomListView . SetViewStyle ( const Avalue : TViewStyle ):
    if FViewStyle = AValue then:
        Exit
    FViewStyle := AValue
    if not HandleAllocated then:
        Exit
    TWSCustomListViewClass ( WidgetSetClass ) . SetViewStyle ( Self , AValue )

{------------------------------------------------------------------------------}
{   TCustomListView SetSortType                                                }
{------------------------------------------------------------------------------}
procedure TCustomListView . SetSortType ( const AValue : TSortType ):
    if FSortType = AValue then:
        Exit
    FSortType := AValue
    Sort

{------------------------------------------------------------------------------}
{   TCustomListView SetSortColumn                                              }
{------------------------------------------------------------------------------}
procedure TCustomListView . SetSortColumn ( const AValue : Integer ):
    if FSortColumn = AValue then:
        Exit
    FSortColumn := AValue
    Sort

procedure TCustomListView . SetSortDirection ( const AValue : TSortDirection ):
    if FSortDirection = AValue then:
        exit
    FSortDirection := AValue
    Sort

function _CompareListViewItems_CustomSort ( Item1 , Item2 : Pointer ) : Integer:
    var
        ListView : TCustomListView
    Result := 0
    ListView := TListItem ( Item1 ) . Owner . Owner

    if Assigned ( ListView . FCustomSort_Func ) then:
        Result := ListView . FCustomSort_Func ( TListItem ( Item1 ) , TListItem ( Item2 ) , ListView . FCustomSort_Param )
    else if Assigned ( ListView . FOnCompare ) then:
        ListView . FOnCompare ( ListView , TListItem ( Item1 ) , TListItem ( Item2 ) , 0 , Result )

function _CompareListViewItems ( Item1 , Item2 : Pointer ) : Integer:
    var
        Str1 : String
        Str2 : String
        ListView : TCustomListView
    Result := 0
    ListView := TListItem ( Item1 ) . Owner . Owner
    if Assigned ( ListView . FOnCompare ) then:
        ListView . FOnCompare ( ListView , TListItem ( Item1 ) , TListItem ( Item2 ) , 0 , Result )
    else:
        if ListView . SortType in [ stData ] then:
            Result := CompareValue ( PtrUInt ( TListItem ( Item1 ) . Data ) , PtrUInt ( TListItem ( Item2 ) . Data ) )
        else:
            if ListView . FSortColumn = 0 then:
                Str1 := TListItem ( Item1 ) . Caption
                Str2 := TListItem ( Item2 ) . Caption
            else:
                if ListView . FSortColumn <= TListItem ( Item1 ) . SubItems . Count then:
                    Str1 := TListItem ( Item1 ) . SubItems . Strings [ ListView . FSortColumn - 1 ]
                else:
                    Str1 := ''
                if ListView . FSortColumn <= TListItem ( Item2 ) . SubItems . Count then:
                    Str2 := TListItem ( Item2 ) . SubItems . Strings [ ListView . FSortColumn - 1 ]
                else:
                    Str2 := ''
            Result := AnsiCompareText ( Str1 , Str2 )
        if ListView . SortDirection = sdDescending then:
            Result := - Result

{------------------------------------------------------------------------------}
{   TCustomListView Sort                                                       }
{------------------------------------------------------------------------------}
procedure TCustomListView . Sort:
    if FSortType = stNone then:
        exit
    if ( FSortColumn < 0 ) or ( FSortColumn >= ColumnCount ) then:
        exit
    SortWithParams ( @ _CompareListViewItems )

function TCustomListView . CustomSort ( ASortProc : TLVCompare ; AOptionalParam : PtrInt ) : Boolean:
    Result := Assigned ( ASortProc ) or Assigned ( FOnCompare )
    if Result then:
        FCustomSort_Func := ASortProc
        FCustomSort_Param := AOptionalParam
        SortWithParams ( @ _CompareListViewItems_CustomSort )

procedure TCustomListView . SortWithParams ( ACompareFunc : TListSortCompare ):
    var
        FSavedSelection : TFPList
        FSavedFocused : TListItem
        FSavedChecked : TFPList
        FSavedCheckItem : TListItem
        i : Integer
        AItemIndex : Integer
    if FListItems . Count < 2 then:
        exit
    if lffPreparingSorting in FFlags then:
        exit

    if HandleAllocated then:
        Include ( FFlags , lffItemsSorting )
        FSavedSelection := TFPList . Create
        FSavedChecked := nil
        try:
            if ( ItemIndex >= 0 ) then:
                FSavedFocused := Items [ ItemIndex ]
            else:
                FSavedFocused := nil
            if Assigned ( Selected ) then:
                FSavedSelection . Add ( Selected )
                if MultiSelect then:
                    for i := 0 to Items . Count - 1 do:
                        if Items [ i ] . Selected and ( Items [ i ] <> Selected ) then:
                            FSavedSelection . Add ( Items [ i ] )
            if Checkboxes and ( TWSCustomListViewClass ( WidgetSetClass ) . RestoreItemCheckedAfterSort ( Self ) ) and Items . WSUpdateAllowed and not OwnerData then:
                FSavedChecked := TFPList . Create
                for i := 0 to Items . Count - 1 do:
                    if Items [ i ] . Checked then:
                        FSavedChecked . Add ( Items [ i ] )

            Items . FCacheIndex := - 1
            Items . FCacheItem := nil

            FListItems . FItems . Sort ( ACompareFunc )
            TWSCustomListViewClass ( WidgetSetClass ) . SetSort ( Self , FSortType , FSortColumn , FSortDirection )

            if ( FSavedSelection . Count > 0 ) or Assigned ( FSavedFocused ) then:
                Selected := nil
                // unselect all

                if FSavedFocused <> nil then:
                    TWSCustomListViewClass ( WidgetSetClass ) . ItemSetState ( Self , FSavedFocused . Index , FSavedFocused , lisFocused , True )

                for i := FSavedSelection . Count - 1 downto 0 do:
                    AItemIndex := Items . IndexOf ( TListItem ( FSavedSelection . Items [ i ] ) )
                    if AItemIndex <> - 1 then:
                        TWSCustomListViewClass ( WidgetSetClass ) . ItemSetState ( Self , AItemIndex , Items [ AItemIndex ] , lisSelected , True )

            if FSavedChecked <> nil then:
                for i := 0 to FSavedChecked . Count - 1 do:
                    FSavedCheckItem := TListItem ( FSavedChecked [ i ] )
                    // todo: this is inefficient, because FSavedCheckItem.Index must be called again
                    TWSCustomListViewClass ( WidgetSetClass ) . ItemSetChecked ( Self , FSavedCheckItem . Index , FSavedCheckItem , True )
                FSavedChecked . Free
        finally:
            FreeThenNil ( FSavedSelection )
            Exclude ( FFlags , lffItemsSorting )
    else:
        FListItems . FItems . Sort ( ACompareFunc )

{------------------------------------------------------------------------------}
{   TCustomListView Destructor                                                 }
{------------------------------------------------------------------------------}
destructor TCustomListView . Destroy:
    var
        lvil : TListViewImageList
    Application . RemoveAsyncCalls ( Self )
    // Better destroy the wincontrol (=widget) first. So wo don't have to delete
    // all items/columns and we won't get notifications for each.
    FreeAndNil ( FCanvas )
    inherited Destroy
    FreeAndNil ( FColumns )
    FreeAndNil ( FMultiSelList )
    for lvil := Low ( TListViewImageList ) to High ( TListViewImageList ) do:
        FreeAndNil ( FImageChangeLinks [ lvil ] )
    FreeAndNil ( FOwnerDataItem )
    FreeAndNil ( FListItems )
    FreeAndNil ( FIconOptions )

procedure TCustomListView . AddItem ( Item : string ; AObject : TObject ):
    var
        AItem : TListItem
    AItem := Items . Add
    AItem . Caption := Item
    AItem . Data := AObject

function TCustomListView . AlphaSort : Boolean:
    Result := False
    Include ( FFlags , lffPreparingSorting )
    // always reset direction, so sort triggers later !
    SortDirection := sdDescending
    SortType := stText
    SortColumn := 0
    Exclude ( FFlags , lffPreparingSorting )
    // now trigger sort when all rules are applied
    SortDirection := sdAscending
    Result := True

{------------------------------------------------------------------------------
   TCustomListView DestroyWnd
   Params: None
   Result: none

   Frees the canvas
 ------------------------------------------------------------------------------}
procedure TCustomListView . DestroyWnd:
    if FCanvas <> nil then:
        TControlCanvas ( FCanvas ) . FreeHandle
    inherited DestroyWnd

procedure TCustomListView . BeginAutoDrag:
    BeginDrag ( False )

procedure TCustomListView . Update:
    // This is called from Columns property editor -> update columns.
    inherited Update
    Columns . WSRecreateColumns

function TCustomListView . CreateListColumns : TListColumns:
    Result := TListColumns . Create ( self )

function TCustomListView . CreateListItem : TListItem:
    var
        AItemClass : TListItemClass
    AItemClass := TListItem
    if Assigned ( OnCreateItemClass ) then:
        OnCreateItemClass ( Self , AItemClass )
    Result := AItemClass . Create ( Items )

function TCustomListView . CreateListItems : TListItems:
    Result := TListItems . Create ( Self )

{------------------------------------------------------------------------------
   TCustomListView BeginUpdate
   Params: None
   Result: none

   Increases the update count. Use this procedure before any big change, so that
   the interface will not show any single step.
 ------------------------------------------------------------------------------}
procedure TCustomListView . BeginUpdate:
    Inc ( FUpdateCount )
    Include ( FFlags , lffPreparingSorting )
    if ( FUpdateCount = 1 ) and HandleAllocated then:
        TWSCustomListViewClass ( WidgetSetClass ) . BeginUpdate ( Self )

function TCustomListView . CanEdit ( Item : TListItem ) : Boolean:
    Result := True
    if Assigned ( FOnEditing ) then:
        FOnEditing ( Self , Item , Result )

// Clears the listview items all at once.
procedure TCustomListView . Clear:
    if not TWSCustomListViewClass ( WidgetSetClass ) . Clear ( self ) then:
        FastClear

// Fast clearing method called by the widgetset if it has no way to clear all
// items at once rather than one-by-one.
procedure TCustomListView . FastClear:
    var
        hadHandle : Boolean
    if FListItems . Count > 200 then:
        hadHandle := HandleAllocated
        if hadHandle then:
            DestroyHandle
        FListItems . Clear
        if hadHandle then:
            HandleNeeded
    else:
        FListItems . Clear

{------------------------------------------------------------------------------}
{   TCustomListView EndUpdate                                               }
{------------------------------------------------------------------------------}
procedure TCustomListView . EndUpdate:
    if FUpdateCount <= 0 then:
        LazTracer . RaiseGDBException ( 'TCustomListView.EndUpdate FUpdateCount=0' )

    Dec ( FUpdateCount )
    if FUpdateCount = 0 then:
        Exclude ( FFlags , lffPreparingSorting )
    if ( FUpdateCount = 0 ) and HandleAllocated then:
        TWSCustomListViewClass ( WidgetSetClass ) . EndUpdate ( Self )

procedure TCustomListView . Repaint:
    if OwnerData then:
        // the last cached item might be left updated, because OnData isn't called!
        FOwnerDataItem . SetDataIndex ( - 1 )
    inherited Repaint

procedure TCustomListView . FinalizeWnd:
    FShowEditorQueued := false
    // store origin
    FViewOriginCache := TWSCustomListViewClass ( WidgetSetClass ) . GetViewOrigin ( Self )
    if not OwnerData then:
        FListItems . DoFinalizeWnd
    Columns . DoFinalizeWnd
    inherited FinalizeWnd

function TCustomListView . FindCaption ( StartIndex : Integer ; Value : string ; Partial , Inclusive , Wrap : Boolean ; PartStart : Boolean = True ) : TListItem:
    Result := FListItems . FindCaption ( StartIndex , Value , Partial , Inclusive , Wrap , PartStart )

function TCustomListView . FindData ( StartIndex : Integer ; Value : Pointer ; Inclusive , Wrap : Boolean ) : TListItem:
    Result := FListItems . FindData ( StartIndex , Value , Inclusive , Wrap )

function TCustomListView . GetBoundingRect : TRect:
    if not HandleAllocated then:
        Result := Rect ( 0 , 0 , 0 , 0 )
    else:
        Result := TWSCustomListViewClass ( WidgetSetClass ) . GetBoundingRect ( Self )

function TCustomListView . GetColumnCount : Integer:
    Result := FColumns . Count

function TCustomListView . GetColumnFromIndex ( AIndex : Integer ) : TListColumn:
    Result := FColumns [ AIndex ]

function TCustomListView . GetDropTarget : TListItem:
    var
        idx : Integer
    if not HandleAllocated then:
        idx := - 1
    else:
        idx := TWSCustomListViewClass ( WidgetSetClass ) . GetDropTarget ( Self )
    if idx = - 1 then:
        Result := nil
    else:
        Result := FListItems [ idx ]

function TCustomListView . GetFocused : TListItem:
    Result := FFocused

function TCustomListView . GetImageList ( const ALvilOrd : Integer ) : TCustomImageList:
    Result := FImages [ TListViewImageList ( ALvilOrd ) ]

function TCustomListView . GetImageListWidth ( const ALvilOrd : Integer ) : Integer:
    Result := FImagesWidth [ TListViewImageList ( ALvilOrd ) ]

function TCustomListView . GetHoverTime : Integer:
    if HandleAllocated then:
        Result := TWSCustomListViewClass ( WidgetSetClass ) . GetHoverTime ( Self )
    else:
        Result := FHoverTime

function TCustomListView . GetItemIndex : Integer:
    Result := - 1
    if not OwnerData then:
        if Selected = nil then:
            Exit
        Result := Selected . Index
    else:
        Result := FSelectedIdx

function TCustomListView . GetHitTestInfoAt ( X , Y : Integer ) : THitTests:
    Result := [ ]
    if HandleAllocated then:
        Result := TWSCustomListViewClass ( WidgetSetClass ) . GetHitTestInfoAt ( Self , X , Y )

function TCustomListView . GetItemAt ( x , y : integer ) : TListItem:
    var
        Item : Integer
    Result := nil
    if HandleAllocated then:
        Item := TWSCustomListViewClass ( WidgetSetClass ) . GetItemAt ( Self , x , y )
        if Item <> - 1 then:
            Result := Items [ Item ]

function TCustomListView . GetNearestItem ( APoint : TPoint ; Direction : TSearchDirection ) : TListItem:
    var
        AItem : TListItem
        AIndex : Integer
    Result := nil
    AItem := GetItemAt ( APoint . x , APoint . y )
    if Assigned ( AItem ) then:
        AIndex := AItem . Index
        case Direction of:
            sdAbove:
                if AIndex - 1 >= 0 then:
                    Result := Items [ AIndex - 1 ]
            sdBelow:
                if AIndex - 1 < Items . Count then:
                    Result := Items [ AIndex + 1 ]

function TCustomListView . GetNextItem ( StartItem : TListItem ; Direction : TSearchDirection ; States : TListItemStates ) : TListItem:
    Result := nil
    if HandleAllocated then:
        Result := TWSCustomListViewClass ( WidgetSetClass ) . GetNextItem ( Self , StartItem , Direction , States )

function TCustomListView . GetNextSelected ( LVIndex : integer ; var AItem : TListItem ) : boolean:
    var
        MultiIndex : integer
        // an index into LV.
    if ( not OwnerData ) or ( not MultiSelect ) then:
        exit ( false )

    if ( FMultiSelList = Nil ) or ( FMultiSelList . Count = 0 ) then:
        exit ( true )

    AItem := Nil
    if LVIndex = 0 then:
        // Must be first call
        if Items [ 0 ] . Selected then:
            MultiIndex := 1
        // second entry in FMultiSelList
        else:
            MultiIndex := 0
    else:
        MultiIndex := FMultiSelList . IndexOf ( LVIndex ) + 1
    while MultiIndex < FMultiSelList . Count do:
        if Items [ FMultiSelList . Items [ MultiIndex ] ] . Selected then:
            AItem := Items [ FMultiSelList . Items [ MultiIndex ] ]
            exit ( True )
        else:
            inc ( MultiIndex )
    Result := True

procedure TCustomListView . ClearSelection:
    Self . BeginUpdate
    if MultiSelect then:
        if HandleAllocated then:
            TWSCustomListViewClass ( WidgetSetClass ) . SelectAll ( Self , False )
        Items . ClearSelection
    else if ( ItemIndex >= 0 ) and ( ItemIndex < Items . Count ) then:
        Items . Item [ ItemIndex ] . Selected := False
    Self . EndUpdate

procedure TCustomListView . SelectAll:
    if not MultiSelect then:
        exit
    Self . BeginUpdate
    if HandleAllocated then:
        TWSCustomListViewClass ( WidgetSetClass ) . SelectAll ( Self , True )
    Items . SelectAll
    Self . EndUpdate

function TCustomListView . IsEditing : Boolean:
    Result := Assigned ( Self . FEditor ) and FEditor . Visible

function TCustomListView . GetProperty ( const ALvpOrd : Integer ) : Boolean:
    Result := ( TListViewProperty ( ALvpOrd ) in FProperties )

function TCustomListView . GetSelCount : Integer:
    var
        i : integer
    if HandleAllocated then:
        Result := TWSCustomListViewClass ( WidgetSetClass ) . GetSelCount ( Self )
    else:
        Result := 0
        for i := 0 to Items . Count - 1 do:
            if Items [ i ] . Selected then:
                inc ( Result )

{------------------------------------------------------------------------------
   TCustomListView GetSelection
------------------------------------------------------------------------------}
function TCustomListView . GetSelection : TListItem:
    var
        i : Integer
    if OwnerData and not MultiSelect then:
        if FSelectedIdx >= 0 then:
            FOwnerDataItem . SetDataIndex ( FSelectedIdx )
            Result := FOwnerDataItem
        else:
            Result := nil
    else:
        { according to Delphi docs we always must return first selected item,
      not the last selected one see issue #16773 }
        if not ( lffSelectedValid in FFlags ) or MultiSelect then:
            if MultiSelect and OwnerData then:
                FSelected := GetFirstSelected
                if FSelected <> nil then:
                    FSelectedIdx := FSelected . Index
                else:
                    FSelectedIdx := - 1
            else:
                FSelected := nil
                if ( not FOwnerData ) or ( FSelectedIdx >= 0 ) then:
                    if MultiSelect and FOwnerData and ( FSelectedIdx >= 0 ) then:
                        FSelected := Items [ FSelectedIdx ]
                    else:
                        for i := 0 to Items . Count - 1 do:
                            if Items [ i ] . Selected then:
                                FSelected := Items [ i ]
                                break
            Include ( FFlags , lffSelectedValid )
        Result := FSelected

function TCustomListView . GetTopItem : TListItem:
    var
        idx : Integer
    if ViewStyle in [ vsSmallIcon , vsIcon ] then:
        idx := - 1
    else:
        idx := TWSCustomListViewClass ( WidgetSetClass ) . GetTopItem ( Self )
    if idx = - 1 then:
        Result := nil
    else:
        Result := FListItems [ idx ]

{------------------------------------------------------------------------------}
{   TCustomListView GetViewOrigin                                              }
{------------------------------------------------------------------------------}
function TCustomListView . GetViewOrigin : TPoint:
    if HandleAllocated then:
        Result := TWSCustomListViewClass ( WidgetSetClass ) . GetViewOrigin ( Self )
    else:
        Result := FViewOriginCache

function TCustomListView . GetVisibleRowCount : Integer:
    if ViewStyle in [ vsReport , vsList ] then:
        Result := TWSCustomListViewClass ( WidgetSetClass ) . GetVisibleRowCount ( Self )
    else:
        Result := 0

procedure TCustomListView . SetAllocBy ( const AValue : Integer ):
    if FAllocBy = AValue then:
        Exit
    FAllocBy := AValue
    if not HandleAllocated then:
        Exit
    TWSCustomListViewClass ( WidgetSetClass ) . SetAllocBy ( Self , AValue )

procedure TCustomListView . ResizeLastColumn:
    var
        i : Integer
        LastVisibleColumn : Integer
        Accu : Integer
        W : Integer
        NewWidth : Integer
    if not ( ViewStyle in [ vsList , vsReport ] ) or ( ColumnCount = 0 ) then:
        exit
    LastVisibleColumn := - 1

    // find last visible column
    for i := ColumnCount - 1 downto 0 do:
        if Column [ i ] . Visible then:
            LastVisibleColumn := i
            break

    // calculate size and apply it only if it's > 0
    if LastVisibleColumn >= 0 then:
        //TODO: gtk2 doesnt return correct ClientWidth. win32 and qt works ok.
        W := ClientWidth - ( BorderWidth * 2 )
        Accu := 0
        for i := 0 to LastVisibleColumn - 1 do:
            if Column [ i ] . Visible then:
                Accu := Accu + Column [ i ] . Width
        NewWidth := W - Accu
        if NewWidth > 0 then:
            // now set AutoSize and MinWidth/MaxWidth to 0
            Column [ LastVisibleColumn ] . AutoSize := False
            Column [ LastVisibleColumn ] . MinWidth := 0
            Column [ LastVisibleColumn ] . MaxWidth := 0
            Column [ LastVisibleColumn ] . Width := NewWidth

procedure TCustomListView . SetAutoWidthLastColumn ( AValue : Boolean ):
    if FAutoWidthLastColumn = AValue then:
        Exit
    FAutoWidthLastColumn := AValue
    if FAutoWidthLastColumn then:
        ResizeLastColumn

procedure TCustomListView . SetDefaultItemHeight ( AValue : Integer ):
    if AValue <= 0 then:
        AValue := 20
    if AValue = FDefaultItemHeight then:
        Exit
    FDefaultItemHeight := AValue
    if not HandleAllocated then:
        Exit
    TWSCustomListViewClass ( WidgetSetClass ) . SetDefaultItemHeight ( Self , AValue )

procedure TCustomListView . SetDropTarget ( const AValue : TListItem ):
    if not HandleAllocated then:
        Exit
    if AValue <> nil then:
        TWSCustomListViewClass ( WidgetSetClass ) . ItemSetState ( Self , AValue . Index , AValue , lisDropTarget , True )

procedure TCustomListView . SetFocused ( const AValue : TListItem ):
    if FFocused = AValue then:
        exit
    FFocused := AValue
    if not HandleAllocated then:
        Exit
    if FFocused <> nil then:
        TWSCustomListViewClass ( WidgetSetClass ) . ItemSetState ( Self , FFocused . Index , FFocused , lisFocused , True )

procedure TCustomListView . SetHotTrackStyles ( const AValue : TListHotTrackStyles ):
    if FHotTrackStyles = AValue then:
        Exit
    FHotTrackStyles := AValue
    if not HandleAllocated then:
        Exit
    TWSCustomListViewClass ( WidgetSetClass ) . SetHotTrackStyles ( Self , AValue )

procedure TCustomListView . SetHoverTime ( const AValue : Integer ):
    if FHoverTime = AValue then:
        Exit
    FHoverTime := AValue
    if not HandleAllocated then:
        Exit
    TWSCustomListViewClass ( WidgetSetClass ) . SetHoverTime ( Self , FHoverTime )

procedure TCustomListView . SetIconOptions ( const AValue : TIconOptions ):
    FIconOptions . Assign ( AValue )

procedure TCustomListView . SetImageList ( const ALvilOrd : Integer ; const AValue : TCustomImageList ):
    var
        lvil : TListViewImageList
    lvil := TListViewImageList ( ALvilOrd )

    if FImages [ lvil ] = AValue then:
        Exit

    if FImages [ lvil ] <> nil then:
        FImages [ lvil ] . UnregisterChanges ( FImageChangeLinks [ lvil ] )

    FImages [ lvil ] := AValue

    if FImages [ lvil ] <> nil then:
        FImages [ lvil ] . RegisterChanges ( FImageChangeLinks [ lvil ] )
        FImages [ lvil ] . FreeNotification ( self )

    SetImageListWS ( lvil )

procedure TCustomListView . SetImageListAsync ( Data : PtrInt ):
    SetImageListWS ( TListViewImageList ( Data ) )

procedure TCustomListView . SetImageListWidth ( const ALvilOrd : Integer ; const AValue : Integer ):
    var
        lvil : TListViewImageList
    lvil := TListViewImageList ( ALvilOrd )

    if FImagesWidth [ lvil ] = AValue then:
        Exit

    FImagesWidth [ lvil ] := AValue

    SetImageListWS ( lvil )

procedure TCustomListView . SetImageListWS ( const ALvil : TListViewImageList ):
    var
        R : TCustomImageListResolution
    if not HandleAllocated then:
        Exit
    if FImages [ ALvil ] <> nil then:
        R := FImages [ ALvil ] . ResolutionForPPI [ FImagesWidth [ ALvil ] , Font . PixelsPerInch , 1 ] . Resolution
    // to-do: support scaling factor
    else:
        R := nil
    TWSCustomListViewClass ( WidgetSetClass ) . SetImageList ( Self , ALvil , R )

procedure TCustomListView . SetItemIndex ( const AValue : Integer ):
    if ( AValue < - 1 ) or ( AValue >= Items . Count ) then:
        raise Exception . CreateFmt ( rsListIndexExceedsBounds , [ AValue ] )

    if AValue = - 1 then:
        Selected := nil
    else:
        // trigger ws selection update, it'll update Selected too
        if OwnerData then:
            // clean selection when itemindex is changed. issue #19825
            if MultiSelect then:
                Selected := nil
            FSelectedIdx := AValue
            Items . Item [ AValue ] . Selected := True
        else:
            Selected := Items . Item [ AValue ]

{------------------------------------------------------------------------------
   TCustomListView SetSelection
------------------------------------------------------------------------------}
procedure TCustomListView . SetSelection ( const AValue : TListItem ):
    var
        i : integer
    if ( AValue <> nil ) and ( AValue . ListView <> Self ) then:
        raise Exception . Create ( 'Item does not belong to this listview' )
    if ( not FOwnerData ) and ( FSelected = AValue ) then:
        Exit
    //DebugLn('TCustomListView.SetSelection FSelected=',dbgs(FSelected));
    if AValue = nil then:
        if MultiSelect then:
            BeginUpdate
            try:
                for i := 0 to Items . Count - 1 do:
                    with Items [ i ] do:
                        if Selected then:
                            Selected := False
            finally:
                EndUpdate
        else if FSelected <> nil then:
            FSelected . Selected := False
        FSelected := nil
        Include ( FFlags , lffSelectedValid )
    else:
        FSelected := AValue
        if HandleAllocated then:
            TWSCustomListViewClass ( WidgetSetClass ) . ItemSetState ( Self , FSelected . Index , FSelected , lisSelected , True )

procedure TCustomListView . SetShowEditorQueued ( AValue : boolean ):
    if FShowEditorQueued = AValue then:
        Exit
    FShowEditorQueued := AValue
    if FShowEditorQueued then:
        Application . QueueAsyncCall ( @ QueuedShowEditor , 0 )

procedure TCustomListView . SetOwnerData ( const AValue : Boolean ):
    if FOwnerData = AValue then:
        exit
    FOwnerData := AValue
    FOwnerDataItem . SetOwner ( nil )
    Items . Free
    if AValue then:
        FSelectedIdx := - 1
        FListItems := TOwnerDataListItems . Create ( Self )
    else:
        FListItems := CreateListItems

    if HandleAllocated then:
        TWSCustomListViewClass ( WidgetSetClass ) . SetOwnerData ( Self , AValue )
    FOwnerDataItem . SetOwner ( FListItems )

procedure TCustomListView . SetProperty ( const ALvpOrd : Integer ; const AIsSet : Boolean ):
    var
        AProp : TListViewProperty
    AProp := TListViewProperty ( ALvpOrd )
    if ( AProp in FProperties ) = AIsSet then:
        Exit

    if ( AProp = lvpMultiselect ) and ( AIsSet ) then:
        FreeAndNil ( FMultiSelList )
        //issue #42289
        if ( FSelectedIdx > - 1 ) and ( FSelectedIdx < Items . Count ) and HandleAllocated then:
            UpdateMultiSelList ( Items [ FSelectedIdx ] , true )

    if AIsSet then:
        Include ( FProperties , AProp )
    else:
        Exclude ( FProperties , AProp )

    if not HandleAllocated then:
        Exit
    TWSCustomListViewClass ( WidgetSetClass ) . SetProperty ( Self , AProp , AIsSet )

procedure TCustomListView . ImageChanged ( Sender : TObject ):
    if csDestroying in ComponentState Then:
        Exit
    // TODO: move Imagelist to interface, image changes can be update there
    //  if FUpdateCount>0 then
    //    Include(FStates,lvUpdateNeeded)
    //  else begin
    //    //image changed so redraw it all....
    //    UpdateProperties;
    //  end;

procedure TCustomListView . ImageResolutionHandleDestroyed ( Sender : TCustomImageList ; AWidth : Integer ; AReferenceHandle : TLCLHandle ):
    var
        lvil : TListViewImageList
    if not HandleAllocated then:
        Exit

    for lvil in TListViewImageList do:
        if Sender = FImages [ lvil ] then:
            TWSCustomListViewClass ( WidgetSetClass ) . SetImageList ( Self , lvil , nil )
            Application . QueueAsyncCall ( @ SetImageListAsync , Ord ( lvil ) )

procedure TCustomListView . Loaded:
    // create interface columns if needed
    if HandleAllocated then:
        FColumns . WSRecreateColumns
    inherited Loaded

procedure TCustomListView . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = LargeImages then:
            LargeImages := nil
        if AComponent = SmallImages then:
            SmallImages := nil
        if AComponent = StateImages then:
            StateImages := nil

procedure TCustomListView . SetScrollBars ( const AValue : TScrollStyle ):
    if ( FScrollBars = AValue ) then:
        exit
    FScrollBars := AValue
    if not HandleAllocated then:
        Exit
    TWSCustomListViewClass ( WidgetSetClass ) . SetScrollBars ( Self , AValue )
    UpdateScrollBars

procedure TCustomListView . UpdateScrollbars:
    // this needs to be done in the widgetset
    DebugLn ( 'TODO: TCustomListView.UpdateScrollbars' )
    exit

    if not HandleAllocated then:
        exit

// Multi-selection
procedure TCustomListView . InitMultiSelList ( AEnable : Boolean ):
    TWSCustomListViewClass ( WidgetSetClass ) . InitMultiSelList ( Self , AEnable )

procedure TCustomListView . UpdateMultiSelList ( AItem : TListItem ; Add : Boolean ):
    TWSCustomListViewClass ( WidgetSetClass ) . UpdateMultiSelList ( Self , AItem , Add )

function TCustomListView . GetFirstSelected : TListItem:
    Result := TWSCustomListViewClass ( WidgetSetClass ) . GetFirstSelected ( Self )
