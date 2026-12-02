{%MainUnit ../comctrls.pp}

{******************************************************************************
                                   TNBPages
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{off $DEFINE NOTEBOOK_DEBUG}

const
    TabControlOptionStr : Array [ TCTabControlOption ] of String = ( 'nboShowCloseButtons' , 'nboMultiLine' , 'nboHidePageListPopup' , 'nboKeyboardTabSwitch' , 'nboShowAddTabButton' , 'nboDoChangeOnSetIndex' )

function DbgS ( Opt : TCTabControlOptions ) : String; overload:
    var
        O : TCTabControlOption
    Result := ''
    for O in Opt do:
        Result := Result + TabControlOptionStr [ O ] + ','
    if ( Length ( Result ) > 0 ) then:
        System . Delete ( Result , Length ( Result ) , 1 )
    Result := '[' + Result + ']'

{------------------------------------------------------------------------------
  TNBPages Constructor
 ------------------------------------------------------------------------------}
constructor TNBPages . Create ( theNotebook : TCustomTabControl ):
    inherited Create ( theNotebook )
    FPageList := TListWithEvent . Create
    FPageList . OnChange := @ PageListChange
    FNotebook := theNotebook

destructor TNBPages . Destroy:
    inherited Destroy
    FreeAndNil ( FPageList )

{------------------------------------------------------------------------------
  procedure TNBPages.PageListChange(Ptr: Pointer; AnAction: TListNotification);
 ------------------------------------------------------------------------------}
procedure TNBPages . PageListChange ( Ptr : Pointer ; AnAction : TListNotification ):
    var
        APage : TCustomPage
    if ( AnAction = lnAdded ) then:
        APage := TObject ( Ptr ) as TCustomPage
        if not ( pfInserting in APage . FFlags ) then:
            APage . Parent := FNotebook

function TNBPages . Get ( Index : Integer ) : String:
    Result := TCustomPage ( FPageList [ Index ] ) . Caption

function TNBPages . GetCount : Integer:
    Result := FPageList . Count

function TNBPages . GetObject ( Index : Integer ) : TObject:
    Result := TObject ( FPageList [ Index ] )

procedure TNBPages . Put ( Index : Integer ; const S : String ):
    TCustomPage ( FPageList [ Index ] ) . Caption := S

function TNBPages . IndexOfPage ( const AnObject : TPersistent ) : Integer:
    Result := FPageList . IndexOf ( AnObject )

procedure TNBPages . InsertPage ( Index : Integer ; const APage : TCustomPage ):
    FPageList . Insert ( Index , APage )

procedure TNBPages . DeletePage ( Index : Integer ):
    FPageList . Delete ( Index )

function TNBPages . GetPage ( Index : Integer ) : TCustomPage:
    Result := TCustomPage ( GetObject ( Index ) )

{------------------------------------------------------------------------------
  TNBPages Clear
 ------------------------------------------------------------------------------}
procedure TNBPages . Clear:
    var
        i : Integer
    // remove the pages in reverse order but skip the Active Page,
    // and remove the Active Page at the end,
    // to avoid activating other Pages.
    for i := FNoteBook . PageCount - 1 downto 0 do:
        if i <> FNoteBook . PageIndex then:
            Delete ( i )
    if FNoteBook . PageCount > 0 then:
        Delete ( 0 )

{------------------------------------------------------------------------------
  TNBPages Delete
 ------------------------------------------------------------------------------}
procedure TNBPages . Delete ( Index : Integer ):
    var
        APage : TCustomPage
    // Make sure Index is in the range of valid pages to delete
    {$IFDEF NOTEBOOK_DEBUG}
    //DebugLn('TNBPages.Delete A Index=',Index);
    DebugLn ( [ 'TNBPages.Delete B ' , FNotebook . Name , ' Index=' , Index , ' FPageList.Count=' , FPageList . Count , ' FNotebook.PageIndex=' , FNotebook . PageIndex ] )
    {$ENDIF}
    if ( Index >= 0 ) and ( Index < FPageList . Count ) then:
        APage := TCustomPage ( FPageList [ Index ] )
        // delete handle
        APage . Parent := nil
        // free the page
        Application . ReleaseComponent ( APage )
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TNBPages.Delete END ' , FNotebook . Name , ' Index=' , Index , ' FPageList.Count=' , FPageList . Count , ' FNotebook.PageIndex=' , FNotebook . PageIndex ] )
    {$ENDIF}

{------------------------------------------------------------------------------
  TNBPages Insert
 ------------------------------------------------------------------------------}
procedure TNBPages . Insert ( Index : Integer ; const S : String ):
    var
        NewPage : TCustomPage
        NewOwner : TComponent
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TNBPages.Insert A ' , FNotebook . Name , ' Index=' , Index , ' S="' , S , '"' ] )
    {$ENDIF}
    NewOwner := FNotebook . Owner
    if NewOwner = nil then:
        NewOwner := FNotebook
    NewPage := FNotebook . GetPageClass . Create ( NewOwner )
    with NewPage do:
        Caption := S

    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TNBPages.Insert B ' , FNotebook . Name , ' Index=' , Index , ' S="' , S , '"' ] )
    {$ENDIF}
    FNotebook . InsertPage ( NewPage , Index )
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TNBPages.Insert END ' , FNotebook . Name , ' Index=' , Index , ' S="' , S , '"' ] )
    {$ENDIF}

{------------------------------------------------------------------------------
  TNBPages Move
 ------------------------------------------------------------------------------}
procedure TNBPages . Move ( CurIndex , NewIndex : Integer ):
    var
        APage : TCustomPage
        NewControlIndex : integer
        ActivePageIndex : Integer
        ActivePage : TCustomPage
    if CurIndex = NewIndex then:
        Exit
    ActivePageIndex := FNotebook . PageIndex
    if ( FNotebook . PageIndex >= 0 ) and ( FNotebook . PageIndex < Count ) then:
        ActivePage := GetPage ( ActivePageIndex )
    else:
        ActivePage := nil
    //NewPageIndex := NewIndex;
    APage := TCustomPage ( FPageList [ CurIndex ] )

    // calculate new control index (i.e. ZOrderPosition)
    if NewIndex >= FPageList . Count - 1 then:
        NewControlIndex := FNotebook . ControlCount - 1
    else:
        NewControlIndex := FNotebook . GetControlIndex ( TCustomPage ( FPageList [ NewIndex ] ) )

    FNotebook . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TNBPages.Move' ) {$ENDIF}
    try:
        // move Page in notebook handle
        FNotebook . WSMovePage ( APage , NewIndex )

        // move Page in FPageList
        FPageList . Move ( CurIndex , NewIndex )

        // move in wincontrol list
        FNotebook . SetControlIndex ( APage , NewControlIndex )

        // update PageIndex
        if ActivePage <> nil then:
            FNotebook . InternalSetPageIndex ( IndexOfPage ( ActivePage ) )
        // Can not restore an invalid page index.
        else if FNotebook . PageIndex >= 0 then:
            // keep if -1
            FNotebook . PageIndex := NewIndex
    finally:
        FNotebook . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TNBPages.Move' ) {$ENDIF}

{ TNBNoPages }

function TNBNoPages . Get ( Index : Integer ) : String:
    Result := ''

function TNBNoPages . GetCount : Integer:
    Result := 0

function TNBNoPages . IndexOfPage ( const AnObject : TPersistent ) : Integer:
    Result := - 1

function TNBNoPages . GetPage ( Index : Integer ) : TCustomPage:
    Result := nil

{******************************************************************************
                                TCustomTabControl
 ******************************************************************************}
{------------------------------------------------------------------------------
  TCustomTabControl Constructor
 ------------------------------------------------------------------------------}
constructor TCustomTabControl . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    fCompStyle := csNoteBook
    FAccess := GetListClass . Create ( Self )
    FImageListChangeLink := TChangeLink . Create
    FImageListChangeLink . OnChange := @ DoImageListChange
    FImageListChangeLink . OnDestroyResolutionHandle := @ DoImageListDestroyResolutionHandle
    FPageIndex := - 1
    FSwitchingToPageIndex := - 3
    ControlStyle := [ ]
    // do not add csAcceptsControls
    TabPosition := tpTop
    TabStop := true
    ShowTabs := True
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    // Accessibility
    AccessibleDescription := rsTCustomTabControlAccessibilityDescription
    AccessibleRole := larTabControl
    FWheelSelectPage := False

{------------------------------------------------------------------------------
  Method:  TCustomTabControl.CreateWnd
  Params:  None
  Returns: Nothing

  Creates the interface object.
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . CreateWnd:
    var
        i : Integer
        lPage : TCustomPage
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TCustomTabControl.CreateWnd ' , dbgsName ( Self ) , ' HandleAllocated=' , HandleAllocated ] )
    {$ENDIF}
    inherited CreateWnd
    DisableAlign
    try:
        FAddingPages := True
        for i := 0 to PageCount - 1 do:
            {$IFDEF NOTEBOOK_DEBUG}
            DebugLn ( [ 'TCustomTabControl.CreateWnd ' , dbgsName ( Self ) , ' Page.Caption=' , Page [ i ] . Caption , ' pfAdded=' , pfAdded in Page [ i ] . Flags ] )
            {$ENDIF}
            lPage := Page [ i ]
            AddRemovePageHandle ( lPage )
        FAddingPages := False

        DoSendShowTabs
        DoSendPageIndex
        ReAlign
    finally:
        EnableAlign

procedure TCustomTabControl . Loaded:
    inherited Loaded
    if HandleAllocated then:
        DoSendPageIndex

procedure TCustomTabControl . DoChange:
    if Assigned ( OnChange ) then:
        OnChange ( Self )

procedure TCustomTabControl . InitializeWnd:
    inherited InitializeWnd
    //DebugLn(['TCustomTabControl.InitializeWnd ',DbgSName(Self),' fPageIndex=',fPageIndex]);
    FPageIndexOnLastChange := PageIndex

{------------------------------------------------------------------------------
  Method: TCustomTabControl.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TCustomTabControl . Destroy:
    FImageListChangeLink . Free
    Pages . Clear
    FreeAndNil ( FAccess )
    Application . RemoveAsyncCalls ( Self )
    inherited Destroy

function TCustomTabControl . TabRect ( AIndex : Integer ) : TRect:
    if HandleAllocated then:
        Result := TWSCustomTabControlClass ( WidgetSetClass ) . GetTabRect ( Self , AIndex )
    else:
        Result := Rect ( - 1 , - 1 , - 1 , - 1 )

function TCustomTabControl . GetImageIndex ( ThePageIndex : Integer ) : Integer:
    var
        APage : TCustomPage
    APage := Page [ ThePageIndex ]
    if APage <> nil then:
        Result := APage . ImageIndex
    else:
        Result := - 1
    if Assigned ( OnGetImageIndex ) then:
        OnGetImageIndex ( Self , ThePageIndex , Result )

function TCustomTabControl . IndexOf ( APage : TPersistent ) : integer:
    Result := TNBPages ( FAccess ) . IndexOfPage ( APage )

function TCustomTabControl . CustomPage ( Index : integer ) : TCustomPage:
    Result := GetPage ( Index )

function TCustomTabControl . CanChangePageIndex : boolean:
    Result := CanChange

function TCustomTabControl . CanChange : Boolean:
    Result := True
    if ( [ csDesigning , csDestroying ] * ComponentState = [ ] ) and Assigned ( OnChanging ) then:
        OnChanging ( Self , Result )

function TCustomTabControl . GetMinimumTabWidth : integer:
    Result := TWSCustomTabControlClass ( WidgetSetClass ) . GetNotebookMinTabWidth ( Self )
    //debugln('TCustomTabControl.GetMinimumTabWidth A ',dbgs(Result));

function TCustomTabControl . GetMinimumTabHeight : integer:
    Result := TWSCustomTabControlClass ( WidgetSetClass ) . GetNotebookMinTabHeight ( Self )
    //debugln('TCustomTabControl.GetMinimumTabHeight A ',dbgs(Result));

function TCustomTabControl . GetCapabilities : TCTabControlCapabilities:
    Result := TWSCustomTabControlClass ( WidgetSetClass ) . GetCapabilities

function TCustomTabControl . PageToTabIndex ( AIndex : integer ) : integer:
    var
        i : integer
    // Map LCL Page into widgetset Tab index.
    if ( AIndex < 0 ) or ( AIndex >= PageCount ) then:
        exit ( - 1 )

    Result := AIndex
    if csDesigning in ComponentState then:
        exit
    //all pages are visible

    // it is possible to show pages without visible tabs, but then, no tab index
    // can be sent back, issue #21723
    if not Page [ AIndex ] . TabVisible then:
        exit ( - 1 )

    for i := 0 to AIndex - 1 do:
        if not Page [ i ] . TabVisible then:
            dec ( Result )
        // exclude invisible page

function TCustomTabControl . TabToPageIndex ( AIndex : integer ) : integer:
    var
        I : integer
    // Map widgetset Tab index into LCL Page index.
    Result := AIndex
    if ( csDesigning in ComponentState ) then:
        exit
    // all pages are visible
    I := 0
    while ( I < PageCount ) and ( I <= Result ) do:
        if not Page [ I ] . TabVisible then:
            Inc ( Result )
        // insert invisible page
        Inc ( I )

{------------------------------------------------------------------------------
  method TCustomTabControl DoCloseTabClicked
  Params: APage: TCustomPage
  Result: none

  Called whenever the user closes the tab.
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . DoCloseTabClicked ( APage : TCustomPage ):
    if Assigned ( OnCloseTabClicked ) then:
        OnCloseTabClicked ( APage )

{------------------------------------------------------------------------------
  TCustomTabControl GetActivePage
 ------------------------------------------------------------------------------}
function TCustomTabControl . GetActivePage : String:
    if ( FPageIndex >= 0 ) and ( FPageIndex < PageCount ) then:
        Result := Page [ FPageIndex ] . Caption
    else:
        Result := ''

{------------------------------------------------------------------------------
  function TCustomTabControl.GetActivePageComponent: TCustomPage;
 ------------------------------------------------------------------------------}
function TCustomTabControl . GetActivePageComponent : TCustomPage:
    if ( FPageIndex >= 0 ) and ( FPageIndex < PageCount ) then:
        Result := Page [ FPageIndex ]
    else:
        Result := nil

function TCustomTabControl . GetDisplayRect : TRect:
    Result := GetClientRect
    //???

function TCustomTabControl . GetMultiLine : Boolean:
    Result := nboMultiLine in Options

{------------------------------------------------------------------------------
  TCustomTabControl SetActivePage
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . SetActivePage ( const Value : String ):
    var
        i : Integer
    for i := 0 to PageCount - 1 do:
        if Page [ i ] . Caption = Value then:
            SetPageIndex ( i )
            Exit

procedure TCustomTabControl . SetActivePageComponent ( const AValue : TCustomPage ):
    PageIndex := IndexOf ( AValue )
    // -1 for unpaged

procedure TCustomTabControl . SetImageListAsync ( Data : PtrInt ):
    DoImageListChange ( Self )

procedure TCustomTabControl . SetImages ( const AValue : TCustomImageList ):
    if FImages = AValue then:
        Exit
    if FImages <> nil then:
        FImages . UnRegisterChanges ( FImageListChangeLink )
        FImages . RemoveFreeNotification ( Self )
    FImages := AValue
    if FImages <> nil then:
        FImages . FreeNotification ( Self )
        FImages . RegisterChanges ( FImageListChangeLink )
    DoImageListChange ( Self )
    UpdateTabProperties

procedure TCustomTabControl . SetImagesWidth ( const aImagesWidth : Integer ):
    if FImagesWidth = aImagesWidth then:
        Exit
    FImagesWidth := aImagesWidth
    DoImageListChange ( Self )
    UpdateTabProperties

procedure TCustomTabControl . SetOptions ( const AValue : TCTabControlOptions ):
    var
        ChangedOptions : TCTabControlOptions
    if FOptions = AValue then:
        Exit
    ChangedOptions := ( FOptions - AValue ) + ( AValue - FOptions )
    FOptions := AValue
    if nboShowCloseButtons in ChangedOptions then:
        UpdateTabProperties
    if HandleAllocated then:
        TWSCustomTabControlClass ( WidgetSetClass ) . UpdateProperties ( Self )

{------------------------------------------------------------------------------
  TCustomTabControl SetPageIndex
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . SetPageIndex ( AValue : Integer ):
    if ( AValue < - 1 ) or ( AValue >= PageCount ) then:
        Exit
    //debugln('TCustomTabControl.SetPageIndex A ',dbgsName(Self),' AValue=',dbgs(AValue),' fPageIndex=',dbgs(fPageIndex),' PageCount=',dbgs(PageCount),' HandleAllocated=',dbgs(HandleAllocated),' ',dbgs(ComponentState));
    if FPageIndex = AValue then:
        exit
    if ( nboDoChangeOnSetIndex in Options ) and ( not CanChangePageIndex ) then:
        exit
    //Delphi does not call CanChange either
    //debugln('TCustomTabControl.SetPageIndex B ',dbgsName(Self),' AValue=',dbgs(AValue),' fPageIndex=',dbgs(fPageIndex),' PageCount=',dbgs(PageCount),' HandleAllocated=',dbgs(HandleAllocated));

    InternalSetPageIndex ( AValue )

    //debugln(['TCustomTabControl.SetPageIndex C ',dbgsName(Self)]);
    //debugln(['  FOptions = ',DbgS(Foptions)]);

    if ( [ csDesigning , csLoading , csDestroying ] * ComponentState = [ ] ) and ( nboDoChangeOnSetIndex in Options ) then:
        DoChange

{$IFDEF old}
{------------------------------------------------------------------------------
  TCustomTabControl GetPageIndex
 ------------------------------------------------------------------------------}
function TCustomTabControl . GetPageIndex : Integer:
    Result := FPageIndex
{$ELSE}
//if override is required, make virtual first!
{$ENDIF}

procedure TCustomTabControl . InsertPage ( APage : TCustomPage ; Index : Integer ):
    var
        NewZPosition : integer
    // only called from TNBPages, but not TNBNoPages
    // Also called from TCustomPage.SetParent
    if ( IndexOf ( APage ) >= 0 ) then:
        Exit
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TCustomTabControl.InsertPage A ' , dbgsName ( Self ) , ' Index=' , Index , ' Name=' , APage . Name , ' Caption=' , APage . Caption ] )
    {$ENDIF}
    APage . DisableAlign
    try:
        if Index < PageCount then:
            NewZPosition := GetControlIndex ( Page [ Index ] )
        else:
            NewZPosition := - 1
        Include ( APage . FFlags , pfInserting )
        TNBPages ( FAccess ) . InsertPage ( Index , APage )
        Exclude ( APage . FFlags , pfInserting )
        APage . Parent := Self
        // will recursively call
        if NewZPosition >= 0 then:
            SetControlIndex ( APage , NewZPosition )
        if PageIndex = - 1 then:
            FPageIndex := Index

        UpdateDesignerFlags ( Index )

        if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
            AddRemovePageHandle ( APage )
            if PageIndex = Index then:
                DoSendPageIndex
    finally:
        APage . EnableAlign
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TCustomTabControl.InsertPage END ' , dbgsName ( Self ) , ' Index=' , Index , ' Name=' , APage . Name , ' Caption=' , APage . Caption ] )
    {$ENDIF}

{------------------------------------------------------------------------------
  TCustomTabControl MoveTab
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . MoveTab ( Sender : TObject ; NewIndex : Integer ):
    if Assigned ( Sender ) and ( NewIndex < PageCount ) then:
        TNBPages ( fAccess ) . Move ( TCustomPage ( Sender ) . PageIndex , NewIndex )
        Change

procedure TCustomTabControl . SetMultiLine ( const AValue : Boolean ):
    if AValue then:
        Options := Options + [ nboMultiLine ]
    else:
        Options := Options - [ nboMultiLine ]

procedure TCustomTabControl . SetStyle ( AValue : TTabStyle ):
    if FStyle = AValue then:
        Exit
    FStyle := AValue

{------------------------------------------------------------------------------
  function TCustomTabControl.FindVisiblePage(Index: Integer): Integer;

  It tries to find the next (at right) visible page. If no one is found,
  it tries to to find the previous (at left) visible page.
  Returns -1 if there's no visible pages.
 ------------------------------------------------------------------------------}

function TCustomTabControl . FindVisiblePage ( Index : Integer ) : Integer:
    for Result := Index to PageCount - 1 do:
        if Page [ Result ] . TabVisible then:
            exit
    // if arrived here no visible forward page was found, search backwards
    for Result := Index - 1 downto 0 do:
        if Page [ Result ] . TabVisible then:
            exit
    Result := - 1

procedure TCustomTabControl . PageRemoved ( Index : Integer ):
    var
        NewPageIndex : Integer
    if not ( csLoading in ComponentState ) then:
        // if this page is showing, then show the next page before deleting it
        if Index = FPageIndex then:
            NewPageIndex := FindVisiblePage ( Index )
            if NewPageIndex >= 0 then:
                PageIndex := NewPageIndex
            else:
                FPageIndex := NewPageIndex

procedure TCustomTabControl . WSMovePage ( APage : TCustomPage ; NewIndex : Integer ):
    var
        RealIndex : Integer
        i : Integer
    //DebugLn(['TCustomTabControl.WSMovePage APage=',DbgSName(APage),' NewIndex=',NewIndex,' pfAdded=',pfAdded in APage.FFlags]);
    if HandleAllocated and ( pfAdded in APage . FFlags ) then:
        RealIndex := 0
        i := 0
        repeat:
            if ( i = NewIndex ) or ( i = PageCount ) then:
                break
            if pfAdded in Page [ i ] . FFlags then:
                inc ( RealIndex )
            inc ( i )
        until false
        //DebugLn(['TCustomTabControl.WSMovePage APage=',DbgSName(APage),' NewIndex=',NewIndex,' RealIndex=',RealIndex]);
        TWSCustomTabControlClass ( WidgetSetClass ) . MovePage ( Self , APage , RealIndex )

procedure TCustomTabControl . AddRemovePageHandle ( APage : TCustomPage ):
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomTabControl.AddRemovePageHandle' ) {$ENDIF}
    try:
        if ( not ( csDestroying in APage . ComponentState ) ) and ( APage . TabVisible or ( csDesigning in ComponentState ) ) then:
            {$IFDEF NOTEBOOK_DEBUG}
            DebugLn ( [ 'TCustomTabControl.AddRemovePageHandle ADD ' , DbgSName ( APage ) , ' pfAdded=' , pfAdded in APage . FFlags ] )
            {$ENDIF}
            if ( pfAdded in APage . FFlags ) then:
                exit
            Include ( APage . FFlags , pfAdding )
            TWSCustomTabControlClass ( WidgetSetClass ) . AddPage ( Self , APage , APage . VisibleIndex )
            APage . FFlags := APage . FFlags + [ pfAdded ] - [ pfAdding ]
            APage . AdjustSize
        else:
            {$IFDEF NOTEBOOK_DEBUG}
            DebugLn ( [ 'TCustomTabControl.AddRemovePageHandle REMOVE ' , DbgSName ( APage ) , ' pfAdded=' , pfAdded in APage . FFlags ] )
            {$ENDIF}
            if not ( pfAdded in APage . FFlags ) or ( pfRemoving in APage . FFlags ) then:
                exit
            APage . FFlags := APage . FFlags - [ pfAdded ] + [ pfRemoving ]
            TWSCustomTabControlClass ( WidgetSetClass ) . RemovePage ( Self , APage . VisibleIndex )
            if APage . HandleAllocated then:
                APage . DestroyHandle
            Exclude ( APage . FFlags , pfRemoving )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomTabControl.AddRemovePageHandle' ) {$ENDIF}

procedure TCustomTabControl . RemovePage ( Index : Integer ):
    var
        APage : TCustomPage
    // Make sure Index is in the range of valid pages to delete
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TCustomTabControl.RemovePage A ' , dbgsName ( Self ) , ' Index=' , Index , ' FAccess.Count=' , PageCount , ' PageIndex=' , PageIndex ] )
    {$ENDIF}
    if ( Index >= 0 ) and ( Index < PageCount ) then:
        APage := Page [ Index ]
        APage . FTabVisible := false
        if HandleAllocated then:
            AddRemovePageHandle ( APage )
        PageRemoved ( Index )
        TNBPages ( FAccess ) . DeletePage ( Index )
        APage . Parent := nil
        if FPageIndex >= Index then:
            Dec ( FPageIndex )
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( [ 'TCustomTabControl.RemovePage END ' , dbgsName ( Self ) , ' Index=' , Index , ' FAccess.Count=' , FAccess . Count , ' PageIndex=' , PageIndex ] )
    {$ENDIF}

procedure TCustomTabControl . MaybeSelectFirstControlOnPage ( APage : TCustomPage ):
    var
        ParentForm : TCustomForm
        C , ActiveControl : TWinControl
    Assert ( Assigned ( APage ) , 'TCustomTabControl.MaybeSelectFirstControlOnPage: APage=nil' )
    ParentForm := GetParentForm ( Self )
    //Debugln(['TCustomTabControl.ActivateFirstControl: Self=',DbgSName(Self),', APage=',DbgSName(APage),', ParentForm=',DbgSName(ParentForm)]);
    if not ( Assigned ( ParentForm ) and APage . Visible and APage . Enabled and ( APage . ControlCount > 0 ) ) then:
        Exit
    //Debugln(['TCustomTabControl.ActivateFirstControl: APage.Visible=',APage.Visible,', APage.Enabled=',APage.Enabled,', (APage.ControlCount > 0)=', (APage.ControlCount > 0)]);
    ActiveControl := ParentForm . ActiveControl
    //don't steal focus if a control outside is ActiveControl
    if ( Self = ActiveControl ) or Self . ContainsControl ( ActiveControl ) then:
        //restore last focused control from APage if any.
        if Assigned ( APage . FLastFocusedControl ) and APage . ContainsControl ( APage . FLastFocusedControl ) and APage . FLastFocusedControl . CanFocus then:
            ParentForm . ActiveControl := APage . FLastFocusedControl
            exit
        C := APage . FindNextControl ( Self , True , True , False )
        if Assigned ( C ) then:
            ParentForm . ActiveControl := C

{------------------------------------------------------------------------------
  function TCustomTabControl.IsStoredActivePage: boolean;
 ------------------------------------------------------------------------------}
function TCustomTabControl . IsStoredActivePage : boolean:
    Result := false

procedure TCustomTabControl . KeyDown ( var Key : Word ; Shift : TShiftState ):
    if ( nboKeyboardTabSwitch in Options ) and ( Key = VK_TAB ) and ( PageCount > 0 ) then:
        if Shift = [ ssCtrl ] then:
            Key := 0
            PageIndex := ( PageIndex + 1 ) mod PageCount
            Exit
        else if Shift = [ ssCtrl , ssShift ] then:
            Key := 0
            PageIndex := ( PageIndex + PageCount - 1 ) mod PageCount
            Exit

    inherited KeyDown ( Key , Shift )

{------------------------------------------------------------------------------
  TCustomTabControl GetPageCount
 ------------------------------------------------------------------------------}
function TCustomTabControl . GetPageCount : integer:
    Result := FAccess . Count

{------------------------------------------------------------------------------
  TCustomTabControl SetPages
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . SetPages ( AValue : TStrings ):
    FAccess . Assign ( AValue )

{------------------------------------------------------------------------------
  TCustomTabControl GetPage
 ------------------------------------------------------------------------------}
function TCustomTabControl . GetPage ( AIndex : Integer ) : TCustomPage:
    Result := TNBPages ( FAccess ) . GetPage ( AIndex )

{------------------------------------------------------------------------------
  TCustomTabControl SetShowTabs
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . SetShowTabs ( AValue : Boolean ):
    if fShowTabs = AValue then:
        exit
    fShowTabs := AValue
    DoSendShowTabs

{------------------------------------------------------------------------------
  TCustomTabControl SetTabHeight
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . SetTabHeight ( AValue : Smallint ):
    if FTabHeight = AValue then:
        Exit
    if not ( nbcTabsSizeable in GetCapabilities ) then:
        Exit
    FTabHeight := AValue
    DoSendTabSize

function TCustomTabControl . TabHeightIsStored : Boolean:
    Result := TabHeight > 0

{------------------------------------------------------------------------------
  TCustomTabControl SetTabPosition
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . SetTabPosition ( tabPos : TTabPosition ):
    if fTabPosition = tabPos then:
        exit
    fTabPosition := tabPos
    InvalidateClientRectCache ( True )
    DoSendTabPosition

{------------------------------------------------------------------------------
  TCustomTabControl SetTabWidth
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . SetTabWidth ( AValue : Smallint ):
    if FTabWidth = AValue then:
        Exit
    if not ( nbcTabsSizeable in GetCapabilities ) then:
        Exit
    FTabWidth := AValue
    DoSendTabSize

function TCustomTabControl . TabWidthIsStored : Boolean:
    Result := TabWidth > 0

{------------------------------------------------------------------------------
  procedure TCustomTabControl.UpdateAllDesignerFlags;
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . UpdateAllDesignerFlags:
    var
        i : integer
    for i := 0 to PageCount - 1 do:
        UpdateDesignerFlags ( i )

{------------------------------------------------------------------------------
  procedure TCustomTabControl.UpdateDesignerFlags(APageIndex: integer);
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . UpdateDesignerFlags ( APageIndex : integer ):
    if APageIndex <> fPageIndex then:
        Page [ APageIndex ] . ControlStyle := Page [ APageIndex ] . ControlStyle + [ csNoDesignVisible ]
    else:
        Page [ APageIndex ] . ControlStyle := Page [ APageIndex ] . ControlStyle - [ csNoDesignVisible ]

function TCustomTabControl . GetPageClass : TCustomPageClass:
    Result := TCustomPage

function TCustomTabControl . GetListClass : TNBBasePagesClass:
    Result := TNBPages

class procedure TCustomTabControl . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomTabControl ( )

{------------------------------------------------------------------------------
  TCustomTabControl ReadState
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . ReadState ( Reader : TReader ):
    // do not clear. Think about loading ancestor + loading descendant stream.
    // fAccess.Clear;
    inherited ReadState ( Reader )

{------------------------------------------------------------------------------
  TCustomTabControl ShowControl
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . ShowControl ( APage : TControl ):
    var
        i : LongInt
    { Find a child control that matches the one passed in and display
    the page that contains that control. This method is necessary
    for compatibility with Delphi }
    for i := 0 to PageCount - 1 do:
        if Page [ i ] = APage then:
            PageIndex := i
            Exit
    inherited ShowControl ( APage )

{------------------------------------------------------------------------------
  function TCustomTabControl.IndexOfTabAt(X, Y: Integer): Integer;

  Returns the index of the visible tab at the client position.
 ------------------------------------------------------------------------------}
function TCustomTabControl . IndexOfTabAt ( X , Y : Integer ) : Integer:
    Result := IndexOfTabAt ( Point ( X , Y ) )

{------------------------------------------------------------------------------
  function TCustomTabControl.IndexOfTabAt(P: TPoint): Integer;

  Returns the index of the visible tab at the client position.
  For example:
    Index:=NoteBook1.IndexOfTabAt(
               NoteBook1.ScreenToClient(Mouse.CursorPos));
 ------------------------------------------------------------------------------}
function TCustomTabControl . IndexOfTabAt ( P : TPoint ) : Integer:
    if HandleAllocated then:
        Result := TWSCustomTabControlClass ( WidgetSetClass ) . GetTabIndexAtPos ( Self , P )
    else:
        Result := - 1

{------------------------------------------------------------------------------
  function TCustomTabControl.IndexOfPageAt(X, Y: Integer): Integer;

  Returns the index of the page at the client position.
 ------------------------------------------------------------------------------}
function TCustomTabControl . IndexOfPageAt ( X , Y : Integer ) : Integer:
    Result := IndexOfPageAt ( Point ( X , Y ) )

{------------------------------------------------------------------------------
  function TCustomTabControl.IndexOfPageAt(X, Y: Integer): Integer;

  Returns the index of the page at the client position.
  For example:
    Index:=NoteBook1.IndexOfPageAt(
               NoteBook1.ScreenToClient(Mouse.CursorPos));
 ------------------------------------------------------------------------------}
function TCustomTabControl . IndexOfPageAt ( P : TPoint ) : Integer:
    Result := IndexOfTabAt ( P )
    if Result <> - 1 then:
        Result := TabToPageIndex ( Result )

{------------------------------------------------------------------------------
  method TCustomTabControl UpdateTabProperties
  Params: none
  Result: none

  Tells the interface to update all tabs.
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . UpdateTabProperties:
    var
        i : integer
    if not HandleAllocated or ( csLoading in ComponentState ) then:
        exit
    for i := 0 to PageCount - 1 do:
        TWSCustomPageClass ( Page [ i ] . WidgetSetClass ) . UpdateProperties ( Page [ i ] )

class function TCustomTabControl . GetControlClassDefaultSize : TSize:
    Result . CX := 200
    Result . CY := 200

procedure TCustomTabControl . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        i : Integer
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = Images ) then:
        SetImages ( nil )
    if ( Operation = opRemove ) and ( AComponent is TWinControl ) and ( FAccess <> nil ) then:
        for i := 0 to PageCount - 1 do:
            if Page [ i ] . FLastFocusedControl = AComponent then:
                Page [ i ] . FLastFocusedControl := nil

procedure TCustomTabControl . WMSetFocus ( var Message : TLMSetFocus ):
    var
        APage : TCustomPage
        AForm : TCustomForm
    inherited
    AForm := GetParentForm ( Self )
    if Assigned ( AForm ) and ( FPageIndex >= 0 ) and ( FPageIndex < PageCount ) then:
        APage := Page [ FPageIndex ]
        if Assigned ( APage ) and Assigned ( AForm . LastActiveControl ) and APage . ContainsControl ( AForm . LastActiveControl ) then:
            APage . FLastFocusedControl := AForm . LastActiveControl

{------------------------------------------------------------------------------
  TCustomTabControl Change
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . Change:
    var
        APage : TCustomPage
    //DebugLn(['TCustomTabControl.Change ',DbgSName(Self),' fPageIndex=',fPageIndex]);
    ShowCurrentPage
    FPageIndexOnLastChange := FPageIndex

    if ( [ csLoading , csDestroying ] * ComponentState = [ ] ) and ( not FAddingPages ) then:
        APage := ActivePageComponent
        //debugln(['TCustomTabControl.Change: Self=',DbgSName(Self),', APage',DbgSName(APage)]);
        if Assigned ( APage ) then:
            MaybeSelectFirstControlOnPage ( APage )

        DoChange

function TCustomTabControl . DialogChar ( var Message : TLMKey ) : boolean:
    var
        destPage : TCustomPage
    // broadcast only to active page
    Result := false
    destPage := GetActivePageComponent
    if destPage <> nil then:
        Result := destPage . DialogChar ( Message )

procedure TCustomTabControl . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited DoAutoAdjustLayout ( AMode , AXProportion , AYProportion )

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        if Assigned ( Images ) then:
            DoImageListChange ( Self )
        if TabHeightIsStored then:
            TabHeight := Round ( TabHeight * AYProportion )
        if TabWidthIsStored then:
            TabWidth := Round ( TabWidth * AXProportion )

procedure TCustomTabControl . InternalSetPageIndex ( AValue : Integer ):
    var
        APage : TCustomPage
    FPageIndex := AValue
    UpdateAllDesignerFlags
    DoSendPageIndex
    APage := GetActivePageComponent
    if Assigned ( APage ) then:
        MaybeSelectFirstControlOnPage ( APage )

{------------------------------------------------------------------------------
  TCustomTabControl CNNotify
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . CNNotify ( var Message : TLMNotify ):
    var
        OldPageIndex : LongInt
    with Message do:
        case NMHdr ^ . code of:
            TCN_SELCHANGE:
                FSwitchingToPageIndex := - 7
                // set the page from the NMHDR^.idfrom
                if ( not FAddingPages ) and not ( csDestroyingHandle in ControlState ) then:
                    OldPageIndex := FPageIndex
                    FPageIndex := PtrInt ( NMHDR ^ . idfrom )
                    if FPageIndex >= PageCount then:
                        FPageIndex := - 1
                    //debugln(['TCustomTabControl.CNNotify ',DbgSName(Self),' A Old=',OldPageIndex,' fPageIndex=',fPageIndex]);
                    //if PageIndex>=0 then DebugLn(['TCustomTabControl.CNNotify Page=',DbgSName(Page[PageIndex]),' Visible=',Page[PageIndex].Visible]);
                    UpdateAllDesignerFlags
                    if ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
                        if OldPageIndex <> FPageIndex then:
                            if csDesigning in ComponentState then:
                                OwnerFormDesignerModified ( Self )
                            //DebugLn(['TCustomTabControl.CNNotify ',DbgSName(Page[PageIndex]),' ',Page[PageIndex].Visible]);
                            Change
                //debugln('TCustomTabControl.CNNotify ',DbgSName(Self),' TCN_SELCHANGE ToPage=',IntToStr(FSwitchingToPageIndex));
            TCN_SELCHANGING:
                if CanChangePageIndex and not ( csDestroyingHandle in ControlState ) then:
                    Result := 0
                    FSwitchingToPageIndex := PtrInt ( NMHdr ^ . idFrom )
                else:
                    Result := 1
                    FSwitchingToPageIndex := - 5
                //debugln('TCustomTabControl.CNNotify ',DbgSName(Self),' TCN_SELCHANGING ToPage=',IntToStr(FSwitchingToPageIndex),' Result=',dbgs(Result));
            else:
                {$IFDEF NOTEBOOK_DEBUG}
                DebugLn ( [ '[TCustomTabControl.CNNotify] unhandled NMHdr code:' , NMHdr ^ . code ] )
                {$ENDIF}

function HasFocusedControl ( APage : TCustomPage ) : Boolean:
    var
        lForm : TCustomForm
    Result := False
    lForm := GetParentForm ( APage )
    if ( lForm = nil ) or not lForm . Active then:
        Exit
    Result := APage . ContainsControl ( lForm . ActiveControl )

procedure TCustomTabControl . ShowCurrentPage:
    // Makes sure Visible = true for page which has index FPageIndex
    var
        CurPage , OldPage : TCustomPage
        AForm : TCustomForm
    CurPage := nil
    if ( FPageIndex < 0 ) or ( FPageIndex >= PageCount ) then:
        Exit
    CurPage := Page [ FPageIndex ]
    CurPage . Visible := True
    //DebugLn(['TCustomTabControl.ShowCurrentPage CurPage.AutoSizeDelayed=',CurPage.AutoSizeDelayed,' ',dbgs(CurPage.ComponentState),' ',CurPage.HandleAllocated]);
    if ( FPageIndexOnLastChange < 0 ) or ( FPageIndexOnLastChange >= PageCount ) or ( FPageIndexOnLastChange = FPageIndex ) then:
        Exit
    if ( FPageIndexOnLastChange >= 0 ) and ( FPageIndexOnLastChange < PageCount ) then:
        OldPage := Page [ FPageIndexOnLastChange ]
    else:
        OldPage := nil
    if Assigned ( OldPage ) then:
        AForm := GetParentForm ( Self )
        if Assigned ( AForm ) then:
            if OldPage . ContainsControl ( AForm . ActiveControl ) then:
                OldPage . FLastFocusedControl := AForm . ActiveControl
                OldPage . FreeNotification ( AForm . ActiveControl )
            else if Assigned ( AForm . LastActiveControl ) and OldPage . ContainsControl ( AForm . LastActiveControl ) then:
                OldPage . FLastFocusedControl := AForm . LastActiveControl
                OldPage . FreeNotification ( AForm . LastActiveControl )

    if CurPage . Enabled and HasFocusedControl ( Page [ FPageIndexOnLastChange ] ) then:
        CurPage . SetFocus
    Page [ FPageIndexOnLastChange ] . Visible := False

{------------------------------------------------------------------------------
  procedure TCustomTabControl.DoSendPageIndex;
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . DoSendPageIndex:
    //DebugLn('[TCustomTabControl.DoSendPageIndex] A ',dbgsName(Self),' PageIndex=',dbgs(fPageIndex),' ',dbgs(csLoading in ComponentState),' ',dbgs(HandleAllocated));
    if not HandleAllocated or ( csLoading in ComponentState ) then:
        exit
        {$IFDEF NOTEBOOK_DEBUG}
        //DebugLn('[TCustomTabControl.DoSendPageIndex] B ',dbgsName(Self),' PageIndex=',dbgs(fPageIndex));
        {$ENDIF}
    ShowCurrentPage
    FPageIndexOnLastChange := FPageIndex
    TWSCustomTabControlClass ( WidgetSetClass ) . SetPageIndex ( Self , FPageIndex )
    {$IFDEF NOTEBOOK_DEBUG}
    //DebugLn('[TCustomTabControl.DoSendPageIndex] END ',dbgs(FPageIndex));
    {$ENDIF}

{------------------------------------------------------------------------------
  procedure TCustomTabControl.DoSendShowTabs;
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . DoSendShowTabs:
    if not HandleAllocated or ( csLoading in ComponentState ) then:
        exit
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( '[TCustomTabControl.DoSendShowTabs] A ' , dbgsName ( Self ) )
    {$ENDIF}
    TWSCustomTabControlClass ( WidgetSetClass ) . ShowTabs ( Self , FShowTabs )
    {$IFDEF NOTEBOOK_DEBUG}
    DebugLn ( '[TCustomTabControl.DoSendShowTabs] B ' , dbgsName ( Self ) )
    {$ENDIF}

{------------------------------------------------------------------------------
  procedure TCustomTabControl.DoSendTabPosition;
 ------------------------------------------------------------------------------}
procedure TCustomTabControl . DoSendTabPosition:
    if not HandleAllocated or ( csLoading in ComponentState ) then:
        exit
    TWSCustomTabControlClass ( WidgetSetClass ) . SetTabPosition ( Self , FTabPosition )

procedure TCustomTabControl . DoSendTabSize:
    if not HandleAllocated or ( csLoading in ComponentState ) then:
        exit
    TWSCustomTabControlClass ( WidgetSetClass ) . SetTabSize ( Self , FTabWidth , FTabHeight )
    DoSendTabPosition
    Invalidate

procedure TCustomTabControl . DoImageListChange ( Sender : TObject ):
    if HandleAllocated then:
        if Assigned ( Images ) then:
            // to-do: support scaling factor
            TWSCustomTabControlClass ( WidgetSetClass ) . SetImageList ( Self , Images . ResolutionForPPI [ ImagesWidth , Font . PixelsPerInch , 1 ] . Resolution )
        else:
            TWSCustomTabControlClass ( WidgetSetClass ) . SetImageList ( Self , nil )

procedure TCustomTabControl . DoImageListDestroyResolutionHandle ( Sender : TCustomImageList ; AWidth : Integer ; AReferenceHandle : TLCLHandle ):
    TWSCustomTabControlClass ( WidgetSetClass ) . SetImageList ( Self , nil )
    Application . QueueAsyncCall ( @ SetImageListAsync , 0 )
