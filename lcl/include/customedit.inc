{%MainUnit ../stdctrls.pp}

{******************************************************************************
                                     TEdit
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure TCustomEdit . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )
    // ignore width
    PreferredWidth := 0

procedure TCustomEdit . CreateParams ( var Params : TCreateParams ):
    const
        { taLeftJustify  }
        { taRightJustify }
        { taCenter       }
        AlignmentStyle : array [ TAlignment ] of DWord = ( ES_LEFT , ES_RIGHT , ES_CENTER )
    inherited CreateParams ( Params )
    Params . Style := Params . Style or ES_AUTOHSCROLL or AlignmentStyle [ Alignment ]
    if ReadOnly then:
        Params . Style := Params . Style or ES_READONLY
    if NumbersOnly then:
        Params . Style := Params . Style or ES_NUMBER
    if not HideSelection then:
        Params . Style := Params . Style or ES_NOHIDESEL

procedure TCustomEdit . InitializeWnd:
    inherited InitializeWnd
    TWSCustomEditClass ( WidgetSetClass ) . SetCharCase ( Self , FCharCase )
    TWSCustomEditClass ( WidgetSetClass ) . SetEchoMode ( Self , FEchoMode )
    TWSCustomEditClass ( WidgetSetClass ) . SetMaxLength ( Self , FMaxLength )
    TWSCustomEditClass ( WidgetSetClass ) . SetPasswordChar ( Self , FPasswordChar )
    TWSCustomEditClass ( WidgetSetClass ) . SetReadOnly ( Self , FReadOnly )
    TWSCustomEditClass ( WidgetSetClass ) . SetAlignment ( Self , FAlignment )
    TWSCustomEditClass ( WidgetSetClass ) . SetCaretPos ( Self , fCaretPos )
    TWSCustomEditClass ( WidgetSetClass ) . SetSelStart ( Self , FSelStart )
    TWSCustomEditClass ( WidgetSetClass ) . SetSelLength ( Self , FSelLength )
    if WidgetSet . GetLCLCapability ( lcTextHint ) = LCL_CAPABILITY_YES then:
        TWSCustomEditClass ( WidgetSetClass ) . SetTextHint ( Self , FTextHint )
    else:
        ShowEmulatedTextHintIfYouCan

