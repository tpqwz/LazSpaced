{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************
}

unit frmmain

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// LazDataDesktop
uses Classes , SysUtils , fpdatadict , Forms , Controls , Dialogs , Menus , ActnList , StdActns , ComCtrls , ExtCtrls , IniPropStorage , LCLType , LCLProc , FileUtil , LazFileUtils , LazUTF8 , Translations , dmImages , dicteditor , fraconnection , ddfiles , lazdatadeskstr

type
    TEngineMenuItem = Class ( TMenuItem ):
        public
        FEngineName : String

    TNewConnectionMenuItem = Class ( TEngineMenuItem )
    TImportMenuItem = Class ( TEngineMenuItem )

    TRecentImportMenuItem = Class ( TMenuItem ):
        public
        FRecentConnection : TRecentConnection

    { TMainForm }

    TMainForm = class ( TForm ):
        AClose : TAction
        ACloseAll : TAction
        ACopyConnection : TAction
        ACreateCode : TAction
        AAddSequence : TAction
        AAddForeignKey : TAction
        AAddDomain : TAction
        ADeleteRecentDataDict : TAction
        AOpenRecentDatadict : TAction
        AOpenConnection : TAction
        ANewIndex : TAction
        ADeleteConnection : TAction
        ANewConnection : TAction
        ASaveAs : TAction
        AGenerateSQL : TAction
        ADeleteObject : TAction
        ANewField : TAction
        ANewTable : TAction
        AOpen : TAction
        AExit : TAction
        ANew : TAction
        ASave : TAction
        ALMain : TActionList
        ACopy : TEditCopy
        ACut : TEditCut
        APaste : TEditPaste
        LVConnections : TListView
        LVDicts : TListView
        MenuItem10 : TMenuItem
        PMIDeleteDataDictA : TMenuItem
        PMINewDataDictA : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        MenuItem5 : TMenuItem
        MenuItem6 : TMenuItem
        MenuItem7 : TMenuItem
        MenuItem8 : TMenuItem
        PMIOpenDataDictA : TMenuItem
        MIListView : TMenuItem
        MView : TMenuItem
        MICreateCode : TMenuItem
        PCItems : TPageControl
        PMIDeleteConnectionA : TMenuItem
        PMINewConnection : TMenuItem
        PMINewConnectionA : TMenuItem
        PMINewDataDict : TMenuItem
        PMIOpenConnectionA : TMenuItem
        PMIOpenDataDict : TMenuItem
        MIDeleteRecentConnection : TMenuItem
        MIOpenRecentConnection : TMenuItem
        PMIDeleteConnection : TMenuItem
        PMIOpenConnection : TMenuItem
        MINewConnection : TMenuItem
        MIConnection : TMenuItem
        MISaveAs : TMenuItem
        MIGenerateSQL : TMenuItem
        MIDDSep3 : TMenuItem
        MIDeleteTable : TMenuItem
        MIDDSep2 : TMenuItem
        MINewField : TMenuItem
        MIDDSep : TMenuItem
        MINewTable : TMenuItem
        MICloseAll : TMenuItem
        MIClose : TMenuItem
        MICloseSep : TMenuItem
        MIPaste : TMenuItem
        MICut : TMenuItem
        MIImport : TMenuItem
        MIDataDict : TMenuItem
        PMRecentConnections : TPopupMenu
        PMDataDict : TPopupMenu
        PMAll : TPopupMenu
        PStatus : TPanel
        PStatusText : TPanel
        PBSTatus : TProgressBar
        PSMain : TIniPropStorage
        MainMenu1 : TMainMenu
        MenuItem1 : TMenuItem
        MIExit : TMenuItem
        MISep : TMenuItem
        MISave : TMenuItem
        MIOpen : TMenuItem
        MFIle : TMenuItem
        ODDD : TOpenDialog
        PCRecent : TPageControl
        SDDD : TSaveDialog
        SRecent : TSplitter
        ToolButton10 : TToolButton
        ToolButton9 : TToolButton
        TSAll : TTabSheet
        TBAddIndex : TToolButton
        TBCreateCode : TToolButton
        TBAddSequence : TToolButton
        ToolButton4 : TToolButton
        ToolButton5 : TToolButton
        ToolButton6 : TToolButton
        ToolButton7 : TToolButton
        ToolButton8 : TToolButton
        TVAll : TTreeView
        TSConnections : TTabSheet
        ToolButton1 : TToolButton
        TBNewTable : TToolButton
        TBNewField : TToolButton
        ToolButton2 : TToolButton
        TBDeleteTable : TToolButton
        ToolButton3 : TToolButton
        TBGenerateSQL : TToolButton
        TSRecent : TTabSheet
        TBMain : TToolBar
        TBSave : TToolButton
        TBOPen : TToolButton
        TBNew : TToolButton
        procedure AAddDomainExecute ( Sender : TObject )
        procedure AAddDomainUpdate ( Sender : TObject )
        procedure AAddForeignKeyExecute ( Sender : TObject )
        procedure AAddForeignKeyUpdate ( Sender : TObject )
        procedure AAddSequenceExecute ( Sender : TObject )
        procedure AAddSequenceUpdate ( Sender : TObject )
        procedure ACloseAllExecute ( Sender : TObject )
        procedure ACloseExecute ( Sender : TObject )
        procedure ACreateCodeExecute ( Sender : TObject )
        procedure ACreateCodeUpdate ( Sender : TObject )
        procedure ADeleteConnectionExecute ( Sender : TObject )
        procedure ADeleteObjectExecute ( Sender : TObject )
        procedure ADeleteObjectUpdate ( Sender : TObject )
        procedure ADeleteRecentDataDictExecute ( Sender : TObject )
        procedure AExitExecute ( Sender : TObject )
        procedure AGenerateSQLExecute ( Sender : TObject )
        procedure AllowSQL ( Sender : TObject )
        procedure ANewConnectionExecute ( Sender : TObject )
        procedure ANewExecute ( Sender : TObject )
        procedure ANewFieldExecute ( Sender : TObject )
        procedure ANewFieldUpdate ( Sender : TObject )
        procedure ANewIndexExecute ( Sender : TObject )
        procedure ANewIndexUpdate ( Sender : TObject )
        procedure ANewTableExecute ( Sender : TObject )
        procedure HaveDataDict ( Sender : TObject )
        procedure AOpenExecute ( Sender : TObject )
        procedure ASaveExecute ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure HaveConnection ( Sender : TObject )
        procedure HaveDDEditor ( Sender : TObject )
        procedure HaveRecentConnection ( Sender : TObject )
        procedure HaveRecentDataDict ( Sender : TObject )
        procedure HaveTabs ( Sender : TObject )
        procedure HaveTab ( Sender : TObject )
        procedure HaveTables ( Sender : TObject )
        procedure MIListViewClick ( Sender : TObject )
        procedure OpenRecentConnection ( Sender : TObject )
        procedure LVConnectionsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure OpenRecentDatadict ( Sender : TObject )
        procedure LVDictsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure MIDataDictClick ( Sender : TObject )
        procedure DoCloseTabClick ( Sender : TObject )
        procedure PMAllPopup ( Sender : TObject )
        procedure SaveAsExecute ( Sender : TObject )
        procedure TVAllDblClick ( Sender : TObject )
        private
        FTreeIntf : Boolean
        FNRecentConnections : TTreeNode
        FNRecentDictionaries : TTreeNode
        FRecentDicts : TRecentDataDicts
        FRecentConnections : TRecentConnections
        PCDD : TPageControl
        procedure AddRecentConnectionList ( RC : TRecentConnection ; AssumeNew : Boolean )
        procedure AddRecentConnectionTree ( RC : TRecentConnection ; AssumeNew : Boolean )
        procedure CheckParams
        function CloseConnectionEditor ( aTab : TConnectionEditor ) : TModalResult
        function CloseCurrentConnection : TModalResult
        function CloseCurrentTab ( AddCancelClose : Boolean = False ) : TModalResult
        function CloseDataEditor ( DD : TDataDictEditor ; AddCancelClose : Boolean ) : TModalResult
        function CloseTab ( aTab : TTabsheet ; AddCancelClose : Boolean = False ) : TModalResult
        procedure DeleteRecentConnection
        procedure DeleteRecentDataDict
        procedure DoShowNewConnectionTypes ( ParentMenu : TMenuItem )
        procedure DoTestConnection ( Sender : TObject ; const ADriver : String ; Params : TStrings )
        function GetConnectionName ( out AName : String ) : Boolean
        function GetCurrentConnection : TConnectionEditor
        function GetCurrentEditor : TDataDictEditor
        function GetSelectedRecentConnection : TRecentConnection
        function GetSelectedRecentDataDict : TRecentDataDict
        procedure NewConnection ( EngineName : String )
        procedure NewConnection
        procedure OpenConnection ( RC : TRecentConnection )
        procedure RegisterDDEngines
        Function SelectEngineType ( out EngineName : String ) : Boolean
        procedure SetupIntf
        procedure ShowImportRecentconnections
        procedure ShowNewConnectionTypes
        procedure ShowRecentConnections
        Procedure ShowRecentDictionaries
        Procedure ShowDDImports
        Procedure StartStatus
        Procedure StopStatus
        procedure ShowStatus ( Const Msg : String )
        procedure RegisterConnectionCallBacks
        procedure GetDBFDir ( Sender : TObject ; Var ADir : String )
        procedure GetSQLConnectionDlg ( Sender : TObject ; Var AConnection : String )
        Procedure AddRecentDictList ( DF : TRecentDataDict ; AssumeNew : Boolean )
        Procedure AddRecentDictTree ( DF : TRecentDataDict ; AssumeNew : Boolean )
        Function FindLi ( LV : TListView ; RI : TRecentItem ) : TListItem
        function FindTN ( AParent : TTreeNode ; RI : TRecentItem ) : TTreeNode
        procedure ImportClick ( Sender : TObject )
        procedure RecentImportClick ( Sender : TObject )
        procedure NewConnectionClick ( Sender : TObject )
        procedure DoImport ( Const EngineName : String )
        procedure DoImport ( Const EngineName , ConnectionString : String )
        Procedure DoDDEProgress ( Sender : TObject ; Const Msg : String )
        public
        procedure OpenDataDict ( DDF : TRecentDataDict )
        procedure OpenFile ( AFileName : String )
        procedure RaiseEditor ( DDE : TDataDictEditor )
        Procedure SaveCurrentEditor
        Procedure SaveCurrentEditorAs
        Function CloseAllEditors : Boolean
        Function CloseCurrentEditor ( AddCancelClose : Boolean = False ) : TModalResult
        Function NewDataDict : TFPDataDictionary
        Function NewDataEditor : TDataDictEditor
        function NewConnectionEditor ( AName : String ) : TConnectionEditor
        procedure DeleteCurrentObject
        procedure DoNewGlobalObject ( AObjectType : TEditObjectType )
        procedure DoNewTableObject ( AObjectType : TEditObjectType )
        procedure ShowGenerateSQL
        Property CurrentEditor : TDataDictEditor Read GetCurrentEditor
        Property CurrentConnection : TConnectionEditor Read GetCurrentConnection
        Property SelectedRecentConnection : TRecentConnection Read GetSelectedRecentConnection
        Property SelectedRecentDataDict : TRecentDataDict Read GetSelectedRecentDataDict

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses frmselectconnectiontype , reglddfeatures , frmimportdd , frmgeneratesql , fpddsqldb , frmSQLConnect

