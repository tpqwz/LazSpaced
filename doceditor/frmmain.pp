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

  Author: Michael Van Canneyt
}
unit FrmMain

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// DocEditor
uses Classes , SysUtils , process , Forms , Controls , Graphics , Dialogs , Menus , ActnList , ExtCtrls , ComCtrls , StdActns , LazFileUtils , LazLoggerBase , LazUTF8 , UTF8Process , pgeditor , fpdeutil

type
    TNodeType = ( ntFile , ntPackage , ntModule , ntElement , ntTopic )
    { TMainForm }

    TMainForm = class ( TForm ):
        AInsertNumberedList : TAction
        AInsertBulletedList : TAction
        AInsertQuickLink : TAction
        AInsertPrintShort : TAction
        AExtraBuild : TAction
        AExtraOptions : TAction
        AHelpAbout : TAction
        AFormatFile : TAction
        AFormatBold : TAction
        AFormatItalic : TAction
        AFormatUnderline : TAction
        AFormatRemark : TAction
        AFormatVariable : TAction
        AFormatCode : TAction
        AFormatParagraph : TAction
        AInsertTable : TAction
        AInsertPackage : TAction
        AInsertModule : TAction
        AInsertElement : TAction
        AInsertTopic : TAction
        AInsertLink : TAction
        AExit : TAction
        ANew : TAction
        ANewFromFile : TAction
        AOpen : TAction
        ApplicationProperties1 : TApplicationProperties
        ASave : TAction
        ASaveAs : TAction
        AClose : TAction
        ALMain : TActionList
        EditCopy1 : TEditCopy
        EditCut1 : TEditCut
        EditDelete1 : TEditDelete
        EditPaste1 : TEditPaste
        EditSelectAll1 : TEditSelectAll
        EditUndo1 : TEditUndo
        ILElements : TImageList
        ILMain : TImageList
        LIBuild : TMenuItem
        MenuItem1 : TMenuItem
        MenuItem10 : TMenuItem
        MenuItem11 : TMenuItem
        MenuItem12 : TMenuItem
        MenuItem13 : TMenuItem
        MenuItem14 : TMenuItem
        MenuItem15 : TMenuItem
        MenuItem16 : TMenuItem
        MenuItem17 : TMenuItem
        MenuItem18 : TMenuItem
        MenuItem19 : TMenuItem
        MenuItem20 : TMenuItem
        MenuItem21 : TMenuItem
        Lists : TMenuItem
        BulletedList : TMenuItem
        NumberedList : TMenuItem
        MenuItem4 : TMenuItem
        MenuItem5 : TMenuItem
        MenuItem6 : TMenuItem
        MenuItem7 : TMenuItem
        MenuItem8 : TMenuItem
        MenuItem9 : TMenuItem
        PopupMenu1 : TPopupMenu
        QuickLink : TMenuItem
        MISeparate : TMenuItem
        MISaveAs : TMenuItem
        MISave : TMenuItem
        MIAbout : TMenuItem
        MIHelp : TMenuItem
        MIExtraOptions : TMenuItem
        MIExtra : TMenuItem
        MIInsertPackage : TMenuItem
        MIInsertModule : TMenuItem
        MIInsertElement : TMenuItem
        MIInsertLink : TMenuItem
        MIInsertTopic : TMenuItem
        MIInsertTable : TMenuItem
        MIInsert : TMenuItem
        MIClose : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MIRecent : TMenuItem
        MINewFromFile : TMenuItem
        MIFileOpen : TMenuItem
        MIFileNew : TMenuItem
        MFile : TMenuItem
        MMain : TMainMenu
        ODMain : TOpenDialog
        PCFiles : TPageControl
        SDMain : TSaveDialog
        Splitter1 : TSplitter
        StatusBar1 : TStatusBar
        TBMain : TToolBar
        TBNewModule : TToolButton
        TBNewPackage : TToolButton
        TBNew : TToolButton
        TBNewTopic : TToolButton
        TBNewElement : TToolButton
        ToolButton1 : TToolButton
        ToolButton10 : TToolButton
        TBSaveAs : TToolButton
        TBSave : TToolButton
        ToolButton11 : TToolButton
        ToolButton12 : TToolButton
        ToolButton13 : TToolButton
        ToolButton14 : TToolButton
        TBOpen : TToolButton
        ToolButton2 : TToolButton
        ToolButton3 : TToolButton
        ToolButton4 : TToolButton
        ToolButton5 : TToolButton
        ToolButton6 : TToolButton
        ToolButton7 : TToolButton
        ToolButton8 : TToolButton
        ToolButton9 : TToolButton
        procedure ACloseExecute ( Sender : TObject )
        procedure AExitExecute ( Sender : TObject )
        procedure AExtraBuildExecute ( Sender : TObject )
        procedure AExtraOptionsExecute ( Sender : TObject )
        procedure AFormatParagraphHint ( var HintStr : string ; var CanShow : Boolean )
        procedure AHelpAboutExecute ( Sender : TObject )
        procedure AInsertNumberedListExecute ( Sender : TObject )
        procedure AInsertBulletedListExecute ( Sender : TObject )
        procedure ApplicationProperties1Hint ( Sender : TObject )
        procedure ASaveUpdate ( Sender : TObject )
        procedure CanFormat ( Sender : TObject )
        procedure AInsertLinkExecute ( Sender : TObject )
        procedure AInsertLinkUpdate ( Sender : TObject )
        procedure AInsertTableExecute ( Sender : TObject )
        procedure AInsertTableUpdate ( Sender : TObject )
        procedure AInsertShortPrintLinkExecute ( Sender : TObject )
        procedure AInsertShortPrintLinkUpdate ( Sender : TObject )
        procedure ANewExecute ( Sender : TObject )
        procedure ANewFromFileExecute ( Sender : TObject )
        procedure AOpenExecute ( Sender : TObject )
        procedure ASaveAsExecute ( Sender : TObject )
        procedure ASaveExecute ( Sender : TObject )
        procedure DoFormat ( Sender : TObject )
        procedure HaveEditor ( Sender : TObject )
        procedure HaveEditorAndModule ( Sender : TObject )
        procedure HaveEditorAndPackage ( Sender : TObject )
        procedure HaveEditorAndTopicOrSomething ( Sender : TObject )
        procedure InsertStructure ( Sender : TObject )
        procedure MainFormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure MainFormCreate ( Sender : TObject )
        procedure MainFormDestroy ( Sender : TObject )
        procedure QuickLinkClick ( Sender : TObject )
        private
        FRecent : TStringListUTF8Fast
        FRecentBuildSettingsFile : String
        // Editor functions.
        procedure BuildReopenList
        Procedure AddTorecent ( FN : String )
        procedure FormLocalization
        Procedure OpenFile ( FN : String ; Const AStartNode : String = '' )
        Procedure SaveEditorAs ( E : TEditorPage )
        Procedure SaveEditor ( E : TEditorPage )
        Function CloseEditor ( E : TEditorPage ) : Boolean
        Procedure FileReopen ( Sender : TObject )
        Procedure NewFile
        Procedure NewFromFile
        Procedure LoadCommandLine
        Procedure LoadRecent
        Procedure SaveRecent
        Function CreatePage : TEditorPage
        Function Currenteditor : TEditorPage
        Function AllowClose : Boolean
        Procedure InsertNode ( NT : TNodeType )
        Procedure InsertLink
        Procedure InsertTable
        procedure InsertPrintShortLink
        procedure InsertEnumerateList
        procedure InsertItemizeList
        Procedure ShowAbout
        Procedure GetCurrentFiles ( List : TStrings )
        Procedure ApplyOptions
        public
        { public declarations }

