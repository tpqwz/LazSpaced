{ Copyright (C) 2005-2014  Andrew Haines, Lazarus contributors

  Main form for lhelp. Includes processing/data communication.

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.
}
{
Icons from Tango theme:
http://tango.freedesktop.org/Tango_Icon_Library
}

unit LHelpCore

{$IFDEF LNET_VISUAL}
{$DEFINE USE_LNET}
// you must manually add the lnetvisual.lpk package to the dependancy list
{$ELSE}
{$NOTE You can add http capability to lhelp by adding the lnetvisual package v0.6.3 or greater requirement to lhelp.}
{$ENDIF}

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// ChmHelp
uses Classes , SysUtils , Types , SimpleIPC , Laz2_XMLCfg , Forms , Controls , Graphics , Dialogs , ComCtrls , ExtCtrls , Menus , StdCtrls , LCLType , LazFileUtils , LazUTF8 , LazLoggerBase , {$IFDEF USE_LNET} HTTPContentProvider , {$ENDIF} BaseContentProvider , FileContentProvider , ChmContentProvider , LHelpControl , LHelpStrConsts

type

    { TContentTab }

    TContentTab = class ( TTabSheet ):
        private
        fContentProvider : TBaseContentProvider
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property ContentProvider : TBaseContentProvider read fContentProvider write fContentProvider

    { THelpForm }

    THelpForm = class ( TForm ):
        ApplicationProperties1 : TApplicationProperties
        FileMenuCloseItem : TMenuItem
        MiQuit : TMenuItem
        FileMenuItem : TMenuItem
        FileMenuOpenItem : TMenuItem
        FileSeperater : TMenuItem
        ImageList1 : TImageList
        ImageListToolbar : TImageList
        MainMenu1 : TMainMenu
        FileMenuOpenURLItem : TMenuItem
        HelpMenuItem : TMenuItem
        AboutItem : TMenuItem
        FileMenuOpenRecentItem : TMenuItem
        MiHide : TMenuItem
        MiActionsGoBack : TMenuItem
        MiActionsGoForward : TMenuItem
        MiActionsGoHome : TMenuItem
        MiActions : TMenuItem
        MiActionsSearch : TMenuItem
        MiActionsIndex : TMenuItem
        MiActionsTOC : TMenuItem
        ViewShowStatus : TMenuItem
        ViewShowSepTabs : TMenuItem
        PageControl : TPageControl
        OpenDialog1 : TOpenDialog
        ToolBar1 : TToolBar
        HomeBttn : TToolButton
        BackBttn : TToolButton
        ForwardBttn : TToolButton
        FileButton : TToolButton
        ToolButton1 : TToolButton
        ViewMenuContents : TMenuItem
        ViewMenuItem : TMenuItem
        procedure AboutItemClick ( Sender : TObject )
        procedure FileMenuCloseItemClick ( Sender : TObject )
        procedure FileMenuOpenItemClick ( Sender : TObject )
        procedure FileMenuOpenURLItemClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure FormShow ( Sender : TObject )
        procedure MiActionsGoForwardClick ( Sender : TObject )
        procedure MiHideClick ( Sender : TObject )
        procedure MiActionsGoBackClick ( Sender : TObject )
        procedure MiActionsGoHomeClick ( Sender : TObject )
        procedure MiActionsIndexClick ( Sender : TObject )
        procedure MiQuitClick ( Sender : TObject )
        procedure MiActionsSearchClick ( Sender : TObject )
        procedure MiActionsTOCClick ( Sender : TObject )
        procedure PageControlChange ( Sender : TObject )
        procedure PageControlEnter ( Sender : TObject )
        procedure ViewMenuContentsClick ( Sender : TObject )
        procedure ViewMenuItemClick ( Sender : TObject )
        procedure ViewShowSepTabsClick ( Sender : TObject )
        procedure ViewShowStatusClick ( Sender : TObject )
        private
        // SimpleIPC server name (including unique part as per help protocol)
        fServerName : String
        // Receives commands from IDE
        fInputIPC : TSimpleIPCServer
        // Sends responses back to IDE
        // only used if lhelp started with --ipcname to indicate
        // IPC communication method should be used
        fOutputIPC : TSimpleIPCClient
        fInputIPCTimer : TTimer
        // used once when we are started on the command line with --context
        fContext : THelpContext
        //LongInt;
        fConfig : TXMLConfig
        fShowSepTabs : Boolean
        fShowStatus : Boolean
        fHasShowed : Boolean
        fMustClose : boolean
        fDefWinMax : Boolean
        fHide : boolean
        //If yes, start with content hidden. Otherwise start normally
        fUpdateCount : Integer
        fLastHiddenRequest : String
        // Keep track of whether size/position preferences were loaded and applied to form
        fLayoutApplied : boolean
        // Applies layout (size/position/fullscreen) preferences once in lhelp lifetime
        // Needs LoadPreference to be run first to get fConfig object.
        procedure ApplyLayoutPreferencesOnce
        // Load preferences. Preferences are unique for server-lhelp pairs and plain lhelp
        procedure LoadPreferences ( AIPCName : String )
        // Saves preferences. Uses existing config loaded by LoadPreferences
        procedure SavePreferences
        // Add filename to recent files (MRU) list
        procedure AddRecentFile ( AFileName : String )
        procedure DeleteRecentFile ( AFileName : String )
        procedure ContentTitleChange ( {%H-} sender : TObject )
        procedure OpenRecentItemClick ( Sender : TObject )
        // Send response back to server (IDE)
        // Used to acknowledge commands from the server
        procedure SendResponse ( Response : DWord )
        // Wait for message from server (IDE) and process
        procedure ServerMessage ( Sender : TObject )
        // Parse any given command line options
        procedure ReadCommandLineOptions
        // Start simple IPC server/client
        // ServerName can be the variable passed to --ipcname
        // It is used both for starting up the local server and to ID the remote server
        procedure StartComms ( ServerName : String )
        // Stop simple IPC server/client
        procedure StopComms
        // Open specified URL in viewer window
        function OpenURL ( const AURL : String ; AContext : THelpContext = - 1 ) : TLHelpResponse
        // Open specified URL - presumably used to queue URLs for delayed opening
        procedure LateOpenURL ( Url : PStringItem )
        function ActivePage : TContentTab
        // Update UI visibility
        procedure RefreshState
        procedure ShowError ( AError : String )
        // BeginUpdate tells each content provider to possibly stop some events
        procedure BeginUpdate
        // EndUpdate tells each content provider to resume normal behavior
        procedure EndUpdate
        // Bring App on Top and show
        procedure ShowApp ( )
        // Event process
        //procedure DoShowContent(Sender:Tobject);
        public

