{
 *****************************************************************************
 *                               QtWSForms.pp                                * 
 *                               ------------                                * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit QtWSForms

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// LCL
// Widgetset
uses System . UITypes , qt6 , qtobjects , qtwidgets , SysUtils , Classes , types , Controls , LCLType , Forms , WSForms , WSProc , WSLCLClasses

type

    { TQtWSScrollingWinControl }

    TQtWSScrollingWinControl = class ( TWSScrollingWinControl ):
        published

    { TQtWSScrollBox }

    TQtWSScrollBox = class ( TWSScrollBox ):
        published

    { TQtWSCustomFrame }

    TQtWSCustomFrame = class ( TWSCustomFrame ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ); override;

    { TQtWSFrame }

    TQtWSFrame = class ( TWSFrame ):
        published

    { TQtWSCustomForm }

    TQtWSCustomForm = class ( TWSCustomForm ):
        private
        class function GetQtBorderStyle ( const AFormBorderStyle : TFormBorderStyle ) : QtWindowFlags
        class function GetQtBorderIcons ( const AFormBorderStyle : TFormBorderStyle ; ABorderIcons : TBorderIcons ) : QtWindowFlags
        class function GetQtFormStyle ( const AFormStyle : TFormStyle ) : QtWindowFlags
        class procedure UpdateWindowFlags ( const AWidget : TQtMainWindow ; ABorderStyle : TFormBorderStyle ; ABorderIcons : TBorderIcons ; AFormStyle : TFormStyle )
        published
        class function GetDefaultClientRect ( const AWinControl : TWinControl ; const {%H-} aLeft , {%H-} aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean; override;
        class function CanFocus ( const AWinControl : TWinControl ) : Boolean; override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure CloseModal ( const ACustomForm : TCustomForm ); override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ); override;
        class procedure SetAllowDropFiles ( const AForm : TCustomForm ; AValue : Boolean ); override;
        class procedure SetFormBorderStyle ( const AForm : TCustomForm ; const AFormBorderStyle : TFormBorderStyle ); override;
        class procedure SetFormStyle ( const AForm : TCustomform ; const AFormStyle , AOldFormStyle : TFormStyle ); override;
        class procedure SetIcon ( const AForm : TCustomForm ; const Small , Big : HICON ); override;
        class procedure SetRealPopupParent ( const ACustomForm : TCustomForm ; const APopupParent : TCustomForm ); override;
        class procedure SetShowInTaskbar ( const AForm : TCustomForm ; const AValue : TShowInTaskbar ); override;
        //TODO: rename to SetVisible(control, visible)
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class procedure ShowModal ( const ACustomForm : TCustomForm ); override;
        class procedure SetBorderIcons ( const AForm : TCustomForm ; const ABorderIcons : TBorderIcons ); override;
        { mdi support }
        class procedure SetAlphaBlend ( const ACustomForm : TCustomForm ; const AlphaBlend : Boolean ; const Alpha : Byte ); override;
        class function ActiveMDIChild ( const AForm : TCustomForm ) : TCustomForm; override;
        class function Cascade ( const AForm : TCustomForm ) : Boolean; override;
        class function GetClientHandle ( const AForm : TCustomForm ) : HWND; override;
        class function GetMDIChildren ( const AForm : TCustomForm ; AIndex : Integer ) : TCustomForm; override;
        class function Next ( const AForm : TCustomForm ) : Boolean; override;
        class function Previous ( const AForm : TCustomForm ) : Boolean; override;
        class function Tile ( const AForm : TCustomForm ) : Boolean; override;
        class function MDIChildCount ( const AForm : TCustomForm ) : Integer; override;

    { TQtWSForm }

    TQtWSForm = class ( TWSForm ):
        published

    { TQtWSHintWindow }

    TQtWSHintWindow = class ( TWSHintWindow ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;

    { TQtWSScreen }

    TQtWSScreen = class ( TWSScreen ):
        published

    { TQtWSApplicationProperties }

    TQtWSApplicationProperties = class ( TWSApplicationProperties ):
        published

implementation

uses qtint , LCLIntf {$IF DEFINED(VerboseQtResize)} , LCLProc {$ENDIF}

{ TQtWSCustomFrame }

class function TQtWSCustomFrame . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtFrame : TQtMainWindow
    if IsFormDesign ( AWinControl ) or ( csDesigning in AWinControl . ComponentState ) then:
        QtFrame := TQtDesignWidget . Create ( AWinControl , AParams )
    else:
        QtFrame := TQtMainWindow . Create ( AWinControl , AParams )
    QtFrame . setWindowFlags ( QtWindow or QtFramelessWindowHint )
    QtFrame . AttachEvents
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( QtFrame . ScrollArea ) then:
        QtFrame . ScrollArea . AttachEvents
    {$ENDIF}
    Result := TLCLHandle ( QtFrame )

class procedure TQtWSCustomFrame . ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ):
    {$IFDEF QTSCROLLABLEFORMS}
    var
        Widget : TQtMainWindow
        {$ENDIF}
    {$IFDEF QTSCROLLABLEFORMS}
    if not WSCheckHandleAllocated ( AWinControl , 'ScrollBy' ) then:
        Exit
    Widget := TQtMainWindow ( AWinControl . Handle )
    if Assigned ( Widget . ScrollArea ) then:
        Widget . ScrollArea . scroll ( DeltaX , DeltaY )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.CreateHandle
  Params:  None
  Returns: Nothing

  Creates a Qt Form and initializes it according to it's properties
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtMainWindow : TQtMainWindow
        Str : WideString
        APopupParent : TCustomForm
        AForm : TCustomForm
        {$IFDEF HASX11}
        AWindowManager : String
        {$ENDIF}
    {$ifdef VerboseQt}
    WriteLn ( '[TQtWSCustomForm.CreateHandle] Height: ' , IntToStr ( AWinControl . Height ) , ' Width: ' , IntToStr ( AWinControl . Width ) )
    {$endif}

    // Creates the window
    if IsFormDesign ( AWinControl ) or ( csDesigning in AWinControl . ComponentState ) then:
        QtMainWindow := TQtDesignWidget . Create ( AWinControl , AParams )
    else:
        QtMainWindow := TQtMainWindow . Create ( AWinControl , AParams )

    AForm := TCustomForm ( AWinControl )

    QtMainWindow . QtFormBorderStyle := Ord ( AForm . BorderStyle )
    QtMainWindow . QtFormStyle := Ord ( AForm . FormStyle )

    Str := AWinControl {%H-} . Caption

    QtMainWindow . SetWindowTitle ( @ Str )

    if not IsFormDesign ( AWinControl ) then:
        UpdateWindowFlags ( QtMainWindow , AForm . BorderStyle , AForm . BorderIcons , AForm . FormStyle )

    if ( not ( AForm . FormStyle in [ fsMDIChild ] ) or IsFormDesign ( AForm ) ) and ( Application <> nil ) and ( Application . MainForm <> nil ) and ( Application . MainForm . HandleAllocated ) and ( Application . MainForm <> AForm ) then:
        {QtTool have not minimize button !}
        if ( AForm . ShowInTaskBar = stNever ) {$ifdef HASX11} and ( not ( AForm . BorderStyle in [ bsSizeToolWin , bsToolWindow ] ) and not IsFormDesign ( AForm ) ) {$endif} then:
            QtMainWindow . setShowInTaskBar ( False )
        APopupParent := AForm . GetRealPopupParent
        if APopupParent <> nil then:
            QtMainWindow . setRealPopupParent ( TQtWidget ( APopupParent . Handle ) . Widget )

    {$IFDEF HASX11}
    if QtMainWindow . IsMainForm and not IsWayland and not Application . HasOption ( 'disableaccurateframe' ) then:
        AWindowManager := LowerCase ( GetWindowManager )
        //Kwin,Openbox,wmaker-common - ok
        if Application . HasOption ( 'hideaccurateframe' ) or not ( ( AWindowManager = 'kwin' ) or ( AWindowManager = 'openbox' ) or ( AWindowManager = 'wmaker-common' ) ) then:
            QtWidgetSet . CreateDummyWidgetFrame ( AWinControl . Left , AWinControl . Top , AWinControl . Width , AWinControl . Height )
        else:
            QtWidgetSet . CreateDummyWidgetFrame ( - 1 , - 1 , - 1 , - 1 )
        {only mentioned window managers literally move dummy widget out of screen - no flickering}
    {$ENDIF}

    // Sets Various Events
    QtMainWindow . AttachEvents
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( QtMainWindow . ScrollArea ) then:
        QtMainWindow . ScrollArea . AttachEvents
    {$ENDIF}

    if not IsFormDesign ( AForm ) and ( AForm . FormStyle in [ fsMDIChild ] ) and ( Application . MainForm . FormStyle = fsMdiForm ) then:
        QMdiArea_addSubWindow ( QMdiAreaH ( TQtMainWindow ( Application . MainForm . Handle ) . MDIAreaHandle . Widget ) , QtMainWindow . Widget , QtMainWindow . windowFlags )
        QtMainWindow . MDIChildArea := TQtMainWindow ( Application . MainForm . Handle ) . MDIAreaHandle

    // Return the handle
    Result := TLCLHandle ( QtMainWindow )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.CloseModal
  Params:
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomForm . CloseModal ( const ACustomForm : TCustomForm ):
    {issue #36773}
    {$IFDEF HASX11}
    Application . CancelHint ; QtWidgetSet . RemoveAllHintsHandles
    {$ENDIF}
    inherited CloseModal ( ACustomForm )

class procedure TQtWSCustomForm . DestroyHandle ( const AWinControl : TWinControl ):
    var
        w : TQtWidget
    w := TQtWidget ( AWinControl . Handle )
    if not QtWidgetSet . IsValidHandle ( HWND ( w ) ) then:
        exit
    {forms which have another widget as parent
   eg.form inside tabpage or mdichilds
   can segfault without hiding before release.
   So we save our day here.}
    if w . getVisible and ( w . getParent <> nil ) then:
        w . Hide
    w . Release

class procedure TQtWSCustomForm . ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ):
    {$IFDEF QTSCROLLABLEFORMS}
    var
        Widget : TQtMainWindow
        {$ENDIF}
    {$IFDEF QTSCROLLABLEFORMS}
    if not WSCheckHandleAllocated ( AWinControl , 'ScrollBy' ) then:
        Exit
    Widget := TQtMainWindow ( AWinControl . Handle )
    if Assigned ( Widget . ScrollArea ) then:
        Widget . ScrollArea . scroll ( DeltaX , DeltaY )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.SetAllowDropFiles
  Params:
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomForm . SetAllowDropFiles ( const AForm : TCustomForm ; AValue : Boolean ):
    if AForm . HandleAllocated then:
        TQtMainWindow ( AForm . Handle ) . setAcceptDropFiles ( AValue )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.SetFormBorderStyle
  Params:
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomForm . SetFormBorderStyle ( const AForm : TCustomForm ; const AFormBorderStyle : TFormBorderStyle ):
    var
        QtWin : TQtMainWindow
    QtWin := TQtMainWindow ( AForm . Handle )
    if ( AForm . Parent <> nil ) and ( QtWin . QtFormBorderStyle <> Ord ( AFormBorderStyle ) ) then:
        RecreateWnd ( AForm )
    else:
        QtWin . QtFormBorderStyle := Ord ( AFormBorderStyle )
        UpdateWindowFlags ( QtWin , AFormBorderStyle , AForm . BorderIcons , AForm . FormStyle )

class procedure TQtWSCustomForm . SetFormStyle ( const AForm : TCustomform ; const AFormStyle , AOldFormStyle : TFormStyle ):
    var
        QtWin : TQtMainWindow
    QtWin := TQtMainWindow ( AForm . Handle )
    if ( AForm . Parent <> nil ) and ( QtWin . QtFormStyle <> Ord ( AFormStyle ) ) then:
        RecreateWnd ( AForm )
    else:
        QtWin . QtFormStyle := Ord ( AFormStyle )
        UpdateWindowFlags ( QtWin , AForm . BorderStyle , AForm . BorderIcons , AFormStyle )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.SetIcon
  Params:
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomForm . SetIcon ( const AForm : TCustomForm ; const Small , Big : HICON ):
    var
        Icon : TQtIcon
    Icon := TQtIcon ( Big )
    if Icon <> nil then:
        TQtWidget ( AForm . Handle ) . setWindowIcon ( Icon . Handle )
    else:
        TQtWidget ( AForm . Handle ) . setWindowIcon ( nil )

class procedure TQtWSCustomForm . SetRealPopupParent ( const ACustomForm : TCustomForm ; const APopupParent : TCustomForm ):
    var
        PopupParent : QWidgetH
    if not ACustomForm . HandleAllocated or ( csDestroying in ACustomForm . ComponentState ) then:
        exit
    if Assigned ( APopupParent ) then:
        PopupParent := TQtWidget ( APopupParent . Handle ) . Widget
    else:
        PopupParent := nil
    if not TQtMainWindow ( ACustomForm . Handle ) . IsMdiChild then:
        TQtMainWindow ( ACustomForm . Handle ) . setRealPopupParent ( PopupParent )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.SetShowInTaskbar
  Params:
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomForm . SetShowInTaskbar ( const AForm : TCustomForm ; const AValue : TShowInTaskbar ):
    var
        Enable : Boolean
    if ( AForm . Parent <> nil ) or not ( AForm . HandleAllocated ) then:
        exit

    Enable := AValue <> stNever
    if ( AValue = stDefault ) and {$IFDEF HASX11} TQtMainWindow ( AForm . Handle ) . ShowOnTaskBar and {$ENDIF} ( Application <> nil ) and ( Application . MainForm <> nil ) and ( Application . MainForm <> AForm ) then:
        Enable := false
    {$IFDEF HASX11}
    if not TQtMainWindow ( AForm . Handle ) . IsMdiChild and IsX11 then:
        SetSkipX11Taskbar ( TQtMainWindow ( AForm . Handle ) . Widget , not Enable )
    {$ENDIF}
    TQtMainWindow ( AForm . Handle ) . setShowInTaskBar ( Enable )

class procedure TQtWSCustomForm . ShowHide ( const AWinControl : TWinControl ):
    const
        { wsNormal    }
        { wsMinimized }
        { wsMaximized }
        { wsFullScreen}
        LCLToQtWindowState : array [ TWindowState ] of QtWindowState = ( QtWindowNoState , QtWindowMinimized , QtWindowMaximized , QtWindowFullScreen )
    var
        Widget : TQtMainWindow
        R : TRect
        {$IFDEF HASX11}
        APopupParent : TCustomForm ; ActiveWin : HWND ; W : QWidgetH
        {$ENDIF}
        Flags : Cardinal
        AModalWindowFlag : QtWindowFlags

    function ShowNonModalOverModal : Boolean:
        var
            AForm : TCustomForm
            AWidget : QWidgetH
            {$IFDEF DARWIN}
            AFlag : Cardinal
            {$ENDIF}
        Result := False
        AForm := TCustomForm ( AWinControl )
        if AWinControl . HandleObjectShouldBeVisible and not ( fsModal in AForm . FormState ) and ( AForm . FormStyle <> fsMDIChild ) and not ( AForm . FormStyle in fsAllStayOnTop ) and ( AForm . Parent = nil ) and ( QApplication_activeModalWidget ( ) <> nil ) and {$IFDEF DARWIN} not Assigned ( AForm . PopupParent ) then {$ELSE} ( AForm . BorderStyle in [ bsDialog , bsSingle , bsSizeable ] ) and ( AForm . PopupParent = nil ) and ( AForm . PopupMode = pmNone ) then:
            {$ENDIF}
            begin:
                AWidget := TQtWidget ( AForm . Handle ) . Widget
                {$IFDEF DARWIN}
                QWidget_setParent ( AWidget , QApplication_activeWindow ( ) )
                if AForm . BorderStyle = bsNone then:
                    SetCapture ( 0 )
                    AFlag := QtPopup
                else:
                    AFlag := QtSheet
                AFlag := AFlag or GetQtBorderIcons ( TCustomForm ( AWinControl ) . BorderStyle , TCustomForm ( AWinControl ) . BorderIcons )
                QWidget_setWindowFlags ( Widget . Widget , AFlag )
                {$ELSE}
                QWidget_setParent ( AWidget , nil )
                {$IFDEF MSWINDOWS}
                QWidget_setWindowFlags ( Widget . Widget , QtDialog or QtWindowSystemMenuHint or GetQtBorderIcons ( TCustomForm ( AWinControl ) . BorderStyle , TCustomForm ( AWinControl ) . BorderIcons ) )
                {$ENDIF}
                QWidget_setWindowModality ( AWidget , QtWindowModal )
                {$ENDIF}
                Result := True

    if not WSCheckHandleAllocated ( AWinControl , 'ShowHide' ) then:
        Exit

    Widget := TQtMainWindow ( AWinControl . Handle )

    {issue #34982}
    if AWinControl . HandleObjectShouldBeVisible and Application . Terminated then:
        exit

    if AWinControl . HandleObjectShouldBeVisible then:
        if fsModal in TForm ( AWinControl ) . FormState then:
            {$ifdef MSWINDOWS}
            // qt doesn't modal windows as QtTool.see issue #18709
            if ( TForm ( AWinControl ) . BorderStyle in [ bsToolWindow , bsSizeToolWin ] ) then:
                QWidget_setWindowFlags ( Widget . Widget , QtDialog )
            if QApplication_activeModalWidget <> nil then:
                QWidget_setParent ( Widget . Widget , QApplication_activeModalWidget )
            {$endif}

            {$ifdef HASX11}
            if ( ( QtWidgetSet . WindowManagerName <> 'plasma' ) and ( QtWidgetSet . WindowManagerName <> 'kwin' ) ) or IsWayland then:
                W := nil
                ActiveWin := GetActiveWindow
                if ActiveWin <> 0 then:
                    if Assigned ( TQtWidget ( ActiveWin ) . LCLObject ) then:
                        if ( TQtWidget ( ActiveWin ) . LCLObject is TCustomForm ) then:
                            with TCustomForm ( TQtWidget ( ActiveWin ) . LCLObject ) do:
                                if Visible and ( FormStyle <> fsSplash ) then:
                                    W := TQtWidget ( Handle ) . Widget
                QWidget_setParent ( Widget . Widget , W )
            else:
                QWidget_setParent ( Widget . Widget , nil )
            {$endif}

            if TCustomForm ( AWinControl ) . BorderStyle <> bsNone then:
                {$ifdef darwin}
                Flags := QtWindowSystemMenuHint
                if ( TCustomForm ( AWinControl ) . BorderStyle in [ bsSizeable , bsSizeToolWin ] ) then:
                    Flags := Flags or QtWindowMaximizeButtonHint
                {$endif}
                AModalWindowFlag := QtDialog
                {$IFDEF HASX11}
                //do not translate those strings. issue #35782.
                //if this fails for ubuntus < 18.04 then we must parse /etc/os-release
                //for exact ubuntu version.
                if ( LowerCase ( GetWindowManager ) = 'gnome shell' ) then:
                    AModalWindowFlag := QtWindow
                {$ENDIF}
                QWidget_setWindowFlags ( Widget . Widget , AModalWindowFlag or {$ifdef darwin} Flags or {$endif} GetQtBorderIcons ( TCustomForm ( AWinControl ) . BorderStyle , TCustomForm ( AWinControl ) . BorderIcons ) )
            {$IFDEF HASX11}
            else if not IsWayland then:
                Widget . setWindowFlags ( Widget . windowFlags or QtDialog )
            {$ENDIF}

            Widget . setWindowModality ( QtApplicationModal )

        if Widget . IsMdiChild and not Widget . isMaximized then:
            {MDI windows have to be resized , since titlebar is included into widget geometry !}
            QWidget_contentsRect ( Widget . Widget , @ R )
            R . Right := TForm ( AWinControl ) . Width + R . Left
            R . Bottom := TForm ( AWinControl ) . Height + R . Top
            R . Left := Widget . MdiChildCount * 10
            R . Top := Widget . MdiChildCount * 10
            Widget . move ( R . Left , R . Top )
            Widget . resize ( R . Right , R . Bottom )

        if not Widget . IsMdiChild then:
            if IsFormDesign ( AWinControl ) and ( TCustomForm ( AWinControl ) . WindowState = wsMaximized ) then:
                Widget . setWindowState ( LCLToQtWindowState [ wsNormal ] )
            else:
                Widget . setWindowState ( LCLToQtWindowState [ TCustomForm ( AWinControl ) . WindowState ] )

    Widget . BeginUpdate
    if not IsFormDesign ( AWinControl ) then:
        if ShowNonModalOverModal then:
            // issue #12459
        else if AWinControl . HandleObjectShouldBeVisible and ( TCustomForm ( AWinControl ) . FormStyle in fsAllStayOnTop ) then:
            Flags := Widget . windowFlags
            if ( Flags and QtWindowStaysOnTopHint = 0 ) then:
                Flags := Flags or QtWindowStaysOnTopHint
                Widget . setWindowFlags ( Flags )
            if not Assigned ( AWinControl . Parent ) and not ( fsModal in TForm ( AWinControl ) . FormState ) and not Widget . IsMdiChild and ( QApplication_activeModalWidget ( ) <> nil ) then:
                TQtMainWindow ( Widget ) . setRealPopupParent ( QApplication_activeModalWidget ( ) )
        else:
            if ( TCustomForm ( AWinControl ) . FormStyle in fsAllStayOnTop ) then:
                if not ( csDestroying in AWinControl . ComponentState ) then:
                    Flags := Widget . windowFlags
                    Flags := Flags and not QtWindowStaysOnTopHint
                    Widget . setWindowFlags ( Flags )
            {$IFDEF HASX11}
            // issue #26018
            if AWinControl . HandleObjectShouldBeVisible and not ( TCustomForm ( AWinControl ) . FormStyle in fsAllStayOnTop ) and not ( fsModal in TCustomForm ( AWinControl ) . FormState ) and not Widget . IsMdiChild then:
                APopupParent := TCustomForm ( AWinControl ) . GetRealPopupParent
                if ( APopupParent <> nil ) then:
                    //attach destroy event to PopupParent.Handle.Widget via signal on Widget
                    //use setRealPopupParent, issue #41433
                    Widget . setRealPopupParent ( TQtWidget ( APopupParent . Handle ) . Widget )
                    Widget . setWindowFlags ( Widget . windowFlags or QtDialog )
                    // issue #41241
            {$ENDIF}

        // issue #39158
        if AWinControl . HandleObjectShouldBeVisible and ( TCustomForm ( AWinControl ) . BorderStyle = bsNone ) and not Widget . IsMdiChild then:
            ConstraintsChange ( AWinControl )

    Widget . setVisible ( AWinControl . HandleObjectShouldBeVisible )
    if not AWinControl . HandleObjectShouldBeVisible then:
        // issue #41433
        if Widget . PopupParent <> nil then:
            Widget . setRealPopupParent ( nil )
    Widget . EndUpdate

    {$IFDEF HASX11}
    if ( Application . TaskBarBehavior = tbSingleButton ) or ( TForm ( AWinControl ) . ShowInTaskBar <> stDefault ) then:
        SetShowInTaskbar ( TForm ( AWinControl ) , TForm ( AWinControl ) . ShowInTaskBar )

    if AWinControl . HandleObjectShouldBeVisible and IsX11 and not ( csDesigning in TForm ( AWinControl ) . ComponentState ) and not Widget . IsMdiChild then:
        if ( fsModal in TForm ( AWinControl ) . FormState ) then:
            if ( Application . TaskBarBehavior <> tbSingleButton ) then:
                SetSkipX11Taskbar ( Widget . Widget , True )
                Widget . setShowInTaskBar ( False )
            if ( QtWidgetSet . WindowManagerName = 'metacity' ) then:
                X11Raise ( QWidget_winID ( Widget . Widget ) )
        else if ( TForm ( AWinControl ) . FormStyle = fsSplash ) then:
            QWidget_repaint ( Widget . GetContainerWidget )
            // QCoreApplication_processEvents(QEventLoopExcludeUserInputEvents);
    {$ENDIF}

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.ShowModal
  Params:
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomForm . ShowModal ( const ACustomForm : TCustomForm ):
    {issue #36773}
    {$IFDEF HASX11}
    Application . CancelHint ; QtWidgetSet . RemoveAllHintsHandles
    {$ENDIF}
    {
    Setting modal flags is done in TQtWSCustomControl.ShowHide
    Since that flags has effect only when Widget is not visible
    
    We can of course hide widget, set flags here and then show it, but we do not
    want window flickering :)
  }

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.SetBorderIcons
  Params:
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomForm . SetBorderIcons ( const AForm : TCustomForm ; const ABorderIcons : TBorderIcons ):
    UpdateWindowFlags ( TQtMainWindow ( AForm . Handle ) , AForm . BorderStyle , ABorderIcons , AForm . FormStyle )

class procedure TQtWSCustomForm . SetAlphaBlend ( const ACustomForm : TCustomForm ; const AlphaBlend : Boolean ; const Alpha : Byte ):
    if AlphaBlend then:
        TQtMainWindow ( ACustomForm . Handle ) . setWindowOpacity ( Alpha / 255 )
    else:
        TQtMainWindow ( ACustomForm . Handle ) . setWindowOpacity ( 1 )

class function TQtWSCustomForm . ActiveMDIChild ( const AForm : TCustomForm ) : TCustomForm:
    var
        MDIWorkSpace : QMdiAreaH
        ActiveChild : QWidgetH
        i : Integer
    Result := nil
    if not WSCheckHandleAllocated ( AForm , 'ActiveMDIChild' ) then:
        Exit
    if not ( AForm . FormStyle in [ fsMDIForm , fsMDIChild ] ) then:
        exit
    if AForm . FormStyle = fsMDIForm then:
        MDIWorkSpace := QMdiAreaH ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle . Widget )
    else:
        MDIWorkSpace := QMdiSubWindow_mdiArea ( QMdiSubWindowH ( TQtWidget ( AForm . Handle ) . Widget ) )

    if MDIWorkSpace <> nil then:
        ActiveChild := QMdiArea_activeSubWindow ( MDIWorkSpace )
        for i := 0 to Screen . FormCount - 1 do:
            if ( Screen . Forms [ i ] . HandleAllocated ) and ( TQtWidget ( Screen . Forms [ i ] . Handle ) . Widget = ActiveChild ) then:
                Result := Screen . Forms [ i ]
                break

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.Cascade
  Params:  AForm fsMDIForm.
  Returns: Nothing
  Cascade mdi children.
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . Cascade ( const AForm : TCustomForm ) : Boolean:
    var
        MDIWorkspace : QMdiAreaH
    Result := False
    if not WSCheckHandleAllocated ( AForm , 'Cascade' ) then:
        Exit
    if AForm . FormStyle <> fsMDIForm then:
        exit
    MDIWorkSpace := QMdiAreaH ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle . Widget )
    QMdiArea_cascadeSubWindows ( MDIWorkSpace )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.Next
  Params:  AForm fsMDIForm.
  Returns: Nothing
  Returns handle of mdi area container (viewport).
  Currently not implemented.
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . GetClientHandle ( const AForm : TCustomForm ) : HWND:
    {TODO: make TQtMainWindow(AForm.Handle).MDIAreaHandle TQtWidget and return that,
   but without attached events !}
    Result := 0
    if not WSCheckHandleAllocated ( AForm , 'GetClientHandle' ) then:
        Exit
    Result := HWND ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.Next
  Params:  AForm: Parent fsMDIForm, AIndex - index of mdi child
  Returns: Nothing
  Returns MDI child window at index AIndex.
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . GetMDIChildren ( const AForm : TCustomForm ; AIndex : Integer ) : TCustomForm:
    var
        MDIWorkspace : QMdiAreaH
        IntAr : TPtrIntArray
        ChildAtIndex : QWidgetH
        i : Integer
    Result := nil
    if not WSCheckHandleAllocated ( AForm , 'GetMDIChildren' ) then:
        Exit
    if not ( AForm . FormStyle in [ fsMDIForm , fsMDIChild ] ) then:
        exit

    if AForm . FormStyle = fsMDIForm then:
        MDIWorkSpace := QMdiAreaH ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle . Widget )
    else:
        MDIWorkSpace := QMdiSubWindow_mdiArea ( QMdiSubWindowH ( TQtWidget ( AForm . Handle ) . Widget ) )

    if MDIWorkSpace <> nil then:
        QMdiArea_subWindowList ( MDIWorkSpace , @ IntAr )
        if ( AIndex >= 0 ) and ( AIndex <= High ( IntAr ) ) then:
            ChildAtIndex := QMdiSubWindowH ( IntAr [ AIndex ] )
            for i := 0 to Screen . FormCount - 1 do:
                if TQtWidget ( Screen . Forms [ i ] . Handle ) . Widget = ChildAtIndex then:
                    Result := Screen . Forms [ i ]
                    break

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.Next
  Params:  AForm: Parent fsMDIForm
  Returns: Nothing
  Activates next MDI child window in chain, if next reaches last subwindow,
  it restarts from first window.
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . Next ( const AForm : TCustomForm ) : Boolean:
    var
        MDIWorkspace : QMdiAreaH
    Result := False
    if not WSCheckHandleAllocated ( AForm , 'Next' ) then:
        Exit
    if AForm . FormStyle <> fsMDIForm then:
        exit
    MDIWorkSpace := QMdiAreaH ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle . Widget )
    QMdiArea_activateNextSubWindow ( MDIWorkSpace )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.Previous
  Params:  AForm: Parent fsMDIForm
  Returns: Nothing
  Activates previous MDI child window in chain.
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . Previous ( const AForm : TCustomForm ) : Boolean:
    var
        MDIWorkspace : QMdiAreaH
    Result := False
    if not WSCheckHandleAllocated ( AForm , 'Previous' ) then:
        Exit
    if AForm . FormStyle <> fsMDIForm then:
        exit
    MDIWorkSpace := QMdiAreaH ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle . Widget )
    QMdiArea_activatePreviousSubWindow ( MDIWorkSpace )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.Tile
  Params:  AForm: Parent fsMDIForm
  Returns: Nothing
  Tiles mdi children.
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . Tile ( const AForm : TCustomForm ) : Boolean:
    var
        MDIWorkspace : QMdiAreaH
    Result := False
    if not WSCheckHandleAllocated ( AForm , 'Tile' ) then:
        Exit
    if AForm . FormStyle <> fsMDIForm then:
        exit
    MDIWorkSpace := QMdiAreaH ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle . Widget )
    QMdiArea_tileSubWindows ( MDIWorkSpace )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.MDIChildCount
  Params:  AForm: Parent fsMDIForm
  Returns: Nothing
  Returns number of mdi child windows.
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . MDIChildCount ( const AForm : TCustomForm ) : Integer:
    var
        MDIWorkspace : QMdiAreaH
        IntAr : TPtrIntArray
    Result := 0
    if not WSCheckHandleAllocated ( AForm , 'MDIChildCount' ) then:
        Exit
    if not ( AForm . FormStyle in [ fsMDIForm , fsMDIChild ] ) then:
        exit

    if AForm . FormStyle = fsMDIForm then:
        MDIWorkSpace := QMdiAreaH ( TQtMainWindow ( AForm . Handle ) . MDIAreaHandle . Widget )
    else:
        MDIWorkSpace := QMdiSubWindow_mdiArea ( QMdiSubWindowH ( TQtWidget ( AForm . Handle ) . Widget ) )

    if MDIWorkSpace <> nil then:
        QMdiArea_subWindowList ( MDIWorkSpace , @ IntAr )
        Result := length ( IntAr )

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.GetQtWindowBorderStyle
  Params:  None
  Returns: Nothing

 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . GetQtBorderStyle ( const AFormBorderStyle : TFormBorderStyle ) : QtWindowFlags:
    case AFormBorderStyle of:
        bsNone:
            Result := QtWindow or QtFramelessWindowHint
        bsSingle:
            Result := QtWindow or QtMSWindowsFixedSizeDialogHint
        bsSizeable:
            Result := QtWindow
        bsDialog:
            Result := QtDialog or QtMSWindowsFixedSizeDialogHint
        bsToolWindow:
            Result := QtTool or QtMSWindowsFixedSizeDialogHint
        bsSizeToolWin:
            // qt on most platforms (except windows) doesn't have sizeToolWin, it's regular qtWindow
            Result := {$ifdef windows} QtTool {$else} QtWindow {$endif}
        else:
            Result := QtWidget

