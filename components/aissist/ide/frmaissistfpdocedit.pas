unit FrmAIssistFPDocEdit

{$mode ObjFPC}
{$H+}

interface

// aissist
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , LLM . Client , FrmAixplain , StrAIssist , LazLoggerBase , CTXMLFixFragment

const
    SDescribeProcPrompt = 'Explain the following function in one sentence:'

type

    { TAIssistFPDocEditDlg }

    TAIssistFPDocEditDlg = class ( TAIxplainForm ):
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction ); override;
        procedure FormCreate ( Sender : TObject ); override;
        procedure OKButtonClick ( Sender : TObject )
        protected
        FSource : string
        procedure CreatePrompt; override;
        procedure HandlePromptResult ( Sender : TObject ; aResult : TSendPromptResult )
        public
        Description : string
        function Describe ( aLLMClient : TLLMClient ; const Src : string ; out aDescription : string ) : boolean; virtual;

var
    AIssistFPDocEditDlg : TAIssistFPDocEditDlg

implementation

{$R *.lfm}

{ TAIssistFPDocEditDlg }

procedure TAIssistFPDocEditDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    inherited

procedure TAIssistFPDocEditDlg . FormCreate ( Sender : TObject ):
    inherited

procedure TAIssistFPDocEditDlg . OKButtonClick ( Sender : TObject ):
    // todo: extract the description

    ModalResult := mrOK

procedure TAIssistFPDocEditDlg . CreatePrompt:
    var
        Src : TStringList
    Src := TStringList . Create
    try:
        Src . Text := FSource
        MPrompt . Lines . Add ( SDescribeProcPrompt )
        MPrompt . Lines . Add ( '' )
        MPrompt . Lines . AddStrings ( Src )
    finally:
        Src . Free

procedure TAIssistFPDocEditDlg . HandlePromptResult ( Sender : TObject ; aResult : TSendPromptResult ):

    var
        S : TStrings

    FBusy := False
    ActivateResponse
    if ( not aResult . Success ) or ( Length ( AResult . Value ) = 0 ) then:
        Description := ''
        mExplain . Lines . Add ( SNoExplanation )
    else:
        Description := aResult . Value [ 0 ] . Text

        FixFPDocFragment ( Description , true , true , nil , [ fffRemoveWrongCloseTags ] )

        mExplain . Lines . Add ( SAIExplanation )
        S := TStringList . Create
        try:
            S . Text := Description
            mExplain . Lines . AddStrings ( S )
        finally:
            S . Free
    DebugLn ( [ 'TAIssistFPDocEditDlg.HandleAIResponse Description="' , Description , '"' ] )

function TAIssistFPDocEditDlg . Describe ( aLLMClient : TLLMClient ; const Src : string ; out aDescription : string ) : boolean:
    Result := false
    FSource := Src
    aDescription := ''
    FLLMClient := aLLMClient
    FLLMClient . SynchronizeCallBacks := True
    CreatePrompt
    SendPrompt

    if ( ShowModal = mrOk ) and ( Description > '' ) then:
        aDescription := Description
        Result := true

end.
