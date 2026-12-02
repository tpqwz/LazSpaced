Unit uPSR_menus
{$I PascalScript.inc}
interface
Uses uPSRuntime

procedure RIRegister_Menus_Routines ( S : TPSExec )
{$IFNDEF FPC}
procedure RIRegisterTMENUITEMSTACK ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTPOPUPLIST ( Cl : TPSRuntimeClassImporter )
{$ENDIF}
procedure RIRegisterTPOPUPMENU ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTMAINMENU ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTMENU ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTMENUITEM ( Cl : TPSRuntimeClassImporter )
procedure RIRegister_Menus ( CL : TPSRuntimeClassImporter )

implementation
{$IFDEF LINUX}
{$IFNDEF FPC}
Uses Libc , SysUtils , Classes , QControls , QMenus , QGraphics
{$ELSE}
Uses SysUtils , Classes , Controls , Menus , Graphics , LCLType , ImgList
{$ENDIF}
{$ELSE}
Uses {$IFNDEF FPC} WINDOWS , {$ELSE} LCLType , {$ENDIF} SYSUTILS , CLASSES , CONTNRS , MESSAGES , GRAPHICS , IMGLIST , ACTNLIST , Menus
{$ENDIF}

{$IFNDEF FPC}
procedure TPOPUPLISTWINDOW_R ( Self : TPOPUPLIST ; var T : HWND ):
    T := Self . WINDOW
{$ENDIF}

procedure TPOPUPMENUONPOPUP_W ( Self : TPOPUPMENU ; const T : TNOTIFYEVENT ):
    Self . ONPOPUP := T

procedure TPOPUPMENUONPOPUP_R ( Self : TPOPUPMENU ; var T : TNOTIFYEVENT ):
    T := Self . ONPOPUP

{$IFNDEF FPC}
procedure TPOPUPMENUTRACKBUTTON_W ( Self : TPOPUPMENU ; const T : TTRACKBUTTON ):
    Self . TRACKBUTTON := T

procedure TPOPUPMENUTRACKBUTTON_R ( Self : TPOPUPMENU ; var T : TTRACKBUTTON ):
    T := Self . TRACKBUTTON

procedure TPOPUPMENUMENUANIMATION_W ( Self : TPOPUPMENU ; const T : TMENUANIMATION ):
    Self . MENUANIMATION := T

procedure TPOPUPMENUMENUANIMATION_R ( Self : TPOPUPMENU ; var T : TMENUANIMATION ):
    T := Self . MENUANIMATION

procedure TPOPUPMENUHELPCONTEXT_W ( Self : TPOPUPMENU ; const T : THELPCONTEXT ):
    Self . HELPCONTEXT := T

procedure TPOPUPMENUHELPCONTEXT_R ( Self : TPOPUPMENU ; var T : THELPCONTEXT ):
    T := Self . HELPCONTEXT
{$ENDIF}

procedure TPOPUPMENUAUTOPOPUP_W ( Self : TPOPUPMENU ; const T : BOOLEAN ):
    Self . AUTOPOPUP := T

procedure TPOPUPMENUAUTOPOPUP_R ( Self : TPOPUPMENU ; var T : BOOLEAN ):
    T := Self . AUTOPOPUP

{$IFNDEF FPC}
procedure TPOPUPMENUALIGNMENT_W ( Self : TPOPUPMENU ; const T : TPOPUPALIGNMENT ):
    Self . ALIGNMENT := T

procedure TPOPUPMENUALIGNMENT_R ( Self : TPOPUPMENU ; var T : TPOPUPALIGNMENT ):
    T := Self . ALIGNMENT
{$ENDIF}

procedure TPOPUPMENUPOPUPCOMPONENT_W ( Self : TPOPUPMENU ; const T : TCOMPONENT ):
    Self . POPUPCOMPONENT := T

