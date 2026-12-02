unit uPSR_forms

{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegisterTCONTROLSCROLLBAR ( Cl : TPSRuntimeClassImporter )
{$IFNDEF FPC}
procedure RIRegisterTSCROLLINGWINCONTROL ( Cl : TPSRuntimeClassImporter )
{$ENDIF}
procedure RIRegisterTSCROLLBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFORM ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTAPPLICATION ( Cl : TPSRuntimeClassImporter )

procedure RIRegister_Forms ( Cl : TPSRuntimeClassImporter )

implementation
uses sysutils , classes , {$IFDEF CLX} QControls , QForms , QGraphics {$ELSE} Controls , Forms , Graphics {$ENDIF}

procedure TCONTROLSCROLLBARKIND_R ( Self : TCONTROLSCROLLBAR ; var T : TSCROLLBARKIND ):
    T := Self . KIND
procedure TCONTROLSCROLLBARSCROLLPOS_R ( Self : TCONTROLSCROLLBAR ; var T : INTEGER ):
    t := Self . SCROLLPOS

procedure RIRegisterTCONTROLSCROLLBAR ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCONTROLSCROLLBAR ) do:
        RegisterPropertyHelper ( @ TCONTROLSCROLLBARKIND_R , nil , 'Kind' )
        RegisterPropertyHelper ( @ TCONTROLSCROLLBARSCROLLPOS_R , nil , 'ScrollPos' )

{$IFNDEF FPC}
procedure RIRegisterTSCROLLINGWINCONTROL ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSCROLLINGWINCONTROL ) do:
        RegisterMethod ( @ TSCROLLINGWINCONTROL . SCROLLINVIEW , 'ScrollInView' )
{$ENDIF}

procedure RIRegisterTSCROLLBOX ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TSCROLLBOX )
{$IFNDEF FPC}
{$IFNDEF CLX}
procedure TFORMACTIVEOLECONTROL_W ( Self : TFORM ; T : TWINCONTROL ):
    Self . ACTIVEOLECONTROL := T
procedure TFORMACTIVEOLECONTROL_R ( Self : TFORM ; var T : TWINCONTROL ):
    T := Self . ACTIVEOLECONTROL
procedure TFORMTILEMODE_W ( Self : TFORM ; T : TTILEMODE ):
    Self . TILEMODE := T
procedure TFORMTILEMODE_R ( Self : TFORM ; var T : TTILEMODE ):
    T := Self . TILEMODE
{$ENDIF}
{CLX}
procedure TFORMACTIVEMDICHILD_R ( Self : TFORM ; var T : TFORM ):
    T := Self . ACTIVEMDICHILD
procedure TFORMDROPTARGET_W ( Self : TFORM ; T : BOOLEAN ):
    Self . DROPTARGET := T
procedure TFORMDROPTARGET_R ( Self : TFORM ; var T : BOOLEAN ):
    T := Self . DROPTARGET
procedure TFORMMDICHILDCOUNT_R ( Self : TFORM ; var T : INTEGER ):
    T := Self . MDICHILDCOUNT
procedure TFORMMDICHILDREN_R ( Self : TFORM ; var T : TFORM ; t1 : INTEGER ):
    T := Self . MDICHILDREN [ T1 ]
{$ENDIF}
{FPC}

procedure TFORMMODALRESULT_W ( Self : TFORM ; T : TMODALRESULT ):
    Self . MODALRESULT := T
procedure TFORMMODALRESULT_R ( Self : TFORM ; var T : TMODALRESULT ):
    T := Self . MODALRESULT
procedure TFORMACTIVE_R ( Self : TFORM ; var T : BOOLEAN ):
    T := Self . ACTIVE
procedure TFORMCANVAS_R ( Self : TFORM ; var T : TCANVAS ):
    T := Self . CANVAS
{$IFNDEF CLX}
procedure TFORMCLIENTHANDLE_R ( Self : TFORM ; var T : Longint ):
    T := Self . CLIENTHANDLE
{$ENDIF}

{ Innerfuse Pascal Script Class Import Utility (runtime) }

