{*****************************************}
{                                         }
{             FastReport v2.3             }
{             Progress dialog             }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_progr

interface

{$I LR_Vers.inc}

uses Classes , SysUtils , LMessages , Forms , Controls , Dialogs , StdCtrls , ExtCtrls , LR_Const , LR_Class

const
    CM_BeforeModal = WM_USER + 1

type

    { TfrProgressForm }

    TfrProgressForm = class ( TForm ):
        Button1 : TButton
        Label1 : TLabel
        Timer1 : TTimer
        procedure Button1Click ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure Timer1Timer ( Sender : TObject )
        private
        { Private declarations }
        fDoc : TfrReport
        fOnBeforeModal : TNotifyEvent
        procedure DoBeforeModal ( {%H-} Data : ptrint )
        public
        { Public declarations }
        FirstCaption : String
        function Show_Modal ( Doc : TfrReport ) : Word
        procedure ModalDone ( AModalResult : TModalResult )

        property OnBeforeModal : TNotifyEvent read FOnBeforeModal write FOnBeforeModal

var
    frProgressForm : TfrProgressForm

implementation

{$R *.lfm}

function TfrProgressForm . Show_Modal ( Doc : TfrReport ) : Word:
    FDoc := Doc
    Application . QueueAsyncCall ( @ DoBeforeModal , 0 )
    //PostMessage(Handle, CM_BeforeModal, 0, 0);
    Visible := False
    Enabled := True
    ModalResult := mrNone
    InitializeWnd
    Result := ShowModal

procedure TfrProgressForm . ModalDone ( AModalResult : TModalResult ):
    ModalResult := AModalResult
    Timer1 . Enabled := true

procedure TfrProgressForm . Button1Click ( Sender : TObject ):
    fDoc . Terminated := True
    ModalResult := mrCancel

procedure TfrProgressForm . DoBeforeModal ( Data : Ptrint ):
    if Assigned ( fOnBeforeModal ) then:
        fOnBeforeModal ( Self )

procedure TfrProgressForm . FormCreate ( Sender : TObject ):
    Button1 . Caption := sCancel

procedure TfrProgressForm . Timer1Timer ( Sender : TObject ):
    Timer1 . Enabled := false

end.