{ ---------------------------------------------------------------------
  TMainform events
  ---------------------------------------------------------------------}
procedure TMainForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):

    FRecentDicts . Save
    FRecentConnections . Save
    CloseAction := caFree

procedure TMainForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):

    CanClose := True
    If PCDD . PageCount > 2 then:
        PCDD . ActivePageIndex := PCDD . PageCount - 1
        While Canclose and ( CurrentEditor <> Nil ) do:
            CanClose := CloseCurrentEditor ( True ) <> mrCancel

procedure TMainForm . FormCreate ( Sender : TObject ):

    var
        FN : String

    //
    Caption := sld_Lazarusdatabasedesktop
    //
    MFile . Caption := sld_Menufile
    MenuItem2 . Caption := sld_Menuedit
    MIDataDict . Caption := sld_Menudictionary
    MIConnection . Caption := sld_Menuconnections
    MView . Caption := sld_View
    MIImport . Caption := sld_Menudictionaryimport
    MICloseSep . Caption := sld_Separator
    MISep . Caption := sld_Separator
    MIDDSep . Caption := sld_Separator
    MIDDSep2 . Caption := sld_Separator
    MIDDSep3 . Caption := sld_Separator
    MINewConnection . Caption := sld_Actionnewconnection
    PMINewConnection . Caption := sld_Actionnewconnection
    //
    ASave . Caption := sld_Actionsave
    ASave . Hint := sld_ActionsaveH
    ANew . Caption := sld_Actionnew
    ANew . Hint := sld_ActionnewH
    AExit . Caption := sld_Actionexit
    AExit . Hint := sld_ActionexitH
    AOpen . Caption := sld_Actionopen
    AOpen . Hint := sld_ActionopenH
    AClose . Caption := sld_Actionclose
    AClose . Hint := sld_ActioncloseH
    ACloseAll . Caption := sld_Actioncloseall
    ACloseAll . Hint := sld_ActioncloseallH
    ASaveAs . Caption := sld_Actionsaveas
    ASaveAs . Hint := sld_ActionsaveasH
    AOpenRecentDatadict . Caption := sld_Actionopenrecentdatadict
    AOpenRecentDatadict . Hint := sld_ActionopenrecentdatadictH
    ADeleteRecentDataDict . Caption := sld_Actiondeleterecentdatadict
    //
    ACut . Caption := sld_Actioncut
    ACut . Hint := sld_ActioncutH
    ACopy . Caption := sld_Actioncopy
    ACopy . Hint := sld_ActioncopyH
    APaste . Caption := sld_Actionpaste
    APaste . Hint := sld_ActionpasteH
    //
    ANewTable . Caption := sld_Actionnewtable
    ANewTable . Hint := sld_ActionnewtableH
    ANewField . Caption := sld_Actionnewfield
    ANewField . Hint := sld_ActionnewfieldH
    ADeleteObject . Caption := sld_Actiondeleteobject
    ADeleteObject . Hint := sld_ActiondeleteobjectH
    AGenerateSQL . Caption := sld_Actiongeneratesql
    AGenerateSQL . Hint := sld_ActiongeneratesqlH
    ANewIndex . Caption := sld_Actionnewindex
    ANewIndex . Hint := sld_ActionnewindexH
    ACreateCode . Caption := sld_Actioncreatecode
    ACreateCode . Hint := sld_ActioncreatecodeH
    AAddForeignKey . Caption := sld_Actionaddforeignkey
    AAddForeignKey . Hint := sld_ActionaddforeignkeyH
    AAddDomain . Caption := sld_Actionadddomain
    AAddDomain . Hint := sld_ActionadddomainH
    AAddSequence . Caption := sld_Actionaddsequence
    AAddSequence . Hint := sld_ActionaddsequenceH
    //
    ANewConnection . Caption := sld_Actionnewconnection
    ANewConnection . Hint := sld_startnewconnection
    ADeleteConnection . Caption := sld_Actiondeleteconnection
    ACopyConnection . Caption := sld_Actioncopyconnection
    AOpenConnection . Caption := sld_Actionopenconnection
    AOpenConnection . Hint := sld_ActionopenconnectionH
    //
    //
    TSRecent . Caption := sld_Dictionaries
    TSConnections . Caption := sld_Connections
    TSAll . Caption := sld_ConnectionsDictionaries
    LVDicts . Column [ 0 ] . Caption := sld_Recentlv1
    LVDicts . Column [ 1 ] . Caption := sld_Recentlv2
    LVDicts . Column [ 2 ] . Caption := sld_Recentlv3
    LVConnections . Column [ 0 ] . Caption := sld_Connectionlv1
    LVConnections . Column [ 1 ] . Caption := sld_Connectionlv2
    LVConnections . Column [ 2 ] . Caption := sld_Connectionlv3
    LVConnections . Column [ 3 ] . Caption := sld_Connectionlv4
    //
    ODDD . Title := sld_opendatadictionarytitle
    ODDD . Filter := sld_opendatadictionaryfilter
    SDDD . Title := sld_savefileastitle
    SDDD . Filter := sld_savefileasfilter
    //
    MIListView . Caption := sld_LegacyView
    //
    //
    // Register DD engines.
    RegisterDDEngines
    RegisterExportFormats

    // Register standard export formats.
    FRecentDicts := TRecentDataDicts . Create ( TRecentDataDict )
    FRecentConnections := TRecentConnections . Create ( TRecentConnection )
    FN := SysToUTF8 ( GetAppConfigDir ( False ) )
    ForceDirectoriesUTF8 ( FN )
    FN := SysToUTF8 ( GetAppConfigFile ( False ) )
    PSMain . IniFileName := ChangeFileExt ( FN , '.ini' )
    FTreeIntf := PSMain . ReadBoolean ( 'TreeInterface' , True )
    if FTreeIntf then:
        PCRecent . Width := PSMain . ReadInteger ( 'TreeWidth' , PCRecent . Width )
    // We need these 2 in all cases
    FNRecentConnections := TVAll . Items . AddChild ( Nil , sld_Connections )
    FNRecentConnections . ImageIndex := iiConnections
    FNRecentConnections . SelectedIndex := iiConnections
    FNRecentDictionaries := TVAll . Items . AddChild ( Nil , sld_Dictionaries )
    FNRecentDictionaries . ImageIndex := iiDataDict
    FNRecentDictionaries . SelectedIndex := iiDataDict
    SetupIntf
    FRecentDicts . LoadFromFile ( UTF8ToSys ( FN ) , 'RecentDicts' )
    FRecentConnections . LoadFromFile ( UTF8ToSys ( FN ) , 'RecentConnections' )
    ShowRecentDictionaries
    ShowRecentConnections
    ShowDDImports
    ShowNewConnectionTypes
    LVDicts . Columns [ 0 ] . Width := 120
    LVDicts . Columns [ 1 ] . Width := 380
    LVDicts . Columns [ 2 ] . Width := 150
    LVConnections . Column [ 0 ] . Width := 120
    LVConnections . Column [ 1 ] . Width := 120
    LVConnections . Column [ 2 ] . Width := 150
    LVConnections . Column [ 3 ] . Width := 260
    RegisterConnectionCallBacks

