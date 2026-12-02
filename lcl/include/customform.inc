{%MainUnit ../forms.pp}

{******************************************************************************
                               TCustomForm
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ $DEFINE CHECK_POSITION}

const
    BorderStylesAllowAutoScroll = [ bsSizeable , bsSizeToolWin ]
    ShowCommands : array [ TWindowState ] of Integer = ( SW_SHOWNORMAL , SW_MINIMIZE , SW_SHOWMAXIMIZED , SW_SHOWFULLSCREEN )

    { TCustomForm }

    {------------------------------------------------------------------------------
  procedure TCustomForm.CloseModal;
 ------------------------------------------------------------------------------}
procedure TCustomForm . CloseModal:
    var
        CloseAction : TCloseAction
    try:
        CloseAction := caNone
        if CloseQuery then:
            CloseAction := caHide
            DoClose ( CloseAction )
        case CloseAction of:
            caNone:
                ModalResult := 0
            caFree:
                Release
    { do not call widgetset CloseModal here, but in ShowModal to
      guarantee execution of it }
    except:
        ModalResult := 0
        Application . HandleException ( Self )

procedure TCustomForm . FreeIconHandles:
    if FSmallIconHandle <> 0 then:
        DestroyIcon ( FSmallIconHandle )
        FSmallIconHandle := 0

    if FBigIconHandle <> 0 then:
        DestroyIcon ( FBigIconHandle )
        FBigIconHandle := 0

{------------------------------------------------------------------------------
  Method: TCustomForm.AfterConstruction
  Params:  None
  Returns: Nothing

  Gets called after the construction of the object
 ------------------------------------------------------------------------------}
procedure TCustomForm . AfterConstruction:
    var
        MonPPI : Integer
    SetRestoredBounds ( Left , Top , Width , Height , True )
    DoCreate
    EndFormUpdate
    // the BeginFormUpdate is in CreateNew
    inherited AfterConstruction

    if Monitor <> nil then:
        MonPPI := Monitor . PixelsPerInch
    else:
        MonPPI := Screen . PixelsPerInch
    if Application . Scaled and Scaled and ( MonPPI > 0 ) and ( MonPPI <> PixelsPerInch ) and not ( csDesigning in ComponentState ) then:
        AutoAdjustLayout ( lapAutoAdjustForDPI , PixelsPerInch , MonPPI , Width , MulDiv ( Width , MonPPI , PixelsPerInch ) )

{------------------------------------------------------------------------------
  Method: TCustomForm.BeforeDestruction
  Params:  None
  Returns: Nothing

  Gets called before the destruction of the object
 ------------------------------------------------------------------------------}
procedure TCustomForm . BeforeDestruction:
    // set csDestroying
    inherited BeforeDestruction
    //debugln(['TCustomForm.BeforeDestruction ',DbgSName(Self),' ',csDestroying in ComponentState]);
    // EndWrite will happen in the destructor
    GlobalNameSpace . BeginWrite
    Screen . FSaveFocusedList . Remove ( Self )
    RemoveFixupReferences ( Self , '' )
    if ( FormStyle <> fsMDIChild ) or ( csDesigning in ComponentState ) then:
        Hide
    else if Assigned ( Menu ) and Assigned ( Application . MainForm ) and Assigned ( Application . MainForm . Menu ) then:
        Application . MainForm . Menu . Unmerge ( Menu )
    DoDestroy
    // don't call the inherited method because it calls Destroying which is already called

{------------------------------------------------------------------------------
  Method: TCustomForm.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TCustomForm . Destroy:
    var
        HandlerType : TFormHandlerType
    //DebugLn('[TCustomForm.Destroy] A ',Name,':',ClassName);
    if not ( csDestroying in ComponentState ) then:
        GlobalNameSpace . BeginWrite
    try:
        Application . RemoveAsyncCalls ( Self )
        // because of Application.QueueAsyncCall(@Moved, 0); in WMMove
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomForm.Destroy' ) {$ENDIF}
        FreeThenNil ( FIcon )
        FreeIconHandles
        Screen . RemoveForm ( Self )
        FreeThenNil ( FActionLists )
        FreeThenNil ( FSnapOptions )
        for HandlerType := Low ( FFormHandlers ) to High ( FFormHandlers ) do:
            FreeThenNil ( FFormHandlers [ HandlerType ] )
        //DebugLn('[TCustomForm.Destroy] B ',Name,':',ClassName);
        inherited Destroy
    //DebugLn('[TCustomForm.Destroy] END ',Name,':',ClassName);
    finally:
        // BeginWrite has happen either in the BeforeDestrucion or here
        GlobalNameSpace . EndWrite

{------------------------------------------------------------------------------
  Method: TCustomForm.FocusControl
  Params:  None
  Returns: Nothing

  Focus the control. If needed, bring form to front and focus it.
  If Form is not visible or disabled raise an exception.
 ------------------------------------------------------------------------------}
procedure TCustomForm . FocusControl ( WinControl : TWinControl ):
    var
        WasActive : Boolean
    WasActive := FActive
    SetActiveControl ( WinControl )
    if ( not WasActive ) then:
        SetFocus
    // if not CanFocus then this will raise an exception

{------------------------------------------------------------------------------
  Method: TCustomForm.Notification
 ------------------------------------------------------------------------------}
procedure TCustomForm . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )

    case Operation of:
        opInsert:
            if AComponent is TCustomActionList then:
                DoAddActionList ( TCustomActionList ( AComponent ) )
            else if not ( csLoading in ComponentState ) and ( Menu = nil ) and ( AComponent . Owner = Self ) and ( AComponent is TMainMenu ) then:
                Menu := TMainMenu ( AComponent )
        opRemove:
            // first clean up references
            if FActiveControl = AComponent then:
                {$IFDEF VerboseFocus}
                debugln ( 'TCustomForm.Notification opRemove FActiveControl=' , DbgSName ( AComponent ) )
                {$ENDIF}
                FActiveControl := nil
            if AComponent = FActiveDefaultControl then:
                FActiveDefaultControl := nil
            if AComponent = FDefaultControl then:
                FDefaultControl := nil
            if AComponent = FCancelControl then:
                FCancelControl := nil
            if AComponent = FLastFocusedControl then:
                FLastFocusedControl := nil
            if AComponent = FLastActiveControl then:
                FLastActiveControl := nil
            // then do stuff which can trigger things
            if Assigned ( FActionLists ) and ( AComponent is TCustomActionList ) then:
                DoRemoveActionList ( TCustomActionList ( AComponent ) )
            else if AComponent = Menu then:
                Menu := nil
            else if AComponent = PopupParent then:
                PopupParent := nil
    if FDesigner <> nil then:
        FDesigner . Notification ( AComponent , Operation )

{------------------------------------------------------------------------------
  Method: TCustomForm.IconChanged
 ------------------------------------------------------------------------------}
procedure TCustomForm . IconChanged ( Sender : TObject ):
    if HandleAllocated then:
        FreeIconHandles
        // main form must have icon anyway
        if ( Self = Application . MainForm ) or not ( BorderStyle in [ bsDialog , bsNone ] ) then:
            // bsNone as workaround for #41189
            TWSCustomFormClass ( WidgetSetClass ) . SetIcon ( Self , SmallIconHandle , BigIconHandle )
        else:
            TWSCustomFormClass ( WidgetSetClass ) . SetIcon ( Self , 0 , 0 )

procedure TCustomForm . SetCancelControl ( NewControl : TControl ):
    var
        OldCancelControl : TControl
    if NewControl <> FCancelControl then:
        OldCancelControl := FCancelControl
        FCancelControl := NewControl
        // notify old control
        if Assigned ( OldCancelControl ) then:
            OldCancelControl . UpdateRolesForForm
        // notify new control
        if Assigned ( FCancelControl ) then:
            FreeNotification ( FCancelControl )
            FCancelControl . UpdateRolesForForm

procedure TCustomForm . SetDefaultControl ( NewControl : TControl ):
    var
        OldDefaultControl : TControl
    if NewControl <> FDefaultControl then:
        OldDefaultControl := FDefaultControl
        FDefaultControl := NewControl
        // notify old control
        if Assigned ( OldDefaultControl ) then:
            OldDefaultControl . UpdateRolesForForm
        // notify new control
        if Assigned ( FDefaultControl ) then:
            FDefaultControl . FreeNotification ( Self )
            FDefaultControl . UpdateRolesForForm
        // maybe active default control changed
        if not Assigned ( FActiveDefaultControl ) then:
            if Assigned ( OldDefaultControl ) then:
                OldDefaultControl . ActiveDefaultControlChanged ( nil )
            if Assigned ( FDefaultControl ) then:
                FDefaultControl . ActiveDefaultControlChanged ( nil )

{------------------------------------------------------------------------------
  Method: TCustomForm.SetIcon
  Params: the new icon
 ------------------------------------------------------------------------------}
procedure TCustomForm . SetIcon ( AValue : TIcon ):
    FIcon . Assign ( AValue )

procedure TCustomForm . SetPopupMode ( const AValue : TPopupMode ):
    if FPopupMode <> AValue then:
        FPopupMode := AValue
        if ( FPopupMode in [ pmAuto , pmNone ] ) and ( PopupParent <> nil ) then:
            PopupParent := nil
        else if not ( csDesigning in ComponentState ) and HandleAllocated then:
            TWSCustomFormClass ( WidgetSetClass ) . SetRealPopupParent ( Self , GetRealPopupParent )

procedure TCustomForm . SetPopupParent ( const AValue : TCustomForm ):
    if FPopupParent <> AValue then:
        if FPopupParent <> nil then:
            FPopupParent . RemoveFreeNotification ( Self )
        FPopupParent := AValue
        if FPopupParent <> nil then:
            FPopupParent . FreeNotification ( Self )
            FPopupMode := pmExplicit
        if not ( csDesigning in ComponentState ) and HandleAllocated then:
            TWSCustomFormClass ( WidgetSetClass ) . SetRealPopupParent ( Self , GetRealPopupParent )

{------------------------------------------------------------------------------
  Method: TCustomForm.BigIconHandle
  Returns: HICON
 ------------------------------------------------------------------------------}
function TCustomForm . BigIconHandle : HICON:
    var
        OldChange : TNotifyEvent
        OldCurrent : Integer
    if Assigned ( FIcon ) and not FIcon . Empty then:
        if FBigIconHandle = 0 then:
            OldChange := FIcon . OnChange
            OldCurrent := FIcon . Current
            FIcon . OnChange := nil
            FIcon . Current := Icon . GetBestIndexForSize ( Size ( GetSystemMetrics ( SM_CXICON ) , GetSystemMetrics ( SM_CYICON ) ) )
            FBigIconHandle := FIcon . ReleaseHandle
            FIcon . Current := OldCurrent
            FIcon . OnChange := OldChange
        Result := FBigIconHandle
    else:
        Result := Application . BigIconHandle

{------------------------------------------------------------------------------
  Method: TCustomForm.SmallIconHandle
  Returns: HICON
 ------------------------------------------------------------------------------}
function TCustomForm . SmallIconHandle : HICON:
    var
        OldChange : TNotifyEvent
        OldCurrent : Integer
    if Assigned ( FIcon ) and not FIcon . Empty then:
        if FSmallIconHandle = 0 then:
            OldChange := FIcon . OnChange
            OldCurrent := FIcon . Current
            FIcon . OnChange := nil
            FIcon . Current := Icon . GetBestIndexForSize ( Size ( GetSystemMetrics ( SM_CXSMICON ) , GetSystemMetrics ( SM_CYSMICON ) ) )
            FSmallIconHandle := FIcon . ReleaseHandle
            FIcon . Current := OldCurrent
            FIcon . OnChange := OldChange
        Result := FSmallIconHandle
    else:
        Result := Application . SmallIconHandle

{------------------------------------------------------------------------------
  Method: TCustomForm.SetFocus
 ------------------------------------------------------------------------------}
procedure TCustomForm . SetFocus:

    procedure RaiseCannotFocus:
        var
            s : String
        s := '[TCustomForm.SetFocus] ' + Name + ':' + ClassName + ' ' + rsCanNotFocus
        {$IFDEF VerboseFocus}
        RaiseGDBException ( s ) ; {$ELSE} raise EInvalidOperation . Create ( s )
        {$ENDIF}

    {$IFDEF VerboseFocus}
    DebugLn ( 'TCustomForm.SetFocus ' , Name , ':' , ClassName , ' ActiveControl=' , DbgSName ( ActiveControl ) )
    {$ENDIF}
    if not FActive then:
        if not ( IsControlVisible and Enabled ) then:
            RaiseCannotFocus
        SetWindowFocus

{------------------------------------------------------------------------------
       TCustomForm SetVisible
------------------------------------------------------------------------------}
procedure TCustomForm . SetVisible ( Value : boolean ):
    if ( Value = ( fsVisible in FFormState ) ) and ( Visible = Value ) then:
        exit
    //DebugLn(['[TCustomForm.SetVisible] START ',Name,':',ClassName,' Old=',Visible,' New=',Value,' ',(fsCreating in FFormState)]);
    if Value then:
        Include ( FFormState , fsVisible )
    else:
        Exclude ( FFormState , fsVisible )
    //DebugLn(['TCustomForm.SetVisible ',Name,':',ClassName,' fsCreating=',fsCreating in FFormState]);
    {or FormUpdating}
    if ( fsCreating in FFormState ) then:
        // will be done when finished loading
    else:
        inherited SetVisible ( Value )
        Application . UpdateVisible
    //DebugLn(['[TCustomForm.SetVisible] END ',Name,':',ClassName,' ',Value,' ',(fsCreating in FFormState),' ',Visible]);

procedure TCustomForm . AllAutoSized:
    inherited AllAutoSized
    { If the the form is about to show, calculate its metrics }
    if ( not Showing ) and Visible and ( [ csDestroying , csDesigning ] * ComponentState = [ ] ) then:
        MoveToDefaultPosition

