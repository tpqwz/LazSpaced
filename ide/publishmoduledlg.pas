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

  Author: Juha Manninen

  Abstract:
    - TPublishModuleDialog
    The dialog for TPublishModuleOptions to publish projects and packages.

}
unit PublishModuleDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// IdeUtils
// IdeConfig
// IDE
uses Classes , SysUtils , StrUtils , Zipper , System . UITypes , LCLType , Forms , StdCtrls , Dialogs , Buttons , ButtonPanel , LCLIntf , FileUtil , LazFileUtils , LazStringUtils , LazLoggerBase , LazUTF8 , ProjPackIntf , CompOptsIntf , PublishModuleIntf , IdeIntfStrConsts , IDEWindowIntf , IDEDialogs , IDEImagesIntf , LazIDEIntf , InputHistory , EnvironmentOpts , IDEOptionDefs , RecentListProcs , IdeConfStrConsts , ProjectDefs , Project , PackageDefs , LazarusIDEStrConsts , CompilerOptions

type
    { TPublishModuleDialog }

    TPublishModuleDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        OpenInFileManCheckbox : TCheckBox
        DestDirGroupBox : TGroupBox
        DestDirComboBox : TComboBox
        BrowseDestDirBitBtn : TBitBtn
        FilterCombobox : TComboBox
        FilterSimpleSyntaxCheckbox : TCheckBox
        NoteLabel : TLabel
        OptionsGroupbox : TGroupBox
        CompressCheckbox : TCheckBox
        UseFiltersCheckbox : TCheckBox
        procedure BrowseDestDirBitBtnCLICK ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure OkButtonCLICK ( Sender : TObject )
        procedure SaveSettingsButtonClick ( Sender : TObject )
        procedure UseFiltersCheckboxClick ( Sender : TObject )
        private
        FActivated : Boolean
        FOptions : TPublishModuleOptions
        procedure SetComboBox ( AComboBox : TComboBox ; const NewText : string ; MaxItemCount : integer )
        procedure LoadHistoryLists
        procedure SaveHistoryLists
        procedure SetOptions ( const AValue : TPublishModuleOptions )
        function CheckFilter : boolean
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure LoadFromOptions ( SrcOpts : TPublishModuleOptions )
        procedure SaveToOptions ( DestOpts : TPublishModuleOptions )
        property Options : TPublishModuleOptions read FOptions write SetOptions

    { TPublisher }

    TPublisher = class ( TFileSearcher ):
        private
        FOptions : TPublishModuleOptions
        FProjPack : TIDEProjPackBase
        FSrcDir , FDestDir : string
        // TopDir contains all project/package directories.
        //  Some of them may be above the main project/package directory.
        FTopDir : string
        // Project/package member files already copied. Not copied again by filters.
        FCopiedFiles : TStringListUTF8Fast
        // Copying by filters failed.
        FCopyFailedCount : Integer
        FProjDirs : TStringListUTF8Fast
        FBackupDir , FLibDir : String
        procedure AdjustTopDir ( const AFileName : string )
        function CopyAFile ( const AFileName : string ) : TModalResult
        function CopyProjectFiles : TModalResult
        function CopyPackageFiles : TModalResult
        function WriteProjectInfo : TModalResult
        function WritePackageInfo : TModalResult
        function IsDrive ( const AName : String ) : Boolean
        function Compress : TModalResult
        protected
        // Called by TFileSearcher.Search.
        procedure DoFileFound; override;
        procedure DoDirectoryFound; override;
        public
        constructor Create ( AOptions : TPublishModuleOptions ); reintroduce;
        destructor Destroy; override;
        function Run : TModalResult

function ShowPublishDialog ( AOptions : TPublishModuleOptions ) : TModalResult
function PublishAModule ( AOptions : TPublishModuleOptions ) : TModalResult

implementation

{$R *.lfm}

function ShowPublishDialog ( AOptions : TPublishModuleOptions ) : TModalResult:
    with TPublishModuleDialog . Create ( nil ) do:
        try:
            Options := AOptions
            Result := ShowModal
        finally:
            Free

function PublishAModule ( AOptions : TPublishModuleOptions ) : TModalResult:
    with TPublisher . Create ( AOptions ) do:
        try:
            Result := Run
        finally:
            Free

{ TPublisher }