const
    NodeNames : Array [ TNodeType ] of String = ( 'file' , 'package' , 'module' , 'element' , 'topic' )
var
    MainForm : TMainForm

implementation

uses lazdeopts , lazdemsg , inifiles , frmmakeskel , frmOptions , frmNewNode , frmLink , frmTable , frmAbout , frmBuild , frmlists

{$R *.lfm}

{ Fixes & additions to LCL}

const
    mbYesNo = [ mbYes , mbNo ]

function MessageDlg ( Fmt : string ; Args : Array of const ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ) : Integer:
    Result := Dialogs . MessageDlg ( Format ( Fmt , Args ) , DlgType , Buttons , HelpCtx )

function MessageDlg ( Fmt : string ; Args : Array of const ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ) : Integer:
    Result := Dialogs . MessageDlg ( Format ( Fmt , Args ) , DlgType , Buttons , 0 )

function MessageDlg ( Msg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ) : Integer:
    Result := Dialogs . MessageDlg ( Msg , DlgType , Buttons , 0 )

{ TMainForm }

type
    TRecentMenuItem = Class ( TMenuItem ):
        public
        FileName : String

procedure TMainForm . FileReopen ( Sender : TObject ):
    OpenFile ( ( Sender as TRecentMenuItem ) . FileName )

procedure TMainForm . MainFormCreate ( Sender : TObject ):
    FormLocalization
    //
    FRecent := TStringListUTF8Fast . Create
    LoadCommandLine
    LoadOptions
    LoadRecent
    if StartMaximized then:
        WindowState := wsMaximized
    if ReopenLast and ( FRecent . Count > 0 ) then:
        OpenFile ( FRecent [ 0 ] )
    ApplyOptions

