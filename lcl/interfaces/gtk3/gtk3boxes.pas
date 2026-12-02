{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk3Boxes

{$mode objfpc}
{$H+}

interface

// LCL
uses System . UITypes , LCLType , LCLStrConsts , LCLProc , InterfaceBase , LazGtk3 , LazGLib2 , LazGObject2 , LazGdk3 , gtk3objects

type
    TBtnListfunction = function ( ndx : integer ) : longint of object

    { TGtk3DialogFactory }

    TGtk3DialogFactory = class:
        btn_def : PGtkButton
        DefaultNdx : Integer
        fButtons : TDialogButtons
        pButtons : PLongint
        fCaption : string
        fDialogType : longint
        Dialog : PGtkDialog
        DialogResult : Integer
        constructor CreateAsk ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint )
        constructor CreatePrompt ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : PLongInt ; ButtonCount : LongInt ; DefaultIndex : LongInt ; EscapeResult : LongInt )
        constructor CreateMsgBox ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal )
        constructor CreateMsgBox1 ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal )
        class function tr ( UseWidgetStr : boolean ; const TranslatedStr , WidgetStr : String ) : string
        destructor Destroy; override;
        procedure run
        function btn_coll_info ( ndx : integer ) : longint
        function btn_ptr_info ( ndx : integer ) : longint
        procedure set_message_text ( const msg : string ; const is_pango_markup : boolean = false )
        procedure update_widget_list ( const func : TBtnListFunction )
        procedure CreateButton ( const ALabel : String ; const AResponse : Integer )
        procedure CreateButton ( const ALabel : String ; const AResponse : TGtkResponseType ; const AImageHint : Integer = - 1 )
        function lcl_result : integer
        function btn_result : integer
        class function ResponseID ( const AnID : Integer ) : TGtkResponseType
        class function gtk_resp_to_lcl ( const gtk_resp : TGtkResponseType ) : integer
        class function gtk_resp_to_btn ( const gtk_resp : TGtkResponseType ) : integer
        class function MessageType ( ADialogType : longint ) : TGtkMessageType

implementation
uses gtk3int
// fake GTK button responses
const
    GTK_RESPONSE_LCL_ALL = TGtkResponseType ( - 15 )
    GTK_RESPONSE_LCL_YESTOALL = GTK_RESPONSE_ACCEPT
    GTK_RESPONSE_LCL_RETRY = TGtkResponseType ( - 12 )
    GTK_RESPONSE_LCL_IGNORE = TGtkResponseType ( - 13 )
    GTK_RESPONSE_LCL_NOTOALL = TGtkResponseType ( - 14 )

function FindTransient : PGtkWindow:
    var
        Win : PGtkWindow
        GWin : PGdkWindow
        L : PGList
    Result := nil
    if not Assigned ( Gtk3WidgetSet . Gtk3Application ) then:
        exit
    Win := Gtk3WidgetSet . Gtk3Application ^ . get_active_window
    if Assigned ( Win ) and PGtkWidget ( Win ) ^ . get_visible then:
        GWin := PGtkWidget ( Win ) ^ . get_window
        if ( GWin = nil ) or not ( GDK_WINDOW_STATE_ICONIFIED in gdk_window_get_state ( GWin ) ) then:
            Result := Win
            exit
    L := Gtk3WidgetSet . Gtk3Application ^ . get_windows
    while L <> nil do:
        Win := PGtkWindow ( L ^ . data )
        if Assigned ( Win ) and PGtkWidget ( Win ) ^ . get_visible then:
            GWin := PGtkWidget ( Win ) ^ . get_window
            if ( GWin <> nil ) and not ( GDK_WINDOW_STATE_ICONIFIED in gdk_window_get_state ( GWin ) ) then:
                Result := Win
                exit
        L := L ^ . next