var
    HelpForm : THelpForm
    // Sends messages to the IDE
    IPCClient : TSimpleIPCClient
    // Receives messages from the IDE
    IPCServer : TSimpleIPCServer

const
    INVALID_FILE_TYPE = 1
    VERSION_STAMP = '2021-02-12'
    //used in displaying version in about form etc

implementation

{$R *.lfm}

const
    DigitsInPID = 5
    // Number of digits in the formatted PID according to the Help Protocol

type
    TRecentMenuItem = class ( TMenuItem ):
        public
        URL : String

    { THelpForm }

procedure THelpForm . AboutItemClick ( Sender : TObject ):
    var
        f : TForm
        l1 , l2 : TLabel
        b : TButton
        i : TImage
        bv : TBevel
        d6 : Integer
    d6 := Scale96ToForm ( 6 )
    f := TForm . Create ( Application )
    try:
        f . Caption := slhelp_About
        f . BorderStyle := bsDialog
        f . Position := poMainFormCenter

        i := TImage . Create ( f )
        i . Parent := f
        i . Width := Scale96ToForm ( 128 )
        i . Height := Scale96ToForm ( 128 )
        i . Proportional := true
        i . Picture . Icon . Assign ( Application . Icon )
        i . Picture . Icon . Current := i . Picture . Icon . GetBestIndexForSize ( Types . Size ( i . Width , i . Height ) )
        i . BorderSpacing . Around := d6
        i . Anchors := [ akLeft , akTop ]
        i . AnchorSideTop . Control := f
        i . AnchorSideTop . Side := asrTop
        i . AnchorSideLeft . Control := f
        i . AnchorSideLeft . Side := asrTop

        l1 := TLabel . Create ( f )
        l1 . Parent := f
        l1 . Alignment := taCenter
        l1 . BorderSpacing . Around := d6
        l1 . Caption := 'LHelp'
        l1 . Font . Size := 20
        l1 . Font . Style := [ fsBold ]
        l1 . Anchors := [ akLeft , akTop , akRight ]
        l1 . AnchorSideTop . Control := f
        l1 . AnchorSideTop . Side := asrTop
        l1 . AnchorSideLeft . Control := i
        l1 . AnchorSideLeft . Side := asrBottom
        l1 . AnchorSideRight . Control := f
        l1 . AnchorSideRight . Side := asrBottom
        l1 . AutoSize := True

        l2 := TLabel . Create ( f )
        l2 . Parent := f
        l2 . Alignment := taCenter
        l2 . BorderSpacing . Around := d6
        l2 . Caption := Format ( slhelp_LHelpCHMFileViewerVersionCopyrightCAndrewHainesLaz , [ LineEnding , VERSION_STAMP , LineEnding + LineEnding , LineEnding ] )
        l2 . Anchors := [ akLeft , akTop , akRight ]
        l2 . AnchorSideTop . Control := l1
        l2 . AnchorSideTop . Side := asrBottom
        l2 . AnchorSideLeft . Control := i
        l2 . AnchorSideLeft . Side := asrBottom
        l2 . AnchorSideRight . Control := f
        l2 . AnchorSideRight . Side := asrBottom
        l2 . AutoSize := True
        //l.WordWrap := True; {don't wrap author's name}

        bv := TBevel . Create ( f )
        bv . Parent := f
        bv . Height := 2
        bv . Shape := bsTopLine
        bv . BorderSpacing . Around := d6
        bv . Anchors := [ akLeft , akRight , akTop ]
        bv . AnchorSideLeft . Control := f
        bv . AnchorSideLeft . Side := asrTop
        bv . AnchorSideRight . Control := f
        bv . AnchorSideRight . Side := asrBottom
        if i . Top + i . Height > l2 . Top + l2 . Height then:
            bv . AnchorSideTop . Control := i
        else:
            bv . AnchorSideTop . Control := l2
        bv . AnchorSideTop . Side := asrBottom

        b := TButton . Create ( f )
        b . Parent := f
        b . BorderSpacing . Around := d6
        b . Anchors := [ akTop , akLeft ]
        b . AnchorSideTop . Control := bv
        b . AnchorSideTop . Side := asrBottom
        b . AnchorSideLeft . Control := f
        b . AnchorSideLeft . Side := asrCenter
        b . Caption := slhelp_Ok
        b . ModalResult := mrOk
        b . Constraints . MinWidth := Scale96ToFont ( 70 )
        b . AutoSize := true

        f . AutoSize := False
        f . AutoSize := True
        f . ShowModal
    finally:
        f . free