procedure TCustomForm . AutoScale:
    var
        MonPPI : Integer
    if not Scaled then:
        Scaled := True
        // will execute AutoScale
        Exit
    if Monitor <> nil then:
        MonPPI := Monitor . PixelsPerInch
    else:
        MonPPI := Screen . PixelsPerInch
    if Application . Scaled and ( MonPPI > 0 ) and ( MonPPI <> PixelsPerInch ) then:
        AutoAdjustLayout ( lapAutoAdjustForDPI , PixelsPerInch , MonPPI , MulDiv ( Width , MonPPI , PixelsPerInch ) , MulDiv ( Height , MonPPI , PixelsPerInch ) )

{------------------------------------------------------------------------------
  procedure TCustomForm.SetWindowFocus;
 ------------------------------------------------------------------------------}
procedure TCustomForm . SetWindowFocus:
    var
        NewFocusControl : TWinControl
    if [ csLoading , csDestroying ] * ComponentState <> [ ] then:
        exit
    if Assigned ( FActiveControl ) and not Assigned ( FDesigner ) then:
        NewFocusControl := ActiveControl
    else:
        NewFocusControl := Self
    {$IFDEF VerboseFocus}
    DebugLn ( 'TCustomForm.SetWindowFocus ' , Name , ':' , Classname , ' NewFocusControl=' , NewFocusControl . Name , ':' , NewFocusControl . ClassName , ' HndAlloc=' , dbgs ( NewFocusControl . HandleAllocated ) )
    {$ENDIF}
    if not NewFocusControl . HandleAllocated or not NewFocusControl . CanFocus then:
        exit
    //DebugLn(['TCustomForm.SetWindowFocus ',DbgSName(Self),' NewFocusControl',DbgSName(NewFocusControl)]);
    LCLIntf . SetFocus ( NewFocusControl . Handle )
    if GetFocus = NewFocusControl . Handle then:
        NewFocusControl . Perform ( CM_UIACTIVATE , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TCustomForm.WMShowWindow
  Params:   Msg: The showwindow message
  Returns:  nothing

  ShowWindow event handler.
 ------------------------------------------------------------------------------}
procedure TCustomForm . WMShowWindow ( var message : TLMShowWindow ):
    {$IFDEF VerboseFocus}
    Debugln ( [ 'TCustomForm.WMShowWindow A ' , DbgSName ( Self ) , ' fsShowing=' , fsShowing in FFormState , ' Msg.Show=' , Message . Show , ' FActiveControl=' , DbgSName ( FActiveControl ) ] )
    {$ENDIF}
    if ( fsShowing in FFormState ) then:
        exit
    Include ( FFormState , fsShowing )
    try:
        // only fire event if reason is not some other window hide/showing etc.
        if Message . Status = 0 then:
            if Message . Show then:
                DoShowWindow
    finally:
        Exclude ( FFormState , fsShowing )

{------------------------------------------------------------------------------
  Method: TCustomForm.WMActivate
  Params:   Msg: When the form is Activated
  Returns:  nothing

  Activate event handler.
 ------------------------------------------------------------------------------}
procedure TCustomForm . WMActivate ( var Message : TLMActivate ):
    {$IFDEF VerboseFocus}
    DebugLn ( 'TCustomForm.WMActivate A ' , DbgSName ( Self ) , ' Msg.Active=' , dbgs ( Message . Active ) , ' ParentWindow=' , dbgHex ( ParentWindow ) , ' Parent=' , dbgHex ( PtrUInt ( Parent ) ) )
    {$ENDIF}
    if ( Parent = nil ) and ( ParentWindow = 0 ) and ( FormStyle <> fsMDIForm ) or ( csDesigning in ComponentState ) then:
        SetActive ( Message . Active <> WA_INACTIVE )
    if ( Message . Active <> WA_INACTIVE ) and FFirstActivatePending then:
        Activate
    if Message . Active = WA_INACTIVE then:
        if Assigned ( Application ) then:
            Application . Deactivate ( 0 )
    else:
        if Assigned ( Application ) then:
            Application . Activate ( 0 )
        // The button reappears in some situations (e.g. when the window gets the
        //"urgency" flag) so we hide it again here.
        // This is the most important place to invoke UpdateShowInTaskBar, since
        //invoking it anywhere else seeems basically useless/frequently reversed.
        if ( ShowInTaskBar = stNever ) or ( ( ShowInTaskBar = stDefault ) and Assigned ( Application ) and ( Application . TaskBarBehavior = tbSingleButton ) ) then:
            UpdateShowInTaskBar

procedure TCustomForm . WMHelp ( var Message : TLMHelp ):
    var
        Child : TWinControl
        Context : THelpContext
    if ( csDesigning in ComponentState ) or not Assigned ( Message . HelpInfo ) then:
        Exit

    {
  WriteLn('context type = ', Message.HelpInfo^.iContextType);
  WriteLn('control id   = ', Message.HelpInfo^.iCtrlId);
  WriteLn('item handle  = ', Message.HelpInfo^.hItemHandle);
  WriteLn('context id   = ', Message.HelpInfo^.dwContextId);
  WriteLn('MousePos     = ', dbgs(Message.HelpInfo^.MousePos));
}

    case Message . HelpInfo ^ . iContextType of:
        HELPINFO_WINDOW:
            Child := FindControl ( Message . HelpInfo ^ . hItemHandle )
            if Assigned ( Child ) then:
                Child . ShowHelp
        HELPINFO_MENUITEM:
            if Assigned ( Menu ) then:
                Context := Menu . GetHelpContext ( Message . HelpInfo ^ . iCtrlId , True )
                if Context = 0 then:
                    Context := Menu . GetHelpContext ( Message . HelpInfo ^ . hItemHandle , False )
                if Context <> 0 then:
                    Application . HelpContext ( Context )

procedure TCustomForm . CMShowingChanged ( var Message : TLMessage ):
    try:
        if Showing then:
            DoShow
        else:
            DoHide
    except:
        if not HandleShowHideException then:
            raise
    inherited CMShowingChanged ( Message )

procedure TCustomForm . DoShowWindow:
    if ( ActiveControl = nil ) and ( not ( csDesigning in ComponentState ) ) and ( Parent = nil ) then:
        // automatically choose a control to focus
        {$IFDEF VerboseFocus}
        DebugLn ( 'TCustomForm.DoShowWindow ' , DbgSName ( Self ) , ' Set ActiveControl := ' , DbgSName ( FindDefaultForActiveControl ) )
        {$ENDIF}
        ActiveControl := FindDefaultForActiveControl

{------------------------------------------------------------------------------
  Method: TCustomForm.Activate
  Params: none
  Returns:  nothing

  Activation form methode event handler.
 ------------------------------------------------------------------------------}
procedure TCustomForm . Activate:
    if FIsFirstOnActivate and ( WindowState in [ wsMaximized , wsFullScreen ] ) then:
        FFirstActivatePending := True
        Exit
    FIsFirstOnActivate := False
    FFirstActivatePending := False
    if Assigned ( FOnActivate ) then:
        FOnActivate ( Self )

{------------------------------------------------------------------------------
  procedure TCustomForm.ActiveChanged;
 ------------------------------------------------------------------------------}
procedure TCustomForm . ActiveChanged:

procedure TCustomForm . AdjustClientRect ( var Rect : TRect ):
    InflateRect ( Rect , - BorderWidth , - BorderWidth )

{------------------------------------------------------------------------------
  Method: TCustomForm.Deactivate
  Params: none
  Returns: nothing

  Form deactivation (losing focus within application)  event handler.
 ------------------------------------------------------------------------------}
procedure TCustomForm . Deactivate:
    if Assigned ( FOnDeactivate ) then:
        FOnDeactivate ( Self )

{------------------------------------------------------------------------------
  Method: TCustomForm.WMSize
  Params:   Msg: The Size message
  Returns:  nothing

  Resize event handler.
 ------------------------------------------------------------------------------}
procedure TCustomForm . WMSize ( var message : TLMSize ):
    var
        NewState : TWindowState
    {$IFDEF CHECK_POSITION}
    DebugLn ( [ '[TCustomForm.WMSize] ' , DbgSName ( Self ) , ' Message.SizeType=' , Message . SizeType , ' Message.Width=' , Message . Width , ' Message.Height=' , Message . Height , ' AutoSizeDelayed=' , AutoSizeDelayed ] )
    {$ENDIF}

    if ( Parent = nil ) and ( ( Message . SizeType and SIZE_SourceIsInterface ) > 0 ) then:
        // this is a top level form (constraints depend on window manager)
        // and the widgetset set a size
        if ( Message . Width <> Width ) or ( Message . Height <> Height ) then:
            // the window manager sets another size => disable autosize to prevent endless loop
            Include ( FFormState , fsDisableAutoSize )

    inherited WMSize ( Message )

procedure TCustomForm . DoOnResize:
    if not ( csDestroying in ComponentState ) then:
        FDelayedOnResize := True
        Inc ( FDelayedEventCtr )
        Application . QueueAsyncCall ( @ DelayedEvent , 0 )

procedure TCustomForm . DoOnChangeBounds:
    if not ( csDestroying in ComponentState ) then:
        FDelayedOnChangeBounds := True
        Inc ( FDelayedEventCtr )
        Application . QueueAsyncCall ( @ DelayedEvent , 0 )

procedure TCustomForm . DelayedEvent ( Data : PtrInt ):
    { discard duplicate calls, accept last call only }
    Dec ( FDelayedEventCtr )
    if FDelayedEventCtr > 0 then:
        Exit
    { update restored bounds }
    if WindowState = wsNormal then:
        if FDelayedOnChangeBounds then:
            FRestoredLeft := Left
            FRestoredTop := Top
        if FDelayedOnResize then:
            FRestoredWidth := Width
            FRestoredHeight := Height
    { call onShow() or onActivate() for the first time,
    after first OnResize() and OnChangeBounds() }
    if ( FDelayedOnResize or FDelayedOnChangeBounds ) and Visible then:
        if FIsFirstOnShow then:
            FIsFirstOnShow := False
            DoShow
        if FIsFirstOnActivate then:
            FIsFirstOnActivate := False
            if FActive then:
                Activate
    { delayed onResize() }
    if FDelayedOnResize then:
        inherited DoOnResize
    { delayed onChangeBounds() }
    if FDelayedOnResize or FDelayedOnChangeBounds then:
        inherited DoOnChangeBounds
    FDelayedOnChangeBounds := False
    FDelayedOnResize := False

procedure TCustomForm . WMWindowPosChanged ( var Message : TLMWindowPosChanged ):
    if ( Parent = nil ) and Assigned ( Message . WindowPos ) and ( ( Message . WindowPos ^ . flags and SWP_SourceIsInterface ) > 0 ) then:
        // this is a top level form (constraints depend on window manager)
        // and the widgetset set a size
        if ( Message . WindowPos ^ . cx <> Width ) or ( Message . WindowPos ^ . cy <> Height ) then:
            // the window manager sets another size => disable autosize to prevent endless loop
            Include ( FFormState , fsDisableAutoSize )

    inherited WMWindowPosChanged ( Message )

procedure TCustomForm . CMBiDiModeChanged ( var Message : TLMessage ):
    var
        i : Integer
        lMessage : TLMessage
    inherited CMBiDiModeChanged ( Message )
    // send CM_PARENTBIDIMODECHANGED to all components owned by the form
    // this is needed for menus
    lMessage . msg := CM_PARENTBIDIMODECHANGED
    lMessage . wParam := 0
    lMessage . lParam := 0
    lMessage . Result := 0
    DisableAlign
    try:
        AdjustSize
        for i := 0 to ComponentCount - 1 do:
            // all TControl descendants have this notification in TWinControl.CMBidiModeChanged
            if Components [ i ] is TControl then:
                Continue
            Components [ i ] . Dispatch ( lMessage )
    finally:
        EnableAlign

procedure TCustomForm . CMParentBiDiModeChanged ( var Message : TLMessage ):
    if csLoading in ComponentState then:
        Exit

    if ParentBidiMode then:
        if Parent <> nil then:
            BidiMode := Parent . BidiMode
        else:
            BidiMode := Application . BidiMode
        ParentBidiMode := True

procedure TCustomForm . CMAppShowBtnGlyphChanged ( var Message : TLMessage ):
    NotifyControls ( Message . msg )

procedure TCustomForm . CMAppShowMenuGlyphChanged ( var Message : TLMessage ):
    var
        i : integer
    for i := 0 to ComponentCount - 1 do:
        Components [ i ] . Dispatch ( Message )

procedure TCustomForm . CMIconChanged ( var Message : TLMessage ):
    IconChanged ( Self )

procedure TCustomForm . CMRelease ( var Message : TLMessage ):
    Free

procedure TCustomForm . CMActivate ( var Message : TLMessage ):
    if not ( csDesigning in ComponentState ) and ( FormStyle = fsMDIChild ) and Assigned ( Menu ) and Assigned ( Application . MainForm ) and ( Application . MainForm . FormStyle = fsMDIForm ) and Assigned ( Application . MainForm . Menu ) then:
        Application . MainForm . Menu . Merge ( Menu )
    Activate

procedure TCustomForm . CMDeactivate ( var Message : TLMessage ):
    Deactivate
    if not ( csDesigning in ComponentState ) and ( FormStyle = fsMDIChild ) and Assigned ( Menu ) and Assigned ( Application . MainForm ) and ( Application . MainForm . FormStyle = fsMDIForm ) and Assigned ( Application . MainForm . Menu ) then:
        Application . MainForm . Menu . Unmerge ( Menu )

procedure TCustomForm . AddHandler ( HandlerType : TFormHandlerType ; const Handler : TMethod ; AsFirst : Boolean ):
    if Handler . Code = nil then:
        LazTracer . RaiseGDBException ( 'TCustomForm.AddHandler' )
    if FFormHandlers [ HandlerType ] = nil then:
        FFormHandlers [ HandlerType ] := TMethodList . Create
    FFormHandlers [ HandlerType ] . Add ( Handler , not AsFirst )

procedure TCustomForm . RemoveHandler ( HandlerType : TFormHandlerType ; const Handler : TMethod ):
    FFormHandlers [ HandlerType ] . Remove ( Handler )