procedure TMainForm . SetupIntf:

    TSAll . TabVisible := FTreeIntf
    TSRecent . TabVisible := Not FTreeIntf
    TSConnections . TabVisible := Not FTreeIntf
    if FTreeIntf then:
        PCDD := PCItems
        PCRecent . Align := alLeft
        //PCRecent.Width:=300;
        SRecent . Align := alLeft
        SRecent . Visible := True
        PCItems . Visible := True
        PCItems . Align := alClient
    else:
        PCItems . Align := alRight
        PCItems . Visible := False
        SRecent . Align := alRight
        SRecent . Visible := False
        PCRecent . Align := alClient
        PCDD := PCRecent

procedure TMainForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( FRecentConnections )
    FreeAndNil ( FRecentDicts )
    PSMain . WriteBoolean ( 'TreeInterface' , FTreeIntf )
    if FTreeIntf then:
        PSMain . WriteInteger ( 'TreeWidth' , PCRecent . Width )

procedure TMainForm . FormShow ( Sender : TObject ):
    CheckParams
    if ( FRecentConnections . Count = 0 ) and ( FRecentDicts . Count = 0 ) then:
        case QuestionDlg ( sld_FirstStart , sql_NoConnectionsFound , mtInformation , [ mrOK , sld_startnewdict , mrYes , sld_startnewconnection , mrCancel , sld_startempty ] , 0 ) of:
            mrYes:
                NewConnection
            mrOK:
                NewDataDict

procedure TMainForm . CheckParams:

    var
        S : String
        D : TRecentDatadict
        C : TRecentConnection

    With Application do:
        If HasOption ( 'd' , 'dictionary' ) then:
            S := GetOptionValue ( 'd' , 'dictionary' )
            D := FRecentDicts . FindFromName ( S )
            If ( D <> Nil ) then:
                OpenDataDict ( D )
            else:
                ShowMessage ( Format ( SUnknownDictionary , [ S ] ) )
        else if HasOption ( 'f' , 'filename' ) then:
            S := GetOptionValue ( 'f' , 'filename' )
            If FileExistsUTF8 ( S ) then:
                OpenFile ( S )
        else if HasOption ( 'c' , 'connection' ) then:
            S := GetOptionValue ( 'c' , 'connection' )
            C := FRecentConnections . FindFromName ( S )
            If ( C <> Nil ) then:
                OpenConnection ( C )
            else:
                ShowMessage ( Format ( SUnknownConnection , [ S ] ) )

procedure TMainForm . HaveConnection ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := True

{ ---------------------------------------------------------------------
  Main form auxiliary methods
  ---------------------------------------------------------------------}