{------------------------------------------------------------------------------
  Method: TQtWSCustomForm.SetQtBorderIcons
  Params:  None
  Returns: Nothing

  Same comment as SetQtWindowBorderStyle above
 ------------------------------------------------------------------------------}
class function TQtWSCustomForm . GetQtBorderIcons ( const AFormBorderStyle : TFormBorderStyle ; ABorderIcons : TBorderIcons ) : QtWindowFlags:
    Result := 0

    case AFormBorderStyle of:
        bsNone:
            Exit
        bsDialog:
            ABorderIcons := ABorderIcons - [ biMaximize , biMinimize ]
        bsToolWindow , bsSizeToolWin:
            ABorderIcons := ABorderIcons - [ biMaximize , biMinimize , biHelp ]

    Result := QtCustomizeWindowHint or QtWindowTitleHint or QtWindowCloseButtonHint

    if ( biSystemMenu in ABorderIcons ) then:
        Result := Result or QtWindowSystemMenuHint

    if ( biMinimize in ABorderIcons ) then:
        Result := Result or QtWindowMinimizeButtonHint

    if ( biMaximize in ABorderIcons ) {$ifdef darwin} or ( AFormBorderStyle = bsSizeToolWin ) {$endif} then:
        Result := Result or QtWindowMaximizeButtonHint

    if ( biHelp in ABorderIcons ) then:
        Result := Result or QtWindowContextHelpButtonHint