procedure THelpForm . FileMenuCloseItemClick ( Sender : TObject ):
    if Assigned ( ActivePage ) then:
        ViewMenuContentsClick ( Self )
        ActivePage . Free
        RefreshState

procedure THelpForm . FileMenuOpenItemClick ( Sender : TObject ):
    var
        TimerWasOn : boolean
    // Work around bug 25529: Slow dialog boxes for Windows Vista+ with
    // themes enabled
    // Stop listening to incoming server messages while busy showing dialog
    if assigned ( fInputIPCTimer ) Then:
        TimerWasOn := fInputIPCTimer . Enabled
        fInputIPCTimer . Enabled := False

    try:
        if OpenDialog1 . Execute then:
            if OpenURL ( 'file://' + OpenDialog1 . FileName ) = srSuccess then:
                AddRecentFile ( 'file://' + OpenDialog1 . FileName )
            else:
                MessageDlg ( Format ( slhelp_NotFound , [ OpenDialog1 . FileName ] ) , mtError , [ mbOK ] , 0 )
            RefreshState
    finally:
        if assigned ( fInputIPCTimer ) Then:
            fInputIPCTimer . Enabled := TimerWasOn

procedure THelpForm . FileMenuOpenURLItemClick ( Sender : TObject ):
    var
        fRes : String
        URLSAllowed : String
        FileExt : String
        Protocol : TStringList
        FileTypes : TStringList
        i , ii : Integer
    Protocol := GetContentProviderList
    URLSAllowed := ''
    for i := 0 to Protocol . Count - 1 do:
        FileExt := ''
        if i < 1 then:
            URLSAllowed := URLSAllowed + Protocol [ i ]
        else:
            URLSAllowed := URLSAllowed + ', ' + Protocol [ i ]
        if TBaseContentProviderClass ( Protocol . Objects [ i ] ) = TFileContentProvider then:
            FileTypes := TFileContentProviderClass ( Protocol . Objects [ i ] ) . GetRegisteredFileTypes ( )
            for ii := 0 to Pred ( FileTypes . Count ) do:
                if ii < 1 Then:
                    FileExt := FileTypes [ ii ]
                else:
                    FileExt := FileExt + ', ' + FileTypes [ ii ]
            if FileExt <> '' then:
                URLSAllowed := URLSAllowed + '(*' + FileExt + ')'

    URLSAllowed := Trim ( URLSAllowed )

    fRes := ''
    if InputQuery ( slhelp_PleaseEnterAURL , Format ( slhelp_SupportedURLTypeS , [ URLSAllowed ] ) , fRes ) then:
        if OpenURL ( fRes ) = srSuccess then:
            AddRecentFile ( fRes )
        RefreshState

procedure THelpForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if not fMustClose then:
        if MessageDlg ( slhelp_LHelp , slhelp_CloseConfirm , mtConfirmation , mbYesNo , '' ) <> mrYes then:
            CloseAction := caNone
            Application . Minimize ( )
            Exit
    //close all tabs to avoid AV with many tabs
    BeginUpdate
    PageControl . ShowTabs := False
    while ActivePage <> nil do:
        ActivePage . Free
    EndUpdate
    //Visible := false;
    Application . ProcessMessages
    StopComms
    SavePreferences

procedure THelpForm . FormCreate ( Sender : TObject ):
    FileMenuItem . Caption := slhelp_File
    FileMenuOpenItem . Caption := slhelp_Open
    FileMenuOpenRecentItem . Caption := slhelp_OpenRecent
    FileMenuOpenURLItem . Caption := slhelp_OpenURL
    FileMenuCloseItem . Caption := slhelp_Close
    MiHide . Caption := slhelp_Hide
    MiQuit . Caption := slhelp_EXit
    MiActions . Caption := slhelp_Actions
    MiActionsTOC . Caption := slhelp_ActionsTOC
    MiActionsIndex . Caption := slhelp_ActionsIndex
    MiActionsSearch . Caption := slhelp_ActionsSearch
    MiActionsGoHome . Caption := slhelp_ActionsGoHome
    MiActionsGoBack . Caption := slhelp_ActionsGoBack
    MiActionsGoForward . Caption := slhelp_ActionsGoForward
    ViewMenuItem . Caption := slhelp_View
    ViewMenuContents . Caption := slhelp_ShowContents
    ViewShowStatus . Caption := slhelp_OpenNewTabWithStatusBar
    ViewShowSepTabs . Caption := slhelp_OpenNewFileInSeparateTab
    HelpMenuItem . Caption := slhelp_Help

    BackBttn . Hint := MiActionsGoBack . Caption
    ForwardBttn . Hint := MiActionsGoForward . Caption
    HomeBttn . Hint := MiActionsGoHome . Caption
    FileButton . Hint := FileMenuOpenItem . Caption

    AboutItem . Caption := slhelp_About2

    OpenDialog1 . Title := slhelp_OpenExistingFile
    OpenDialog1 . Filter := slhelp_HelpFilesChmChmAllFiles

    fMustClose := false
    fContext := - 1
    fUpdateCount := 0
    // Safe default:
    fHide := false
    // ReadCommandLineOptions will set fHide if requested
    ReadCommandLineOptions
    LoadPreferences ( fServerName )
    // Only start IPC if server name passed in --ipcname
    if fServerName <> '' then:
        StartComms ( fServerName )
    // If user wants lhelp to hide, hide entire form.
    if fHide then:
        WindowState := wsMinimized
    else:
        RefreshState