procedure TMainForm . RegisterDDEngines:

    RegisterEngines

procedure TMainForm . RegisterConnectionCallBacks:

    var
        L : TStringList

    Procedure MaybeRegisterConnectionStringCallback ( RC : String ; CallBack : TGetConnectionEvent ):

        If L . IndexOf ( Rc ) <> - 1 then:
            RegisterConnectionStringCallback ( RC , Callback )

    L := TStringList . Create
    try:
        GetDictionaryEngineList ( L )
        MaybeRegisterConnectionStringCallback ( 'TDBFDDEngine' , @ GetDBFDir )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMySql40DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMySql41DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMySql5DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMySql51DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMySql55DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMySql56DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMySql57DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBODBCDDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBPOSTGRESQLDDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBFBDDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBSQLite3DDEngine' , @ GetSQLConnectionDlg )
        MaybeRegisterConnectionStringCallback ( 'TSQLDBMSSQLDDEngine' , @ GetSQLConnectionDlg )

    finally:
        L . free

procedure TMainForm . RaiseEditor ( DDE : TDataDictEditor ):

    PCDD . ActivePage := DDE

function TMainForm . GetCurrentEditor : TDataDictEditor:

    var
        TS : TTabSheet

    TS := PCDD . ActivePage
    if TS is TDataDictEditor then:
        Result := TDataDictEditor ( TS )
    else:
        Result := Nil

function TMainForm . GetSelectedRecentConnection : TRecentConnection:

    var
        TN : TTreeNode
        LI : TListItem

    Result := Nil
    if FTreeIntf then:
        TN := TVAll . Selected
        if Assigned ( TN ) AND Assigned ( TN . Data ) AND TObject ( TN . Data ) . InheritsFrom ( TRecentConnection ) then:
            Result := TRecentConnection ( TN . Data )
    else:
        LI := LVConnections . Selected
        if ( LI <> Nil ) and ( LI . Data <> Nil ) then:
            Result := TRecentConnection ( LI . Data )

function TMainForm . GetSelectedRecentDataDict : TRecentDataDict:
    var
        TN : TTreeNode
        LI : TListItem

    Result := Nil
    if FTreeIntf then:
        TN := TVAll . Selected
        if Assigned ( TN ) AND Assigned ( TN . Data ) AND TObject ( TN . Data ) . InheritsFrom ( TRecentDataDict ) then:
            Result := TRecentDataDict ( TN . Data )
    else:
        LI := LVDicts . Selected
        if ( LI <> Nil ) AND ( LI . Data <> Nil ) then:
            Result := TRecentDataDict ( LI . Data )

function TMainForm . GetCurrentConnection : TConnectionEditor:

    var
        TS : TTabSheet

    TS := PCDD . ActivePage
    if TS is TConnectionEditor then:
        Result := TConnectionEditor ( TS )
    else:
        Result := Nil

procedure TMainForm . ShowRecentDictionaries:

    var
        DF : TRecentDataDict
        I : Integer

    LVDicts . Items . Clear
    For I := 0 to FRecentDicts . Count - 1 do:
        DF := FRecentDicts [ i ]
        AddRecentDictList ( DF , True )
        AddRecentDictTree ( DF , True )
    FNRecentDictionaries . Expand ( False )

procedure TMainForm . ShowRecentConnections:

    var
        RC : TRecentConnection
        I : Integer

    LVConnections . Items . Clear
    FNRecentConnections . DeleteChildren
    For I := 0 to FRecentConnections . Count - 1 do:
        RC := FRecentConnections [ i ]
        AddRecentConnectionList ( RC , True )
        AddRecentConnectionTree ( RC , True )
    FNRecentConnections . Expand ( False )

procedure TMainForm . ShowDDImports:

    var
        MI : TImportMenuItem
        L : TStringList
        dd , dt : string
        i : integer
        cap : TFPDDEngineCapabilities

    MIImport . Clear
    L := TStringList . Create
    try:
        L . Sorted := True
        GetDictionaryEngineList ( L )
        For i := 0 to L . Count - 1 do:
            GetDictionaryEngineInfo ( L [ i ] , dd , dt , cap )
            if ecImport in cap then:
                MI := TImportMenuItem . Create ( Self )
                MI . Caption := dt
                MI . FEngineName := L [ i ]
                MI . OnClick := @ ImportClick
                MIImport . Add ( MI )
                // make sure it gets loaded
                PSMain . StoredValue [ L [ i ] ] := ''
        ShowImportRecentconnections
    finally:
        L . Free
    MIImport . Enabled := ( MIImport . Count > 0 )

procedure TMainForm . ShowImportRecentconnections:

    var
        MR : TMenuItem
        MI : TRecentImportMenuItem
        L : TStringList
        dd , dt : string
        i : integer
        cap : TFPDDEngineCapabilities
        RC : TRecentConnection

    If ( FRecentConnections . Count > 0 ) then:
        MR := TMenuItem . Create ( Self )
        MR . Caption := sld_Fromconnection
        MIimport . Insert ( 0 , MR )
        L := TStringList . Create
        try:
            For I := 0 to FRecentConnections . Count - 1 do:
                L . AddObject ( FRecentConnections [ i ] . Name , FRecentConnections [ i ] )
            L . Sort
            For I := 0 to L . Count - 1 do:
                RC := L . Objects [ i ] as TRecentConnection
                GetDictionaryEngineInfo ( RC . EngineName , dd , dt , cap )
                if ( ecImport in cap ) then:
                    MI := TRecentImportMenuItem . Create ( Self )
                    MI . Caption := L [ i ]
                    MI . FRecentConnection := RC
                    MI . OnClick := @ RecentImportClick
                    MR . Add ( MI )
        finally:
            L . Free
    MIImport . Enabled := ( MIImport . Count > 0 )

procedure TMainForm . ShowNewConnectionTypes:

    DoShowNewConnectionTypes ( MINewConnection )
    DoShowNewConnectionTypes ( PMINewConnection )

procedure TMainForm . DoShowNewConnectionTypes ( ParentMenu : TMenuItem ):
    var
        MI : TNewConnectionMenuItem
        L : TStringList
        dd , dt : string
        i : integer
        cap : TFPDDEngineCapabilities

    ParentMenu . Clear
    L := TStringList . Create
    try:
        L . Sorted := True
        GetDictionaryEngineList ( L )
        For i := 0 to L . Count - 1 do:
            GetDictionaryEngineInfo ( L [ i ] , dd , dt , cap )
            MI := TNewConnectionMenuItem . Create ( Self )
            MI . Caption := dt
            MI . FEngineName := L [ i ]
            MI . OnClick := @ NewConnectionClick
            ParentMenu . Add ( MI )
            // make sure it gets loaded
            PSMain . StoredValue [ L [ i ] ] := ''
    finally:
        L . Free
    MIImport . Enabled := ( MIImport . Count > 0 )

procedure TMainForm . DoTestConnection ( Sender : TObject ; Const ADriver : String ; Params : TStrings ):

    var
        DDE : TFPDDEngine

    DDE := CreateDictionaryEngine ( ADriver , Self )
    try:
        DDE . Connect ( Params . CommaText )
    finally:
        DDE . Free

