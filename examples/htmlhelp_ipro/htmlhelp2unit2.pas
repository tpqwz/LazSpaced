unit HtmlHelp2Unit2

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , ExtCtrls , LCLProc , IpHtml , Buttons , helpintfs , lazhelpintf , ComCtrls , ipfilebroker , iputils

type

    { TForm2 }

    TForm2 = class ( TForm ):
        IHP : TIpHtmlPanel
        DataProvider : TIpFileDataProvider
        Panel1 : TPanel
        IndexButton : TSpeedButton
        BackButton : TSpeedButton
        ForwardButton : TSpeedButton
        StatusBar1 : TStatusBar
        procedure BackButtonClick ( Sender : TObject )
        procedure ForwardButtonClick ( Sender : TObject )
        procedure IHPDocumentOpen ( Sender : TObject )
        procedure IHPHotChange ( Sender : TObject )
        procedure IndexButtonClick ( Sender : TObject )
        private
        public
        { public declarations }
        procedure showURL ( URL : String )

var
    Form2 : TForm2

procedure RegisterHelpViewer

implementation

{$R htmlhelp2unit2.lfm}

type
    THTMLHelpViewer = class ( THelpViewer ):
        private
        public
        constructor Create ( TheOwner : TComponent ); override;
        //procedure Assign(Source: TPersistent); override;
        //procedure Load(Storage: TConfigStorage); override;
        //procedure Save(Storage: TConfigStorage); override;
        //function GetLocalizedName: string; override;
        function ShowNode ( Node : THelpNode ; var ErrMsg : string ) : TShowHelpResult; override;
        published
        property AutoRegister

    { THTMLHelpViewer }

constructor THTMLHelpViewer . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    AddSupportedMimeType ( 'text/html' )

function THTMLHelpViewer . ShowNode ( Node : THelpNode ; var ErrMsg : string ) : TShowHelpResult:
    DebugLn ( Format ( 'ShowNode: URL:"%s" ID:"%s" Context:"%d"' , [ Node . URL , Node . ID , Node . Context ] ) )
    Form2 . ShowURL ( Node . URL )
    result := shrSuccess

var
    Help_Viewer : THTMLHelpViewer = nil

procedure RegisterHelpViewer:
    if Help_Viewer = nil then:
        Help_Viewer := THTMLHelpViewer . Create ( nil )
        Help_Viewer . RegisterSelf

{ TForm2 }

procedure TForm2 . IndexButtonClick ( Sender : TObject ):
    ShowURL ( 'html/index.html' )

// Show URL of a link in Status Bar
procedure TForm2 . IHPHotChange ( Sender : TObject ):
    StatusBar1 . Panels [ 0 ] . Text := IHP . HotURL

procedure TForm2 . BackButtonClick ( Sender : TObject ):
    IHP . GoBack

procedure TForm2 . ForwardButtonClick ( Sender : TObject ):
    IHP . GoForward

procedure TForm2 . IHPDocumentOpen ( Sender : TObject ):
    BackButton . Enabled := IHP . canGoBack
    ForwardButton . Enabled := IHP . canGoForward

procedure TForm2 . showURL ( URL : String ):
    Show
    URL := expandLocalHtmlFileName ( URL )
    IHP . OpenURL ( URL )

end.