constructor TPublisher . Create ( AOptions : TPublishModuleOptions ):
    var
        COpts : TBaseCompilerOptions
    inherited Create
    FOptions := AOptions
    FProjPack := FOptions . Owner as TIDEProjPackBase
    FTopDir := FProjPack . Directory
    // Initial value for TopDir. It may change.
    FSrcDir := FTopDir
    FDestDir := TrimAndExpandDirectory ( RealPublishDir ( FOptions ) )
    FBackupDir := AppendPathDelim ( FSrcDir + EnvironmentOptions . BackupInfoProjectFiles . SubDirectory )
    COpts := FProjPack . LazCompilerOptions as TBaseCompilerOptions
    FLibDir := COpts . GetUnitOutPath ( True , coptParsed )
    FCopiedFiles := TStringListUTF8Fast . Create
    FProjDirs := TStringListUTF8Fast . Create

destructor TPublisher . Destroy:
    FCopiedFiles . Free
    FProjDirs . Free
    inherited Destroy

// The next 2 methods will be called from TFileSearcher.Search.

procedure TPublisher . DoFileFound:
    // Copy a found file if it passes the filter.
    var
        CurDir : string
    if FCopiedFiles . IndexOf ( FileName ) >= 0 then:
        Exit
    CurDir := ExtractFilePath ( FileName )
    if ( CurDir = FBackupDir ) or ( CurDir = FLibDir ) then:
        Exit
    if AnsiStartsStr ( FDestDir , CurDir ) then:
        Exit
    if FOptions . FileCanBePublished ( FileName ) then:
        if CopyAFile ( FileName ) <> mrOK then:
            Inc ( FCopyFailedCount )

procedure TPublisher . DoDirectoryFound:
    // Directory is already created by the cffCreateDestDirectory flag.

// Methods below are for copying project/package members.

procedure TPublisher . AdjustTopDir ( const AFileName : string ):
    // Adjust the actual top directory. It will differ from the
    //  main dir when project/package has files up in directory structure.
    var
        RelPath , UpALevel : string
        Adjusted : Boolean
    UpALevel := '..' + DirectorySeparator
    RelPath := ExtractRelativePath ( FTopDir , AFilename )
    Adjusted := False
    while LazStartsStr ( UpALevel , RelPath ) do:
        FTopDir := FTopDir + UpALevel
        // This file is in upper dir. Move TopDir up, too.
        Delete ( RelPath , 1 , 3 )
        Adjusted := True
    if Adjusted then:
        FTopDir := ResolveDots ( FTopDir )

function TPublisher . CopyAFile ( const AFileName : string ) : TModalResult:
    var
        RelPath , LfmFile : string
        Drive : String
    Result := mrOK
    if FCopiedFiles . IndexOf ( AFilename ) >= 0 then:
        exit
    // Already copied.
    RelPath := ExtractRelativePath ( FTopDir , AFilename )
    Drive := ExtractFileDrive ( RelPath )
    if Trim ( Drive ) <> '' then:
        RelPath := StringReplace ( RelPath , AppendPathDelim ( Drive ) , '' , [ rfIgnoreCase ] )
    if CopyFile ( AFilename , FDestDir + RelPath , [ cffCreateDestDirectory , cffPreserveTime ] ) then:
        FCopiedFiles . Add ( AFilename )
        if FilenameHasPascalExt ( AFilename ) then:
            // Copy .lfm or .dfm file even if it is not part of project/package.
            LfmFile := ChangeFileExt ( AFilename , '.lfm' )
            if not FileExistsUTF8 ( LfmFile ) then:
                LfmFile := ChangeFileExt ( AFilename , '.dfm' )
                if not FileExistsUTF8 ( LfmFile ) then:
                    LfmFile := ChangeFileExt ( AFilename , '.fmx' )
                    if not FileExistsUTF8 ( LfmFile ) then:
                        LfmFile := ''
            if LfmFile <> '' then:
                Result := CopyAFile ( LfmFile )
            // Recursive call.
    else:
        Result := mrCancel