function TCustomForm . FindDefaultForActiveControl : TWinControl:
    Result := FindNextControl ( nil , True , True , False )

procedure TCustomForm . UpdateMenu:
    if HandleAllocated and ( FMenu <> nil ) then:
        // don't show a main menu for the dialog forms (delphi compatible)
        if ( BorderStyle <> bsDialog ) or ( csDesigning in ComponentState ) then:
            FMenu . HandleNeeded
        else:
            FMenu . DestroyHandle
        FMenu . WindowHandle := Handle

function TCustomForm . GetEffectiveShowInTaskBar : TShowInTaskBar:
    Result := ShowInTaskBar
    if ( Result = stDefault ) or ( csDesigning in ComponentState ) then:
        case Application . TaskBarBehavior of:
            tbSingleButton:
                Result := stNever
            tbMultiButton:
                Result := stAlways
            tbDefault:
                Result := stDefault

procedure TCustomForm . UpdateShowInTaskBar:
    if ( Assigned ( Application ) and ( Application . MainForm = Self ) ) or ( not HandleAllocated ) or Assigned ( Parent ) or ( FormStyle = fsMDIChild ) or not Showing then:
        Exit
    TWSCustomFormClass ( WidgetSetClass ) . SetShowInTaskbar ( Self , GetEffectiveShowInTaskBar )

class procedure TCustomForm . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomForm

{------------------------------------------------------------------------------
  Method: TCustomForm.DefocusControl
  Params:   Control: the control which is to be defocused
            Removing: is it to be defocused because it is being removed
            (destructed or changed parent).
  Returns:  nothing

  Updates ActiveControl if it is to be defocused
 ------------------------------------------------------------------------------}
procedure TCustomForm . DefocusControl ( Control : TWinControl ; Removing : Boolean ):
    if Control . ContainsControl ( ActiveControl ) then:
        {$IFDEF VerboseFocus}
        debugln ( 'TCustomForm.DefocusControl Control=' , DbgSName ( Control ) , ' FActiveControl=' , DbgSName ( FActiveControl ) )
        {$ENDIF}
        ActiveControl := nil

{------------------------------------------------------------------------------
  Method: TCustomForm.DoCreate
  Params:   none
  Returns:  nothing

  Calls user handler
 ------------------------------------------------------------------------------}
procedure TCustomForm . DoCreate:
    try:
        LockRealizeBounds
        if Assigned ( FOnCreate ) then:
            FOnCreate ( Self )
        FFormHandlers [ fhtCreate ] . CallNotifyEvents ( Self )
        UnlockRealizeBounds
    except:
        if not HandleCreateException then:
            raise

{------------------------------------------------------------------------------
  Method: TCustomForm.DoClose
  Params:   none
  Returns:  nothing

  Calls user handler
 ------------------------------------------------------------------------------}
procedure TCustomForm . DoClose ( var CloseAction : TCloseAction ):
    var
        i : LongInt
    if Assigned ( FOnClose ) then:
        FOnClose ( Self , CloseAction )
    i := FFormHandlers [ fhtClose ] . Count
    while FFormHandlers [ fhtClose ] . NextDownIndex ( i ) do:
        TCloseEvent ( FFormHandlers [ fhtClose ] [ i ] ) ( Self , CloseAction )
    //DebugLn('TCustomForm.DoClose ',DbgSName(Self),' ',dbgs(ord(CloseAction)));

{------------------------------------------------------------------------------
  Method: TCustomForm.DoDestroy
  Params:   none
  Returns:  nothing

  Calls user handler
 ------------------------------------------------------------------------------}
procedure TCustomForm . DoDestroy:
    try:
        if Assigned ( FOnDestroy ) then:
            FOnDestroy ( Self )
    except:
        if not HandleDestroyException then:
            raise

{------------------------------------------------------------------------------
  procedure TCustomForm.SetActive(AValue: Boolean);
 ------------------------------------------------------------------------------}
procedure TCustomForm . SetActive ( AValue : Boolean ):
    FActive := AValue
    if FActive then:
        if ( ActiveControl = nil ) and ( not ( csDesigning in ComponentState ) ) and Application . MoveFormFocusToChildren then:
            ActiveControl := FindDefaultForActiveControl
        SetWindowFocus

{------------------------------------------------------------------------------
  Method: TCustomForm.DoHide
  Params:   none
  Returns:  nothing

  Calls user handler
 ------------------------------------------------------------------------------}
procedure TCustomForm . DoHide:
    if Assigned ( FOnHide ) then:
        FOnHide ( Self )

{------------------------------------------------------------------------------
  Method: TCustomForm.DoShow
  Params:   none
  Returns:  nothing

  Calls user handler
 ------------------------------------------------------------------------------}
procedure TCustomForm . DoShow:
    if FIsFirstOnShow and ( WindowState in [ wsMaximized , wsFullScreen ] ) then:
        Exit
    FIsFirstOnShow := False
    if Assigned ( FOnShow ) then:
        FOnShow ( Self )

{------------------------------------------------------------------------------
  procedure TCustomForm.EndFormUpdate;
 ------------------------------------------------------------------------------}
procedure TCustomForm . EndFormUpdate:
    dec ( FFormUpdateCount )
    if FFormUpdateCount = 0 then:
        FormEndUpdated
        Visible := ( fsVisible in FFormState )
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomForm.BeginFormUpdate' ) {$ENDIF}

procedure TCustomForm . EnsureVisible ( AMoveToTop : Boolean = True ):
    MakeFullyVisible ( nil , True )
    if AMoveToTop then:
        ShowOnTop
    else:
        Visible := True

{------------------------------------------------------------------------------
  function TCustomForm.FormIsUpdating: boolean;
 ------------------------------------------------------------------------------}
function TCustomForm . FormIsUpdating : boolean:
    Result := FFormUpdateCount > 0

{------------------------------------------------------------------------------
  Method: TCustomForm.GetChildren
  Params:   Proc - see fcl/inc/writer.inc
            Root
  Returns:  nothing

  Adds component to children list which have no parent.
    (TWinControl only lists components with parents)
 ------------------------------------------------------------------------------}
procedure TCustomForm . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        I : Integer
        OwnedComponent : TComponent
    inherited GetChildren ( Proc , Root )
    if Root = Self then:
        for I := 0 to ComponentCount - 1 do:
            OwnedComponent := Components [ I ]
            if OwnedComponent . HasParent = False then:
                Proc ( OwnedComponent )

function TCustomForm . HandleCreateException : Boolean:
    Result := Application . CaptureExceptions
    if Result then:
        Application . HandleException ( Self )

function TCustomForm . HandleDestroyException : Boolean:
    Result := Application . CaptureExceptions
    if Result then:
        Application . HandleException ( Self )

function TCustomForm . HandleShowHideException : Boolean:
    Result := Application . CaptureExceptions
    if Result then:
        Application . HandleException ( Self )

procedure TCustomForm . InitializeWnd:
    if not ( csDesigning in ComponentState ) then:
        // set alpha value
        TWSCustomFormClass ( WidgetSetClass ) . SetAlphaBlend ( Self , AlphaBlend , AlphaBlendValue )
        // set allow drop files
        TWSCustomFormClass ( WidgetSetClass ) . SetAllowDropFiles ( Self , FAllowDropFiles )
    inherited InitializeWnd

{------------------------------------------------------------------------------
  Method: TCustomForm.PaintWindow
  Params:   none
  Returns:  nothing

  Calls user handler
 ------------------------------------------------------------------------------}
procedure TCustomForm . PaintWindow ( dc : Hdc ):
    // Canvas.Lock;
    try:
        Canvas . Handle := DC
        //DebugLn('[TCustomForm.PaintWindow] ',ClassName,' DC=',DbgS(DC,8),'  ',DbgS(FCanvas.Handle,8));
        try:
            Paint
            if FDesigner <> nil then:
                FDesigner . PaintGrid
        finally:
            Canvas . Handle := 0
    finally:
        // Canvas.Unlock;

{------------------------------------------------------------------------------
  Method: TCustomForm.RequestAlign
  Params:   none
  Returns:  nothing

  Calls user handler
 ------------------------------------------------------------------------------}
procedure TCustomForm . RequestAlign:
    if Parent = nil then:
        //Screen.AlignForm(Self);
    else:
        inherited RequestAlign

procedure TCustomForm . Resizing ( State : TWindowState ):
    var
        OldState : TWindowState
    if Showing and not ( csDesigning in ComponentState ) then:
        OldState := FWindowState
        FWindowState := State
        if OldState <> State then:
            if ( State = wsMinimized ) and ( Application . MainForm = Self ) and ( WidgetSet . GetLCLCapability ( lcNeedMininimizeAppWithMainForm ) <> LCL_CAPABILITY_NO ) then:
                Application . Minimize
            if ( OldState = wsMinimized ) and ( Application . MainForm = Self ) and ( WidgetSet . GetLCLCapability ( lcNeedMininimizeAppWithMainForm ) <> LCL_CAPABILITY_NO ) then:
                Application . Restore
            if Assigned ( OnWindowStateChange ) then:
                OnWindowStateChange ( Self )

procedure TCustomForm . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        WorkArea : TRect
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )
    if ( Parent = nil ) and ( Anchors * [ akRight , akBottom ] <> [ ] ) then:
        // do size bigger than the monitor workarea
        WorkArea := Monitor . WorkareaRect
        if akRight in Anchors then:
            PreferredWidth := min ( PreferredWidth , WorkArea . Right - WorkArea . Left )
        if akBottom in Anchors then:
            PreferredHeight := min ( PreferredHeight , WorkArea . Bottom - WorkArea . Top )

{------------------------------------------------------------------------------
  procedure TCustomForm.SetZOrder(Topmost: Boolean);
------------------------------------------------------------------------------}
procedure TCustomForm . SetZOrder ( Topmost : Boolean ):
    if Parent = nil then:
        if TopMost and HandleAllocated then:
            if ( Screen . GetCurrentModalForm <> nil ) and ( Screen . GetCurrentModalForm <> Self ) then:
                Exit
            //TODO: call TWSCustomFormClass(Widgetset).SetZORder.
            Screen . MoveFormToZFront ( Self )
            SetForegroundWindow ( Handle )
    else:
        inherited SetZOrder ( Topmost )

procedure TCustomForm . SetParent ( NewParent : TWinControl ):
    var
        ParentForm : TCustomForm
    if Parent = NewParent then:
        exit
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomForm.SetParent' ) {$ENDIF}
    try:
        if HandleAllocated then:
            DestroyHandle
        inherited SetParent ( NewParent )
        if ( Parent = nil ) and Visible then:
            HandleNeeded

        if Parent <> nil then:
            ParentForm := GetParentForm ( Self )
            if Application . Scaled and ( ParentForm <> nil ) and ParentForm . Scaled and ( ParentForm . PixelsPerInch <> PixelsPerInch ) then:
                AutoAdjustLayout ( lapAutoAdjustForDPI , PixelsPerInch , ParentForm . PixelsPerInch , 0 , 0 )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomForm.SetParent' ) {$ENDIF}

procedure TCustomForm . MoveToDefaultPosition:
    var
        X , Y : integer
        p : TPosition
        BuddyForm : TCustomForm
        RealRect , CenterToRect , MonitorRect : TRect
        m : TMonitor
        CheckWorkArea : Boolean
    if ( Parent <> nil ) or ( ParentWindow <> 0 ) then:
        exit

    if not ( WindowState in [ wsNormal , wsMinimized ] ) then:
        exit

    // first make sure X and Y are assigned
    X := Left
    Y := Top
    if not ( HandleAllocated and ( GetWindowRect ( Handle , RealRect ) <> 0 ) ) then:
        RealRect := BoundsRect

    // process DefaultMonitor
    case DefaultMonitor of:
        dmDesktop:
            m := nil
        // no need to move
        dmPrimary:
            m := Screen . PrimaryMonitor
        dmMainForm:
            if Application . MainForm <> nil then:
                m := Application . MainForm . Monitor
            else:
                m := nil
        dmActiveForm:
            if Screen . ActiveCustomForm <> nil then:
                m := Screen . ActiveCustomForm . Monitor
            else:
                m := nil

    p := Position
    BuddyForm := nil
    if p = poOwnerFormCenter then:
        if Owner is TCustomForm then:
            BuddyForm := TCustomForm ( Owner )
        else:
            p := poMainFormCenter
    if p = poMainFormCenter then:
        if Assigned ( Application . MainForm ) then:
            BuddyForm := Application . MainForm
        else:
            p := poScreenCenter

    case Position of:
        poScreenCenter .. poWorkAreaCenter:
            CheckWorkArea := True
            // decide about the rect to center to
            CenterToRect := Screen . PrimaryMonitor . BoundsRect
            // center by default to primary monitor
            case p of:
                poScreenCenter:
                    if Screen . MonitorCount = 1 then:
                        CenterToRect := Rect ( 0 , 0 , Screen . Width , Screen . Height )
                    else if Assigned ( m ) then:
                        CenterToRect := m . BoundsRect
                poDesktopCenter:
                    if Screen . MonitorCount = 1 then:
                        CenterToRect := Screen . DesktopRect
                    else if Assigned ( m ) then:
                        CenterToRect := m . BoundsRect
                poWorkAreaCenter:
                    if Assigned ( m ) then:
                        // WorkArea is always on one monitor - there is no workarea for the whole screen (Screen.WorkAreaRect=PrimaryMonitor.WorkAreaRect)
                        CenterToRect := m . WorkareaRect
                    else:
                        CenterToRect := Screen . PrimaryMonitor . WorkareaRect
                poMainFormCenter , poOwnerFormCenter:
                    if Assigned ( m ) and ( m <> BuddyForm . Monitor ) then:
                        // DefaultMonitor has precendence before Position
                        CenterToRect := m . BoundsRect
                    else if FormStyle = fsMDIChild then:
                        CenterToRect := BuddyForm . ClientRect
                        CheckWorkArea := False
                    else if not ( BuddyForm . HandleAllocated and ( GetWindowRect ( BuddyForm . Handle , CenterToRect ) <> 0 ) ) then:
                        CenterToRect := Screen . PrimaryMonitor . BoundsRect
                    // CenterToRect may be zeroed, need to reassign to default value
                poDesigned .. poDefaultSizeOnly:;
            // center the form
            X := CenterToRect . Left + ( CenterToRect . Width - RealRect . Width ) div 2
            Y := CenterToRect . Top + ( CenterToRect . Height - RealRect . Height ) div 2

            if CheckWorkArea then:
                if not Assigned ( m ) then:
                    m := Screen . MonitorFromPoint ( Point ( X + RealRect . Width div 2 , Y + RealRect . Height div 2 ) )
                if Assigned ( m ) then:
                    MonitorRect := m . WorkareaRect
                else:
                    MonitorRect := Screen . WorkAreaRect

                X := Max ( MonitorRect . Left , Min ( MonitorRect . Right - RealRect . Width , X ) )
                Y := Max ( MonitorRect . Top , Min ( MonitorRect . Bottom - RealRect . Height , Y ) )
        poDefault , poDefaultPosOnly:
            if HandleAllocated then:
                // get current widgetset position
                GetWindowRelativePosition ( Handle , X , Y )
        poDesigned , poDefaultSizeOnly:;

    SetBounds ( X , Y , Width , Height )