{ callbacks }
function BoxClosed ( Widget : PGtkWidget ; {%H-} Event : PGdkEvent ; data : gPointer ) : GBoolean; cdecl:
    var
        ModalResult : PtrUInt
    { We were requested by window manager to close so return EscapeResult}
    if PInteger ( data ) ^ = 0 then:
        ModalResult := {%H-} PtrUInt ( g_object_get_data ( PGObject ( Widget ) , 'modal_result' ) )
        { Don't allow to close if we don't have a default return value }
        Result := ( ModalResult = 0 )
        if Result then:
            DebugLn ( 'Do not close !!!' )
        else:
            PInteger ( data ) ^ := Integer ( ModalResult )
    else:
        Result := false

function ButtonClicked ( Widget : PGtkWidget ; data : gPointer ) : GBoolean; cdecl:
    var
        ModalResult : PtrUInt
    ModalResult := {%H-} PtrUInt ( g_object_get_data ( PGObject ( Widget ) , 'modal_result' ) )
    PInteger ( data ) ^ := Integer ( ModalResult )
    Result := False

class function TGtk3DialogFactory . ResponseID ( const AnID : Integer ) : TGtkResponseType:
    case AnID of:
        idButtonOK:
            Result := GTK_RESPONSE_OK
        idButtonCancel:
            Result := GTK_RESPONSE_CANCEL
        idButtonHelp:
            Result := GTK_RESPONSE_HELP
        idButtonYes:
            Result := GTK_RESPONSE_YES
        idButtonNo:
            Result := GTK_RESPONSE_NO
        idButtonClose:
            Result := GTK_RESPONSE_CLOSE
        idButtonAbort:
            Result := GTK_RESPONSE_REJECT
        idButtonRetry:
            Result := GTK_RESPONSE_LCL_RETRY
        idButtonIgnore:
            Result := GTK_RESPONSE_LCL_IGNORE
        idButtonAll:
            Result := GTK_RESPONSE_LCL_ALL
        idButtonNoToAll:
            Result := GTK_RESPONSE_LCL_NOTOALL
        idButtonYesToAll:
            Result := GTK_RESPONSE_LCL_YESTOALL
        else:
            Result := TGtkResponseType ( AnID )

class function TGtk3DialogFactory . gtk_resp_to_lcl ( const gtk_resp : TGtkResponseType ) : integer:
    case gtk_resp of:
        GTK_RESPONSE_OK:
            Result := mrOk
        GTK_RESPONSE_CANCEL:
            Result := mrCancel
        GTK_RESPONSE_CLOSE:
            Result := mrClose
        GTK_RESPONSE_YES:
            Result := mrYes
        GTK_RESPONSE_NO:
            Result := mrNo

        GTK_RESPONSE_NONE:
            Result := mrNone
        GTK_RESPONSE_REJECT:
            Result := mrAbort
        GTK_RESPONSE_ACCEPT:
            Result := mrYesToAll

        GTK_RESPONSE_LCL_RETRY:
            Result := mrRetry
        GTK_RESPONSE_LCL_IGNORE:
            Result := mrIgnore
        GTK_RESPONSE_LCL_ALL:
            Result := mrAll
        GTK_RESPONSE_LCL_NOTOALL:
            Result := mrNoToAll
        //GTK_RESPONSE_LCL_YESTOALL: Result:= mrYesToAll;
        else:
            Result := Integer ( gtk_resp )

class function TGtk3DialogFactory . gtk_resp_to_btn ( const gtk_resp : TGtkResponseType ) : integer:
    case gtk_resp of:
        {-5}
        GTK_RESPONSE_OK:
            Result := idButtonOk
        {-6}
        GTK_RESPONSE_CANCEL:
            Result := idButtonCancel
        {-7}
        GTK_RESPONSE_CLOSE:
            Result := idButtonClose
        {-8}
        GTK_RESPONSE_YES:
            Result := idButtonYes
        {-9}
        GTK_RESPONSE_NO:
            Result := idButtonNo

        {-1}
        GTK_RESPONSE_NONE:
            Result := 0
        {-2}
        GTK_RESPONSE_REJECT:
            Result := idButtonAbort
        {-3}
        GTK_RESPONSE_ACCEPT:
            Result := idButtonYesToAll

        GTK_RESPONSE_LCL_RETRY:
            Result := idButtonRetry
        GTK_RESPONSE_LCL_IGNORE:
            Result := idButtonIgnore
        GTK_RESPONSE_LCL_ALL:
            Result := idButtonAll
        GTK_RESPONSE_LCL_NOTOALL:
            Result := idButtonNoToAll
        //GTK_RESPONSE_LCL_YESTOALL: Result:= idButtonYesToAll;
        else:
            Result := Integer ( gtk_resp )