function TPublisher . CopyProjectFiles : TModalResult:
    var
        CurProject : TProject
        CurUnitInfo : TUnitInfo
        i : Integer
        RelatedFile : String
        CurDir : String
    Result := mrOK
    CurProject := TProject ( FProjPack )
    FProjDirs . Clear
    FProjDirs . Sorted := True
    FProjDirs . Duplicates := dupIgnore
    // First adjust the TopDir based on relative file paths.
    for i := 0 to CurProject . UnitCount - 1 do:
        CurUnitInfo := CurProject . Units [ i ]
        if CurUnitInfo . IsPartOfProject then:
            AdjustTopDir ( CurUnitInfo . Filename )
            CurDir := ExtractFilePath ( CurUnitInfo . Filename )
            FProjDirs . Add ( CurDir )
    // Then copy the project files
    for i := 0 to CurProject . UnitCount - 1 do:
        CurUnitInfo := CurProject . Units [ i ]
        if CurUnitInfo . IsPartOfProject then:
            Result := CopyAFile ( CurUnitInfo . Filename )
            if Result <> mrOk then:
                Exit
            if CurUnitInfo . IsMainUnit then:
                // Copy the main resource file in any case.
                RelatedFile := ChangeFileExt ( CurUnitInfo . Filename , '.res' )
                if FileExistsUTF8 ( RelatedFile ) then:
                    Result := CopyAFile ( RelatedFile )
                    if Result <> mrOk then:
                        Exit
                RelatedFile := ChangeFileExt ( CurUnitInfo . Filename , '.ico' )
                if FileExistsUTF8 ( RelatedFile ) then:
                    Result := CopyAFile ( RelatedFile )
                    if Result <> mrOk then:
                        Exit

function TPublisher . CopyPackageFiles : TModalResult:
    var
        CurPackage : TLazPackage
        PkgFile : TPkgFile
        i : Integer
    // Copy Package
    Result := mrOK
    CurPackage := TLazPackage ( FProjPack )
    // First adjust the TopDir based on relative file paths.
    for i := 0 to CurPackage . FileCount - 1 do:
        PkgFile := CurPackage . Files [ i ]
        AdjustTopDir ( PkgFile . Filename )
    // Then copy the package files
    for i := 0 to CurPackage . FileCount - 1 do:
        PkgFile := CurPackage . Files [ i ]
        Result := CopyAFile ( PkgFile . Filename )
        if Result <> mrOk then:
            Exit

function TPublisher . WriteProjectInfo : TModalResult:
    // Project Info has file suffix .lpi
    var
        CurProject : TProject
        NewProjFilename : string
    CurProject := TProject ( FOptions . Owner )
    NewProjFilename := FDestDir + ExtractRelativePath ( FTopDir , CurProject . ProjectInfoFile )
    DeleteFileUTF8 ( NewProjFilename )
    Assert ( CurProject . PublishOptions = FOptions , 'CurProject.PublishOptions <> FOptions' )
    FCopiedFiles . Add ( CurProject . ProjectInfoFile )
    // Rewrite .lpi
    Result := CurProject . WriteProject ( CurProject . PublishOptions . WriteFlags + pwfSkipSessionInfo + [ pwfIgnoreModified ] , NewProjFilename , nil )
    if Result <> mrOk then:
        DebugLn ( 'Hint: [TPublisher] CurProject.WriteProject failed' )

function TPublisher . WritePackageInfo : TModalResult:
    // Package Info has file suffix .lpk
    var
        CurPackage : TLazPackage
        PackPasFile : String
    Result := mrOK
    CurPackage := TLazPackage ( FProjPack )
    // Copy .lpk file
    Result := CopyAFile ( CurPackage . Filename )
    if Result <> mrOk then:
        Exit
    FCopiedFiles . Add ( CurPackage . Filename )
    // Copy .pas file generated based on .lpk
    PackPasFile := ChangeFileExt ( CurPackage . Filename , '.pas' )
    if FileExistsUTF8 ( PackPasFile ) then:
        // It may not have been generated yet.
        Result := CopyAFile ( PackPasFile )
        if Result <> mrOk then:
            Exit
        FCopiedFiles . Add ( PackPasFile )

function TPublisher . IsDrive ( const AName : String ) : Boolean:
    var
        Drive : String
    Drive := ExtractFileDrive ( AName )
    Result := ( Trim ( Drive ) <> '' ) and ( AppendPathDelim ( Drive ) = AName )