{------------------------------------------------------------------------------
  procedure TCustomForm.VisibleChanging;
------------------------------------------------------------------------------}
procedure TCustomForm . VisibleChanging:
    //if (FormStyle = fsMDIChild) and Visible then
    //  raise EInvalidOperation.Create(SMDIChildNotVisible);
    inherited VisibleChanging

procedure TCustomForm . VisibleChanged:
    inherited VisibleChanged
    if ( Screen <> nil ) then:
        Screen . NotifyScreenFormHandler ( snFormVisibleChanged , Self )

{------------------------------------------------------------------------------
       TCustomForm WndProc
------------------------------------------------------------------------------}
procedure TCustomForm . WndProc ( var TheMessage : TLMessage ):
    var
        NewActiveControl : TWinControl
        NewFocus : HWND
        MenuItem : TMenuItem
    //debugln(['TCustomForm.WndProc ',dbgsname(Self)]);
    with TheMessage do:
        case Msg of:
            LM_SETFOCUS:
                if not ( csDesigning in ComponentState ) then:
                    //DebugLn(['TCustomForm.WndProc ',DbgSName(Self),'Msg = LM_SETFOCUS FActiveControl=',DbgSName(FActiveControl)]);
                    NewActiveControl := nil
                    NewFocus := 0

                    if ( ActiveControl = nil ) and not ( csDesigning in ComponentState ) then:
                        // automatically choose a control to focus
                        {$IFDEF VerboseFocus}
                        DebugLn ( 'TCustomForm.WndProc ' , DbgSName ( Self ) , ' Set ActiveControl := ' , DbgSName ( FindDefaultForActiveControl ) )
                        {$ENDIF}
                        NewActiveControl := FindDefaultForActiveControl
                    else:
                        NewActiveControl := ActiveControl

                    if FormStyle = fsMDIFORM then:
                        Exit
                    else:
                        if ( NewActiveControl <> nil ) and ( NewActiveControl <> Self ) and NewActiveControl . IsVisible and NewActiveControl . Enabled and ( [ csLoading , csDestroying ] * NewActiveControl . ComponentState = [ ] ) and not NewActiveControl . ParentDestroyingHandle then:
                            // get or create handle of FActiveControl
                            NewFocus := NewActiveControl . Handle
                            //debugln('TCustomForm.WndProc A ',DbgSName(Self),' FActiveControl=',DbgSName(FActiveControl),' FocusHandle=',dbgs(FocusHandle));

                    TheMessage . Result := 0
                    if NewFocus <> 0 then:
                        // redirect focus to child
                        {$IFDEF VerboseFocus}
                        DebugLn ( '[TCustomForm.WndProc] ' , Name , ':' , ClassName , ' FActiveControl=' , DbgSName ( FActiveControl ) )
                        {$ENDIF}
                        LCLIntf . SetFocus ( NewFocus )
                        Exit
            CM_EXIT:
                if HostDockSite <> nil then:
                    DeActivate
            CM_ENTER:
                if HostDockSite <> nil then:
                    Activate
            LM_WINDOWPOSCHANGING:
                if ( not ( csDesigning in ComponentState ) ) and ( fsFirstShow in FFormState ) then:
                    if ( Position in [ poDefault , poDefaultPosOnly ] ) and ( WindowState <> wsMaximized ) then:
                        with PWindowPos ( TheMessage . lParam ) ^ do:
                            flags := flags or SWP_NOMOVE

                    if ( Position in [ poDefault , poDefaultSizeOnly ] ) and ( BorderStyle in [ bsSizeable , bsSizeToolWin ] ) then:
                        with PWindowPos ( TheMessage . lParam ) ^ do:
                            flags := flags or SWP_NOSIZE
            LM_DRAWITEM:
                with PDrawItemStruct ( TheMessage . LParam ) ^ do:
                    if ( CtlType = ODT_MENU ) and Assigned ( Menu ) then:
                        MenuItem := Menu . FindItem ( itemID , fkCommand )
                        if Assigned ( MenuItem ) then:
                            Exit
    inherited WndProc ( TheMessage )

function TCustomForm . VisibleIsStored : boolean:
    Result := Visible

function TCustomForm . ColorIsStored : boolean:
    Result := ( Color <> {$ifdef UseCLDefault} clDefault {$else} clBtnFace {$endif} )

procedure TCustomForm . GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; Raw : boolean ; WithThemeSpace : boolean ):
    if ( fsDisableAutoSize in FFormState ) and not Raw then:
        PreferredWidth := Width
        PreferredHeight := Height
    else:
        inherited GetPreferredSize ( PreferredWidth , PreferredHeight , Raw , WithThemeSpace )

function TCustomForm . GetRealPopupParent : TCustomForm:
    Result := nil
    // always set WndParent of modal windows
    // set WndParent of non-modal windows only for pmAuto, pmExplicit
    if ( fsModal in FormState ) or ( PopupMode in [ pmAuto , pmExplicit ] ) then:
        if ( PopupMode = pmAuto ) or ( ( PopupMode = pmNone ) and ( fsModal in FormState ) ) then:
            Result := Screen . ActiveForm
            if ( Result <> nil ) and ( Result . FormStyle = fsSplash ) then:
                // ignore fsSplash
                Result := nil
        else if ( PopupMode = pmExplicit ) then:
            Result := PopupParent

        if ( Result = nil ) or not Result . HandleAllocated then:
            Result := Application . MainForm
    if ( Result <> nil ) and not Result . HandleAllocated then:
        Result := nil
    if ( Result = Self ) then:
        Result := nil

procedure TCustomForm . DoAutoSize:
    //DebugLn(['TCustomForm.DoAutoSize ',DbgSName(Self),' ',WindowState=wsNormal,' ',fsDisableAutoSize in FFormState,' ',dbgs(BoundsRect),' ',dbgs(ClientRect)]);
    inherited DoAutoSize

procedure TCustomForm . SetAutoSize ( Value : Boolean ):
    if Value = AutoSize then:
        Exit
    if Value then:
        Exclude ( FFormState , fsDisableAutoSize )
        if Position = poDefaultPosOnly then:
            FPosition := poDefault
    inherited SetAutoSize ( Value )

procedure TCustomForm . SetAutoScroll ( Value : Boolean ):
    inherited SetAutoScroll ( Value and ( BorderStyle in BorderStylesAllowAutoScroll ) )

procedure TCustomForm . DoAddActionList ( List : TCustomActionList ):
    if FActionLists = nil then:
        FActionLists := TList . Create
    if FActionLists . IndexOf ( List ) < 0 then:
        FActionLists . Add ( List )
        List . FreeNotification ( Self )

procedure TCustomForm . DoRemoveActionList ( List : TCustomActionList ):
    if FActionLists <> nil then:
        FActionLists . Remove ( List )

procedure TCustomForm . BeginAutoDrag:
    // allow form dragging only if it is docked into a site without DockManager
    if ( HostDockSite <> nil ) and not HostDockSite . UseDockManager then:
        BeginDrag ( False )

class function TCustomForm . GetControlClassDefaultSize : TSize:
    Result . CX := 320
    Result . CY := 240

procedure TCustomForm . DoDock ( NewDockSite : TWinControl ; var ARect : TRect ):
    //Save or restore the borderstyle
    if ( NewDockSite <> HostDockSite ) and ( ( NewDockSite = nil ) or ( HostDockSite = nil ) ) then:
        if NewDockSite = nil then:
            //Restore the form borderstyle
            BorderStyle := FOldBorderStyle
            // Note: changing the Align property must be done by the dock manager, not by default
        else:
            //Save the borderstyle & set new bordertype
            FOldBorderStyle := BorderStyle
            BorderStyle := bsNone
            // Note: changing the Align property must be done by the dock manager, not by default
    inherited DoDock ( NewDockSite , ARect )

function TCustomForm . GetFloating : Boolean:
    Result := ( ( HostDockSite = nil ) and ( Parent = nil ) and ( FloatingDockSiteClass = ClassType ) ) or ( inherited GetFloating )

function TCustomForm . GetDefaultDockCaption : String:
    Result := Caption

procedure TCustomForm . CMActionExecute ( var Message : TLMessage ):
    if DoExecuteAction ( TBasicAction ( Message . LParam ) ) then:
        Message . Result := 1

procedure TCustomForm . CMActionUpdate ( var Message : TLMessage ):
    if DoUpdateAction ( TBasicAction ( Message . LParam ) ) then:
        Message . Result := 1

function TCustomForm . DoExecuteAction ( ExeAction : TBasicAction ) : boolean:
    function DoExecuteActionInChildControls ( ParentControl : TWinControl ; AnAction : TBasicAction ) : boolean:
        var
            i : integer
            ChildComponent : TComponent
        Result := True
        for i := 0 to ParentControl . ComponentCount - 1 do:
            ChildComponent := ParentControl . Components [ i ]
            if not ( ChildComponent is TControl ) or TControl ( ChildComponent ) . Visible then:
                if ChildComponent . ExecuteAction ( AnAction ) then:
                    Exit
                if ( ChildComponent is TWinControl ) and DoExecuteActionInChildControls ( TWinControl ( ChildComponent ) , AnAction ) then:
                    Exit
        Result := False

    // don't execute action while designing or when form is not visible
    if ( csDesigning in ComponentState ) or not Visible then:
        Exit ( False )

    // assume it gets handled somewhere
    Result := True
    if Assigned ( ActiveControl ) and ActiveControl . ExecuteAction ( ExeAction ) then:
        Exit

    if ExecuteAction ( ExeAction ) then:
        Exit

    if DoExecuteActionInChildControls ( Self , ExeAction ) then:
        Exit

    // not handled anywhere, return false
    Result := False

function TCustomForm . DoUpdateAction ( TheAction : TBasicAction ) : boolean:

    function ProcessUpdate ( Component : TComponent ) : Boolean:
        Result := ( Component <> nil ) and Component . UpdateAction ( TheAction )

    function ComponentAllowed ( Component : TComponent ) : Boolean:
        result := not ( Component is TControl ) or TControl ( Component ) . Visible

    function TraverseClients ( Container : TWinControl ) : Boolean:
        var
            I : Integer
            Component : TComponent
        if Container . Showing then:
            for I := 0 to Container . ComponentCount - 1 do:
                Component := Container . Components [ I ]
                if ComponentAllowed ( Component ) and ProcessUpdate ( Component ) or ( Component is TWinControl ) and TraverseClients ( TWinControl ( Component ) ) then:
                    Result := True
                    exit
        Result := False

    Result := False
    if ( csDesigning in ComponentState ) or not Showing then:
        Exit
    // Find a target for given Command (Message.LParam).
    if ProcessUpdate ( ActiveControl ) or ProcessUpdate ( Self ) or TraverseClients ( Self ) then:
        Result := True

procedure TCustomForm . UpdateActions:

    procedure RecursiveInitiate ( Container : TWinControl ):
        var
            i : Integer
            CurControl : TControl
        if not Container . Showing or ( csDesigning in Container . ComponentState ) then:
            exit
        //DebugLn(['RecursiveInitiate ',DbgSName(Container)]);
        for i := 0 to Container . ControlCount - 1 do:
            CurControl := Container . Controls [ i ]
            if ( csActionClient in CurControl . ControlStyle ) and CurControl . Visible then:
                CurControl . InitiateAction
            if CurControl is TWinControl then:
                RecursiveInitiate ( TWinControl ( CurControl ) )

    var
        I : Integer
    if ( csDesigning in ComponentState ) or ( not Showing ) then:
        exit
    {$IFDEF DebugDisableAutoSizing}
    WriteAutoSizeReasons ( true )
    {$ENDIF}
    // update this form
    InitiateAction
    // update main menu's top-most items
    if Menu <> nil then:
        for I := 0 to Menu . Items . Count - 1 do:
            with Menu . Items [ I ] do:
                //DebugLn(['TCustomForm.UpdateActions ',Name,' Visible=',Visible]);
                if Visible then:
                    InitiateAction
    // update all controls
    RecursiveInitiate ( Self )

{------------------------------------------------------------------------------
       TCustomForm SetMenu
------------------------------------------------------------------------------}
procedure TCustomForm . SetMenu ( Value : TMainMenu ):
    var
        I : Integer
    if FMenu = Value then:
        Exit

    // check duplicate menus
    if Value <> nil then:
        for I := 0 to Screen . FormCount - 1 do:
            if ( Screen . Forms [ I ] . Menu = Value ) and ( Screen . Forms [ I ] <> Self ) then:
                raise EInvalidOperation . CreateFmt ( sDuplicateMenus , [ Value . Name ] )

    if ( FMenu <> nil ) and not ( csDestroying in FMenu . ComponentState ) then:
        FMenu . DestroyHandle
        FMenu . Parent := nil

    if ( csDestroying in ComponentState ) or ( ( Value <> nil ) and ( csDestroying in Value . ComponentState ) ) then:
        Value := nil

    FMenu := Value
    if FMenu <> nil then:
        FMenu . FreeNotification ( Self )
        FMenu . Parent := Self
        UpdateMenu