procedure TMainForm . AOpenExecute ( Sender : TObject ):
    var
        i : SizeInt
    if ODMain . Execute then:
        for i := 0 to ODMain . Files . Count - 1 do:
            OpenFile ( ODMain . Files . Strings [ i ] )

procedure TMainForm . AExitExecute ( Sender : TObject ):
    Close

procedure TMainForm . AExtraBuildExecute ( Sender : TObject ):
    var
        r : Integer
    if Currenteditor . Modified then:
        r := MessageDlg ( sSaveBeforeBuildQuestion , [ Currenteditor . FileName , sLineBreak ] , mtConfirmation , mbYesNoCancel , 0 )
        if r = mrYes then:
            SaveEditor ( Currenteditor )
            Currenteditor . Update
        else if r = mrCancel then:
            Exit

    with TBuildForm . Create ( Self ) do:
        try:
            FileName := FRecentBuildSettingsFile
            OnGetList := @ Self . GetCurrentFiles
            ShowModal
            FRecentBuildSettingsFile := FileName
        finally:
            Free

procedure TMainForm . ACloseExecute ( Sender : TObject ):
    CloseEditor ( CurrentEditor )

procedure TMainForm . AExtraOptionsExecute ( Sender : TObject ):
    var
        OptionsForm : TOptionsForm
    OptionsForm := TOptionsForm . Create ( Self )
    try:
        if OptionsForm . ShowModal = mrOk then:
            ApplyOptions
    finally:
        OptionsForm . Free

procedure TMainForm . AFormatParagraphHint ( var HintStr : string ; var CanShow : Boolean ):
    if ( HintStr = '' ) then:
    if CanShow then:

procedure TMainForm . AHelpAboutExecute ( Sender : TObject ):
    ShowAbout

procedure TMainForm . AInsertNumberedListExecute ( Sender : TObject ):
    InsertEnumerateList

procedure TMainForm . AInsertBulletedListExecute ( Sender : TObject ):
    InsertItemizeList

procedure TMainForm . ApplicationProperties1Hint ( Sender : TObject ):
    StatusBar1 . SimpleText := Application . Hint

procedure TMainForm . ASaveUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> nil ) and ( CurrentEditor . Modified )

procedure TMainForm . CanFormat ( Sender : TObject ):
    var
        B : Boolean
    B := ( CurrentEditor <> Nil ) and CurrentEditor . CanInsertTag ( TTagType ( ( Sender as TAction ) . Tag ) )
    ( Sender as Taction ) . Enabled := B

procedure TMainForm . AInsertLinkExecute ( Sender : TObject ):
    InsertLink

procedure TMainForm . AInsertLinkUpdate ( Sender : TObject ):
    var
        B : Boolean
    B := ( CurrentEditor <> Nil ) and CurrentEditor . CanInsertTag ( ttLink )
    ( Sender as TAction ) . Enabled := B

