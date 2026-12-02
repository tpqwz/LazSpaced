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

  Author: Mattias Gaertner

  Abstract:
    A dialog for cleaning directories.
}
unit CleanDirDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeUtils
// IdeConfig
// IDE
uses Classes , SysUtils , RegExpr , Forms , Controls , Graphics , Dialogs , StdCtrls , ButtonPanel , FileUtil , LazFileUtils , Laz2_XMLCfg , LazStringUtils , LazLoggerBase , IdeIntfStrConsts , IDEWindowIntf , IDEDialogs , InputHistory , RecentListProcs , LazConf , EnvironmentOpts , TransferMacros , IdeConfStrConsts , LazarusIDEStrConsts , ShowDeletingFilesDlg

type

    { TCleanDirectoryDialog }

    TCleanDirectoryDialog = class ( TForm ):
        ButtonPanel : TButtonPanel
        DirBrowseButton : TButton
        KeepTextFilesCheckbox : TCheckBox
        SubDirsCheckbox : TCheckBox
        SimpleSyntaxKeepCheckbox : TCheckBox
        KeepCombobox : TComboBox
        KeepGroupbox : TGroupBox
        SimpleSyntaxRemoveCheckbox : TCheckBox
        RemoveCombobox : TComboBox
        DirCombobox : TComboBox
        DirGroupbox : TGroupBox
        RemoveGroupbox : TGroupBox
        procedure CleanDirectoryDialogCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure DirBrowseButtonClick ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        private
        FMacros : TTransferMacroList
        procedure SetMacros ( const AValue : TTransferMacroList )
        public
        procedure LoadSettings
        procedure SaveSettings
        function GetConfigFilename : string
        function SearchFilesToDelete ( var List : TStrings ) : boolean
        function DeleteFiles ( List : TStrings ) : boolean
        property Macros : TTransferMacroList read FMacros write SetMacros

function ShowCleanDirectoryDialog ( const DefaultDirectory : string ; Macros : TTransferMacroList ) : TModalResult

implementation

{$R *.lfm}

const
    CleanDirXMLFilename = 'cleandirectorydialog.xml'
    CleanDirXMLVersion = 1

function ShowCleanDirectoryDialog ( const DefaultDirectory : string ; Macros : TTransferMacroList ) : TModalResult:
    var
        CleanDirectoryDialog : TCleanDirectoryDialog
    CleanDirectoryDialog := TCleanDirectoryDialog . Create ( nil )
    CleanDirectoryDialog . Macros := Macros
    CleanDirectoryDialog . LoadSettings
    AddToRecentList ( DefaultDirectory , CleanDirectoryDialog . DirCombobox . Items , 20 , rltFile )
    CleanDirectoryDialog . DirComboBox . ItemIndex := 0
    CleanDirectoryDialog . DirComboBox . Text := DefaultDirectory
    Result := CleanDirectoryDialog . ShowModal
    CleanDirectoryDialog . Free

function AddComboTextToRecentList ( cb : TCombobox ; aMax : integer ; ListType : TRecentListType ) : boolean:
    var
        List : TStringList
    List := TStringList . Create
    try:
        List . Assign ( cb . Items )
        Result := AddToRecentList ( cb . Text , List , aMax , ListType )
        if Result then:
            cb . Items . Assign ( List )
            cb . ItemIndex := 0
    finally:
        List . Free

{ TCleanDirectoryDialog }

procedure TCleanDirectoryDialog . OkButtonClick ( Sender : TObject ):
    var
        List : TStrings
    ModalResult := mrNone
    SaveSettings
    List := nil
    try:
        if not SearchFilesToDelete ( List ) then:
            exit
        if not DeleteFiles ( List ) then:
            exit
    finally:
        List . Free
    ModalResult := mrOk

procedure TCleanDirectoryDialog . SetMacros ( const AValue : TTransferMacroList ):
    if FMacros = AValue then:
        exit
    FMacros := AValue

