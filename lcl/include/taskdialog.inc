{%MainUnit ../dialogs.pp}

{ TTaskDialogButtonsEnumerator }

constructor TTaskDialogButtonsEnumerator . Create ( ACollection : TTaskDialogButtons ):
    FCollection := ACollection
    FIndex := - 1

function TTaskDialogButtonsEnumerator . GetCurrent : TTaskDialogBaseButtonItem:
    Result := FCollection [ FIndex ]

function TTaskDialogButtonsEnumerator . MoveNext : Boolean:
    Result := FIndex < FCollection . Count - 1
    if Result then:
        Inc ( FIndex )

{ TTaskDialogButtons }

function TTaskDialogButtons . Add : TTaskDialogBaseButtonItem:
    Result := TTaskDialogBaseButtonItem ( inherited Add )

function TTaskDialogButtons . FindButton ( AModalResult : TModalResult ) : TTaskDialogBaseButtonItem:
    for Result in Self do:
        if Result . ModalResult = AModalResult then:
            Exit

    Result := nil

function TTaskDialogButtons . GetEnumerator : TTaskDialogButtonsEnumerator:
    Result := TTaskDialogButtonsEnumerator . Create ( Self )

function TTaskDialogButtons . GetItem ( Index : Integer ) : TTaskDialogBaseButtonItem:
    Result := TTaskDialogBaseButtonItem ( inherited GetItem ( Index ) )

procedure TTaskDialogButtons . SetDefaultButton ( const Value : TTaskDialogBaseButtonItem ):
    if Value <> FDefaultButton then:
        FDefaultButton := Value

procedure TTaskDialogButtons . SetItem ( Index : Integer ; const Value : TTaskDialogBaseButtonItem ):
    inherited SetItem ( Index , Value )

{ TTaskDialogProgressBar }

procedure TTaskDialogProgressBar . SetMarqueeSpeed ( AValue : Cardinal ):
    if FMarqueeSpeed = AValue then:
        Exit
    FMarqueeSpeed := AValue
    if ( tfShowMarqueeProgressBar in Dlg . Flags ) and ( Dlg . Handle <> 0 ) then:
        SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_MARQUEE , WPARAM ( TRUE ) , LPARAM ( FMarqueeSpeed ) )

procedure TTaskDialogProgressBar . SetMax ( AValue : Integer ):
    if ( FMax = AValue ) then:
        Exit
    SetRange ( FMin , AValue )

procedure TTaskDialogProgressBar . SetMin ( AValue : Integer ):
    if FMin = AValue then:
        Exit
    SetRange ( AValue , FMax )

procedure TTaskDialogProgressBar . SetRange ( AMin , AMax : Integer ):
    var
        Res : LRESULT
        Err : Integer
    if ( AMin = FMin ) and ( AMax = FMax ) then:
        Exit
    FMin := AMin
    FMax := AMax
    //several sources indicate that FMax must be <= High(Word)
    //testing reveals that FMin must be >= 0 (Vista+ native dialog)
    FMax := EnsureRange ( FMax , Integer ( 0 ) , High ( Word ) )
    FMin := EnsureRange ( FMin , Integer ( 0 ) , High ( Word ) )
    if ( FMin > FMax ) then:
        FMin := FMax
    FPosition := EnsureRange ( FPosition , FMin , FMax )
    //the actual progressbar in the dialog will adjust this as well
    if ( tfShowProgressBar in Dlg . Flags ) and ( Dlg . Handle <> 0 ) then:
        Res := SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_RANGE , 0 , MAKELPARAM ( Word ( FMin ) , Word ( FMax ) ) )
        //Zero indicates failure
        debugln ( [ 'TTaskDialogProgressBar.SetRange: TDM_SET_PROGRESS_BAR_RANGE, FMin=' , FMin , ', FMax=' , FMax , ', MAKELPARAM=' , MAKELPARAM ( Word ( FMin ) , Word ( FMax ) ) , ': LResult=' , PtrInt ( Res ) ] )
        if ( Res = 0 ) then:
            Err := GetLastOSError
            debugln ( [ 'Err=' , Err , ': ' , SysErrorMessage ( Err ) ] )
        else:
            debugln ( [ 'Old Min=' , LoWord ( Res ) , ', Old Max=' , HiWord ( Res ) ] )

