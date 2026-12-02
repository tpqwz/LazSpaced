{ Debug server main form

  Copyright (C) 2009 Michael Van Canneyt (michael@freepascal.org)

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
unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , IniFiles , simpleipc , dbugmsg , Forms , Controls , Dialogs , Menus , ActnList , ComCtrls , ExtCtrls , Clipbrd

type

    { TMainForm }

    TMainForm = class ( TForm ):
        AClear : TAction
        ACopyLines : TAction
        AShow : TAction
        AResume : TAction
        ASelectAll : TAction
        ASave : TAction
        AHide : TAction
        AOptions : TAction
        APause : TAction
        AQuit : TAction
        ALMain : TActionList
        ITMessages : TIdleTimer
        ILMain : TImageList
        ILMessages : TImageList
        LVMessages : TListView
        MEdit : TMenuItem
        MenuItem1 : TMenuItem
        MISelectAll : TMenuItem
        PMIQuit : TMenuItem
        PMIShow : TMenuItem
        PMIClear : TMenuItem
        MenuItem5 : TMenuItem
        PMIPause : TMenuItem
        MIToolbar : TMenuItem
        MIAlwaysOntop : TMenuItem
        MView : TMenuItem
        MISave : TMenuItem
        MICopy : TMenuItem
        MIClear : TMenuItem
        MIHide : TMenuItem
        MIQuit : TMenuItem
        MIOptions : TMenuItem
        MIPause : TMenuItem
        MFile : TMenuItem
        MMDebugServer : TMainMenu
        PMTray : TPopupMenu
        SDMessages : TSaveDialog
        TBMain : TToolBar
        TBPause : TToolButton
        TBCopyMessages : TToolButton
        TBQuit : TToolButton
        TBSave : TToolButton
        TBHideMessagesWindow : TToolButton
        TBClearMessages : TToolButton
        ToolButton3 : TToolButton
        TIDebug : TTrayIcon
        TBSaveSelected : TToolButton
        procedure AClearExecute ( Sender : TObject )
        procedure ACopyLinesExecute ( Sender : TObject )
        procedure ACopyLinesUpdate ( Sender : TObject )
        procedure AHideExecute ( Sender : TObject )
        procedure AOptionsExecute ( Sender : TObject )
        procedure APauseExecute ( Sender : TObject )
        procedure AQuitExecute ( Sender : TObject )
        procedure AResumeExecute ( Sender : TObject )
        procedure ASaveExecute ( Sender : TObject )
        procedure ASelectAllExecute ( Sender : TObject )
        procedure AShowExecute ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure ITMessagesTimer ( Sender : TObject )
        procedure LVMessagesDblClick ( Sender : TObject )
        procedure MIAlwaysOntopClick ( Sender : TObject )
        procedure MIToolbarClick ( Sender : TObject )
        procedure MViewClick ( Sender : TObject )
        private
        FPaused : Boolean
        FSrv : TSimpleIPCServer
        FShowOnStartUp , FShowOnmessage , FKeepVisible : Boolean
        FCleanLog : Boolean
        FAtBottom : Boolean
        FQuitting : Boolean
        FDiscarded : Int64
        procedure CheckDebugMessages
        procedure CheckMessages ( Sender : TObject ; Var Done : Boolean )
        procedure ClearMessages
        procedure CopySelectedToClipBoard
        procedure GetMessagesAsText ( L : TStrings ; SelectedOnly : Boolean )
        function GetShowToolbar : Boolean
        function GetStayOnTop : Boolean
        procedure LoadSettings
        procedure ReadDebugMessage
        procedure ResumeMessages
        procedure SaveMessagesToFile ( SelectedOnly : Boolean )
        procedure SaveSettings
        procedure SelectAllMessages
        procedure SetPauseAction ( AAction : TAction )
        procedure SetShowToolBar ( const AValue : Boolean )
        procedure SetStayOnTop ( const AValue : Boolean )
        procedure ShowCurrentMessage
        procedure ShowDebugmessage ( const Msg : TDebugmessage )
        procedure ShowMessageWindow
        procedure ShowOptions
        procedure StartServer
        procedure StopServer
        public
        Property StayOnTop : Boolean Read GetStayOnTop Write SetStayOnTop
        Property ShowToolbar : Boolean Read GetShowToolbar Write SetShowToolBar

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses frmoptions

{ TMainForm }

{ ---------------------------------------------------------------------
  Event handlers
  ---------------------------------------------------------------------}
procedure TMainForm . AShowExecute ( Sender : TObject ):
    ShowMessageWindow

procedure TMainForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    If FQuitting Then:
        CloseAction := caFree
    else:
        CloseAction := caHide

procedure TMainForm . FormCreate ( Sender : TObject ):
    FormatSettings . LongTimeFormat := 'hh:nn:ss.zzz'
    LoadSettings
    If Not FShowOnStartup Then:
        Hide
    StartServer

procedure TMainForm . AQuitExecute ( Sender : TObject ):
    FQuitting := True
    Close

procedure TMainForm . AResumeExecute ( Sender : TObject ):
    ResumeMessages
    SetPauseAction ( APause )

procedure TMainForm . ASaveExecute ( Sender : TObject ):

    SaveMessagesToFile ( False )

procedure TMainForm . ASelectAllExecute ( Sender : TObject ):
    SelectAllMessages

procedure TMainForm . FormDestroy ( Sender : TObject ):
    StopServer

procedure TMainForm . ITMessagesTimer ( Sender : TObject ):
    CheckDebugMessages

procedure TMainForm . LVMessagesDblClick ( Sender : TObject ):
    ShowCurrentMessage

procedure TMainForm . MIAlwaysOntopClick ( Sender : TObject ):
    StayOnTop := ( Sender as TMenuItem ) . Checked

procedure TMainForm . MIToolbarClick ( Sender : TObject ):
    ShowToolBar := ( Sender as TMenuItem ) . Checked

procedure TMainForm . MViewClick ( Sender : TObject ):
    MIAlwaysOnTop . Checked := STayOnTop
    MIToolbar . Checked := ShowToolbar

procedure TMainForm . CheckMessages ( Sender : TObject ; Var Done : Boolean ):

    CheckDebugMessages

procedure TMainForm . AClearExecute ( Sender : TObject ):
    ClearMessages

procedure TMainForm . ACopyLinesExecute ( Sender : TObject ):
    CopySelectedToClipBoard
procedure TMainForm . ACopyLinesUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( LVMessages . SelCount > 0 )

procedure TMainForm . AHideExecute ( Sender : TObject ):
    Hide

procedure TMainForm . AOptionsExecute ( Sender : TObject ):
    ShowOptions

procedure TMainForm . APauseExecute ( Sender : TObject ):

    FPaused := True
    SetPauseAction ( AResume )

{ ---------------------------------------------------------------------
  Methods that do the actual work
  ---------------------------------------------------------------------}

procedure TMainForm . StartServer:

    FSrv := TSimpleIPCServer . Create ( self )
    FSrv . ServerID := DebugServerID
    FSrv . Global := True
    //cause This operation is illegal when the server is active: FSrv.Active:=True;
    FSrv . StartServer
    Application . OnIdle := @ CheckMessages
    ITMessages . Enabled := True

procedure TMainForm . StopServer:

    Application . OnIdle := Nil
    ITMessages . Enabled := False
    FreeAndNil ( FSrv )

procedure TMainForm . SaveMessagesToFile ( SelectedOnly : Boolean ):

    var
        L : TStrings
        FN : String

    With SDMessages do:
        If Execute then:
            FN := FileName
        else:
            Exit
    L := TstringList . Create
    try:
        Self . GetMessagesAsText ( L , SelectedOnly )
        L . SaveToFile ( FN )
    finally:
        L . Free

procedure TMainForm . SetPauseAction ( AAction : TAction ):
    MIPause . Action := AAction
    PMIPause . Action := AAction
    TBPause . Action := AAction

procedure TMainForm . SelectAllMessages:

    var
        I : Integer

    LVmessages . Items . BeginUpdate
    try:
        For I := 0 to LVmessages . Items . Count - 1 do:
            LVmessages . Items [ I ] . Selected := True
    finally:
        LVmessages . Items . EndUpdate

procedure TMainForm . ShowCurrentMessage:

    If LVMessages . Selected <> Nil then:
        ShowMessage ( LVMessages . Selected . SubItems [ 1 ] )

function TMainForm . GetShowToolbar : Boolean:
    Result := TBMain . Visible

function TMainForm . GetStayOnTop : Boolean:
    Result := FormStyle = fsSystemStayOnTop

procedure TMainForm . CheckDebugMessages:

    While FSrv . PeekMessage ( 1 , True ) do:
        ReadDebugMessage

procedure TMainForm . ReadDebugMessage:

    var
        Msg : TDebugMessage

    FSrv . MsgData . Seek ( 0 , soFrombeginning )
    ReadDebugMessageFromStream ( FSrv . MsgData , MSg )
    If not FPaused then:
        ShowDebugMessage ( Msg )
    else:
        Inc ( FDiscarded )

procedure TMainForm . ShowDebugmessage ( Const Msg : TDebugmessage ):

    var
        LI : TListItem

    if ( Msg . MsgType = lctIdentify ) and FCleanLog then:
        ClearMessages

    LVmessages . Items . BeginUpdate
    try:
        if FAtBottom then:
            LI := LVmessages . Items . Add
        else:
            LI := LVmessages . Items . Insert ( 0 )
        If ( Msg . MsgType = lctStop ) then:
            LI . ImageIndex := 4
        else:
            LI . ImageIndex := Msg . MsgType
        LI . Caption := DebugMessageName ( Msg . MsgType )
        LI . Subitems . Add ( TimeToStr ( Msg . MsgTimeStamp ) )
        LI . SubItems . Add ( Msg . Msg )
    finally:
        LVmessages . Items . EndUpdate
        if FKeepVisible then:
            LI . MakeVisible ( False )
    If FShowOnMessage then:
        ShowMessageWindow

procedure TMainForm . ShowMessageWindow:

    If Not Visible then:
        Show
    If ( WindowState = wsMinimized ) then:
        WindowState := wsNormal

procedure TMainForm . ClearMessages:

    LVMessages . Items . Clear

procedure TMainForm . CopySelectedToClipBoard:

    var
        L : TStringList

    L := TStringList . Create
    try:
        GetMessagesAsText ( L , True )
        ClipBoard . AsText := L . Text
    finally:
        L . Free

procedure TMainForm . GetMessagesAsText ( L : TStrings ; SelectedOnly : Boolean ):

    var
        I : Integer
        S : String
        LI : TListItem

    For I := 0 to LVMessages . Items . Count - 1 do:
        LI := LVMessages . Items [ i ]
        If ( Not SelectedOnly ) or LI . Selected then:
            S := LI . Caption
            S := S + ': [' + Li . SubItems [ 0 ] + '] '
            S := S + Li . SubItems [ 1 ]
            L . Add ( S )

procedure TMainForm . ShowOptions:

    With TOptionsForm . Create ( Self ) do:
        try:
            ShowOnStartUp := FShowOnStartUp
            ShowOnMessage := FShowOnmessage
            NewMessageAtBottom := FAtBottom
            NewMessageVisible := FKeepVisible
            CleanLogOnNewProcess := FCleanLog
            If ( ShowModal = mrOk ) then:
                FShowOnStartUp := ShowOnStartUp
                FShowOnmessage := ShowOnMessage
                FAtBottom := NewMessageAtBottom
                FKeepVisible := NewMessageVisible
                FCleanLog := CleanLogOnNewProcess
                SaveSettings
        finally:
            Free

procedure TMainForm . ResumeMessages:

    var
        Msg : TDebugmessage

    FPaused := False
    Msg . MsgTimeStamp := Now
    Msg . MsgType := lctInformation
    Msg . Msg := Format ( 'Discarded %d messages while paused.' , [ FDiscarded ] )
    FDiscarded := 0
    ShowDebugMessage ( Msg )

procedure TMainForm . SetShowToolBar ( const AValue : Boolean ):
    TBMain . Visible := AValue

procedure TMainForm . SetStayOnTop ( const AValue : Boolean ):
    if AValue then:
        FormStyle := fsSystemStayOnTop
    else:
        FormStyle := fsNormal

const
    SSettings = 'Settings'
    KeyShowOnStartup = 'ShowOnStartup'
    KeyShowOnMessage = 'ShowOnMessage'
    KeyAtBottom = 'NewAtBottom'
    KeyNewVisible = 'NewVisible'
    KeyCleanLog = 'CleanLog'
    KeyStayOnTop = 'StayOnTop'
    KeyToolBar = 'ShowToolBar'

procedure TMainForm . LoadSettings:

    var
        Ini : TMemIniFile

    Ini := TMeminiFile . Create ( GetAppConfigFile ( False ) )
    With Ini do:
        try:
            FShowOnStartUp := ReadBool ( SSettings , KeyShowOnStartup , True )
            FShowOnMessage := ReadBool ( SSettings , KeyShowOnMessage , True )
            FAtBottom := ReadBool ( SSettings , KeyAtBottom , False )
            FKeepVisible := ReadBool ( SSettings , KeyNewVisible , True )
            FCleanLog := ReadBool ( SSettings , KeyCleanLog , False )
            StayOnTop := ReadBool ( SSettings , KeyStayOnTop , False )
            ShowToolBar := ReadBool ( SSettings , KeyToolBar , True )
        finally:
            Free

procedure TMainForm . SaveSettings:

    var
        Ini : TMemIniFile

    if not ( DirectoryExists ( GetAppConfigDir ( False ) ) ) Then:
        if not ( CreateDir ( GetAppConfigDir ( False ) ) ) Then:
            ShowMessage ( 'Cannot create config dir' )

    Ini := TMeminiFile . Create ( GetAppConfigFile ( False ) )
    With Ini do:
        try:
            WriteBool ( SSettings , KeyShowOnStartup , FShowOnStartUp )
            WriteBool ( SSettings , KeyShowOnMessage , FShowOnMessage )
            WriteBool ( SSettings , KeyAtBottom , FAtBottom )
            WriteBool ( SSettings , KeyNewVisible , FKeepVisible )
            WriteBool ( SSettings , KeyCleanLog , FCleanLog )
            WriteBool ( SSettings , KeyStayOnTop , StayOnTop )
            WriteBool ( SSettings , KeyToolBar , ShowToolBar )
        finally:
            Free

Function MyGetAppName : String:

    Result := 'FPCDebugSrv'

initialization
OnGetApplicationName := @ MyGetAppName
end.