procedure TPOPUPMENUPOPUPCOMPONENT_R ( Self : TPOPUPMENU ; var T : TCOMPONENT ):
    T := Self . POPUPCOMPONENT

{$IFNDEF FPC}
procedure TMAINMENUAUTOMERGE_W ( Self : TMAINMENU ; const T : BOOLEAN ):
    Self . AUTOMERGE := T

procedure TMAINMENUAUTOMERGE_R ( Self : TMAINMENU ; var T : BOOLEAN ):
    T := Self . AUTOMERGE
{$ENDIF}

procedure TMENUITEMS_R ( Self : TMENU ; var T : TMENUITEM ):
    T := Self . ITEMS

{$IFNDEF FPC}
procedure TMENUWINDOWHANDLE_W ( Self : TMENU ; const T : HWND ):
    Self . WINDOWHANDLE := T

procedure TMENUWINDOWHANDLE_R ( Self : TMENU ; var T : HWND ):
    T := Self . WINDOWHANDLE

procedure TMENUPARENTBIDIMODE_W ( Self : TMENU ; const T : BOOLEAN ):
    Self . PARENTBIDIMODE := T

procedure TMENUPARENTBIDIMODE_R ( Self : TMENU ; var T : BOOLEAN ):
    T := Self . PARENTBIDIMODE

procedure TMENUOWNERDRAW_W ( Self : TMENU ; const T : BOOLEAN ):
    Self . OWNERDRAW := T

procedure TMENUOWNERDRAW_R ( Self : TMENU ; var T : BOOLEAN ):
    T := Self . OWNERDRAW

procedure TMENUBIDIMODE_W ( Self : TMENU ; const T : TBIDIMODE ):
    Self . BIDIMODE := T

procedure TMENUBIDIMODE_R ( Self : TMENU ; var T : TBIDIMODE ):
    T := Self . BIDIMODE

procedure TMENUAUTOLINEREDUCTION_W ( Self : TMENU ; const T : TMENUAUTOFLAG ):
    Self . AUTOLINEREDUCTION := T

procedure TMENUAUTOLINEREDUCTION_R ( Self : TMENU ; var T : TMENUAUTOFLAG ):
    T := Self . AUTOLINEREDUCTION

procedure TMENUAUTOHOTKEYS_W ( Self : TMENU ; const T : TMENUAUTOFLAG ):
    Self . AUTOHOTKEYS := T

procedure TMENUAUTOHOTKEYS_R ( Self : TMENU ; var T : TMENUAUTOFLAG ):
    T := Self . AUTOHOTKEYS

{$ENDIF}

procedure TMENUHANDLE_R ( Self : TMENU ; var T : HMENU ):
    T := Self . HANDLE

procedure TMENUIMAGES_W ( Self : TMENU ; const T : TCUSTOMIMAGELIST ):
    Self . IMAGES := T

procedure TMENUIMAGES_R ( Self : TMENU ; var T : TCUSTOMIMAGELIST ):
    T := Self . IMAGES

{$IFNDEF FPC}
procedure TMENUITEMONMEASUREITEM_W ( Self : TMENUITEM ; const T : TMENUMEASUREITEMEVENT ):
    Self . ONMEASUREITEM := T

procedure TMENUITEMONMEASUREITEM_R ( Self : TMENUITEM ; var T : TMENUMEASUREITEMEVENT ):
    T := Self . ONMEASUREITEM

procedure TMENUITEMONADVANCEDDRAWITEM_W ( Self : TMENUITEM ; const T : TADVANCEDMENUDRAWITEMEVENT ):
    Self . ONADVANCEDDRAWITEM := T

procedure TMENUITEMONADVANCEDDRAWITEM_R ( Self : TMENUITEM ; var T : TADVANCEDMENUDRAWITEMEVENT ):
    T := Self . ONADVANCEDDRAWITEM

procedure TMENUITEMONDRAWITEM_W ( Self : TMENUITEM ; const T : TMENUDRAWITEMEVENT ):
    Self . ONDRAWITEM := T