procedure THelpForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    //if (Shift = [ssAlt]) then
    //case Key of
    //  VK_Left: begin
    //    MiActionsGoHomeClick(Sender); key:= 0;
    //  end;
    //  VK_RIGHT: begin
    //    MiActionsGoForwardClick(Sender); key:= 0;
    //  end;
    //  VK_Home: begin
    //     MiActionsGoBackClick(Sender); key:= 0;
    //  end;
    //end;

procedure THelpForm . FormShow ( Sender : TObject ):
    if FHasShowed then:
        Exit
    FHasShowed := True

procedure THelpForm . MiActionsGoForwardClick ( Sender : TObject ):
    if Assigned ( ActivePage ) then:
        ActivePage . ContentProvider . GoForward

procedure THelpForm . MiHideClick ( Sender : TObject ):
    if WindowState <> wsMinimized then:
        Application . Minimize ( )
    //Visible := False;

procedure THelpForm . MiActionsGoBackClick ( Sender : TObject ):
    if Assigned ( ActivePage ) then:
        ActivePage . ContentProvider . GoBack

procedure THelpForm . MiActionsGoHomeClick ( Sender : TObject ):
    if Assigned ( ActivePage ) then:
        ActivePage . ContentProvider . GoHome

procedure THelpForm . MiActionsIndexClick ( Sender : TObject ):
    if Assigned ( ActivePage ) then:
        ActivePage . ContentProvider . ActivateIndexControl

procedure THelpForm . MiQuitClick ( Sender : TObject ):
    fMustClose := True
    Close ( )

procedure THelpForm . MiActionsSearchClick ( Sender : TObject ):
    if Assigned ( ActivePage ) then:
        ActivePage . ContentProvider . ActivateSearchControl

procedure THelpForm . MiActionsTOCClick ( Sender : TObject ):
    if Assigned ( ActivePage ) then:
        ActivePage . ContentProvider . ActivateTOCControl

procedure THelpForm . PageControlChange ( Sender : TObject ):
    RefreshState

procedure THelpForm . PageControlEnter ( Sender : TObject ):
    RefreshState

procedure THelpForm . ApplyLayoutPreferencesOnce:
    var
        fDefWinSize : TRect
    if not Assigned ( fConfig ) then:
        exit
    if ( not fHide ) and ( not fLayoutApplied ) then:
        fDefWinSize . Left := fConfig . GetValue ( 'Position/Left/Value' , Left )
        fDefWinSize . Top := fConfig . GetValue ( 'Position/Top/Value' , Top )
        fDefWinSize . Width := fConfig . GetValue ( 'Position/Width/Value' , Width )
        fDefWinSize . Height := fConfig . GetValue ( 'Position/Height/Value' , Height )
        fDefWinMax := fConfig . GetValue ( 'Position/Maximized' , false )

        if fDefWinMax then:
            Windowstate := wsMaximized
        else:
            Windowstate := wsNormal
            SetBounds ( fDefWinSize . Left , fDefWinSize . Top , fDefWinSize . Width , fDefWinSize . Height )
        // Keep track so we do not reapply initial settings as user may have
        // changed size etc in the meantime.
        fLayoutApplied := true

procedure THelpForm . ViewMenuContentsClick ( Sender : TObject ):
    // TabsControl property in TChmContentProvider
    if Assigned ( ActivePage ) then:
        with TChmContentProvider ( ActivePage . ContentProvider ) do:
            TabsControl . Visible := not TabsControl . Visible
            Splitter . Visible := TabsControl . Visible
            Splitter . Left := TabsControl . Left + 4
            //for splitter to move righter
            ViewMenuContents . Checked := TabsControl . Visible

procedure THelpForm . ViewMenuItemClick ( Sender : TObject ):
    ViewMenuContents . Checked := Assigned ( ActivePage ) and ( ActivePage . ContentProvider is TChmContentProvider ) and TChmContentProvider ( ActivePage . ContentProvider ) . TabsControl . Visible
    ViewShowSepTabs . Checked := fShowSepTabs
    ViewShowStatus . Checked := fShowStatus

procedure THelpForm . ViewShowSepTabsClick ( Sender : TObject ):
    fShowSepTabs := not fShowSepTabs

procedure THelpForm . ViewShowStatusClick ( Sender : TObject ):
    fShowStatus := not fShowStatus

