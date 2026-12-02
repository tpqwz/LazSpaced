unit IdeInspectKeyGrapper

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// IdeIntf
uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , ButtonPanel , PropEdits

type

    { TIdeInspectKeyGrabForm }

    TIdeInspectKeyGrabForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        procedure CancelButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        FKeyBox : TShortCutGrabBox
        public
        property KeyBox : TShortCutGrabBox read FKeyBox

implementation

{$R *.lfm}

{ TIdeInspectKeyGrabForm }

procedure TIdeInspectKeyGrabForm . FormCreate ( Sender : TObject ):
    FKeyBox := TShortCutGrabBox . Create ( Self )
    with FKeyBox do:
        Name := 'FKeyBox'
        Align := alClient
        AutoSize := true
        BorderSpacing . Around := 6
        Parent := self
    AutoSize := True

procedure TIdeInspectKeyGrabForm . OKButtonClick ( Sender : TObject ):
    ModalResult := mrOK

procedure TIdeInspectKeyGrabForm . CancelButtonClick ( Sender : TObject ):
    ModalResult := mrCancel

end.
