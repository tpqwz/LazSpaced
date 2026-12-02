unit chmAbout

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , Buttons

type

    { TAboutForm }

    TAboutForm = class ( TForm ):
        Bevel1 : TBevel
        CloseBtn : TBitBtn
        AppImage : TImage
        InfoOperatingSystem : TLabel
        LblLazarus : TLabel
        LblCreatedWith : TLabel
        LblFreePascal : TLabel
        LblAnd : TLabel
        LblTargetCPU : TLabel
        InfoTargetCPU : TLabel
        InfoTargetOS : TLabel
        LblTargetPlatform : TLabel
        LblTargetOS : TLabel
        InfoTargetPlatform : TLabel
        LblVersion : TLabel
        LblOperatingSystem : TLabel
        lblTitle : TLabel
        InfoVersion : TLabel
        procedure FormActivate ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure URLClick ( Sender : TObject )
        procedure URLMouseEnter ( Sender : TObject )
        procedure URLMouseLeave ( Sender : TObject )
        private
        FActivated : Boolean
        procedure UpdateLanguage

        public

var
    AboutForm : TAboutForm

implementation

{$R *.lfm}

uses LCLIntf , LCLPlatformDef , Types , InterfaceBase , {$IFDEF MSWINDOWS} win32Proc , {$ENDIF} FileInfo , CHMStrConsts

// https://forum.lazarus.freepascal.org/index.php/topic,15390.msg82563.html#msg82563
function GetOSVersion : String:
    Result := 'Unknown'

    {$IFDEF MSWINDOWS}
    case WindowsVersion of:
        wv95:
            Result := '95'
        wvNT4:
            Result := 'NT v.4'
        wv98:
            Result := '98'
        wvMe:
            Result := 'ME'
        wv2000:
            Result := '2000'
        wvXP:
            Result := 'XP'
        wvServer2003:
            Result := 'Server 2003'
        wvVista:
            Result := 'Vista'
        wv7:
            Result := '7'
        wv8:
            Result := '8'
        wv8_1:
            Result := '8.1'
        wv10:
            Result := '10'
        wv11:
            Result := '11'
        else:
            Result := ''
    Result := 'Windows ' + Result
    {$ENDIF}

    {$IFDEF UNIX}
    Result := 'Unix '
    {$ENDIF}

    {$IFDEF LCLcarbon}
    Result := 'Mac OS X'
    {$ENDIF}

    {$IFDEF LCLcocoa}
    Result := 'macOS'
    {$ENDIF}

    {$IFDEF Linux}
    Result := 'Linux'
    {$ENDIF}

function GetVersionStr : String:
    var
        ver : TProgramVersion
    ver := Default ( TProgramVersion )
    GetProgramVersion ( ver )
    Result := Format ( 'v%d.%d.%d' , [ ver . Major , ver . Minor , ver . Revision ] )

{ TAboutForm }

procedure TAboutForm . FormCreate ( Sender : TObject ):
    UpdateLanguage

    with AppImage do:
        Picture . Assign ( Application . Icon )
        Picture . Icon . Current := Picture . Icon . GetBestIndexForSize ( Size ( Width , Height ) )

    InfoVersion . Caption := GetVersionStr
    InfoOperatingSystem . Caption := GetOSVersion
    InfoTargetCPU . Caption := LowerCase ( {$I %FPCTARGETCPU%} )
    InfoTargetOS . Caption := LowerCase ( {$I %FPCTARGETOS%} )
    InfoTargetPlatform . Caption := LCLPlatformDisplayNames [ GetDefaultLCLWidgetType ]

procedure TAboutForm . FormActivate ( Sender : TObject ):
    var
        y1 , y2 : Integer
    if not FActivated then:
        FActivated := true
        y1 := LblTargetPlatform . Top + LblTargetPlatform . Height
        y2 := AppImage . Top + AppImage . Height
        if y1 > y2 then:
            Bevel1 . AnchorSideTop . Control := LblTargetPlatform
        else:
            Bevel1 . AnchorSideTop . Control := AppImage

procedure TAboutForm . URLClick ( Sender : TObject ):
    OpenURL ( TControl ( Sender ) . Hint )

procedure TAboutForm . URLMouseEnter ( Sender : TObject ):
    TControl ( Sender ) . Font . Style := [ fsUnderline ]

procedure TAboutForm . URLMouseLeave ( Sender : TObject ):
    TControl ( Sender ) . Font . Style := [ ]

procedure TAboutForm . UpdateLanguage:
    Caption := rsAboutCaption
    CloseBtn . Caption := rsClose
    LblVersion . Caption := rsVersion
    LblCreatedWith . Caption := rsCreatedWith
    LblAnd . Caption := rsAnd
    LblOperatingSystem . Caption := rsOperatingSystem
    LblTargetCPU . Caption := rsTargetCPU
    LblTargetOS . Caption := rsTargetOS
    LblTargetPlatform . Caption := rsTargetPlatform

end.