procedure TMainForm . AInsertTableExecute ( Sender : TObject ):
    InsertTable

procedure TMainForm . AInsertTableUpdate ( Sender : TObject ):
    var
        B : Boolean
    B := ( CurrentEditor <> Nil ) and CurrentEditor . CanInsertTag ( ttTable )
    ( Sender as TAction ) . Enabled := B

procedure TMainForm . AInsertShortPrintLinkExecute ( Sender : TObject ):
    InsertPrintShortLink

procedure TMainForm . AInsertShortPrintLinkUpdate ( Sender : TObject ):
    var
        B : Boolean
    B := ( CurrentEditor <> nil ) and CurrentEditor . CanInsertTag ( ttPrintShort )
    ( Sender as TAction ) . Enabled := B

procedure TMainForm . ANewExecute ( Sender : TObject ):
    NewFile

procedure TMainForm . ANewFromFileExecute ( Sender : TObject ):
    NewFromFile

procedure TMainForm . ASaveAsExecute ( Sender : TObject ):
    var
        E : TEditorPage
    E := CurrentEditor
    if ( E <> Nil ) then:
        SaveEditorAs ( E )

procedure TMainForm . ASaveExecute ( Sender : TObject ):
    var
        E : TEditorPage
    E := CurrentEditor
    If ( E <> Nil ) then:
        SaveEditor ( E )
        Currenteditor . Update

procedure TMainForm . DoFormat ( Sender : TObject ):
    if Assigned ( CurrentEditor ) then:
        CurrentEditor . InsertTag ( TTagType ( ( Sender as TAction ) . Tag ) )

procedure TMainForm . HaveEditor ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> nil )

procedure TMainForm . HaveEditorAndModule ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> nil ) and ( Currenteditor . CurrentModule <> nil )

procedure TMainForm . HaveEditorAndPackage ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> nil ) and ( Currenteditor . CurrentPackage <> nil )

procedure TMainForm . HaveEditorAndTopicOrSomething ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentEditor <> nil ) and ( ( Currenteditor . CurrentTopic <> nil ) or ( Currenteditor . CurrentModule <> nil ) or ( Currenteditor . CurrentPackage <> nil ) )

procedure TMainForm . InsertStructure ( Sender : TObject ):
    InsertNode ( TNodeType ( ( Sender as TAction ) . Tag ) )

procedure TMainForm . MainFormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := AllowClose

procedure TMainForm . MainFormDestroy ( Sender : TObject ):
    SaveOptions
    SaveRecent
    FreeAndNil ( FRecent )

procedure TMainForm . QuickLinkClick ( Sender : TObject ):
    var
        Selection : string
    if Assigned ( CurrentEditor ) then:
        Selection := CurrentEditor . CurrentSelection
        if Selection <> '' then:
            CurrentEditor . InsertLink ( CurrentEditor . CurrentElement [ 'name' ] + '.' + Selection , Selection )
        else:
            ShowMessage ( sSelectSomeText )

procedure TMainForm . BuildReopenList:

    Function NewRecentMenuItem ( Nr : Integer ; AFileName : string ) : TRecentMenuItem:

        Result := TRecentMenuItem . Create ( Self )
        If Nr < 10 then:
            Result . Caption := '&' + IntToStr ( Nr ) + ' ' + AFileName
        else:
            Result . Caption := AFileName
        Result . FileName := AFileName
        Result . OnCLick := @ FileReopen

    var
        I : integer
        mi : TRecentMenuItem
    with MIRecent do:
        CLear
        for I := FRecent . count - 1 downto 0 do:
            mi := NewRecentMenuItem ( I , FRecent [ I ] )
            Add ( mi )

procedure TMainForm . AddTorecent ( FN : String ):
    var
        Index : Integer
    FN := ExpandFileNameUTF8 ( FN )
    With FRecent do:
        Index := IndexOf ( FN )
        If Index <> - 1 then:
            Delete ( Index )
        Insert ( 0 , FN )
        While Count > MaxRecentUsed do:
            Delete ( Count - 1 )
    BuildReopenList

