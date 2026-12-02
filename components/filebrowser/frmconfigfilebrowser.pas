unit frmConfigFileBrowser

{$mode objfpc}
{$H+}

interface

uses SysUtils , StdCtrls , Dialogs , EditBtn , Spin , IDEOptionsIntf , IDEOptEditorIntf , LazIDEIntf , FileBrowserTypes , CtrlFileBrowser

type

    { TFileBrowserOptionsFrame }

    TFileBrowserOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        CBShowDirectoriesBeforeFiles : TCheckBox
        CBShowFilesInline : TCheckBox
        cbHiddenFiles : TCheckBox
        cbFollowSymlinks : TCheckBox
        CBSyncCurrentEditor : TCheckBox
        CBMatchOnlyFilename : TCheckBox
        CBUseAbsoluteFilenames : TCheckBox
        CBUseLetters : TCheckBox
        CBpartialMatch : TCheckBox
        DEStartDir : TDirectoryEdit
        DERootDir : TDirectoryEdit
        GBStartDir : TGroupBox
        GBStartDir1 : TGroupBox
        GBSearch : TGroupBox
        GBFileTree : TGroupBox
        lbMinSearchLen : TLabel
        RBLastDir : TRadioButton
        RBRootFileSystemRoot : TRadioButton
        RBRootUserDir : TRadioButton
        RBThisDir : TRadioButton
        RBRootThisDir : TRadioButton
        RBUseProjectDir : TRadioButton
        RBRootProjectDir : TRadioButton
        seMinSearchLen : TSpinEdit
        procedure CBShowFilesInlineChange ( Sender : TObject )
        procedure CBUseLettersChange ( Sender : TObject )
        private
        procedure CheckDirsBeforeFiles
        procedure CheckPartial
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TFileBrowserOptionsFrame }

procedure TFileBrowserOptionsFrame . CheckDirsBeforeFiles:

    CBShowDirectoriesBeforeFiles . Enabled := CBShowFilesInline . Checked
    if Not CBShowDirectoriesBeforeFiles . Enabled then:
        CBShowDirectoriesBeforeFiles . Checked := False

procedure TFileBrowserOptionsFrame . CBShowFilesInlineChange ( Sender : TObject ):
    CheckDirsBeforeFiles

procedure TFileBrowserOptionsFrame . CBUseLettersChange ( Sender : TObject ):
    CheckPartial

procedure TFileBrowserOptionsFrame . CheckPartial:
    CBPartialMatch . Enabled := CBUseLetters . Checked
    if not CBPartialMatch . Enabled then:
        CBPartialMatch . Checked := False

function TFileBrowserOptionsFrame . GetTitle : String:
    Result := 'File browser options'

procedure TFileBrowserOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    CBUseAbsoluteFilenames . Enabled := False
    // fsoAbsolutePaths flag is removed.

procedure TFileBrowserOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        C : TFileBrowserController
        RB : TRadioButton
    C := LazarusIDE . OwningComponent . FindComponent ( 'IDEFileBrowserController' ) as TFileBrowserController
    if not Assigned ( C ) then:
        exit
    case C . StartDir of:
        sdProjectDir:
            RB := RBUseProjectDir
        sdLastOpened:
            RB := RBLastDir
        sdCustomDir:
            RB := RBThisDir
    RB . Checked := True
    if C . StartDir = sdCustomDir then:
        DEStartDir . Directory := C . CustomStartDir
    case C . RootDir of:
        rdProjectDir:
            RB := RBUseProjectDir
        rdRootDir:
            RB := RBRootFileSystemRoot
        rdUserDir:
            RB := RBRootUserDir
        rdCustomDir:
            RB := RBRootThisDir
    RB . Checked := True
    DERootDir . Directory := C . CustomRootDir
    cbHiddenFiles . Checked := C . HiddenFiles
    cbFollowSymlinks . Checked := C . FollowSymlinks
    CBShowFilesInline . Checked := C . FilesInTree
    CBShowDirectoriesBeforeFiles . Checked := C . DirectoriesBeforeFiles
    CBSyncCurrentEditor . Checked := C . SyncCurrentEditor
    //CBUseAbsoluteFilenames.Checked:=fsoAbsolutePaths in C.SearchOptions;
    CBMatchOnlyFilename . Checked := fsoMatchOnlyFileName in C . SearchOptions
    CBUseLetters . Checked := fsoUseLetters in C . SearchOptions
    CBPartialMatch . Checked := fsoMatchPartial in C . SearchOptions
    seMinSearchLen . Value := C . MinSearchLen
    CheckDirsBeforeFiles

procedure TFileBrowserOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        C : TFileBrowserController
        SD : TStartDir
        RD : TRootDir
        SO : TFileSearchOptions
    C := LazarusIDE . OwningComponent . FindComponent ( 'IDEFileBrowserController' ) as TFileBrowserController
    if not Assigned ( C ) then:
        exit
    if RBUseProjectDir . Checked then:
        SD := sdProjectDir
    else if RBLastDir . Checked then:
        SD := sdLastOpened
    else:
        SD := sdCustomDir
    C . StartDir := SD
    if SD = sdCustomDir then:
        C . CustomStartDir := DEStartDir . Directory
    else:
        C . CustomStartDir := ''

    if RBRootProjectDir . Checked then:
        RD := rdProjectDir
    else if RBRootFileSystemRoot . Checked then:
        RD := rdRootDir
    else if RBRootUserDir . Checked then:
        RD := rdUserDir
    else:
        RD := rdCustomDir
    C . CustomRootDir := DERootDir . Directory
    C . RootDir := rD
    C . HiddenFiles := cbHiddenFiles . Checked
    C . FollowSymlinks := cbFollowSymlinks . Checked
    C . SyncCurrentEditor := CBSyncCurrentEditor . Checked
    C . FilesInTree := CBShowFilesInline . Checked
    SO := [ ]
    //if CBUseAbsoluteFilenames.Checked then
    //  Include(SO,fsoAbsolutePaths);
    if CBMatchOnlyFilename . Checked then:
        Include ( SO , fsoMatchOnlyFileName )
    if CBUseLetters . Checked then:
        Include ( SO , fsoUseLetters )
    if CBpartialMatch . Checked then:
        Include ( SO , fsoMatchPartial )
    C . MinSearchLen := seMinSearchLen . Value
    C . SearchOptions := SO
    C . WriteConfig

class function TFileBrowserOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := IDEEditorGroups . GetByIndex ( GroupEnvironment ) ^ . GroupClass

end.