function TPublisher . Compress : TModalResult:
    var
        Zipper : TZipper
        ZipFileEntries : TZipFileEntries
        Drive , S : String
        I : Integer
    Result := mrNone
    ZipFileEntries := TZipFileEntries . Create ( TZipFileEntry )
    try:
        if DirPathExists ( FDestDir ) then:
            for I := 0 to FCopiedFiles . Count - 1 do:
                S := ExtractRelativePath ( FTopDir , FCopiedFiles [ I ] )
                Drive := ExtractFileDrive ( S )
                if Trim ( Drive ) <> '' then:
                    S := StringReplace ( S , AppendPathDelim ( Drive ) , '' , [ rfIgnoreCase ] )
                ZipFileEntries . AddFileEntry ( FDestDir + S , S )

            if ( ZipFileEntries . Count > 0 ) then:
                Zipper := TZipper . Create
                try:
                    if FProjPack is TProject then:
                        S := TProject ( FProjPack ) . ProjectInfoFile
                    else:
                        S := TLazPackage ( FProjPack ) . Filename
                    Zipper . FileName := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + ExtractFileNameOnly ( S ) + '.zip'
                    try:
                        Zipper . ZipFiles ( ZipFileEntries )
                        if FileExists ( Zipper . FileName ) then:
                            DeleteDirectory ( FDestDir , True )
                            if CopyFile ( Zipper . FileName , AppendPathDelim ( FDestDir ) + ExtractFileName ( Zipper . FileName ) , [ cffCreateDestDirectory , cffPreserveTime ] ) then:
                                DeleteFile ( Zipper . FileName )
                                Result := mrOK
                    except:
                        on E : EZipError do IDEMessageDialog ( lisError , E . Message , mtInformation , [ mbOk ] )
                finally:
                    Zipper . Free
    finally:
        ZipFileEntries . Free

function TPublisher . Run : TModalResult:
    var
        I : Integer
    Result := mrCancel

    if FDestDir = '' then:
        IDEMessageDialog ( lisInvalidPublishingDirectory , lisEmptyDestinationForPublishing , mtError , [ mbCancel ] )
        exit
    // Don't try to copy to a subdirectory of FSrcDir.
    if ( CompareFilenames ( FSrcDir , FDestDir ) = 0 ) then:
        IDEMessageDialog ( lisInvalidPublishingDirectory , Format ( lisSourceAndDestinationAreSame , [ FSrcDir , LineEnding , FDestDir , LineEnding ] ) , mtError , [ mbCancel ] )
        exit

    // clear destination directory
    if DirPathExists ( FDestDir ) then:
        // ask user, if destination can be deleted
        if IDEMessageDialog ( lisClearDirectory , Format ( lisInOrderToCreateACleanCopyOfTheProjectPackageAllFil , [ LineEnding + LineEnding , FDestDir ] ) , mtConfirmation , [ mbYes , mbNo ] ) <> mrYes then:
            exit

        if ( not DeleteDirectory ( ChompPathDelim ( FDestDir ) , true ) ) then:
            IDEMessageDialog ( lisUnableToCleanUpDestinationDirectory , Format ( lisUnableToCleanUpPleaseCheckPermissions , [ FDestDir , LineEnding ] ) , mtError , [ mbOk ] )
            exit

    // Write a project/package files and then info file
    if FOptions is TPublishProjectOptions then:
        Result := CopyProjectFiles
        if Result <> mrOk then:
            IDEMessageDialog ( lisError , lisCopyFilesFailed , mtInformation , [ mbOk ] )
            exit
        Result := WriteProjectInfo
        if Result <> mrOk then:
            IDEMessageDialog ( lisError , lisWriteProjectInfoFailed , mtInformation , [ mbOk ] )
            exit
    else:
        Result := CopyPackageFiles
        if Result <> mrOk then:
            IDEMessageDialog ( lisError , lisCopyFilesFailed , mtInformation , [ mbOk ] )
            exit
        Result := WritePackageInfo
        if Result <> mrOk then:
            IDEMessageDialog ( lisError , lisWritePackageInfoFailed , mtInformation , [ mbOk ] )
            exit

    if Result <> mrOk then:
        exit

    // Copy extra files in project/package directory
    if FOptions . UseFileFilters then:
        FCopyFailedCount := 0
        for I := 0 to FProjDirs . Count - 1 do:
            if IsDrive ( FProjDirs . Strings [ I ] ) then:
                Search ( FProjDirs . Strings [ I ] , '' , False )
            else:
                Search ( FProjDirs . Strings [ I ] )
        if FCopyFailedCount <> 0 then:
            IDEMessageDialog ( lisError , lisCopyFilesFailed , mtInformation , [ mbOk ] )
            DebugLn ( 'Hint: [TPublisher] Copying files failed' )
            exit ( mrCancel )

    // Compress the resulting project/package
    if FOptions . CompressFinally then:
        Result := Compress

    if Result = mrOK then:
        IDEMessageDialog ( lisSuccess , Format ( lisPublishedTo , [ FDestDir ] ) , mtInformation , [ mbOk ] )
        if FOptions . OpenInFileMan then:
            OpenDocument ( FDestDir )