procedure TMainForm . FormLocalization:
    //Localization
    Caption := sLazDocEditor
    //File menu
    MFile . Caption := SMenuFile
    ANew . Caption := SMenuFileNew
    AOpen . Caption := SMenuFileOpen
    ANewFromFile . Caption := SMenuFileNewFromFile
    ASave . Caption := SMenuFileSave
    ASaveAs . Caption := SMenuFileSaveAs
    AClose . Caption := SMenuFileClose
    AExit . Caption := SMenuFileQuit
    MIRecent . Caption := SMenuFileRecent

    ANew . Hint := SHintFileNew
    AOpen . Hint := SHintFileOpen
    ANewFromFile . Hint := SHintMenuNewFromFile
    ASave . Hint := SHintFileSave
    ASaveAs . Hint := SHintFileSaveAs
    AClose . Hint := SHintFileClose
    AExit . Hint := SHintFileExit

    //Format menu
    AFormatParagraph . Caption := SMenuFormatParaGraph
    AFormatBold . Caption := SMenuFormatBold
    AFormatItalic . Caption := SMenuFormatItalics
    AFormatUnderline . Caption := SMenuFormatUnderLine
    AFormatRemark . Caption := SMenuFormatRemark
    AFormatVariable . Caption := SMenuformatVariable
    AFormatCode . Caption := SMenuFormatCode
    AFormatFile . Caption := SMenuFormatFile

    AFormatBold . Hint := SHintFormatBold
    AFormatItalic . Hint := SHintFormatItalics
    AFormatUnderline . Hint := SHintFormatUnderLine
    AFormatRemark . Hint := SHintFormatRemark
    AFormatVariable . Hint := SHintFormatVariable
    AFormatCode . Hint := SHintFormatCode
    AFormatFile . Hint := SHintFormatFile

    //Insert menu
    MIInsert . Caption := SMenuInsert
    AInsertPackage . Caption := SMenuInsertPackage
    AInsertModule . Caption := SMenuInsertModule
    AInsertElement . Caption := SMenuInsertElement
    AInsertTopic . Caption := SMenuInsertTopic
    AInsertLink . Caption := SMenuInsertLink
    AInsertTable . Caption := SMenuInsertTable
    AInsertPrintShort . Caption := SMenuInsertShortDescLink
    AInsertQuickLink . Caption := SMenuInsertQuickLink
    Lists . Caption := SMenuInsertList
    AInsertBulletedList . Caption := SMenuInsertBulletedList
    AInsertNumberedList . Caption := SMenuInsertNumberedList

    AInsertPackage . Hint := SHintInsertPackage
    AInsertModule . Hint := SHintInsertModule
    AInsertElement . Hint := SHintInsertElement
    AInsertTopic . Hint := SHintInsertTopic
    AInsertLink . Hint := SHintInsertLink
    AInsertTable . Hint := ShintInsertTable
    AInsertPrintShort . Hint := SHintInsertPrintShortLink
    AInsertBulletedList . Hint := SHintInsertBulletedList
    AInsertNumberedList . Hint := SHintInsertNumberedList
    //Extra menu
    MIExtra . Caption := SMenuExtra
    AExtraOptions . Caption := SMenuExtraOptions
    AExtraBuild . Caption := SMenuExtraBuild
    AExtraBuild . Hint := SHMenuExtraOptions

    //Help menu
    MIHelp . Caption := SMenuHelp
    AHelpAbout . Caption := sMenuHelpAbout
    AHelpAbout . Hint := SHMenuHelpAbout

procedure TMainForm . NewFile:
    const
        template = '<?xml version="1.0" encoding="ISO-8859-1"?>' + LineEnding + '<fpdoc-descriptions>' + LineEnding + '</fpdoc-descriptions>' + LineEnding
    var
        S : TStringStream
    with CreatePage do:
        if FileExistsUTF8 ( SFileTemplate ) then:
            LoadFromFile ( UTF8ToSys ( SFileTemplate ) )
        else:
            S := TStringStream . Create ( Template )
            try:
                LoadFromStream ( S )
            finally:
                S . Free

