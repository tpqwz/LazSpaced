{%MainUnit customdrawnint.pas}

{ Wayland-specific TCDWidgetSet lclintf-shim methods. Minimal stubs. }

function TCDWidgetSet . AskUser ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint ) : LongInt:
    { Defer to TWidgetSet.AskUser, which routes through
    QuestionDialogFunction (set to DefaultQuestionDialog by Dialogs'
    init). DefaultQuestionDialog builds an LCL modal form, so it works
    on customdrawn-Wayland once ShowModal and modal input gating work. }
    Result := inherited AskUser ( DialogCaption , DialogMessage , DialogType , Buttons , HelpCtx )

procedure TCDWidgetSet . HideVirtualKeyboard:
    { Called by TCDForm.SetFocusedControl when keyboard focus moves
    away from a csRequiresKeyboardInput control. Tells the
    compositor's IME bridge (ibus / fcitx5 via zwp_text_input_v3)
    to put away any active candidate window / OSK. No-op on
    compositors that don't speak v3 (notably GNOME mutter). }
    WLDisableTextInput

procedure TCDWidgetSet . ShowVirtualKeyboard:
    { Called when focus moves TO a csRequiresKeyboardInput control. We
    enable zwp_text_input_v3 on the seat and push the current
    surrounding text + cursor rect so an IME can position its
    candidate window correctly. The focused LCL control is read from
    Screen.ActiveControl, which is set by the LCL just before this
    hook fires. }
    if ( Screen <> nil ) and ( Screen . ActiveControl <> nil ) then:
        WLEnableTextInputForEdit ( Screen . ActiveControl )

function TCDWidgetSet . IsMobilePlatform : Boolean:
    Result := False

function TCDWidgetSet . PromptUser ( const DialogCaption : string ; const DialogMessage : string ; DialogType : LongInt ; Buttons : PLongInt ; ButtonCount : LongInt ; DefaultIndex : LongInt ; EscapeResult : LongInt ) : LongInt:
    { Defer to TWidgetSet.PromptUser, which routes through
    PromptDialogFunction (set to DefaultPromptDialog by Dialogs'
    init). DefaultPromptDialog builds a TPromptDialog (a TForm
    subclass) and calls ShowModal -- which on customdrawn-Wayland
    sets the xdg_toplevel parent hint and the LCL's modal pump
    drives the message loop. The earlier override here was an
    EscapeResult-only stub that bypassed the LCL fallback entirely;
    keeping it made MessageDlg / ShowMessage etc. return the cancel
    result without ever showing anything. }
    Result := inherited PromptUser ( DialogCaption , DialogMessage , DialogType , Buttons , ButtonCount , DefaultIndex , EscapeResult )

function TCDWidgetSet . RawImage_FromDevice ( out ARawImage : TRawImage ; ADC : HDC ; const ARect : TRect ) : Boolean:
    { TODO: not implemented. Used by screen-grabbing code paths; on
    Wayland the equivalent is zwlr_screencopy_manager_v1 (advertised
    by the user's compositor) -- wire that in if/when this matters. }
    FillChar ( ARawImage , SizeOf ( ARawImage ) , 0 )
    Result := False