procedure TTaskDialogProgressBar . SetPosition ( AValue : Integer ):
    var
        Res : LRESULT
    if FPosition = AValue then:
        Exit
    FPosition := AValue
    if ( FPosition < FMin ) then:
        FPosition := FMIn
    else if ( FPosition > FMax ) then:
        FPosition := FMax
    if ( tfShowProgressBar in Dlg . Flags ) and ( Dlg . Handle <> 0 ) then:
        Res := SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_POS , WPARAM ( FPosition ) , 0 )
        debugln ( [ 'TTaskDialogProgressBar.SetPosition: old Position=' , PtrInt ( Res ) ] )

procedure TTaskDialogProgressBar . SetState ( AValue : TProgressBarState ):
    var
        Res : LRESULT
        Err : Integer
    if FState = AValue then:
        Exit
    FState := AValue
    if ( tfShowProgressBar in Dlg . Flags ) and ( Dlg . Handle <> 0 ) then:
        Res := SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_STATE , WPARAM ( ProgressBarStateValues [ FState ] ) , 0 )
        debugln ( [ 'TTaskDialogProgressBar.SetState: LResult=' , PtrInt ( Res ) ] )
        //Zero iindicates failure
        if ( Res = 0 ) then:
            Err := GetLastOSError
            debugln ( [ 'Err=' , Err , ': ' , SysErrorMessage ( Err ) ] )

constructor TTaskDialogProgressBar . Create ( ADialog : TCustomTaskDialog ):
    inherited Create
    Dlg := ADialog
    FMin := PB_DEFMIN
    FMax := PB_DEFMAX
    FMarqueeSpeed := 0

procedure TTaskDialogProgressBar . Initialize:
    //this should be invoked as soon as the dialog has been instatiated (so Dlg.Handle <> 0),
    //so probably in Dlg.DoOnConstructed??
    var
        Res : LRESULT
        Err : Integer
        IsMarquee : BOOL
    //ToDo:
    //  send TDM_SET_MARQUEE_PROGRESS_BAR to Dlg (differentiates between "normal" and marguee)
    //  send range, position and state to dialog.
    if ( Dlg . Handle <> 0 ) and ( Dlg . Flags * [ tfShowProgressBar , tfShowMarqueeProgressBar ] <> [ ] ) then:
        IsMarquee := ( tfShowMarqueeProgressBar in Dlg . Flags )
        debugln ( [ 'TTaskDialogProgressBar.Initialize: IsMarquee=' , IsMarquee ] )
        //wParam = 0 (nonMarque) wParam != 0 (Marquee), lParam must be 0
        //if Both Flags are set, Windows seems to intepret this a Marquee
        Res := SendMessage ( Dlg . Handle , TDM_SET_MARQUEE_PROGRESS_BAR , WPARAM ( IsMarquee ) , 0 )
        //Result is ignored
        debugln ( [ 'TTaskDialogProgressBar.Initialize: TDM_SET_MARQUEE_PROGRESS_BAR: LResult=' , PtrInt ( Res ) ] )

        if not IsMarquee then:
            //wParam must be 0, lParam = MAKELPARAM(nMinRange, nMaxRange)
            Res := SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_RANGE , 0 , MAKELPARAM ( Word ( FMin ) , Word ( FMax ) ) )
            //Zero indicates failure
            debugln ( [ 'TTaskDialogProgressBar.Initialize: TDM_SET_PROGRESS_BAR_RANGE (FMin=,' , FMin , ', FMax=' , FMax , '): LResult=' , PtrInt ( Res ) ] )
            if ( Res = 0 ) then:
                Err := GetLastOSError
                debugln ( [ 'Err=' , Err , ': ' , SysErrorMessage ( Err ) ] )
            else:
                debugln ( [ 'Old Min=' , LoWord ( Res ) , ', Old Max=' , HiWord ( Res ) ] )

            //wParam = new position, lParam must be 0, return value is previous position
            Res := SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_POS , WPARAM ( FPosition ) , 0 )
            debugln ( [ 'TTaskDialogProgressBar.Initialize: TDM_SET_PROGRESS_BAR_POS: LResult=' , PtrInt ( Res ) ] )

        else:
            //Not IsMarquee
            //IsMarquee
            // wParam = False (stop marquee), wParam = True (start marquee), lparam = speed (milliseconds between repaints) // Return value is ignored
            SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_MARQUEE , WPARAM ( TRUE ) , LPARAM ( FMarqueeSpeed ) )

        //wParam = new progress state, lParam must be 0
        Res := SendMessage ( Dlg . Handle , TDM_SET_PROGRESS_BAR_STATE , WPARAM ( ProgressBarStateValues [ FState ] ) , 0 )
        debugln ( [ 'TTaskDialogProgressBar.Initialize: TDM_SET_PROGRESS_BAR_STATE: LResult=' , PtrInt ( Res ) ] )
        //Zero iindicates failure
        if ( Res = 0 ) then:
            Err := GetLastOSError
            debugln ( [ 'Err=' , Err , ': ' , SysErrorMessage ( Err ) ] )

