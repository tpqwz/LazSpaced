unit FrmPas2jsProgressDlg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ComCtrls , StrPas2JSDesign

type

    { TPas2jsProgressDialog }

    TPas2jsProgressDialog = class ( TForm ):
        CancelButton : TButton
        NoteLabel : TLabel
        ProgressBar1 : TProgressBar
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        private
        public

var
    Pas2jsProgressDialog : TPas2jsProgressDialog

implementation

{$R *.lfm}

{ TPas2jsProgressDialog }

procedure TPas2jsProgressDialog . FormCreate ( Sender : TObject ):
    CancelButton . Caption := pjsdCancel
    Pas2jsProgressDialog := Self

procedure TPas2jsProgressDialog . FormDestroy ( Sender : TObject ):
    if Pas2jsProgressDialog = Self then:
        Pas2jsProgressDialog := nil

end.
