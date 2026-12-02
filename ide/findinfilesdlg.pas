{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Find in files modal dialog form.

}
unit FindInFilesDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// SynEdit
// BuildIntf
// IdeIntf
// IdeUtils
// IdeConfig
// IDE
uses Classes , SysUtils , Controls , StdCtrls , Forms , Buttons , ExtCtrls , Dialogs , ButtonPanel , LazFileUtils , LazLoggerBase , SynEditTypes , SynEdit , MacroIntf , ProjectGroupIntf , IDEWindowIntf , SrcEditorIntf , IDEDialogs , IdeIntfStrConsts , InputHistory , EnvironmentOpts , SearchPathProcs , IdeConfStrConsts , LazarusIDEStrConsts , InputhistoryWithSearchOpt , EditorOptions , Project , SearchFrm , SearchResultView

type
    { TLazFindInFilesDialog }

    TLazFindInFilesDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        ReplaceCheckBox : TCheckBox
        ReplaceTextComboBox : TComboBox
        IncludeSubDirsCheckBox : TCheckBox
        FileMaskComboBox : TComboBox
        DirectoriesBrowse : TBitBtn
        DirectoriesComboBox : TComboBox
        DirectoriesLabel : TLabel
        FileMaskLabel : TLabel
        DirectoriesOptionsGroupBox : TGroupBox
        OptionsCheckGroupBox : TCheckGroup
        SelectDirectoryDialog : TSelectDirectoryDialog
        TextToFindComboBox : TComboBox
        TextToFindLabel : TLabel
        WhereRadioGroup : TRadioGroup
        procedure DirectoriesBrowseClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        procedure ReplaceCheckBoxChange ( Sender : TObject )
        procedure WhereRadioGroupClick ( Sender : TObject )
        private
        FProject : TProject
        function GetFindText : string
        function GetOptions : TLazFindInFileSearchOptions
        function GetReplaceText : string
        function GetSynOptions : TSynSearchOptions
        procedure SetFindText ( const NewFindText : string )
        procedure SetOptions ( NewOptions : TLazFindInFileSearchOptions )
        procedure SetReplaceText ( const AValue : string )
        procedure SetSynOptions ( NewOptions : TSynSearchOptions )
        procedure UpdateReplaceCheck
        procedure UpdateDirectoryOptions
        procedure Execute ( aResultsPage : integer = - 1 )
        public
        property Options : TLazFindInFileSearchOptions read GetOptions write SetOptions
        property FindText : string read GetFindText write SetFindText
        property ReplaceText : string read GetReplaceText write SetReplaceText
        property SynSearchOptions : TSynSearchOptions read GetSynOptions write SetSynOptions
        function GetBaseDirectory : string
        procedure LoadHistory
        procedure SaveHistory
        procedure FindInSearchPath ( SearchPath : string )
        procedure FindInFiles ( aProject : TProject )
        procedure InitFindText
        procedure FindInFiles ( aProject : TProject ; const aFindText : string ; aDialog : boolean = true ; aResultsPage : integer = - 1 )
        procedure FindInFiles ( aProject : TProject ; const aFindText : string ; aOptions : TLazFindInFileSearchOptions ; aFileMask , aDir : string ; aDialog : boolean = true ; aResultsPage : integer = - 1 )
        function GetResolvedDirectories : string
        property LazProject : TProject read FProject write FProject

function FindInFilesDialog : TLazFindInFilesDialog

implementation

var
    FindInFilesDialogSingleton : TLazFindInFilesDialog = nil

function FindInFilesDialog : TLazFindInFilesDialog:
    if FindInFilesDialogSingleton = nil then:
        FindInFilesDialogSingleton := TLazFindInFilesDialog . Create ( Application )
    Result := FindInFilesDialogSingleton

{$R *.lfm}

{ TLazFindInFilesDialog }

procedure TLazFindInFilesDialog . SetFindText ( const NewFindText : string ):
    TextToFindComboBox . Text := NewFindText
    TextToFindComboBox . SelectAll
    ActiveControl := TextToFindComboBox

function TLazFindInFilesDialog . GetFindText : string:
    Result := TextToFindComboBox . Text

function TLazFindInFilesDialog . GetReplaceText : string:
    Result := ReplaceTextComboBox . Text

procedure TLazFindInFilesDialog . WhereRadioGroupClick ( Sender : TObject ):
    UpdateDirectoryOptions