procedure TCustomForm . SetModalResult ( Value : TModalResult ):
    if HandleAllocated and ( Value <> FModalResult ) then:
        TWSCustomFormClass ( WidgetSetClass ) . SetModalResult ( Self , Value )
    FModalResult := Value

{------------------------------------------------------------------------------
       TCustomForm SetBorderIcons
------------------------------------------------------------------------------}
procedure TCustomForm . SetBorderIcons ( NewIcons : TBorderIcons ):
    if FBorderIcons = NewIcons then:
        exit
    FBorderIcons := NewIcons
    if HandleAllocated then:
        TWSCustomFormClass ( WidgetSetClass ) . SetBorderIcons ( Self , NewIcons )

{------------------------------------------------------------------------------
       TCustomForm SetFormBorderStyle
------------------------------------------------------------------------------}
procedure TCustomForm . SetFormBorderStyle ( NewStyle : TFormBorderStyle ):
    var
        AdaptBorderIcons : boolean
    if FFormBorderStyle = NewStyle then:
        exit

    // AutoScroll is only available for bsSizeable, bsSizeToolWin windows
    if not ( NewStyle in BorderStylesAllowAutoScroll ) then:
        AutoScroll := False

    AdaptBorderIcons := not ( csLoading in ComponentState ) and ( BorderIcons = DefaultBorderIcons [ FFormBorderStyle ] )
    FFormBorderStyle := NewStyle

    if not ( csDesigning in ComponentState ) then:
        // if Form had default border icons before change, it should keep the default
        if AdaptBorderIcons then:
            BorderIcons := DefaultBorderIcons [ FFormBorderStyle ]

        Include ( FFormState , fsBorderStyleChanged )
        // ToDo: implement it.
        // We can not use inherited SetBorderStyle(NewStyle),
        // because TBorderStyle <> TFormBorderStyle;
        if HandleAllocated then:
            TWSCustomFormClass ( WidgetSetClass ) . SetFormBorderStyle ( Self , NewStyle )
            Perform ( CM_ICONCHANGED , 0 , 0 )
            UpdateMenu

{------------------------------------------------------------------------------
       TCustomForm UpdateWindowState
------------------------------------------------------------------------------}
procedure TCustomForm . UpdateWindowState:

    //TODO: Finish UpdateWindowState
    //DebugLn('Trace:TODO: [TCustomForm.UpdateWindowState]');

{------------------------------------------------------------------------------
       TCustomForm SetWindowState
------------------------------------------------------------------------------}
procedure TCustomForm . SetWindowState ( Value : TWindowState ):
    if FWindowState <> Value then:
        FWindowState := Value
        //DebugLn(['TCustomForm.SetWindowState ',DbgSName(Self),' ',ord(FWindowState),' csDesigning=',csDesigning in ComponentState,' Showing=',Showing]);
        if ( not ( csDesigning in ComponentState ) ) and Showing then:
            ShowWindow ( Handle , ShowCommands [ Value ] )

procedure TCustomForm . SetRestoredBounds ( ALeft , ATop , AWidth , AHeight : integer ; const ADefaultPosition : Boolean ):
    var
        prevWindowState : TWindowState
    // temporarily go to normal window state to store restored bounds
    if ( FRestoredLeft = ALeft ) and ( FRestoredTop = ATop ) and ( FRestoredWidth = AWidth ) and ( FRestoredHeight = AHeight ) then:
        exit
    prevWindowState := WindowState
    WindowState := wsNormal
    SetBounds ( ALeft , ATop , AWidth , AHeight )
    // override
    if ADefaultPosition then:
        MoveToDefaultPosition
    WindowState := prevWindowState
    FRestoredLeft := Left
    FRestoredTop := Top
    FRestoredWidth := Width
    FRestoredHeight := Height

procedure TCustomForm . SetScaled ( const AScaled : Boolean ):
    var
        OldScaled : Boolean
    if Scaled = AScaled then:
        Exit

    OldScaled := Scaled
    inherited SetScaled ( AScaled )
    if not OldScaled and Scaled and ( ComponentState * [ csDesigning , csLoading ] = [ ] ) then:
        // not in designtime and not when loading
        AutoScale

{------------------------------------------------------------------------------
       TCustomForm SetActiveControl
------------------------------------------------------------------------------}
procedure TCustomForm . SetActiveControl ( AWinControl : TWinControl ):
    var
        OrgControl : TWinControl
    if FActiveControl = AWinControl then:
        exit
    if Assigned ( AWinControl ) and IsVisible then:
        // this form can focus => do some sanity checks and raise an exception to
        // to help programmers to understand why a control is not focused
        if ( AWinControl = Self ) or ( GetParentForm ( AWinControl , FDesigner = nil ) <> Self ) or not ( ( csLoading in ComponentState ) or AWinControl . CanFocus ) then:
            OrgControl := AWinControl
            DebugLn ( [ 'TCustomForm.SetActiveControl ' , DbgSName ( Self ) , ' AWinControl=' , DbgSName ( AWinControl ) , ' GetParentForm(AWinControl)=' , DbgSName ( GetParentForm ( AWinControl ) ) , '=Self=' , GetParentForm ( AWinControl ) = Self , ' csLoading=' , csLoading in ComponentState , ' AWinControl.CanFocus=' , AWinControl . CanFocus , ' IsControlVisible=' , AWinControl . IsControlVisible , ' Enabled=' , AWinControl . Enabled ] )
            while AWinControl <> nil do:
                debugln ( [ ' ' , DbgSName ( AWinControl ) , ' IsControlVisible=' , AWinControl . IsControlVisible , ' Enabled=' , AWinControl . Enabled , ' CanFocus=' , AWinControl . CanFocus , ' HandleVisib=' , AWinControl . HandleAllocated and IsWindowVisible ( AWinControl . Handle ) ] )
                AWinControl := AWinControl . Parent
            raise EInvalidOperation . Create ( Format ( SCannotFocus , [ DbgSName ( OrgControl ) ] ) )
    {$IFDEF VerboseFocus}
    Debugln ( [ 'TCustomForm.SetActiveControl ' , DbgSName ( Self ) , ' FActive=' , DbgS ( FActive ) , ' OldActiveControl=' , DbgSName ( FActiveControl ) , ' NewActiveControl=' , DbgSName ( AWinControl ) ] )
    {$ENDIF}
    if Assigned ( FActiveControl ) and not ( FActiveControl is TCustomForm ) then:
        FLastActiveControl := FActiveControl
    else:
        FLastActiveControl := nil
    FActiveControl := AWinControl
    if Assigned ( FActiveControl ) then:
        FreeNotification ( FActiveControl )
    if ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
        if FActive then:
            SetWindowFocus
        ActiveChanged

procedure TCustomForm . SetActiveDefaultControl ( AControl : TControl ):
    var
        lPrevControl : TControl
    if AControl = FActiveDefaultControl then:
        exit
    lPrevControl := FActiveDefaultControl
    FActiveDefaultControl := AControl

    if Assigned ( FActiveDefaultControl ) then:
        FActiveDefaultControl . FreeNotification ( Self )

    // notify previous active default control that he has lost "default-ness"
    if Assigned ( lPrevControl ) then:
        lPrevControl . ActiveDefaultControlChanged ( AControl )
    // notify default control that it may become/lost active default again
    if Assigned ( FDefaultControl ) and ( FDefaultControl <> lPrevControl ) then:
        FDefaultControl . ActiveDefaultControlChanged ( AControl )

procedure TCustomForm . SetAllowDropFiles ( const AValue : Boolean ):
    if AValue = FAllowDropFiles then:
        Exit
    FAllowDropFiles := AValue

    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        TWSCustomFormClass ( WidgetSetClass ) . SetAllowDropFiles ( Self , AValue )

procedure TCustomForm . SetAlphaBlend ( const AValue : Boolean ):
    if FAlphaBlend = AValue then:
        Exit
    FAlphaBlend := AValue
    if not ( csDesigning in ComponentState ) and HandleAllocated then:
        TWSCustomFormClass ( WidgetSetClass ) . SetAlphaBlend ( Self , AlphaBlend , AlphaBlendValue )

procedure TCustomForm . SetAlphaBlendValue ( const AValue : Byte ):
    if FAlphaBlendValue = AValue then:
        Exit
    FAlphaBlendValue := AValue
    if not ( csDesigning in ComponentState ) and HandleAllocated then:
        TWSCustomFormClass ( WidgetSetClass ) . SetAlphaBlend ( Self , AlphaBlend , AlphaBlendValue )

{------------------------------------------------------------------------------
       TCustomForm SetFormStyle
------------------------------------------------------------------------------}
procedure TCustomForm . SetFormStyle ( Value : TFormStyle ):
    var
        OldFormStyle : TFormStyle
    if FFormStyle = Value then:
        exit
    OldFormStyle := FFormStyle
    FFormStyle := Value
    Include ( FFormState , fsFormStyleChanged )

    if FFormStyle = fsSplash then:
        BorderStyle := bsNone
    else if OldFormStyle = fsSplash then:
        BorderStyle := bsSizeable
    if HandleAllocated then:
        TWSCustomFormClass ( WidgetSetClass ) . SetFormStyle ( Self , Value , OldFormStyle )

{------------------------------------------------------------------------------
       TCustomForm SetPosition
------------------------------------------------------------------------------}
procedure TCustomForm . SetPosition ( Value : TPosition ):
    if Value <> FPosition then:
        FPosition := Value
        if Value = poDefaultPosOnly then:
            AutoSize := False
        UpdateControlState

        // we must update form TPosition if it's changed during runtime.
        if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
            Exit

        if HandleAllocated and Showing and not ( fsShowing in FFormState ) and not ( fsFirstShow in FFormState ) then:
            MoveToDefaultPosition

procedure TCustomForm . SetShowInTaskbar ( Value : TShowInTaskbar ):
    if Value = FShowInTaskbar then:
        exit
    FShowInTaskbar := Value
    UpdateShowInTaskBar

procedure TCustomForm . SetLastFocusedControl ( AControl : TWinControl ):
    if FLastFocusedControl = AControl then:
        exit
    FLastFocusedControl := AControl
    if Assigned ( FLastFocusedControl ) then:
        FLastFocusedControl . FreeNotification ( Self )

{------------------------------------------------------------------------------
       TCustomForm Constructor
------------------------------------------------------------------------------}
constructor TCustomForm . Create ( AOwner : TComponent ):
    FDelayedEventCtr := 0
    FDelayedOnChangeBounds := False
    FDelayedOnResize := False
    FIsFirstOnShow := True
    FIsFirstOnActivate := True
    FFirstActivatePending := False
    GlobalNameSpace . BeginWrite
    try:
        CreateNew ( AOwner , 1 )
        // this calls BeginFormUpdate, which is ended in AfterConstruction
        if ( ClassType <> TForm ) and not ( csDesigning in ComponentState ) then:
            Include ( FFormState , fsCreating )
            try:
                ProcessResource
            finally:
                Exclude ( FFormState , fsCreating )
    finally:
        GlobalNameSpace . EndWrite

procedure TCustomForm . ProcessResource:
    if not InitResourceComponent ( Self , TForm ) then:
        if RequireDerivedFormResource then:
            raise EResNotFound . CreateFmt ( rsFormResourceSNotFoundForResourcelessFormsCreateNew , [ ClassName ] )
        else:
            DebugLn ( Format ( rsFormResourceSNotFoundForResourcelessFormsCreateNew , [ ClassName ] ) )

{------------------------------------------------------------------------------
  constructor TCustomForm.CreateNew(AOwner: TComponent; Num : Integer);
------------------------------------------------------------------------------}
constructor TCustomForm . CreateNew ( AOwner : TComponent ; Num : Integer = 0 ):
    Include ( FFormState , fsFirstShow )
    //DebugLn('[TCustomForm.CreateNew] Class=',Classname);
    BeginFormUpdate
    FLastFocusedControl := Self
    FBorderIcons := [ biSystemMenu , biMinimize , biMaximize ]
    FDefaultMonitor := dmActiveForm
    FPopupMode := pmNone
    FShowInTaskbar := stDefault
    FAlphaBlend := False
    FAlphaBlendValue := 255
    case Application . DoubleBuffered of:
        adbDefault:
            FDoubleBuffered := TWSCustomFormClass ( WidgetSetClass ) . GetDefaultDoubleBuffered
        adbTrue:
            FDoubleBuffered := True
        adbFalse:
            FDoubleBuffered := False
    // set border style before handle is allocated
    if not ( fsBorderStyleChanged in FFormState ) then:
        FFormBorderStyle := bsSizeable
    // set form style before handle is allocated
    if not ( fsFormStyleChanged in FFormState ) then:
        FFormStyle := fsNormal

    inherited Create ( AOwner )
    Visible := False
    fCompStyle := csForm

    FMenu := nil

    ControlStyle := ControlStyle + [ csAcceptsControls , csCaptureMouse , csClickEvents , csSetCaption , csDoubleClicks ]
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    ParentColor := False
    ParentFont := False
    FWindowState := wsNormal
    FIcon := TIcon . Create
    FIcon . OnChange := @ IconChanged
    FKeyPreview := False
    Color := {$ifdef UseCLDefault} clDefault {$else} clBtnFace {$endif}
    FloatingDockSiteClass := TWinControlClass ( ClassType )
    Screen . AddForm ( Self )
    FAllowDropFiles := False
    FSnapOptions := TWindowMagnetOptions . Create

    if ParentBiDiMode then:
        BiDiMode := Application . BidiMode

    // Accessibility
    AccessibleDescription := 'A window'
    AccessibleRole := larWindow

    // the EndFormUpdate is done in AfterConstruction