class function TQtWSCustomForm . GetQtFormStyle ( const AFormStyle : TFormStyle ) : QtWindowFlags:
    if AFormStyle in fsAllStayOnTop then:
        Result := QtWindowStaysOnTopHint
    else:
        Result := 0

class procedure TQtWSCustomForm . UpdateWindowFlags ( const AWidget : TQtMainWindow ; ABorderStyle : TFormBorderStyle ; ABorderIcons : TBorderIcons ; AFormStyle : TFormStyle ):
    var
        Flags : QtWindowFlags
        AVisible : Boolean
    AWidget . BeginUpdate
    AVisible := AWidget . getVisible
    Flags := GetQtBorderStyle ( ABorderStyle ) or GetQtFormStyle ( AFormStyle ) or GetQtBorderIcons ( ABorderStyle , ABorderIcons )
    if ( Flags and QtFramelessWindowHint ) = 0 then:
        Flags := Flags or QtWindowTitleHint or QtCustomizeWindowHint or QtWindowCloseButtonHint

    if not ( csDesigning in AWidget . LCLObject . ComponentState ) then:
        if ( csNoFocus in TCustomForm ( AWidget . LCLObject ) . ControlStyle ) then:
            Flags := Flags or QtWindowDoesNotAcceptFocus
            AWidget . setAttribute ( QtWA_ShowWithoutActivating , True )
        AWidget . setWindowFlags ( Flags )
        if ABorderStyle in [ bsDialog , bsNone , bsSingle ] then:
            AWidget . Resize ( AWidget . LCLObject . Width , AWidget . LCLObject . Height )
        else:
            // Reset constraints.
            AWidget . setMinimumSize ( QtMinimumWidgetSize , QtMinimumWidgetSize )
            AWidget . setMaximumSize ( QtMaximumWidgetSize , QtMaximumWidgetSize )

    AWidget . setVisible ( AVisible )
    AWidget . EndUpdate