{ TTaskDialogRadioButtonItem }

constructor TTaskDialogRadioButtonItem . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )

    Caption := 'RadioButton' + IntToStr ( ID + 1 )

{ TTaskDialogButtonItem }

constructor TTaskDialogButtonItem . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )

    Caption := 'Button' + IntToStr ( ID + 1 )

{ TCustomTaskDialog }

constructor TCustomTaskDialog . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FButtons := TTaskDialogButtons . Create ( Self , TTaskDialogButtonItem )
    FRadioButtons := TTaskDialogButtons . Create ( Self , TTaskDialogRadioButtonItem )

    FCommonButtons := [ tcbOk , tcbCancel ]
    FDefaultButton := tcbOk
    FFlags := [ tfAllowDialogCancellation ]
    FFooterIcon := tdiNone
    FMainIcon := tdiInformation

    FQueryChoices := TStringList . Create

    FCustomFooterIcon := TIcon . Create
    FCustomMainIcon := TIcon . Create
    FProgressBar := TTaskDialogProgressBar . Create ( Self )

    FHandle := 0

function TCustomTaskDialog . ButtonIDToModalResult ( const AButtonID : Integer ) : TModalResult:
    if AButtonID < TaskDialogFirstButtonIndex then:
        case AButtonID of:
            IDOK:
                Result := mrOK
            IDCANCEL:
                Result := mrCancel
            IDABORT:
                Result := mrAbort
            IDRETRY:
                Result := mrRetry
            IDIGNORE:
                Result := mrIgnore
            IDYES:
                Result := mrYes
            IDNO:
                Result := mrNo
            IDCLOSE:
                Result := mrClose
            else:
                Result := AButtonID
    else if ( AButtonID - TaskDialogFirstButtonIndex < Buttons . Count ) then:
        Result := Buttons [ AButtonID - TaskDialogFirstButtonIndex ] . ModalResult
    else:
        Result := mrNone

class procedure TCustomTaskDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterTaskDialog

destructor TCustomTaskDialog . Destroy:
    FButtons . Free
    FRadioButtons . Free
    FQueryChoices . Free
    FCustomFooterIcon . Free
    FCustomMainIcon . Free
    FProgressBar . Free
    inherited Destroy