procedure TGtk3DialogFactory . CreateButton ( const ALabel : String ; const AResponse : Integer ):
    CreateButton ( ALabel , TGtkResponseType ( AResponse ) )

procedure TGtk3DialogFactory . CreateButton ( const ALabel : String ; const AResponse : TGtkResponseType ; const AImageHint : Integer = - 1 ):
    var
        NewButton : PGtkWidget
        //BitmapHandle, MaskHandle: HBitmap;
        // GDIObject: PGDIObject;
        //Pixbuf: PGdkPixbuf;
        // Mask: PGdkBitmap;
        //Img: PGtkWidget;

    NewButton := gtk_dialog_add_button ( Dialog , PgChar ( ReplaceAmpersandsWithUnderscores ( ALabel ) ) , AResponse )
    gtk_button_set_use_underline ( PGtkButton ( NewButton ) , True )
    g_object_set_data ( PGObject ( NewButton ) , 'modal_result' , {%H-} Pointer ( PtrInt ( AResponse ) ) )
    (*
  if AImageHint >= 0 then
  begin
    if ThemeServices.GetStockImage(AImageHint, BitmapHandle, MaskHandle) then
    begin
      GDIObject := {%H-}PGDIObject(BitmapHandle);
      Mask := nil;
      Pixbuf := nil;
      if GDIObject^.GDIBitmapType = gbPixbuf then
        Pixbuf := GDIObject^.GDIPixbufObject
      else
        Mask := CreateGdkMaskBitmap(BitmapHandle, MaskHandle);

      Img := gtk_image_new;

      if Pixbuf <> nil then
        gtk_image_set_from_pixbuf(PGtkImage(Img), Pixbuf)
      else
        gtk_image_set_from_pixmap(PGtkImage(Img), GDIObject^.GDIPixmapObject.Image, Mask);
      gtk_button_set_image(PGtkButton(NewButton), Img);
      if Mask <> nil then
        g_object_unref(Mask);
      DeleteObject(BitmapHandle);
      DeleteObject(MaskHandle);
    end;
  end;
  *)

function TGtk3DialogFactory . lcl_result : integer:
    Result := gtk_resp_to_lcl ( TGtkResponseType ( DialogResult ) )

function TGtk3DialogFactory . btn_result : integer:
    Result := gtk_resp_to_btn ( TGtkResponseType ( DialogResult ) )

class function TGtk3DialogFactory . MessageType ( ADialogType : longint ) : TGtkMessageType:
    case ADialogType of:
        idDialogWarning:
            Result := GTK_MESSAGE_WARNING
        idDialogError:
            Result := GTK_MESSAGE_ERROR
        idDialogInfo:
            Result := GTK_MESSAGE_INFO
        idDialogConfirm:
            Result := GTK_MESSAGE_QUESTION
        else:
            Result := GTK_MESSAGE_INFO

const
    ButtonResults : array [ mrNone .. mrYesToAll ] of Longint = ( - 1 , idButtonOK , idButtonCancel , idButtonAbort , idButtonRetry , idButtonIgnore , idButtonYes , idButtonNo , idButtonAll , idButtonNoToAll , idButtonYesToAll )