procedure RIRegisterTFORM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFORM ) do:
        {$IFDEF DELPHI4UP}
        RegisterVirtualConstructor ( @ TFORM . CREATENEW , 'CreateNew' )
        {$ELSE}
        RegisterConstructor ( @ TFORM . CREATENEW , 'CreateNew' )
        {$ENDIF}
        RegisterMethod ( @ TFORM . CLOSE , 'Close' )
        RegisterMethod ( @ TFORM . HIDE , 'Hide' )
        RegisterMethod ( @ TFORM . SHOW , 'Show' )
        RegisterMethod ( @ TFORM . SHOWMODAL , 'ShowModal' )
        RegisterMethod ( @ TFORM . RELEASE , 'Release' )
        RegisterPropertyHelper ( @ TFORMACTIVE_R , nil , 'Active' )

        {$IFNDEF PS_MINIVCL}
        {$IFNDEF FPC}
        {$IFNDEF CLX}
        RegisterMethod ( @ TFORM . ARRANGEICONS , 'ArrangeIcons' )
        RegisterMethod ( @ TFORM . GETFORMIMAGE , 'GetFormImage' )
        RegisterMethod ( @ TFORM . PRINT , 'Print' )
        RegisterMethod ( @ TFORM . SENDCANCELMODE , 'SendCancelMode' )
        RegisterPropertyHelper ( @ TFORMACTIVEOLECONTROL_R , @ TFORMACTIVEOLECONTROL_W , 'ActiveOleControl' )
        RegisterPropertyHelper ( @ TFORMCLIENTHANDLE_R , nil , 'ClientHandle' )
        RegisterPropertyHelper ( @ TFORMTILEMODE_R , @ TFORMTILEMODE_W , 'TileMode' )
        {$ENDIF}
        {CLX}
        RegisterMethod ( @ TFORM . CASCADE , 'Cascade' )
        RegisterMethod ( @ TFORM . NEXT , 'Next' )
        RegisterMethod ( @ TFORM . PREVIOUS , 'Previous' )
        RegisterMethod ( @ TFORM . TILE , 'Tile' )
        RegisterPropertyHelper ( @ TFORMACTIVEMDICHILD_R , nil , 'ActiveMDIChild' )
        RegisterPropertyHelper ( @ TFORMDROPTARGET_R , @ TFORMDROPTARGET_W , 'DropTarget' )
        RegisterPropertyHelper ( @ TFORMMDICHILDCOUNT_R , nil , 'MDIChildCount' )
        RegisterPropertyHelper ( @ TFORMMDICHILDREN_R , nil , 'MDIChildren' )
        {$ENDIF}
        {FPC}
        RegisterMethod ( @ TFORM . CLOSEQUERY , 'CloseQuery' )
        RegisterMethod ( @ TFORM . DEFOCUSCONTROL , 'DefocusControl' )
        RegisterMethod ( @ TFORM . FOCUSCONTROL , 'FocusControl' )
        RegisterMethod ( @ TFORM . SETFOCUSEDCONTROL , 'SetFocusedControl' )
        RegisterPropertyHelper ( @ TFORMCANVAS_R , nil , 'Canvas' )
        RegisterPropertyHelper ( @ TFORMMODALRESULT_R , @ TFORMMODALRESULT_W , 'ModalResult' )
        {$ENDIF}
        {PS_MINIVCL}

{$IFNDEF FPC}
procedure TAPPLICATIONACTIVE_R ( Self : TAPPLICATION ; var T : BOOLEAN ):
    T := Self . ACTIVE
{$IFNDEF CLX}
procedure TAPPLICATIONDIALOGHANDLE_R ( Self : TAPPLICATION ; var T : Longint ):
    T := Self . DIALOGHANDLE
procedure TAPPLICATIONDIALOGHANDLE_W ( Self : TAPPLICATION ; T : Longint ):
    Self . DIALOGHANDLE := T
procedure TAPPLICATIONHANDLE_R ( Self : TAPPLICATION ; var T : Longint ):
    T := Self . HANDLE
procedure TAPPLICATIONHANDLE_W ( Self : TAPPLICATION ; T : Longint ):
    Self . HANDLE := T
procedure TAPPLICATIONUPDATEFORMATSETTINGS_R ( Self : TAPPLICATION ; var T : BOOLEAN ):
    T := Self . UPDATEFORMATSETTINGS
procedure TAPPLICATIONUPDATEFORMATSETTINGS_W ( Self : TAPPLICATION ; T : BOOLEAN ):
    Self . UPDATEFORMATSETTINGS := T
{$ENDIF}
{$ENDIF}
{FPC}