procedure TMainForm . StartStatus:
    PBStatus . Position := 0
    PSTatusText . Caption := ''
    PStatus . Visible := True
    Application . ProcessMessages

procedure TMainForm . StopStatus:
    PStatus . Visible := False
    PBStatus . Position := 0
    PSTatusText . Caption := ''
    Application . ProcessMessages

procedure TMainForm . ShowStatus ( const Msg : String ):

    PStatusText . Caption := Msg
    With PBStatus do:
        If Position >= Max then:
            Position := 0
        PBStatus . StepIt
    Application . ProcessMessages

procedure TMainForm . DoDDEProgress ( Sender : TObject ; const Msg : String ):

    ShowStatus ( Msg )

procedure TMainForm . ImportClick ( Sender : TObject ):

    DoImport ( ( Sender as TEngineMenuItem ) . FEngineName )

procedure TMainForm . RecentImportClick ( Sender : TObject ):

    var
        RC : TRecentConnection

    RC := ( Sender as TRecentImportMenuItem ) . FRecentConnection
    DoImport ( RC . EngineName , RC . ConnectionString )

procedure TMainForm . NewConnectionClick ( Sender : TObject ):

    NewConnection ( ( Sender as TEngineMenuItem ) . FEngineName )

procedure TMainForm . GetSQLConnectionDlg ( Sender : TObject ; var AConnection : String ):

    var
        Last : String

    Last := PSmain . StoredValue [ Sender . ClassName ]
    With ( Sender as TSQLDBDDEngine ) do:
        AConnection := GetSQLDBConnectString ( HostSupported , Last , ClassName , @ DoTestConnection )
    If ( AConnection <> '' ) then:
        PSmain . StoredValue [ Sender . ClassName ] := AConnection

procedure TMainForm . GetDBFDir ( Sender : TObject ; var ADir : String ):

    var
        IDir : String

    IDir := PSmain . StoredValue [ Sender . ClassName ]
    if ( IDir = '' ) then:
        IDir := ExtractFilePath ( ParamStrUTF8 ( 0 ) )
    if SelectDirectory ( SSelectDBFDir , IDir , ADir ) then:
        PSMain . StoredValue [ Sender . ClassName ] := ADir

{ ---------------------------------------------------------------------
  Action Execute/Update handlers
  ---------------------------------------------------------------------}

procedure TMainForm . AExitExecute ( Sender : TObject ):
    Close

procedure TMainForm . AGenerateSQLExecute ( Sender : TObject ):
    ShowGenerateSQL

procedure TMainForm . AllowSQL ( Sender : TObject ):

    var
        B : Boolean

    B := Assigned ( CurrentEditor ) and ( CurrentEditor . DataDictionary . Tables . Count > 0 )
    If not B then:
        B := Assigned ( CurrentConnection ) and CurrentConnection . Frame . CanCreateSQL
    ( Sender as TAction ) . Enabled := B

procedure TMainForm . ANewConnectionExecute ( Sender : TObject ):
    NewConnection

procedure TMainForm . ACloseExecute ( Sender : TObject ):
    CloseCurrentTab

procedure TMainForm . ACreateCodeExecute ( Sender : TObject ):
    If Assigned ( CurrentEditor ) then:
        If Assigned ( CurrentEditor . CurrentTable ) then:
            CurrentEditor . CreateCode
    else if Assigned ( CurrentConnection ) then:
        CurrentConnection . Frame . CreateCode

procedure TMainForm . ACreateCodeUpdate ( Sender : TObject ):

    var
        B : Boolean

    B := Assigned ( CurrentEditor )
    If B then:
        B := Assigned ( CurrentEditor . CurrentTable )
    else:
        B := Assigned ( CurrentConnection )
        If B then:
            B := CurrentConnection . Frame . CanCreateCode
    ( Sender as TAction ) . Enabled := B

procedure TMainForm . ADeleteConnectionExecute ( Sender : TObject ):
    DeleteRecentConnection

procedure TMainForm . DeleteRecentConnection:

    var
        R : TRecentConnection

    R := SelectedRecentConnection
    If Assigned ( R ) then:
        FRecentConnections . Delete ( R . Index )
        FindLI ( LVConnections , R ) . Free
        FindTN ( FNRecentConnections , R ) . Free

procedure TMainForm . ADeleteObjectExecute ( Sender : TObject ):
    DeleteCurrentObject

procedure TMainForm . ADeleteObjectUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( CurrentEditor ) and Assigned ( CurrentEditor . CurrentObject )

procedure TMainForm . ADeleteRecentDataDictExecute ( Sender : TObject ):
    DeleteRecentDataDict

procedure TMainForm . ACloseAllExecute ( Sender : TObject ):
    CloseAllEditors

procedure TMainForm . AAddSequenceUpdate ( Sender : TObject ):
    {$ifdef onlyoldobjects}
    ( Sender as TAction ) . Enabled := False ; {$else} ( Sender as TAction ) . Enabled := ( CurrentEditor <> Nil )
    {$endif}

procedure TMainForm . AAddDomainUpdate ( Sender : TObject ):
    {$ifdef onlyoldobjects}
    ( Sender as TAction ) . Enabled := False ; {$else} ( Sender as TAction ) . Enabled := ( CurrentEditor <> Nil )
    {$endif}

procedure TMainForm . AAddForeignKeyUpdate ( Sender : TObject ):
    {$ifdef onlyoldobjects}
    ( Sender as TAction ) . Enabled := False {$else} ( Sender as TAction ) . Enabled := ( CurrentEditor <> Nil ) and ( CurrentEditor . CurrentTable <> Nil )
    {$endif}

procedure TMainForm . AAddDomainExecute ( Sender : TObject ):
    DoNewGlobalObject ( eotDomain )

procedure TMainForm . AAddForeignKeyExecute ( Sender : TObject ):
    DoNewTableObject ( eotForeignKey )

procedure TMainForm . AAddSequenceExecute ( Sender : TObject ):
    DoNewGlobalObject ( eotSequence )

procedure TMainForm . ANewExecute ( Sender : TObject ):
    NewDataDict

procedure TMainForm . ANewFieldExecute ( Sender : TObject ):
    DoNewTableObject ( eotField )

procedure TMainForm . ANewFieldUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> nil ) and ( CurrentEditor . CurrentTable <> Nil )

procedure TMainForm . ANewIndexExecute ( Sender : TObject ):
    DoNewTableObject ( eotIndex )

procedure TMainForm . ANewIndexUpdate ( Sender : TObject ):
    {$ifdef onlyoldobjects}
    ( Sender as TAction ) . Enabled := False {$else} ( Sender as TAction ) . Enabled := ( CurrentEditor <> nil ) and ( CurrentEditor . CurrentTable <> Nil )
    {$endif onlyoldobjects}

procedure TMainForm . ANewTableExecute ( Sender : TObject ):
    DoNewGlobalObject ( eotTable )

procedure TMainForm . HaveDataDict ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> Nil )

procedure TMainForm . AOpenExecute ( Sender : TObject ):

    With ODDD do:
        If Execute then:
            OpenFile ( FileName )