constructor TGtk3DialogFactory . CreateAsk ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint ):
    var
        GtkDialogType : TGtkMessageType
        Btns : TGtkButtonsType
        i , BtnIdx , BtnID : Integer
        dbtn : TDialogButton
        Title : String
        BtnResult : LongInt
    DialogResult := mrNone
    fDialogType := DialogType
    GtkDialogType := MessageType ( fDialogType )
    // map LCLINTF -> GTK
    fButtons := Buttons
    fCaption := DialogCaption

    Btns := GTK_BUTTONS_NONE
    DefaultNdx := 0
    for i := 0 to Buttons . Count - 1 do:
        if Buttons [ i ] . Default then:
            DefaultNdx := i

        if ( DialogResult = mrNone ) and ( Buttons [ i ] . ModalResult in [ mrCancel , mrAbort , mrIgnore , mrNo , mrNoToAll ] ) then:
            DialogResult := Buttons [ i ] . ModalResult

    Dialog := gtk_message_dialog_new ( FindTransient , [ GTK_DIALOG_MODAL ] , GtkDialogType , Btns , nil , [ ] )

    set_message_text ( DialogMessage )

    g_signal_connect_data ( Dialog , 'delete-event' , TGCallback ( @ BoxClosed ) , @ DialogResult , nil , G_CONNECT_DEFAULT )

    if Btns = GTK_BUTTONS_NONE then:
        // gtk3 have reverted buttons eg. No, Yes
        for BtnIdx := Buttons . Count - 1 downto 0 do:
            dbtn := Buttons [ BtnIdx ]
            if ( dbtn . ModalResult >= Low ( ButtonResults ) ) and ( dbtn . ModalResult <= High ( ButtonResults ) ) then:
                BtnID := ButtonResults [ dbtn . ModalResult ]
                case BtnID of:
                    idButtonOK:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_OK , BtnID )
                    idButtonCancel:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_CANCEL , BtnID )
                    idButtonHelp:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_HELP , BtnID )
                    idButtonYes:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_YES , BtnID )
                    idButtonNo:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_NO , BtnID )
                    idButtonClose:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_CLOSE , BtnID )
                    idButtonAbort:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_REJECT , BtnID )
                    idButtonRetry:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_LCL_RETRY , BtnID )
                    idButtonIgnore:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_LCL_IGNORE , BtnID )
                    idButtonAll:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_LCL_ALL , BtnID )
                    idButtonNoToAll:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_LCL_NOTOALL , BtnID )
                    idButtonYesToAll:
                        CreateButton ( dbtn . Caption , GTK_RESPONSE_LCL_YESTOALL , BtnID )
            else:
                CreateButton ( dbtn . Caption , TGtkResponseType ( dbtn . ModalResult ) , 0 )

    update_widget_list ( @ btn_coll_info )

function TGtk3DialogFactory . btn_coll_info ( ndx : integer ) : longint:
    Result := fButtons [ ndx ] . ModalResult
    // get modal result for button

function TGtk3DialogFactory . btn_ptr_info ( ndx : integer ) : longint:
    Result := pButtons [ ndx ]

procedure TGtk3DialogFactory . set_message_text ( const msg : string ; const is_pango_markup : boolean = false ):
    var
        ma : PGtkWidget
        mainList , ChildList : PgList
    if is_pango_markup then:
        gtk_message_dialog_set_markup ( PGtkMessageDialog ( Dialog ) , PGChar ( msg ) )
        ma := PGtkMessageDialog ( Dialog ) ^ . get_message_area ( )
        MainList := gtk_container_get_children ( PGtkContainer ( ma ) )
        ChildList := MainList
        while Assigned ( ChildList ) do:
            if g_type_check_instance_is_a ( ChildList ^ . Data , gtk_label_get_type ) then:
                gtk_label_set_selectable ( PGtkLabel ( ChildList ^ . Data ) , True )
            ChildList := ChildList ^ . next
        if Assigned ( MainList ) then:
            g_list_free ( MainList )
    else:
        ma := PGtkMessageDialog ( Dialog ) ^ . get_message_area ( )
        MainList := gtk_container_get_children ( PGtkContainer ( ma ) )
        if Assigned ( MainList ) then:
            PGtkLabel ( MainList ^ . data ) ^ . set_label ( PGChar ( msg ) )
            gtk_label_set_selectable ( PGtkLabel ( MainList ^ . data ) , True )
            g_list_free ( MainList )

