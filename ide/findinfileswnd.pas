{
***************************************************************************/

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
    Find in files non modal window.

ToDo:
  Resourcestrings

}
unit FindInFilesWnd

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , System . UITypes , Forms , StdCtrls , Buttons , ComCtrls , ExtCtrls , Controls , DividerBevel , SynEdit , EnvironmentOpts , SearchPathProcs , MenuIntf , IDEWindowIntf , LazIDEIntf , SrcEditorIntf , IDEDialogs , LazFileUtils , LazLoggerBase , ProjectIntf , MacroIntf , InputHistory , EditorOptions , PathEditorDlg , PackageListEditorDlg

type

    { TLazFindInFilesWindow }

    TLazFindInFilesWindow = class ( TForm ):
        CaseSensitiveSpeedButton : TSpeedButton
        AutoUpdateSpeedButton : TSpeedButton
        DirectoriesComboBox : TComboBox
        FileMaskComboBox : TComboBox
        TextToFindCombobox : TComboBox
        ShowReplaceSpeedButton : TSpeedButton
        InEditorFilesSpeedButton : TSpeedButton
        InProjectFilesSpeedButton1 : TSpeedButton
        PkgEditSpeedButton : TSpeedButton
        ReplaceButton : TButton
        WherePanel : TPanel
        PkgComboBox : TComboBox
        ReplaceTextComboBox : TComboBox
        ResultsTreeView : TTreeView
        SrcDividerBevel : TDividerBevel
        StoreAndNewSpeedButton : TSpeedButton
        RegularExpressionsSpeedButton : TSpeedButton
        MultilineSpeedButton : TSpeedButton
        SynEdit1 : TSynEdit
        WholeWordsSpeedButton : TSpeedButton
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure PkgEditSpeedButtonClick ( Sender : TObject )
        procedure ShowReplaceSpeedButtonClick ( Sender : TObject )
        private
        DirectoriesPathEditBtn : TPathEditorButton
        PkgListEditBtn : TPkgListEditorButton
        procedure DirectoriesPathEditBtnClick ( Sender : TObject )
        function DirectoriesPathEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean
        procedure PkgListEditBtnClick ( Sender : TObject )
        function PkgListEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean
        protected
        function GetBaseDirectory : string; virtual;
        procedure DoFirstShow; override;
        procedure InitImageList; virtual;
        procedure LoadHistory; virtual;
        procedure SaveHistory; virtual;
        public

var
    FindInFilesWindow : TLazFindInFilesWindow

procedure RegisterFindInFilesWnd

implementation

{$R *.lfm}

type

    { TRegisterDummy }

    TRegisterDummy = class:
        procedure mnuFindInFilesWndClicked ( Sender : TObject )
var
    RegisterDummy : TRegisterDummy

procedure RegisterFindInFilesWnd:
    var
        MenuCommand : TIDEMenuCommand
    {$IFNDEF EnableFindInFilesWnd}
    exit
    {$ENDIF}
    RegisterDummy := TRegisterDummy . Create
    MenuCommand := RegisterIDEMenuCommand ( itmSearchFindReplace , 'FindInFilesWnd' , 'New Find In Files' )
    MenuCommand . OnClick := @ RegisterDummy . mnuFindInFilesWndClicked

{ TRegisterDummy }

procedure TRegisterDummy . mnuFindInFilesWndClicked ( Sender : TObject ):
    if FindInFilesWindow = nil then:
        IDEWindowCreators . CreateForm ( FindInFilesWindow , TLazFindInFilesWindow , false , LazarusIDE . OwningComponent )
    IDEWindowCreators . ShowForm ( FindInFilesWindow , true )

{ TLazFindInFilesWindow }

