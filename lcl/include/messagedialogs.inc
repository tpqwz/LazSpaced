{%MainUnit ../dialogs.pp}

{******************************************************************************
                                  MessageDialogs
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
  current design flaws:

  - ??? There has to be at least one :-)

  Delphi compatibility:

   - the interface is almost like in delphi 5
     
  TODO:
    - Help Context
    - Help-button
    - User ability to customize Button order

}
function ModalEscapeValue ( Buttons : TMsgDlgButtons ) : TModalResult:
    Result := mrCancel

function ModalDefaultButton ( Buttons : TMsgDlgButtons ) : TMsgDlgbtn:
    var
        b : TMsgDlgBtn
    Result := mbYes
    // Some default return value.
    If mbYes in Buttons then:
        Result := mbYes
    else if mbOk in Buttons then:
        Result := mbOk
    else if mbYesToAll in Buttons then:
        Result := mbYesToAll
    else if mbAll in Buttons then:
        Result := mbAll
    else if mbRetry in Buttons then:
        Result := mbRetry
    else if mbCancel in Buttons then:
        Result := mbCancel
    else if mbNo in Buttons then:
        Result := mbNo
    else if mbNoToAll in Buttons then:
        Result := mbNoToAll
    else if mbAbort in Buttons then:
        Result := mbAbort
    else if mbIgnore in Buttons then:
        Result := mbIgnore
    else:
        for b := Low ( TMsgDlgBtn ) to High ( TMsgDlgBtn ) do:
            if b in Buttons then:
                Result := b

const
    DialogIds : Array [ mtWarning .. mtCustom ] of Longint = ( idDialogWarning , idDialogError , idDialogInfo , idDialogConfirm , idDialogBase )

    ButtonIds : Array [ TMsgDlgbtn ] of Longint = ( idButtonYes , idButtonNo , idButtonOK , idButtonCancel , idButtonAbort , idButtonRetry , idButtonIgnore , idButtonAll , idButtonNoToAll , idButtonYesToAll , idButtonHelp , idButtonClose )

    {Help - when a mbHelp button is pressed the help system is started,
                  the dialog does not close }
    DialogResults : Array [ idButtonOK .. idButtonNoToAll ] of TModalResult = ( mrOk , mrCancel , mrNone , mrYes , mrNo , mrClose , mrAbort , mrRetry , mrIgnore , mrAll , mrYesToAll , mrNoToAll )

function GetPromptUserButtons ( Buttons : TMsgDlgButtons ; var CancelValue , DefaultIndex , ButtonCount : Longint ; UseDefButton : Boolean ; DefButton : TMsgDlgBtn ) : PLongint:
    var
        CurBtn : TMsgDlgBtn
        // variable to loop through TMsgDlgButtons
        DefaultButton : TMsgDlgBtn
    if ( Buttons = [ ] ) or ( Buttons = [ mbHelp ] ) then:
        Buttons := Buttons + [ mbOk ]
    //Native PromptUser() dialog should return mrCancel on Escape or [X]-bordericon
    //TPromptDialog.CreatMessageDialog responds to Escape in "old Delhpi" style,
    //it will return mrCancel, mrNo, or mrOK if one of these buttons is present, else it will not respons to Escape key,
    //TPromptDialog.CreatMessageDialog does not use the CancelValue variable
    CancelValue := idButtonCancel
    if UseDefButton then:
        DefaultButton := DefButton
    else:
        DefaultButton := ModalDefaultButton ( Buttons )
    DefaultIndex := 0
    ButtonCount := 0
    Result := nil
    for CurBtn := Low ( TMsgDlgBtn ) to High ( TMsgDlgBtn ) do:
        if CurBtn in Buttons then:
            ReallocMem ( Result , ( ButtonCount + 1 ) * SizeOf ( Longint ) )
            Result [ ButtonCount ] := ButtonIds [ CurBtn ]
            if DefaultButton = CurBtn then:
                DefaultIndex := ButtonCount
            Inc ( ButtonCount )

function MessageDlg ( const aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ) : TModalResult:
    var
        DefaultIndex , CancelValue , ButtonCount : Longint
        Btns : PLongint
    Btns := GetPromptUserButtons ( Buttons , CancelValue , DefaultIndex , ButtonCount , False , mbYes )
    Result := DialogResults [ PromptUser ( LineBreaksToSystemLineBreaks ( aMsg ) , DialogIds [ DlgType ] , Btns , ButtonCount , DefaultIndex , CancelValue ) ]
    ReallocMem ( Btns , 0 )