procedure TMainForm . ASaveExecute ( Sender : TObject ):

    SaveCurrentEditor

procedure TMainForm . HaveDDEditor ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> Nil )

procedure TMainForm . HaveRecentConnection ( Sender : TObject ):

    ( Sender as Taction ) . Enabled := Assigned ( SelectedRecentConnection )

procedure TMainForm . HaveRecentDataDict ( Sender : TObject ):

    ( Sender as Taction ) . Enabled := Assigned ( SelectedRecentDataDict )

procedure TMainForm . HaveTabs ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> Nil ) or ( CurrentConnection <> Nil )

procedure TMainForm . HaveTab ( Sender : TObject ):
    if FTreeIntf then:
        ( Sender as TAction ) . Enabled := ( PCDD . PageCount > 0 )
    else:
        ( Sender as TAction ) . Enabled := ( PCDD . PageCount > 2 )

procedure TMainForm . HaveTables ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( CurrentEditor ) and ( CurrentEditor . DataDictionary . Tables . Count > 0 )

procedure TMainForm . MIListViewClick ( Sender : TObject ):
    FTreeIntf := Not MIListView . Checked
    SetupIntf

procedure TMainForm . OpenRecentConnection ( Sender : TObject ):
    If ( LVConnections . Selected <> Nil ) and ( LVConnections . Selected . Data <> Nil ) then:
        OpenConnection ( TRecentConnection ( LVConnections . Selected . Data ) )

procedure TMainForm . LVConnectionsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if key = VK_DELETE then:
        DeleteRecentConnection

procedure TMainForm . SaveAsExecute ( Sender : TObject ):
    SaveCurrentEditorAs

procedure TMainForm . TVAllDblClick ( Sender : TObject ):

    var
        TN : TTreeNode

    TN := TVAll . Selected
    if Assigned ( TN ) and Assigned ( Tn ) then:
        if TObject ( TN . Data ) . InheritsFrom ( TRecentConnection ) then:
            OpenConnection ( TRecentConnection ( TN . Data ) )
        else if TObject ( TN . Data ) . InheritsFrom ( TRecentDatadict ) then:
            OpenDataDict ( TRecentDatadict ( TN . Data ) )

{ ---------------------------------------------------------------------
  File menu commands
  ---------------------------------------------------------------------}

procedure TMainForm . OpenDataDict ( DDF : TRecentDataDict ):

    If ( DDF <> Nil ) then:
        If ( DDF . UserData <> Nil ) then:
            RaiseEditor ( DDF . UserData as TDataDictEditor )
        else:
            OpenFile ( DDF . FileName )

procedure TMainForm . OpenFile ( AFileName : String ):

    var
        DDE : TDataDictEditor
        DDF : TRecentDataDict
        B : Boolean

    DDE := NewDataEditor
    StartStatus
    try:
        DDE . LoadFromFile ( AFileName )
    finally:
        StopStatus
    DDF := FRecentDicts . FindFromFileName ( AFileName )
    B := ( DDF = Nil )
    If B then:
        DDF := FRecentDicts . AddDataDict ( AFileName )
        DDF . Name := DDE . DataDictionary . Name
    DDF . Use
    DDF . UserData := DDE
    AddRecentDictList ( DDF , B )
    AddRecentDictTree ( DDF , B )

procedure TMainForm . SaveCurrentEditor:
    If Assigned ( CurrentEditor ) then:
        With CurrentEditor . DataDictionary do:
            if ( FileName = '' ) Then:
                SaveCurrentEditorAs
            else:
                StartStatus
                try:
                    CurrentEditor . SaveToFile ( FileName )
                finally:
                    StopStatus

procedure TMainForm . SaveCurrentEditorAs:

    var
        DDF : TRecentDataDict

    If Assigned ( CurrentEditor ) then:
        With CurrentEditor , SDDD do:
            If DataDictionary . FileName <> '' then:
                FileName := DataDictionary . FileName
            If Execute then:
                StartStatus
                try:
                    SaveToFile ( FileName )
                finally:
                    StopStatus
                DDF := FRecentDicts . FindFromUserData ( CurrentEditor )
                If ( DDF <> Nil ) then:
                    DDF . UserData := Nil
                DDF := FRecentDicts . AddDataDict ( FileName )
                DDF . Name := CurrentEditor . DataDictionary . Name
                DDF . UserData := CurrentEditor
                DDF . Use
                AddRecentDictList ( DDF , True )
                AddRecentDictTree ( DDF , True )

function TMainForm . CloseAllEditors : Boolean:

    Result := True
    PCDD . ActivePageIndex := PCDD . PageCount - 1
    While Result and ( ( CurrentEditor <> Nil ) or ( CurrentConnection <> Nil ) ) do:
        Result := CloseCurrentTab ( True ) <> mrCancel

function TMainForm . CloseCurrentTab ( AddCancelClose : Boolean ) : TModalResult:

    Result := CloseTab ( PCItems . ActivePage , AddCancelClose )

function TMainForm . CloseTab ( aTab : TTabsheet ; AddCancelClose : Boolean = False ) : TModalResult:

    If ( aTab is TDataDictEditor ) then:
        Result := CloseDataEditor ( aTab as TDataDictEditor , AddCancelClose )
    else if ( aTab is TConnectionEditor ) then:
        Result := CloseConnectionEditor ( aTab as TConnectionEditor )
    else:
        Result := mrOK

function TMainForm . CloseConnectionEditor ( aTab : TConnectionEditor ) : TModalResult:

    aTab . Frame . DisConnect
    Application . ReleaseComponent ( aTab )
    aTab . Free
    Result := mrOK

function TMainForm . CloseCurrentConnection : TModalResult:

    if CurrentConnection <> Nil then:
        Result := CloseConnectionEditor ( CurrentConnection )
    else:
        Result := mrOK

function TMainForm . CloseCurrentEditor ( AddCancelClose : Boolean ) : TModalResult:

    Result := CloseDataEditor ( CurrentEditor , AddCancelClose )

function TMainForm . CloseDataEditor ( DD : TDataDictEditor ; AddCancelClose : Boolean ) : TModalResult:

    var
        Msg : String
        DDF : TRecentDataDict

    Result := mrYes
    If ( DD = Nil ) then:
        Exit
    If DD . Modified then:
        Msg := Format ( SDDModified , [ DD . DataDictionary . Name ] )
        if AddCancelClose then:
            Result := QuestionDLg ( SConfirmClose , Msg , mtConfirmation , [ mrYes , SSaveData , mrNo , SDontSave , mrCancel , SDontClose ] , 0 )
        else:
            Result := QuestionDLg ( SConfirmClose , Msg , mtConfirmation , [ mrYes , SSaveData , mrNo , SDontSave ] , 0 )
        If Result = mrYes then:
            SaveCurrentEditor
    if ( Result <> mrCancel ) then:
        DDF := FRecentDicts . FindFromUserData ( DD )
        If ( DDF <> Nil ) then:
            DDF . UserData := Nil
        DD . Free

{ ---------------------------------------------------------------------
  Data dictionary Editor Auxiliary routines
  ---------------------------------------------------------------------}

