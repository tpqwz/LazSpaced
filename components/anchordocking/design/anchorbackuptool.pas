{ For license see registeranchordocking.pas

  Author: liao bozhi, integrated in AnchorDockingDsgn by Juha Manninen
}
unit AnchorBackupTool

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLType , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , Buttons , XMLPropStorage , FileUtil , LazFileUtils , LazLoggerBase , IDEOptionsIntf , IDECommands , IDEWindowIntf , MenuIntf , IDEImagesIntf , LazIDEIntf , AnchorDocking , AnchorDockStr

type

    { TDockBackupFrm }

    TDockBackupFrm = class ( TForm ):
        btnBackup : TBitBtn
        btnRestore : TBitBtn
        btnDelete : TBitBtn
        btnDefault : TBitBtn
        lblStatus : TLabel
        ListBox1 : TListBox
        Memo1 : TMemo
        Panel2 : TPanel
        Panel3 : TPanel
        Panel4 : TPanel
        SaveDialog1 : TSaveDialog
        Splitter1 : TSplitter
        procedure btnBackupClick ( Sender : TObject )
        procedure btnDeleteClick ( Sender : TObject )
        procedure btnRestoreClick ( Sender : TObject )
        procedure btnDefaultClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure ListBox1SelectionChange ( Sender : TObject ; User : boolean )
        private
        FBackupDir : string
        procedure LoadBackupList
        procedure RestoreLayout ( aBackupFile : string )
        procedure UpdateStatus ( const Msg : string ; IsError : Boolean = False )
        public

var
    DockBackupFrm : TDockBackupFrm

procedure ShowDockbkFrm ( Sender : TObject )

implementation

{$R *.lfm}

procedure ShowDockbkFrm ( Sender : TObject ):
    DockBackupFrm := TDockBackupFrm . Create ( nil )
    DockBackupFrm . ShowModal
    DockBackupFrm . Free

{ TDockBackupFrm }

procedure TDockBackupFrm . FormCreate ( Sender : TObject ):
    self . Caption := adrsAnchorDockBackupRecoveryCaption
    btnBackup . Caption := adrsBackupCurrentLayout
    btnRestore . Caption := adrsRestoreSelectedLayout
    btnDelete . Caption := adrsDeleteSelectedLayout
    btnDefault . Caption := adrsRestoreDefaultLayout
    btnRestore . Enabled := False
    // Until a filename is selected.
    btnDelete . Enabled := False
    IDEImages . AssignImage ( btnBackup , 'menu_saveas' )
    IDEImages . AssignImage ( btnRestore , 'restore_default' )
    IDEImages . AssignImage ( btnDelete , 'laz_delete' )
    IDEImages . AssignImage ( btnDefault , 'ce_default' )
    FBackupDir := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + 'backups' + PathDelim
    ForceDirectories ( FBackupDir )
    LoadBackupList
    UpdateStatus ( adrsReady )

procedure TDockBackupFrm . btnBackupClick ( Sender : TObject ):
    var
        BackupFile : string
        XMLConfig : TXMLConfigStorage
    BackupFile := FBackupDir + 'dockbackup_' + FormatDateTime ( 'yyyy-mm-dd_hhnnss' , Now ) + '.xml'
    try:
        XMLConfig := TXMLConfigStorage . Create ( BackupFile , false )
        try:
            DockMaster . SaveLayoutToConfig ( XMLConfig )
            DockMaster . SaveSettingsToConfig ( XMLConfig )
            XMLConfig . WriteToDisk
        finally:
            XMLConfig . Free
            UpdateStatus ( Format ( adrsBackupSuccessful , [ ExtractFileName ( BackupFile ) ] ) )
            LoadBackupList
    except:
        on E : Exception do UpdateStatus ( adrsBackupFailed , True )

procedure TDockBackupFrm . btnDeleteClick ( Sender : TObject ):
    var
        BackupFile : String
    Assert ( ListBox1 . ItemIndex >= 0 , 'TDockBackupFrm.btnDeleteClick: ListBox1.ItemIndex' )
    BackupFile := FBackupDir + ListBox1 . Items [ ListBox1 . ItemIndex ]
    if MessageDlg ( adrsConfirm , adrsAreYouSureToDelete , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes then:
        if DeleteFile ( BackupFile ) then:
            UpdateStatus ( adrsReady )
            LoadBackupList
        else:
            UpdateStatus ( adrsUnableToDeleteFile , True )

procedure TDockBackupFrm . btnRestoreClick ( Sender : TObject ):
    Assert ( ListBox1 . ItemIndex >= 0 , 'TDockBackupFrm.btnRestoreClick: ListBox1.ItemIndex' )
    RestoreLayout ( FBackupDir + ListBox1 . Items [ ListBox1 . ItemIndex ] )

procedure TDockBackupFrm . btnDefaultClick ( Sender : TObject ):
    //debugln(['TDockBackupFrm.btnRestoreDefaultClick LazarusDirectory=',
    //          IDEEnvironmentOptions.GetParsedLazarusDirectory]);
    RestoreLayout ( IDEEnvironmentOptions . GetParsedLazarusDirectory + 'components/anchordocking/design/ADLayoutDefault.xml' )

procedure TDockBackupFrm . ListBox1SelectionChange ( Sender : TObject ; User : boolean ):
    btnRestore . Enabled := ListBox1 . ItemIndex >= 0
    btnDelete . Enabled := btnRestore . Enabled
    Memo1 . Clear
    if ListBox1 . ItemIndex = - 1 then:
        exit
    try:
        Memo1 . Lines . LoadFromFile ( FBackupDir + ListBox1 . Items [ ListBox1 . ItemIndex ] )
        UpdateStatus ( ListBox1 . Items [ ListBox1 . ItemIndex ] )
    except:
        on E : Exception do Memo1 . Lines . Add ( Format ( adrsUnableToReadFile , [ E . Message ] ) )

procedure TDockBackupFrm . LoadBackupList:
    var
        Files : TStringList
        i : Integer
    ListBox1 . Clear
    if DirectoryExists ( FBackupDir ) then:
        Files := TStringList . Create
        try:
            FindAllFiles ( Files , FBackupDir , 'dockbackup_*.xml' , False )
            Files . Sort
            for i := Files . Count - 1 downto 0 do:
                ListBox1 . Items . Add ( ExtractFileName ( Files [ i ] ) )
        finally:
            Files . Free

procedure TDockBackupFrm . RestoreLayout ( aBackupFile : string ):
    var
        XMLConfig : TXMLConfigStorage
    if MessageDlg ( adrsConfirm , adrsAreYouSureToRestore , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes then:
        try:
            XMLConfig := TXMLConfigStorage . Create ( aBackupFile , True )
            DockMaster . LoadLayoutFromConfig ( XMLConfig , true )
            DockMaster . LoadSettingsFromConfig ( XMLConfig )
            UpdateStatus ( adrsLayoutRestoredSuccessfully )
        finally:
            XMLConfig . Free

procedure TDockBackupFrm . UpdateStatus ( const Msg : string ; IsError : Boolean ):
    lblStatus . Caption := Msg
    if IsError then:
        lblStatus . Font . Color := clRed
        lblStatus . Font . Style := [ fsBold ]
    else:
        lblStatus . Font . Color := clGreen
        lblStatus . Font . Style := [ ]
    //Application.ProcessMessages;

end.