{------------------------------------------------------------------------------
  Method:  TCustomEdit.Create
  Params:  none
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TCustomEdit . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    //FCompStyle is set here because TEdit inherits from this.
    //TCustomMemo also inherits from here but it's create changes fcompstyle to csMemo
    ControlStyle := ControlStyle + [ csRequiresKeyboardInput ]
    FCompStyle := csEdit
    FMaxLength := 0
    FHideSelection := True
    ParentColor := False
    TabStop := true
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    FEchoMode := emNormal
    BorderStyle := bsSingle
    FOptions := DefOptions
    FLayout := tlCenter
    FAutoSelect := True
    FAutoSelected := False
    FTextChangedByRealSetText := False
    FTextChangedLock := False
    AutoSize := True
    // Accessibility
    AccessibleRole := larTextEditorSingleline
    FTextHint := ''

procedure TCustomEdit . AddHandlerOnChange ( const AnOnChangeEvent : TNotifyEvent ; AsFirst : Boolean ):
    if FOnChangeHandler = nil then:
        FOnChangeHandler := TMethodList . Create
    FOnChangeHandler . Add ( TMethod ( AnOnChangeEvent ) , not AsFirst )

{------------------------------------------------------------------------------
  Method: TCustomEdit.Clear
  Params: ---
  Returns: nothing

  Clear the text.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . Clear:
    Text := ''

{------------------------------------------------------------------------------
  Method: TCustomEdit.GetSelText
  Params: ---
  Returns: selected text

  Returns the selected part of text-field.
 ------------------------------------------------------------------------------}
function TCustomEdit . GetSelText : string:
    Result := UTF8Copy ( Text , SelStart + 1 , SelLength )

function TCustomEdit . GetTextHint : TTranslateString:
    Result := FTextHint

{------------------------------------------------------------------------------
  Setter for CaretPos

  The index of the first line is zero

  The index of the caret before the first char is zero

  If there is a selection, the caret is considered to be right after
  the last selected char, being that "last" here means the right-most char.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SetCaretPos ( const Value : TPoint ):
    fCaretPos := Value
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetCaretPos ( Self , Value )

{------------------------------------------------------------------------------
  Method: TCustomEdit.SetSelText
  Params: val - new string for text-field
  Returns: nothings

  Replace the selected part of text-field with "val".
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SetSelText ( const Val : string ):
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetSelText ( Self , Val )

{------------------------------------------------------------------------------
  Method: TCustomEdit.GetSelStart
  Params: ---
  Returns: starting index of selected text

  Returns starting index of selected text
 ------------------------------------------------------------------------------}
function TCustomEdit . GetSelStart : integer:
    if HandleAllocated then:
        FSelStart := TWSCustomEditClass ( WidgetSetClass ) . GetSelStart ( Self )
    Result := FSelStart

{------------------------------------------------------------------------------
  Method: TCustomEdit.SetSelStart
  Params: val -
  Returns: nothing

  Sets starting index for selected text.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SetSelStart ( Val : integer ):
    FSelStart := Val
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetSelStart ( Self , Val )

{------------------------------------------------------------------------------
  Method: TCustomEdit.GetSelLength
  Params: ---
  Returns: length of selected text

  Returns length of selected text
 ------------------------------------------------------------------------------}
function TCustomEdit . GetSelLength : integer:
    if HandleAllocated then:
        FSelLength := TWSCustomEditClass ( WidgetSetClass ) . GetSelLength ( Self )
    Result := FSelLength

{------------------------------------------------------------------------------
  Method: TCustomEdit.SetSelLength
  Params: val -
  Returns: nothing

  Sets length of selected text.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SetSelLength ( Val : integer ):
    if Val < 0 then:
        Val := 0
    FSelLength := Val
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetSelLength ( Self , Val )

{------------------------------------------------------------------------------
  Method: TCustomEdit.SelectAll
  Params: -
  Returns: nothing

  Select entire text.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SelectAll:
    if Text <> '' then:
        SetSelStart ( 0 )
        SetSelLength ( UTF8Length ( Text ) )

{------------------------------------------------------------------------------
  Method: TCustomEdit.ClearSelection
  Params: -
  Returns: nothing

  Delete selected text.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . ClearSelection:
    if SelLength > 0 then:
        SelText := ''

{------------------------------------------------------------------------------
  Method: TCustomEdit.ClearSelection
  Params: -
  Returns: nothing

  Copy selected text to clipboard.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . CopyToClipboard:
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . Copy ( Self )

{------------------------------------------------------------------------------
  Method: TCustomEdit.ClearSelection
  Params: -
  Returns: nothing

  Move selected text to clipboard.
 ------------------------------------------------------------------------------}
procedure TCustomEdit . CutToClipboard:
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . Cut ( Self )

destructor TCustomEdit . Destroy:
    FOnChangeHandler . Free

    inherited Destroy

procedure TCustomEdit . PasteFromClipboard:
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . Paste ( Self )

procedure TCustomEdit . Undo:
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . Undo ( Self )

{------------------------------------------------------------------------------
  Method:  TCustomEdit.GetModified
  Params:  none
  Returns: FModified
 ------------------------------------------------------------------------------}
function TCustomEdit . GetModified : Boolean:
    Result := FModified

function TCustomEdit . GetCanUndo : Boolean:
    if HandleAllocated then:
        Result := TWSCustomEditClass ( WidgetSetClass ) . GetCanUndo ( Self )
    else:
        Result := False

function TCustomEdit . GetNumbersOnly : Boolean:
    Result := FNumbersOnly

function TCustomEdit . GetReadOnly : Boolean:
    Result := FReadOnly

{------------------------------------------------------------------------------
  Method:  TCustomEdit.SetCharCase
  Params:  Value to set FCharCase to
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SetCharCase ( Value : TEditCharCase ):
    if FCharCase <> value then:
        FCharCase := Value
        // update interface, it might do the case conversion itself.
        if HandleAllocated then:
            TWSCustomEditClass ( WidgetSetClass ) . SetCharCase ( Self , Value )
        case FCharCase of:
            ecUpperCase:
                Text := UTF8UpperCase ( Text )
            ecLowerCase:
                Text := UTF8LowerCase ( Text )

procedure TCustomEdit . SetHideSelection ( const AValue : Boolean ):
    if FHideSelection <> AValue then:
        FHideSelection := AValue
        if HandleAllocated then:
            TWSCustomEditClass ( WidgetSetClass ) . SetHideSelection ( Self , AValue )

{------------------------------------------------------------------------------
  Method:  TCustomEdit.SetMaxLength
  Params:  Value to set FMaxLength to
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SetMaxLength ( Value : Integer ):
    if Value < 0 then:
        Value := 0
    if Value <> MaxLength then:
        FMaxLength := Value
        if HandleAllocated then:
            TWSCustomEditClass ( WidgetSetClass ) . SetMaxLength ( Self , Value )

{------------------------------------------------------------------------------
  Method:  TCustomEdit.SetModified
  Params:  Value to set FModified to
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TCustomEdit . SetModified ( Value : Boolean ):
    FModified := Value

procedure TCustomEdit . SetPasswordChar ( const AValue : Char ):
    if FPasswordChar = AValue then:
        exit

    FPasswordChar := AValue
    case FPasswordChar of:
        #0:
            EchoMode := emNormal
        ' ':
            EchoMode := emNone
        else:
            EchoMode := emPassword
    if HandleAllocated and ( FEmulatedTextHintStatus = thsHidden ) then:
        TWSCustomEditClass ( WidgetSetClass ) . SetPasswordChar ( Self , AValue )

class procedure TCustomEdit . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomEdit
    RegisterPropertyToSkip ( TCustomEdit , 'BevelInner' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomEdit , 'BevelKind' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomEdit , 'BevelOuter' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomEdit , 'OEMConvert' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomEdit , 'TextHintFontColor' , 'Used in a previous version of Lazarus' , '' )
    RegisterPropertyToSkip ( TCustomEdit , 'TextHintFontStyle' , 'Used in a previous version of Lazarus' , '' )

function TCustomEdit . CanShowEmulatedTextHint : Boolean:
    Result := HandleAllocated and ( WidgetSet . GetLCLCapability ( lcTextHint ) = LCL_CAPABILITY_NO ) and ( ( [ csDesigning , csLoading ] * ComponentState ) = [ ] ) and ( FTextHint <> '' ) and ( Text = '' ) and not Focused

procedure TCustomEdit . SetEchoMode ( Val : TEchoMode ):
    if FEchoMode = Val then:
        exit

    FEchoMode := Val
    case FEchoMode of:
        emNormal:
            PasswordChar := #0
        emPassWord:
            if ( PasswordChar = #0 ) or ( PasswordChar = ' ' ) then:
                PasswordChar := '*'
        emNone:
            PasswordChar := ' '
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetEchoMode ( Self , Val )

procedure TCustomEdit . SetNumbersOnly ( Value : Boolean ):
    if FNumbersOnly <> Value then:
        FNumbersOnly := Value
        if HandleAllocated then:
            TWSCustomEditClass ( WidgetSetClass ) . SetNumbersOnly ( Self , Value )

procedure TCustomEdit . SetReadOnly ( Value : Boolean ):
    if FReadOnly <> Value then:
        FReadOnly := Value
        if HandleAllocated then:
            TWSCustomEditClass ( WidgetSetClass ) . SetReadOnly ( Self , Value )

function TCustomEdit . ChildClassAllowed ( ChildClass : TClass ) : boolean:
    // no children
    Result := False
    if Widgetset . GetLCLCapability ( lcAllowChildControlsInNativeControls ) = LCL_CAPABILITY_YES then:
        Result := True

class function TCustomEdit . GetControlClassDefaultSize : TSize:
    Result . CX := 80
    Result . CY := 23

procedure TCustomEdit . KeyUpAfterInterface ( var Key : Word ; Shift : TShiftState ):
    inherited KeyUpAfterInterface ( Key , Shift )
    if Key = VK_RETURN then:
        EditingDone
        if FAutoSelect then:
            SelectAll
            if ( SelText = Text ) then:
                FAutoSelected := True
        //End if FAutoSelect
    //End if Key=VK_RETURN

procedure TCustomEdit . WMChar ( var Message : TLMChar ):
    // all normal characters are handled by the Edit
    //debugln('TCustomEdit.WMChar ',DbgSName(Self),' ',dbgs(Message.CharCode));
    if KeyDataToShiftState ( Message . KeyData ) * [ ssCtrl , ssAlt ] = [ ] then:
        Message . Result := 1
    // eat normal keys, so they don't trigger accelerators
    else:
        inherited WMChar ( Message )

procedure TCustomEdit . WMKillFocus ( var Message : TLMKillFocus ):
    inherited WMKillFocus ( Message )
    ShowEmulatedTextHintIfYouCan

procedure TCustomEdit . WMSetFocus ( var Message : TLMSetFocus ):
    HideEmulatedTextHint
    inherited WMSetFocus ( Message )

procedure TCustomEdit . WndProc ( var Message : TLMessage ):
    if ( Message . msg = CM_TEXTCHANGED ) and ( FEmulatedTextHintStatus <> thsHidden ) then:
        //eat CM_TEXTCHANGED
        Exit
    inherited WndProc ( Message )

procedure TCustomEdit . ShouldAutoAdjust ( var AWidth , AHeight : Boolean ):
    AWidth := True
    AHeight := not AutoSize

procedure TCustomEdit . CMWantSpecialKey ( var Message : TCMWantSpecialKey ):
    {$ifdef darwin}
    // don't allow LCL to handle arrow keys for edit controls
    if Message . CharCode in [ VK_LEFT , VK_RIGHT , VK_UP , VK_DOWN ] then:
        Message . Result := 1
    else:
        {$endif}
        inherited

procedure TCustomEdit . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseUp ( Button , Shift , X , Y )
    //AutoSelect when left mouse is clicked for the 1st time after having focus
    if ( Button = mbLeft ) then:
        if ( FAutoSelect and not FAutoSelected ) then:
            SelectAll
            if ( SelText = Text ) then:
                FAutoSelected := True
        //End if (FAutoSelect and not FAutoSelected)
    //End if (Button = mbLeft)

function TCustomEdit . RealGetText : TCaption:
    if FEmulatedTextHintStatus = thsShowing then:
        Result := ''
    else:
        Result := inherited RealGetText

procedure TCustomEdit . RealSetText ( const AValue : TCaption ):
    var
        Temp : TCaption
    case CharCase of:
        ecNormal:
            Temp := AValue
        //if Text=AValue SetText won't call RealSetText, so no need to check
        ecUpperCase , ecLowerCase:
            if CharCase = ecUpperCase then:
                Temp := Utf8UpperCase ( AValue )
            else:
                Temp := Utf8LowerCase ( AValue )
            if Temp = RealGetText then:
                Exit
    if AValue <> '' then:
        HideEmulatedTextHint
    FTextChangedByRealSetText := True
    Modified := False
    inherited RealSetText ( Temp )
    FTextChangedByRealSetText := False

procedure TCustomEdit . RemoveAllHandlersOfObject ( AnObject : TObject ):
    inherited RemoveAllHandlersOfObject ( AnObject )
    if FOnChangeHandler <> nil then:
        FOnChangeHandler . RemoveAllMethodsOfObject ( AnObject )

procedure TCustomEdit . RemoveHandlerOnChange ( const AnOnChangeEvent : TNotifyEvent ):
    if FOnChangeHandler <> nil then:
        FOnChangeHandler . Remove ( TMethod ( AnOnChangeEvent ) )

procedure TCustomEdit . TextChanged:
    var
        Cur , Temp : String
        CPos : TPoint
        SStart , SLen : Integer
    //debugln('TCustomEdit.TextChanged ',DbgSName(Self));
    if FTextChangedLock then:
        Exit
    if FCharCase in [ ecUppercase , ecLowercase ] then:
        // use a local variable to reduce amounts of widgetset calls
        Cur := Text
        //check to see if the charcase should affect the text.
        if FCharCase = ecUppercase then:
            Temp := UTF8UpperCase ( Cur )
        else:
            Temp := UTF8LowerCase ( Cur )
        if ( Temp <> Cur ) then:
            CPos := CaretPos
            SStart := SelStart
            SLen := SelLength
            FTextChangedLock := True
            try:
                Text := Temp
            finally:
                FTextChangedLock := False
            SelStart := SStart
            SelLength := SLen
            CaretPos := CPos
    if not ( wcfCreatingHandle in FWinControlFlags ) then:
        if ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
            if not FTextChangedByRealSetText then:
                Modified := True
            Change

procedure TCustomEdit . Change:
    Changed
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )
    if Assigned ( FOnChangeHandler ) then:
        FOnChangeHandler . CallNotifyEvents ( Self )

procedure TCustomEdit . DoEnter:
    //AutoSelect when DoEnter is fired by keyboard
    if ( FAutoSelect and not ( csLButtonDown in ControlState ) ) then:
        SelectAll
        if ( SelText = Text ) then:
            FAutoSelected := True
    inherited DoEnter

procedure TCustomEdit . DoExit:
    FAutoSelected := False
    inherited DoExit

procedure TCustomEdit . EditingDone:
    if not ReadOnly then:
        inherited EditingDone

procedure TCustomEdit . FontChanged ( Sender : TObject ):
    var
        HintFont : TObject
    if FEmulatedTextHintStatus = thsHidden then:
        inherited FontChanged ( Sender )
    else:
        HintFont := CreateEmulatedTextHintFont ( Self )
        try:
            inherited FontChanged ( HintFont )
        finally:
            HintFont . Free

{------------------------------------------------------------------------------
  Getter for CaretPos

  The index of the first line is zero

  The index of the caret before the first char is zero

  If there is a selection, the caret is considered to be right after
  the last selected char, being that "last" here means the right-most char.
 ------------------------------------------------------------------------------}
function TCustomEdit . GetCaretPos : TPoint:
    if HandleAllocated then:
        fCaretPos := TWSCustomEditClass ( WidgetSetClass ) . GetCaretPos ( Self )
    Result := fCaretPos

// TextHint stuff

procedure TCustomEdit . SetTextHint ( const AValue : TTranslateString ):
    if ( FTextHint = AValue ) then:
        Exit
    FTextHint := AValue
    if ( WidgetSet . GetLCLCapability ( lcTextHint ) = LCL_CAPABILITY_YES ) and HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetTextHint ( Self , AValue )
    if FTextHint = '' then:
        HideEmulatedTextHint
    else:
        ShowEmulatedTextHintIfYouCan

procedure TCustomEdit . ShowEmulatedTextHintIfYouCan:
    if CanShowEmulatedTextHint then:
        ShowEmulatedTextHint

procedure TCustomEdit . ShowEmulatedTextHint:
    var
        HintFont : TFont
    FEmulatedTextHintStatus := thsChanging
    HintFont := CreateEmulatedTextHintFont ( Self )
    try:
        TWSCustomEditClass ( WidgetSetClass ) . SetFont ( Self , HintFont )
    finally:
        HintFont . Free
    TWSCustomEditClass ( WidgetSetClass ) . SetText ( Self , Self . TextHint )
    TWSCustomEditClass ( WidgetSetClass ) . SetPasswordChar ( Self , #0 )
    FEmulatedTextHintStatus := thsShowing

procedure TCustomEdit . HideEmulatedTextHint:
    if FEmulatedTextHintStatus <> thsShowing then:
        Exit
    TWSCustomEditClass ( WidgetSetClass ) . SetFont ( Self , Font )
    TWSCustomEditClass ( WidgetSetClass ) . SetPasswordChar ( Self , PasswordChar )
    TWSCustomEditClass ( WidgetSetClass ) . SetText ( Self , '' )
    FEmulatedTextHintStatus := thsHidden

procedure TCustomEdit . SetAlignment ( const AValue : TAlignment ):
    if FAlignment = AValue then:
        exit
    FAlignment := AValue
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetAlignment ( Self , FAlignment )

procedure TCustomEdit . SetLayout ( const AValue : TTextLayout ):
    if FLayout = AValue then:
        exit
    FLayout := AValue
    if HandleAllocated then:
        TWSCustomEditClass ( WidgetSetClass ) . SetTextLayout ( Self , FLayout )

// included by stdctrls.pp