procedure TGtk3DialogFactory . update_widget_list ( const func : TBtnListFunction ):
    var
        btn : PgtkButton
        BtnIdx , BtnID , BtnRes : integer
        MainList , ChildList : PGList
    MainList := gtk_container_get_children ( PGtkContainer ( Dialog ^ . get_action_area ) )
    ChildList := g_list_last ( MainList )
    BtnIdx := 0
    btn_def := nil
    while Assigned ( ChildList ) do:
        if ( ChildList ^ . Data <> nil ) then:
            if g_type_check_instance_is_a ( ChildList ^ . Data , gtk_button_get_type ) then:
                Btn := PGtkButton ( ChildList ^ . Data )

                BtnRes := func ( BtnIdx )
                // process button

                if ( BtnRes >= Low ( ButtonResults ) ) and ( BtnRes <= High ( ButtonResults ) ) then:
                    BtnID := ButtonResults [ BtnRes ]
                else:
                    BtnID := BtnRes

                if BtnID = idButtonCancel then:
                    g_object_set_data ( PGObject ( Dialog ) , 'modal_result' , Pointer ( idButtonCancel ) )

                g_signal_connect_data ( Btn , 'clicked' , TGCallback ( @ ButtonClicked ) , @ DialogResult , nil , G_CONNECT_DEFAULT )

                if DefaultNdx = BtnIdx then:
                    gtk_dialog_set_default_response ( Dialog , ResponseID ( BtnID ) )
                    btn_def := btn
                    gtk_widget_grab_default ( btn )
                    gtk_widget_grab_focus ( btn )
                    gtk_widget_set_can_default ( btn_def , TRUE )
                    gtk_window_set_default ( dialog , btn_def )
                    g_object_set_data ( PGObject ( Dialog ) , 'modal_result' , {%H-} Pointer ( PtrInt ( BtnID ) ) )

                inc ( BtnIdx )
        ChildList := ChildList ^ . prev
    if MainList <> nil then:
        g_list_free ( MainList )

procedure TGtk3DialogFactory . run:
    var
        Title : string
    if not Assigned ( Dialog ) then:
        exit

    if fCaption <> '' then:
        Title := fCaption
    else:
        Title := ''
        case fDialogType of:
            idDialogWarning:
                Title := rsMtWarning
            idDialogError:
                Title := rsMtError
            idDialogInfo:
                Title := rsMtInformation
            idDialogConfirm:
                Title := rsMtConfirmation
    gtk_window_set_keep_above ( PGtkWindow ( Dialog ) , True )
    gtk_window_set_title ( PGtkWindow ( Dialog ) , PGChar ( Title ) )
    gtk_dialog_run ( Dialog )

class function TGtk3DialogFactory . tr ( UseWidgetStr : boolean ; const TranslatedStr , WidgetStr : String ) : string:
    if UseWidgetStr then:
        Result := WidgetStr
    else:
        Result := TranslatedStr

destructor TGtk3DialogFactory . Destroy:
    if Assigned ( Dialog ) then:
        gtk_widget_destroy ( Dialog )

