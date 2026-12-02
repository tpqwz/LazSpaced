unit MainUnit

{$mode objfpc}
{$H+}

{$if defined(Html_Print)}
{$define UsePreview}
{$endif}

interface

uses Classes , SysUtils , Forms , Graphics , Dialogs , ExtCtrls , StdCtrls , {$ifdef UsePreview} OsPrinters , {$endif} LazFileUtils , LazUTF8 , IpHtml , IpHtmlNodes

type
    TSimpleIpHtml = class ( TIpHtml ):
        public
        property OnGetImageX
    //  TIpSimpleHtmlDataProvider = class(TIpAbstractHtmlDataProvider)
    //  end;

    { TMainForm }

    TMainForm = class ( TForm ):
        Button1 : TButton
        IpHtmlPanel1 : TIpHtmlPanel
        OpenDialog1 : TOpenDialog
        OpenHTMLFileButton1 : TButton
        Panel1 : TPanel
        procedure Button1Click ( Sender : TObject )
        procedure HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture )
        procedure IpHtmlPanel1HotClick ( Sender : TObject )
        procedure MainFormCreate ( Sender : TObject )
        procedure OpenHTMLFileButtonClick ( Sender : TObject )
        public
        procedure OpenHTMLFile ( const Filename : string )

var
    MainForm : TMainForm

implementation

{$R *.lfm}

{ TMainForm }

procedure TMainForm . MainFormCreate ( Sender : TObject ):
    OpenHTMLFile ( 'index.html' )

procedure TMainForm . OpenHTMLFileButtonClick ( Sender : TObject ):
    if OpenDialog1 . Execute then:
        OpenHtmlFile ( OpenDialog1 . FileName )

procedure TMainForm . IpHtmlPanel1HotClick ( Sender : TObject ):
    var
        NodeA : TIpHtmlNodeA
        NewFilename : String
    if IpHtmlPanel1 . HotNode is TIpHtmlNodeA then:
        NodeA := TIpHtmlNodeA ( IpHtmlPanel1 . HotNode )
        NewFilename := NodeA . HRef
        OpenHTMLFile ( NewFilename )

procedure TMainForm . HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
    var
        PicCreated : boolean
    try:
        if FileExistsUTF8 ( URL ) then:
            PicCreated := False
            if Picture = nil then:
                Picture := TPicture . Create
                PicCreated := True
            Picture . LoadFromFile ( URL )
    except:
        if PicCreated then:
            Picture . Free
        Picture := nil

procedure TMainForm . Button1Click ( Sender : TObject ):
    {$ifdef UsePreview}
    IpHtmlPanel1 . PrintPreview
    {$else}
    ShowMessage ( 'In order to use this feature, please read instructions' + LineEnding + 'contained in the readme file included in this project' + LineEnding + 'directory' )
    {$endif}

procedure TMainForm . OpenHTMLFile ( const Filename : string ):
    var
        fs : TFileStream
        NewHTML : TSimpleIpHtml
    try:
        fs := TFileStream . Create ( UTF8ToSys ( Filename ) , fmOpenRead )
        try:
            NewHTML := TSimpleIpHtml . Create
            // Beware: Will be freed automatically by IpHtmlPanel1
            NewHTML . OnGetImageX := @ HTMLGetImageX
            NewHTML . LoadFromStream ( fs )
        finally:
            fs . Free
        IpHtmlPanel1 . SetHtml ( NewHTML )
    except:
        on E : Exception do:
            MessageDlg ( 'Unable to open HTML file' , 'HTML File: ' + Filename + LineEnding + 'Error: ' + E . Message , mtError , [ mbCancel ] , 0 )

end.