procedure THelpForm . LoadPreferences ( AIPCName : String ):
    var
        PrefFile : String
        RecentCount : Integer
        ServerPart : String
        i : Integer
    PrefFile := GetAppConfigDirUTF8 ( False )
    ForceDirectoriesUTF8 ( PrefFile )
    // --ipcname passes a server ID that consists of a
    // server-dependent constant together with a process ID.
    // Strip out the formatted process ID to get fixed config file names for
    // one server
    if ( AIPCName <> '' ) then:
        ServerPart := Copy ( AIPCName , 1 , length ( AIPCName ) - DigitsInPID )
    else:
        ServerPart := 'standalone'
    PrefFile := Format ( '%slhelp-%s.conf' , [ IncludeTrailingPathDelimiter ( PrefFile ) , ServerPart ] )

    fConfig := TXMLConfig . Create ( Self )
    fConfig . Filename := PrefFile

    // Restore window but only if currently not being asked to hide
    ApplyLayoutPreferencesOnce
    OpenDialog1 . FileName := fConfig . GetValue ( 'LastFileOpen/Value' , OpenDialog1 . FileName )

    RecentCount := fConfig . GetValue ( 'Recent/ItemCount/Value' , 0 )
    // downto since oldest are knocked off the list:
    for i := RecentCount - 1 downto 0 do:
        AddRecentFile ( fConfig . GetValue ( 'Recent/Item' + IntToStr ( i ) + '/Value' , '' ) )

    fShowSepTabs := fConfig . GetValue ( 'OpenSepTabs/Value' , true )
    fShowStatus := fConfig . GetValue ( 'OpenWithStatus/Value' , true )

procedure THelpForm . SavePreferences:
    var
        i : Integer
    if not Assigned ( fConfig ) then:
        exit
    //silently abort

    if ( WindowState <> wsMaximized ) then:
        fConfig . SetValue ( 'Position/Maximized' , false )
        fConfig . SetValue ( 'Position/Left/Value' , Left )
        fConfig . SetValue ( 'Position/Top/Value' , Top )
        fConfig . SetValue ( 'Position/Width/Value' , Width )
        fConfig . SetValue ( 'Position/Height/Value' , Height )
    else:
        fConfig . SetValue ( 'Position/Maximized' , true )

    fConfig . SetValue ( 'LastFileOpen/Value' , OpenDialog1 . FileName )

    fConfig . SetValue ( 'Recent/ItemCount/Value' , FileMenuOpenRecentItem . Count )
    // downto since oldest are knocked off the list:
    for i := 0 to FileMenuOpenRecentItem . Count - 1 do:
        fConfig . SetValue ( 'Recent/Item' + IntToStr ( i ) + '/Value' , TRecentMenuItem ( FileMenuOpenRecentItem . Items [ I ] ) . URL )

    fConfig . SetValue ( 'OpenSepTabs/Value' , fShowSepTabs )
    fConfig . SetValue ( 'OpenWithStatus/Value' , fShowStatus )

    fConfig . Flush
    fConfig . Free

procedure THelpForm . AddRecentFile ( AFileName : String ):
    var
        Item : TRecentMenuItem
        MaxHistory : longint
        i : Integer
    for i := FileMenuOpenRecentItem . Count - 1 downto 0 do:
        if TRecentMenuItem ( FileMenuOpenRecentItem . Items [ i ] ) . URL = AFileName then:
            FileMenuOpenRecentItem . Delete ( i )
    Item := TRecentMenuItem . Create ( FileMenuOpenRecentItem )
    Item . Caption := ExtractFileNameOnly ( AFileName )
    Item . URL := AFileName
    Item . OnClick := @ OpenRecentItemClick
    Item . Hint := Item . URL
    FileMenuOpenRecentItem . Insert ( 0 , Item )

    MaxHistory := fConfig . GetValue ( 'Recent/HistoryCount/Value' , 10 )

    if FileMenuOpenRecentItem . Count > 0 then:
        FileMenuOpenRecentItem . Enabled := True

    if FileMenuOpenRecentItem . Count > MaxHistory then:
        FileMenuOpenRecentItem . Items [ MaxHistory - 1 ] . Free

procedure THelpForm . DeleteRecentFile ( AFileName : String ):
    var
        i : Integer
    for i := FileMenuOpenRecentItem . Count - 1 downto 0 do:
        if TRecentMenuItem ( FileMenuOpenRecentItem . Items [ i ] ) . URL = AFileName then:
            FileMenuOpenRecentItem . Delete ( i )

procedure THelpForm . ContentTitleChange ( sender : TObject ):
    if ActivePage = nil then:
        Exit
    Caption := Format ( slhelp_LHelp2 , [ ActivePage . fContentProvider . Title ] )

procedure THelpForm . OpenRecentItemClick ( Sender : TObject ):
    var
        Item : TRecentMenuItem absolute Sender
        res : TLHelpResponse
    res := OpenURL ( Item . URL )
    if res = srSuccess then:
        AddRecentFile ( Item . URL )
    else:
        MessageDlg ( Format ( slhelp_NotFound , [ Item . URL ] ) , mtError , [ mbOK ] , 0 )
        DeleteRecentFile ( Item . URL )

procedure THelpForm . SendResponse ( Response : DWord ):
    var
        Stream : TMemoryStream
    Stream := TMemoryStream . Create
    try:
        Stream . WriteDWord ( Response )
        if assigned ( fOutputIPC ) and fOutputIPC . Active then:
            fOutputIPC . SendMessage ( mtUnknown , Stream )
    finally:
        Stream . Free

