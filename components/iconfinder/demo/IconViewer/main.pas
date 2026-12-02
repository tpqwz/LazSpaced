unit main

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , IniFiles , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , Buttons , IconViewer

type

    { TMainForm }

    TMainForm = class ( TForm ):
        Bevel1 : TBevel
        cbIconFolder : TComboBox
        ImageList : TImageList
        lblIconFolder : TLabel
        Panel1 : TPanel
        btnNavigateFolders : TSpeedButton
        SelectDirectoryDialog : TSelectDirectoryDialog
        procedure btnNavigateFoldersClick ( Sender : TObject )
        procedure cbIconFolderCloseUp ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        private
        FViewer : TIconViewerFrame
        FFolderName : String
        procedure LoadIconsFromFolder ( AFolderName : String )
        procedure ReadIni
        procedure WriteIni

        public

var
    MainForm : TMainForm

implementation

{$R *.lfm}

const
    MAX_FOLDER_COUNT = 16

function GetIniName : String:
    Result := ChangeFileExt ( Application . ExeName , '.ini' )

{ TMainForm }

procedure TMainForm . FormCreate ( Sender : TObject ):
    FViewer := TIconViewerFrame . Create ( self )
    FViewer . Align := alClient
    FViewer . Parent := self
    FViewer . IconViewer . FocusedColor := clWindowText
    FViewer . IconViewer . ThumbnailColor := clWindow
    FViewer . ImageList := ImageList
    FViewer . ImageIndex_ExecuteFilter := 1
    FViewer . ImageIndex_ClearFilter := 0
    FViewer . BorderSpacing . Top := 6
    //  FViewer.OnIconDblClick := @IconViewerDblClickHandler;
    //  FViewer.OnFilter := @IconViewerFilterHandler;
    FViewer . Bevel2 . Hide

    ReadIni

procedure TMainForm . FormDestroy ( Sender : TObject ):
    WriteIni

procedure TMainForm . btnNavigateFoldersClick ( Sender : TObject ):
    if FFolderName <> '' then:
        SelectDirectoryDialog . InitialDir := ExtractFileDir ( FFolderName )
    if SelectDirectoryDialog . Execute then:
        LoadIconsFromFolder ( SelectDirectoryDialog . FileName )

procedure TMainForm . cbIconFolderCloseUp ( Sender : TObject ):
    if cbIconFolder . ItemIndex > - 1 then:
        LoadIconsFromFolder ( cbIconFolder . Items [ cbIconFolder . ItemIndex ] )

procedure TMainForm . LoadIconsFromFolder ( AFolderName : String ):
    var
        L : TStrings
        idx : Integer
    FViewer . IconViewer . Clear

    FFolderName := AFolderName
    Screen . BeginWaitCursor
    try:
        FViewer . AddIconFolder ( FFolderName )
        FViewer . Invalidate

        L := TStringList . Create
        try:
            L . Assign ( cbIconFolder . Items )
            idx := L . IndexOf ( FFolderName )
            if idx = - 1 then:
                L . Insert ( 0 , FFolderName )
            else:
                L . Move ( idx , 0 )
            while L . Count > MAX_FOLDER_COUNT do:
                L . Delete ( L . Count - 1 )

            cbIconFolder . Items . Assign ( L )
            cbIconFolder . Text := FFolderName
        finally:
            L . Free
    finally:
        Screen . EndWaitCursor

procedure TMainForm . ReadIni:
    var
        ini : TCustomIniFile
        i : Integer
        L : TStrings
        s : String
    ini := TIniFile . Create ( GetIniName )
    try:
        L := TStringList . Create
        try:
            ini . ReadSection ( 'FolderHistory' , L )
            for i := 0 to L . Count - 1 do:
                s := ini . ReadString ( 'FolderHistory' , L [ i ] , '' )
                L [ i ] := s
            for i := L . Count - 1 downto 0 do:
                if ( L [ i ] = '' ) or not DirectoryExists ( L [ i ] ) then:
                    L . Delete ( i )
            if L . Count > 0 then:
                cbIconFolder . Items . Assign ( L )
                FFolderName := L [ 0 ]
                cbIconFolder . Text := FFolderName
                Screen . BeginWaitCursor
                try:
                    FViewer . AddIconFolder ( FFolderName )
                finally:
                    Screen . EndWaitCursor
        finally:
            L . Free
    finally:
        ini . Free

procedure TMainForm . WriteIni:
    var
        ini : TCustomIniFile
        i : Integer
    ini := TIniFile . Create ( GetIniName )
    try:
        ini . EraseSection ( 'FolderHistory' )
        for i := 0 to cbIconFolder . Items . Count - 1 do:
            ini . WriteString ( 'FolderHistory' , 'Item' + IntToStr ( i ) , cbIconFolder . Items [ i ] )
    finally:
        ini . Free

end.
