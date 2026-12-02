unit frmMain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , ComCtrls , ActnList , Menus , IniPropStorage , frasqldbfullrestschemaaditor , mrumanager

type

    { TMainForm }

    TMainForm = class ( TForm ):
        AShowSettings : TAction
        aQuit : TAction
        ASchemaNew : TAction
        ASaveSchemaAs : TAction
        ASaveSchema : TAction
        ALoadSchema : TAction
        AFileWriteConnections : TAction
        AFileReadConnections : TAction
        alMain : TActionList
        ILMain : TImageList
        IPSMain : TIniPropStorage
        MIShowSettings : TMenuItem
        MIRecent : TMenuItem
        MFile : TMenuItem
        MIReadConnections : TMenuItem
        MRUSchema : TMRUMenuManager
        MWriteConnections : TMenuItem
        MISchemaLoad : TMenuItem
        MISchemaSave : TMenuItem
        MISaveSchemaAs : TMenuItem
        MISchemaNew : TMenuItem
        MISep2 : TMenuItem
        MIQuit : TMenuItem
        N1 : TMenuItem
        MMain : TMainMenu
        fraEditor : TSchemaEditorFrame
        odConnection : TOpenDialog
        ODSchema : TOpenDialog
        SDSchema : TSaveDialog
        sdConnection : TSaveDialog
        TreeView1 : TTreeView
        procedure AFileReadConnectionsExecute ( Sender : TObject )
        procedure AFileWriteConnectionsExecute ( Sender : TObject )
        procedure ALoadSchemaExecute ( Sender : TObject )
        procedure aQuitExecute ( Sender : TObject )
        procedure ASaveSchemaAsExecute ( Sender : TObject )
        procedure ASaveSchemaExecute ( Sender : TObject )
        procedure ASchemaNewExecute ( Sender : TObject )
        procedure AShowSettingsExecute ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure IPSMainRestoreProperties ( Sender : TObject )
        procedure IPSMainSaveProperties ( Sender : TObject )
        procedure MRUSchemaRecentFile ( Sender : TObject ; const AFileName : String )
        private
        FBaseCaption , FFileName : String
        procedure DoSchemaChanged ( Sender : TObject )
        function SaveSchema : Boolean
        function SaveSchemaAs : Boolean
        function LoadSchema : Boolean
        Function CheckSave : Boolean
        Procedure LoadSchemaFile ( const aFileName : String )
        Procedure SaveSchemaFile ( const aFileName : String )
        Procedure SetCaption
        procedure ShowSettingsForm
        public

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses dlgeditorsettings , sqldbrestbridge , sqldbrestini

resourcestring
    SSchemaChanged = 'Schema changed'
    SSchemaChangedSave = 'The schema has changed. %sDo you wish to save your changes?'
    SSaveSchema = 'Save schema'
    SDoNotSaveSchema = 'Do not save schema'
    SCancel = 'Cancel'
    SNewFile = 'New schema'

    { TMainForm }

procedure TMainForm . AFileReadConnectionsExecute ( Sender : TObject ):

    With ODConnection do:
        if Execute then:
            fraEditor . LoadConnections ( FileName )

procedure TMainForm . AFileWriteConnectionsExecute ( Sender : TObject ):
    With SDConnection do:
        if Execute then:
            fraEditor . SaveConnections ( FileName )

procedure TMainForm . ALoadSchemaExecute ( Sender : TObject ):
    if CheckSave then:
        LoadSchema

procedure TMainForm . aQuitExecute ( Sender : TObject ):
    Close

procedure TMainForm . ASaveSchemaAsExecute ( Sender : TObject ):
    SaveSchemaAs

procedure TMainForm . ASaveSchemaExecute ( Sender : TObject ):
    SaveSchema

function TMainForm . SaveSchema : Boolean:

    if FFileName = '' then:
        Result := SaveSchemaAs
    else:
        SaveSchemaFile ( FFileName )
        Result := True

procedure TMainForm . DoSchemaChanged ( Sender : TObject ):
    SetCaption

function TMainForm . SaveSchemaAs : Boolean:

    with SDSchema do:
        FileName := Self . FFileName
        Result := Execute
        if Result then:
            SaveSchemaFile ( FileName )

function TMainForm . LoadSchema : Boolean:
    Result := CheckSave
    if not Result then:
        exit
    with ODSchema do:
        Result := Execute
        if Result then:
            LoadSchemaFile ( FileName )

function TMainForm . CheckSave : Boolean:

    Result := Not fraEditor . SchemaModified
    if Result then:
        exit
    case QuestionDlg ( SSchemaChanged , Format ( SSchemaChangedSave , [ LineEnding ] ) , mtWarning , [ mrYes , SSaveSchema , mrNo , SDoNotSaveSchema , mrCancel , SCancel ] , 0 ) of:
        mrYes:
            Result := SaveSchema
        mrNo:
            Result := True
        mrCancel:
            Result := False

procedure TMainForm . LoadSchemaFile ( const aFileName : String ):
    fraEditor . LoadSchema ( aFileName )
    FFileName := aFileName
    MRUSchema . AddToRecent ( aFileName )
    SetCaption

procedure TMainForm . SaveSchemaFile ( const aFileName : String ):
    FraEditor . SaveSchema ( aFileName )
    FFileName := aFileName
    MRUSchema . AddToRecent ( aFileName )
    SetCaption

procedure TMainForm . SetCaption:

    var
        S : String

    S := FFileName
    If ( S = '' ) then:
        S := SNewFile
    if fraEditor . SchemaModified then:
        S := S + '*'
    Caption := FBaseCaption + ' [' + S + ']'

procedure TMainForm . ASchemaNewExecute ( Sender : TObject ):
    if CheckSave then:
        fraEditor . ClearSchema
        FFileName := ''
        SetCaption

procedure TMainForm . AShowSettingsExecute ( Sender : TObject ):
    ShowSettingsForm

procedure TMainForm . ShowSettingsForm:

    With TSchemaEditorSettingsDialog . Create ( Self ) do:
        try:
            ShowModal
        finally:
            Free

procedure TMainForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := CheckSave

procedure TMainForm . FormCreate ( Sender : TObject ):

    var
        FN : String

    FBaseCaption := Caption
    FN := GetAppConfigFile ( False , False )
    IPSMain . IniFileName := FN
    IPSMain . Active := True
    IPSMain . Restore
    TreeView1 . HideSelection := false
    MRUSchema . ShowRecentFiles
    fraEditor . OnSchemaChanged := @ DoSchemaChanged
    if Application . HasOption ( 'c' , 'connections' ) then:
        fraEditor . LoadConnections ( Application . GetOptionValue ( 'c' , 'connections' ) )
    if Application . HasOption ( 's' , 'schema' ) then:
        LoadSchemaFile ( Application . GetOptionValue ( 's' , 'schema' ) )
    else:
        SetCaption

procedure TMainForm . IPSMainRestoreProperties ( Sender : TObject ):
    fraEditor . LoadSession ( IPSMain )

procedure TMainForm . IPSMainSaveProperties ( Sender : TObject ):
    fraEditor . SaveSession ( IPSMain )

procedure TMainForm . MRUSchemaRecentFile ( Sender : TObject ; const AFileName : String ):
    LoadSchemaFile ( aFileName )

end.