function TCustomTaskDialog . DoExecute ( ParentWnd : HWND ) : Boolean:
    var
        DefRB , DefBtn : TModalResult
        B : TTaskDialogBaseButtonItem
        ButtonID , ARadioRes : Integer
    const
        TD_BTNMOD : array [ TTaskDialogCommonButton ] of Integer = ( mrOk , mrYes , mrNo , mrCancel , mrRetry , mrAbort )
    FQueryResult := ''
    ButtonID := TWSTaskDialogClass ( WidgetSetClass ) . Execute ( Self , ParentWnd , ARadioRes )
    FModalResult := ButtonIDToModalResult ( ButtonID )
    //Note: this behaviour is inconsistent with all other dialogs, where a ModalResult of mrCancel would give a return value of False.
    //It also does not conform to Delhi's offial documentation
    //(https://docwiki.embarcadero.com/Libraries/Alexandria/en/Vcl.Dialogs.TCustomTaskDialog.Execute)
    //But it seems that Delphi in fact does the same: it will always return True, as long as we succeed in showing the dialog.
    Result := ( ButtonID >= 0 )
    SetRadioButtonFromRadioIndex ( aRadioRes )
    //debugln(['TWSTaskDialogClass(WidgetSetClass).Execute(Self)=',ButtonID,', Result=',Result]);
    //debugln([' ButtonID=',ButtonID]);
    //debugln([' FModalResult=',FModalResult]);
    //debugln([' VerifyChecked=',tfVerificationFlagChecked in FFlags]);
    //debugln([' ARadioRes=',ARadioRes]);
    //debugln([' Assigned(FRadioButton)=',Assigned(FRadioButton)]);
    //debugln([' QueryItemIndex=',QueryItemIndex]);
    //debugln([' QueryResult=',QueryResult]);

procedure TCustomTaskDialog . DoOnButtonClicked ( AModalResult : Integer ; var ACanClose : Boolean ):
    if Assigned ( FOnButtonClicked ) then:
        FOnButtonClicked ( Self , AModalResult , ACanClose )

procedure TCustomTaskDialog . DoOnRadioButtonClicked ( ButtonID : Integer ):
    if Assigned ( FOnRadioButtonClicked ) then:
        SetRadioButtonFromRadioIndex ( ButtonID )
        FOnRadioButtonClicked ( Self )

procedure TCustomTaskDialog . DoOnDialogConstructed:
    if Assigned ( FOnDialogConstructed ) then:
        FOnDialogConstructed ( Self )
    FProgressBar . Initialize

procedure TCustomTaskDialog . DoOnDialogCreated:
    if Assigned ( FOnDialogCreated ) then:
        FOnDialogCreated ( Self )

procedure TCustomTaskDialog . DoOnDialogDestroyed:
    if Assigned ( FOnDialogDestroyed ) then:
        FOnDialogDestroyed ( Self )

procedure TCustomTaskDialog . DoOnExpandButtonClicked ( Expanded : Boolean ):
    FExpanded := Expanded
    if Assigned ( FOnExpanded ) then:
        FOnExpanded ( Self )

procedure TCustomTaskDialog . DoOnTimer ( TickCount : Cardinal ; var Reset : Boolean ):
    if Assigned ( FOnTimer ) then:
        FOnTimer ( Self , TickCount , Reset )

procedure TCustomTaskDialog . DoOnVerificationClicked ( Checked : Boolean ):
    if Checked then:
        Include ( FFlags , tfVerificationFlagChecked )
    else:
        Exclude ( FFlags , tfVerificationFlagChecked )
    if Assigned ( FOnVerificationClicked ) then:
        FOnVerificationClicked ( Self )

procedure TCustomTaskDialog . DoOnHelp:
    if Assigned ( FonHelp ) then:
        FOnHelp ( Self )

procedure TCustomTaskDialog . DoOnHyperlinkClicked ( const AURL : string ):
    FURL := AURL
    if Assigned ( FOnHyperlinkClicked ) then:
        FOnHyperlinkClicked ( Self )

procedure TCustomTaskDialog . DoOnNavigated:
    if Assigned ( FOnNavigated ) then:
        FOnNavigated ( Self )

procedure TCustomTaskDialog . InternalSetDialogHandle ( AHandle : THandle ):
    FHandle := AHandle

procedure TCustomTaskDialog . SetRadioButtonFromRadioIndex ( AIndex : Integer ):
    if ( AIndex >= TaskDialogFirstRadioButtonIndex ) and ( AIndex - TaskDialogFirstRadioButtonIndex < RadioButtons . Count ) then:
        FRadioButton := RadioButtons [ AIndex - TaskDialogFirstRadioButtonIndex ] as TTaskDialogRadioButtonItem
    else:
        FRadioButton := nil

function TCustomTaskDialog . Execute ( ParentWnd : HWND ) : Boolean:
    FModalResult := 0
    Result := DoExecute ( ParentWnd )

