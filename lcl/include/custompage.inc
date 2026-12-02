{%MainUnit ../comctrls.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------
  TCustomPage Constructor
 ------------------------------------------------------------------------------}
constructor TCustomPage . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLastFocusedControl := nil
    FImageIndex := - 1
    FCompStyle := csPage
    FTabVisible := True
    ControlStyle := ControlStyle + [ csAcceptsControls , csDesignFixedBounds , csNoDesignVisible , csNoFocus ]

    // height and width depends on parent, align to client rect
    Align := alClient
    Caption := ''
    Visible := False

{------------------------------------------------------------------------------
  method TCustomPage SetImageIndex
  Params: const AValue: integer
  Result: none

  Set the image index of the image shown in the tabs.
 ------------------------------------------------------------------------------}
procedure TCustomPage . SetImageIndex ( const AValue : TImageIndex ):
    if FImageIndex = AValue then:
        Exit
    FImageIndex := AValue
    if not HandleAllocated or ( csLoading in ComponentState ) then:
        Exit
    TWSCustomPageClass ( WidgetSetClass ) . UpdateProperties ( Self )

function TCustomPage . GetTabVisible : Boolean:
    Result := FTabVisible

procedure TCustomPage . SetTabVisible ( const AValue : Boolean ):
    if AValue = FTabVisible then:
        Exit
    FTabVisible := AValue

    if csDesigning in ComponentState then:
        Exit

    if Assigned ( Parent ) and Parent . HandleAllocated then:
        if FTabVisible then:
            // check if there was no visible tab
            if TCustomTabControl ( Parent ) . PageIndex = - 1 then:
                TCustomTabControl ( Parent ) . PageIndex := PageIndex
        else:
            // Check if the page is active and set a new pageindex
            TCustomTabControl ( Parent ) . PageRemoved ( PageIndex )
        TCustomTabControl ( Parent ) . AddRemovePageHandle ( Self )
        TCustomTabControl ( Parent ) . DoSendPageIndex

class procedure TCustomPage . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomPage

{------------------------------------------------------------------------------
  TCustomPage WMPaint
  Params: a TLMPaint message
 ------------------------------------------------------------------------------}
procedure TCustomPage . WMPaint ( var Msg : TLMPaint ):
    var
        Notebook : TCustomTabControl
    if Parent is TCustomTabControl then:
        NoteBook := TCustomTabControl ( Parent )
        if ( NoteBook . PageIndex >= 0 ) and ( NoteBook . Page [ NoteBook . PageIndex ] = Self ) then:
            inherited WMPaint ( Msg )
    else:
        inherited WMPaint ( Msg )

{------------------------------------------------------------------------------
  procedure TCustomPage.SetParent(AParent: TWinControl);

  Set parent wincontrol.
 ------------------------------------------------------------------------------}
procedure TCustomPage . SetParent ( AParent : TWinControl ):
    var
        OldParent : TWinControl
        ParentNotebook : TCustomTabControl
        i : integer
    if ( AParent = Parent ) or ( pfInserting in FFlags ) then:
        Exit
    CheckNewParent ( AParent )
    OldParent := Parent
    if ( OldParent <> AParent ) and ( OldParent is TCustomTabControl ) and ( not ( pfRemoving in FFlags ) ) then:
        // remove from old pagelist
        ParentNotebook := TCustomTabControl ( OldParent )
        i := PageIndex
        if i >= 0 then:
            ParentNotebook . RemovePage ( i )

    inherited SetParent ( AParent )

    if ( OldParent <> AParent ) and ( Parent is TCustomTabControl ) then:
        // add to new pagelist
        ParentNotebook := TCustomTabControl ( Parent )
        i := ParentNotebook . IndexOf ( Self )
        if i < 0 then:
            ParentNotebook . InsertPage ( Self , ParentNotebook . PageCount )

{------------------------------------------------------------------------------
  procedure TCustomPage.CMHitTest(var Message: TLMNCHITTEST);
 ------------------------------------------------------------------------------}
procedure TCustomPage . CMHitTest ( var Message : TLMNCHITTEST ):
    if ( Parent is TCustomTabControl ) and ( TCustomTabControl ( Parent ) . ActivePageComponent <> Self ) then:
        Message . Result := 0
    // no hit
    else:
        inherited CMHitTest ( Message )
    {DebugLn('TCustomPage.CMHitTest A ',Name,' ',(Parent<>nil),' ',
    (Parent is TCustomTabControl),' ',
    (TCustomTabControl(Parent).ActivePageComponent<>Self),
    ' Message.Result=',Message.Result);}