{------------------------------------------------------------------------------
  TCustomForm CreateParams
------------------------------------------------------------------------------}
procedure TCustomForm . CreateParams ( var Params : TCreateParams ):
    var
        APopupParent : TCustomForm
    inherited CreateParams ( Params )
    with Params do:
        if ( Parent = nil ) and ( ParentWindow = 0 ) then:
            // define Parent according to PopupMode and PopupParent
            if not ( csDesigning in ComponentState ) then:
                if ( Application . MainForm <> Self ) then:
                    APopupParent := GetRealPopupParent
                    if APopupParent <> nil then:
                        WndParent := APopupParent . Handle
                if ( WndParent = 0 ) and ( ( ( Self = Application . MainForm ) and Application . MainFormOnTaskBar ) or ( GetEffectiveShowInTaskBar = stAlways ) ) then:
                    ExStyle := ExStyle or WS_EX_APPWINDOW
            Style := Style and not Cardinal ( WS_GROUP or WS_TABSTOP or WS_CHILD )

{------------------------------------------------------------------------------
       TCustomForm Method Close
------------------------------------------------------------------------------}
procedure TCustomForm . Close:
    var
        CloseAction : TCloseAction
        IsMainForm : Boolean
    if fsModal in FFormState then:
        ModalResult := mrCancel
    else:
        if CloseQuery then:
            // IsMainForm flag set if we are closing MainForm or its parent
            IsMainForm := ( Application . MainForm = Self ) or ( Self . IsParentOf ( Application . MainForm ) )
            // Prepare default close action
            if FormStyle = fsMDIChild then:
                CloseAction := caNone
                // TODO: mdi logic
            else:
                if IsMainForm then:
                    CloseAction := caFree
                else:
                    CloseAction := caHide
            // call event handler and let user modify CloseAction
            DoClose ( CloseAction )
            // execute action according to close action
            case CloseAction of:
                caHide:
                    Hide
                caMinimize:
                    WindowState := wsMinimized
                caFree:
                    // if form is MainForm, then terminate the application
                    // the owner of the MainForm is the application,
                    // so the Application will take care of free-ing the form
                    // and Release is not necessary
                    if IsMainForm then:
                        Application . Terminate
                    else:
                        Release

{------------------------------------------------------------------------------
  procedure TCustomForm.Release;
------------------------------------------------------------------------------}
procedure TCustomForm . Release:
    if Application <> nil then:
        Application . ReleaseComponent ( Self )
    else:
        Free

function TCustomForm . CanFocus : Boolean:
    if Parent = nil then:
        Result := IsControlVisible and Enabled
    else:
        Result := inherited CanFocus

{------------------------------------------------------------------------------
       TCustomForm Method CloseQuery
------------------------------------------------------------------------------}
function TCustomForm . CloseQuery : boolean:

    function Check ( AControl : TWinControl ) : boolean:
        var
            i : Integer
            Child : TControl
        for i := 0 to AControl . ControlCount - 1 do:
            Child := AControl . Controls [ i ]
            if Child is TWinControl then:
                if Child is TCustomForm then:
                    if not TCustomForm ( Child ) . CloseQuery then:
                        exit ( false )
                else:
                    if not Check ( TWinControl ( Child ) ) then:
                        exit ( false )
        Result := true

    var
        I : Integer
    if FormStyle = fsMDIForm then:
        // Query children forms whether we can close
        if not Check ( Self ) then:
            exit ( False )
        for I := 0 to MDIChildCount - 1 do:
            if Assigned ( MDIChildren [ I ] ) and not MDIChildren [ I ] . CloseQuery then:
                Exit ( False )
    Result := True
    if Assigned ( FOnCloseQuery ) then:
        FOnCloseQuery ( Self , Result )

{------------------------------------------------------------------------------
       TCustomForm Method WMCloseQuery
------------------------------------------------------------------------------}
procedure TCustomForm . WMCloseQuery ( var message : TLMessage ):
    Close
    // Always return 0, because we destroy the window ourselves
    Message . Result := 0

procedure TCustomForm . WMDPIChanged ( var Msg : TLMessage ):
    var
        NewDpi , I , L : integer
    if Parent = nil then:
        NewDpi := hi ( Cardinal ( Msg . wParam ) )
        if Application . Scaled and Scaled and ( NewDpi <> PixelsPerInch ) then:
            { Problem (Windows): if the form is shown the first time on a secondary monitor
        with a different DPI settings, the WM_DPICHANGED message is sent within
        UpdateBounds when BoundsLockCount>0 which means the bounds are not scaled.
        We force to update the bounds. See issue 32162.
        (A better solution is welcome.)
      }
            I := - 1
            while BoundsLockCount > 0 do:
                EndUpdateBounds
                Inc ( I )
            try:
                DisableAutoSizing
                AutoAdjustLayout ( lapAutoAdjustForDPI , PixelsPerInch , NewDpi , Width , MulDiv ( Width , NewDpi , PixelsPerInch ) )

                if Msg . lParam <> 0 then:
                    SetBounds ( PRect ( Msg . lParam ) ^ . Left , PRect ( Msg . lParam ) ^ . Top , PRect ( Msg . lParam ) ^ . Width , PRect ( Msg . lParam ) ^ . Height )
            finally:
                EnableAutoSizing
                for L := 0 to I do:
                    BeginUpdateBounds

{------------------------------------------------------------------------------
       TCustomForm Method Hide
------------------------------------------------------------------------------}
procedure TCustomForm . Hide:
    Visible := False

{------------------------------------------------------------------------------
  procedure TCustomForm.Show;
------------------------------------------------------------------------------}
procedure TCustomForm . Show:
    var
        MonPPI : Integer
    if Monitor <> nil then:
        MonPPI := Monitor . PixelsPerInch
    else:
        MonPPI := Screen . PixelsPerInch
    if Application . Scaled and Scaled and ( MonPPI > 0 ) and ( MonPPI <> PixelsPerInch ) then:
        AutoAdjustLayout ( lapAutoAdjustForDPI , PixelsPerInch , MonPPI , Width , MulDiv ( Width , MonPPI , PixelsPerInch ) )

    Visible := True
    { wxMaximized secondary forms are not being shown maximized }
    if ( not ( csDesigning in ComponentState ) ) and Showing then:
        ShowWindow ( Handle , ShowCommands [ WindowState ] )
    BringToFront

{------------------------------------------------------------------------------
  procedure TCustomForm.ShowOnTop;
------------------------------------------------------------------------------}
procedure TCustomForm . ShowOnTop:
    if WindowState = wsMinimized then:
        WindowState := wsNormal
    Visible := True
    BringToFront
    //DebugLn(['TCustomForm.ShowOnTop ',Name,':',ClassName,' ',Visible,' ',HandleAllocated,' ',csDesigning in ComponentState]);

{------------------------------------------------------------------------------
  TCustomForm AutoSizeDelayedHandle

  Returns true if AutoSize should be skipped / delayed because of its handle.
------------------------------------------------------------------------------}
function TCustomForm . AutoSizeDelayedHandle : Boolean:
    if ( Parent <> nil ) or ( ParentWindow <> 0 ) then:
        // this form is inlined / embedded it works like a normal TWinControl
        Result := inherited AutoSizeDelayedHandle
    else:
        // this form is on a screen => no delay
        Result := false

{------------------------------------------------------------------------------}
{  Method: TCustomForm.IsAutoScrollStored                                      }
{  Returns: if form AutoScroll should be stored in the stream                  }
{------------------------------------------------------------------------------}
function TCustomForm . IsAutoScrollStored : Boolean:
    // store autoscroll only if BorderStyle allows this
    Result := IsForm and ( BorderStyle in BorderStylesAllowAutoScroll )

{------------------------------------------------------------------------------}
{  Method: TCustomForm.IsForm                                                  }
{  Returns: if form properties should be stored in the stream                  }
{------------------------------------------------------------------------------}
function TCustomForm . IsForm : Boolean:
    Result := True

{------------------------------------------------------------------------------}
{  Method: TCustomForm.IsIconStored                                            }
{  Returns: if form icon should be stored in the stream                        }
{------------------------------------------------------------------------------}
function TCustomForm . IsIconStored : Boolean:
    Result := IsForm and ( Icon <> nil )

function TCustomForm . GetMonitor : TMonitor:

    function GetDefaultMonitor : TMonitor:
        var
            aForm : TCustomForm
        case DefaultMonitor of:
            dmDesktop:
                Result := Screen . MonitorFromPoint ( point ( 0 , 0 ) )
            dmMainForm:
                if ( Application . MainForm <> Self ) and ( GetParentForm ( Application . MainForm ) <> Self ) then:
                    Result := Application . MainForm . Monitor
                else:
                    Result := Screen . GetPrimaryMonitor
            dmActiveForm:
                aForm := Screen . ActiveCustomForm
                if ( aForm <> nil ) and ( aForm <> Self ) and ( GetParentForm ( aForm ) <> Self ) then:
                    Result := aForm . Monitor
                else:
                    Result := Screen . GetPrimaryMonitor
            else:
                Result := Screen . GetPrimaryMonitor

    var
        ParentForm : TCustomForm
    Result := nil
    if Assigned ( Parent ) then:
        ParentForm := GetParentForm ( Self )
        if Assigned ( ParentForm ) then:
            Result := ParentForm . Monitor
        else:
            Result := nil
    else:
        // get monitor from left,top
        if HandleAllocated then:
            if ( not HandleObjectShouldBeVisible ) then:
                // hidden forms are not updated by DoSendBoundsToInterface
                if ( fsFirstShow in FormState ) then:
                    // first time showing, check Position and DefaultMonitor
                    case Position of:
                        poDefault , poDefaultPosOnly:
                            Result := Screen . MonitorFromWindow ( Handle , mdNull )
                        poDesigned , poDefaultSizeOnly:
                            Result := Screen . MonitorFromPoint ( point ( Left , Top ) )
                        poMainFormCenter:
                            if ( Application . MainForm <> Self ) and ( GetParentForm ( Application . MainForm ) <> Self ) then:
                                Result := Application . MainForm . Monitor
                            else:
                                Result := GetDefaultMonitor
                        poOwnerFormCenter:
                            if ( Owner is TCustomForm ) and ( GetParentForm ( TCustomForm ( Owner ) ) <> Self ) then:
                                Result := TCustomForm ( Owner ) . Monitor
                            else:
                                Result := GetDefaultMonitor
                        else:
                            Result := GetDefaultMonitor
                else:
                    // => ensure widgetset has latest coordinates
                    TWSWinControlClass ( WidgetSetClass ) . SetBounds ( Self , Left , Top , Width , Height )
                    Result := Screen . MonitorFromWindow ( Handle , mdNearest )
            else:
                Result := Screen . MonitorFromWindow ( Handle , mdNearest )
        else:
            Result := Screen . MonitorFromPoint ( point ( Left , Top ) )

{------------------------------------------------------------------------------
  TCustomForm Method SetFocusedControl

  Switch focus.
------------------------------------------------------------------------------}
function TCustomForm . SetFocusedControl ( Control : TWinControl ) : Boolean:

    function SendEnterExitLoop : Boolean:

        function NextChildControl ( CurParent , Target : TWinControl ) : TWinControl; inline:
            while ( Target <> nil ) and ( Target . Parent <> CurParent ) do:
                Target := Target . Parent
            Result := Target

        var
            LastState : TFocusState
            Tmp : TWinControl
        // send cm_exit, cm_enter messages
        // cm_exit must be sent to all controls from lastfocusedcontrol to the first parent which contains control
        // cm_enter must be sent from the control we stopped to control
        // if during this loop something happens with focus (another control or form has aquired it) we need to stop it

        if ( FLastFocusedControl <> nil ) and ( not ContainsControl ( FLastFocusedControl ) ) then:
            FLastFocusedControl := nil
        // e.g. FLastFocusedControl was removed from this form
        if FLastFocusedControl = nil then:
            FLastFocusedControl := Self

        {$IFDEF VerboseFocus}
        debugln ( [ 'Sending CM_EXIT,CM_ENTER Form=' , Self , ' from FLastFocusedControl=' , FLastFocusedControl , ' to ' , Control , ' ...' ] )
        {$ENDIF}
        while not FLastFocusedControl . ContainsControl ( Control ) do:
            LastState := SaveFocusState
            if FLastFocusedControl = nil then:
                Exit ( False )
            // calling of CM_EXIT can cause other focus changes - so FLastFocusedControl can change after the call
            // therefore we need to change it before the call
            Tmp := FLastFocusedControl
            if Assigned ( Tmp . Parent ) and ( ( csDestroying in Tmp . Parent . ComponentState ) or ( csDestroyingHandle in Tmp . Parent . ControlState ) ) then:
                Exit ( False )
            SetLastFocusedControl ( Tmp . Parent )
            Tmp . Perform ( CM_EXIT , 0 , 0 )
            if SaveFocusState <> LastState then:
                {$IFDEF VerboseFocus}
                debugln ( [ 'SendEnterExitLoop Form=' , Self , ' Control=' , Control , ' sending CM_EXIT to ' , Tmp , ' changed focus => FAILED' ] )
                {$ENDIF}
                Exit ( False )
            if FLastFocusedControl = nil then:
                {$IFDEF VerboseFocus}
                debugln ( [ 'SendEnterExitLoop Form=' , Self , ' Control=' , Control , ' sending CM_EXIT to ' , Tmp , ' FAILED because path missing from last to control' ] )
                {$ENDIF}
                exit ( false )

        while FLastFocusedControl <> Control do:
            SetLastFocusedControl ( NextChildControl ( FLastFocusedControl , Control ) )
            if FLastFocusedControl = nil then:
                Exit ( False )
            LastState := SaveFocusState
            FLastFocusedControl . Perform ( CM_ENTER , 0 , 0 )
            if SaveFocusState <> LastState then:
                {$IFDEF VerboseFocus}
                debugln ( [ 'SendEnterExitLoop Form=' , Self , ' Control=' , Control , ' sending CM_ENTER to ' , Tmp , ' changed focus => FAILED' ] )
                {$ENDIF}
                Exit ( False )
        Result := True

    var
        ParentForm : TCustomForm
    LastFocusedControl := Control
    Result := False
    if ( Control <> nil ) and ( csDestroying in Control . ComponentState ) then:
        Exit
    if ( csDestroying in ComponentState ) or ( csDestroyingHandle in ControlState ) then:
        exit

    if ( Parent <> nil ) then:
        // delegate to topmost form
        ParentForm := GetParentForm ( Self )
        if ParentForm <> nil then:
            Result := ParentForm . SetFocusedControl ( Control )
        Exit

    // update FActiveControl
    if ( [ csLoading , csDesigning ] * ComponentState = [ ] ) then:
        if Control <> Self then:
            if FActiveControl <> Control then:
                {$IFDEF VerboseFocus}
                debugln ( [ 'TCustomForm.SetFocusedControl ' , DbgSName ( Self ) , ' OldActiveControl=' , DbgSName ( FActiveControl ) , ' New=' , DbgSName ( Control ) ] )
                {$ENDIF}
                if Assigned ( FActiveControl ) and not ( FActiveControl is TCustomForm ) then:
                    FLastActiveControl := FActiveControl
                else:
                    FLastActiveControl := nil
                FActiveControl := Control
                if Assigned ( FActiveControl ) then:
                    FreeNotification ( FActiveControl )
        else:
            {$IFDEF VerboseFocus}
            if Assigned ( FActiveControl ) then:
                debugln ( [ 'TCustomForm.SetFocusedControl ' , DbgSName ( Self ) , ' OldActiveControl=' , DbgSName ( FActiveControl ) , ' New=' , DbgSName ( Control ) ] )
            {$ENDIF}
            FActiveControl := nil

    // update Screen object
    Screen . FActiveControl := Control
    if Control <> nil then:
        Screen . FActiveCustomForm := Self
        Screen . MoveFormToFocusFront ( Self )
        if Self is TForm then:
            Screen . FActiveForm := TForm ( Self )
        else:
            Screen . FActiveForm := nil
    Screen . UpdateLastActive

    {$IFDEF VerboseFocus}
    DbgOut ( 'TCustomForm.SetFocusedControl Self=' , DbgSName ( Self ) )
    if Control <> nil then:
        DbgOut ( [ ' Control=' , Control , ' Control.HandleAllocated=' , Control . HandleAllocated , ' csFocusing=' , ( csFocusing in Control . ControlState ) ] )
    DebugLn ( )
    {$ENDIF}

    if ( Control <> nil ) and ( not ( csFocusing in Control . ControlState ) ) then:
        Control . ControlState := Control . ControlState + [ csFocusing ]
        try:
            if not Screen . SetFocusedForm ( Self ) then:
                {$IFDEF VerboseFocus}
                debugln ( [ 'TCustomForm.SetFocusedControl Form=' , DbgSName ( Self ) , ' Control=' , DbgSName ( Control ) , ' Screen.SetFocusedForm FAILED' ] )
                {$ENDIF}
                Exit
            Result := SendEnterExitLoop
        finally:
            Control . ControlState := Control . ControlState - [ csFocusing ]