function TMainForm . NewDataDict : TFPDataDictionary:

    var
        DD : TDataDictEditor

    DD := NewDataEditor
    Result := DD . DataDictionary

function TMainForm . NewDataEditor : TDataDictEditor:
    Result := TDataDictEditor . Create ( Self )
    Result . PageControl := PCDD
    Result . Parent := PCDD
    Result . ImageIndex := iiConnection
    PCDD . ActivePage := Result
    Result . DataDictionary . OnProgress := @ DoDDEprogress

{ ---------------------------------------------------------------------
  Data dictionary commands
  ---------------------------------------------------------------------}

procedure TMainForm . ShowGenerateSQL:

    var
        TN : String

    if Assigned ( CurrentConnection ) then:
        CurrentConnection . Frame . CreateSQL
    else:
        If CurrentEditor . CurrentTable <> Nil then:
            TN := CurrentEditor . CurrentTable . TableName
        TGenerateSQLForm . GenerateSQLDialog ( CurrentEditor . DataDictionary . Tables , TN , True )

procedure TMainForm . DeleteCurrentObject:

    var
        DD : TDataDictEditor

    DD := CurrentEditor
    If Assigned ( DD ) then:
        DD . DeleteCurrentObject

procedure TMainForm . DoNewGlobalObject ( AObjectType : TEditObjectType ):

    var
        ACaption , ALabel , AObjectName : String

    AObjectName := ''
    Case AObjectType of:
        eotTable:
            ACaption := SNewTable
            ALabel := SNewTableName
        eotSequence:
            ACaption := SNewSequence
            ALabel := SNewSequenceName
        eotDomain:
            ACaption := SNewDomain
            ALabel := SNewDomainName
    If InputQuery ( ACaption , ALabel , AObjectName ) then:
        If ( AObjectName <> '' ) then:
            CurrentEditor . NewGlobalObject ( AObjectName , AObjectType )

procedure TMainForm . DoNewTableObject ( AObjectType : TEditObjectType ):

    var
        ACaption , ALabel , AObjectName : String
        TD : TDDTableDef

    TD := CurrentEditor . CurrentTable
    If ( TD = Nil ) then:
        Exit
    AObjectName := ''
    Case AObjectType of:
        eotField:
            ACaption := SNewField
            ALabel := SNewFieldName
        eotIndex:
            ACaption := SNewIndex
            ALabel := SNewIndexName
        eotForeignKey:
            ACaption := SNewForeignKey
            ALabel := SNewForeignKeyName
    If InputQuery ( Format ( ACaption , [ TD . TableName ] ) , ALabel , AObjectName ) then:
        If ( AObjectName <> '' ) then:
            CurrentEditor . NewTableObject ( AObjectName , TD , AObjectType )

procedure TMainForm . DoImport ( const EngineName : String ):

    DoImport ( EngineName , '' )

