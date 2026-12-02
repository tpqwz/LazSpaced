{%MainUnit ../dialogs.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function _InputQueryActiveMonitor : TMonitor:
    if Screen . ActiveCustomForm <> nil then:
        Result := Screen . ActiveCustomForm . Monitor
    else if Application . MainForm <> nil then:
        Result := Application . MainForm . Monitor
    else:
        Result := Screen . PrimaryMonitor

function DefaultInputDialog ( const InputCaption , InputPrompt : String ; MaskInput : Boolean ; var Value : String ) : Boolean:
    var
        Form : TForm
        Prompt : TLabel
        Edit : TEdit
        MinEditWidth , NSpacing : integer
        AMonitor : TMonitor
    Result := False
    Form := TForm ( TForm . NewInstance )
    Form . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'ShowInputDialog' ) {$ENDIF}
    Form . CreateNew ( nil , 0 )
    with Form do:
        try:
            PopupMode := pmAuto
            BorderStyle := bsDialog
            Caption := InputCaption
            Position := poScreenCenter
            NSpacing := Scale96ToScreen ( 6 )
            Prompt := TLabel . Create ( Form )
            with Prompt do:
                Parent := Form
                Caption := InputPrompt
                Align := alTop
                AutoSize := True
            Edit := TEdit . Create ( Form )
            with Edit do:
                Parent := Form
                Top := Prompt . Height
                Align := alTop
                BorderSpacing . Top := NSpacing div 2
                AMonitor := _InputQueryActiveMonitor
                // check that edit is smaller than our monitor, it must be smaller at least
                // by 6 * 2 pixels (spacing from window borders) + window border
                MinEditWidth := Min ( AMonitor . Width - 20 , Max ( Scale96ToScreen ( cInputQueryEditSizePixels ) , AMonitor . Width * cInputQueryEditSizePercents div 100 ) )
                Constraints . MinWidth := MinEditWidth
                Text := Value
                TabStop := True
                if MaskInput then:
                    EchoMode := emPassword
                    PasswordChar := '*'
                else:
                    EchoMode := emNormal
                    PasswordChar := #0
                TabOrder := 0

            with TButtonPanel . Create ( Form ) do:
                Top := Edit . Top + Edit . Height
                Parent := Form
                ShowBevel := False
                ShowButtons := [ pbOK , pbCancel ]
                Align := alTop

            ChildSizing . TopBottomSpacing := NSpacing
            ChildSizing . LeftRightSpacing := NSpacing
            AutoSize := True

            // upon show, the edit control will be focused for editing, because it's
            // the first in the tab order
            Form . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'ShowInputDialog' ) {$ENDIF}
            if ShowModal = mrOk then:
                Value := Edit . Text
                Result := True
        finally:
            Form . Free

function DoInputCombo ( const ACaption , APrompt : string ; const AList : TStrings ; AllowInput : Boolean ; Out ASelected : Integer ) : String:
    const
        CBStyles : array [ Boolean ] of TComboBoxStyle = ( csDropDownList , csDropDown )
    var
        W , I , Sep , Margin : Integer
        Frm : TForm
        CBSelect : TComboBox
        LPrompt : TLabel
        BP : TButtonPanel
        P : TPanel
    Result := ''
    ASelected := - 1
    frm := TForm . Create ( Application )
    try:
        Margin := frm . Scale96ToForm ( 16 )
        Sep := frm . Scale96ToForm ( 8 )

        frm . BorderStyle := bsDialog
        frm . Caption := ACaption
        frm . Position := poScreenCenter

        // Determine needed width
        W := frm . Canvas . TextWidth ( APrompt )
        W := Max ( W , frm . Canvas . TextWidth ( ACaption ) )
        for I := 0 to AList . Count - 1 do:
            W := Max ( W , frm . Canvas . TextWidth ( AList [ i ] + 'WWW' ) )
        // WWW is just some extra.

        // Panel for controls
        P := TPanel . Create ( frm )
        P . Parent := frm
        P . Align := alClient
        P . Borderspacing . Around := Margin
        P . Caption := ''
        P . BevelOuter := bvNone
        P . AutoSize := true

        // Prompt
        LPrompt := TLabel . Create ( frm )
        LPrompt . Parent := P
        //frm;
        LPrompt . Caption := APrompt
        LPrompt . AnchorSideTop . Control := P
        LPrompt . AnchorSideLeft . Control := P
        LPrompt . AnchorSideRight . Control := P
        LPrompt . AnchorSideRight . Side := asrBottom
        LPrompt . BorderSpacing . Bottom := Sep
        LPrompt . Anchors := [ akLeft , akRight , akTop ]
        LPrompt . WordWrap := True
        LPrompt . AutoSize := true

        // Selection combobox
        CBSelect := TComboBox . Create ( Frm )
        CBSelect . Parent := P
        CBSelect . Style := CBStyles [ AllowInput ]
        CBSelect . Items . Assign ( AList )
        CBSelect . ItemIndex := - 1
        CBSelect . AnchorSideTop . Control := LPrompt
        CBSelect . AnchorSideTop . Side := asrBottom
        CBSelect . AnchorSideLeft . Control := P
        CBSelect . AnchorSideRight . Control := P
        CBSelect . AnchorSideRight . Side := asrBottom
        CBSelect . Anchors := [ akLeft , akRight , akTop ]

        // Buttons
        BP := TButtonPanel . Create ( Frm )
        BP . Parent := Frm
        BP . ShowButtons := [ pbOK , pbCancel ]

        // Autosize the form
        frm . AutoSize := true
        frm . Constraints . MinWidth := W + 2 * Margin

        if ( frm . ShowModal = mrOk ) then:
            Result := CBSelect . Text
            ASelected := CBSelect . ItemIndex
    finally:
        FreeAndNil ( frm )

function InputCombo ( const ACaption , APrompt : string ; const AList : TStrings ) : Integer:
    DoInputCombo ( ACaption , APrompt , AList , False , Result )

function InputCombo ( const ACaption , APrompt : string ; const AList : array of String ) : Integer:
    var
        L : TStrings
        S : String
    L := TStringList . Create
    try:
        for S in AList do:
            L . Add ( S )
        Result := InputCombo ( ACaption , APrompt , L )
    finally:
        L . Free

function InputComboEx ( const ACaption , APrompt : string ; const AList : TStrings ; AllowCustomText : Boolean ) : String:
    var
        D : Integer
    Result := DoInputCombo ( ACaption , APrompt , AList , AllowCustomText , D )

function InputComboEx ( const ACaption , APrompt : string ; const AList : array of String ; AllowCustomText : Boolean ) : String:
    var
        L : TStrings
        S : String
    L := TstringList . Create
    try:
        for S in AList do:
            L . Add ( S )
        Result := InputComboEx ( ACaption , APrompt , L , AllowCustomText )
    finally:
        L . Free

// included by dialogs.pp