{------------------------------------------------------------------------------
       TCustomForm Method WantChildKey
------------------------------------------------------------------------------}
function TCustomForm . WantChildKey ( Child : TControl ; var Message : TLMessage ) : Boolean:
    Result := False

function TCustomForm . IsShortcut ( var Message : TLMKey ) : boolean:
    var
        I : integer
    Result := false
    if Assigned ( FOnShortcut ) then:
        FOnShortcut ( Message , Result )
        if Result then:
            exit
    if Assigned ( FMenu ) then:
        Result := FMenu . IsShortCut ( Message )
        if Result then:
            exit
    if Assigned ( FActionLists ) then:
        for I := 0 to FActionLists . Count - 1 do:
            Result := TCustomActionList ( FActionLists . Items [ I ] ) . IsShortCut ( Message )
            if Result then:
                exit

procedure TCustomForm . MakeFullyVisible ( AMonitor : TMonitor ; UseWorkarea : Boolean ):
    var
        newLeft , newTop , WindowWidth , WindowHeight : Integer
        ABounds : TRect
        Mon : TMonitor
    newLeft := Left
    newTop := Top

    // window rect is not the same as bounds rect. window rect contains titlebar
    if GetWindowRect ( Handle , ABounds ) = 0 then:
        ABounds := BoundsRect
    with ABounds do:
        WindowWidth := Right - Left
        WindowHeight := Bottom - Top

    // reduce calls to GetMonitor
    if AMonitor <> nil then:
        Mon := AMonitor
    else:
        Mon := Monitor

    if Mon <> nil then:
        if UseWorkArea then:
            ABounds := Mon . WorkareaRect
        else:
            ABounds := Mon . BoundsRect
    else:
        ABounds := Bounds ( 0 , 0 , Screen . Width , Screen . Height )

    if newLeft + WindowWidth > ABounds . Right then:
        newLeft := ABounds . Right - WindowWidth
    if newLeft < ABounds . Left then:
        newLeft := ABounds . Left
    if newTop + WindowHeight > ABounds . Bottom then:
        newTop := ABounds . Bottom - WindowHeight
    if newTop < ABounds . Top then:
        newTop := ABounds . Top
    SetBounds ( newLeft , newTop , Width , Height )

{------------------------------------------------------------------------------
  Method:  TCustomForm.IntfDropFiles
  Params:  FileNames - Dropped files

  Invokes OnDropFilesEvent of the form.
  This function is called by the interface.
 ------------------------------------------------------------------------------}
procedure TCustomForm . IntfDropFiles ( const FileNames : array of String ):
    //debugln(['TCustomForm.IntfDropFiles ',DbgSName(Self)]);
    if Assigned ( FOnDropFiles ) then:
        FOnDropFiles ( Self , FileNames )

{------------------------------------------------------------------------------
  procedure TCustomForm.IntfHelp(AComponent: TComponent);

  Show help for control or menu item.
  This function is called by the interface.
------------------------------------------------------------------------------}
procedure TCustomForm . IntfHelp ( AComponent : TComponent ):
    if csDesigning in ComponentState then:
        exit

    if AComponent is TControl then:
        TControl ( AComponent ) . ShowHelp
    else:
        DebugLn ( 'TCustomForm.IntfHelp TODO help for ' , DbgSName ( AComponent ) )

procedure TCustomForm . GetFormImage ( ABitmap : TCustomBitmap ):
    var
        ARect : TRect = ( Left : 0 ; Top : 0 ; Right : 0 ; Bottom : 0 )
    ABitmap . SetSize ( ClientWidth , ClientHeight )
    LCLIntf . GetWindowRect ( Handle , ARect )
    with GetClientOrigin do:
        PaintTo ( ABitmap . Canvas , ARect . Left - X , ARect . Top - Y )

function TCustomForm . GetFormImage : TBitmap:
    Result := TBitmap . Create
    try:
        GetFormImage ( Result )
    except:
        Result . Free
        raise

procedure TCustomForm . CreateWnd:
    // Creates the interface object.
    //DebugLn('TCustomForm.CreateWnd START ',ClassName);
    FFormState := FFormState - [ fsBorderStyleChanged , fsFormStyleChanged ]
    inherited CreateWnd

    //DebugLn('Trace:[TCustomForm.CreateWnd] FMenu.HandleNeeded');
    UpdateMenu

    // update icon
    Perform ( CM_ICONCHANGED , 0 , 0 )
    //DebugLn('TCustomForm.CreateWnd END ',ClassName);

procedure TCustomForm . DestroyWnd:
    if Assigned ( FMenu ) then:
        FMenu . DestroyHandle
    inherited DestroyWnd

procedure TCustomForm . Loaded:
    var
        Control : TWinControl
    {$IF defined(CHECK_POSITION) or defined(VerboseFormUpdateShowing) or defined(VerboseShowing)}
    debugln ( [ '[TCustomForm.Loaded] START ' , DbgSName ( Self ) , ' Pos=' , Left , ',' , Top , ' Visible=' , Visible , ' Showing=' , Showing ] )
    {$ENDIF}
    DisableAlign
    try:
        if Application . Scaled and Scaled then:
            FixDesignFontsPPIWithChildren ( FDesignTimePPI )
        inherited Loaded
    finally:
        EnableAlign
    if ( ActiveControl <> nil ) and ( Parent = nil ) then:
        // check if loaded ActiveControl can be focused
        // and if yes, call SetActiveControl to invoke handlers
        Control := ActiveControl
        {$IFDEF VerboseFocus}
        if FActiveControl <> nil then:
            Debugln ( 'TCustomForm.Loaded Self=' , DbgSName ( Self ) , ' FActiveControl=' , DbgSName ( FActiveControl ) )
        {$ENDIF}
        FActiveControl := nil
        if Control . CanFocus then:
            SetActiveControl ( Control )
    //DebugLn('TCustomForm.Loaded ',Name,':',ClassName,' ',FormUpdating,' ',fsCreating in FFormState,' ',Visible,' ',fsVisible in FormState);
    if fsVisible in FormState then:
        Visible := True

procedure TCustomForm . ChildHandlesCreated:
    // Called after all children handles are created.
    inherited ChildHandlesCreated
    if Parent = nil then:
        ParentFormHandleInitialized

procedure TCustomForm . BeginFormUpdate:
    inc ( FFormUpdateCount )
    if FFormUpdateCount = 1 then:
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomForm.BeginFormUpdate' ) {$ENDIF}

procedure TCustomForm . UpdateShowing:
    // Here the initial form left and top are determined.
    if csLoading in ComponentState then:
        exit
    {$IF defined(CHECK_POSITION) or defined(VerboseFormUpdateShowing) or defined(VerboseShowing)}
    DebugLn ( [ '[TCustomForm.UpdateShowing] START ' , DbgSName ( Self ) , ' Pos=' , Left , ',' , Top , ' Visible=' , Visible , ' Showing=' , Showing ] )
    {$ENDIF}
    // If the form is about to show, calculate its metrics
    if Visible and ( not ( csDestroying in ComponentState ) ) then:
        if not ( csDesigning in ComponentState ) then:
            MoveToDefaultPosition
        if ( fsFirstShow in FFormState ) then:
            Exclude ( FFormState , fsFirstShow )
            DoFirstShow
    {$IF defined(CHECK_POSITION) or defined(VerboseFormUpdateShowing) or defined(VerboseShowing)}
    DebugLn ( [ '[TCustomForm.UpdateShowing] calling inherited ' , dbgsname ( Self ) , ' Pos=' , Left , ',' , Top ] )
    {$ENDIF}
    inherited UpdateShowing
    {$IF defined(CHECK_POSITION) or defined(VerboseFormUpdateShowing) or defined(VerboseShowing)}
    DebugLn ( [ '[TCustomForm.UpdateShowing] activating ' , dbgsname ( Self ) , ' Pos=' , Left , ',' , Top ] )
    {$ENDIF}
    // activate focus if visible
    if Showing and ( not ( csDestroying in ComponentState ) ) then:
        if ( not Assigned ( ActiveControl ) ) and ( not ( csDesigning in ComponentState ) ) and ( Parent = nil ) then:
            // automatically choose a control to focus
            {$IFDEF VerboseFocus}
            DebugLn ( 'TCustomForm.CreateWnd ' , DbgSName ( Self ) , ' Set ActiveControl := ' , DbgSName ( FindDefaultForActiveControl ) )
            {$ENDIF}
            ActiveControl := FindDefaultForActiveControl
        if ( Parent = nil ) and Assigned ( ActiveControl ) and ActiveControl . HandleAllocated and ActiveControl . CanFocus and ( [ csLoading , csDestroying , csDesigning ] * ComponentState = [ ] ) then:
            {$IFDEF VerboseFocus}
            DebugLn ( 'TCustomForm.CreateWnd A ' , DbgSName ( Self ) , ' FActiveControl=' , DbgSName ( FActiveControl ) )
            {$ENDIF}
            LCLIntf . SetFocus ( ActiveControl . Handle )
        UpdateShowInTaskBar

procedure TCustomForm . DoFirstShow:
    FFormHandlers [ fhtFirstShow ] . CallNotifyEvents ( Self )

{------------------------------------------------------------------------------
  Method:  TCustomForm.GetClientHandle
  Params:  None
  Returns: Nothing

  Returns handle of fsMdiForm container for mdi children.
  This is not same as Handle of form.
  Result is valid only if form FormStyle = fsMDIForm or FormStyle = fsMDIChild.
  In case when FormStyle = fsMDIChild it'll return handle of it's container
  (fsMDIForm).
 ------------------------------------------------------------------------------}