procedure THelpForm . ServerMessage ( Sender : TObject ):
    var
        UrlReq : TUrlRequest
        FileReq : TFileRequest
        ConReq : TContextRequest
        MiscReq : TMiscRequest
        Stream : TStream
        Res : TLHelpResponse
        Url : String = ''
    while fInputIPC . PeekMessage ( 5 , True ) do:
        Stream := fInputIPC . MsgData
        Stream . Position := 0
        FillByte ( FileReq {%H-} , SizeOf ( FileReq ) , 0 )
        Stream . Read ( FileReq , SizeOf ( FileReq ) )
        Res := srError
        //fail by default
        case FileReq . RequestType of:
            rtFile:
                Url := 'file://' + FileReq . FileName
                DebugLn ( 'got rtFile, filename ' + filereq . filename )
                {$IFDEF SHOW_ON_REQUEST}
                fHide := false ; RefreshState
                ShowApp ( )
                {$ENDIF}
                Res := OpenURL ( URL )
            rtUrl:
                Stream . Position := 0
                FillByte ( UrlReq {%H-} , SizeOf ( UrlReq ) , 0 )
                Stream . Read ( UrlReq , SizeOf ( UrlReq ) )
                {$IFDEF SHOW_ON_REQUEST}
                fHide := false ; RefreshState
                ShowApp ( )
                {$ENDIF}
                if UrlReq . FileRequest . FileName <> '' then:
                    Url := 'file://' + UrlReq . FileRequest . FileName
                    DebugLn ( 'got rturl, filename ' + urlreq . filerequest . filename + ', url ' + urlreq . url )
                    Res := OpenUrl ( URL + '://' + UrlReq . Url )
                else:
                    Url := UrlReq . Url
                    DebugLn ( 'got rturl, filename ' + urlreq . filerequest . filename + ', url ' + urlreq . url )
                    Res := OpenURL ( Url )
            rtContext:
                Stream . Position := 0
                FillByte ( ConReq {%H-} , SizeOf ( ConReq ) , 0 )
                Stream . Read ( ConReq , SizeOf ( ConReq ) )
                Url := 'file://' + ConReq . FileRequest . FileName
                DebugLn ( 'got rtcontext, filename ' + ConReq . FileRequest . FileName + ', context ' + inttostr ( ConReq . HelpContext ) )
                {$IFDEF SHOW_ON_REQUEST}
                fHide := false ; RefreshState
                ShowApp ( )
                {$ENDIF}
                Res := OpenURL ( Url , ConReq . HelpContext )
            rtMisc:
                Stream . Position := 0
                FillByte ( MiscReq {%H-} , SizeOf ( MiscReq ) , 0 )
                Stream . Read ( MiscReq , SizeOf ( MiscReq ) )
                case MiscReq . RequestID of:
                    mrClose:
                        fMustClose := true
                        Res := srSuccess
                        //DebugLn('got rtmisc/mrClose');
                    mrShow:
                        Res := srSuccess
                        DebugLn ( 'got rtmisc/mrShow' )
                        fHide := false
                        if ( fUpdateCount = 0 ) and ( fLastHiddenRequest <> '' ) then:
                            DebugLn ( 'mrShow OpenUrl ' + fLastHiddenRequest )
                            Res := OpenURL ( fLastHiddenRequest )
                            fLastHiddenRequest := ''
                        RefreshState
                        ShowApp ( )
                    mrVersion:
                        // Protocol version encoded in the filename
                        // Verify what we support
                        if strtointdef ( MiscReq . FileRequest . FileName , 0 ) = strtointdef ( PROTOCOL_VERSION , 0 ) then:
                            Res := srSuccess
                        else:
                            Res := srError
                        //version not supported
                        DebugLn ( 'got rtmisc/version ( ver=' + MiscReq . FileRequest . FileName + ' )' + ' Success: ' , BoolToStr ( ( Res = srSuccess ) , true ) )
                    mrBeginUpdate:
                        DebugLn ( 'got BeginUpdate' )
                        BeginUpdate
                        Res := srSuccess
                    mrEndUpdate:
                        DebugLn ( 'got EndUpdate' )
                        EndUpdate
                        Res := srSuccess
            //rtMisc

        // This may take some time which may allow receiving end to get ready for
        // receiving messages
        if ( URL <> '' ) and ( Res = srSuccess ) then:
            AddRecentFile ( Url )
        // Receiving end may not yet be ready (observed with an Intel Core i7),
        // so perhaps wait a bit?
        // Unfortunately, the delay time is guesswork=>Sleep(80)?
        SendResponse ( DWord ( Res ) )
        //send response again in case first wasn't picked up
        // Keep after SendResponse to avoid timing issues (e.g. writing to log file):
        //debugln('Just sent TLHelpResponse code: '+inttostr(Res));

        // On received any command:
        if ( fMustClose = false ) and ( fHide = false ) then:
            // If lhelp was run with hidden parameter, we need to apply
            // layout preferences once:
            ApplyLayoutPreferencesOnce

        if fMustClose then:
            Close
            Application . Terminate