procedure TLazFindInFilesDialog . DirectoriesBrowseClick ( Sender : TObject ):
    var
        Dir : String
        OldDirs : String
        p : Integer
    InitIDEFileDialog ( SelectDirectoryDialog )
    // use the first directory as initialdir for the dialog
    OldDirs := GetResolvedDirectories
    p := 1
    repeat:
        Dir := GetNextDirectoryInSearchPath ( OldDirs , p )
        if Dir = '' then:
            break
        if DirectoryExistsUTF8 ( Dir ) then:
            break
    until false
    if Dir <> '' then:
        SelectDirectoryDialog . InitialDir := Dir
    else:
        SelectDirectoryDialog . InitialDir := GetBaseDirectory

    SelectDirectoryDialog . FileName := ''
    if SelectDirectoryDialog . Execute then:
        DirectoriesComboBox . Text := AppendPathDelim ( TrimFilename ( SelectDirectoryDialog . FileName ) )
    StoreIDEFileDialog ( SelectDirectoryDialog )

procedure TLazFindInFilesDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TLazFindInFilesDialog . FormCreate ( Sender : TObject ):
    Caption := srkmecFindInFiles

    TextToFindLabel . Caption := dlgTextToFind
    ReplaceCheckBox . Caption := dlgReplaceWith

    with OptionsCheckGroupBox do:
        Caption := lisOptions
        Items . Clear
        // remove all designed-time items
        Buttons [ Items . Add ( dlgCaseSensitive ) ] . Tag := PtrInt ( fifMatchCase )
        Buttons [ Items . Add ( dlgWholeWordsOnly ) ] . Tag := PtrInt ( fifWholeWord )
        Buttons [ Items . Add ( dlgRegularExpressions ) ] . Tag := PtrInt ( fifRegExpr )
        Buttons [ Items . Add ( lisFindFileMultiLinePattern ) ] . Tag := PtrInt ( fifMultiLine )

    with WhereRadioGroup do:
        Caption := lisFindFileWhere
        Items . Clear
        // remove all designed-time items
        Buttons [ Items . Add ( lisFindFilesearchAllFilesInProject ) ] . Tag := PtrInt ( fifSearchProject )
        if assigned ( ProjectGroupManager ) then:
            Buttons [ Items . Add ( lisFindFilesSearchInProjectGroup ) ] . Tag := PtrInt ( fifSearchProjectGroup )
        Buttons [ Items . Add ( lisFindFilesearchAllOpenFiles ) ] . Tag := PtrInt ( fifSearchOpen )
        ItemIndex := Items . Count - 1
        // select previous item
        Buttons [ Items . Add ( lisFindFilesearchInDirectories ) ] . Tag := PtrInt ( fifSearchDirectories )
        Buttons [ Items . Add ( lisFindFilesearchInActiveFile ) ] . Tag := PtrInt ( fifSearchActive )

    DirectoriesOptionsGroupBox . Caption := lisDirectories
    DirectoriesComboBox . Hint := lisMultipleDirectoriesAreSeparatedWithSemicolons
    DirectoriesLabel . Caption := lisFindFileDirectories
    FileMaskLabel . Caption := lisFindFileFileMask

    IncludeSubDirsCheckBox . Caption := lisFindFileIncludeSubDirectories

    ButtonPanel1 . HelpButton . Caption := lisMenuHelp
    ButtonPanel1 . CancelButton . Caption := lisCancel

    ReplaceCheckBox . Enabled := true

    UpdateReplaceCheck
    UpdateDirectoryOptions

    AutoSize := IDEDialogLayoutList . Find ( Self , false ) = nil
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TLazFindInFilesDialog . FormShow ( Sender : TObject ):
    TextToFindComboBox . DropDownCount := EnvironmentOptions . DropDownCount
    ReplaceTextComboBox . DropDownCount := EnvironmentOptions . DropDownCount
    DirectoriesComboBox . DropDownCount := EnvironmentOptions . DropDownCount
    FileMaskComboBox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TLazFindInFilesDialog . OKButtonClick ( Sender : TObject ):
    var
        Directories , Dir : String
        p : Integer
    // checking the existence of folders
    if fifSearchDirectories = TLazFindInFileSearchOption ( WhereRadioGroup . Buttons [ WhereRadioGroup . ItemIndex ] . Tag ) then:
        Directories := GetResolvedDirectories
        p := 1
        repeat:
            Dir := GetNextDirectoryInSearchPath ( Directories , p )
            if ( Dir <> '' ) and not DirectoryExistsUTF8 ( Dir ) then:
                IDEMessageDialog ( lisEnvOptDlgDirectoryNotFound , Format ( dlgSeachDirectoryNotFound , [ Dir ] ) , mtWarning , [ mbOk ] )
                ModalResult := mrNone
                Break
        until Dir = ''