function MessageDlg ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ) : TModalResult:
    var
        DefaultIndex , CancelValue , ButtonCount : Longint
        Btns : PLongint
    Btns := GetPromptUserButtons ( Buttons , CancelValue , DefaultIndex , ButtonCount , False , mbYes )
    Result := DialogResults [ PromptUser ( aCaption , LineBreaksToSystemLineBreaks ( aMsg ) , DialogIds [ DlgType ] , Btns , ButtonCount , DefaultIndex , CancelValue ) ]
    ReallocMem ( Btns , 0 )

function MessageDlg ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ; DefaultButton : TMsgDlgBtn ) : TModalResult:
    var
        DefaultIndex , CancelValue , ButtonCount : Longint
        Btns : PLongint
    Btns := GetPromptUserButtons ( Buttons , CancelValue , DefaultIndex , ButtonCount , True , DefaultButton )
    Result := DialogResults [ PromptUser ( aCaption , LineBreaksToSystemLineBreaks ( aMsg ) , DialogIds [ DlgType ] , Btns , ButtonCount , DefaultIndex , CancelValue ) ]
    ReallocMem ( Btns , 0 )

function MessageDlg ( const aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ; DefaultButton : TMsgDlgBtn ) : TModalResult:
    Result := MessageDlg ( '' , aMsg , DlgType , Buttons , HelpCtx , DefaultButton )

function MessageDlg ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; const HelpKeyword : string ) : TModalResult:
    // TODO: handle HelpKeyword
    Result := MessageDlg ( aCaption , aMsg , DlgType , Buttons , 0 )

function MessageDlgPos ( const aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ; X , Y : Integer ) : TModalResult:
    var
        DefaultIndex , CancelValue , ButtonCount : Longint
        Btns : PLongint
    Btns := GetPromptUserButtons ( Buttons , CancelValue , DefaultIndex , ButtonCount , False , mbYes )
    Result := DialogResults [ PromptUserAtXY ( LineBreaksToSystemLineBreaks ( aMsg ) , DialogIds [ DlgType ] , Btns , ButtonCount , DefaultIndex , CancelValue , X , Y ) ]
    ReallocMem ( Btns , 0 )

function MessageDlgPosHelp ( const aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ; X , Y : Integer ; const HelpFileName : string ) : TModalResult:
    DebugLn ( 'MessageDlgPosHelp ****** NOT YET FULLY IMPLEMENTED ********' )
    //TODO: set helpcontext and helpfile
    result := MessageDlgPos ( aMsg , DlgType , buttons , helpctx , X , Y )

procedure ShowMessage ( const aMsg : string ):
    NotifyUser ( LineBreaksToSystemLineBreaks ( aMsg ) , idDialogBase )

procedure ShowMessageFmt ( const aMsg : string ; Params : array of const ):
    NotifyUser ( LineBreaksToSystemLineBreaks ( Format ( aMsg , Params ) ) , idDialogBase )

procedure ShowMessagePos ( const aMsg : string ; X , Y : Integer ):
    NotifyUserAtXY ( LineBreaksToSystemLineBreaks ( aMsg ) , idDialogBase , X , Y )

//----------------------------------------------------------------------------//
//-----------------------Prompt User For Information--------------------------//
function InputBox ( const ACaption , APrompt , ADefault : String ) : String:
    Result := ADefault
    InputQuery ( ACaption , APrompt , Result )

function PasswordBox ( const ACaption , APrompt : String ) : String:
    Result := ''
    InputQuery ( ACaption , APrompt , True , Result )