procedure TMENUITEMONDRAWITEM_R ( Self : TMENUITEM ; var T : TMENUDRAWITEMEVENT ):
    T := Self . ONDRAWITEM
{$ENDIF}

procedure TMENUITEMONCLICK_W ( Self : TMENUITEM ; const T : TNOTIFYEVENT ):
    Self . ONCLICK := T

procedure TMENUITEMONCLICK_R ( Self : TMENUITEM ; var T : TNOTIFYEVENT ):
    T := Self . ONCLICK

procedure TMENUITEMVISIBLE_W ( Self : TMENUITEM ; const T : BOOLEAN ):
    Self . VISIBLE := T

procedure TMENUITEMVISIBLE_R ( Self : TMENUITEM ; var T : BOOLEAN ):
    T := Self . VISIBLE

procedure TMENUITEMSHORTCUT_W ( Self : TMENUITEM ; const T : TSHORTCUT ):
    Self . SHORTCUT := T

procedure TMENUITEMSHORTCUT_R ( Self : TMENUITEM ; var T : TSHORTCUT ):
    T := Self . SHORTCUT

procedure TMENUITEMRADIOITEM_W ( Self : TMENUITEM ; const T : BOOLEAN ):
    Self . RADIOITEM := T

procedure TMENUITEMRADIOITEM_R ( Self : TMENUITEM ; var T : BOOLEAN ):
    T := Self . RADIOITEM

procedure TMENUITEMIMAGEINDEX_W ( Self : TMENUITEM ; const T : TIMAGEINDEX ):
    Self . IMAGEINDEX := T

procedure TMENUITEMIMAGEINDEX_R ( Self : TMENUITEM ; var T : TIMAGEINDEX ):
    T := Self . IMAGEINDEX

procedure TMENUITEMHINT_W ( Self : TMENUITEM ; const T : STRING ):
    Self . HINT := T

procedure TMENUITEMHINT_R ( Self : TMENUITEM ; var T : STRING ):
    T := Self . HINT

procedure TMENUITEMHELPCONTEXT_W ( Self : TMENUITEM ; const T : THELPCONTEXT ):
    Self . HELPCONTEXT := T

procedure TMENUITEMHELPCONTEXT_R ( Self : TMENUITEM ; var T : THELPCONTEXT ):
    T := Self . HELPCONTEXT

procedure TMENUITEMGROUPINDEX_W ( Self : TMENUITEM ; const T : BYTE ):
    Self . GROUPINDEX := T

procedure TMENUITEMGROUPINDEX_R ( Self : TMENUITEM ; var T : BYTE ):
    T := Self . GROUPINDEX

procedure TMENUITEMENABLED_W ( Self : TMENUITEM ; const T : BOOLEAN ):
    Self . ENABLED := T

procedure TMENUITEMENABLED_R ( Self : TMENUITEM ; var T : BOOLEAN ):
    T := Self . ENABLED

procedure TMENUITEMDEFAULT_W ( Self : TMENUITEM ; const T : BOOLEAN ):
    Self . DEFAULT := T

procedure TMENUITEMDEFAULT_R ( Self : TMENUITEM ; var T : BOOLEAN ):
    T := Self . DEFAULT

procedure TMENUITEMSUBMENUIMAGES_W ( Self : TMENUITEM ; const T : TCUSTOMIMAGELIST ):
    Self . SUBMENUIMAGES := T

procedure TMENUITEMSUBMENUIMAGES_R ( Self : TMENUITEM ; var T : TCUSTOMIMAGELIST ):
    T := Self . SUBMENUIMAGES

procedure TMENUITEMCHECKED_W ( Self : TMENUITEM ; const T : BOOLEAN ):
    Self . CHECKED := T

procedure TMENUITEMCHECKED_R ( Self : TMENUITEM ; var T : BOOLEAN ):
    T := Self . CHECKED