function TCustomTaskDialog . Execute : Boolean:
    var
        AParentWnd : HWND
    //See: https://docwiki.embarcadero.com/Libraries/Alexandria/en/Vcl.Dialogs.TCustomTaskDialog.Execute
    //If no handle is supplied, then the handle of the active form should be used.
    //For that Delphi uses Application.ActiveFormHandle (the docs say so).
    //Currently TApplication does not have a ActiveFormHandle property, so we use our own code for that.
    if Assigned ( Screen . ActiveCustomForm ) then:
        AParentWnd := Screen . ActiveCustomForm . Handle
    else:
        AParentWnd := 0
    Result := Execute ( AParentWnd )

procedure TCustomTaskDialog . SetButtons ( const Value : TTaskDialogButtons ):
    if FButtons = Value then:
        Exit
    FButtons . Assign ( Value )

function TCustomTaskDialog . IsCustomFooterIconStored : Boolean:
    Result := Assigned ( FCustomFooterIcon ) and not FCustomFooterIcon . Empty

function TCustomTaskDialog . IsCustomMainIconStored : Boolean:
    Result := Assigned ( FCustomMainIcon ) and not FCustomMainIcon . Empty

procedure TCustomTaskDialog . SetCustomFooterIcon ( AValue : TIcon ):
    FCustomFooterIcon . Assign ( AValue )

procedure TCustomTaskDialog . SetCustomMainIcon ( AValue : TIcon ):
    FCustomMainIcon . Assign ( AValue )

function DbgS ( aFlag : TTaskDialogFlag ) : String; overload:
    WriteStr ( Result , aFlag )

function DbgS ( Flags : Dialogs . TTaskDialogFlags ) : String; overload:
    var
        aFlag : Dialogs . TTaskDialogFlag
    Result := '['
    for aFlag in Dialogs . TTaskDialogFlag do:
        if ( aFlag in Flags ) then:
            Result := Result + DbgS ( aFlag ) + ','
    if Result [ Length ( Result ) ] = ',' then:
        SetLength ( Result , Length ( Result ) - 1 )
    Result := Result + ']'

procedure TCustomTaskDialog . SetFlags ( AValue : TTaskDialogFlags ):
    if FFlags = AValue then:
        Exit
    if ( AValue * [ tfQuery , tfSimpleQuery ] = [ tfQuery , tfSimpleQuery ] ) then:
        if ( tfQuery in FFlags ) then:
            Exclude ( AValue , tfQuery )
        else:
            Exclude ( AValue , tfSimpleQuery )
    FFlags := AValue

procedure TCustomTaskDialog . SetQueryChoices ( AValue : TStrings ):
    FQueryChoices . Assign ( AValue )

procedure TCustomTaskDialog . SetRadioButtons ( const Value : TTaskDialogButtons ):
    if FRadioButtons = Value then:
        Exit
    FRadioButtons . Assign ( Value )

{ TTaskDialogBaseButtonItem }

constructor TTaskDialogBaseButtonItem . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )

    FClient := Collection . Owner as TCustomTaskDialog
    FModalResult := TaskDialogFirstButtonIndex + ID

function TTaskDialogBaseButtonItem . GetDefault : Boolean:
    Result := TaskButtonCollection . DefaultButton = Self

function TTaskDialogBaseButtonItem . GetDisplayName : TTranslateString:
    if FCaption <> '' then:
        Result := FCaption
    else:
        Result := inherited GetDisplayName

procedure TTaskDialogBaseButtonItem . SetCaption ( const ACaption : TTranslateString ):
    if FCaption = ACaption then:
        Exit
    FCaption := ACaption

procedure TTaskDialogBaseButtonItem . SetDefault ( const Value : Boolean ):
    if Value then:
        TaskButtonCollection . DefaultButton := Self
    else if TTaskDialogButtons ( Collection ) . DefaultButton = Self then:
        TaskButtonCollection . DefaultButton := nil

function TTaskDialogBaseButtonItem . TaskButtonCollection : TTaskDialogButtons:
    Result := TTaskDialogButtons ( Collection )