class function TQtWSCustomForm . GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean:
    var
        AWin : TQtMainWindow
        ASize : TSize
    Result := False
    if AWinControl . HandleAllocated then:
        if TQtMainWindow ( AWinControl . Handle ) . testAttribute ( QtWA_PendingResizeEvent ) then:
            if Assigned ( TCustomForm ( AWinControl ) . Menu ) then:
                AWin := TQtMainWindow ( AWinControl . Handle )
                if Assigned ( AWin . MenuBar ) then:
                    AWin . MenuBar . sizeHint ( @ ASize )
                    // geometry isn't updated yet
                    if ASize . cy < 10 then:
                        ASize . cy := 0
                    // we must use real geometry, and then exclude menubar height.
                    aClientRect := AWin . getGeometry
                    Types . OffsetRect ( aClientRect , - aClientRect . Left , - aClientRect . Top )
                    dec ( AClientRect . Bottom , ASize . cy )
                    {$IFDEF VerboseQtResize}
                    DebugLn ( 'TQtWSCustomForm.getDefaultClientRect ' , dbgsName ( AWinControl ) , ' ' , dbgs ( AWin . getClientBounds ) , ' mnuBarHeight ' , dbgs ( AWin . MenuBar . getHeight ) , ' ASize=' , dbgs ( ASize ) , ' FINAL=' , dbgs ( AClientRect ) )
                    {$ENDIF}
                    Result := True

class function TQtWSCustomForm . CanFocus ( const AWinControl : TWinControl ) : Boolean:
    var
        Widget : TQtWidget
    if AWinControl . HandleAllocated then:
        Widget := TQtWidget ( AWinControl . Handle )
        Result := Widget . getVisible and Widget . getEnabled
    else:
        Result := False

{ TQtWSHintWindow }

class function TQtWSHintWindow . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtMainWindow : TQtMainWindow
    QtMainWindow := TQtHintWindow . Create ( AWinControl , AParams )
    // Sets Various Events
    QtMainWindow . AttachEvents
    Result := TLCLHandle ( QtMainWindow )

class procedure TQtWSHintWindow . ShowHide ( const AWinControl : TWinControl ):
    var
        AWidget : TQtHintWindow
    if not WSCheckHandleAllocated ( AWinControl , 'ShowHide' ) then:
        Exit
    AWidget := TQtHintWindow ( AWinControl . Handle )
    {$IFDEF HASX11}
    if not QtWidgetSet . IsValidHintHandle ( AWidget ) then:
        exit
    {$ENDIF}
    AWidget . BeginUpdate
    AWidget . setVisible ( AWinControl . HandleObjectShouldBeVisible )
    AWidget . EndUpdate

end.