procedure TMENUITEMCAPTION_W ( Self : TMENUITEM ; const T : STRING ):
    Self . CAPTION := T

procedure TMENUITEMCAPTION_R ( Self : TMENUITEM ; var T : STRING ):
    T := Self . CAPTION

procedure TMENUITEMBITMAP_W ( Self : TMENUITEM ; const T : TBITMAP ):
    Self . BITMAP := T

procedure TMENUITEMBITMAP_R ( Self : TMENUITEM ; var T : TBITMAP ):
    T := Self . BITMAP

{$IFNDEF FPC}
procedure TMENUITEMAUTOLINEREDUCTION_W ( Self : TMENUITEM ; const T : TMENUITEMAUTOFLAG ):
    Self . AUTOLINEREDUCTION := T

procedure TMENUITEMAUTOLINEREDUCTION_R ( Self : TMENUITEM ; var T : TMENUITEMAUTOFLAG ):
    T := Self . AUTOLINEREDUCTION

procedure TMENUITEMAUTOHOTKEYS_W ( Self : TMENUITEM ; const T : TMENUITEMAUTOFLAG ):
    Self . AUTOHOTKEYS := T

procedure TMENUITEMAUTOHOTKEYS_R ( Self : TMENUITEM ; var T : TMENUITEMAUTOFLAG ):
    T := Self . AUTOHOTKEYS
{$ENDIF}

procedure TMENUITEMACTION_W ( Self : TMENUITEM ; const T : TBASICACTION ):
    Self . ACTION := T

procedure TMENUITEMACTION_R ( Self : TMENUITEM ; var T : TBASICACTION ):
    T := Self . ACTION

procedure TMENUITEMPARENT_R ( Self : TMENUITEM ; var T : TMENUITEM ):
    T := Self . PARENT

procedure TMENUITEMMENUINDEX_W ( Self : TMENUITEM ; const T : INTEGER ):
    Self . MENUINDEX := T

procedure TMENUITEMMENUINDEX_R ( Self : TMENUITEM ; var T : INTEGER ):
    T := Self . MENUINDEX

procedure TMENUITEMITEMS_R ( Self : TMENUITEM ; var T : TMENUITEM ; const t1 : INTEGER ):
    T := Self . ITEMS [ t1 ]

procedure TMENUITEMCOUNT_R ( Self : TMENUITEM ; var T : INTEGER ):
    T := Self . COUNT

procedure TMENUITEMHANDLE_R ( Self : TMENUITEM ; var T : HMENU ):
    T := Self . HANDLE

procedure TMENUITEMCOMMAND_R ( Self : TMENUITEM ; var T : WORD ):
    T := Self . COMMAND

procedure RIRegister_Menus_Routines ( S : TPSExec ):
    S . RegisterDelphiFunction ( @ SHORTCUT , 'ShortCut' , cdRegister )
    S . RegisterDelphiFunction ( @ SHORTCUTTOKEY , 'ShortCutToKey' , cdRegister )
    {$IFNDEF FPC}
    S . RegisterDelphiFunction ( @ SHORTCUTTOTEXT , 'ShortCutToText' , cdRegister ) ; S . RegisterDelphiFunction ( @ TEXTTOSHORTCUT , 'TextToShortCut' , cdRegister ) ; S . RegisterDelphiFunction ( @ NEWMENU , 'NewMenu' , cdRegister ) ; S . RegisterDelphiFunction ( @ NEWPOPUPMENU , 'NewPopupMenu' , cdRegister ) ; S . RegisterDelphiFunction ( @ NEWSUBMENU , 'NewSubMenu' , cdRegister ) ; S . RegisterDelphiFunction ( @ NEWITEM , 'NewItem' , cdRegister ) ; S . RegisterDelphiFunction ( @ NEWLINE , 'NewLine' , cdRegister ) ; S . RegisterDelphiFunction ( @ DRAWMENUITEM , 'DrawMenuItem' , cdRegister )
    {$ENDIF}