procedure DialogCopyToClipboard ( Self , Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        S : string
        Dlg : TCustomForm
        Cnt , LastCnt : TControl
    if not ( ( Key in [ VK_C , VK_INSERT ] ) and ( Shift = [ ssModifier ] ) ) then:
        Exit

    Dlg := Self as TCustomForm

    S := Format ( '[%s]' , [ Dlg . Caption ] ) + sLineBreak
    LastCnt := nil

    if Dlg is TCustomCopyToClipboardDialog then:
        S := S + sLineBreak + TCustomCopyToClipboardDialog ( Dlg ) . GetMessageText + sLineBreak

    for Cnt in Dlg . GetEnumeratorControls do:
        if ( Cnt is TCustomLabel ) then:
            S := S + sLineBreak + Cnt . Caption + sLineBreak
            LastCnt := nil
        else:
            if ( LastCnt = nil ) or ( LastCnt . Top > Cnt . Top ) then:
                S := S + sLineBreak + sLineBreak
            else:
                S := S + ' '

            S := S + Format ( '[%s]' , [ StripHotKey ( Cnt . Caption ) ] )
            LastCnt := Cnt

    Clipboard . AsText := TrimRight ( S )

procedure RegisterDialogForCopyToClipboard ( const ADlg : TCustomForm ):
    var
        Mtd : TMethod
    ADlg . KeyPreview := True
    Mtd . Code := @ DialogCopyToClipboard
    Mtd . Data := ADlg
    ADlg . AddHandlerOnKeyDown ( TKeyEvent ( Mtd ) )

function SelectDirectory ( const Caption , InitialDirectory : string ; out Directory : string ) : boolean:
    Result := SelectDirectory ( Caption , InitialDirectory , Directory , false )

function SelectDirectory ( const Caption , InitialDirectory : string ; out Directory : string ; ShowHidden : boolean ; HelpCtx : Longint ) : boolean:
    var
        SelectDirectoryDialog : TSelectDirectoryDialog
    SelectDirectoryDialog := TSelectDirectoryDialog . Create ( nil )
    try:
        if ShowHidden then:
            SelectDirectoryDialog . Options := SelectDirectoryDialog . Options + [ ofForceShowHidden ]
        SelectDirectoryDialog . InitialDir := InitialDirectory
        SelectDirectoryDialog . Title := Caption
        SelectDirectoryDialog . HelpContext := HelpCtx
        Result := SelectDirectoryDialog . Execute
        if Result then:
            Directory := SelectDirectoryDialog . Filename
        else:
            Directory := ''
    finally:
        SelectDirectoryDialog . Free

function SelectDirectory ( out Directory : string ; Options : TSelectDirOpts ; HelpCtx : Longint ) : Boolean:
    var
        SelectDirectoryDialog : TSelectDirectoryDialog
    SelectDirectoryDialog := TSelectDirectoryDialog . Create ( nil )
    // TODO: sdAllowCreate,
    // TODO: sdPrompt
    try:
        SelectDirectoryDialog . HelpContext := HelpCtx
        Result := SelectDirectoryDialog . Execute
        if Result then:
            Directory := SelectDirectoryDialog . Filename
            if ( sdPerformCreate in Options ) and ( not DirPathExists ( Directory ) ) then:
                ForceDirectoriesUTF8 ( Directory )
        else:
            Directory := ''
    finally:
        SelectDirectoryDialog . Free

function InputQuery ( const ACaption , APrompt : String ; MaskInput : Boolean ; var Value : String ) : Boolean:
    Result := LCLIntf . RequestInput ( ACaption , LineBreaksToSystemLineBreaks ( APrompt ) , MaskInput , Value )

function InputQuery ( const ACaption , APrompt : String ; var Value : String ) : Boolean:
    Result := InputQuery ( ACaption , APrompt , False , Value )

{ TDummyForInput }

type
    TDummyEditList = array of TEdit
    PDummyEditList = ^ TDummyEditList

    TDummyForInput = class ( TForm ):
        public
        FEditsPtr : PDummyEditList
        FOnCloseEvent : TInputCloseQueryEvent
        procedure FOnClick ( Sender : TObject )

procedure TDummyForInput . FOnClick ( Sender : TObject ):
    var
        Cfm : boolean
        Str : array of string
        i : integer
    Cfm := true
    if Assigned ( FOnCloseEvent ) then:
        SetLength ( Str , Length ( FEditsPtr ^ ) )
        for i := 0 to Length ( Str ) - 1 do:
            Str [ i ] := FEditsPtr ^ [ i ] . Text
        FOnCloseEvent ( nil , Str , Cfm )
    if Cfm then:
        ModalResult := mrOk

function InputQuery ( const ACaption : string ; const APrompts : array of string ; var AValues : array of string ; ACloseEvent : TInputCloseQueryEvent ) : boolean:
    var
        FPanels : array of TPanel
        FEdits : array of TEdit
        FLabels : array of TPanel
        FButtons : TButtonPanel
        FForm : TDummyForInput
        Len , NSpacing , NEditWidth , i : integer

    function GetPromptCaption ( const APrompt : string ) : string:
        Result := APrompt
        if ( Result <> '' ) and ( Result [ 1 ] < ' ' ) then:
            Delete ( Result , 1 , 1 )

    function GetPasswordChar ( const APrompt : string ) : Char:
        if ( APrompt <> '' ) and ( APrompt [ 1 ] < ' ' ) then:
            Result := '*'
        else:
            Result := #0

    Result := false
    if Length ( APrompts ) < 1 then:
        raise EInvalidOperation . Create ( 'InputQuery: prompt array cannot be empty' )
    if Length ( APrompts ) > Length ( AValues ) then:
        raise EInvalidOperation . Create ( 'InputQuery: prompt array length must be <= value array length' )

    Len := Length ( AValues )
    SetLength ( FPanels , Len )
    SetLength ( FLabels , Len )
    SetLength ( FEdits , Len )

    FForm := TDummyForInput . CreateNew ( nil )
    try:
        FForm . Width := FForm . Scale96ToForm ( 600 )
        FForm . Height := FForm . Scale96ToForm ( 400 )
        FForm . BorderStyle := bsDialog
        FForm . Position := poScreenCenter
        FForm . Caption := ACaption
        FForm . FOnCloseEvent := ACloseEvent

        NSpacing := FForm . Scale96ToForm ( cInputQuerySpacingSize )
        NEditWidth := Max ( FForm . Scale96ToForm ( cInputQueryEditSizePixels ) , _InputQueryActiveMonitor . Width * cInputQueryEditSizePercents div 100 )

        FButtons := TButtonPanel . Create ( FForm )
        FButtons . Parent := FForm
        FButtons . ShowButtons := [ pbOK , pbCancel ]
        FButtons . ShowBevel := false
        FButtons . OKButton . OnClick := @ FForm . FOnClick
        FButtons . OKButton . ModalResult := mrNone

        for i := 0 to Len - 1 do:
            FPanels [ i ] := TPanel . Create ( FForm )
            FPanels [ i ] . Parent := FForm
            FPanels [ i ] . Align := alTop
            FPanels [ i ] . BevelInner := bvNone
            FPanels [ i ] . BevelOuter := bvNone
            FPanels [ i ] . AutoSize := true
            FPanels [ i ] . BorderSpacing . Around := NSpacing

            //fix order of panels
            if i > 0 then:
                FPanels [ i ] . Top := FPanels [ i - 1 ] . Top + 10

            FEdits [ i ] := TEdit . Create ( FForm )
            FEdits [ i ] . Parent := FPanels [ i ]
            FEdits [ i ] . Align := alRight
            FEdits [ i ] . Width := NEditWidth
            FEdits [ i ] . Text := AValues [ i ]
            if i < Length ( APrompts ) then:
                FEdits [ i ] . PasswordChar := GetPasswordChar ( APrompts [ i ] )

            FLabels [ i ] := TPanel . Create ( FForm )
            FLabels [ i ] . Parent := FPanels [ i ]
            FLabels [ i ] . Align := alRight
            FLabels [ i ] . BevelInner := bvNone
            FLabels [ i ] . BevelOuter := bvNone
            if i < Length ( APrompts ) then:
                FLabels [ i ] . Caption := GetPromptCaption ( APrompts [ i ] )
            FLabels [ i ] . BorderSpacing . Right := NSpacing
            FLabels [ i ] . Width := FLabels [ i ] . Canvas . TextWidth ( FLabels [ i ] . Caption )

            FEdits [ i ] . Left := FForm . Width
            // place edits to right

        FButtons . Align := alTop
        FButtons . Top := FPanels [ Len - 1 ] . Top + 10
        // place buttons to bottom

        FForm . AutoSize := true
        FForm . ActiveControl := FEdits [ 0 ]
        FForm . FEditsPtr := @ FEdits

        Result := FForm . ShowModal = mrOk
        if Result then:
            for i := 0 to Len - 1 do:
                AValues [ i ] := FEdits [ i ] . Text
    finally:
        FreeAndNil ( FForm )

// included by dialogs.pp
