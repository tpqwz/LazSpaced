unit FeedbackDlg

{$mode objfpc}
{$H+}

interface

uses Forms , Controls , ButtonPanel , StdCtrls , ExtCtrls , Debugger , IdeIntfStrConsts , DbgIntfDebuggerBase , IdeDebuggerStringConstants

type

    { TDbgFeedbackDlg }

    TDbgFeedbackDlg = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        lblMsg : TLabel
        Memo1 : TMemo
        Panel1 : TPanel
        procedure HelpButtonClick ( Sender : TObject )
        private
        { private declarations }
        public
        { public declarations }
        function Execute ( const AText , AInfo : String ; AType : TDBGFeedbackType ; AButtons : TDBGFeedbackResults ) : TDBGFeedbackResult

var
    DbgFeedbackDlg : TDbgFeedbackDlg

function ExecuteFeedbackDialog ( const AText , AInfo : String ; AType : TDBGFeedbackType ; AButtons : TDBGFeedbackResults ) : TDBGFeedbackResult

implementation

function ExecuteFeedbackDialog ( const AText , AInfo : String ; AType : TDBGFeedbackType ; AButtons : TDBGFeedbackResults ) : TDBGFeedbackResult:
    var
        ADialog : TDbgFeedbackDlg
    ADialog := TDbgFeedbackDlg . Create ( Application )
    try:
        Result := ADialog . Execute ( AText , AInfo , AType , AButtons )
    finally:
        ADialog . Free

{ TDbgFeedbackDlg }

procedure TDbgFeedbackDlg . HelpButtonClick ( Sender : TObject ):
    AutoSize := False
    Memo1 . Visible := not Memo1 . Visible
    if Memo1 . Visible then:
        ButtonPanel1 . HelpButton . Caption := lisLess
    else:
        ButtonPanel1 . HelpButton . Caption := lisMore
    AutoSize := True

function TDbgFeedbackDlg . Execute ( const AText , AInfo : String ; AType : TDBGFeedbackType ; AButtons : TDBGFeedbackResults ) : TDBGFeedbackResult:
    case AType of:
        ftInformation:
            Caption := lisDebuggerFeedbackInformation
        ftWarning:
            Caption := lisDebuggerFeedbackWarning
        ftError:
            Caption := lisDebuggerFeedbackError
    lblMsg . Caption := AText
    memo1 . Text := AInfo
    memo1 . Visible := False
    if AInfo <> '' then:
        ButtonPanel1 . HelpButton . Caption := lisMore
        ButtonPanel1 . HelpButton . Visible := True
    else:
        ButtonPanel1 . HelpButton . Visible := False

    ButtonPanel1 . OKButton . Visible := frOk in AButtons
    ButtonPanel1 . CancelButton . Visible := frStop in AButtons

    ButtonPanel1 . OKButton . Caption := lisBtnOk
    ButtonPanel1 . CancelButton . Caption := lisStop

    case ShowModal of:
        mrOk:
            Result := frOk
        else:
            {mrCancel:}
            Result := frStop

{$R *.lfm}

end.
