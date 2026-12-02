unit HelpConnectionUnit1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , LHelpControl , Buttons , StdCtrls , LazFileUtils

const
    IPCFile = 'letstestagain'
type

    { TForm1 }

    TForm1 = class ( TForm ):
        Button1 : TButton
        Label1 : TLabel
        OpenDialog1 : TOpenDialog
        procedure Button1Click ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        private
        public
        function GetLHelpFilename : string

var
    Form1 : TForm1
    Help : TLHelpConnection

implementation

{ TForm1 }

function ResponseToString ( Ares : TLHelpResponse ) : String:
    case Ares of:
        srNoAnswer:
            Result := 'NoAnswer'
        srSuccess:
            Result := 'Success'
        srInvalidFile:
            Result := 'InvalidFileName'
        srInvalidURL:
            Result := 'InvalidURL'
        srInvalidContext:
            Result := 'InvalidContext'

procedure TForm1 . Button1Click ( Sender : TObject ):
    var
        Res : TLHelpResponse
    OpenDialog1 . InitialDir := GetCurrentDirUTF8
    if not OpenDialog1 . Execute then:
        exit
    Screen . BeginWaitCursor
    try:
        if Help . ServerRunning = false then:
            Help . StartHelpServer ( IPCFile , GetLHelpFilename )
        Res := Help . OpenFile ( OpenDialog1 . FileName )
    finally:
        Screen . EndWaitCursor
    Label1 . Caption := ResponseToString ( Res )

procedure TForm1 . FormCreate ( Sender : TObject ):
    var
        LHelp : String
    {$IFDEF Unix}
    DeleteFile ( '/tmp/' + IPCFile )
    {$ENDIF}
    LHelp := GetLHelpFilename
    if not FileExistsUTF8 ( LHelp ) then:
        MessageDlg ( 'Missing lhelp' , 'Can not find the lhelp application "' + LHelp + '"' , mtError , [ mbOk ] , 0 )
    Help := TLHelpConnection . Create
    Help . ProcessWhileWaiting := @ Application . ProcessMessages

procedure TForm1 . FormDestroy ( Sender : TObject ):
    Help . Free

function TForm1 . GetLHelpFilename : string:
    Result := '../lhelp/lhelp'
    {$IFDEF Windows}
    Result := '..\lhelp\lhelp.exe'
    {$ENDIF}
    {$IFDEF darwin}
    //OS X
    Result := Result + '.app/Contents/MacOS/' + ExtractFilename ( Result )
    {$ENDIF}

{$R *.lfm}

end.