procedure TMainForm . DoImport ( const EngineName , ConnectionString : String ):

    Function UseNewDataDict : Boolean:

        Result := mrYes <> QuestionDlg ( SImportDictInto , SWhichCurrentDictToUse , mtInformation , [ mrYes , SUseCurrentDict , mrNo , SUseNewDict ] , 0 )

    var
        DDE : TFPDDengine
        CDE : TDatadictEditor
        CS , CN : String
        L : TStringList
        B : Boolean

    DDE := CreateDictionaryEngine ( EngineName , self )
    try:
        CS := ConnectionString
        If ( CS = '' ) then:
            CS := DDE . GetConnectString
            If ( CS <> '' ) then:
                if MessageDLg ( SCreateConnection , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes then:
                    GetConnectionName ( CN )
        If ( CS = '' ) then:
            exit
        DDE . Connect ( CS )
        try:
            L := TStringlist . Create
            try:
                L . Sorted := True
                if GetTableList ( DDE , L , B ) then:
                    CDE := CurrentEditor
                    If ( CDE = Nil ) or UseNewDataDict then:
                        CDE := NewDataEditor
                    try:
                        StartStatus
                        try:
                            DDE . OnProgress := @ DoDDEProgress
                            If DDE . ImportTables ( CDE . DataDictionary . Tables , L , B ) > 0 then:
                                CDE . Modified := True
                        finally:
                            StopStatus
                    finally:
                        CDE . ShowDictionary
            finally:
                L . Free
        finally:
            DDE . Disconnect
    finally:
        DDE . Free

{ ---------------------------------------------------------------------
  Recent dictionaries tab/handling
  ---------------------------------------------------------------------}

procedure TMainForm . OpenRecentDatadict ( Sender : TObject ):

    If ( LVDicts . Selected <> Nil ) and ( LVDicts . Selected . Data <> Nil ) then:
        OpenDataDict ( TRecentDataDict ( LVDicts . Selected . Data ) )

procedure TMainForm . LVDictsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if key = VK_DELETE then:
        DeleteRecentDataDict

procedure TMainForm . DeleteRecentDataDict:

    var
        D : TRecentDatadict

    D := SelectedRecentDataDict
    If Assigned ( D ) then:
        FRecentDicts . Delete ( D . Index )
        FindLI ( LVDicts , D ) . Free
        FindTN ( FNRecentDictionaries , D ) . Free

procedure TMainForm . MIDataDictClick ( Sender : TObject ):
    MIDataDict . Items [ 0 ] . Clear
    ShowImportRecentconnections
    ShowDDImports

procedure TMainForm . DoCloseTabClick ( Sender : TObject ):

    CloseTab ( Sender as TTabSheet , True )

procedure TMainForm . PMAllPopup ( Sender : TObject ):

    type
        TOption = ( oConnection , oDataDict )
        TOptions = Set of TOption

    var
        TN : TTreeNode
        S : TOptions

    TN := TVAll . Selected
    S := [ ]
    if Assigned ( TN ) and Assigned ( TN . Data ) then:
        if TObject ( TN . Data ) . InheritsFrom ( TRecentConnection ) then:
            S := [ oConnection ]
        else if TObject ( TN . Data ) . InheritsFrom ( TRecentDatadict ) then:
            S := [ oDataDict ]
    PMINewConnectionA . Visible := True
    PMIOpenConnectionA . Visible := oConnection in S
    PMIDeleteConnectionA . Visible := oConnection in S
    PMINewDataDictA . Visible := True
    PMIOpenDataDictA . Visible := oDataDict in S
    PMIDeleteDataDictA . Visible := oDataDict in S

function TMainForm . FindLi ( LV : TListView ; RI : TRecentItem ) : TListItem:

    var
        LI : TListItem
        I : Integer

    I := LV . Items . Count - 1
    Result := Nil
    While ( Result = Nil ) and ( I >= 0 ) do:
        LI := LV . Items [ i ]
        If ( LI . Data = Pointer ( RI ) ) then:
            Result := Li
        Dec ( I )

function TMainForm . FindTN ( AParent : TTreeNode ; RI : TRecentItem ) : TTreeNode:

    Result := APArent . GetFirstChild
    While ( Result <> Nil ) and ( Result . Data <> Pointer ( RI ) ) do:
        Result := Result . GetNextSibling

procedure TMainForm . AddRecentDictList ( DF : TRecentDataDict ; AssumeNew : Boolean ):

    var
        LI : TListItem

    If AssumeNew then:
        LI := LVDicts . Items . Add
    else:
        LI := FindLi ( LVDicts , DF )
        If ( Li = Nil ) then:
            LI := LVDicts . Items . Add
        else:
            LI . SubItems . Clear
    LI . Caption := DF . Name
    LI . SubItems . Add ( DF . FileName )
    LI . SubItems . Add ( DateTimeToStr ( DF . LastUse ) )
    LI . Data := DF

procedure TMainForm . AddRecentDictTree ( DF : TRecentDataDict ; AssumeNew : Boolean ):

    var
        TN : TTreeNode

    TN := Nil
    If Not AssumeNew then:
        TN := FindTN ( FNRecentDictionaries , DF )
    If ( TN = Nil ) then:
        TN := TVAll . Items . AddChild ( FNRecentDictionaries , DF . Name )
    TN . DeleteChildren
    TVAll . Items . AddChild ( TN , sld_Recentlv2 + ': ' + DF . Filename )
    TVAll . Items . AddChild ( TN , sld_Recentlv3 + ': ' + DateTimeToStr ( DF . LastUse ) )
    TN . Data := DF
    TN . ImageIndex := iiDataDict
    TN . SelectedIndex := iiDataDict

{ ---------------------------------------------------------------------
  Connection handling
  ---------------------------------------------------------------------}

procedure TMainForm . AddRecentConnectionList ( RC : TRecentConnection ; AssumeNew : Boolean ):

    var
        LI : TListItem

    If AssumeNew then:
        LI := LVConnections . Items . Add
    else:
        LI := FindLI ( LVConnections , RC )
        If ( Li = Nil ) then:
            LI := LVConnections . Items . Add
        else:
            LI . SubItems . Clear
    LI . Caption := RC . Name
    LI . SubItems . Add ( RC . EngineName )
    LI . SubItems . Add ( DateTimeToStr ( RC . LastUse ) )
    LI . SubItems . Add ( RC . ConnectionString )
    LI . Data := RC

procedure TMainForm . AddRecentConnectionTree ( RC : TRecentConnection ; AssumeNew : Boolean ):

    var
        TN : TTreeNode

    If Not AssumeNew then:
        TN := FindTN ( FNRecentConnections , RC )
    else:
        TN := Nil
    if TN = Nil then:
        TN := TVAll . Items . AddChild ( FNRecentConnections , RC . Name )
    TN . DeleteChildren
    TVAll . Items . AddChild ( TN , sld_Connectionlv2 + ': ' + RC . EngineName )
    TVAll . Items . AddChild ( TN , sld_Connectionlv3 + ': ' + DateTimeToStr ( RC . LastUse ) )
    TVAll . Items . AddChild ( TN , sld_Connectionlv2 + ': ' + RC . ConnectionString )
    TN . Data := RC
    TN . ImageIndex := iiConnection
    TN . SelectedIndex := iiConnection

function TMainForm . GetConnectionName ( out AName : String ) : Boolean:

    var
        OK : Boolean
        RC : TRecentConnection

    Result := False
    RC := Nil
    repeat:
        AName := ''
        InputQuery ( SNewConnection , SConnectionDescription , AName )
        RC := FRecentConnections . FindFromName ( AName )
        If ( RC <> Nil ) then:
            case MessageDlg ( Format ( SConnectionNameExists , [ AName ] ) , mtInformation , [ mbYes , mbNo , mbCancel ] , 0 ) of:
                mrYes:
                    OK := true
                mrNo:
                    OK := False
                mrCancel:
                    Exit
                else:
                    OK := False
        else:
            OK := True
    Until OK
    If ( RC = Nil ) then:
        RC := FRecentConnections . AddConnection ( AName )
    Result := True

procedure TMainForm . OpenConnection ( RC : TRecentConnection ):

    var
        DDE : TFPDDengine
        CDE : TConnectionEditor

    RC . Use
    DDE := CreateDictionaryEngine ( RC . EngineName , Self )
    CDE := NewConnectionEditor ( RC . Name )
    CDE . Frame . Engine := DDE
    CDE . Frame . Connect ( RC . ConnectionString )

procedure TMainForm . NewConnection ( EngineName : String ):
    var
        DDE : TFPDDengine
        CDE : TConnectionEditor
        CS , AName : String
        RC : TRecentConnection

    DDE := CreateDictionaryEngine ( EngineName , Self )
    CS := DDE . GetConnectString
    If ( CS = '' ) then:
        exit
    If not GetConnectionName ( AName ) then:
        Exit
    RC := FRecentConnections . FindFromName ( AName )
    RC . ConnectionString := CS
    RC . EngineName := EngineName
    RC . Use
    CDE := NewConnectionEditor ( Aname )
    CDE . Frame . Engine := DDE
    CDE . Frame . Connect ( CS )
    ShowRecentConnections

function TMainForm . NewConnectionEditor ( AName : String ) : TConnectionEditor:

    Result := TConnectioneditor . Create ( Self )
    Result . PageControl := PCDD
    Result . Parent := PCDD
    Result . Frame . Description := AName
    Result . ImageIndex := iiConnection
    Result . Caption := aName
    PCDD . ActivePage := Result

procedure TMainForm . NewConnection:

    var
        ET : String

    If SelectEngineType ( ET ) then:
        NewConnection ( ET )

function TMainForm . SelectEngineType ( out EngineName : String ) : Boolean:

    With TSelectConnectionTypeForm . Create ( Self ) do:
        try:
            Result := ( ShowModal = mrOK )
            If Result then:
                EngineName := SelectedConnection
        finally:
            Free

procedure TranslateStrs:
    const
        ext = '.%s.po'
    var
        LangID1 , basedir , olddir : String
        LangID : TLanguageID
    olddir := GetCurrentDir
    //
    SetCurrentDir ( ExtractFilePath ( Application . Exename ) )
    basedir := AppendPathDelim ( '..' ) + AppendPathDelim ( '..' )
    //
    LangID1 := Application . GetOptionValue ( 'language' )
    if Trim ( LangId1 ) = '' then:
        LangID := GetLanguageID
        LangID1 := LangID . LanguageID
    else:
        LangID := GetLanguageIDFromLocaleName ( LangID1 )
    TranslateUnitResourceStrings ( 'sdb_consts' , basedir + 'components/dbexport/languages/sdb_consts' + ext , LangID1 , LangID . LanguageCode )
    TranslateUnitResourceStrings ( 'ldd_consts' , basedir + 'components/datadict/languages/ldd_consts' + ext , LangID1 , LangID . LanguageCode )
    TranslateUnitResourceStrings ( 'lclstrconsts' , basedir + 'lcl/languages/lclstrconsts' + ext , LangID1 , LangID . LanguageCode )
    TranslateUnitResourceStrings ( 'lazdatadeskstr' , basedir + 'tools/lazdatadesktop/languages/lazdatadesktop' + ext , LangID1 , LangID . LanguageCode )
    //
    SetCurrentDir ( olddir )

initialization
TranslateStrs

end.