procedure TAPPLICATIONEXENAME_R ( Self : TAPPLICATION ; var T : STRING ):
    T := Self . EXENAME
procedure TAPPLICATIONHELPFILE_R ( Self : TAPPLICATION ; var T : STRING ):
    T := Self . HELPFILE
procedure TAPPLICATIONHELPFILE_W ( Self : TAPPLICATION ; T : STRING ):
    Self . HELPFILE := T
procedure TAPPLICATIONHINT_R ( Self : TAPPLICATION ; var T : STRING ):
    T := Self . HINT
procedure TAPPLICATIONHINT_W ( Self : TAPPLICATION ; T : STRING ):
    Self . HINT := T
procedure TAPPLICATIONHINTCOLOR_R ( Self : TAPPLICATION ; var T : TCOLOR ):
    T := Self . HINTCOLOR
procedure TAPPLICATIONHINTCOLOR_W ( Self : TAPPLICATION ; T : TCOLOR ):
    Self . HINTCOLOR := T
procedure TAPPLICATIONHINTPAUSE_R ( Self : TAPPLICATION ; var T : INTEGER ):
    T := Self . HINTPAUSE
procedure TAPPLICATIONHINTPAUSE_W ( Self : TAPPLICATION ; T : INTEGER ):
    Self . HINTPAUSE := T
procedure TAPPLICATIONHINTSHORTPAUSE_R ( Self : TAPPLICATION ; var T : INTEGER ):
    T := Self . HINTSHORTPAUSE
procedure TAPPLICATIONHINTSHORTPAUSE_W ( Self : TAPPLICATION ; T : INTEGER ):
    Self . HINTSHORTPAUSE := T
procedure TAPPLICATIONHINTHIDEPAUSE_R ( Self : TAPPLICATION ; var T : INTEGER ):
    T := Self . HINTHIDEPAUSE
procedure TAPPLICATIONHINTHIDEPAUSE_W ( Self : TAPPLICATION ; T : INTEGER ):
    Self . HINTHIDEPAUSE := T
procedure TAPPLICATIONMAINFORM_R ( Self : TAPPLICATION ; var T : {$IFDEF DELPHI3UP} TCustomForm {$ELSE} TFORM {$ENDIF} ):
    T := Self . MAINFORM
procedure TAPPLICATIONSHOWHINT_R ( Self : TAPPLICATION ; var T : BOOLEAN ):
    T := Self . SHOWHINT
procedure TAPPLICATIONSHOWHINT_W ( Self : TAPPLICATION ; T : BOOLEAN ):
    Self . SHOWHINT := T
procedure TAPPLICATIONSHOWMAINFORM_R ( Self : TAPPLICATION ; var T : BOOLEAN ):
    T := Self . SHOWMAINFORM
procedure TAPPLICATIONSHOWMAINFORM_W ( Self : TAPPLICATION ; T : BOOLEAN ):
    Self . SHOWMAINFORM := T
procedure TAPPLICATIONTERMINATED_R ( Self : TAPPLICATION ; var T : BOOLEAN ):
    T := Self . TERMINATED
procedure TAPPLICATIONTITLE_R ( Self : TAPPLICATION ; var T : STRING ):
    T := Self . TITLE
procedure TAPPLICATIONTITLE_W ( Self : TAPPLICATION ; T : STRING ):
    Self . TITLE := T

{$IFNDEF FPC}
procedure TAPPLICATIONONACTIVATE_R ( Self : TAPPLICATION ; var T : TNOTIFYEVENT ):
    T := Self . ONACTIVATE
procedure TAPPLICATIONONACTIVATE_W ( Self : TAPPLICATION ; T : TNOTIFYEVENT ):
    Self . ONACTIVATE := T
procedure TAPPLICATIONONDEACTIVATE_R ( Self : TAPPLICATION ; var T : TNOTIFYEVENT ):
    T := Self . ONDEACTIVATE
procedure TAPPLICATIONONDEACTIVATE_W ( Self : TAPPLICATION ; T : TNOTIFYEVENT ):
    Self . ONDEACTIVATE := T
{$ENDIF}

procedure TAPPLICATIONONIDLE_R ( Self : TAPPLICATION ; var T : TIDLEEVENT ):
    T := Self . ONIDLE