{$IFNDEF FPC}
procedure RIRegisterTMENUITEMSTACK ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TMENUITEMSTACK ) do:
        RegisterMethod ( @ TMENUITEMSTACK . CLEARITEM , 'ClearItem' )

procedure RIRegisterTPOPUPLIST ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPOPUPLIST ) do:
        RegisterPropertyHelper ( @ TPOPUPLISTWINDOW_R , nil , 'Window' )
        RegisterMethod ( @ TPOPUPLIST . ADD , 'Add' )
        RegisterMethod ( @ TPOPUPLIST . REMOVE , 'Remove' )
{$ENDIF}

procedure RIRegisterTPOPUPMENU ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPOPUPMENU ) do:
        RegisterConstructor ( @ TPOPUPMENU . CREATE , 'Create' )
        RegisterVirtualMethod ( @ TPOPUPMENU . POPUP , 'Popup' )
        RegisterPropertyHelper ( @ TPOPUPMENUPOPUPCOMPONENT_R , @ TPOPUPMENUPOPUPCOMPONENT_W , 'PopupComponent' )
        RegisterEventPropertyHelper ( @ TPOPUPMENUONPOPUP_R , @ TPOPUPMENUONPOPUP_W , 'OnPopup' )
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TPOPUPMENUALIGNMENT_R , @ TPOPUPMENUALIGNMENT_W , 'Alignment' )
        RegisterPropertyHelper ( @ TPOPUPMENUAUTOPOPUP_R , @ TPOPUPMENUAUTOPOPUP_W , 'AutoPopup' )
        RegisterPropertyHelper ( @ TPOPUPMENUHELPCONTEXT_R , @ TPOPUPMENUHELPCONTEXT_W , 'HelpContext' )
        RegisterPropertyHelper ( @ TPOPUPMENUMENUANIMATION_R , @ TPOPUPMENUMENUANIMATION_W , 'MenuAnimation' )
        RegisterPropertyHelper ( @ TPOPUPMENUTRACKBUTTON_R , @ TPOPUPMENUTRACKBUTTON_W , 'TrackButton' )
        {$ENDIF}

procedure RIRegisterTMAINMENU ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TMAINMENU ) do:
        {$IFNDEF FPC}
        RegisterMethod ( @ TMAINMENU . MERGE , 'Merge' )
        RegisterMethod ( @ TMAINMENU . UNMERGE , 'Unmerge' )
        RegisterMethod ( @ TMAINMENU . POPULATEOLE2MENU , 'PopulateOle2Menu' )
        RegisterMethod ( @ TMAINMENU . GETOLE2ACCELERATORTABLE , 'GetOle2AcceleratorTable' )
        RegisterMethod ( @ TMAINMENU . SETOLE2MENUHANDLE , 'SetOle2MenuHandle' )
        RegisterPropertyHelper ( @ TMAINMENUAUTOMERGE_R , @ TMAINMENUAUTOMERGE_W , 'AutoMerge' )
        {$ENDIF}

