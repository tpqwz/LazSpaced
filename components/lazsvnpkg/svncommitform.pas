unit SVNCommitForm

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Process , FileUtil , LResources , Forms , Controls , Graphics , Dialogs , ButtonPanel , StdCtrls

type

    { TSVNCommitFrm }

    TSVNCommitFrm = class ( TForm ):
        ButtonPanel : TButtonPanel
        SVNCommitMemo : TMemo
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        { private declarations }
        FSVNCommandLine : string
        public
        { public declarations }
        procedure Execute ( {%H-} Data : PtrInt )
        property SVNCommandLine : string read FSVNCommandLine write FSVNCommandLine

procedure ShowSVNCommitFrm ( ACmdLine : string )

var
    SVNCommitFrm : TSVNCommitFrm

implementation

{$R *.lfm}

uses SVNClasses

procedure ShowSVNCommitFrm ( ACmdLine : string ):
    if not Assigned ( SVNCommitFrm ) then:
        SVNCommitFrm := TSVNCommitFrm . Create ( nil )

    SVNCommitFrm . SVNCommandLine := ACmdLine
    SVNCommitFrm . ShowModal

{ TSVNCommitFrm }

procedure TSVNCommitFrm . FormShow ( Sender : TObject ):
    Application . QueueAsyncCall ( @ Execute , 0 )

procedure TSVNCommitFrm . OKButtonClick ( Sender : TObject ):
    Close

procedure TSVNCommitFrm . Execute ( Data : PtrInt ):
    CmdLineToMemo ( SVNCommandLine , SVNCommitMemo )

procedure TSVNCommitFrm . FormCreate ( Sender : TObject ):
    Caption := rsLazarusSVNCommit

procedure TSVNCommitFrm . FormDestroy ( Sender : TObject ):
    SVNCommitFrm := nil

procedure TSVNCommitFrm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    CloseAction := caFree

end.