procedure TAPPLICATIONONIDLE_W ( Self : TAPPLICATION ; T : TIDLEEVENT ):
    Self . ONIDLE := T
procedure TAPPLICATIONONHELP_R ( Self : TAPPLICATION ; var T : THELPEVENT ):
    T := Self . ONHELP
procedure TAPPLICATIONONHELP_W ( Self : TAPPLICATION ; T : THELPEVENT ):
    Self . ONHELP := T
procedure TAPPLICATIONONHINT_R ( Self : TAPPLICATION ; var T : TNOTIFYEVENT ):
    T := Self . ONHINT
procedure TAPPLICATIONONHINT_W ( Self : TAPPLICATION ; T : TNOTIFYEVENT ):
    Self . ONHINT := T

{$IFNDEF FPC}
procedure TAPPLICATIONONMINIMIZE_R ( Self : TAPPLICATION ; var T : TNOTIFYEVENT ):
    T := Self . ONMINIMIZE
procedure TAPPLICATIONONMINIMIZE_W ( Self : TAPPLICATION ; T : TNOTIFYEVENT ):
    Self . ONMINIMIZE := T

procedure TAPPLICATIONONRESTORE_R ( Self : TAPPLICATION ; var T : TNOTIFYEVENT ):
    T := Self . ONRESTORE
procedure TAPPLICATIONONRESTORE_W ( Self : TAPPLICATION ; T : TNOTIFYEVENT ):
    Self . ONRESTORE := T
{$ENDIF}