procedure TMainForm . OpenFile ( FN : String ; Const AStartNode : String = '' ):
    if ( FN <> '' ) then:
        If FileExistsUTF8 ( FN ) then:
            With CreatePage do:
                LoadFromFile ( UTF8ToSys ( FN ) , AStartNode )
                AddToRecent ( Fn )

procedure TMainForm . SaveEditorAs ( E : TEditorPage ):
    var
        Fn : String
    with SDMain do:
        FileName := E . FileName
        if execute then:
            FN := FileName
            If ExtractFileExt ( FN ) = '' then:
                FN := FN + DefaultExtension
            E . SaveToFile ( FN )
            AddToRecent ( FN )

procedure TMainForm . SaveEditor ( E : TEditorPage ):

    With E do:
        if ( FileName = SNewDocument ) then:
            SaveEditorAs ( E )
        else:
            SaveToFile ( FileName )

function TMainForm . CloseEditor ( E : TEditorPage ) : Boolean:
    Result := Not E . Modified
    If Not Result then:
        Case MessageDlg ( SFileModified , [ E . FileName ] , mtConfirmation , mbYesNoCancel , 0 ) of:
            mrYes:
                SaveEditor ( E )
                E . Free
                Result := True
            mrNo:
                E . Free
                Result := True
    else:
        E . Free

procedure TMainForm . LoadCommandLine:
    var
        I : Integer
        N : string
    I := 1
    While I <= ParamCount do:
        if ( Copy ( ParamStrUTF8 ( i ) , 1 , 10 ) = '--element=' ) then:
            N := ParamStrUTF8 ( i )
            Delete ( N , 1 , 10 )
        else:
            If FileExistsUTF8 ( ParamStrUTF8 ( i ) ) then:
                OpenFile ( ParamStrUTF8 ( I ) , N )
            N := ''
        Inc ( I )

procedure TMainForm . LoadRecent:
    var
        I , Count : Integer
        S : String
    FRecent . Clear
    With TInifile . Create ( UTF8ToSys ( GetoptionFileName ) ) do:
        Count := ReadInteger ( 'Recent' , 'Count' , 0 )
        For I := 1 to Count do:
            S := ReadString ( 'Recent' , 'File' + IntToStr ( i ) , '' )
            If S <> '' then:
                FRecent . Add ( S )
        Free
    BuildReopenList

procedure TMainForm . SaveRecent:
    var
        I : Integer
    With TInifile . Create ( UTF8ToSys ( GetoptionFileName ) ) do:
        try:
            EraseSection ( 'Recent' )
            WriteInteger ( 'Recent' , 'Count' , FRecent . Count )
            For I := 1 to FRecent . Count do:
                WriteString ( 'Recent' , 'File' + IntToStr ( i ) , FRecent [ i - 1 ] )
            UpdateFile
        finally:
            Free

function TMainForm . CreatePage : TEditorPage:
    Result := TEditorPage . Create ( self )
    Result . Caption := SNewDocument
    Result . PageControl := PCFiles
    // This should go when it's fixed in the LCL.
    Result . Parent := PCFiles
    PCFiles . ActivePage := Result

function TMainForm . Currenteditor : TEditorPage:
    If PCFiles . PageCount = 0 then:
        Result := Nil
    else:
        Result := PCFiles . ActivePage as TEditorPage

function TMainForm . AllowClose : Boolean:
    Result := True
    While ( PCFiles . PageCount > 0 ) and Result do:
        Result := CloseEditor ( PCFiles . Pages [ PCFiles . PageCount - 1 ] as TEditorPage )

type
    TSkeletonData = Record:
        InputFile , OutputFile , PackageName , AdditionalOptions : String
        DisableArguments , DisableResults , DisablePrivate , DisableProtected , DisableSeeAlso , DisableErrors : Boolean

