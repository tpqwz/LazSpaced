unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , Menus , stdctrls , ComCtrls , mrumanager

type
    TMyTabSheet = Class ( TTabsheet ):
        public
        FileName : String

    { TForm1 }

    TForm1 = class ( TForm ):
        ImageList1 : TImageList
        MainMenu1 : TMainMenu
        MIRecent : TMenuItem
        MenuItem2 : TMenuItem
        MIQuit : TMenuItem
        MISaveAs : TMenuItem
        MISave : TMenuItem
        MIOpen : TMenuItem
        MINew : TMenuItem
        MFile : TMenuItem
        ODFile : TOpenDialog
        PCFiles : TPageControl
        PopupMenu1 : TPopupMenu
        SDFile : TSaveDialog
        ToolBar1 : TToolBar
        ToolButton1 : TToolButton
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure MINewClick ( Sender : TObject )
        procedure MIOpenClick ( Sender : TObject )
        procedure MIQuitClick ( Sender : TObject )
        procedure MISaveClick ( Sender : TObject )
        procedure MRUMenuManager1RecentFile ( Sender : TObject ; const AFileName : String )
        procedure ToolButton1Click ( Sender : TObject )
        private
        MRUMenuManager1 : TMRUMenuManager
        function CurrentFileName : string
        procedure OpenFile ( AFileName : String )
        procedure SaveFile ( const AFileName : String )
        { private declarations }
        public
        { public declarations }

var
    Form1 : TForm1

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1 . MIQuitClick ( Sender : TObject ):
    Close

procedure TForm1 . MISaveClick ( Sender : TObject ):
    If ( CurrentFileName = '' ) or ( Sender = MISaveAs ) then:
        if SDFile . Execute then:
            SaveFile ( SDFile . FileName )
    else:
        SaveFile ( CurrentFileName )

procedure TForm1 . MRUMenuManager1RecentFile ( Sender : TObject ; const AFileName : String ):
    OpenFile ( AFileName )

procedure TForm1 . ToolButton1Click ( Sender : TObject ):
    If ODFIle . Execute then:
        OpenFile ( ODFile . FileName )

procedure TForm1 . SaveFile ( Const AFileName : String ):

    var
        T : TMyTabSheet
        M : TMemo

    if ( PCFiles . ActivePage is TMyTabSheet ) then:
        T := PCFiles . ActivePage as TMyTabSheet
        if ( T . ControlCount > 0 ) and ( T . Controls [ 0 ] is TMemo ) then:
            M := T . Controls [ 0 ] as TMemo
            M . Lines . SaveToFile ( AFileName )
            MRUMenuManager1 . AddTorecent ( AFileName )

Function TForm1 . CurrentFileName : string:

    if ( PCFiles . ActivePage is TMyTabSheet ) then:
        Result := ( PCFiles . ActivePage as TMyTabSheet ) . FileName
    else:
        Result := ''

procedure TForm1 . MIOpenClick ( Sender : TObject ):
    If ODFIle . Execute then:
        OpenFile ( ODFile . FileName )

procedure TForm1 . MINewClick ( Sender : TObject ):
    OpenFile ( '' )

procedure TForm1 . FormCreate ( Sender : TObject ):
    MRUMenuManager1 := TMRUMenuManager . Create ( self )
    with MRUMenuManager1 do:
        maxRecent := 5
        IniFileName := ChangeFileExt ( ParamStr ( 0 ) , '.ini' )
        MenuItem := MIRecent
        PopupMenu := PopupMenu1
        MaxItemLength := 80
        MenuCaptionMask := '(%d) %s'
        OnRecentFile := @ MRUMenuManager1RecentFile
        //    LoadRecentFilesFromIni;

procedure TForm1 . FormDestroy ( Sender : TObject ):
    //  MRUMenuManager1.SaveRecentFilesToIni;

procedure TForm1 . OpenFile ( AFileName : String ):

    var
        TS : TMyTabSheet
        M : TMemo

    TS := TMyTabSheet . Create ( Self )
    TS . FileName := AFileName
    TS . Parent := PCFiles
    TS . PageControl := PCFiles
    if ( AFileName <> '' ) then:
        TS . Caption := ExtractFileName ( AFileName )
    else:
        TS . Caption := 'New file'
    M := TMemo . Create ( Self )
    M . Align := AlClient
    M . Parent := TS
    if ( AFileName <> '' ) then:
        M . Lines . LoadFromFile ( AFileName )
    PCFIles . ActivePage := TS
    if ( AFileName <> '' ) then:
        MRUMenuManager1 . AddToRecent ( AFileName )

end.