procedure RIRegisterTAPPLICATION ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TAPPLICATION ) do:
        {$IFNDEF FPC}
        RegisterMethod ( @ TAPPLICATION . MINIMIZE , 'Minimize' )
        RegisterMethod ( @ TAPPLICATION . RESTORE , 'Restore' )
        RegisterPropertyHelper ( @ TAPPLICATIONACTIVE_R , nil , 'Active' )
        RegisterPropertyHelper ( @ TAPPLICATIONONACTIVATE_R , @ TAPPLICATIONONACTIVATE_W , 'OnActivate' )
        RegisterPropertyHelper ( @ TAPPLICATIONONDEACTIVATE_R , @ TAPPLICATIONONDEACTIVATE_W , 'OnDeactivate' )
        RegisterPropertyHelper ( @ TAPPLICATIONONMINIMIZE_R , @ TAPPLICATIONONMINIMIZE_W , 'OnMinimize' )
        RegisterPropertyHelper ( @ TAPPLICATIONONRESTORE_R , @ TAPPLICATIONONRESTORE_W , 'OnRestore' )
        RegisterPropertyHelper ( @ TAPPLICATIONDIALOGHANDLE_R , @ TAPPLICATIONDIALOGHANDLE_W , 'DialogHandle' )
        RegisterMethod ( @ TAPPLICATION . CREATEHANDLE , 'CreateHandle' )
        RegisterMethod ( @ TAPPLICATION . NORMALIZETOPMOSTS , 'NormalizeTopMosts' )
        RegisterMethod ( @ TAPPLICATION . RESTORETOPMOSTS , 'RestoreTopMosts' )
        {$IFNDEF CLX}
        RegisterPropertyHelper ( @ TAPPLICATIONHANDLE_R , @ TAPPLICATIONHANDLE_W , 'Handle' )
        RegisterPropertyHelper ( @ TAPPLICATIONUPDATEFORMATSETTINGS_R , @ TAPPLICATIONUPDATEFORMATSETTINGS_W , 'UpdateFormatSettings' )
        {$ENDIF}
        {$ENDIF}
        RegisterMethod ( @ TAPPLICATION . BRINGTOFRONT , 'BringToFront' )
        RegisterMethod ( @ TAPPLICATION . MESSAGEBOX , 'MessageBox' )
        RegisterMethod ( @ TAPPLICATION . PROCESSMESSAGES , 'ProcessMessages' )
        RegisterMethod ( @ TAPPLICATION . TERMINATE , 'Terminate' )
        RegisterPropertyHelper ( @ TAPPLICATIONEXENAME_R , nil , 'ExeName' )
        RegisterPropertyHelper ( @ TAPPLICATIONHINT_R , @ TAPPLICATIONHINT_W , 'Hint' )
        RegisterPropertyHelper ( @ TAPPLICATIONMAINFORM_R , nil , 'MainForm' )
        RegisterPropertyHelper ( @ TAPPLICATIONSHOWHINT_R , @ TAPPLICATIONSHOWHINT_W , 'ShowHint' )
        RegisterPropertyHelper ( @ TAPPLICATIONSHOWMAINFORM_R , @ TAPPLICATIONSHOWMAINFORM_W , 'ShowMainForm' )
        RegisterPropertyHelper ( @ TAPPLICATIONTERMINATED_R , nil , 'Terminated' )
        RegisterPropertyHelper ( @ TAPPLICATIONTITLE_R , @ TAPPLICATIONTITLE_W , 'Title' )
        RegisterPropertyHelper ( @ TAPPLICATIONONIDLE_R , @ TAPPLICATIONONIDLE_W , 'OnIdle' )
        RegisterPropertyHelper ( @ TAPPLICATIONONHINT_R , @ TAPPLICATIONONHINT_W , 'OnHint' )
        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TAPPLICATION . CONTROLDESTROYED , 'ControlDestroyed' )
        RegisterMethod ( @ TAPPLICATION . CANCELHINT , 'CancelHint' )
        {$IFNDEF CLX}
        {$IFNDEF FPC}
        RegisterMethod ( @ TAPPLICATION . HELPCOMMAND , 'HelpCommand' )
        {$ENDIF}
        RegisterMethod ( @ TAPPLICATION . HELPCONTEXT , 'HelpContext' )
        {$IFNDEF FPC}
        RegisterMethod ( @ TAPPLICATION . HELPJUMP , 'HelpJump' )
        {$ENDIF}
        {$ENDIF}
        //    RegisterMethod(@TAPPLICATION.HANDLEEXCEPTION, 'HandleException');
        //    RegisterMethod(@TAPPLICATION.HOOKMAINWINDOW, 'HookMainWindow');
        //    RegisterMethod(@TAPPLICATION.UNHOOKMAINWINDOW, 'UnhookMainWindow');

        RegisterMethod ( @ TAPPLICATION . HANDLEMESSAGE , 'HandleMessage' )
        RegisterMethod ( @ TAPPLICATION . HIDEHINT , 'HideHint' )
        RegisterMethod ( @ TAPPLICATION . HINTMOUSEMESSAGE , 'HintMouseMessage' )
        RegisterMethod ( @ TAPPLICATION . INITIALIZE , 'Initialize' )
        RegisterMethod ( @ TAPPLICATION . RUN , 'Run' )
        //    RegisterMethod(@TAPPLICATION.SHOWEXCEPTION, 'ShowException');
        RegisterPropertyHelper ( @ TAPPLICATIONHELPFILE_R , @ TAPPLICATIONHELPFILE_W , 'HelpFile' )
        RegisterPropertyHelper ( @ TAPPLICATIONHINTCOLOR_R , @ TAPPLICATIONHINTCOLOR_W , 'HintColor' )
        RegisterPropertyHelper ( @ TAPPLICATIONHINTPAUSE_R , @ TAPPLICATIONHINTPAUSE_W , 'HintPause' )
        RegisterPropertyHelper ( @ TAPPLICATIONHINTSHORTPAUSE_R , @ TAPPLICATIONHINTSHORTPAUSE_W , 'HintShortPause' )
        RegisterPropertyHelper ( @ TAPPLICATIONHINTHIDEPAUSE_R , @ TAPPLICATIONHINTHIDEPAUSE_W , 'HintHidePause' )
        RegisterPropertyHelper ( @ TAPPLICATIONONHELP_R , @ TAPPLICATIONONHELP_W , 'OnHelp' )
        {$ENDIF}

procedure RIRegister_Forms ( Cl : TPSRuntimeClassImporter ):
    {$IFNDEF PS_MINIVCL}
    RIRegisterTCONTROLSCROLLBAR ( cl )
    RIRegisterTSCROLLBOX ( cl )
    {$ENDIF}
    {$IFNDEF FPC}
    RIRegisterTScrollingWinControl ( cl )
    {$ENDIF}
    RIRegisterTForm ( Cl )
    {$IFNDEF PS_MINIVCL}
    RIRegisterTApplication ( Cl )
    {$ENDIF}

// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)
// FPC changes by Boguslaw brandys (brandys at o2 _dot_ pl)

end.