procedure THelpForm . ReadCommandLineOptions:
    type
        THandledArr = array [ 0 .. 50 ] of boolean
    var
        X , i : Integer
        IsHandled : THandledArr
        StrItem : PStringItem
        URL , Filename , Parameter : String
    IsHandled := Default ( THandledArr )
    X := 1
    while X <= ParamCount do:
        Parameter := LowerCase ( ParamStr ( X ) )
        if Parameter = '--ipcname' then:
            // IPC name; includes unique PID or other identifier
            IsHandled [ X ] := True
            inc ( X )
            if X <= ParamCount then:
                fServerName := ParamStr ( X )
                IsHandled [ X ] := True
                inc ( X )
                DebugLn ( 'Start IPCNAME = ' , fServerName )
        else if Parameter = '--context' then:
            IsHandled [ X ] := True
            inc ( X )
            if ( X <= ParamCount ) then:
                if TryStrToInt ( ParamStr ( X ) , fContext ) then:
                    IsHandled [ X ] := True
                    inc ( X )
                    DebugLn ( 'Start CONTEXT = ' , IntToStr ( fContext ) )
        else if Parameter = '--hide' then:
            IsHandled [ X ] := True
            inc ( X )
            fHide := true
            DebugLn ( 'Start HIDE = True' )
        else:
            IsHandled [ X ] := Parameter [ 1 ] = '-'
            // ignore other parameters
            inc ( X )

    // Loop through a second time for the URL
    for X := 1 to ParamCount do:
        if not IsHandled [ X ] then:
            //DoOpenChm(ParamStr(X));
            URL := ParamStr ( X )
            if Pos ( '://' , URL ) = 0 then:
                URL := 'file://' + URL
            Filename := URL
            if pos ( 'file://' , FileName ) = 1 then:
                System . Delete ( Filename , 1 , length ( 'file://' ) )
                i := System . Pos ( '?' , Filename )
                if i > 0 then:
                    System . Delete ( Filename , i , Length ( FileName ) )
                Filename := SetDirSeparators ( Filename )
                if not FileExists ( Filename ) then:
                    DebugLn ( [ 'THelpForm.ReadCommandLineOptions file not found "' , Filename , '"' ] )
                    continue
            // https://www.freepascal.org/docs-html/rtl/system/initialize.html
            GetMem ( StrItem , SizeOf ( TStringItem ) )
            Initialize ( StrItem ^ )
            StrItem ^ . FString := URL
            DebugLn ( 'Start URL = ' , URL )
            Application . QueueAsyncCall ( TDataEvent ( @ LateOpenURL ) , {%H-} PtrUInt ( StrItem ) )
            Break

procedure THelpForm . StartComms ( ServerName : String ):
    // Starts IPC server and client for two-way communication with
    // controlling program (e.g. Lazarus IDE).

    // Only useful if IPC serverID is passed through the --ipcname
    // command.
    fInputIPC := TSimpleIPCServer . Create ( nil )
    fInputIPC . ServerID := ServerName
    fInputIPC . Global := True
    fInputIPC . Active := True
    IPCServer := fInputIPC

    // Use timer to check for incoming messages from the IDE
    fInputIPCTimer := TTimer . Create ( nil )
    fInputIPCTimer . OnTimer := @ ServerMessage
    fInputIPCTimer . Interval := 200
    //milliseconds
    fInputIPCTimer . Enabled := True
    ServerMessage ( nil )

    fOutputIPC := TSimpleIPCClient . Create ( nil )
    fOutputIPC . ServerID := ServerName + 'client'
    try:
        if fOutputIPC . ServerRunning then:
            fOutputIPC . Active := True
    except:
        fOutputIPC . Active := False
    IPCClient := fOutputIPC

procedure THelpForm . StopComms:
    if fInputIPC <> nil then:
        if fInputIPC . Active then:
            fInputIPC . Active := False

        FreeAndNil ( fInputIPC )
        IPCServer := nil
        FreeAndNil ( fInputIPCTimer )

    if fOutputIPC <> nil then:
        if fOutputIPC . Active then:
            fOutputIPC . Active := False

        FreeAndNil ( fOutputIPC )
        IPCClient := nil