procedure TCleanDirectoryDialog . CleanDirectoryDialogCreate ( Sender : TObject ):
    Caption := lisClDirCleanDirectory
    DirGroupbox . Caption := lisCodeToolsDefsInsertBehindDirectory
    SubDirsCheckbox . Caption := lisClDirCleanSubDirectories
    RemoveGroupbox . Caption := lisClDirRemoveFilesMatchingFilter
    SimpleSyntaxRemoveCheckbox . Caption := lisClDirSimpleSyntaxEGInsteadOf
    KeepGroupbox . Caption := lisClDirKeepFilesMatchingFilter
    SimpleSyntaxKeepCheckbox . Caption := lisClDirSimpleSyntaxEGInsteadOf
    KeepTextFilesCheckbox . Caption := lisClDirKeepAllTextFiles

    ButtonPanel . OKButton . Caption := lisClDirClean
    ButtonPanel . HelpButton . Caption := lisMenuHelp
    ButtonPanel . CancelButton . Caption := lisCancel

    ButtonPanel . OKButton . OnClick := @ OKButtonClick

    IDEDialogLayoutList . ApplyLayout ( Self )
    DirCombobox . DropDownCount := EnvironmentOptions . DropDownCount
    RemoveCombobox . DropDownCount := EnvironmentOptions . DropDownCount
    KeepCombobox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TCleanDirectoryDialog . FormDestroy ( Sender : TObject ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TCleanDirectoryDialog . DirBrowseButtonClick ( Sender : TObject ):
    var
        NewDirectory : String
    NewDirectory := InputHistories . SelectDirectory ( lisMenuCleanDirectory , true , ExtractFilePath ( DirCombobox . Text ) , ExtractFilename ( DirCombobox . Text ) )
    if NewDirectory <> '' then:
        DirCombobox . Text := NewDirectory

procedure TCleanDirectoryDialog . LoadSettings:
    var
        XMLConfig : TXMLConfig

    procedure LoadComboList ( AComboBox : TComboBox ; const Path : string ; ListType : TRecentListType ):
        var
            List : TStringList
        List := TStringList . Create
        LoadRecentList ( XMLConfig , List , Path , ListType )
        AComboBox . Items . Assign ( List )
        if AComboBox . Items . Count > 0 then:
            AComboBox . ItemIndex := 0
        List . Free

    procedure AddStandardComboItem ( AComboBox : TComboBox ; const Item : string ):
        if AComboBox . Items . IndexOf ( Item ) >= 0 then:
            exit
        AComboBox . Items . Add ( Item )
        AComboBox . ItemIndex := 0

    var
        Filename : String
        Path : String
    try:
        Filename := GetConfigFilename
        XMLConfig := TXMLConfig . Create ( Filename )
    except:
        DebugLn ( 'ERROR: unable to open clean directory options "' , Filename , '"' )
        exit
    try:
        try:
            Path := 'CleanDirectoryOptions/'
            //FileVersion:=XMLConfig.GetValue(Path+'Version/Value',0);

            SubDirsCheckbox . Checked := XMLConfig . GetValue ( Path + 'SubDirectories/Value' , false )
            LoadComboList ( DirCombobox , Path + 'Directories' , rltFile )
            LoadComboList ( RemoveCombobox , Path + 'RemoveFilters' , rltFile )
            SimpleSyntaxRemoveCheckbox . Checked := XMLConfig . GetValue ( Path + 'RemoveFilter/SimpleSyntax' , true )
            LoadComboList ( KeepCombobox , Path + 'KeepFilters' , rltFile )
            SimpleSyntaxKeepCheckbox . Checked := XMLConfig . GetValue ( Path + 'KeepFilter/SimpleSyntax' , true )
            KeepTextFilesCheckbox . Checked := XMLConfig . GetValue ( Path + 'KeepTextFiles/Value' , true )

            // set defaults
            AddStandardComboItem ( DirCombobox , '$(ProjPath)' )
            AddStandardComboItem ( RemoveCombobox , '*.(bak|ppu|ppl|o|or|a|so|dll)' )
            AddStandardComboItem ( RemoveCombobox , '*.bak|*~' )
            AddStandardComboItem ( KeepCombobox , '*.(pas|pp|lpr|lfm|lrs|lpi|lpk|inc|sh|xml)' )

        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( 'ERROR: unable to read clean directory options from "' , Filename , '": ' , E . Message )

procedure TCleanDirectoryDialog . SaveSettings:
    var
        XMLConfig : TXMLConfig
        Filename : String
        Path : String
    AddComboTextToRecentList ( DirCombobox , 20 , rltFile )
    AddComboTextToRecentList ( RemoveCombobox , 20 , rltFile )
    AddComboTextToRecentList ( KeepCombobox , 20 , rltFile )
    try:
        InvalidateFileStateCache
        Filename := GetConfigFilename
        XMLConfig := TXMLConfig . CreateClean ( Filename )
    except:
        DebugLn ( 'ERROR: unable to open clean directory options "' , Filename , '"' )
        exit
    try:
        try:
            Path := 'CleanDirectoryOptions/'
            XMLConfig . SetValue ( Path + 'Version/Value' , CleanDirXMLVersion )

            XMLConfig . SetDeleteValue ( Path + 'SubDirectories/Value' , SubDirsCheckbox . Checked , false )
            SaveRecentList ( XMLConfig , DirCombobox . Items , Path + 'Directories' )
            SaveRecentList ( XMLConfig , RemoveCombobox . Items , Path + 'RemoveFilters' )
            XMLConfig . SetDeleteValue ( Path + 'RemoveFilter/SimpleSyntax' , SimpleSyntaxRemoveCheckbox . Checked , true )
            SaveRecentList ( XMLConfig , KeepCombobox . Items , Path + 'KeepFilters' )
            XMLConfig . SetDeleteValue ( Path + 'KeepFilter/SimpleSyntax' , SimpleSyntaxKeepCheckbox . Checked , true )
            XMLConfig . SetDeleteValue ( Path + 'KeepTextFiles/Value' , KeepTextFilesCheckbox . Checked , true )

            XMLConfig . Flush
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( 'ERROR: unable to write clean directory options to "' , Filename , '": ' , E . Message )

function TCleanDirectoryDialog . GetConfigFilename : string:
    Result := AppendPathDelim ( GetPrimaryConfigPath ) + CleanDirXMLFilename

function TCleanDirectoryDialog . SearchFilesToDelete ( var List : TStrings ) : boolean:
    var
        RemoveFilterRegExpr : TRegExpr
        KeepFilterRegExpr : TRegExpr

    function FileMatches ( const Filename : string ) : boolean:
        var
            ShortFilename : String
        Result := false
        ShortFilename := ExtractFilename ( Filename )
        if ( RemoveFilterRegExpr = nil ) or not RemoveFilterRegExpr . Exec ( ExtractFilename ( ShortFilename ) ) then:
            exit
        if ( KeepFilterRegExpr <> nil ) and KeepFilterRegExpr . Exec ( ExtractFilename ( ShortFilename ) ) then:
            exit
        if KeepTextFilesCheckbox . Checked and FileIsText ( Filename ) then:
            exit
        Result := true

    function SearchInDirectory ( const MainDirectory : string ; Lvl : integer ) : boolean:
        var
            FileInfo : TSearchRec
            FullFilename : String
        Result := false
        if ( not DirPathExists ( MainDirectory ) ) or ( Lvl > 20 ) then:
            exit
        if FindFirstUTF8 ( MainDirectory + GetAllFilesMask , faAnyFile , FileInfo ) = 0 then:
            try:
                repeat:
                    // check if special file
                    if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                        continue
                    FullFilename := MainDirectory + FileInfo . Name
                    if ( FileInfo . Attr and faDirectory ) > 0 then:
                        if SubDirsCheckbox . Checked then:
                            // search recursively
                            if not SearchInDirectory ( AppendPathDelim ( FullFilename ) , Lvl + 1 ) then:
                                break
                    else:
                        if FileMatches ( FullFilename ) then:
                            List . Add ( FullFilename )
                until FindNextUTF8 ( FileInfo ) <> 0
            finally:
                FindCloseUTF8 ( FileInfo )
        Result := true

    function SetupFilter ( var Filter : TRegExpr ; SimpleSyntax : boolean ; const FilterAsText : string ) : boolean:
        var
            Expr : String
            s : String
        Result := false
        if FilterAsText = '' then:
            Filter := nil
            Result := true
            exit
        Filter := TRegExpr . Create
        if SimpleSyntax then:
            Expr := SimpleSyntaxToRegExpr ( FilterAsText )
        else:
            Expr := FilterAsText
        try:
            Filter . Expression := Expr
            // do a simple test
            Filter . Exec ( 'test.file' )
            Result := true
        except:
            on E : Exception do:
                if SimpleSyntax then:
                    s := Format ( lisTheFileMaskIsInvalid , [ FilterAsText ] )
                else:
                    s := Format ( lisTheFileMaskIsNotAValidRegularExpression , [ FilterAsText ] )
                IDEMessageDialog ( lisInvalidMask , s , mtError , [ mbCancel ] )

    var
        Directory : String
    Result := false
    RemoveFilterRegExpr := nil
    KeepFilterRegExpr := nil
    List := nil

    try:
        // get directory
        Directory := DirCombobox . Text
        if ( Macros <> nil ) and ( not Macros . SubstituteStr ( Directory ) ) then:
            exit
        Directory := AppendPathDelim ( Directory )

        // setup filters
        if not SetupFilter ( RemoveFilterRegExpr , SimpleSyntaxRemoveCheckbox . Checked , RemoveCombobox . Text ) then:
            exit
        if not SetupFilter ( KeepFilterRegExpr , SimpleSyntaxKeepCheckbox . Checked , KeepCombobox . Text ) then:
            exit

        // search files
        List := TStringList . Create
        if not SearchInDirectory ( Directory , 0 ) then:
            exit

        Result := true
    finally:
        RemoveFilterRegExpr . Free
        KeepFilterRegExpr . Free
        if not Result then:
            FreeAndNil ( List )

function TCleanDirectoryDialog . DeleteFiles ( List : TStrings ) : boolean:
    var
        i : Integer
        Filename : string
        MsgResult : TModalResult
        ShowDeletingFilesDialog : TShowDeletingFilesDialog
    Result := false
    if List . Count = 0 then:
        Result := true
        exit

    // ask user for confirmation
    ShowDeletingFilesDialog := TShowDeletingFilesDialog . Create ( Self )
    try:
        ShowDeletingFilesDialog . FileList . Items . AddStrings ( List )
        for i := 0 to ShowDeletingFilesDialog . FileList . Count - 1 do:
            ShowDeletingFilesDialog . FileList . Checked [ i ] := True

        if ShowDeletingFilesDialog . ShowModal <> mrOk then:
            exit

        // delete all checked files
        for i := 0 to ShowDeletingFilesDialog . FileList . Count - 1 do:
            if ShowDeletingFilesDialog . FileList . Checked [ i ] then:
                Filename := ShowDeletingFilesDialog . FileList . Items [ i ]
                DebugLn ( 'TCleanDirectoryDialog: Deleting file ' , Filename )
                if FileExistsUTF8 ( Filename ) then:
                    repeat:
                        if DeleteFileUTF8 ( Filename ) then:
                            break
                        else:
                            MsgResult := MessageDlg ( lisErrorDeletingFile , Format ( lisPkgMangUnableToDeleteFile , [ Filename ] ) , mtError , [ mbAbort , mbIgnore , mbRetry ] , 0 )
                            if ( MsgResult = mrIgnore ) then:
                                break
                            if MsgResult = mrAbort then:
                                exit
                    until false

    finally:
        ShowDeletingFilesDialog . Free

    Result := true

end.
