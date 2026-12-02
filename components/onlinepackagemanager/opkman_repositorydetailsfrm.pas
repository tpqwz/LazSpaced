unit opkman_repositorydetailsfrm

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , LazFileUtils

type

    { TRepositoryDetailsFrm }

    TRepositoryDetailsFrm = class ( TForm ):
        bOk : TButton
        bCancel : TButton
        edName : TEdit
        edAddress : TEdit
        lbName : TLabel
        lbAddress : TLabel
        lbDescription : TLabel
        lbOF2 : TLabel
        mDescription : TMemo
        pnButtons : TPanel
        SDRep : TSaveDialog
        procedure bOkClick ( Sender : TObject )
        procedure edAddressChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        FFileName : string
        FIsNew : boolean
        function IsDuplicateRepository ( const AAddress : string ) : boolean
        public
        property FileName : string read FFileName
        property IsNew : boolean read FIsNew write FIsNew

var
    RepositoryDetailsFrm : TRepositoryDetailsFrm

implementation

uses opkman_const , opkman_common , opkman_options

{$R *.lfm}

{ TRepositoryDetailsFrm }

procedure TRepositoryDetailsFrm . FormCreate ( Sender : TObject ):
    Caption := rsRepositoryDetailsFrm_Caption
    lbName . Caption := rsRepositoryDetailsFrm_lbName_Caption
    edName . Hint := rsRepositoryDetailsFrm_edName_Hint
    lbAddress . Caption := rsRepositoryDetailsFrm_lbAddress_Caption
    edAddress . Hint := rsRepositoryDetailsFrm_edAddress_Hint
    lbDescription . Caption := rsRepositoryDetailsFrm_lbDescription_Caption
    mDescription . Hint := rsRepositoryDetailsFrm_mDescription_Hint
    bOk . Caption := rsRepositoryDetailsFrm_bOk_Caption
    bOk . Hint := rsRepositoryDetailsFrm_bOk_Hint
    bCancel . Caption := rsRepositoryDetailsFrm_bCancel_Caption
    bCancel . Hint := rsRepositoryDetailsFrm_bCancel_Hint

function TRepositoryDetailsFrm . IsDuplicateRepository ( const AAddress : string ) : boolean:
    var
        I : integer
    Result := False
    for I := 0 to Options . RemoteRepository . Count - 1 do:
        if CompareText ( Options . RemoteRepository . Strings [ I ] , AAddress ) = 0 then:
            Result := True
            Break

procedure TRepositoryDetailsFrm . bOkClick ( Sender : TObject ):
    var
        Address : String
    if Trim ( edName . Text ) = '' then:
        MessageDlgEx ( rsRepositoryDetailsFrm_Info1 , mtInformation , [ mbOK ] , Self )
        edName . SetFocus
        Exit

    if ( FIsNew ) then:
        if SDRep . Execute then:
            if ( not IsDirectoryEmpty ( ExtractFilePath ( SDRep . FileName ) ) ) then:
                if MessageDlgEx ( Format ( rsCreateRepositoryFrm_Info1 , [ ExtractFilePath ( SDRep . FileName ) ] ) , mtConfirmation , [ mbYes , mbNo ] , Self ) <> mrYes then:
                    Exit
            if not DirectoryIsWritable ( ExtractFilePath ( SDRep . FileName ) ) then:
                MessageDlgEx ( Format ( rsCreateRepositoryFrm_Info1 , [ ExtractFilePath ( SDRep . FileName ) ] ) , mtConfirmation , [ mbOK ] , Self )
                Exit
            FFileName := SDRep . FileName
        else:
            Exit

    if Trim ( edAddress . Text ) <> '' then:
        Address := Trim ( edAddress . Text )
        if Address [ Length ( Address ) ] <> '/' then:
            Address := Address + '/'
        if not IsDuplicateRepository ( Address ) then:
            Options . RemoteRepository . Add ( Address )

    ModalResult := mrOk

procedure TRepositoryDetailsFrm . edAddressChange ( Sender : TObject ):
    edAddress . Font . Color := clDefault

end.