procedure RIRegisterTMENU ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TMENU ) do:
        RegisterConstructor ( @ TMENU . CREATE , 'Create' )
        RegisterMethod ( @ TMENU . DISPATCHCOMMAND , 'DispatchCommand' )
        RegisterMethod ( @ TMENU . FINDITEM , 'FindItem' )
        RegisterPropertyHelper ( @ TMENUIMAGES_R , @ TMENUIMAGES_W , 'Images' )
        RegisterMethod ( @ TMENU . ISRIGHTTOLEFT , 'IsRightToLeft' )
        RegisterPropertyHelper ( @ TMENUHANDLE_R , nil , 'Handle' )
        RegisterPropertyHelper ( @ TMENUITEMS_R , nil , 'Items' )
        {$IFNDEF FPC}
        RegisterMethod ( @ TMENU . DISPATCHPOPUP , 'DispatchPopup' )
        RegisterMethod ( @ TMENU . PARENTBIDIMODECHANGED , 'ParentBiDiModeChanged' )
        RegisterMethod ( @ TMENU . PROCESSMENUCHAR , 'ProcessMenuChar' )
        RegisterPropertyHelper ( @ TMENUAUTOHOTKEYS_R , @ TMENUAUTOHOTKEYS_W , 'AutoHotkeys' )
        RegisterPropertyHelper ( @ TMENUAUTOLINEREDUCTION_R , @ TMENUAUTOLINEREDUCTION_W , 'AutoLineReduction' )
        RegisterPropertyHelper ( @ TMENUBIDIMODE_R , @ TMENUBIDIMODE_W , 'BiDiMode' )
        RegisterMethod ( @ TMENU . GETHELPCONTEXT , 'GetHelpContext' )
        RegisterPropertyHelper ( @ TMENUOWNERDRAW_R , @ TMENUOWNERDRAW_W , 'OwnerDraw' )
        RegisterPropertyHelper ( @ TMENUPARENTBIDIMODE_R , @ TMENUPARENTBIDIMODE_W , 'ParentBiDiMode' )
        RegisterPropertyHelper ( @ TMENUWINDOWHANDLE_R , @ TMENUWINDOWHANDLE_W , 'WindowHandle' )
        {$ENDIF}