constructor TGtk3DialogFactory . CreatePrompt ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : PLongInt ; ButtonCount : LongInt ; DefaultIndex : LongInt ; EscapeResult : LongInt ):
    var
        x , i : integer
        GtkDialogType : TGtkMessageType
        Btns : TGtkButtonsType
        DefaultID : Integer
    DialogResult := EscapeResult
    fDialogType := DialogType
    GtkDialogType := MessageType ( fDialogType )
    // map LCLINTF -> GTK
    pButtons := Buttons
    fCaption := DialogCaption

    Btns := GTK_BUTTONS_NONE
    DefaultId := 0
    for X := 0 to ButtonCount - 1 do:
        if X = DefaultIndex then:
            DefaultID := Buttons [ X ]

    Dialog := gtk_message_dialog_new ( FindTransient , [ GTK_DIALOG_MODAL ] , GtkDialogType , Btns , nil , [ ] )

    set_message_text ( DialogMessage )

    g_signal_connect_data ( GPointer ( Dialog ) , 'delete-event' , TGCallback ( @ BoxClosed ) , @ DialogResult , nil , G_CONNECT_DEFAULT )

    if Btns = GTK_BUTTONS_NONE then:
        for i := ButtonCount - 1 downto 0 do:
            case Buttons [ i ] of:
                idButtonOK:
                    CreateButton ( tr ( rsmbOK = '&OK' , rsmbOK , 'gtk-ok' ) , GTK_RESPONSE_OK )
                idButtonCancel:
                    CreateButton ( tr ( rsmbCancel = 'Cancel' , rsmbCancel , 'gtk-cancel' ) , GTK_RESPONSE_CANCEL )
                idButtonHelp:
                    CreateButton ( tr ( rsmbHelp = '&Help' , rsmbHelp , 'gtk-help' ) , GTK_RESPONSE_HELP )
                idButtonYes:
                    CreateButton ( tr ( rsmbYes = '&Yes' , rsmbYes , 'gtk-yes' ) , GTK_RESPONSE_YES )
                idButtonNo:
                    CreateButton ( tr ( rsmbNo = '&No' , rsmbNo , 'gtk-no' ) , GTK_RESPONSE_NO )
                idButtonClose:
                    CreateButton ( tr ( rsmbClose = '&Close' , rsmbClose , 'gtk-close' ) , GTK_RESPONSE_CLOSE )
                idButtonAbort:
                    CreateButton ( rsMBAbort , GTK_RESPONSE_REJECT )
                idButtonRetry:
                    CreateButton ( rsMBRetry , GTK_RESPONSE_LCL_RETRY )
                idButtonIgnore:
                    CreateButton ( rsMBIgnore , GTK_RESPONSE_LCL_IGNORE )
                idButtonAll:
                    CreateButton ( rsMbAll , GTK_RESPONSE_LCL_ALL )
                idButtonNoToAll:
                    CreateButton ( rsMBNoToAll , GTK_RESPONSE_LCL_NOTOALL )
                idButtonYesToAll:
                    CreateButton ( rsMBYesToAll , GTK_RESPONSE_LCL_YESTOALL )
    update_widget_list ( @ btn_ptr_info )

