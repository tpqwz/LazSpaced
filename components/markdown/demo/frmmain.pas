unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , Buttons , StdCtrls , ExtCtrls , markdown . control , markdown . processors , markdown . canvasrender

type

    { TMainForm }

    TMainForm = class ( TForm ):
        btnFile : TButton
        ODMarkDown : TOpenDialog
        procedure btnFileClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        private
        FRender : TMarkDownCanvasRenderer
        PMarkDown : TMarkDownControl
        procedure DoGetImage ( Sender : TObject ; const aURL : string ; var aImage : TPicture )
        procedure DoOpenURL ( Sender : TObject ; aURL : String )
        procedure RenderFile ( const aFileName : string )
        public

var
    MainForm : TMainForm
    SB : TScrollBox

implementation

{$R *.lfm}

uses Clipbrd , lcltype , lclintf

const
    DefaultFile = 'README.md'

    { TMainForm }

procedure TMainForm . btnFileClick ( Sender : TObject ):

    with ODMarkDown do:
        if Execute then:
            PMarkDown . MarkDown . LoadFromFile ( FileName )

procedure TMainForm . FormCreate ( Sender : TObject ):

    PMarkDown := TMarkDownControl . Create ( Self )
    PMarkDown . Parent := Self
    PMarkDown . Left := 16
    PMarkDown . Top := 16
    PMarkDown . AnchorParallel ( akRight , 16 , Self )
    PMarkDown . AnchorToNeighbour ( akBottom , 16 , btnFile )
    PMarkDown . OnGetImage := @ DoGetImage
    PMarkDown . OnOpenURL := @ DoOpenURL
    PMarkDown . Visible := True
    PMarkDown . MonoFontName := 'Monospace'
    if FileExists ( DefaultFile ) then:
        PMarkDown . MarkDown . LoadFromFile ( DefaultFile )

procedure TMainForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):

    if ( ( Key = Ord ( 'C' ) ) or ( Key = VK_INSERT ) ) and ( Shift = [ ssCtrl ] ) then:
        // The control does this by itself, we do this only to be able to show the message
        PMarkDown . CopySelectionToClipBoard
        ShowMessage ( 'Selection copied to clipboard' )

procedure TMainForm . RenderFile ( const aFileName : string ):
    var
        S : TStrings
    S := TStringList . Create
    try:
        S . LoadFromFile ( aFileName )
        FRender . ParseMarkdown ( S )
    finally:
        S . Free

procedure TMainForm . DoGetImage ( Sender : TObject ; const aURL : string ; var aImage : TPicture ):
    if FileExists ( aURL ) then:
        aImage := TPicture . Create
        aImage . LoadFromFile ( aURL )

procedure TMainForm . DoOpenURL ( Sender : TObject ; aURL : String ):
    OpenURL ( aURL )

end.