procedure TLazFindInFilesWindow . FormCreate ( Sender : TObject ):
    ShowReplaceSpeedButton . Caption := ''
    ShowReplaceSpeedButton . Hint := 'Show replace'
    TextToFindCombobox . TextHint := 'Find text'
    StoreAndNewSpeedButton . Hint := 'Store results in search results window and start a new search'
    CaseSensitiveSpeedButton . Hint := 'Case Sensitive'
    WholeWordsSpeedButton . Hint := 'Whole words'
    RegularExpressionsSpeedButton . Hint := 'Regular Expression'
    MultilineSpeedButton . Hint := 'Multi line'
    AutoUpdateSpeedButton . Hint := 'Start searching while you type'

    ReplaceTextComboBox . TextHint := 'Replace text'
    ReplaceButton . Hint := 'Replace all found matches'

    FileMaskComboBox . TextHint := '*.pas;*.inc;*.txt;*.lfm'
    InEditorFilesSpeedButton . Hint := 'Search in editor files'
    InProjectFilesSpeedButton1 . Hint := 'Search in project files'

    // packages
    PkgComboBox . TextHint := 'pkg1;pkg2'
    PkgComboBox . Text := ''
    PkgListEditBtn := TPkgListEditorButton . Create ( Self )
    with PkgListEditBtn do:
        Name := 'PkgListEditBtn'
        Caption := '...'
        AutoSize := true
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , PkgComboBox )
        AnchorParallel ( akBottom , 0 , PkgComboBox )
        AnchorParallel ( akRight , 0 , WherePanel )
        ContextCaption := 'Search in packages'
        Templates := '$(ProjectPackages)'
        AssociatedComboBox := PkgComboBox
        OnClick := @ PkgListEditBtnClick
        OnExecuted := @ PkgListEditBtnExecuted
        Parent := WherePanel
        TabOrder := PkgComboBox . TabOrder + 1
    PkgComboBox . AnchorToNeighbour ( akRight , 0 , PkgListEditBtn )

    // directories
    DirectoriesComboBox . TextHint := 'folder1;folder2'
    DirectoriesComboBox . Text := ''
    DirectoriesPathEditBtn := TPathEditorButton . Create ( Self )
    with DirectoriesPathEditBtn do:
        Name := 'DirectoriesPathEditBtn'
        Caption := '...'
        AutoSize := true
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , DirectoriesComboBox )
        AnchorParallel ( akBottom , 0 , DirectoriesComboBox )
        AnchorParallel ( akRight , 0 , WherePanel )
        ContextCaption := 'Search in directories'
        Templates := '$(ProjPath)' + ';$(LazarusDir)' + ';$(FPCSrcDir)'
        AssociatedComboBox := DirectoriesComboBox
        OnClick := @ DirectoriesPathEditBtnClick
        OnExecuted := @ DirectoriesPathEditBtnExecuted
        Parent := WherePanel
        TabOrder := DirectoriesComboBox . TabOrder + 1
    DirectoriesComboBox . AnchorToNeighbour ( akRight , 0 , DirectoriesPathEditBtn )

    // preview
    SrcDividerBevel . Caption := 'Preview'
    SynEdit1 . Lines . Text := 'No source selected'

    InitImageList

procedure TLazFindInFilesWindow . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if CloseAction = caNone then:
    SaveHistory

procedure TLazFindInFilesWindow . FormDestroy ( Sender : TObject ):

procedure TLazFindInFilesWindow . PkgEditSpeedButtonClick ( Sender : TObject ):

procedure TLazFindInFilesWindow . ShowReplaceSpeedButtonClick ( Sender : TObject ):
    DisableAlign
    try:
        if ShowReplaceSpeedButton . Down then:
            ReplaceTextComboBox . Visible := true
            ReplaceButton . Visible := true
        else:
            ReplaceTextComboBox . Visible := false
            ReplaceButton . Visible := false
    finally:
        EnableAlign

procedure TLazFindInFilesWindow . DirectoriesPathEditBtnClick ( Sender : TObject ):
    DirectoriesPathEditBtn . CurrentPathEditor . BaseDirectory := GetBaseDirectory