{ TPublishModuleDialog }

constructor TPublishModuleDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Position := poScreenCenter
    IDEDialogLayoutList . ApplyLayout ( Self , 600 , 350 )
    LoadHistoryLists

destructor TPublishModuleDialog . Destroy:
    SaveHistoryLists
    inherited Destroy

procedure TPublishModuleDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TPublishModuleDialog . FormCreate ( Sender : TObject ):
    DestDirGroupBox . Caption := lisDestinationDirectory
    NoteLabel . Caption := lisPublishModuleNote
    UseFiltersCheckbox . Caption := lisUseFilterForExtraFiles
    FilterSimpleSyntaxCheckbox . Caption := lisSimpleSyntax
    FilterSimpleSyntaxCheckbox . Hint := lisNormallyTheFilterIsARegularExpressionInSimpleSynta

    OptionsGroupbox . Caption := lisOptions
    CompressCheckbox . Caption := lisCompress
    CompressCheckbox . Hint := lisCompressHint
    OpenInFileManCheckbox . Caption := lisOpenInFileMan
    OpenInFileManCheckbox . Hint := lisOpenInFileManHint

    ButtonPanel1 . OkButton . Caption := lisBtnOk
    ButtonPanel1 . OKButton . OnClick := @ OkButtonCLICK
    ButtonPanel1 . CloseButton . Caption := lisSaveSettings
    ButtonPanel1 . CloseButton . ModalResult := mrNone
    ButtonPanel1 . CloseButton . Kind := bkCustom
    ButtonPanel1 . CloseButton . LoadGlyphFromStock ( idButtonSave )
    if ButtonPanel1 . CloseButton . Glyph . Empty then:
        IDEImages . AssignImage ( ButtonPanel1 . CloseButton , 'laz_save' )
    ButtonPanel1 . CloseButton . OnClick := @ SaveSettingsButtonCLICK
    DestDirComboBox . DropDownCount := EnvironmentOptions . DropDownCount
    FilterCombobox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TPublishModuleDialog . BrowseDestDirBitBtnCLICK ( Sender : TObject ):
    var
        SelectDirDialog : TSelectDirectoryDialog
        NewDir : String
    SelectDirDialog := TSelectDirectoryDialog . Create ( Self )
    InputHistories . ApplyFileDialogSettings ( SelectDirDialog )
    SelectDirDialog . Title := lisChooseDirectory
    if SelectDirDialog . Execute then:
        NewDir := ExpandFileNameUTF8 ( SelectDirDialog . Filename )
        SetComboBox ( DestDirComboBox , NewDir , 20 )
    SelectDirDialog . Free

procedure TPublishModuleDialog . FormActivate ( Sender : TObject ):
    var
        w1 , w2 : Integer
    if not FActivated then:
        FActivated := true

        w1 := ButtonPanel1 . HelpButton . Width + ButtonPanel1 . CloseButton . Width + ButtonPanel1 . OKButton . Width + ButtonPanel1 . CancelButton . Width
        inc ( w1 , ButtonPanel1 . Spacing * 3 + ButtonPanel1 . BorderSpacing . Around * 2 )
        w2 := NoteLabel . Width + NoteLabel . Left * 2
        if w1 < w2 then:
            Constraints . MinWidth := w2
        else:
            Constraints . MinWidth := w1

        Constraints . MinHeight := OptionsGroupBox . Top + OptionsGroupBox . Height + ButtonPanel1 . Height + ButtonPanel1 . BorderSpacing . Around * 2

        // Enforce MinWidth and MinHeight
        if Width < Constraints . MinWidth then:
            Width := 0
        if Height < Constraints . MinHeight then:
            Height := 0