Function CreateSkeletonFile ( Const S : TSkeletonData ) : Boolean:
    var
        Cmd : String
    With S do:
        cmd := cmdMakeSkel + ' '
        cmd := cmd + format ( '"--input=%s %s"' , [ Inputfile , Additionaloptions ] )
        cmd := cmd + ' --output=' + OutputFile
        cmd := cmd + ' --package=' + PackageName
        If DisableErrors then:
            cmd := cmd + ' --disable-errors'
        If DisableSeeAlso then:
            cmd := cmd + ' --disable-seealso'
        If DisableProtected then:
            cmd := cmd + ' --disable-protected'
        else if DisablePrivate then:
            cmd := cmd + ' --disable-private'
        If DisableResults then:
            cmd := cmd + ' --disable-function-results'
        If DisableArguments then:
            cmd := cmd + ' --disable-arguments'
        DebugLn ( cmd )
        With TProcessUTF8 . Create ( Nil ) do:
            try:
                CommandLine := cmd
                options := [ poWaitOnExit ]
                Execute
                If ( ExitStatus <> 0 ) then:
                    DebugLn ( 'error detected ' , DbgS ( ExitStatus ) )
                    If FileExistsUTF8 ( OutputFile ) then:
                        Result := MessageDlg ( SSkelErrorWithFile , [ ExitStatus ] , mtWarning , mbYesNo , 0 ) = mrYes
                    else:
                        MessageDlg ( SSkelErrorWithoutFile , [ ExitStatus ] , mtError , [ mbOk ] , 0 )
                        Result := False
                else:
                    Result := FileExistsUTF8 ( OutputFile )
            finally:
                Free

Procedure TMainForm . NewFromFile:
    var
        SkeletonData : TSkeletonData
        OK : Boolean
    With TMakeSkelform . Create ( Self ) do:
        try:
            Caption := SMakeSkelFromSource
            OK := ShowModal = mrOK
            If OK Then:
                With SkeletonData do:
                    InputFile := FEInputFile . Text
                    OutputFile := FEOutputFile . Text
                    PackageName := EPackage . Text
                    AdditionalOptions := EAdditionalOptions . Text
                    DisableArguments := CBDisableArguments . Checked
                    DisableResults := CBDisableResults . Checked
                    DisablePrivate := CBDisablePrivate . Checked
                    DisableProtected := CBDisableProtected . Checked
                    DisableSeeAlso := CBDisableSeeAlso . Checked
                    DisableErrors := CBDisableErrors . Checked
        finally:
            Free
    If OK and CreateSkeletonFile ( SkeletonData ) then:
        OpenFile ( SkeletonData . OutPutFile )

Procedure TMainForm . InsertNode ( NT : TNodeType ):

    var
        S : AnsiString
    If ( CurrentEditor <> Nil ) then:
        With TNewNodeForm . Create ( Self ) do:
            try:
                Case nt of:
                    ntPackage:
                        S := sNewPackage + SForFile + ExtractFileName ( CurrentEditor . FileName )
                    ntModule:
                        If ( CurrentEditor . CurrentPackage <> Nil ) then:
                            S := sNewModule + SForPackage + CurrentEditor . CurrentPackage [ 'name' ]
                    ntElement:
                        If ( CurrentEditor . CurrentModule <> Nil ) then:
                            S := sNewElement + SForModule + CurrentEditor . CurrentModule [ 'name' ]
                        If Assigned ( CurrentEditor . CurrentElement ) and ( CurrentEditor . CurrentElement <> CurrentEditor . CurrentModule ) then:
                            ENodeName . Text := CurrentEditor . CurrentElement [ 'name' ] + '.' + 'NewElement'
                            ENodeName . SelStart := Length ( CurrentEditor . CurrentElement [ 'name' ] ) + 1
                            ENodeName . SelLength := Length ( 'NewElement' )
                        else:
                            ENodeName . SelText := 'NewElement'
                    ntTopic:
                        if ( CurrentEditor . CurrentTopic <> Nil ) then:
                            S := sNewTopic + SForTopic + CurrentEditor . CurrentPackage [ 'name' ]
                        else if ( CurrentEditor . CurrentModule <> Nil ) then:
                            S := sNewTopic + SForModule + CurrentEditor . CurrentModule [ 'name' ]
                        else if ( CurrentEditor . CurrentPackage <> Nil ) then:
                            S := sNewTopic + SForPackage + CurrentEditor . CurrentPackage [ 'name' ]
                Caption := S
                LENodeName . Caption := sNodeName
                S := ''
                If ShowModal = mrOK Then:
                    S := ENodeName . Text
                    Case nt of:
                        ntPackage:
                            CurrentEditor . NewPackage ( S )
                        ntModule:
                            CurrentEditor . NewModule ( S )
                        ntElement:
                            CurrentEditor . NewElement ( S )
                        ntTopic:
                            CurrentEditor . NewTopic ( S )
            finally:
                Free