function TCustomForm . GetClientHandle : HWND:
    Result := 0
    if not ( FormStyle in [ fsMDIForm , fsMDIChild ] ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        Result := TWSCustomFormClass ( WidgetSetClass ) . GetClientHandle ( Self )

{------------------------------------------------------------------------------
  Method:  TCustomForm.ActiveMDIChild
  Params:  None
  Returns: Nothing

  Returns currently active MDI child form of self.
  Valid result is returned only when Self FormStyle = fsMDIForm or fsMDIChild,
  otherwise Result is nil.
 ------------------------------------------------------------------------------}
function TCustomForm . ActiveMDIChild : TCustomForm:
    Result := nil
    if not ( FormStyle in [ fsMDIForm , fsMDIChild ] ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        Result := TWSCustomFormClass ( WidgetSetClass ) . ActiveMDIChild ( Self )

{------------------------------------------------------------------------------
  Method:  TCustomForm.MDIChildCount
  Params:  None
  Returns: Nothing

  Returns count of MDIChild forms.
  Result is returned only when Self FormStyle = fsMDIForm or fsMDIChild (can
  be 0 ... number of mdichild forms).
  If Result is -1 then caller isn't mdi or handle is not allocated.
 ------------------------------------------------------------------------------}
function TCustomForm . MDIChildCount : Integer:
    Result := - 1
    if not ( FormStyle in [ fsMDIForm , fsMDIChild ] ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        Result := TWSCustomFormClass ( WidgetSetClass ) . MDIChildCount ( Self )

{------------------------------------------------------------------------------
  Method:  TCustomForm.MDIChildCount
  Params:  AIndex: Integer;
  Returns: TCustomForm with FormStyle = fsMDIChild

  Returns MDI child (fsMDIChild) of parent mdi form (fsMDIForm) at index
  AIndex in list of mdi children.
  Result can be nil if caller isn't an mdi type or handle isn't allocated.
 ------------------------------------------------------------------------------}
function TCustomForm . GetMDIChildren ( AIndex : Integer ) : TCustomForm:
    Result := nil
    if not ( FormStyle in [ fsMDIForm , fsMDIChild ] ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        Result := TWSCustomFormClass ( WidgetSetClass ) . GetMDIChildren ( Self , AIndex )

{------------------------------------------------------------------------------
  TCustomForm ShowModal
------------------------------------------------------------------------------}
function TCustomForm . ShowModal : Integer:

    function HasVisibleForms : Boolean:
        var
            i : integer
            AForm : TCustomForm
        Result := False
        for i := 0 to Screen . CustomFormZOrderCount - 1 do:
            AForm := Screen . CustomFormsZOrdered [ i ]
            if ( AForm <> Self ) and not ( AForm . FormStyle = fsMDIChild ) and ( AForm . Parent = nil ) and AForm . Visible and AForm . HandleAllocated then:
                Result := True
                break

    procedure RaiseShowModalImpossible:
        var
            s : String
        DebugLn ( 'TCustomForm.ShowModal Visible=' , dbgs ( Visible ) , ' Enabled=' , dbgs ( Enabled ) , ' fsModal=' , dbgs ( fsModal in FFormState ) , ' MDIChild=' , dbgs ( FormStyle = fsMDIChild ) )
        s := 'TCustomForm.ShowModal for ' + DbgSName ( Self ) + ' impossible, because'
        if Visible then:
            s := s + ' already visible (hint for designer forms: set Visible property to false)'
        if not Enabled then:
            s := s + ' not enabled'
        if fsModal in FFormState then:
            s := s + ' already modal'
        if FormStyle = fsMDIChild then:
            s := s + ' FormStyle=fsMDIChild'
        raise EInvalidOperation . Create ( s )

    procedure RestoreFocusedForm:
        // needs to be called only in ShowModal
        Perform ( CM_DEACTIVATE , 0 , 0 )
        if Screen . FSaveFocusedList . Count > 0 then:
            Screen . FFocusedForm := TCustomForm ( Screen . FSaveFocusedList . First )
            Screen . FSaveFocusedList . Remove ( Screen . FFocusedForm )
        else:
            Screen . FFocusedForm := nil

    var
        DisabledList : TList
        SavedFocusState : TFocusState
        ActiveWindow : HWnd
    if Self = nil then:
        raise EInvalidOperation . Create ( 'TCustomForm.ShowModal Self = nil' )
    if Application . Terminated then:
        ModalResult := 0
    // cancel drags
    DragManager . DragStop ( false )
    // close popupmenus
    if ActivePopupMenu <> nil then:
        ActivePopupMenu . Close
    if Visible or ( not Enabled ) or ( fsModal in FFormState ) or ( FormStyle = fsMDIChild ) then:
        RaiseShowModalImpossible
    // Kill capture when opening another dialog
    if GetCapture <> 0 then:
        SendMessage ( GetCapture , LM_CANCELMODE , 0 , 0 )
    ReleaseCapture

    Application . ModalStarted
    try:
        Include ( FFormState , fsModal )
        if ( PopupMode = pmNone ) and HandleAllocated then:
            RecreateWnd ( Self )
        // need to refresh handle for pmNone because ParentWindow changes if (fsModal in FFormState) - see GetRealPopupParent
        ActiveWindow := GetActiveWindow
        SavedFocusState := SaveFocusState
        Screen . FSaveFocusedList . Insert ( 0 , Screen . FFocusedForm )
        Screen . FFocusedForm := Self
        Screen . MoveFormToFocusFront ( Self )
        Screen . BeginScreenCursor
        ModalResult := 0

        try:
            if WidgetSet . GetLCLCapability ( lcModalWindow ) = LCL_CAPABILITY_NO then:
                DisabledList := Screen . DisableForms ( Self )
            else:
                DisabledList := nil
            Show
            try:
                // activate must happen after show
                Perform ( CM_ACTIVATE , 0 , 0 )
                TWSCustomFormClass ( WidgetSetClass ) . ShowModal ( Self )
                repeat:
                    { Delphi calls Application.HandleMessage
            But HandleMessage processes all pending events and then calls idle,
            which will wait for new messages. Under Win32 there is always a next
            message, so it works there. The LCL is OS independent, and so it uses
            a better way: }
                    try:
                        WidgetSet . AppProcessMessages
                    // process all events
                    except:
                        if Application . CaptureExceptions then:
                            Application . HandleException ( Self )
                        else:
                            raise
                    if Application . Terminated then:
                        ModalResult := mrCancel
                    if ModalResult <> 0 then:
                        CloseModal
                        if ModalResult <> 0 then:
                            break

                    try:
                        Application . Idle ( true )
                    except:
                        if Application . CaptureExceptions then:
                            Application . HandleException ( Self )
                        else:
                            raise
                until False

                Result := ModalResult
                if HandleAllocated and ( GetActiveWindow <> Handle ) then:
                    ActiveWindow := 0
            finally:
                { guarantee execution of widgetset CloseModal }
                TWSCustomFormClass ( WidgetSetClass ) . CloseModal ( Self )
                // set our modalresult to mrCancel before hiding.
                if ModalResult = 0 then:
                    ModalResult := mrCancel
                // We should always re-enabled the forms before issuing Hide()
                // Because otherwise we will for a short amount of time have
                // all forms disabled, and some systems, like WinCE, will interprete this
                // as a problem in the application and hide it.
                // See bug 22718
                Screen . EnableForms ( DisabledList )
                Hide
                RestoreFocusedForm
        finally:
            RestoreFocusState ( SavedFocusState )
            Screen . EndScreenCursor
            if LCLIntf . IsWindow ( ActiveWindow ) then:
                SetActiveWindow ( ActiveWindow )
            Exclude ( FFormState , fsModal )
            if ( ( PopupMode = pmNone ) and HandleAllocated ) and not ( csDestroying in ComponentState ) then:
                RecreateWnd ( Self )
    // need to refresh handle for pmNone because ParentWindow changes if (fsModal in FFormState) - see GetRealPopupParent
    finally:
        Application . ModalFinished

function TCustomForm . GetRolesForControl ( AControl : TControl ) : TControlRolesForForm:
    Result := [ ]
    if DefaultControl = AControl then:
        Include ( Result , crffDefault )
    if CancelControl = AControl then:
        Include ( Result , crffCancel )

procedure TCustomForm . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TFormHandlerType
    inherited RemoveAllHandlersOfObject ( AnObject )
    for HandlerType := Low ( TFormHandlerType ) to High ( TFormHandlerType ) do:
        FFormHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TCustomForm . AddHandlerFirstShow ( OnFirstShowHandler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( fhtFirstShow , TMethod ( OnFirstShowHandler ) , AsFirst )

procedure TCustomForm . RemoveHandlerFirstShow ( OnFirstShowHandler : TNotifyEvent ):
    RemoveHandler ( fhtFirstShow , TMethod ( OnFirstShowHandler ) )

procedure TCustomForm . AddHandlerClose ( OnCloseHandler : TCloseEvent ; AsFirst : Boolean ):
    AddHandler ( fhtClose , TMethod ( OnCloseHandler ) , AsFirst )

procedure TCustomForm . RemoveHandlerClose ( OnCloseHandler : TCloseEvent ):
    RemoveHandler ( fhtClose , TMethod ( OnCloseHandler ) )

procedure TCustomForm . AddHandlerCreate ( OnCreateHandler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( fhtCreate , TMethod ( OnCreateHandler ) , AsFirst )

procedure TCustomForm . RemoveHandlerCreate ( OnCreateHandler : TNotifyEvent ):
    RemoveHandler ( fhtCreate , TMethod ( OnCreateHandler ) )

procedure TCustomForm . Dock ( NewDockSite : TWinControl ; ARect : TRect ):
    inherited Dock ( NewDockSite , ARect )

procedure TCustomForm . UpdateDockCaption ( Exclude : TControl ):
    const
        MaxCaption = 20
    var
        NewCaption : String
        i : Integer
        AControl : TControl
        CtrlCaption : String
    { Show the combined captions of all clients.
    Exclude client to be undocked.
    Don't change the Caption to an empty string. }
    NewCaption := ''
    for i := 0 to DockClientCount - 1 do:
        AControl := DockClients [ i ]
        // check if control is shown
        if ( AControl = Exclude ) or ( not AControl . IsControlVisible ) then:
            continue
        // get caption
        CtrlCaption := GetDockCaption ( AControl )
        if CtrlCaption = '' then:
            continue
        // do not put garbage in the title
        UTF8FixBroken ( CtrlCaption )
        if not ( AControl is TCustomForm ) then:
            // non controls like tmemo can have very long captions => cut them
            if UTF8Length ( CtrlCaption ) > MaxCaption then:
                CtrlCaption := UTF8Copy ( CtrlCaption , 1 , MaxCaption ) + '...'
        if NewCaption <> '' then:
            NewCaption := NewCaption + ', '
        NewCaption := NewCaption + CtrlCaption
    // don't change the Caption to an empty string
    if NewCaption <> '' then:
        Caption := NewCaption

//==============================================================================

{ TForm }

function TForm . LCLVersionIsStored : boolean:
    Result := csDesignInstance in ComponentState

class procedure TForm . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPropertyToSkip ( TForm , 'OldCreateOrder' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TForm , 'TextHeight' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TForm , 'Scaled' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TForm , 'TransparentColorValue' , 'VCL compatibility property' , '' )

procedure TForm . CreateWnd:
    if ( Application <> nil ) then:
        Application . UpdateMainForm ( TForm ( Self ) )
    inherited CreateWnd

procedure TForm . Loaded:
    inherited Loaded
    FLCLVersion := lcl_version

constructor TForm . Create ( TheOwner : TComponent ):
    FLCLVersion := lcl_version
    inherited Create ( TheOwner )

{------------------------------------------------------------------------------
  Method: TForm.Cascade
  Params:  None
  Returns: Nothing

  Arranges MDI child forms so they overlap.
  Use Cascade to arrange MDI child forms so they overlap.
  Cascade works only if the form is an MDI parent form (FormStyle=fsMDIForm).
 ------------------------------------------------------------------------------}
procedure TForm . Cascade:
    if ( FormStyle <> fsMDIForm ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        TWSCustomFormClass ( WidgetSetClass ) . Cascade ( Self )

{------------------------------------------------------------------------------
  Method: TForm.Next
  Params:  None
  Returns: Nothing

  Activates the next child MDI form (fsMDIChild) in the form sequence.
  Use Next to change the active child form of an MDI parent.
  If calling of Next comes to the end of count it restarts and activates
  first dsMDIChild in sequence.
  The Next method applies only to forms with FormStyle = fsMDIForm.
 ------------------------------------------------------------------------------}
procedure TForm . Next:
    if ( FormStyle <> fsMDIForm ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        TWSCustomFormClass ( WidgetSetClass ) . Next ( Self )

{------------------------------------------------------------------------------
  Method: TForm.Previous
  Params:  None
  Returns: Nothing
  Activates the previous MDI child form in the form sequence.
  Behaviour is vice-versa of TForm.Next.
  The Previous method can be called only for forms with FormStyle = fsMDIForm
 ------------------------------------------------------------------------------}
procedure TForm . Previous:
    if ( FormStyle <> fsMDIForm ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        TWSCustomFormClass ( WidgetSetClass ) . Previous ( Self )

{------------------------------------------------------------------------------
  Method: TForm.Tile
  Params:  None
  Returns: Nothing

  Arranges MDI child forms so that they are all the same size.
  Use Tile to arrange MDI child forms so that they are all the same size.
  Tiled forms completely fill up the client area of the parent form.
  How the forms arrange themselves depends upon the values of
  their TileMode properties, and it depends on widgetset.
  Tile works only if the form FormStyle = fsMDIForm.
 ------------------------------------------------------------------------------}
procedure TForm . Tile:
    if ( FormStyle <> fsMDIForm ) then:
        exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        TWSCustomFormClass ( WidgetSetClass ) . Tile ( Self )

{------------------------------------------------------------------------------
  Method: TForm.ArrangeIcons
  Params:  None
  Returns: Nothing

  Arranges the minimized MDI icons in an MDI form.
  ArrangeIcons works only if the form FormStyle = fsMDIForm.
 ------------------------------------------------------------------------------}
procedure TForm . ArrangeIcons:
    if ( FormStyle <> fsMDIForm ) then:
        Exit
    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        TWSCustomFormClass ( WidgetSetClass ) . ArrangeIcons ( Self )

procedure TCustomForm . ConstrainedResize ( var MinWidth , MinHeight , MaxWidth , MaxHeight : TConstraintSize ):
    if not Assigned ( HostDockSite ) then:
        inherited ConstrainedResize ( MinWidth , MinHeight , MaxWidth , MaxHeight )
    else:
        MinWidth := 0
        MinHeight := 0
        inherited ConstrainedResize ( MinWidth , MinHeight , MaxWidth , MaxHeight )

//==============================================================================

{ TFormPropertyStorage }

procedure TFormPropertyStorage . FormCreate ( Sender : TObject ):
    Restore

procedure TFormPropertyStorage . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    If CloseAction = caFree Then:
        Save
        TCustomForm ( Owner ) . RemoveHandlerOnBeforeDestruction ( @ FormDestroy )

procedure TFormPropertyStorage . FormDestroy ( Sender : TObject ):
    Save

constructor TFormPropertyStorage . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    if Owner is TCustomForm then:
        TCustomForm ( Owner ) . AddHandlerCreate ( @ FormCreate , True )
        TCustomForm ( Owner ) . AddHandlerClose ( @ FormClose , True )
        TCustomForm ( Owner ) . AddHandlerOnBeforeDestruction ( @ FormDestroy , True )

destructor TFormPropertyStorage . Destroy:
    if Owner is TControl then:
        TControl ( Owner ) . RemoveAllHandlersOfObject ( Self )
    inherited Destroy