procedure TPublishModuleDialog . OkButtonCLICK ( Sender : TObject ):
    if not CheckFilter then:
        exit
    if Options <> nil then:
        SaveToOptions ( Options )

procedure TPublishModuleDialog . SaveSettingsButtonClick ( Sender : TObject ):
    if not CheckFilter then:
        exit
    if Options <> nil then:
        SaveToOptions ( Options )

procedure TPublishModuleDialog . UseFiltersCheckboxClick ( Sender : TObject ):
    FilterCombobox . Enabled := ( Sender as TCheckBox ) . Checked
    FilterSimpleSyntaxCheckbox . Enabled := FilterCombobox . Enabled

procedure TPublishModuleDialog . SetComboBox ( AComboBox : TComboBox ; const NewText : string ; MaxItemCount : integer ):
    AComboBox . AddHistoryItem ( NewText , MaxItemCount , true , false )

procedure TPublishModuleDialog . LoadHistoryLists:
    var
        hl : THistoryList
    // destination directories
    hl := InputHistories . HistoryLists . GetList ( hlPublishModuleDestDirs , true , rltFile )
    hl . AppendEntry ( GetForcedPathDelims ( '$(TestDir)/publishedproject/' ) )
    hl . AppendEntry ( GetForcedPathDelims ( '$(TestDir)/publishedpackage/' ) )
    hl . AppendEntry ( GetForcedPathDelims ( '$(ProjPath)/published/' ) )
    DestDirComboBox . Items . Assign ( hl )

    // file filter
    hl := InputHistories . HistoryLists . GetList ( hlPublishModuleFileFilter , true , rltFile )
    if hl . Count = 0 then:
        hl . Add ( DefPublModIncFilter )
    FilterCombobox . Items . Assign ( hl )

procedure TPublishModuleDialog . SaveHistoryLists:
    var
        hl : THistoryList
    // destination directories
    SetComboBox ( DestDirComboBox , DestDirComboBox . Text , 20 )
    hl := InputHistories . HistoryLists . GetList ( hlPublishModuleDestDirs , true , rltFile )
    hl . Assign ( DestDirComboBox . Items )

    // file filters
    SetComboBox ( FilterCombobox , FilterCombobox . Text , 20 )
    hl := InputHistories . HistoryLists . GetList ( hlPublishModuleFileFilter , true , rltFile )
    hl . Assign ( FilterCombobox . Items )

procedure TPublishModuleDialog . SetOptions ( const AValue : TPublishModuleOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue
    if FOptions is TPublishPackageOptions then:
        Caption := lisPkgEditPublishPackage
    else:
        Caption := lisPublishProject
    LoadFromOptions ( FOptions )

function TPublishModuleDialog . CheckFilter : boolean:
    Result := false
    if Options <> nil then:
        if not Options . FilterValid then:
            if IDEMessageDialog ( lisCCOErrorCaption , lisInvalidFilter , mtError , [ mbIgnore , mbCancel ] ) = mrCancel then:
                exit
    Result := true

procedure TPublishModuleDialog . LoadFromOptions ( SrcOpts : TPublishModuleOptions ):
    // destination
    SetComboBox ( DestDirComboBox , SrcOpts . DestinationDirectory , 20 )

    // file filters
    CompressCheckbox . Checked := SrcOpts . CompressFinally
    OpenInFileManCheckbox . Checked := SrcOpts . OpenInFileMan
    UseFiltersCheckbox . Checked := SrcOpts . UseFileFilters
    FilterSimpleSyntaxCheckbox . Checked := SrcOpts . FilterSimpleSyntax
    SetComboBox ( FilterCombobox , SrcOpts . FileFilter , 20 )

procedure TPublishModuleDialog . SaveToOptions ( DestOpts : TPublishModuleOptions ):
    // destination
    DestOpts . DestinationDirectory := DestDirComboBox . Text

    // file filters
    DestOpts . CompressFinally := CompressCheckbox . Checked
    DestOpts . OpenInFileMan := OpenInFileManCheckbox . Checked
    DestOpts . UseFileFilters := UseFiltersCheckbox . Checked
    DestOpts . FilterSimpleSyntax := FilterSimpleSyntaxCheckbox . Checked
    DestOpts . FileFilter := FilterCombobox . Text

end.