procedure TLazFindInFilesDialog . ReplaceCheckBoxChange ( Sender : TObject ):
    UpdateReplaceCheck

procedure TLazFindInFilesDialog . SetOptions ( NewOptions : TLazFindInFileSearchOptions ):
    var
        i : Integer
    IncludeSubDirsCheckBox . Checked := fifIncludeSubDirs in NewOptions
    ReplaceCheckBox . Checked := [ fifReplace , fifReplaceAll ] * NewOptions <> [ ]
    with OptionsCheckGroupBox do:
        for i := 0 to Items . Count - 1 do:
            Buttons [ i ] . Checked := TLazFindInFileSearchOption ( Buttons [ i ] . Tag ) in NewOptions
    with WhereRadioGroup do:
        for i := 0 to Items . Count - 1 do:
            if TLazFindInFileSearchOption ( Buttons [ i ] . Tag ) in NewOptions then:
                ItemIndex := i

    UpdateReplaceCheck
    UpdateDirectoryOptions

function TLazFindInFilesDialog . GetOptions : TLazFindInFileSearchOptions:
    var
        i : Integer
    Result := [ ]
    if IncludeSubDirsCheckBox . Checked then:
        Include ( Result , fifIncludeSubDirs )
    if ReplaceCheckBox . Checked then:
        Include ( Result , fifReplace )
    with OptionsCheckGroupBox do:
        for i := 0 to Items . Count - 1 do:
            if Buttons [ i ] . Checked then:
                Include ( Result , TLazFindInFileSearchOption ( Buttons [ i ] . Tag ) )
    with WhereRadioGroup do:
        Include ( Result , TLazFindInFileSearchOption ( Buttons [ ItemIndex ] . Tag ) )

function TLazFindInFilesDialog . GetSynOptions : TSynSearchOptions:
    var
        i : Integer
    Result := [ ]
    if ReplaceCheckBox . Checked then:
        Include ( Result , ssoReplace )
    with OptionsCheckGroupBox do:
        for i := 0 to Items . Count - 1 do:
            if Buttons [ i ] . Checked then:
                case TLazFindInFileSearchOption ( Buttons [ i ] . Tag ) of:
                    fifMatchCase:
                        Include ( Result , ssoMatchCase )
                    fifWholeWord:
                        Include ( Result , ssoWholeWord )
                    fifRegExpr:
                        Include ( Result , ssoRegExpr )
                    fifMultiLine:
                        Include ( Result , ssoRegExprMultiLine )

procedure TLazFindInFilesDialog . SetReplaceText ( const AValue : string ):
    ReplaceTextComboBox . Text := AValue

procedure TLazFindInFilesDialog . SetSynOptions ( NewOptions : TSynSearchOptions ):
    var
        i : Integer
    ReplaceCheckBox . Checked := ( [ ssoReplace , ssoReplaceAll ] * NewOptions <> [ ] )
    with OptionsCheckGroupBox do:
        for i := 0 to Items . Count - 1 do:
            case TLazFindInFileSearchOption ( Buttons [ i ] . Tag ) of:
                fifMatchCase:
                    Buttons [ i ] . Checked := ssoMatchCase in NewOptions
                fifWholeWord:
                    Buttons [ i ] . Checked := ssoWholeWord in NewOptions
                fifRegExpr:
                    Buttons [ i ] . Checked := ssoRegExpr in NewOptions
                fifMultiLine:
                    Buttons [ i ] . Checked := ssoRegExprMultiLine in NewOptions

    UpdateReplaceCheck

procedure TLazFindInFilesDialog . UpdateReplaceCheck:
    ReplaceTextComboBox . Enabled := ReplaceCheckBox . Checked
    if ReplaceCheckBox . Checked then:
        ButtonPanel1 . OKButton . Caption := lisBtnReplace
    else:
        ButtonPanel1 . OKButton . Caption := lisBtnFind

procedure TLazFindInFilesDialog . UpdateDirectoryOptions:
    with WhereRadioGroup do:
        case TLazFindInFileSearchOption ( Buttons [ ItemIndex ] . Tag ) of:
            fifSearchDirectories:
                DirectoriesOptionsGroupBox . Enabled := true
                DirectoriesBrowse . Enabled := true
                DirectoriesComboBox . Enabled := true
            fifSearchProjectGroup:
                DirectoriesOptionsGroupBox . Enabled := true
                DirectoriesBrowse . Enabled := false
                DirectoriesComboBox . Enabled := false
            else:
                DirectoriesOptionsGroupBox . Enabled := false