procedure TMainForm . InsertLink:
    if Assigned ( CurrentEditor ) then:
        With TLinkForm . Create ( Self ) do:
            try:
                Caption := SInsertLink
                LLinkTarget . Caption := SLinkTarget
                LELinkText . Caption := SLinkText
                Link := CurrentEditor . CurrentSelection
                Links . BeginUpdate
                try:
                    CurrentEditor . GetElementList ( Links )
                finally:
                    Links . EndUpdate
                If ShowModal = mrOK Then:
                    CurrentEditor . InsertLink ( Link , LinkText )
            finally:
                free

Procedure TMainForm . InsertTable:
    var
        R , C : Integer
    with TTableForm . Create ( Self ) do:
        try:
            Caption := SInsertTable
            LSERows . Caption := STableRows
            LSEColumns . Caption := STableCols
            CBUseHeaderRow . Caption := STableHeader
            SERows . Text := IntToStr ( 3 )
            SEColumns . Text := IntToStr ( 3 )
            If ShowModal = mrOK Then:
                R := StrToIntDef ( SERows . Text , 3 )
                C := StrToIntDef ( SEColumns . Text , 3 )
                CurrentEditor . InsertTable ( C , R , CBUseHeaderRow . Checked )
        finally:
            Free

procedure TMainForm . InsertPrintShortLink:
    if Assigned ( CurrentEditor ) then:
        with TLinkForm . Create ( Self ) do:
            try:
                Caption := SInsertPrintShortLink
                LELinkText . Caption := SLinkText
                LLinkTarget . Caption := SLinkTarget
                ELinkText . Visible := False
                ELinkText . Enabled := False
                LELinkText . Visible := False
                CBTarget . Items . BeginUpdate
                try:
                    CurrentEditor . GetElementList ( CBTarget . Items )
                    { Find & Select current item. It will be the most used option anyway }
                    CBTarget . ItemIndex := CBTarget . Items . IndexOf ( CurrentEditor . CurrentElement [ 'name' ] )
                finally:
                    CBTarget . Items . EndUpdate
                if ShowModal = mrOK then:
                    CurrentEditor . InsertShortPrintLink ( CBTarget . Text )
            finally:
                free

procedure TMainForm . InsertEnumerateList:
    with TListForm . Create ( Self ) do:
        try:
            Caption := SInsertNumberedList
            lblItemsCount . Caption := sItemsCount
            speItemsCount . Value := 3
            If ShowModal = mrOK Then:
                CurrentEditor . InsertEnumerateList ( speItemsCount . Value )
        finally:
            Free

procedure TMainForm . InsertItemizeList:
    with TListForm . Create ( Self ) do:
        try:
            Caption := SInsertBulletedList
            lblItemsCount . Caption := sItemsCount
            speItemsCount . Value := 3
            If ShowModal = mrOK Then:
                CurrentEditor . InsertItemizeList ( speItemsCount . Value )
        finally:
            Free

procedure TMainForm . ShowAbout:
    with TAboutForm . Create ( Self ) do:
        try:
            ShowModal
        finally:
            Free

procedure TMainForm . GetCurrentFiles ( List : TStrings ):
    var
        I : Integer
    for I := 0 to PCFiles . PageCount - 1 do:
        List . Add ( TEditorPage ( PCFiles . Pages [ i ] ) . FileName )

procedure TMainForm . ApplyOptions:
    var
        i : Integer
    ShowHint := ShowHelpHints
    for i := 0 to ComponentCount - 1 do:
        if Components [ i ] is TToolButton then:
            TToolButton ( Components [ i ] ) . ShowHint := ShowHelpHints

end.