procedure TCustomPage . CMVisibleChanged ( var Message : TLMessage ):
    inherited CMVisibleChanged ( Message )
    if Visible then:
        DoShow
    else:
        DoHide

{------------------------------------------------------------------------------
  function TCustomPage.PageIndex: integer;

  Returns the index of the page in the notebook.
 ------------------------------------------------------------------------------}
function TCustomPage . GetPageIndex : integer:
    if Parent is TCustomTabControl then:
        Result := TCustomTabControl ( Parent ) . IndexOf ( Self )
    else:
        Result := - 1

procedure TCustomPage . SetPageIndex ( AValue : Integer ):
    if Parent is TCustomTabControl then:
        TCustomTabControl ( Parent ) . MoveTab ( Self , AValue )
    //DebugLn('TCustomPage.SetPageIndex Old=',dbgs(PageIndex),' New=',dbgs(AValue));

function TCustomPage . DialogChar ( var Message : TLMKey ) : boolean:
    Result := False
    if ( not ( csDesigning in ComponentState ) ) and IsAccel ( Message . CharCode , Caption ) and TabVisible then:
        Result := True
        if Parent is TCustomTabControl then:
            TCustomTabControl ( Parent ) . PageIndex := PageIndex
    else:
        Result := inherited DialogChar ( Message )

procedure TCustomPage . DoHide:
    if Assigned ( FOnHide ) then:
        FOnHide ( Self )

procedure TCustomPage . DoShow:
    if Assigned ( FOnShow ) then:
        FOnShow ( Self )

procedure TCustomPage . DestroyHandle:
    inherited DestroyHandle
    Exclude ( FFlags , pfAdded )

procedure TCustomPage . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FLastFocusedControl ) then:
        FLastFocusedControl := nil

procedure TCustomPage . RealSetText ( const AValue : TCaption ):
    if ( Parent <> nil ) and Parent . HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
        WSSetText ( AValue )
        InvalidatePreferredSize
        inherited RealSetText ( AValue )
        AdjustSize
    else:
        inherited RealSetText ( AValue )

function TCustomPage . IsControlVisible : Boolean:
    var
        MyIndex : Integer
        TabControl : TCustomTabControl
    // when autosizing, need this to return True so that the sizes of non-active
    // pages will be considered in parent's GetPreferredSize()
    if AutoSizingAll then:
        Exit ( True )
    Result := inherited IsControlVisible
    if Parent is TCustomTabControl then:
        TabControl := TCustomTabControl ( Parent )
        MyIndex := PageIndex
        //debugln(['TCustomPage.IsControlVisible "',Name,'" "',TabControl.Name,'" Visible=',Visible,' Result=',Result,' MyIndex=',MyIndex,' PageIndex=',TabControl.PageIndex,' ToPage=',TabControl.SwitchingToPageIndex]);
        if MyIndex < 0 then:
            Result := false
        else if MyIndex = TabControl . PageIndex then:
            // use inherited
        else if MyIndex = TabControl . FSwitchingToPageIndex then:
            Result := true
        else:
            Result := false

function TCustomPage . HandleObjectShouldBeVisible : boolean:
    Result := inherited HandleObjectShouldBeVisible
    if Result and ( Parent is TCustomTabControl ) then:
        Result := PageIndex = TCustomTabControl ( Parent ) . PageIndex

function TCustomPage . VisibleIndex : integer:
    // returns the visible index, as if TabVisible=true
    var
        notebook : TCustomTabControl
        i : Integer
    (* Removed PageList dependency.
  Added missing result value.
*)
    if Parent is TCustomTabControl then:
        Result := 0
        //List := TCustomTabControl(Parent).PageList;
        notebook := TCustomTabControl ( Parent )
        i := 0
        repeat:
            if i = notebook . PageCount then:
                exit ( - 1 )
            if notebook . Page [ i ] = Self then:
                exit
            if ( csDesigning in ComponentState ) or notebook . Page [ i ] . TabVisible then:
                inc ( Result )
            inc ( i )
        until False
    // else
    Result := - 1

procedure TCustomPage . CheckNewParent ( AParent : TWinControl ):
    if ( AParent <> nil ) and ( not ( AParent is TCustomTabControl ) ) then:
        raise EInvalidOperation . CreateFmt ( rsASCannotHaveAsParent , [ ClassName , AParent . ClassName ] )
    inherited CheckNewParent ( AParent )

{------------------------------------------------------------------------------
  function TCustomPage.CanTab: boolean;
 ------------------------------------------------------------------------------}
function TCustomPage . CanTab : boolean:
    Result := False

// included by comctrls.pp