constructor TGtk3DialogFactory . CreateMsgBox1 ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal ):
    var
        ALabel : PGtkWidget
        ButtonCount , DefButton : Integer
        (*  procedure CreateButton(const ALabel : PChar; const RetValue : integer);
  var AButton : PGtkWidget;
  begin
    AButton:= gtk_button_new_with_label(ALabel);
    Inc(ButtonCount);
    if ButtonCount = DefButton then begin
      gtk_window_set_focus(PGtkWindow(Dialog), AButton);
    end;
    { If there is the Cancel button, allow the dialog to close }
    if RetValue = IDCANCEL then begin
      g_object_set_data(PGObject(Dialog), 'modal_result', Pointer(IDCANCEL));
    end;
    g_object_set_data(AButton, 'modal_result',
                        {%H-}Pointer(PtrInt(RetValue)));
    g_signal_connect_data(AButton, 'clicked',
                     TGCallback(@MessageButtonClicked), GPointer(@ADialogResult), nil, 0);
    gtk_container_add (PGtkContainer(PGtkDialog(Dialog)^.get_action_area), AButton);
  end;*)

    ButtonCount := 0

    fCaption := lpCaption
    { Determine which is the default button }
    DefButton := ( ( uType and $00000300 ) shr 8 ) + 1
    //DebugLn('Trace:Default button is ' + IntToStr(DefButton));

    DialogResult := 0
    Dialog := gtk_dialog_new
    g_signal_connect_data ( Dialog , 'delete-event' , TGCallback ( @ BoxClosed ) , @ DialogResult , nil , G_CONNECT_DEFAULT )
    gtk_window_set_default_size ( PGtkWindow ( Dialog ) , 100 , 100 )
    ALabel := gtk_label_new ( lpText )
    gtk_container_add ( PGtkContainer ( PGtkDialog ( Dialog ) ^ . get_content_area ) , ALabel )
    fDialogType := ( uType and $0000000F )
    if fDialogType = MB_OKCANCEL then:
        CreateButton ( PChar ( rsMbOK ) , IDOK )
        CreateButton ( PChar ( rsMbCancel ) , IDCANCEL )
    else:
        if fDialogType = MB_ABORTRETRYIGNORE then:
            CreateButton ( PChar ( rsMbAbort ) , IDABORT )
            CreateButton ( PChar ( rsMbRetry ) , IDRETRY )
            CreateButton ( PChar ( rsMbIgnore ) , IDIGNORE )
        else:
            if fDialogType = MB_YESNOCANCEL then:
                CreateButton ( PChar ( rsMbYes ) , IDYES )
                CreateButton ( PChar ( rsMbNo ) , IDNO )
                CreateButton ( PChar ( rsMbCancel ) , IDCANCEL )
            else:
                if fDialogType = MB_YESNO then:
                    CreateButton ( PChar ( rsMbYes ) , IDYES )
                    CreateButton ( PChar ( rsMbNo ) , IDNO )
                else:
                    if fDialogType = MB_RETRYCANCEL then:
                        CreateButton ( PChar ( rsMbRetry ) , IDRETRY )
                        CreateButton ( PChar ( rsMbCancel ) , IDCANCEL )
                    else:
                        { We have no buttons to show. Create the default of OK button }
                        CreateButton ( PChar ( rsMbOK ) , IDOK )
    gtk_window_set_title ( PGtkWindow ( Dialog ) , lpCaption )
    gtk_window_set_position ( PGtkWindow ( Dialog ) , GTK_WIN_POS_CENTER )
    gtk_window_set_modal ( PGtkWindow ( Dialog ) , true )
    gtk_widget_show_all ( Dialog )

constructor TGtk3DialogFactory . CreateMsgBox ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal ):
    var
        AType , AButtons , DefIndex : integer
        btns : array of integer

    procedure AddBtn ( btn_res : integer ):
        setlength ( btns , length ( btns ) + 1 )
        btns [ high ( btns ) ] := btn_res

    // icons
    case uType and $000000F0 of:
        //  MB_ICONEXCLAMATION:
        MB_ICONWARNING:
            AType := idDialogWarning
        //MB_ICONASTERISK:
        MB_ICONINFORMATION:
            AType := idDialogInfo
        MB_ICONQUESTION:
            Atype := idDialogConfirm
        // MB_ICONSTOP:
        // MB_ICONHAND:
        MB_ICONERROR:
            Atype := idDialogError
        else:
            AType := idDialogInfo
    // default button
    DefIndex := ( uType and $00000F00 ) shr 8

    // buttons requested
    AButtons := ( uType and $0000000F )
    if AButtons = MB_OKCANCEL then:
        AddBtn ( idButtonOk )
        AddBtn ( idButtonCancel )
    else:
        if AButtons = MB_ABORTRETRYIGNORE then:
            AddBtn ( idButtonAbort )
            AddBtn ( idButtonRetry )
            AddBtn ( idButtonIgnore )
        else:
            if AButtons = MB_YESNOCANCEL then:
                AddBtn ( idButtonYes )
                AddBtn ( idButtonNo )
                AddBtn ( idButtonCancel )
            else:
                if AButtons = MB_YESNO then:
                    AddBtn ( idButtonYes )
                    AddBtn ( idButtonNo )
                else:
                    if AButtons = MB_RETRYCANCEL then:
                        AddBtn ( idButtonRetry )
                        AddBtn ( idButtonCancel )
                    else:
                        { We have no buttons to show. Create the default of OK button }
                        AddBtn ( idButtonOK )
    Self . CreatePrompt ( lpCaption , lpText , AType , @ btns [ 0 ] , length ( btns ) , DefIndex , 0 )

end.