function TLazFindInFilesWindow . DirectoriesPathEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean:
    var
        TrimmedPath , BaseDir , Dir : String
        p , r : Integer
    if Context = '' then:
    TrimmedPath := TrimSearchPath ( NewPath , '' , true )
    BaseDir := GetBaseDirectory
    p := 1
    repeat:
        Dir := GetNextDirectoryInSearchPath ( TrimmedPath , p )
        if Dir = '' then:
            break
        DebugLn ( [ 'TLazFindInFilesWindow.DirectoriesPathEditBtnExecuted Dir="' , Dir , '"' ] )
        if not IDEMacros . SubstituteMacros ( Dir ) then:
            r := IDEMessageDialog ( 'Invalid Macro' , 'Path "' + Dir + '" contains unknown macros' , mtError , [ mbCancel , mbIgnore ] )
            if r <> mrIgnore then:
                exit ( false )
        else:
            debugln ( [ 'TLazFindInFilesWindow.DirectoriesPathEditBtnExecuted macro resolved Dir="' , Dir , '"' ] )
            Dir := ExpandFileNameUTF8 ( Dir , BaseDir )
            debugln ( [ 'TLazFindInFilesWindow.DirectoriesPathEditBtnExecuted expanded Dir="' , Dir , '"' ] )
            if not DirectoryExists ( Dir , true ) then:
                r := IDEMessageDialog ( 'Path not found' , 'Path "' + Dir + '" not found' , mtError , [ mbCancel , mbIgnore ] )
                if r <> mrIgnore then:
                    exit ( false )
    until false

    NewPath := TrimmedPath
    Result := true

procedure TLazFindInFilesWindow . PkgListEditBtnClick ( Sender : TObject ):

function TLazFindInFilesWindow . PkgListEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean:
    if Context = '' then:
    if NewPath <> PkgComboBox . Text then:
    Result := true

function TLazFindInFilesWindow . GetBaseDirectory : string:
    var
        Proj : TLazProject
    Proj := LazarusIDE . ActiveProject
    if Proj <> nil then:
        Result := Proj . Directory
        if FilenameIsAbsolute ( Result ) then:
            exit
        Result := LazarusIDE . GetTestBuildDirectory
        if FilenameIsAbsolute ( Result ) then:
            exit
    Result := '$(LazarusDir)'
    if not IDEMacros . SubstituteMacros ( Result ) then:
        Result := LazarusIDE . GetPrimaryConfigPath

procedure TLazFindInFilesWindow . DoFirstShow:
    LoadHistory
    inherited DoFirstShow

procedure TLazFindInFilesWindow . InitImageList:

procedure TLazFindInFilesWindow . LoadHistory:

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

    procedure AddDir ( Dir : string ):
        var
            i : Integer
        for i := 0 to DirectoriesComboBox . Items . Count - 1 do:
            if CompareFilenames ( ChompPathDelim ( Dir ) , ChompPathDelim ( DirectoriesComboBox . Items [ i ] ) ) = 0 then:
                exit
        DirectoriesComboBox . Items . Add ( Dir )

    var
        SrcEdit : TSourceEditorInterface
    SrcEdit := SourceEditorManagerIntf . ActiveEditor

    TextToFindComboBox . Items . Assign ( InputHistories . FindHistory )
    ReplaceTextComboBox . Items . Assign ( InputHistories . ReplaceHistory )

    if not EditorOpts . FindTextAtCursor then:
        if TextToFindComboBox . Items . Count > 0 then:
            TextToFindComboBox . ItemIndex := 0
            TextToFindComboBox . SelectAll

    // show recent directories and directory of current file
    AssignToComboBox ( DirectoriesComboBox , InputHistories . FindInFilesPathHistory )
    if ( SrcEdit <> nil ) and ( FilenameIsAbsolute ( SrcEdit . FileName ) ) then:
        AddFileToComboBox ( DirectoriesComboBox , ExtractFilePath ( SrcEdit . FileName ) )
    AddDir ( '$(FPCSrcDir)' )
    AddDir ( '$(LazarusDir)' )
    if DirectoriesComboBox . Items . Count > 0 then:
        DirectoriesComboBox . Text := DirectoriesComboBox . Items [ 0 ]

    // recent file masks
    FileMaskComboBox . DropDownCount := EnvironmentOptions . DropDownCount
    AssignToComboBox ( FileMaskComboBox , InputHistories . FindInFilesMaskHistory )

    // recent packages

procedure TLazFindInFilesWindow . SaveHistory:
    InputHistories . AddToFindInFilesMaskHistory ( FileMaskComboBox . Text )

finalization
FreeAndNil ( RegisterDummy )

end.