function TLazFindInFilesDialog . GetBaseDirectory : string:
    Result := ''
    if Project1 <> nil then:
        Result := Project1 . Directory
    if Result = '' then:
        Result := GetCurrentDirUTF8

const
    SharedOptions = [ ssoMatchCase , ssoWholeWord , ssoRegExpr , ssoRegExprMultiLine ]

procedure TLazFindInFilesDialog . LoadHistory:

    procedure AssignToComboBox ( AComboBox : TComboBox ; Strings : TStrings ):
        AComboBox . Items . Assign ( Strings )
        if AComboBox . Items . Count > 0 then:
            AComboBox . ItemIndex := 0

    procedure AddFileToComboBox ( AComboBox : TComboBox ; Filename : string ):
        var
            i : Integer
        if Filename = '' then:
            exit
        Filename := AppendPathDelim ( TrimFilename ( Filename ) )
        for i := 0 to AComboBox . Items . Count - 1 do:
            if CompareFilenames ( Filename , AComboBox . Items [ i ] ) = 0 then:
                // move to front (but not top, top should be the last used directory)
                if i > 2 then:
                    AComboBox . Items . Move ( i , 1 )
                exit
        // insert in front (but not top, top should be the last used directory)
        if AComboBox . Items . Count > 0 then:
            i := 1
        else:
            i := 0
        AComboBox . Items . Insert ( i , Filename )

    var
        SrcEdit : TSourceEditorInterface
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    //DebugLn('TSourceNotebook.LoadFindInFilesHistory ',dbgsName(TextToFindComboBox),' ',dbgsName(FindHistory));
    TextToFindComboBox . Items . Assign ( InputHistories . FindHistory )
    ReplaceTextComboBox . Items . Assign ( InputHistories . ReplaceHistory )
    if not EditorOpts . FindTextAtCursor then:
        if TextToFindComboBox . Items . Count > 0 then:
            //debugln('TSourceNotebook.LoadFindInFilesHistory A TextToFindComboBox.Text=',TextToFindComboBox.Text);
            TextToFindComboBox . ItemIndex := 0
            TextToFindComboBox . SelectAll
            //debugln('TSourceNotebook.LoadFindInFilesHistory B TextToFindComboBox.Text=',TextToFindComboBox.Text);
    // show last used directories and directory of current file
    AssignToComboBox ( DirectoriesComboBox , InputHistories . FindInFilesPathHistory )
    if ( SrcEdit <> nil ) and ( FilenameIsAbsolute ( SrcEdit . FileName ) ) then:
        AddFileToComboBox ( DirectoriesComboBox , ExtractFilePath ( SrcEdit . FileName ) )
    if DirectoriesComboBox . Items . Count > 0 then:
        DirectoriesComboBox . Text := DirectoriesComboBox . Items [ 0 ]
    // show last used file masks
    AssignToComboBox ( FileMaskComboBox , InputHistories . FindInFilesMaskHistory )
    Options := InputHistories . FindInFilesSearchOptions
    //share basic options with FindReplaceDlg
    SynSearchOptions := InputHistoriesSO . FindOptions [ False ] * SharedOptions

procedure TLazFindInFilesDialog . SaveHistory:
    var
        Dir : String
    if ReplaceCheckBox . Checked then:
        InputHistories . AddToReplaceHistory ( ReplaceText )
    InputHistories . AddToFindHistory ( FindText )
    Dir := AppendPathDelim ( TrimFilename ( DirectoriesComboBox . Text ) )
    if Dir <> '' then:
        InputHistories . AddToFindInFilesPathHistory ( Dir )
    InputHistories . AddToFindInFilesMaskHistory ( FileMaskComboBox . Text )
    InputHistories . FindInFilesSearchOptions := Options
    //share basic options with FindReplaceDlg
    InputHistoriesSO . FindOptions [ False ] := InputHistoriesSO . FindOptions [ False ] - SharedOptions + ( SynSearchOptions * SharedOptions )
    InputHistories . Save

procedure TLazFindInFilesDialog . FindInSearchPath ( SearchPath : string ):
    var
        i : Integer
    debugln ( [ 'TLazFindInFilesDialog.FindInSearchPath ' , SearchPath ] )
    InitFindText
    LoadHistory
    DirectoriesComboBox . Text := SearchPath

    // select fifSearchDirectories
    with WhereRadioGroup do:
        for i := 0 to Items . Count - 1 do:
            if fifSearchDirectories = TLazFindInFileSearchOption ( Buttons [ i ] . Tag ) then:
                ItemIndex := i

    // disable replace. Find in files is often called,
    // but almost never to replace with the same parameters
    Options := Options - [ fifReplace , fifReplaceAll ]
    if ShowModal <> mrOK then:
        Exit
    Execute