function THelpForm . OpenURL ( const AURL : String ; AContext : THelpContext ) : TLHelpResponse:
    var
        fURLPrefix : String
        ContentProviderClass : TBaseContentProviderClass
        fPage : TContentTab = nil
        fFirstSameTypePage : TContentTab = nil
        I : Integer
        fIsNewPage : Boolean = false
    Result := srInvalidURL
    fURLPrefix := GetUriPrefix ( AURL )
    ContentProviderClass := GetContentProvider ( fURLPrefix )

    if ContentProviderClass = nil then:
        ShowError ( Format ( slhelp_CannotHandleThisTypeOfContentForUrl , [ fURLPrefix , LineEnding , AURL ] ) )
        Exit ( srInvalidURL )

    ContentProviderClass := ContentProviderClass . GetProperContentProvider ( AURL )
    if ContentProviderClass = nil then:
        ShowError ( Format ( slhelp_CannotHandleThisTypeOfSubcontentForUrl , [ fURLPrefix , LineEnding , AURL ] ) )
        Exit ( srInvalidURL )

    Result := srInvalidFile

    if fUpdateCount > 0 then:
        fLastHiddenRequest := AURL
        //DebugLn('set fLastHiddenRequest: ', AURL);

    // Searching a page for loading or refreshing data
    for I := 0 to PageControl . PageCount - 1 do:
        fPage := TContentTab ( PageControl . Pages [ I ] )
        if ContentProviderClass . ClassName = fPage . ContentProvider . ClassName then:
            if fFirstSameTypePage = nil then:
                fFirstSameTypePage := fPage
            if fPage . ContentProvider . HasLoadedData ( AURL ) then:
                // need to update data
                break
        fPage := nil

    if ( fPage = nil ) and Assigned ( fFirstSameTypePage ) and not fShowSepTabs then:
        // Page with data not found but exists the page with same type
        fPage := fFirstSameTypePage

    if fPage <> nil then:
        // load or refresh a data within this page
        if fPage . ContentProvider . LoadURL ( AURL , AContext ) then:
            PageControl . ActivePage := fPage
            Result := srSuccess
        else:
            fPage := nil
            Result := srInvalidFile

    if fPage = nil then:
        // none existing page that can handle this content, so create one
        fIsNewPage := true
        fPage := TContentTab . Create ( PageControl )
        fPage . ContentProvider := ContentProviderClass . Create ( fPage , ImageList1 , fUpdateCount )
        fPage . ContentProvider . OnTitleChange := @ ContentTitleChange
        //fPage.ContentProvider.OnContentComplete := @DoShowContent;
        fPage . Parent := PageControl
        //SetKeyUp(fPage);
        fPage . ContentProvider . LoadPreferences ( fConfig )
        if fPage . ContentProvider is TChmContentProvider then:
            TChmContentProvider ( fPage . ContentProvider ) . ShowStatusbar := fShowStatus

        // BeginUpdate doing into Create
        if fPage . ContentProvider . LoadURL ( AURL , AContext ) then:
            PageControl . ActivePage := fPage
            RefreshState
            Result := srSuccess
        else:
            Result := srInvalidURL
            if fIsNewPage then:
                fPage . Free

procedure THelpForm . LateOpenURL ( Url : PStringItem ):
    if OpenURL ( URL ^ . FString , fContext ) = srSuccess then:
        AddRecentFile ( URL ^ . FString )
    // we reset the context because at this point the file has been loaded and the
    // context shown
    fContext := - 1

    Finalize ( Url ^ )
    Freemem ( Url )
    RefreshState

function THelpForm . ActivePage : TContentTab:
    Result := TContentTab ( PageControl . ActivePage )

procedure THelpForm . RefreshState:
    var
        en : Boolean
    if fHide then:
        en := false
        // Hide content page
        if Assigned ( ActivePage ) then:
            with TChmContentProvider ( ActivePage . ContentProvider ) do:
                ActivePage . Visible := false
                Visible := false
                TabsControl . Visible := false
                Splitter . Visible := false
    else:
        en := Assigned ( ActivePage )
        // Show content page
        if en then:
            with TChmContentProvider ( ActivePage . ContentProvider ) do:
                ActivePage . Visible := true
                Visible := true
                TabsControl . Visible := true
                Splitter . Visible := true
                ActivateProvider

    MiActionsGoBack . Enabled := en
    MiActionsGoForward . Enabled := en
    MiActionsGoHome . Enabled := en
    MiActionsIndex . Enabled := en
    MiActionsTOC . Enabled := en
    MiActionsSearch . Enabled := en

    HomeBttn . Enabled := en
    BackBttn . Enabled := en
    ForwardBttn . Enabled := en
    FileMenuCloseItem . Enabled := en
    ViewMenuContents . Enabled := en

    if en and not ( csDestroying in ActivePage . ComponentState ) then:
        Caption := Format ( slhelp_LHelp2 , [ ActivePage . fContentProvider . Title ] )
    else:
        Caption := slhelp_LHelp

procedure THelpForm . ShowError ( AError : String ):
    ShowMessage ( AError )

procedure THelpForm . BeginUpdate:
    var
        Tab : TContentTab
        i : Integer
    Inc ( fUpdateCount )
    //WriteLn(Format('>> fUpdateCount:=%d',[fUpdateCount]));
    for i := 0 to PageControl . PageCount - 1 do:
        Tab := TContentTab ( PageControl . Pages [ I ] )
        Tab . ContentProvider . BeginUpdate

procedure THelpForm . EndUpdate:
    var
        Tab : TContentTab
        i : Integer
    Dec ( fUpdateCount )
    if fUpdateCount < 0 then:
        fUpdateCount := 0
    //WriteLn(Format('<< fUpdateCount:=%d',[fUpdateCount ]));
    for i := 0 to PageControl . PageCount - 1 do:
        Tab := TContentTab ( PageControl . Pages [ I ] )
        Tab . ContentProvider . EndUpdate

procedure THelpForm . ShowApp ( ):
    if fHide then:
        Exit
    fMustClose := false
    Application . Restore
    Application . BringToFront
    MiActionsTOCClick ( Nil )
    // Go to TOC TreeView.
{
procedure THelpForm.DoShowContent(Sender: Tobject);
begin
  ShowApp();
end;
}

{ TContentTab }

constructor TContentTab . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

destructor TContentTab . Destroy:
    fContentProvider . Free
    inherited Destroy

finalization
if IPCServer <> nil then:
    FreeAndNil ( IPCServer )
if IPCClient <> nil then:
    FreeAndNil ( IPCClient )
end.