procedure RIRegisterTMENUITEM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TMENUITEM ) do:
        RegisterConstructor ( @ TMENUITEM . CREATE , 'Create' )
        RegisterVirtualMethod ( @ TMENUITEM . INITIATEACTION , 'InitiateAction' )
        RegisterMethod ( @ TMENUITEM . INSERT , 'Insert' )
        RegisterMethod ( @ TMENUITEM . DELETE , 'Delete' )
        RegisterMethod ( @ TMENUITEM . CLEAR , 'Clear' )
        RegisterVirtualMethod ( @ TMENUITEM . CLICK , 'Click' )
        {$IFNDEF FPC}
        RegisterMethod ( @ TMENUITEM . FIND , 'Find' )
        RegisterMethod ( @ TMENUITEM . NEWTOPLINE , 'NewTopLine' )
        RegisterMethod ( @ TMENUITEM . NEWBOTTOMLINE , 'NewBottomLine' )
        RegisterMethod ( @ TMENUITEM . INSERTNEWLINEBEFORE , 'InsertNewLineBefore' )
        RegisterMethod ( @ TMENUITEM . INSERTNEWLINEAFTER , 'InsertNewLineAfter' )
        RegisterMethod ( @ TMENUITEM . RETHINKHOTKEYS , 'RethinkHotkeys' )
        RegisterMethod ( @ TMENUITEM . RETHINKLINES , 'RethinkLines' )
        RegisterMethod ( @ TMENUITEM . ISLINE , 'IsLine' )
        {$ENDIF}
        RegisterMethod ( @ TMENUITEM . INDEXOF , 'IndexOf' )
        RegisterMethod ( @ TMENUITEM . GETIMAGELIST , 'GetImageList' )
        RegisterMethod ( @ TMENUITEM . GETPARENTCOMPONENT , 'GetParentComponent' )
        RegisterMethod ( @ TMENUITEM . GETPARENTMENU , 'GetParentMenu' )
        RegisterMethod ( @ TMENUITEM . HASPARENT , 'HasParent' )
        RegisterMethod ( @ TMENUITEM . ADD , 'Add' )
        RegisterMethod ( @ TMENUITEM . REMOVE , 'Remove' )
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TMENUITEMAUTOHOTKEYS_R , @ TMENUITEMAUTOHOTKEYS_W , 'AutoHotkeys' )
        RegisterPropertyHelper ( @ TMENUITEMAUTOLINEREDUCTION_R , @ TMENUITEMAUTOLINEREDUCTION_W , 'AutoLineReduction' )
        RegisterEventPropertyHelper ( @ TMENUITEMONDRAWITEM_R , @ TMENUITEMONDRAWITEM_W , 'OnDrawItem' )
        RegisterEventPropertyHelper ( @ TMENUITEMONADVANCEDDRAWITEM_R , @ TMENUITEMONADVANCEDDRAWITEM_W , 'OnAdvancedDrawItem' )
        RegisterEventPropertyHelper ( @ TMENUITEMONMEASUREITEM_R , @ TMENUITEMONMEASUREITEM_W , 'OnMeasureItem' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TMENUITEMCOMMAND_R , nil , 'Command' )
        RegisterPropertyHelper ( @ TMENUITEMHANDLE_R , nil , 'Handle' )
        RegisterPropertyHelper ( @ TMENUITEMCOUNT_R , nil , 'Count' )
        RegisterPropertyHelper ( @ TMENUITEMITEMS_R , nil , 'Items' )
        RegisterPropertyHelper ( @ TMENUITEMMENUINDEX_R , @ TMENUITEMMENUINDEX_W , 'MenuIndex' )
        RegisterPropertyHelper ( @ TMENUITEMPARENT_R , nil , 'Parent' )
        RegisterPropertyHelper ( @ TMENUITEMACTION_R , @ TMENUITEMACTION_W , 'Action' )
        RegisterPropertyHelper ( @ TMENUITEMBITMAP_R , @ TMENUITEMBITMAP_W , 'Bitmap' )
        RegisterPropertyHelper ( @ TMENUITEMCAPTION_R , @ TMENUITEMCAPTION_W , 'Caption' )
        RegisterPropertyHelper ( @ TMENUITEMCHECKED_R , @ TMENUITEMCHECKED_W , 'Checked' )
        RegisterPropertyHelper ( @ TMENUITEMSUBMENUIMAGES_R , @ TMENUITEMSUBMENUIMAGES_W , 'SubMenuImages' )
        RegisterPropertyHelper ( @ TMENUITEMDEFAULT_R , @ TMENUITEMDEFAULT_W , 'Default' )
        RegisterPropertyHelper ( @ TMENUITEMENABLED_R , @ TMENUITEMENABLED_W , 'Enabled' )
        RegisterPropertyHelper ( @ TMENUITEMGROUPINDEX_R , @ TMENUITEMGROUPINDEX_W , 'GroupIndex' )
        RegisterPropertyHelper ( @ TMENUITEMHELPCONTEXT_R , @ TMENUITEMHELPCONTEXT_W , 'HelpContext' )
        RegisterPropertyHelper ( @ TMENUITEMHINT_R , @ TMENUITEMHINT_W , 'Hint' )
        RegisterPropertyHelper ( @ TMENUITEMIMAGEINDEX_R , @ TMENUITEMIMAGEINDEX_W , 'ImageIndex' )
        RegisterPropertyHelper ( @ TMENUITEMRADIOITEM_R , @ TMENUITEMRADIOITEM_W , 'RadioItem' )
        RegisterPropertyHelper ( @ TMENUITEMSHORTCUT_R , @ TMENUITEMSHORTCUT_W , 'ShortCut' )
        RegisterPropertyHelper ( @ TMENUITEMVISIBLE_R , @ TMENUITEMVISIBLE_W , 'Visible' )
        RegisterEventPropertyHelper ( @ TMENUITEMONCLICK_R , @ TMENUITEMONCLICK_W , 'OnClick' )

procedure RIRegister_Menus ( CL : TPSRuntimeClassImporter ):
    RIRegisterTMENUITEM ( Cl )
    RIRegisterTMENU ( Cl )
    RIRegisterTPOPUPMENU ( Cl )
    RIRegisterTMAINMENU ( Cl )
    {$IFNDEF FPC}
    RIRegisterTPOPUPLIST ( Cl )
    RIRegisterTMENUITEMSTACK ( Cl )
    {$ENDIF}

end.