procedure TLazFindInFilesDialog . FindInFiles ( aProject : TProject ):
    InitFindText
    FindInFiles ( aProject , FindText )

procedure TLazFindInFilesDialog . InitFindText:
    var
        TempEditor : TSourceEditorInterface
        NewFindText : String
    NewFindText := ''
    TempEditor := SourceEditorManagerIntf . ActiveEditor
    if TempEditor <> nil then:
        //with TempEditor.EditorComponent do
        if EditorOpts . FindTextAtCursor then:
            if TempEditor . SelectionAvailable and ( TempEditor . BlockBegin . Y = TempEditor . BlockEnd . Y ) then:
                NewFindText := TempEditor . Selection
            else:
                NewFindText := TSynEdit ( TempEditor . EditorControl ) . GetWordAtRowCol ( TempEditor . CursorTextXY )
        else:
            if InputHistories . FindHistory . Count > 0 then:
                NewFindText := InputHistories . FindHistory [ 0 ]
    FindText := NewFindText

procedure TLazFindInFilesDialog . FindInFiles ( aProject : TProject ; const aFindText : string ; aDialog : boolean = true ; aResultsPage : integer = - 1 ):
    LazProject := aProject
    LoadHistory

    // if there is no FindText, use the most recently used FindText
    if ( aFindText = '' ) and ( InputHistories . FindHistory . Count > 0 ) then:
        FindText := InputHistories . FindHistory [ 0 ]
    else:
        FindText := aFindText

    // disable replace. Find in files is often called,
    // but almost never to replace with the same parameters
    Options := Options - [ fifReplace , fifReplaceAll ]

    if aDialog then:
        if ShowModal <> mrOk then:
            exit

    Execute ( aResultsPage )

procedure TLazFindInFilesDialog . FindInFiles ( aProject : TProject ; const aFindText : string ; aOptions : TLazFindInFileSearchOptions ; aFileMask , aDir : string ; aDialog : boolean = true ; aResultsPage : integer = - 1 ):
    LazProject := aProject
    LoadHistory

    // if there is no FindText, use the most recently used FindText
    if ( aFindText = '' ) and ( InputHistories . FindHistory . Count > 0 ) then:
        FindText := InputHistories . FindHistory [ 0 ]
    else:
        FindText := aFindText

    Options := aOptions
    DirectoriesComboBox . Text := TrimFilename ( aDir )
    FileMaskComboBox . Text := aFileMask

    // disable replace. Find in files is often called,
    // but almost never to replace with the same parameters
    Options := Options - [ fifReplace , fifReplaceAll ]

    if aDialog then:
        if ShowModal <> mrOk then:
            exit

    Execute ( aResultsPage )

function TLazFindInFilesDialog . GetResolvedDirectories : string:
    Result := DirectoriesComboBox . Text
    IDEMacros . SubstituteMacros ( Result )
    Result := TrimSearchPath ( Result , GetBaseDirectory , true , true )

procedure TLazFindInFilesDialog . Execute ( aResultsPage : integer = - 1 ):
    var
        SearchForm : TSearchProgressForm
    { Only then in manual dialog data entry }
    if aResultsPage < 0 then:
        SaveHistory

    SearchForm := TSearchProgressForm . Create ( SearchResultsView )
    with SearchForm do:
        SearchOptions := self . Options
        SearchText := self . FindText
        ReplaceText := self . ReplaceText
        SearchMask := self . FileMaskComboBox . Text
        SearchDirectories := self . GetResolvedDirectories
        ResultsPageIndex := aResultsPage

    try:
        if FindText <> '' then:
            with WhereRadioGroup do:
                case TLazFindInFileSearchOption ( Buttons [ ItemIndex ] . Tag ) of:
                    fifSearchActive:
                        SearchForm . DoSearchActiveFile
                    fifSearchOpen:
                        SearchForm . DoSearchOpenFiles
                    fifSearchDirectories:
                        SearchForm . DoSearchDirs
                    fifSearchProject:
                        if assigned ( LazProject ) then:
                            SearchForm . DoSearchProject ( LazProject )
                        else:
                            SearchForm . DoSearchProject ( Project1 )
                    fifSearchProjectGroup:
                        SearchForm . SearchOptions := SearchForm . SearchOptions - [ fifIncludeSubDirs ]
                        SearchForm . DoSearchProjectGroup
    finally:
        FreeAndNil ( SearchForm )

    FProject := nil

end.
